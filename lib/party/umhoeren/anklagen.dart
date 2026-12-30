import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart';

import '../../game/scene/figur_rig.dart' show Taetigkeit;
import '../../game/szenen_erweiterung.dart';
import '../../l10n/sprache.dart';
import '../../stil/mappe/abend2_bausteine.dart';
import '../../stil/stil.dart';
import '../bildschirme/notizbuch.dart';
import '../karten_teile.dart';
import '../klasse_wirkung.dart';
import '../party_stil.dart';
import '../sitzung.dart';
import 'haus_karte.dart';
import 'haus_seite.dart';
import 'seite.dart';

/// Wer bei der Anklage wo steht: die vier nebeneinander, die anderen dahinter, der Detektiv ein paar Schritte davor.
class AnklageAufstellung {
  AnklageAufstellung._(this.vorn, this.dahinter, this.detektiv, this.nachVorn);

  final List<Offset> vorn, dahinter;
  final Offset detektiv;

  /// Richtung vom Hintergrund zum Detektiv, Länge eins.
  final Offset nachVorn;

  static const _w = math.sqrt1_2;

  /// Am liebsten quer durchs Bild, in engen Gängen an der Wand entlang.
  static const _richtungen = [(Offset(_w, -_w), Offset(_w, _w), 1.3), (Offset(1, 0), Offset(0, 1), 1.2), (Offset(0, -1), Offset(1, 0), 1.2)];

  /// Sucht den Raum, in dem die meisten Platz haben, zuerst [lieber]. `null`, wenn nirgends vier nebeneinander stehen können.
  static AnklageAufstellung? finde(TileGrid raster, List<RoomDef> raeume, {int vorn = 4, required int dahinter, String? lieber}) {
    AnklageAufstellung? beste;
    var wert = double.negativeInfinity;
    for (final r in raeume) {
      final raum = Rect.fromLTWH(r.x.toDouble(), r.y.toDouble(), r.w.toDouble(), r.h.toDouble());
      bool frei(Offset p) => raum.contains(p) && raster.canStand(p.dx, p.dy, Tuning.playerRadius);
      for (final (i, (quer, tief, abstand)) in _richtungen.indexed) {
        for (var y = r.y + 0.5; y < r.y + r.h; y += 0.5) {
          for (var x = r.x + 0.5; x < r.x + r.w; x += 0.5) {
            final mitte = Offset(x, y), reihe = [for (var k = 0; k < vorn; k++) mitte + quer * ((k - (vorn - 1) / 2) * abstand)];
            if (!reihe.every(frei)) continue;
            final davor = [for (final d in const [2.8, 2.3, 1.8]) mitte + tief * d].where(frei).firstOrNull;
            if (davor == null || !reihe.every((p) => frei(p + tief * 0.9))) continue;
            final plaetze = <Offset>[];
            for (final d in const [1.4, 2.5]) {
              for (final k in const [0.0, 1.0, -1.0, 2.0, -2.0, 3.0, -3.0]) {
                final p = mitte - tief * d + quer * ((k + (d > 2 ? 0 : 0.5)) * 1.1);
                if (plaetze.length < dahinter && frei(p)) plaetze.add(p);
              }
            }
            final w = plaetze.length * 0.7 - (mitte - Offset(r.cx, r.cy)).distance * 0.3 + (r.id == lieber ? 3 : 0) - (i > 0 ? 1 : 0) - (r.outdoor ? 1 : 0);
            if (w <= wert) continue;
            final start = Pt(davor.dx.floor(), davor.dy.floor());
            if (!reihe.every((p) => raster.findPath(start, Pt((p + tief * 0.9).dx.floor(), (p + tief * 0.9).dy.floor())) != null)) continue;
            beste = AnklageAufstellung._(reihe, plaetze, davor, tief);
            wert = w;
          }
        }
      }
    }
    return beste;
  }
}

/// Die Anklage zu Fuß: Alle sind zusammengekommen, die vier treten vor, und man geht zu dem, der es war. Alle vier
/// stehen gleich da und im gleichen Licht: Nichts verrät, wer es war.
class AnklageKarte extends HausKarte {
  AnklageKarte(super.sitzung, {required this.onZeigen, super.klasse}) {
    stelleDetektiv(aufstellung.detektiv.dx, aufstellung.detektiv.dy, facing: (-aufstellung.nachVorn).direction);
    beginne();
  }

  /// Der Detektiv steht vor jemandem und will ihn anklagen.
  final void Function(String person) onZeigen;

  static final _merk = Expando<({AnklageAufstellung? a})>('Anklage');

