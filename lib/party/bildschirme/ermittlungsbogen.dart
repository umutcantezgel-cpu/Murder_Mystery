import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../l10n/gen/app_localizations.dart';
import '../../l10n/sprache.dart';
import '../../stil/mappe/abend2_bausteine.dart';
import '../../stil/stil.dart';
import '../sitzung.dart';

/// Der Ermittlungsbogen am Bildschirm: vier Verdächtige nebeneinander, je Art von Fund eine
/// Zeile, darunter die Regel, wer ausscheidet.
///
/// Hilft das Resümee mit, kommen die Kreuze aus den Funden; kombiniert der Tisch
/// selbst ([PartySitzung.kombinieren]), setzt er sie von Hand. Durchgestrichen
/// wird immer von Hand: Der Bogen sagt nie, wer übrig bleibt.
Future<void> zeigeErmittlungsbogen(BuildContext context, PartySitzung s) => showDialog<void>(
      context: context,
      useSafeArea: false,
      builder: (c) => MKulisse(
        bild: 4,
        offen: 0.16,
        child: Scaffold(
          backgroundColor: MFarben.von(c).grund,
          body: MRahmen(
            titel: s.ui('ui.druck.bogen.ermittlung'),
            untertitel: ErmittlungsbogenTafel.hinweisText(selbst: s.kombinieren, solo: s.solo),
            aktionen: [MKnopf(text: s.ui('ui.allgemein.zurueck'), icon: Icons.arrow_back_rounded, onPressed: () => Navigator.of(c).pop())],
            child: ListenableBuilder(
              listenable: s,
              builder: (context, _) => ErmittlungsbogenTafel(
                hinweis: false,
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
          ),
        ),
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
    this.hinweis = true,
  });

  /// Steht der Satz zur Bedienung über der Tabelle? Die eigene Seite zeigt ihn unter dem Titel.
  final bool hinweis;

  static String hinweisText({required bool selbst, required bool solo}) =>
      selbst ? oberflaeche.bogen_hinweis_selbst(solo ? 'ja' : 'nein') : oberflaeche.bogen_hinweis(solo ? 'ja' : 'nein');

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
            if (hinweis) ...[Text(hinweisText(selbst: selbst, solo: solo), style: MPapierSchrift.text), const SizedBox(height: MMass.s20)],
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                SizedBox(width: links),
                for (final p in personen)
                  SizedBox(
                    width: spalte,
                    child: _Kopf(person: p, breite: spalte, gestrichen: gestrichen.contains(p.id), onTap: () => onStreichen(p.id)),
                  ),
              ],
            ),
            const SizedBox(height: MMass.s4),
            for (final a in arten) _zeile(context, l, a, breit: breit, links: links, spalte: spalte),
            ColoredBox(color: MFarben.von(context).linieStark, child: const SizedBox(height: 1)),
            if (regeln.isNotEmpty) ...[
              const SizedBox(height: MMass.s24),
              MGanzwortText(regelTitel, style: MPapierSchrift.zwischentitel),
              for (final r in regeln) Padding(padding: const EdgeInsets.only(top: MMass.s8), child: Text(r, style: MPapierSchrift.text)),
            ],
          ],
        );
      },
    );
  }

  Widget _zeile(BuildContext context, L l, BogenArt art, {required bool breit, required double links, required double spalte}) {
    final f = MFarben.von(context);
    // Der Schlüsselbeweis wiegt am meisten.
    final stil = MPapierSchrift.zwischentitel.copyWith(fontSize: 18, color: art.id == 'schluesselbeweis' ? f.akzent : null);
    final felder = [
      for (final p in personen)
        SizedBox(
          width: spalte,
          child: _Feld(
            text: l.bogen_feld(p.name, art.name),
            kreuz: kreuze[p.id]?.contains(art.id) ?? false,
            farbe: p.farbe,
            blass: gestrichen.contains(p.id),
            onTap: selbst ? () => onKreuz(p.id, art.id) : null,
          ),
        ),
    ];
    return DecoratedBox(
      decoration: BoxDecoration(border: Border(top: BorderSide(color: f.linieStark))),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: breit
            ? Row(children: [SizedBox(width: links, child: Text(art.name, style: stil)), ...felder])
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(padding: const EdgeInsets.only(top: 4), child: Text(art.name, style: stil)),
                  Row(children: felder),
                ],
              ),
      ),
    );
  }
}

