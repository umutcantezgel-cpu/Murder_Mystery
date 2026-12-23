import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show Entscheidung, LookDef;

import '../stil/mappe/abend2_bausteine.dart' show MKorkbrett;
import '../stil/stil.dart';
import 'daten.dart';
import 'runden_texte.dart';
import 'sitzung.dart';

/// Was an der [Pinnwand] hängt. Am Tisch kommt es aus der [PartySitzung], bei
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

/// Die Pinnwand der Ermittlung auf breiten Seiten (PC, Fernseher): oben die
/// vier Verdächtigen, darunter alle bisherigen Funde als Zettel. Ein roter Faden
/// führt von einem Zettel zu jeder verdächtigen Person, die darauf steht. Er
/// wiederholt nur, was alle lesen können, und ist kein Urteil; das steht auch
/// auf der Wand.
///
/// Auf schmalen Seiten bleibt es bei [oben]; die Funde stehen dort im Notizbuch.
class Pinnwand extends StatefulWidget {
  const Pinnwand({super.key, required this.inhalt, this.oben});

  final PinnwandInhalt inhalt;

  /// Eigene Reihe der Verdächtigen (Anklage). Was `anker` umhüllt, ist das Ende
  /// der Fäden zu dieser Person. Ohne sie stehen kleine Fotoabzüge oben.
  final Widget Function(BuildContext context, Widget Function(String person, Widget kind) anker)? oben;

  /// Gibt es auf dieser Seite etwas anzuheften?
  static bool zeigt(BuildContext context, PinnwandInhalt inhalt) => MRahmen.doppelseite(context) && inhalt.zettel.isNotEmpty;

  @override
  State<Pinnwand> createState() => _PinnwandState();
}

class _PinnwandState extends State<Pinnwand> {
  final Map<String, GlobalKey> _personen = {}, _zettel = {};
  final GlobalKey _wand = GlobalKey();

  PinnwandInhalt get w => widget.inhalt;

  Widget _anker(String person, Widget kind) => KeyedSubtree(key: _personen.putIfAbsent(person, GlobalKey.new), child: kind);

  /// Die Verdächtigen, die [text] beim Namen nennt.
  late final Map<String, RegExp> _namen = _namenMuster(w);

  List<String> _genannt(String text) => [for (final n in _namen.entries) if (n.value.hasMatch(text)) n.key];

