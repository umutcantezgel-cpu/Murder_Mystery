import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';
import 'pantomime_spiel.dart' show Geste;

/// Wo das Fest ist.
enum Festort { terrasse, saal, garten }

/// Jemand auf dem Fest. Erst angesprochen macht er vor, was er den ganzen Tag tut.
class Festgast {
  Festgast(this.nr, Map<String, Object?> j) : id = j.text('id'), name = j.text('name'), text = j.text('text'), falsch = j.text('falsch'), geste = Geste.values.asNameMap()[j.text('geste')] ?? Geste.blick, aussehen = (j['aussehen'] as Map?)?.cast<String, dynamic>();

  final int nr;
  final String id, name, text, falsch;
  final Geste geste;
  final Map<String, dynamic>? aussehen;

  /// Wo er steht, wer zu ihm gehört, und mit wem er schon zusammensteht.
  late int platz = nr;
  int partner = -1;
  String gut = '';
  bool bekannt = false, zuZweit = false;
}

/// Zwei stehen beieinander: Erst traut sich keiner, dann lachen sie, oder sie sehen aneinander vorbei.
enum Festlage { frei, redet, lacht, peinlich }

enum Festsagt { sagt, redet, lacht, peinlich, geschafft }

typedef Festmelder = void Function(Festsagt was, {required Festgast gast, required Festgast mit});

/// Lauter Leute, die sich nicht trauen. Man führt sie zueinander, und wer dieselbe Marotte hat, bleibt zusammen stehen.
class ZuzweitSpiel extends ChangeNotifier {
  ZuzweitSpiel(this.szene) : ort = Festort.values.asNameMap()[szene.text('ort')] ?? Festort.terrasse {
    for (final (i, j) in szene.liste('gaeste').indexed) {
      gaeste.add(Festgast(i, j));
    }
    for (final j in szene.liste('paare')) {
      final a = gaeste.indexWhere((g) => g.id == j.text('a')), b = gaeste.indexWhere((g) => g.id == j.text('b'));
      if (a < 0 || b < 0) continue;
      gaeste[a].partner = b;
      gaeste[b].partner = a;
      gaeste[a].gut = gaeste[b].gut = j.text('text');
    }
  }

  /// So lange zögern sie, so lange freuen oder winden sie sich.
  static const zoegert = 1.5, freut = 1.9, windet = 1.9;

  final Map<String, Object?> szene;
  final Festort ort;
  final gaeste = <Festgast>[];

  Festlage lage = Festlage.frei;
  int irrtum = 0, tipps = 0;
  double seit = 0, seitEnde = 0;

  /// Wen man hingeführt hat, zu wem, und wo er vorher stand.
  int? a, b;
  int _her = 0;

  /// Die Hilfe zeigt erst, wer zusammengehört, und führt sie beim nächsten Mal zueinander.
  int? zeigt;

  int get paare => gaeste.where((g) => g.zuZweit).length ~/ 2;
  bool get geschafft => gaeste.every((g) => g.zuZweit || g.partner < 0);
  bool get fertig => geschafft && seitEnde > 1.2;
  Festgast bei(int platz) => gaeste.firstWhere((g) => g.platz == platz);

  HandgriffErgebnis get ergebnis {
    final f = irrtum + tipps, n = math.max(1, gaeste.length ~/ 4);
    return HandgriffErgebnis(geschafft: geschafft, guete: f <= n ? 3 : (f <= 2 * n + 1 ? 2 : (f <= 5 * n ? 1 : 0)));
  }

  void sprich(int i, Festmelder melde) {
    gaeste[i].bekannt = true;
    melde(Festsagt.sagt, gast: gaeste[i], mit: gaeste[i]);
    notifyListeners();
  }

  /// [i] geht zu [j]. Wer daneben stand, macht Platz und tauscht mit ihm.
  bool fuehre(int i, int j, Festmelder melde) {
    if (lage != Festlage.frei || i == j || gaeste[i].zuZweit || gaeste[j].zuZweit) return false;
    a = i;
    b = j;
    _her = gaeste[i].platz;
    _tausche(i, gaeste[j].platz ^ 1);
    lage = Festlage.redet;
    seit = 0;
    zeigt = null;
    melde(Festsagt.redet, gast: gaeste[i], mit: gaeste[j]);
    notifyListeners();
    return true;
  }

  void _tausche(int i, int platz) {
    for (final g in gaeste) {
      if (g.platz == platz) g.platz = gaeste[i].platz;
    }
    gaeste[i].platz = platz;
  }

  void tipp(Festmelder melde) {
    if (geschafft || lage != Festlage.frei) return;
    tipps++;
    final g = zeigt == null ? gaeste.firstWhere((g) => !g.zuZweit && g.partner >= 0) : gaeste[zeigt!];
    if (zeigt == null) {
      zeigt = g.nr;
      g.bekannt = gaeste[g.partner].bekannt = true;
      melde(Festsagt.sagt, gast: g, mit: gaeste[g.partner]);
      notifyListeners();
    } else {
      fuehre(g.partner, g.nr, melde);
    }
  }

  void schritt(double dt, Festmelder melde) {
    if (geschafft && lage == Festlage.frei) {
      seitEnde += dt;
      return notifyListeners();
    }
    if (lage == Festlage.frei) return;
    seit += dt;
    final x = gaeste[a!], y = gaeste[b!];
    switch (lage) {
      case Festlage.redet when seit >= zoegert:
        seit = 0;
        if (x.partner == y.nr) {
          x.zuZweit = y.zuZweit = true;
          lage = Festlage.lacht;
          melde(Festsagt.lacht, gast: x, mit: y);
        } else {
          irrtum++;
          lage = Festlage.peinlich;
          melde(Festsagt.peinlich, gast: x, mit: y);
        }
      case Festlage.lacht when seit >= freut:
        lage = Festlage.frei;
        a = b = null;
        if (geschafft) melde(Festsagt.geschafft, gast: x, mit: y);
      case Festlage.peinlich when seit >= windet:
        lage = Festlage.frei;
        _tausche(x.nr, _her);
        a = b = null;
      default:
        break;
    }
    notifyListeners();
  }
}
