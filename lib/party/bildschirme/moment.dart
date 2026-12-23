import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef, PartyPhase, Texte;
import 'package:mordakte_core/runden.dart' show ZielStand, ZugArt, tippKeiner;

import '../../l10n/gen/app_localizations.dart';
import '../../l10n/sprache.dart';
import '../../stil/stil.dart';
import '../einfluss_sicht.dart';
import '../gespraechsbuehne.dart';
import '../party_stil.dart';
import '../personenkachel.dart';
import '../sitzung.dart';

L get _de => oberflaeche;

/// Texte der Oberfläche: aus der Lokalisierung, sonst deutsch (Tests ohne Delegates).
L momentTexte(BuildContext context) => Localizations.of<L>(context, L) ?? _de;

/// Wie die Bausteine der Schicht Figuren und Texte zeigen: an einem Gerät aus
/// der Sitzung ([EinflussDarstellung.sitzung]), online aus der Akte des Gastes.
/// Story-Texte kommen allein aus der Akte (`einfluss.*`), Bedienwörter aus der ARB.
class EinflussDarstellung {
  const EinflussDarstellung({required this.texte, required this.name, required this.look, required this.farbe});

  /// Am Tisch: Namen und Aussehen aus der Sitzung.
  factory EinflussDarstellung.sitzung(PartySitzung s) => EinflussDarstellung(texte: s.daten.texte, name: s.spielerName, look: s.figurAussehen, farbe: s.figurFarbe);

  final Texte texte;

  /// Name am Tisch zu einer Figur (Spielername, sonst Figurenname).
  final String Function(String figur) name;

  /// Aussehen einer Figur; `null`, solange das Gerät eines Gastes sie nicht kennt.
  final LookDef? Function(String figur) look;
  final Color? Function(String figur) farbe;

  /// Gesicht einer Figur in der Größe [groesse].
  Widget bild(String figur, double groesse) => switch (look(figur)) {
    final l? => MPortrait(look: l, groesse: groesse, akzent: farbe(figur)),
    null => SizedBox(
      width: groesse,
      height: groesse,
      child: Icon(Icons.person_rounded, size: groesse * 0.8, color: farbe(figur)),
    ),
  };

  String text(String kennung) => texte.baustein(kennung);

  /// Kurzname einer Zugart (`einfluss.zug.<art>.titel`); abgewartet hat keinen Kartentext.
  String zugTitel(L l, ZugArt a) => a == ZugArt.abgewartet ? l.moment_abgewartet : text('einfluss.zug.${a.name}.titel');

  /// Ein Zug in Kurzform: Art, mit Ziel „Art auf Name“ (sich selbst: „Ich selbst“).
  String zugKurz(L l, ZugSicht z, {String? ich}) {
    final ziel = z.ziel;
    if (ziel == null) return zugTitel(l, z.art);
    return l.moment_zug_auf(zugTitel(l, z.art), ziel == ich ? l.moment_ich_selbst : name(ziel));
  }

  /// Wortlaut einer privaten Nachricht mit Anzeigenamen und Kurzname der Zugart.
  String nachricht(NachrichtSicht n) => texte.einflussText(n.schluessel, figur: n.figur, ziel: n.ziel, zug: n.zug);
}

/// Sinnbild je Zugart (Protokoll der Nacht, Kacheln, Zug-Tafel).
IconData zugSymbol(ZugArt a) => switch (a) {
  ZugArt.zeigen => Icons.record_voice_over_rounded,
  ZugArt.decken => Icons.shield_rounded,
  ZugArt.helfen => Icons.volunteer_activism_rounded,
  ZugArt.auspacken => Icons.lock_open_rounded,
  ZugArt.ablenken => Icons.celebration_rounded,
  ZugArt.lauschen => Icons.hearing_rounded,
  ZugArt.abgewartet => Icons.hourglass_empty_rounded,
};

/// Überschrift eines Abschnitts von „Dein Moment“.
class MomentKopf extends StatelessWidget {
  const MomentKopf(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: MMass.s12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const MSignalstrich(),
        const SizedBox(height: 6),
        Semantics(header: true, child: MGanzeWorte(text, stil: context.schrift.titel.copyWith(fontSize: 26, height: 1.08))),
      ],
    ),
  );
}

/// Ein Stichpunkt: ein kurzer Strich im Signalton und eine Zeile (Karten nach R17).
class MomentPunkt extends StatelessWidget {
  const MomentPunkt(this.text, {super.key, this.stil});

  final String text;
  final TextStyle? stil;

