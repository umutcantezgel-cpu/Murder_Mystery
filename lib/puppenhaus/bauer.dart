import 'loeser.dart';
import 'nacht.dart';

/// Würfelt auf jedem Gerät gleich, auch im Browser, wo ganze Zahlen kürzer sind.
class Wuerfel {
  Wuerfel(int start) : _x = start.abs() % 2147483646 + 1;
  int _x;

  /// Eine Zahl von null bis unter [n].
  int bis(int n) {
    _x = _x * 48271 % 2147483647;
    return _x ~/ 7 % n;
  }

  bool chance(int prozent) => bis(100) < prozent;
  T aus<T>(List<T> l) => l[bis(l.length)];
  List<T> mische<T>(Iterable<T> l) {
    final aus = [...l];
    for (var i = aus.length - 1; i > 0; i--) {
      final j = bis(i + 1);
      final x = aus[i];
      aus[i] = aus[j];
      aus[j] = x;
    }
    return aus;
  }
}

/// Wie eine Nacht sein soll: [leicht] ist der Anteil einfacher Sätze in Prozent, [saetze] sagt jede Puppe mindestens.
typedef Vorgabe = ({int puppen, bool zweiZeiten, int leicht, int spuren, int saetze});

/// Von der ersten Nacht (0) bis zur schwersten (5).
const stufen = <Vorgabe>[
  (puppen: 4, zweiZeiten: false, leicht: 100, spuren: 0, saetze: 2),
  (puppen: 4, zweiZeiten: false, leicht: 65, spuren: 1, saetze: 2),
  (puppen: 5, zweiZeiten: false, leicht: 55, spuren: 1, saetze: 2),
  (puppen: 5, zweiZeiten: false, leicht: 35, spuren: 2, saetze: 2),
  (puppen: 5, zweiZeiten: true, leicht: 35, spuren: 2, saetze: 2),
  (puppen: 6, zweiZeiten: true, leicht: 25, spuren: 3, saetze: 2),
];

/// Lässt [puppen] Puppen einen Abend lang durchs Haus gehen.
Wege spaziere(Wuerfel w, int puppen, int offen) {
  final nachbarn = Haus.nachbarn(offen);
  return [
    for (var p = 0; p < puppen; p++)
      () {
        final weg = [w.bis(Haus.zimmer)];
        while (weg.length < Haus.zeiten) {
          final ziele = [for (var r = 0; r < Haus.zimmer; r++) if (r != weg.last && nachbarn[weg.last] >> r & 1 == 1) r];
          weg.add(ziele.isEmpty || w.chance(30) ? weg.last : w.aus(ziele));
        }
        return weg;
      }(),
  ];
}

/// Was [p] über den Abend sagen könnte, wenn er so gewesen wäre.
List<Satz> _redet(int p, Wege wege) => [
      for (var t = 0; t < Haus.zeiten; t++) ...[
        Satz(p, Art.war, t: t, a: wege[p][t]),
        if (_da(wege, t, wege[p][t]) == 1) Satz(p, Art.allein, t: t),
        if (_da(wege, t, wege[p][t]) case final n when n > 2) Satz(p, Art.zahl, t: t, a: n),
        for (var q = 0; q < wege.length; q++)
          if (q != p && wege[q][t] == wege[p][t]) ...[Satz(p, Art.mit, t: t, a: q), Satz(p, Art.sah, t: t, a: q, b: wege[p][t])],
        if (t + 1 < Haus.zeiten && wege[p][t] == wege[p][t + 1]) Satz(p, Art.blieb, t: t),
      ],
      for (var r = 0; r < Haus.zimmer; r++)
        if (!wege[p].contains(r)) Satz(p, Art.nie, a: r),
    ];

int _da(Wege wege, int t, int zimmer) => wege.where((w) => w[t] == zimmer).length;

