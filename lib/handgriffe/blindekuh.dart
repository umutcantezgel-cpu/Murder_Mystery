import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../ermittlung/bausteine.dart' show Sprecher;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../stil/stil.dart';
import '../ui/haptics.dart';
import '../ui/widgets/portrait.dart';
import 'aufgabe.dart';
import 'bild/stift.dart';
import 'bild/untergrund.dart';
import 'blindekuh_spiel.dart';
import 'handgriff.dart';
import 'rahmen.dart';

/// Blinde Kuh ([BlindeKuhSpiel]): Vor den Augen liegt ein Tuch, unten sieht man gerade noch die eigenen Schuhe.
/// Wer ein Geräusch macht, zieht Ringe durchs Dunkel. Man geht hin, hält jemanden am Ärmel fest und errät, wer es ist.
class BlindeKuh extends StatefulWidget {
  const BlindeKuh({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.leute, this.vorher, this.onStand});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;
  final Sprecher? Function(String id)? leute;
  final Object? vorher;
  final ValueChanged<Object>? onStand;

  @override
  State<BlindeKuh> createState() => _BlindeKuhState();
}

class _BlindeKuhState extends AufgabeZustand<BlindeKuh> {
  late final BlindeKuhSpiel _spiel = BlindeKuhSpiel(widget.szene)..uebernimm(widget.vorher);
  final _tasten = <LogicalKeyboardKey>{};

  /// Wohin der Finger zeigt, in Schritten des Feldes.
  Offset? _hin;
  double _schrittweg = 0;
  int _wahl = -1;

  /// Wer gerade erkannt wurde.
  KuhGast? _karte;

  ui.Image? _boden, _tuch;
  Size _mass = Size.zero;
  Rect _platz = Rect.zero;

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
  bool get beschaeftigt => _spiel.gefangen != null || _karte != null;
  @override
  String anleitung(L l) => l.handgriff_kuh_hilfe;
  @override
  void uebernimm() => _spiel.uebernimm(widget.vorher);

  ({String name, LookDef look}) _wer(String id) => switch (widget.leute?.call(id)) {
    final p? => (name: p.name, look: p.look),
    _ => (name: id, look: const LookDef()),
  };

  @override
  void initState() {
    super.initState();
    Klang.instanz.musikWeichen(0.25, const Duration(milliseconds: 900));
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    Klang.instanz.musikWeichen(1, const Duration(milliseconds: 1500));
    _boden?.dispose();
    _tuch?.dispose();
    super.dispose();
  }

  Offset get _zug {
    double achse(LogicalKeyboardKey minus, LogicalKeyboardKey plus) => (_tasten.contains(plus) ? 1.0 : 0) - (_tasten.contains(minus) ? 1 : 0);
    final t = Offset(achse(LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowRight), achse(LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.arrowDown));
    if (t != Offset.zero) return t / t.distance;
    final d = (_hin ?? _spiel.wo) - _spiel.wo;
    return d.distance < 0.12 ? Offset.zero : d / math.max(1, d.distance);
  }

