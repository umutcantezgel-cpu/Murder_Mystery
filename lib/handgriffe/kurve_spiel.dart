import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'handgriff.dart';
import 'laermstreifen_spiel.dart' show klangformen;

/// Was die Nadel gezeichnet hat: ein paar kleine Dellen, ein breites Tal, Gekrakel, eine Stufe
/// oder einen Absturz, aus dem es genauso steil wieder hinaufgeht. Ein Lärmmesser zeichnet dazu
/// Geräusche in ihrer eigenen Form ([klangformen]) und dort, wo es ganz still war, nur einen Strich.
enum Kurvenart { dellen, tal, krakel, stufe, absturz, laut, glatt }

/// Eine Stelle auf dem Papier. Ohne [text] sucht sie niemand, zu sagen hat sie trotzdem etwas.
class Merkmal {
  Merkmal(Map<String, Object?> j, [double k = 1])
    : id = j.text('id'),
      art = Kurvenart.values.firstWhere((a) => a.name == j.text('art'), orElse: () => Kurvenart.tal),
      um = ((j['um'] as num?) ?? 0).toDouble() * k,
      lang = ((j['lang'] as num?) ?? 0.5).toDouble() * k,
      tief = ((j['tief'] as num?) ?? 0.2).toDouble(),
      n = ((j['n'] as num?) ?? 3).toInt(),
      form = j.text('form'),
      name = j.text('name'),
      text = j.text('text'),
      gut = j.text('gut');

  final String id, name, text, gut, form;
  final Kurvenart art;

  /// Beginn und Dauer in Stunden, gezählt ab Mitternacht vor dem ersten Tag. Drei Uhr nachts ist 27.
  final double um, lang, tief;
  final int n;

  double get mitte => um + lang / 2;

  /// Um wie viel es hier kälter ist.
  double kalt(double h) {
    final t = (h - um) / lang;
    switch (art) {
      case Kurvenart.dellen:
        var k = 0.0;
        for (var i = 0; i < n; i++) {
          final d = (t * n - i - 0.5) / 0.26;
          k = math.max(k, math.exp(-d * d));
        }
        return tief * k;
      case Kurvenart.tal:
        return tief * _weich(t / 0.3) * _weich((1 - t) / 0.3);
      case Kurvenart.krakel:
        return t <= 0 || t >= 1 ? 0 : tief * math.sin(h * 104) * (0.55 + 0.45 * math.sin(h * 31)) * _weich(t / 0.12) * _weich((1 - t) / 0.12);
      case Kurvenart.stufe:
        return tief * _weich(t);
      case Kurvenart.absturz:
        final rauf = um + lang;
        if (h <= um) return 0;
        return h < rauf ? tief * (1 - math.exp(-(h - um) / 0.045)) : tief * (1 - (h - rauf) / 0.05).clamp(0.0, 1.0);
      case Kurvenart.laut:
        return t <= 0 || t >= 1 ? 0 : -tief * (klangformen[form] ?? klangformen['zacken']!)(t);
      case Kurvenart.glatt:
        return 0;
    }
  }

  static double _weich(double t) {
    final x = t.clamp(0.0, 1.0);
    return x * x * (3 - 2 * x);
  }

  /// Wie weit ein Finger daneben liegen darf, in Stunden.
  bool trifft(double h, [double luft = 0.28]) => h > um - luft && h < um + lang + luft;
}

enum Kurvenereignis { nichts, daneben, anders, gefunden }

/// Der Streifen eines Temperaturschreibers. Man wickelt ihn zurück und steckt an die richtige Stelle
/// ein Fähnchen. Gesucht wird immer eine nach der anderen, in der Reihenfolge der Zettel.
class KurvenSpiel extends ChangeNotifier {
  KurvenSpiel(this.szene);

  final Map<String, Object?> szene;

  /// Ein Lärmmesser statt eines Thermometers. In der Akte zählen dann Minuten ab der vollen Stunde [uhr],
  /// und auf dem Papier ist eine Minute so lang wie sonst vierundzwanzig.
  late final bool laerm = szene['laerm'] == true;
  late final int uhr = ((szene['uhr'] as num?) ?? 22).toInt();
  late final double minute = laerm ? 0.4 : 1;
  late final double von = ((szene['von'] as num?) ?? 14).toDouble() * minute, bis = ((szene['bis'] as num?) ?? 31).toDouble() * minute;

