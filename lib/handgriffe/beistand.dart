import 'package:flutter/widgets.dart';

/// Wer gar nicht weiterkommt, gibt die Aufgabe ab, und die Geschichte geht weiter. Angeboten wird es erst beim
/// [ab]. Griff nach einem Tipp, ohne dass etwas vorangeht, und danach alle [alle] Tipps wieder. Beim Verlassen
/// zählt es nicht von vorn. Wer mit jedem Tipp etwas findet, wird nicht gefragt, höchstens nach [viele] Tipps.
class Beistand extends InheritedWidget {
  const Beistand({super.key, required this.id, required this.uebernimmt, required super.child});

  final String id;

  /// Löst die Aufgabe. Ohne ihn wird nichts angeboten, etwa wo nur zum Spaß gespielt wird.
  final VoidCallback? uebernimmt;

  static const ab = 5, alle = 6, viele = 15;
  static final _tipps = <String, _Zaehler>{};

  static Beistand? von(BuildContext context) => context.getInheritedWidgetOfExactType<Beistand>();

  /// Noch ein Tipp. Wahr, wenn jetzt jemand fragen sollte, ob er das abnehmen darf. [stand] ist, was oben rechts
  /// steht („2 von 7“): Steht dort etwas, das noch nie dort stand, ging es seit dem letzten Tipp voran.
  bool zaehle([String? stand]) {
    if (uebernimmt == null) return false;
    final z = _tipps[id] ??= _Zaehler();
    if (stand != null && z.staende.add(stand)) z.vergeblich = 0;
    z
      ..vergeblich += 1
      ..alle += 1;
    bool faellig(int n, int ab) => n >= ab && (n - ab) % alle == 0;
    return faellig(z.vergeblich, ab) || faellig(z.alle, viele);
  }

  /// Gelöst: Beim nächsten Mal geht es von vorn los.
  static void vergiss(String id) => _tipps.remove(id);

  @override
  bool updateShouldNotify(Beistand alt) => false;
}

class _Zaehler {
  int vergeblich = 0, alle = 0;
  final Set<String> staende = {};
}