/// Baut aus einem Abend eine Nacht zum Lösen: [dieb] war um [zeit] allein in [ort] und will um diese Zeit in
/// [ausrede] gewesen sein. `null`, wenn es sich nicht eindeutig lösen lässt.
Nacht? baueNacht(Wuerfel w, {required int haus, required int tueren, required int ding, required Wege wege, required int dieb, required int zeit, required int ausrede, required Vorgabe vorgabe, int? klemmt}) {
  final puppen = wege.length, ort = wege[dieb][zeit];
  final gelogen = [for (final (p, weg) in wege.indexed) p == dieb ? ([...weg]..[zeit] = ausrede) : weg];
  final wann = !vorgabe.zweiZeiten ? [zeit] : ([zeit, zeit == 1 ? 2 : (zeit == 2 ? 1 : (zeit == 0 ? 1 : 2))]..sort());

  // Was die Diebin oder der Dieb über den Augenblick sagt, ist gelogen; alles andere stimmt.
  final reden = [
    for (var p = 0; p < puppen; p++)
      for (final s in _redet(p, p == dieb ? gelogen : wege))
        if (p != dieb || !s.betrifft(zeit) || stimmt(s, wege) == false) s,
  ];
  final spuren = [
    for (var t = 0; t < Haus.zeiten; t++)
      for (var r = 0; r < Haus.zimmer; r++)
        if (r != ort || !wann.contains(t))
          switch (_da(wege, t, r)) { 0 => Satz(-1, Art.leer, t: t, a: r), final n => Satz(-1, Art.tassen, t: t, a: r, b: n) },
    if (zeit > 0 && wege[dieb][zeit - 1] != ort) Satz(-1, Art.kamAus, a: wege[dieb][zeit - 1]),
    if (zeit < Haus.zeiten - 1 && wege[dieb][zeit + 1] != ort) Satz(-1, Art.gingNach, a: wege[dieb][zeit + 1]),
  ];

  bool leicht(Satz s) => s.art == Art.war || s.art == Art.sah;
  // Die Ausrede steht immer dabei, sonst gäbe es keine Lüge zu finden.
  final luegen = [for (final s in reden) if (s.wer == dieb && s.art != Art.nie && s.betrifft(zeit)) s];
  final ausreden = w.chance(vorgabe.leicht + 20) ? luegen.where((s) => s.art == Art.war) : luegen.where((s) => s.art != Art.blieb);
  if (ausreden.isEmpty) return null;
  final luege = w.aus(ausreden.toList());
  final fest = [luege, if (klemmt != null) Satz(-1, Art.zu, a: klemmt)];
  final saetze = [...fest];
  final jeder = [for (var p = 0; p < puppen; p++) fest.where((s) => s.wer == p).length];
  var gefunden = 0;

  List<int> uebrig(Iterable<Satz> s) => verdaechtig(puppen: puppen, tueren: tueren, ort: ort, wann: wann, saetze: s);

  final stapel = [...w.mische(reden.where(leicht)), ...w.mische(reden.where((s) => !leicht(s)))];
  final einfach = [for (final s in stapel) if (leicht(s)) s], schwer = [for (final s in stapel) if (!leicht(s)) s];
  final fund = w.mische(spuren);
  // Reihum redet jede Puppe, dazwischen liegt mal eine Spur.
  while (true) {
    final p = w.mische([for (var i = 0; i < puppen; i++) i])..sort((a, b) => jeder[a] - jeder[b]);
    if (jeder[p.first] >= 4) return null;
    if (gefunden < vorgabe.spuren && fund.isNotEmpty && w.chance(30)) {
      saetze.add(fund.removeLast());
      gefunden++;
    } else {
      final wahl = w.chance(vorgabe.leicht) ? einfach : schwer;
      final s = wahl.where((s) => s.wer == p.first && !_doppelt(s, saetze)).firstOrNull ?? stapel.where((s) => s.wer == p.first && !_doppelt(s, saetze) && !saetze.contains(s)).firstOrNull;
      jeder[p.first]++;
      if (s == null) continue;
      wahl.remove(s);
      saetze.add(s);
    }
    if (jeder.any((n) => n < vorgabe.saetze)) continue;
    final rest = uebrig(saetze);
    if (rest.length == 1) break;
  }
  // Was man nicht braucht, fällt weg; jede Puppe behält aber genug zu erzählen.
  for (final s in w.mische(saetze.where((s) => !fest.contains(s)))) {
    if (s.wer >= 0 && saetze.where((x) => x.wer == s.wer).length <= vorgabe.saetze) continue;
    final ohne = [...saetze]..remove(s);
    if (uebrig(ohne).length == 1) saetze.remove(s);
  }
  saetze.sort((a, b) => a.wer != b.wer ? (a.wer < 0 ? 1 : (b.wer < 0 ? -1 : a.wer - b.wer)) : (a.art == Art.nie ? 9 : a.t) - (b.art == Art.nie ? 9 : b.t));
  return Nacht(haus: haus, tueren: tueren, ding: ding, ort: ort, wann: wann, saetze: saetze, wege: wege, dieb: dieb, zeit: zeit);
}

