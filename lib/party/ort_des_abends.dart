import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart';

import '../game/game_view.dart';
import '../game/szenen_erweiterung.dart';
import '../game/welt_szene.dart';
import '../stil/stil.dart';
import 'karten_quelle.dart';
import 'sitzung.dart';

/// Was die Karte des Abends von der Welt zeigt: rechts neben den Papieren am PC, sonst unter ihnen.
abstract final class KartenAusschnitt {
  /// Breite der Papiere am linken Rand auf dem PC, samt Rand.
  static const dock = 440.0;

  static SzenenUmgebung umgebung(BuildContext context) {
    final f = MFarben.von(context);
    return SzenenUmgebung(mitte: Color.lerp(f.nachtOben, f.schein, 0.1)!, rand: f.grund);
  }
}

/// Der Tatort des Abends, wie ihn die Karte gleich zeigen wird, nur geschieht darin nichts: für den `Ortsvorbau`.
class OrtDesAbends extends WeltSzene implements GefuehrteSzene {
  OrtDesAbends._(PartySitzung sitzung) : super(sitzung.daten, SitzungsKartenQuelle(sitzung)) {
    zeigeFall();
    zeigeWelt();
  }

  /// `null` am langen Abend: Dessen Streifzug geht durch eigene Räume.
  static OrtDesAbends? zu(PartySitzung s) => s.lang && s.daten.hat('langfassung') ? null : OrtDesAbends._(s);

  /// Dieselbe Ansicht wie auf der Karte, nur ohne Hand und Ton.
  static Widget ansicht(BuildContext context, WeltSzene szene, ValueChanged<bool> bereit) {
    final rand = MediaQuery.paddingOf(context);
    return GameView(
      session: szene,
      steuerung: false,
      stumm: true,
      kameraPassend: true,
      sichtRand: MRahmen.doppelseite(context)
          ? SzenenRand(links: KartenAusschnitt.dock + rand.left, oben: rand.top + 24, unten: rand.bottom + 40)
          : SzenenRand(oben: rand.top + 170, unten: rand.bottom + 56),
      umgebung: KartenAusschnitt.umgebung(context),
      onBereit: bereit,
    );
  }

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