  @override
  Widget build(BuildContext context) {
    final s = stil ?? context.schrift.text;
    final linie = MediaQuery.textScalerOf(context).scale(s.fontSize ?? 17) * (s.height ?? 1.3);
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 24,
            height: linie,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(width: 13, height: 3, color: context.farben.signal),
            ),
          ),
          Expanded(child: Text(text, style: s)),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Der heimliche Zug: Raster, Zielwahl, Tipp

/// Der heimliche Zug einer Rolle (§3.2): sechs Karten zum Ausspielen (Texte `einfluss.zug.*`,
/// im Dunkel, was nicht geht). Die gewählte leuchtet; darunter steht, was sie bewirkt, und bei
/// Zügen mit Ziel die Leute am Tisch (beim Decken auch „Ich selbst“), in der Tipp-Runde der
/// geheime Tipp und „Das ist mein Zug“. Zuerst steht „Wie letzte Runde“.
/// Mit großer Schrift steht eine Karte je Zeile.
///
/// Gleich am Tisch (verdeckte Ansicht) und am eigenen Gerät (Gast); die Daten
/// kommen aus `moment` ([MomentSicht]).
class HeimlicherZug extends StatefulWidget {
  const HeimlicherZug({super.key, required this.moment, required this.rolle, required this.darstellung, required this.onZug, this.laeuft = false});

  final MomentSicht moment;

  /// Die eigene Figur (für „Ich selbst“).
  final String rolle;
  final EinflussDarstellung darstellung;

  /// Der Zug ist gewählt; `null`: gerade nicht möglich (keine Verbindung).
  final void Function(ZugArt art, String? ziel, String? tipp)? onZug;

  /// Ein Zug ist unterwegs (online); der Knopf ruht.
  final bool laeuft;

  @override
  State<HeimlicherZug> createState() => _HeimlicherZugState();
}

class _HeimlicherZugState extends State<HeimlicherZug> {
  ZugArt? _art;
  String? _ziel;
  String? _tipp;

  MomentSicht get m => widget.moment;
  EinflussDarstellung get d => widget.darstellung;

  @override
  void initState() {
    super.initState();
    // Ein schon gesetzter Zug steht vorgewählt da; ändern geht bis zu den Folgen.
    final z = m.zug;
    if (z != null && m.arten.contains(z.art)) {
      _art = z.art;
      _ziel = z.ziel;
      _tipp = z.tipp;
    }
  }

  bool _brauchtZiel(ZugArt a) => (m.ziele[a] ?? const <String>[]).isNotEmpty;

  bool get _bereit {
    final a = _art;
    if (a == null) return false;
    if (_brauchtZiel(a) && !(m.ziele[a] ?? const <String>[]).contains(_ziel)) return false;
    if (m.tipps.isNotEmpty && !m.tipps.contains(_tipp)) return false;
    return true;
  }

  void _waehle(ZugArt a, {String? ziel}) => setState(() {
    _art = a;
    _ziel = _brauchtZiel(a) ? (ziel ?? ((m.ziele[a] ?? const <String>[]).contains(_ziel) ? _ziel : null)) : null;
  });

