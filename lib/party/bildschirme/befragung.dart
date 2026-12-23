import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show Besetzung, TischPaarung;

import '../../l10n/sprache.dart';
import '../../stil/mappe/abend1_bausteine.dart';
import '../../stil/stil.dart';
import '../../ui/widgets/portrait.dart' show PortraitStimmung;
import '../aussage_stimme.dart';
import '../ersthinweis.dart';
import '../erzaehler_szene.dart';
import '../gespraechsbuehne.dart';
import '../party_stil.dart';
import '../personenkachel.dart';
import '../sitzung.dart';
import '../stand/befragung_stand.dart';

/// Solo im Modell befragung (A-051): Der Detektiv befragt drei bis fünf Bots,
/// die festen und ein bis zwei frei gewählte.
///
/// Nach der Titelkarte der Runde stehen alle als Standbilder zur Wahl. Ein Tipp
/// setzt die Person groß ins Bild ([VerhoerSzene]): erst das Thema und die
/// Fragen, nach dem Antippen einer Frage ihre Antwort. Darunter höchstens drei
/// Zeilen „Am Tisch aufgeschnappt“: nur wer mit wem worüber spricht, nie eine
/// Antwort. „Weiter“ erscheint erst, wenn die Runde durch ist.
class BefragungBildschirm extends StatefulWidget {
  const BefragungBildschirm({super.key, required this.sitzung});

  final PartySitzung sitzung;

  /// Höchstens so viele Paarungen „Am Tisch aufgeschnappt“.
  static const aufgeschnappt = 3;

  @override
  State<BefragungBildschirm> createState() => _BefragungBildschirmState();
}

class _BefragungBildschirmState extends State<BefragungBildschirm> {
  PartySitzung get s => widget.sitzung;

  late bool _beginn = !s.befragungen.any((k) => k.gefragt) && s.erzaehler.any(s.hatText);

  /// Wer gerade im Bild ist.
  String? _vor;

