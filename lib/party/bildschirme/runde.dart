import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart';

import '../../l10n/sprache.dart';
import '../../stil/stil.dart';
import '../ersthinweis.dart';
import '../erzaehler_szene.dart';
import '../gespraechsbuehne.dart';
import '../party_stil.dart';
import '../personenkachel.dart';
import '../runden_uhr.dart';
import '../sitzung.dart';
import '../stand/befragung_stand.dart';
import 'befragung.dart';
import 'einfluss_teile.dart';
import 'moment.dart';
import 'spickzettel.dart';

/// Rundenzentrale (F4-BAUMEISTER-03, Master 7.6 Schritt 5): Erzählertext zum
/// Rundenstart, die Uhr der Runde und die Pflichtgespräche aller besetzten
/// Rollen. Die Uhr schaltet nichts weiter; das tut allein der Weiter-Knopf.
///
/// Die Uhr ist die gemeinsame Rundenuhr der Sitzung ([PartySitzung.uhr], M4):
/// an einem Gerät hier gestellt, online im Raum, für alle gleich. Start, Pause
/// und plus fünf Minuten hat nur das Gerät, das leitet ([SitzungsUhr]).
///
/// Im Modell befragung (A-051) stehen statt der Pflichtgespräche die
/// Befragungen des Detektivs (wen, Thema, Fragen, nie eine Antwort), die
/// Paarungen am Tisch (nur wer mit wem worüber) und reihum je Person ein
/// verdeckter Spickzettel für die laufende Runde. Tippt der Detektiv reihum
/// eine Frage an eine Person, geht das Gerät kurz verdeckt zu ihr; sie sieht
/// ihre Antwort-Stichpunkte, und mit dem Zudecken ist die Befragung beantwortet.
///
/// Zuerst trägt der Erzähler die Runde vor ([ErzaehlerSzene]), dann liegt das Gerät
/// mitten auf dem Tisch: oben die Uhr, darunter wer mit wem spricht.
class RundeBildschirm extends StatefulWidget {
  const RundeBildschirm({super.key, required this.sitzung});

  final PartySitzung sitzung;

  @override
  State<RundeBildschirm> createState() => _RundeBildschirmState();
}

class _RundeBildschirmState extends State<RundeBildschirm> {
  PartySitzung get s => widget.sitzung;

  /// Reihum: Rolle, deren Zwischenstufe („Gib das Gerät an …“) gerade offen ist.
  String? _vorbereitet;

  /// Der Erzähler spricht noch; danach (oder wenn schon gefragt wurde) steht gleich die Runde da.
  late bool _beginn = !s.befragungen.any((k) => k.gefragt) && !s.uhr.gestartet && s.erzaehler.any(s.hatText);

  /// Reihum: Befragung, die den verdeckten Blick ausgelöst hat. Nach dem Zudecken ist sie beantwortet.
  String? _befragt;

  @override
  Widget build(BuildContext context) {
    // „Dein Moment“ (Finale §3): Die verdeckte Ansicht einer Person geht vor.
    if (s.momentAnsicht case final r?) return MomentBildschirm(sitzung: s, rolle: r);
    if (s.befragungsmodell) {
      final v = s.verdeckt;
      if (v != null) return _spickzettel(v);
      final vorbereitet = _vorbereitet;
      if (vorbereitet != null) return _zwischenstufe(vorbereitet);
    }
    return _beginn ? _erzaehler() : _zentrale();
  }

  void _anDenTisch() => setState(() => _beginn = false);

  Widget _erzaehler() => ErzaehlerSzene(
    sitzung: s,
    kennungen: s.erzaehler,
    kulisse: 1 + s.runde,
    figuren: (context, nr) => nr == 0 ? rundenTitel(context, s) : null,
    onEnde: _anDenTisch,
    danach: [PartyKnopf(key: const ValueKey('tisch-beginnen'), text: oberflaeche.runde_an_den_tisch, icon: Icons.groups_rounded, onPressed: _anDenTisch)],
    immer: [PartyKnopf(key: const ValueKey('tisch-gleich'), text: oberflaeche.runde_an_den_tisch, haupt: false, onPressed: _anDenTisch)],
  );

