import 'package:flutter/material.dart';
import 'package:mordakte_core/runden.dart';

import '../../stil/mappe/abend1_bausteine.dart';
import '../../l10n/sprache.dart';
import '../../stil/stil.dart';
import '../aussage_stimme.dart';
import '../ersthinweis.dart';
import '../erzaehler_ausgabe.dart';
import '../party_stil.dart';
import '../schon_gesagt.dart';
import '../sitzung.dart';

/// Der Mensch bleibt Detektiv: eine öffentliche Aussage nach der anderen,
/// ohne Rollenwechsel, Gesprächsuhr oder Zugriff auf ein fremdes Dossier.
///
/// Jede Aussage liegt als Vernehmungsprotokoll obenauf; dahinter deutet ein
/// Stapel an, dass noch weitere Protokolle folgen. Gespräche, in denen niemand
/// etwas zur Nacht sagt, liegen danach als Liste aus: Wer mag, hört hinein.
class SoloGespraecheBildschirm extends StatefulWidget {
  const SoloGespraecheBildschirm({super.key, required this.sitzung});
  final PartySitzung sitzung;

  @override
  State<SoloGespraecheBildschirm> createState() => _SoloGespraecheBildschirmState();
}

class _SoloGespraecheBildschirmState extends State<SoloGespraecheBildschirm> {
  /// Das erste Gespräch auf dem Tisch. Ein fortgesetzter Abend beginnt beim ersten ungehörten.
  late int _nummer = _ersteUngehoerte();
  PartySitzung get s => widget.sitzung;

  /// Das aufgeschlagene Gespräch am Rande.
  String? _amRande;

  int _ersteUngehoerte() {
    final liste = s.soloPflicht, gehoert = {for (final n in s.soloNotizen) n.id};
    final i = liste.indexWhere((g) => !gehoert.contains(g.id));
    return i < 0 ? liste.length : i;
  }

  /// Auf der Doppelseite liegen vier Protokolle nebeneinander, am Anfang neben dem Erzähler zwei.
  static const _breit = 4;
  int _anzahl(BuildContext context) => !MRahmen.doppelseite(context)
      ? 1
      : _nummer == 0 && s.erzaehler.isNotEmpty
          ? 2
          : _breit;

  void _zurueck(BuildContext context) => setState(() {
        final ab = _nummer - (MRahmen.doppelseite(context) ? _breit : 1);
        // Auf der ersten Seite liegen zwei: Von dort an geht es in Vierern weiter.
        _nummer = ab < 2 && MRahmen.doppelseite(context) ? 0 : ab.clamp(0, _nummer);
      });

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: s,
        builder: (context, _) {
          final liste = s.soloPflicht, amRande = s.soloAmRande;
          final offen = liste.skip(_nummer).take(_anzahl(context)).toList();
          final mehrere = MRahmen.doppelseite(context);
          final danach = liste.length - _nummer - offen.length;
          return PartyRahmen(
            key: ValueKey('solo-${s.runde}-$_nummer'),
            marke: s.ui('ui.allgemein.runde', {'nr': '${s.runde}'}),
            titel: s.ui('ui.solo.gespraeche'),
            untertitel: s.ui('ui.solo.gespraeche_hinweis'),
            aktionen: [
              if (_nummer > 0) PartyKnopf(text: s.ui(mehrere ? 'ui.solo.vorherige' : 'ui.solo.vorheriges'), haupt: false, onPressed: () => _zurueck(context)),
              if (offen.isNotEmpty)
                PartyKnopf(
                  text: s.ui(mehrere ? 'ui.solo.gehoert_mehrere' : 'ui.solo.gehoert'),
                  onPressed: () {
                    for (final g in offen) {
                      s.soloGespraechGelesen(g.id);
                    }
                    setState(() => _nummer += offen.length);
                  },
                ),
              if (s.kannWeiter) PartyKnopf(text: s.ui('ui.runde.weiter'), onPressed: s.weiter),
            ],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_nummer == 0) ...[
                  const ErstHinweis(Ersthinweis.zuhoeren, solo: true, rand: EdgeInsets.only(top: 8, bottom: 20)),
                  ErzaehlerFeld(sitzung: s, kennungen: s.erzaehler, nebeneinander: true),
                  const SizedBox(height: 20),
                ],
                if (offen.isEmpty) ...[
                  MBlatt(
                    art: PapierArt.notiz,
                    neigung: -0.006,
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
                    child: MGanzeWorte(amRande.isEmpty ? s.ui('ui.solo.fertig') : oberflaeche.solo_genug_gehoert, stil: MPapierSchrift.hand.copyWith(fontSize: 22)),
                  ),
                  if (amRande.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Text(oberflaeche.solo_am_rande, style: context.schrift.marke),
                    const SizedBox(height: 6),
                    Text(oberflaeche.solo_am_rande_hinweis(amRande.length), style: context.schrift.leise),
                    const SizedBox(height: 14),
                    _Spalten(
                      abstand: 0,
                      blaetter: [
                        for (final (i, g) in amRande.indexed)
                          g.id == _amRande
                              ? Padding(padding: const EdgeInsets.only(bottom: 12), child: BotSprechblase(sitzung: s, gespraech: g, vonSelbst: 0))
                              : _RandZeile(
                                  sitzung: s,
                                  gespraech: g,
                                  nr: i,
                                  gehoert: s.soloNotizen.any((n) => n.id == g.id),
                                  onTap: () {
                                    s.soloGespraechGelesen(g.id);
                                    setState(() => _amRande = g.id);
                                  },
                                ),
                      ],
                    ),
                  ],
                ] else ...[
                  Text(
                    offen.length == 1
                        ? s.ui('ui.solo.fortschritt', {'nr': '${_nummer + 1}', 'gesamt': '${liste.length}'})
                        : s.ui('ui.solo.fortschritt_mehrere', {'von': '${_nummer + 1}', 'bis': '${_nummer + offen.length}', 'gesamt': '${liste.length}'}),
                    style: context.schrift.marke,
                  ),
                  const SizedBox(height: 14),
                  if (offen.length == 1)
                    _Stapel(tiefe: danach.clamp(0, 2), child: BotSprechblase(sitzung: s, gespraech: offen.single, vonSelbst: 0))
                  else
                    _Spalten(
                      blaetter: [
                        for (final (i, g) in offen.indexed)
                          i < offen.length - 1
                              ? BotSprechblase(sitzung: s, gespraech: g, vonSelbst: i)
                              : _Stapel(tiefe: danach.clamp(0, 2), child: BotSprechblase(sitzung: s, gespraech: g, vonSelbst: i)),
                      ],
                    ),
                ],
              ],
            ),
          );
        },
      );
}