  @override
  bool takt(double dt) {
    if (ende || beschaeftigt) return false;
    final vor = _spiel.gegangen;
    for (final (was, g) in _spiel.schritt(dt, _zug, ruhig: ruhig)) {
      switch (was) {
        case KuhEreignis.ruf || KuhEreignis.ausgewichen:
          final d = g!.wo - _spiel.wo;
          if (was == KuhEreignis.ausgewichen) Klang.instanz.spiele('schritt_stein', laut: 0.7, tonhoehe: 1.25, lage: d.dx / _spiel.feld.width * 1.7);
          final laut = (1 - d.distance / 13).clamp(0.2, 0.9), lage = (d.dx / _spiel.feld.width * 1.7).clamp(-1.0, 1.0);
          // Was mit `szene_` anfängt, liegt als eigene Aufnahme da und läuft nur über `einmal`.
          if (g.klang.startsWith('szene_')) {
            Klang.instanz.einmal(g.klang, laut: laut, lage: lage);
          } else if (g.klang.isNotEmpty) {
            Klang.instanz.spiele(g.klang, laut: laut, lage: lage, spuerbar: false);
          }
        case KuhEreignis.gestossen:
          Haptics.heavy();
          Klang.instanz.spiele('ruettel', laut: 0.45);
          melde(L.of(context).handgriff_kuh_stoss, sekunden: 3);
        case KuhEreignis.gefangen:
          _hin = null;
          _tasten.clear();
          _wahl = -1;
          Haptics.medium();
          Klang.instanz.spiele('regung_stoff', laut: 0.9);
          meldung = null;
      }
    }
    _schrittweg += _spiel.gegangen - vor;
    if (_schrittweg > 0.85) {
      _schrittweg = 0;
      Klang.instanz.spiele('schritt_stein', laut: 0.28, spuerbar: false);
    }
    return true;
  }

  void _taste1(int i) {
    final g = _spiel.gefangen;
    if (g == null || i >= g.tasten.length) return;
    Haptics.light();
    Klang.instanz.spiele('regung_stoff', laut: 0.5, tonhoehe: 1 + 0.12 * (i - 1));
    setState(() => _spiel.ertastet.add(i));
    melde(g.tasten[i], sekunden: 5);
  }

  void _rate(String id) {
    final g = _spiel.gefangen;
    if (g == null || _spiel.ertastet.isEmpty || _spiel.gestrichen.contains(id)) return;
    if (_spiel.rate(id)) {
      Haptics.medium();
      Klang.instanz.spiele('erfolg', laut: 0.5);
      setState(() {
        meldung = null;
        _karte = g;
      });
      return merke();
    }
    fehler++;
    Haptics.heavy();
    Klang.instanz.spiele('ruettel', laut: 0.4);
    melde(g.pech.isEmpty ? L.of(context).handgriff_kuh_falsch : g.pech, wer: g.id);
    lebe();
  }

  void _weiter() {
    setState(() => _karte = null);
    if (richtig) return pruefe();
    lebe();
  }

  @override
  String? hilf(L l) {
    if (_spiel.gefangen case final g?) {
      if (_spiel.ertastet.length < g.tasten.length) {
        _spiel.ertastet.addAll([for (var i = 0; i < g.tasten.length; i++) i]);
        return l.handgriff_kuh_tipp_tasten;
      }
      return switch (_spiel.streiche()) {
        final w? => l.handgriff_kuh_tipp_name(_wer(w).name),
        _ => l.handgriff_kuh_tipp_nur(_wer(g.id).name),
      };
    }
    _spiel.halteFest();
    return l.handgriff_kuh_tipp;
  }

  bool _taste(KeyEvent e) {
    final k = e.logicalKey;
    if (_spiel.gefangen != null) {
      if (e is KeyUpEvent) return false;
      final namen = [for (final w in _spiel.wahl) if (!_spiel.gestrichen.contains(w)) w];
      if (handgriffDruck.contains(k)) {
        if (e is KeyDownEvent && _wahl >= 0) _rate(namen[_wahl % namen.length]);
        return true;
      }
      if (!handgriffPfeile.contains(k)) return false;
      final vor = k == LogicalKeyboardKey.arrowRight || k == LogicalKeyboardKey.arrowDown;
      setState(() => _wahl = _wahl < 0 ? 0 : (_wahl + (vor ? 1 : -1)) % namen.length);
      return true;
    }
    if (!handgriffPfeile.contains(k)) return false;
    e is KeyUpEvent ? _tasten.remove(k) : _tasten.add(k);
    _hin = null;
    lebe();
    return true;
  }

