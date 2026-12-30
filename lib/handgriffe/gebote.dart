import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../ermittlung/bausteine.dart' show Sprecher;
import '../game/scene/figure_painter.dart' show FigureLook, aussehenAus;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../stil/stil.dart';
import '../ui/haptics.dart';
import '../ui/widgets/portrait.dart';
import 'aufgabe.dart';
import 'bild/stift.dart';
import 'gebote_spiel.dart';
import 'handgriff.dart';
import 'rahmen.dart';

/// Neben dem Hammer stehen und sehen, wer wirklich bietet ([GeboteSpiel]).
class Gebote extends StatefulWidget {
  const Gebote({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.leute, this.vorher, this.onStand});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;
  final Sprecher? Function(String id)? leute;
  final Object? vorher;
  final ValueChanged<Object>? onStand;

  @override
  State<Gebote> createState() => _GeboteState();
}

class _GeboteState extends AufgabeZustand<Gebote> {
  late final GeboteSpiel _spiel = GeboteSpiel(widget.szene)..uebernimm(widget.vorher);
  late final List<({String name, LookDef look})> _leute = [
    for (final id in _spiel.leute)
      switch (widget.leute?.call(id)) {
        final p? => (name: p.name, look: p.look),
        _ => (name: id, look: const LookDef()),
      },
  ];

  ui.Image? _grund;
  Size _grundMass = Size.zero;

  /// Büsten, einmal gerastert: Blick zum Hammer und Blick zur Seite.
  final Map<(int, bool), ui.Image> _buesten = {};
  double _buestenMass = 0;

  Rect _pult = Rect.zero, _bild = Rect.zero;
  List<Rect> _plaetze = const [];

  double _zeit = 0, _schlag = 9, _pause = 0;

  /// Zuletzt gerufen: 1 bis 3, und wer gerade zu Recht oder zu Unrecht drankam.
  int _ruf = 0;
  String? _getippt;
  bool _recht = false;
  double _blitz = 9;
  int _wahl = -1;
  bool _abgedunkelt = false;
  VoidCallback? _danach;

