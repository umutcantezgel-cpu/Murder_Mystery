/// Macht aus einem Rätsel der langen Kapitel (`art` und seine Felder, siehe
/// `docs/HANDGRIFFE.md`) die Szene, in der man es mit den Händen löst.
/// `null`, wenn es für [art] keine gibt.
Map<String, Object?>? raetselSzene(String art, Map<String, Object?> daten) {
  final handgriff = const {'reihe': 'reihe', 'zuordnen': 'faeden', 'gitter': 'faeden', 'auswahl': 'stempel', 'schloss': 'zahlenschloss', 'scheibe': 'scheibe'}[art];
  if (handgriff == null) return null;
  List<String> zeilen(Object? v) => switch (v) {
    final String s => [s],
    final List<Object?> l => [
      for (final e in l)
        if (e is String) e else if (e is Map && e['text'] is String) e['text']! as String,
    ],
    _ => const [],
  };
  return {
    // Was für die Bühne eigens dabeisteht (Grund, Farbe, Auftrag), gilt zuerst.
    ...daten,
    ...?(daten['szene'] as Map?)?.cast<String, Object?>(),
    'handgriff': handgriff,
    'text': zeilen(daten['text']),
    'hilfen': zeilen(daten['hilfen']),
  };
}
