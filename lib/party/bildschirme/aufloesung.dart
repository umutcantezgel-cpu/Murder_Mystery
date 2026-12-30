import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte_core/mordakte_core.dart';

import '../../app/router.dart';
import '../../l10n/sprache.dart';
import '../../stil/stil.dart';
import '../../ui/widgets/portrait.dart' show PortraitStimmung;
import '../aufloesungsblatt.dart';
import '../erzaehler_ausgabe.dart';
import '../erzaehler_szene.dart';
import '../flunkerprobe.dart';
import '../gespraechsbuehne.dart';
import '../gruppenfoto.dart';
import '../party_stil.dart';
import '../sitzung.dart';
import '../spurenweg.dart';
import '../teilen.dart';
import '../umhoeren/aussprache.dart';
import 'einfluss_teile.dart' show EinflussAufloesungAnsicht;
import 'erzaehlerpult.dart' show ErzaehlerpultZudecken;
import 'moment.dart' show EinflussDarstellung;

/// Auflösung (Master 7.6, Schritt 8, Phase aufloesung) und das Ende (Phase ende).
///
/// In der Auflösung tritt eine Rolle nach der anderen ins Bild, mit Namen am
/// Tisch, Figur und Urteil; dazu liest der Erzähler ihren Baustein. „Alle auf
/// einen Blick“ legt alles nebeneinander, samt Nachspiel und Protokoll der Nacht.
///
/// Das Ende ist das Schlussbild: die ganze Runde über die Seite, darunter der
/// Name des Endes, die Punkte, wer es war und der Fall-Code.
class AufloesungBildschirm extends StatefulWidget {
  const AufloesungBildschirm({super.key, required this.sitzung, this.onEnde});

  final PartySitzung sitzung;

  /// Weg vom Ende: im Abend die Belohnung, sonst (alter Einstieg) die Detektei.
  final VoidCallback? onEnde;

  @override
  State<AufloesungBildschirm> createState() => _AufloesungBildschirmState();
}

class _AufloesungBildschirmState extends State<AufloesungBildschirm> {
  bool _alle = false;

  PartySitzung get s => widget.sitzung;

  @override
  Widget build(BuildContext context) => s.phase == PartyPhase.ende ? _ende(context) : (_alle ? _uebersicht(context) : _einzeln());