  @override
  Map<String, Object?> get szene => widget.szene;
  @override
  ValueChanged<HandgriffErgebnis> get onFertig => widget.onFertig;
  @override
  VoidCallback get onZurueck => widget.onZurueck;
  @override
  ValueChanged<Object>? get onStand => widget.onStand;
  @override
  Object? get vorher => widget.vorher;
  @override
  Object get stand => _spiel.stand;
  @override
  bool get richtig => _spiel.fertig;
  @override
  String anleitung(L l) => l.handgriff_gebote_hilfe;
  @override
  void uebernimm() => _spiel.uebernimm(widget.vorher);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    _grund?.dispose();
    _leere();
    super.dispose();
  }

  void _leere() {
    for (final b in _buesten.values) {
      b.dispose();
    }
    _buesten.clear();
  }

  @override
  bool takt(double dt) {
    _zeit += dt;
    _schlag += dt;
    _blitz += dt;
    if (_danach case final d? when _blitz > (ruhig ? 0.3 : 1.3)) {
      _danach = null;
      d();
    }
    if (_pause > 0) {
      _pause -= dt;
    } else if (!ende && !ruhig) {
      final r = _spiel.schritt(dt);
      if (r != null) _rufe(r);
    }
    return !ruhig || _pause > 0 || _blitz < 1.4 || _danach != null;
  }

  void _rufe(int r) {
    _ruf = r;
    if (r == 0) return melde(L.of(context).handgriff_gebote_niemand);
    _schlag = 0;
    Klang.instanz.spiele('klopfen', laut: 0.3 + 0.12 * r, tonhoehe: 0.8);
  }

  @override
  void feiere(VoidCallback danach) => _danach = danach;

  String _name(String wer) {
    final i = _spiel.leute.indexOf(wer);
    return i < 0 ? L.of(context).handgriff_gebote_rahmen : _leute[i].name;
  }

  void _tippe(String wer) {
    if (ende || _pause > 0 || _spiel.fertig) return;
    final g = _spiel.jetzt!;
    _getippt = wer;
    _blitz = 0;
    _ruf = 0;
    _recht = _spiel.tippe(wer);
    if (!_recht) {
      fehler++;
      Haptics.heavy();
      Klang.instanz.spiele('ruettel', laut: 0.4);
      melde(_spiel.proteste[wer] ?? L.of(context).handgriff_gebote_falsch(_name(wer)), sekunden: 7);
      _pause = 0.8;
      return lebe();
    }
    _abgedunkelt = false;
    _schlag = 0;
    _pause = 1.1;
    Haptics.medium();
    Klang.instanz.spiele('klopfen', laut: 0.8, tonhoehe: 0.7);
    merke();
    if (_spiel.fertig) return pruefe();
    if (g.text.isNotEmpty) melde(g.text, sekunden: 11);
    lebe();
  }

  void _finger(Offset o) {
    if (_bild.inflate(10).contains(o)) return _tippe(GeboteSpiel.bild);
    // Vorn sitzt vor hinten.
    for (var i = _plaetze.length - 1; i >= 0; i--) {
      if (_plaetze[i].deflate(_plaetze[i].width * 0.1).contains(o)) return _tippe(_spiel.leute[i]);
    }
  }

  @override
  String? hilf(L l) {
    final g = _spiel.jetzt;
    if (g == null) return null;
    if (!_abgedunkelt) {
      // Erst fällt weg, wer gerade nicht zum Hammer schaut.
      _abgedunkelt = true;
      return g.wer == GeboteSpiel.bild ? l.handgriff_gebote_tipp_bild : l.handgriff_gebote_tipp_blick;
    }
    final text = g.text;
    _pause = 0;
    _tippe(g.wer);
    return text.isEmpty ? l.handgriff_gebote_tipp_blick : text;
  }

  bool _taste(KeyEvent e) {
    if (ende || e is KeyUpEvent) return false;
    final k = e.logicalKey, n = _spiel.ziele.length;
    if (handgriffDruck.contains(k)) {
      if (e is KeyDownEvent && _wahl >= 0) _tippe(_spiel.ziele[_wahl]);
      return true;
    }
    if (!handgriffPfeile.contains(k)) return false;
    final vor = k == LogicalKeyboardKey.arrowRight || k == LogicalKeyboardKey.arrowDown;
    setState(() => _wahl = _wahl < 0 ? 0 : (_wahl + (vor ? 1 : -1)) % n);
    return true;
  }

  // --- Aufbau -------------------------------------------------------------------------

  void _teile(Size g, EdgeInsets polster) {
    final oben = polster.top + HandgriffRahmen.oben, unten = math.max(oben + 250, g.height - polster.bottom - HandgriffRahmen.unten - 40);
    final quer = g.width > (unten - oben) * 1.1;
    _pult = Rect.fromLTRB(0, unten - (quer ? 58 : 74), g.width, g.height);
    final hoch = _pult.top - oben, spalten = quer ? 4 : 3, n = _spiel.leute.length, reihen = (n / spalten).ceil();
    final rand = quer ? math.min(g.width * 0.2, hoch * 0.62) : g.width * 0.19;
    final breit = math.min(g.width - rand - 8, hoch * (quer ? 2.5 : 1.1)), links = math.max(0.0, (g.width - rand - breit) / 2);
    final p = math.min(breit / spalten * 1.3, hoch / (1 + 0.62 * (reihen - 1)) * 0.94), stufe = math.min(p * 0.88, (hoch - p) / math.max(1, reihen - 1));
    _plaetze = [];
    for (var i = 0; i < n; i++) {
      // Hinten sitzen die, die übrig sind.
      final r = (i + reihen * spalten - n) ~/ spalten, erste = math.max(0, r * spalten - (reihen * spalten - n)), viele = math.min(n, (r + 1) * spalten - (reihen * spalten - n)) - erste;
      final klein = 1 - 0.07 * (reihen - 1 - r), versatz = (reihen - 1 - r).isOdd ? breit / spalten * 0.1 : 0.0;
      final m = links + breit * (i - erste + 0.5) / viele * 1.0 + versatz, u = _pult.top + 3 - (reihen - 1 - r) * stufe;
      _plaetze.add(Rect.fromLTWH(m - p * klein / 2, u - p * klein, p * klein, p * klein));
    }
    final h = math.min(hoch * 0.8, rand * 2.6);
    _bild = Rect.fromLTRB(g.width - rand * 0.92, _pult.top - h * 0.98, g.width, _pult.top - h * 0.16);
  }

  ui.Image _bueste(int i, bool hin, double dichte) => _buesten[(i, hin)] ??= () {
    final look = _leute[i].look, v = aussehenAus(FigureLook.fromLook(look)).variante.isEven ? 1.0 : -1.0;
    // Zur Seite, nach oben, in den Schoß: Jeder schaut woanders hin.
    final weg = const [Offset(1.7, 0.1), Offset(-2.4, 0.2), Offset(0.6, 1.2), Offset(-2.2, -0.7), Offset(1.5, -0.8)][i % 5];
    final m = hin ? const Miene(hoch: 0.5, weite: 1.12, winkel: 0.35, blick: Offset(-0.45, 0.1)) : Miene(hoch: weg.dy < 0 ? 0.5 : 0, weite: 0.9, winkel: 0.1, blick: weg);
    final px = _buestenMass * dichte;
    return rastere(Size.square(px), (c) {
      if (!hin && weg.dx.abs() > 1) {
        // Der Kopf neigt sich ein wenig dorthin, wohin er schaut.
        c
          ..translate(px / 2, px)
          ..rotate(0.05 * weg.dx.sign * v)
          ..translate(-px / 2, -px);
      }
      PortraitPainter(look: look, background: false, fein: true, miene: m).paint(c, Size.square(px));
    });
  }();

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = _spiel.jetzt;
    final wer = _wahl < 0 ? null : _spiel.ziele[_wahl];
    return HandgriffRahmen(
      titel: szene.text('titel'),
      auftrag: szene.text('auftrag', anleitung(l)),
      stand: l.handgriff_gebote_stand(_spiel.runde, _spiel.gebote.length),
      onZurueck: onZurueck,
      onTipp: ende || g == null ? null : tipp,
      onTaste: _taste,
      tasten: HandgriffTaste.waehlen(l),
      meldung: meldung ?? (ende ? null : l.handgriff_gebote_hilfe),
      szene: LayoutBuilder(
        builder: (context, box) {
          final gr = box.biggest, dichte = math.min(2.0, MediaQuery.devicePixelRatioOf(context));
          _teile(gr, MediaQuery.paddingOf(context));
          if (_grund == null || _grundMass != gr) {
            _grund?.dispose();
            _grundMass = gr;
            _grund = _maleSaal(gr, dichte);
            _leere();
            _buestenMass = _plaetze.isEmpty ? 100 : _plaetze.last.width;
          }
          return Semantics(
            container: true,
            label: wer == null ? l.handgriff_gebote_hilfe : l.handgriff_gebote_ansage(_name(wer), _spiel.hoch(wer, ruhig: ruhig) > 0.3 ? _spiel.geste(wer).name : 'keine', _spiel.schaut(wer, ruhig: ruhig) ? 'ja' : 'nein'),
            child: GestureDetector(
              key: const Key('saal'),
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTapDown: (d) => _finger(d.localPosition),
              child: CustomPaint(size: gr, painter: _SaalMaler(this, l, dichte)),
            ),
          );
        },
      ),
    );
  }

  // --- Der Saal, einmal gerastert -------------------------------------------------------

  ui.Image _maleSaal(Size g, double k) => rastere(g * k, (c) {
    c.scale(k);
    final s = Stift(c, 404), z = s.z, boden = _plaetze.isEmpty ? _pult.top - 100 : _plaetze.first.bottom - _plaetze.first.height * 0.35, oben = _plaetze.isEmpty ? 120.0 : _plaetze.first.top;
    c.drawRect(Offset.zero & g, Paint()..color = const Color(0xFF35524C));
    for (var x = 0.0; x < g.width; x += 26) {
      c.drawRect(Rect.fromLTWH(x, 0, 13, boden), Paint()..color = const Color(0x0CFFFFFF));
    }
    // Fenster: draußen ist es dunkel, und die Laterne steht im Ahorn.
    final fb = math.min(g.width * 0.17, 150.0), fh = math.max(110.0, (boden - 60) * 0.72), fy = math.max(56.0, oben - fh * 0.62);
    for (final x in [g.width * 0.16, g.width * 0.62]) {
      final f = Rect.fromLTWH(x - fb / 2, fy, fb, fh);
      s.koerper(Path()..addRect(f.inflate(7)), const Color(0xFFE5DCC8), h: 3);
      c
        ..drawRect(f, Paint()..shader = ui.Gradient.linear(f.topCenter, f.bottomCenter, const [Color(0xFF16233E), Color(0xFF39406A), Color(0xFF6A4A56)], const [0, 0.6, 1]))
        ..save()
        ..clipRect(f);
      s.hauch(f.center.translate(fb * 0.2, fh * 0.06), fb * 0.75, const Color(0x99FFC36A));
      for (var i = 0; i < 90; i++) {
        final o = Offset(z.zwischen(f.left, f.right), z.zwischen(f.top, f.top + fh * 0.75));
        c.drawOval(Rect.fromCenter(center: o, width: z.zwischen(6, 13), height: z.zwischen(4, 8)), Paint()..color = const [Color(0xFFC8582E), Color(0xFFE09A3C), Color(0xFF8A3526), Color(0xFFD7B04A)][i % 4].withValues(alpha: 0.75));
      }
      c.restore();
      final p = Paint()..color = const Color(0xFFE5DCC8)..strokeWidth = 5;
      c
        ..drawLine(f.topCenter, f.bottomCenter, p)
        ..drawLine(f.centerLeft, f.centerRight, p);
    }
    // Leere Haken und helle Rechtecke: Die Bilder daneben sind abgehängt.
    for (final (x, b) in [(g.width * 0.39, fb * 0.9), (g.width * 0.84, fb * 0.7)]) {
      final r = Rect.fromCenter(center: Offset(x, fy + fh * 0.42), width: b, height: fh * 0.5);
      c.drawRect(r, Paint()..color = const Color(0x1CFFFFFF));
      s.kreis(r.topCenter.translate(0, 6), 2.4, const Color(0xFFD9B25F));
    }
    // Parkett.
    c.drawRect(Rect.fromLTRB(0, boden, g.width, g.height), Paint()..shader = ui.Gradient.linear(Offset(0, boden), Offset(0, _pult.top), const [Color(0xFF6E4B30), Color(0xFF3C2718)]));
    // Ganz hinten stehen die, die nur zuschauen.
    for (var i = 0; i < 26; i++) {
      final x = (i + z.zwischen(0.2, 0.8)) / 26 * g.width, r = z.zwischen(9, 13), y = boden - r * z.zwischen(1.6, 3), f = misch(const Color(0xFF20302E), const Color(0xFF3B332E), z.naechste());
      c
        ..drawPath(Path()..addRRect(RRect.fromLTRBR(x - r * 1.5, y + r * 0.8, x + r * 1.5, y + r * 5, Radius.circular(r))), Paint()..color = f)
        ..drawCircle(Offset(x, y), r, Paint()..color = ton(f, 0.08));
    }
    c.drawRect(Offset.zero & g, Paint()..shader = ui.Gradient.radial(Offset(g.width * 0.45, _pult.top - 40), g.longestSide * 0.62, const [Color(0x40FFE2A4), Color(0x0AFFE2A4), Color(0xB0050B0C)], const [0, 0.42, 1]));
  });
}

