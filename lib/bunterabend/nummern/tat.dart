import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../klang/klang.dart';
import '../../l10n/lookup.dart';
import '../../stil/stil.dart';
import '../../ui/als_bild.dart';
import '../zwischen.dart';

String _gastname(L l, Fenstergast g) => switch (g) { Fenstergast.dieb => l.bunt_tat_dieb, Fenstergast.katze => l.bunt_tat_katze, Fenstergast.oma => l.bunt_tat_oma, Fenstergast.geist => l.bunt_tat_geist };

/// Neun Fenster im Dunkeln. Wer den Einbrecher sieht, tippt.
class Tatorthaus extends StatefulWidget {
  const Tatorthaus({super.key, required this.tatort, required this.onAntwort, required this.fertig});
  final Tatort tatort;

  /// Alle Reaktionen zusammen, samt Strafen, in Millisekunden.
  final ValueChanged<int> onAntwort;
  final bool fertig;

  @override
  State<Tatorthaus> createState() => TatorthausState();
}

class TatorthausState extends State<Tatorthaus> with SingleTickerProviderStateMixin {
  late final Ticker _uhr = createTicker(_weiter);

  /// Der wievielte Auftritt läuft oder kommt als Nächstes, und seit wann das Fenster hell oder dunkel ist.
  int _nr = 0;
  bool _hell = false;
  Duration _jetzt = Duration.zero, _seit = Duration.zero;
  int _summe = 0;

  /// Wo es gerade eben noch hell war: Ein Tipp dorthin kommt nur zu spät und kostet nichts.
  int? _eben;

  /// Was an einem Fenster kurz steht, nachdem jemand getippt hat.
  ({int fenster, bool gut, String text})? _zettel;
  Duration _zettelBis = Duration.zero;

  ({int fenster, Fenstergast wer, int pause}) get _auftritt => widget.tatort.auftritte[_nr];

  /// Hinter welchem Fenster gerade der Einbrecher steht.
  int? get siehtDieb => _uhr.isActive && _hell && _auftritt.wer == Fenstergast.dieb ? _auftritt.fenster : null;

  @override
  void dispose() {
    _uhr.dispose();
    super.dispose();
  }

  void _los() {
    Klang.instanz.spiele('schalter');
    unawaited(_uhr.start());
    setState(() {});
  }

  void _weiter(Duration jetzt) {
    _jetzt = jetzt;
    if (_zettel != null && jetzt > _zettelBis) setState(() => _zettel = null);
    final ms = (jetzt - _seit).inMilliseconds;
    if (!_hell && ms >= _auftritt.pause) {
      Klang.instanz.spiele('lampen_an', laut: 0.5, lage: (_auftritt.fenster % 3 - 1) * 0.6);
      setState(() {
        _hell = true;
        _seit = jetzt;
        _eben = null;
      });
    } else if (_hell && ms >= Tatort.hell) {
      if (_auftritt.wer == Fenstergast.dieb) _summe += Tatort.hell;
      _naechster();
    }
  }

  void _naechster() {
    setState(() {
      _hell = false;
      _seit = _jetzt;
      _eben = _auftritt.fenster;
    });
    if (_nr + 1 < widget.tatort.auftritte.length) {
      _nr++;
      return;
    }
    _uhr.stop();
    widget.onAntwort(_summe);
  }

  void _tippe(int fenster) {
    if (!_uhr.isActive) return;
    final l = L.of(context);
    if (_hell && _auftritt.fenster == fenster && _auftritt.wer == Fenstergast.dieb) {
      final ms = (_jetzt - _seit).inMilliseconds;
      _summe += ms;
      Klang.instanz.spiele('foto', laut: 0.8);
      _klebe(fenster, true, l.bunt_sekunden(_zehntel(l, ms)));
      return _naechster();
    }
    if (_eben == fenster && !_hell) return;
    _summe += Tatort.strafe;
    Klang.instanz.spiele('tisch_hupe', laut: 0.6);
    _klebe(fenster, false, _hell && _auftritt.fenster == fenster ? l.bunt_tat_strafe : '+1 s');
  }

  void _klebe(int fenster, bool gut, String text) {
    _zettelBis = _jetzt + const Duration(milliseconds: 900);
    setState(() => _zettel = (fenster: fenster, gut: gut, text: text));
  }

