import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../alibi/auftritt.dart' show Kopf;
import '../l10n/lookup.dart';
import '../stil/fokus_rahmen.dart' show FokusRahmen;
import '../stil/stil.dart';
import 'aufgabe.dart' show Seite;
import 'farben.dart';
import 'nacht.dart';
import 'schicht.dart';
import 'wachbild.dart';

/// Die inneren 400 mal 400 der Bühne sind immer ganz zu sehen.
class Buehnenfeld {
  Buehnenfeld(this.groesse) {
    mass = math.min(groesse.width, groesse.height) / 400;
    final b = groesse.width / mass, h = groesse.height / mass;
    ganz = Rect.fromLTWH(200 - b / 2, 200 - h / 2, b, h);
  }
  final Size groesse;
  late final double mass;
  late final Rect ganz;

  Offset zurBuehne(Offset p) => p / mass + ganz.topLeft;
  void stelle(Canvas c) {
    c.scale(mass);
    c.translate(-ganz.left, -ganz.top);
  }
}

class _Uhr extends ChangeNotifier {
  void tick() => notifyListeners();
}

/// Die Bühne einer Aufgabe: das Zimmer, die Leitung zur anderen Person, die eigenen Zurufe, der Lärm.
class Nachtbuehne extends StatefulWidget {
  const Nachtbuehne({super.key, required this.schicht, required this.namen, required this.wirt, required this.onFertig, required this.onRaus, required this.onHilfe, this.steht = false, this.hilfe});
  final Schicht schicht;
  final List<String> namen;
  final Gast wirt;

  /// Kurz nachdem das Zimmer geschafft ist.
  final VoidCallback onFertig, onRaus;

  /// Oma macht es, das kostet einen Stern. `null`, solange man es selbst versuchen soll.
  final VoidCallback? onHilfe;

  /// Jemand ist aufgewacht oder gerade nicht da: Alles hält den Atem an.
  final bool steht;

  /// Was statt Omas Angebot auf dem Knopf für [onHilfe] steht.
  final String? hilfe;

  /// Nach dieser Zeit bietet Oma an, es selbst zu machen.
  static const geduld = 100.0;

  @override
  State<Nachtbuehne> createState() => NachtbuehneState();
}

class NachtbuehneState extends State<Nachtbuehne> with SingleTickerProviderStateMixin {
  final _uhr = _Uhr(), _fokus = FocusNode(debugLabel: 'Einbruch', skipTraversal: true);
  late final Ticker _ticker;
  late final AppLifecycleListener _ruht;
  Duration _zuletzt = Duration.zero;
  final _finger = <int>{};
  final _gehalten = <Seite>{};
  final _kulisse = _Kulisse();
  bool _pause = false, _vorbei = false, _hilfe = false;
  Buehnenfeld? _feld;

  /// Welcher Knopf für Taste und Controller gerade vorn liegt.
  int _vorn = 0;
  String? _eben;
  Timer? _ebenUhr;

  Schicht get s => widget.schicht;
  Nachttisch get n => s.tisch();

