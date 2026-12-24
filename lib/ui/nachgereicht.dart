import 'dart:async';

import 'package:flutter/widgets.dart';

import '../stil/schonung.dart';

/// Malt sein Kind im Browser erst einige Bilder später. So steht die Seite sofort da, und das Aufwendige kommt eins nach dem
/// anderen dazu, statt alles in einem Bild zu verlangen. Überall sonst ist es gleich da.
class Nachgereicht extends StatefulWidget {
  const Nachgereicht({super.key, required this.nach, required this.child});
  final int nach;
  final Widget child;

  @override
  State<Nachgereicht> createState() => _NachgereichtState();
}

class _NachgereichtState extends State<Nachgereicht> {
  late bool _da = !Schonung.an || widget.nach <= 0;

  @override
  void initState() {
    super.initState();
    if (!_da) unawaited(_warte());
  }

  Future<void> _warte() async {
    for (var i = 0; i < widget.nach && mounted; i++) {
      WidgetsBinding.instance.scheduleFrame();
      await WidgetsBinding.instance.endOfFrame;
    }
    if (mounted) setState(() => _da = true);
  }

  @override
  Widget build(BuildContext context) => _da ? widget.child : const ColoredBox(color: Color(0x18000000), child: SizedBox.expand());
}
