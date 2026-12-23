import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../l10n/gen/app_localizations.dart';
import '../../l10n/sprache.dart';
import '../../stil/mappe/abend2_bausteine.dart';
import '../../stil/mappe/assistent_formular.dart';
import '../../stil/stil.dart';
import '../sitzung.dart';

/// Der Ermittlungsbogen am Bildschirm, wie auf Papier: vier Verdächtige, je Art
/// von Fund eine Zeile, darunter die Regel, wer ausscheidet.
///
/// Hilft das Resümee mit, kommen die Kreuze aus den Funden; kombiniert der Tisch
/// selbst ([PartySitzung.kombinieren]), setzt er sie von Hand. Durchgestrichen
/// wird immer von Hand: Der Bogen sagt nie, wer übrig bleibt.
Future<void> zeigeErmittlungsbogen(BuildContext context, PartySitzung s) => showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.6),
      builder: (c) => MKarteiFenster(
        titel: s.ui('ui.druck.bogen.ermittlung'),
        neigung: 0.002,
        inhalt: ListenableBuilder(
          listenable: s,
          builder: (context, _) => ErmittlungsbogenTafel(
            personen: [
              for (final p in s.kernverdaechtige) (id: p, name: s.figurName(p), look: s.figurAussehen(p), farbe: s.figurFarbe(p)),
            ],
            arten: [for (final a in s.bogenArten) (id: a, name: s.ui('ui.druck.bogen.typ.$a'))],
            kreuze: s.bogenKreuze,
            gestrichen: s.bogenGestrichen,
            selbst: s.kombinieren,
            solo: s.solo,
            regelTitel: s.ui('ui.druck.bogen.ausscheiden'),
            regeln: [for (final k in const ['ermittlungsbogen.entlastet', 'ermittlungsbogen.ueberfuehrt']) if (s.hatText(k)) s.text(k)],
            onKreuz: s.bogenKreuz,
            onStreichen: s.bogenStreichen,
          ),
        ),
        aktionen: [MKnopf(text: s.ui('ui.allgemein.zurueck'), art: MKnopfArt.zweit, onPressed: () => Navigator.of(c).pop())],
      ),
    );

/// Knopf zum Ermittlungsbogen, neben dem Notizbuch.
class ErmittlungsbogenKnopf extends StatelessWidget {
  const ErmittlungsbogenKnopf({super.key, required this.sitzung, this.art = MKnopfArt.leise});

  final PartySitzung sitzung;
  final MKnopfArt art;

  @override
  Widget build(BuildContext context) => MKnopf(
        text: sitzung.ui('ui.druck.bogen.ermittlung'),
        art: art,
        icon: Icons.grid_on_rounded,
        ganzeWorte: true,
        onPressed: () => zeigeErmittlungsbogen(context, sitzung),
      );
}

typedef BogenPerson = ({String id, String name, LookDef look, Color farbe});
typedef BogenArt = ({String id, String name});

/// Die Tabelle des Bogens ohne Fenster, auch für den Detektiv am eigenen Handy.
class ErmittlungsbogenTafel extends StatelessWidget {
  const ErmittlungsbogenTafel({
    super.key,
    required this.personen,
    required this.arten,
    required this.kreuze,
    required this.gestrichen,
    required this.selbst,
    required this.solo,
    required this.regelTitel,
    required this.regeln,
    required this.onKreuz,
    required this.onStreichen,
  });

  final List<BogenPerson> personen;
  final List<BogenArt> arten;

  /// Arten mit Kreuz je Person.
  final Map<String, Set<String>> kreuze;
  final Set<String> gestrichen;

  /// Setzt der Tisch die Kreuze von Hand?
  final bool selbst;
  final bool solo;
  final String regelTitel;
  final List<String> regeln;
  final void Function(String person, String art) onKreuz;
  final ValueChanged<String> onStreichen;

  /// Unter dieser Breite (in Schriftgrößen gemessen) steht die Art über ihrer Zeile.
  static const _nebeneinander = 480.0;

