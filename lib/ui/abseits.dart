import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Baut [kind] abseits der Seite in der Größe [groesse], zeichnet es einmal und gibt [nimm] die Fläche dazu. Danach ist
/// alles wieder abgebaut. Thema und Farben kommen aus [context]; Texte bringt [kind] selbst mit.
Future<T> abseitsGezeichnet<T>(BuildContext context, Widget kind, {required Size groesse, double pixel = 1, required Future<T> Function(RenderRepaintBoundary flaeche) nimm}) async {
  final grenze = RenderRepaintBoundary();
  final ansicht = RenderView(
    view: View.of(context),
    child: RenderPositionedBox(child: grenze),
    configuration: ViewConfiguration(logicalConstraints: BoxConstraints.tight(groesse), physicalConstraints: BoxConstraints.tight(groesse * pixel), devicePixelRatio: pixel),
  );
  final pipeline = PipelineOwner()..rootNode = ansicht;
  ansicht.prepareInitialFrame();
  final fokus = FocusManager();
  final bau = BuildOwner(focusManager: fokus);
  final wurzel = RenderObjectToWidgetAdapter<RenderBox>(
    container: grenze,
    child: InheritedTheme.captureAll(
      context,
      MediaQuery(
        data: MediaQueryData(size: groesse, devicePixelRatio: pixel),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Material(type: MaterialType.transparency, child: kind),
        ),
      ),
    ),
  ).attachToRenderTree(bau);
  bau.buildScope(wurzel);
  bau.finalizeTree();
  pipeline
    ..flushLayout()
    ..flushCompositingBits()
    ..flushPaint();
  try {
    return await nimm(grenze);
  } finally {
    // Den Baum wieder abbauen: ohne Kind neu anhängen, dann räumt finalizeTree die Elemente ab; der FocusManager meldet sich ab.
    RenderObjectToWidgetAdapter<RenderBox>(container: grenze).attachToRenderTree(bau, wurzel);
    bau.finalizeTree();
    fokus.dispose();
    pipeline
      ..rootNode = null
      ..dispose();
  }
}
