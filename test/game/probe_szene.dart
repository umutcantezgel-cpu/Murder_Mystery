import 'dart:ui';

import 'package:mordakte/game/szenen_erweiterung.dart';
import 'package:mordakte/game/welt_szene.dart';
import 'package:mordakte/party/daten.dart';
import 'package:mordakte/party/karten_quelle.dart';
import 'package:mordakte_core/mordakte_core.dart';
import 'package:mordakte_core/runden.dart' hide KartenQuelle;

/// Freie Szene ohne Abend, wie sie ein Ermittlungskapitel benutzt: Der
/// Detektiv läuft, und jedes Ding aus [benutzbar] lässt sich anfassen.
class ProbeSzene extends WeltSzene implements GefuehrteSzene {
  ProbeSzene(PartyDaten daten, {(double, double)? start}) : super(daten, const _KeinAbend()) {
    if (start != null) stelleDetektiv(start.$1, start.$2);
    zeigeFall();
  }

  @override
  final Map<(int, int), DingStand> dinge = {};
  final Map<(int, int), String> benutzbar = {};
  final List<(int, int)> benutzt = [];

  /// Wer in der Szene steht (Kennung im Renderer → Platz); `null`: alle.
  Map<String, (double, double)>? leute;

  SzenenLicht? beleuchtung;

  void versetze(double x, double y) => stelleDetektiv(x, y);

  @override
  ({String name, String aktion})? dingAktion(int x, int y) => switch (benutzbar[(x, y)]) { null => null, final a => (name: 'Ding', aktion: a) };

  @override
  void benutzeDing(int x, int y) => benutzt.add((x, y));

  @override
  ({List<NpcView> npcs, Set<String> gehend}) figurenAnsicht() => leute == null
      ? super.figurenAnsicht()
      : (npcs: [for (final MapEntry(:key, :value) in leute!.entries) NpcView(id: key, x: value.$1, y: value.$2, alive: true)], gehend: const {});

  @override
  bool get mitKellerFall => false;

  @override
  SzenenLicht? get licht => beleuchtung ?? super.licht;

  @override
  String get detektivName => '';

  @override
  List<Offset> get kameraZiele => const [];

  @override
  String? npcAktion(String npcId) => null;

  @override
  bool npcUntersuchen(String npcId) => false;

  @override
  String? hotspotAktion(String hotspotId) => null;

  @override
  void move(double x, double y, double facing) {
    detektivX = x;
    detektivY = y;
    detektivBlick = facing;
  }

  @override
  void send(Command command) {}

  @override
  bool get eingabeGesperrt => false;

  @override
  SzenenPose? get figurenPose => null;

  @override
  double get posenFortschritt => 0;

  @override
  Offset? get handlungsZiel => null;

  @override
  void szenenSchritt(double sekunden) {}
}

class _KeinAbend implements KartenQuelle {
  const _KeinAbend();

  @override
  PartyPhase get phase => PartyPhase.intro;

  @override
  int get runde => 1;

  @override
  Entscheidung? get laufendeEntscheidung => null;

  @override
  Map<String, String> get gewaehlt => const {};

  @override
  RundenZug? get zug => null;

  @override
  List<AbstecherOrt> get abstecherOffen => const [];
}