  String get _runde => s.ui('ui.allgemein.runde', {'nr': '${s.runde}'});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: s,
        builder: (context, _) {
          if (_beginn) return _erzaehler();
          final karte = s.befragungen.where((k) => k.id == _vor).firstOrNull;
          return karte == null ? _uebersicht(context) : _verhoer(karte);
        },
      );

  void _beginne() => setState(() => _beginn = false);

  Widget _erzaehler() => ErzaehlerSzene(
        sitzung: s,
        kennungen: s.erzaehler,
        kulisse: 1 + s.runde,
        figuren: (context, nr) => nr == 0 ? rundenTitel(context, s) : null,
        hinweis: const ErstHinweis(Ersthinweis.fragen, solo: true, rand: EdgeInsets.only(bottom: 16)),
        onEnde: _beginne,
        danach: [PartyKnopf(key: const ValueKey('solo-beginnen'), text: oberflaeche.einstimmung_weiter, icon: Icons.arrow_forward_rounded, onPressed: _beginne)],
      );

  Widget _verhoer(BefragungKarte k) {
    final weiter = [for (final n in s.befragungen) if (n.pflicht && !n.gefragt && n.id != k.id) n].firstOrNull;
    return VerhoerSzene(
      key: ValueKey('verhoer-${k.id}'),
      sitzung: s,
      karte: k,
      marke: '$_runde  ·  ${s.ui('ui.befragung.titel')}',
      onFrage: (f) => s.befragen(k.id, f),
      aktionen: [
        PartyKnopf(text: s.ui('ui.allgemein.zurueck'), haupt: false, icon: Icons.arrow_back_rounded, onPressed: () => setState(() => _vor = null)),
        if (k.gefragt)
          if (s.kannWeiter)
            PartyKnopf(text: s.ui('ui.runde.weiter'), onPressed: s.weiter)
          else if (weiter != null)
            PartyKnopf(text: s.spielerName(weiter.rolle), icon: Icons.arrow_forward_rounded, onPressed: () => setState(() => _vor = weiter.id)),
      ],
    );
  }

  Widget _uebersicht(BuildContext context) {
    final karten = s.befragungen;
    final offen = s.befragungenFrei;
    final frei = [for (final k in karten) if (!k.pflicht && (k.gefragt || (offen > 0 && k.waehlbar))) k];
    final fertig = s.befragungenFertig;
    Widget gitter(List<BefragungKarte> liste) => PersonenGitter(
          anzahl: liste.length,
          hoechstens: 6,
          bauen: (context, i, breite) {
            final k = liste[i];
            return Semantics(
              container: true,
              identifier: 'befragung-waehlen-${k.id}',
              child: PersonenKachel(
                key: ValueKey('wahl-${k.id}'),
                look: s.figurAussehen(k.rolle),
                farbe: s.figurFarbe(k.rolle),
                name: s.spielerName(k.rolle),
                dazu: k.thema,
                breite: breite,
                marke: s.ui(k.pflicht ? 'ui.befragung.pflicht' : 'ui.befragung.frei_titel'),
                erledigt: k.gefragt,
                erledigtText: s.ui('ui.befragung.erledigt'),
                onTap: () => setState(() => _vor = k.id),
              ),
            );
          },
        );
    return MKulisse(
      bild: 1 + s.runde,
      offen: 0.55,
      child: PartyRahmen(
        marke: _runde,
        titel: s.ui('ui.befragung.titel'),
        untertitel: s.ui(fertig ? 'ui.befragung.fertig' : 'ui.befragung.hinweis'),
        weit: true,
        aktionen: [if (s.kannWeiter) PartyKnopf(text: s.ui('ui.runde.weiter'), onPressed: s.weiter)],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Ohne freie Wahl in dieser Runde gibt es auch keinen Satz dazu.
            if (frei.isNotEmpty) ...[
              Text(s.ui(switch (offen) { 0 => 'ui.befragung.frei_fertig', 1 => 'ui.befragung.frei_eine', _ => 'ui.befragung.frei_zwei' }), style: context.schrift.text),
              const SizedBox(height: MMass.s12),
            ],
            gitter([for (final k in karten) if (k.pflicht) k, ...frei]),
            const SizedBox(height: MMass.s24),
            _aufgeschnappt(context),
          ],
        ),
      ),
    );
  }

  /// Höchstens drei Paarungen der Runde, nur Sprecher, Partner und Thema.
  Widget _aufgeschnappt(BuildContext context) {
    final zeilen = s.tisch(s.runde).take(BefragungBildschirm.aufgeschnappt).toList();
    if (zeilen.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(s.ui('ui.befragung.aufgeschnappt'), style: context.schrift.ueberschrift),
        const SizedBox(height: MMass.s8),
        MSpalten(spalten: 3, kinder: [for (final t in zeilen) TischZeile(sitzung: s, paarung: t)]),
      ],
    );
  }
}

/// Eine Befragung als Szene: die Person groß im Bild, unten das Thema und die Fragen als Knöpfe.
/// Nach der Frage steht ihre Antwort da, je Preisgabe ein eigenes Zitat.
class VerhoerSzene extends StatefulWidget {
  const VerhoerSzene({super.key, required this.sitzung, required this.karte, required this.marke, required this.onFrage, required this.aktionen});

  final PartySitzung sitzung;
  final BefragungKarte karte;
  final String marke;
  final void Function(int frage) onFrage;
  final List<Widget> aktionen;

  @override
  State<VerhoerSzene> createState() => _VerhoerSzeneState();
}

class _VerhoerSzeneState extends State<VerhoerSzene> {
  bool _spricht = false;

  /// Hier gefragt: Nur dann spricht die Antwort von selbst.
  bool _frisch = false;