  Widget _einzeln() {
    final kennungen = [for (final k in s.erzaehler) if (s.hatText(k)) k];
    String? rolle(int nr) => nr < kennungen.length ? _rolle(kennungen[nr]) : null;
    final zusammen = AussprachBild.moeglich(s);
    final weiter = PartyKnopf(text: s.ui('ui.allgemein.weiter'), onPressed: s.kannWeiter ? s.weiter : null);
    final alle = PartyKnopf(key: const ValueKey('aufloesung-alle'), text: oberflaeche.aufloesung_alle, icon: Icons.groups_rounded, haupt: _nochMehr, onPressed: () => setState(() => _alle = true));
    return ErzaehlerSzene(
      sitzung: s,
      kennungen: s.erzaehler,
      marke: s.ui('ui.aufloesung.marke'),
      titel: s.ui('ui.aufloesung.titel'),
      // Alle stehen noch zusammen, und wer dran ist, tritt vor.
      bild: zusammen ? (context, kennung) => AussprachBild(key: const ValueKey('aufloesung-bild'), sitzung: s, dran: _rolle(kennung)) : null,
      figuren: (context, nr) => switch (rolle(nr)) {
        final r? => Gespraechsbuehne(sprecher: s.figurAussehen(r), farbe: s.figurFarbe(r), stimmung: stimmungZu(s.text(kennungen[nr]))),
        null when zusammen => null,
        null => Personenreihe(leute: [for (final r in s.besetzt) (look: s.figurAussehen(r), farbe: s.figurFarbe(r), hell: true)]),
      },
      kopf: (context, nr) => switch (rolle(nr)) {
        final r? => Padding(
            padding: const EdgeInsets.only(bottom: MMass.s8),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: MMass.s12,
              runSpacing: MMass.s8,
              children: [
                Bauchbinde(name: s.spielerName(r), farbe: s.figurFarbe(r), dazu: _figurZeile(r)),
                if (_urteil(r) case final u?) Urteilsbalken.zu(u, key: ValueKey('urteil-$r'), groesse: MRahmen.doppelseite(context) ? 24 : 18),
              ],
            ),
          ),
        null => null,
      },
      immer: [if (!_nochMehr) alle],
      // Gibt es noch etwas zu lesen (Nachspiel, Protokoll der Nacht), führt der Weg darüber.
      danach: _nochMehr ? [alle] : [weiter, alle],
      onEnde: () => setState(() => _alle = true),
    );
  }

  bool get _nochMehr => s.nachspiel.isNotEmpty || s.einflussAufloesung != null;

  Widget _uebersicht(BuildContext context) {
    final offen = erzaehltextOffen(s);
    final gruppe = [for (final k in s.erzaehler) if (_rolle(k) == null && s.hatText(k)) k];
    final rollen = [for (final k in s.erzaehler) if (_rolle(k) case final r?) (r, k)];
    return PartyRahmen(
      weit: true,
      marke: s.ui('ui.aufloesung.marke'),
      titel: s.ui('ui.aufloesung.titel'),
      aktionen: [PartyKnopf(text: s.ui('ui.allgemein.weiter'), onPressed: s.kannWeiter ? s.weiter : null)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (offen)
            for (final k in gruppe) Padding(padding: const EdgeInsets.only(bottom: MMass.s16), child: Text(s.text(k), style: MPapierSchrift.erzaehler)),
          MSpalten(
            spalten: rollen.length == 4 ? 2 : 3,
            abstand: MMass.s12,
            kinder: [
              for (final (r, k) in rollen)
                Padding(
                  padding: const EdgeInsets.only(bottom: MMass.s12),
                  child: MBlatt(
                    randFarbe: s.figurFarbe(r),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AufloesungsKopf(look: s.figurAussehen(r), farbe: s.figurFarbe(r), name: s.spielerName(r), unter: _figurZeile(r), urteil: _urteil(r)),
                        if (offen && s.hatText(k)) ...[const SizedBox(height: MMass.s12), MGanzeWorte(s.text(k), stil: MPapierSchrift.text, minimum: 14)],
                      ],
                    ),
                  ),
                ),
            ],
          ),
          if (s.erzaehlerAmPult && offen) ...[ErzaehlerpultZudecken(sitzung: s), const SizedBox(height: MMass.s12)],
          if (s.nachspiel.isNotEmpty) _Nachspiel(sitzung: s, saetze: s.nachspiel),
          // Mit „Dein Moment“ steht das Protokoll der Nacht da.
          if (s.einflussAufloesung == null) ...[if (s.nachspiel.isNotEmpty) const SizedBox(height: MMass.s12), Spurenweg(key: const ValueKey('spurenweg'), sitzung: s)],
          if (Flunkerprobe.gibtEs(s)) ...[const SizedBox(height: MMass.s12), Flunkerprobe(key: const ValueKey('flunkerprobe'), sitzung: s)],
          // „Dein Moment“ (Finale §3.10): Protokoll der Nacht, Sterne, Tipps, Tischbonus und Endwert.
          if (s.einflussAufloesung case final a?) ...[
            const SizedBox(height: MMass.s12),
            EinflussAufloesungAnsicht(aufloesung: a, darstellung: EinflussDarstellung.sitzung(s), punkte: s.spiel.punkte),
          ],
        ],
      ),
    );
  }

  Widget _ende(BuildContext context) {
    final ende = s.ende;
    final breit = MRahmen.doppelseite(context);
    final onEnde = widget.onEnde;
    final namen = Gruppenfoto.namen(s);
    final fakten = [
      _Wert(titel: s.ui('ui.aufloesung.punkte_titel'), wert: s.ui('ui.aufloesung.punkte', {'punkte': '${s.spiel.punkte}'}), hinweis: oberflaeche.aufloesung_punkte_hinweis(s.solo ? 'ja' : 'nein')),
      _Wert(titel: s.ui('ui.aufloesung.taeter_titel'), wert: s.figurName(s.pfad), bild: MPortrait(look: s.figurAussehen(s.pfad), groesse: breit ? 72 : 56, akzent: s.figurFarbe(s.pfad), stimmung: PortraitStimmung.traurig)),
      // Eine Akte mit fester Lösung kennt keinen Fall-Code; der Code ließe sich nirgends eingeben.
      if (!s.daten.kanon.festeLoesung) _Wert(titel: s.ui('ui.aufloesung.code_titel'), wert: s.fallCode.code, hinweis: s.ui('ui.aufloesung.code_hinweis')),
    ];
    return PartySzene(
      bild: Gruppenfoto.sitzung(s, rahmenlos: true),
      marke: s.ui('ui.aufloesung.ende_marke'),
      titel: ende.name,
      textBreite: 1040,
      // Der Abend ist zu Ende: in der Detektei beginnt ein neuer Abend; im Abend
      // der Weg über die Belohnung (Karten, Erfahrung, Rang).
      aktionen: [
        if (onEnde == null)
          PartyKnopf(text: s.ui('ui.aufloesung.hauptmenue'), icon: Icons.home_rounded, onPressed: () => context.go(Routes.start))
        else
          PartyKnopf(text: oberflaeche.abend_belohnung_ansehen, icon: Icons.style_rounded, onPressed: onEnde),
        // Teilen: eine Karte ohne Täter, mit Fall-Code zum Nachspielen.
        _teilen(context),
      ],
      text: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: MMass.s16,
            runSpacing: MMass.s8,
            children: [
              Urteilsbalken(text: ende.richtig ? oberflaeche.verdict_stamp_solid : oberflaeche.verdict_stamp_wrong, gut: ende.richtig, groesse: breit ? 30 : 20),
              Text(s.ui(s.solo ? 'ui.solo.dank' : 'ui.aufloesung.dank'), style: MRohSchrift.handschrift.copyWith(fontSize: breit ? 26 : 20, color: context.farben.akzent)),
            ],
          ),
          const SizedBox(height: MMass.s16),
          if (breit && MediaQuery.textScalerOf(context).scale(1) < 1.5)
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [for (final (i, f) in fakten.indexed) ...[if (i > 0) const SizedBox(width: MMass.s32), Expanded(child: f)]])
          else ...[
            // Punkte und Fall-Code teilen sich auf dem Handy eine Zeile.
            if (fakten.length > 2 && MediaQuery.textScalerOf(context).scale(1) < 1.3)
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: fakten[0]), const SizedBox(width: MMass.s16), Expanded(flex: 2, child: fakten[2])])
            else
              for (final f in [fakten[0], ...fakten.skip(2)]) Padding(padding: const EdgeInsets.only(bottom: MMass.s12), child: f),
            const SizedBox(height: MMass.s12),
            fakten[1],
          ],
          if (namen.isNotEmpty) Padding(padding: const EdgeInsets.only(top: MMass.s12), child: Text(namen.join('\n'), style: context.schrift.leise)),
        ],
      ),
    );
  }

  Widget _teilen(BuildContext context) => Builder(
        builder: (knopf) => MKnopf(
          text: oberflaeche.teilen_knopf,
          art: MKnopfArt.zweit,
          icon: Icons.ios_share_rounded,
          onPressed: () {
            final box = knopf.findRenderObject() as RenderBox?;
            abendTeilen(context, s, ursprung: box == null ? null : box.localToGlobal(Offset.zero) & box.size);
          },
        ),
      );

  /// Welche Figur jemand gespielt hat; heißt die Person am Tisch genauso, nur ihr Titel.
  String? _figurZeile(String rolle) => s.figurName(rolle) == s.spielerName(rolle) ? (s.figurTitel(rolle).isEmpty ? null : s.figurTitel(rolle)) : s.ui('ui.aufloesung.figur', {'name': s.figurName(rolle)});

  AufloesungsUrteil? _urteil(String rolle) => AufloesungsUrteil.fuer(s.kanon, rolle, pfad: s.pfad, richtig: s.ende.richtig);
}

