import 'package:flutter/widgets.dart';

/// Wer gar nicht weiterkommt, gibt die Aufgabe ab, und die Geschichte geht weiter. Angeboten wird es erst beim
/// [ab]. Griff nach einem Tipp und danach alle [alle] Tipps wieder. Beim Verlassen zählt es nicht von vorn.
class Beistand extends InheritedWidget {
  const Beistand({super.key, required this.id, required this.uebernimmt, required super.child});

  final String id;

  /// Löst die Aufgabe. Ohne ihn wird nichts angeboten, etwa wo nur zum Spaß gespielt wird.
  final VoidCallback? uebernimmt;

  static const ab = 5, alle = 6;
  static final _tipps = <String, int>{};

  static Beistand? von(BuildContext context) => context.getInheritedWidgetOfExactType<Beistand>();

  /// Noch ein Tipp. Wahr, wenn jetzt jemand fragen sollte, ob er das abnehmen darf.
  bool zaehle() {
    if (uebernimmt == null) return false;
    final n = _tipps[id] = (_tipps[id] ?? 0) + 1;
    return n >= ab && (n - ab) % alle == 0;
  }

  /// Gelöst: Beim nächsten Mal geht es von vorn los.
  static void vergiss(String id) => _tipps.remove(id);

  @override
  bool updateShouldNotify(Beistand alt) => false;
}