  void _teile(Size g, EdgeInsets polster) {
    final frei = Rect.fromLTRB(polster.left + 8, polster.top + HandgriffRahmen.oben, g.width - polster.right - 8, math.max(polster.top + HandgriffRahmen.oben + 220, g.height - polster.bottom - HandgriffRahmen.unten));
    // Auf einem quer gehaltenen Handy ist das Feld flacher, damit ein Schritt nicht winzig wird.
    final hoch = (frei.height / 34).clamp(5.5, 9.0);
    _spiel.stelleAuf(frei.width > frei.height ? Size((hoch * frei.width / frei.height).clamp(11.0, 18.0), hoch) : Size(9, (9 * frei.height / frei.width).clamp(9.0, 14.0)));
    final k = math.min(frei.width / _spiel.feld.width, frei.height / _spiel.feld.height);
    _platz = Rect.fromCenter(center: frei.center, width: _spiel.feld.width * k, height: _spiel.feld.height * k);
  }

  double get _k => _platz.width / _spiel.feld.width;

  void _bilder(Size g, double dichte) {
    if (_boden != null && _mass == g) return;
    _boden?.dispose();
    _tuch?.dispose();
    _mass = g;
    // Der Steinboden, den man unter dem Tuch hindurch sieht: Platten, Konfetti und die Füße der Säulen.
    _boden = rastere(g * dichte, (c) {
      c.scale(dichte);
      final k = _k, u = k / 9;
      c
        ..save()
        ..scale(u);
      Untergrund(c, g / u, 53).male('stein');
      c.restore();
      final s = Stift(c, 91), z = s.z;
      const bunt = [Color(0xFFE0A33C), Color(0xFFB5483C), Color(0xFF5E8F7B), Color(0xFFE9DFC6), Color(0xFF5B7FA6)];
      for (var i = 0; i < 190; i++) {
        c
          ..save()
          ..translate(z.zwischen(0, g.width), z.zwischen(0, g.height))
          ..rotate(z.zwischen(0, 3))
          ..drawRect(Rect.fromLTWH(0, 0, k * z.zwischen(0.06, 0.13), k * 0.05), Paint()..color = bunt[i % 5].withValues(alpha: 0.85))
          ..restore();
      }
      for (final p in _spiel.saeulen) {
        final o = _platz.topLeft + p * k;
        s.koerper(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: k * 1.36, height: k * 1.36), Radius.circular(k * 0.1))), const Color(0xFF8E877E), h: k * 0.16, kante: 2);
        s.koerper(Path()..addOval(Rect.fromCircle(center: o, radius: k * 0.55)), const Color(0xFFB0A89C), h: k * 0.1, kante: 2);
      }
    });
    // Das Tuch: schwarzes Leinen, durch das hier und da eine Lampe schimmert.
    _tuch = rastere(g * dichte, (c) {
      c.scale(dichte);
      final s = Stift(c, 17), z = s.z;
      c.drawRect(Offset.zero & g, Paint()..color = const Color(0xFF0E0C12));
      for (final (x, y, r, f) in const [(0.16, 0.2, 0.34, 0x30FFB45A), (0.86, 0.34, 0.3, 0x26FF9A4A), (0.3, 0.86, 0.36, 0x22FFC06A), (0.72, 0.72, 0.22, 0x18E05A3C)]) {
        s.hauch(Offset(g.width * x, g.height * y), g.longestSide * r, Color(f));
      }
      for (var i = 0; i < 7; i++) {
        // Falten vom Knoten her.
        final y = g.height * (0.08 + i * 0.14) + z.zwischen(-14, 14);
        final p = Path()
          ..moveTo(0, y)
          ..cubicTo(g.width * 0.3, y + z.zwischen(-26, 26), g.width * 0.7, y + z.zwischen(-26, 26), g.width, y + z.zwischen(-34, 34));
        c
          ..drawPath(p, Paint()..style = PaintingStyle.stroke..strokeWidth = 16..color = const Color(0x2A000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9))
          ..drawPath(p.shift(const Offset(0, -9)), Paint()..style = PaintingStyle.stroke..strokeWidth = 5..color = const Color(0x0EFFE6C8)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
      }
      final faden = Paint()..strokeWidth = 0.6..color = const Color(0x12F2E2CC), quer = Paint()..strokeWidth = 0.6..color = const Color(0x30000000);
      for (var x = 0.0; x < g.width; x += 2.6) {
        c.drawLine(Offset(x, 0), Offset(x, g.height), x % 5.2 < 2.6 ? faden : quer);
      }
      for (var y = 0.0; y < g.height; y += 2.6) {
        c.drawLine(Offset(0, y), Offset(g.width, y), y % 5.2 < 2.6 ? faden : quer);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = _spiel.gefangen;
    return HandgriffRahmen(
      titel: szene.text('titel'),
      auftrag: g != null ? l.handgriff_kuh_wer : szene.text('auftrag', anleitung(l)),
      stand: l.handgriff_fernrohr_stand(_spiel.erkannt.length, _spiel.noetig),
      onZurueck: onZurueck,
      onTipp: ende ? null : tipp,
      onTaste: _taste,
      tasten: g != null ? null : [HandgriffTaste(l.handgriff_tasten_bewegen('').trim())],
      meldung: g != null ? null : meldung,
      werkzeuge: [
        if (g != null)
          for (final (i, (name, icon)) in [(l.handgriff_kuh_horchen, Icons.hearing_outlined), (l.handgriff_kuh_hand, Icons.back_hand_outlined), (l.handgriff_kuh_aermel, Icons.checkroom_outlined)].take(g.tasten.length).indexed)
            HandgriffWerkzeug(name, icon, gewaehlt: _spiel.ertastet.contains(i), onTap: () => _taste1(i)),
      ],
      auflage: switch (_karte) {
        final k? => HandgriffAuflage(
          titel: _wer(k.id).name,
          text: k.antwort,
          wer: k.id,
          bildHoehe: 200,
          bild: CustomPaint(painter: PortraitPainter(look: _wer(k.id).look, background: false, stimmung: PortraitStimmung.freundlich)),
          knopf: l.handgriff_weiter,
          onKnopf: _weiter,
        ),
        _ => null,
      },
      szene: LayoutBuilder(builder: (context, box) {
        final s = box.biggest, dichte = math.min(2.0, MediaQuery.devicePixelRatioOf(context));
        _teile(s, MediaQuery.paddingOf(context));
        _bilder(s, dichte);
        if (g != null) return _tastfeld(l, g, s);
        void zeige(Offset p) {
          if (ende || beschaeftigt) return;
          _hin = (p - _platz.topLeft) / _k;
          lebe();
        }

        void halt() => _hin = null;
        return Semantics(
          container: true,
          label: _ansage(l),
          child: Listener(
            key: const Key('kuh-feld'),
            behavior: HitTestBehavior.opaque,
            onPointerDown: (e) => e.buttons == kPrimaryButton || e.kind != PointerDeviceKind.mouse ? zeige(e.localPosition) : null,
            onPointerMove: (e) => zeige(e.localPosition),
            onPointerUp: (_) => halt(),
            onPointerCancel: (_) => halt(),
            child: RepaintBoundary(child: CustomPaint(size: Size.infinite, painter: _DunkelMaler(this))),
          ),
        );
      }),
    );
  }

  /// Für alle, die sich das Bild vorlesen lassen: wo zuletzt jemand zu hören war.
  String _ansage(L l) {
    final f = _spiel.frei..sort((a, b) => a.alt.compareTo(b.alt));
    if (f.isEmpty) return l.handgriff_kuh_hilfe;
    final d = f.first.ring - _spiel.wo;
    return l.handgriff_kuh_ansage(f.first.ruf, d.dx.abs() > d.dy.abs() ? (d.dx < 0 ? 'links' : 'rechts') : (d.dy < 0 ? 'vorn' : 'hinten'));
  }

  /// Jemand im Dunkeln, darunter, was man hört und fühlt, und die Namen.
  Widget _tastfeld(L l, KuhGast g, Size s) {
    final schrift = MSchrift.von(context), f = MFarben.von(context), quer = s.width > s.height * 1.1;
    final namen = _spiel.wahl, offen = [for (final w in namen) if (!_spiel.gestrichen.contains(w)) w];
    final gefuehlt = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < g.tasten.length; i++)
          AnimatedOpacity(
            duration: MBewegung.normal(context),
            opacity: _spiel.ertastet.contains(i) ? 1 : 0.28,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: MMass.s4),
              child: Text(
                _spiel.ertastet.contains(i) ? g.tasten[i] : [l.handgriff_kuh_horchen, l.handgriff_kuh_hand, l.handgriff_kuh_aermel][i.clamp(0, 2)],
                style: schrift.text.copyWith(color: f.papier),
              ),
            ),
          ),
        const SizedBox(height: MMass.s12),
        Opacity(
          opacity: _spiel.ertastet.isEmpty ? 0.35 : 1,
          child: Wrap(
            spacing: MMass.s8,
            runSpacing: MMass.s8,
            children: [
              for (final w in namen)
                _NamensKnopf(
                  key: Key('kuh-$w'),
                  name: _wer(w).name,
                  look: _wer(w).look,
                  aus: _spiel.gestrichen.contains(w) || _spiel.ertastet.isEmpty,
                  gewaehlt: _wahl >= 0 && offen[_wahl % offen.length] == w,
                  onTap: () => _rate(w),
                ),
            ],
          ),
        ),
      ],
    );
    final haende = Semantics(
      label: l.handgriff_kuh_wer,
      child: LayoutBuilder(
        builder: (context, box) => GestureDetector(
          key: const Key('kuh-haende'),
          behavior: HitTestBehavior.opaque,
          onTapUp: (d) {
            final p = _TastMaler.punkte(box.biggest);
            final i = [for (var i = 0; i < p.length; i++) i]..sort((a, b) => (p[a] - d.localPosition).distance.compareTo((p[b] - d.localPosition).distance));
            _taste1(i.first);
          },
          child: CustomPaint(size: Size.infinite, painter: _TastMaler({..._spiel.ertastet}, g.tasten.length)),
        ),
      ),
    );
    final polster = MediaQuery.paddingOf(context);
    final text = SingleChildScrollView(padding: const EdgeInsets.symmetric(horizontal: MMass.s24, vertical: MMass.s8), child: gefuehlt);
    return CustomPaint(
      painter: _TuchMaler(_tuch!),
      child: Padding(
        padding: EdgeInsets.only(top: polster.top + HandgriffRahmen.oben - 12, bottom: polster.bottom + HandgriffRahmen.unten - 26),
        child: quer
            ? Row(children: [Expanded(flex: 4, child: haende), Expanded(flex: 5, child: Center(child: text))])
            : Column(children: [Expanded(child: haende), ConstrainedBox(constraints: BoxConstraints(maxHeight: s.height * 0.46), child: text)]),
      ),
    );
  }
}

