import 'package:flutter/material.dart';
import 'package:mordakte_core/runden.dart' show Wurf;

import '../../l10n/sprache.dart';
import '../../stil/mappe/abend2_bausteine.dart' show MGanzwortText;
import '../../stil/stil.dart';
import '../party_stil.dart';
import '../sitzung.dart';
import 'befragung.dart' show BefragungsKarte;
import 'einfluss_teile.dart' show AusgepacktListe, RandnotizAnsicht;
import 'ermittlungsbogen.dart' show ErmittlungsbogenKnopf;
import 'moment.dart' show EinflussDarstellung, MomentKopf, momentTexte;
import 'solo_gespraeche.dart';

/// Öffnet das Notizbuch als eigene Seite über dem Abend.
Future<void> zeigeNotizbuch(BuildContext context, PartySitzung s) => showDialog<void>(
      context: context,
      useSafeArea: false,
      builder: (_) => NotizbuchSeite(sitzung: s),
    );

/// Das Notizbuch: die Antworten aus den Befragungen und die gehörten Gespräche, die Funde je
/// Entscheidung und das Würfelprotokoll. Ein Tipp auf ein Gesicht zeigt nur, was diese Person sagt
/// oder wo ihr Name fällt; das Buch deutet nichts, es sucht nur im Wortlaut.
class NotizbuchSeite extends StatefulWidget {
  const NotizbuchSeite({super.key, required this.sitzung});

  final PartySitzung sitzung;

  @override
  State<NotizbuchSeite> createState() => _NotizbuchSeiteState();
}

/// Ein Eintrag: wer ihn sagt, sein Wortlaut zum Suchen und wie er aussieht.
typedef _Eintrag = ({String? wer, String text, Widget bild});

/// Einträge unter einer Zwischenüberschrift.
typedef _Gruppe = ({String? titel, List<_Eintrag> eintraege});

class _NotizbuchSeiteState extends State<NotizbuchSeite> {
  String? _person;
  int? _reiter;

  PartySitzung get _s => widget.sitzung;

  /// Fällt der Name von [person] in [text], auch im Genitiv („Ahmets“)?
  bool _nennt(String text, String person) => RegExp('(?<!\\p{L})${RegExp.escape(_s.figurName(person))}(?:s|’|\')?(?!\\p{L})', unicode: true).hasMatch(text);

  bool _betrifft(_Eintrag e, String person) => e.wer == person || _nennt(e.text, person);

  List<_Gruppe> _aussagen() {
    final s = _s;
    return [
      // Modell befragung (A-051): die Antworten, die die App auf die Fragen des Detektivs gab.
      if (s.befragungsNotizen.isNotEmpty)
        (
          titel: s.ui('ui.befragung.notizen'),
          eintraege: [
            for (final k in s.befragungsNotizen)
              (wer: k.rolle, text: [k.thema, ...k.fragen, for (final z in k.antwortKarten ?? const <List<String>>[]) ...z].join('\n'), bild: BefragungsKarte(sitzung: s, karte: k)),
          ],
        ),
      // E-044: was der Erzähler zum Rundenstart für unbesetzte Gäste sprach, wortgleich.
      if (s.erzaehlerNotizen.isNotEmpty)
        (
          titel: s.ui('ui.befragung.erzaehler_notizen'),
          eintraege: [for (final k in s.erzaehlerNotizen) (wer: null, text: s.text(k), bild: _Zitat(key: ValueKey('erzaehlt-$k'), s.text(k)))],
        ),
      if (s.soloNotizen.isNotEmpty)
        (
          titel: s.ui('ui.solo.notizen'),
          eintraege: [for (final g in s.soloNotizen) (wer: g.rolle, text: '${g.thema}\n${g.text}', bild: BotSprechblase(sitzung: s, gespraech: g))],
        ),
    ];
  }

