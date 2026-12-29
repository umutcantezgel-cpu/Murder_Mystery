import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart' show DebugCreator;
import 'package:flutter_test/flutter_test.dart';

/// Merkt sich, was sich antippen lässt und dafür kleiner ist als [mass], und was für Vorlesehilfen keinen Namen hat. Gemessen
/// wird die Fläche, die wirklich reagiert. Vorher `t.ensureSemantics()`.
class Flaechen {
  Flaechen(this.t, {this.mass = 40});
  final WidgetTester t;
  final double mass;

  /// Je Ort und Name die größte Fläche: Beim Rollen und Aufgehen ist manches erst nur halb zu sehen.
  final _klein = <(String, String), Size>{};
  final _namenlos = <String, String>{};

  void miss([String ort = '']) {
    final bild = Offset.zero & t.view.physicalSize / t.view.devicePixelRatio;
    void geh(SemanticsNode n, Matrix4 lage, Rect sicht) {
      final hier = n.transform == null ? lage : lage.multiplied(n.transform!), d = n.getSemanticsData();
      if (!d.flagsCollection.isHidden && !n.isMergedIntoParent && d.hasAction(SemanticsAction.tap)) {
        final r = MatrixUtils.transformRect(hier, n.rect);
        if (r.left >= 1 && r.top >= 1 && r.right <= bild.right - 1 && r.bottom <= bild.bottom - 1) {
          final name = [d.label, d.tooltip, d.value, d.hint].where((x) => x.isNotEmpty).join(' ').replaceAll('\n', ' '), platz = (ort, name.length > 50 ? '${name.substring(0, 50)} …' : name);
          // Was am Rand einer Liste angeschnitten ist, kommt beim Rollen noch ganz.
          final schmal = r.width < mass && r.left > sicht.left + 1 && r.right < sicht.right - 1, flach = r.height < mass && r.top > sicht.top + 1 && r.bottom < sicht.bottom - 1;
          if (name.isEmpty) {
            // Wo er im Code steht: die Kette der Bausteine unter dem Finger.
            final treffer = HitTestResult();
            t.binding.hitTestInView(treffer, r.center, t.view.viewId);
            final was = treffer.path.map((e) => e.target).whereType<RenderObject>().firstOrNull?.debugCreator;
            _namenlos.putIfAbsent('${ort.isEmpty ? '' : '$ort: '}ohne Namen bei ${r.left.round()}, ${r.top.round()}, ${r.width.round()}x${r.height.round()}', () => was is DebugCreator ? was.element.debugGetCreatorChain(22) : '');
          } else if (schmal || flach || _klein.containsKey(platz)) {
            final alt = _klein[platz];
            if (alt == null || r.width * r.height > alt.width * alt.height) _klein[platz] = r.size;
          }
        }
      }
      n.visitChildren((k) {
        geh(k, hier, k.parentPaintClipRect == null ? sicht : sicht.intersect(MatrixUtils.transformRect(k.transform == null ? hier : hier.multiplied(k.transform!), k.parentPaintClipRect!)));
        return true;
      });
    }

    if (t.binding.renderViews.first.owner?.semanticsOwner?.rootSemanticsNode case final wurzel?) geh(wurzel, Matrix4.identity(), bild);
  }

  List<String> get funde => [
        for (final MapEntry(key: (ort, name), value: s) in _klein.entries)
          if (s.width < mass - 0.5 || s.height < mass - 0.5) '${ort.isEmpty ? '' : '$ort: '}klein „$name“ ${s.width.round()}x${s.height.round()}',
        for (final MapEntry(:key, :value) in _namenlos.entries) '$key ($value)',
      ];
}
