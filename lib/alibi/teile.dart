import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';

import '../ermittlung/bausteine.dart' show ZuKnopf;
import '../kabinett/siegerehrung.dart';
import '../kabinett/verschicken.dart' show gibWeiter, spielAdresse;
import '../klang/durchsage.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stammrunde/melden.dart' show spitze;
import '../stammrunde/stand.dart' show Glanz;
import '../stil/stil.dart';
import 'auftritt.dart';
import 'karte.dart';
import 'spiel.dart';
import 'vorrat.dart';
import 'zeichen.dart';
import 'zeichenblatt.dart';

// Was an einem Gerät und an vielen gleich aussieht.

String artname(L l, Rundenart a) => switch (a) { Rundenart.verhoer => l.alibi_verhoer, Rundenart.geschichten => l.alibi_geschichten, Rundenart.skizze => l.alibi_skizze };
IconData artbild(Rundenart a) => switch (a) { Rundenart.verhoer => Icons.record_voice_over_rounded, Rundenart.geschichten => Icons.call_split_rounded, Rundenart.skizze => Icons.draw_rounded };
String rundenmarke(L l, Alibispiel s) => '${l.kab_turnier_runde(s.runde + 1, s.runden)} · ${artname(l, s.r.art)}';

const rundenWahl = [3, 6, 9];

/// So viele Minuten dauert ein Spiel ungefähr.
int spielminuten(int leute, int runden, Set<Rundenart> arten) {
  final je = arten.fold(0.0, (a, art) => a + (art == Rundenart.skizze ? 3 + leute * 0.45 : 3 + leute * 0.9)) / math.max(1, arten.length);
  return (je * runden).round();
}

/// Der Rahmen jeder Seite am Tisch, oben rechts geht es hinaus.
class Tischseite extends StatelessWidget {
  const Tischseite({super.key, this.marke, required this.titel, this.text, required this.knoepfe, this.rollt = true, this.buehne = false, this.kopf, required this.onZu, required this.child});
  final String? marke, text;
  final String titel;
  final List<Widget> knoepfe;
  final bool rollt;

  /// Füllt am Rechner die rechte Seite bis an den Rand, siehe [MRahmen.buehne].
  final bool buehne;

  /// Zwischen Überschrift und Inhalt.
  final Widget? kopf;
  final VoidCallback onZu;
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: MFarben.von(context).grund,
    body: Stack(
      children: [
        if (rollt && MRahmen.doppelseite(context))
          MRahmen(marke: marke, titel: titel, untertitel: text, aktionen: knoepfe, child: _Mittig(kopf: kopf, child: child))
        else
          MRahmen(marke: marke, titel: titel, untertitel: text, aktionen: knoepfe, scroll: rollt, buehne: buehne, kopf: kopf, neben: 44, child: child),
        Positioned(top: MediaQuery.paddingOf(context).top + 8, right: 12, child: ZuKnopf(onZu: onZu)),
      ],
    ),
  );
}