  @override
  Widget build(BuildContext context) {
    final l = momentTexte(context);
    final letzte = m.wieLetzteRunde;
    final a = _art;
    final eigen = m.zug;
    final t = context.schrift;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        MomentKopf(l.moment_zug_waehlen),
        if (eigen != null)
          Padding(
            padding: const EdgeInsets.only(bottom: MMass.s12),
            child: Text(
              l.moment_dein_zug(d.zugKurz(l, eigen, ich: widget.rolle)),
              key: const ValueKey('moment-gesetzt'),
              style: t.text.copyWith(color: context.farben.akzentHell),
            ),
          ),
        if (letzte != null)
          Padding(
            padding: const EdgeInsets.only(bottom: MMass.s12),
            child: LayoutBuilder(
              builder: (context, box) => ZeichenKachel(
                key: const ValueKey('moment-wie-letzte'),
                name: l.moment_wie_letzte,
                unter: d.zugKurz(l, letzte, ich: widget.rolle),
                icon: Icons.replay_rounded,
                breite: box.maxWidth,
                liegend: true,
                gewaehlt: a == letzte.art && _ziel == letzte.ziel,
                onTap: () => _waehle(letzte.art, ziel: letzte.ziel),
              ),
            ),
          ),
        LayoutBuilder(
          builder: (context, box) {
            // So viele Karten nebeneinander, wie bei dieser Schrift bequem lesbar bleiben.
            final skala = MediaQuery.textScalerOf(context).scale(10) / 10;
            const abstand = MMass.s8;
            double breiteBei(int n) => ((box.maxWidth - abstand * (n - 1)) / n).floorToDouble();
            final spalten = [6, 3, 2].where((n) => breiteBei(n) / skala >= 88 + (n == 6 ? 20 : 0)).firstOrNull ?? 1;
            return Wrap(
              spacing: abstand,
              runSpacing: abstand,
              children: [
                for (final art in ZugArt.waehlbar)
                  ZeichenKachel(
                    key: ValueKey('zug-${art.name}'),
                    name: d.text('einfluss.zug.${art.name}.titel'),
                    icon: zugSymbol(art),
                    breite: breiteBei(spalten),
                    verhaeltnis: spalten == 6 ? 1.55 : 1.2,
                    liegend: spalten == 1,
                    gewaehlt: a == art,
                    gesperrt: m.arten.contains(art) ? null : (_gespielt(art) ? l.moment_einmal : l.moment_gesperrt),
                    onTap: m.arten.contains(art) ? () => _waehle(art) : null,
                  ),
              ],
            );
          },
        ),
        // Was der gewählte Zug bewirkt; beim Wechsel blendet es über.
        AnimatedSize(
          duration: MBewegung.schnell(context),
          alignment: Alignment.topCenter,
          child: a == null
              ? const SizedBox(width: double.infinity)
              : Padding(
                  key: ValueKey('moment-wirkung-${a.name}'),
                  padding: const EdgeInsets.only(top: MMass.s16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final p in const ['p1', 'p2', 'p3']) MomentPunkt(d.text('einfluss.zug.${a.name}.$p')),
                    ],
                  ),
                ),
        ),
        if (a != null && _brauchtZiel(a)) ...[
          const SizedBox(height: MMass.s16),
          Text(d.text('einfluss.zug.${a.name}.wahl'), style: t.ueberschrift),
          const SizedBox(height: MMass.s8),
          _FigurenWahl(
            praefix: 'ziel',
            figuren: m.ziele[a]!,
            gewaehlt: _ziel,
            darstellung: d,
            beschriftung: (f) => f == widget.rolle ? l.moment_ich_selbst : d.name(f),
            onWahl: (f) => setState(() => _ziel = f),
          ),
        ],
        if (m.tipps.isNotEmpty) ...[
          const SizedBox(height: MMass.s32),
          MomentKopf(d.text('einfluss.tipp.titel')),
          MomentPunkt(d.text('einfluss.tipp.p1')),
          const SizedBox(height: MMass.s4),
          Text(d.text('einfluss.tipp.wahl'), style: t.ueberschrift),
          const SizedBox(height: MMass.s8),
          _FigurenWahl(
            praefix: 'tipp',
            figuren: m.tipps,
            gewaehlt: _tipp,
            darstellung: d,
            beschriftung: (f) => f == tippKeiner ? l.moment_keine_ahnung : d.name(f),
            onWahl: (f) => setState(() => _tipp = f),
          ),
        ],
        const SizedBox(height: MMass.s24),
        MKnopf(
          key: const ValueKey('moment-bestaetigen'),
          text: l.moment_bestaetigen,
          breit: true,
          ganzeWorte: true,
          onPressed: _bereit && !widget.laeuft && widget.onZug != null ? () => widget.onZug!(_art!, _brauchtZiel(_art!) ? _ziel : null, m.tipps.isEmpty ? null : _tipp) : null,
        ),
      ],
    );
  }

  /// Hat die Rolle diese Einmal-Art schon gespielt (Auspacken)?
  bool _gespielt(ZugArt art) => m.zuege.any((z) => z.art == art);
}

/// Wahl einer Person (Ziel oder Tipp); Tippen wählt.
class _FigurenWahl extends StatelessWidget {
  const _FigurenWahl({required this.praefix, required this.figuren, required this.gewaehlt, required this.darstellung, required this.beschriftung, required this.onWahl});

  final String praefix;
  final List<String> figuren;
  final String? gewaehlt;
  final EinflussDarstellung darstellung;
  final String Function(String figur) beschriftung;
  final ValueChanged<String> onWahl;

