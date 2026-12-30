import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';
import 'pinnwand.dart' show mischeFest;

/// Ein Wort auf dem Zettel. [kern]: Ohne dieses Wort versteht es keiner. [kurz]: wie es am Ende dasteht, oft mit anderem Satzzeichen.
typedef Zettelwort = ({String wort, String? kurz});

/// Ein Satz der Meldung, erst viel zu lang, dann kurz.
class Meldesatz {
  Meldesatz(Map<String, Object?> d) : id = d.text('id'), kurz = d.text('kurz'), gut = d.text('gut'), frueh = d.text('frueh'), worte = zerlege(d.text('lang'), d.text('kurz'));

  final String id, kurz, gut, frueh;
  final List<Zettelwort> worte;

  static String _blank(String w) => w.toLowerCase().replaceAll(RegExp('[^a-zäöüß0-9]'), '');

  /// Welche Wörter des langen Satzes im kurzen übrig bleiben, eins nach dem anderen.
  static List<Zettelwort> zerlege(String lang, String kurz) {
    final rest = kurz.split(' '), aus = <Zettelwort>[];
    for (final w in lang.split(' ')) {
      aus.add((wort: w, kurz: rest.isNotEmpty && _blank(rest.first) == _blank(w) ? rest.removeAt(0) : null));
    }
    assert(rest.isEmpty, '„$kurz“ steckt nicht in „$lang“');
    return aus;
  }
}

/// Wo der Satz hingeht und wer dort zuhört: am Telefon, hinter der offenen Tür in der Halle, am Pult im Amt oder am Tisch gegenüber.
enum Kuerzort {
  telefon,
  halle,
  amt,
  besuch,
  wache;

  /// Hier wird telefoniert.
  bool get amApparat => this == telefon || this == wache;

  static Kuerzort von(String name) => values.asNameMap()[name] ?? telefon;
}

/// Was gerade geschehen ist, damit man es hört.
enum Kuerzding { genommen, frueh, gestrichen, gefragt, zurueck, kurz, gesagt, weg, klopf, wieder, fertig }

enum Kuerzphase { waehlt, streicht, sagt, weg, fertig }

/// Am Telefon eine Meldung machen, und am anderen Ende hat jemand keine Zeit. Man sucht den Satz aus, der als Nächstes dran ist, und streicht
/// mit dem Bleistift alles, was keiner braucht. Einmal bricht die Leitung ab, dann hilft Klopfen auf die Gabel.
///
/// Es geht auch ohne Telefon ([Kuerzort]), und mit `beliebig` in jeder Reihenfolge.
class KuerzenSpiel extends ChangeNotifier {
  KuerzenSpiel(this.szene) {
    saetze = [for (final d in szene.liste('saetze')) Meldesatz(d)];
    stapel = mischeFest(saetze.length, '${szene.text('id')} kurz');
    _bruch = szene.text('weg').isEmpty || saetze.length < 3 ? -1 : (saetze.length + 1) ~/ 2;
  }

  final Map<String, Object?> szene;
  late final List<Meldesatz> saetze;

  /// In dieser Reihenfolge liegen die Zettel auf dem Tisch.
  late final List<int> stapel;
  late final int _bruch;

  /// So lange bleibt eine Nachfrage stehen, bis der Strich wieder ausradiert ist, so oft muss man klopfen, und so lange ist es am Ende still.
  static const radiert = 0.9, klopfen = 3, schluss = 1.9;

  Kuerzphase phase = Kuerzphase.waehlt;

  /// Welche Sätze schon gesagt sind, der Reihe nach.
  final durch = <int>[];
  late final bool beliebig = szene['beliebig'] == true;

  /// Welcher Satz vor einem liegt, und welche Wörter darin schon gestrichen sind.
  int? hand;
  final weg = <int>{};

  /// Das Wort, nach dem gerade gefragt wird.
  int? frage;
  double frageSeit = 0, seit = 0;

  /// Wie lange das Vorlesen des kurzen Satzes dauert.
  double dauer = 1.6;
  int geklopft = 0, tipps = 0, fehler = 0, fragen = 0;
  bool _hilfe = false;

