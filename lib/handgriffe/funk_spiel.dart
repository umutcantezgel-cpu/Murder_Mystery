import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../stil/mappe/material.dart' show MaterialZufall;
import 'abdruck_spiel.dart' show samenAus;
import 'frage_spiel.dart';
import 'handgriff.dart';

/// Morsezeichen, `.` kurz und `-` lang.
const morseTafel = <String, String>{
  'A': '.-', 'B': '-...', 'C': '-.-.', 'D': '-..', 'E': '.', 'F': '..-.', 'G': '--.', 'H': '....', 'I': '..', 'J': '.---', 'K': '-.-', 'L': '.-..', 'M': '--', //
  'N': '-.', 'O': '---', 'P': '.--.', 'Q': '--.-', 'R': '.-.', 'S': '...', 'T': '-', 'U': '..-', 'V': '...-', 'W': '.--', 'X': '-..-', 'Y': '-.--', 'Z': '--..',
};

/// Wer auf der Skala zu finden ist.
class Sender {
  Sender(this.nr, Map<String, Object?> s)
      : bei = s.zahl('bei', 50).clamp(2, 98),
        name = s.text('name'),
        wer = s.text('wer'),
        text = s.text('text'),
        wandert = s.zahl('wandert').clamp(0, 12),
        pflicht = s.ja('pflicht', true),
        morse = s.text('morse').toUpperCase().replaceAll('Ä', 'AE').replaceAll('Ö', 'OE').replaceAll('Ü', 'UE').replaceAll('ß', 'SS').replaceAll(RegExp('[^A-Z ]'), '').trim();

  final int nr;

  /// Platz auf der Skala, 0 bis 100.
  final double bei;

  /// So weit läuft er davon, hin und her. Man muss mitdrehen.
  final double wandert;
  final String name, wer, text, morse;

  /// Gehört zur Lösung. Ein anderer Sender lenkt nur ab.
  final bool pflicht;

  bool get tastet => morse.isNotEmpty;
}

/// Wo man gerade steht.
enum FunkPhase { suchen, tasten, frage, geschafft }

/// Regeln am Funkgerät: Der Knopf wandert über die Skala, im Rauschen liegen
/// Sender. Wer eine Stimme bis zu Ende hält, hat sie im Buch. Morsezeichen
/// schreibt man mit der Tafel daneben Buchstabe für Buchstabe auf.
class FunkSpiel extends ChangeNotifier {
  FunkSpiel(this.szene) {
    final z = MaterialZufall(samenAus(szene.text('id', 'funk')));
    sender = [for (final (i, s) in szene.liste('sender').indexed) Sender(i, s)];
    frage = SchlussFrage(szene);
    // Beginnt da, wo gerade niemand sendet.
    var ab = z.zwischen(5, 95);
    for (var k = 0; k < 40 && sender.any((s) => (s.bei - ab).abs() < 9); k++) {
      ab = z.zwischen(5, 95);
    }
    stellung = ab;
  }

  final Map<String, Object?> szene;
  late final List<Sender> sender;
  late final SchlussFrage frage;

  late double stellung;

  /// Sekunden, seit das Gerät läuft: Danach richten sich die wandernden Sender.
  double uhr = 0;

  /// Nummern der Sender, die im Buch stehen.
  final Set<int> gehoert = {};

  /// Wie weit eine Stimme schon mitgeschrieben ist, 0 bis 1.
  final Map<int, double> mitschrieb = {};

  /// Buchstaben je Morsesender, die schon stehen (Leerzeichen zählen mit).
  final Map<int, int> buchstaben = {};

  FunkPhase phase = FunkPhase.suchen;
  int fehler = 0, tipps = 0;

  /// Der Tipp zeigt auf diesen Sender.
  int? tippSender;

  /// Buchstaben, die der Tipp auf der Tafel übrig gelassen hat.
  Set<String>? tippTafel;

  /// So nah muss man sein, um ihn zu halten.
  static const fang = 1.1;

  double ort(Sender s) => s.bei + s.wandert * math.sin(uhr * 0.7 + s.nr * 2.1);

  /// Wie klar [s] zu hören ist, 0 bis 1.
  double naehe(Sender s) {
    final d = (ort(s) - stellung) / 2.1;
    return math.exp(-d * d);
  }

  /// Der Sender, den man gerade hält.
  Sender? get auf {
    for (final s in sender) {
      if ((ort(s) - stellung).abs() < fang) return s;
    }
    return null;
  }

  /// Der stärkste Sender in der Nähe, auch wenn er noch pfeift.
  Sender? get stark {
    Sender? bester;
    for (final s in sender) {
      if (naehe(s) > 0.02 && (bester == null || naehe(s) > naehe(bester))) bester = s;
    }
    return bester;
  }

