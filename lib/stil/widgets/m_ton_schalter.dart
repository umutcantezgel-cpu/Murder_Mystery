import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../tokens.dart';
import 'm_rahmen.dart' show RahmenNebensache;

/// Kleiner Messingknopf mit Lautsprecher: schaltet den Ton an oder aus und
/// merkt sich die Wahl. [an] und [aus] beschriften ihn für den Bildschirmleser
/// (der jeweils aktuelle Zustand).
class MTonSchalter extends StatelessWidget implements RahmenNebensache {
  const MTonSchalter({super.key, required this.an, required this.aus});

  final String an;
  final String aus;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return ValueListenableBuilder<bool>(
      valueListenable: Klang.instanz.an,
      builder: (context, ein, _) => Semantics(
        button: true,
        toggled: ein,
        label: ein ? an : aus,
        excludeSemantics: true,
        child: Tooltip(
          message: ein ? an : aus,
          child: InkResponse(
            radius: 26,
            onTap: () async {
              await Klang.instanz.schalten(!ein);
              if (!ein) Klang.instanz.spiele('knopf');
            },
            child: Container(
              width: MMass.tippflaeche,
              height: MMass.tippflaeche,
              alignment: Alignment.center,
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(color: f.flaeche.withValues(alpha: 0.8), borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: f.linie)),
                child: Icon(ein ? Icons.volume_up_rounded : Icons.volume_off_rounded, size: 21, color: f.papier),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
