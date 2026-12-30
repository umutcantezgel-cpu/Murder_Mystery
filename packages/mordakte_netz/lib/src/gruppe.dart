/// Eine kleine Runde von Geräten, die gemeinsam an einem Kapitel der langen
/// Geschichte sitzen. Anders als am Online-Abend führt kein Gerät Regie: Jedes
/// hat den ganzen Stand und schickt, was sich bei ihm tut, an alle anderen.
///
/// ```text
/// Thema  mordakte:gruppe:v1:<CODE>
///   klopf  Gast -> Gastgeber  {pub}                       (Klartext, bis zur Antwort)
///   tuer   Gastgeber -> Gast  {cid, hpub}                 (Klartext; cid "*": Gastgeber ist wieder da)
///   p      Umschlag (umschlag.dart) zwischen Gastgeber und einem Gast, dazu cid
///          Gast -> Gastgeber  {hallo: {g, profil}}        g ist das Geheimnis der Person
///          Gastgeber -> Gast  {warte: 1} | {rein: {k, leute}} | {nein: grund}
///   g      {v, s, n, iv, ct}  an alle, mit dem Rundenschlüssel k verschlüsselt
///          {post: …} | {puls: …} | {leute: …} | {weg: 1} | {zu: 1}
/// ```
///
/// Den Raumcode bestimmt der Schlüssel des Gastgebers ([RaumCode]). Behält er
/// ihn, bleibt der Code derselbe, und die Runde findet sich am nächsten Tag
/// wieder. Wer hereindarf, entscheidet der Gastgeber einmal je Person. Ist die
/// Runde beisammen, geht alles ohne ihn weiter; nur neue Leute kommen dann nicht
/// herein.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' show sha256;
import 'package:cryptography/cryptography.dart';

import 'krypto.dart';
import 'phoenix.dart';
import 'relay_standard.dart';
import 'umschlag.dart';
import 'verbindung.dart';

/// Protokollversion im Thema: Geräte mit einer anderen finden sich nicht.
String gruppenThema(String code) => 'mordakte:gruppe:v1:$code';

/// Öffentliche Kennung einer Person aus ihrem Geheimnis.
String gruppenKennung(String geheim) => base32Klein(sha256.convert(utf8.encode('mordakte/gruppe/v1|$geheim')).bytes).substring(0, 10);

/// Neues Geheimnis einer Person; bleibt auf ihrem Gerät.
String neuesGruppenGeheimnis([Random? zufall]) => base32Klein(zufallsBytes(16, zufall));

/// Jemand in der Runde.
class GruppenMitglied {
  const GruppenMitglied(this.id, this.profil, {required this.da});
  final String id;

  /// Was die App zeigen will, etwa Name und Aussehen.
  final Map<String, Object?> profil;

  /// Gerade verbunden?
  final bool da;

  Map<String, Object?> _json() => {'id': id, 'profil': profil};
}

/// Eine Nachricht aus der Runde.
typedef GruppenPost = ({String von, Map<String, Object?> inhalt});

/// Wo man als Gast steht. Der Gastgeber ist immer [drin].
enum GruppenPlatz { klopft, wartet, drin, abgelehnt, voll }

class Gruppe {
  Gruppe._(this._schluessel, this._gastgeber, this.code, this._geheim, this._profil, this._socket, this._kanal, this._frist, {required this.maxLeute}) : ich = gruppenKennung(_geheim) {
    _sub = _kanal.nachrichten.listen(_empfange);
    _statusSub = _kanal.status.listen((s) {
      _verbunden.add(s == KanalStatus.beigetreten);
      if (s == KanalStatus.beigetreten) _anwesend();
    });
    _uhr = Timer.periodic(_frist ~/ 3, (_) => _schlag());
  }

  /// Öffnet eine Runde als Gastgeber. Mit dem Schlüssel [schluessel] einer früheren
  /// Runde gilt wieder deren Code; [bekannt] sind Personen, die ohne Rückfrage
  /// hereindürfen. Wirft [AbendFehler] `relay` ohne Netz.
  static Future<Gruppe> oeffnen({
    RelayParameter relay = const RelayParameter(),
    required String geheim,
    required Map<String, Object?> profil,
    List<int>? schluessel,
    Set<String> bekannt = const {},
    int maxLeute = 4,
    Duration frist = const Duration(seconds: 45),
  }) async {
    final s = schluessel == null ? await Schluesselpaar.erzeugen() : await Schluesselpaar.ausGeheimnis(schluessel);
    final (socket, kanal) = await _verbinde(relay, s.raumCode);
    final g = Gruppe._(s, true, s.raumCode, geheim, profil, socket, kanal, frist, maxLeute: maxLeute);
    g._bekannt.addAll(bekannt);
    g._rundenschluessel = SecretKey(zufallsBytes(32));
    g._platz.add(GruppenPlatz.drin);
    // Wer noch im Thema sitzt, klopft neu an.
    kanal.sende('tuer', {'cid': '*', 'hpub': b64(s.oeffentlich)});
    return g;
  }