  @override
  Widget build(BuildContext context) {
    final s = widget.sitzung, k = widget.karte;
    final antwort = k.antwortKarten;
    final breit = MRahmen.doppelseite(context);
    return PartySzene(
      kulisse: 1 + (s.runde + k.id.hashCode) % 4,
      offen: 0.8,
      marke: widget.marke,
      titel: k.thema,
      aktionen: widget.aktionen,
      figuren: Gespraechsbuehne(
        sprecher: s.figurAussehen(k.rolle),
        farbe: s.figurFarbe(k.rolle),
        partner: breit ? s.figurAussehen(Besetzung.detektiv) : null,
        stimmung: antwort == null ? PortraitStimmung.misstrauisch : stimmungZu(antwort.expand((z) => z).join(' ')),
        spricht: _spricht,
      ),
      text: Semantics(
        container: true,
        identifier: 'befragung-${k.id}',
        child: Column(
          key: ValueKey(k.id),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(child: Align(alignment: Alignment.centerLeft, child: Bauchbinde(name: s.spielerName(k.rolle), farbe: s.figurFarbe(k.rolle), dazu: s.figurTitel(k.rolle)))),
                if (k.antwort case final a?)
                  AussageStimme(
                    sitzung: s,
                    kennung: k.id,
                    text: a.join(' '),
                    vonSelbst: _frisch ? 0 : null,
                    onSpricht: (an) {
                      if (mounted) setState(() => _spricht = an);
                    },
                  ),
              ],
            ),
            const SizedBox(height: MMass.s12),
            if (!k.gefragt && k.waehlbar)
              for (var i = 0; i < k.fragen.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: MMass.s8),
                  // Eigener Knoten, damit die Kennung nicht in der Karte aufgeht (Browserproben).
                  child: Semantics(
                    container: true,
                    identifier: 'befragung-frage-${k.id}-$i',
                    child: Antwortbalken(
                      text: k.fragen[i],
                      onTap: () {
                        setState(() => _frisch = true);
                        widget.onFrage(i);
                      },
                    ),
                  ),
                )
            else if (k.gefragt) ...[
              Text(k.fragen[k.frage!], style: context.schrift.leise.copyWith(fontSize: breit ? 18 : 16)),
              const SizedBox(height: MMass.s8),
              if (antwort != null && antwort.isEmpty) Text(s.ui('ui.befragung.nichts'), style: MRohSchrift.erzaehler),
              for (final z in antwort ?? const <List<String>>[]) AussageKarte(z, gross: true),
            ] else
              Text(s.ui('ui.befragung.vergeben'), style: context.schrift.leise),
          ],
        ),
      ),
    );
  }
}

/// Die Befragungskarten der Runde: erst die festen, dann – solange die Runde
/// freie Wahlen hat – die frei gewählten. Wer noch zur Wahl steht, steht als
/// schmale Zeile da (Name und Thema); ein Tipp klappt die Fragen auf. Sind alle
/// freien Wahlen getroffen, fallen die übrigen weg: Am Ende stehen drei bis fünf
/// Karten da. [onFrage] stellt eine Frage; ohne sie (Druckspiel) sind die Karten
/// nur zum Lesen. [aktionen] baut zusätzliche Knöpfe je Karte (am Tisch:
/// „Antwort zeigen“, „Beantwortet“).
class BefragungsListe extends StatefulWidget {
  const BefragungsListe({super.key, required this.sitzung, this.onFrage, this.aktionen});

  final PartySitzung sitzung;
  final void Function(String id, int frage)? onFrage;
  final List<Widget> Function(BefragungKarte karte)? aktionen;

  @override
  State<BefragungsListe> createState() => _BefragungsListeState();
}

class _BefragungsListeState extends State<BefragungsListe> {
  /// Freie Befragung, deren Fragen gerade aufgeklappt sind (noch ohne Frage).
  String? _auf;

  /// Zuletzt gefragt: Nur diese Antwort spricht von selbst, ältere auf Knopfdruck.
  String? _frisch;

