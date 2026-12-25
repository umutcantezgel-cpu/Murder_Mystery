import 'dart:convert';
import 'dart:typed_data';

import '../kabinett/verschicken.dart' show spielAdresse;
import 'regie.dart';
import 'stueck.dart';
import 'tisch.dart';

/// Die Adresse, unter der sich ein Mitschnitt anhört. [von] steht als Name darüber.
String bandAdresse(String code, {String? von, Uri? seite}) => spielAdresse('/auf-sendung?band=$code${von == null || von.isEmpty ? '' : '&von=${Uri.encodeQueryComponent(von)}'}', seite);

/// Ein Mitschnitt als kurzer Text für einen Link: wer wann was sagte und was am Tisch zu hören war, samt allem, was
/// danebenging. Die Stimmen und Klänge stehen nicht darin, die hat jedes Gerät selbst.
abstract final class Bandpost {
  static const _fassung = 1;

  /// Auf dem Band zählt jede fünfundzwanzigste Sekunde.
  static const _schritt = 40;

  /// Nur hinten anfügen.
  static const _einspiele = ['nebelauf', 'nebelbruecke', 'nebelschluss', 'fipsauf', 'fipsschluss', 'handtasche'];

  static List<Rede> _reden(Folge f, Ensemble e) => [...f.reden, ...e.reden];

  /// Hat jemand seither am Text gearbeitet, passt das Band nicht mehr.
  static int _pruefe(Folge f, List<Rede> reden) {
    var h = 17;
    for (final z in utf8.encode([...f.tisch, for (final r in reden) ...[r.rolle, r.text.de]].join('|'))) {
      h = (h * 31 + z) % 65521;
    }
    return h;
  }

  static String code(Folge f, Ensemble e, List<Tonstelle> band, Sprecher sprecher) {
    final aus = <int>[_fassung], reden = _reden(f, e), tisch = f.tisch;
    // Ohne Schiebereien an den Bits: Im Browser sind Zahlen dabei nur 32 Bit breit, Nummern eigener Fälle sind länger.
    void zahl(int n) {
      while (n > 127) {
        aus.add(128 + n % 128);
        n ~/= 128;
      }
      aus.add(n);
    }

    zahl(f.nr);
    final p = _pruefe(f, reden);
    aus.addAll([p ~/ 256, p % 256]);
    var um = 0, zuletzt = 0;
    Map<String, (int, int)> lauf = const {};
    void stelle(int art, int wert) {
      zahl((um - zuletzt) ~/ _schritt);
      zuletzt += (um - zuletzt) ~/ _schritt * _schritt;
      zahl(wert * 8 + art);
    }

    for (final (i, s) in band.indexed) {
      if (s.rede case final r?) {
        final n = reden.indexWhere((x) => identical(x, r));
        if (n >= 0) stelle(0, n);
      }
      switch (s.klang) {
        case Griffton(:final ding, :final fassung) when tisch.contains(ding):
          stelle(1, tisch.indexOf(ding) * 8 + fassung);
        case Laufton(:final stand) when _anders(lauf, stand):
          lauf = stand;
          final da = [for (final id in stand.keys) if (tisch.contains(id)) id];
          stelle(2, da.length);
          for (final id in da) {
            aus.addAll([tisch.indexOf(id), stand[id]!.$1.clamp(0, 255), stand[id]!.$2.clamp(0, 255)]);
          }
        case Lachton(:final fassung, :final laut):
          stelle(3, fassung * 2 + (laut ? 1 : 0));
        case Einspielton(:final name) when _einspiele.contains(name):
          stelle(4, _einspiele.indexOf(name));
        default:
          break;
      }
      if (i + 1 < band.length) um += Wiedergabe.pause(s, band[i + 1].ms - s.ms, sprecher);
    }
    return base64Url.encode(aus).replaceAll('=', '');
  }

  /// Ein Ding, das langsam ausläuft, muss nicht jeden Hauch leiser verschickt werden.
  static bool _anders(Map<String, (int, int)> a, Map<String, (int, int)> b) =>
      a.length != b.length || b.keys.any((k) => switch (a[k]) { null => true, (final kraft, final hoehe) => (kraft - b[k]!.$1).abs() > 3 || (hoehe - b[k]!.$2).abs() > 3 });

  static Uint8List? _bytes(String code) {
    try {
      final b = base64Url.decode(base64Url.normalize(code.trim()));
      return b.length > 5 && b.first == _fassung ? b : null;
    } on FormatException {
      return null;
    }
  }

  /// Aus einem ganzen Link, wie ihn jemand geschickt hat; `null`, wenn darin kein Band steckt.
  static String? ausText(String text) => RegExp(r'[?&]band=([0-9A-Za-z_-]+)').firstMatch(text)?.group(1);

  /// Zu welcher Folge das Band gehört ([Folge.nr]).
  static int? nummer(String code) => switch (_bytes(code)) { null => null, final b => _Leser(b, 1).zahl() };

