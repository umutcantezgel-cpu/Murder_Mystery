import 'package:flutter/foundation.dart';
import 'package:mordakte_core/mordakte_core.dart' show Pt, TileChar, MapDef, RoomDef;

import '../party/daten.dart';
import 'moebel.dart';

/// Ein Möbel an seinem Platz.
@immutable
class Stueck {
  const Stueck(this.moebel, this.x, this.y, [this.farbe = 0]);
  final Moebel moebel;
  final int x, y, farbe;

  Pt get ort => Pt(x, y);
  Stueck nach(int x, int y) => Stueck(moebel, x, y, farbe);
  Stueck inFarbe(int farbe) => Stueck(moebel, x, y, farbe);
}

/// Warum ein Möbel irgendwo nicht stehen kann.
enum Einwand { keinBoden, besetzt, nurDraussen, nurDrinnen, tuer, imWeg }

/// Farben der Wände und Böden zur Auswahl. Die erste ist, wie es war.
typedef Wandfarbe = ({String id, String? wand, String? oben, String? leiste});

const wandfarben = <Wandfarbe>[
  (id: 'gruen', wand: null, oben: null, leiste: null),
  (id: 'nachtblau', wand: '#26344a', oben: '#40546f', leiste: '#c0a060'),
  (id: 'kirschrot', wand: '#4a2530', oben: '#6d3a47', leiste: '#c9a25a'),
  (id: 'senf', wand: '#6a5426', oben: '#8a6f3a', leiste: '#3a2c1c'),
  (id: 'petrol', wand: '#1f4448', oben: '#38666a', leiste: '#d8a24a'),
  (id: 'altrosa', wand: '#6b4a4c', oben: '#8d6668', leiste: '#e0c79a'),
  (id: 'grau', wand: '#3c3d42', oben: '#5a5c63', leiste: '#b9b2a4'),
  (id: 'hell', wand: '#8d8068', oben: '#ab9d83', leiste: '#4a3726'),
];

const boeden = ['parquet', 'planks', 'carpet', 'checker', 'tiles', 'linoleum', 'stone'];
const boedenDraussen = ['gravel', 'grass', 'stone', 'gasse', 'snow'];

/// Der Grundriss der Detektei: wo man etwas hinstellen kann, ohne jemandem den Weg zu nehmen.
class Grundriss {
  Grundriss(this.map, {required Iterable<Pt> freizuhalten}) : _frei = {...freizuhalten};

  factory Grundriss.von(PartyDaten d) {
    final m = d.szenario.map;
    final tueren = [for (final t in d.kanon.graph.tueren.values) for (final k in t.kacheln) Pt(k.x, k.y)];
    return Grundriss(m, freizuhalten: [
      for (final t in tueren)
        for (final (dx, dy) in _seiten) Pt(t.x + dx, t.y + dy),
    ]);
  }

  final MapDef map;

  /// Kacheln vor den Türen.
  final Set<Pt> _frei;

  static const _seiten = [(1, 0), (-1, 0), (0, 1), (0, -1)];

  bool boden(int x, int y) => map.charAt(x, y) == TileChar.floor;
  bool _tuer(int x, int y) => map.charAt(x, y) == TileChar.door || map.charAt(x, y) == TileChar.lockedDoor;
  RoomDef? raum(int x, int y) => map.roomAt(x, y);

  /// Spricht etwas dagegen, [m] hier hinzustellen, wenn sonst [andere] stehen?
  Einwand? einwand(Moebel m, int x, int y, Iterable<Stueck> andere) {
    if (!boden(x, y)) return Einwand.keinBoden;
    final draussen = raum(x, y)?.outdoor ?? false;
    if (m.wo == Standort.draussen && !draussen) return Einwand.nurDraussen;
    if (m.wo == Standort.drinnen && draussen) return Einwand.nurDrinnen;
    if (andere.any((s) => s.x == x && s.y == y && s.moebel.teppich == m.teppich)) return Einwand.besetzt;
    if (!m.versperrt) return null;
    if (_frei.contains(Pt(x, y))) return Einwand.tuer;
    return _erreichbar([...andere, Stueck(m, x, y)]) ? null : Einwand.imWeg;
  }