  static String _zehntel(L l, int ms) => l.localeName.startsWith('de') ? (ms / 1000).toStringAsFixed(2).replaceAll('.', ',') : (ms / 1000).toStringAsFixed(2);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), laeuft = _uhr.isActive, f = MFarben.von(context);
    final noch = [for (var i = _nr; i < widget.tatort.auftritte.length; i++) if (widget.tatort.auftritte[i].wer == Fenstergast.dieb) i].length;
    return LayoutBuilder(
      builder: (context, box) {
        const unten = 76.0;
        final b = math.max(180.0, math.min(math.min(box.maxWidth, 520.0), (box.maxHeight - unten) / _Hausmaler.hoehe));
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _Haus(
                breite: b,
                fenster: (i) => _hell && _auftritt.fenster == i ? _auftritt.wer : null,
                huelle: (i, kind) => Semantics(
                  key: ValueKey('tat-fenster-$i'),
                  button: laeuft,
                  label: '${l.bunt_tat_fenster(i + 1)}${_hell && _auftritt.fenster == i ? ', ${_gastname(l, _auftritt.wer)}' : ''}',
                  onTap: laeuft ? () => _tippe(i) : null,
                  excludeSemantics: true,
                  child: _Tippflaeche(onTap: laeuft ? () => _tippe(i) : null, child: kind),
                ),
                zettel: _zettel,
              ),
              SizedBox(
                height: unten,
                child: Center(
                  child: laeuft
                      ? Text(noch == 0 ? '' : l.bunt_tat_noch(noch), style: s.ueberschrift.copyWith(fontSize: 25, height: 1, color: f.akzentHell))
                      : widget.fertig || _nr > 0
                      ? null
                      : MHaupttaste(child: MKnopf(key: const ValueKey('tat-los'), text: l.bunt_tat_los, gross: true, icon: Icons.flashlight_on_rounded, onPressed: _los)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Reagiert schon beim Aufsetzen des Fingers, denn hier zählt jede Zehntelsekunde.
class _Tippflaeche extends StatelessWidget {
  const _Tippflaeche({required this.onTap, required this.child});
  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.opaque,
    onPointerDown: onTap == null ? null : (_) => onTap!(),
    child: Actions(
      actions: {
        if (onTap case final tippen?)
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              tippen();
              return null;
            },
          ),
      },
      child: Focus(
        canRequestFocus: onTap != null,
        child: Builder(
          builder: (context) => DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(border: Border.all(width: 3, color: Focus.of(context).hasPrimaryFocus && FocusManager.instance.highlightMode == FocusHighlightMode.traditional ? MFarben.von(context).akzent : Colors.transparent)),
            child: child,
          ),
        ),
      ),
    ),
  );
}

/// Das Haus am Morgen danach: Alle stehen am Fenster, und einer davon wohnt hier nicht.
class Tatortbild extends StatelessWidget {
  const Tatortbild({super.key, required this.breite});
  final double breite;

  static const _wer = [Fenstergast.katze, null, Fenstergast.oma, null, Fenstergast.dieb, null, Fenstergast.geist, null, Fenstergast.katze];

  @override
  Widget build(BuildContext context) => ExcludeSemantics(child: _Haus(breite: breite, fenster: (i) => _wer[i], huelle: (_, kind) => kind));
}

class _Haus extends StatelessWidget {
  const _Haus({required this.breite, required this.fenster, required this.huelle, this.zettel});
  final double breite;
  final Fenstergast? Function(int i) fenster;
  final Widget Function(int i, Widget kind) huelle;
  final ({int fenster, bool gut, String text})? zettel;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: breite,
    height: breite * _Hausmaler.hoehe,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        const Positioned.fill(child: AlsBild(child: CustomPaint(painter: _Hausmaler()))),
        for (var i = 0; i < Tatort.fenster; i++)
          Positioned.fromRect(
            rect: _Hausmaler.fenster(i, breite),
            child: huelle(i, AlsBild(key: ValueKey(fenster(i)), child: CustomPaint(size: Size.infinite, painter: _Fenstermaler(fenster(i))))),
          ),
        if (zettel case final z?)
          Positioned(
            left: 0,
            right: 0,
            top: _Hausmaler.fenster(z.fenster, breite).bottom - 14,
            child: IgnorePointer(
              child: Align(
                alignment: Alignment((z.fenster % 3 - 1) * 0.8, 0),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(color: z.gut ? MDruck.karteikarte : MDruck.rot, borderRadius: BorderRadius.circular(2), boxShadow: const [BoxShadow(color: Color(0x88000000), blurRadius: 6, offset: Offset(0, 2))]),
                  child: Text(z.text, style: MDruckSchrift.text.copyWith(fontSize: 17, height: 1.2, fontWeight: FontWeight.w700, color: z.gut ? MDruck.tinte : Colors.white)),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

class _Hausmaler extends CustomPainter {
  const _Hausmaler();

  /// So hoch wie breit, mal diesem Wert.
  static const hoehe = 1.12;

  static Rect fenster(int i, double b) => Rect.fromLTWH(b * (0.115 + (i % 3) * 0.275), b * (0.175 + (i ~/ 3) * 0.295), b * 0.22, b * 0.225);

  @override
  void paint(Canvas c, Size s) {
    final b = s.width, h = s.height, wand = Rect.fromLTRB(b * 0.05, b * 0.12, b * 0.95, h * 0.975);
    c
      ..drawOval(Rect.fromCenter(center: Offset(b / 2, h * 0.975), width: b, height: b * 0.06), Paint()..color = const Color(0x73000000))
      ..drawRect(wand, Paint()..shader = ui.Gradient.linear(wand.topCenter, wand.bottomCenter, const [Color(0xFF5B4A78), Color(0xFF3C3158), Color(0xFF2A2342)], const [0, 0.6, 1]));
    // Ein paar Ziegel, wo der Putz ab ist.
    final w = math.Random(4), ziegel = Paint()..color = const Color(0x4DE59A7A);
    for (var i = 0; i < 26; i++) {
      final x = wand.left + w.nextDouble() * wand.width * 0.95, y = wand.top + (w.nextInt(48) + 1) * wand.height / 50;
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, y, b * 0.034, b * 0.013), const Radius.circular(1)), ziegel);
    }
    // Dach mit Ziegelreihen, Schornstein und Mond dahinter.
    final dach = Path()..addPolygon([Offset(0, b * 0.135), Offset(b * 0.12, b * 0.02), Offset(b * 0.88, b * 0.02), Offset(b, b * 0.135)], true);
    c
      ..drawRect(Rect.fromLTWH(b * 0.7, -b * 0.045, b * 0.08, b * 0.09), Paint()..color = const Color(0xFF7A4A45))
      ..drawRect(Rect.fromLTWH(b * 0.688, -b * 0.055, b * 0.104, b * 0.02), Paint()..color = const Color(0xFF9A625A))
      ..drawPath(dach, Paint()..shader = ui.Gradient.linear(Offset(0, b * 0.02), Offset(0, b * 0.135), const [Color(0xFF8E4A55), Color(0xFF5A2B3E)]))
      ..save()
      ..clipPath(dach);
    for (var y = 0; y < 4; y++) {
      for (var x = -1; x < 26; x++) {
        c.drawArc(Rect.fromLTWH(b * (x * 0.04 + (y.isOdd ? 0.02 : 0)), b * (0.012 + y * 0.03), b * 0.04, b * 0.032), 0, math.pi, false, Paint()..style = PaintingStyle.stroke..strokeWidth = b * 0.004..color = const Color(0x66301020));
      }
    }
    c
      ..restore()
      ..drawRect(Rect.fromLTWH(0, b * 0.132, b, b * 0.014), Paint()..color = const Color(0xFFC08A5E));
    // Gesimse zwischen den Stockwerken.
    for (var i = 1; i < 3; i++) {
      final y = fenster(i * 3, b).top - b * 0.043;
      c
        ..drawRect(Rect.fromLTWH(wand.left, y, wand.width, b * 0.012), Paint()..color = const Color(0xFF7C689C))
        ..drawRect(Rect.fromLTWH(wand.left, y + b * 0.012, wand.width, b * 0.008), Paint()..color = const Color(0x66000000));
    }
    // Rahmen und Fensterbänke, jede mit etwas darauf.
    for (var i = 0; i < 9; i++) {
      final r = fenster(i, b);
      c
        ..drawRect(r.inflate(b * 0.013), Paint()..color = const Color(0xFFD9C6A0))
        ..drawRect(Rect.fromLTWH(r.left - b * 0.026, r.bottom + b * 0.008, r.width + b * 0.052, b * 0.018), Paint()..color = const Color(0xFFF0DFBB))
        ..drawRect(Rect.fromLTWH(r.left - b * 0.026, r.bottom + b * 0.026, r.width + b * 0.052, b * 0.007), Paint()..color = const Color(0x73000000));
    }
  }

  @override
  bool shouldRepaint(_Hausmaler alt) => false;
}

class _Fenstermaler extends CustomPainter {
  const _Fenstermaler(this.wer);
  final Fenstergast? wer;

  @override
  void paint(Canvas c, Size s) {
    c
      ..save()
      ..clipRect(Offset.zero & s)
      ..scale(s.width / 100, s.height / 100);
    const alles = Rect.fromLTWH(0, 0, 100, 100);
    if (wer == null) {
      c
        ..drawRect(alles, Paint()..shader = ui.Gradient.linear(Offset.zero, const Offset(100, 100), const [Color(0xFF1B2440), Color(0xFF0D1122)]))
        ..drawPath(Path()..addPolygon(const [Offset(12, 0), Offset(38, 0), Offset(0, 52), Offset(0, 20)], true), Paint()..color = const Color(0x1AFFFFFF));
    } else {
      c.drawRect(alles, Paint()..shader = ui.Gradient.radial(const Offset(50, 40), 80, const [Color(0xFFFFF0B8), Color(0xFFFFCB5C), Color(0xFFD98A32)], const [0, 0.55, 1]));
      switch (wer!) {
        case Fenstergast.dieb:
          _dieb(c);
        case Fenstergast.katze:
          _katze(c);
        case Fenstergast.oma:
          _oma(c);
        case Fenstergast.geist:
          _geist(c);
      }
    }
    // Vorhänge und Fensterkreuz; hell sind die Flügel offen.
    final stoff = Paint()..color = wer == null ? const Color(0xFF3A2C4A) : const Color(0xFFB8455B);
    for (final x in const [0.0, 100.0]) {
      final n = x == 0 ? 1 : -1;
      c.drawPath(
        Path()
          ..moveTo(x, 0)
          ..lineTo(x + n * 26, 0)
          ..quadraticBezierTo(x + n * 24, 40, x + n * 8, 62)
          ..lineTo(x + n * 11, 100)
          ..lineTo(x, 100)
          ..close(),
        stoff,
      );
    }
    c
      ..drawRect(const Rect.fromLTWH(0, 0, 100, 8), stoff)
      ..drawRect(
        alles.deflate(1.5),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..color = const Color(0xFFF0DFBB),
      );
    if (wer == null) {
      final kreuz = Paint()
        ..color = const Color(0xFFD9C6A0)
        ..strokeWidth = 4;
      c
        ..drawLine(const Offset(50, 0), const Offset(50, 100), kreuz)
        ..drawLine(const Offset(0, 46), const Offset(100, 46), kreuz);
    }
    c.restore();
  }

  static Paint _p(int farbe) => Paint()..color = Color(farbe);
  static Paint _strich(int farbe, double dicke) => Paint()
    ..color = Color(farbe)
    ..style = PaintingStyle.stroke
    ..strokeWidth = dicke
    ..strokeCap = StrokeCap.round;

  /// Schiebermütze, Maske, Ringelhemd, Sack.
  static void _dieb(Canvas c) {
    final hemd = Path()
      ..moveTo(20, 100)
      ..quadraticBezierTo(22, 70, 42, 68)
      ..lineTo(58, 68)
      ..quadraticBezierTo(78, 70, 80, 100)
      ..close();
    // Der Sack über der Schulter.
    c
      ..drawOval(const Rect.fromLTWH(60, 46, 38, 48), _p(0xFF8A6A42))
      ..drawOval(const Rect.fromLTWH(64, 50, 26, 34), _p(0xFFA9855A))
      ..drawPath(Path()..addPolygon(const [Offset(62, 58), Offset(56, 46), Offset(70, 44), Offset(74, 54)], true), _p(0xFF8A6A42))
      ..drawPath(hemd, _p(0xFFF3EEE2))
      ..save()
      ..clipPath(hemd);
    for (var y = 74.0; y < 100; y += 10) {
      c.drawLine(Offset(10, y), Offset(90, y), _strich(0xFF24232B, 5));
    }
    c
      ..restore()
      ..drawRect(const Rect.fromLTWH(43, 58, 14, 13), _p(0xFFD9A07A))
      ..drawOval(const Rect.fromLTWH(31, 26, 38, 42), _p(0xFFEBB68F))
      // Stoppeln und ein schiefes Grinsen.
      ..drawArc(const Rect.fromLTWH(33, 40, 34, 28), 0.25, 2.65, true, _p(0x33543A30))
      ..drawArc(const Rect.fromLTWH(42, 50, 18, 11), 0.1, 2.4, false, _strich(0xFF5A2A20, 2.2))
      ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(28, 38, 44, 11), const Radius.circular(5)), _p(0xFF1D1B22))
      ..drawOval(const Rect.fromLTWH(37, 40, 9, 7), _p(0xFFFFFFFF))
      ..drawOval(const Rect.fromLTWH(54, 40, 9, 7), _p(0xFFFFFFFF))
      ..drawCircle(const Offset(43.5, 43.5), 2.2, _p(0xFF111111))
      ..drawCircle(const Offset(60.5, 43.5), 2.2, _p(0xFF111111))
      ..drawPath(
        Path()
          ..moveTo(26, 33)
          ..quadraticBezierTo(28, 13, 52, 13)
          ..quadraticBezierTo(74, 14, 74, 33)
          ..quadraticBezierTo(50, 26, 26, 33),
        _p(0xFF3C4A57),
      )
      ..drawPath(
        Path()
          ..moveTo(20, 35)
          ..quadraticBezierTo(36, 26, 58, 31)
          ..quadraticBezierTo(36, 32, 20, 35),
        _p(0xFF26313B),
      )
      // Die Hand hält den Sack.
      ..drawCircle(const Offset(64, 60), 6.5, _p(0xFFEBB68F));
  }

  static void _katze(Canvas c) {
    final fell = _p(0xFFDF7F38), tief = _strich(0xFFA9541C, 3);
    c
      ..drawPath(
        Path()
          ..moveTo(72, 96)
          ..quadraticBezierTo(98, 88, 84, 60)
          ..quadraticBezierTo(80, 52, 88, 46),
        _strich(0xFFDF7F38, 8),
      )
      ..drawOval(const Rect.fromLTWH(26, 56, 48, 60), fell)
      ..drawOval(const Rect.fromLTWH(38, 70, 24, 40), _p(0xFFFFE9CF))
      ..drawPath(Path()..addPolygon(const [Offset(28, 42), Offset(28, 14), Offset(48, 28)], true), fell)
      ..drawPath(Path()..addPolygon(const [Offset(72, 42), Offset(72, 14), Offset(52, 28)], true), fell)
      ..drawPath(Path()..addPolygon(const [Offset(32, 34), Offset(32, 22), Offset(42, 29)], true), _p(0xFFF4B8A0))
      ..drawPath(Path()..addPolygon(const [Offset(68, 34), Offset(68, 22), Offset(58, 29)], true), _p(0xFFF4B8A0))
      ..drawOval(const Rect.fromLTWH(25, 25, 50, 42), fell)
      ..drawLine(const Offset(50, 27), const Offset(50, 35), tief)
      ..drawLine(const Offset(42, 28), const Offset(44, 35), tief)
      ..drawLine(const Offset(58, 28), const Offset(56, 35), tief)
      ..drawOval(const Rect.fromLTWH(33, 39, 13, 12), _p(0xFFCFE27A))
      ..drawOval(const Rect.fromLTWH(54, 39, 13, 12), _p(0xFFCFE27A))
      ..drawOval(const Rect.fromLTWH(37.6, 39.5, 4, 11), _p(0xFF1C1712))
      ..drawOval(const Rect.fromLTWH(58.6, 39.5, 4, 11), _p(0xFF1C1712))
      ..drawPath(Path()..addPolygon(const [Offset(46.5, 52), Offset(53.5, 52), Offset(50, 56)], true), _p(0xFFB9474A));
    for (final (von, bis) in const [(Offset(40, 56), Offset(20, 53)), (Offset(40, 59), Offset(21, 61)), (Offset(60, 56), Offset(80, 53)), (Offset(60, 59), Offset(79, 61))]) {
      c.drawLine(von, bis, _strich(0xCCFFF6E6, 1.4));
    }
    c.drawPath(
      Path()
        ..moveTo(44, 59)
        ..quadraticBezierTo(47, 63, 50, 57)
        ..quadraticBezierTo(53, 63, 56, 59),
      _strich(0xFF6E3010, 1.8),
    );
  }

  /// Dutt, Brille, lila Strickjacke, und sie winkt.
  static void _oma(Canvas c) {
    c
      ..drawPath(
        Path()
          ..moveTo(18, 100)
          ..quadraticBezierTo(20, 70, 42, 68)
          ..lineTo(58, 68)
          ..quadraticBezierTo(76, 70, 78, 100)
          ..close(),
        _p(0xFF8A68B0),
      )
      ..drawLine(const Offset(74, 90), const Offset(82, 58), _strich(0xFF8A68B0, 12))
      ..drawCircle(const Offset(83, 50), 7.5, _p(0xFFF3C9A8))
      ..drawPath(Path()..addPolygon(const [Offset(40, 68), Offset(50, 82), Offset(60, 68)], true), _p(0xFFF9F2E6))
      ..drawCircle(const Offset(50, 16), 10, _p(0xFFD9D4D0))
      ..drawOval(const Rect.fromLTWH(28, 20, 44, 42), _p(0xFFD9D4D0))
      ..drawOval(const Rect.fromLTWH(32, 28, 36, 42), _p(0xFFF3C9A8))
      ..drawArc(const Rect.fromLTWH(30, 22, 40, 24), math.pi, math.pi, true, _p(0xFFE8E4E0))
      ..drawCircle(const Offset(37, 57), 4.5, _p(0x66E0705A))
      ..drawCircle(const Offset(63, 57), 4.5, _p(0x66E0705A))
      ..drawCircle(const Offset(41.5, 47), 7, _p(0x99FFFFFF))
      ..drawCircle(const Offset(58.5, 47), 7, _p(0x99FFFFFF))
      ..drawCircle(const Offset(41.5, 47), 7, _strich(0xFF7A2A3A, 2))
      ..drawCircle(const Offset(58.5, 47), 7, _strich(0xFF7A2A3A, 2))
      ..drawLine(const Offset(48.5, 47), const Offset(51.5, 47), _strich(0xFF7A2A3A, 2))
      ..drawCircle(const Offset(42, 47.5), 2.3, _p(0xFF2A211B))
      ..drawCircle(const Offset(58, 47.5), 2.3, _p(0xFF2A211B))
      ..drawArc(const Rect.fromLTWH(41, 51, 18, 13), 0.3, 2.5, false, _strich(0xFF9A3A34, 2.4));
  }

  static void _geist(Canvas c) {
    final tuch = Path()
      ..moveTo(20, 100)
      ..quadraticBezierTo(22, 20, 50, 18)
      ..quadraticBezierTo(78, 20, 80, 100)
      ..quadraticBezierTo(74, 90, 68, 98)
      ..quadraticBezierTo(62, 90, 56, 98)
      ..quadraticBezierTo(50, 90, 44, 98)
      ..quadraticBezierTo(38, 90, 32, 98)
      ..quadraticBezierTo(26, 90, 20, 100)
      ..close();
    c
      ..drawPath(tuch.shift(const Offset(3, 2)), _p(0x33402010))
      ..drawPath(tuch, Paint()..shader = ui.Gradient.linear(const Offset(22, 0), const Offset(80, 0), const [Color(0xFFFFFFFF), Color(0xFFF2F4FA), Color(0xFFC3CBE0)], const [0, 0.5, 1]))
      ..drawPath(
        Path()
          ..moveTo(34, 62)
          ..quadraticBezierTo(31, 76, 33, 90),
        _strich(0x55808CB0, 2),
      )
      ..drawPath(
        Path()
          ..moveTo(64, 64)
          ..quadraticBezierTo(68, 78, 65, 90),
        _strich(0x55808CB0, 2),
      )
      ..drawOval(const Rect.fromLTWH(37, 38, 9, 14), _p(0xFF20233A))
      ..drawOval(const Rect.fromLTWH(54, 38, 9, 14), _p(0xFF20233A))
      ..drawCircle(const Offset(42.6, 42), 1.8, _p(0xFFFFFFFF))
      ..drawCircle(const Offset(59.6, 42), 1.8, _p(0xFFFFFFFF))
      ..drawOval(const Rect.fromLTWH(45, 57, 10, 12), _p(0xFF20233A));
  }

  @override
  bool shouldRepaint(_Fenstermaler alt) => alt.wer != wer;
}