  Widget _zentrale() => MKulisse(
    bild: 1 + s.runde,
    offen: 0.5,
    child: PartyRahmen(
      marke: s.ui('ui.allgemein.runde', {'nr': '${s.runde}'}),
      titel: s.rundenName,
      untertitel: s.ui('ui.allgemein.uhrzeit', {'uhrzeit': s.rundenUhrzeit}),
      aktionen: [
        if (s.erzaehler.any(s.hatText))
          PartyKnopf(text: oberflaeche.runde_erzaehler_nochmal, haupt: false, icon: Icons.replay_rounded, onPressed: () => setState(() => _beginn = true)),
        PartyKnopf(text: s.ui('ui.runde.weiter'), onPressed: s.kannWeiter ? s.weiter : null),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        // Die Uhr steht oben: Sie läuft die ganze Runde und bleibt sichtbar (Gästewissen, E-038).
        children: [
          const ErstHinweis(Ersthinweis.gespraech, solo: false, rand: EdgeInsets.only(bottom: 22)),
          SitzungsUhr(sitzung: s),
          const SizedBox(height: MMass.s32),
          // „Dein Moment“: reihum die Liste, online wer leitet den letzten Aufruf; am offenen
          // Erzählerpult die Zug-Tafel der Runde.
          if (s.einfluss) ...[s.online ? MomentAufruf(sitzung: s) : MomentListe(sitzung: s), const SizedBox(height: MMass.s32)],
          if (s.einflussTafel case final t? when !s.online) ...[ZugTafelAnsicht(tafel: t, darstellung: EinflussDarstellung.sitzung(s)), const SizedBox(height: MMass.s32)],
          if (s.befragungsmodell) ..._befragungsmodell() else ..._gespraeche(),
        ],
      ),
    ),
  );

  // Modell befragung ------------------------------------------------------------

  /// Befragungen des Detektivs, Paarungen am Tisch und reihum die Spickzettel.
  List<Widget> _befragungsmodell() => [
    Abschnittstitel(s.ui('ui.befragung.titel'), hinweis: s.ui(s.befragungAufPapier ? 'ui.befragung.hinweis_druck' : 'ui.befragung.hinweis_tisch')),
    // Im Druckspiel stehen die Befragungen auf dem Bogen; hier nur zum Lesen.
    BefragungsListe(sitzung: s, onFrage: s.befragungAufPapier ? null : _frage, aktionen: _aktionen),
    if (!s.befragungenFertig) Text(s.ui('ui.befragung.offen'), style: context.schrift.text),
    const SizedBox(height: MMass.s32),
    Abschnittstitel(s.ui('ui.befragung.tisch_titel'), hinweis: s.ui('ui.befragung.tisch_hinweis')),
    MSpalten(
      abstand: MMass.s12,
      ab: 620,
      kinder: [for (final t in s.tisch(s.runde)) TischZeile(sitzung: s, paarung: t)],
    ),
    // Online hat jede Person ihr eigenes Gerät; reihum geht es verdeckt herum.
    if (!s.online) ...[
      const SizedBox(height: MMass.s24),
      Abschnittstitel(s.ui('ui.befragung.spickzettel'), hinweis: s.ui('ui.befragung.spickzettel_hinweis')),
      PersonenGitter(
        anzahl: s.besetzt.length,
        wunsch: 132,
        hoechstens: 7,
        bauen: (context, i, breite) => PersonenKachel(
          key: ValueKey('spickzettel-${s.besetzt[i]}'),
          look: s.figurAussehen(s.besetzt[i]),
          farbe: s.figurFarbe(s.besetzt[i]),
          name: s.spielerName(s.besetzt[i]),
          breite: breite,
          verhaeltnis: 1.12,
          onTap: () => setState(() {
            _vorbereitet = s.besetzt[i];
            _befragt = null;
          }),
        ),
      ),
    ],
  ];

  /// Der Detektiv stellt eine Frage. Reihum antwortet die Person aus ihrem Spickzettel: Das Gerät geht kurz zu ihr.
  void _frage(String id, int frage) {
    s.befragen(id, frage);
    if (s.online) return;
    final k = s.befragungen.firstWhere((k) => k.id == id);
    if (k.mensch && !k.erledigt) {
      setState(() {
        _vorbereitet = k.rolle;
        _befragt = id;
      });
    }
  }

  /// Knöpfe einer gestellten, noch offenen Befragung einer Person am Tisch.
  List<Widget> _aktionen(BefragungKarte k) => [
    if (k.gefragt && k.mensch && !k.erledigt) ...[
      if (!s.online)
        MKnopf(
          text: s.ui('ui.befragung.antwort_zeigen'),
          art: MKnopfArt.zweit,
          onPressed: () => setState(() {
            _vorbereitet = k.rolle;
            _befragt = k.id;
          }),
        ),
      Semantics(
        container: true,
        identifier: 'befragung-beantwortet-${k.id}',
        child: MKnopf(text: s.ui('ui.befragung.beantwortet'), onPressed: () => s.befragungErledigt(k.id)),
      ),
    ],
  ];