/// Ein kleines Gesicht mit Namen zum Antippen.
class _NamensKnopf extends StatelessWidget {
  const _NamensKnopf({super.key, required this.name, required this.look, required this.aus, required this.gewaehlt, required this.onTap});

  final String name;
  final LookDef look;
  final bool aus, gewaehlt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return Semantics(
      button: true,
      enabled: !aus,
      selected: gewaehlt,
      label: name,
      onTap: aus ? null : onTap,
      excludeSemantics: true,
      child: Opacity(
        opacity: aus ? 0.4 : 1,
        child: Material(
          color: const Color(0xCC1B1820),
          shape: StadiumBorder(side: BorderSide(color: gewaehlt ? f.akzentHell : f.linieStark, width: gewaehlt ? 2 : 1)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: aus ? null : onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 16, 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipOval(child: SizedBox.square(dimension: 42, child: CustomPaint(painter: PortraitPainter(look: look)))),
                  const SizedBox(width: MMass.s8),
                  Text(name, style: MSchrift.von(context).text.copyWith(color: f.papier)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TuchMaler extends CustomPainter {
  const _TuchMaler(this.tuch);

  final ui.Image tuch;

  @override
  void paint(Canvas c, Size g) => c.drawImageRect(tuch, Offset.zero & Size(tuch.width.toDouble(), tuch.height.toDouble()), Offset.zero & g, Paint()..filterQuality = FilterQuality.medium);

  @override
  bool shouldRepaint(_TuchMaler alt) => alt.tuch != tuch;
}

/// Das Feld unter dem Tuch: die eigenen Schuhe, die Ringe der Geräusche und zwei Hände, die tasten.
class _DunkelMaler extends CustomPainter {
  _DunkelMaler(this.z);

  final _BlindeKuhState z;

  static const _gold = Color(0xFFFFD08A);

  @override
  void paint(Canvas c, Size g) {
    final sp = z._spiel, k = z._k, ich = z._platz.topLeft + sp.wo * k;
    final alles = Offset.zero & g;
    _TuchMaler(z._tuch!).paint(c, g);
    // Der Spalt unter dem Tuch wippt mit jedem Schritt.
    final wipp = math.sin(sp.gegangen * 3.7), r = k * 1.28;
    final spalt = Rect.fromCenter(center: ich.translate(0, k * 0.1), width: r * 2.1, height: r * 1.7);
    if (z._boden case final b?) {
      c.saveLayer(spalt.inflate(4), Paint());
      c.drawImageRect(b, Offset.zero & Size(b.width.toDouble(), b.height.toDouble()), alles, Paint()..filterQuality = FilterQuality.medium);
      _schuhe(c, ich, k, sp.richtung, wipp);
      c
        ..drawPaint(
          Paint()
            ..blendMode = BlendMode.dstIn
            ..shader = ui.Gradient.radial(Offset.zero, 1, const [Color(0xFF000000), Color(0xE6000000), Color(0x00000000)], const [0, 0.55, 1], TileMode.clamp, (Matrix4.identity()..translateByDouble(spalt.center.dx, spalt.center.dy, 0, 1)..scaleByDouble(spalt.width / 2, spalt.height / 2, 1, 1)).storage),
        )
        ..restore();
    }
    _haende(c, ich, k, sp.richtung, wipp);
    for (final gast in sp.frei) {
      _ring(c, gast, z._platz.topLeft + gast.ring * k, k, sp.fest == gast);
    }
    if (z._hin case final h?) {
      final p = z._platz.topLeft + h * k;
      c.drawCircle(p, k * 0.16, Paint()..color = const Color(0x55FFE6C0));
    }
  }

  void _schuhe(Canvas c, Offset o, double k, Offset hin, double wipp) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(math.atan2(hin.dx, -hin.dy));
    // Der Mantelsaum, darunter zwei braune Schuhe.
    for (final s in const [-1.0, 1.0]) {
      final m = Offset(s * k * 0.17, -k * (0.12 + 0.2 * wipp * s));
      final p = Path()..addRRect(RRect.fromRectAndCorners(Rect.fromCenter(center: m, width: k * 0.24, height: k * 0.56), topLeft: Radius.circular(k * 0.13), topRight: Radius.circular(k * 0.13), bottomLeft: Radius.circular(k * 0.07), bottomRight: Radius.circular(k * 0.07)));
      c
        ..drawPath(p.shift(Offset(k * 0.04, k * 0.05)), Paint()..color = const Color(0x77000000)..maskFilter = MaskFilter.blur(BlurStyle.normal, k * 0.05))
        ..drawPath(p, Paint()..shader = ui.Gradient.linear(m.translate(-k * 0.12, 0), m.translate(k * 0.12, 0), const [Color(0xFF8A5A34), Color(0xFF4E2F1A)]))
        ..drawLine(m.translate(-k * 0.05, -k * 0.04), m.translate(k * 0.05, -k * 0.04), Paint()..strokeWidth = k * 0.025..color = const Color(0xFFE9D8B8))
        ..drawLine(m.translate(-k * 0.05, k * 0.04), m.translate(k * 0.05, k * 0.04), Paint()..strokeWidth = k * 0.025..color = const Color(0xFFE9D8B8));
    }
    c
      ..drawPath(
        Path()
          ..moveTo(-k * 0.46, k * 0.44)
          ..quadraticBezierTo(0, -k * 0.06, k * 0.46, k * 0.44)
          ..quadraticBezierTo(0, k * 0.72, -k * 0.46, k * 0.44)
          ..close(),
        Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, k * 0.6), const [Color(0xFFC9AE82), Color(0xFF8E7650)]),
      )
      ..restore();
  }

  /// Zwei Hände, nur als Schimmer: Man weiß, wo sie sind, man sieht sie nicht.
  void _haende(Canvas c, Offset o, double k, Offset hin, double wipp) {
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(math.atan2(hin.dx, -hin.dy));
    final p = Paint()..style = PaintingStyle.stroke..strokeCap = StrokeCap.round..strokeWidth = k * 0.05..color = const Color(0x66FFE6C0);
    for (final s in const [-1.0, 1.0]) {
      c
        ..save()
        ..translate(s * k * (0.42 + 0.05 * wipp * s), -k * (1.02 + 0.05 * wipp))
        ..rotate(s * 0.22);
      for (final (x, y) in const [(-0.11, -0.2), (-0.035, -0.26), (0.04, -0.25), (0.11, -0.19)]) {
        c.drawLine(Offset(x * k * 0.8, -k * 0.05), Offset(x * k, y * k), p);
      }
      c
        ..drawLine(Offset(-s * k * 0.1, k * 0.04), Offset(-s * k * 0.21, -k * 0.05), p)
        ..drawOval(Rect.fromCenter(center: Offset(0, k * 0.04), width: k * 0.24, height: k * 0.22), p)
        ..restore();
    }
    c.restore();
  }

  void _ring(Canvas c, KuhGast g, Offset o, double k, bool fest) {
    final t = g.alt / 1.9;
    if (fest) c.drawCircle(o, k * 0.9, Paint()..shader = const RadialGradient(colors: [Color(0x55FFD08A), Color(0x00FFD08A)]).createShader(Rect.fromCircle(center: o, radius: k * 0.9)));
    if (t >= 1 && !z.ruhig) return;
    final a = z.ruhig ? 0.8 : (1 - t) * (1 - t);
    for (var i = 0; i < 3; i++) {
      final r = k * (z.ruhig ? 0.3 + i * 0.24 : 0.22 + (t * 1.5 - i * 0.26).clamp(0.0, 1.5));
      if (r <= k * 0.23 && i > 0) continue;
      c.drawCircle(o, r, Paint()..style = PaintingStyle.stroke..strokeWidth = k * (0.07 - i * 0.017)..color = _gold.withValues(alpha: a * (0.85 - i * 0.24)));
    }
    final text = TextPainter(
      text: TextSpan(text: g.lacht ? L.of(z.context).handgriff_kuh_huch : g.ruf, style: TextStyle(fontFamily: MSchrift.von(z.context).text.fontFamily, fontStyle: FontStyle.italic, fontSize: (k * 0.4).clamp(15.0, 26.0), color: const Color(0xFFFFE9C4).withValues(alpha: math.min(1, a * 1.7)), shadows: const [Shadow(color: Color(0xCC000000), blurRadius: 6)])),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    final x = (o.dx - text.width / 2).clamp(6.0, math.max(6.0, z._mass.width - text.width - 6)).toDouble();
    text.paint(c, Offset(x, o.dy - k * (0.55 + 0.35 * t) - text.height));
    text.dispose();
  }

  @override
  bool shouldRepaint(_DunkelMaler alt) => true;
}

/// Ein Umriss im Dunkeln: ans Ohr halten, die Hand schütteln, den Ärmel fühlen.
class _TastMaler extends CustomPainter {
  _TastMaler(this.ertastet, this.anzahl);

  final Set<int> ertastet;
  final int anzahl;

  static double _mass(Size g) => math.min(g.width * 0.8, g.height * 0.98);

  static List<Offset> punkte(Size g) {
    final k = _mass(g) / 100, o = Offset(g.width / 2 - 50 * k, g.height - 100 * k);
    return [for (final p in const [Offset(66, 24), Offset(25, 86), Offset(82, 66)]) o + p * k];
  }

  @override
  void paint(Canvas c, Size g) {
    final k = _mass(g) / 100;
    c
      ..save()
      ..translate(g.width / 2 - 50 * k, g.height - 100 * k)
      ..scale(k);
    final p = Path()
      ..addOval(const Rect.fromLTRB(36, 8, 64, 44))
      ..addPath(
        Path()
          ..moveTo(44, 38)
          ..lineTo(56, 38)
          ..cubicTo(57, 47, 62, 49, 72, 52)
          ..cubicTo(84, 56, 88, 70, 89, 100)
          ..lineTo(11, 100)
          ..cubicTo(12, 70, 16, 56, 28, 52)
          ..cubicTo(38, 49, 43, 47, 44, 38)
          ..close(),
        Offset.zero,
      );
    c
      ..drawPath(p, Paint()..color = const Color(0x3AFFD9A0)..maskFilter = const MaskFilter.blur(BlurStyle.outer, 5))
      ..drawPath(p, Paint()..shader = ui.Gradient.linear(const Offset(20, 0), const Offset(80, 100), const [Color(0xFF241F29), Color(0xFF0C0A10)]))
      ..restore();
    for (final (i, o) in punkte(g).take(anzahl).indexed) {
      final an = ertastet.contains(i), r = k * (an ? 13 : 9);
      c
        ..drawCircle(o, r * 1.5, Paint()..color = (an ? const Color(0x66FFC878) : const Color(0x33FFC878))..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.7))
        ..drawCircle(o, r * 0.62, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.6..color = const Color(0xFFFFD79A).withValues(alpha: an ? 1 : 0.6));
      i == 0 ? _schall(c, o, k * 0.2, an) : _hand(c, o, k * 0.2, an);
    }
  }

  /// Hier horcht man: drei Bögen, die vom Kopf herkommen.
  void _schall(Canvas c, Offset o, double k, bool an) {
    final f = Paint()..style = PaintingStyle.stroke..strokeCap = StrokeCap.round..strokeWidth = 5.5 * k..color = const Color(0xFFFFE3B8).withValues(alpha: an ? 0.95 : 0.5);
    c.drawCircle(o.translate(-15 * k, 0), 4 * k, Paint()..color = f.color);
    for (final r in const [13.0, 23.0, 33.0]) {
      c.drawArc(Rect.fromCircle(center: o.translate(-15 * k, 0), radius: r * k), -0.75, 1.5, false, f);
    }
  }

  /// Eine Hand, die zufasst.
  void _hand(Canvas c, Offset o, double k, bool an) {
    final f = Paint()..style = PaintingStyle.stroke..strokeCap = StrokeCap.round..strokeWidth = 8 * k..color = const Color(0xFFFFE3B8).withValues(alpha: an ? 0.95 : 0.5);
    for (final (x, y) in const [(-14.0, -20.0), (-5.0, -27.0), (5.0, -26.0), (14.0, -19.0)]) {
      c.drawLine(o + Offset(x * 0.7, -2) * k, o + Offset(x, y) * k, f);
    }
    c
      ..drawLine(o + const Offset(-11, 7) * k, o + const Offset(-24, -4) * k, f)
      ..drawOval(Rect.fromCenter(center: o + const Offset(0, 6) * k, width: 25 * k, height: 23 * k), Paint()..color = f.color);
  }

  @override
  bool shouldRepaint(_TastMaler alt) => alt.ertastet.length != ertastet.length;
}