  bool get geschafft => phase == Kuerzphase.fertig;
  bool get fertig => geschafft && seit > schluss;
  int get stand => durch.length;
  bool offen(int i) => !durch.contains(i);

  /// Der Zettel, der jetzt passt.
  int get naechster => beliebig ? stapel.firstWhere(offen) : stand;
  Iterable<int> get uebrig => stapel.where((i) => offen(i) && i != hand);
  int? get glimmt => _hilfe && phase == Kuerzphase.waehlt ? naechster : null;

  /// Was in dem Satz noch zu viel ist.
  Iterable<int> get zuviel => hand == null ? const [] : [for (final (n, w) in saetze[hand!].worte.indexed) if (w.kurz == null && !weg.contains(n)) n];

  /// Den Zettel [i] nehmen.
  Kuerzding? nimm(int i) {
    if (phase != Kuerzphase.waehlt || !offen(i)) return null;
    if (!beliebig && i != stand) {
      fehler++;
      notifyListeners();
      return Kuerzding.frueh;
    }
    _hilfe = false;
    hand = i;
    weg.clear();
    frage = null;
    _wird(Kuerzphase.streicht);
    return Kuerzding.genommen;
  }

  void _wird(Kuerzphase p) {
    phase = p;
    seit = 0;
    notifyListeners();
  }

  /// Das [n]te Wort durchstreichen. Fehlt es dann, wird gefragt.
  Kuerzding? streich(int n) {
    if (phase != Kuerzphase.streicht || weg.contains(n) || frage == n) return null;
    if (saetze[hand!].worte[n].kurz != null) {
      frage = n;
      frageSeit = 0;
      fragen++;
      notifyListeners();
      return Kuerzding.gefragt;
    }
    weg.add(n);
    notifyListeners();
    if (zuviel.isNotEmpty) return Kuerzding.gestrichen;
    _wird(Kuerzphase.sagt);
    return Kuerzding.kurz;
  }

  /// Auf die Gabel klopfen, bis die Leitung wieder da ist.
  Kuerzding? klopf() {
    if (phase != Kuerzphase.weg) return null;
    if (++geklopft < klopfen) {
      notifyListeners();
      return Kuerzding.klopf;
    }
    _wird(Kuerzphase.waehlt);
    return Kuerzding.wieder;
  }

  /// Ein Bild weiter.
  Kuerzding? schritt(double dt) {
    seit += dt;
    if (geschafft) {
      if (seit < schluss + 0.5) notifyListeners();
      return null;
    }
    if (frage != null) {
      frageSeit += dt;
      notifyListeners();
      if (frageSeit < radiert) return null;
      frage = null;
      return Kuerzding.zurueck;
    }
    if (phase != Kuerzphase.sagt) return null;
    notifyListeners();
    if (seit < dauer) return null;
    durch.add(hand!);
    hand = null;
    if (stand == saetze.length) {
      _wird(Kuerzphase.fertig);
      return Kuerzding.fertig;
    }
    _wird(stand == _bruch ? Kuerzphase.weg : Kuerzphase.waehlt);
    return Kuerzding.gesagt;
  }

  /// Erst leuchtet der richtige Zettel, dann liegt er da. Beim Streichen nimmt jeder Tipp drei Wörter weg.
  Kuerzding? tipp() {
    if (geschafft) return null;
    tipps++;
    switch (phase) {
      case Kuerzphase.waehlt:
        if (_hilfe) return nimm(naechster);
        _hilfe = true;
        notifyListeners();
        return null;
      case Kuerzphase.streicht:
        Kuerzding? was;
        frage = null;
        for (final n in [...zuviel.take(3)]) {
          was = streich(n);
        }
        return was;
      case Kuerzphase.weg:
        geklopft = klopfen;
        return klopf();
      case Kuerzphase.sagt || Kuerzphase.fertig:
        return null;
    }
  }

  HandgriffErgebnis get ergebnis {
    final l = tipps + math.max(0, fehler - 1) + fragen ~/ 4;
    return HandgriffErgebnis(geschafft: geschafft, guete: l <= 0 ? 3 : (l <= 4 ? 2 : 1));
  }
}
