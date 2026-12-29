import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte_core/runden.dart';
import 'package:provider/provider.dart';

import '../app/router.dart';
import '../detektei/akten.dart';
import '../detektei/dienstausweis.dart' show detektivAussehen;
import '../detektei/schreibtisch.dart' show TintenBalken;
import '../detektei/urkunde.dart';
import '../karten/katalog_laden.dart';
import '../karten/widgets/karten_ansicht.dart';
import '../karten/widgets/karten_blatt.dart';
import '../karten/widgets/karten_schau.dart' show kartenFigurName;
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../meta/progression.dart';
import '../stammrunde/melden.dart';
import '../stil/stil.dart';
import '../ui/icons.dart';
import '../ui/widgets/meters.dart' show RankBadge;
import 'abend_halter.dart';
import 'abend_speicher.dart';
import 'nachspiel_blatt.dart';
import 'online/nacht_seite.dart';

/// Belohnung nach dem Abend (Route `/abend/belohnung`): bucht den Abend im
/// [MetaStore] (genau einmal, Schlüssel ist die Abendkennung) und zeigt ihn wie
/// das Ende eines Films: die eigene Figur mit zwei anderen vom Tisch groß im Raum, darüber das Ende
/// des Abends, die Erfahrung und, bei einer Beförderung, der neue Rang. Dann gleiten die Karten
/// verdeckt herein; ein Tipp dreht eine um, der nächste zeigt sie groß. Nach einer richtigen Anklage
/// folgt das Nachspiel ([AbendNachspiel]). Mit „Bewegung reduzieren“ liegen alle Karten offen.
class BelohnungSeite extends StatefulWidget {
  const BelohnungSeite({super.key});

  @override
  State<BelohnungSeite> createState() => _BelohnungSeiteState();
}

class _BelohnungSeiteState extends State<BelohnungSeite> {
  late final AbendHalter _halter = context.read<AbendHalter>();
  late final MetaStore _meta = context.read<MetaStore>();
  late final AbendAbschluss? _abschluss = _halter.abschluss;

  KartenKatalog? _katalog;
  Map<String, Map<String, KartenFigur>> _figuren = const {};
  AbendBelohnung? _belohnung;
  bool _fehler = false;
  final Set<int> _aufgedeckt = {};

  @override
  void initState() {
    super.initState();
    // Die Buchung meldet den MetaStore: nie während des Aufbaus der Seite.
    scheduleMicrotask(_buchen);
  }

  Future<void> _buchen() async {
    final a = _abschluss;
    if (a == null) {
      if (mounted) context.go(Routes.start);
      return;
    }
    if (mounted && _fehler) setState(() => _fehler = false);
    try {
      final katalog = await kartenBereit(_meta);
      final figuren = await ladeAlleKartenFiguren(katalog);
      final akten = await AktenKatalog.laden();
      final b = _meta.verbucheAbend(
        abendId: a.abendId,
        ergebnis: a.ergebnis,
        katalog: katalog,
        punkte: a.punkte,
        umstand: a.umstand,
        alleAkten: {for (final akte in akten) akte.id},
      );
      if (!a.umstand.solo) meldeHeutige(_meta, spiel: 'krimi', geschafft: a.ergebnis.anklageRichtig, jeder: a.umstand.online, kennung: a.abendId);
      // Gebucht: Der abgelegte Abend hat seinen Zweck erfüllt.
      unawaited(AbendSpeicher.loeschen());
      if (!mounted) return;
      setState(() {
        _katalog = katalog;
        _figuren = figuren;
        _belohnung = b;
      });
      Klang.instanz.stich('stich_karte', laut: 0.8);
    } catch (e, st) {
      debugPrint('ABEND belohnung fehler $e\n$st');
      if (mounted) setState(() => _fehler = true);
    }
  }

  void _zurDetektei() {
    _halter.abschlussErledigt();
    context.go(Routes.start);
  }

  @override
  Widget build(BuildContext context) => MZurueck(onZurueck: _zurDetektei, child: _seite(context));

