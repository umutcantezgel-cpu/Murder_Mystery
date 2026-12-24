import '../l10n/lookup.dart';

/// Ein gesprochener Satz in Anführungszeichen. Zitiert er selbst jemanden, bekommt das innere Zitat die
/// einfachen: „‚Kowalski steht im Buch.‘ Hören Sie bitte nicht auf.“
String zitat(L l, String text) => l.common_zitat(
  text.contains('„') ? text.replaceAll('„', '‚').replaceAll('“', '‘') : text.replaceAll('“', '‘').replaceAll('”', '’'),
);