  /// Klopft mit [code] an. Kommt zurück, sobald das Relais steht; den Rest erzählt
  /// [platz]. Ist der Gastgeber nicht da, klopft das Gerät weiter.
  static Future<Gruppe> beitreten(
    String code, {
    RelayParameter relay = const RelayParameter(),
    required String geheim,
    required Map<String, Object?> profil,
    Duration frist = const Duration(seconds: 45),
  }) async {
    final s = await Schluesselpaar.erzeugen();
    final (socket, kanal) = await _verbinde(relay, code);
    final g = Gruppe._(s, false, code, geheim, profil, socket, kanal, frist, maxLeute: 0);
    g._klopfe();
    return g;
  }

  static Future<(PhoenixSocket, PhoenixKanal)> _verbinde(RelayParameter relay, String code) async {
    final socket = PhoenixSocket(relay.socketUri, fabrik: relay.kanalFabrik);
    try {
      await socket.verbinde();
      final kanal = socket.kanal(gruppenThema(code), presence: false);
      await kanal.beitreten();
      return (socket, kanal);
    } catch (_) {
      await socket.schliessen();
      throw const AbendFehler('relay');
    }
  }

  static final _aead = Chacha20.poly1305Aead();

  final String code;

  /// Eigene Kennung.
  final String ich;
  final bool _gastgeber;

  /// So viele passen in die Runde, der Gastgeber eingeschlossen. Wird die Zahl kleiner, muss niemand gehen.
  int maxLeute;
  final String _geheim;
  Map<String, Object?> _profil;
  final PhoenixSocket _socket;
  final PhoenixKanal _kanal;

  /// So lange gilt jemand ohne Lebenszeichen noch als da.
  final Duration _frist;
  late final StreamSubscription<PhoenixNachricht> _sub;
  late final StreamSubscription<KanalStatus> _statusSub;
  late final Timer _uhr;
  Timer? _klopfUhr;

  /// Gastgeber: Raumschlüssel. Gast: Wegwerfschlüssel je Klopfen.
  Schluesselpaar _schluessel;
  UmschlagPaar? _zumGastgeber;
  bool _sucht = false;
  String? _gastgeberId;
  SecretKey? _rundenschluessel;

  final _post = StreamController<GruppenPost>.broadcast(sync: true);
  final _pulse = StreamController<GruppenPost>.broadcast(sync: true);
  final _platz = LetzterWert<GruppenPlatz>(GruppenPlatz.klopft);
  final _verbunden = LetzterWert<bool>(true);
  final _leute = LetzterWert<List<GruppenMitglied>>(const []);
  final _klopfende = LetzterWert<List<GruppenMitglied>>(const []);
  final _reihe = Reihe();
  final _eingangsReihe = Reihe();
  final String _sitzung = b64(zufallsBytes(6));
  int _n = 0;
  bool _zu = false;

  final Map<String, Map<String, Object?>> _profile = {};
  final Map<String, DateTime> _gehoert = {};
  final Map<String, int> _letztesN = {};
  final Set<String> _bekannt = {};
  final Map<String, UmschlagPaar> _paare = {};
  final Map<String, ({String cid, Map<String, Object?> profil})> _vorDerTuer = {};

  bool get gastgeber => _gastgeber;

  /// Wer eröffnet hat, sobald man drin ist.
  String? get gastgeberId => _gastgeber ? ich : _gastgeberId;

  /// Schlüssel des Gastgebers, um dieselbe Runde später wieder zu öffnen.
  Uint8List? get schluessel => _gastgeber ? _schluessel.geheim : null;

  /// Was jede Person bei jedem Puls mitschickt, etwa ein Fingerabdruck ihres Stands.
  Map<String, Object?> Function()? pulsInhalt;

  Stream<GruppenPost> get post => _post.stream;
  Stream<GruppenPost> get pulse => _pulse.stream;
  Stream<GruppenPlatz> get platz => _platz.strom;
  GruppenPlatz get platzJetzt => _platz.wert!;

