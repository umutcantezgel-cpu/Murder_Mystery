import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../stil/mappe/material.dart' show MaterialZufall;
import 'abdruck_spiel.dart' show samenAus;
import 'handgriff.dart';

/// Regeln am Drehrad eines Tresors. Entweder lauscht man: Dreht man langsam in
/// die richtige Richtung, klickt es an der gesuchten Stelle laut. Oder man kennt
/// die Folge aus dem Fall und stellt sie ein; geprüft wird erst am Schluss.
class TresorSpiel extends ChangeNotifier {
  TresorSpiel(this.szene) {
    zeichen = szene.ja('buchstaben') ? [for (var i = 0; i < 26; i++) String.fromCharCode(65 + i)] : null;
    marken = zeichen?.length ?? szene.ganz('marken', 100).clamp(20, 100);
    folge = [
      for (final w in (szene['folge'] as List?) ?? const [])
        if (w is num) w.round() % marken else if (zeichen case final z? when z.contains(w)) z.indexOf(w as String),
    ];
    final z = MaterialZufall(samenAus(szene.text('id', 'tresor')));
    // Taube Stellen klingen fast richtig, aber dumpfer.
    taub = [
      for (final f in folge) {for (var i = 0; i < 2; i++) (f + marken * (0.2 + 0.28 * i + z.zwischen(0, 0.16))).round() % marken},
    ];
    _z = z;
  }

  final Map<String, Object?> szene;

  /// Buchstaben statt Zahlen auf dem Rad.
  late final List<String>? zeichen;
  late final int marken;
  late final List<int> folge;
  late final List<Set<int>> taub;
  late final MaterialZufall _z;

  bool get lauscht => szene.ja('gehoer', true);

  /// Welche Marke oben steht, stufenlos und ohne Grenze.
  double stand = 0;
  final List<int> genommen = [];

  /// Die letzten Ausschläge, der neueste zuletzt.
  final List<double> ausschlag = List.filled(64, 0, growable: true);
  int fehler = 0, tipps = 0;
  (int, int)? tippFeld;
  double _tempo = 0, _gedreht = 0;

  bool get offen => genommen.length == folge.length && folge.isNotEmpty;

  /// Abwechselnd rechts und links herum, wie an einem echten Tresor.
  bool get nachRechts => genommen.length.isEven;
  int get marke => stand.round() % marken;
  bool get zuSchnell => lauscht && _tempo > 34;
  String zeige(int m) => zeichen?[m % marken] ?? '${m % marken}';

  /// Abstand auf dem Rad, kürzester Weg.
  int abstand(int a, int b) {
    final d = (a - b).abs() % marken;
    return math.min(d, marken - d);
  }

  /// Dreht das Rad um [um] Marken (positiv: nach rechts). Liefert den lautesten
  /// Ausschlag dieses Schritts, `null`, wenn keine Marke vorbeikam.
  double? drehe(double um) {
    if (offen || um == 0) return null;
    final alt = stand;
    // Rechts herum laufen die Marken unter dem Pfeil rückwärts.
    stand -= um;
    _gedreht += um.abs();
    double? laut;
    final n = (stand.round() - alt.round()).abs(), dir = stand > alt ? 1 : -1;
    for (var i = 1; i <= math.min(n, marken); i++) {
      final a = _hoere((alt.round() + dir * i) % marken, um > 0);
      ausschlag
        ..removeAt(0)
        ..add(a);
      laut = math.max(laut ?? 0, a);
    }
    notifyListeners();
    return laut;
  }

  double _hoere(int m, bool rechts) {
    final rauschen = 0.06 + _z.naechste() * 0.1;
    if (!lauscht) return rauschen;
    if (zuSchnell) return 0.1 + _z.naechste() * 0.45;
    if (rechts != nachRechts) return rauschen;
    final d = abstand(m, folge[genommen.length]);
    if (d == 0) return 1;
    if (d < 3) return 0.34 - d * 0.08 + rauschen;
    return taub[genommen.length].contains(m) ? 0.52 : rauschen;
  }

  /// Einmal je Bild: misst, wie schnell gedreht wird.
  void takt(double dt) {
    if (dt <= 0) return;
    _tempo += (_gedreht / dt - _tempo) * (1 - math.exp(-dt * 9));
    _gedreht = 0;
  }

  /// Nimmt die Marke unter dem Pfeil. Beim Lauschen sagt das Spiel sofort, ob
  /// sie stimmt (mit einer Marke Spielraum), sonst erst nach der letzten.
  bool nimm() {
    if (offen) return false;
    final i = genommen.length;
    if (lauscht) {
      if (abstand(marke, folge[i]) > 1) {
        fehler++;
        return false;
      }
      genommen.add(folge[i]);
      stand = stand.round() + _bis(folge[i]).toDouble();
    } else {
      genommen.add(marke);
      if (genommen.length == folge.length && [for (var k = 0; k < folge.length; k++) abstand(genommen[k], folge[k])].any((d) => d > 0)) {
        genommen.clear();
        fehler++;
        notifyListeners();
        return false;
      }
    }
    tippFeld = null;
    notifyListeners();
    return true;
  }

  int _bis(int ziel) {
    final d = (ziel - stand.round()) % marken;
    return d > marken / 2 ? d - marken : d;
  }

  /// Engt die gesuchte Stelle ein.
  void tipp() {
    if (offen) return;
    tipps++;
    final f = folge[genommen.length], weit = lauscht ? math.max(2, marken ~/ 16) : 0, versatz = lauscht ? (_z.naechste() * weit).round() : 0;
    tippFeld = ((f - weit + versatz) % marken, (f + versatz + (lauscht ? 1 : 0)) % marken);
    notifyListeners();
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(
    geschafft: offen,
    guete: !offen ? 0 : (tipps == 0 && fehler < 2 ? 3 : (tipps + fehler < 5 ? 2 : 1)),
    gefunden: {if (offen && szene.text('id').isNotEmpty) szene.text('id')},
  );
}