  /// Der Platz dafür im Haus dieser Akte, einmal gesucht; `null`, wenn nirgends vier nebeneinander stehen können.
  static AnklageAufstellung? platz(PartySitzung s) => (_merk[s.daten] ??= (
    a: AnklageAufstellung.finde(
      TileGrid(s.daten.szenario.map),
      s.daten.szenario.map.rooms,
      vorn: s.kernverdaechtige.length,
      dahinter: s.daten.karte.figuren.length - s.kernverdaechtige.length,
      lieber: _raumDesDetektivs(s),
    ),
  )).a;

  static String? _raumDesDetektivs(PartySitzung s) {
    final k = s.daten.kanon, ort = k.graph.orte[k.figur((k.figurenJson['detektiv'] as Map)['id'] as String)?['ermittlungsOrt']];
    return ort == null ? null : TileGrid(s.daten.szenario.map).roomAtPos(ort.x, ort.y)?.id;
  }

  static bool passt(PartySitzung s) => s.kernverdaechtige.every((p) => s.daten.npcKennung[p] != null) && platz(s) != null;

  late final AnklageAufstellung aufstellung = platz(sitzung)!;

  late final Map<String, Offset> _vorn = {for (final (i, p) in sitzung.kernverdaechtige.indexed) p: aufstellung.vorn[i]};

  late final Map<String, Offset> _dahinter = () {
    final tot = super.ruhende.keys.toSet();
    final andere = [
      for (final f in daten.karte.figuren)
        if (!_vorn.containsKey(f.id) && daten.npcKennung[f.id] != null && !tot.contains(daten.npcKennung[f.id])) f.id,
    ];
    return {for (final (i, p) in aufstellung.dahinter.indexed) if (i < andere.length) andere[i]: p};
  }();

  /// Vor wem der Detektiv gerade steht und fragt, ob es endgültig ist.
  String? get dran => _dran;
  String? _dran;
  set dran(String? person) {
    if (person == null && _dran != null) lasseLiegen();
    _dran = person;
    zeigeWelt();
  }

  /// Die vier treten vor: Anteil des Wegs, 0 bis 1.
  double get _vorgetreten => bewegungReduziert ? 1 : ((zeit - 0.6) / 1.1).clamp(0, 1).toDouble();

  Offset _ort(String person) {
    final ziel = _vorn[person]!, von = ziel - aufstellung.nachVorn * 1.1;
    return raster.canStand(von.dx, von.dy, 0.1) ? Offset.lerp(von, ziel, _vorgetreten)! : ziel;
  }

  @override
  Map<String, Ruhestatt> get ruhende => const {};

  @override
  ({List<NpcView> npcs, Set<String> gehend}) figurenAnsicht() => (
    npcs: [
      for (final p in _vorn.keys) NpcView(id: daten.npcKennung[p]!, x: _ort(p).dx, y: _ort(p).dy, alive: true, talkingTo: sprichtMit(p) ? 'me' : null),
      for (final e in _dahinter.entries) NpcView(id: daten.npcKennung[e.key]!, x: e.value.dx, y: e.value.dy, alive: true),
    ],
    gehend: {if (_vorgetreten > 0 && _vorgetreten < 1) for (final p in _vorn.keys) daten.npcKennung[p]!},
  );

  @override
  bool sprichtMit(String figur) => _dran == figur;

  @override
  Map<String, ZielArt> get wahl => eingabeGesperrt ? const {} : {for (final p in _vorn.keys) daten.npcKennung[p]!: ZielArt.person};

  /// Alle vier gleich golden, aber keiner genannt: Zu wem es geht, entscheidet niemand für einen. Deshalb ist das hier auch
  /// keine Spurensuche ([SzenenSpurensuche]), sonst liefe E zum Nächstbesten.
  @override
  WahlZiele get wahlZiele => (gold: {for (final p in _vorn.keys) daten.npcKennung[p]!}, genannt: false);

  @override
  Offset? get kameraBlick => _dran == null ? null : _vorn[_dran];

  /// Alle sehen den Detektiv an.
  @override
  double? blickVon(String npcId) {
    final id = kennung(npcId), ort = _vorn[id] ?? _dahinter[id];
    if (ort == null || (_vorgetreten < 1 && _vorn.containsKey(id))) return null;
    return (standort - ort).direction;
  }

  @override
  String? spieltGerade(String npcId) => bewegungReduziert || !_dahinter.containsKey(kennung(npcId)) ? null : Taetigkeit.zuhoeren.name;

  /// Vier gleiche Lichtkegel im dunklen Raum. Vor wem man steht, der bekommt etwas mehr.
  @override
  SzenenLicht? get licht {
    final nah = _nah;
    return SzenenLicht(
      dunkel: 0.66,
      punkte: [
        ...dekoKerzen,
        for (final e in _vorn.entries) SzenenLichtpunkt(e.value.dx, e.value.dy, z: 2.4, radius: e.key == nah ? 2.9 : 2.1, farbe: const Color(0xFFFFE3B8)),
      ],
    );
  }

