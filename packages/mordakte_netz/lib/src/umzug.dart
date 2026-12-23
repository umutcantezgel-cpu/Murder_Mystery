/// Umzug eines Spielstands von einem Gerät auf ein anderes, über dasselbe Relais
/// wie der Online-Abend und ebenso Ende-zu-Ende verschlüsselt.
///
/// ```text
/// Thema  mordakte:umzug:v1:<CODE>
///   klopf  Neues Gerät -> altes   {pub}                (Klartext, alle 2 s bis zur Antwort)
///   tuer   Altes Gerät -> neues   {cid, hpub}          (Klartext)
///   m      Umschlag (umschlag.dart), beide Richtungen
///          altes -> neues  {i, von, d}                 Stück i von „von“, d ist Base64
///          neues -> altes  {ok: i}                     Stück i ist da
/// ```
///
/// Das alte Gerät zeigt den Code. Er hängt an seinem Schlüssel ([RaumCode]), also
/// kann sich niemand im Relais als altes Gerät ausgeben. Damit auch kein Fremder
/// mitliest, der den Code errät, zeigen beide Geräte eine [pruefzahl]; erst wenn
/// die Person sie bestätigt, sendet das alte Gerät.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' show sha256;

import 'krypto.dart';
import 'phoenix.dart';
import 'relay_standard.dart';
import 'umschlag.dart';
import 'verbindung.dart';

String _thema(String code) => 'mordakte:umzug:v1:$code';

/// Vier Ziffern aus beiden öffentlichen Schlüsseln, auf beiden Geräten gleich.
String _pruefzahl(List<int> alt, List<int> neu) {
  final d = sha256.convert([...utf8.encode('mordakte/umzug/v1'), ...alt, ...neu]).bytes;
  return '${((d[0] << 16) | (d[1] << 8) | d[2]) % 10000}'.padLeft(4, '0');
}

Future<(PhoenixSocket, PhoenixKanal)> _verbinde(RelayParameter relay, String code) async {
  final socket = PhoenixSocket(relay.socketUri, fabrik: relay.kanalFabrik);
  try {
    await socket.verbinde();
    final kanal = socket.kanal(_thema(code), presence: false);
    await kanal.beitreten();
    return (socket, kanal);
  } catch (_) {
    await socket.schliessen();
    throw const AbendFehler('relay');
  }
}

/// Das neue Gerät, das beim alten geklopft hat.
class UmzugsGegenueber {
  UmzugsGegenueber._(this._cid, this.pruefzahl, this._paar);

  final String _cid;
  final String pruefzahl;
  final UmschlagPaar _paar;
}

/// Das alte Gerät: zeigt [code], wartet auf [gegenueber] und schickt ihm den Stand.
class UmzugsSender {
  UmzugsSender._(this._schluessel, this._socket, this._kanal) {
    _sub = _kanal.nachrichten.listen(_empfange);
  }

  static Future<UmzugsSender> oeffnen({RelayParameter relay = const RelayParameter()}) async {
    final schluessel = await Schluesselpaar.erzeugen();
    final (socket, kanal) = await _verbinde(relay, schluessel.raumCode);
    return UmzugsSender._(schluessel, socket, kanal);
  }

  /// Bytes je Stück: zweimal Base64 bleibt das unter [maxUmschlagZeichen].
  static const _stueck = 90 * 1024;

  final Schluesselpaar _schluessel;
  final PhoenixSocket _socket;
  final PhoenixKanal _kanal;
  late final StreamSubscription<PhoenixNachricht> _sub;
  final _gegenueber = LetzterWert<UmzugsGegenueber?>(null);
  final _abgelehnt = <String>{};
  void Function(int stueck)? _bestaetigt;
  String? _klopft;

  String get code => _schluessel.raumCode;

  /// Wer gerade vor der Tür steht. `null`, nachdem es [ablehnen] traf.
  Stream<UmzugsGegenueber?> get gegenueber => _gegenueber.strom;

  /// Die Prüfzahl stimmt nicht: Das war ein fremdes Gerät. Wartet weiter.
  void ablehnen() {
    final g = _gegenueber.wert;
    if (g == null) return;
    _abgelehnt.add(g._cid);
    _klopft = null;
    _gegenueber.add(null);
  }

  Future<void> _empfange(PhoenixNachricht n) async {
    if (n.ereignis == 'klopf') {
      final pub = unB64(n.payload['pub']);
      if (pub == null || pub.length != 32) return;
      final cid = cidVon(pub);
      if (_abgelehnt.contains(cid) || (_klopft != null && _klopft != cid)) return;
      if (_klopft == null) {
        _klopft = cid;
        final UmschlagPaar paar;
        try {
          paar = UmschlagPaar(
            topic: '${_kanal.topic}:$cid',
            eigeneSeite: 'h',
            schluessel: await Sitzungsschluessel.ableiten(eigen: _schluessel, fremdOeffentlich: pub, code: code, epoch: 1, cid: cid),
          );
        } on FormatException {
          _klopft = null;
          return;
        }
        _gegenueber.add(UmzugsGegenueber._(cid, _pruefzahl(_schluessel.oeffentlich, pub), paar));
      }
      _kanal.sende('tuer', {'cid': cid, 'hpub': b64(_schluessel.oeffentlich)});
    } else if (n.ereignis == 'm') {
      final g = await _gegenueber.wert?._paar.oeffnen(n.payload);
      if (g?.nachricht['ok'] case final int i) _bestaetigt?.call(i);
    }
  }

