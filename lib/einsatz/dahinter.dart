import 'package:flutter/material.dart';

/// Eine Spielwelt, die schon entsteht, während davor noch gelesen wird. Im Browser dauert das
/// Aufbauen eines Ortes einige Sekunden; hier vergehen sie beim Lesen statt vor einem Ladebild.
/// Ist [davor] leer, gehört der Schirm der [welt], und sie bleibt dabei dieselbe.
class Dahinter extends StatelessWidget {
  const Dahinter({super.key, required this.welt, this.davor});
  final Widget welt;
  final Widget? davor;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      ExcludeFocus(excluding: davor != null, child: ExcludeSemantics(excluding: davor != null, child: welt)),
      ?davor,
    ],
  );
}
