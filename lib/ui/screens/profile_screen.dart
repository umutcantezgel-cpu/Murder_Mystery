import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte_core/mordakte_core.dart';
import 'package:provider/provider.dart';

import '../../abend/einrichtung/klasse_zeile.dart' show klassenNachRang;
import '../../abend/online/nacht_seite.dart';
import '../../app/rechner.dart';
import '../../app/router.dart';
import '../../app/theme.dart' show coatColor, hexColor;
import '../../detektei/akten.dart';
import '../../detektei/dienstausweis.dart' show detektivAussehen;
import '../../detektei/name_dialog.dart';
import '../../detektei/schreibtisch.dart' show GanzeWorte, TintenBalken;
import '../../detektei/urkunde.dart';
import '../../klang/eigene_stimme.dart';
import '../../klang/plattenkiste.dart';
import '../../l10n/lookup.dart';
import '../../l10n/sprache.dart';
import '../../meta/meta_store.dart';
import '../../recht/recht_seite.dart';
import '../../geraet/bewertung.dart';
import '../../geraet/stimmen_anzeige.dart';
import '../../geraet/umzug_seite.dart';
import '../../meta/progression.dart';
import '../../stil/stil.dart';
import '../haptics.dart';
import '../icons.dart';
import '../widgets/einstellungen.dart';
import '../widgets/meters.dart' show RankBadge;
import '../widgets/portrait.dart';
import 'sprachkarte.dart';

/// Profil (Route `/profile`): Der eigene Detektiv steht groß im Raum, daneben Name, Rang und vier Reiter.
///
/// - „Detektiv“: Kleidung, Gesicht, Haare und Klasse zum Antippen; die Figur ändert sich sofort.
/// - „Erfolge“: die Zahlen der bisherigen Fälle und die Medaillen.
/// - „Musik“: die Plattenkiste mit den Stücken der gespielten Akten.
/// - „Einstellungen“: Sprache, Ton, Bildschirm, Stimmen, Spielstand und Rechtliches.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.erfolge = false});

  /// Gleich bei den Erfolgen aufschlagen.
  final bool erfolge;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late int _reiter = widget.erfolge ? 1 : 0;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final meta = context.watch<MetaStore>();
    return MKulisse(
      offen: 0.35,
      child: Scaffold(
        backgroundColor: MFarben.von(context).grund,
        body: NachtSeite(
          marke: l.profile_title,
          schriftzug: _Name(meta: meta),
          figur: Buesten([detektivAussehen(meta)], key: const ValueKey('ich'), tiefe: true),
          hoehe: 0.38,
          linkeSpalte: _Rang(meta: meta),
          aktionen: [
            MKnopf(text: l.common_back, art: MKnopfArt.zweit, icon: Icons.arrow_back_rounded, onPressed: () => context.go(Routes.start)),
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MReiterleiste(
                key: const ValueKey('profil-reiter'),
                reiter: [l.profil_reiter_detektiv, l.collection_achievements, l.profil_reiter_musik, l.profil_reiter_einstellungen],
                gewaehlt: _reiter,
                onWahl: (i) => setState(() => _reiter = i),
              ),
              const SizedBox(height: MMass.s24),
              ...switch (_reiter) {
                0 => [_Schrank(meta: meta)],
                1 => [_Dienstakte(meta: meta), const SizedBox(height: MMass.s32), _Erfolge(meta: meta)],
                2 => [Plattenkiste(akten: meta.akten, fertig: (was) => geschafft(meta, was))],
                _ => const [_Einstellungen()],
              },
              const SizedBox(height: MMass.s16),
            ],
          ),
        ),
      ),
    );
  }
}

/// Der Name in Plakatgröße; antippen ändert ihn.
class _Name extends StatelessWidget {
  const _Name({required this.meta});

  final MetaStore meta;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final name = meta.name ?? L.of(context).name_default;
    return InkWell(
      onTap: () => showNameDialog(context),
      splashFactory: NoSplash.splashFactory,
      child: Row(
        children: [
          Flexible(
            child: MGanzeWorte(
              name,
              stil: MSchrift.von(context).titel.copyWith(fontSize: name.length < 10 ? 64 : 46, shadows: [Shadow(color: Colors.black.withValues(alpha: 0.7), blurRadius: 14)]),
              minimum: 24,
            ),
          ),
          const SizedBox(width: MMass.s12),
          Icon(Icons.edit_outlined, size: 22, color: f.akzent),
        ],
      ),
    );
  }
}

