import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Was gerade geschehen ist, damit man es hört und liest.
enum Lupending { gleitet, glasDrunter, glasWeg, richtig, falsch, schon, alle, fertig }

/// Jemand auf dem Bild und was er trägt.
class Fotomensch {
  Fotomensch(Map<String, Object?> t)
    : wer = t.text('wer'),
      name = t.text('name'),
      text = t.text('text'),
      stueck = t.text('stueck', 'pulli'),
      stoff = t.text('stoff', 'baumwolle'),
      farbe = _farbe(t['farbe'], 0xFF6B6F78),
      unter = _farbe(t['unter'], 0xFFE9E4D8),
      unterstoff = t.text('unterstoff', 'baumwolle'),
      kopf = t.text('kopf'),
      kopfstoff = t.text('kopfstoff', 'strick'),
      kopffarbe = _farbe(t['kopffarbe'], 0xFF7C7F84),
      tuch = t['tuch'] == null ? null : _farbe(t['tuch'], 0xFFB0532E),
      muster = t.text('muster'),
      beiwerk = {
        for (final b in t.text('beiwerk').split(','))
          if (b.trim().isNotEmpty) b.trim(),
      },
      tut = t.text('tut'),
      blick = t.text('blick'),
      look = t['look'] is Map ? (t['look']! as Map).cast<String, Object?>() : null,
      gesucht = t.ja('gesucht');

  static int _farbe(Object? t, int sonst) => t is int ? 0xFF000000 | t : (int.tryParse('$t'.replaceFirst('#', ''), radix: 16) ?? sonst) | 0xFF000000;

  final String wer, name, text;

  /// `pulli`, `strickjacke`, `blazer`, `jacke`, `weste`, `latzhose`, `schuerze`, `hemd`, `kleid`, `kapuze` und woraus es ist.
  final String stueck, stoff, unterstoff, kopf, kopfstoff, muster, tut;
  final int farbe, unter, kopffarbe;
  final int? tuch;
  final Set<String> beiwerk;

  /// Worauf es ankommt, wenn es nicht der Leib ist: `kopf` oder `tuch`.
  final String blick;

  /// Für Leute, die es sonst nirgends gibt.
  final Map<String, Object?>? look;
  final bool gesucht;
  bool eingekreist = false;
}

/// Ein vergilbtes Gruppenbild, eine Lupe und ein blaues Glas. Durch die Lupe sieht man, woraus etwas gemacht ist, durch das blaue Glas, welche Farbe es
/// wirklich hat. Liegt das eine auf dem anderen, sieht man beides.
class StofflupeSpiel extends ChangeNotifier {
  StofflupeSpiel(this.szene) {
    leute = [for (final m in szene.liste('leute')) Fotomensch(m)];
    proben = [for (final p in szene.liste('proben')) (name: p.text('name'), stoff: p.text('stoff', 'baumwolle'), farbe: Fotomensch._farbe(p['farbe'], 0xFFDCD2BC))];
    ziele = [for (final m in leute) if (m.gesucht) m];
  }

  final Map<String, Object?> szene;
  late final List<Fotomensch> leute, ziele;
  late final List<({String name, String stoff, int farbe})> proben;

  /// Wo beide Gläser liegen und wohin sie gleiten, in Einheiten der Fläche.
  Offset lupe = Offset.zero, glas = Offset.zero, lupeHin = Offset.zero, glasHin = Offset.zero, glasPlatz = Offset.zero;

  /// Das blaue Glas steckt unter der Lupe und geht mit ihr mit.
  bool drunter = false;

  int tipps = 0, hilfe = 0, fehler = 0;

  /// Wen man gerade einkreist, und seit wann.
  Fotomensch? kreis;
  double seitKreis = 0;
  Fotomensch? zuletzt;
  bool geschafft = false, fertig = false;
  double seit = 0;

  int get gefunden => ziele.where((m) => m.eingekreist).length;
  Fotomensch? get naechster => ziele.where((m) => !m.eingekreist).firstOrNull;

  void lege({required Offset lupe, required Offset glas}) {
    this.lupe = lupeHin = lupe;
    this.glas = glasHin = glasPlatz = glas;
    drunter = false;
  }

  void lupeNach(Offset p, {bool gleich = false}) {
    lupeHin = p;
    if (gleich) lupe = p;
    notifyListeners();
  }

  void glasNach(Offset p, {bool gleich = false}) {
    drunter = false;
    glasHin = p;
    if (gleich) glas = p;
    notifyListeners();
  }

  /// Einmal angetippt schiebt es sich unter die Lupe, noch einmal, und es geht an seinen Platz zurück.
  Lupending glasTippen() {
    drunter = !drunter;
    if (!drunter) glasHin = glasPlatz;
    notifyListeners();
    return drunter ? Lupending.glasDrunter : Lupending.glasWeg;
  }

  Lupending? kreiseEin(Fotomensch m) {
    if (geschafft || kreis != null) return null;
    zuletzt = m;
    if (m.eingekreist) return Lupending.schon;
    kreis = m;
    seitKreis = 0;
    notifyListeners();
    if (!m.gesucht) {
      fehler++;
      return Lupending.falsch;
    }
    m.eingekreist = true;
    hilfe = 0;
    if (naechster != null) return Lupending.richtig;
    geschafft = true;
    seit = 0;
    return Lupending.alle;
  }

  /// So lange zieht der Stift seinen Kreis, und so lange bleibt ein falscher stehen.
  static const zieht = 0.7, bleibt = 1.9;

  void schritt(double dt, void Function(Lupending was) melde) {
    double hin(double von, double bis, double je) => von + (bis - von) * (1 - math.exp(-dt * je));
    lupe = Offset(hin(lupe.dx, lupeHin.dx, 9), hin(lupe.dy, lupeHin.dy, 9));
    final g = drunter ? lupe : glasHin;
    glas = Offset(hin(glas.dx, g.dx, 14), hin(glas.dy, g.dy, 14));
    if (kreis case final k?) {
      seitKreis += dt;
      if (seitKreis > (k.gesucht ? zieht : bleibt)) kreis = null;
    }
    if (geschafft && !fertig) {
      seit += dt;
      if (seit > 2.6) {
        fertig = true;
        melde(Lupending.fertig);
      }
    }
  }

  /// Erst ein Rat, dann leuchtet jemand, dann kreist der Tipp selbst ein.
  Lupending? tipp() {
    final n = naechster;
    if (n == null || kreis != null) return null;
    tipps++;
    hilfe++;
    notifyListeners();
    return hilfe >= 3 ? kreiseEin(n) : null;
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(geschafft: geschafft, guete: math.max(1, 3 - (fehler + tipps > 2 ? 1 : 0) - (fehler + tipps > 6 ? 1 : 0)));
}