/// Welche Runden gespielt werden und wie viele.
class Spielwahl extends StatelessWidget {
  const Spielwahl({super.key, required this.leute, required this.runden, required this.arten, required this.onRunden, required this.onArten});
  final int leute, runden;
  final Set<Rundenart> arten;
  final ValueChanged<int> onRunden;
  final ValueChanged<Set<Rundenart>> onArten;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), breit = MRahmen.doppelseite(context);
    final ueber = s.ueberschrift.copyWith(fontSize: breit ? 28 : 23, height: 1.15), text = s.text.copyWith(fontSize: breit ? 19 : 16.5, height: 1.3);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.alibi_was, style: ueber),
        const SizedBox(height: MMass.s8),
        for (final a in Rundenart.values) Padding(padding: const EdgeInsets.only(bottom: 8), child: _artwahl(context, a, text)),
        const SizedBox(height: MMass.s12),
        Text(l.kab_turnier_runden, style: ueber),
        const SizedBox(height: MMass.s8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final n in rundenWahl)
              Semantics(
                selected: n == runden,
                child: MKnopf(key: ValueKey('alibi-runden-$n'), text: '$n', art: n == runden ? MKnopfArt.haupt : MKnopfArt.zweit, onPressed: () => onRunden(n)),
              ),
          ],
        ),
        const SizedBox(height: MMass.s12),
        Text(l.kab_turnier_dauer(spielminuten(leute, runden, arten)), style: text.copyWith(color: f.akzentHell)),
      ],
    );
  }

  Widget _artwahl(BuildContext context, Rundenart a, TextStyle text) {
    final l = L.of(context), f = MFarben.von(context), an = arten.contains(a), wort = switch (a) { Rundenart.verhoer => l.alibi_verhoer_text, Rundenart.geschichten => l.alibi_geschichten_text, Rundenart.skizze => l.alibi_skizze_text };
    void schalte() => onArten(an ? ({...arten}..remove(a)) : {...arten, a});
    return Semantics(
      checked: an,
      label: '${artname(l, a)}. $wort',
      excludeSemantics: true,
      onTap: schalte,
      child: MTipp(
        key: ValueKey('alibi-art-${a.name}'),
        onTap: schalte,
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 11, 12, 11),
          decoration: BoxDecoration(color: an ? f.flaecheHoch : f.flaeche.withValues(alpha: 0.6), borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: an ? f.akzent : f.linieStark, width: an ? 2 : 1.2)),
          child: Row(
            children: [
              Icon(artbild(a), size: 32, color: an ? f.akzent : f.papier.withValues(alpha: 0.6)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [Text(artname(l, a), style: text.copyWith(fontWeight: FontWeight.w700, fontSize: text.fontSize! + 2)), Text(wort, style: text)],
                ),
              ),
              const SizedBox(width: 10),
              Icon(an ? Icons.check_circle_rounded : Icons.circle_outlined, size: 26, color: an ? f.akzent : f.linieStark),
            ],
          ),
        ),
      ),
    );
  }
}

/// Wie die Runde geht, in drei Schritten.
class Rundenansage extends StatelessWidget {
  const Rundenansage(this.art, {super.key});
  final Rundenart art;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), breit = MRahmen.doppelseite(context), niedrig = MediaQuery.sizeOf(context).height < 720;
    final text = MSchrift.von(context).text.copyWith(fontSize: breit ? 23 : 18.5, height: 1.35);
    final schritte = switch (art) {
      Rundenart.verhoer => [l.alibi_verhoer_1, l.alibi_verhoer_2, l.alibi_verhoer_3],
      Rundenart.geschichten => [l.alibi_geschichten_1, l.alibi_geschichten_2, l.alibi_geschichten_3],
      Rundenart.skizze => [l.alibi_skizze_1, l.alibi_skizze_2, l.alibi_skizze_3],
    };
    return Column(
      children: [
        Padding(padding: EdgeInsets.symmetric(vertical: breit ? 30 : (niedrig ? 0 : 14)), child: Icon(artbild(art), size: breit ? 150 : (niedrig ? 64 : 96), color: f.akzent)),
        for (final (i, t) in schritte.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: MMass.s16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: f.akzent),
                  child: Text('${i + 1}', style: MRohSchrift.titel.copyWith(fontSize: 22, height: 1, color: f.akzentAuf)),
                ),
                const SizedBox(width: 14),
                Expanded(child: Text(t, style: text)),
              ],
            ),
          ),
      ],
    );
  }
}


extension Tischplaetze on Alibispiel {
  List<Platz> get plaetze => [for (final t in leute) (look: t.look, name: t.name)];
}

