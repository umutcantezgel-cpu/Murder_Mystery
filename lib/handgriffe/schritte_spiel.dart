import 'dart:math' as math;
import 'dart:ui' show Offset, Rect;

import 'package:flutter/foundation.dart';

import 'frage_spiel.dart';
import 'handgriff.dart';

/// Worauf jemand geht. Jeder Boden klingt anders (`schritt_<name>`).
enum Boden {
  holz,
  stein,
  teppich,
  kies,
  gras,
  schnee,
  sand;

  static Boden von(String wort) => values.where((b) => b.name == wort).firstOrNull ?? stein;
}

/// Wodurch jemand geht, und was man davon hört.
enum Durchgang {
  /// Eine Holztür fällt zu.
  tuer,

  /// Die Scheiben zittern.
  glas,

  /// Eisen kreischt.
  gitter,

  /// Ringe laufen über eine Stange.
  vorhang,

  /// Hohle Stufen. Man kommt anderswo wieder heraus.
  treppe,

  /// Die Schwelle, die immer knarrt.
  schwelle,

  /// Nur eine Öffnung in der Wand: nichts zu hören.
  offen;

  static Durchgang von(String wort) => values.where((d) => d.name == wort).firstOrNull ?? tuer;

  String? get klang => switch (this) {
        tuer => 'tuer',
        glas => 'glastuer',
        gitter => 'gitter',
        vorhang => 'vorhang',
        schwelle => 'diele',
        treppe || offen => null,
      };
}

/// Von wo der Schall kommt, vom Zuhörer aus.
enum Seite { links, mitte, rechts }

class Hausraum {
  Hausraum(Map<String, Object?> r)
      : id = r.text('id'),
        name = r.text('name'),
        boden = Boden.von(r.text('boden')),
        feld = Rect.fromLTWH(r.zahl('x'), r.zahl('y'), r.zahl('b', 3), r.zahl('h', 3));

  final String id, name;
  final Boden boden;

  /// Grundriss in Metern.
  final Rect feld;
}

class Hausdurchgang {
  Hausdurchgang(Map<String, Object?> t, Hausraum a, Hausraum b)
      : von = a.id,
        nach = b.id,
        art = Durchgang.von(t.text('art')),
        stufen = t.ganz('stufen', 8).clamp(3, 20) {
    final wand = gemeinsam(a.feld, b.feld);
    Offset? punkt(String feld) => switch (t[feld]) { [final num x, final num y] => Offset(x.toDouble(), y.toDouble()), _ => null };
    hier = punkt('bei') ?? wand ?? a.feld.center;
    dort = punkt('dort') ?? (wand == null && art == Durchgang.treppe ? b.feld.center : hier);
  }

  final String von, nach;
  final Durchgang art;
  final int stufen;

  /// Die Stelle auf der Seite von [von] und auf der von [nach]. Nur bei einer
  /// Treppe sind es zwei.
  late final Offset hier, dort;

  bool verbindet(String a, String b) => von == a && nach == b || von == b && nach == a;
  Offset seite(String raum) => raum == von ? hier : dort;
  String andere(String raum) => raum == von ? nach : von;

  /// Mitte der Wand, die sich zwei Räume teilen.
  static Offset? gemeinsam(Rect a, Rect b) {
    final x0 = math.max(a.left, b.left), x1 = math.min(a.right, b.right), y0 = math.max(a.top, b.top), y1 = math.min(a.bottom, b.bottom);
    if (x1 - x0 > 0.4 && (y1 - y0).abs() < 0.05) return Offset((x0 + x1) / 2, (y0 + y1) / 2);
    if (y1 - y0 > 0.4 && (x1 - x0).abs() < 0.05) return Offset((x0 + x1) / 2, (y0 + y1) / 2);
    return null;
  }
}

/// Ein Raum auf dem Weg, so wie man ihn hört: so viele Schritte auf diesem
/// Boden, von dieser Seite, vielleicht ein Geräusch, und dann ein Durchgang.
class Hoerstueck {
  const Hoerstueck({required this.raum, required this.boden, required this.schritte, required this.seite, required this.nah, this.durch, this.stufen = 0, this.klang = '', this.text = ''});

  final String raum;
  final Boden boden;
  final int schritte, stufen;
  final Seite seite;

