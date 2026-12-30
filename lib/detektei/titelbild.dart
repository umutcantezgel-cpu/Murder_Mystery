import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../app/router.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'akten.dart';
import 'filmplakat.dart';
import 'schreibtisch.dart' show MordakteWortmarke;

/// Das Titelbild am Rechner (Route `/titel`): die Vorschau im Kino. Alle paar Sekunden wechselt
/// der Film, davor steht groß der Name des Spiels. Jede Taste, jeder Knopf am Controller und jeder
/// Klick führt zur Startseite. Bei „Bewegung reduzieren“ bleibt der erste Film stehen.
class TitelbildSeite extends StatefulWidget {
  const TitelbildSeite({super.key});

  /// So lange steht ein Film im Bild.
  static const takt = Duration(milliseconds: 5200);

  @override
  State<TitelbildSeite> createState() => _TitelbildSeiteState();
}

class _TitelbildSeiteState extends State<TitelbildSeite> with TickerProviderStateMixin {
  late final Future<List<AkteInfo>> _akten = AktenKatalog.laden();
  late final AnimationController _blende = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
  late final AnimationController _uhr = AnimationController(vsync: this, duration: TitelbildSeite.takt)..addStatusListener(_weiterschalten);
  int _film = 0;
  bool _geht = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ruhig = MBewegung.ruhig(context);
    if (ruhig) _uhr.stop();
    if (!ruhig && !_uhr.isAnimating) unawaited(_uhr.forward(from: 0));
  }

  @override
  void dispose() {
    _uhr.dispose();
    _blende.dispose();
    super.dispose();
  }

  void _weiterschalten(AnimationStatus s) {
    if (s != AnimationStatus.completed || !mounted) return;
    setState(() => _film++);
    unawaited(_uhr.forward(from: 0));
  }

  Future<void> _weiter() async {
    if (_geht) return;
    _geht = true;
    Klang.instanz.spiele('knopf');
    if (!MBewegung.ruhig(context)) await _blende.forward();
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
    return FutureBuilder(
      future: _akten,
      builder: (context, snap) {
        final akten = snap.data ?? const <AkteInfo>[];
        final akte = akten.isEmpty ? null : akten[_film % akten.length];
        return AkteThema(
          akte: akte?.id ?? '',
          child: Scaffold(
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
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _weiter,
                    child: FadeTransition(
                      opacity: ReverseAnimation(_blende),
                      child: _Vorschau(akte: akte, uhr: _uhr),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Vorschau extends StatelessWidget {
  const _Vorschau({required this.akte, required this.uhr});

  final AkteInfo? akte;
  final Animation<double> uhr;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final g = MediaQuery.sizeOf(context);
    final f = MFarben.von(context);
    final a = akte;
    final rand = g.width * 0.055;
    final schrift = math.min(g.width * 0.135, g.height * 0.23);
    // Im Hochformat richtet sich alles nach der Breite, und die Aufforderung steht unter dem Untertitel.
    final hochkant = g.width < g.height, m = hochkant ? g.width * 1.2 : g.height;
    return MKulisse(
      offen: 1,
      child: MHintergrund(
        child: Stack(
          children: [
            if (a != null)
              Positioned(
                right: -g.width * 0.03,
                bottom: g.height * 0.12,
                width: math.min(g.width * 0.72, g.height * 1.26),
                height: g.height * 0.86,
                child: AnimatedSwitcher(
                  layoutBuilder: mBlendstapel,
                  duration: MBewegung.ruhig(context) ? Duration.zero : const Duration(milliseconds: 800),
                  child: KeyedSubtree(
                    key: ValueKey(a.id),
                    // Die Leute rücken langsam näher.
                    child: _Naeher(
                      uhr: uhr,
                      child: Plakatfiguren(akte: a.id),
                    ),
                  ),
                ),
              ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: g.height * 0.52,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [f.grund.withValues(alpha: 0), f.grund.withValues(alpha: 0.86), f.grund],
                    stops: const [0, 0.55, 0.78],
                  ),
                ),
              ),
            ),
            if (a != null)
              Positioned(
                left: rand,
                top: g.height * 0.07,
                child: AnimatedSwitcher(
                  layoutBuilder: mBlendstapel,
                  duration: MBewegung.normal(context),
                  child: MAktentitel(key: ValueKey(a.id), akte: a.id, titel: a.titel, groesse: m * 0.052, fugen: false, farbe: f.akzentHell),
                ),
              ),
            Positioned(
              left: rand,
              right: rand,
              bottom: g.height * 0.05,
              child: MediaQuery.withNoTextScaling(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    MordakteWortmarke(groesse: schrift),
                    SizedBox(height: m * 0.014),
                    Flex(
                      direction: hochkant ? Axis.vertical : Axis.horizontal,
                      mainAxisSize: hochkant ? MainAxisSize.min : MainAxisSize.max,
                      crossAxisAlignment: hochkant ? CrossAxisAlignment.start : CrossAxisAlignment.center,
                      spacing: hochkant ? m * 0.05 : 0,
                      children: [
                        Flexible(
                          fit: hochkant ? FlexFit.loose : FlexFit.tight,
                          child: Text(l.appSubtitle, style: MRohSchrift.erzaehler.copyWith(fontSize: m * 0.034)),
                        ),
                        AnimatedBuilder(
                          animation: uhr,
                          builder: (context, kind) => Opacity(opacity: 0.72 + 0.28 * math.cos(uhr.value * math.pi * 4), child: kind),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              MSignalstrich(breite: m * 0.05, hoehe: m * 0.011),
                              SizedBox(width: m * 0.018),
                              Text(
                                l.titel_taste,
                                style: MRohSchrift.knopf.copyWith(fontSize: m * 0.034, color: f.papier),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Vergrößert [child] über die Standzeit eines Films kaum merklich.
class _Naeher extends StatelessWidget {
  const _Naeher({required this.uhr, required this.child});

  final Animation<double> uhr;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: uhr,
    child: child,
    builder: (context, kind) => Transform.scale(scale: 1 + 0.035 * uhr.value, alignment: Alignment.bottomCenter, child: kind),
  );
}