/// Die geheime Karte von [wer], darunter, wie man sie hält.
class Geheimblatt extends StatelessWidget {
  const Geheimblatt(this.spiel, this.wer, {super.key, required this.onGesehen});
  final Alibispiel spiel;
  final int wer;
  final VoidCallback onGesehen;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), maus = defaultTargetPlatform != TargetPlatform.android && defaultTargetPlatform != TargetPlatform.iOS;
    return LayoutBuilder(
      builder: (context, box) {
        final text = MSchrift.von(context).text.copyWith(fontSize: 17, height: 1.25), platz = box.maxHeight - 74;
        final b = math.min(math.min(box.maxWidth * 0.86, 380.0), platz * Geheimkarte.seiten);
        return Column(
          children: [
            Expanded(child: Center(child: Geheimkarte(name: spiel.leute[wer].name, vorn: Kartentext.fuer(l, spiel, wer), breite: b, onGesehen: onGesehen))),
            const SizedBox(height: 12),
            SizedBox(height: 62, child: Text(maus ? l.alibi_druecken : l.alibi_finger, textAlign: TextAlign.center, style: text)),
          ],
        );
      },
    );
  }
}

/// Die Frage auf ihrem Zettel und darüber, wem sie gilt.
class Frageblatt extends StatelessWidget {
  const Frageblatt(this.spiel, {super.key, this.zaehlt = false, this.onJetzt});
  final Alibispiel spiel;

  /// Es wird bis drei gezählt.
  final bool zaehlt;
  final VoidCallback? onJetzt;

  @override
  Widget build(BuildContext context) {
    final (:wen, :karte) = spiel.jetzt;
    final breit = MRahmen.doppelseite(context), niedrig = MediaQuery.sizeOf(context).height < 720, leute = spiel.plaetze;
    return Column(
      children: [
        SizedBox(height: breit ? 40 : (niedrig ? 0 : 8)),
        Padding(
          padding: const EdgeInsets.only(bottom: MMass.s20),
          child: zaehlt
              ? AufDrei(groesse: breit ? 260 : (niedrig ? 124 : 176), onJetzt: onJetzt!)
              : wen == null
              ? Wrap(spacing: 10, runSpacing: 6, alignment: WrapAlignment.center, children: [for (final (i, p) in leute.indexed) if (!spiel.leer.contains(i)) Kopf(p, stiftfarben[i], groesse: breit ? 104 : (leute.length > 6 ? (niedrig ? 50 : 62) : 72))])
              : Kopf(leute[wen], stiftfarben[wen], groesse: breit ? 260 : (niedrig ? 116 : 168), name: false),
        ),
        Durchsage(zeilen: [('protokoll', karte.text)], child: _Fragezettel(karte, breit: breit)),
      ],
    );
  }
}

/// Das Bild mit den Namen darunter. Wer einen Namen antippt, sieht nur dessen Striche.
class Skizzenansicht extends StatefulWidget {
  const Skizzenansicht(this.spiel, {super.key, required this.breite, this.uhr});
  final Alibispiel spiel;
  final double breite;

  /// Steht neben den Namen.
  final Widget? uhr;

  @override
  State<Skizzenansicht> createState() => _SkizzenansichtState();
}

class _SkizzenansichtState extends State<Skizzenansicht> {
  int? _hervor;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), text = MSchrift.von(context).text, r = widget.spiel.r;
    final namen = Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: [
        for (final (i, t) in widget.spiel.leute.indexed)
          if (r.reihe.contains(i))
            Semantics(
              button: true,
              selected: _hervor == i,
              label: t.name,
              excludeSemantics: true,
              onTap: () => setState(() => _hervor = _hervor == i ? null : i),
              child: MTipp(
                onTap: () => setState(() => _hervor = _hervor == i ? null : i),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 40),
                  padding: const EdgeInsets.fromLTRB(8, 7, 14, 7),
                  decoration: BoxDecoration(color: _hervor == i ? f.flaecheHoch : f.flaeche, borderRadius: BorderRadius.circular(20), border: Border.all(color: _hervor == i ? f.akzent : f.linieStark, width: 1.5)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(width: 24, height: 24, decoration: BoxDecoration(color: stiftfarben[i], shape: BoxShape.circle, border: Border.all(color: const Color(0x99FFFFFF), width: 1.5))),
                      const SizedBox(width: 8),
                      Text(t.name, style: text.copyWith(fontSize: 17, height: 1.2, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
            ),
      ],
    );
    return Column(
      children: [
        Zeichenblatt(breite: widget.breite, striche: r.striche, farben: stiftfarben, hervor: _hervor),
        const SizedBox(height: 14),
        if (widget.uhr case final uhr?) Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: namen), const SizedBox(width: 12), uhr]) else namen,
      ],
    );
  }
}

