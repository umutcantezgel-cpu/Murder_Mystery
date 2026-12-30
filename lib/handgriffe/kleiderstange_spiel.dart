import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Eine Zeile der Quittung: was verliehen ist und wie oft.
class Stangenzeile {
  Stangenzeile(this.nr, Map<String, Object?> j) : text = '${j['text']}', zahl = (j['zahl'] as num?)?.toInt() ?? 1;

  final int nr;
  final String text;
  final int zahl;
}

/// Ein Bügel ohne Kostüm. Etwas ist hängen geblieben, und am Schildchen steht eine Notiz, nur nicht, was hier hing.
class Schildchen {
  Schildchen(this.nr, Map<String, Object?> j)
    : was = '${j['was']}',
      name = '${j['name']}',
      text = '${j['text']}',
      zu = (j['zu'] as num?)?.toInt(),
      boden = j['boden'] == true;

  final int nr;
  final String was, name, text;

  /// Zu dieser Zeile gehört es. Ohne Zeile steht es nicht auf der Quittung.
  final int? zu;

  /// Es liegt auf dem Boden, der Bügel ist fort.
  final bool boden;

  /// Hier steckt es, der wievielte Platz der Zeile, und seit wann.
  int? sitzt, platz;
  double seit = 0;
}

enum Stangending { zeigt, steckt, falsch, voll, gefunden, fertig }

/// Bügel an der Stange durchgehen und jedes Schildchen an seine Zeile stecken, bis eines übrig bleibt.
class StangenSpiel extends ChangeNotifier {
  StangenSpiel(this.szene) {
    schilder = [for (final (i, s) in szene.liste('schilder').indexed) Schildchen(i, s)];
    zeilen = [for (final (i, z) in szene.liste('zeilen').indexed) Stangenzeile(i, z)];
    haengen = [for (final s in schilder) if (!s.boden) s];
    lage = [for (var i = 0; i < haengen.length; i++) haengen.length < 2 ? 0.5 : i / (haengen.length - 1)];
    winkel = List.filled(haengen.length, 0.0);
    schwung = [for (var i = 0; i < haengen.length; i++) 0.5 + 0.2 * (i % 3)];
  }

  final Map<String, Object?> szene;
  late final List<Schildchen> schilder, haengen;
  late final List<Stangenzeile> zeilen;

  /// Wo ein Bügel an der Stange hängt, null bis eins, und wie er schaukelt.
  late final List<double> lage, winkel, schwung;

  /// So viel Platz braucht der Bügel, den man gerade ansieht, als Teil der Stange.
  double luecke = 0.2;

  /// Dieses Schildchen hält man in der Hand.
  Schildchen? offen;
  double seitOffen = 9, seitFalsch = 9, seitGanz = 0;
  int? falscheZeile;
  bool _gefunden = false;
  int fehler = 0, tipps = 0, hilfe = 0;

  bool get geschafft => _gefunden;
  bool get fertig => geschafft && seitGanz > 1.6;
  HandgriffErgebnis get ergebnis => HandgriffErgebnis(geschafft: geschafft, guete: math.max(1, 3 - (fehler + tipps > 2 ? 1 : 0) - (fehler + tipps > 6 ? 1 : 0)));

  Iterable<Schildchen> in_(int zeile) => schilder.where((s) => s.sitzt == zeile);
  bool voll(int zeile) => in_(zeile).length >= zeilen[zeile].zahl;
  int get erledigt => schilder.where((s) => s.sitzt != null).length;
  int get gesamt => zeilen.fold(0, (a, z) => a + z.zahl);

  /// Was am Ende niemand geliehen hat.
  Schildchen get rest => schilder.firstWhere((s) => s.zu == null);

  /// Schiebt die anderen beiseite und nimmt das Schildchen von [s] in die Hand.
  Stangending? zeige(Schildchen s) {
    if (geschafft || s == offen || s.sitzt != null) return null;
    offen = s;
    seitOffen = 0;
    hilfe = 0;
    final i = haengen.indexOf(s);
    if (i >= 0) {
      for (var j = 0; j < haengen.length; j++) {
        schwung[j] += (j < i ? -1 : (j > i ? 1 : 0.4)) * 2.4 / (1 + (j - i).abs() * 0.5);
      }
    }
    notifyListeners();
    return Stangending.zeigt;
  }

  /// Steckt das Schildchen in der Hand an eine Zeile.
  Stangending? stecke(int zeile) {
    final s = offen;
    if (geschafft || s == null) return null;
    hilfe = 0;
    if (s.zu != zeile || voll(zeile)) {
      final war = voll(zeile);
      falscheZeile = zeile;
      seitFalsch = 0;
      fehler++;
      final i = haengen.indexOf(s);
      if (i >= 0) schwung[i] += 4;
      notifyListeners();
      return war ? Stangending.voll : Stangending.falsch;
    }
    s
      ..platz = in_(zeile).length
      ..sitzt = zeile
      ..seit = 0;
    offen = null;
    if (erledigt == gesamt) {
      _gefunden = true;
      offen = rest;
      seitOffen = 0;
      notifyListeners();
      return Stangending.gefunden;
    }
    notifyListeners();
    return Stangending.steckt;
  }

  Stangending? tipp() {
    if (geschafft) return null;
    if (hilfe == 0) {
      tipps++;
      hilfe = 1;
      notifyListeners();
      return null;
    }
    final s = offen;
    if (s == null || s.zu == null) return zeige(naechstes);
    return stecke(s.zu!);
  }

  /// Dieses Schildchen schlägt ein Tipp vor.
  Schildchen get naechstes => schilder.firstWhere((s) => s.sitzt == null && s.zu != null, orElse: () => rest);

  /// Wohin ein Bügel rutscht: Um den offenen ist Platz, die anderen drängen sich.
  double ziel(int i) {
    final n = haengen.length, k = offen == null ? -1 : haengen.indexOf(offen!);
    if (n < 2) return 0.5;
    if (k < 0) return i / (n - 1);
    final mitte = (k / (n - 1)).clamp(k == 0 ? 0.0 : luecke, k == n - 1 ? 1.0 : 1 - luecke);
    if (i == k) return mitte;
    return i < k ? (k == 1 ? 0.0 : (mitte - luecke) * i / (k - 1)) : (k == n - 2 ? 1.0 : mitte + luecke + (1 - mitte - luecke) * (i - k - 1) / (n - k - 2));
  }

  bool schritt(double dt, void Function(Stangending was) melde) {
    seitOffen += dt;
    seitFalsch += dt;
    for (final s in schilder) {
      if (s.sitzt != null) s.seit += dt;
    }
    for (var i = 0; i < haengen.length; i++) {
      final weg = (ziel(i) - lage[i]) * (1 - math.exp(-dt * 9));
      lage[i] += weg;
      schwung[i] += -winkel[i] * 46 * dt - schwung[i] * 1.5 * dt - weg * 9;
      winkel[i] = (winkel[i] + schwung[i] * dt).clamp(-0.6, 0.6);
    }
    if (geschafft && seitGanz < 5) {
      final zu = fertig;
      seitGanz += dt;
      if (fertig && !zu) melde(Stangending.fertig);
    }
    notifyListeners();
    return true;
  }
}
