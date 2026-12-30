import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../handgriffe/bild/fundstuecke.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import 'vorrat.dart';

const Color _rot = Color(0xFFB3301F), _papier = Color(0xFFF8F2E4), _tinte = Color(0xFF2A211B);

String wochentagWort(L l, DateTime tag) => switch (tag.weekday) { 1 => l.kal_wt_1, 2 => l.kal_wt_2, 3 => l.kal_wt_3, 4 => l.kal_wt_4, 5 => l.kal_wt_5, 6 => l.kal_wt_6, _ => l.kal_wt_7 };

String monatWort(L l, DateTime tag) => switch (tag.month) {
  1 => l.kal_mon_1,
  2 => l.kal_mon_2,
  3 => l.kal_mon_3,
  4 => l.kal_mon_4,
  5 => l.kal_mon_5,
  6 => l.kal_mon_6,
  7 => l.kal_mon_7,
  8 => l.kal_mon_8,
  9 => l.kal_mon_9,
  10 => l.kal_mon_10,
  11 => l.kal_mon_11,
  _ => l.kal_mon_12,
};

/// Der Mond am Mittag des Tages: 0 ist Neumond, 0.5 Vollmond. Gerechnet ab dem Neumond vom 6. Januar 2000.
double mondphase(DateTime tag) {
  final tage = DateTime.utc(tag.year, tag.month, tag.day, 12).difference(DateTime.utc(2000, 1, 6, 18, 14)).inMinutes / 1440;
  return (tage / 29.530588853) % 1;
}

String mondWort(L l, DateTime tag) {
  final p = mondphase(tag);
  // Ein Tag ist etwa ein Dreißigstel: Neu- und Vollmond stehen nur an ihrem Tag auf dem Blatt.
  if (p < 0.017 || p > 0.983) return l.kal_mond_neu;
  if ((p - 0.5).abs() < 0.017) return l.kal_mond_voll;
  return p < 0.5 ? l.kal_mond_zu : l.kal_mond_ab;
}

int tagImJahr(DateTime tag) => DateTime.utc(tag.year, tag.month, tag.day).difference(DateTime.utc(tag.year)).inDays + 1;
int tageImJahr(int jahr) => DateTime.utc(jahr + 1).difference(DateTime.utc(jahr)).inDays;

/// Die Vorderseite eines Blattes. Immer im selben Verhältnis (100 zu 128), Schrift wächst mit.
class Kalenderblatt extends StatelessWidget {
  const Kalenderblatt({super.key, required this.tag, required this.breite, this.spruch = (name: null, text: ''), this.morgen = false});

  final DateTime tag;
  final double breite;
  final Tagesspruch spruch;

  /// Das Blatt darunter ist erst morgen dran: Statt des Spruchs steht das da.
  final bool morgen;