  @override
  Widget build(BuildContext context) {
    final s = widget.sitzung;
    final karten = s.befragungen;
    final pflicht = [for (final k in karten) if (k.pflicht) k];
    final frei = [for (final k in karten) if (!k.pflicht) k];
    final gewaehlt = [for (final k in frei) if (k.gefragt) k];
    final offen = s.befragungenFrei;
    final wahlen = offen + gewaehlt.length;
    // Zur Wahl steht nur, wer noch wählbar ist, solange freie Wahlen offen sind.
    final zurWahl = offen > 0 ? [for (final k in frei) if (!k.gefragt && k.waehlbar) k] : const <BefragungKarte>[];
    final onFrage = widget.onFrage;
    Widget karte(BefragungKarte k, int nr) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: BefragungsKarte(
            sitzung: s,
            karte: k,
            nr: nr,
            onFrage: onFrage == null
                ? null
                : (f) {
                    if (_auf == k.id) _auf = null;
                    _frisch = k.id;
                    onFrage(k.id, f);
                  },
            aktionen: widget.aktionen?.call(k) ?? const [],
            hoeren: k.antwort == null || onFrage == null ? null : AussageStimme(sitzung: s, kennung: k.id, text: k.antwort!.join(' '), vonSelbst: k.id == _frisch ? 0 : null),
          ),
        );
    final auf = zurWahl.indexWhere((k) => k.id == _auf);
    Widget zeile(int i) => _WahlZeile(sitzung: s, karte: zurWahl[i], nr: i, onTap: () => setState(() => _auf = zurWahl[i].id));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MSpalten(kinder: [for (var i = 0; i < pflicht.length; i++) karte(pflicht[i], i)]),
        // Ohne freie Wahl in dieser Runde gibt es auch keinen Abschnitt dafür.
        if (wahlen > 0) ...[
          const SizedBox(height: 10),
          Text(s.ui('ui.befragung.frei_titel').toUpperCase(), style: context.schrift.marke),
          const SizedBox(height: 4),
          Text(
            s.ui(switch (offen) { 0 => 'ui.befragung.frei_fertig', 1 => 'ui.befragung.frei_eine', _ => 'ui.befragung.frei_zwei' }),
            style: Keller.text,
          ),
          const SizedBox(height: 12),
          MSpalten(kinder: [for (var i = 0; i < gewaehlt.length; i++) karte(gewaehlt[i], pflicht.length + i)]),
          // Die aufgeschlagene Karte liegt über die ganze Breite, die übrigen Zeilen davor und danach.
          MSpalten(kinder: [for (var i = 0; i < (auf < 0 ? zurWahl.length : auf); i++) zeile(i)]),
          if (auf >= 0) ...[
            karte(zurWahl[auf], pflicht.length + gewaehlt.length + auf),
            MSpalten(kinder: [for (var i = auf + 1; i < zurWahl.length; i++) zeile(i)]),
          ],
        ],
      ],
    );
  }
}

/// Eine freie Befragung, die noch zur Wahl steht: schmale Karteikarte mit
/// Fotoabzug, Name und Thema. Ein Tipp klappt sie zur vollen Karte auf.
class _WahlZeile extends StatelessWidget {
  const _WahlZeile({required this.sitzung, required this.karte, required this.nr, required this.onTap});

  final PartySitzung sitzung;
  final BefragungKarte karte;
  final int nr;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = sitzung;
    final k = karte;
    return Padding(
      key: ValueKey('wahl-${k.id}'),
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        container: true,
        button: true,
        identifier: 'befragung-waehlen-${k.id}',
        child: MBlatt(
          art: PapierArt.karteikarte,
          kopfLinie: 7,
          linien: false,
          randFarbe: s.figurFarbe(k.rolle),
          neigung: nr.isEven ? 0.003 : -0.003,
          samen: 90 + nr,
          padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
          onTap: onTap,
          child: Row(
            children: [
              MFotoabzug(look: s.figurAussehen(k.rolle), groesse: 40, neigung: nr.isEven ? 0.04 : -0.05, akzent: s.figurFarbe(k.rolle)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    MGanzeWorte(s.spielerName(k.rolle), stil: MPapierSchrift.ueberschrift.copyWith(fontSize: 18)),
                    MGanzeWorte(k.thema, stil: MPapierSchrift.maschine.copyWith(fontSize: 14)),
                  ],
                ),
              ),
              const Icon(Icons.expand_more_rounded, size: 22, color: MRoh.tinteLeise),
            ],
          ),
        ),
      ),
    );
  }
}

