import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte_core/mordakte_core.dart';

import '../../app/router.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../l10n/sprache.dart';
import '../../stil/mappe/abend2_bausteine.dart';
import '../../stil/stil.dart';
import '../erzaehler_ausgabe.dart';
import '../party_stil.dart';
import '../sitzung.dart';
import '../teilen.dart';
import 'einfluss_teile.dart' show EinflussAufloesungAnsicht;
import 'moment.dart' show EinflussDarstellung;

L get _de => oberflaeche;

/// Auflösung (Master 7.6, Schritt 8, Phase aufloesung) und das Ende (Phase ende).
/// In der Auflösung steht je Baustein der Erzählertext, bei den Rollen mit Name
/// am Tisch und Fotoabzug auf einer Karteikarte. Im Ende liegt die geschlossene
/// Akte: Punkte mit Urteilsstempel, wer es war (mit Foto), der Fall-Code und
/// Teilen (ohne Täter) und ein handschriftlicher Dank; darunter der Weg ins
/// Hauptmenü.
class AufloesungBildschirm extends StatelessWidget {
  const AufloesungBildschirm({super.key, required this.sitzung, this.onEnde});

  final PartySitzung sitzung;

  /// Weg vom Ende: im Abend die Belohnung, sonst (alter Einstieg) die Detektei.
  final VoidCallback? onEnde;

  PartySitzung get s => sitzung;

  @override
  Widget build(BuildContext context) => s.phase == PartyPhase.ende ? _ende(context) : _aufloesung();

  Widget _aufloesung() => PartyRahmen(
        marke: s.ui('ui.aufloesung.marke'),
        titel: s.ui('ui.aufloesung.titel'),
        aktionen: [MKnopf(text: s.ui('ui.allgemein.weiter'), onPressed: s.kannWeiter ? s.weiter : null)],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Ein Feld für alle: eine Stimme, die der Reihe nach liest, und ein Schalter.
            ErzaehlerFeld(
              sitzung: s,
              kennungen: s.erzaehler,
              nebeneinander: true,
              vorher: (k) => switch (_rolle(k)) {
                final r? => _Rolle(sitzung: s, rolle: r),
                null => null,
              },
              kopfImBlatt: (k) => switch (_rolle(k)) {
                final r? => _RolleImBlatt(sitzung: s, rolle: r),
                null => null,
              },
            ),
            if (s.nachspiel case final n when n.isNotEmpty) ...[
              const SizedBox(height: 12),
              _Nachspiel(sitzung: s, saetze: n),
            ],
            // „Dein Moment“ (Finale §3.10): Protokoll der Nacht, Sterne, Tipps, Tischbonus und Endwert.
            if (s.einflussAufloesung case final a?) ...[
              const SizedBox(height: 12),
              EinflussAufloesungAnsicht(aufloesung: a, darstellung: EinflussDarstellung.sitzung(s), punkte: s.spiel.punkte),
            ],
          ],
        ),
      );

  Widget _ende(BuildContext context) {
    final ende = s.ende;
    final breit = MRahmen.doppelseite(context);
    final farbe = ende.richtig ? const Color(0xFF2F6B37) : MRoh.stempelRot;
    final stempel = RepaintBoundary(
      child: MStempel(
        text: ende.richtig ? _de.verdict_stamp_solid : _de.verdict_stamp_wrong,
        farbe: farbe,
        groesse: breit ? 30 : 20,
        winkel: -0.14,
        aufschlagen: true,
      ),
    );
    final punkte = _Wert(titel: s.ui('ui.aufloesung.punkte_titel'), wert: s.ui('ui.aufloesung.punkte', {'punkte': '${s.spiel.punkte}'}));
    // Eine Akte mit fester Lösung kennt keinen Fall-Code; der Code ließe sich nirgends eingeben.
    final code = [
      if (!s.daten.kanon.festeLoesung) ...[
        _Feldname(s.ui('ui.aufloesung.code_titel')),
        const SizedBox(height: 4),
        Text(s.fallCode.code, style: MPapierSchrift.maschine.copyWith(fontSize: 22, letterSpacing: 2.4)),
        const SizedBox(height: 4),
        Text(s.ui('ui.aufloesung.code_hinweis'), style: MPapierSchrift.leise),
        const SizedBox(height: 12),
      ],
      // Teilen: eine Karte ohne Täter, mit Fall-Code zum Nachspielen.
      Align(alignment: Alignment.centerLeft, child: _teilen(context)),
    ];
    final dank = [
      const SizedBox(height: 20),
      const _Trennlinie(),
      const SizedBox(height: 12),
      Text(s.ui('ui.aufloesung.dank'), style: MPapierSchrift.hand.copyWith(fontSize: 22)),
    ];
    final mappe = MAktenmappe(
      reiter: s.kanon.fall['titel'] as String,
      farbe: farbe,
      siegel: AkteStil.fuer(s.daten.fall).sigel,
      blaetter: 3,
      padding: breit ? const EdgeInsets.fromLTRB(30, 28, 30, 28) : const EdgeInsets.fromLTRB(18, 18, 18, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: breit
            ? [
                // Aufgeschlagen: links das große Foto, rechts Urteil, Punkte und Fall-Code.
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 250, child: _grossesFoto()),
                    const SizedBox(width: 40),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Align(alignment: Alignment.centerRight, child: Padding(padding: const EdgeInsets.fromLTRB(0, 6, 6, 18), child: stempel)),
                          punkte,
                          ...code,
                        ],
                      ),
                    ),
                  ],
                ),
                ...dank,
              ]
            : [
                // Punkte und Urteilsstempel nebeneinander; wird es zu eng, rutscht der Stempel darunter.
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  children: [
                    punkte,
                    Padding(padding: const EdgeInsets.fromLTRB(4, 0, 4, 14), child: stempel),
                  ],
                ),
                _Feldname(s.ui('ui.aufloesung.taeter_titel')),
                const SizedBox(height: 8),
                MBildZeile(bild: _foto(76), text: MGanzwortText(s.figurName(s.pfad), style: MPapierSchrift.ueberschrift)),
                const SizedBox(height: 20),
                ...code,
                ...dank,
              ],
      ),
    );
    return PartyRahmen(
      marke: s.ui('ui.aufloesung.ende_marke'),
      titel: breit ? ende.name : null,
      // Der Abend ist zu Ende: in der Detektei beginnt ein neuer Abend; im Abend
      // der Weg über die Belohnung (Karten, Erfahrung, Rang).
      aktionen: [
        if (onEnde == null)
          MKnopf(text: s.ui('ui.aufloesung.hauptmenue'), art: MKnopfArt.zweit, icon: Icons.home_rounded, onPressed: () => context.go(Routes.start))
        else
          MKnopf(text: _de.abend_belohnung_ansehen, icon: Icons.style_rounded, onPressed: onEnde),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Der Name des Endes als Seitentitel (wie im Rahmen), aber ohne Bruch im Wort.
          if (!breit) ...[
            MGanzwortText(ende.name, style: context.schrift.titel),
            const SizedBox(height: MMass.s20),
          ],
          Padding(padding: const EdgeInsets.only(top: 6, bottom: 14), child: mappe),
        ],
      ),
    );
  }

  Widget _foto(double groesse) => ExcludeSemantics(
        child: MFotoabzug(
          look: s.figurAussehen(s.pfad),
          groesse: groesse,
          neigung: -0.04,
          klammer: true,
          akzent: s.figurFarbe(s.pfad),
        ),
      );

  /// Wer es war, als großer Abzug mit dem Namen darunter.
  Widget _grossesFoto() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _Feldname(s.ui('ui.aufloesung.taeter_titel')),
          const SizedBox(height: 14),
          Center(child: _foto(210)),
          const SizedBox(height: 14),
          MGanzwortText(s.figurName(s.pfad), style: MPapierSchrift.titel),
        ],
      );

  Widget _teilen(BuildContext context) => Builder(
        builder: (knopf) => MKnopf(
          text: _de.teilen_knopf,
          art: MKnopfArt.zweit,
          icon: Icons.ios_share_rounded,
          onPressed: () {
            final box = knopf.findRenderObject() as RenderBox?;
            abendTeilen(context, s, ursprung: box == null ? null : box.localToGlobal(Offset.zero) & box.size);
          },
        ),
      );
}