class _SaalMaler extends CustomPainter {
  _SaalMaler(this.z, this.l, this.dichte);

  final _GeboteState z;
  final L l;
  final double dichte;

  static const _gold = Color(0xFFFFD58A), _weiss = Color(0xFFF7F4EC);

  @override
  void paint(Canvas c, Size g) {
    if (z._grund case final b?) c.drawImageRect(b, Offset.zero & Size(b.width.toDouble(), b.height.toDouble()), Offset.zero & g, Paint()..filterQuality = FilterQuality.medium);
    for (final (i, r) in z._plaetze.indexed) {
      if (i > 0 && r.bottom > z._plaetze[i - 1].bottom + 1) _bank(c, i, z._plaetze[i - 1].bottom - r.width * 0.09);
      _person(c, i);
    }
    _bild(c);
    _pult(c);
  }

  /// Die Lehnen der Reihe, die bei [i] anfängt. Sie verdecken, wo die Leute dahinter sitzen.
  void _bank(Canvas c, int i, double oben) {
    final reihe = [for (final r in z._plaetze) if (r.bottom == z._plaetze[i].bottom) r];
    final b = Rect.fromLTRB(reihe.first.left - 6, oben, reihe.last.right + 6, reihe.first.bottom), k = reihe.first.width / 100;
    c
      ..drawRRect(RRect.fromRectAndRadius(b.shift(const Offset(0, -3)), Radius.circular(9 * k)), Paint()..color = const Color(0x55000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5))
      ..drawRRect(RRect.fromRectAndRadius(b, Radius.circular(9 * k)), Paint()..shader = ui.Gradient.linear(b.topCenter, b.bottomCenter, const [Color(0xFF6B4429), Color(0xFF442A1A), Color(0xFF2A1A11)], const [0, 0.3, 1]))
      ..drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(b.left, b.top, b.width, 5 * k), Radius.circular(3 * k)), Paint()..color = const Color(0xFF8E6240));
    for (final r in reihe.skip(1)) {
      final x = r.left + r.width * 0.12;
      c.drawLine(Offset(x, b.top + 5 * k), Offset(x, b.bottom), Paint()..strokeWidth = 1.6..color = const Color(0x66180D06));
    }
  }

  void _person(Canvas c, int i) {
    final r = z._plaetze[i], wer = z._spiel.leute[i], sp = z._spiel, k = r.width / 100;
    final hoch = z._pause > 0 && z._getippt != wer ? 0.0 : sp.hoch(wer, ruhig: z.ruhig), hin = sp.schaut(wer, ruhig: z.ruhig) || z._getippt == wer && z._blitz < 1;
    if (i == 0 || r.bottom == z._plaetze.first.bottom) {
      final lehne = RRect.fromRectAndRadius(Rect.fromLTRB(r.left + r.width * 0.12, r.top + r.height * 0.56, r.right - r.width * 0.12, r.bottom), Radius.circular(8 * k));
      c.drawRRect(lehne, Paint()..color = const Color(0xFF4A2E1C));
    }
    final b = z._bueste(i, hin, dichte);
    final wippen = z.ruhig ? 0.0 : math.sin(z._zeit * (1.1 + i % 3 * 0.2) + i) * 0.5 * k;
    final dunkel = z._abgedunkelt && !hin && z._pause <= 0;
    c
      ..save()
      ..clipRect(Rect.fromLTRB(r.left - r.width * 0.4, 0, r.right + r.width * 0.4, r.bottom + 2))
      ..drawImageRect(b, Offset.zero & Size(b.width.toDouble(), b.height.toDouble()), r.translate(0, wippen), Paint()..filterQuality = FilterQuality.medium..colorFilter = dunkel ? const ColorFilter.mode(Color(0x99101816), BlendMode.srcATop) : null)
      ..translate(r.left, r.top + wippen)
      ..scale(k);
    if (hoch > 0) _geste(c, sp.geste(wer), hoch, z._leute[i].look, i, dunkel);
    c.restore();
    _marke(c, r.center.translate(0, -r.height * 0.06), r.width * 0.42, wer);
  }

  /// Ring um den, den man wählt oder gerade angetippt hat.
  void _marke(Canvas c, Offset m, double r, String wer) {
    final an = z._wahl >= 0 && z._spiel.ziele[z._wahl] == wer;
    if (an) c.drawCircle(m, r, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.4..color = _gold);
    if (z._getippt == wer && z._blitz < 1.2) {
      final a = (1 - z._blitz / 1.2).clamp(0.0, 1.0);
      c.drawCircle(m, r * (1 + 0.12 * (1 - a)), Paint()..style = PaintingStyle.stroke..strokeWidth = 5 * a + 1..color = (z._recht ? _gold : const Color(0xFFE08A7A)).withValues(alpha: a));
    }
  }

  // --- Hände, in Hundertsteln der Büste ---------------------------------------------------

  void _arm(Canvas c, Color stoff, Offset schulter, Offset ellbogen, Offset hand) {
    final p = Path()..moveTo(schulter.dx, schulter.dy)..quadraticBezierTo(ellbogen.dx, ellbogen.dy, hand.dx, hand.dy);
    Paint f(Color x, double w) => Paint()..style = PaintingStyle.stroke..strokeWidth = w..strokeCap = StrokeCap.round..color = x;
    c
      ..drawPath(p, f(ton(stoff, -0.55), 17))
      ..drawPath(p, f(ton(stoff, -0.08), 14.6))
      ..drawPath(p.shift(const Offset(-2.4, -1.4)), f(ton(stoff, 0.14), 5));
  }

  void _hand(Canvas c, Color haut, Offset m, double w, {bool offen = false, bool zeigt = false}) {
    c
      ..save()
      ..translate(m.dx, m.dy)
      ..rotate(w);
    final rand = Paint()..style = PaintingStyle.stroke..strokeCap = StrokeCap.round..color = ton(haut, -0.5), innen = Paint()..style = PaintingStyle.stroke..strokeCap = StrokeCap.round..color = haut;
    void finger(Offset a, Offset b, double d) {
      c
        ..drawLine(a, b, rand..strokeWidth = d + 1.2)
        ..drawLine(a, b, innen..strokeWidth = d);
    }

    if (offen) {
      for (final (x, y) in const [(-6.0, -12.5), (-2.2, -15.0), (1.8, -14.6), (5.4, -12.0)]) {
        finger(Offset(x * 0.7, -4), Offset(x, y), 3.3);
      }
      finger(const Offset(-5, 1), const Offset(-10.4, -4.4), 3.3);
    }
    if (zeigt) finger(const Offset(-2, -3), const Offset(-4.4, -12), 3.6);
    c
      ..drawOval(Rect.fromCenter(center: Offset.zero, width: 13.6, height: 13), Paint()..color = ton(haut, -0.5))
      ..drawOval(Rect.fromCenter(center: Offset.zero, width: 12.4, height: 11.8), Paint()..shader = ui.Gradient.radial(const Offset(-2, -2.4), 10, [ton(haut, 0.25), haut, ton(haut, -0.18)], const [0, 0.5, 1]));
    if (!offen) {
      for (final y in const [-2.4, 0.6, 3.4]) {
        c.drawLine(Offset(-5.4, y), Offset(-1, y + 0.4), Paint()..strokeWidth = 0.8..strokeCap = StrokeCap.round..color = ton(haut, -0.4));
      }
    }
    c.restore();
  }

  void _geste(Canvas c, Geste g, double t, LookDef look, int i, bool dunkel) {
    Color f(String h) => Color(0xFF000000 | int.parse(h.substring(1), radix: 16));
    var stoff = f(look.coat), haut = f(look.skin);
    if (dunkel) {
      stoff = misch(stoff, const Color(0xFF101816), 0.6);
      haut = misch(haut, const Color(0xFF101816), 0.6);
    }
    final w = z.ruhig ? 0.0 : z._zeit;
    // Die Hand kommt von unten herein.
    Offset her(Offset ziel, [Offset von = const Offset(84, 118)]) => Offset.lerp(von, ziel, t)!;
    const schulter = Offset(83, 106);
    switch (g) {
      case Geste.karte:
        final h = her(const Offset(84, 50));
        _arm(c, stoff, schulter, h.translate(12, 32), h.translate(1, 6));
        c
          ..save()
          ..translate(h.dx, h.dy)
          ..rotate(0.09 + 0.03 * math.sin(w * 3))
          ..drawLine(Offset.zero, const Offset(0, -12), Paint()..strokeWidth = 3..color = const Color(0xFF7A4F2C));
        final k = RRect.fromRectAndRadius(Rect.fromCenter(center: const Offset(0, -23), width: 27, height: 21), const Radius.circular(2.4));
        c
          ..drawRRect(k.shift(const Offset(1, 1.6)), Paint()..color = const Color(0x66000000))
          ..drawRRect(k, Paint()..color = _weiss)
          ..drawRRect(k.deflate(1.6), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.8..color = const Color(0xFFB5523C));
        _zahl(c, '${11 + i * 7}', const Offset(0, -23), 13, const Color(0xFF3A2608));
        c.restore();
        _hand(c, haut, h, 0);
      case Geste.buch:
        final h = her(const Offset(83, 52));
        _arm(c, stoff, schulter, h.translate(12, 32), h.translate(1, 6));
        c
          ..save()
          ..translate(h.dx, h.dy)
          ..rotate(-0.12 + 0.03 * math.sin(w * 2.4));
        final s = Stift(c, 5);
        s
          ..koerper(eckPfad(const Offset(1.6, -16), 25, 31, 1), const Color(0xFFEFE6D0), h: 1)
          ..koerper(eckPfad(const Offset(-0.6, -17), 25, 32, 1.4), const Color(0xFF5B6E3A), h: 0.6)
          ..linie(eckPfad(const Offset(-0.6, -17), 19, 25, 0.6), const Color(0xCCE0C070), 0.7);
        for (final y in const [-24.0, -20.0, -16.0]) {
          s.strich(Offset(-7, y), Offset(6, y), const Color(0xCCE0C070), 1);
        }
        c.restore();
        _hand(c, haut, h, 0);
      case Geste.nase:
        final h = her(const Offset(58, 62));
        _arm(c, stoff, schulter, h.translate(26, 24), h.translate(5, 5));
        _hand(c, haut, h.translate(math.sin(w * 9) * 0.9, 0), -0.25, zeigt: true);
      case Geste.winken:
        final h = her(const Offset(86, 44));
        _arm(c, stoff, schulter, h.translate(8, 34), h.translate(0, 7));
        _hand(c, haut, h, z.ruhig ? 0.2 : math.sin(w * 7) * 0.42, offen: true);
      case Geste.faecher:
        final h = her(const Offset(76, 82));
        c
          ..save()
          ..translate(h.dx, h.dy)
          ..rotate(-0.45 + (z.ruhig ? 0 : math.sin(w * 8) * 0.22));
        const farben = [Color(0xFF7A5E96), Color(0xFFA98BC4)];
        for (var n = 0; n < 9; n++) {
          final a = -math.pi / 2 + (n - 4) * 0.235;
          c.drawPath(
            Path()
              ..moveTo(0, 0)
              ..arcTo(Rect.fromCircle(center: Offset.zero, radius: 31), a - 0.12, 0.24, false)
              ..close(),
            Paint()..color = dunkel ? misch(farben[n % 2], const Color(0xFF101816), 0.6) : farben[n % 2],
          );
          c.drawLine(Offset.zero, Offset(math.cos(a), math.sin(a)) * 30, Paint()..strokeWidth = 0.9..color = const Color(0xFFE9D9B0));
        }
        c.restore();
        _arm(c, stoff, schulter, h.translate(14, 14), h.translate(2, 5));
        _hand(c, haut, h, 0);
      case Geste.strecken:
        for (final s in const [-1.0, 1.0]) {
          final h = Offset(50 + s * 38, 118 - 104 * t);
          _arm(c, stoff, Offset(50 + s * 32, 106), h.translate(s * 10, 40), h.translate(0, 7));
          _hand(c, haut, h, s * 0.2);
        }
      case Geste.niesen:
        final h = her(const Offset(54, 72));
        _arm(c, stoff, schulter, h.translate(28, 22), h.translate(6, 4));
        final p = Stift(c, 8 + i).klecks(h.translate(-2, -9), 13, 11, unruhe: 0.13);
        c
          ..drawPath(p, Paint()..color = const Color(0xFFD3D9DE))
          ..drawPath(p.shift(const Offset(-0.8, -0.8)), Paint()..color = _weiss);
        for (final d in const [-5.0, 1.0, 6.0]) {
          c.drawLine(h.translate(d - 2, -17), h.translate(d * 0.4, -3), Paint()..strokeWidth = 0.7..color = const Color(0x667F8A96));
        }
        _hand(c, haut, h, -0.3);
      case Geste.keine || Geste.finger:
        break;
    }
  }

  void _zahl(Canvas c, String t, Offset m, double gross, Color f, {String? familie}) {
    final p = TextPainter(text: TextSpan(text: t, style: TextStyle(fontFamily: familie ?? MSchriftFamilie.ui, fontSize: gross, height: 1, fontWeight: FontWeight.w800, color: f)), textDirection: TextDirection.ltr)..layout();
    p.paint(c, m - Offset(p.width / 2, p.height / 2));
    p.dispose();
  }

  // --- Das Bild von hinten, und wer es hält -------------------------------------------------

  void _bild(Canvas c) {
    final r = z._bild, k = r.width / 100, s = Stift(c, 9);
    // Zwei Hosenbeine unter dem Rahmen. Man sieht sie, wenn man sie sucht.
    for (final x in const [40.0, 62.0]) {
      c
        ..drawRect(Rect.fromLTRB(r.left + (x - 7) * k, r.bottom - 10 * k, r.left + (x + 7) * k, z._pult.top), Paint()..color = const Color(0xFF3B3E42))
        ..drawOval(Rect.fromLTRB(r.left + (x - 13) * k, z._pult.top - 9 * k, r.left + (x + 8) * k, z._pult.top + 3 * k), Paint()..color = const Color(0xFF1B1715));
    }
    // Von der Seite gesehen: links weit weg, rechts ganz nah.
    final h = r.height, a = [Offset(r.left + 14 * k, r.top + h * 0.13), Offset(r.right + 6, r.top - h * 0.06), Offset(r.right + 6, r.bottom + h * 0.08), Offset(r.left + 14 * k, r.bottom - h * 0.07)];
    final rahmen = vieleck(a), m = (a[0] + a[1] + a[2] + a[3]) / 4;
    s
      ..schatten(rahmen, h: 7, staerke: 0.5)
      ..koerper(rahmen, const Color(0xFF9A7440), h: 0, kante: 1.4);
    final innen = vieleck([for (final p in a) Offset.lerp(p, m, 0.13)!]);
    c.drawPath(innen, Paint()..shader = ui.Gradient.linear(innen.getBounds().topLeft, innen.getBounds().bottomRight, const [Color(0xFFD8C7A0), Color(0xFFA8926A)]));
    // Keilrahmen.
    final o = Offset.lerp(a[0], a[1], 0.5)!, u = Offset.lerp(a[3], a[2], 0.5)!;
    s.strich(Offset.lerp(o, u, 0.1)!, Offset.lerp(o, u, 0.9)!, const Color(0xFF7E5C32), 7 * k);
    c.drawPath(innen, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2..color = const Color(0x885A4020));
    // Weiße Handschuhe an der hinteren Kante.
    final hoch = z._spiel.hoch(GeboteSpiel.bild, ruhig: z.ruhig);
    _handschuh(c, Offset(a[0].dx, r.top + h * 0.3), k, hoch);
    _handschuh(c, Offset(a[0].dx, r.bottom - h * 0.22), k, 0);
    _marke(c, Offset(a[0].dx + 6 * k, r.top + h * 0.3), 30 * k, GeboteSpiel.bild);
  }

  void _handschuh(Canvas c, Offset m, double k, double hoch) {
    c
      ..save()
      ..translate(m.dx, m.dy)
      ..scale(k);
    final rand = Paint()..style = PaintingStyle.stroke..strokeCap = StrokeCap.round..color = const Color(0xFF6E7378), f = Paint()..style = PaintingStyle.stroke..strokeCap = StrokeCap.round..color = _weiss;
    void finger(Offset a, Offset b) {
      c
        ..drawLine(a, b, rand..strokeWidth = 9.6)
        ..drawLine(a, b, f..strokeWidth = 8);
    }

    // Handrücken hinter der Kante, die Finger greifen nach vorn.
    c
      ..drawOval(const Rect.fromLTRB(-20, -17, 2, 19), Paint()..color = const Color(0xFF6E7378))
      ..drawOval(const Rect.fromLTRB(-19, -16, 2, 18), Paint()..color = const Color(0xFFE4E4DE));
    for (final (i, y) in const [12.0, 4.0, -4.0].indexed) {
      finger(Offset(-6, y), Offset(11 - i * 0.6, y - 1));
    }
    // Der Zeigefinger.
    final w = -hoch * 1.45, d = Offset(math.cos(w), math.sin(w));
    finger(const Offset(-6, -12), const Offset(-6, -12) + d * (16 + 9 * hoch));
    c.restore();
  }

  // --- Das Pult ---------------------------------------------------------------------------

  void _pult(Canvas c) {
    final r = z._pult, s = Stift(c, 21);
    c
      ..drawRect(Rect.fromLTRB(0, r.top - 5, r.right, r.top + 8), Paint()..color = const Color(0x66000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6))
      ..drawRect(r, Paint()..shader = ui.Gradient.linear(r.topCenter, Offset(r.center.dx, r.top + 130), const [Color(0xFF9A6438), Color(0xFF5A3620), Color(0xFF1E120C)], const [0, 0.35, 1]))
      ..drawRect(Rect.fromLTWH(0, r.top, r.width, 4), Paint()..color = const Color(0xFFC08A52));
    for (var i = 0; i < 7; i++) {
      final y = r.top + 9 + i * i * 2.3;
      c.drawLine(Offset(0, y), Offset(r.width, y + math.sin(i * 2.0) * 4), Paint()..strokeWidth = 1..color = const Color(0x22200E04));
    }
    final m = Offset(r.width * 0.5, r.top);
    // Tafel mit dem Preis.
    final t = Rect.fromCenter(center: Offset(m.dx - math.min(110, r.width * 0.28), r.top + 14), width: 108, height: 54);
    s
      ..koerper(Path()..addRRect(RRect.fromRectAndRadius(t, const Radius.circular(4))), const Color(0xFF6B4526), h: 3, kante: 1)
      ..koerper(Path()..addRect(t.deflate(5)), const Color(0xFF26302C), h: 0, kante: 0);
    _zahl(c, '${z._spiel.preis}', t.center, 30, const Color(0xFFF2EDDD), familie: MSchriftFamilie.papierHand);
    // Der Hammer schlägt bei jedem Ruf auf.
    final sch = z._schlag, heb = z.ruhig || sch > 0.5 ? 0.0 : (sch < 0.16 ? 1 - sch / 0.16 : 0.16 * math.sin((sch - 0.16) / 0.34 * math.pi));
    final h = Offset(m.dx + math.min(70, r.width * 0.2), r.top + 24);
    s.koerper(ovalPfad(h.translate(-34, 8), 46, 13), const Color(0xFF7A4A28), h: 2, kante: 0.8);
    c
      ..save()
      ..translate(h.dx + 44, h.dy + 6)
      ..rotate(0.12 + heb * 0.75);
    final p = Stift(c, 22);
    p
      ..koerper(eckPfad(const Offset(-40, 0), 76, 8, 4), const Color(0xFFA8713E), h: 2, kante: 0.8)
      ..koerper(eckPfad(const Offset(-78, 0), 25, 38, 5), const Color(0xFF8A5229), h: 3, kante: 1)
      ..koerper(eckPfad(const Offset(-78, 0), 27, 7, 1), const Color(0xFFD9B25F), h: 0, kante: 0.8);
    c.restore();
    if (z._ruf > 0 && z._pause <= 0) {
      final text = switch (z._ruf) { 1 => l.handgriff_gebote_ruf_eins, 2 => l.handgriff_gebote_ruf_zwei, _ => l.handgriff_gebote_ruf_drei };
      final a = (1 - (sch - 1.4) / 0.7).clamp(0.0, 1.0);
      if (a > 0) {
        final tp = TextPainter(text: TextSpan(text: text, style: MRohSchrift.titel.copyWith(fontSize: 26, color: _gold.withValues(alpha: a), shadows: [Shadow(color: Colors.black.withValues(alpha: 0.8 * a), blurRadius: 8)])), textDirection: TextDirection.ltr)..layout();
        tp.paint(c, Offset(m.dx + math.min(70, r.width * 0.2) - tp.width / 2 - 12, r.top - 34));
        tp.dispose();
      }
    }
  }

  @override
  bool shouldRepaint(_SaalMaler alt) => true;
}