  /// Zwischenstufe: Das Gerät geht an diese Person; erst ihr Knopf öffnet den Zettel.
  Widget _zwischenstufe(String rolle) {
    final name = s.spielerName(rolle);
    return GeraetAn(
      sitzung: s,
      rolle: rolle,
      marke: '${s.ui('ui.allgemein.runde', {'nr': '${s.runde}'})}  ·  ${s.rundenName}',
      text: s.ui(_befragt != null ? 'ui.befragung.geraet' : 'ui.verdeckt.weitergeben', {'name': name}),
      zeigen: s.ui('ui.verdeckt.frage', {'name': name}),
      onZeigen: () {
        setState(() => _vorbereitet = null);
        s.zeigeVerdeckt(rolle);
      },
      onZurueck: () => setState(() {
        _vorbereitet = null;
        _befragt = null;
      }),
    );
  }

  /// Der verdeckte Spickzettel der laufenden Runde; nach einer Frage steht die Befragung oben.
  Widget _spickzettel(String rolle) => MKulisse(
    bild: 3,
    offen: 0.3,
    child: PartyRahmen(
      marke: s.ui('ui.befragung.spickzettel'),
      titel: s.figurName(rolle),
      untertitel: s.ui('ui.allgemein.runde', {'nr': '${s.runde}'}),
      aktionen: [PartyKnopf(text: s.ui('ui.verdeckt.schliessen'), onPressed: () => _zudecken(rolle))],
      child: Personentafel(
        look: s.figurAussehen(rolle),
        farbe: s.figurFarbe(rolle),
        name: s.spielerName(rolle),
        dazu: s.figurTitel(rolle),
        child: SpickzettelInhalt(sitzung: s, rolle: rolle, runde: s.runde, befragungZuerst: _befragt != null),
      ),
    ),
  );

  /// Zudecken; kam der Blick von einer Befragung, ist sie damit beantwortet.
  void _zudecken(String rolle) {
    final id = _befragt;
    setState(() => _befragt = null);
    s.verdecken();
    if (id != null && s.befragungVon(rolle)?.id == id) s.befragungErledigt(id);
  }

  /// Die Pflichtgespräche der Runde: je Rolle eine Tafel mit ihren Gesprächen.
  List<Widget> _gespraeche() {
    final liste = s.gespraeche(s.runde);
    return [
      Abschnittstitel(s.ui('ui.runde.gespraeche'), hinweis: s.ui('ui.runde.hinweis')),
      MSpalten(
        abstand: MMass.s12,
        ab: 700,
        kinder: [
          for (final r in s.besetzt)
            if (liste.any((z) => z.gespraech.rolle == r))
              Padding(
                padding: const EdgeInsets.only(bottom: MMass.s12),
                child: Personentafel(
                  look: s.figurAussehen(r),
                  farbe: s.figurFarbe(r),
                  name: s.spielerName(r),
                  // Ohne eingetragenen Spielernamen ist der Name schon der Figurenname: dann nur der Titel.
                  dazu: [if (s.spielerName(r) != s.figurName(r)) s.figurName(r), s.figurTitel(r)].where((t) => t.isNotEmpty).join(' · '),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final z in liste)
                        if (z.gespraech.rolle == r) _zeile(z.gespraech, z.partner),
                    ],
                  ),
                ),
              ),
        ],
      ),
    ];
  }

  /// Ein Gespräch: mit wem und worüber. Ziel und Eröffnungssatz stehen nur im eigenen Dossier.
  Widget _zeile(Gespraech g, String partner) {
    final t = context.schrift;
    return Semantics(
      key: ValueKey(g.id),
      label: '${s.ui('ui.runde.paarung', {'sprecher': s.spielerName(g.rolle), 'partner': s.personAmTisch(partner)})}, ${g.thema}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: MMass.s8),
        child: Row(
          children: [
            if (s.kanon.figur(partner) != null)
              MPortrait(look: s.figurAussehen(partner), groesse: 40, akzent: s.figurFarbe(partner))
            else
              SizedBox(width: 40, child: Icon(Icons.person_search_rounded, size: 26, color: context.farben.akzent)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  MGanzeWorte(s.personAmTisch(partner), stil: t.ueberschrift.copyWith(fontSize: 17, height: 1.15)),
                  MGanzeWorte(g.thema, stil: t.leise.copyWith(height: 1.2)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