/// Rolle einer Kennung `aufloesung.<rolle>` oder `aufloesung.<rolle>.<taeter|unschuldig>`.
/// Die Gruppenzeile `aufloesung.gruppe.<n>` hat keine Rolle.
String? _rolle(String kennung) {
  final teile = kennung.split('.');
  return teile.length >= 2 && teile[0] == 'aufloesung' && teile[1] != 'gruppe' ? teile[1] : null;
}

/// Karteikarte über dem Baustein einer Rolle: Fotoabzug, Name am Tisch und,
/// wenn sie anders heißt, die Figur; der Farbcode als Registerstreifen.
class _Rolle extends StatelessWidget {
  const _Rolle({required this.sitzung, required this.rolle});

  final PartySitzung sitzung;
  final String rolle;

  @override
  Widget build(BuildContext context) {
    final spieler = sitzung.spielerName(rolle);
    final figur = sitzung.figurName(rolle);
    final nr = sitzung.besetzt.indexOf(rolle);
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      child: MBlatt(
        art: PapierArt.karteikarte,
        kopfLinie: 7,
        linien: false,
        randFarbe: sitzung.figurFarbe(rolle),
        neigung: nr.isEven ? -0.004 : 0.004,
        samen: nr + 70,
        padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
        child: Row(
          children: [
            ExcludeSemantics(
              child: MFotoabzug(look: sitzung.figurAussehen(rolle), groesse: 52, neigung: nr.isEven ? -0.05 : 0.04, akzent: sitzung.figurFarbe(rolle)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MGanzwortText(spieler, style: MPapierSchrift.ueberschrift.copyWith(fontSize: 20)),
                  if (figur != spieler) Text(sitzung.ui('ui.aufloesung.figur', {'name': figur}), style: MPapierSchrift.leise),
                  if (_urteil(sitzung, rolle) case (final text, final farbe)?)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: RepaintBoundary(child: MStempel(text: text, farbe: farbe, groesse: 13, winkel: nr.isEven ? -0.05 : 0.04)),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dieselbe Karte auf dem PC: Foto und Name stehen auf dem Blatt der Person, das Foto ist größer.
class _RolleImBlatt extends StatelessWidget {
  const _RolleImBlatt({required this.sitzung, required this.rolle});

  final PartySitzung sitzung;
  final String rolle;

  @override
  Widget build(BuildContext context) {
    final spieler = sitzung.spielerName(rolle);
    final figur = sitzung.figurName(rolle);
    final nr = sitzung.besetzt.indexOf(rolle);
    final foto = ExcludeSemantics(
      child: MFotoabzug(look: sitzung.figurAussehen(rolle), groesse: 96, neigung: nr.isEven ? -0.04 : 0.03, akzent: sitzung.figurFarbe(rolle)),
    );
    final stempel = switch (_urteil(sitzung, rolle)) {
      (final text, final farbe) => RepaintBoundary(child: MStempel(text: text, farbe: farbe, groesse: 14, winkel: nr.isEven ? -0.05 : 0.04)),
      null => null,
    };
    return LayoutBuilder(
      builder: (context, box) {
        // Drei schmale Spalten: Der Name steht unter dem Foto, der Stempel darunter.
        final eng = box.maxWidth < 310;
        final namen = Column(
          crossAxisAlignment: eng ? CrossAxisAlignment.center : CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            MGanzwortText(spieler, style: MPapierSchrift.ueberschrift.copyWith(fontSize: 22), textAlign: eng ? TextAlign.center : TextAlign.start),
            if (figur != spieler)
              Text(sitzung.ui('ui.aufloesung.figur', {'name': figur}), style: MPapierSchrift.leise, textAlign: eng ? TextAlign.center : TextAlign.start),
            if (stempel != null) ...[const SizedBox(height: 10), stempel],
          ],
        );
        return eng
            ? Column(mainAxisSize: MainAxisSize.min, children: [foto, const SizedBox(height: 12), namen])
            : Row(children: [foto, const SizedBox(width: 16), Expanded(child: namen)]);
      },
    );
  }
}

/// Stempel einer verdächtigen Person in der Auflösung: entlastet, überführt
/// oder, nach einer falschen Anklage, übersehen. Wer nie verdächtig war, bekommt keinen.
(String, Color)? _urteil(PartySitzung s, String rolle) {
  if (!s.kernverdaechtige.contains(rolle)) return null;
  if (rolle != s.pfad) return (s.ui('ui.aufloesung.entlastet'), const Color(0xFF2F6B37));
  return (s.ui(s.ende.richtig ? 'ui.aufloesung.ueberfuehrt' : 'ui.aufloesung.uebersehen'), MRoh.stempelRot);
}

/// Nachspiel der Randgespräche (M6): ein Notizblatt, je Zeuge ein Satz in
/// Füllertinte neben seinem Fotoabzug.
class _Nachspiel extends StatelessWidget {
  const _Nachspiel({required this.sitzung, required this.saetze});

  final PartySitzung sitzung;
  final List<Epilog> saetze;

  @override
  Widget build(BuildContext context) => MBlatt(
        art: PapierArt.notiz,
        neigung: 0.004,
        reissnagel: true,
        samen: 91,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            MBlattKopf(zeile: _de.nachspiel_titel, unter: _de.nachspiel_hinweis),
            for (final e in saetze) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (e.figur case final f?) ...[
                    MFotoabzug(look: sitzung.figurAussehen(f), groesse: 44, neigung: -0.04, akzent: sitzung.figurFarbe(f)),
                    const SizedBox(width: 12),
                  ],
                  Expanded(child: Text(e.text, style: MPapierSchrift.hand)),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ],
        ),
      );
}

/// Feldname der Akte in Schreibmaschine.
class _Feldname extends StatelessWidget {
  const _Feldname(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(text, style: MPapierSchrift.zwischentitel.copyWith(color: MRoh.stempelRot));
}

/// Zeile der Akte: Feldname, darunter der Wert in Playfair.
class _Wert extends StatelessWidget {
  const _Wert({required this.titel, required this.wert});

  final String titel;
  final String wert;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Feldname(titel),
            const SizedBox(height: 4),
            MGanzwortText(wert, style: MPapierSchrift.titel),
          ],
        ),
      );
}

/// Dünne Tintenlinie zwischen den Feldern und dem Dank.
class _Trennlinie extends StatelessWidget {
  const _Trennlinie();

  @override
  Widget build(BuildContext context) => Container(height: 1, color: MRoh.tinte.withValues(alpha: 0.3));
}
