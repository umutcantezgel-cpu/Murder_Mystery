import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../klang/klang.dart';
import '../kino.dart';
import '../tokens.dart';
import '../widgets/m_ganze_worte.dart';
import '../widgets/m_knopf.dart';
import 'blatt.dart';

/// Rückfrage als Tafel über der abgedunkelten Seite. Knöpfe unten rechts.
/// Der Bildschirmleser liest Titel und Text als Dialog.
class MKarteikartenDialog extends StatelessWidget {
  const MKarteikartenDialog({super.key, required this.titel, this.text, this.inhalt, this.aktionen = const [], this.stempel, this.hoechstBreite = 520});

  final String titel;
  final String? text;

  /// Eigener Inhalt unter dem Text.
  final Widget? inhalt;
  final List<Widget> aktionen;

  /// Stempel oben rechts (z. B. „Vertraulich“).
  final String? stempel;

  /// Breiter wird die Karte nicht, auch wenn Platz ist.
  final double hoechstBreite;

  @override
  Widget build(BuildContext context) {
    final breite = MediaQuery.sizeOf(context).width;
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: titel,
      child: Dialog(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        shape: const RoundedRectangleBorder(),
        elevation: 0,
        insetPadding: EdgeInsets.symmetric(horizontal: breite < 400 ? 14 : 40, vertical: 24),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: hoechstBreite),
          child: MBlatt(
            stempel: stempel,
            padding: const EdgeInsets.fromLTRB(26, 24, 26, 22),
            child: Builder(
              builder: (context) {
                final s = MSchrift.von(context);
                return LayoutBuilder(
                  builder: (context, box) => SingleChildScrollView(
                    child: _Kartenteile(
                      hoechstens: box.maxHeight,
                      children: [
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Align(alignment: Alignment.centerLeft, child: MSignalstrich()),
                            const SizedBox(height: 12),
                            MGanzeWorte(titel, stil: s.ueberschrift.copyWith(fontSize: 32), minimum: 18),
                            const SizedBox(height: 12),
                          ],
                        ),
                        SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (text != null) Text(text!, style: s.text),
                              if (inhalt != null) ...[const SizedBox(height: 12), inhalt!],
                            ],
                          ),
                        ),
                        if (aktionen.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 20),
                            child: Wrap(alignment: WrapAlignment.end, spacing: 10, runSpacing: 8, children: aktionen),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Zeigt eine [MKarteikartenDialog]-Rückfrage mit zwei Knöpfen und liefert
/// `true` für [ja], `false` für [nein] (auch beim Wegtippen).
Future<bool> frageKarteikarte(
  BuildContext context, {
  required String titel,
  String? text,
  required String ja,
  required String nein,
  bool gefaehrlich = false,
}) async {
  Klang.instanz.spiele('blatt', laut: 0.7);
  final antwort = await showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.74),
    builder: (context) => MKarteikartenDialog(
      titel: titel,
      text: text,
      aktionen: [
        MKnopf(text: nein, art: MKnopfArt.zweit, onPressed: () => Navigator.of(context).pop(false)),
        MKnopf(text: ja, art: gefaehrlich ? MKnopfArt.gefahr : MKnopfArt.haupt, onPressed: () => Navigator.of(context).pop(true)),
      ],
    ),
  );
  return antwort ?? false;
}

/// Kopf, rollende Mitte und Knöpfe einer Karte. Die Knöpfe bleiben im Bild, solange der Mitte
/// mindestens [_mitte] Pixel bleiben; bei wenig Höhe oder großer Schrift wird die Karte höher
/// als der Platz, und das Ganze rollt.
class _Kartenteile extends MultiChildRenderObjectWidget {
  const _Kartenteile({required this.hoechstens, required super.children});

  final double hoechstens;

  static const _mitte = 130.0;

  @override
  RenderObject createRenderObject(BuildContext context) => _KartenteileRender(hoechstens);

  @override
  void updateRenderObject(BuildContext context, _KartenteileRender renderObject) => renderObject.hoechstens = hoechstens;
}

class _TeilPlatz extends ContainerBoxParentData<RenderBox> {}

class _KartenteileRender extends RenderBox with ContainerRenderObjectMixin<RenderBox, _TeilPlatz>, RenderBoxContainerDefaultsMixin<RenderBox, _TeilPlatz> {
  _KartenteileRender(this._hoechstens);

  double _hoechstens;
  set hoechstens(double wert) {
    if (wert == _hoechstens) return;
    _hoechstens = wert;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _TeilPlatz) child.parentData = _TeilPlatz();
  }

  @override
  void performLayout() {
    final breite = BoxConstraints.tightFor(width: constraints.maxWidth);
    final [kopf, mitte, ...fuss] = getChildrenAsList();
    var rest = _hoechstens;
    for (final k in [kopf, ...fuss]) {
      k.layout(breite, parentUsesSize: true);
      rest -= k.size.height;
    }
    mitte.layout(breite.copyWith(maxHeight: math.max(rest, _Kartenteile._mitte)), parentUsesSize: true);
    var y = 0.0;
    for (final k in [kopf, mitte, ...fuss]) {
      (k.parentData! as _TeilPlatz).offset = Offset(0, y);
      y += k.size.height;
    }
    size = constraints.constrain(Size(constraints.maxWidth, y));
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) => defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) => defaultPaint(context, offset);
}
