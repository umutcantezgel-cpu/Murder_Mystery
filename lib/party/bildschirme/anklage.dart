import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../klang/eigene_stimme.dart';
import '../../l10n/sprache.dart';
import '../../stil/mappe/abend2_bausteine.dart' show MKarteiFenster;
import '../../stil/stil.dart';
import '../../ui/widgets/portrait.dart';
import '../ersthinweis.dart';
import '../erzaehler_szene.dart';
import '../gespraechsbuehne.dart';
import '../party_stil.dart';
import '../personenkachel.dart';
import '../pinnwand.dart';
import '../sitzung.dart';
import '../umhoeren/anklagen.dart';
import '../umhoeren/seite.dart';
import 'einfluss_teile.dart' show NachfrageTafel;
import 'ermittlungsbogen.dart';
import 'moment.dart' show EinflussDarstellung;
import 'notizbuch.dart';

/// Anklage gegen eine der vier Kernpersonen (Master 7.6, Schritt 6).
///
/// Erst spricht der Erzähler, die vier stehen im Hintergrund. Dann treten sie
/// vor: Antippen markiert eine Person, „Anklagen“ fragt nach, ob es endgültig
/// ist. Erst danach ist die Anklage fest, die Person steht allein im Licht und
/// „Weiter“ wird frei.
///
/// Allein geht man selbst zu ihnen hin ([AnklageZuFuss]).
///
/// Alle vier haben dieselbe Gestalt (K-22): Nichts verrät vor der Wahl, wer es
/// war. Funde, Notizbuch und Ermittlungsbogen sind von hier aus zu erreichen.
class AnklageBildschirm extends StatefulWidget {
  const AnklageBildschirm({super.key, required this.sitzung});

  final PartySitzung sitzung;

  @override
  State<AnklageBildschirm> createState() => _AnklageBildschirmState();
}

enum _Blick { erzaehler, reihe, wand, nachfragen }

class _AnklageBildschirmState extends State<AnklageBildschirm> {
  /// Markierte Person, solange noch nichts angeklagt ist.
  String? _markiert;
  _Blick _blick = _Blick.erzaehler;

  PartySitzung get s => widget.sitzung;