/// Blätter in zwei Spalten, zeilenweise zu lesen: links, rechts, darunter links, rechts. Auf dem Handy eine Spalte.
class _Spalten extends StatelessWidget {
  const _Spalten({required this.blaetter, this.abstand = MMass.s24});

  final List<Widget> blaetter;
  final double abstand;

  @override
  Widget build(BuildContext context) {
    Widget spalte(Iterable<Widget> teile) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [for (final blatt in teile) Padding(padding: EdgeInsets.only(bottom: abstand), child: blatt)],
        );
    if (!MRahmen.doppelseite(context)) return spalte(blaetter);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final nr in const [0, 1]) ...[
          if (nr > 0) const SizedBox(width: MMass.s24),
          Expanded(child: spalte([for (final (i, blatt) in blaetter.indexed) if (i % 2 == nr) blatt])),
        ],
      ],
    );
  }
}

/// Ein Gespräch am Rande, noch zugeklappt: wer mit wem, und worüber.
class _RandZeile extends StatelessWidget {
  const _RandZeile({required this.sitzung, required this.gespraech, required this.nr, required this.gehoert, required this.onTap});

  final PartySitzung sitzung;
  final BotGespraech gespraech;
  final int nr;
  final bool gehoert;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = sitzung;
    final g = gespraech;
    final farbe = s.figurFarbe(g.rolle);
    return Padding(
      key: ValueKey('rand-${g.id}'),
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        container: true,
        button: true,
        child: MBlatt(
          art: PapierArt.karteikarte,
          kopfLinie: 7,
          linien: false,
          randFarbe: farbe,
          neigung: nr.isEven ? 0.003 : -0.003,
          samen: 60 + nr,
          padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
          onTap: onTap,
          child: Row(
            children: [
              MFotoabzug(look: s.figurAussehen(g.rolle), groesse: 40, neigung: nr.isEven ? 0.04 : -0.05, akzent: farbe),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    MGanzeWorte(oberflaeche.solo_am_rande_wer(s.figurName(g.rolle), s.personAmTisch(g.partner)), stil: MPapierSchrift.ueberschrift.copyWith(fontSize: 17)),
                    MGanzeWorte(g.thema, stil: MPapierSchrift.maschine.copyWith(fontSize: 14)),
                  ],
                ),
              ),
              Icon(gehoert ? Icons.check_rounded : Icons.expand_more_rounded, size: 22, color: MRoh.tinteLeise),
            ],
          ),
        ),
      ),
    );
  }
}

/// Weitere Protokolle unter dem obersten: leere Blätter, leicht versetzt.
class _Stapel extends StatelessWidget {
  const _Stapel({required this.tiefe, required this.child});

  final int tiefe;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
        clipBehavior: Clip.none,
        children: [
          for (var i = tiefe; i > 0; i--)
            Positioned(
              left: 4.0 * i,
              right: -3.0 * i,
              top: 5.0 * i,
              bottom: -6.0 * i,
              child: Transform.rotate(
                angle: 0.008 * i,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Color.lerp(MRoh.blatt, MRoh.blattSchatten, 0.25 * i),
                    borderRadius: BorderRadius.circular(3),
                    boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 6, offset: Offset(0, 3))],
                  ),
                ),
              ),
            ),
          child,
        ],
      );
}