  @override
  Widget build(BuildContext context) {
    final oben = widget.oben?.call(context, _anker) ?? _fotos();
    if (!Pinnwand.zeigt(context, w)) return MKorkbrett(padding: const EdgeInsets.fromLTRB(12, 12, 12, 14), child: oben);
    final faeden = [
      for (final (e, texte) in w.zettel)
        for (final p in _genannt([e.frage, ...texte].join(' '))) (_personen.putIfAbsent(p, GlobalKey.new), _zettel.putIfAbsent(e.id, GlobalKey.new)),
    ];
    return MKorkbrett(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
      child: Stack(
        key: _wand,
        children: [
          // Die Fäden laufen hinter den Zetteln, so bleibt jeder Text frei.
          Positioned.fill(child: ExcludeSemantics(child: CustomPaint(painter: _FadenMaler(_wand, faeden)))),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              oben,
              const SizedBox(height: 38),
              MSpalten(
                spalten: 3,
                abstand: 18,
                kinder: [for (final (i, (e, texte)) in w.zettel.indexed) Padding(padding: const EdgeInsets.only(bottom: 22), child: _fund(e, texte, i))],
              ),
              if (faeden.isNotEmpty)
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(padding: const EdgeInsets.fromLTRB(4, 0, 4, 8), child: _Klebezettel(rundenTexte['ui.pinnwand.hinweis']!)),
                ),
            ],
          ),
        ],
      ),
    );
  }

  /// Die vier Verdächtigen als kleine Abzüge, alle in derselben Gestalt.
  Widget _fotos() => Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          for (final (i, p) in w.verdaechtige.indexed)
            _anker(
              p,
              Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.topCenter,
                children: [
                  MFotoabzug(look: w.look(p), beschriftung: w.name(p), groesse: 128, neigung: i.isEven ? -0.03 : 0.025, akzent: w.farbe(p)),
                  const Positioned(top: -4, child: MReissnagel(groesse: 14)),
                ],
              ),
            ),
        ],
      );

  /// Ein Zettel: die Frage, was herauskam und wo es herkommt.
  Widget _fund(Entscheidung e, List<String> texte, int nr) {
    final option = w.gewaehlt[e.id];
    // Wer dafür befragt oder untersucht wurde, klebt als Foto auf dem Zettel.
    final zeuge = option == null ? null : e.option(option).ziel['person'];
    return KeyedSubtree(
      key: _zettel.putIfAbsent(e.id, GlobalKey.new),
      child: MBlatt(
        reissnagel: true,
        neigung: const [-0.011, 0.008, 0.013, -0.007, 0.01][nr % 5],
        samen: 120 + nr,
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(e.frage, style: MPapierSchrift.zwischentitel.copyWith(color: MRoh.stempelRot)),
            const SizedBox(height: 6),
            for (final t in texte) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(t, style: MPapierSchrift.text)),
            if (option != null)
              Row(
                children: [
                  if (zeuge != null) ...[
                    ExcludeSemantics(child: MFotoabzug(look: w.look(zeuge), groesse: 34, neigung: -0.04, akzent: w.farbe(zeuge))),
                    const SizedBox(width: 10),
                  ],
                  Expanded(child: Text(e.option(option).text, style: MPapierSchrift.maschine.copyWith(fontSize: 13, color: MRoh.tinteLeise))),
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

/// Kleiner gelber Zettel mit einem Hinweis zur Wand.
class _Klebezettel extends StatelessWidget {
  const _Klebezettel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Transform.rotate(
        angle: -0.006,
        child: DecoratedBox(
          decoration: const BoxDecoration(color: Color(0xFFEBD98F), boxShadow: [BoxShadow(color: Color(0x66000000), blurRadius: 4, offset: Offset(1, 2))]),
          child: Padding(padding: const EdgeInsets.fromLTRB(12, 7, 12, 7), child: Text(text, style: MPapierSchrift.hand.copyWith(fontSize: 17))),
        ),
      );
}

/// Rote Fäden zwischen zwei Stellen der Wand. Beim Malen steht das Layout fest,
/// darum liest der Maler die Lage der Enden selbst.
class _FadenMaler extends CustomPainter {
  _FadenMaler(this.wand, this.faeden);

  final GlobalKey wand;

  /// Je Faden Person (Ende unten am Foto) und Zettel (Ende oben am Reißnagel).
  final List<(GlobalKey, GlobalKey)> faeden;

  @override
  void paint(Canvas canvas, Size size) {
    final brett = wand.currentContext?.findRenderObject();
    if (brett is! RenderBox) return;
    Offset? stelle(GlobalKey k, Offset Function(Size) wo) {
      final box = k.currentContext?.findRenderObject();
      return box is RenderBox && box.hasSize ? box.localToGlobal(wo(box.size), ancestor: brett) : null;
    }

    for (final (person, zettel) in faeden) {
      final a = stelle(person, (g) => Offset(g.width / 2, g.height - 12));
      final b = stelle(zettel, (g) => Offset(g.width / 2, 4));
      if (a == null || b == null) continue;
      // Leicht durchhängend.
      final faden = Path()
        ..moveTo(a.dx, a.dy)
        ..quadraticBezierTo((a.dx + b.dx) / 2, (a.dy + b.dy) / 2 + 16, b.dx, b.dy);
      canvas.drawPath(
        faden.shift(const Offset(2, 3.5)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..color = const Color(0x59000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5),
      );
      canvas.drawPath(
        faden,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..color = const Color(0xFFC02832),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _FadenMaler alt) => true;
}