  /// Steht die Leitung zum Relais?
  Stream<bool> get verbunden => _verbunden.strom;

  /// Alle anderen in der Runde, auch wer gerade weg ist.
  Stream<List<GruppenMitglied>> get leute => _leute.strom;
  List<GruppenMitglied> get leuteJetzt => _leute.wert!;

  /// Nur Gastgeber: wer hereinmöchte.
  Stream<List<GruppenMitglied>> get klopfende => _klopfende.strom;
  List<GruppenMitglied> get klopfendeJetzt => _klopfende.wert!;

  /// Wen der Gastgeber schon hereingelassen hat.
  Set<String> get bekannt => Set.unmodifiable(_bekannt);

  /// Schickt [inhalt] an alle anderen. Was unterwegs verloren geht, holt der
  /// Abgleich über [pulse] nach.
  void sende(Map<String, Object?> inhalt) => _anAlle({'post': inhalt});

  /// Meldet sich sofort bei allen, statt auf den nächsten Puls zu warten.
  void melde() => _anwesend();

  void setzeProfil(Map<String, Object?> profil) {
    _profil = profil;
    _anwesend(mitProfil: true);
  }

  // --- Gastgeber: Einlass --------------------------------------------------------

  void aufnehmen(String id) {
    final t = _vorDerTuer.remove(id);
    if (t == null) return;
    _bekannt.add(id);
    _zeigeKlopfende();
    unawaited(_lassHerein(id, t.cid, t.profil));
  }

  void ablehnen(String id) {
    final t = _vorDerTuer.remove(id);
    if (t == null) return;
    _zeigeKlopfende();
    _anGast(t.cid, {'nein': 'abgelehnt'});
  }

  void _zeigeKlopfende() => _klopfende.add([for (final e in _vorDerTuer.entries) GruppenMitglied(e.key, e.value.profil, da: true)]);

  void _anGast(String cid, Map<String, Object?> m) {
    final paar = _paare[cid];
    if (paar == null) return;
    unawaited(paar.verpacken(m).then((u) => _kanal.sende('p', {...u, 'cid': cid})));
  }

  Future<void> _klopf(Object? roh) async {
    final pub = unB64(roh);
    if (pub == null || pub.length != 32) return;
    final cid = cidVon(pub);
    if (!_paare.containsKey(cid)) {
      try {
        _paare[cid] = UmschlagPaar(
          topic: '${_kanal.topic}:$cid',
          eigeneSeite: 'h',
          schluessel: await Sitzungsschluessel.ableiten(eigen: _schluessel, fremdOeffentlich: pub, code: code, epoch: 1, cid: cid),
        );
      } on FormatException {
        return;
      }
      // Alte Klopfer, die nie hereinkamen, sammeln sich nicht an.
      if (_paare.length > 40) _paare.remove(_paare.keys.first);
    }
    _kanal.sende('tuer', {'cid': cid, 'hpub': b64(_schluessel.oeffentlich)});
  }

  void _hallo(String cid, Map<Object?, Object?> h) {
    final geheim = h['g'], profil = h['profil'];
    if (geheim is! String || geheim.length < 16 || profil is! Map) return;
    final id = gruppenKennung(geheim), p = profil.cast<String, Object?>();
    if (id == ich) return _anGast(cid, {'nein': 'abgelehnt'});
    if (_bekannt.contains(id)) return unawaited(_lassHerein(id, cid, p));
    if (_profile.length + 1 >= maxLeute) return _anGast(cid, {'nein': 'voll'});
    _vorDerTuer[id] = (cid: cid, profil: p);
    _zeigeKlopfende();
    _anGast(cid, {'warte': 1});
  }

  Future<void> _lassHerein(String id, String cid, Map<String, Object?> profil) async {
    if (!_profile.containsKey(id) && _profile.length + 1 >= maxLeute) {
      // Wer schon lange weg ist, macht den Platz frei.
      final weg = _profile.keys.where((k) => !_istDa(k)).firstOrNull;
      if (weg == null) return _anGast(cid, {'nein': 'voll'});
      _profile.remove(weg);
    }
    _profile[id] = profil;
    _gehoert[id] = DateTime.now();
    _anGast(cid, {
      'rein': {
        'k': b64(await _rundenschluessel!.extractBytes()),
        'leute': [GruppenMitglied(ich, _profil, da: true)._json(), for (final e in _profile.entries) if (e.key != id) GruppenMitglied(e.key, e.value, da: _istDa(e.key))._json()],
      },
    });
    _zeigeLeute();
    _anAlle({'leute': [for (final e in _profile.entries) GruppenMitglied(e.key, e.value, da: true)._json()]});
  }

