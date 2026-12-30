import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart';

import '../../game/scene/figur_rig.dart' show Taetigkeit;
import '../../game/szenen_erweiterung.dart';
import '../../l10n/sprache.dart';
import '../sitzung.dart';
import 'haus_karte.dart';

/// Die Vorstellung zum Hingehen: Wer allein spielt, läuft vor dem Abend durchs Haus und sagt allen Hallo. Wer noch
/// nicht begrüßt ist, winkt einem zu; danach sagt er seinen Lieblingssatz, so oft man mag.
///
/// Passiert ist hier noch nichts: Niemand liegt irgendwo.
class BegruessKarte extends HausKarte implements SzenenSpurensuche {
  BegruessKarte(super.sitzung, {required this.onBegruessen, super.klasse}) {
    beginne();
  }

  /// Der Detektiv steht vor jemandem, der sich gleich vorstellt.
  final void Function(String figur) onBegruessen;

  /// Wer sich heute vorstellt, in der Reihenfolge des Abends.
  static List<String> gaeste(PartySitzung s) => [
    for (final x in s.einstimmungSchritte)
      if (x.teil == EinstimmungTeil.vorstellung && x.figur != null && x.figur != Besetzung.detektiv) x.figur!,
  ];

  /// Trifft man auf dieser Karte alle, die sich vorstellen?
  static bool passt(PartySitzung s) {
    final da = {for (final f in s.daten.karte.figuren) if (s.daten.npcKennung[f.id] != null) f.id}, leute = gaeste(s);
    return leute.isNotEmpty && leute.every(da.contains);
  }

  late final List<String> leute = gaeste(sitzung);

  /// Wer noch auf ein Hallo wartet.
  Iterable<String> get offene => leute.where((f) => !sitzung.begruesst.contains(f));

  /// Wer sich gerade vorstellt. Solange läuft der Detektiv nicht herum.
  String? get dran => _dran;
  String? _dran;
  set dran(String? figur) {
    if (figur != null) stehAuf();
    if (figur == null && _dran != null) {
      gruesst(_dran!, sekunden: 5);
    }
    _dran = figur;
    zeigeWelt();
  }

  late final Map<String, Offset> _orte = {for (final f in daten.karte.figuren) f.id: Offset(f.x, f.y)};

  /// Der Nächste, der noch auf ein Hallo wartet, wenn er nah genug ist, um herzuwinken.
  String? get _winkt {
    String? wer;
    var weit = 7.0;
    for (final f in offene) {
      final d = (_orte[f]! - standort).distance;
      if (d < weit) (wer, weit) = (f, d);
    }
    return wer;
  }

  @override
  Map<String, Ruhestatt> get ruhende => const {};

  @override
  ({List<NpcView> npcs, Set<String> gehend}) figurenAnsicht() => (
    npcs: [
      for (final e in _orte.entries)
        if (daten.npcKennung[e.key] case final npc?)
          if (_lebtHier(e.key)) NpcView(id: npc, x: e.value.dx, y: e.value.dy, alive: true, talkingTo: sprichtMit(e.key) ? 'me' : null),
    ],
    gehend: const {},
  );

  /// Wen der Fall später am Boden findet, der stellt sich nicht vor und steht auch nicht herum.
  bool _lebtHier(String figur) => !super.ruhende.containsKey(daten.npcKennung[figur]);

  @override
  bool sprichtMit(String figur) => _dran == figur;

  /// Wer sich nicht eigens vorstellt, grüßt wenigstens zurück.
  @override
  String satzVonGast(String figur) => super.satzVonGast(figur) ?? oberflaeche.begruessen_zurueck;

  @override
  Map<String, ZielArt> get wahl => eingabeGesperrt ? const {} : {for (final f in offene) daten.npcKennung[f]!: ZielArt.person};

  @override
  WahlZiele get wahlZiele {
    final gold = {for (final f in offene) daten.npcKennung[f]!};
    return (gold: gold, genannt: gold.isNotEmpty);
  }

  @override
  Offset? get kameraBlick => _dran == null ? null : _orte[_dran];

  @override
  double? blickVon(String npcId) {
    final id = kennung(npcId), ort = _orte[id];
    if (ort == null) return null;
    final hin = standort - ort;
    return id == _dran || id == _winkt || sagtEtwas(id) || hin.distance < 2.2 ? hin.direction : null;
  }

  @override
  String? spieltGerade(String npcId) {
    if (bewegungReduziert) return null;
    final id = kennung(npcId);
    if (id == _dran || sagtEtwas(id)) return Taetigkeit.reden.name;
    // Zwei Sekunden winken, zwei Sekunden warten, ob es jemand gesehen hat.
    return !eingabeGesperrt && id == _winkt && zeit % 4 < 2.2 ? Taetigkeit.winken.name : null;
  }

  @override
  bool get jemandWichtigesNebenan => offene.any((f) => (_orte[f]! - standort).distance < 2.8);

  @override
  bool get eingabeGesperrt => _dran != null || super.eingabeGesperrt;

  @override
  bool besetzt(int x, int y) => _orte.entries.any((e) => _lebtHier(e.key) && e.value.dx.floor() == x && e.value.dy.floor() == y);

  @override
  String? npcAktion(String npcId) {
    final id = kennung(npcId);
    // Wer nur eine Taste drückt, soll nicht ewig denselben grüßen, statt zum Nächsten zu gehen.
    return eingabeGesperrt || sagtEtwas(id) || (eben && !offene.contains(id)) ? null : oberflaeche.begruessen_hallo;
  }

  @override
  void send(Command command) {
    if (eingabeGesperrt || command is! Interact) return;
    final id = kennung(command.target), ort = _orte[id];
    if (ort == null) return;
    final hin = ort - standort;
    if (hin.distance > 0.1) detektivBlick = hin.direction;
    if (offene.contains(id)) return onBegruessen(id);
    // Man kennt sich schon.
    gruesst(id);
  }
}
