import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../elstern/beute.dart' show Beutebild;
import '../elstern/halle.dart' show maleElster;
import '../elstern/vorrat.dart' show Elsternvorrat;
import '../elstern/karte.dart';
import '../elstern/teile.dart' show Bahn;
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import '../ui/widgets/portrait.dart';
import 'flucht.dart';
import 'vorrat.dart';

const figurfarben = [Color(0xFF2F6FC4), Color(0xFFC8402E), Color(0xFFC98A1E), Color(0xFF3E8C5F), Color(0xFF7B55B5), Color(0xFF1F8E95)];
const figuricons = [Icons.train_rounded, Icons.do_not_disturb_on_rounded, Icons.sms_rounded, Icons.pets_rounded, Icons.visibility_rounded, Icons.newspaper_rounded];

/// Eine Spielfigur mit Gesicht, die mit der Spitze auf ihrer Stadt steht.
class Figurkopf extends StatelessWidget {
  const Figurkopf(this.wer, {super.key, this.groesse = 46, this.fertig = false, this.aktiv = false, this.spitze = true});
  final Eisenbahner wer;
  final double groesse;
  final bool fertig, aktiv, spitze;

  @override
  Widget build(BuildContext context) {
    final f = figurfarben[wer.art.index], g = groesse;
    final kopf = Container(
      width: g,
      height: g,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(shape: BoxShape.circle, color: Color.lerp(f, Colors.white, 0.55)),
      foregroundDecoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: aktiv ? Bahn.gold : f, width: g * 0.085)),
      child: MPortrait(look: wer.look, groesse: g, rahmen: false, kreis: true, stimmung: PortraitStimmung.freundlich),
    );
    return SizedBox(
      width: g,
      height: spitze ? g * 1.24 : g,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (spitze) Positioned.fill(child: CustomPaint(painter: _Nadel(aktiv ? Bahn.gold : f))),
          AlsBild(rand: 2, feinheit: spitze ? 1.6 : 1, child: Opacity(opacity: fertig ? 0.72 : 1, child: kopf)),
          Positioned(
            right: -g * 0.12,
            top: g * 0.6,
            child: Container(
              width: g * 0.44,
              height: g * 0.44,
              decoration: BoxDecoration(color: fertig ? Bahn.gruen : f, shape: BoxShape.circle, border: Border.all(color: Bahn.papier, width: g * 0.04)),
              child: Icon(fertig ? Icons.check_rounded : figuricons[wer.art.index], color: Bahn.papier, size: g * 0.28),
            ),
          ),
        ],
      ),
    );
  }
}

class _Nadel extends CustomPainter {
  const _Nadel(this.farbe);
  final Color farbe;

  @override
  void paint(Canvas c, Size s) {
    final m = s.width / 2;
    c
      ..drawOval(Rect.fromCenter(center: Offset(m, s.height), width: m * 0.9, height: m * 0.34), Paint()..color = const Color(0x55000000))
      ..drawPath(Path()..moveTo(m * 0.45, s.width * 0.86)..lineTo(m, s.height)..lineTo(m * 1.55, s.width * 0.86)..close(), Paint()..color = farbe);
  }

  @override
  bool shouldRepaint(_Nadel alt) => alt.farbe != farbe;
}

/// Der Vogel aus der Schachtel.
class Elsterfigur extends StatelessWidget {
  const Elsterfigur({super.key, this.groesse = 60});
  final double groesse;

  @override
  Widget build(BuildContext context) => SizedBox(width: groesse, height: groesse, child: const CustomPaint(painter: _Vogel()));
}

class _Vogel extends CustomPainter {
  const _Vogel();

  @override
  void paint(Canvas c, Size s) {
    final m = s.width / 150;
    c
      ..drawOval(Rect.fromCenter(center: Offset(s.width * 0.62, s.height * 0.97), width: 54 * m, height: 13 * m), Paint()..color = const Color(0x66000000))
      ..drawPath(Path()..addOval(Rect.fromCenter(center: Offset(s.width * 0.62, s.height * 0.93), width: 46 * m, height: 15 * m)), Paint()..color = Bahn.gold)
      ..save()
      ..translate(s.width * 0.62, s.height * 0.92)
      ..scale(m * 1.18);
    maleElster(c);
    c.restore();
  }