  /// Kommt man noch zu allen Türen und an jedes Möbel heran, mit dem man etwas tun kann?
  bool _erreichbar(List<Stueck> alle) {
    final zu = {for (final s in alle) if (s.moebel.versperrt) s.ort};
    bool geht(Pt p) => !zu.contains(p) && (boden(p.x, p.y) || _tuer(p.x, p.y));
    final start = _frei.firstWhere(geht);
    final gesehen = {start}, offen = [start];
    while (offen.isNotEmpty) {
      final p = offen.removeLast();
      for (final (dx, dy) in _seiten) {
        final n = Pt(p.x + dx, p.y + dy);
        if (geht(n) && gesehen.add(n)) offen.add(n);
      }
    }
    if (!_frei.where((p) => boden(p.x, p.y)).every(gesehen.contains)) return false;
    return alle.every((s) => s.moebel.tut == null || !s.moebel.versperrt || _seiten.any((d) => gesehen.contains(Pt(s.x + d.$1, s.y + d.$2))));
  }

  /// Freie Kachel für [m], möglichst nah bei ([x], [y]).
  (int, int)? platzFuer(Moebel m, Iterable<Stueck> andere, {int x = 5, int y = 5}) {
    final alle = [for (var j = 0; j < map.height; j++) for (var i = 0; i < map.width; i++) if (boden(i, j)) (i, j)]
      ..sort((a, b) => ((a.$1 - x).abs() + (a.$2 - y).abs()).compareTo((b.$1 - x).abs() + (b.$2 - y).abs()));
    for (final (i, j) in alle) {
      if (einwand(m, i, j, andere) == null) return (i, j);
    }
    return null;
  }
}

/// Wie dein Büro gerade aussieht, und wer schon zu Besuch war.
class Buero extends ChangeNotifier {
  Buero(this.katalog, this.plan, Map<String, Object?> j, {required this.sterne, required this.geloest, this.sichern}) {
    _lies(j);
  }

  final Moebelkatalog katalog;
  final Grundriss plan;

  /// Alle Sterne aus den Spielarten, und ob ein Kapitel gelöst ist.
  final int Function() sterne;
  final bool Function(String kapitel) geloest;
  final void Function(Map<String, Object?> stand)? sichern;

  List<Stueck> _steht = [];
  List<Stueck> get steht => List.unmodifiable(_steht);

  /// Was zum Haus gehört und gerade im Lager liegt.
  final Set<String> _lager = {};

  /// Lampen, die aus sind.
  final Set<Pt> _aus = {};
  int _wand = 0;
  final Map<String, String> _boden = {};

  /// Besuche, die schon waren, mit der Antwort, und erfüllte Wünsche.
  final Map<String, int> besucht = {};
  final Set<String> wuensche = {};

  /// Zum Einzug, ein Geschenk von Marlies.
  static const startsterne = 6;

  /// Sterne, die ein erfüllter Wunsch bringt.
  static const wunschlohn = 2;

  int get verdient => startsterne + sterne() + wuensche.length * wunschlohn;
  int get ausgegeben => _steht.fold(0, (n, s) => n + s.moebel.preis);
  int get uebrig => verdient - ausgegeben;

  /// Noch nie etwas verändert?
  bool get unberuehrt => _wand == 0 && _boden.isEmpty && _lager.isEmpty && _steht.every((s) => s.moebel.heim == (s.x, s.y) && s.farbe == 0);

  int stehenVon(Moebel m) => _steht.where((s) => s.moebel.id == m.id).length;

  /// Liegt es bereit? Andenken erst nach ihrem Kapitel, Sachen des Hauses aus dem Lager.
  bool freigespielt(Moebel m) => m.nach == null || geloest(m.nach!);
  bool zuHaben(Moebel m) => freigespielt(m) && stehenVon(m) < m.anzahl && m.preis <= uebrig;

  Stueck? an(int x, int y, {bool teppich = false}) => _steht.where((s) => s.x == x && s.y == y && s.moebel.teppich == teppich).firstOrNull;

  Einwand? einwand(Moebel m, int x, int y, {Stueck? ohne}) => plan.einwand(m, x, y, _steht.where((s) => !identical(s, ohne)));

  bool stelle(Moebel m, int x, int y, {int farbe = 0}) {
    if (!zuHaben(m) || einwand(m, x, y) != null) return false;
    _steht.add(Stueck(m, x, y, farbe));
    _lager.remove(m.id);
    _fertig();
    return true;
  }

