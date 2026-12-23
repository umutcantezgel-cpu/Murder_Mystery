import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show Entscheidung, LookDef;

import '../l10n/sprache.dart';
import '../stil/stil.dart';
import 'daten.dart';
import 'party_stil.dart';
import 'personenkachel.dart';
import 'runden_texte.dart';
import 'sitzung.dart';

/// Was an der Fallwand ([Pinnwand]) steht. Am Tisch kommt es aus der [PartySitzung], bei
/// einem Online-Gast aus der öffentlichen Ansicht des Raums.
class PinnwandInhalt {
  PinnwandInhalt({
    required this.daten,
    required this.look,
    required this.farbe,
    required Map<String, List<String>> funde,
    required this.gewaehlt,
  }) : zettel = [for (final f in funde.entries) if (f.value.isNotEmpty) if (_entscheidung(daten, f.key) case final e?) (e, f.value)];

  factory PinnwandInhalt.ausSitzung(PartySitzung s) => PinnwandInhalt(
        daten: s.daten,
        look: s.figurAussehen,
        farbe: s.figurFarbe,
        funde: {for (final f in s.funde.entries) f.key: [for (final a in f.value) a.text]},
        gewaehlt: s.spiel.gewaehlt,
      );

  final PartyDaten daten;
  final LookDef Function(String person) look;
  final Color? Function(String person) farbe;

  /// Gewählte Option je Entscheidung.
  final Map<String, String> gewaehlt;

  /// Je Zettel die Entscheidung mit ihrer Frage und die Funde dazu.
  final List<(Entscheidung, List<String>)> zettel;

  List<String> get verdaechtige => daten.kanon.kernverdaechtige;
  String name(String figur) => daten.kanon.figur(figur)!['name'] as String;

  static Entscheidung? _entscheidung(PartyDaten d, String id) {
    for (final e in d.karte.ermittlung.entscheidungen) {
      if (e.id == id) return e;
    }
    return null;
  }
}

/// Die Fallwand: oben die vier Verdächtigen, darunter alle bisherigen Funde. Ein
/// roter Faden führt von einem Fund zu jeder verdächtigen Person, die darin
/// vorkommt. Ein Tipp auf jemanden holt genau diese Funde ins Licht. Die Wand
/// wiederholt nur, was alle lesen können, und ist kein Urteil; das steht auch da.
///
/// Auf schmalen Seiten stehen die Funde untereinander, ohne Fäden.
class Pinnwand extends StatefulWidget {
  const Pinnwand({super.key, required this.inhalt});

  final PinnwandInhalt inhalt;

  /// Passt die Wand neben alles andere auf diese Seite?
  static bool zeigt(BuildContext context, PinnwandInhalt inhalt) => MRahmen.doppelseite(context) && inhalt.zettel.isNotEmpty;

  @override
  State<Pinnwand> createState() => _PinnwandState();
}

class _PinnwandState extends State<Pinnwand> {
  final Map<String, GlobalKey> _personen = {}, _zettel = {};
  final GlobalKey _wand = GlobalKey();

  /// Wessen Funde gerade im Licht stehen.
  String? _licht;

  PinnwandInhalt get w => widget.inhalt;

  /// Die Verdächtigen, die ein Text beim Namen nennt.
  late final Map<String, RegExp> _namen = _namenMuster(w);

  List<String> _genannt(Entscheidung e, List<String> texte) {
    final text = [e.frage, ...texte].join(' ');
    return [for (final n in _namen.entries) if (n.value.hasMatch(text)) n.key];
  }