  // --- Gast: Anklopfen -----------------------------------------------------------

  /// Klopft, bis der Gastgeber antwortet. Wer schon in der Runde ist und ihn nur
  /// vermisst, klopft seltener (in [_schlag]).
  void _klopfe() {
    _sucht = true;
    _klopfUhr?.cancel();
    if (_platz.wert != GruppenPlatz.drin) _klopfUhr = Timer.periodic(const Duration(seconds: 2), (_) => _klopfeEinmal());
    _klopfeEinmal();
  }

  void _klopfeEinmal() {
    if (_zu || !_sucht || _zumGastgeber != null) return;
    _kanal.sende('klopf', {'pub': b64(_schluessel.oeffentlich)});
  }

  /// Mit neuem Schlüssel von vorn, etwa weil der Gastgeber neu geöffnet hat.
  Future<void> _neuKlopfen() async {
    _schluessel = await Schluesselpaar.erzeugen();
    _zumGastgeber = null;
    if (!_zu) _klopfe();
  }

  Future<void> _tuer(Map<String, Object?> p) async {
    final hpub = unB64(p['hpub']);
    if (hpub == null || hpub.length != 32 || !RaumCode.passt(code, hpub)) return;
    if (p['cid'] == '*') return _platz.wert == GruppenPlatz.abgelehnt ? null : _neuKlopfen();
    if (p['cid'] != _schluessel.cid || _zumGastgeber != null) return;
    _zumGastgeber = UmschlagPaar(
      topic: '${_kanal.topic}:${_schluessel.cid}',
      eigeneSeite: 'c',
      schluessel: await Sitzungsschluessel.ableiten(eigen: _schluessel, fremdOeffentlich: hpub, code: code, epoch: 1, cid: _schluessel.cid),
    );
    _sagHallo();
  }

  void _sagHallo() {
    final paar = _zumGastgeber, cid = _schluessel.cid;
    if (paar == null) return;
    unawaited(paar.verpacken({'hallo': {'g': _geheim, 'profil': _profil}}).then((u) => _kanal.sende('p', {...u, 'cid': cid})));
  }

  void _vomGastgeber(Map<String, Object?> m) {
    if (m['rein'] case final Map<Object?, Object?> r) {
      final k = unB64(r['k']);
      if (k == null || k.length != 32) return;
      _rundenschluessel = SecretKey(k);
      _sucht = false;
      _klopfUhr?.cancel();
      _gastgeberId = ((r['leute'] as List?)?.firstOrNull as Map?)?['id'] as String?;
      _merkeLeute(r['leute'], da: true);
      _platz.add(GruppenPlatz.drin);
      _anwesend(mitProfil: true);
    } else if (m['warte'] != null) {
      _platz.add(GruppenPlatz.wartet);
    } else if (m['nein'] case final String grund) {
      _platz.add(grund == 'voll' ? GruppenPlatz.voll : GruppenPlatz.abgelehnt);
    }
  }

  // --- Alle ----------------------------------------------------------------------

  void _merkeLeute(Object? liste, {bool da = false}) {
    for (final e in (liste as List?) ?? const []) {
      if (e case {'id': final String id, 'profil': final Map<Object?, Object?> p} when id != ich) {
        _profile[id] = p.cast<String, Object?>();
        if (da) _gehoert[id] ??= DateTime.now();
      }
    }
    _zeigeLeute();
  }

  bool _istDa(String id) => switch (_gehoert[id]) { null => false, final t => DateTime.now().difference(t) < _frist };

  void _zeigeLeute() => _leute.add([for (final e in _profile.entries) GruppenMitglied(e.key, e.value, da: _istDa(e.key))]);

  void _anwesend({bool mitProfil = false}) => _anAlle({'puls': pulsInhalt?.call() ?? const <String, Object?>{}, if (mitProfil) 'profil': _profil});

  void _schlag() {
    final vorher = [for (final l in _leute.wert!) l.da];
    final jetzt = [for (final k in _profile.keys) _istDa(k)];
    if (vorher.length != jetzt.length || Iterable.generate(jetzt.length).any((i) => vorher[i] != jetzt[i])) _zeigeLeute();
    if (_platz.wert == GruppenPlatz.drin) {
      _anwesend();
    }
    if (_gastgeber || _platz.wert == GruppenPlatz.abgelehnt || _platz.wert == GruppenPlatz.voll) return;
    if (_sucht) {
      // Entweder steht die Tür noch aus, oder die Antwort auf das Hallo ging verloren.
      _zumGastgeber == null ? _klopfeEinmal() : _sagHallo();
    } else if (_gastgeberId case final h? when !_istDa(h)) {
      // Der Gastgeber hat vielleicht neu geöffnet, während hier Funkstille war.
      unawaited(_neuKlopfen());
    }
  }

