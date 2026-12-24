import 'package:flutter/material.dart';

import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import 'nummer.dart';

/// Der Programmzettel auf Theaterpapier: was war, was kommt, und wer es gewonnen hat.
class Programmzettel extends StatelessWidget {
  const Programmzettel({super.key, required this.programm, required this.jetzt, required this.vorn});
  final List<Nummernart> programm;

  /// Die Nummer, die gerade dran ist; davor ist alles gespielt.
  final int jetzt;

  /// Namen der Besten je gespielter Nummer.
  final Map<int, List<String>> vorn;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), breit = MRahmen.doppelseite(context), text = MDruckSchrift.text.copyWith(fontSize: breit ? 20 : 17, height: 1.2, color: MDruck.tinte);
    return AlsBild(
      rand: 14,
      child: Container(
        decoration: const BoxDecoration(color: MDruck.karteikarte, boxShadow: [BoxShadow(color: Color(0x73000000), blurRadius: 12, offset: Offset(0, 5))]),
        padding: const EdgeInsets.all(7),
        child: Container(
          decoration: BoxDecoration(border: Border.all(color: const Color(0xFF7A2859), width: 1.6)),
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
          child: Column(
            children: [
              Text(l.bunt_programm, style: MRohSchrift.titel.copyWith(fontSize: breit ? 32 : 26, height: 1, color: const Color(0xFF7A2859))),
              const SizedBox(height: 10),
              for (final (i, n) in programm.indexed) _zeile(l, i, n, text),
            ],
          ),
        ),
      ),
    );
  }

  Widget _zeile(L l, int i, Nummernart n, TextStyle text) {
    final war = i < jetzt, dran = i == jetzt, letzte = i == programm.length - 1, leise = text.copyWith(fontSize: text.fontSize! - 2.5, color: MDruck.tinteLeiseKlar);
    final dazu = war ? (vorn[i] ?? const []).join(', ') : (letzte ? l.bunt_doppelt : '');
    return MergeSemantics(
      child: Container(
        color: dran ? const Color(0xFFFFE3A0) : null,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
        child: Row(
          children: [
            SizedBox(width: 28, child: Icon(war ? Icons.check_rounded : n.zeichen, size: text.fontSize! + (n.gross ? 6 : 2), color: war ? MDruck.tinteLeise : const Color(0xFF7A2859))),
            const SizedBox(width: 6),
            Expanded(flex: 5, child: Text(n.titel(l), style: (n.gross ? text.copyWith(fontWeight: FontWeight.w700) : text).copyWith(color: war ? MDruck.tinteLeise : null))),
            if (dazu != '') ...[const SizedBox(width: 8), Expanded(flex: 4, child: Text(dazu, textAlign: TextAlign.end, maxLines: 1, overflow: TextOverflow.ellipsis, style: letzte && !war ? leise.copyWith(color: MDruck.rot, fontWeight: FontWeight.w700) : leise))],
          ],
        ),
      ),
    );
  }
}
