import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';

import '../../game/nebenbei.dart';
import '../../game/scene/figur_rig.dart' show fnv32;
import '../../game/szenen_erweiterung.dart';
import '../../game/tiere.dart';
import '../../game/welt_szene.dart';
import '../karten_quelle.dart';
import '../sitzung.dart';

/// Das Haus der Akte zum Herumlaufen, wenn allein gespielt wird: Man geht hin, wohin man will, und bleibt bei Leuten
/// stehen. Wen man dort findet und worum es geht, sagen die Unterklassen (Umhören, Begrüßen).
///
/// Die Karte ändert nichts am Fall.
abstract class HausKarte extends WeltSzene
    with NebenbeiSzene, MoebelgriffeSzene, TiereSzene
    implements GefuehrteSzene, SzenenSpiel, SzenenSpurensuche, SzenenGetuschel {
  HausKarte(this.sitzung, {super.klasse}) : super(sitzung.daten, SitzungsKartenQuelle(sitzung)) {
    besiedle(daten.szenario, samen: fnv32(daten.szenario.id), nachts: true);
  }

  final PartySitzung sitzung;
  Timer? _timer;

  /// Sekunden, seit die Karte läuft.
  @protected
  double zeit = 0;

  /// Stehen alle da, geht es los.
  @protected
  void beginne() {
    lasseLiegen();
    zeigeFall();
    zeigeWelt();
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) => zeigeWelt());
  }

  /// Wo der Detektiv steht.
  (double, double) get wo => (detektivX, detektivY);

  @protected
  Offset get standort => Offset(detektivX, detektivY);

  /// Steht gleich nebenan jemand, der wichtiger ist als jedes Möbel?
  @protected
  bool get jemandWichtigesNebenan;

  /// Liegt etwas über der Karte?
  bool verdeckt = false;

  // --- SzenenWahl ------------------------------------------------------------------------

  @override
  List<Offset> get kameraZiele => const [];

  @override
  bool get mitKellerFall => false;

  // --- SzenenSpiel -----------------------------------------------------------------------

  @override
  String? haelt(String npcId) => null;

  @override
  bool buecktSich(String npcId) => false;

  @override
  ({String auf, double blick})? sitzt(String npcId) => null;

  @override
  void szenenSchritt(double sekunden) {
    if (entsorgt) return;
    tiereSchritt(sekunden);
    zeit += sekunden > 0.1 ? 0.1 : sekunden;
  }

  // --- SzenenGetuschel: Ein Hallo im Vorbeigehen --------------------------------------------

  /// Wer gerade seinen Lieblingssatz sagt, und wie lange noch.
  ({String figur, double bis})? _sagt;

  /// Sagt [figur] gerade etwas zum Detektiv?
  @protected
  bool sagtEtwas(String figur) => _sagt?.figur == figur && zeit < _sagt!.bis;

  /// Der Lieblingssatz von [figur], wenn es einen gibt (der Gastgeber hat keinen).
  @protected
  String? satzVonGast(String figur) => sitzung.daten.steckbriefe?.je[figur]?.satz;

  @protected
  void gruesst(String figur, {double sekunden = 4}) {
    _sagt = (figur: figur, bis: zeit + sekunden);
    lasseLiegen();
    zeigeWelt();
  }

  @override
  @mustCallSuper
  String? getuschelVon(String npcId) {
    final id = kennung(npcId);
    return !eingabeGesperrt && sagtEtwas(id) ? satzVonGast(id) : null;
  }

  /// Kennung im Fall zur Figur auf der Karte.
  @protected
  String kennung(String npcId) => daten.kanonKennung[npcId] ?? npcId;

  // --- Eingabe ---------------------------------------------------------------------------

  @override
  String get detektivName => sitzung.personAmTisch('detective');

  @override
  String? get detektivGeschlecht => sitzung.detektivGeschlecht;

  @override
  bool get eingabeGesperrt => verdeckt || entsorgt;

  @override
  bool get haendeFrei => !eingabeGesperrt;

  /// Wo man gerade etwas angefasst oder zugehört hat und ab wann die Dinge dort Ruhe geben. Sonst rüttelte, wer nur
  /// eine Taste drückt, ewig am selben Schrank, statt zum Nächsten zu gehen. Wer sich bewegt, darf wieder alles.
  ({Offset ort, double ab})? _genug;

  @protected
  void lasseLiegen({double noch = 0}) => _genug = (ort: standort, ab: zeit + noch);

  /// Steht der Detektiv noch dort, wo er eben erst etwas getan hat?
  @protected
  bool get eben => switch (_genug) {
    (:final ort, :final ab) => zeit >= ab && (ort - standort).distance < 0.6,
    null => false,
  };

  bool get _liegtBrach => eben || jemandWichtigesNebenan;

  @override
  ({String name, String aktion})? dingAktion(int x, int y) => _liegtBrach && !sitztAuf(x, y) ? null : super.dingAktion(x, y);

  @override
  void benutzeDing(int x, int y) {
    super.benutzeDing(x, y);
    // Wer weiterdrückt, spielt sein Lied zu Ende.
    lasseLiegen(noch: 1.6);
  }

  @override
  bool npcUntersuchen(String npcId) => false;

  @override
  String? hotspotAktion(String hotspotId) => null;

  @override
  void move(double x, double y, double facing) {
    if (eingabeGesperrt || !x.isFinite || !y.isFinite || !facing.isFinite) return;
    detektivX = x;
    detektivY = y;
    detektivBlick = facing;
  }

  @override
  SzenenPose? get figurenPose => null;

  @override
  double get posenFortschritt => 0;

  @override
  Offset? get handlungsZiel => null;

  @override
  Future<void> dispose() async {
    if (entsorgt) return;
    _timer?.cancel();
    await super.dispose();
  }
}