/// Eine Befragungskarte (A-051): Fotoabzug und Name der befragten Person, das
/// Thema und die Fragen. Vor der Frage ist jede Frage ein Knopf; danach steht
/// die gestellte Frage abgehakt da und – nur wenn die App die Rolle spricht –
/// die Antwort in Stichpunkten. Ohne [onFrage] (Notizbuch) ist die Karte nur
/// zum Lesen. Eine freie Befragung, die nicht mehr wählbar ist, zeigt nur Name
/// und Thema.
class BefragungsKarte extends StatelessWidget {
  const BefragungsKarte({super.key, required this.sitzung, required this.karte, this.nr = 0, this.onFrage, this.aktionen = const [], this.hoeren});

  final PartySitzung sitzung;
  final BefragungKarte karte;
  final int nr;
  final void Function(int frage)? onFrage;
  final List<Widget> aktionen;

  /// Hörknopf neben der Antwort; nur dort, wo auch gefragt wird.
  final Widget? hoeren;

  @override
  Widget build(BuildContext context) {
    final s = sitzung;
    final k = karte;
    final farbe = s.figurFarbe(k.rolle);
    final offen = onFrage != null && k.waehlbar && !k.gefragt;
    final foto = MFotoabzug(look: s.figurAussehen(k.rolle), groesse: 52, neigung: nr.isEven ? -0.05 : 0.04, akzent: farbe);
    final kopf = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        MGanzeWorte(s.spielerName(k.rolle), stil: MPapierSchrift.ueberschrift.copyWith(fontSize: 20)),
        if (k.pflicht) Text(s.ui('ui.befragung.pflicht').toUpperCase(), style: MPapierSchrift.marke),
      ],
    );
    return Semantics(
      container: true,
      identifier: 'befragung-${k.id}',
      child: MBlatt(
        key: ValueKey(k.id),
        art: PapierArt.karteikarte,
        kopfLinie: 7,
        linien: false,
        randFarbe: farbe,
        neigung: nr.isEven ? -0.003 : 0.003,
        samen: 50 + nr,
        stempel: k.erledigt ? s.ui('ui.befragung.erledigt') : null,
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: LayoutBuilder(
          builder: (context, box) {
            // Schmal oder mit großer Schrift steht der Name unter dem Abzug.
            final person = [
              schmalFuerSchrift(context, box.maxWidth)
                  ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [foto, const SizedBox(height: 8), kopf])
                  : Row(children: [foto, const SizedBox(width: 14), Expanded(child: kopf)]),
              const SizedBox(height: 10),
              Text(s.ui('ui.befragung.thema'), style: MPapierSchrift.leise),
              MGanzeWorte(k.thema, stil: MPapierSchrift.maschine),
            ];
            final gespraech = [
              if (!k.waehlbar && !k.gefragt)
                Text(s.ui('ui.befragung.vergeben'), style: MPapierSchrift.leise)
              else ...[
                Text(s.ui('ui.befragung.fragen'), style: MPapierSchrift.leise),
                const SizedBox(height: 4),
                for (var i = 0; i < k.fragen.length; i++)
                  offen
                      ? Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          // Eigener Knoten, damit die Kennung nicht in der Karte aufgeht (Browserproben).
                          child: Semantics(
                            container: true,
                            identifier: 'befragung-frage-${k.id}-$i',
                            child: MKnopf(text: k.fragen[i], art: MKnopfArt.zweit, breit: true, onPressed: () => onFrage!(i)),
                          ),
                        )
                      : _gestellt(k.fragen[i], i == k.frage),
                if (k.antwortKarten case final karten?) ...[
                  const SizedBox(height: 8),
                  Row(children: [Expanded(child: Text(s.ui('ui.befragung.antwort'), style: MPapierSchrift.leise)), ?hoeren]),
                  const SizedBox(height: 4),
                  if (karten.isEmpty) Text(s.ui('ui.befragung.nichts'), style: MPapierSchrift.kursiv),
                  // Je Preisgabe ein Zitat (R17, E-044): So gehören Sätze wie „an ihm vorbei“ sichtbar zu ihrer Karte.
                  for (final z in karten) AussageKarte(z),
                ],
              ],
              if (aktionen.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(spacing: 10, runSpacing: 8, children: aktionen),
              ],
            ];
            // Allein auf der ganzen Breite (PC): links die Person, rechts ihre Fragen.
            final breit = box.maxWidth >= 700;
            return Flex(
              direction: breit ? Axis.horizontal : Axis.vertical,
              crossAxisAlignment: breit ? CrossAxisAlignment.start : CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(width: breit ? 240 : null, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: person)),
                SizedBox(width: breit ? MMass.s24 : null, height: breit ? null : 10),
                Flexible(
                  flex: breit ? 1 : 0,
                  fit: breit ? FlexFit.tight : FlexFit.loose,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: gespraech),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// Eine Frage nach der Befragung: die gestellte abgehakt, die übrigen leise.
  Widget _gestellt(String frage, bool gestellt) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 3, right: 8),
              child: Icon(gestellt ? Icons.check_rounded : Icons.remove_rounded, size: 16, color: gestellt ? MRoh.stempelRot : MRoh.tinteLeise),
            ),
            Expanded(child: Text(frage, style: gestellt ? MPapierSchrift.text : MPapierSchrift.leise)),
          ],
        ),
      );
}

