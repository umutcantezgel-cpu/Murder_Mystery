import 'dart:async';

import 'package:flutter/widgets.dart';

/// Meldet sich nach [dauer] einmal. So gehen die Handys von selbst weiter, wenn oben auf der Bühne alles gezeigt ist.
class Nachlauf extends StatefulWidget {
  const Nachlauf({super.key, required this.dauer, required this.onUm, required this.child});
  final Duration dauer;
  final VoidCallback onUm;
  final Widget child;

  @override
  State<Nachlauf> createState() => _NachlaufState();
}

class _NachlaufState extends State<Nachlauf> {
  late final Timer _uhr;

  @override
  void initState() {
    super.initState();
    _uhr = Timer(widget.dauer, () => widget.onUm());
  }

  @override
  void dispose() {
    _uhr.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