  Widget _seite(BuildContext context) {
    final l = L.of(context);
    final a = _abschluss;
    return AkteThema(
      akte: a?.ergebnis.akte ?? '',
      child: Builder(
        builder: (context) {
          final b = _belohnung;
          final ende = a?.endeName ?? '';
          return MKulisse(
            bild: 4,
            offen: 0.6,
            child: Scaffold(
              backgroundColor: MFarben.von(context).grund,
              body: NachtSeite(
                marke: l.abend_belohnung_marke,
                titel: l.abend_belohnung_titel,
                untertitel: ende.isEmpty ? null : ende,
                figur: _tisch(),
                // Am PC gehört die Breite den Karten und dem Nachspiel; die eigene Figur steht links.
                figurAmPc: false,
                hoehe: 0.36,
                linkeSpalte: b != null && !_fehler ? _linkeSpalte(context, b) : null,
                aktionen: [MKnopf(text: l.abend_belohnung_detektei, icon: Icons.home_rounded, onPressed: _zurDetektei)],
                child: _inhalt(context),
              ),
            ),
          );
        },
      ),
    );
  }

  /// Die Erfahrung, am PC darunter der ganze Tisch, soweit über dem Knopf noch Platz ist.
  Widget _linkeSpalte(BuildContext context, AbendBelohnung b) {
    final erfahrung = _Erfahrung(belohnung: b);
    if (!MRahmen.doppelseite(context)) return erfahrung;
    final frei = MediaQuery.sizeOf(context).height - (b.rangAufstieg ? 660 : 520) * MediaQuery.textScalerOf(context).scale(1);
    final tisch = _tisch();
    if (tisch == null || frei < 150) return erfahrung;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        erfahrung,
        const SizedBox(height: MMass.s16),
        SizedBox(height: frei.clamp(150.0, 380.0), child: BuestenAuslauf(child: tisch)),
      ],
    );
  }

  /// Vorn die eigene Rolle (oder der eigene Detektiv), dahinter zwei andere vom Tisch.
  Widget? _tisch() {
    final e = _abschluss?.ergebnis;
    if (e == null || _katalog == null) return null;
    final figuren = _figuren[e.akte] ?? const <String, KartenFigur>{};
    final ich = figuren[e.rolle]?.look ?? detektivAussehen(_meta);
    final andere = [for (final id in {...e.tischFiguren, ...figuren.keys}) if (id != e.rolle) ?figuren[id]?.look];
    return Buesten([ich, ...andere.take(2)], tiefe: true);
  }

  Widget _inhalt(BuildContext context) {
    final l = L.of(context);
    final t = MSchrift.von(context);
    final b = _belohnung;
    if (_fehler) {
      return MBlatt(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.abend_belohnung_fehler, style: MPapierSchrift.text),
            const SizedBox(height: MMass.s16),
            Align(
              alignment: Alignment.centerLeft,
              child: MKnopf(text: l.abend_nochmal, art: MKnopfArt.zweit, onPressed: _buchen),
            ),
          ],
        ),
      );
    }
    if (b == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: MMass.s32),
        child: Text(l.abend_belohnung_laedt, textAlign: TextAlign.center, style: t.leise),
      );
    }
    final katalog = _katalog!;
    final defs = [for (final id in b.karten) if (katalog[id] != null) katalog[id]!];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (b.schonVerbucht) ...[
          Text(l.abend_belohnung_bereits, style: t.leise),
          const SizedBox(height: MMass.s12),
        ],
        Text(l.abend_belohnung_karten, style: t.ueberschrift),
        const SizedBox(height: MMass.s4),
        if (defs.isEmpty)
          Text(l.abend_belohnung_keine, style: t.text)
        else if (MBewegung.ruhig(context))
          _KartenListe(defs: defs, neu: b.neu.toSet(), figuren: _figuren)
        else
          _KartenStapel(
            defs: defs,
            neu: b.neu.toSet(),
            figuren: _figuren,
            aufgedeckt: _aufgedeckt,
            onAufdecken: (i) {
              Klang.instanz.spiele('karte');
              setState(() => _aufgedeckt.add(i));
            },
            onAnsehen: (i) => _zeigeGross(defs, i),
            onAlle: () {
              for (var i = _aufgedeckt.length; i < defs.length; i++) {
                Klang.instanz.spiele('karte', laut: 0.8, nach: Duration(milliseconds: 90 * (i - _aufgedeckt.length)));
              }
              setState(() => _aufgedeckt.addAll([for (var i = 0; i < defs.length; i++) i]));
            },
          ),
        AbendNachspiel(ergebnis: _abschluss!.ergebnis),
        if (!_abschluss.umstand.solo) const Pokalzeile(spiel: 'krimi'),
        if (b.erfolge.isNotEmpty) ...[const SizedBox(height: MMass.s32), _NeueErfolge(erfolge: b.erfolge)],
      ],
    );
  }

  /// Eine aufgedeckte Karte groß; gewischt wird durch alle aufgedeckten.
  void _zeigeGross(List<KartenDef> defs, int nr) {
    final l = L.of(context);
    KartenEintrag eintrag(KartenDef d) {
      final figur = kartenFigurVon(_figuren, d);
      return KartenEintrag(def: d, figur: figur, figurName: kartenFigurName(l, d.figur, figur), anzahl: _meta.kartenAnzahl(d.id));
    }

    final folge = <String, KartenEintrag>{
      for (var i = 0; i < defs.length; i++)
        if (_aufgedeckt.contains(i) || i == nr) defs[i].id: eintrag(defs[i]),
    };
    zeigeKartenBlatt(context, def: defs[nr], anzahl: 1, folge: [...folge.values]);
  }
}