  @override
  Widget build(BuildContext context) => PersonenGitter(
    anzahl: figuren.length,
    wunsch: 112,
    hoechstens: 8,
    abstand: MMass.s8,
    bauen: (context, i, breite) {
      final f = figuren[i];
      final look = darstellung.look(f);
      return look == null || f == tippKeiner
          ? ZeichenKachel(
              key: ValueKey('$praefix-$f'),
              name: beschriftung(f),
              icon: f == tippKeiner ? Icons.question_mark_rounded : Icons.person_rounded,
              breite: breite,
              verhaeltnis: 1.16,
              gewaehlt: gewaehlt == f,
              onTap: () => onWahl(f),
            )
          : PersonenKachel(
              key: ValueKey('$praefix-$f'),
              look: look,
              farbe: darstellung.farbe(f),
              name: beschriftung(f),
              breite: breite,
              verhaeltnis: 1.16,
              gewaehlt: gewaehlt == f,
              gedimmt: gewaehlt != null && gewaehlt != f,
              onTap: () => onWahl(f),
            );
    },
  );
}

// ---------------------------------------------------------------------------
// Sterne, Nachrichten, Erklärung

/// Die zwei Sterne einer Rolle (§3.9): Text des Ziels und Live-Stand.
class ZielKarten extends StatelessWidget {
  const ZielKarten({super.key, required this.sterne, required this.darstellung});

  final List<SternSicht> sterne;
  final EinflussDarstellung darstellung;

  @override
  Widget build(BuildContext context) {
    final l = momentTexte(context);
    final f = context.farben;
    final t = context.schrift;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final s in sterne)
          Padding(
            key: ValueKey('stern-${s.nr}'),
            padding: const EdgeInsets.only(bottom: MMass.s12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  s.stand == ZielStand.erreicht ? Icons.star_rounded : Icons.star_outline_rounded,
                  color: s.stand == ZielStand.verloren ? f.papierLeise.withValues(alpha: 0.6) : f.akzent,
                  size: 42,
                  shadows: [if (s.stand == ZielStand.erreicht) Shadow(color: f.akzent.withValues(alpha: 0.8), blurRadius: 20)],
                ),
                const SizedBox(width: MMass.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${l.moment_stern(s.nr)}  ·  ${switch (s.stand) {
                          ZielStand.offen => l.moment_stand_offen,
                          ZielStand.erreicht => l.moment_stand_erreicht,
                          ZielStand.verloren => l.moment_stand_verloren,
                        }}',
                        style: t.marke.copyWith(color: s.stand == ZielStand.verloren ? f.papierLeise : f.akzent),
                      ),
                      Text(darstellung.text(s.schluessel), style: t.text),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Was die Rolle aus der Runde davor erfahren hat: private Nachrichten und
/// Lauschergebnis (§3.12), nur in der verdeckten Ansicht.
class MomentNachrichten extends StatelessWidget {
  const MomentNachrichten({super.key, required this.nachrichten, required this.darstellung});

  final List<NachrichtSicht> nachrichten;
  final EinflussDarstellung darstellung;

  @override
  Widget build(BuildContext context) {
    final l = momentTexte(context);
    final f = context.farben;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        MomentKopf(l.moment_erfahren),
        if (nachrichten.isEmpty) Text(l.moment_nichts, key: const ValueKey('moment-nichts'), style: context.schrift.leise),
        for (final n in nachrichten)
          Padding(
            key: ValueKey('nachricht-${n.schluessel}-${n.figur ?? ''}'),
            padding: const EdgeInsets.only(bottom: MMass.s8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(n.gelauscht ? Icons.hearing_rounded : Icons.mark_email_unread_outlined, size: 24, color: f.akzent),
                const SizedBox(width: MMass.s12),
                Expanded(child: Text(darstellung.nachricht(n), style: context.schrift.erzaehler.copyWith(fontSize: 19, height: 1.32))),
              ],
            ),
          ),
      ],
    );
  }
}

/// Kurze Erklärung „Dein Moment“ im Dossier (R17: drei Stichpunkte).
class MomentErklaerung extends StatelessWidget {
  const MomentErklaerung({super.key});

  @override
  Widget build(BuildContext context) {
    final l = momentTexte(context);
    return Column(
      key: const ValueKey('moment-erklaerung'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [MomentPunkt(l.moment_erklaerung_1), MomentPunkt(l.moment_erklaerung_2), MomentPunkt(l.moment_erklaerung_3)],
    );
  }
}

// ---------------------------------------------------------------------------
// Am Tisch: Liste reihum und verdeckte Ansicht

/// „Dein Moment“ in den Gesprächen an einem Gerät: je Person „offen“ oder
/// „fertig“, nie was sie zog. Antippen gibt das Gerät an sie weiter
/// (Zwischenstufe) und öffnet ihren Moment verdeckt. Im Solo ziehen die Bots.
class MomentListe extends StatelessWidget {
  const MomentListe({super.key, required this.sitzung});

  final PartySitzung sitzung;