  /// Schickt [text] an [g], ein Stück nach dem anderen. [fortschritt] läuft von 0
  /// bis 1. Wirft [AbendFehler] `getrennt`, wenn das neue Gerät nicht mehr antwortet.
  Future<void> senden(UmzugsGegenueber g, String text, {void Function(double)? fortschritt}) async {
    final bytes = utf8.encode(text);
    final von = max(1, (bytes.length / _stueck).ceil());
    for (var i = 0; i < von; i++) {
      final da = Completer<void>();
      _bestaetigt = (n) {
        if (n == i && !da.isCompleted) da.complete();
      };
      final d = b64(Uint8List.sublistView(bytes, i * _stueck, min((i + 1) * _stueck, bytes.length)));
      for (var versuch = 0; !da.isCompleted; versuch++) {
        if (versuch == 8) throw const AbendFehler('getrennt');
        await g._paar.senden(_kanal, {'i': i, 'von': von, 'd': d});
        await da.future.timeout(const Duration(seconds: 5), onTimeout: () {});
      }
      fortschritt?.call((i + 1) / von);
    }
  }

  Future<void> schliessen() async {
    await _sub.cancel();
    await _gegenueber.schliessen();
    await _socket.schliessen();
  }
}

/// Das neue Gerät: klopft mit dem Code an und nimmt den Stand entgegen.
class UmzugsEmpfaenger {
  UmzugsEmpfaenger._(this._socket, this._kanal, this._paar, this.pruefzahl);

  /// Wirft [AbendFehler] `relay` ohne Netz und `kein_raum`, wenn niemand antwortet.
  static Future<UmzugsEmpfaenger> verbinden(
    String code, {
    RelayParameter relay = const RelayParameter(),
    Duration frist = const Duration(seconds: 12),
  }) async {
    final schluessel = await Schluesselpaar.erzeugen();
    final (socket, kanal) = await _verbinde(relay, code);
    final tuer = Completer<Uint8List>();
    final sub = kanal.nachrichten.listen((n) {
      if (n.ereignis != 'tuer' || n.payload['cid'] != schluessel.cid || tuer.isCompleted) return;
      final hpub = unB64(n.payload['hpub']);
      if (hpub != null && hpub.length == 32 && RaumCode.passt(code, hpub)) tuer.complete(hpub);
    });
    void klopfe() => kanal.sende('klopf', {'pub': b64(schluessel.oeffentlich)});
    final uhr = Timer.periodic(const Duration(seconds: 2), (_) => klopfe());
    klopfe();
    try {
      final hpub = await tuer.future.timeout(frist);
      final paar = UmschlagPaar(
        topic: '${kanal.topic}:${schluessel.cid}',
        eigeneSeite: 'c',
        schluessel: await Sitzungsschluessel.ableiten(eigen: schluessel, fremdOeffentlich: hpub, code: code, epoch: 1, cid: schluessel.cid),
      );
      return UmzugsEmpfaenger._(socket, kanal, paar, _pruefzahl(hpub, schluessel.oeffentlich)).._hoere();
    } on TimeoutException {
      await socket.schliessen();
      throw const AbendFehler('kein_raum');
    } finally {
      uhr.cancel();
      await sub.cancel();
    }
  }

  final PhoenixSocket _socket;
  final PhoenixKanal _kanal;
  final UmschlagPaar _paar;
  final String pruefzahl;
  final _text = Completer<String>();
  final _stuecke = <int, Uint8List>{};
  final _fortschritt = LetzterWert<double>(0);
  late final StreamSubscription<PhoenixNachricht> _sub;

  /// Der vollständige Stand. Endet mit [AbendFehler], wenn vorher [schliessen] kommt.
  Future<String> get text => _text.future;

  /// Von 0 bis 1.
  Stream<double> get fortschritt => _fortschritt.strom;

  void _hoere() {
    // Wer vorher geht, fragt nicht mehr nach dem Text; das ist kein unbehandelter Fehler.
    _text.future.ignore();
    _sub = _kanal.nachrichten.listen((n) async {
      if (n.ereignis != 'm') return;
      final m = (await _paar.oeffnen(n.payload))?.nachricht;
      if (m case {'i': final int i, 'von': final int von, 'd': final String d}) {
        final bytes = unB64(d);
        if (bytes == null) return;
        _stuecke[i] = bytes;
        // Auch bei einer Wiederholung: Dann ging nur die Bestätigung verloren.
        await _paar.senden(_kanal, {'ok': i});
        _fortschritt.add(_stuecke.length / von);
        if (_stuecke.length == von && !_text.isCompleted) {
          _text.complete(utf8.decode([for (var k = 0; k < von; k++) ..._stuecke[k]!]));
        }
      }
    });
  }

  Future<void> schliessen() async {
    if (!_text.isCompleted) _text.completeError(const AbendFehler('geschlossen'));
    await _sub.cancel();
    await _fortschritt.schliessen();
    await _socket.schliessen();
  }
}