  void _zeige(_Blick b) => setState(() => _blick = b);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: s,
        builder: (context, _) {
          if (s.angeklagt case final wer?) return _angeklagt(context, wer);
          return switch (_blick) {
            _Blick.erzaehler => _erzaehler(),
            _Blick.reihe => _reihe(context),
            _Blick.wand => _wand(),
            _Blick.nachfragen => _nachfragen(),
          };
        },
      );

  Widget _erzaehler() => ErzaehlerSzene(
        sitzung: s,
        kennungen: s.erzaehler,
        kulisse: 4,
        marke: s.ui('ui.anklage.marke'),
        hinweis: ErstHinweis(Ersthinweis.anklage, solo: s.solo, rand: const EdgeInsets.only(bottom: MMass.s16)),
        figuren: (context, nr) => Personenreihe(leute: [for (final p in s.kernverdaechtige) (look: s.figurAussehen(p), farbe: s.figurFarbe(p), hell: true)]),
        danach: [PartyKnopf(key: const ValueKey('anklage-vortreten'), text: oberflaeche.anklage_vortreten, icon: Icons.arrow_forward_rounded, onPressed: () => _zeige(_Blick.reihe))],
        onEnde: () => _zeige(_Blick.reihe),
      );

  Widget _reihe(BuildContext context) {
    final zuFuss = AnklageZuFuss.moeglich(context, s);
    if (zuFuss && !Umhoeren.lieberLesen) {
      return AnklageZuFuss(key: const ValueKey('anklage-zu-fuss'), sitzung: s, onZeigen: _fragen, onNebeneinander: () => setState(() => Umhoeren.lieberLesen = true), werkzeug: _werkzeug());
    }
    final markiert = _markiert;
    final skala = MediaQuery.textScalerOf(context).scale(1);
    final breit = MRahmen.doppelseite(context);
    final aktionen = [
      if (zuFuss) MKnopf(key: const ValueKey('anklage-selbst'), text: oberflaeche.anklage_selbst, art: MKnopfArt.zweit, icon: Icons.directions_walk_rounded, onPressed: () => setState(() => Umhoeren.lieberLesen = false)),
      MKnopf(text: s.ui('ui.anklage.anklagen'), icon: Icons.gavel_rounded, onPressed: markiert == null ? null : () => _fragen(markiert)),
    ];
    final hinweis = Text(s.ui('ui.anklage.hinweis'), style: context.schrift.text);
    final werkzeug = _werkzeug();
    // Große Schrift oder wenig Höhe: Die Kacheln wachsen und rollen, statt sich zu drängen.
    if (skala > 1.35 || MediaQuery.sizeOf(context).height < 640) {
      return PartyRahmen(
        weit: true,
        marke: s.ui('ui.anklage.marke'),
        titel: s.ui('ui.anklage.titel'),
        aktionen: aktionen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            hinweis,
            const SizedBox(height: MMass.s16),
            PersonenGitter(anzahl: s.kernverdaechtige.length, hoechstens: 4, wunsch: breit ? 230 : null, bauen: (context, i, breite) => _kachel(i, breite, 1.24)),
            const SizedBox(height: MMass.s16),
            werkzeug,
          ],
        ),
      );
    }
    return PartySzene(
      kulisse: 4,
      offen: 0.75,
      marke: s.ui('ui.anklage.marke'),
      titel: s.ui('ui.anklage.titel'),
      figurenTippbar: true,
      figuren: Padding(
        padding: const EdgeInsets.only(top: MMass.s16, bottom: MFilmszene.ueberlappung - 28),
        child: LayoutBuilder(
          builder: (context, box) {
            final n = s.kernverdaechtige.length;
            final spalten = breit ? n : 2, reihen = (n / spalten).ceil();
            final abstand = breit ? MMass.s20 : MMass.s12;
            final hoehe = (box.maxHeight - abstand * (reihen - 1)) / reihen;
            final breite = ((box.maxWidth - abstand * (spalten - 1)) / spalten).clamp(0.0, hoehe * (breit ? 0.9 : 1.1)).floorToDouble();
            return Center(
              child: Wrap(
                spacing: abstand,
                runSpacing: abstand,
                alignment: WrapAlignment.center,
                children: [for (var i = 0; i < n; i++) _kachel(i, breite, (hoehe / breite).clamp(0.8, 1.6))],
              ),
            );
          },
        ),
      ),
      aktionen: aktionen,
      text: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [hinweis, const SizedBox(height: MMass.s8), werkzeug]),
    );
  }

  Widget _kachel(int i, double breite, double verhaeltnis) {
    final p = s.kernverdaechtige[i];
    final spieler = s.spielerName(p), figur = s.figurName(p);
    return PersonenKachel(
      key: ValueKey('anklage-$p'),
      look: s.figurAussehen(p),
      name: figur,
      dazu: [
        if (s.figurTitel(p).isNotEmpty) s.figurTitel(p),
        if (!s.solo && spieler != figur) s.ui('ui.anklage.gespielt', {'name': spieler}),
      ].join('\n'),
      farbe: s.figurFarbe(p),
      breite: breite,
      verhaeltnis: verhaeltnis,
      marke: oberflaeche.common_nummer((i + 1).toString().padLeft(2, '0')),
      gewaehlt: _markiert == p,
      gedimmt: _markiert != null && _markiert != p,
      onTap: () => setState(() => _markiert = p),
    );
  }

  /// Vor dem Festlegen noch einmal nachsehen, was gefunden und gesagt wurde.
  Widget _werkzeug() {
    final lage = s.einflussLage;
    return Wrap(
      spacing: MMass.s8,
      runSpacing: MMass.s4,
      children: [
        // „Dein Moment“ (Finale §3.5): Nachfragen nach Runde drei, vor der Anklage.
        if (lage != null && (s.nachfragenOffen > 0 || lage.nachgefragt.isNotEmpty))
          MKnopf(key: const ValueKey('anklage-nachfragen'), text: EinflussDarstellung.sitzung(s).text('einfluss.nachfrage.titel'), art: MKnopfArt.leise, icon: Icons.contact_support_rounded, onPressed: () => _zeige(_Blick.nachfragen)),
        if (PinnwandInhalt.ausSitzung(s).zettel.isNotEmpty) MKnopf(key: const ValueKey('zur-fallwand'), text: oberflaeche.fallwand, art: MKnopfArt.leise, icon: Icons.hub_rounded, onPressed: () => _zeige(_Blick.wand)),
        if (s.detektivAmGeraet) ...[
          MKnopf(text: s.ui('ui.karte.notizbuch'), art: MKnopfArt.leise, icon: Icons.menu_book_rounded, onPressed: () => zeigeNotizbuch(context, s)),
          ErmittlungsbogenKnopf(sitzung: s),
        ],
      ],
    );
  }

  Widget _nebenseite(String titel, Widget child) => MFokusFang(
        onZurueck: () => _zeige(_Blick.reihe),
        child: PartyRahmen(
          weit: true,
          marke: s.ui('ui.anklage.marke'),
          titel: titel,
          aktionen: [PartyKnopf(key: const ValueKey('wand-zurueck'), text: oberflaeche.anklage_vortreten, icon: Icons.arrow_back_rounded, onPressed: () => _zeige(_Blick.reihe))],
          child: child,
        ),
      );

  Widget _wand() => _nebenseite(oberflaeche.fallwand_titel, Pinnwand(inhalt: PinnwandInhalt.ausSitzung(s)));

  Widget _nachfragen() {
    final d = EinflussDarstellung.sitzung(s);
    return _nebenseite(
      d.text('einfluss.nachfrage.titel'),
      NachfrageTafel(
        offen: s.nachfragenOffen,
        optionen: s.nachfrageOptionen,
        nachgefragt: s.einflussLage?.nachgefragt ?? const [],
        ermittlung: s.spiel.ermittlung,
        darstellung: d,
        onNachfrage: s.detektivAmGeraet ? s.nachfrage : null,
      ),
    );
  }

  /// Die Anklage steht: eine Person allein im Bild.
  Widget _angeklagt(BuildContext context, String wer) => PartySzene(
        kulisse: 4,
        marke: s.ui('ui.anklage.marke'),
        titel: oberflaeche.abend2_angeklagt,
        figuren: Gespraechsbuehne(sprecher: s.figurAussehen(wer), farbe: s.figurFarbe(wer), stimmung: PortraitStimmung.erschrocken),
        aktionen: [MKnopf(text: s.ui('ui.allgemein.weiter'), onPressed: s.kannWeiter ? s.weiter : null)],
        text: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Bauchbinde(name: s.figurName(wer), farbe: s.figurFarbe(wer), dazu: s.figurTitel(wer)),
            const SizedBox(height: MMass.s12),
            Text(s.ui('ui.anklage.angeklagt', {'name': s.figurName(wer)}), style: MRohSchrift.erzaehler.copyWith(fontSize: MRahmen.doppelseite(context) ? 25 : 18)),
          ],
        ),
      );

  /// Bestätigung „Das ist endgültig“. Erst „Ja“ schließt die Anklage; Wegtippen
  /// gilt als „Noch nicht“. Der Titel mit dem Namen bricht um und bleibt auch
  /// bei großer Schrift ganz lesbar.
  Future<void> _fragen(String person) async {
    if (s.solo) unawaited(Eigenrufe.sag(oberflaeche.rufe_anklage));
    final ja = await showDialog<bool>(
      context: context,
      builder: (c) => MKarteiFenster(
        titel: s.ui('ui.anklage.bestaetigen', {'name': s.figurName(person)}),
        inhalt: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            _ImLicht(look: s.figurAussehen(person), farbe: s.figurFarbe(person)),
            const SizedBox(height: MMass.s16),
            Text(s.ui('ui.anklage.endgueltig'), style: MPapierSchrift.text),
          ],
        ),
        aktionen: [
          MKnopf(text: s.ui('ui.anklage.nein'), art: MKnopfArt.zweit, onPressed: () => Navigator.of(c).pop(false)),
          MKnopf(text: s.ui('ui.anklage.ja'), art: MKnopfArt.gefahr, onPressed: () => Navigator.of(c).pop(true)),
        ],
      ),
    );
    if ((ja ?? false) && mounted) s.anklagen(person);
  }
}

/// Eine Büste im Scheinwerfer, breit wie das Fenster.
class _ImLicht extends StatelessWidget {
  const _ImLicht({required this.look, this.farbe});

  final LookDef look;
  final Color? farbe;

  @override
  Widget build(BuildContext context) {
    final f = context.farben, licht = farbe ?? f.akzent;
    return ExcludeSemantics(
      child: SizedBox(
        height: (MediaQuery.sizeOf(context).height * 0.28).clamp(110.0, 230.0),
        child: DecoratedBox(
          decoration: BoxDecoration(gradient: RadialGradient(center: const Alignment(0, -0.2), radius: 0.9, colors: [Color.lerp(f.flaecheHoch, licht, 0.62)!, f.grund])),
          child: LayoutBuilder(builder: (context, box) => Align(alignment: Alignment.bottomCenter, child: LebendesPortrait(look: look, size: box.maxHeight * 0.96, stimmung: PortraitStimmung.misstrauisch, kante: farbe, accent: licht))),
        ),
      ),
    );
  }
}