  List<_Gruppe> _funde(BuildContext context) {
    final s = _s;
    var nr = 0;
    final lage = s.einflussLage;
    return [
      for (final f in s.funde.entries)
        (
          titel: s.spiel.ermittlung.entscheidung(f.key).frage,
          eintraege: [for (final a in f.value) (wer: null, text: a.text, bild: _Fund(nr: ++nr, text: a.text))],
        ),
      if (lage != null) ...[
        // „Dein Moment“: ausgepackte Fakten (§3.6), sie zählen wie ein Fund.
        if (AusgepacktListe.eintraege(lage.folgen, s.spiel.ermittlung) case final aus when aus.isNotEmpty)
          (
            titel: null,
            eintraege: [
              (
                wer: _person != null && aus.any((e) => e.figur == _person) ? _person : null,
                text: [for (final e in aus) e.text].join('\n'),
                bild: AusgepacktListe(folgen: lage.folgen, ermittlung: s.spiel.ermittlung, darstellung: EinflussDarstellung.sitzung(s)),
              ),
            ],
          ),
        // „Dein Moment“: gezeigte Randnotizen (Auspacken, Zusatzfunde, Nachfragen).
        if (lage.randnotizen.isNotEmpty)
          (
            titel: null,
            eintraege: [
              (
                wer: null,
                text: '',
                bild: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    MomentKopf(momentTexte(context).einfluss_randnotiz),
                    for (final n in lage.randnotizen) RandnotizAnsicht(id: n, ermittlung: s.spiel.ermittlung, darstellung: EinflussDarstellung.sitzung(s)),
                  ],
                ),
              ),
            ],
          ),
      ],
    ];
  }

  Widget _wuerfe() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _Kopf(_s.ui('ui.zug.protokoll')),
          for (final w in _s.wuerfe)
            _Wurfzeile(wurf: w, gefragt: _s.selbstGefragt(w), wozu: _wozu(w.id), garantie: w.garantie ? _s.ui('ui.zug.garantie_kurz') : null),
        ],
      );

  /// Wofür gewürfelt wurde: die Frage der Runde, beim ersten Wurf der Auftakt.
  String? _wozu(String id) => id == 'auftakt' ? oberflaeche.verlauf_auftakt : _s.spiel.ermittlung.entscheidungen.where((e) => e.id == id).firstOrNull?.frage;

  /// Alles aus [gruppen], was zur gewählten Person gehört.
  Widget _liste(List<_Gruppe> gruppen) {
    final p = _person;
    final passend = [
      for (final g in gruppen)
        if ((p == null ? g.eintraege : [for (final e in g.eintraege) if (_betrifft(e, p)) e]) case final e when e.isNotEmpty) (titel: g.titel, eintraege: e),
    ];
    if (passend.isEmpty) {
      return Text(p == null ? _s.ui('ui.karte.notizbuch_leer') : oberflaeche.notizbuch_nichts(_s.figurName(p)), style: context.schrift.leise);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final g in passend) ...[
          if (g.titel case final t?) _Kopf(t),
          for (final e in g.eintraege) Padding(padding: const EdgeInsets.only(bottom: MMass.s12), child: e.bild),
          const SizedBox(height: MMass.s12),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: _s,
        builder: (context, _) {
          final s = _s;
          final l = oberflaeche;
          final aussagen = _aussagen(), funde = _funde(context);
          final leer = aussagen.isEmpty && funde.isEmpty && s.wuerfe.isEmpty;
          final alle = [for (final g in [...aussagen, ...funde]) ...g.eintraege];
          final leute = <String>{
            ...s.kernverdaechtige,
            for (final e in alle) ?e.wer,
          };
          final gesichter = leer
              ? null
              : _Gesichter(
                  sitzung: s,
                  leute: [
                    for (final p in leute)
                      if (alle.where((e) => _betrifft(e, p)).length case final n when n > 0 || s.kernverdaechtige.contains(p)) (id: p, zahl: n),
                  ],
                  gewaehlt: _person,
                  onWahl: (p) => setState(() => _person = p),
                );
          final teile = [
            if (aussagen.isNotEmpty || funde.isEmpty && s.wuerfe.isEmpty) (l.notizbuch_aussagen, () => _liste(aussagen)),
            if (funde.isNotEmpty) (l.notizbuch_funde, () => _liste(funde)),
            if (s.wuerfe.isNotEmpty) (l.notizbuch_wuerfe, _wuerfe),
          ];
          final reiter = (_reiter ?? 0).clamp(0, teile.length - 1);
          return MKulisse(
            bild: 4,
            offen: 0.16,
            child: Scaffold(
              backgroundColor: context.farben.grund,
              body: MRahmen(
                titel: s.ui('ui.karte.notizbuch'),
                weit: true,
                linkeSpalte: gesichter,
                aktionen: [
                  ErmittlungsbogenKnopf(sitzung: s, art: MKnopfArt.zweit),
                  MKnopf(text: s.ui('ui.allgemein.zurueck'), icon: Icons.arrow_back_rounded, onPressed: () => Navigator.of(context).pop()),
                ],
                child: LayoutBuilder(
                  builder: (context, box) {
                    // Am großen Bildschirm liegen Aussagen und Funde nebeneinander, die Würfe unter den Funden.
                    if (box.maxWidth >= 820 && teile.length > 1) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: teile.first.$2()),
                          const SizedBox(width: MMass.s32),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [for (final t in teile.skip(1)) ...[t.$2(), const SizedBox(height: MMass.s16)]],
                            ),
                          ),
                        ],
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (teile.length > 1) ...[
                          MReiterleiste(reiter: [for (final t in teile) t.$1], gewaehlt: reiter, onWahl: (i) => setState(() => _reiter = i)),
                          const SizedBox(height: MMass.s20),
                        ],
                        teile[reiter].$2(),
                      ],
                    );
                  },
                ),
              ),
            ),
          );
        },
      );
}