/// Vernehmungsprotokoll einer öffentlichen Aussage. Auch das Notizbuch zeigt
/// nur diese unveränderliche Ansicht: Fotoabzug und Name der sprechenden Figur,
/// mit wem sie spricht, das Thema als getipptes Formularfeld und die Aussage
/// in Kursive auf dem Blatt. Darunter steht von Hand, was davon zählt: Das ist
/// die knappe Fassung ohne Gegenfrage, mit der auch die Ermittlung rechnet.
class BotSprechblase extends StatelessWidget {
  const BotSprechblase({super.key, required this.sitzung, required this.gespraech, this.vonSelbst});
  final PartySitzung sitzung;
  final BotGespraech gespraech;

  /// Die Figur spricht, sobald ihr Protokoll obenauf liegt (nicht im Notizbuch). Liegen mehrere
  /// nebeneinander, sprechen sie in dieser Reihenfolge.
  final int? vonSelbst;

  @override
  Widget build(BuildContext context) {
    final s = sitzung;
    final g = gespraech;
    final farbe = s.figurFarbe(g.rolle);
    final samen = g.id.codeUnits.fold(0, (a, b) => (a * 31 + b) & 0xffff);
    final foto = Stack(
      clipBehavior: Clip.none,
      children: [
        MFotoabzug(look: s.figurAussehen(g.rolle), groesse: 64, neigung: samen.isEven ? -0.05 : 0.04, akzent: farbe),
        const Positioned(top: -9, left: 0, right: 0, child: Center(child: MKlebestreifen(breite: 44, winkel: 0.08))),
      ],
    );
    final namen = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        MGanzeWorte(s.figurName(g.rolle), stil: MPapierSchrift.ueberschrift.copyWith(fontSize: 20)),
        const SizedBox(height: 2),
        MGanzeWorte(s.ui('ui.rollen.gespraech_mit', {'name': s.personAmTisch(g.partner)}), stil: MPapierSchrift.leise),
        if (!s.besetzt.contains(g.rolle)) ...[
          const SizedBox(height: 2),
          MGanzeWorte(s.ui('ui.solo.npc'), stil: MPapierSchrift.zwischentitel.copyWith(fontSize: 13)),
        ],
      ],
    );
    final hoeren = AussageStimme(sitzung: s, kennung: g.id, text: g.text, vonSelbst: vonSelbst);
    return MBlatt(
      key: ValueKey(g.id),
      randFarbe: farbe,
      samen: samen,
      neigung: samen.isEven ? -0.004 : 0.004,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          LayoutBuilder(
            // Schmal oder mit großer Schrift steht der Abzug über dem Namen.
            builder: (context, box) => schmalFuerSchrift(context, box.maxWidth)
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [foto, hoeren]),
                      const SizedBox(height: 10),
                      namen,
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      foto,
                      const SizedBox(width: 14),
                      Expanded(child: Padding(padding: const EdgeInsets.only(top: 2), child: namen)),
                      hoeren,
                    ],
                  ),
          ),
          const SizedBox(height: 16),
          _Formularfeld(name: s.ui('ui.rollen.gespraech_thema'), wert: g.thema),
          const SizedBox(height: 14),
          _Aussage(g.text),
          if (g.preisgaben.any((z) => !schonGesagt(g.text, z.text))) ...[
            const SizedBox(height: 16),
            Text(oberflaeche.solo_notiert, style: MPapierSchrift.zwischentitel.copyWith(fontSize: 13, color: MRoh.stempelRot, letterSpacing: 1.1)),
            for (final z in g.preisgaben)
              if (!schonGesagt(g.text, z.text)) ...[
              const SizedBox(height: 4),
              MGanzeWorte(z.text, stil: MPapierSchrift.hand.copyWith(fontSize: 20, height: 1.25)),
            ],
          ],
        ],
      ),
    );
  }
}

/// Getipptes Formularfeld: Feldname klein, Eintrag in Schreibmaschine auf einer Linie.
class _Formularfeld extends StatelessWidget {
  const _Formularfeld({required this.name, required this.wert});

  final String name;
  final String wert;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(name, style: MPapierSchrift.zwischentitel.copyWith(fontSize: 13, color: MRoh.stempelRot, letterSpacing: 1.1)),
          const SizedBox(height: 2),
          DecoratedBox(
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: MRoh.tinte.withValues(alpha: 0.35)))),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: MGanzeWorte(wert, stil: MPapierSchrift.maschine),
            ),
          ),
        ],
      );
}

/// Eine Aussage zu Protokoll: Kursive, links eine Tintenlinie wie ein Zitat.
class _Aussage extends StatelessWidget {
  const _Aussage(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(border: Border(left: BorderSide(color: MRoh.tinte.withValues(alpha: 0.28), width: 2))),
        child: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: MGanzeWorte(text, stil: MPapierSchrift.kursiv),
        ),
      );
}