/// Die Erfolge des Abends als Urkunde, wie sie danach im Profil hängen.
class _NeueErfolge extends StatelessWidget {
  const _NeueErfolge({required this.erfolge});

  final List<String> erfolge;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return MBlatt(
      child: Column(
        key: const ValueKey('belohnung-erfolge'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MBlattKopf(zeile: l.abend_belohnung_erfolge),
          for (final (i, id) in erfolge.indexed) ...[
            if (i > 0) const Urkundenlinie(),
            Urkundenzeile(icon: GameIcons.achievement(id), titel: l.achievementName(id), text: l.achievementDesc(id)),
          ],
        ],
      ),
    );
  }
}

/// Karten ohne Bewegung: alle offen, mit Titel, Wirkung und Marke.
class _KartenListe extends StatelessWidget {
  const _KartenListe({required this.defs, required this.neu, required this.figuren});

  final List<KartenDef> defs;
  final Set<String> neu;
  final Map<String, Map<String, KartenFigur>> figuren;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < defs.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: MMass.s16),
            child: MBlatt(
              padding: const EdgeInsets.all(MMass.s12),
              child: LayoutBuilder(
                builder: (context, box) {
                  final d = defs[i];
                  final karte = KartenKarte(def: d, figur: kartenFigurVon(figuren, d), breite: 96);
                  final text = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(d.titel, style: MPapierSchrift.ueberschrift),
                      const SizedBox(height: MMass.s4),
                      Text(d.text, style: MPapierSchrift.text),
                      const SizedBox(height: MMass.s8),
                      Wrap(
                        spacing: MMass.s8,
                        runSpacing: MMass.s8,
                        children: [
                          if (neu.contains(d.id)) const NeuMarke() else MChip(l.abend_belohnung_doppelt, farbe: f.papierLeise),
                          MChip(KartenTexte.seltenheit(d.seltenheit), farbe: f.seltenheit(seltenheitStufe(d.seltenheit).index)),
                        ],
                      ),
                    ],
                  );
                  // Schmal oder mit großer Schrift liegt die Karte über dem Text; daneben
                  // bliebe dem Titel zu wenig Breite und er bräche mitten im Wort.
                  final skala = MediaQuery.textScalerOf(context).scale(1);
                  if (box.maxWidth - 96 - MMass.s16 < 200 * (skala < 1 ? 1 : skala)) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [Align(alignment: Alignment.centerLeft, child: karte), const SizedBox(height: MMass.s12), text],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [karte, const SizedBox(width: MMass.s16), Expanded(child: text)],
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}

/// Verdeckte Karten, die nacheinander hereingleiten; ein Tipp dreht eine um, der nächste zeigt sie groß.
class _KartenStapel extends StatefulWidget {
  const _KartenStapel({
    required this.defs,
    required this.neu,
    required this.figuren,
    required this.aufgedeckt,
    required this.onAufdecken,
    required this.onAnsehen,
    required this.onAlle,
  });

