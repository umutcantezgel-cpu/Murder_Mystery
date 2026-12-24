/// Wer eine Seite aus dem Büro heraus öffnet, kommt beim Verlassen wieder dort an: Der Router fragt bei
/// jedem Wechsel [umleiten].
abstract final class Rueckweg {
  static String? _ausgang, _hier;

  /// Seiten, auf denen „Zurück“ sonst endet.
  static const _eltern = {'/', '/geschichte', '/profile', '/titel', '/beschattungen', '/einsaetze', '/gemeinsam'};

  static void merke(String ziel) => _ausgang = Uri.parse(ziel).path;
  static void vergiss() => _ausgang = null;

  static String? umleiten(String nach, String buero) {
    final von = _hier;
    _hier = nach;
    if (nach == buero) {
      vergiss();
    } else if (_ausgang != null && von == _ausgang && nach != von && _eltern.contains(nach)) {
      vergiss();
      return _hier = buero;
    } else if (nach == '/') {
      vergiss();
    }
    return null;
  }
}
