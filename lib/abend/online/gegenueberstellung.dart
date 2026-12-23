import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../stil/stil.dart';
import '../../ui/widgets/portrait.dart';

/// Eine verdächtige Person in der [Gegenueberstellung].
typedef Verdaechtig = ({String id, String name, String titel, LookDef? look, Color farbe});

/// Die Verdächtigen stehen nebeneinander, jede Person groß im eigenen Licht. Wer gewählt ist, bleibt
/// im Scheinwerfer, die anderen treten ins Dunkel zurück. Alle Felder sind gleich groß, keins hebt sich
/// vor der Wahl ab.
class Gegenueberstellung extends StatelessWidget {
  const Gegenueberstellung({super.key, required this.personen, required this.gewaehlt, required this.onWahl});

  final List<Verdaechtig> personen;
  final String? gewaehlt;

  /// `null`: die Wahl ist getroffen und bleibt stehen.
  final ValueChanged<String>? onWahl;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      const abstand = MMass.s8;
      final n = personen.length;
      // Wo Platz ist, stehen alle in einer Reihe.
      final spalten = box.maxWidth < 560 ? 2 : (n <= 4 ? n.clamp(1, 4) : 3);
      final breite = ((box.maxWidth - abstand * (spalten - 1)) / spalten).floorToDouble();
      return Wrap(
        spacing: abstand,
        runSpacing: abstand,
        children: [
          for (final p in personen)
            SizedBox(
              width: breite,
              height: breite * (spalten > 3 ? 1.4 : 1.12),
              child: _Feld(
                key: ValueKey('verdaechtig-${p.id}'),
                person: p,
                gewaehlt: gewaehlt == p.id,
                dunkel: gewaehlt != null && gewaehlt != p.id,
                onTap: onWahl == null ? null : () => onWahl!(p.id),
              ),
            ),
        ],
      );
    },
  );
}

class _Feld extends StatelessWidget {
  const _Feld({super.key, required this.person, required this.gewaehlt, required this.dunkel, required this.onTap});

  final Verdaechtig person;
  final bool gewaehlt;
  final bool dunkel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final s = MSchrift.von(context);
    final p = person;
    // Dunkle und graue Figurenfarben bekommen Licht, sonst stünde jemand vor schwarzer Wand.
    final ton = HSLColor.fromColor(HSLColor.fromColor(p.farbe).saturation < 0.18 ? Color.lerp(p.farbe, f.akzent, 0.3)! : p.farbe);
    final licht = ton.withLightness(ton.lightness.clamp(0.3, 0.48)).toColor();
    final dauer = MBewegung.normal(context);
    return Semantics(
      button: true,
      selected: gewaehlt,
      inMutuallyExclusiveGroup: true,
      label: p.titel.isEmpty ? p.name : '${p.name}, ${p.titel}',
      onTap: onTap,
      excludeSemantics: true,
      child: MTipp(
        onTap: onTap,
        child: AnimatedContainer(
          duration: dauer,
          foregroundDecoration: BoxDecoration(
            color: dunkel ? f.grund.withValues(alpha: 0.62) : f.grund.withValues(alpha: 0),
            border: Border.all(color: gewaehlt ? f.akzent : f.linieStark, width: gewaehlt ? 3 : 1),
          ),
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0, -0.25),
              radius: gewaehlt ? 1.05 : 0.85,
              colors: [Color.lerp(licht, Colors.white, gewaehlt ? 0.3 : 0.08)!, Color.lerp(licht, Colors.black, 0.78)!],
            ),
          ),
          child: ClipRect(
            child: LayoutBuilder(
              builder: (context, box) => Stack(
                fit: StackFit.expand,
                clipBehavior: Clip.none,
                children: [
                  if (p.look case final look?)
                    Positioned(
                      left: box.maxWidth * -0.04,
                      right: box.maxWidth * -0.04,
                      bottom: 0,
                      height: box.maxWidth * 1.08,
                      child: AnimatedScale(
                        duration: dauer,
                        curve: Curves.easeOutCubic,
                        scale: gewaehlt ? 1.1 : 1,
                        alignment: Alignment.bottomCenter,
                        child: Portrait(look: look, size: box.maxWidth * 1.08, background: false),
                      ),
                    ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x00000000), Color(0xE6000000)], stops: [0.5, 0.92]),
                    ),
                  ),
                  Positioned(
                    left: 12,
                    right: 10,
                    bottom: 8,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (gewaehlt) const Padding(padding: EdgeInsets.only(bottom: 6), child: MSignalstrich()),
                        MGanzeWorte(p.name, stil: s.ueberschrift.copyWith(fontSize: 26, height: 1.02), minimum: 15),
                        if (p.titel.isNotEmpty) Text(p.titel, maxLines: 1, overflow: TextOverflow.ellipsis, style: s.leise.copyWith(fontSize: 14)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
