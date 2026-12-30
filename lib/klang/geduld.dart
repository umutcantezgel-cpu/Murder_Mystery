/// Merkt sich, welche Dateien nicht zu holen waren, und fragt mit jedem Mal seltener danach.
///
/// Eine Standuhr in der Nähe will mehrmals in der Sekunde klingen. Ist ihre Datei gerade nicht zu haben, bliebe sonst von jedem
/// Wunsch eine Anfrage an den Server übrig.
class Geduld {
  Geduld({this.erste = const Duration(seconds: 4), this.hoechstens = const Duration(minutes: 5), DateTime Function()? uhr}) : _uhr = uhr ?? DateTime.now;

  final Duration erste, hoechstens;
  final DateTime Function() _uhr;
  final Map<String, ({int mal, DateTime ab})> _fehlt = {};

  bool darf(String datei) => !(_fehlt[datei]?.ab.isAfter(_uhr()) ?? false);

  void klappt(String datei) => _fehlt.remove(datei);

  void scheitert(String datei) {
    final mal = (_fehlt[datei]?.mal ?? 0) + 1;
    final lang = mal > 10 ? hoechstens : erste * (1 << (mal - 1));
    _fehlt[datei] = (mal: mal, ab: _uhr().add(lang > hoechstens ? hoechstens : lang));
  }
}

/// Es wurde gar nicht erst gefragt: Eben war [datei] nicht zu holen.
class NochNicht implements Exception {
  const NochNicht(this.datei);

  final String datei;

  @override
  String toString() => '$datei: eben erst nicht zu holen';
}
