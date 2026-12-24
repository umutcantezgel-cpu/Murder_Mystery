import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

enum Waagereignis { plumps, runter, raste, gewogen, geschafft }

/// Eine Teppichrolle: was im Buch steht und was sie wirklich wiegt.
class Waagerolle {
  Waagerolle(Map<String, Object?> d, int i)
    : nr = d.ganz('nr', i + 1),
      buch = d.ganz('buch', 10),
      wiegt = d.ganz('wiegt', d.ganz('buch', 10)),
      farbe = d.text('farbe', const ['3f5f8a', '5a7a52', 'a8483e', 'b8843a', '6e4a6e', '3e7a78'][i % 6]),
      text = d.text('text');

  final int nr, buch, wiegt;
  final String farbe, text;
}

/// Eine große Waage mit zwei Laufgewichten, eins für die Zehner und eins für die Einer. Jemand sitzt darauf und geht nicht
/// herunter. Eine von den Rollen wiegt nicht, was im Buch steht; man legt sie auf, bringt den Balken ins Gleichgewicht und
/// rechnet selbst.
class WaageSpiel extends ChangeNotifier {
  WaageSpiel(this.szene) {
    rollen = [for (final (i, d) in szene.liste('rollen').indexed) Waagerolle(d, i)];
    mit = szene.ganz('mit_wiegt');
    luegt = rollen.indexWhere((r) => r.buch != r.wiegt);
  }

  final Map<String, Object?> szene;
  late final List<Waagerolle> rollen;

  /// Was der wiegt, der mit auf der Waage ist, und welche Rolle lügt.
  late final int mit, luegt;

  static const zehnerBis = 12, einerBis = 9;

  /// Die Nummer der Rolle auf der Waage, von null an.
  int? auf;
  int zehner = 0, einer = 0;

  /// Wohin der Balken zeigt: eins ganz oben (zu schwer), minus eins ganz unten.
  double neigung = 1, _tempo = 0, _ruhig = 0, vorbei = 0, _seitZappeln = 0;

  /// Was schon gewogen ist, minus eins ist die Waage ohne Rolle.
  final gewogen = <int>{};

  /// Was ein Tipp hervorhebt: eine Rolle, oder nichts.
  int? gezeigt;
  int fehler = 0, tipps = 0;
  bool geschafft = false;

  bool get fertig => geschafft && vorbei >= 1.2;
  int get last => mit + (auf == null ? 0 : rollen[auf!].wiegt);
  int get stand => zehner * 10 + einer;
  bool get stimmt => last == stand;

  /// Diese Last ist gewogen, man darf ein Urteil fällen.
  bool get spruchreif => !geschafft && auf != null && gewogen.contains(auf);

  HandgriffErgebnis get ergebnis {
    final last = tipps + fehler;
    return HandgriffErgebnis(geschafft: geschafft, guete: last == 0 ? 3 : last < 3 ? 2 : 1);
  }

  void lege(int i) {
    if (geschafft || auf == i) return;
    auf = i;
    gezeigt = null;
    // Je schwerer, desto mehr wippt es.
    _tempo += 1.5 + rollen[i].wiegt / 18;
    _ruhig = 0;
    notifyListeners();
  }

  void nimm() {
    if (geschafft || auf == null) return;
    auf = null;
    _tempo -= 2;
    _ruhig = 0;
    notifyListeners();
  }

  bool stelleZehner(int z) => _stelle(z.clamp(0, zehnerBis), einer);
  bool stelleEiner(int e) => _stelle(zehner, e.clamp(0, einerBis));

  bool _stelle(int z, int e) {
    if (geschafft || z == zehner && e == einer) return false;
    zehner = z;
    einer = e;
    _ruhig = 0;
    notifyListeners();
    return true;
  }

  /// „Die hier lügt.“ Wahr, wenn es stimmt.
  bool beschuldige() {
    if (!spruchreif) return false;
    if (auf == luegt) {
      geschafft = true;
    } else {
      fehler++;
      _tempo += 1.6;
    }
    notifyListeners();
    return geschafft;
  }

  /// Liegt nichts auf, zeigt er die nächste Rolle; liegt etwas auf, schiebt er die Gewichte hin; ist alles gewogen, die
  /// Lügnerin. Zurück kommt, was er getan hat.
  String tipp() {
    tipps++;
    if (auf != null && !gewogen.contains(auf)) {
      _stelle(last ~/ 10, last % 10);
      gezeigt = null;
      notifyListeners();
      return 'gewicht';
    }
    final offen = [for (var i = 0; i < rollen.length; i++) if (!gewogen.contains(i)) i];
    gezeigt = offen.isEmpty || gewogen.contains(luegt) && tipps > 2 ? luegt : offen.first;
    notifyListeners();
    return gewogen.contains(gezeigt) ? 'luegt' : 'rolle';
  }

  List<Waagereignis> schritt(double dt) {
    if (geschafft) vorbei += dt;
    final d = last - stand;
    // Wer nicht stillsitzen kann, wippt.
    if ((_seitZappeln += dt) > 5.5) {
      _seitZappeln = 0;
      if (mit > 0) _tempo += 0.7;
    }
    final ziel = d == 0 ? 0.0 : d.sign * (0.24 + 0.76 * math.min(1, (d.abs() - 1) / 26));
    _tempo += ((ziel - neigung) * 46 - _tempo * 8) * dt;
    neigung = (neigung + _tempo * dt).clamp(-1.15, 1.15);
    final aus = <Waagereignis>[];
    if (d == 0 && neigung.abs() < 0.06 && _tempo.abs() < 0.25) {
      if ((_ruhig += dt) > 0.35 && gewogen.add(auf ?? -1)) aus.add(Waagereignis.gewogen);
    } else {
      _ruhig = 0;
    }
    notifyListeners();
    return aus;
  }
}