  final List<KartenDef> defs;
  final Set<String> neu;
  final Map<String, Map<String, KartenFigur>> figuren;
  final Set<int> aufgedeckt;
  final ValueChanged<int> onAufdecken;
  final ValueChanged<int> onAnsehen;
  final VoidCallback onAlle;

  @override
  State<_KartenStapel> createState() => _KartenStapelState();
}

class _KartenStapelState extends State<_KartenStapel> with SingleTickerProviderStateMixin {
  static const _versatz = 240;
  static const _dauer = 520;

  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: _dauer + _versatz * (widget.defs.length - 1)),
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final t = MSchrift.von(context);
    final f = MFarben.von(context);
    final n = widget.defs.length;
    final gesamt = _dauer + _versatz * (n - 1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.abend_belohnung_tipp, style: t.leise),
        const SizedBox(height: MMass.s16),
        LayoutBuilder(
          builder: (context, box) {
            const abstand = MMass.s12;
            // Auf der Doppelseite ist Platz für große Karten: Der Text darauf wird lesbar.
            final gross = MRahmen.doppelseite(context);
            final proReihe = gross || box.maxWidth < 560 ? 3 : 4;
            final breite = math.min(gross ? 236.0 : 190.0, (box.maxWidth - abstand * (math.min(n, proReihe) - 1)) / math.min(n, proReihe));
            return Wrap(
              spacing: abstand,
              runSpacing: MMass.s16,
              children: [
                for (var i = 0; i < n; i++)
                  _eintrag(context, i, breite, Interval(i * _versatz / gesamt, (i * _versatz + _dauer) / gesamt, curve: Curves.easeOutCubic), f, l),
              ],
            );
          },
        ),
        const SizedBox(height: MMass.s12),
        if (widget.aufgedeckt.length < n)
          Align(
            alignment: Alignment.centerLeft,
            child: MKnopf(text: l.abend_belohnung_alle, art: MKnopfArt.leise, icon: Icons.flip_rounded, onPressed: widget.onAlle),
          ),
      ],
    );
  }

  Widget _eintrag(BuildContext context, int i, double breite, Interval kurve, MFarben f, L l) {
    final d = widget.defs[i];
    final vorn = widget.aufgedeckt.contains(i);
    final anim = CurvedAnimation(parent: _c, curve: kurve);
    return SlideTransition(
      position: Tween(begin: const Offset(0.9, 0), end: Offset.zero).animate(anim),
      child: FadeTransition(
        opacity: anim,
        child: SizedBox(
          width: breite,
          child: Column(
            children: [
              MTipp(
                onTap: vorn ? () => widget.onAnsehen(i) : null,
                child: KartenKarte(
                  key: ValueKey('belohnung-karte-$i'),
                  def: d,
                  figur: kartenFigurVon(widget.figuren, d),
                  breite: breite,
                  aufgedeckt: vorn,
                  umdrehbar: !vorn,
                  onUmgedreht: (_) => widget.onAufdecken(i),
                  rueckseitenSemantik: l.abend_belohnung_verdeckt(i + 1, widget.defs.length),
                ),
              ),
              const SizedBox(height: MMass.s8),
              // Der Platz bleibt auch bei verdeckter Karte reserviert und wächst bei großer Schrift mit.
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 32),
                child: Center(
                  child: AnimatedOpacity(
                    duration: MBewegung.schnell(context),
                    opacity: vorn ? 1 : 0,
                    child: vorn
                        ? (widget.neu.contains(d.id) ? const NeuMarke() : MChip(l.abend_belohnung_doppelt, farbe: f.papierLeise))
                        : const SizedBox.shrink(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Erfahrung: die Punkte groß und ein Balken, der sich von der alten zur neuen Erfahrung füllt. Bei
/// einer Beförderung läuft er bis zum Rand, springt auf null und füllt sich im neuen Rang; dazu
/// schlägt der neue Rang auf. Ohne Bewegung steht sofort der Endstand.
class _Erfahrung extends StatefulWidget {
  const _Erfahrung({required this.belohnung});

  final AbendBelohnung belohnung;

  @override
  State<_Erfahrung> createState() => _ErfahrungState();
}

class _ErfahrungState extends State<_Erfahrung> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400));
  bool _gestartet = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_gestartet) return;
    _gestartet = true;
    if (MBewegung.ruhig(context)) {
      _c.value = 1;
    } else {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// Füllstand (0..1) der Leiste zum Fortschritt [v] der Animation.
  double _stand(double v) {
    final b = widget.belohnung;
    final vorher = rankProgress(b.xpVorher);
    final nachher = rankProgress(b.xpNachher);
    // Die Leiste füllt sich im ersten Teil; ein Rangaufstieg braucht zwei Etappen.
    final fuell = Curves.easeInOutCubic.transform((v / 0.75).clamp(0.0, 1.0));
    if (!b.rangAufstieg) return vorher + (nachher - vorher) * fuell;
    return fuell < 0.5 ? vorher + (1 - vorher) * (fuell / 0.5) : nachher * ((fuell - 0.5) / 0.5);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context);
    final b = widget.belohnung;
    final next = nextRankXp(b.xpNachher);
    final rang = l.rankName(b.rangNachher);
    final stand = next == null ? l.hub_rank_max : l.hub_rank_progress(b.xpNachher, next);
    final t = MSchrift.von(context);
    final punkte = l.abend_belohnung_xp(b.xp);
    // Die Zahl steht in jeder Sprache vorn und groß; sonst bleibt der Satz, wie er ist.
    final zahl = '+${b.xp}';
    final gross = punkte.startsWith(zahl);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Bei großer Schrift wird die Zeile kleiner, statt „Erfahrungspunkte“ mitten im Wort zu trennen.
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text.rich(
            TextSpan(
              children: [
                if (gross) TextSpan(text: zahl, style: t.titel.copyWith(fontSize: 48, height: 1, color: f.akzentHell)),
                TextSpan(text: gross ? punkte.substring(zahl.length) : punkte, style: t.ueberschrift),
              ],
            ),
            maxLines: 1,
          ),
        ),
        const SizedBox(height: MMass.s4),
        Semantics(
          label: '$punkte, $stand',
          excludeSemantics: true,
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) => TintenBalken(key: const ValueKey('belohnung-xp-leiste'), wert: _stand(_c.value), hoehe: 12),
          ),
        ),
        const SizedBox(height: 6),
        Text(stand, style: t.leise),
        if (b.rangAufstieg) ...[
          const SizedBox(height: MMass.s16),
          AnimatedBuilder(
            animation: _c,
            builder: (context, child) {
              // Der neue Rang schlägt auf, wenn der Balken voll war.
              final v = Curves.easeOutBack.transform(((_c.value - 0.7) / 0.3).clamp(0.0, 1.0));
              return Opacity(
                opacity: v.clamp(0.0, 1.0),
                child: Transform.scale(scale: 1.6 - 0.6 * v, alignment: Alignment.centerLeft, child: child),
              );
            },
            child: Semantics(
              label: l.abend_belohnung_rang_semantik(rang),
              excludeSemantics: true,
              child: DecoratedBox(
                key: const ValueKey('belohnung-rang-stempel'),
                decoration: ShapeDecoration(color: f.signal, shape: const MSchraege(schraege: 20)),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 34, 10),
                  child: Row(
                    children: [
                      RankBadge(rank: b.rangNachher, size: 44),
                      const SizedBox(width: MMass.s12),
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(l.abend_belohnung_rang_stempel(rang), style: t.titel.copyWith(fontSize: 32, height: 1.05, color: f.signalAuf)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (b.freigeschaltet.isNotEmpty) ...[
            const SizedBox(height: MMass.s12),
            Text(
              l.abend_belohnung_garderobe([
                for (final u in b.freigeschaltet)
                  switch (u.kind) {
                    'class' => l.className(u.id),
                    'hat' => l.hatName(u.id),
                    _ => l.coat_name((int.tryParse(u.id) ?? 0) + 1),
                  },
              ].join(', ')),
              style: t.text,
            ),
          ],
        ],
      ],
    );
  }
}