  @override
  bool shouldRepaint(_Vogel alt) => false;
}

const tagmeer = Color(0xFF8DBFC4), nachtmeer = Color(0xFF354872);

/// Wohin jemand von der Polizei überlegt zu fahren, und über welche Stadt.
typedef Reiseplan = ({String stadt, String ueber});

/// Was das Brett zeigen soll. Was nur eine Seite wissen darf, steht hier nur drin, wenn sie auch zusieht.
class Brettlage {
  const Brettlage({
    this.nacht = false,
    this.elster,
    this.weg = const [],
    this.nah = const {},
    this.fern = const {},
    this.frei = const {},
    this.wahl,
    this.ueber,
    this.linien = const {},
    this.linie,
    this.ahnung = const {},
    this.aktiv,
    this.spuren = true,
    this.feder,
    this.plaene = const {},
  });
  final bool nacht;

  /// Wo die Elster steht, und wo sie seit dem Anfang war.
  final String? elster, feder;
  final List<Tat> weg;

  /// Wohin man mit einer Strecke, mit zweien und ganz ohne Zug kommt.
  final Set<String> nah, fern, frei;
  final String? wahl, ueber;

  /// Strecken, die man antippen kann.
  final Set<(String, String)> linien;
  final (String, String)? linie;
  final Map<String, double> ahnung;

  /// Diese Figur ist gerade dran.
  final int? aktiv;
  final bool spuren;

  /// Wohin die Polizei gerade überlegt zu fahren, je Figur, mit der Stadt dazwischen. Gilt noch nicht.
  final Map<int, Reiseplan> plaene;
}

/// Die große Karte als Spielbrett: Figuren, Spuren, Stücke und alles, was man antippen kann.
class Brett extends StatefulWidget {
  const Brett({super.key, required this.vorrat, required this.t, required this.lage, this.blick = const {}, this.onStadt, this.onLinie, this.unten = 8, this.steht, this.film = false, this.still = false});
  final Fluchtvorrat vorrat;
  final Flucht t;
  final Brettlage lage;

  /// Diese Städte sollen zu sehen sein. Ändern sie sich, fährt die Karte dorthin; leer heißt ganz Europa.
  final Set<String> blick;
  final ValueChanged<String>? onStadt;
  final ValueChanged<(String, String)>? onLinie;
  final double unten;

  /// Andere Plätze als jetzt gerade, für den Rückblick.
  final List<String>? steht;

  /// Der Rückblick zeigt keine offenen Stücke, dafür jede Nacht als Fähnchen.
  final bool film;

  /// Für den großen Bildschirm: ganz Europa auf einen Blick, nichts zum Antippen.
  final bool still;

  @override
  State<Brett> createState() => _BrettState();
}

class _BrettState extends State<Brett> {
  final _fenster = GlobalKey<KartenfensterState>();

  Offset _ort(String s) {
    final x = widget.vorrat.europa.staedte[s]!;
    return Offset(x.x, x.y);
  }

  Rect? get _blick {
    if (widget.blick.isEmpty) return null;
    var r = Rect.fromCircle(center: _ort(widget.blick.first), radius: 60);
    for (final s in widget.blick) {
      r = r.expandToInclude(Rect.fromCircle(center: _ort(s).translate(0, -14), radius: 60));
    }
    final breit = math.max(r.width, 300.0), hoch = math.max(r.height, 260.0);
    return Rect.fromCenter(center: r.center, width: breit, height: hoch);
  }