/// Sagt schon jemand dasselbe, nur mit anderen Worten?
bool _doppelt(Satz s, List<Satz> da) => da.any((x) =>
    x == s ||
    (x.t == s.t && x.wer == s.wer && const {Art.war, Art.sah, Art.mit}.contains(x.art) && const {Art.war, Art.sah, Art.mit}.contains(s.art)) ||
    (x.t == s.t && x.art == Art.sah && s.art == Art.sah && x.wer == s.a && x.a == s.wer) ||
    (x.t == s.t && x.art == Art.mit && s.art == Art.mit && x.wer == s.a && x.a == s.wer));

/// Wie verzwickt eine Nacht ist: Wie viele Sätze muss man im Schnitt zusammenlegen, um eine Puppe auszuschließen?
double knifflig(Nacht n) {
  final laengen = [for (var p = 0; p < n.puppen; p++) if (p != n.dieb) entlastung(n, p)!.length];
  return laengen.reduce((a, b) => a + b) / laengen.length;
}

/// Würfelt eine Nacht aus [saat]. Dieselbe Zahl gibt überall dieselbe Nacht.
Nacht wuerfleNacht(int saat, {required int haus, required int tueren, required int stufe, int dinge = 1, int versuche = 6}) {
  final v = stufen[stufe];
  Nacht? beste;
  var am = 0.0;
  for (var i = 0, gut = 0; gut < versuche && i < 400; i++) {
    final w = Wuerfel(saat * 977 + i * 131 + 7);
    final klemmt = stufe > 2 && w.chance(40) ? _klemmbar(w, tueren) : null;
    final wege = spaziere(w, v.puppen, klemmt == null ? tueren : tueren & ~(1 << klemmt));
    final taten = [
      for (var p = 0; p < v.puppen; p++)
        for (var t = 0; t < Haus.zeiten; t++)
          if (_da(wege, t, wege[p][t]) == 1 && (!v.zweiZeiten || t == 1 || t == 2)) (p, t),
    ];
    if (taten.isEmpty) continue;
    final (dieb, zeit) = w.aus(taten);
    final ausrede = w.aus([for (var r = 0; r < Haus.zimmer; r++) if (r != wege[dieb][zeit]) r]);
    final n = baueNacht(w, haus: haus, tueren: tueren, ding: w.bis(dinge), wege: wege, dieb: dieb, zeit: zeit, ausrede: ausrede, vorgabe: v, klemmt: klemmt);
    if (n == null) continue;
    gut++;
    final k = knifflig(n) - (n.saetze.length > 14 ? (n.saetze.length - 14) * 0.2 : 0);
    if (beste == null || (stufe == 0 ? k < am : k > am)) {
      beste = n;
      am = k;
    }
  }
  return beste!;
}

/// Eine Tür, ohne die man trotzdem noch überall hinkommt.
int? _klemmbar(Wuerfel w, int tueren) {
  final gut = [
    for (var i = 0; i < Haus.tueren.length; i++)
      if (tueren >> i & 1 == 1 && zusammen(tueren & ~(1 << i))) i,
  ];
  return gut.isEmpty ? null : w.aus(gut);
}

/// Kommt man durch diese Türen in jedes Zimmer?
bool zusammen(int offen) {
  final nachbarn = Haus.nachbarn(offen);
  var da = 1;
  for (var i = 0; i < Haus.zimmer; i++) {
    for (var r = 0; r < Haus.zimmer; r++) {
      if (da >> r & 1 == 1) da |= nachbarn[r];
    }
  }
  return da == Haus.alleZimmer;
}