/// Kopf einer Spalte: die Person und ihr Name; ein Tipp streicht sie durch oder nimmt sie wieder auf.
class _Kopf extends StatelessWidget {
  const _Kopf({required this.person, required this.breite, required this.gestrichen, required this.onTap});

  final BogenPerson person;
  final double breite;
  final bool gestrichen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = oberflaeche;
    final f = MFarben.von(context);
    final bild = (breite - 10).clamp(40.0, 150.0);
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
          highlightColor: f.akzentSchwach,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox.square(
                  dimension: bild,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      MPortrait(look: person.look, groesse: bild, akzent: person.farbe),
                      AnimatedOpacity(
                        duration: MBewegung.schnell(context),
                        opacity: gestrichen ? 0.68 : 0,
                        child: ColoredBox(color: f.grund),
                      ),
                      TweenAnimationBuilder<double>(
                        tween: Tween(end: gestrichen ? 1 : 0),
                        duration: MBewegung.normal(context),
                        curve: Curves.easeOutCubic,
                        builder: (context, t, _) => t == 0 ? const SizedBox.shrink() : CustomPaint(painter: _Strich(t, f.signal)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                // Lange Namen werden kleiner, statt mitten im Wort zu brechen.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(person.name, style: MPapierSchrift.zwischentitel.copyWith(fontSize: 19, color: gestrichen ? f.papierLeise : null)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Ein schräges Feld der Tabelle; ohne [onTap] zeigt es nur, ob etwas gefunden wurde.
class _Feld extends StatelessWidget {
  const _Feld({required this.text, required this.kreuz, required this.farbe, required this.blass, required this.onTap});

  final String text;
  final bool kreuz;
  final Color farbe;
  final bool blass;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return Semantics(
      label: text,
      checked: kreuz,
      button: onTap != null,
      onTap: onTap,
      excludeSemantics: true,
      child: MTipp(
        onTap: onTap,
        child: SizedBox(
          height: onTap == null ? 40 : MMass.tippflaeche,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 110),
                child: AnimatedOpacity(
                  duration: MBewegung.schnell(context),
                  opacity: blass ? 0.35 : 1,
                  child: AnimatedContainer(
                    duration: MBewegung.schnell(context),
                    decoration: ShapeDecoration(
                      color: kreuz ? f.akzent : f.papier.withValues(alpha: 0.06),
                      shape: MSchraege(links: true, schraege: 9, side: BorderSide(color: kreuz ? f.akzent : f.linieStark, width: 1.4)),
                    ),
                    child: Center(child: kreuz ? Icon(Icons.close_rounded, size: 24, color: f.akzentAuf) : null),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Der Balken, der eine Person durchstreicht; er zieht sich von unten links nach oben rechts.
class _Strich extends CustomPainter {
  const _Strich(this.weit, this.farbe);

  final double weit;
  final Color farbe;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height, d = w * 0.09;
    final x = -w * 0.04 + (w * 1.08) * weit, y = h * 0.86 - h * 0.72 * weit;
    canvas.drawPath(
      Path()
        ..moveTo(-w * 0.04, h * 0.86)
        ..lineTo(x, y)
        ..lineTo(x, y + d)
        ..lineTo(-w * 0.04, h * 0.86 + d)
        ..close(),
      Paint()..color = farbe,
    );
  }

  @override
  bool shouldRepaint(_Strich alt) => alt.weit != weit || alt.farbe != farbe;
}