/// Zwischenüberschrift im Notizbuch.
class _Kopf extends StatelessWidget {
  const _Kopf(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: MMass.s12),
        child: Semantics(header: true, child: MGanzwortText(text, style: context.schrift.zwischentitel.copyWith(fontSize: 21, color: context.farben.akzentHell))),
      );
}

/// Wer im Notizbuch vorkommt: ein Tipp auf ein Gesicht filtert, ein zweiter zeigt wieder alles.
/// Die Zahl sagt, wie viele Einträge es zu der Person gibt.
class _Gesichter extends StatelessWidget {
  const _Gesichter({required this.sitzung, required this.leute, required this.gewaehlt, required this.onWahl});

  final PartySitzung sitzung;
  final List<({String id, int zahl})> leute;
  final String? gewaehlt;
  final ValueChanged<String?> onWahl;

  @override
  Widget build(BuildContext context) {
    final f = context.farben;
    final t = context.schrift;
    Widget kopf(({String id, int zahl}) p) {
      final an = p.id == gewaehlt;
      final farbe = sitzung.figurFarbe(p.id);
      final name = sitzung.figurName(p.id);
      return Semantics(
        key: ValueKey('notiz-person-${p.id}'),
        button: true,
        selected: an,
        label: '$name, ${p.zahl}',
        excludeSemantics: true,
        child: MTipp(
          onTap: () => onWahl(an ? null : p.id),
          child: AnimatedOpacity(
            duration: MBewegung.schnell(context),
            opacity: gewaehlt == null || an ? 1 : 0.5,
            child: SizedBox(
              width: 84,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(border: Border.all(color: an ? f.signal : Colors.transparent, width: 3)),
                        child: MPortrait(look: sitzung.figurAussehen(p.id), groesse: 70, akzent: farbe),
                      ),
                      Positioned(
                        right: -8,
                        top: -6,
                        child: DecoratedBox(
                          decoration: ShapeDecoration(color: p.zahl == 0 ? f.flaecheHoch : f.akzent, shape: const MSchraege(links: true, schraege: 5)),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(10, 2, 10, 2),
                            child: MediaQuery.withNoTextScaling(
                              child: Text('${p.zahl}', style: t.zwischentitel.copyWith(fontSize: 15, height: 1.1, color: p.zahl == 0 ? f.papierLeise : f.akzentAuf)),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  FittedBox(fit: BoxFit.scaleDown, child: Text(name, style: t.leise.copyWith(color: an ? f.papier : null))),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final koepfe = [for (final p in leute) kopf(p)];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(oberflaeche.notizbuch_filter, style: t.leise),
        const SizedBox(height: MMass.s16),
        if (MRahmen.doppelseite(context))
          Wrap(spacing: MMass.s8, runSpacing: MMass.s16, children: koepfe)
        else
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            padding: const EdgeInsets.only(top: 6),
            child: Row(children: [for (final k in koepfe) Padding(padding: const EdgeInsets.only(right: MMass.s8), child: k)]),
          ),
      ],
    );
  }
}

/// Ein Fund mit seiner Nummer in großen Ziffern.
class _Fund extends StatelessWidget {
  const _Fund({required this.nr, required this.text});

  final int nr;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: MediaQuery.withNoTextScaling(
              child: SizedBox(width: 46, child: Text('$nr'.padLeft(2, '0'), style: context.schrift.titel.copyWith(fontSize: 34, height: 1, color: context.farben.akzent))),
            ),
          ),
          Expanded(child: Padding(padding: const EdgeInsets.only(top: 3), child: Text(text, style: context.schrift.text))),
        ],
      );
}

/// Was der Erzähler sagte.
class _Zitat extends StatelessWidget {
  const _Zitat(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(border: Border(left: BorderSide(color: context.farben.akzent, width: 3))),
        child: Padding(padding: const EdgeInsets.only(left: MMass.s16), child: Text(text, style: context.schrift.kursiv)),
      );
}

/// Ein Wurf: die Summe groß, daneben wie er ausging und wofür, rechts die beiden Würfel.
class _Wurfzeile extends StatelessWidget {
  const _Wurfzeile({required this.wurf, required this.gefragt, required this.wozu, required this.garantie});

