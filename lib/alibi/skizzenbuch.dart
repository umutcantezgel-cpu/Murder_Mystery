import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../ermittlung/bausteine.dart' show ZuKnopf;
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import 'skizzenkarte.dart';
import 'stand.dart';
import 'vorrat.dart';
import 'zeichen.dart';
import 'zeichenblatt.dart';

/// Die letzten gemeinsamen Bilder zum Durchblättern.
class SkizzenbuchSeite extends StatelessWidget {
  const SkizzenbuchSeite({super.key, required this.blaetter, required this.vorrat, required this.onZu});
  final List<Skizzenblattstand> blaetter;
  final Alibivorrat vorrat;
  final VoidCallback onZu;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return Scaffold(
      backgroundColor: MFarben.von(context).grund,
      body: Stack(
        children: [
          MRahmen(
            titel: l.alibi_buch,
            untertitel: l.alibi_buch_text,
            aktionen: [MKnopf(key: const ValueKey('alibi-buch-zu'), text: l.alibi_buch_zu, icon: Icons.arrow_back_rounded, onPressed: onZu)],
            child: LayoutBuilder(
              builder: (context, box) {
                final spalten = box.maxWidth > 700 ? 3 : (box.maxWidth > 460 ? 2 : 1), b = (box.maxWidth - (spalten - 1) * 22) / spalten;
                return Wrap(
                  spacing: 22,
                  runSpacing: 26,
                  children: [for (final s in blaetter) SizedBox(width: b, child: _Blatt(s, math.min(b, 420)))],
                );
              },
            ),
          ),
          Positioned(top: MediaQuery.paddingOf(context).top + 8, right: 12, child: ZuKnopf(onZu: onZu)),
        ],
      ),
    );
  }
}

class _Blatt extends StatelessWidget {
  const _Blatt(this.s, this.breite);
  final Skizzenblattstand s;
  final double breite;

  @override
  Widget build(BuildContext context) {
    final schrift = MSchrift.von(context);
    return Column(
      children: [
        Semantics(
          button: true,
          label: '${s.motiv}. ${L.of(context).alibi_karte_teilen}',
          excludeSemantics: true,
          onTap: () => unawaited(zeigeSkizze(context, s)),
          child: MTipp(
            onTap: () => unawaited(zeigeSkizze(context, s)),
            child: AlsBild(rand: 8, child: CustomPaint(size: Size(breite, Zeichenblatt.hoeheVon(breite)), painter: Blattmaler(s.striche, stiftfarben))),
          ),
        ),
        const SizedBox(height: 10),
        Text(s.motiv, textAlign: TextAlign.center, style: schrift.ueberschrift.copyWith(fontSize: 22, height: 1.1)),
        const SizedBox(height: 3),
        Text([for (final (_, n) in s.leute) n].join(', '), textAlign: TextAlign.center, style: schrift.text.copyWith(fontSize: 16, height: 1.25)),
        if (s.falsch < s.leute.length) Text(L.of(context).alibi_buch_falsch(s.leute[s.falsch].$2), textAlign: TextAlign.center, style: schrift.text.copyWith(fontSize: 16, height: 1.25, color: MFarben.von(context).akzentHell)),
      ],
    );
  }
}
