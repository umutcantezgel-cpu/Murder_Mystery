import 'package:flutter/material.dart';

import '../stil/stil.dart';

/// Roter Knopf auf Papier für alles, was man anhören kann (Kostprobe,
/// Einladung, Tonprobe): Bild und Schreibmaschinenschrift, auf Wunsch gerahmt.
class KlangKnopf extends StatelessWidget {
  const KlangKnopf({super.key, required this.bild, required this.text, required this.onPressed, this.rahmen = true});

  final IconData bild;
  final String text;
  final VoidCallback onPressed;
  final bool rahmen;

  @override
  Widget build(BuildContext context) => TextButton.icon(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: MRoh.stempelRot,
          padding: const EdgeInsets.symmetric(horizontal: MMass.s12),
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
            side: rahmen ? const BorderSide(color: MRoh.stempelRot, width: 1.4) : BorderSide.none,
          ),
        ),
        icon: Icon(bild),
        label: Text(text, style: MPapierSchrift.maschine.copyWith(color: MRoh.stempelRot)),
      );
}
