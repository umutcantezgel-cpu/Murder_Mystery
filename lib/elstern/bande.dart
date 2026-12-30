/// Woran man eine Elster erkennt. Die Werte stehen in derselben Reihenfolge in `tool/elstern/bauen.py`.
enum Zeichen {
  haar(['schwarz', 'rot', 'blond', 'grau']),
  kopf(['bar', 'melone', 'baske', 'schieber']),
  merkmal(['brille', 'rschal', 'gschal', 'pflaster']),
  gepaeck(['kaefig', 'geige', 'hutsch', 'schirm']),
  marotte(['pfeift', 'treppen', 'strickt', 'tauben']),
  proviant(['lakritz', 'gurken', 'minze', 'kaese']);

  const Zeichen(this.werte);
  final List<String> werte;

  /// Das kann man ablegen oder aufsetzen. Gepäck, Marotte und Proviant wechselt keine Elster.
  bool get verkleidbar => index < 3;

  /// Durchs Fenster zu sehen. Marotte und Proviant merkt man erst an der Tür.
  bool get sichtbar => index < 4;
}

/// Ein Steckbrief: je [Zeichen] die Nummer des Werts, oder nichts, solange man es nicht weiß.
extension type const Steckbrief(List<int?> werte) {
  Steckbrief.leer() : werte = List.filled(Zeichen.values.length, null);
  int? operator [](Zeichen z) => werte[z.index];
  Steckbrief mit(Zeichen z, int? wert) => Steckbrief([for (final x in Zeichen.values) x == z ? wert : werte[x.index]]);
  bool passt(List<int> person) => Zeichen.values.every((z) => this[z] == null || this[z] == person[z.index]);
  int get bekannt => werte.whereType<int>().length;
}