  bool ruecke(Stueck s, int x, int y) {
    if (s.moebel.fest || einwand(s.moebel, x, y, ohne: s) != null) return false;
    _tausche(s, s.nach(x, y));
    return true;
  }

  void faerbe(Stueck s, int farbe) => _tausche(s, s.inFarbe(farbe));

  void _tausche(Stueck alt, Stueck neu) {
    final i = _steht.indexWhere((s) => identical(s, alt));
    if (i < 0) return;
    _aus.remove(alt.ort);
    _steht[i] = neu;
    _fertig();
  }

  /// Weg damit: Gekauftes bringt seine Sterne zurück, Sachen des Hauses kommen ins Lager.
  void raeumeWeg(Stueck s) {
    if (s.moebel.fest) return;
    _steht.removeWhere((x) => identical(x, s));
    _aus.remove(s.ort);
    if (s.moebel.gruppe == Moebelgruppe.haus) _lager.add(s.moebel.id);
    _fertig();
  }

  /// Alles wieder so, wie es am ersten Tag war.
  void wieAmAnfang() {
    _steht = _anfang();
    _lager.clear();
    _aus.clear();
    _wand = 0;
    _boden.clear();
    _fertig();
  }

  bool brennt(Stueck s) => !_aus.contains(s.ort);
  void schalte(Stueck s) {
    if (!_aus.remove(s.ort)) _aus.add(s.ort);
    _fertig();
  }

  int get wand => _wand;
  Wandfarbe get wandfarbe => wandfarben[_wand];
  void streiche(int wand) {
    _wand = wand % wandfarben.length;
    _fertig();
  }

  String bodenIn(RoomDef raum) => _boden[raum.id] ?? raum.floor;
  void verlege(RoomDef raum, String art) {
    art == raum.floor ? _boden.remove(raum.id) : _boden[raum.id] = art;
    _fertig();
  }

  void war(String besuch, int antwort) {
    besucht[besuch] = antwort;
    _fertig();
  }

  void erfuellt(String wunsch) {
    if (wuensche.add(wunsch)) _fertig();
  }

  List<Stueck> _anfang() => [
    for (final m in katalog.alle.values)
      if (m.heim case (final x, final y)?) Stueck(m, x, y),
  ];

  void _lies(Map<String, Object?> j) {
    final da = j['steht'] as List?;
    if (da == null) {
      _steht = _anfang();
      return;
    }
    _lager.addAll((j['lager'] as List? ?? const []).cast());
    for (final e in da.cast<List<Object?>>()) {
      final m = katalog[e[0] as String];
      if (m != null) _steht.add(Stueck(m, e[1] as int, e[2] as int, e.length > 3 ? e[3] as int : 0));
    }
    // Was seit dem letzten Mal neu im Haus steht, kommt an seinen Platz oder, wenn der besetzt ist, ins Lager.
    for (final s in _anfang()) {
      if (_lager.contains(s.moebel.id) || stehenVon(s.moebel) > 0) continue;
      if (s.moebel.fest) _steht.removeWhere((x) => x.x == s.x && x.y == s.y && !x.moebel.teppich);
      plan.einwand(s.moebel, s.x, s.y, _steht) == null || s.moebel.fest ? _steht.add(s) : _lager.add(s.moebel.id);
    }
    _wand = ((j['wand'] as int?) ?? 0) % wandfarben.length;
    _boden.addAll((j['boden'] as Map? ?? const {}).cast());
    for (final a in (j['aus'] as List? ?? const []).cast<List<Object?>>()) {
      _aus.add(Pt(a[0] as int, a[1] as int));
    }
    besucht.addAll((j['besucht'] as Map? ?? const {}).cast());
    wuensche.addAll((j['wuensche'] as List? ?? const []).cast());
  }

  Map<String, Object?> toJson() => {
    'steht': [for (final s in _steht) [s.moebel.id, s.x, s.y, if (s.farbe != 0) s.farbe]],
    if (_lager.isNotEmpty) 'lager': [..._lager],
    if (_wand != 0) 'wand': _wand,
    if (_boden.isNotEmpty) 'boden': _boden,
    if (_aus.isNotEmpty) 'aus': [for (final p in _aus) [p.x, p.y]],
    if (besucht.isNotEmpty) 'besucht': besucht,
    if (wuensche.isNotEmpty) 'wuensche': [...wuensche],
  };

  void _fertig() {
    sichern?.call(toJson());
    notifyListeners();
  }
}
