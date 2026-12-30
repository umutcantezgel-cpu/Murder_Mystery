import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart';

import '../../game/game_view.dart';
import '../../game/scene/figur_rig.dart' show Taetigkeit;
import '../../game/szenen_erweiterung.dart';
import '../../stil/stil.dart';
import '../ort_des_abends.dart';
import '../sitzung.dart';
import 'anklagen.dart';
import 'haus_karte.dart';
import 'seite.dart';

/// Die Aussprache nach der Anklage: Alle stehen noch da, wo eben angeklagt wurde. Von wem erzählt wird, der tritt vor
/// und redet, die anderen hören zu; danach geht er zurück an seinen Platz.
class AussprachKarte extends HausKarte {
  AussprachKarte(super.sitzung, {String? dran}) : _dran = dran {
    if (dran != null) _vor[dran] = 1;
    final o = _abseits();
    stelleDetektiv(o.dx, o.dy, facing: (mitte - o).direction);
    beginne();
  }

  late final AnklageAufstellung aufstellung = AnklageKarte.platz(sitzung)!;

  /// Wo jeder steht, solange er nicht dran ist.
  late final Map<String, Offset> plaetze = () {
    final tot = super.ruhende.keys.toSet(), kern = sitzung.kernverdaechtige;
    final andere = [
      for (final f in daten.karte.figuren)
        if (!kern.contains(f.id) && daten.npcKennung[f.id] != null && !tot.contains(daten.npcKennung[f.id])) f.id,
    ];
    return {
      for (final (i, p) in kern.indexed) p: aufstellung.vorn[i],
      for (final (i, p) in aufstellung.dahinter.indexed) if (i < andere.length) andere[i]: p,
    };
  }();

  /// Vor der Reihe, ein Stück vom Detektiv weg.
  late final Offset mitte = Offset(
        aufstellung.vorn.fold(0.0, (n, p) => n + p.dx) / aufstellung.vorn.length,
        aufstellung.vorn.fold(0.0, (n, p) => n + p.dy) / aufstellung.vorn.length,
      ) +
      aufstellung.nachVorn * 0.9;

  /// Wo der Detektiv zuhört: ein Stück zur Seite, damit er im Bild niemanden verdeckt.
  Offset _abseits() {
    double links(Offset o) => o.dx - o.dy;
    final reihe = aufstellung.vorn.last - aufstellung.vorn.first, quer = reihe / reihe.distance;
    var beste = aufstellung.detektiv, wert = double.negativeInfinity;
    for (final q in const [0.0, 1.2, -1.2, 1.8, -1.8, 2.4, -2.4, 3.0, -3.0]) {
      for (final t in const [0.0, -0.6, 0.6]) {
        final o = aufstellung.detektiv + quer * q + aufstellung.nachVorn * t;
        if (!raster.canStand(o.dx, o.dy, Tuning.playerRadius) || raster.roomAtPos(o.dx, o.dy)?.id != raster.roomAtPos(mitte.dx, mitte.dy)?.id) continue;
        if (plaetze.values.any((p) => (p - o).distance < 1)) continue;
        final frei = [mitte, ...aufstellung.vorn].map((p) => (links(p) - links(o)).abs()).reduce((a, b) => a < b ? a : b);
        final w = (frei > 1.1 ? 1.1 : frei) - q.abs() * 0.08 - t.abs() * 0.1;
        if (w > wert) (beste, wert) = (o, w);
      }
    }
    return beste;
  }

  /// Wer vortritt: 0 am eigenen Platz, 1 vor den anderen.
  final Map<String, double> _vor = {};

  String? get dran => _dran;
  String? _dran;
  set dran(String? person) {
    if (person == _dran) return;
    _dran = person;
    if (bewegungReduziert) _vor.clear();
    if (person != null) _vor[person] = bewegungReduziert ? 1 : _vor[person] ?? 0;
    zeigeWelt();
  }

  /// Von ganz hinten ist der Weg länger.
  double _dauer(String person) => ((ziel(person) - plaetze[person]!).distance / 1.7).clamp(0.4, 2.2);

  /// Wohin [person] vortritt: gerade nach vorn, aber zur Mitte hin.
  Offset ziel(String person) {
    final platz = plaetze[person]!;
    final gerade = aufstellung.vorn.contains(platz) ? platz + aufstellung.nachVorn * 0.9 : mitte;
    return Offset.lerp(gerade, mitte, 0.5)!;
  }

  Offset _ort(String person) => Offset.lerp(plaetze[person], ziel(person), Curves.easeInOut.transform(_vor[person] ?? 0))!;