  @override
  Widget build(BuildContext context) {
    final l = oberflaeche;
    final wer = solo ? 'ja' : 'nein';
    return LayoutBuilder(
      builder: (context, box) {
        final schrift = MediaQuery.textScalerOf(context).scale(14) / 14;
        final breit = box.maxWidth / schrift >= _nebeneinander;
        final links = breit ? box.maxWidth * 0.3 : 0.0;
        final spalte = (box.maxWidth - links) / personen.length;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(selbst ? l.bogen_hinweis_selbst(wer) : l.bogen_hinweis(wer), style: MPapierSchrift.leise),
            const SizedBox(height: MMass.s12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                SizedBox(width: links),
                for (final (i, p) in personen.indexed)
                  SizedBox(
                    width: spalte,
                    child: _Kopf(person: p, nr: i, breite: spalte, gestrichen: gestrichen.contains(p.id), onTap: () => onStreichen(p.id)),
                  ),
              ],
            ),
            const SizedBox(height: MMass.s4),
            for (final a in arten) _zeile(l, a, breit: breit, links: links, spalte: spalte),
            Container(height: 1, color: _linie),
            if (regeln.isNotEmpty) ...[
              const SizedBox(height: MMass.s16),
              MGanzwortText(regelTitel, style: MPapierSchrift.ueberschrift.copyWith(fontSize: 17)),
              for (final r in regeln) Padding(padding: const EdgeInsets.only(top: 6), child: Text(r, style: MPapierSchrift.text.copyWith(fontSize: 15))),
            ],
          ],
        );
      },
    );
  }

  static final _linie = MRoh.tinte.withValues(alpha: 0.22);

  Widget _zeile(L l, BogenArt art, {required bool breit, required double links, required double spalte}) {
    // Der Schlüsselbeweis wiegt am meisten: rot wie auf dem Formular.
    final stil = MPapierSchrift.maschine.copyWith(fontSize: 14, color: art.id == 'schluesselbeweis' ? MRoh.stempelRot : null);
    final felder = [
      for (final p in personen)
        SizedBox(
          width: spalte,
          child: _Feld(
            text: l.bogen_feld(p.name, art.name),
            kreuz: kreuze[p.id]?.contains(art.id) ?? false,
            blass: gestrichen.contains(p.id),
            samen: Object.hash(p.id, art.id),
            hoehe: breit ? MMass.tippflaeche : (selbst ? 40 : 30),
            onTap: selbst ? () => onKreuz(p.id, art.id) : null,
          ),
        ),
    ];
    return DecoratedBox(
      decoration: BoxDecoration(border: Border(top: BorderSide(color: _linie))),
      child: breit
          ? Row(children: [SizedBox(width: links, child: Text(art.name, style: stil)), ...felder])
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(padding: const EdgeInsets.only(top: 6), child: Text(art.name, style: stil)),
                Row(children: felder),
              ],
            ),
    );
  }
}

/// Kopf einer Spalte: Foto und Name; ein Tipp streicht die Person durch oder nimmt sie wieder auf.
class _Kopf extends StatelessWidget {
  const _Kopf({required this.person, required this.nr, required this.breite, required this.gestrichen, required this.onTap});

  final BogenPerson person;
  final int nr;
  final double breite;
  final bool gestrichen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = oberflaeche;
    return Semantics(
      button: true,
      toggled: gestrichen,
      label: gestrichen ? l.bogen_gestrichen(person.name) : l.bogen_streichen(person.name),
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          key: ValueKey('bogen-name-${person.id}'),
          onTap: onTap,
          splashFactory: NoSplash.splashFactory,
          borderRadius: BorderRadius.circular(3),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
            child: CustomPaint(
              foregroundPainter: gestrichen ? _Strich(samen: nr) : null,
              child: AnimatedOpacity(
                duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 180),
                opacity: gestrichen ? 0.45 : 1,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    MFotoabzug(look: person.look, groesse: (breite - 28).clamp(34.0, 76.0), neigung: nr.isEven ? 0.02 : -0.025, akzent: person.farbe),
                    const SizedBox(height: 4),
                    // Lange Namen werden kleiner, statt mitten im Wort zu brechen.
                    FittedBox(fit: BoxFit.scaleDown, child: Text(person.name, style: MPapierSchrift.ueberschrift.copyWith(fontSize: 15))),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Ein Kästchen der Tabelle; ohne [onTap] zeigt es nur das Kreuz.
class _Feld extends StatelessWidget {
  const _Feld({required this.text, required this.kreuz, required this.blass, required this.samen, required this.hoehe, required this.onTap});

  final String text;
  final bool kreuz;
  final bool blass;
  final int samen;
  final double hoehe;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        label: text,
        checked: kreuz,
        button: onTap != null,
        onTap: onTap,
        excludeSemantics: true,
        child: InkResponse(
          onTap: onTap,
          radius: 22,
          splashFactory: NoSplash.splashFactory,
          child: SizedBox(
            height: hoehe,
            child: Center(
              child: Opacity(opacity: blass ? 0.4 : 1, child: MKaestchen(gewaehlt: kreuz, groesse: 20, samen: samen & 0xffff)),
            ),
          ),
        ),
      );
}

/// Zwei schnelle Striche mit dem Rotstift über Foto und Name.
class _Strich extends CustomPainter {
  const _Strich({required this.samen});

  final int samen;

  @override
  void paint(Canvas canvas, Size size) {
    final stift = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = MRoh.stempelRot.withValues(alpha: 0.85);
    final w = size.width, h = size.height, v = samen.isEven ? 0.0 : 0.04;
    canvas
      ..drawPath(
        Path()
          ..moveTo(w * 0.08, h * (0.82 - v))
          ..quadraticBezierTo(w * 0.45, h * (0.5 + v), w * 0.94, h * (0.12 + v)),
        stift,
      )
      ..drawPath(
        Path()
          ..moveTo(w * 0.12, h * (0.16 + v))
          ..quadraticBezierTo(w * 0.5, h * (0.42 + v), w * 0.9, h * (0.86 - v)),
        stift,
      );
  }

  @override
  bool shouldRepaint(_Strich alt) => alt.samen != samen;
}