  @override
  Widget build(BuildContext context) {
    final breit = MRahmen.doppelseite(context);
    final genannt = {for (final (e, texte) in w.zettel) e.id: _genannt(e, texte)};
    final faeden = [
      if (breit)
        for (final (e, _) in w.zettel)
          for (final p in genannt[e.id]!)
            (_personen.putIfAbsent(p, GlobalKey.new), _zettel.putIfAbsent(e.id, GlobalKey.new), _licht == null || _licht == p),
    ];
    final f = context.farben;
    return Stack(
      key: _wand,
      children: [
        // Die Fäden laufen hinter den Funden, so bleibt jeder Text frei.
        Positioned.fill(child: ExcludeSemantics(child: CustomPaint(painter: _FadenMaler(_wand, faeden, f.signal)))),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            PersonenGitter(
              anzahl: w.verdaechtige.length,
              hoechstens: 4,
              wunsch: breit ? 210 : 84,
              abstand: breit ? MMass.s20 : MMass.s8,
              bauen: (context, i, breite) {
                final p = w.verdaechtige[i];
                return KeyedSubtree(
                  key: _personen.putIfAbsent(p, GlobalKey.new),
                  child: PersonenKachel(
                    key: ValueKey('wand-$p'),
                    look: w.look(p),
                    name: w.name(p),
                    farbe: w.farbe(p),
                    breite: breite,
                    verhaeltnis: breit ? 0.96 : 1.12,
                    gewaehlt: _licht == p,
                    gedimmt: _licht != null && _licht != p,
                    onTap: () => setState(() => _licht = _licht == p ? null : p),
                  ),
                );
              },
            ),
            if (!breit) Padding(padding: const EdgeInsets.only(top: MMass.s12), child: Text(oberflaeche.fallwand_tipp, style: context.schrift.leise)),
            SizedBox(height: breit ? 64 : MMass.s16),
            MSpalten(
              spalten: 3,
              abstand: 18,
              kinder: [
                for (final (e, texte) in w.zettel)
                  Padding(
                    padding: EdgeInsets.only(bottom: breit ? 22 : MMass.s12),
                    child: AnimatedOpacity(
                      duration: MBewegung.schnell(context),
                      opacity: _licht == null || genannt[e.id]!.contains(_licht) ? 1 : 0.32,
                      child: _fund(e, texte, genannt[e.id]!),
                    ),
                  ),
              ],
            ),
            if (breit) Text([oberflaeche.fallwand_tipp, if (faeden.isNotEmpty) rundenTexte['ui.pinnwand.hinweis']!].join(' '), style: context.schrift.leise),
          ],
        ),
      ],
    );
  }

  /// Ein Fund: die Frage, was herauskam, wo es herkommt und wer darin vorkommt.
  Widget _fund(Entscheidung e, List<String> texte, List<String> genannt) {
    final option = w.gewaehlt[e.id];
    // Wer dafür befragt oder untersucht wurde, steht als Bild daneben.
    final zeuge = option == null ? null : e.option(option).ziel['person'];
    return KeyedSubtree(
      key: _zettel.putIfAbsent(e.id, GlobalKey.new),
      child: MBlatt(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(e.frage, style: MPapierSchrift.zwischentitel.copyWith(color: context.farben.akzent)),
            const SizedBox(height: 6),
            for (final t in texte) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(t, style: MPapierSchrift.text)),
            Row(
              children: [
                if (option != null) ...[
                  if (zeuge != null) ...[
                    ExcludeSemantics(child: MPortrait(look: w.look(zeuge), groesse: 40, akzent: w.farbe(zeuge))),
                    const SizedBox(width: 10),
                  ],
                  Expanded(child: Text(e.option(option).text, style: MPapierSchrift.leise)),
                ] else
                  const Spacer(),
                // Auf dem Handy gibt es keine Fäden: Farbpunkte sagen, um wen es geht.
                if (!MRahmen.doppelseite(context))
                  for (final p in genannt)
                    Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: Semantics(label: w.name(p), child: MPortrait(look: w.look(p), groesse: 30, akzent: w.farbe(p))),
                    ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Je Verdächtigem ein Muster für seinen Namen im Text, auch im Genitiv. Es zählen nur Wörter, die
/// in der Akte zu genau einer Figur gehören, so trifft „Lady Constance“ auch „Constances Zimmer“.
Map<String, RegExp> _namenMuster(PinnwandInhalt inhalt) {
  List<String> worte(String figur) => [for (final w in inhalt.name(figur).split(' ')) if (w.length > 2) w];
  final alle = [for (final f in inhalt.daten.npcKennung.keys) worte(f)];
  return {
    for (final p in inhalt.verdaechtige)
      if ([for (final w in worte(p)) if (alle.where((n) => n.contains(w)).length < 2) RegExp.escape(w)] case final eigene when eigene.isNotEmpty)
        p: RegExp('(?<!\\p{L})(?:${eigene.join('|')})(?:s|’s|\'s|’)?(?!\\p{L})', unicode: true),
  };
}

/// Rote Fäden zwischen einer Person und einem Fund. Beim Malen steht das Layout
/// fest, darum liest der Maler die Lage der Enden selbst.
class _FadenMaler extends CustomPainter {
  _FadenMaler(this.wand, this.faeden, this.farbe);

  final GlobalKey wand;

  /// Je Faden Person (Ende unten), Fund (Ende oben) und ob er im Licht steht.
  final List<(GlobalKey, GlobalKey, bool)> faeden;
  final Color farbe;

  @override
  void paint(Canvas canvas, Size size) {
    final brett = wand.currentContext?.findRenderObject();
    if (brett is! RenderBox) return;
    Offset? stelle(GlobalKey k, Offset Function(Size) wo) {
      final box = k.currentContext?.findRenderObject();
      return box is RenderBox && box.hasSize ? box.localToGlobal(wo(box.size), ancestor: brett) : null;
    }

    for (final (person, zettel, hell) in [...faeden.where((f) => !f.$3), ...faeden.where((f) => f.$3)]) {
      final a = stelle(person, (g) => Offset(g.width / 2, g.height));
      final b = stelle(zettel, (g) => Offset(g.width / 2, 0));
      if (a == null || b == null) continue;
      final faden = Path()
        ..moveTo(a.dx, a.dy)
        ..cubicTo(a.dx, a.dy + (b.dy - a.dy) * 0.55, b.dx, b.dy - (b.dy - a.dy) * 0.45, b.dx, b.dy);
      final strich = Paint()..style = PaintingStyle.stroke;
      if (hell) {
        canvas.drawPath(
          faden,
          strich
            ..strokeWidth = 7
            ..color = farbe.withValues(alpha: 0.28)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
        );
      }
      canvas.drawPath(
        faden,
        strich
          ..strokeWidth = hell ? 2.4 : 1.2
          ..color = farbe.withValues(alpha: hell ? 0.95 : 0.25)
          ..maskFilter = null,
      );
      for (final o in [a, b]) {
        canvas.drawCircle(o, hell ? 5 : 3, Paint()..color = farbe.withValues(alpha: hell ? 1 : 0.35));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _FadenMaler alt) => true;
}