  /// Näher als die Mitte des Hauses.
  final bool nah;
  final Durchgang? durch;
  final String klang, text;

  /// Klingt [b] genauso? Ein Schritt mehr oder weniger fällt nicht auf.
  bool klingtWie(Hoerstueck b) => boden == b.boden && (schritte - b.schritte).abs() <= 1 && seite == b.seite && durch == b.durch;
}

/// Ein einzelner Laut auf dem Weg. [zeit] in Sekunden, [ort] auf dem Grundriss.
typedef Gehlaut = ({double zeit, String klang, double laut, double lage, double tonhoehe, int stueck, Offset ort});

enum SchrittePhase { hoeren, frage, geschafft }

/// Regeln von „Schritte in der Nacht“: Jemand geht durchs Haus, und man liegt
/// wach und hört zu. Dielen, Stein und Teppich, eine Tür, ein Vorhang, erst
/// links, dann über einem. Auf dem Grundriss zeichnet man nach, wo er war.
class SchritteSpiel extends ChangeNotifier {
  SchritteSpiel(this.szene) {
    raeume = {for (final r in szene.liste('raeume')) r.text('id'): Hausraum(r)};
    durchgaenge = [
      for (final t in szene.liste('tueren'))
        if (raeume[t.text('von')] case final a?)
          if (raeume[t.text('nach')] case final b?) Hausdurchgang(t, a, b),
    ];
    weg = szene.worte('weg').where(raeume.containsKey).toList();
    final gang = (szene['gang'] as Map?)?.cast<String, Object?>() ?? const {};
    takt = gang.zahl('takt', 0.56).clamp(0.28, 1.2);
    schrittweite = gang.zahl('schrittweite', 0.75).clamp(0.4, 1.4);
    stock = gang.ja('stock');
    hinkt = gang.ja('hinkt');
    unterwegs = {for (final u in szene.liste('unterwegs')) u.ganz('bei'): (klang: u.text('klang'), text: u.text('text'))};
    ohr = raeume[szene.text('hoerer')]?.feld.center ?? haus.center;
    spur = [if (weg.isNotEmpty) weg.first];
    frage = SchlussFrage(szene);
    band = stuecke(weg);
  }

  final Map<String, Object?> szene;
  late final Map<String, Hausraum> raeume;
  late final List<Hausdurchgang> durchgaenge;

  /// Der wahre Weg, Raum für Raum.
  late final List<String> weg;
  late final double takt, schrittweite;

  /// Er geht am Stock, oder er zieht ein Bein nach.
  late final bool stock, hinkt;
  late final Map<int, ({String klang, String text})> unterwegs;

  /// Wo man liegt und zuhört.
  late final Offset ohr;
  late final SchlussFrage frage;

  /// Was auf dem Weg zu hören war.
  late final List<Hoerstueck> band;

  late final Rect haus = raeume.values.map((r) => r.feld).reduce((a, b) => a.expandToInclude(b));

  SchrittePhase phase = SchrittePhase.hoeren;

  /// Was man bisher nachgezeichnet hat; beginnt immer am richtigen Ort.
  late List<String> spur;

  /// So viele Räume davon stehen schon fest.
  int fest = 1;
  int fehler = 0, tipps = 0;

  /// Welche Stücke man schon gehört hat.
  final Set<int> gehoert = {};

  bool get voll => spur.length == weg.length;

  Hausdurchgang? zwischen(String a, String b) => durchgaenge.where((d) => d.verbindet(a, b)).firstOrNull;

  /// Räume, in die man von hier aus kommt.
  List<String> get nachbarn => voll ? const [] : [for (final d in durchgaenge) if (d.von == spur.last || d.nach == spur.last) d.andere(spur.last)];

  void hoere(int i) {
    if (gehoert.add(i)) notifyListeners();
  }

  /// Weiter in den Raum [id]. Wahr, wenn dorthin ein Weg führt.
  bool gehe(String id) {
    if (phase != SchrittePhase.hoeren || !nachbarn.contains(id)) return false;
    spur.add(id);
    notifyListeners();
    return true;
  }

  /// Nimmt den letzten Raum zurück, höchstens bis dahin, wo es feststeht.
  bool zurueck() {
    if (phase != SchrittePhase.hoeren || spur.length <= fest) return false;
    spur.removeLast();
    notifyListeners();
    return true;
  }

