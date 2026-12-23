import '../l10n/sprache.dart';

/// Die Wahl „Wer ermittelt?“ mit den Wörtern der Akte (Detektiv, Inspektor,
/// Kommissar …). Hat eine Sprache nur ein Wort für beide, etwa „Inspector“,
/// stehen „he“ und „she“ dahinter; sonst wären die Felder nicht zu unterscheiden.
List<(String, String)> ermittlerWahl(String Function(String id) ui) {
  final m = ui('ui.einrichtung.detektiv_m'), w = ui('ui.einrichtung.detektiv_w');
  final gleich = m == w;
  return [('m', gleich ? oberflaeche.ermittler_er(m) : m), ('w', gleich ? oberflaeche.ermittler_sie(w) : w)];
}
