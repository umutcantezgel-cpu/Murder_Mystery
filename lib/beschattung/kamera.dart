import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../einsatz/bausteine.dart';
import '../game/schleichen.dart' show Bildmangel;
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stil/schonung.dart';
import '../stil/stil.dart';
import 'strassenszene.dart';

/// Die Kamera über einer [Strassenszene]: heben, zielen, auslösen, der Abzug.
/// Die Seite legt [bildRand] um die Karte und zeigt [sucherBild], [abzug] und
/// [blitz] darüber.
mixin MitKamera<T extends StatefulWidget> on State<T> {
  Strassenszene get szene;

  /// Liegt nichts über der Karte, das die Kamera sperrt?
  bool get kameraFrei;

  /// Ein Satz, der kurz oben steht.
  void sage(String text, {int sekunden = 6});

  /// Ein Bild ist entwickelt.
  void entwickelt(Aufnahme a) {}

  final bildRand = GlobalKey(debugLabel: 'Straßenbild');

  /// Mitte des Suchers im Bild.
  Offset? _mitte;
  bool _blitzt = false;
  Aufnahme? _frisch;

  void kamera() {
    if (!kameraFrei) return;
    if (szene.sucher) return szene.hebeKamera(false);
    if ((szene.film ?? 1) <= 0) return sage(L.of(context).beschattung_film_leer, sekunden: 3);
    final g = MediaQuery.sizeOf(context);
    final ziel = szene.zielImBild;
    setState(() => _mitte = ziel == null ? Offset(g.width / 2, g.height * 0.42) : szene.mitNachbarn(ziel, _rahmenGroesse(g)));
    szene.hebeKamera(true);
  }

  /// Rückt den Sucher auf eine Stelle im Bild.
  void zieleAuf(Offset? stelle) {
    if (stelle != null) setState(() => _mitte = stelle);
  }

  Size _rahmenGroesse(Size flaeche) {
    final b = math.min(math.min(flaeche.width * 0.7, flaeche.height * 0.56 * 4 / 3), 348.0);
    return Size(b, b * 3 / 4);
  }

  Rect _rahmen(Size flaeche) {
    final g = _rahmenGroesse(flaeche), m = _mitte ?? flaeche.center(Offset.zero);
    return Rect.fromCenter(
      center: Offset(m.dx.clamp(g.width / 2, math.max(g.width / 2, flaeche.width - g.width / 2)), m.dy.clamp(g.height / 2, math.max(g.height / 2, flaeche.height - g.height / 2))),
      width: g.width,
      height: g.height,
    );
  }

  Future<void> ausloesen() async {
    if (!szene.sucher || _blitzt) return;
    final rand = bildRand.currentContext?.findRenderObject();
    if (rand is! RenderRepaintBoundary) return;
    final rahmen = _rahmen(rand.size), k = szene, a = k.loeseAus(rahmen);
    if (a == null) return sage(L.of(context).beschattung_film_leer, sekunden: 3);
    Klang.instanz.spiele('schalter', laut: 0.8, tonhoehe: 0.8);
    unawaited(HapticFeedback.mediumImpact());
    setState(() => _blitzt = true);
    // Ein Bild lang malt die Karte nur, was ein Foto zeigen würde.
    k.nurBild = true;
    try {
      // Im Browser bestellt die Karte ihre Bilder selbst, durch den Sucher alle 66 ms eines.
      if (Schonung.an) await Future<void>.delayed(const Duration(milliseconds: 80));
      SchedulerBinding.instance.scheduleFrame();
      await SchedulerBinding.instance.endOfFrame;
      SchedulerBinding.instance.scheduleFrame();
      await SchedulerBinding.instance.endOfFrame;
      if (!mounted) return;
      a.bild = await _schneideAus(rand, rahmen);
    } finally {
      k.nurBild = false;
    }
    if (!mounted) return;
    setState(() {
      _blitzt = false;
      _frisch = a;
    });
    if ((k.film ?? 1) <= 0) k.hebeKamera(false);
    entwickelt(a);
    unawaited(
      Future<void>.delayed(const Duration(milliseconds: 2600), () {
        if (mounted && identical(_frisch, a)) setState(() => _frisch = null);
      }),
    );
  }

  /// Im Stapel zählt auch ein leeres Kind für die Größe, darum hat es einen festen Platz.
  static const _nichts = Positioned(left: 0, top: 0, child: SizedBox.shrink());

  static const _breite = 560.0;

  Future<ui.Image> _schneideAus(RenderRepaintBoundary rand, Rect rahmen) async {
    final fein = (_breite / rahmen.width).clamp(1.0, 2.5);
    final ganz = await rand.toImage(pixelRatio: fein);
    final auf = ui.PictureRecorder();
    const ziel = Rect.fromLTWH(0, 0, _breite, _breite * 3 / 4);
    Canvas(auf).drawImageRect(ganz, Rect.fromLTRB(rahmen.left * fein, rahmen.top * fein, rahmen.right * fein, rahmen.bottom * fein), ziel, Paint()..filterQuality = FilterQuality.medium);
    final bild = await auf.endRecording().toImage(ziel.width.round(), ziel.height.round());
    ganz.dispose();
    return Schonung.an ? _entwickle(bild) : bild;
  }

  /// Im Browser merkt sich ein Bild nur, wie man es malt, und hielte so die
  /// ganze Stadt im Speicher. Der Abzug bekommt darum eigene Bildpunkte.
  static Future<ui.Image> _entwickle(ui.Image roh) async {
    final punkte = await roh.toByteData();
    if (punkte == null) return roh;
    final fertig = Completer<ui.Image>();
    ui.decodeImageFromPixels(punkte.buffer.asUint8List(), roh.width, roh.height, ui.PixelFormat.rgba8888, fertig.complete);
    final bild = await fertig.future;
    roh.dispose();
    return bild;
  }

  /// Tasten, solange die Kamera oben ist.
  KeyEventResult sucherTaste(KeyEvent e) {
    final k = e.logicalKey, druck = e is KeyDownEvent;
    if (druck && (k == LogicalKeyboardKey.enter || k == LogicalKeyboardKey.space || k == LogicalKeyboardKey.numpadEnter || k == LogicalKeyboardKey.keyE)) {
      unawaited(ausloesen());
    } else if (druck && (k == LogicalKeyboardKey.escape || k == LogicalKeyboardKey.keyC || k == LogicalKeyboardKey.keyL)) {
      kamera();
    } else if (!Sucher.richtungen.containsKey(k)) {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  Widget sucherBild(BuildContext context) => LayoutBuilder(
    builder: (context, box) => Sucher(
      rahmen: _rahmen(box.biggest),
      szene: szene,
      zeichen: !_blitzt,
      onZieh: (d) => setState(() => _mitte = _rahmen(box.biggest).center + d),
      onAusloesen: () => unawaited(ausloesen()),
      onWeg: () => szene.hebeKamera(false),
    ),
  );

  /// Was in der Nähe gesagt wird, unten im Bild wie im Kino.
  Widget untertitel(BuildContext context) => Positioned(
    left: MMass.s16,
    right: MMass.s16,
    bottom: MediaQuery.orientationOf(context) == Orientation.landscape ? MMass.s20 : 24 + 88 * 2 + MMass.s32,
    child: IgnorePointer(
      child: SafeArea(
        child: Center(
          child: ValueListenableBuilder(
            valueListenable: szene.rede,
            builder: (context, r, _) {
              if (r == null || szene.sucher) return const SizedBox.shrink();
              final f = MFarben.von(context), t = MSchrift.von(context);
              return ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: DecoratedBox(
                  decoration: BoxDecoration(color: f.grund.withValues(alpha: 0.8), borderRadius: BorderRadius.circular(MMass.r10)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: MMass.s16, vertical: MMass.s8),
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '${r.wer}: ',
                            style: TextStyle(color: f.akzentHell, fontWeight: FontWeight.w700),
                          ),
                          TextSpan(text: r.text),
                        ],
                      ),
                      textAlign: TextAlign.center,
                      style: t.text.copyWith(fontSize: 18, height: 1.35),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    ),
  );

  /// Der frische Abzug, kurz oben im Bild.
  Widget abzug(BuildContext context) => _frisch == null ? _nichts : _abzug(context, _frisch!);

  Widget _abzug(BuildContext context, Aufnahme a) => Positioned(
    top: MediaQuery.paddingOf(context).top + 68,
    left: MMass.s16,
    child: IgnorePointer(
      child: TweenAnimationBuilder<double>(
        key: ValueKey(a),
        tween: Tween(begin: 0, end: 1),
        duration: MBewegung.normal(context),
        curve: Curves.easeOutBack,
        builder: (context, k, kind) => Transform.rotate(
          angle: -0.06 * k,
          child: Transform.scale(scale: 0.5 + 0.5 * k, child: kind),
        ),
        child: Abzug(a, breite: 150, unten: guetetext(L.of(context), a.guete)),
      ),
    ),
  );

  /// Der weiße Augenblick beim Auslösen.
  Widget get blitz => !_blitzt
      ? _nichts
      : const Positioned.fill(
          child: IgnorePointer(child: ColoredBox(color: Color(0xF2FFFFFF))),
        );
}

String guetetext(L l, int guete) => switch (guete) {
  0 => l.beschattung_guete_0,
  1 => l.beschattung_guete_1,
  2 => l.beschattung_guete_2,
  _ => l.beschattung_guete_3,
};

/// Was man tun kann, damit das Bild besser wird.
String? mangeltext(L l, Bildmangel? m) => switch (m) {
  Bildmangel.weit => l.beschattung_mangel_weit,
  Bildmangel.verdeckt => l.beschattung_mangel_verdeckt,
  Bildmangel.zeitung => l.beschattung_mangel_zeitung,
  Bildmangel.warten => l.beschattung_mangel_warten,
  null => null,
};

/// Der Blick durch die Kamera: Der Rahmen lässt sich ziehen, mit den Pfeilen
/// oder dem Stick verschieben, und zeigt an den Ecken, wie gut das Bild wird.
class Sucher extends StatefulWidget {
  const Sucher({super.key, required this.rahmen, required this.szene, required this.onZieh, required this.onAusloesen, required this.onWeg, required this.zeichen});
  final Rect rahmen;
  final Strassenszene szene;
  final void Function(Offset d) onZieh;
  final VoidCallback onAusloesen, onWeg;
  final bool zeichen;

  static final richtungen = {
    LogicalKeyboardKey.arrowLeft: const Offset(-1, 0),
    LogicalKeyboardKey.keyA: const Offset(-1, 0),
    LogicalKeyboardKey.arrowRight: const Offset(1, 0),
    LogicalKeyboardKey.keyD: const Offset(1, 0),
    LogicalKeyboardKey.arrowUp: const Offset(0, -1),
    LogicalKeyboardKey.keyW: const Offset(0, -1),
    LogicalKeyboardKey.arrowDown: const Offset(0, 1),
    LogicalKeyboardKey.keyS: const Offset(0, 1),
  };

  @override
  State<Sucher> createState() => _SucherState();
}

class _SucherState extends State<Sucher> with SingleTickerProviderStateMixin {
  /// Schiebt den Rahmen, solange eine Richtung gedrückt ist.
  late final Ticker _uhr = createTicker(_schiebe);
  late final Timer _blick;
  Duration _alt = Duration.zero;
  int _guete = 0;
  Bildmangel? _mangel;

  @override
  void initState() {
    super.initState();
    _blick = Timer.periodic(const Duration(milliseconds: 60), (_) => _pruefe());
    HardwareKeyboard.instance.addHandler(_taste);
    _taste(null);
  }

  static Offset get _richtung => HardwareKeyboard.instance.logicalKeysPressed.fold(Offset.zero, (d, k) => d + (Sucher.richtungen[k] ?? Offset.zero));

  bool _taste(KeyEvent? _) {
    if (_richtung != Offset.zero && !_uhr.isActive) {
      _alt = Duration.zero;
      _uhr.start();
    }
    return false;
  }

  void _schiebe(Duration t) {
    final dt = (t - _alt).inMicroseconds / 1e6, d = _richtung;
    _alt = t;
    if (d == Offset.zero) return _uhr.stop();
    widget.onZieh(d / d.distance * 320 * math.min(dt, 0.05));
  }

  void _pruefe() {
    final g = widget.szene.vorschau(widget.rahmen), m = g == 1 ? widget.szene.mangel(widget.rahmen) : null;
    if (g == _guete && m == _mangel) return;
    if (g == 3 && g != _guete) unawaited(HapticFeedback.selectionClick());
    setState(() {
      _guete = g;
      _mangel = m;
    });
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_taste);
    _blick.cancel();
    _uhr.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), t = MSchrift.von(context);
    final amPc = Eingabe.ohneFinger && MRahmen.doppelseite(context);
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onPanUpdate: (d) => widget.onZieh(d.delta),
            onTapUp: (d) => widget.onZieh(d.localPosition - widget.rahmen.center),
            child: CustomPaint(painter: _SucherBild(widget.rahmen, _guete, f.akzentHell)),
          ),
        ),
        if (widget.zeichen)
          Positioned(
            left: widget.rahmen.left,
            width: widget.rahmen.width,
            top: math.max(MediaQuery.paddingOf(context).top + 4, widget.rahmen.top - 34),
            child: IgnorePointer(
              child: Text(
                _guete == 0 ? (widget.szene.film == null ? '' : l.beschattung_film(widget.szene.film!)) : mangeltext(l, _mangel) ?? guetetext(l, _guete),
                textAlign: TextAlign.center,
                style: t.text.copyWith(
                  color: _guete == 3 ? f.akzentHell : Colors.white,
                  fontWeight: FontWeight.w700,
                  shadows: const [Shadow(color: Color(0xFF000000), blurRadius: 6)],
                ),
              ),
            ),
          ),
        SafeArea(
          child: Stack(
            children: [
              Positioned(
                right: 24,
                bottom: 24,
                child: MitTaste(
                  taste: amPc ? const MTaste('Enter', pad: 'A', hell: true) : null,
                  child: RundKnopf(key: const ValueKey('ausloesen'), icon: Icons.camera_rounded, text: l.beschattung_ausloesen, gross: true, riesig: true, an: _guete >= 2, onTap: widget.onAusloesen),
                ),
              ),
              Positioned(
                left: 24,
                bottom: 24 + 10,
                child: MitTaste(
                  taste: amPc ? const MTaste('Esc', pad: 'B', hell: true) : null,
                  child: RundKnopf(key: const ValueKey('kamera-weg'), icon: Icons.close_rounded, text: l.beschattung_kamera_weg, gross: true, onTap: widget.onWeg),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SucherBild extends CustomPainter {
  _SucherBild(this.rahmen, this.guete, this.gold);
  final Rect rahmen;
  final int guete;
  final Color gold;

  @override
  void paint(Canvas c, Size size) {
    c.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(Offset.zero & size)
        ..addRect(rahmen),
      Paint()..color = const Color(0x99060809),
    );
    final farbe = guete >= 2 ? gold : (guete == 1 ? Colors.white : const Color(0xB3FFFFFF));
    final p = Paint()
      ..color = farbe
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = guete == 3 ? 5 : 3;
    const e = 30.0;
    for (final (o, dx, dy) in [(rahmen.topLeft, 1.0, 1.0), (rahmen.topRight, -1.0, 1.0), (rahmen.bottomLeft, 1.0, -1.0), (rahmen.bottomRight, -1.0, -1.0)]) {
      c.drawPath(
        Path()
          ..moveTo(o.dx + e * dx, o.dy)
          ..lineTo(o.dx, o.dy)
          ..lineTo(o.dx, o.dy + e * dy),
        p,
      );
    }
    final m = rahmen.center,
        q = Paint()
          ..color = farbe.withValues(alpha: 0.7)
          ..strokeWidth = 1.4;
    c.drawLine(m.translate(-9, 0), m.translate(9, 0), q);
    c.drawLine(m.translate(0, -9), m.translate(0, 9), q);
    // Drittellinien, ganz leise.
    final d = Paint()
      ..color = const Color(0x1FFFFFFF)
      ..strokeWidth = 1;
    for (final k in const [1 / 3, 2 / 3]) {
      c.drawLine(Offset(rahmen.left + rahmen.width * k, rahmen.top), Offset(rahmen.left + rahmen.width * k, rahmen.bottom), d);
      c.drawLine(Offset(rahmen.left, rahmen.top + rahmen.height * k), Offset(rahmen.right, rahmen.top + rahmen.height * k), d);
    }
  }

  @override
  bool shouldRepaint(_SucherBild alt) => alt.rahmen != rahmen || alt.guete != guete || alt.gold != gold;
}

/// Ein Papierabzug mit weißem Rand.
class Abzug extends StatelessWidget {
  const Abzug(this.aufnahme, {super.key, this.breite = 200, this.unten, this.gewaehlt = false});
  final Aufnahme aufnahme;
  final double breite;
  final String? unten;
  final bool gewaehlt;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context);
    return Semantics(
      image: true,
      label: l.beschattung_bild_von(aufnahme.nr, aufnahme.ort),
      child: Container(
        width: breite,
        padding: EdgeInsets.fromLTRB(breite * 0.045, breite * 0.045, breite * 0.045, unten == null ? breite * 0.12 : breite * 0.04),
        decoration: BoxDecoration(
          color: const Color(0xFFF4EFE4),
          border: Border.all(color: gewaehlt ? f.akzent : const Color(0x00000000), width: 3),
          boxShadow: const [BoxShadow(color: Color(0x99000000), blurRadius: 12, offset: Offset(0, 5))],
        ),
        child: ExcludeSemantics(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AspectRatio(
                aspectRatio: 4 / 3,
                child: aufnahme.bild == null ? const ColoredBox(color: Color(0xFF22262A)) : RawImage(image: aufnahme.bild, fit: BoxFit.cover, filterQuality: FilterQuality.medium, isAntiAlias: true),
              ),
              if (unten case final u?)
                Padding(
                  padding: EdgeInsets.only(top: breite * 0.03),
                  child: Text(
                    u,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: MSchrift.von(context).text.copyWith(color: const Color(0xFF2A2420), fontSize: (breite * 0.075).clamp(12.0, 17.0), height: 1.2),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
