import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

enum Waehlereignis { anschlag, klick, ziffer, falsch, verbunden }

/// Ein Telefon mit Wählscheibe: Finger ins Loch, drehen bis zum Anschlag, loslassen, und die Scheibe schnurrt zurück.
/// Welche Nummer es ist, steht auf einem Zettel, aber nicht unbedingt in Ziffern.
class WaehlscheibeSpiel extends ChangeNotifier {
  WaehlscheibeSpiel(this.szene) : nummer = szene.text('nummer'), falsch = szene.worte('falsch');

  final Map<String, Object?> szene;
  final String nummer;

  /// Wer abhebt, wenn die Nummer nicht stimmt, der Reihe nach.
  final List<String> falsch;

  /// So weit liegen zwei Löcher auseinander, und so schnell läuft die Scheibe von allein zurück und auf Zuruf vor.
  static const schritt = 28 * math.pi / 180, zurueck = 4.6, vor = 8.0;

  String gewaehlt = '';

  /// Wie weit die Scheibe gedreht ist.
  double dreh = 0;

  /// Welche Ziffer der Finger gerade dreht und welche noch von allein kommen.
  int? ziffer;
  final _schlange = <int>[];
  bool _anschlag = false, _vonSelbst = false, verbunden = false;
  double _pause = 0, _seit = 0;
  int tipps = 0, daneben = 0;

  bool get fertig => verbunden && _seit > 1.1;
  bool get ruht => dreh <= 0 && ziffer == null && _schlange.isEmpty;

  /// Seit einer falschen Nummer jemand abgehoben hat, wartet der Apparat kurz.
  bool get besetzt => _pause > 0;

  /// So weit muss man bei dieser Ziffer drehen. Die Null kommt zuletzt.
  static double weg(int ziffer) => ((ziffer == 0 ? 10 : ziffer) + 1) * schritt;

  bool get _voll => gewaehlt.length + _schlange.length + (_vonSelbst ? 1 : 0) >= nummer.length;

  void fass(int z) {
    // Was von allein läuft, läuft zu Ende.
    if (verbunden || besetzt || _voll || _vonSelbst || _schlange.isNotEmpty) return;
    dreh = 0;
    ziffer = z;
    _anschlag = false;
    notifyListeners();
  }

  /// Dreht um [w] weiter, im Uhrzeigersinn positiv. Wahr, sobald der Finger am Anschlag ankommt.
  bool drehe(double w) {
    final z = ziffer;
    if (z == null || _vonSelbst) return false;
    dreh = (dreh + w).clamp(0, weg(z));
    notifyListeners();
    if (_anschlag || dreh < weg(z) - 0.06) return false;
    return _anschlag = true;
  }

  /// Losgelassen. Falsch, wenn es nicht bis zum Anschlag gereicht hat.
  bool lasse() {
    if (_vonSelbst) return true;
    final z = ziffer, ganz = _anschlag;
    ziffer = null;
    _anschlag = false;
    if (z == null) return true;
    if (ganz) gewaehlt += '$z';
    notifyListeners();
    return ganz;
  }

  /// Angetippt oder auf der Tastatur gedrückt: Die Scheibe dreht sich von allein.
  void waehle(int z) {
    if (verbunden || besetzt || _voll) return;
    _schlange.add(z);
    notifyListeners();
  }

  /// Auf die Gabel drücken: noch einmal von vorn.
  void lege() {
    if (verbunden) return;
    gewaehlt = '';
    _schlange.clear();
    ziffer = null;
    _vonSelbst = false;
    _pause = 0;
    notifyListeners();
  }

  /// Wählt die nächste richtige Ziffer. Was falsch ist, wird vorher aufgelegt.
  void tipp() {
    if (verbunden || besetzt) return;
    tipps++;
    if (!nummer.startsWith(gewaehlt)) lege();
    if (_schlange.isEmpty && ziffer == null && gewaehlt.length < nummer.length) waehle(int.parse(nummer[gewaehlt.length]));
  }

  List<Waehlereignis> schrittWeiter(double dt) {
    final was = <Waehlereignis>[];
    if (_pause > 0) _pause -= dt;
    if (verbunden) {
      _seit += dt;
      notifyListeners();
    }
    final von = (dreh / schritt).floor();
    if (ziffer == null && dreh > 0) {
      dreh = math.max(0, dreh - zurueck * dt);
      if ((dreh / schritt).floor() < von) was.add(Waehlereignis.klick);
      if (dreh <= 0) was.addAll(_zurueckgelaufen());
      notifyListeners();
    } else if (ziffer == null && _schlange.isNotEmpty) {
      ziffer = _schlange.removeAt(0);
      _vonSelbst = true;
    } else if (_vonSelbst) {
      final z = ziffer!;
      dreh = math.min(weg(z), dreh + vor * dt);
      if (dreh >= weg(z)) {
        was.add(Waehlereignis.anschlag);
        gewaehlt += '$z';
        ziffer = null;
        _vonSelbst = false;
      }
      notifyListeners();
    }
    return was;
  }

  List<Waehlereignis> _zurueckgelaufen() {
    if (gewaehlt.length < nummer.length) return const [Waehlereignis.ziffer];
    if (gewaehlt == nummer) {
      verbunden = true;
      return const [Waehlereignis.ziffer, Waehlereignis.verbunden];
    }
    daneben++;
    gewaehlt = '';
    _pause = 0.8;
    return const [Waehlereignis.ziffer, Waehlereignis.falsch];
  }

  bool get lebt => !ruht || besetzt || verbunden && !fertig;

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(
    geschafft: verbunden,
    guete: !verbunden
        ? 0
        : tipps == 0 && daneben < 2
        ? 3
        : tipps < 3
        ? 2
        : 1,
    gefunden: {if (verbunden && szene.text('id').isNotEmpty) szene.text('id')},
  );
}
