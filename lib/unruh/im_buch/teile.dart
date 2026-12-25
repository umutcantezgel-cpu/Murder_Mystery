import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../../stil/stil.dart';
import '../../ui/haptics.dart';
import '../am_schrank/teile.dart' show Tat;
import '../handbuch.dart';
import '../vorrat.dart';
import '../werk.dart';

/// Was jede Seite des Handbuchs braucht. Ohne [fach] ist es das Handbuch zum Blättern, ohne Schrank.
abstract class Buchbild extends StatefulWidget {
  const Buchbild({super.key, required this.buch, required this.vorrat, required this.papagei, this.fach, this.letzte, this.onTu});
  final Handbuch buch;
  final Unruhvorrat vorrat;
  final List<String> papagei;
  final Fach? fach;
  final Tat? letzte;
  final void Function(List<int> was)? onTu;
}

/// Zeigt auf dem Papier an, was man angetippt hat: ein roter Kreis wie mit dem Buntstift.
const buntstift = Color(0xFFC8382E);

/// Etwas auf dem Papier zum Antippen, als Merkhilfe.
class Merkfeld extends StatelessWidget {
  const Merkfeld({super.key, required this.name, required this.an, required this.onTap, required this.child, this.innen = EdgeInsets.zero, this.radius = 8});
  final String name;
  final bool an;
  final VoidCallback? onTap;
  final Widget child;
  final EdgeInsets innen;
  final double radius;

  @override
  Widget build(BuildContext context) => Semantics(
    button: onTap != null,
    selected: an,
    label: name,
    excludeSemantics: true,
    onTap: onTap,
    child: MTipp(
      onTap: onTap == null
          ? null
          : () {
              Haptics.selection();
              Klang.instanz.spiele('stift', laut: 0.45);
              onTap!();
            },
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: an ? const Color(0x22C8382E) : const Color(0x0A2A211B),
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: an ? buntstift : const Color(0x332A211B), width: an ? 2.5 : 1),
        ),
        child: Padding(padding: innen, child: child),
      ),
    ),
  );
}

/// Eine Regel: links die Bedingung, dahinter, was zu tun ist.
class Regelzeile extends StatelessWidget {
  const Regelzeile({super.key, required this.nr, required this.wenn, required this.dann});
  final int nr;
  final String wenn, dann;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 34, child: Text('$nr', style: MDruckSchrift.titel.copyWith(fontSize: 26, height: 1.05, color: MDruck.rot))),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: '$wenn: ', style: const TextStyle(fontWeight: FontWeight.w700)),
                  TextSpan(text: dann),
                ],
              ),
              style: MDruckSchrift.text.copyWith(fontSize: 18.5, height: 1.35),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Eine kleine Überschrift im Handbuch.
class Zwischentitel extends StatelessWidget {
  const Zwischentitel(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 14, bottom: 6),
    child: Text(text, style: MDruckSchrift.ueberschrift.copyWith(fontSize: 21, height: 1.15)),
  );
}

/// Gleich breite Felder nebeneinander, so viele, wie passen.
class Feldergitter extends StatelessWidget {
  const Feldergitter({super.key, required this.breite, required this.kinder, this.abstand = 8, this.hoechstens = 99, this.wenigstens = 1});
  final double breite, abstand;
  final int hoechstens, wenigstens;
  final List<Widget> kinder;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final n = ((box.maxWidth + abstand) / (breite + abstand)).floor().clamp(wenigstens, hoechstens);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < kinder.length; i += n)
            Padding(
              padding: EdgeInsets.only(bottom: i + n < kinder.length ? abstand : 0),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var k = 0; k < n; k++) ...[
                      if (k > 0) SizedBox(width: abstand),
                      Expanded(child: i + k < kinder.length ? kinder[i + k] : const SizedBox()),
                    ],
                  ],
                ),
              ),
            ),
        ],
      );
    },
  );
}