  @override
  void didUpdateWidget(Brett alt) {
    super.didUpdateWidget(alt);
    if (alt.blick.length != widget.blick.length || !alt.blick.containsAll(widget.blick)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _fenster.currentState?.zeige(_blick));
    } else if (widget.lage.wahl case final s? when s != alt.lage.wahl) {
      // Die Leiste unten wird mit der Wahl oft höher: erst danach nachsehen, ob die Stadt noch zu sehen ist.
      WidgetsBinding.instance.addPostFrameCallback((_) => _fenster.currentState?.sichtbar(_ort(s)));
    }
  }

  void _tippe(Offset p, double mal) {
    final l = widget.lage;
    String? nah;
    var weite = 34 / mal;
    for (final s in {...l.nah, ...l.fern, ...l.frei}) {
      final d = (_ort(s) - p).distance;
      if (d < weite) {
        weite = d;
        nah = s;
      }
    }
    if (nah != null) return widget.onStadt?.call(nah);
    (String, String)? linie;
    for (final s in l.linien) {
      final d = ((_ort(s.$1) + _ort(s.$2)) / 2 - p).distance;
      if (d < weite) {
        weite = d;
        linie = s;
      }
    }
    if (linie != null) widget.onLinie?.call(linie);
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.lage, t = widget.t, v = widget.vorrat, ruhig = MediaQuery.disableAnimationsOf(context), steht = widget.steht ?? t.steht;
    final knoepfe = {for (final s in l.fern) s: 2, for (final s in l.nah) s: 1, for (final s in l.frei) s: 0};
    return Kartenfenster(
      key: _fenster,
      blick: _blick,
      kennung: 'vogel-karte',
      rund: 0,
      unten: widget.unten,
      still: widget.still,
      weitester: widget.still ? 0.01 : 0,
      meer: widget.still && l.nacht ? nachtmeer : tagmeer,
      onTipp: widget.still ? null : _tippe,
      children: [
        AlsBild(feinheit: 1.5, child: CustomPaint(isComplex: true, painter: Kartenmaler(v.europa))),
        IgnorePointer(
          child: AnimatedOpacity(
            opacity: l.nacht ? 1 : 0,
            duration: Duration(milliseconds: ruhig ? 0 : 700),
            child: AlsBild(child: CustomPaint(painter: _Nacht(v.europa))),
          ),
        ),
        if (widget.still) IgnorePointer(child: CustomPaint(painter: _Dunst(l.nacht ? nachtmeer : tagmeer))),
        IgnorePointer(child: CustomPaint(painter: _Lage(v, t, l, film: widget.film))),
        if (!widget.film) for (final s in t.offeneZiele)
          Positioned(
            key: ValueKey('ziel-$s'),
            left: _ort(s).dx + 8,
            top: _ort(s).dy - 40,
            child: IgnorePointer(child: _Stueck(v.europa.staedte[s]!.beute.was)),
          ),
        for (final MapEntry(key: s, value: weit) in knoepfe.entries)
          Positioned(
            key: ValueKey('knopf-$s'),
            left: _ort(s).dx - 22,
            top: _ort(s).dy - 22,
            child: Semantics(
              button: true,
              selected: l.wahl == s,
              label: v.stadt(s),
              child: MTipp(key: ValueKey('vogel-stadt-$s'), onTap: () => widget.onStadt?.call(s), child: _Ring(weit: weit, gewaehlt: l.wahl == s)),
            ),
          ),
        for (final s in l.linien)
          Positioned(
            key: ValueKey('linie-${s.$1}-${s.$2}'),
            left: (_ort(s.$1).dx + _ort(s.$2).dx) / 2 - 14,
            top: (_ort(s.$1).dy + _ort(s.$2).dy) / 2 - 14,
            child: Semantics(
              button: true,
              selected: l.linie == s,
              label: '${v.stadt(s.$1)}, ${v.stadt(s.$2)}',
              child: MTipp(key: ValueKey('vogel-linie-${s.$1}-${s.$2}'), onTap: () => widget.onLinie?.call(s), child: _Schrankenknopf(gewaehlt: l.linie == s)),
            ),
          ),
        for (final (i, s) in steht.indexed)
          AnimatedPositioned(
            key: ValueKey('figur-$i'),
            duration: Duration(milliseconds: ruhig ? 0 : 520),
            curve: Curves.easeInOutCubic,
            left: _ort(s).dx - 26 + _neben(steht, i),
            top: _ort(s).dy - 68,
            child: IgnorePointer(child: Figurkopf(v.figuren[t.plan.figuren[i]], groesse: 52, aktiv: l.aktiv == i, fertig: widget.steht == null && t.phase == Fluchtphase.polizei && t.gefahren.contains(i))),
          ),
        if (l.elster case final e?)
          AnimatedPositioned(
            key: const ValueKey('vogel'),
            duration: Duration(milliseconds: ruhig ? 0 : 520),
            curve: Curves.easeInOutCubic,
            left: _ort(e).dx - 48,
            top: _ort(e).dy - 70,
            child: const IgnorePointer(child: AlsBild(feinheit: 1.6, child: Elsterfigur(groesse: 76))),
          ),
      ],
    );
  }

  /// Stehen mehrere in derselben Stadt, rücken sie zusammen.
  double _neben(List<String> steht, int i) {
    final hier = [for (var k = 0; k < steht.length; k++) if (steht[k] == steht[i]) k];
    return hier.length == 1 ? 0 : (hier.indexOf(i) - (hier.length - 1) / 2) * 34;
  }
}

