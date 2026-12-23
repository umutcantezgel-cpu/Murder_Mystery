import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderProxyBox;
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../app/rechner.dart';
import '../stil/stil.dart';
import 'party_stil.dart';

/// Was über einer Karte liegt, die die ganze Seite füllt: der Verlauf unter dem Text, Werte des
/// Abends, Knöpfe, Zeilen zur Wahl und Filmszenen. Karte der Entscheidungen und Streifzug teilen es.

/// Eine Filmszene über der Karte. [dunkel] legt die Farbe der Akte über den Ort: viel, wo Würfel
/// oder eine Person im Bild stehen, wenig, wo der Ort selbst das Bild ist. Füllt den Stapel, in dem
/// sie liegt; der [key] gehört an den Namen der Szene, damit jede den Fokus für sich nimmt, auch wenn
/// sie die vorige ohne Pause ablöst.
class SzeneUeberKarte extends StatelessWidget {
  const SzeneUeberKarte({super.key, this.onZurueck, this.dunkel = 0.18, required this.child});

  final VoidCallback? onZurueck;
  final double dunkel;
  final Widget child;

  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: dunkel),
      duration: MBewegung.schnell(context) * 2,
      builder: (context, wert, kind) => DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -0.3),
            radius: 1.1,
            colors: [
              context.farben.grund.withValues(alpha: wert),
              context.farben.grund.withValues(alpha: (wert + 0.45).clamp(0, 0.94)),
            ],
          ),
        ),
        child: kind,
      ),
      // Tipps neben den Knöpfen gehen nicht auf die Karte dahinter.
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {},
        excludeFromSemantics: true,
        child: MFokusFang(onZurueck: onZurueck, child: child),
      ),
    ),
  );
}

/// Verlauf in die Farbe der Akte, auf dem der Auftrag und der Weg stehen.
class KartenNacht extends StatelessWidget {
  const KartenNacht({super.key, required this.von, required this.bis});

  final Alignment von, bis;

  @override
  Widget build(BuildContext context) {
    final g = context.farben.grund;
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: von, end: bis, colors: [g.withValues(alpha: 0.94), g.withValues(alpha: 0.82), g.withValues(alpha: 0)], stops: const [0, 0.58, 1]),
        ),
      ),
    );
  }
}

/// Ein Wert des Abends mit seinem Zeichen: Uhrzeit, Nachtminuten, Marken.
class KartenStand extends StatelessWidget {
  const KartenStand({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 17, color: context.farben.akzent),
      const SizedBox(width: 5),
      Flexible(child: Text(text, style: context.schrift.maschine.copyWith(fontSize: 15))),
    ],
  );
}

/// Eine Möglichkeit der Liste: links das Gesicht oder ein Zeichen, daneben die Handlung.
class Wahlzeile extends StatefulWidget {
  const Wahlzeile({
    super.key,
    required this.text,
    this.unter,
    this.look,
    this.farbe,
    this.icon = Icons.search_rounded,
    this.abzeichen,
    this.aktiv = false,
    this.sprich,
    required this.onTap,
  });

  final String text;

  /// Leise Zeile darunter: der Raum, „Pflicht“.
  final String? unter;
  final LookDef? look;
  final Color? farbe;

  /// Zeichen, wo es kein Gesicht gibt.
  final IconData icon;
  final Widget? abzeichen;

  /// Diese Möglichkeit läuft gerade.
  final bool aktiv;

  /// Ganzer Satz für den Bildschirmleser, wo Name und Zeile allein zu knapp sind.
  final String? sprich;
  final VoidCallback onTap;

  @override
  State<Wahlzeile> createState() => _WahlzeileState();
}

class _WahlzeileState extends State<Wahlzeile> {
  bool _nah = false;

