import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../klang/klang.dart';
import '../kino.dart';
import '../tokens.dart';
import '../widgets/m_ganze_worte.dart';
import '../widgets/m_knopf.dart';
import '../widgets/roll_flaeche.dart';
import 'zeichen.dart';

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
  Widget build(BuildContext context) => MDialogTafel(
        titel: titel,
        hoechstBreite: hoechstBreite,
        stempel: stempel,
        aktionen: aktionen,
        child: text == null && inhalt == null
            ? null
            : Builder(
                builder: (context) => Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (text != null) Text(text!, style: MSchrift.von(context).text),
                    if (inhalt != null) ...[const SizedBox(height: 12), inhalt!],
                  ],
                ),
              ),
      );
}

/// Die Tafel hinter jedem Dialog: deckend, oben eine Kante im Signalton, darunter Marke, Titel,
/// rollender Inhalt und die Knöpfe. Reicht die Höhe nicht (kleines Handy, große Schrift, quer),
/// rollt alles zusammen, statt überzulaufen.
class MDialogTafel extends StatelessWidget {
  const MDialogTafel({super.key, required this.titel, this.marke, this.child, this.aktionen = const [], this.hoechstBreite = 520, this.stempel});

  final String titel;
  final String? marke;
  final Widget? child;
  final List<Widget> aktionen;
  final double hoechstBreite;
  final String? stempel;

  @override
  Widget build(BuildContext context) {
    final bild = MediaQuery.sizeOf(context);
    final schmal = bild.width < 400;
    final flach = bild.height < 520;
    final f = MFarben.von(context);
    final s = MSchrift.von(context);
    final kopf = [
      if (marke != null) ...[Text(marke!, style: s.marke), const SizedBox(height: 4)],
      Padding(
        padding: EdgeInsets.only(right: stempel == null ? 0 : 90),
        child: Semantics(header: true, child: MGanzeWorte(titel, stil: s.ueberschrift.copyWith(fontSize: 34), minimum: 18)),
      ),
      if (child != null) const SizedBox(height: 12),
    ];
    final inhalt = Padding(
      padding: EdgeInsets.fromLTRB(schmal ? 20 : 30, 26, schmal ? 20 : 30, 24),
      child: LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          child: _Kartenteile(
            hoechstens: box.maxHeight,
            children: [
              Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: kopf),
              child == null ? const SizedBox.shrink() : RollFlaeche(child: SizedBox(width: double.infinity, child: child)),
              if (aktionen.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 22),
                  child: Wrap(alignment: WrapAlignment.end, spacing: 10, runSpacing: 10, children: aktionen),
                ),
            ],
          ),
        ),
      ),
    );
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
        insetPadding: EdgeInsets.symmetric(horizontal: schmal ? 14 : 40, vertical: flach ? 12 : 24),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: hoechstBreite),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [f.flaecheHoch, f.flaeche]),
              border: Border.all(color: f.linieStark),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.6), blurRadius: 40, offset: const Offset(0, 16))],
            ),
            child: Stack(
              children: [
                MFlaeche.dunkel(
                  child: DefaultTextStyle.merge(
                    style: s.text,
                    child: IconTheme.merge(data: IconThemeData(color: f.papier), child: inhalt),
                  ),
                ),
                const Positioned(left: 0, top: 0, child: MSignalstrich(breite: 96, hoehe: 8)),
                if (stempel != null) Positioned(top: 18, right: 16, child: MStempel(text: stempel!, groesse: 14)),
              ],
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