  String? get _nah {
    String? wer;
    var weit = 2.2;
    for (final e in _vorn.entries) {
      final d = (e.value - standort).distance;
      if (d < weit) (wer, weit) = (e.key, d);
    }
    return wer;
  }

  @override
  bool get jemandWichtigesNebenan => true;

  @override
  bool get eingabeGesperrt => _dran != null || super.eingabeGesperrt;

  @override
  bool besetzt(int x, int y) => [..._vorn.values, ..._dahinter.values].any((o) => o.dx.floor() == x && o.dy.floor() == y);

  @override
  String? npcAktion(String npcId) => eingabeGesperrt || !_vorn.containsKey(kennung(npcId)) ? null : sitzung.ui('ui.anklage.anklagen');

  @override
  void send(Command command) {
    if (eingabeGesperrt || command is! Interact) return;
    final id = kennung(command.target);
    if (!_vorn.containsKey(id)) return;
    detektivBlick = (_vorn[id]! - standort).direction;
    onZeigen(id);
  }
}

/// Die Seite dazu. [onZeigen] fragt nach, ob es endgültig ist, und klagt an.
class AnklageZuFuss extends StatefulWidget {
  const AnklageZuFuss({super.key, required this.sitzung, required this.onZeigen, required this.onNebeneinander, required this.werkzeug});

  final PartySitzung sitzung;
  final Future<void> Function(String person) onZeigen;
  final VoidCallback onNebeneinander;

  /// Fallwand, Notizbuch und Bogen.
  final Widget werkzeug;

  /// Nur allein. Sonst gilt dasselbe wie beim [Umhoeren].
  static bool moeglich(BuildContext context, PartySitzung s) => Umhoeren.an && s.solo && !MediaQuery.accessibleNavigationOf(context) && AnklageKarte.passt(s);

  @override
  State<AnklageZuFuss> createState() => _AnklageZuFussState();
}

class _AnklageZuFussState extends State<AnklageZuFuss> {
  late final AnklageKarte _karte = AnklageKarte(s, onZeigen: (p) => unawaited(_zeigeAuf(p)), klasse: KlasseWirkung.diesesGeraets(context, s));
  final _szene = FocusNode(debugLabel: 'Anklage');

  PartySitzung get s => widget.sitzung;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _karte.bewegungReduziert = MBewegung.ruhig(context);
  }

  @override
  void dispose() {
    _szene.dispose();
    unawaited(_karte.dispose());
    super.dispose();
  }

  Future<void> _zeigeAuf(String person) async {
    if (!mounted || _karte.dran != null) return;
    setState(() => _karte.dran = person);
    await widget.onZeigen(person);
    if (mounted) setState(() => _karte.dran = null);
  }

  @override
  Widget build(BuildContext context) => HausSeite(
    laedt: oberflaeche.haus_laedt_anklage,
    kulisse: 4,
    karte: _karte,
    szene: _szene,
    frei: _karte.dran == null,
    regung: _karte.dran ?? '',
    liste: widget.onNebeneinander,
    notizbuch: s.detektivAmGeraet ? () => unawaited(zeigeNotizbuch(context, s)) : null,
    kopf: _kopf,
  );

  Widget _kopf(BuildContext context, bool breit) {
    final t = context.schrift, l = oberflaeche;
    const schatten = [Shadow(color: Color(0xB3000000), blurRadius: 12)];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            const MSignalstrich(),
            const SizedBox(width: MMass.s12),
            Expanded(child: Text(s.ui('ui.anklage.marke'), style: t.marke)),
            if (!breit) KartenSymbol(text: l.anklage_nebeneinander, icon: Icons.groups_rounded, onPressed: widget.onNebeneinander),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: MMass.s4, right: 8),
          child: MGanzwortText(s.ui('ui.anklage.titel'), style: t.titel.copyWith(fontSize: breit ? 38 : 25, height: 1.06, shadows: schatten)),
        ),
        const SizedBox(height: MMass.s8),
        Text(l.anklage_hingehen, style: t.text.copyWith(fontSize: breit ? 18 : 15, height: 1.32, shadows: schatten)),
        const SizedBox(height: MMass.s12),
        if (breit) ...[
          Align(alignment: Alignment.centerLeft, child: KartenKnopf(text: l.anklage_nebeneinander, taste: 'L', pad: 'X', icon: Icons.groups_rounded, onPressed: widget.onNebeneinander)),
          const SizedBox(height: MMass.s8),
        ],
        widget.werkzeug,
      ],
    );
  }
}