  final Wurf wurf;

  /// Von Hand, und zwar im Gespräch.
  final bool gefragt;
  final String? wozu, garantie;

  @override
  Widget build(BuildContext context) {
    final w = wurf, t = context.schrift, gross = MediaQuery.textScalerOf(context).scale(1) >= 1.5;
    final mod = w.mod == 0 ? null : '${w.mod > 0 ? '+' : '−'} ${w.mod.abs()}';
    final wuerfel = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        MWuerfel(lage: WuerfelLage.liegt(w.a, drall: 0.3), groesse: 25),
        MWuerfel(lage: WuerfelLage.liegt(w.b, drall: -0.45), groesse: 25),
        if (mod != null) Text(mod, style: t.marke),
      ],
    );
    return Semantics(
      container: true,
      label: w.vonHand ? null : '${w.a} + ${w.b}${mod == null ? '' : ' $mod'} = ${w.summe}',
      child: Padding(
        padding: const EdgeInsets.only(bottom: MMass.s16),
        child: Row(
          children: [
            SizedBox(width: gross ? 72 : 52, child: ExcludeSemantics(
                child: w.vonHand
                    // Selbst nachgesehen statt gewürfelt: keine Augen, keine Summe.
                    ? Align(alignment: Alignment.centerLeft, child: Icon(gefragt ? Icons.forum_rounded : Icons.pan_tool_alt_rounded, size: 34, color: context.farben.akzent))
                    : Text('${w.summe}', style: t.titel.copyWith(fontSize: 38, height: 1, color: context.farben.akzent)),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text([w.stufe.wort, if (w.vonHand) gefragt ? oberflaeche.befragen_protokoll : oberflaeche.selbst_protokoll, ?garantie].join(' · '), style: t.text),
                  if (wozu != null) Text(wozu!, style: t.leise),
                  if (gross && !w.vonHand) wuerfel,
                ],
              ),
            ),
            if (!gross && !w.vonHand) wuerfel,
          ],
        ),
      ),
    );
  }
}
