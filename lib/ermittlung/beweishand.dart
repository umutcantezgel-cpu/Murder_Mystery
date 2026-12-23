import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../stil/stil.dart';
import 'bausteine.dart';
import 'beweiskarte.dart';
import 'kapitel.dart';
import 'stand.dart';
import 'wand.dart' show Herkunft, herkunftVon;

/// Eine Karte in der Größe [mass], so hoch wie nötig.
class Handkarte extends StatelessWidget {
  const Handkarte(this.fakt, {super.key, required this.stand, required this.herkunft, required this.sprecher, required this.mass, this.hell = false});
  final Fakt fakt;
  final ErmittlungsStand stand;
  final Map<String, Herkunft> herkunft;
  final Sprecher? Function(String wer) sprecher;
  final double mass;
  final bool hell;

  static double hoehe(Fakt f, Map<String, Herkunft> herkunft, double mass) => mass * Beweiskarte.hoehe(f, herkunft[f.id]?.stelle, TextScaler.noScaling);

  @override
  Widget build(BuildContext context) {
    final h = herkunft[fakt.id], hoch = hoehe(fakt, herkunft, 1);
    return MediaQuery.withNoTextScaling(
      child: SizedBox(
        width: Beweiskarte.breite * mass,
        height: hoch * mass,
        child: FittedBox(
          child: SizedBox(
            width: Beweiskarte.breite,
            height: hoch,
            child: Beweispapier(
              art: fakt.art,
              hell: hell,
              child: RepaintBoundary(child: Beweiskarte(fakt, unter: h?.stelle, wer: h?.person == null ? null : sprecher(h!.person!), nummer: stand.notizbuch.indexOf(fakt) + 1)),
            ),
          ),
        ),
      ),
    );
  }
}

/// Was man weiß, als Reihe Karten am unteren Rand: zur Seite schieben, antippen zum Lesen, nach
/// oben ziehen zum Ausspielen. Wer zieht und wohin, weiß das Fenster darüber.
class Beweishand extends StatefulWidget {
  const Beweishand({super.key, required this.stand, required this.sprecher, required this.mass, this.gewaehlt, this.gezogen, required this.onTippen, required this.onHeben, required this.onZiehen, required this.onLassen});
  final ErmittlungsStand stand;
  final Sprecher? Function(String wer) sprecher;
  final double mass;
  final String? gewaehlt, gezogen;
  final ValueChanged<String> onTippen;

  /// Alle Orte sind global; [mitte] ist die Mitte der Karte.
  final void Function(String id, Offset finger, Offset mitte) onHeben;
  final void Function(Offset finger, Offset delta) onZiehen;
  final void Function(Velocity v) onLassen;

  @override
  State<Beweishand> createState() => _BeweishandState();
}

class _BeweishandState extends State<Beweishand> {
  final _roll = ScrollController();
  late final Map<String, Herkunft> _herkunft = herkunftVon(widget.stand.kapitel);

  @override
  void dispose() {
    _roll.dispose();
    super.dispose();
  }

  /// Mit dem Mausrad blättert man zur Seite.
  void _rad(PointerSignalEvent e) {
    if (e is! PointerScrollEvent || !_roll.hasClients || e.scrollDelta.dy == 0) return;
    GestureBinding.instance.pointerSignalResolver.register(e, (_) => _roll.jumpTo((_roll.offset + e.scrollDelta.dy).clamp(0.0, _roll.position.maxScrollExtent)));
  }

  @override
  Widget build(BuildContext context) {
    // Das Neueste liegt vorn.
    final karten = widget.stand.notizbuch.reversed.toList();
    final breite = Beweiskarte.breite * widget.mass, schritt = breite * 0.82;
    return ExcludeSemantics(
      child: ExcludeFocus(
        child: LayoutBuilder(
          builder: (context, box) => Listener(
            onPointerSignal: _rad,
            child: ListView.builder(
              // Nach einer Antwort liegt die Hand noch da, wo man geblättert hat.
              key: const PageStorageKey('beweishand'),
              controller: _roll,
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              padding: EdgeInsets.symmetric(horizontal: math.max(14, (box.maxWidth - karten.length * schritt - breite * 0.18) / 2)),
              itemExtent: schritt,
              itemCount: karten.length,
              itemBuilder: (context, i) => _karte(karten[i], i, breite),
            ),
          ),
        ),
      ),
    );
  }

  Widget _karte(Fakt f, int i, double breite) {
    final an = widget.gewaehlt == f.id;
    final hoch = Handkarte.hoehe(f, _herkunft, widget.mass);
    return Builder(
      builder: (context) {
        void hebe(DragStartDetails d) {
          final feld = context.findRenderObject()! as RenderBox;
          widget.onHeben(f.id, d.globalPosition, feld.localToGlobal(Offset(breite / 2, 10 + hoch / 2)));
        }

        void ziehe(DragUpdateDetails d) => widget.onZiehen(d.globalPosition, d.delta);
        return OverflowBox(
          alignment: Alignment.topLeft,
          minWidth: 0,
          minHeight: 0,
          maxWidth: breite,
          maxHeight: hoch + 60,
          child: AnimatedPadding(
            duration: MBewegung.schnell(context),
            padding: EdgeInsets.only(top: an ? 0 : 14 + (i % 3) * 3.0),
            child: Visibility.maintain(
              visible: widget.gezogen != f.id,
              child: Transform.rotate(
                angle: an ? 0 : const [-0.022, 0.014, -0.006, 0.02][i % 4],
                child: MouseRegion(
                  cursor: SystemMouseCursors.grab,
                  child: RawGestureDetector(
                    key: ValueKey('karte-${f.id}'),
                    behavior: HitTestBehavior.opaque,
                    gestures: {
                      // Der Finger blättert zur Seite und zieht nach oben; die Maus greift in jede Richtung.
                      VerticalDragGestureRecognizer: GestureRecognizerFactoryWithHandlers<VerticalDragGestureRecognizer>(
                        () => VerticalDragGestureRecognizer(supportedDevices: const {PointerDeviceKind.touch, PointerDeviceKind.stylus}),
                        (r) => r
                          ..onStart = hebe
                          ..onUpdate = ziehe
                          ..onEnd = ((d) => widget.onLassen(d.velocity))
                          ..onCancel = (() => widget.onLassen(Velocity.zero)),
                      ),
                      PanGestureRecognizer: GestureRecognizerFactoryWithHandlers<PanGestureRecognizer>(
                        () => PanGestureRecognizer(supportedDevices: const {PointerDeviceKind.mouse}),
                        (r) => r
                          ..onStart = hebe
                          ..onUpdate = ziehe
                          ..onEnd = ((d) => widget.onLassen(d.velocity))
                          ..onCancel = (() => widget.onLassen(Velocity.zero)),
                      ),
                      TapGestureRecognizer: GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(TapGestureRecognizer.new, (r) => r.onTap = () => widget.onTippen(f.id)),
                    },
                    child: Handkarte(f, stand: widget.stand, herkunft: _herkunft, sprecher: widget.sprecher, mass: widget.mass, hell: an),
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