  /// Vergleicht die Spur mit dem Gehörten. `null`, wenn sie stimmt, sonst die
  /// erste Stelle, an der es anders klang; bis dahin steht die Spur danach fest.
  int? pruefe() {
    final n = List.generate(weg.length, (i) => i).where((i) => i >= spur.length || spur[i] != weg[i]).firstOrNull;
    if (n == null) {
      fest = weg.length;
      phase = frage.gestellt ? SchrittePhase.frage : SchrittePhase.geschafft;
    } else {
      fehler++;
      fest = math.max(fest, n);
      spur = spur.sublist(0, n);
    }
    notifyListeners();
    return n;
  }

  /// Zeigt den nächsten richtigen Raum.
  void tipp() {
    tipps++;
    if (phase == SchrittePhase.frage) {
      frage.tipp();
    } else {
      final n = List.generate(weg.length, (i) => i).where((i) => i >= spur.length || spur[i] != weg[i]).firstOrNull ?? weg.length - 1;
      spur = weg.sublist(0, math.min(n + 1, weg.length));
      fest = math.max(fest, spur.length);
      if (spur.length == weg.length) phase = frage.gestellt ? SchrittePhase.frage : SchrittePhase.geschafft;
    }
    notifyListeners();
  }

  void waehle(int i) {
    frage.waehle(i);
    notifyListeners();
  }

  bool schliesse() {
    final gut = frage.lege();
    if (gut) phase = SchrittePhase.geschafft;
    notifyListeners();
    return gut;
  }

  HandgriffErgebnis get ergebnis {
    final alle = tipps + frage.fehler + fehler, da = phase == SchrittePhase.geschafft;
    return HandgriffErgebnis(geschafft: da, guete: !da ? 0 : (alle == 0 ? 3 : (alle < 3 ? 2 : 1)), gefunden: {if (da && szene.text('id').isNotEmpty) szene.text('id')});
  }

  // --- Vom Weg zum Klang ---------------------------------------------------------------

  /// Die Punkte, an denen man in Raum [i] von [pfad] vorbeikommt.
  List<Offset> strecke(List<String> pfad, int i) {
    final raum = raeume[pfad[i]]!, davor = i > 0 ? zwischen(pfad[i - 1], pfad[i]) : null, danach = i + 1 < pfad.length ? zwischen(pfad[i], pfad[i + 1]) : null;
    // Durch dieselbe Tür zurück geht nur, wer im Raum war; auch wer etwas tut, geht bis zur Mitte.
    final mitte = davor == null || danach == null || identical(davor, danach) || unterwegs.containsKey(i);
    return [?davor?.seite(raum.id), if (mitte) raum.feld.center, ?danach?.seite(raum.id)];
  }

  static double _laenge(List<Offset> p) => [for (var i = 1; i < p.length; i++) (p[i] - p[i - 1]).distance].fold(0, (a, b) => a + b);

  int _schritte(List<Offset> p) => math.max(2, (_laenge(p) / schrittweite).round());

  Seite _seite(Offset o) => switch ((o.dx - ohr.dx) / haus.width) { < -0.14 => Seite.links, > 0.14 => Seite.rechts, _ => Seite.mitte };

  /// Beschreibt [pfad] so, wie man ihn hört.
  List<Hoerstueck> stuecke(List<String> pfad) => [
        for (var i = 0; i < pfad.length; i++)
          () {
            final p = strecke(pfad, i), raum = raeume[pfad[i]]!, d = i + 1 < pfad.length ? zwischen(pfad[i], pfad[i + 1]) : null, m = _mitte(p);
            return Hoerstueck(
              raum: raum.id,
              boden: raum.boden,
              schritte: _schritte(p),
              seite: _seite(m),
              nah: (m - ohr).distance < haus.longestSide * 0.36,
              durch: d?.art,
              stufen: d?.art == Durchgang.treppe ? d!.stufen : 0,
              klang: unterwegs[i]?.klang ?? '',
              text: unterwegs[i]?.text ?? '',
            );
          }(),
      ];

  static Offset _mitte(List<Offset> p) => p.length == 1 ? p.first : auf(p, 0.5);