/// Ein Stück, das noch im Museum steht.
class _Stueck extends StatelessWidget {
  const _Stueck(this.was);
  final String was;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    tween: Tween(begin: MediaQuery.disableAnimationsOf(context) ? 1.0 : 0.0, end: 1.0),
    duration: const Duration(milliseconds: 500),
    curve: Curves.easeOutBack,
    builder: (context, x, kind) => Transform.scale(scale: x, alignment: Alignment.bottomLeft, child: kind),
    child: AlsBild(
      rand: 3,
      feinheit: 1.6,
      child: Container(
        width: 34,
        height: 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: const Color(0xFFFFF3C9), shape: BoxShape.circle, border: Border.all(color: Bahn.gold, width: 3), boxShadow: const [BoxShadow(color: Color(0x66000000), offset: Offset(0, 1.5), blurRadius: 1)]),
        child: Beutebild(was, groesse: 22),
      ),
    ),
  );
}

/// Der Ring um eine Stadt, in die man fahren kann.
class _Ring extends StatelessWidget {
  const _Ring({required this.weit, required this.gewaehlt});
  final int weit;
  final bool gewaehlt;

  @override
  Widget build(BuildContext context) {
    final f = weit == 2 ? const Color(0xFFB9C8FF) : const Color(0xFFFFF3C9);
    // Nicht größer als der Ring selbst: Was daneben geht, bekommt die nächste Stadt ([_BrettState._tippe]).
    return SizedBox.square(
      dimension: 44,
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: gewaehlt ? 44 : 32,
          height: gewaehlt ? 44 : 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: gewaehlt ? Bahn.gold.withValues(alpha: 0.35) : f.withValues(alpha: 0.28),
            border: Border.all(color: gewaehlt ? Bahn.gold : f, width: gewaehlt ? 6 : 4),
            boxShadow: const [BoxShadow(color: Color(0x88101530), blurRadius: 0, spreadRadius: 1.6)],
          ),
          child: weit == 2 && !gewaehlt ? const Icon(Icons.nightlight_round, size: 16, color: Color(0xFF1F2B66)) : null,
        ),
      ),
    );
  }
}

class _Schrankenknopf extends StatelessWidget {
  const _Schrankenknopf({required this.gewaehlt});
  final bool gewaehlt;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 28,
    child: OverflowBox(
      maxWidth: 40,
      maxHeight: 40,
      child: Container(
        width: gewaehlt ? 36 : 24,
        height: gewaehlt ? 36 : 24,
        decoration: BoxDecoration(color: gewaehlt ? Bahn.rot : Bahn.papier, shape: BoxShape.circle, border: Border.all(color: gewaehlt ? Bahn.gold : Bahn.rot, width: 4)),
      ),
    ),
  );
}

/// Auf der großen Bühne hört die Karte oben und unten nicht einfach auf, sie verliert sich im Dunst.
class _Dunst extends CustomPainter {
  const _Dunst(this.farbe);
  final Color farbe;

  @override
  void paint(Canvas c, Size s) {
    const tief = 56.0;
    final leer = farbe.withValues(alpha: 0);
    for (final (feld, von, bis) in [(Rect.fromLTWH(-40, -40, s.width + 80, tief + 40), Offset.zero, const Offset(0, tief)), (Rect.fromLTWH(-40, s.height - tief, s.width + 80, tief + 40), Offset(0, s.height), Offset(0, s.height - tief))]) {
      c.drawRect(feld, Paint()..shader = ui.Gradient.linear(von, bis, [farbe, leer]));
    }
  }

