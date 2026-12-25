import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart';

import '../game/szenen_erweiterung.dart';
import '../game/welt_szene.dart';
import 'karten_quelle.dart';
import 'sitzung.dart';

/// Der Tatort des Abends, wie ihn die Karte gleich zeigen wird, nur geschieht darin nichts: für den `Ortsvorbau`.
class OrtDesAbends extends WeltSzene implements GefuehrteSzene {
  OrtDesAbends._(PartySitzung sitzung) : super(sitzung.daten, SitzungsKartenQuelle(sitzung)) {
    zeigeFall();
    zeigeWelt();
  }

  /// `null` am langen Abend: Dessen Streifzug geht durch eigene Räume.
  static OrtDesAbends? zu(PartySitzung s) => s.lang && s.daten.hat('langfassung') ? null : OrtDesAbends._(s);

  @override
  bool get mitKellerFall => false;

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
  void move(double x, double y, double facing) {}

  @override
  void send(Command command) {}

  @override
  bool get eingabeGesperrt => true;

  @override
  SzenenPose? get figurenPose => null;

  @override
  double get posenFortschritt => 0;

  @override
  Offset? get handlungsZiel => null;

  @override
  void szenenSchritt(double sekunden) {}
}
