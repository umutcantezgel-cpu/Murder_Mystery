/// Teilt den Text einer Entscheidung: Die Frage steht groß, was davor oder danach erzählt wird,
/// klein daneben. In manchen Akten geht der Frage eine halbe Geschichte voraus; ganz in
/// Überschrift gesetzt verdeckt sie die Karte. Der Wortlaut bleibt, wie er ist.
({String davor, String frage, String danach}) frageTeile(String text) {
  final saetze = text.split(RegExp(r'(?<=[.!?…][“"”]?)\s+(?=["„“A-ZÄÖÜ])'));
  final nr = saetze.indexWhere((s) => s.endsWith('?'));
  if (nr < 0) return (davor: '', frage: text, danach: '');
  return (davor: saetze.take(nr).join(' '), frage: saetze[nr], danach: saetze.skip(nr + 1).join(' '));
}