/// Wen man verdächtigt: alle mit einer Karte außer [ohne].
class Verdachtswahl extends StatelessWidget {
  const Verdachtswahl(this.spiel, {super.key, required this.ohne, required this.wahl, required this.onWahl});
  final Alibispiel spiel;
  final int ohne;
  final int? wahl;
  final ValueChanged<int> onWahl;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), leute = spiel.plaetze, w = wahl;
    return LayoutBuilder(
      builder: (context, box) {
        final spalten = box.maxWidth > 620 ? 4 : (spiel.r.reihe.length > 5 ? 3 : 2), b = (box.maxWidth - (spalten - 1) * 12) / spalten, g = math.min(b * 0.82, 170.0);
        return Column(
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 14,
              alignment: WrapAlignment.center,
              children: [
                for (final (i, p) in leute.indexed)
                  if (i != ohne && spiel.r.reihe.contains(i))
                    Semantics(
                      button: true,
                      selected: w == i,
                      label: p.name,
                      excludeSemantics: true,
                      onTap: () => onWahl(i),
                      child: MTipp(
                        key: ValueKey('alibi-verdacht-$i'),
                        onTap: () {
                          Klang.instanz.spiele('tippen', varianten: 3, laut: 0.4);
                          onWahl(i);
                        },
                        child: Container(
                          width: b,
                          padding: const EdgeInsets.fromLTRB(4, 12, 4, 6),
                          decoration: BoxDecoration(color: w == i ? f.flaecheHoch : f.flaeche.withValues(alpha: 0.55), borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: w == i ? f.akzent : f.linieStark, width: w == i ? 3 : 1.2)),
                          child: Column(children: [Kopf(p, stiftfarben[i], groesse: g), const SizedBox(height: 4)]),
                        ),
                      ),
                    ),
              ],
            ),
            if (spiel.r.art == Rundenart.skizze) ...[const SizedBox(height: MMass.s24), Zeichenblatt(breite: math.min(box.maxWidth * 0.7, 360), striche: spiel.r.striche, farben: stiftfarben, hervor: w)],
          ],
        );
      },
    );
  }
}

/// Orte oder Motive, aus denen geraten wird. Ist geraten, zeigt die Tafel, was stimmt.
class Ratetafel extends StatelessWidget {
  const Ratetafel(this.spiel, {super.key, this.onRate, this.offen = true});
  final Alibispiel spiel;
  final ValueChanged<int>? onRate;

  /// Das Ergebnis darf man sehen, sobald es eines gibt.
  final bool offen;

