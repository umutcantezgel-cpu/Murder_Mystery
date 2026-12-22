import 'package:flutter/material.dart';

import '../tokens.dart';

/// Eine Taste der Tastatur als kleines getipptes Kästchen, auf Papier.
class MTaste extends StatelessWidget {
  const MTaste(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: Container(
          constraints: const BoxConstraints(minWidth: 22),
          padding: const EdgeInsets.fromLTRB(6, 2, 6, 3),
          decoration: BoxDecoration(
            color: MRoh.tinte.withValues(alpha: 0.06),
            border: Border(
              left: _strich,
              top: _strich,
              right: _strich,
              bottom: _strich.copyWith(width: 2.5),
            ),
            borderRadius: BorderRadius.circular(3),
          ),
          child: Text(text, textAlign: TextAlign.center, style: MRohSchrift.schreibmaschine.copyWith(fontSize: 12, height: 1.1, color: MRoh.tinte)),
        ),
      );

  static final _strich = BorderSide(color: MRoh.tinte.withValues(alpha: 0.4));
}
