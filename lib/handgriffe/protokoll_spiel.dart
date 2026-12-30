import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';
import 'pinnwand.dart' show mischeFest;

/// Ein Satz fürs Protokoll, schon so umbrochen, wie er aufs Blatt passt.
class Protokollsatz {
  Protokollsatz(Map<String, Object?> d) : id = d.text('id'), text = d.text('text'), gut = d.text('gut'), frueh = d.text('frueh') {
    zeilen = umbruch(text, ProtokollSpiel.spalten);
  }

  final String id, text, gut, frueh;
  late final List<String> zeilen;

  static List<String> umbruch(String t, int breit) {
    final r = <String>[];
    for (final w in t.split(' ')) {
      r.isNotEmpty && r.last.length + 1 + w.length <= breit ? r.last = '${r.last} $w' : r.add(w);
    }
    return r;
  }
}

/// Was gerade geschehen ist, damit man es hört.
enum Tippding { frueh, beginnt, tippt, klingelt, rand, schiebt, zurueck, klemmt, haengt, loest, frei, trocken, dreht, voll, satz, punkt, zart, fertig }

/// Ein Protokoll auf der Schreibmaschine: den nächsten Satz aussuchen und mit zwei Händen tippen, immer abwechselnd. Wer mit einer Hand
/// hetzt, verhakt die Typenhebel. Am Rand klingelt es, dann schiebt man den Wagen zurück. Irgendwann ist das Farbband müde. Und der letzte
/// Punkt braucht Kraft.
class ProtokollSpiel extends ChangeNotifier {
  ProtokollSpiel(this.szene) {
    saetze = [for (final d in szene.liste('saetze')) Protokollsatz(d)];
    stapel = mischeFest(saetze.length, '${szene.text('id')} protokoll');
    tinte = [for (final s in saetze) [for (final z in s.zeilen) List.filled(z.length, 0)]];
  }

  final Map<String, Object?> szene;
  late final List<Protokollsatz> saetze;

  /// Wie die Zettel durcheinanderliegen.
  late final List<int> stapel;

  /// Wie schwarz jeder Buchstabe geworden ist, je Satz und Zeile.
  late final List<List<List<double>>> tinte;

  /// Zeichen je Zeile und je Anschlag. Zweimal dieselbe Hand schneller als [hetzt] oder beide zugleich verhakt.
  static const spalten = 34, happen = 3;
  static const hetzt = 0.19, zugleich = 0.045, tempo = 46.0, schluss = 3.1;

  /// So viele Zeichen hält das Farbband, und ab hier liest man nichts mehr.
  static const bandlaenge = 250.0, blass = 0.22;

  /// So lange holt man für den letzten Punkt aus, und ab so viel Kraft hält er.
  static const ausholen = 1.0, fest = 0.72;

  /// So viele Sätze stehen da, und welche Zeile davon gerade in der Walze steckt.
  int nummer = 0, zeile = 0;
  bool laeuft = false, geschafft = false, selbst = false;

  /// So viele Zeichen der Zeile sind angeschlagen, so viele stehen schon da, und so weit ist der Wagen.
  int zeichen = 0;
  double da = 0, wagen = 0;

  /// Der Wagen steht am Rand, und so viele Hebel stecken ineinander.
  bool amRand = false, trocken = false, haelt = false;
  int klemmt = 0;
  double band = 1, spule = 0, kraft = 0, seit = 0;

  /// Womit zuletzt angeschlagen wurde, und wann.
  int seite = 0;
  double _her = 9, _auto = 0;
  bool _hilfe = false, _geklingelt = false, _gedreht = false, _schiebtSelbst = false;
  int fehler = 0, tipps = 0, verhakt = 0, ueber = 0, zarte = 0;

  Protokollsatz get satz => saetze[math.min(nummer, saetze.length - 1)];
  String get text => satz.zeilen[zeile];
  bool get alleDa => nummer == saetze.length;
  bool get fertig => geschafft && seit > schluss;
  bool get _letzter => nummer == saetze.length - 1 && zeile == satz.zeilen.length - 1;

  /// Bis hierher tippt man in dieser Zeile mit Anschlägen. Der allerletzte Punkt zählt nicht dazu.
  int get _bis => text.length - (_letzter ? 1 : 0);

  /// Nur noch der letzte Punkt fehlt.
  bool get wartetPunkt => laeuft && _letzter && da >= _bis;

  /// Jetzt zählen Anschläge.
  bool get tippt => laeuft && klemmt == 0 && !trocken && !amRand && !wartetPunkt;

  /// Wie viele Zeichen des ganzen Satzes schon dastehen.
  int get geschrieben => satz.zeilen.take(zeile).fold(0, (n, z) => n + z.length + 1) + da.floor();

  /// Die Hand, die als Nächstes dran ist.
  int get naechste => seite == 0 ? -1 : -seite;

  int? get glimmtSatz => _hilfe && !laeuft && !alleDa ? nummer : null;

  Tippding? nimm(int i) {
    if (laeuft || alleDa || i < nummer) return null;
    if (i != nummer) {
      fehler++;
      notifyListeners();
      return Tippding.frueh;
    }
    laeuft = true;
    _hilfe = false;
    zeile = 0;
    _neueZeile();
    notifyListeners();
    return Tippding.beginnt;
  }

  void _neueZeile() {
    zeichen = 0;
    da = wagen = 0;
    amRand = _geklingelt = _schiebtSelbst = false;
    seite = 0;
    _her = 9;
  }