/// Rolle einer Kennung `aufloesung.<rolle>` oder `aufloesung.<rolle>.<taeter|unschuldig>`.
/// Die Gruppenzeile `aufloesung.gruppe.<n>` hat keine Rolle.
String? _rolle(String kennung) {
  final teile = kennung.split('.');
  return teile.length >= 2 && teile[0] == 'aufloesung' && teile[1] != 'gruppe' ? teile[1] : null;
}

/// Nachspiel der Randgespräche (M6): was aus den Zeugen wurde, je ein Satz neben dem Bild.
class _Nachspiel extends StatelessWidget {
  const _Nachspiel({required this.sitzung, required this.saetze});

  final PartySitzung sitzung;
  final List<Epilog> saetze;

  @override
  Widget build(BuildContext context) => MBlatt(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(oberflaeche.nachspiel_titel, style: MPapierSchrift.ueberschrift),
            Text(oberflaeche.nachspiel_hinweis, style: MPapierSchrift.leise),
            const SizedBox(height: MMass.s16),
            for (final e in saetze)
              Padding(
                padding: const EdgeInsets.only(bottom: MMass.s12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (e.figur case final f?) ...[
                      ExcludeSemantics(child: MPortrait(look: sitzung.figurAussehen(f), groesse: 64, akzent: sitzung.figurFarbe(f))),
                      const SizedBox(width: MMass.s16),
                    ],
                    Expanded(child: Text(e.text, style: MPapierSchrift.text)),
                  ],
                ),
              ),
          ],
        ),
      );
}

/// Ein Ergebnis des Abends: kleine Zeile, darunter groß der Wert.
class _Wert extends StatelessWidget {
  const _Wert({required this.titel, required this.wert, this.hinweis, this.bild});

  final String titel;
  final String wert;
  final String? hinweis;
  final Widget? bild;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          if (bild case final b?) ...[ExcludeSemantics(child: b), const SizedBox(width: MMass.s12)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(titel, style: context.schrift.marke),
                MGanzeWorte(wert, stil: context.schrift.titel.copyWith(fontSize: MRahmen.doppelseite(context) ? 34 : 26, height: 1.05), minimum: 16),
                if (hinweis case final h?) Text(h, style: context.schrift.leise),
              ],
            ),
          ),
        ],
      );
}