  @override
  Widget build(BuildContext context) {
    final r = spiel.r, g = offen ? r.geraten : null;
    return LayoutBuilder(
      builder: (context, box) {
        final spalten = box.maxWidth > 620 ? 4 : 2, b = (box.maxWidth - (spalten - 1) * 10) / spalten;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final i in r.auswahl)
              SizedBox(
                width: b,
                child: Kartenschild(
                  key: ValueKey('alibi-tipp-$i'),
                  gross: spalten > 2,
                  ort: r.motiv == null ? spiel.vorrat.orte[i] : null,
                  text: switch (r.motiv) { null => spiel.vorrat.orte[i].name, (final t, _) => spiel.vorrat.motive[t].motive[i] },
                  richtig: g == null ? null : i == r.richtig,
                  gewaehlt: g == i,
                  onTap: g != null || onRate == null
                      ? null
                      : () {
                          Klang.instanz.spiele(i == r.richtig ? 'erfolg' : 'pech', laut: 0.6);
                          onRate!(i);
                        },
                ),
              ),
            if (r.motiv != null) Center(child: Padding(padding: const EdgeInsets.only(top: 12), child: Zeichenblatt(breite: math.min(box.maxWidth, 380), striche: r.striche, farben: stiftfarben))),
          ],
        );
      },
    );
  }
}

/// Was es in dieser Runde war, in einem Satz.
String wasEsWar(L l, Alibispiel s) {
  final r = s.r;
  return switch (r.motiv) {
    (final t, final m) => l.alibi_motiv_war(s.vorrat.motive[t].motive[m]),
    null when r.anderer != null => l.alibi_ihr_und(s.vorrat.orte[r.ort!].wo, s.leute[r.falsch].name, s.vorrat.orte[r.anderer!].wo),
    null => l.alibi_ihr_wart(s.vorrat.orte[r.ort!].wo),
  };
}

/// Nach jeder Runde: was es war und wie es steht.
class Punkteblatt extends StatelessWidget {
  const Punkteblatt(this.spiel, {super.key, required this.onVerschicken});
  final Alibispiel spiel;
  final VoidCallback onVerschicken;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = spiel, r = s.r, breit = MRahmen.doppelseite(context), f = MFarben.von(context);
    final text = MSchrift.von(context).text.copyWith(fontSize: breit ? 21 : 17, height: 1.25);
    final war = wasEsWar(l, s);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(war, style: text.copyWith(color: f.akzentHell, fontWeight: FontWeight.w700)),
        const SizedBox(height: MMass.s12),
        Punkteschienen(
          leute: [
            for (final (i, t) in s.leute.indexed)
              (
                look: t.look,
                name: t.name,
                punkte: t.punkte,
                dazu: t.dazu.last,
                zusatz: i != r.falsch
                    ? null
                    : Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
                        decoration: BoxDecoration(color: MDruck.karteikarte, borderRadius: BorderRadius.circular(2)),
                        child: Text(l.alibi_schild, style: MDruckSchrift.text.copyWith(fontSize: 15, height: 1.25, color: MDruck.rot, fontWeight: FontWeight.w700)),
                      ),
              ),
          ],
          hoechstens: math.max(6, s.runden * Alibispiel.fuersEntkommen),
          schrift: text.copyWith(height: 1.2),
        ),
        const SizedBox(height: MMass.s12),
        Text(l.alibi_regel(Alibispiel.fuerTreffer, Alibispiel.fuersEntkommen), style: text.copyWith(fontSize: breit ? 18 : 15.5)),
        if (r.motiv != null)
          Padding(
            padding: const EdgeInsets.only(top: MMass.s20),
            child: Column(
              children: [
                LayoutBuilder(builder: (context, box) => Zeichenblatt(breite: math.min(box.maxWidth, 380), striche: r.striche, farben: stiftfarben)),
                const SizedBox(height: MMass.s16),
                MKnopf(key: const ValueKey('alibi-verschicken'), text: l.alibi_karte_teilen, art: MKnopfArt.zweit, icon: Icons.ios_share_rounded, onPressed: onVerschicken),
              ],
            ),
          ),
      ],
    );
  }
}

/// Was beim falschen Alibi besonders war, für das Buch der Stammrunde.
Map<Glanz, List<int>> alibiglanz(List<Teilnehmer> rang) => {
  Glanz.spuernase: spitze(rang, (t) => t.treffer),
  Glanz.unschuld: spitze(rang, (t) => t.entkommen),
  Glanz.pech: spitze(rang, (t) => t.opfer),
};

