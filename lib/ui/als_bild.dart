import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../stil/schonung.dart';

/// Legt im Browser ab, was meist ruht: Das Kind wird einmal gemalt und steht danach als fertiges
/// Bild da, bis es sich ändert. Verschieben, Drehen und Vergrößern kosten dann fast nichts mehr.
///
/// Gedacht für viele Teile auf einer Fläche, die man schiebt: weiche Schatten, Porträts und Schrift
/// malt Flutter dort sonst in jedem Bild neu (siehe [Schonung]). Alles andere als der Browser malt
/// wie gewohnt.
///
/// Was sich im Kind hinter einer eigenen Malebene regt, kommt nicht im Bild an. Solche Ebenen bringen
/// `RepaintBoundary`, `Opacity`, `FadeTransition` und damit auch `AnimatedSwitcher` mit.
class AlsBild extends SingleChildRenderObjectWidget {
  const AlsBild({super.key, this.rand = 0, this.feinheit = 1, required Widget super.child});

  /// So weit ragen Schatten und Nadeln über das Kind hinaus.
  final double rand;

  /// Mehr als eins, wenn das Bild vergrößert oder schräg gezeigt wird.
  final double feinheit;

  double _dichte(BuildContext context) => MediaQuery.devicePixelRatioOf(context) * feinheit;

  @override
  RenderObject createRenderObject(BuildContext context) => RenderAlsBild(rand: rand, dichte: _dichte(context));

  @override
  void updateRenderObject(BuildContext context, RenderAlsBild renderObject) => renderObject
    ..rand = rand
    ..dichte = _dichte(context);
}

class RenderAlsBild extends RenderProxyBox {
  RenderAlsBild({required this._rand, required this._dichte});

  double _rand;
  set rand(double neu) {
    if (neu == _rand) return;
    _rand = neu;
    markNeedsPaint();
  }

  double _dichte;
  set dichte(double neu) {
    if (neu == _dichte) return;
    _dichte = neu;
    markNeedsPaint();
  }

  ui.Image? _bild;

  /// Wie oft das Kind gemalt wurde. Nur für Tests.
  int gemalt = 0;

  // Alles, was sich im Kind ändert, endet hier in [paint]; was außen geschieht, lässt das Bild stehen.
  @override
  bool get isRepaintBoundary => true;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (!Schonung.an || child == null || size.isEmpty) return super.paint(context, offset);
    gemalt++;
    final feld = (Offset.zero & size).inflate(_rand);
    final ebene = OffsetLayer();
    final malgrund = _Malgrund(ebene, feld);
    super.paint(malgrund, Offset.zero);
    malgrund.fertig();
    _bild?.dispose();
    try {
      _bild = ebene.toImageSync(feld, pixelRatio: _dichte);
    } catch (_) {
      _bild = null;
    } finally {
      ebene.dispose();
    }
    final bild = _bild;
    if (bild == null) return super.paint(context, offset);
    context.canvas.drawImageRect(
      bild,
      Rect.fromLTWH(0, 0, bild.width.toDouble(), bild.height.toDouble()),
      // Das Bild hat ganze Bildpunkte, das Feld nicht: So bleibt der Maßstab genau.
      feld.shift(offset).topLeft & Size(bild.width / _dichte, bild.height / _dichte),
      Paint()..filterQuality = FilterQuality.low,
    );
  }

  @override
  Rect get paintBounds => (Offset.zero & size).inflate(_rand);

  @override
  void dispose() {
    _bild?.dispose();
    super.dispose();
  }
}

/// Blendet wie `FadeTransition`, aber ohne eigene Malebene, damit [AlsBild] außen herum jede Änderung
/// mitbekommt.
class Blende extends SingleChildRenderObjectWidget {
  const Blende({super.key, required this.deckung, required Widget super.child});

  final Animation<double> deckung;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderBlende(deckung);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) => (renderObject as _RenderBlende).deckung = deckung;
}

class _RenderBlende extends RenderProxyBox {
  _RenderBlende(this._deckung);

  Animation<double> _deckung;
  set deckung(Animation<double> neu) {
    if (neu == _deckung) return;
    if (attached) _deckung.removeListener(_aendert);
    _deckung = neu;
    if (attached) _deckung.addListener(_aendert);
    _aendert();
  }

  int get _alpha => (_deckung.value.clamp(0.0, 1.0) * 255).round();

  void _aendert() {
    markNeedsPaint();
    markNeedsCompositingBitsUpdate();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _deckung.addListener(_aendert);
  }

  @override
  void detach() {
    _deckung.removeListener(_aendert);
    super.detach();
  }

  @override
  bool get alwaysNeedsCompositing => child != null && _alpha > 0 && _alpha < 255;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child == null || _alpha == 0) return;
    if (_alpha == 255) {
      layer = null;
      return super.paint(context, offset);
    }
    layer = context.pushOpacity(offset, _alpha, super.paint, oldLayer: layer as OpacityLayer?);
  }
}

class _Malgrund extends PaintingContext {
  _Malgrund(super.containerLayer, super.estimatedBounds);

  void fertig() => stopRecordingIfNeeded();
}