  @override
  void szenenSchritt(double sekunden) {
    super.szenenSchritt(sekunden);
    final dt = sekunden > 0.1 ? 0.1 : sekunden;
    for (final p in [..._vor.keys]) {
      final neu = (_vor[p]! + (p == _dran ? 1 : -1) * dt / _dauer(p)).clamp(0.0, 1.0);
      neu == 0 && p != _dran ? _vor.remove(p) : _vor[p] = neu;
    }
  }

  @override
  Map<String, Ruhestatt> get ruhende => const {};

  @override
  ({List<NpcView> npcs, Set<String> gehend}) figurenAnsicht() => (
    npcs: [for (final p in plaetze.keys) NpcView(id: daten.npcKennung[p]!, x: _ort(p).dx, y: _ort(p).dy, alive: true, talkingTo: sprichtMit(p) ? 'me' : null)],
    gehend: {for (final e in _vor.entries) if (e.key == _dran ? e.value < 1 : e.value > 0) daten.npcKennung[e.key]!},
  );

  @override
  bool sprichtMit(String figur) => _dran == figur && (_vor[figur] ?? 0) == 1;

  /// Wer dran ist, spricht zum Detektiv; alle anderen sehen ihn dabei an.
  @override
  double? blickVon(String npcId) {
    final id = kennung(npcId), wer = _dran;
    if (!plaetze.containsKey(id)) return null;
    if (id == wer) return _vor[id] == 1 ? aufstellung.nachVorn.direction : null;
    if (_vor.containsKey(id)) return null;
    final wohin = (wer == null || !plaetze.containsKey(wer) ? standort : _ort(wer)) - _ort(id);
    return wohin.distance < 0.05 ? null : wohin.direction;
  }

  @override
  String? spieltGerade(String npcId) {
    final id = kennung(npcId);
    if (bewegungReduziert || _vor.containsKey(id) && !sprichtMit(id)) return null;
    return (sprichtMit(id) ? Taetigkeit.reden : Taetigkeit.zuhoeren).name;
  }

  @override
  Offset? get kameraBlick => switch (_dran) { final p? when plaetze.containsKey(p) => ziel(p), _ => mitte };

  @override
  SzenenLicht? get licht => SzenenLicht(
    dunkel: 0.6,
    punkte: [
      ...dekoKerzen,
      SzenenLichtpunkt(mitte.dx - aufstellung.nachVorn.dx * 1.4, mitte.dy - aufstellung.nachVorn.dy * 1.4, z: 2.6, radius: 4.6, farbe: const Color(0xFFD69A5C)),
      if (_dran case final p? when plaetze.containsKey(p)) SzenenLichtpunkt(ziel(p).dx, ziel(p).dy, z: 2.2, radius: 2.6, farbe: const Color(0xFFFFE3B8)),
    ],
  );

  @override
  bool get jemandWichtigesNebenan => true;

  @override
  bool get eingabeGesperrt => true;

  @override
  Map<String, ZielArt> get wahl => const {};

  @override
  bool besetzt(int x, int y) => plaetze.values.any((o) => o.dx.floor() == x && o.dy.floor() == y);

  @override
  String? npcAktion(String npcId) => null;

  @override
  void send(Command command) {}
}

/// Das Bild dazu hinter dem Text der Auflösung. [dran]: von wem gerade erzählt wird.
class AussprachBild extends StatefulWidget {
  const AussprachBild({super.key, required this.sitzung, this.dran});

  final PartySitzung sitzung;
  final String? dran;

  static bool moeglich(PartySitzung s) => Umhoeren.an && AnklageKarte.passt(s);

  @override
  State<AussprachBild> createState() => _AussprachBildState();
}

class _AussprachBildState extends State<AussprachBild> {
  late final AussprachKarte _karte = AussprachKarte(widget.sitzung, dran: widget.dran);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _karte.bewegungReduziert = MBewegung.ruhig(context);
  }

  @override
  void didUpdateWidget(AussprachBild alt) {
    super.didUpdateWidget(alt);
    _karte.dran = widget.dran;
  }

  @override
  void dispose() {
    unawaited(_karte.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: LayoutBuilder(
      builder: (context, box) {
        final breit = MRahmen.doppelseite(context), rand = MediaQuery.paddingOf(context);
        return GameView(
          key: const ValueKey('aussprache'),
          session: _karte,
          steuerung: false,
          kameraPassend: true,
          sichtRand: SzenenRand(
            links: breit && widget.dran != null ? box.maxWidth * 0.26 : 0,
            // Das Bild steht oben über und reicht unten hinter den Text ([MFilmszene]).
            oben: rand.top + box.maxHeight * (breit ? 0.2 : 0.14),
            unten: box.maxHeight * (breit ? 0.12 : 0.1),
          ),
          umgebung: KartenAusschnitt.umgebung(context),
        );
      },
    ),
  );
}