  void _anAlle(Map<String, Object?> m) {
    final k = _rundenschluessel;
    if (k == null || _zu) return;
    unawaited(_reihe.einreihen(() async {
      final n = ++_n;
      final nonce = zufallsBytes(12);
      final box = await _aead.encrypt(utf8.encode(jsonEncode(m)), secretKey: k, nonce: nonce, aad: utf8.encode('${_kanal.topic}|$ich|$_sitzung|$n'));
      _kanal.sende('g', {'v': ich, 's': _sitzung, 'n': n, 'iv': b64(nonce), 'ct': b64([...box.cipherText, ...box.mac.bytes])});
    }));
  }

  Future<Map<String, Object?>?> _oeffneRunde(Map<String, Object?> p) async {
    final k = _rundenschluessel;
    final v = p['v'], s = p['s'], n = p['n'];
    if (k == null || v is! String || s is! String || n is! int || v == ich) return null;
    if (n <= (_letztesN['$v|$s'] ?? 0)) return null;
    final iv = unB64(p['iv']), ct = unB64(p['ct']);
    if (iv == null || ct == null || iv.length != 12 || ct.length < 16 || ct.length > maxUmschlagZeichen) return null;
    try {
      final klar = await _aead.decrypt(
        SecretBox(ct.sublist(0, ct.length - 16), nonce: iv, mac: Mac(ct.sublist(ct.length - 16))),
        secretKey: k,
        aad: utf8.encode('${_kanal.topic}|$v|$s|$n'),
      );
      _letztesN['$v|$s'] = n;
      final j = jsonDecode(utf8.decode(klar));
      return j is Map ? j.cast<String, Object?>() : null;
    } catch (_) {
      return null;
    }
  }

  void _empfange(PhoenixNachricht n) {
    if (_zu) return;
    // Strikt nacheinander, sonst überholt eine kurze Nachricht eine lange.
    unawaited(_eingangsReihe.einreihen(() async {
      if (_zu) return;
      switch (n.ereignis) {
        case 'klopf' when _gastgeber:
          await _klopf(n.payload['pub']);
        case 'tuer' when !_gastgeber:
          await _tuer(n.payload);
        case 'p':
          final cid = n.payload['cid'];
          if (_gastgeber) {
            final m = (await _paare[cid]?.oeffnen(n.payload))?.nachricht;
            if (m?['hallo'] case final Map<Object?, Object?> h) _hallo(cid as String, h);
          } else if (cid == _schluessel.cid) {
            final m = (await _zumGastgeber?.oeffnen(n.payload))?.nachricht;
            if (m != null) _vomGastgeber(m);
          }
        case 'g':
          final m = await _oeffneRunde(n.payload);
          if (m != null) _ausDerRunde(n.payload['v']! as String, m);
      }
    }));
  }

  void _ausDerRunde(String von, Map<String, Object?> m) {
    if (_zu) return;
    if (m['weg'] != null) {
      _gehoert.remove(von);
      return _zeigeLeute();
    }
    final neu = !_istDa(von);
    _gehoert[von] = DateTime.now();
    if (m['profil'] case final Map<Object?, Object?> p) {
      _profile[von] = p.cast<String, Object?>();
      _zeigeLeute();
    } else if (neu && _profile.containsKey(von)) {
      _zeigeLeute();
    }
    if (m['leute'] case final List<Object?> l) _merkeLeute(l, da: true);
    if (m['post'] case final Map<Object?, Object?> p) _post.add((von: von, inhalt: p.cast<String, Object?>()));
    if (m['puls'] case final Map<Object?, Object?> p) _pulse.add((von: von, inhalt: p.cast<String, Object?>()));
  }

  /// Verabschiedet sich und trennt die Leitung.
  Future<void> schliessen() async {
    if (_zu) return;
    _anAlle({'weg': 1});
    await _reihe.einreihen(() async {});
    _zu = true;
    _uhr.cancel();
    _klopfUhr?.cancel();
    await _sub.cancel();
    await _statusSub.cancel();
    await _post.close();
    await _pulse.close();
    await _platz.schliessen();
    await _verbunden.schliessen();
    await _leute.schliessen();
    await _klopfende.schliessen();
    await _socket.schliessen();
  }
}
