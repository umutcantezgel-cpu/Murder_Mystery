import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../app/router.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../stil/mappe/material.dart' show KorkMaler, MaterialZufall;
import '../stil/stil.dart';
import 'akte_bausteine.dart';
import 'akten.dart';
import 'schreibtisch.dart' show MordakteWortmarke;

/// Das Titelbild am Rechner (Route `/titel`): eine Korkwand bei Nacht, daran die Tatortfotos
/// aller Akten, rote Fäden laufen zum Namen des Spiels. Ein Lichtkegel wandert darüber und folgt
/// der Maus. Jede Taste, jeder Knopf am Controller und jeder Klick führt in die Detektei.
/// Gelöste Akten tragen ihren Stempel. Bei „Bewegung reduzieren“ steht alles still.
class TitelbildSeite extends StatefulWidget {
  const TitelbildSeite({super.key});

  @override
  State<TitelbildSeite> createState() => _TitelbildSeiteState();
}

class _TitelbildSeiteState extends State<TitelbildSeite> with TickerProviderStateMixin {
  late final Future<List<AkteInfo>> _akten = AktenKatalog.laden();
  late final AnimationController _oeffnen = AnimationController(vsync: this, duration: const Duration(milliseconds: 620));
  late final Ticker _uhr = createTicker(_tick);

  /// Sekunden seit dem Start.
  final _zeit = ValueNotifier<double>(0);

  /// Mitte des Lichts, als Anteil der Fläche.
  Offset _licht = const Offset(0.5, 0.46);