  /// Von dieser Stunde an ist es im Haus still, dann läuft die Linie wie am Lineal.
  late final double ruhig = ((szene['ruhig'] as num?) ?? 22.5).toDouble() * minute;
  late final merkmale = [for (final m in szene.liste('merkmale')) Merkmal(m, minute)];
  late final gesucht = [for (final m in merkmale) if (m.text.isNotEmpty) m];

  /// So viele Stunden ist das Papier zurückgewickelt. Null heißt: Oben steht jetzt.
  double rolle = 0, schwung = 0, vorbei = 0;
  double? _hin;
  int nummer = 0, daneben = 0, tipps = 0;

  /// Das Merkmal, das zuletzt angetippt wurde.
  Merkmal? zuletzt, gezeigt;

  Merkmal? get jetzt => nummer < gesucht.length ? gesucht[nummer] : null;
  bool get geschafft => nummer >= gesucht.length;
  bool get fertig => geschafft && vorbei > 0.9;
  double get weiteste => bis - von;

  /// Null ist kalt, eins ist warm.
  double wert(double h) {
    final still = merkmale.any((m) => m.art == Kurvenart.glatt && h >= m.um && h <= m.um + m.lang);
    final unruhe = !still && (h < ruhig || !laerm && h > 30) ? 1.0 : (laerm ? 0.0 : 0.12);
    var w = laerm
        ? 0.5 + unruhe * (0.007 * math.sin(h * 71) + 0.005 * math.sin(h * 113 + 1))
        : 0.68 + unruhe * (0.013 * math.sin(h * 5.3) + 0.008 * math.sin(h * 17.1 + 1) + 0.004 * math.sin(h * 43));
    for (final m in merkmale) {
      w -= m.kalt(h);
    }
    return w.clamp(0.03, 0.97);
  }

  void ziehe(double stunden) {
    _hin = null;
    rolle = (rolle + stunden).clamp(0.0, weiteste);
    notifyListeners();
  }

  void stosse(double tempo) {
    _hin = null;
    schwung = tempo.clamp(-9.0, 9.0);
  }

  void halte() => schwung = 0;

  /// Ein Fähnchen bei Stunde [h].
  Kurvenereignis stecke(double h) {
    final m = jetzt;
    if (m == null) return Kurvenereignis.nichts;
    if (m.trifft(h)) {
      zuletzt = m;
      gezeigt = null;
      nummer++;
      notifyListeners();
      return Kurvenereignis.gefunden;
    }
    for (final a in merkmale) {
      if (!a.trifft(h, 0.1)) continue;
      zuletzt = a;
      // Was schon ein Fähnchen hat, zählt nicht als Fehler, und wer sich umsieht, auch nicht.
      if (a.text.isNotEmpty && !gefunden(a)) daneben++;
      return Kurvenereignis.anders;
    }
    daneben++;
    zuletzt = null;
    return Kurvenereignis.daneben;
  }

  bool gefunden(Merkmal m) {
    final i = gesucht.indexOf(m);
    return i >= 0 && i < nummer;
  }

  /// Wickelt bis in die Nähe und zeigt, wo es ist.
  void tipp(double mitte) {
    final m = jetzt;
    if (m == null) return;
    tipps++;
    gezeigt = m;
    schwung = 0;
    _hin = (bis - m.mitte - mitte).clamp(0.0, weiteste);
    notifyListeners();
  }

  /// Wahr, solange sich etwas bewegt.
  bool schritt(double dt) {
    final hin = _hin;
    if (hin != null) {
      rolle += (hin - rolle) * math.min(1, dt * 4);
      if ((hin - rolle).abs() < 0.01) _hin = null;
    } else if (schwung != 0) {
      rolle += schwung * dt;
      schwung *= math.exp(-dt * 2.6);
      if (schwung.abs() < 0.05 || rolle < 0 || rolle > weiteste) schwung = 0;
      rolle = rolle.clamp(0.0, weiteste);
    }
    if (geschafft) vorbei += dt;
    notifyListeners();
    return _hin != null || schwung != 0 || gezeigt != null || geschafft && !fertig;
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(
    geschafft: geschafft,
    guete: !geschafft
        ? 0
        : daneben <= 1 && tipps == 0
        ? 3
        : daneben <= 5 && tipps <= 2
        ? 2
        : 1,
    gefunden: {if (geschafft && szene.text('id').isNotEmpty) szene.text('id')},
  );
}