  @override
  Widget build(BuildContext context) {
    final f = context.farben;
    return Semantics(
      container: true,
      button: true,
      selected: widget.aktiv ? true : null,
      label: widget.sprich ?? [widget.text, ?widget.unter].join(', '),
      onTap: widget.onTap,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: widget.onTap,
          excludeFromSemantics: true,
          onHover: (an) => setState(() => _nah = an),
          onFocusChange: (an) => setState(() => _nah = an),
          splashFactory: NoSplash.splashFactory,
          hoverColor: Colors.transparent,
          focusColor: Colors.transparent,
          highlightColor: Colors.transparent,
          child: AnimatedContainer(
            duration: MBewegung.schnell(context),
            constraints: const BoxConstraints(minHeight: 68),
            clipBehavior: Clip.antiAlias,
            decoration: ShapeDecoration(
              color: _nah ? f.signal : f.flaecheHoch.withValues(alpha: 0.9),
              shape: MSchraege(
                schraege: 18,
                side: BorderSide(color: _nah || widget.aktiv ? f.signal : Colors.white.withValues(alpha: 0.22), width: widget.aktiv ? 3 : 1),
              ),
            ),
            child: Row(
              children: [
                ExcludeSemantics(
                  child: SizedBox(
                    width: 72,
                    height: 68,
                    child: widget.look == null
                        ? Icon(widget.icon, size: 30, color: _nah ? f.signalAuf : f.akzent)
                        : ClipRect(
                            child: OverflowBox(
                              minHeight: 0,
                              minWidth: 0,
                              maxHeight: 96,
                              maxWidth: 96,
                              alignment: Alignment.topCenter,
                              child: MPortrait(look: widget.look!, groesse: 88, akzent: widget.farbe),
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: MMass.s8),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(0, 8, 28, 9),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Steht schon im Namen der Zeile; sonst liest der Bildschirmleser es zweimal.
                        ExcludeSemantics(child: Text(widget.text, style: context.schrift.text.copyWith(fontSize: 18, height: 1.25, color: _nah ? f.signalAuf : f.papier))),
                        if (widget.unter case final u? when u.isNotEmpty)
                          ExcludeSemantics(child: Text(u, style: context.schrift.leise.copyWith(height: 1.2, color: _nah ? f.signalAuf.withValues(alpha: 0.82) : null))),
                        if (widget.abzeichen case final a?) Padding(padding: const EdgeInsets.only(top: 4), child: a),
                      ],
                    ),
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

/// Kleiner Knopf am Ermittlungsauftrag, schmaler als ein [MKnopf], damit über der Szene Platz
/// bleibt. Die Tippfläche bleibt mindestens 48 Pixel hoch.
class KartenKnopf extends StatelessWidget {
  const KartenKnopf({super.key, required this.text, required this.taste, required this.pad, required this.icon, required this.onPressed});

  final String text;

  /// Taste mit derselben Wirkung; steht auf dem PC im Knopf.
  final String taste;

  /// Dasselbe am Controller.
  final String pad;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: onPressed,
    style: OutlinedButton.styleFrom(
      foregroundColor: MRoh.papier,
      backgroundColor: context.farben.flaeche.withValues(alpha: 0.86),
      side: BorderSide(color: Colors.white.withValues(alpha: 0.28)),
      shape: const MSchraege(schraege: 11),
      padding: const EdgeInsets.fromLTRB(14, 12, 22, 12),
      visualDensity: VisualDensity.compact,
      tapTargetSize: MaterialTapTargetSize.padded,
      textStyle: MRohSchrift.schreibmaschine.copyWith(fontSize: 16),
    ),
    icon: Icon(icon, size: 17),
    label: Rechner.aktiv
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(text),
              const SizedBox(width: 8),
              MTaste(taste, pad: pad, hell: true),
            ],
          )
        : Text(text),
  );
}

/// [KartenKnopf] ohne Text für kleine Bildschirme; der Text bleibt als Hinweis und für Bildschirmleser.
class KartenSymbol extends StatelessWidget {
  const KartenSymbol({super.key, required this.text, required this.icon, required this.onPressed});

  final String text;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: text,
    onPressed: onPressed,
    padding: EdgeInsets.zero,
    constraints: const BoxConstraints.tightFor(width: 48, height: 48),
    icon: Icon(icon, size: 25, color: MRoh.papier),
  );
}

/// Fortschritt des Wegs: ein schräger Balken, der sich im Signalton füllt.
/// Für den Bildschirmleser ein Prozentwert.
class Wegstrich extends StatelessWidget {
  const Wegstrich({super.key, required this.fortschritt, required this.gestoert});

  final double fortschritt;
  final bool gestoert;

  @override
  Widget build(BuildContext context) => Semantics(
    value: '${(fortschritt.clamp(0.0, 1.0) * 100).round()}%',
    child: SizedBox(height: 10, child: CustomPaint(painter: _WegMaler(fortschritt.clamp(0.0, 1.0), gestoert ? context.farben.papierLeise : context.farben.signal))),
  );
}

class _WegMaler extends CustomPainter {
  _WegMaler(this.wert, this.farbe);

  final double wert;
  final Color farbe;

  @override
  void paint(Canvas canvas, Size size) {
    Path balken(double breite) => Path()
      ..moveTo(size.height * 0.8, 0)
      ..lineTo(breite, 0)
      ..lineTo(breite - size.height * 0.8, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(balken(size.width), Paint()..color = Colors.white.withValues(alpha: 0.18));
    if (wert > 0) canvas.drawPath(balken(size.height * 1.6 + (size.width - size.height * 1.6) * wert), Paint()..color = farbe);
  }

  @override
  bool shouldRepaint(covariant _WegMaler alt) => alt.wert != wert || alt.farbe != farbe;
}

/// Meldet die Größe des Kindes nach jedem Layout, damit die Kamera den
/// Ausschnitt in den freien Rest des Bildes legen kann.
class Misst extends SingleChildRenderObjectWidget {
  const Misst({super.key, required this.onSize, required Widget super.child});

  final ValueChanged<Size> onSize;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderMisst(onSize);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) => (renderObject as _RenderMisst).onSize = onSize;
}

class _RenderMisst extends RenderProxyBox {
  _RenderMisst(this.onSize);

  ValueChanged<Size> onSize;
  Size? _gemeldet;

  @override
  void performLayout() {
    super.performLayout();
    if (_gemeldet == size) return;
    final g = _gemeldet = size;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (attached) onSize(g);
    });
  }
}
