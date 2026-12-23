import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../stil/stil.dart';

/// Ein Text, in dem sich Sätze anstreichen lassen: Ein Tipp legt den Textmarker an, ein zweiter
/// nimmt ihn weg. Nur zum Mitdenken, es zählt für nichts.
class Merktext extends StatefulWidget {
  const Merktext(this.text, {super.key, this.stil});

  final String text;
  final TextStyle? stil;

  /// Der Text in Sätzen; aneinandergehängt ergeben sie wieder genau den Text.
  static List<String> saetze(String text) => [for (final m in RegExp(r'.+?(?:[.!?…]+[“"»]?(?:\s+|$)|$)', dotAll: true).allMatches(text)) m[0]!];

  @override
  State<Merktext> createState() => _MerktextState();
}

class _MerktextState extends State<Merktext> {
  final _an = <int>{};
  var _saetze = const <String>[];
  var _griffe = const <TapGestureRecognizer>[];

  @override
  void initState() {
    super.initState();
    _zerlegen();
  }

  @override
  void didUpdateWidget(Merktext alt) {
    super.didUpdateWidget(alt);
    if (alt.text == widget.text) return;
    _an.clear();
    _weg();
    _zerlegen();
  }

  void _zerlegen() {
    _saetze = Merktext.saetze(widget.text);
    _griffe = [
      for (var i = 0; i < _saetze.length; i++) TapGestureRecognizer()..onTap = () => setState(() => _an.remove(i) ? null : _an.add(i)),
    ];
  }

  void _weg() {
    for (final g in _griffe) {
      g.dispose();
    }
  }

  @override
  void dispose() {
    _weg();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return Text.rich(
      TextSpan(
        children: [
          for (final (i, s) in _saetze.indexed)
            TextSpan(
              text: s,
              recognizer: _griffe[i],
              mouseCursor: SystemMouseCursors.click,
              style: _an.contains(i) ? TextStyle(backgroundColor: f.akzent, color: f.akzentAuf, shadows: const []) : null,
            ),
        ],
      ),
      style: widget.stil ?? MSchrift.von(context).text,
    );
  }
}