  @override
  bool shouldRepaint(_Dunst alt) => alt.farbe != farbe;
}

/// Europa bei Nacht: blaues Dunkel und in jeder Stadt ein paar Lichter.
class _Nacht extends CustomPainter {
  const _Nacht(this.europa);
  final Elsternvorrat europa;

  @override
  void paint(Canvas c, Size s) {
    c.drawRect((Offset.zero & s).inflate(40), Paint()..color = const Color(0xB3101B45));
    final schein = Paint()..color = const Color(0x38FFD98A), z = math.Random(3), gleis = Paint()..strokeWidth = 2..color = const Color(0x4DB9C8FF);
    Offset ort(String id) => Offset(europa.staedte[id]!.x, europa.staedte[id]!.y);
    for (final (a, b, schiff) in europa.netz.strecken) {
      if (!schiff) c.drawLine(ort(a), ort(b), gleis);
    }
    for (final s in europa.staedte.values) {
      final p = Offset(s.x, s.y);
      c
        ..drawCircle(p, 26, schein)
        ..drawCircle(p, 15, schein)
        ..drawCircle(p, 6.5, Paint()..color = const Color(0xFFFFE3A0));
      for (var i = 0; i < 5; i++) {
        c.drawCircle(p + Offset.fromDirection(z.nextDouble() * 6.3, 10 + z.nextDouble() * 9), 1.3, Paint()..color = const Color(0xFFFFE9B8));
      }
    }
    Kartenmaler.beschrifte(c, europa, schrift: const Color(0xFFFFF1CF), rand: const Color(0xF0101B45));
  }

  @override
  bool shouldRepaint(_Nacht alt) => false;
}

/// Spuren, Sperren, Ahnungen und der eigene Weg.
class _Lage extends CustomPainter {
  _Lage(this.v, this.t, this.l, {this.film = false}) : _stand = (t.schritt, t.gefahren.length, t.gekonnt.length, t.tage.fold(0, (n, m) => n + m.auskuenfte.length));
  final Fluchtvorrat v;
  final Flucht t;
  final Brettlage l;
  final bool film;
  final Object _stand;

  Offset _ort(String s) {
    final x = v.europa.staedte[s]!;
    return Offset(x.x, x.y);
  }

  static void _zahl(Canvas c, String text, Offset m, Color f, {double groesse = 15}) {
    final p = TextPainter(text: TextSpan(text: text, style: MRohSchrift.titel.copyWith(fontSize: groesse, height: 1, color: f)), textDirection: TextDirection.ltr)..layout();
    p.paint(c, m - Offset(p.width / 2, p.height / 2));
  }

  @override
  void paint(Canvas c, Size s) {
    // Wo sie sein könnte
    if (l.ahnung.isNotEmpty) {
      final meist = l.ahnung.values.reduce(math.max);
      for (final MapEntry(key: o, value: p) in l.ahnung.entries) {
        if (p < 0.004) continue;
        final stark = (p / meist).clamp(0.0, 1.0);
        c
          ..drawCircle(_ort(o), 17 + 9 * stark, Paint()..color = const Color(0xFF7A3FB0).withValues(alpha: 0.16 + 0.34 * stark))
          ..drawCircle(_ort(o), 17 + 9 * stark, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.4..color = const Color(0xFF5C2A8F).withValues(alpha: 0.4 + 0.5 * stark));
      }
    }
    _wetter(c);
    if (l.spuren) _spuren(c);
    _plaene(c);
    _weg(c);
    if (l.ueber case final u? when l.wahl != null) {
      final weg = Path()..moveTo(_ort(l.elster!).dx, _ort(l.elster!).dy)..lineTo(_ort(u).dx, _ort(u).dy)..lineTo(_ort(l.wahl!).dx, _ort(l.wahl!).dy);
      c.drawPath(weg, Paint()..style = PaintingStyle.stroke..strokeWidth = 5..strokeJoin = StrokeJoin.round..color = const Color(0xAAB9C8FF));
    }
    if (l.feder case final f?) _feder(c, _ort(f).translate(0, -16), 1.2);
  }

