import 'package:flutter/material.dart';

import '../stil/stil.dart';

/// Knopf für alles, was man anhören kann (Kostprobe, Einladung, Tonprobe): schräger Umriss
/// mit Symbol, ohne [rahmen] nur die Schrift.
class KlangKnopf extends StatelessWidget {
  const KlangKnopf({super.key, required this.bild, required this.text, required this.onPressed, this.rahmen = true});

  final IconData bild;
  final String text;
  final VoidCallback onPressed;
  final bool rahmen;

  @override
  Widget build(BuildContext context) => MKnopf(text: text, icon: bild, art: rahmen ? MKnopfArt.zweit : MKnopfArt.leise, ganzeWorte: true, onPressed: onPressed);
}