  @override
  Widget build(BuildContext context) {
    final s = sitzung;
    final l = momentTexte(context);
    return Column(
      key: const ValueKey('moment-liste'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Abschnittstitel(l.moment_titel, hinweis: s.solo ? l.moment_solo : (s.momentOffen.isEmpty ? l.moment_alle : l.moment_hinweis)),
        if (!s.solo)
          PersonenGitter(
            anzahl: s.besetzt.length,
            wunsch: 132,
            hoechstens: 7,
            bauen: (context, i, breite) {
              final r = s.besetzt[i];
              final fertig = s.momentGezogen(r);
              return Semantics(
                label: '${s.spielerName(r)}, ${l.moment_zeile(fertig ? l.moment_fertig : l.moment_offen)}',
                button: true,
                onTap: () => _weitergeben(context, r),
                excludeSemantics: true,
                child: PersonenKachel(
                  key: ValueKey('moment-$r'),
                  look: s.figurAussehen(r),
                  farbe: s.figurFarbe(r),
                  name: s.spielerName(r),
                  dazu: fertig ? l.moment_fertig : l.moment_offen,
                  breite: breite,
                  verhaeltnis: 1.12,
                  erledigt: fertig,
                  gedimmt: fertig,
                  onTap: () => _weitergeben(context, r),
                ),
              );
            },
          ),
      ],
    );
  }

  /// Zwischenstufe: Das Gerät geht an diese Person; erst ihr Knopf öffnet den Moment.
  Future<void> _weitergeben(BuildContext context, String rolle) async {
    final s = sitzung;
    // Das Gerät geht schon während der Zwischenstufe weiter: Die Zug-Tafel am Pult ist zu (Finale §3.12).
    s.pultSchliessen();
    final l = momentTexte(context);
    final name = s.spielerName(rolle);
    final ja = await showDialog<bool>(
      context: context,
      useSafeArea: false,
      barrierDismissible: false,
      builder: (c) => Material(
        color: context.farben.grund,
        child: GeraetAn(
          sitzung: s,
          rolle: rolle,
          marke: l.moment_titel,
          text: l.moment_weitergeben(name),
          zeigen: l.moment_zeig_her(name),
          zeigenKey: const ValueKey('moment-zeig-her'),
          onZeigen: () => Navigator.of(c).pop(true),
          onZurueck: () => Navigator.of(c).pop(false),
        ),
      ),
    );
    if ((ja ?? false) && s.einfluss && s.phase == PartyPhase.gespraeche) s.momentZeigen(rolle);
  }
}

/// Die verdeckte Ansicht des Moments an einem Gerät: was die Person aus der
/// Runde davor erfahren hat, ihre zwei Sterne, der heimliche Zug. „Das ist mein
/// Zug“ deckt zu; „Zudecken“ lässt den Moment offen.
class MomentBildschirm extends StatelessWidget {
  const MomentBildschirm({super.key, required this.sitzung, required this.rolle});

  final PartySitzung sitzung;
  final String rolle;

  @override
  Widget build(BuildContext context) {
    final s = sitzung;
    final l = momentTexte(context);
    final m = s.momentSicht(rolle);
    final d = EinflussDarstellung.sitzung(s);
    final breit = MRahmen.doppelseite(context);
    // Am PC stehen Ziele und Nachrichten links neben den Karten.
    final wissen = [
      if (s.runde > 1) ...[MomentNachrichten(nachrichten: m.vorrunde, darstellung: d), const SizedBox(height: MMass.s24)],
      MomentKopf(l.moment_ziele),
      ZielKarten(sterne: m.sterne, darstellung: d),
    ];
    return MKulisse(
      bild: 1 + (s.runde + 1) % 4,
      offen: 0.35,
      child: PartyRahmen(
        marke: '${l.moment_titel}  ·  ${s.ui('ui.allgemein.runde', {'nr': '${s.runde}'})}',
        titel: s.spielerName(rolle),
        weit: true,
        aktionen: [PartyKnopf(text: s.ui('ui.verdeckt.schliessen'), haupt: false, onPressed: s.verdecken)],
        linkeSpalte: breit ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: wissen) : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!breit) ...[...wissen, const SizedBox(height: MMass.s24)],
            HeimlicherZug(
              key: ValueKey('zug-$rolle-${s.runde}'),
              moment: m,
              rolle: rolle,
              darstellung: d,
              onZug: (art, ziel, tipp) => s.momentZug(rolle, art, ziel: ziel, tipp: tipp),
            ),
          ],
        ),
      ),
    );
  }
}