/// Rang, gewählte Klasse und der Weg zum nächsten Rang.
class _Rang extends StatelessWidget {
  const _Rang({required this.meta});

  final MetaStore meta;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final next = nextRankXp(meta.xp);
    return Row(
      children: [
        RankBadge(rank: meta.rank, size: 58),
        const SizedBox(width: MMass.s16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.end,
                spacing: MMass.s12,
                children: [
                  GanzeWorte(l.rankName(meta.rank), style: MPapierSchrift.zwischentitel.copyWith(fontSize: 24)),
                  Text(l.className(meta.loadout.cls), key: const ValueKey('profil-klasse'), style: MPapierSchrift.leise),
                ],
              ),
              const SizedBox(height: MMass.s4),
              TintenBalken(wert: rankProgress(meta.xp), hoehe: 10),
              const SizedBox(height: MMass.s4),
              Text(next == null ? l.hub_rank_max : l.hub_rank_progress(meta.xp, next), style: MPapierSchrift.leise),
            ],
          ),
        ),
      ],
    );
  }
}

/// Überschrift eines Abschnitts mit Linie darunter.
class _Kopf extends StatelessWidget {
  const _Kopf(this.text, {this.unter});

  final String text;
  final String? unter;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: MMass.s12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(header: true, child: GanzeWorte(text, style: MPapierSchrift.ueberschrift)),
            if (unter != null) Text(unter!, style: MPapierSchrift.leise),
          ],
        ),
      );
}

class _Einstellungen extends StatelessWidget {
  const _Einstellungen();

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Sprachkarte(),
        const SizedBox(height: MMass.s24),
        Rechner.skaliert ? const TonEinstellungen() : const HandyEinstellungen(),
        if (Rechner.skaliert) ...[
          const SizedBox(height: MMass.s24),
          const BildschirmEinstellungen(protokoll: true),
        ],
        const SizedBox(height: MMass.s24),
        StimmenKarte(),
        _Weg(symbol: Icons.phonelink_rounded, text: l.umzug_titel, onTap: () => UmzugSeite.oeffnen(context)),
        if (Bewertung.wegInDenStore) ...[
          const SizedBox(height: MMass.s12),
          _Weg(symbol: Icons.star_rounded, text: l.bewertung_weg, onTap: Bewertung.oeffneStore),
        ],
        const SizedBox(height: MMass.s12),
        _Weg(symbol: Icons.gavel_rounded, text: l.recht_titel, onTap: () => RechtSeite.oeffnen(context)),
      ],
    );
  }
}

/// Der Weg zu einer eigenen Seite: eine breite schräge Zeile mit Symbol und Pfeil.
class _Weg extends StatelessWidget {
  const _Weg({required this.symbol, required this.text, required this.onTap});