  static double hoehe(double breite) => breite * 1.28;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), e = breite / 100, rot = roterTag(tag), farbe = rot ? _rot : _tinte;
    // Auf dem Handy ist das Blatt so schmal, dass Kleingedrucktes nicht mehr zu lesen wäre: Dann bleibt es weg.
    final winzig = breite < 270, klein = MDruckSchrift.leise.copyWith(fontSize: 4.6 * e, height: 1.15, color: _tinte);
    Widget zeile(String text, TextStyle stil) => FittedBox(fit: BoxFit.scaleDown, child: Text(text, maxLines: 1, style: stil));
    return MediaQuery.withNoTextScaling(
      child: SizedBox(
        width: breite,
        height: hoehe(breite),
        child: CustomPaint(
          painter: const _Blattpapier(),
          child: Padding(
            padding: EdgeInsets.fromLTRB(7 * e, 5 * e, 7 * e, 6 * e),
            child: Column(
              children: [
                Container(
                  height: 13 * e,
                  width: double.infinity,
                  color: rot ? _rot : _tinte,
                  alignment: Alignment.center,
                  padding: EdgeInsets.symmetric(horizontal: 4 * e),
                  child: zeile('${monatWort(l, tag)} ${tag.year}', MRohSchrift.titel.copyWith(fontSize: 9 * e, height: 1, letterSpacing: 1.1 * e * 0.4, color: _papier)),
                ),
                Expanded(
                  child: Row(
                    children: [
                      SizedBox(
                        width: 17 * e,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CustomPaint(size: Size.square((winzig ? 12 : 10) * e), painter: _Mond(mondphase(tag))),
                            if (!winzig) ...[SizedBox(height: 2 * e), FittedBox(fit: BoxFit.scaleDown, child: Text(mondWort(l, tag), textAlign: TextAlign.center, style: klein))],
                          ],
                        ),
                      ),
                      Expanded(
                        child: Center(
                          child: FittedBox(
                            child: Text('${tag.day}', maxLines: 1, style: MRohSchrift.titel.copyWith(fontSize: 62 * e, height: 1.06, letterSpacing: 0, color: farbe)),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 17 * e,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(l.kal_tag_nr, textAlign: TextAlign.center, style: klein.copyWith(fontSize: (winzig ? 6 : 4.6) * e)),
                            Text('${tagImJahr(tag)}', style: klein.copyWith(fontSize: 7 * e, fontWeight: FontWeight.w700)),
                            if (!winzig) FittedBox(fit: BoxFit.scaleDown, child: Text(l.kal_tag_noch(tageImJahr(tag.year) - tagImJahr(tag)), maxLines: 1, style: klein)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                zeile(wochentagWort(l, tag), MRohSchrift.titel.copyWith(fontSize: 13 * e, height: 1.05, letterSpacing: 0.5 * e, color: farbe)),
                SizedBox(height: 2.4 * e),
                Container(height: math.max(1, 0.5 * e), color: _tinte.withValues(alpha: 0.55)),
                SizedBox(
                  height: (winzig ? 26 : 21) * e,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (spruch.name case final name? when !morgen) zeile(name, MRohSchrift.titel.copyWith(fontSize: (winzig ? 7.4 : 6.2) * e, height: 1.25, letterSpacing: 0.2 * e, color: _rot)),
                      Flexible(
                        child: Text(
                          morgen ? l.kal_morgen : spruch.text,
                          textAlign: TextAlign.center,
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                          style: MDruckSchrift.text.copyWith(fontSize: (winzig ? 6.9 : 5.3) * e * (spruch.name == null || morgen ? 1 : 0.94), height: 1.18, fontStyle: FontStyle.italic, color: _tinte),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Papier mit gezackter Oberkante, wie nach der Lochreihe.
class _Blattpapier extends CustomPainter {
  const _Blattpapier();

  static Path umriss(Size s, {double zahn = 0.02}) {
    final z = s.width * zahn, n = (s.width / (z * 1.6)).round();
    final p = Path()..moveTo(0, z);
    for (var i = 0; i < n; i++) {
      p
        ..lineTo(s.width * (i + 0.5) / n, 0)
        ..lineTo(s.width * (i + 1) / n, z);
    }
    return p
      ..lineTo(s.width, s.height)
      ..lineTo(0, s.height)
      ..close();
  }

  @override
  void paint(Canvas c, Size s) {
    final p = umriss(s);
    c
      ..drawPath(p.shift(Offset(0, s.width * 0.008)), Paint()..color = const Color(0x40000000))
      ..drawPath(p, Paint()..color = _papier)
      ..drawRect(Offset(0, s.height * 0.86) & Size(s.width, s.height * 0.14), Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [_papier.withValues(alpha: 0), const Color(0xFFE9DEC6)]).createShader(Offset(0, s.height * 0.86) & Size(s.width, s.height * 0.14)));
  }

  @override
  bool shouldRepaint(_Blattpapier alt) => false;
}

class _Mond extends CustomPainter {
  const _Mond(this.phase);
  final double phase;

  @override
  void paint(Canvas c, Size s) {
    final m = s.center(Offset.zero), r = s.width * 0.46;
    c.drawCircle(m, r, Paint()..color = _tinte);
    // Beleuchtete Hälfte plus oder minus eine halbe Ellipse. Zunehmend leuchtet rechts.
    final zu = phase < 0.5, k = math.cos(phase * 2 * math.pi), voll = phase > 0.25 && phase < 0.75;
    final halb = Rect.fromCircle(center: m, radius: r), licht = Paint()..color = const Color(0xFFF3E2A6);
    final ellipse = Rect.fromCenter(center: m, width: 2 * r * k.abs(), height: 2 * r);
    c
      ..save()
      ..clipPath(Path()..addOval(halb.deflate(r * 0.07)))
      ..drawRect(Rect.fromLTRB(zu ? m.dx : m.dx - r, m.dy - r, zu ? m.dx + r : m.dx, m.dy + r), licht)
      ..drawOval(ellipse, voll ? licht : (Paint()..color = _tinte))
      ..restore();
  }

  @override
  bool shouldRepaint(_Mond alt) => alt.phase != phase;
}

/// Der ganze Kalender an der Wand: Rückwand vom Fundbüro, der Block und das oberste Blatt. Es lässt sich abreißen, sobald
/// [darf] stimmt: nach unten ziehen, antippen oder Eingabetaste.
class Abreisskalender extends StatefulWidget {
  const Abreisskalender({super.key, required this.tag, required this.ab, required this.darf, required this.breite, required this.spruch, required this.onAb, this.von, this.gold = false, this.onVerfrueht});

  /// Der heutige Tag und ob sein Blatt schon ab ist.
  final DateTime tag;
  final bool ab, darf;
  final double breite;
  final Tagesspruch Function(DateTime) spruch;
  final VoidCallback onAb;

  /// Hier hing der Kalender beim letzten Besuch: Von da blättert er bis heute.
  final DateTime? von;

  /// Alles für heute erledigt: Der Kalender hängt an einem goldenen Nagel.
  final bool gold;

  /// Jemand zieht am Blatt, obwohl noch keine Aufgabe erledigt ist.
  final VoidCallback? onVerfrueht;

  static double hoehe(double breite) => breite * 1.5;

  @override
  State<Abreisskalender> createState() => _AbreisskalenderState();
}

class _AbreisskalenderState extends State<Abreisskalender> with TickerProviderStateMixin {
  late final _riss = AnimationController(vsync: this, duration: const Duration(milliseconds: 620));

  /// Ein Blatt nach dem anderen, wenn Tage fehlen.
  late final _blaettern = AnimationController(vsync: this, duration: const Duration(milliseconds: 150));
  static const _naht = 0.36;
  bool _fliegt = false;
  late int _rueckstand = _fehlen();

  int _fehlen() {
    final von = widget.von;
    if (von == null || widget.ab) return 0;
    final n = DateTime.utc(widget.tag.year, widget.tag.month, widget.tag.day).difference(DateTime.utc(von.year, von.month, von.day)).inDays;
    return n.clamp(0, 7);
  }

  @override
  void initState() {
    super.initState();
    if (_rueckstand > 0) WidgetsBinding.instance.addPostFrameCallback((_) => _holeAuf());
  }

  Future<void> _holeAuf() async {
    if (!mounted) return;
    if (MBewegung.ruhig(context)) return setState(() => _rueckstand = 0);
    await Future<void>.delayed(const Duration(milliseconds: 500));
    while (mounted && _rueckstand > 0) {
      Klang.instanz.spiele('kal_nach', varianten: 4, laut: 0.8);
      await _blaettern.forward(from: 0).orCancel.catchError((_) {});
      if (mounted) setState(() => _rueckstand--);
    }
    _blaettern.value = 0;
  }

  @override
  void dispose() {
    _riss.dispose();
    _blaettern.dispose();
    super.dispose();
  }

  bool get _los => widget.darf && !widget.ab && _rueckstand == 0 && !_fliegt;

  void _zieh(DragUpdateDetails d) {
    if (widget.ab || _fliegt || _rueckstand > 0) return;
    final weiter = _riss.value + d.delta.dy / (widget.breite * 1.1);
    // Solange noch nichts erledigt ist, gibt das Blatt nur ein Stück nach.
    _riss.value = weiter.clamp(0.0, widget.darf ? 1.0 : 0.12);
    if (widget.darf && _riss.value >= _naht) _reisse();
  }

  void _lass([double schwung = 0]) {
    if (_fliegt || widget.ab) return;
    // Ein kräftiger Ruck oder mehr als der halbe Weg genügt.
    if (_los && (schwung > 900 || _riss.value > _naht * 0.6)) {
      _reisse();
      return;
    }
    if (!widget.darf && _riss.value > 0.08) widget.onVerfrueht?.call();
    _riss.animateBack(0, curve: Curves.easeOutBack.flipped);
  }

  Future<void> _reisse() async {
    if (!_los) {
      if (!widget.ab && !_fliegt && !widget.darf) widget.onVerfrueht?.call();
      return;
    }
    _fliegt = true;
    Klang.instanz.spiele('kal_abriss', varianten: 3);
    if (!MBewegung.ruhig(context)) await _riss.forward().orCancel.catchError((_) {});
    if (!mounted) return;
    widget.onAb();
    _riss.value = 0;
    _fliegt = false;
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), b = widget.breite, h = Abreisskalender.hoehe(b), blatt = b * 0.8, bh = Kalenderblatt.hoehe(blatt);
    final heute = widget.tag, oben = widget.ab ? DateTime(heute.year, heute.month, heute.day + 1) : DateTime(heute.year, heute.month, heute.day - _rueckstand);
    final unten = DateTime(oben.year, oben.month, oben.day + 1), links = (b - blatt) / 2, von = h - bh - b * 0.075;
    Widget vorn(DateTime t, {bool morgen = false}) => AlsBild(
      key: ValueKey('blatt-${t.toIso8601String()}-$morgen'),
      rand: 4,
      feinheit: 1.15,
      child: Kalenderblatt(tag: t, breite: blatt, spruch: widget.spruch(t), morgen: morgen),
    );
    return Semantics(
      container: true,
      button: !widget.ab,
      label: '${wochentagWort(l, oben)}, ${oben.day}. ${monatWort(l, oben)}. ${widget.ab ? l.kal_morgen : [?widget.spruch(oben).name, widget.spruch(oben).text].join('. ')}',
      hint: widget.ab ? null : (widget.darf ? l.kal_abreissen : l.kal_noch_nicht),
      onTap: widget.ab ? null : _reisse,
      excludeSemantics: true,
      child: MTipp(
        onTap: widget.ab ? null : _reisse,
        child: RawGestureDetector(
          gestures: {
            if (!widget.ab)
              _Hinunter: GestureRecognizerFactoryWithHandlers<_Hinunter>(
                () => _Hinunter(debugOwner: this),
                (g) => g
                  ..onUpdate = _zieh
                  ..onEnd = ((d) => _lass(d.primaryVelocity ?? 0))
                  ..onCancel = _lass,
              ),
          },
          child: SizedBox(
            width: b,
            height: h,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: AlsBild(rand: b * 0.08, child: CustomPaint(painter: _Rueckwand(titel: l.kal_wand, unter: l.kal_wand_unter, gold: widget.gold, dicke: tageImJahr(heute.year) - tagImJahr(oben)))),
                ),
                if (!widget.ab) Positioned(left: links, top: von, child: vorn(unten, morgen: _rueckstand == 0)),
                Positioned(
                  left: links,
                  top: von,
                  child: AnimatedBuilder(
                    animation: Listenable.merge([_riss, _blaettern]),
                    builder: (_, kind) {
                      if (_blaettern.value > 0) {
                        final t = Curves.easeIn.transform(_blaettern.value);
                        return Opacity(
                          opacity: 1 - t * 0.8,
                          child: Transform(alignment: Alignment.topCenter, transform: Matrix4.identity()..setEntry(3, 2, 0.0011)..rotateX(t * 1.35), child: kind),
                        );
                      }
                      final t = _riss.value;
                      if (t == 0) return kind!;
                      final los = ((t - _naht) / (1 - _naht)).clamp(0.0, 1.0), zug = math.min(t, _naht) / _naht;
                      return Opacity(
                        opacity: 1 - Curves.easeIn.transform(los) * 0.95,
                        child: Transform(
                          alignment: Alignment.topLeft,
                          transform: Matrix4.identity()
                            ..translateByDouble(los * b * 0.12, zug * b * 0.02 + los * los * b * 0.95, 0, 1)
                            ..rotateZ(zug * 0.045 + los * 0.32),
                          child: kind,
                        ),
                      );
                    },
                    child: vorn(oben, morgen: widget.ab),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Zieht nur nach unten: Wer am Handy über den Kalender hinweg nach oben wischt, rollt die Seite.
class _Hinunter extends VerticalDragGestureRecognizer {
  _Hinunter({super.debugOwner});

  @override
  bool hasSufficientGlobalDistanceToAccept(PointerDeviceKind pointerDeviceKind, double? deviceTouchSlop) => globalDistanceMoved > 0 && super.hasSufficientGlobalDistanceToAccept(pointerDeviceKind, deviceTouchSlop);
}

/// Die Pappe hinter dem Block, mit Nagel, Schnur, Kopf und den Blättern, die noch kommen.
class _Rueckwand extends CustomPainter {
  const _Rueckwand({required this.titel, required this.unter, required this.gold, required this.dicke});
  final String titel, unter;
  final bool gold;
  final int dicke;

  @override
  void paint(Canvas c, Size s) {
    final b = s.width, blatt = b * 0.8, bh = Kalenderblatt.hoehe(blatt), von = s.height - bh - b * 0.075;
    final pappe = RRect.fromRectAndRadius(Rect.fromLTRB(0, b * 0.09, b, s.height), Radius.circular(b * 0.025));
    // Schnur und Nagel.
    final schnur = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = b * 0.009
      ..color = const Color(0xFFD9C08B);
    c
      ..drawPath(Path()..moveTo(b * 0.34, b * 0.12)..lineTo(b * 0.5, b * 0.015)..lineTo(b * 0.66, b * 0.12), schnur)
      ..drawRRect(pappe.shift(Offset(b * 0.012, b * 0.022)), Paint()..color = const Color(0x55000000)..maskFilter = MaskFilter.blur(BlurStyle.normal, b * 0.02))
      ..drawRRect(pappe, Paint()..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF2F6E63), Color(0xFF1F4C49)]).createShader(pappe.outerRect))
      ..drawRRect(pappe.deflate(b * 0.022), Paint()..style = PaintingStyle.stroke..strokeWidth = b * 0.006..color = const Color(0xFFF2C14E))
      ..drawCircle(Offset(b * 0.5, b * 0.022), b * 0.022, Paint()..shader = RadialGradient(center: const Alignment(-0.4, -0.5), colors: gold ? const [Color(0xFFFFF0B8), Color(0xFFD59A1E)] : const [Color(0xFFE6E8EA), Color(0xFF7D858C)]).createShader(Rect.fromCircle(center: Offset(b * 0.5, b * 0.022), radius: b * 0.022)));

    // Kopf: Schirm links, Handschuh rechts, dazwischen der Name.
    void ding(String was, Offset m, double hoechstens, double grad, int samen) {
      final f = fundstuecke[was];
      if (f == null) return;
      final k = math.min(hoechstens / f.breite, hoechstens / f.hoehe);
      c
        ..save()
        ..translate(m.dx, m.dy)
        ..rotate(grad)
        ..scale(k);
      maleFundstueck(c, was, samen);
      c.restore();
    }

    ding('handschuh', Offset(b * 0.13, b * 0.235), b * 0.15, -0.25, 3);
    ding('schluesselbund', Offset(b * 0.87, b * 0.235), b * 0.15, 0.2, 5);
    void text(String t, TextStyle stil, double y, double platz) {
      final p = TextPainter(text: TextSpan(text: t, style: stil), textDirection: TextDirection.ltr, maxLines: 1)..layout();
      final k = math.min(1.0, platz / p.width);
      c
        ..save()
        ..translate(b / 2 - p.width * k / 2, y)
        ..scale(k);
      p
        ..paint(c, Offset.zero)
        ..dispose();
      c.restore();
    }

    text(titel, MRohSchrift.titel.copyWith(fontSize: b * 0.105, height: 1, letterSpacing: b * 0.003, color: const Color(0xFFFFE9B0)), b * 0.165, b * 0.6);
    text(unter, MDruckSchrift.text.copyWith(fontSize: b * 0.041, height: 1, fontStyle: FontStyle.italic, color: const Color(0xFFF3EFE6)), b * 0.285, b * 0.62);

    // Der Block darunter: je weiter das Jahr, desto dünner. Zuletzt bleiben die Zacken der alten Blätter stehen.
    final lagen = (dicke / 40).ceil().clamp(0, 9), x = (b - blatt) / 2;
    for (var i = lagen; i > 0; i--) {
      final r = Rect.fromLTWH(x + i * b * 0.0035, von + i * b * 0.006, blatt, bh);
      c
        ..drawRect(r, Paint()..color = i.isEven ? const Color(0xFFE2D6BC) : const Color(0xFFF1E8D4))
        ..drawRect(r, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.8..color = const Color(0x33000000));
    }
    final leiste = Rect.fromLTWH(x - b * 0.012, von - b * 0.052, blatt + b * 0.024, b * 0.056);
    c
      ..drawRect(Rect.fromLTWH(x, von - b * 0.01, blatt, b * 0.03), Paint()..color = const Color(0xFFEADFC8))
      ..drawRRect(RRect.fromRectAndRadius(leiste, Radius.circular(b * 0.008)), Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFD9A646), Color(0xFF8E6420)]).createShader(leiste));
    for (final u in const [0.12, 0.88]) {
      c.drawCircle(Offset(leiste.left + leiste.width * u, leiste.center.dy), b * 0.011, Paint()..color = const Color(0xFF5B3F14));
    }
  }

  @override
  bool shouldRepaint(_Rueckwand alt) => alt.titel != titel || alt.gold != gold || alt.dicke != dicke || alt.unter != unter;
}

/// Das kleine Blatt auf der Startseite: Monat, Tag, und ein Haken, wenn es für heute ab ist.
class Kalenderzettel extends StatelessWidget {
  const Kalenderzettel({super.key, required this.tag, required this.fertig, required this.onTap, this.hoehe = 50});
  final DateTime tag;
  final bool fertig;
  final VoidCallback onTap;
  final double hoehe;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), e = hoehe / 50, rot = roterTag(tag);
    return Semantics(
      container: true,
      button: true,
      label: '${l.kal_titel}: ${wochentagWort(l, tag)}, ${tag.day}. ${monatWort(l, tag)}',
      hint: fertig ? l.kal_schon_ab : null,
      onTap: onTap,
      excludeSemantics: true,
      child: Tooltip(
        message: l.kal_titel,
        excludeFromSemantics: true,
        child: MTipp(
          onTap: onTap,
          child: MediaQuery.withNoTextScaling(
            child: SizedBox(
              width: math.max(48, 46 * e),
              height: math.max(48, hoehe),
              child: Center(
                child: AlsBild(
                  rand: 5,
                  child: Transform.rotate(
                    angle: -0.045,
                    child: SizedBox(
                      width: 39 * e,
                      height: 46 * e,
                      child: CustomPaint(
                        painter: const _Zettelpapier(),
                        child: Stack(
                          children: [
                            Column(
                              children: [
                                SizedBox(height: 3 * e),
                                Container(
                                  height: 12 * e,
                                  color: rot ? _rot : const Color(0xFF1F4C49),
                                  alignment: Alignment.center,
                                  child: FittedBox(fit: BoxFit.scaleDown, child: Text(monatWort(l, tag), maxLines: 1, style: MRohSchrift.titel.copyWith(fontSize: 9 * e, height: 1, letterSpacing: 0.3, color: _papier))),
                                ),
                                Expanded(
                                  child: Center(
                                    child: Text('${tag.day}', style: MRohSchrift.titel.copyWith(fontSize: 27 * e, height: 1.05, letterSpacing: 0, color: rot ? _rot : _tinte)),
                                  ),
                                ),
                              ],
                            ),
                            if (fertig) Positioned(right: 0, bottom: 0, child: Icon(Icons.check_circle_rounded, size: 15 * e, color: const Color(0xFF2F6B3C))),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Zettelpapier extends CustomPainter {
  const _Zettelpapier();

  @override
  void paint(Canvas c, Size s) {
    final p = _Blattpapier.umriss(s, zahn: 0.06);
    c
      ..drawPath(p.shift(const Offset(1.5, 2.5)), Paint()..color = const Color(0x66000000))
      ..drawPath(p.shift(const Offset(1.6, 1.6)), Paint()..color = const Color(0xFFD9CDB5))
      ..drawPath(p, Paint()..color = _papier);
  }

  @override
  bool shouldRepaint(_Zettelpapier alt) => false;
}

/// Rand zum Ausschneiden rund um eine Aufgabe.
class Zettelrand extends CustomPainter {
  const Zettelrand({this.fertig = false});
  final bool fertig;

  @override
  void paint(Canvas c, Size s) {
    final p = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & s, const Radius.circular(5)));
    c
      ..drawPath(p.shift(const Offset(2, 4)), Paint()..color = const Color(0x55000000))
      ..drawPath(p, Paint()..color = fertig ? const Color(0xFFE6E3CF) : MDruck.karteikarte);
  }

  @override
  bool shouldRepaint(Zettelrand alt) => alt.fertig != fertig;
}