  /// Punkt nach dem Anteil [t] der Strecke [p].
  static Offset auf(List<Offset> p, double t) {
    var rest = _laenge(p) * t.clamp(0.0, 1.0);
    for (var i = 1; i < p.length; i++) {
      final l = (p[i] - p[i - 1]).distance;
      if (rest <= l && l > 0) return Offset.lerp(p[i - 1], p[i], rest / l)!;
      rest -= l;
    }
    return p.last;
  }

  /// Alle Laute von [pfad] mit ihrer Zeit. Wer näher kommt, wird lauter, und wer
  /// links geht, klingt links. [mitGeraeusch]: auch, was unterwegs geschah.
  List<Gehlaut> laute(List<String> pfad, {bool mitGeraeusch = true}) {
    final aus = <Gehlaut>[], weit = haus.longestSide;
    var t = 0.35;
    void laut(String klang, Offset o, int stueck, double staerke, [double hoehe = 1]) {
      final nah = 1 - (o - ohr).distance / (weit * 1.15);
      aus.add((zeit: t, klang: klang, laut: staerke * (0.22 + 0.78 * nah.clamp(0.0, 1.0)), lage: ((o.dx - ohr.dx) / (haus.width * 0.55)).clamp(-0.85, 0.85), tonhoehe: hoehe, stueck: stueck, ort: o));
    }

    void gehe(Offset Function(double t) ort, int n, String klang, int stueck) {
      for (var k = 0; k < n; k++) {
        final o = ort((k + 0.5) / n), schwer = hinkt && k.isOdd;
        laut(klang, o, stueck, schwer ? 0.62 : 1, schwer ? 0.93 : 1);
        // Der Stock setzt mit jedem zweiten Schritt auf, kurz vor dem Fuß.
        if (stock && k.isEven) {
          t += takt * 0.16;
          laut('stock', o, stueck, 0.7);
          t -= takt * 0.16;
        }
        t += takt * (hinkt ? (k.isEven ? 1.28 : 0.8) : 1);
      }
    }

    for (var i = 0; i < pfad.length; i++) {
      final raum = raeume[pfad[i]]!, p = strecke(pfad, i), n = _schritte(p), was = mitGeraeusch ? unterwegs[i] : null, klang = 'schritt_${raum.boden.name}';
      if (was != null && p.length > 1) {
        // Bis zur Mitte, dort geschieht es, dann weiter.
        final hin = i == 0 ? 0 : (i == pfad.length - 1 ? n : n ~/ 2);
        gehe((x) => auf(p, x * hin / n), hin, klang, i);
        t += 0.35;
        laut(was.klang, raum.feld.center, i, 1);
        t += 1.7;
        gehe((x) => auf(p, (hin + x * (n - hin)) / n), n - hin, klang, i);
      } else {
        gehe((x) => auf(p, x), n, klang, i);
        if (was != null) laut(was.klang, raum.feld.center, i, 1);
      }
      final d = i + 1 < pfad.length ? zwischen(pfad[i], pfad[i + 1]) : null;
      if (d == null) continue;
      if (d.art == Durchgang.treppe) {
        t += 0.1;
        final a = d.seite(pfad[i]), b = d.seite(pfad[i + 1]);
        gehe((x) => Offset.lerp(a, b, x)!, d.stufen, 'stufe', i);
      } else if (d.art.klang case final klang?) {
        t += 0.12;
        laut(klang, d.seite(pfad[i]), i, 1);
        t += d.art == Durchgang.gitter ? 1.35 : d.art == Durchgang.schwelle ? 0.6 : 1.0;
      }
      t += 0.12;
    }
    return aus;
  }

  /// Alle Wege, die genauso klingen wie der wahre. Mehr als einer, und das
  /// Rätsel wäre nicht fair.
  List<List<String>> gleiche() {
    final aus = <List<String>>[];
    void weiter(List<String> pfad) {
      // Der vorletzte Raum steht fest, sobald man weiß, durch welche Tür es hinausging.
      final n = pfad.length;
      if (n > 1 && !band[n - 2].klingtWie(stuecke(pfad)[n - 2])) return;
      if (n == weg.length) {
        if (stuecke(pfad).last.klingtWie(band.last)) aus.add(pfad);
        return;
      }
      for (final d in durchgaenge) {
        if (d.von == pfad.last || d.nach == pfad.last) weiter([...pfad, d.andere(pfad.last)]);
      }
    }

    weiter([weg.first]);
    return aus;
  }
}