  void _wetter(Canvas c) {
    if (t.phase == Fluchtphase.ende) return;
    for (final (a, b) in t.schneeIn(t.nacht)) {
      final p = _ort(a), q = _ort(b), m = (p + q) / 2, r = (q - p) / (q - p).distance;
      c.drawLine(p + r * 9, q - r * 9, Paint()..strokeWidth = 7..strokeCap = StrokeCap.round..color = const Color(0xE6F4F8FF));
      for (var i = 0; i < 3; i++) {
        final d = Offset.fromDirection(i * math.pi / 3, 7);
        c.drawLine(m - d, m + d, Paint()..strokeWidth = 2.2..strokeCap = StrokeCap.round..color = const Color(0xFF4A78B8));
      }
    }
    if (t.wetter == Wetter.sturm) {
      for (final (a, b, schiff) in t.netz.strecken) {
        if (!schiff) continue;
        final m = (_ort(a) + _ort(b)) / 2;
        final welle = Path()..moveTo(m.dx - 14, m.dy)..relativeQuadraticBezierTo(4, -9, 9, 0)..relativeQuadraticBezierTo(4, 7, 9, 0)..relativeQuadraticBezierTo(4, -9, 9, 0);
        c
          ..drawPath(welle, Paint()..style = PaintingStyle.stroke..strokeWidth = 8..strokeCap = StrokeCap.round..color = const Color(0xCC22406B))
          ..drawPath(welle, Paint()..style = PaintingStyle.stroke..strokeWidth = 3..strokeCap = StrokeCap.round..color = const Color(0xFFFFFFFF));
      }
    }
    for (final (a, b) in t.schranken) {
      final p = _ort(a), q = _ort(b), m = (p + q) / 2, n = Offset(-(q - p).dy, (q - p).dx) / (q - p).distance;
      for (var i = -2; i <= 2; i++) {
        c.drawLine(m + n * (i * 6.0 - 3), m + n * (i * 6.0 + 3), Paint()..strokeWidth = 8..color = i.isEven ? Bahn.rot : const Color(0xFFFFFFFF));
      }
    }
  }

  /// Was die Polizei herausbekommen hat: je Stadt die Nacht, in der sie dort war, oder ein kleiner Haken für „nie“.
  void _spuren(Canvas c) {
    final war = <String, (int, bool)>{}, nie = <String>{};
    for (final m in t.tage) {
      for (final d in m.diebstahl) {
        war[d] = (m.nacht, true);
      }
      for (final a in m.auskuenfte) {
        if (a.art != Fragart.umhoeren && a.art != Fragart.telegramm) continue;
        if (a.vor case final n?) {
          if (!(war[a.stadt]?.$2 ?? false) || war[a.stadt]!.$1 < m.nacht - n) war[a.stadt] = (m.nacht - n, war[a.stadt]?.$1 == m.nacht - n && war[a.stadt]!.$2);
          nie.remove(a.stadt);
        } else {
          if (!war.containsKey(a.stadt)) nie.add(a.stadt);
        }
      }
      if (m.fast case final f?) war[f] = (m.nacht, false);
    }
    for (final s in nie) {
      final p = _ort(s).translate(-13, 9);
      c
        ..drawCircle(p, 7.5, Paint()..color = const Color(0xFF6B7280))
        ..drawPath(Path()..moveTo(p.dx - 3, p.dy - 3)..lineTo(p.dx + 3, p.dy + 3)..moveTo(p.dx + 3, p.dy - 3)..lineTo(p.dx - 3, p.dy + 3), Paint()..style = PaintingStyle.stroke..strokeWidth = 2.2..strokeCap = StrokeCap.round..color = const Color(0xFFFFFFFF));
    }
    for (final MapEntry(key: s, value: (nacht, dieb)) in war.entries) {
      final p = _ort(s), alt = ((t.nacht - nacht) / 8).clamp(0.0, 0.6);
      _fahne(c, p, nacht, Color.lerp(dieb ? Bahn.rot : Bahn.tinte, const Color(0xFF9A948A), alt)!);
    }
  }