/// Das Treppchen am Schluss und wofür jemand in Erinnerung bleibt.
class Ehrenblatt extends StatelessWidget {
  const Ehrenblatt(this.spiel, {super.key});
  final Alibispiel spiel;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), rang = spiel.rangfolge, titel = spiel.titel;
    final text = MSchrift.von(context).text.copyWith(fontSize: MRahmen.doppelseite(context) ? 21 : 17.5, height: 1.25);
    return Column(
      children: [
        LayoutBuilder(builder: (context, box) => Treppchen(rang: [for (final t in rang.take(3)) (t.look, t.name)], breite: math.min(box.maxWidth, 720))),
        const SizedBox(height: MMass.s20),
        for (final (i, t) in rang.indexed)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 34, child: Text('${i + 1}.', style: text)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.name, style: text.copyWith(fontWeight: FontWeight.w700)),
                      if (spiel.vorrat.titel[titel[t]] case final e?) Text('${e.name}: ${e.fuer}', style: text.copyWith(color: f.akzentHell, fontSize: text.fontSize! - 1.5)),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Text(l.kab_turnier_punkte(t.punkte), style: text),
              ],
            ),
          ),
      ],
    );
  }
}

/// Teilt den Schlussstand.
class ErgebnisTeilen extends StatelessWidget {
  const ErgebnisTeilen(this.spiel, {super.key});
  final Alibispiel spiel;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return MKnopf(
      text: l.alibi_teilen,
      art: MKnopfArt.zweit,
      icon: Icons.ios_share_rounded,
      onPressed: () => unawaited(gibWeiter(context, '${l.alibi_teilen_text([for (final t in spiel.rangfolge) '${t.name} ${t.punkte}'].join(', '))}\n${spielAdresse('/alibi')}')),
    );
  }
}

/// Die Frage auf ihrem Zettel, groß genug, dass sie über den Tisch zu lesen ist.
class _Fragezettel extends StatelessWidget {
  const _Fragezettel(this.karte, {required this.breit});
  final Fragekarte karte;
  final bool breit;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 220),
    child: Transform.rotate(
      key: ValueKey(karte.text),
      angle: -0.008,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: MDruck.karteikarte,
          borderRadius: BorderRadius.all(Radius.circular(3)),
          boxShadow: [BoxShadow(color: Color(0x66000000), blurRadius: 10, offset: Offset(0, 5))],
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(22, breit ? 34 : 22, 22, breit ? 34 : 22),
          child: Row(
            children: [
              Icon(switch (karte.art) { Kartenart.frage => Icons.help_rounded, Kartenart.mach => Icons.sign_language_rounded, Kartenart.drei => Icons.groups_rounded }, size: breit ? 46 : 34, color: MDruck.rot),
              SizedBox(width: breit ? 22 : 14),
              Expanded(child: Text(karte.text, style: MDruckSchrift.text.copyWith(fontSize: breit ? 32 : 23, height: 1.28, fontWeight: FontWeight.w600))),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Auf der breiten Doppelseite steht ein kurzer Inhalt in der Mitte der Höhe statt oben am Rand.
class _Mittig extends StatelessWidget {
  const _Mittig({this.kopf, required this.child});
  final Widget? kopf;
  final Widget child;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(minHeight: math.max(0, MediaQuery.sizeOf(context).height - 110)),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        kopf ?? const SizedBox.shrink(),
        // Auf schmaleren Bildschirmen reicht der Inhalt sonst unter den Knopf zum Schließen.
        Padding(padding: EdgeInsets.fromLTRB(0, kopf == null ? 0 : MMass.s16, MediaQuery.sizeOf(context).width < 1400 ? MMass.s24 : 0, kopf == null ? 0 : MMass.s16), child: child),
        const SizedBox.shrink(),
      ],
    ),
  );
}
