import 'aufgabe.dart';
import 'aufgaben/foto.dart';
import 'aufgaben/klopfen.dart';
import 'aufgaben/lampe.dart';
import 'aufgaben/plan.dart';
import 'aufgaben/safe.dart';
import 'aufgaben/schluessel.dart';
import 'aufgaben/schmiere.dart';
import 'aufgaben/seil.dart';
import 'aufgaben/telefon.dart';
import 'aufgaben/tragen.dart';

/// [gespraech] braucht nur das Telefon.
Aufgabe baueAufgabe(Art art, int saat, int stufe, Gespraech Function() gespraech) => switch (art) {
  Art.lampe => Lampe(saat, stufe),
  Art.klopfen => Klopfen(saat, stufe),
  Art.schmiere => Schmiere(saat, stufe),
  Art.tragen => Tragen(saat, stufe),
  Art.schluessel => Schluessel(saat, stufe),
  Art.plan => Plan(saat, stufe),
  Art.foto => Foto(saat, stufe),
  Art.telefon => Telefon(saat, stufe, gespraech()),
  Art.safe => Safe(saat, stufe),
  Art.seil => Seil(saat, stufe),
};

Posten bauePosten(Aufgabe a, int rolle, Funk funk) => switch (a) {
  Lampe() => LampePosten(a, rolle, funk),
  Klopfen() => KlopfPosten(a, rolle, funk),
  Schmiere() => SchmierePosten(a, rolle, funk),
  Tragen() => TragenPosten(a, rolle, funk),
  Schluessel() => SchluesselPosten(a, rolle, funk),
  Plan() => PlanPosten(a, rolle, funk),
  Foto() => FotoPosten(a, rolle, funk),
  Telefon() => TelefonPosten(a, rolle, funk),
  Safe() => SafePosten(a, rolle, funk),
  Seil() => SeilPosten(a, rolle, funk),
  _ => throw StateError('Unbekannte Aufgabe: $a'),
};

Kopf baueKopf(Posten p, int saat) => switch (p) {
  LampePosten(rolle: 0) => LampeHaelt(p, saat),
  LampePosten() => LampeSucht(p, saat),
  KlopfPosten() => KlopfKopf(p, saat),
  SchmierePosten(rolle: 0) => SchmiereSteht(p, saat),
  SchmierePosten() => SchmiereSucht(p, saat),
  TragenPosten() => TragenKopf(p, saat),
  SchluesselPosten() => SchluesselKopf(p, saat),
  PlanPosten(rolle: 0) => PlanAnsage(p, saat),
  PlanPosten() => PlanGang(p, saat),
  FotoPosten(rolle: 0) => FotoBeschreibt(p, saat),
  FotoPosten() => FotoStellt(p, saat),
  TelefonPosten(rolle: 0) => TelefonSpricht(p, saat),
  TelefonPosten() => TelefonSchaut(p, saat),
  SafePosten(rolle: 0) => SafeHorcht(p, saat),
  SafePosten() => SafeDreht(p, saat),
  SeilPosten() => SeilKopf(p, saat),
  _ => throw StateError('Niemand weiß weiter bei $p'),
};