  void drehe(double um) {
    if (phase != FunkPhase.suchen && phase != FunkPhase.tasten) return;
    stellung = (stellung + um).clamp(0, 100);
    if (phase == FunkPhase.tasten) phase = FunkPhase.suchen;
    if (tippSender != null && auf?.nr == tippSender) tippSender = null;
    notifyListeners();
  }

  /// Hält den Sender: Die Stimme ist bis [anteil] zu hören gewesen. Wahr, wenn
  /// sie damit zum ersten Mal ganz im Buch steht.
  bool hoere(Sender s, double anteil) {
    if (s.tastet || gehoert.contains(s.nr)) return false;
    mitschrieb[s.nr] = math.max(mitschrieb[s.nr] ?? 0, anteil.clamp(0, 1));
    if (anteil < 1) return false;
    gehoert.add(s.nr);
    _weiter();
    return true;
  }

  /// Setzt sich an die Morsetafel.
  void taste() {
    if (auf case final s? when s.tastet && !gehoert.contains(s.nr)) {
      phase = FunkPhase.tasten;
      buchstaben.putIfAbsent(s.nr, () => 0);
      notifyListeners();
    }
  }

  /// Der Buchstabe, der gerade gesendet wird.
  String? get dran {
    final s = auf;
    if (s == null || !s.tastet || gehoert.contains(s.nr)) return null;
    return s.morse[buchstaben[s.nr] ?? 0];
  }

  /// Schreibt [b] auf. Wahr, wenn der Buchstabe stimmt.
  bool schreibe(String b) {
    final s = auf;
    if (phase != FunkPhase.tasten || s == null || dran == null) return false;
    if (b != dran) {
      fehler++;
      notifyListeners();
      return false;
    }
    var n = (buchstaben[s.nr] ?? 0) + 1;
    while (n < s.morse.length && s.morse[n] == ' ') {
      n++;
    }
    buchstaben[s.nr] = n;
    tippTafel = null;
    if (n >= s.morse.length) {
      gehoert.add(s.nr);
      phase = FunkPhase.suchen;
      _weiter();
    }
    notifyListeners();
    return true;
  }

  /// Was vom Text eines Morsesenders schon dasteht.
  String entziffert(Sender s) => s.morse.substring(0, buchstaben[s.nr] ?? 0);

  bool get alles => sender.every((s) => !s.pflicht || gehoert.contains(s.nr));

  void _weiter() {
    if (alles && !frage.gestellt) phase = FunkPhase.geschafft;
    notifyListeners();
  }

  /// Schlägt das Funkbuch auf und stellt die Frage.
  void schliesse() {
    if (!alles) return;
    phase = frage.gestellt ? FunkPhase.frage : FunkPhase.geschafft;
    notifyListeners();
  }

  bool lege() {
    final gut = frage.lege();
    if (gut) phase = FunkPhase.geschafft;
    notifyListeners();
    return gut;
  }

  void waehle(int i) {
    frage.waehle(i);
    notifyListeners();
  }

  void blaettere(int um) {
    frage.blaettere(um);
    notifyListeners();
  }

  void tipp() {
    tipps++;
    switch (phase) {
      case FunkPhase.suchen:
        tippSender = sender.where((s) => s.pflicht && !gehoert.contains(s.nr)).map((s) => s.nr).firstOrNull;
      case FunkPhase.tasten:
        if (dran case final b?) {
          // Übrig bleibt der richtige mit fünf anderen, die ähnlich klingen.
          final code = morseTafel[b]!;
          final andere = [...morseTafel.keys]..remove(b);
          andere.sort((x, y) => _fremd(morseTafel[x]!, code).compareTo(_fremd(morseTafel[y]!, code)));
          tippTafel = {b, ...andere.take(tippTafel == null ? 5 : 1)};
        }
      case FunkPhase.frage:
        frage.tipp();
      case FunkPhase.geschafft:
    }
    notifyListeners();
  }

  static int _fremd(String a, String b) {
    var n = (a.length - b.length).abs() * 2;
    for (var i = 0; i < math.min(a.length, b.length); i++) {
      if (a[i] != b[i]) n++;
    }
    return n;
  }

  HandgriffErgebnis get ergebnis {
    final alle = tipps + frage.fehler + fehler ~/ 4;
    return HandgriffErgebnis(
      geschafft: phase == FunkPhase.geschafft,
      guete: phase != FunkPhase.geschafft ? 0 : (alle == 0 ? 3 : (alle < 3 ? 2 : 1)),
      gefunden: {if (phase == FunkPhase.geschafft && szene.text('id').isNotEmpty) szene.text('id')},
    );
  }
}