  /// Wohin die Maus zeigt, und seit wann sie dort ruht.
  Offset? _maus;
  double _mausZeit = 0;
  bool _geht = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ruhig = MBewegung.ruhig(context);
    if (ruhig && _uhr.isActive) _uhr.stop();
    if (!ruhig && !_uhr.isActive) unawaited(_uhr.start());
  }

  @override
  void dispose() {
    _uhr.dispose();
    _oeffnen.dispose();
    _zeit.dispose();
    super.dispose();
  }

  void _tick(Duration seit) {
    final t = seit.inMicroseconds / 1e6;
    final dt = (t - _zeit.value).clamp(0.0, 0.1);
    // Ruht die Maus, pendelt die Lampe von selbst weiter.
    final pendel = Offset(0.5 + 0.3 * math.sin(t * 0.31), 0.48 + 0.2 * math.sin(t * 0.47 + 0.6));
    final ziel = _maus != null && t - _mausZeit < 5 ? _maus! : pendel;
    _licht += (ziel - _licht) * (1 - math.exp(-dt * (ziel == pendel ? 1.1 : 5)));
    _zeit.value = t;
  }

  Future<void> _weiter() async {
    if (_geht) return;
    _geht = true;
    Klang.instanz.spiele('blatt', laut: 0.6);
    if (!MBewegung.ruhig(context)) await _oeffnen.forward();
    if (mounted) context.go(Routes.detektei);
  }

  KeyEventResult _taste(FocusNode _, KeyEvent e) {
    if (e is! KeyDownEvent) return KeyEventResult.ignored;
    final k = e.logicalKey;
    final tastatur = HardwareKeyboard.instance;
    // Vollbild, Fensterwechsel und Lautstärke gehören nicht hierher.
    if (k == LogicalKeyboardKey.f11 || tastatur.isAltPressed || tastatur.isMetaPressed || _uebergehen.contains(k)) return KeyEventResult.ignored;
    unawaited(_weiter());
    return KeyEventResult.handled;
  }

  static final _uebergehen = {
    LogicalKeyboardKey.shiftLeft, LogicalKeyboardKey.shiftRight, LogicalKeyboardKey.controlLeft, LogicalKeyboardKey.controlRight, //
    LogicalKeyboardKey.capsLock, LogicalKeyboardKey.printScreen, LogicalKeyboardKey.fn, //
    LogicalKeyboardKey.audioVolumeUp, LogicalKeyboardKey.audioVolumeDown, LogicalKeyboardKey.audioVolumeMute,
  };

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return Scaffold(
      backgroundColor: Colors.black,
      body: Focus(
        autofocus: true,
        onKeyEvent: _taste,
        child: Semantics(
          button: true,
          label: '${l.appTitle}. ${l.appSubtitle}. ${l.titel_taste}',
          onTap: _weiter,
          excludeSemantics: true,
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            onHover: (e) {
              final g = MediaQuery.sizeOf(context);
              _maus = Offset(e.localPosition.dx / g.width, e.localPosition.dy / g.height);
              _mausZeit = _zeit.value;
            },
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _weiter,
              child: AnimatedBuilder(
                animation: _oeffnen,
                builder: (context, wand) => Transform.scale(scale: 1 + 0.07 * Curves.easeInCubic.transform(_oeffnen.value), child: wand),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const RepaintBoundary(child: CustomPaint(painter: KorkMaler(samen: 23))),
                    FutureBuilder(
                      future: _akten,
                      builder: (context, snap) => AnimatedOpacity(
                        opacity: snap.hasData ? 1 : 0,
                        duration: MBewegung.langsam(context),
                        child: _Wand(akten: snap.data ?? const [], zeit: _zeit),
                      ),
                    ),
                    IgnorePointer(
                      child: CustomPaint(
                        painter: _LichtMaler(zeit: _zeit, auf: _oeffnen, mitte: () => _licht),
                      ),
                    ),
                    _Schriftzug(zeit: _zeit, auf: _oeffnen),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Fotos, Zettel und Fäden an der Wand.
class _Wand extends StatelessWidget {
  const _Wand({required this.akten, required this.zeit});

  final List<AkteInfo> akten;
  final ValueListenable<double> zeit;

  /// Reißnägel der Fotos als Anteil der Fläche: oben und unten je eine Reihe, in der Mitte bleibt
  /// Platz für den Namen des Spiels.
  static List<Offset> naegel(int zahl) {
    List<Offset> reihe(int n, double aussen, double innen) => [
      for (var i = 0; i < n; i++)
        if (n == 1 ? 0.5 : 0.12 + 0.76 * i / (n - 1) case final x) Offset(x, ui.lerpDouble(innen, aussen, ((x - 0.5).abs() / 0.38).clamp(0, 1))!),
    ];
    final oben = (zahl + 1) ~/ 2;
    return [...reihe(oben, 0.115, 0.035), ...reihe(zahl - oben, 0.64, 0.715)];
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final staende = context.watch<MetaStore>().akten;
    return LayoutBuilder(
      builder: (context, box) {
        final g = box.biggest;
        final breite = math.min(g.width * 0.165, g.height * 0.265);
        final orte = [for (final n in naegel(akten.length)) Offset(n.dx * g.width, n.dy * g.height)];
        final zettel = [
          (Offset(0.1 * g.width, 0.45 * g.height), l.titel_wer, -0.06), (Offset(0.9 * g.width, 0.46 * g.height), l.titel_warum, 0.05),
          // Ist unten in der Mitte noch Platz, hängt dort die dritte Frage.
          if (akten.length <= 5) (Offset(0.5 * g.width, 0.76 * g.height), l.titel_womit, 0.03),
        ];
        return Stack(
          children: [
            for (final (o, text, winkel) in zettel)
              _haengt(
                o,
                breite * 0.62,
                winkel,
                7,
                MBlatt(
                  art: PapierArt.notiz,
                  samen: text.length,
                  padding: const EdgeInsets.fromLTRB(8, 26, 8, 20),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(text, style: MPapierSchrift.hand.copyWith(fontSize: breite * 0.17, height: 1)),
                  ),
                ),
              ),
            for (final (i, a) in akten.indexed)
              _haengt(
                orte[i],
                breite,
                (i.isEven ? -1 : 1) * (0.022 + 0.012 * (i % 3)),
                i,
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AkteTatortfoto(akte: a, breite: breite, seitenverhaeltnis: 1.3, beschriftung: a.titel),
                    if (akteGeloest(staende[a.id]))
                      Positioned(
                        right: -6,
                        bottom: breite * 0.2,
                        child: Transform.rotate(
                          angle: -0.12,
                          // Ein Etikett: Auf dem dunklen Foto wäre der Stempel nicht zu lesen.
                          child: DecoratedBox(
                            decoration: const BoxDecoration(
                              color: MRoh.papier,
                              boxShadow: [BoxShadow(color: Color(0x80000000), blurRadius: 4, offset: Offset(1, 3))],
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(5),
                              child: AkteStempel(stand: staende[a.id], groesse: breite * 0.075, winkel: 0),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            Positioned.fill(
              child: IgnorePointer(
                child: RepaintBoundary(
                  child: CustomPaint(painter: _FadenMaler([...orte, for (final (o, _, _) in zettel) o], Offset(g.width / 2, g.height * 0.46))),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  /// Hängt [kind] mittig an einen Reißnagel bei [ort]; es schaukelt kaum merklich im Luftzug.
  Widget _haengt(Offset ort, double breite, double winkel, int nr, Widget kind) => Positioned(
    left: ort.dx - breite / 2,
    top: ort.dy - 10,
    width: breite,
    child: AnimatedBuilder(
      animation: zeit,
      builder: (context, kind) => Transform.rotate(
        angle: winkel + 0.007 * math.sin(zeit.value * (0.8 + 0.07 * nr) + nr * 1.7),
        alignment: Alignment.topCenter,
        origin: const Offset(0, 10),
        child: kind,
      ),
      child: RepaintBoundary(child: kind),
    ),
  );
}

/// Rote Fäden von jedem Reißnagel zur Mitte und entlang der Reihen, darauf die Nägel.
class _FadenMaler extends CustomPainter {
  const _FadenMaler(this.naegel, this.mitte);

  final List<Offset> naegel;
  final Offset mitte;

  @override
  void paint(Canvas canvas, Size size) {
    final schatten = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..color = const Color(0x66000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
    final rot = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..color = const Color(0xFFC02832);
    for (final n in naegel) {
      // Ein Nagel genau über der Mitte: Der Faden läuft schräg, sonst teilt er das Foto.
      final ziel = (n.dx - mitte.dx).abs() < 20 ? mitte.translate(size.width * 0.13, 0) : mitte;
      final faden = Path()
        ..moveTo(n.dx, n.dy)
        ..quadraticBezierTo((n.dx + ziel.dx) / 2, (n.dy + ziel.dy) / 2 + 14, ziel.dx, ziel.dy);
      canvas.drawPath(faden.shift(const Offset(2, 5)), schatten);
      canvas.drawPath(faden, rot);
    }
    for (final n in naegel) {
      canvas.drawCircle(
        n + const Offset(2, 4),
        7,
        Paint()
          ..color = const Color(0x66000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
      );
      canvas.drawCircle(
        n,
        7.5,
        Paint()..shader = ui.Gradient.radial(n - const Offset(2.5, 3), 10, const [Color(0xFFF08A86), Color(0xFFC0313B), Color(0xFF6E1219)], const [0, 0.45, 1]),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _FadenMaler alt) => alt.mitte != mitte || alt.naegel.length != naegel.length;
}

/// Die Nacht über der Wand mit dem wandernden Lichtkegel und dem Staub darin.
class _LichtMaler extends CustomPainter {
  _LichtMaler({required this.zeit, required this.auf, required this.mitte}) : super(repaint: Listenable.merge([zeit, auf]));

  final ValueListenable<double> zeit;
  final Animation<double> auf;
  final Offset Function() mitte;

  /// Staubkorn: Lage, Tiefe, Phase.
  static final List<(Offset, double, double)> _staub = () {
    final z = MaterialZufall(4711);
    return [for (var i = 0; i < 70; i++) (Offset(z.naechste(), z.naechste()), z.zwischen(0.4, 1), z.naechste() * 6.28)];
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final t = zeit.value, offen = Curves.easeInCubic.transform(auf.value);
    final m = mitte();
    final o = Offset(m.dx * size.width, m.dy * size.height);
    // Die Birne flackert leise und zuckt ab und zu.
    final zucken = math.sin(t * 0.9) > 0.985 ? 0.12 * math.sin(t * 60).abs() : 0.0;
    final hell = 1 - 0.02 * math.sin(t * 7.3) - 0.015 * math.sin(t * 13.1) - zucken;
    final radius = size.longestSide * (0.46 + 0.5 * offen) * hell;
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.radial(o, radius, const [Color(0x14050308), Color(0x3D050308), Color(0xA3050308), Color(0xD6050308)], const [0, 0.32, 0.72, 1]),
    );
    canvas.drawRect(
      rect,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.radial(o, radius * 0.75, [const Color(0xFFFFC46B).withValues(alpha: 0.2 * hell), const Color(0x00FFC46B)]),
    );
    final p = Paint()..blendMode = BlendMode.plus;
    for (final (lage, tiefe, phase) in _staub) {
      final x = (lage.dx + 0.012 * math.sin(t * 0.21 * tiefe + phase) + t * 0.0035 * tiefe) % 1.0;
      final y = (lage.dy + 0.02 * math.sin(t * 0.17 + phase) - t * 0.0045 * tiefe) % 1.0;
      final ort = Offset(x * size.width, y * size.height);
      final nah = 1 - ((ort - o).distance / (radius * 0.6)).clamp(0.0, 1.0);
      if (nah <= 0) continue;
      p.color = const Color(0xFFFFE2AE).withValues(alpha: 0.42 * nah * (0.6 + 0.4 * math.sin(t * 1.3 + phase)));
      canvas.drawCircle(ort, 0.8 + 1.3 * tiefe, p);
    }
    if (offen > 0) canvas.drawRect(rect, Paint()..color = Colors.black.withValues(alpha: 0.75 * offen));
  }

  @override
  bool shouldRepaint(covariant _LichtMaler alt) => false;
}

/// Der Name des Spiels in Messing, davor eine dunkle Stelle, darunter die Aufforderung.
class _Schriftzug extends StatelessWidget {
  const _Schriftzug({required this.zeit, required this.auf});

  final ValueListenable<double> zeit;
  final Animation<double> auf;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final g = MediaQuery.sizeOf(context);
    return Align(
      alignment: const Alignment(0, -0.04),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(colors: [Color(0xF2060409), Color(0xD9060409), Color(0x00060409)], stops: [0, 0.45, 1], transform: _Flach()),
        ),
        child: SizedBox(
          width: g.width * 0.74,
          height: g.height * 0.44,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: g.width * 0.46,
                  child: const FittedBox(
                    // Eigene Ebene: Der Messingverlauf der Lettern misst von deren oberem Rand.
                    child: RepaintBoundary(child: SizedBox(width: 340, child: MordakteWortmarke())),
                  ),
                ),
                SizedBox(height: g.height * 0.03),
                AnimatedBuilder(
                  animation: Listenable.merge([zeit, auf]),
                  builder: (context, kind) => Opacity(opacity: (0.72 + 0.28 * math.cos(zeit.value * 2.4)) * (1 - auf.value), child: kind),
                  child: Text(
                    l.titel_taste,
                    textAlign: TextAlign.center,
                    style: MRohSchrift.schreibmaschine.copyWith(fontSize: 19, letterSpacing: 1.5, color: MRoh.messingHell),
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

/// Zieht einen runden Verlauf auf die Form seiner Fläche.
class _Flach extends GradientTransform {
  const _Flach();

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    final c = bounds.center;
    final x = bounds.width / bounds.shortestSide, y = bounds.height / bounds.shortestSide;
    return Matrix4.identity()
      ..translateByDouble(c.dx, c.dy, 0, 1)
      ..scaleByDouble(x, y, 1, 1)
      ..translateByDouble(-c.dx, -c.dy, 0, 1);
  }
}