  /// Wohin es gehen könnte: eine gestrichelte Linie in der Farbe der Figur und ein Ring am Ziel.
  void _plaene(Canvas c) {
    for (final MapEntry(key: f, value: (:stadt, :ueber)) in l.plaene.entries) {
      if (t.phase != Fluchtphase.polizei || f >= t.steht.length || t.gefahren.contains(f)) continue;
      final farbe = figurfarben[t.plan.figuren[f]], ziel = _ort(stadt), punkte = [_ort(t.steht[f]), if (ueber.isNotEmpty) _ort(ueber), ziel];
      for (final (breit, tinte) in [(9.0, Bahn.papier), (5.5, farbe)]) {
        final p = Paint()..strokeWidth = breit..strokeCap = StrokeCap.round..color = tinte;
        for (var k = 0; k + 1 < punkte.length; k++) {
          final lang = (punkte[k + 1] - punkte[k]).distance;
          if (lang < 1) continue;
          final r = (punkte[k + 1] - punkte[k]) / lang;
          for (var d = 12.0; d < lang - 12; d += 19) {
            c.drawLine(punkte[k] + r * d, punkte[k] + r * math.min(d + 8, lang - 12), p);
          }
        }
        c.drawCircle(ziel, 20, Paint()..style = PaintingStyle.stroke..strokeWidth = breit..color = tinte);
      }
    }
  }

  void _fahne(Canvas c, Offset p, int nacht, Color grund) {
    final fahne = RRect.fromRectAndRadius(Rect.fromLTWH(p.dx - 33, p.dy + 4, 26, 21), const Radius.circular(4));
    c
      ..drawRRect(fahne.shift(const Offset(1, 2)), Paint()..color = const Color(0x55000000))
      ..drawRRect(fahne, Paint()..color = grund)
      ..drawRRect(fahne, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.6..color = Bahn.papier);
    _zahl(c, '$nacht', fahne.center, Bahn.papier, groesse: 17);
  }

  void _weg(Canvas c) {
    if (film) {
      for (final x in l.weg) {
        _fahne(c, _ort(x.ort), x.nacht, x.beute == x.ort ? Bahn.rot : Bahn.tinte);
        if (x.beute case final b? when b != x.ort) _fahne(c, _ort(b), x.nacht, Bahn.rot);
      }
    }
    if (l.weg.length < 2) return;
    for (var i = 1; i < l.weg.length; i++) {
      final a = _ort(l.weg[i - 1].ort), b = _ort(l.weg[i].ort);
      final punkte = [a, if (l.weg[i].ueber case final u?) _ort(u), b];
      for (var k = 0; k + 1 < punkte.length; k++) {
        final p = punkte[k], q = punkte[k + 1], lang = (q - p).distance;
        if (lang < 1) continue;
        final r = (q - p) / lang;
        for (var d = 10.0; d < lang - 6; d += 12) {
          c
            ..drawCircle(p + r * d, 4.4, Paint()..color = const Color(0xFFFFFFFF))
            ..drawCircle(p + r * d, 3, Paint()..color = const Color(0xFF14172A));
        }
      }
    }
  }

  static void _feder(Canvas c, Offset p, double m) {
    c
      ..save()
      ..translate(p.dx, p.dy)
      ..rotate(-0.6)
      ..scale(m)
      ..drawPath(Path()..moveTo(0, 14)..cubicTo(-9, 4, -7, -12, 0, -17)..cubicTo(7, -12, 9, 4, 0, 14)..close(), Paint()..color = const Color(0xFF14172A))
      ..drawPath(Path()..moveTo(0, 8)..cubicTo(3, 2, 3, -8, 0, -14)..close(), Paint()..color = const Color(0xFF3568B8))
      ..drawLine(const Offset(0, 20), const Offset(0, -12), Paint()..strokeWidth = 1.6..color = const Color(0xFFF7F3E8))
      ..restore();
  }

  @override
  bool shouldRepaint(_Lage alt) => alt._stand != _stand || alt.l != l;
}