  /// Das Band, oder `null`, wenn es verstümmelt ist oder zu einer anderen Fassung des Stücks gehört.
  static List<Tonstelle>? lies(String code, Folge f, Ensemble e) {
    final b = _bytes(code);
    if (b == null) return null;
    final l = _Leser(b, 1), reden = _reden(f, e), tisch = f.tisch, aus = <Tonstelle>[];
    if (l.zahl() != f.nr) return null;
    if (l.byte() * 256 + l.byte() != _pruefe(f, reden)) return null;
    var ms = 0;
    while (!l.ende) {
      ms += l.zahl() * _schritt;
      final w = l.zahl(), n = w ~/ 8;
      Rede? rede;
      Ton? ton;
      switch (w % 8) {
        case 0 when n < reden.length:
          rede = reden[n];
        case 1 when n ~/ 8 < tisch.length && n % 8 < Dinge.dateien(tisch[n ~/ 8]).length && Dinge.art(tisch[n ~/ 8]) == Dingart.tipp:
          ton = Griffton(tisch[n ~/ 8], n % 8);
        case 2 when n <= tisch.length:
          final stand = <String, (int, int)>{};
          for (var i = 0; i < n; i++) {
            final d = l.byte(), kraft = l.byte(), hoehe = l.byte();
            if (d >= tisch.length || Dinge.art(tisch[d]) == Dingart.tipp) return null;
            stand[tisch[d]] = (kraft.clamp(0, 20), hoehe.clamp(20, 100));
          }
          ton = Laufton(stand);
        case 3 when n ~/ 2 == 1 || n ~/ 2 == 2:
          ton = Lachton(n ~/ 2, laut: n.isOdd);
        case 4 when n < _einspiele.length:
          ton = Einspielton(_einspiele[n]);
        default:
          return null;
      }
      if (l.kaputt) return null;
      aus.add((ms: ms, rede: rede, klang: ton));
    }
    return aus.isEmpty || l.kaputt ? null : aus;
  }
}

class _Leser {
  _Leser(this._b, this._i);
  final Uint8List _b;
  int _i;
  bool kaputt = false;

  bool get ende => kaputt || _i >= _b.length;

  int byte() {
    if (_i < _b.length) return _b[_i++];
    kaputt = true;
    return 0;
  }

  int zahl() {
    var n = 0, mal = 1;
    for (var i = 0; i < 7; i++) {
      final b = byte();
      n += b % 128 * mal;
      if (b < 128) return n;
      mal *= 128;
    }
    kaputt = true;
    return 0;
  }
}

/// Eine Sendung, die schon gelaufen ist, noch einmal im Studio: Die Leute sprechen, der Tisch rührt sich von selbst, und
/// eingreifen kann niemand mehr.
class Bandsendung extends Vorgang {
  Bandsendung(super.folge, super.ensemble, super.sprecher, List<Tonstelle> band, {this.dinge = const {}}) {
    akt = Akt.sendung;
    rot = true;
    zeilen = _gehoert;
    _w = Wiedergabe(band, sprecher, tisch, zeigt: true)..beiTon = _hoere;
  }

  /// Wonach die Dinge klingen: Das steht rot im Manuskript, sobald es zu hören ist.
  final Map<String, Dingname> dinge;
  final List<Zeile> _gehoert = [];
  Einsatzzeile? _ton;
  int _zahl = 0;
  Set<String> _laeuft = const {};
  late final Wiedergabe _w;
  final Stopwatch _uhr = Stopwatch()..start();
  bool _weg = false;

  @override
  late final Tisch tisch = Tisch(folge.tisch, jetzt: () => _uhr.elapsedMilliseconds);

  /// Wartet kurz auf die Stimmen, dann läuft das Band.
  Future<void> beginne({Duration vorlauf = const Duration(milliseconds: 1500)}) async {
    await Future<void>.delayed(vorlauf);
    if (!_weg) _w.los();
  }

  void _hoere(Tonstelle? s) {
    if (s == null) {
      akt = Akt.fertig;
      rot = false;
      spricht = null;
      _ton = null;
    } else if (s.rede case final r?) {
      _gehoert.add(r);
      spricht = r;
      _ton = null;
    } else {
      switch (s.klang) {
        case Griffton(:final ding):
          _schreib(ding);
        case Laufton(:final stand):
          final neu = stand.keys.where((d) => !_laeuft.contains(d)).firstOrNull;
          _laeuft = {...stand.keys};
          if (neu == null) return;
          _schreib(neu);
        default:
          return;
      }
    }
    stelle = _gehoert.length - 1;
    if (!_weg) notifyListeners();
  }

  void _schreib(String ding) {
    final klingt = dinge[ding]?.klingt;
    if (klingt == null) return;
    if (_ton case final alt? when alt.ding == ding) {
      _zahl++;
      _gehoert.last = _ton = Einsatzzeile(Einsatzart.mal, klingt, ding: ding, mal: _zahl);
      return;
    }
    _zahl = 1;
    _gehoert.add(_ton = Einsatzzeile(Einsatzart.mal, klingt, ding: ding));
  }

  @override
  bool get leitet => false;
  @override
  bool get spielbar => false;
  @override
  bool get geduld => false;
  @override
  Einsatzzeile? get einsatz => _ton;
  @override
  int get zahl => _zahl;
  @override
  double get frist => 1;
  @override
  int? get vorgemacht => null;

  @override
  void halte(bool ja) {
    _w.halte(ja);
    haelt = _w.haelt;
    if (!_weg) notifyListeners();
  }

  @override
  void aufSendung() {}
  @override
  void waehle(String id) {}
  @override
  void ueberspringe() {}

  @override
  void dispose() {
    _weg = true;
    _w.dispose();
    tisch.dispose();
    super.dispose();
  }
}
