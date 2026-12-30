// Zeichen der laufenden Wahl auf der Karte: Personen und Orte der Entscheidung
// tragen einen Anstecker, ein gelesener Fund und Pech melden je genau einen
// Ausgang, und nichts davon hängt vom Täter-Pfad ab.
import 'dart:ui' show Canvas, PictureRecorder, Rect;

import 'package:flame/game.dart' show Vector2;
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/mordakte_game.dart';
import 'package:mordakte/game/scene/wahl_zeichen.dart';
import 'package:mordakte/party/karte_session.dart';
import 'package:mordakte/party/karten_aktion.dart';
import 'package:mordakte/party/sitzung.dart';
import 'package:mordakte_core/mordakte_core.dart';
import 'package:mordakte_core/runden.dart';

import 'hilfe.dart';
import 'klasse_hilfe.dart';

void _bisZugphaseEndet(PartySitzung s, PartyKartenSession k) {
  for (var i = 0; i < 900 && s.zug?.phase == RundenZugPhase.aktion; i++) {
    k.szenenSchritt(1 / 60);
  }
}

void main() {
  test('Zur Wahl steht genau, was die Entscheidung anbietet, in jedem Pfad gleich', () {
    Map<String, ZielArt>? erste;
    for (final pfad in akteDaten('gewoelbe').kanon.pfade) {
      final s = PartySitzung(akteDaten('gewoelbe'), wuerfel: const FesterWuerfel.neutral());
      s.einrichten(rollen: 6, detektiv: 'w', code: FallCode.fuerPfad(pfad, s.kanon.pfade).code);
      spieleBis(s, PartyPhase.entscheidungen);
      final k = PartyKartenSession(s);
      addTearDown(k.dispose);
      final z = k.kartenZustand;
      expect(k.wahl, hasLength(z.offen.length + z.ansprechbar.length));
      expect(k.wahl.keys, containsAll(z.offen.keys));
      expect(k.ausgang, isNull);
      expect(k.wahl, erste ??= k.wahl, reason: pfad);
    }
  });

  test('Ein gelesener Fund meldet einen Ausgang am Ort, während des Zugs steht nichts zur Wahl', () {
    final s = neueSitzung(rollen: 4);
    spieleBis(s, PartyPhase.entscheidungen, runde: 2);
    final k = PartyKartenSession(s);
    addTearDown(k.dispose);
    final option = s.laufendeEntscheidung!.richtig[s.spiel.pfad]!;
    final ziel = s.karte.ziele[option]!;
    s.schlageVor(option);
    s.bestaetigen();
    expect(k.wahl, isEmpty);
    _bisZugphaseEndet(s, k);
    s.wuerfeln();
    expect(k.ausgang, isNull, reason: 'Die Fundkarte liegt noch vor der Szene');
    s.fundGelesen();
    final a = k.ausgang!;
    expect((a.nummer, a.gelungen, a.person), (1, true, false));
    expect(a.ort, Offset(ziel.x! + 0.5, ziel.y! + 0.5));
    k.zeigeFall();
    expect(k.ausgang!.nummer, 1, reason: 'derselbe Fund zählt nur einmal');
    expect(k.caseView.value!.hotspots[ziel.hotspot], HotspotState.searched);
  });

  test('Abstecher tragen ein leises Auge und lassen sich antippen; Vorschlag und Weg sind zu sehen', () {
    final s = PartySitzung(klassenDaten('schlosskeller'), wuerfel: const FesterWuerfel.neutral());
    s.kartenAnlegen(abstecher: abstecherVon('schlosskeller'));
    s.einrichten(rollen: 6, detektiv: 'w', code: FallCode.fuerPfad(s.kanon.pfade.first, s.kanon.pfade).code);
    spieleBis(s, PartyPhase.entscheidungen);
    final k = PartyKartenSession(s);
    addTearDown(k.dispose);
    // Solange die Zeit für die Entscheidungen gebraucht wird, ist kein Abstecher offen.
    while (s.abstecherOffen.isEmpty && s.laufendeEntscheidung != null) {
      final option = s.laufendeEntscheidung!.richtig[s.spiel.pfad]!;
      s.schlageVor(option);
      expect(k.vorgemerkt, k.kennungVon(option));
      expect(k.wegzeichen, isEmpty);
      s.bestaetigen();
      expect(k.vorgemerkt, isNull);
      k.szenenSchritt(1 / 60);
      expect(k.laufWeg.isNotEmpty, k.detektivGeht);
      _bisZugphaseEndet(s, k);
      expect(k.laufWeg, isEmpty);
      if (s.zug!.phase == RundenZugPhase.wurf) s.wuerfeln();
      s.fundGelesen();
    }
    expect(s.abstecherOffen, isNotEmpty);
    expect(k.wegzeichen.map((z) => (z.id, z.bild, z.wichtig)), [for (final a in s.abstecherOffen) (a.id, Handlungsbild.umsehen, false)]);
    expect(k.wegzeichenGewaehlt(s.abstecherOffen.first.id), isFalse, reason: 'noch hört niemand zu');
    String? getippt;
    k.onAbstecher = (id) => getippt = id;
    expect(k.wegzeichenGewaehlt(s.abstecherOffen.first.id), isTrue);
    expect(getippt, s.abstecherOffen.first.id);
  });

  test('Pech zeigt den Spuk erst, wenn der Tisch weitermacht', () {
    final s = neueSitzung(rollen: 4, wuerfel: const FesterWuerfel.pech());
    spieleBis(s, PartyPhase.entscheidungen, runde: 2);
    final k = PartyKartenSession(s);
    addTearDown(k.dispose);
    s.schlageVor(s.laufendeEntscheidung!.richtig[s.spiel.pfad]!);
    s.bestaetigen();
    _bisZugphaseEndet(s, k);
    s.wuerfeln();
    expect(k.ausgang, isNull);
    s.tischruf(Tischruf.umweg);
    expect((k.ausgang!.nummer, k.ausgang!.gelungen), (1, false));
  });

  test('Die Punktspur liegt fest auf dem Weg: Beim Laufen verschwinden nur Punkte am Anfang', () {
    const weg = [Offset(3, 1), Offset(3, 4)];
    final vorher = WahlZeichen.spurPunkte(const Offset(1, 1), weg);
    final nachher = WahlZeichen.spurPunkte(const Offset(2, 1), weg);
    expect(nachher.length, lessThan(vorher.length));
    for (var i = 0; i < nachher.length; i++) {
      expect((nachher[i] - vorher[i]).distance, lessThan(1e-9));
    }
    expect(WahlZeichen.spurPunkte(const Offset(1, 1), const []), isEmpty);
  });

  test('Was nicht im Bild ist, bekommt einen Wegweiser, und Antippen führt hin', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    final s = PartySitzung(akteDaten('ravensmoor'), wuerfel: const FesterWuerfel.neutral());
    s.einrichten(rollen: 6, detektiv: 'w', code: FallCode.fuerPfad(s.kanon.pfade.first, s.kanon.pfade).code);
    spieleBis(s, PartyPhase.entscheidungen, runde: 3);
    final k = PartyKartenSession(s);
    addTearDown(k.dispose);
    // Ein kleines Hochformat: Vom Salon aus liegen Ziele außerhalb.
    final game = MordakteGame(session: k)..onGameResize(Vector2(320, 480));
    addTearDown(game.dispose);
    for (var i = 0; i < 3; i++) {
      game.update(1 / 60);
    }
    game.stick = const Offset(0.001, 0.06);
    game.update(1 / 60);
    game.stick = Offset.zero;
    final bild = PictureRecorder();
    game.render(Canvas(bild));
    bild.endRecording().dispose();
    expect(game.wegweiser, isNotEmpty);
    for (final w in game.wegweiser) {
      expect(k.wahl.keys, contains(w.id));
      expect(const Rect.fromLTWH(0, 0, 320, 480).contains(w.mitte), isTrue);
    }
    final ziel = game.wegweiser.first;
    expect(game.tippen(ziel.mitte), isTrue);
    final ende = game.tippWeg!.last;
    expect((ende - ziel.ort).distance, lessThan(Tuning.interactRange), reason: 'Der Weg endet in Reichweite des Ziels');
    // Unterwegs gleitet der Wegweiser am Rand entlang. Wer ihn eben noch dort gesehen hat, trifft ihn trotzdem.
    var gewandert = 0.0;
    for (var i = 0; i < 90 && gewandert < 40; i++) {
      game.update(1 / 60);
      final rec = PictureRecorder();
      game.render(Canvas(rec));
      rec.endRecording().dispose();
      final jetzt = game.wegweiser.where((w) => w.id == ziel.id).firstOrNull;
      if (jetzt == null) break;
      final d = (jetzt.mitte - ziel.mitte).distance;
      if (d > gewandert && i < 55) gewandert = d;
      // Steht dort inzwischen ein anderer Wegweiser, gilt der.
      if (d >= 24 && i < 55 && !game.wegweiser.any((w) => (w.mitte - ziel.mitte).distance < 45)) expect(game.zielUnter(ziel.mitte), ziel.id, reason: 'Nach $i Bildern, $d Punkte weiter');
    }
    expect(gewandert, greaterThan(24), reason: 'Sonst prüft das hier nichts.');
  });

  test('Der Detektiv steht neben dem Ziel, nicht davor', () {
    expect(KartenAktion.imWeg(1, 1), greaterThan(KartenAktion.imWeg(1, 0)));
    expect(KartenAktion.imWeg(-1, -1), greaterThan(KartenAktion.imWeg(1, -1)));
    expect(KartenAktion.imWeg(0, 1), 0);
  });
}
