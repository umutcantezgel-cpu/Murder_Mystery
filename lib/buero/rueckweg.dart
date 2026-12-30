/// Wer eine Seite aus dem Büro oder von den Abzeichen heraus öffnet, kommt beim Verlassen wieder dort an: Der Router
/// fragt bei jedem Wechsel [umleiten].
abstract final class Rueckweg {
  static String? _ausgang, _hier, _heim;

  /// Seiten, auf denen „Zurück“ sonst endet.
  static const _eltern = {'/', '/geschichte', '/profile', '/titel', '/beschattungen', '/einsaetze', '/gemeinsam'};

  /// Von [heim] (ohne Angabe: aus dem Büro) geht es nach [ziel].
  static void merke(String ziel, {String? heim}) {
    _ausgang = Uri.parse(ziel).path;
    _heim = heim;
  }

  static void vergiss() => _ausgang = null;

  static String? umleiten(String nach, String buero) {
    final von = _hier, heim = _heim ?? buero;
    _hier = nach;
    if (nach == buero || nach == Uri.parse(heim).path) {
      vergiss();
    } else if (_ausgang != null && von == _ausgang && nach != von && _eltern.contains(nach)) {
      vergiss();
      _hier = Uri.parse(heim).path;
      return heim;
    } else if (nach == '/') {
      vergiss();
    }
    return null;
  }
}
