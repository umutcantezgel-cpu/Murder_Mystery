import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Wann ein Ding zu sehen ist: immer, nur in der Erinnerung oder nur jetzt.
enum Augenwann { immer, damals, jetzt }

/// Ein Ding im Raum. Gesucht ist, was nicht immer da war.
class Augending {
  Augending(Map<String, Object?> d)
    : id = d.text('id'),
      was = d.text('was'),
      text = d.text('text'),
      wann = Augenwann.values.firstWhere((w) => w.name == d['wann'], orElse: () => Augenwann.immer),
      platz = d.zahl('platz', 0).round(),
      dreh = d.zahl('dreh', 0);

  final String id, was, text;
  final Augenwann wann;

  /// Auf dem Tablett: das wievielte Feld, und wie schief es dort liegt.
  final int platz;
  final double dreh;

  bool get gesucht => wann != Augenwann.immer;
}

/// Was gerade geschehen ist, damit man es hört.
enum Augenfund { gefunden, da, leer, fertig }

/// Mit geschlossenen Augen sieht man den Raum, wie er war, mit offenen, wie er ist. Was fehlt, und was ist neu?
class AugenSpiel extends ChangeNotifier {
  AugenSpiel(this.szene) : dinge = [for (final d in szene.liste('dinge')) Augending(d)];

  final Map<String, Object?> szene;
  final List<Augending> dinge;

  late final List<Augending> gesucht = [for (final d in dinge) if (d.gesucht) d];
  final gefunden = <Augending>[];

  /// Darauf zeigt der Tipp gerade.
  Augending? gezeigt;
  double seit = 0;
  int tipps = 0, fehler = 0;

  bool get geschafft => gefunden.length == gesucht.length;
  bool get fertig => geschafft && seit > 1.5;

  /// Hier ist etwas anders! [d]: das Ding an dieser Stelle, `null`: Da war nie etwas.
  Augenfund? tippe(Augending? d) {
    if (geschafft || gefunden.contains(d)) return null;
    if (d == null || !d.gesucht) {
      // Wer danebentippt, wird nicht bestraft. Nur ein Ding, das noch dasteht, ist ein Irrtum.
      if (d != null) fehler++;
      notifyListeners();
      return d == null ? Augenfund.leer : Augenfund.da;
    }
    gefunden.add(d);
    if (gezeigt == d) gezeigt = null;
    seit = 0;
    notifyListeners();
    return geschafft ? Augenfund.fertig : Augenfund.gefunden;
  }

  void schritt(double dt) {
    seit += dt;
    if (geschafft && seit < 2) notifyListeners();
  }

  /// Der erste Tipp zeigt die Stelle, der zweite tippt sie an.
  Augenfund? tipp() {
    if (geschafft) return null;
    tipps++;
    if (gezeigt case final d?) return tippe(d);
    gezeigt = gesucht.firstWhere((d) => !gefunden.contains(d));
    notifyListeners();
    return null;
  }

  HandgriffErgebnis get ergebnis {
    final l = tipps + math.max(0, fehler - 1);
    return HandgriffErgebnis(geschafft: geschafft, guete: l <= 0 ? 3 : (l <= 3 ? 2 : 1));
  }
}