  /// Nur für Bilder und Tests.
  Buehnenfeld? get feld => _feld;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick)..start();
    _ruht = AppLifecycleListener(onHide: () => _halte(true));
    s.addListener(_neu);
    MFokus.beiZurueck(_fokus, _rufe);
  }

  @override
  void didUpdateWidget(Nachtbuehne oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.schicht != s) {
      oldWidget.schicht.removeListener(_neu);
      s.addListener(_neu);
    }
    if (widget.steht) _lasse();
  }

  @override
  void dispose() {
    s.removeListener(_neu);
    _ebenUhr?.cancel();
    _ruht.dispose();
    _ticker.dispose();
    _uhr.dispose();
    _fokus.dispose();
    _kulisse.dispose();
    super.dispose();
  }

  void _neu() {
    if (!mounted) return;
    // Ein Zug kann mitten im Bild ankommen.
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? setState(() {}) : null);
    } else {
      setState(() {});
    }
  }

  String _bild = '';

  void _tick(Duration jetzt) {
    final dt = _zuletzt == Duration.zero ? 0.0 : math.min(0.05, (jetzt - _zuletzt).inMicroseconds / 1e6);
    _zuletzt = jetzt;
    if (widget.steht) return;
    s.vergeht(dt);
    if (s.danach case final d? when d > 1.5 && !_vorbei) {
      _vorbei = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? widget.onFertig() : null);
    }
    // Schild und Knöpfe liegen neben der Bühne und werden nur neu gebaut, wenn sich etwas daran ändert.
    final p = s.posten, bild = '${p.schild}|${p.rufe}|${p.wahl}', hilfe = widget.onHilfe != null && s.dauer > Nachtbuehne.geduld;
    if (bild != _bild || hilfe != _hilfe) {
      if (bild != _bild) _vorn = 0;
      _bild = bild;
      _hilfe = hilfe;
      setState(() {});
    }
    _uhr.tick();
  }

  void _halte(bool an) {
    if (_pause == an || _vorbei || !mounted) return;
    setState(() => _pause = an);
    s.pausiere(an);
    if (an) {
      _lasse();
      _ticker.stop();
    } else {
      _zuletzt = Duration.zero;
      _ticker.start();
      _fokus.requestFocus();
    }
  }

  void _lasse() {
    _finger.clear();
    _gehalten.clear();
    final h = s.posten.h
      ..x = 0
      ..y = 0;
    if (h.unten) {
      h.unten = false;
      s.posten.los();
    }
  }

  bool get _taub => _pause || widget.steht || s.geschafft;

  // --- Hände ------------------------------------------------------------------------

  void _ab(PointerDownEvent e) {
    if (e.kind == PointerDeviceKind.mouse && e.buttons != 1) return;
    _fokus.requestFocus();
    if (_taub || _feld == null) return;
    _finger.add(e.pointer);
    _druck(_feld!.zurBuehne(e.localPosition));
  }

  void _druck(Offset? wo) {
    final h = s.posten.h;
    if (wo != null) h.zeiger = wo;
    h
      ..tasten = wo == null
      ..unten = true;
    s.posten.druck(wo);
  }

  void _bewegt(PointerMoveEvent e) {
    if (_taub || !_finger.contains(e.pointer)) return;
    final wo = _feld!.zurBuehne(e.localPosition), h = s.posten.h
      ..tasten = false;
    h.zeiger = wo;
    s.posten.zug(wo, wo - _feld!.zurBuehne(e.localPosition - e.localDelta));
  }

  void _auf(PointerEvent e) {
    if (!_finger.remove(e.pointer) || _finger.isNotEmpty) return;
    s.posten.h.unten = false;
    s.posten.los();
  }

  void _schwebt(PointerHoverEvent e) {
    if (_taub || _feld == null) return;
    s.posten.h
      ..zeiger = _feld!.zurBuehne(e.localPosition)
      ..tasten = false;
  }

  static final _pfeile = {LogicalKeyboardKey.arrowLeft: Seite.links, LogicalKeyboardKey.arrowRight: Seite.rechts, LogicalKeyboardKey.arrowUp: Seite.hoch, LogicalKeyboardKey.arrowDown: Seite.runter};
  static final _wasd = {PhysicalKeyboardKey.keyA: Seite.links, PhysicalKeyboardKey.keyD: Seite.rechts, PhysicalKeyboardKey.keyW: Seite.hoch, PhysicalKeyboardKey.keyS: Seite.runter};
  static final _ok = {LogicalKeyboardKey.enter, LogicalKeyboardKey.numpadEnter, LogicalKeyboardKey.gameButtonA, LogicalKeyboardKey.space, LogicalKeyboardKey.keyE};

  KeyEventResult _taste(FocusNode node, KeyEvent e) {
    if (_pause || widget.steht || !(ModalRoute.of(context)?.isCurrent ?? true)) return KeyEventResult.ignored;
    if (s.geschafft) return _ok.contains(e.logicalKey) ? KeyEventResult.handled : KeyEventResult.ignored;
    if (_beiDenRufen) {
      if (e is KeyDownEvent && e.logicalKey == LogicalKeyboardKey.arrowUp) return _rufe() ? KeyEventResult.handled : KeyEventResult.ignored;
      return KeyEventResult.ignored;
    }
    final p = s.posten, nurWahl = p.wahl.isNotEmpty;
    if (_pfeile[e.logicalKey] ?? _wasd[e.physicalKey] case final Seite w?) {
      if (nurWahl) {
        if (e is! KeyUpEvent) _blaettere((w.x + w.y).round());
        return KeyEventResult.handled;
      }
      if (e is KeyRepeatEvent) return KeyEventResult.handled;
      e is KeyUpEvent ? _gehalten.remove(w) : _gehalten.add(w);
      p.h
        ..x = _gehalten.fold(0, (a, b) => a + b.x)
        ..y = _gehalten.fold(0, (a, b) => a + b.y);
      if (e is KeyDownEvent) {
        p.h.tasten = true;
        p.wisch(w);
      }
      return KeyEventResult.handled;
    }
    if (_ok.contains(e.logicalKey)) {
      if (nurWahl) {
        if (e is KeyDownEvent) _sende(_vorn);
      } else if (e is KeyDownEvent) {
        _druck(null);
      } else if (e is KeyUpEvent) {
        p.h.unten = false;
        p.los();
      }
      return KeyEventResult.handled;
    }
    if (e is! KeyDownEvent) return KeyEventResult.ignored;
    final ziffer = e.logicalKey.keyId - LogicalKeyboardKey.digit1.keyId, num = e.logicalKey.keyId - LogicalKeyboardKey.numpad1.keyId;
    for (final z in [ziffer, num]) {
      if (z >= 0 && z < p.wahl.length + p.rufe.length) {
        _sende(z);
        return KeyEventResult.handled;
      }
    }
    switch (e.logicalKey) {
      // X und Y am Controller: blättern und rufen.
      case LogicalKeyboardKey.keyL:
        _blaettere(1);
      case LogicalKeyboardKey.keyN:
        _sende(_vorn);
      case LogicalKeyboardKey.pause:
        _halte(true);
      case _:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  bool get _beiDenRufen => Eingabe.fernbedienung.value && _fokus.hasFocus && !_fokus.hasPrimaryFocus;

  /// Mit der Fernbedienung führt Zurück zu den Zurufen und wieder zur Aufgabe: Blättern und Rufen haben dort keine Tasten.
  bool _rufe() {
    final ziel = _fokus.hasPrimaryFocus ? MFokus.naechster(_fokus, _fokus.rect.bottomCenter, nebensachen: false) : _fokus;
    if (ziel == null || s.posten.rufe.isEmpty) return false;
    FokusRahmen.waehle(ziel);
    return true;
  }

  void _blaettere(int um) {
    final alle = s.posten.wahl.length + s.posten.rufe.length;
    if (alle > 0) setState(() => _vorn = (_vorn + um) % alle);
  }

  /// Erst die Antworten, dann die Zurufe, in einer Zählung.
  void _sende(int i) {
    if (_taub) return;
    final p = s.posten;
    if (i < p.wahl.length) return p.waehle(i);
    final ruf = p.rufe.elementAtOrNull(i - p.wahl.length);
    if (ruf == null) return;
    s.rufe(ruf);
    _ebenUhr?.cancel();
    setState(() => _eben = ruf);
    _ebenUhr = Timer(const Duration(milliseconds: 260), () => mounted ? setState(() => _eben = null) : null);
  }

  // --- Bild -------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return MZurueck(
      onZurueck: () => _pause ? widget.onRaus() : _halte(true),
      child: Scaffold(
        backgroundColor: Nacht.tief,
        body: Focus(
          focusNode: _fokus,
          autofocus: true,
          onKeyEvent: _taste,
          child: Stack(
            fit: StackFit.expand,
            children: [
              SafeArea(
                child: LayoutBuilder(
                  builder: (context, box) {
                    final quer = box.maxWidth > box.maxHeight * 1.1;
                    if (quer) {
                      final neben = (box.maxWidth - box.maxHeight).clamp(250.0, 460.0);
                      return Row(
                        children: [
                          Expanded(child: _buehne(context, ruf: true)),
                          SizedBox(
                            width: neben,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _kopfzeile(context, l),
                                  Expanded(
                                    child: Center(
                                      child: SingleChildScrollView(
                                        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [_schild(context, 21), const SizedBox(height: 12), _knoepfe(context, l, quer: true)]),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(padding: const EdgeInsets.fromLTRB(12, 8, 12, 6), child: _kopfzeile(context, l)),
                        Expanded(child: _buehne(context, ruf: true)),
                        ConstrainedBox(
                          constraints: BoxConstraints(maxHeight: box.maxHeight * 0.42),
                          child: SingleChildScrollView(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
                              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [_schild(context, 18), _knoepfe(context, l, quer: false)]),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              if (_pause) _pausenblatt(context, l),
            ],
          ),
        ),
      ),
    );
  }

  Widget _kopfzeile(BuildContext context, L l) {
    final t = n, alle = t.plan.stationen.length;
    return Row(
      children: [
        Semantics(
          button: true,
          label: l.but_pause,
          excludeSemantics: true,
          child: MTipp(
            key: const ValueKey('nacht-pause'),
            onTap: () => _halte(true),
            child: const DecoratedBox(
              decoration: BoxDecoration(color: Nacht.wandHell, shape: BoxShape.circle),
              child: SizedBox.square(dimension: 48, child: Icon(Icons.pause_rounded, size: 28, color: Nacht.papier)),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Semantics(
            label: l.ein_zimmer_von(s.station + 1, alle),
            child: CustomPaint(size: const Size(double.infinity, 22), painter: _Weg(s.station, alle, s.geschafft ? 1 : t.station == s.station ? t.aufgabe?.anteil ?? 0 : 1)),
          ),
        ),
        if (!s.akte) ...[const SizedBox(width: 10), Laermzeiger(laerm: t.laerm, wirt: widget.wirt)],
      ],
    );
  }

  Widget _buehne(BuildContext context, {required bool ruf}) => Stack(
    fit: StackFit.expand,
    children: [
      Semantics(
        label: s.posten.ansage,
        child: Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: _ab,
          onPointerMove: _bewegt,
          onPointerUp: _auf,
          onPointerCancel: _auf,
          onPointerHover: _schwebt,
          child: LayoutBuilder(
            builder: (context, box) {
              final f = _feld = Buehnenfeld(box.biggest);
              return RepaintBoundary(
                child: ClipRect(child: CustomPaint(size: box.biggest, willChange: true, painter: _Maler(s, f, _kulisse, MediaQuery.devicePixelRatioOf(context), _uhr))),
              );
            },
          ),
        ),
      ),
      Positioned(left: 10, right: 10, top: 8, child: IgnorePointer(child: _funk(context))),
      if (_hilfe && !s.geschafft)
        Positioned(
          right: 10,
          bottom: 10,
          child: MKnopf(key: const ValueKey('nacht-hilfe'), text: widget.hilfe ?? L.of(context).ein_hilfe, art: MKnopfArt.zweit, icon: s.akte ? Icons.skip_next_rounded : Icons.elderly_woman_rounded, onPressed: widget.onHilfe),
        ),
    ],
  );

  Widget _funk(BuildContext context) {
    final l = L.of(context);
    if (s.pausen.firstOrNull case final p?) return Funkblase(text: l.ein_pause_bei(widget.namen[p]), look: s.looks[p], oma: false);
    if (s.spruch case final f?) return Funkblase(key: ValueKey(f.nr), text: f.text, look: s.looks[f.platz], oma: !s.akte && n.leute[f.platz].$1 == Nachttisch.oma, gross: f.ruf);
    return const SizedBox.shrink();
  }

  Widget _schild(BuildContext context, double gross) => switch (s.posten.schild) {
    null => const SizedBox.shrink(),
    final text => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        liveRegion: true,
        child: DecoratedBox(
          decoration: BoxDecoration(color: Nacht.papier, borderRadius: BorderRadius.circular(6), boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 8, offset: Offset(0, 3))]),
          child: Padding(padding: const EdgeInsets.fromLTRB(16, 11, 16, 12), child: Text(text, style: MDruckSchrift.text.copyWith(fontSize: gross, height: 1.25, fontWeight: FontWeight.w600))),
        ),
      ),
    ),
  };

  Widget _knoepfe(BuildContext context, L l, {required bool quer}) {
    final p = s.posten, zahlen = Eingabe.tastatur;
    Widget knopf(int i, String text, {required bool antwort, String? ruf}) => Rufknopf(
      key: ValueKey(antwort ? 'nacht-wahl-$i' : 'nacht-ruf-$ruf'),
      text: text,
      nummer: zahlen && i < 9 ? i + 1 : null,
      antwort: antwort,
      vorn: _vorn == i && (Eingabe.pad.value && (antwort || !Eingabe.fernbedienung.value) || antwort && zahlen),
      an: ruf != null && ruf == _eben,
      onTap: () {
        if (_beiDenRufen) _rufe();
        _sende(i);
      },
    );
    if (s.geschafft) return const SizedBox(height: 56);
    final w = p.wahl.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, a) in p.wahl.indexed) Padding(padding: const EdgeInsets.only(bottom: 8), child: knopf(i, a, antwort: true)),
        if (p.rufe.isNotEmpty) Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [for (final (i, r) in p.rufe.indexed) knopf(w + i, s.knopfworte(r), antwort: false, ruf: r)]),
        if (p.rufe.isEmpty && w == 0) const SizedBox(height: 56),
      ],
    );
  }

  Widget _pausenblatt(BuildContext context, L l) => Positioned.fill(
    child: MFokusFang(
      child: ColoredBox(
        color: const Color(0xE60B1026),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(MMass.s24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l.but_pause, textAlign: TextAlign.center, style: MSchrift.von(context).titel.copyWith(fontSize: 40, color: Nacht.papier)),
                  const SizedBox(height: MMass.s12),
                  Text(
                    s.zimmerdienst ? s.vorrat.anleitung(n.zimmer.$1, s.rolle, akte: s.akte) : l.ein_wache_text,
                    textAlign: TextAlign.center,
                    style: MSchrift.von(context).text.copyWith(fontSize: 19, height: 1.35, color: Nacht.blass),
                  ),
                  const SizedBox(height: MMass.s24),
                  MKnopf(key: const ValueKey('nacht-weiter'), text: l.but_weiter, icon: Icons.play_arrow_rounded, gross: true, onPressed: () => _halte(false)),
                  const SizedBox(height: MMass.s12),
                  if (widget.onHilfe != null) ...[
                    MKnopf(
                      key: const ValueKey('nacht-hilfe-pause'),
                      text: widget.hilfe ?? l.ein_hilfe,
                      icon: s.akte ? Icons.skip_next_rounded : Icons.elderly_woman_rounded,
                      art: MKnopfArt.zweit,
                      onPressed: () {
                        _halte(false);
                        widget.onHilfe!();
                      },
                    ),
                    const SizedBox(height: MMass.s12),
                  ],
                  MKnopf(key: const ValueKey('nacht-raus'), text: s.akte ? l.haende_spaeter : l.ein_heim, icon: Icons.logout_rounded, art: MKnopfArt.leise, onPressed: widget.onRaus),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Ein Zuruf oder eine Antwort zum Antippen.
class Rufknopf extends StatelessWidget {
  const Rufknopf({super.key, required this.text, required this.onTap, this.nummer, this.antwort = false, this.vorn = false, this.an = false});
  final String text;
  final VoidCallback onTap;
  final int? nummer;
  final bool antwort, vorn, an;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: text,
    excludeSemantics: true,
    child: MTipp(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 90),
        constraints: const BoxConstraints(minHeight: 50, minWidth: 74),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: an ? Nacht.lampe : (antwort ? Nacht.papier : Nacht.wandHell),
          borderRadius: antwort ? BorderRadius.circular(10) : const BorderRadius.only(topLeft: Radius.circular(22), topRight: Radius.circular(22), bottomLeft: Radius.circular(22), bottomRight: Radius.circular(5)),
          border: Border.all(color: vorn ? Nacht.lampe : (antwort ? Nacht.papier : Nacht.kante), width: vorn ? 3.5 : 1.5),
        ),
        child: Row(
          mainAxisSize: antwort ? MainAxisSize.max : MainAxisSize.min,
          children: [
            if (nummer case final z?) ...[
              Text('$z', style: MDruckSchrift.text.copyWith(fontSize: 15, fontWeight: FontWeight.w700, color: antwort ? const Color(0xFF6B5B45) : Nacht.blass)),
              const SizedBox(width: 10),
            ],
            Flexible(
              child: Text(text, style: MDruckSchrift.text.copyWith(fontSize: antwort ? 18 : 19, height: 1.2, fontWeight: FontWeight.w700, color: an || antwort ? Nacht.tinte : Nacht.papier)),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Was die andere Person gerade gerufen hat.
class Funkblase extends StatelessWidget {
  const Funkblase({super.key, required this.text, required this.look, required this.oma, this.gross = false});
  final String text;
  final LookDef look;
  final bool oma, gross;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    label: text,
    excludeSemantics: true,
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: MediaQuery.disableAnimationsOf(context) ? 1 : 0.7, end: 1),
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutBack,
      builder: (context, g, kind) => Transform.scale(scale: g, alignment: Alignment.topLeft, child: kind),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (oma) const Omakopf(groesse: 64) else Kopf((look: look, name: ''), Nacht.lampe, groesse: 58, name: false),
          const SizedBox(width: 8),
          Flexible(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  color: Nacht.papier,
                  borderRadius: BorderRadius.only(topLeft: Radius.circular(4), topRight: Radius.circular(16), bottomLeft: Radius.circular(16), bottomRight: Radius.circular(16)),
                  boxShadow: [BoxShadow(color: Color(0x77000000), blurRadius: 9, offset: Offset(0, 3))],
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(15, 9, 17, 10),
                  child: Text(text, style: MDruckSchrift.text.copyWith(fontSize: gross ? 26 : 18, height: 1.2, fontWeight: gross ? FontWeight.w800 : FontWeight.w600)),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Oma mit dem Hörer vom Funkgerät am Ohr.
class Omakopf extends StatelessWidget {
  const Omakopf({super.key, required this.groesse, this.miene = Miene.froh});
  final double groesse;
  final Miene miene;

  @override
  Widget build(BuildContext context) => RepaintBoundary(child: CustomPaint(size: Size.square(groesse), painter: _Omamaler(miene)));
}

class _Omamaler extends CustomPainter {
  const _Omamaler(this.miene);
  final Miene miene;

  @override
  void paint(Canvas c, Size g) {
    final m = g.center(Offset.zero), r = g.width / 2;
    c.save();
    c.clipPath(Path()..addOval(Rect.fromCircle(center: m, radius: r)));
    c.drawPaint(fuell(const Color(0xFF3A4C8E)));
    c.scale(g.width / 150);
    maleOma(c, const Offset(75, 84), 0.86, miene: miene);
    c.restore();
    c.drawCircle(m, r - 1.5, stift(Nacht.lampe, 3));
  }

  @override
  bool shouldRepaint(_Omamaler old) => old.miene != miene;
}

/// Zeigt, wie fest noch geschlafen wird: Je lauter es wird, desto weiter geht ein Auge auf.
class Laermzeiger extends StatelessWidget {
  const Laermzeiger({super.key, required this.laerm, required this.wirt});
  final int laerm;
  final Gast wirt;

  @override
  Widget build(BuildContext context) => Semantics(
    label: L.of(context).ein_laerm(laerm, Nachttisch.grenze),
    child: TweenAnimationBuilder<double>(
      tween: Tween(end: laerm / Nachttisch.grenze),
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutBack,
      builder: (context, a, _) => RepaintBoundary(child: CustomPaint(size: const Size(150, 54), painter: _Laerm(a.clamp(0.0, 1.0), wirt))),
    ),
  );
}

class _Laerm extends CustomPainter {
  const _Laerm(this.a, this.wirt);
  final double a;
  final Gast wirt;

  @override
  void paint(Canvas c, Size g) {
    // Ein Rohr, in dem der Lärm zum Bett hin steigt.
    final rohr = Rect.fromLTRB(2, 21, 104, 37), f = Color.lerp(Nacht.gruen, Nacht.rot, weichAb(a))!;
    c.kasten(rohr, Nacht.wandHell, 8);
    if (a > 0) c.kasten(Rect.fromLTRB(rohr.left, rohr.top, rohr.left + math.max(14, rohr.width * a), rohr.bottom), f, 8);
    for (var i = 1; i < Nachttisch.grenze; i++) {
      final x = rohr.left + rohr.width * i / Nachttisch.grenze;
      c.strich(Offset(x, rohr.top + 3), Offset(x, rohr.bottom - 3), 1.4, const Color(0x660B1026));
    }
    c.save();
    c.clipPath(Path()..addOval(const Rect.fromLTRB(98, 1, 150, 53)));
    c.drawPaint(fuell(Color.lerp(const Color(0xFF26235A), const Color(0xFF7A3A46), a)!));
    c.kasten(const Rect.fromLTRB(96, 26, 152, 60), const Color(0xFFEDE6F6), 8);
    gast(c, wirt, const Offset(124, 31), gross: 0.3, miene: a > 0.62 ? Miene.streng : Miene.schlaf, hut: false, koerper: 40);
    c.block(const Rect.fromLTRB(94, 45, 154, 62), const Color(0xFF5B70BA), rund: 6);
    c.restore();
    c.drawCircle(const Offset(124, 27), 25, stift(f, 3));
  }

  static double weichAb(double a) => a < 0.35 ? 0 : (a - 0.35) / 0.65;

  @override
  bool shouldRepaint(_Laerm old) => old.a != a || old.wirt != wirt;
}

/// Wie viele Zimmer noch kommen und wie weit dieses ist.
class _Weg extends CustomPainter {
  const _Weg(this.station, this.alle, this.anteil);
  final int station, alle;
  final double anteil;

  @override
  void paint(Canvas c, Size g) {
    final b = math.min(64.0, (g.width - (alle - 1) * 5) / alle);
    for (var i = 0; i < alle; i++) {
      final r = Rect.fromLTWH(i * (b + 5), g.height / 2 - 6, b, 12), a = i < station ? 1.0 : (i == station ? anteil : 0.0);
      c.kasten(r, Nacht.wandHell, 6);
      if (a > 0) c.kasten(Rect.fromLTWH(r.left, r.top, math.max(12, b * a), 12), Nacht.lampe, 6);
      if (i == station) c.drawRRect(RRect.fromRectAndRadius(r.inflate(2), const Radius.circular(8)), stift(Nacht.papier, 1.6));
    }
  }

  @override
  bool shouldRepaint(_Weg old) => old.station != station || old.alle != alle || old.anteil != anteil;
}

/// Die Rückwand eines Zimmers als fertiges Bild. Sie steht still, also wird sie nur einmal gemalt.
class _Kulisse {
  Object? _was;
  Size _groesse = Size.zero;
  ui.Image? _bild;

  void lege(Canvas c, Object was, Buehnenfeld f, double dichte, void Function(Canvas, Rect) malt) {
    if (f.groesse.isEmpty) return;
    if (_was != was || _groesse != f.groesse) {
      _bild?.dispose();
      _was = was;
      _groesse = f.groesse;
      final d = math.min(2.0, dichte), r = ui.PictureRecorder(), b = Canvas(r)..scale(d);
      f.stelle(b);
      malt(b, f.ganz);
      final p = r.endRecording();
      _bild = p.toImageSync(math.max(1, (f.groesse.width * d).ceil()), math.max(1, (f.groesse.height * d).ceil()));
      p.dispose();
    }
    c.drawImageRect(_bild!, Rect.fromLTWH(0, 0, _bild!.width.toDouble(), _bild!.height.toDouble()), Offset.zero & f.groesse, Paint()..filterQuality = FilterQuality.medium);
  }

  void dispose() => _bild?.dispose();
}

class _Maler extends CustomPainter {
  _Maler(this.s, this.f, this.k, this.dichte, _Uhr uhr) : super(repaint: uhr);
  final Schicht s;
  final Buehnenfeld f;
  final _Kulisse k;
  final double dichte;

  @override
  void paint(Canvas c, Size g) {
    final p = s.posten;
    k.lege(c, (s, p.hintenVon), f, dichte, p.maleHinten);
    c.save();
    f.stelle(c);
    p.male(c, f.ganz);
    if (s.danach case final d?) _geschafft(c, d);
    c.restore();
  }

  /// Ein kurzer Augenblick zum Freuen: ein Haken und lauter leise Sterne.
  void _geschafft(Canvas c, double d) {
    c.drawRect(f.ganz, fuell(Color.fromRGBO(11, 16, 38, 0.55 * math.min(1, d * 3))));
    final g = d < 0.35 ? Curves.easeOutBack.transform(d / 0.35) : 1.0;
    c.um(const Offset(200, 200), 0, gross: g, () {
      c.schein(Offset.zero, 170, const Color(0x66FFD873));
      c.kreis(Offset.zero, 74, Nacht.lampe);
      c.zug(
        Path()
          ..moveTo(-34, 4)
          ..lineTo(-8, 30)
          ..lineTo(36, -26),
        17,
        Nacht.tinte,
      );
    });
    for (var i = 0; i < 9; i++) {
      final w = i * 2 * math.pi / 9 + 0.3, weg = 92 + 70 * Curves.easeOut.transform(math.min(1, d * 1.4));
      c.funkel(Offset(200 + math.cos(w) * weg, 200 + math.sin(w) * weg), 13 * math.max(0, 1 - d * 0.5), Nacht.mond);
    }
  }

  @override
  bool shouldRepaint(_Maler old) => old.s != s || old.f.groesse != f.groesse;
}
