import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Ein Augenblick der Tat. [loesung] nennt je Figur die Plätze, die stimmen;
/// `-` heißt: nicht hier. Wer nicht genannt ist, darf überall stehen.
class Tatmoment {
  Tatmoment(Map<String, Object?> f)
    : zeit = f.text('zeit'),
      text = f.text('text'),
      loesung = {
        for (final e in ((f['loesung'] as Map?) ?? const {}).entries)
          e.key as String: switch (e.value) {
            final List<Object?> l => {for (final x in l) '$x'},
            final x => {'$x'},
          },
      },
      einwaende = {for (final e in ((f['einwaende'] as Map?) ?? const {}).entries) e.key as String: '${e.value}'},
      haltung = {for (final e in ((f['haltung'] as Map?) ?? const {}).entries) e.key as String: '${e.value}'};

  final String zeit, text;
  final Map<String, Set<String>> loesung;

  /// Warum eine Figur in diesem Augenblick nicht woanders gewesen sein kann.
  final Map<String, String> einwaende;

  /// Figur → `liegt` oder `geduckt`.
  final Map<String, String> haltung;

  /// Wer wo steht. Wer fehlt, ist nicht hier.
  final Map<String, String> stellung = {};
  bool gesehen = false, stimmt = false, falsch = false;
}

enum Einwand { woanders, fehlt, nichtHier }

/// Regeln für das Nachstellen: für jeden Augenblick stehen Figuren an Plätzen,
/// beim Abspielen fällt der erste Widerspruch auf.
class TathergangSpiel extends ChangeNotifier {
  TathergangSpiel(this.szene) {
    momente = [for (final m in szene.liste('momente')) Tatmoment(m)];
    figuren = szene.worte('figuren');
    plaetze = [for (final p in szene.liste('plaetze')) p.text('id', p.text('ort'))];
    momente.first.gesehen = true;
    figur = figuren.firstOrNull;
  }

  final Map<String, Object?> szene;
  late final List<Tatmoment> momente;
  late final List<String> figuren, plaetze;

  int nr = 0;

  /// Die Figur, die gerade gesetzt wird.
  String? figur;
  int versuche = 0, tipps = 0;
  bool geschafft = false;

  Tatmoment get moment => momente[nr];

  static const nichtHier = '-';

  /// Wechselt den Augenblick. Beim ersten Mal stehen alle dort, wo sie zuletzt waren.
  void geheZu(int neu) {
    nr = neu.clamp(0, momente.length - 1);
    if (!moment.gesehen) {
      moment.gesehen = true;
      if (nr > 0) moment.stellung.addAll(momente[nr - 1].stellung);
    }
    figur = _naechste();
    notifyListeners();
  }

  void waehle(String f) {
    figur = f;
    notifyListeners();
  }

  /// Stellt [f] auf [platz]; `null` nimmt sie aus dem Raum.
  void setze(String f, String? platz) {
    platz == null ? moment.stellung.remove(f) : moment.stellung[f] = platz;
    for (final (i, m) in momente.indexed) {
      m.falsch = false;
      // Was davor schon gestimmt hat, stimmt weiter.
      if (i >= nr) m.stimmt = false;
    }
    figur = _naechste(nach: f);
    notifyListeners();
  }

  /// Die nächste Figur, die in diesem Augenblick noch nirgends steht.
  String? _naechste({String? nach}) {
    final von = nach == null ? 0 : figuren.indexOf(nach) + 1;
    for (var i = 0; i < figuren.length; i++) {
      final f = figuren[(von + i) % figuren.length];
      if (!moment.stellung.containsKey(f)) return f;
    }
    return nach ?? figuren.firstOrNull;
  }

  /// Von wo an man es sich ansieht: vom letzten Augenblick, der schon stimmte. Von vorn müsste man bei jedem Versuch alles noch einmal ansehen.
  int get anfang {
    final i = momente.indexWhere((m) => !m.stimmt);
    return i < 1 ? 0 : i - 1;
  }

  bool stimmt(Tatmoment m, String f) => m.loesung[f]?.contains(m.stellung[f] ?? nichtHier) ?? true;

  /// Der erste Widerspruch im Augenblick [m], `null`, wenn alles passt.
  ({String figur, Einwand art})? pruefe(int m) {
    final t = momente[m];
    for (final f in figuren) {
      if (stimmt(t, f)) continue;
      final hier = t.stellung.containsKey(f), soll = !t.loesung[f]!.contains(nichtHier) || t.loesung[f]!.length > 1;
      return (figur: f, art: !hier ? Einwand.fehlt : (soll ? Einwand.woanders : Einwand.nichtHier));
    }
    return null;
  }

  /// Nach dem Abspielen: merkt sich, wie weit es stimmte. Eine Figur, die nur
  /// noch nicht aufgestellt ist, kostet nichts.
  void merke(int bis, {Einwand? einwand}) {
    for (final (i, m) in momente.indexed) {
      m
        ..stimmt = i < bis || (i == bis && einwand == null)
        ..falsch = i == bis && einwand != null;
    }
    if (einwand != null && einwand != Einwand.fehlt) versuche++;
    geschafft = einwand == null && bis == momente.length - 1;
    notifyListeners();
  }

  /// Stellt die nächste falsche Figur richtig hin. `null`, wenn alles stimmt.
  ({String figur, String? platz})? tipp() {
    for (var i = 0; i < momente.length; i++) {
      final m = (nr + i) % momente.length, f = figuren.where((f) => !stimmt(momente[m], f)).firstOrNull;
      if (f == null) continue;
      tipps++;
      geheZu(m);
      final p = moment.loesung[f]!.first;
      setze(f, p == nichtHier ? null : p);
      return (figur: f, platz: p == nichtHier ? null : p);
    }
    return null;
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(
    geschafft: geschafft,
    guete: !geschafft
        ? 0
        : tipps == 0 && versuche < 2
        ? 3
        : tipps + versuche < 4
        ? 2
        : 1,
    gefunden: {if (geschafft && szene.text('id').isNotEmpty) szene.text('id')},
  );
}
