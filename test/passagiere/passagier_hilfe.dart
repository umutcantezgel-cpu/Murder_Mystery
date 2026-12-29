import 'dart:convert';
import 'dart:io';

import 'package:mordakte/passagiere/abend.dart';
import 'package:mordakte/passagiere/vorrat.dart';

/// Alle Leute und Texte, von der Platte gelesen.
Passagiervorrat passagiervorrat([String sprache = 'de']) => Passagiervorrat(jsonDecode(File('content/passagiere/vorrat.json').readAsStringSync()) as Map<String, dynamic>, sprache);

/// Hört am Tisch reihum zu und fragt erst nach der Karte, wenn es sicher ist.
extension Zahlmeister on Abend {
  /// Spricht mit der nächsten Person. Falsch, wenn alle durch sind oder das Licht nicht reicht.
  bool hoerZu() {
    if (dunkel) return false;
    for (var p = 0; p < n; p++) {
      if (gehoert(p)) continue;
      tippe(p);
      if (willFragen(p)) sucheFuerPlatz(p);
      zeigeIrgendwen();
      return true;
    }
    return false;
  }

  /// Zeigt auf die ersten, auf die man zeigen darf.
  void zeigeIrgendwen() {
    for (var i = 0; sucht != null && i < n; i++) {
      if (darf(i)) tippe(i);
    }
  }

  /// Wer nach allem ganz sicher keine Karte hat und noch nicht erwischt ist.
  int? sicher() {
    final rest = nochMoeglich();
    for (var p = 0; p < n; p++) {
      if (!stand.ohneKarte.contains(p) && rest.every((s) => s.blind >> p & 1 == 1)) return p;
    }
    return null;
  }

  /// Spielt den Abend zu Ende. Fehlt am Schluss Gewissheit (Dunkelheit), fragt es, wer am ehesten in Frage kommt.
  void loese() {
    while (!fertig && geduld > 0) {
      if (sicher() case final p?) {
        frage(p);
      } else if (!hoerZu()) {
        final rest = nochMoeglich(), offen = [for (var p = 0; p < n; p++) if (!stand.ohneKarte.contains(p) && !stand.mitKarte.contains(p)) p];
        int fuer(int p) => {for (final s in rest) if (s.blind >> p & 1 == 1) s.blind}.length;
        frage(offen.reduce((a, b) => fuer(b) > fuer(a) ? b : a));
      }
    }
  }
}
