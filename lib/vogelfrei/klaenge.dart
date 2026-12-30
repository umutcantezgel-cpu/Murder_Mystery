import '../klang/klang.dart';
import 'flucht.dart';

/// Wer von der Bahnpolizei eben etwas getan hat, den hört man: Der Dackel bellt, die Schranke fällt, der Telegraf tippt.
/// [vorher] sind die, die an diesem Tag schon etwas gekonnt hatten. Falsch, wenn es nur eine Fahrt war.
bool klingtNachKoennen(Flucht t, Set<int> vorher) {
  final f = t.gekonnt.where((f) => !vorher.contains(f)).firstOrNull;
  if (f == null) return false;
  switch (t.figur(f)) {
    case Figur.lok:
      Klang.instanz.spiele('vogel_lok', laut: 0.6);
    case Figur.schranke:
      Klang.instanz.spiele('vogel_schranke', laut: 0.75);
    case Figur.telegraf:
      Klang.instanz.spiele('vogel_telegraf', laut: 0.7);
    case Figur.dackel:
      Klang.instanz.spiele('vogel_dackel', laut: 0.75, streuung: 0.05);
    case Figur.fernrohr:
      Klang.instanz.spiele('vogel_fernrohr', laut: 0.75);
    case Figur.blatt:
      Klang.instanz.spiele('zettel_weiter', laut: 0.7);
  }
  return true;
}

/// Was die Elster aus dem Ärmel zieht. Nur dort, wo es niemand hört, den es nichts angeht: allein auf der Flucht und im
/// Rückblick, wenn ohnehin alles herauskommt.
bool klingtNachKniff(Kniff? k) {
  switch (k) {
    case Kniff.taube:
      Klang.instanz.spiele('vogel_taube', laut: 0.8);
    case Kniff.maske:
      Klang.instanz.spiele('regung_stoff', laut: 0.9);
    case Kniff.feder:
      Klang.instanz.spiele('feder', laut: 0.9);
    case Kniff.fahrkarte:
      Klang.instanz.spiele('stempel', laut: 0.5);
    case Kniff.zeitung:
      Klang.instanz.spiele('blatt', laut: 0.7);
    case Kniff.untertauchen:
      Klang.instanz.spiele('tuer', laut: 0.45);
    case null:
      return false;
  }
  return true;
}
