import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../../stil/stil.dart';
import '../../ui/als_bild.dart';
import '../../ui/haptics.dart';
import '../bild/holz.dart';
import '../tisch.dart';
import '../vorrat.dart';
import '../werk.dart';

/// Was jedes Werk am Schrank braucht. [onTu] schickt einen Handgriff los, [rest] ist die Uhr.
abstract class Werkbild<F extends Fach> extends StatefulWidget {
  const Werkbild({super.key, required this.fach, required this.vorrat, required this.papagei, required this.rest, required this.letzte, required this.onTu});
  final F fach;
  final Unruhvorrat vorrat;

  /// Die Wörter des Papageis, in der Sprache des Schranks.
  final List<String> papagei;
  final ValueNotifier<int> rest;

  /// Die letzte Tat an diesem Fach.
  final Tat? letzte;
  final void Function(List<int> was) onTu;
}

/// Ein Knopf aus Elfenbein im Messingrahmen, mit einem Wort oder einem Bild darauf.
class Beinknopf extends StatelessWidget {
  const Beinknopf({super.key, required this.name, required this.onTap, this.unten = false, this.lampe, this.child, this.groesse = 21});

  /// Steht darauf, wenn [child] fehlt, und wird vorgelesen.
  final String name;
  final VoidCallback? onTap;

  /// Bleibt gedrückt.
  final bool unten;

  /// Eine Lampe in der Ecke, an oder aus.
  final bool? lampe;
  final Widget? child;
  final double groesse;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onTap != null,
    label: name,
    checked: lampe,
    excludeSemantics: true,
    onTap: onTap,
    child: MTipp(
      onTap: onTap == null
          ? null
          : () {
              Haptics.light();
              Klang.instanz.spiele('tippen', varianten: 3, laut: 0.7);
              onTap!();
            },
      child: AlsBild(
        rand: 3,
        child: CustomPaint(
          painter: Knopfgrund(unten: unten, lampe: lampe),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
            child: Center(
              child: child ?? FittedBox(fit: BoxFit.scaleDown, child: Text(name, maxLines: 1, style: MDruckSchrift.text.copyWith(fontSize: groesse, height: 1.15, fontWeight: FontWeight.w700, color: Holz.tinte))),
            ),
          ),
        ),
      ),
    ),
  );
}

class Knopfgrund extends CustomPainter {
  const Knopfgrund({this.unten = false, this.lampe, this.farbe = Holz.bein});
  final bool unten;
  final bool? lampe;
  final Color farbe;

  @override
  void paint(Canvas c, Size s) {
    final r = Offset.zero & s, innen = r.deflate(4).translate(0, unten ? 1.5 : -1);
    c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(8)), messing(r, matt: true));
    c.drawRRect(RRect.fromRectAndRadius(r.deflate(3), const Radius.circular(6)), Paint()..color = const Color(0xFF2A190D));
    final f = unten ? Color.lerp(farbe, const Color(0xFF8A7348), 0.45)! : farbe;
    c.drawRRect(
      RRect.fromRectAndRadius(innen, const Radius.circular(5)),
      Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color.lerp(f, Colors.white, unten ? 0 : 0.5)!, f, Color.lerp(f, const Color(0xFF6B5228), 0.35)!], stops: const [0, 0.35, 1]).createShader(innen),
    );
    if (lampe case final an?) maleLampe(c, Offset(r.right - 13, 13), 4.5, Holz.lampeAn, an: an);
  }

  @override
  bool shouldRepaint(Knopfgrund alt) => alt.unten != unten || alt.lampe != lampe || alt.farbe != farbe;
}

/// Lämpchen, wie weit ein Werk ist.
class Lampenreihe extends StatelessWidget {
  const Lampenreihe({super.key, required this.an, required this.von});
  final int an, von;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      width: von * 26,
      height: 26,
      child: AlsBild(
        rand: 6,
        child: CustomPaint(
          painter: Kleinbild((c, s) {
            for (var i = 0; i < von; i++) {
              maleLampe(c, Offset(13 + i * 26, 13), 6, Holz.lampeAn, an: i < an);
            }
          }, (an, von)),
        ),
      ),
    ),
  );
}

/// Ein Messingschild mit einem Wort.
class Messingschild extends StatelessWidget {
  const Messingschild(this.text, {super.key, this.groesse = 22, this.innen = const EdgeInsets.symmetric(horizontal: 26, vertical: 7)});
  final String text;
  final double groesse;
  final EdgeInsets innen;

  @override
  Widget build(BuildContext context) => AlsBild(
    rand: 3,
    child: CustomPaint(
      painter: Kleinbild((c, s) => maleMessingschild(c, Offset.zero & s), text),
      child: Padding(
        padding: innen,
        child: FittedBox(fit: BoxFit.scaleDown, child: Text(text, maxLines: 1, style: MDruckSchrift.titel.copyWith(fontSize: groesse, height: 1.05, color: const Color(0xFF2E1D08)))),
      ),
    ),
  );
}

/// Die letzte Tat an einem Fach, falls sie dieses betraf.
typedef Tat = ({int nr, String von, int fach, Seite seite, List<int> was, Antwort antwort});
Tat? tatAn(Haustisch t, int fach) => t.letzte?.fach == fach ? t.letzte : null;
