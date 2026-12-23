import 'dart:io';

/// Der Ordner, in dem das Spiel am Rechner seine Dateien hält. Auf Windows und Linux ist es der, in den
/// `shared_preferences` schreibt: auf Windows aus Hersteller und Produkt in `windows/runner/Runner.rc`,
/// auf Linux aus `APPLICATION_ID` in `linux/CMakeLists.txt`. `null` auf allen anderen Geräten und in Tests.
Directory? spielordner() {
  final e = Platform.environment;
  if (e.containsKey('FLUTTER_TEST')) return null;
  if (Platform.isWindows) {
    final daten = e['APPDATA'];
    return daten == null || daten.isEmpty ? null : Directory('$daten\\codayweb\\Mordakte');
  }
  final heim = e['HOME'];
  if (heim == null || heim.isEmpty) return null;
  if (Platform.isMacOS) return Directory('$heim/Library/Logs/Mordakte');
  if (!Platform.isLinux) return null;
  final xdg = e['XDG_DATA_HOME'];
  return Directory('${xdg == null || xdg.isEmpty ? '$heim/.local/share' : xdg}/de.codayweb.mordakte');
}