/// Eine Karte der Antwort zu Protokoll: ihre Stichpunkte kursiv, links eine
/// gemeinsame Tintenlinie wie ein Zitat. Jede Karte ist ein eigenes Zitat.
class AussageKarte extends StatelessWidget {
  const AussageKarte(this.zeilen, {super.key, this.gross = false});

  final List<String> zeilen;

  /// Als Untertitel einer Szene statt auf einer Karte.
  final bool gross;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: DecoratedBox(
          decoration: BoxDecoration(border: Border(left: BorderSide(color: context.farben.akzent.withValues(alpha: 0.8), width: 3))),
          child: Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (i, z) in zeilen.indexed) Padding(
                  padding: EdgeInsets.only(top: i == 0 ? 0 : 3),
                  child: Text(z, style: gross ? MPapierSchrift.kursiv.copyWith(fontSize: MRahmen.doppelseite(context) ? 25 : 19, height: 1.34) : MPapierSchrift.kursiv),
                ),
              ],
            ),
          ),
        ),
      );
}

/// Eine Paarung am Tisch: wer mit wem spricht, darunter das Thema. Nie Stichpunkte oder Antworten.
class TischZeile extends StatelessWidget {
  const TischZeile({super.key, required this.sitzung, required this.paarung});

  final PartySitzung sitzung;
  final TischPaarung paarung;

  @override
  Widget build(BuildContext context) {
    final s = sitzung;
    final t = paarung;
    return Padding(
      key: ValueKey('tisch-${t.id}'),
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          MGanzeWorte(s.ui('ui.runde.paarung', {'sprecher': s.spielerName(t.rolle), 'partner': s.personAmTisch(t.partner)}),
              stil: MPapierSchrift.ueberschrift.copyWith(fontSize: 16)),
          MGanzeWorte(t.thema, stil: MPapierSchrift.maschine.copyWith(fontSize: 14)),
        ],
      ),
    );
  }
}