  final IconData symbol;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return Semantics(
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: Ink(
          decoration: ShapeDecoration(color: f.papier.withValues(alpha: 0.07), shape: MSchraege(side: BorderSide(color: f.linie))),
          child: InkWell(
            customBorder: const MSchraege(),
            onTap: onTap,
            splashFactory: NoSplash.splashFactory,
            highlightColor: f.akzentSchwach,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 30, 16),
              child: Row(
                children: [
                  Icon(symbol, size: 26, color: f.akzent),
                  const SizedBox(width: MMass.s16),
                  Expanded(child: Text(text, style: MSchrift.von(context).zwischentitel)),
                  Icon(Icons.arrow_forward_rounded, size: 22, color: f.papierLeise),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Die Dienstakte: Abende, Lösungen, Akten, Enden und Karten in großen Ziffern, frei auf dem Raum.
class _Dienstakte extends StatelessWidget {
  const _Dienstakte({required this.meta});

  final MetaStore meta;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context);
    final zahlen = [
      (l.stat_abende, meta.stat('cases')),
      (l.stat_solved, meta.stat('solved')),
      (l.stat_perfect, meta.stat('perfect')),
      (l.stat_akten, meta.gespielteAkten),
      (l.stat_enden, meta.erreichteEnden),
      (l.stat_karten, meta.besitz.length),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Kopf(l.profile_record, unter: nextRankXp(meta.xp) == null ? null : l.profile_next_rank(l.rankName(meta.rank + 1))),
        LayoutBuilder(
          builder: (context, box) {
            final spalten = (box.maxWidth / (104 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 3.0))).floor().clamp(1, 3);
            return Wrap(
              runSpacing: MMass.s16,
              children: [
                for (final (text, zahl) in zahlen)
                  SizedBox(
                    width: box.maxWidth / spalten,
                    child: MergeSemantics(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('$zahl', style: MPapierSchrift.titel.copyWith(fontSize: 54, height: 1, color: zahl == 0 ? f.papierLeise : f.akzent)),
                          GanzeWorte(text, style: MPapierSchrift.leise),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// Die Klassen des Detektivs. Was sie können, wirkt nur auf der Karte, nie auf den Fall.
class _Klassen extends StatelessWidget {
  const _Klassen({required this.meta});

  final MetaStore meta;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final lo = meta.loadout;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.profil_klasse_hinweis, style: MPapierSchrift.leise),
        _KlassenAkten(key: ValueKey(sprache.value)),
        const SizedBox(height: MMass.s4),
        Text(l.abend_klasse_fair, style: MPapierSchrift.leise),
        const SizedBox(height: MMass.s16),
        for (final k in klassenNachRang())
          _ClassRow(
            cls: k,
            rank: meta.rank,
            selected: k.id == lo.cls,
            onTap: () => meta.loadout = lo.mit(cls: k.id),
          ),
      ],
    );
  }
}

/// Wo die Fähigkeiten der Klassen wirken: nur in Akten mit dem Zusatz
/// `klassen` (`AkteInfo.hat('klassen')`, A-055), mit ihren Titeln aus der
/// Kampagne. Solange sie lädt oder wenn sie fehlt, steht der Satz ohne Titel;
/// haben alle Akten den Zusatz, entfällt er.
class _KlassenAkten extends StatefulWidget {
  const _KlassenAkten({super.key});

  @override
  State<_KlassenAkten> createState() => _KlassenAktenState();
}

class _KlassenAktenState extends State<_KlassenAkten> {
  late final Future<List<AkteInfo>> _akten = AktenKatalog.laden().catchError((Object _) => const <AkteInfo>[]);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return FutureBuilder<List<AkteInfo>>(
      future: _akten,
      builder: (context, snap) {
        final akten = snap.data ?? const <AkteInfo>[];
        final titel = [for (final a in akten) if (a.hat('klassen')) a.titel];
        if (akten.isNotEmpty && titel.length == akten.length) return const SizedBox.shrink();
        return Text(
          titel.isEmpty ? l.profil_klasse_akten_allgemein : l.profil_klasse_akten(titel.join(', ')),
          style: MPapierSchrift.leise,
        );
      },
    );
  }
}

/// Eine Klasse zum Antippen: Zeichen, Name und was sie kann. Die gewählte leuchtet, gesperrte nennen
/// den nötigen Rang.
class _ClassRow extends StatelessWidget {
  const _ClassRow({required this.cls, required this.rank, required this.selected, required this.onTap});

  final DetectiveClass cls;
  final int rank;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context);
    final locked = rank < cls.unlockRank;
    final name = l.className(cls.id);
    final koennen = '${l.klasseFaehigkeitName(cls.id)}: ${l.klasseFaehigkeit(cls.id)}';
    final form = MSchraege(schraege: 18, side: BorderSide(color: selected ? f.akzent : f.linie, width: selected ? 2.4 : 1));
    final zeichen = DecoratedBox(
      decoration: ShapeDecoration(color: selected ? f.akzent : f.flaecheHoch, shape: const MSchraege(schraege: 8)),
      child: SizedBox.square(
        dimension: 56,
        child: Icon(locked ? Icons.lock_rounded : GameIcons.cls(cls.id), size: 28, color: selected ? f.akzentAuf : f.papierLeise),
      ),
    );
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GanzeWorte(name, style: MPapierSchrift.zwischentitel.copyWith(fontSize: 21)),
        if (locked) GanzeWorte(l.common_unlock_at(l.rankName(cls.unlockRank)), style: MPapierSchrift.leise.copyWith(color: f.akzent)),
        const SizedBox(height: 2),
        GanzeWorte(koennen, style: MPapierSchrift.text.copyWith(fontSize: 16, height: 1.35)),
      ],
    );
    return Semantics(
      button: true,
      selected: selected,
      enabled: !locked,
      label: locked ? l.abend_klasse_gesperrt(name, l.common_unlock_at(l.rankName(cls.unlockRank))) : name,
      hint: koennen,
      onTap: locked ? null : onTap,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: MMass.s12),
        child: Material(
          color: f.flaeche.withValues(alpha: selected ? 0.9 : 0.55),
          shape: form,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: ValueKey('klasse-${cls.id}'),
            onTap: locked
                ? null
                : () {
                    Haptics.selection();
                    onTap();
                  },
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 24, 14),
              child: Opacity(
                opacity: locked ? 0.6 : 1,
                child: LayoutBuilder(
                  // Bei großer Schrift auf schmalem Handy steht das Zeichen über dem Text.
                  builder: (context, box) => Medaille.schmal(context, box.maxWidth)
                      ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [zeichen, const SizedBox(height: MMass.s8), text])
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [zeichen, const SizedBox(width: MMass.s16), Expanded(child: text)],
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Alles, was den eigenen Detektiv ausmacht, in vier Fächern: Kleidung, Gesicht, Haare und Klasse. Jeder Tipp
/// ändert die große Figur sofort. Gesperrtes ist verblasst und nennt den Rang.
class _Schrank extends StatefulWidget {
  const _Schrank({required this.meta});

  final MetaStore meta;

  @override
  State<_Schrank> createState() => _SchrankState();
}

class _SchrankState extends State<_Schrank> {
  static final _zufall = math.Random();
  int _fach = 0;

  MetaStore get _meta => widget.meta;
  Gesicht get _g => _meta.loadout.gesicht;
  void _setze(Gesicht g) => _meta.loadout = _meta.loadout.mit(gesicht: g);

  void _wuerfeln() {
    int aus(int n) => _zufall.nextInt(n);
    Haptics.medium();
    final huete = [for (final h in detectiveHats) if (_meta.hatUnlocked(h)) h];
    final maentel = [for (var i = 0; i < detectiveCoats.length; i++) if (_meta.coatUnlocked(i)) i];
    _meta.loadout = _meta.loadout.mit(
      hat: huete[aus(huete.length)],
      coat: maentel[aus(maentel.length)],
      gesicht: Gesicht(
        weich: _zufall.nextBool(),
        haut: aus(Gesicht.haeute.length),
        haar: aus(Gesicht.haare.length),
        frisur: Gesicht.frisuren[aus(Gesicht.frisuren.length)],
        bart: aus(3),
        brille: aus(3) == 0,
        schal: aus(3) == 0,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final faecher = [l.profil_fach_kleidung, l.profil_fach_gesicht, l.profil_fach_haare, l.profile_classes];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: MMass.s4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final (i, name) in faecher.indexed) _Fach(key: ValueKey('fach-$i'), text: name, gewaehlt: i == _fach, onTap: () => setState(() => _fach = i)),
            IconButton(
              key: const ValueKey('profil-wuerfeln'),
              tooltip: l.profil_wuerfeln,
              onPressed: _wuerfeln,
              icon: const Icon(Icons.casino_outlined),
              color: MFarben.von(context).akzent,
              constraints: const BoxConstraints(minWidth: MMass.tippflaeche, minHeight: MMass.tippflaeche),
            ),
          ],
        ),
        const SizedBox(height: MMass.s16),
        ...switch (_fach) {
          0 => _kleidung(l),
          1 => _gesicht(l),
          2 => _haare(l),
          _ => [_Klassen(meta: _meta)],
        },
      ],
    );
  }

  /// Eine Kachel mit dem eigenen Gesicht, wie es mit dieser Wahl aussähe.
  Widget _bild(String key, String name, bool gewaehlt, VoidCallback onTap, {Gesicht? gesicht, String? hut, String? gesperrt}) => _Stueck(
        key: ValueKey(key),
        name: name,
        gesperrt: gesperrt,
        gewaehlt: gewaehlt,
        onTap: onTap,
        child: ColoredBox(
          color: MFarben.von(context).flaecheHoch,
          child: Portrait(look: detektivAussehen(_meta, hut: hut, gesicht: gesicht), size: _Stueck.breite, background: false),
        ),
      );

  Widget _farbe(String key, String name, Color farbe, bool gewaehlt, VoidCallback onTap) =>
      _Stueck(key: ValueKey(key), name: name, ansage: true, gesperrt: null, gewaehlt: gewaehlt, onTap: onTap, hoehe: 56, breit: 56, child: ColoredBox(color: farbe));

  List<Widget> _kleidung(L l) {
    final lo = _meta.loadout;
    String? ab(bool frei, int rang) => frei ? null : l.common_unlock_at(l.rankName(rang));
    return [
      _Kopf(l.profile_hats),
      _Stange(
        children: [
          for (final hut in detectiveHats)
            _bild('hut-$hut', l.hatName(hut), lo.hat == hut, () => _meta.loadout = lo.mit(hat: hut), hut: hut, gesperrt: ab(_meta.hatUnlocked(hut), hatRank(hut))),
        ],
      ),
      const SizedBox(height: MMass.s24),
      _Kopf(l.profile_coats),
      _Stange(
        children: [
          for (var i = 0; i < detectiveCoats.length; i++)
            _Stueck(
              key: ValueKey('mantel-$i'),
              name: l.coat_name(i + 1),
              gesperrt: ab(_meta.coatUnlocked(i), coatRank(i)),
              gewaehlt: lo.coat == i,
              onTap: () => _meta.loadout = lo.mit(coat: i),
              hoehe: 64,
              child: CustomPaint(painter: _GewebeMaler(coatColor(i))),
            ),
        ],
      ),
      const SizedBox(height: MMass.s16),
      MSchalterZeile(key: const ValueKey('schal'), text: l.profil_schal, wert: _g.schal, onChanged: (w) => _setze(_g.mit(schal: w)), semantik: l.profil_schal),
    ];
  }

  List<Widget> _gesicht(L l) => [
        _Kopf(l.profil_zuege),
        _Stange(
          children: [
            for (final (weich, name) in [(false, l.profil_zuege_markant), (true, l.profil_zuege_weich)])
              _bild('zuege-${weich ? 'weich' : 'markant'}', name, _g.weich == weich, () => _setze(_g.mit(weich: weich)), gesicht: _g.mit(weich: weich), hut: 'none'),
          ],
        ),
        const SizedBox(height: MMass.s24),
        _Kopf(l.profil_haut),
        _Stange(
          children: [
            for (var i = 0; i < Gesicht.haeute.length; i++)
              _farbe('haut-$i', l.profil_ton(i + 1), hexColor(Gesicht.haeute[i]), _g.haut == i, () => _setze(_g.mit(haut: i))),
          ],
        ),
        if (!_g.weich) ...[
          const SizedBox(height: MMass.s24),
          _Kopf(l.profil_bart),
          _Stange(
            children: [
              for (final (i, name) in [l.profil_bart_ohne, l.profil_bart_schnurrbart, l.profil_bart_vollbart].indexed)
                _bild('bart-$i', name, _g.bart == i, () => _setze(_g.mit(bart: i)), gesicht: _g.mit(bart: i)),
            ],
          ),
        ],
        const SizedBox(height: MMass.s24),
        _Kopf(l.stimme_titel),
        _Stange(
          children: [
            for (final s in Eigenstimme.alle)
              _Stueck(
                key: ValueKey('stimme-$s'),
                name: switch (s) { 'hell' => l.stimme_hell, 'dunkel' => l.stimme_dunkel, _ => l.stimme_stumm },
                gesperrt: null,
                gewaehlt: _meta.eigeneStimme == s,
                onTap: () {
                  _meta.eigeneStimme = s;
                  unawaited(Eigenstimme.vorstellen(s, l.stimme_probe));
                },
                hoehe: 64,
                child: ColoredBox(color: MFarben.von(context).flaecheHoch, child: Stimmwelle(s, farbe: MFarben.von(context).akzentHell)),
              ),
          ],
        ),
        if (_meta.eigeneStimme == 'stumm')
          Padding(
            padding: const EdgeInsets.only(top: MMass.s8),
            child: Text(l.stimme_stumm_dazu, style: MSchrift.von(context).leise),
          ),
        const SizedBox(height: MMass.s16),
        MSchalterZeile(key: const ValueKey('brille'), text: l.profil_brille, wert: _g.brille, onChanged: (w) => _setze(_g.mit(brille: w)), semantik: l.profil_brille),
      ];

  List<Widget> _haare(L l) => [
        _Kopf(l.profil_frisur),
        _Stange(
          children: [
            for (final f in Gesicht.frisuren)
              // Ohne Hut sieht man, was man wählt.
              _bild('frisur-$f', _frisurName(l, f), _g.frisur == f, () => _setze(_g.mit(frisur: f)), gesicht: _g.mit(frisur: f), hut: 'none'),
          ],
        ),
        const SizedBox(height: MMass.s24),
        _Kopf(l.profil_haarfarbe),
        _Stange(
          children: [
            for (var i = 0; i < Gesicht.haare.length; i++)
              _farbe('haar-$i', l.profil_ton(i + 1), hexColor(Gesicht.haare[i]), _g.haar == i, () => _setze(_g.mit(haar: i))),
          ],
        ),
      ];

  static String _frisurName(L l, String f) => switch (f) {
        'seitenscheitel' => l.profil_frisur_seitenscheitel,
        'zurueck' => l.profil_frisur_zurueck,
        'locken' => l.profil_frisur_locken,
        'lang' => l.profil_frisur_lang,
        'zopf' => l.profil_frisur_zopf,
        'glatze' => l.profil_frisur_glatze,
        _ => l.profil_frisur_kurz,
      };
}

/// Ein Fach des Schranks: Wort mit Strich darunter, leiser als die Reiter darüber.
class _Fach extends StatelessWidget {
  const _Fach({super.key, required this.text, required this.gewaehlt, required this.onTap});

  final String text;
  final bool gewaehlt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return Semantics(
      button: true,
      selected: gewaehlt,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: MMass.tippflaeche),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: MMass.s8),
            child: Align(
              widthFactor: 1,
              heightFactor: 1,
              child: AnimatedContainer(
                duration: MBewegung.schnell(context),
                padding: const EdgeInsets.only(bottom: 3),
                decoration: BoxDecoration(border: Border(bottom: BorderSide(color: gewaehlt ? f.akzent : f.akzent.withValues(alpha: 0), width: 3))),
                child: Text(text, style: MPapierSchrift.zwischentitel.copyWith(fontSize: 18, color: gewaehlt ? f.papier : f.papierLeise)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Eine Reihe zum Wischen; am PC bricht sie um.
class _Stange extends StatelessWidget {
  const _Stange({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => MRahmen.doppelseite(context)
      ? Wrap(spacing: MMass.s8, runSpacing: MMass.s16, children: children)
      : SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, spacing: MMass.s8, children: children),
        );
}

/// Ein Kleidungsstück als schräge Kachel mit Namen darunter.
class _Stueck extends StatelessWidget {
  const _Stueck({
    super.key,
    required this.name,
    required this.gesperrt,
    required this.gewaehlt,
    required this.onTap,
    required this.child,
    this.hoehe = breite,
    this.breit = breite,
    this.ansage = false,
  });

  static const breite = 92.0;

  final String name;

  /// Ab welchem Rang es das Stück gibt; `null`, wenn es schon im Schrank hängt.
  final String? gesperrt;
  final bool gewaehlt;
  final VoidCallback onTap;
  final double hoehe;
  final double breit;

  /// Der Name gilt nur Vorleseprogrammen (Farbfelder).
  final bool ansage;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final zu = gesperrt != null;
    return Semantics(
      button: true,
      selected: gewaehlt,
      enabled: !zu,
      label: zu ? '$name, $gesperrt' : name,
      onTap: zu ? null : onTap,
      excludeSemantics: true,
      child: InkWell(
        splashFactory: NoSplash.splashFactory,
        onTap: zu
            ? null
            : () {
                Haptics.selection();
                onTap();
              },
        child: SizedBox(
          width: breit,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AnimatedContainer(
                duration: MBewegung.schnell(context),
                width: breit,
                height: hoehe,
                foregroundDecoration: BoxDecoration(border: Border(bottom: BorderSide(color: gewaehlt ? f.akzent : f.linieStark, width: gewaehlt ? 5 : 2))),
                child: ClipPath(
                  clipper: const ShapeBorderClipper(shape: MSchraege(schraege: 12)),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Opacity(opacity: zu ? 0.3 : 1, child: child),
                      if (zu) Icon(Icons.lock_rounded, color: f.papier, size: 24),
                    ],
                  ),
                ),
              ),
              if (!ansage) ...[
                const SizedBox(height: MMass.s4),
                GanzeWorte(
                  gesperrt ?? name,
                  style: zu ? MPapierSchrift.leise.copyWith(fontSize: 13, height: 1.2) : MPapierSchrift.text.copyWith(fontSize: 16, height: 1.2, color: gewaehlt ? f.akzent : null),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _GewebeMaler extends CustomPainter {
  _GewebeMaler(this.farbe);

  final Color farbe;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size;
    canvas.drawRect(r, Paint()..color = farbe);
    final hell = Paint()
      ..strokeWidth = 1
      ..color = Colors.white.withValues(alpha: 0.12);
    final dunkel = Paint()
      ..strokeWidth = 1
      ..color = Colors.black.withValues(alpha: 0.16);
    for (var x = 1.5; x < size.width; x += 3) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), hell);
    }
    for (var y = 1.5; y < size.height; y += 3) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), dunkel);
    }
    // Ausgefranster Rand: kleine Zacken unten.
    final zacken = Paint()..color = Colors.black.withValues(alpha: 0.18);
    for (var x = 0.0; x < size.width; x += 4) {
      canvas.drawRect(Rect.fromLTWH(x, size.height - 2, 2, 2), zacken);
    }
    canvas.drawRect(
      r.deflate(0.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..color = Colors.black.withValues(alpha: math.min(0.4, 0.2 + farbe.computeLuminance() * 0.3)),
    );
  }

  @override
  bool shouldRepaint(covariant _GewebeMaler alt) => alt.farbe != farbe;
}

/// Die Erfolge: errungene mit Messingmedaille, offene matt.
class _Erfolge extends StatelessWidget {
  const _Erfolge({required this.meta});

  final MetaStore meta;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final done = meta.achievements;
    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Kopf(l.profil_medaillen, unter: l.collection_achievements_count(abendErfolge.where(done.contains).length, abendErfolge.length)),
          LayoutBuilder(
            builder: (context, box) {
              // Auf breitem Papier zwei Spalten, sonst eine lange Liste.
              final spalten = box.maxWidth >= 620 * MediaQuery.textScalerOf(context).scale(1) ? 2 : 1;
              final jeSpalte = (abendErfolge.length / spalten).ceil();
              Widget spalte(List<String> ids) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (i, id) in ids.indexed) ...[
                        if (i > 0) const Urkundenlinie(),
                        Urkundenzeile(
                          icon: GameIcons.achievement(id),
                          titel: l.achievementName(id),
                          text: l.achievementDesc(id),
                          verliehen: done.contains(id),
                        ),
                      ],
                    ],
                  );
              if (spalten == 1) return spalte(abendErfolge);
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: spalte(abendErfolge.sublist(0, jeSpalte))),
                  const SizedBox(width: MMass.s32),
                  Expanded(child: spalte(abendErfolge.sublist(jeSpalte))),
                ],
              );
            },
          ),
          const SizedBox(height: MMass.s24),
          _Weg(symbol: Icons.military_tech_outlined, text: l.profil_geschichte_abzeichen, onTap: () => context.go(Routes.geschichteAbzeichenAusProfil)),
        ],
      );
  }
}
