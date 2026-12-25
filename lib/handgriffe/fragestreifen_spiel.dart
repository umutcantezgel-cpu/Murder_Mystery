import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';
import 'pinnwand.dart' show mischeFest;

/// Was auf einem Streifen stehen kann.
typedef Streifenwort = ({String id, String text, bool richtig});

/// Ein Papierstreifen, der durch das Blatt läuft: Im Fenster steht immer nur ein Stück der Frage.
class Streifen {
  Streifen(Map<String, Object?> d, String samen) : id = d.text('id'), worte = _gemischt([for (final w in d.liste('worte')) (id: w.text('id'), text: w.text('text'), richtig: w['richtig'] == true)], samen);

  final String id;
  final List<Streifenwort> worte;

  int get richtig => worte.indexWhere((w) => w.richtig);

  static List<Streifenwort> _gemischt(List<Streifenwort> w, String samen) => [for (final i in mischeFest(w.length, samen)) w[i]];
}

/// Eine Antwort. [wenn] nennt je Streifen das Wort, für das sie gilt; was darin fehlt, ist egal.
typedef Streifenantwort = ({Map<String, String> wenn, String text});

/// Was gerade geschehen ist, damit man es hört.
enum Frageding { gezogen, gefragt, naeher, weiter, richtig, fertig }

/// Jemand antwortet genau auf das, was man fragt, und auf kein Wort mehr. Also muss die Frage stimmen: Man zieht an Papierstreifen, bis
/// sie dasteht, und stellt sie. Falsche Fragen bekommen auch eine Antwort, und wer zuhört, erfährt daraus, was noch fehlt. Je mehr
/// Stücke stimmen, desto näher rückt, wer antwortet.
class FragestreifenSpiel extends ChangeNotifier {
  FragestreifenSpiel(this.szene) {
    final id = szene.text('id');
    streifen = [for (final (i, d) in szene.liste('streifen').indexed) Streifen(d, '$id$i')];
    antworten = [
      for (final d in szene.liste('sagt')) (wenn: {for (final e in ((d['wenn'] as Map?) ?? const {}).entries) e.key as String: e.value as String}, text: d.text('text')),
    ];
    // Zuerst steht auf keinem Streifen das richtige Wort.
    steht = [for (final s in streifen) (s.richtig + 1 + s.id.length % math.max<int>(1, s.worte.length - 1)) % s.worte.length];
  }

  final Map<String, Object?> szene;
  late final List<Streifen> streifen;
  late final List<Streifenantwort> antworten;

  /// Welches Wort in jedem Fenster steht.
  late final List<int> steht;

  /// Wie viele Stücke der letzten Frage gestimmt haben.
  int nah = 0;

  /// Was schon alles gefragt wurde.
  final gefragt = <String>{};
  int tipps = 0;
  int? glimmt;
  double seit = 0;
  bool geschafft = false;

  /// So lange ist es still, wenn die richtige Frage gestellt ist.
  static const stille = 2.4;

  bool get fertig => geschafft && seit > stille;
  Streifenwort wort(int i) => streifen[i].worte[steht[i]];
  int get _stimmt => [for (var i = 0; i < streifen.length; i++) if (wort(i).richtig) i].length;
  String get frage => [for (var i = 0; i < streifen.length; i++) wort(i).text].join(' ');
  String get _kennung => [for (var i = 0; i < streifen.length; i++) wort(i).id].join('/');

  /// Ob genau diese Frage schon gestellt ist.
  bool get kennt => gefragt.contains(_kennung);

  /// Den Streifen [i] um [um] Wörter weiterziehen.
  Frageding? zieh(int i, int um) {
    if (geschafft || um == 0) return null;
    steht[i] = (steht[i] + um) % streifen[i].worte.length;
    if (glimmt == i) glimmt = null;
    notifyListeners();
    return Frageding.gezogen;
  }

  /// Was auf diese Frage geantwortet wird: die erste, die passt.
  String get antwort => antworten.where((a) => a.wenn.entries.every((e) => wort(streifen.indexWhere((s) => s.id == e.key)).id == e.value)).firstOrNull?.text ?? '';

  /// Die Frage stellen, so wie sie dasteht.
  Frageding? stelle() {
    if (geschafft) return null;
    final vorher = nah;
    gefragt.add(_kennung);
    nah = _stimmt;
    if (nah == streifen.length) {
      geschafft = true;
      seit = 0;
      glimmt = null;
    }
    notifyListeners();
    return geschafft ? Frageding.richtig : (nah > vorher ? Frageding.naeher : (nah < vorher ? Frageding.weiter : Frageding.gefragt));
  }

  Frageding? schritt(double dt) {
    if (!geschafft) return null;
    final war = fertig;
    seit += dt;
    notifyListeners();
    return fertig && !war ? Frageding.fertig : null;
  }

  /// Erst leuchtet ein Streifen, auf dem etwas anderes stehen muss, dann rutscht er richtig. Stimmen alle, wird gefragt.
  Frageding? tipp() {
    if (geschafft) return null;
    tipps++;
    if (glimmt case final i?) return zieh(i, streifen[i].richtig - steht[i]);
    for (var i = 0; i < streifen.length; i++) {
      if (wort(i).richtig) continue;
      glimmt = i;
      notifyListeners();
      return null;
    }
    return stelle();
  }

  /// Falsch fragen kostet nichts, das ist ja der Spaß.
  HandgriffErgebnis get ergebnis => HandgriffErgebnis(geschafft: geschafft, guete: tipps == 0 ? 3 : (tipps <= 3 ? 2 : 1));
}