  /// Ein Anschlag: -1 mit links, 1 mit rechts, 0 mit der Hand, die dran ist. [echt]: auf einer richtigen Tastatur. Da kommt oft dieselbe Hand
  /// zweimal, und es verhakt nur, was wirklich zugleich gedrückt wird.
  Tippding? schlag(int hand, {bool echt = false}) {
    if (!laeuft || wartetPunkt) return null;
    final h = hand == 0 ? naechste : hand;
    if (klemmt > 0 || trocken) return Tippding.haengt;
    if (amRand) {
      ueber++;
      notifyListeners();
      return Tippding.rand;
    }
    if (zeichen >= _bis) return null;
    if (hand != 0 && (h == seite && _her < (echt ? zugleich : hetzt) || h != seite && _her < zugleich)) {
      klemmt = 2;
      verhakt++;
      seite = h;
      notifyListeners();
      return Tippding.klemmt;
    }
    if (band <= blass && !_gedreht) {
      trocken = true;
      notifyListeners();
      return Tippding.trocken;
    }
    seite = h;
    _her = 0;
    var n = math.min(_bis, zeichen + happen);
    if (n < _bis && text[n] == ' ') n++;
    final t = tinte[nummer][zeile];
    for (var i = zeichen; i < n; i++) {
      band = math.max(_gedreht ? 0.55 : 0, band - 1 / bandlaenge);
      t[i] = band;
    }
    zeichen = n;
    notifyListeners();
    return Tippding.tippt;
  }

  /// Einen verhakten Hebel zurückstreichen.
  Tippding? loese([int wie = 1]) {
    if (klemmt == 0) return null;
    klemmt = math.max(0, klemmt - wie);
    seite = 0;
    _her = 9;
    notifyListeners();
    return klemmt == 0 ? Tippding.frei : Tippding.loest;
  }

  /// Den Wagen um [d] Zeichen nach rechts schieben.
  Tippding? schiebe(double d) {
    if (!amRand || d <= 0) return null;
    wagen = math.max(0, wagen - d);
    notifyListeners();
    if (wagen > 0) return Tippding.schiebt;
    zeile++;
    _neueZeile();
    return Tippding.zurueck;
  }

  /// Am Hebel ziehen: Der Wagen läuft von selbst zurück.
  void hebel() {
    if (amRand) _schiebtSelbst = true;
  }

  /// Die Spule um [w] weiterdrehen.
  Tippding? drehe(double w) {
    if (!trocken) return null;
    spule += w;
    band = math.min(1, band + w.abs() / (math.pi * 2.6));
    notifyListeners();
    if (band < 1) return Tippding.dreht;
    trocken = false;
    _gedreht = true;
    return Tippding.voll;
  }

  /// Für den letzten Punkt ausholen und zuschlagen.
  void holAus() {
    if (!wartetPunkt || haelt) return;
    haelt = true;
    kraft = 0;
    notifyListeners();
  }

  Tippding? schlagZu() {
    if (!haelt) return null;
    // Tippt es nach einem Tipp von selbst, holt es auch selbst zu Ende aus, egal welche Taste dabei losgelassen wird.
    if (selbst && kraft < fest) return null;
    haelt = false;
    if (kraft < fest) {
      zarte++;
      kraft = 0;
      notifyListeners();
      return Tippding.zart;
    }
    tinte[nummer][zeile][text.length - 1] = 1;
    da = text.length.toDouble();
    nummer++;
    laeuft = selbst = false;
    geschafft = true;
    seit = 0;
    notifyListeners();
    return Tippding.fertig;
  }

  Tippding? schritt(double dt) {
    seit += dt;
    _her += dt;
    if (geschafft) {
      if (seit < schluss + 0.5) notifyListeners();
      return null;
    }
    if (!laeuft) return null;
    // Nach einem Tipp nur zusehen: Das soll sich nicht ziehen.
    if (selbst) dt *= 2.4;
    if (haelt) {
      kraft = math.min(1, kraft + dt / ausholen);
      notifyListeners();
      return selbst && kraft >= 1 ? schlagZu() : null;
    }
    if (_schiebtSelbst) return schiebe(dt * 80);
    if (da < zeichen) {
      da = math.min(zeichen.toDouble(), da + dt * tempo);
      wagen = da;
      notifyListeners();
      final lang = text.length;
      if (!_geklingelt && zeile < satz.zeilen.length - 1 && da >= lang - 6) {
        _geklingelt = true;
        return Tippding.klingelt;
      }
      if (wartetPunkt) return Tippding.punkt;
      if (da < lang) return null;
      if (zeile < satz.zeilen.length - 1) {
        amRand = true;
        return null;
      }
      nummer++;
      laeuft = selbst = false;
      return Tippding.satz;
    }
    if (!selbst) return null;
    _auto += dt;
    if (_auto < 0.13) return null;
    _auto = 0;
    if (klemmt > 0) return loese();
    if (trocken) return drehe(1.1);
    if (amRand) {
      hebel();
      return null;
    }
    if (wartetPunkt) {
      holAus();
      return null;
    }
    return schlag(0);
  }

  /// Erst leuchtet der richtige Zettel, beim zweiten Mal wird er getippt. Mitten im Satz tippt es von selbst zu Ende.
  Tippding? tipp() {
    if (geschafft) return null;
    tipps++;
    if (laeuft) {
      selbst = true;
      notifyListeners();
      return null;
    }
    if (!_hilfe) {
      _hilfe = true;
      notifyListeners();
      return null;
    }
    final was = nimm(nummer);
    selbst = true;
    return was;
  }

  HandgriffErgebnis get ergebnis {
    final l = tipps + math.max(0, fehler - 1) + verhakt ~/ 3 + ueber ~/ 6 + zarte ~/ 2;
    return HandgriffErgebnis(geschafft: geschafft, guete: l <= 1 ? 3 : (l <= 5 ? 2 : 1));
  }
}
