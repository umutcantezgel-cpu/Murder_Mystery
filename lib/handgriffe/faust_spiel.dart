import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Woraus man ziehen kann: so breit, so dick, so gewebt. Danach malt `bild/faustbank.dart` die Bänder.
const faustformen = ['kordel', 'leder', 'gurt', 'band', 'wimpel', 'seil', 'schal', 'gummi', 'samt', 'kette', 'boa'];

enum Faustphase { waehlen, halten, sagt, kampf, fertig }

/// Was in einem Schritt geschehen ist.
enum Faustereignis { fuehlt, gesagt, alle, falsch, kampf, gerissen, los, ruck, wankt, entglitten, gekippt, geschafft }

/// Eins der Dinge auf dem Tuch. [text] sagt, wer es zum ersten Mal in der Faust hat, [falsch], wenn man es ihm noch einmal gibt
/// und es nicht das Gesuchte ist.
class Faustding {
  Faustding(Map<String, Object?> d)
    : id = d.text('id'),
      form = d.text('form', 'kordel'),
      farbe = d.text('farbe'),
      name = d.text('name'),
      text = d.text('text'),
      falsch = d.text('falsch'),
      miene = d.text('miene');

  final String id, form, farbe, name, text, falsch, miene;
  bool probiert = false, gestrichen = false;
}

/// Jemand mit verbundenen Augen hält die Faust hin. Erst zieht man einmal an jedem Ding, dann noch einmal an dem, das er sucht,
/// und da zieht er zurück: nicht loslassen und nicht umreißen.
class FaustSpiel extends ChangeNotifier {
  FaustSpiel(this.szene) {
    dinge = [for (final d in szene['dinge'] as List? ?? const []) Faustding((d as Map).cast<String, Object?>())];
    loesung = szene.text('loesung');
    sekunden = szene.zahl('sekunden', 9);
    staerke = szene.zahl('staerke', 1);
    _wurf = math.Random(szene.zahl('samen', 7).round());
  }

  final Map<String, Object?> szene;
  late final List<Faustding> dinge;
  late final String loesung;

  /// So lange muss man zum Schluss dagegenhalten, und so wild geht es dabei zu.
  late final double sekunden, staerke;
  late math.Random _wurf;

  /// Ab [greift] ist das Band gespannt, ab [reisst] ist es zu viel, und so lange fühlt er nach.
  static const greift = 0.3, reisst = 1.3, dauer = 0.9;

  /// Zwischen den Kreidestrichen zählt die Zeit.
  static const mitte = 0.62;

  /// So viel früher sieht man ihm an, dass sich etwas ändert.
  static const vorwarnung = 0.42;

  Faustphase phase = Faustphase.waehlen;
  String? inDerFaust;
  int fehler = 0, tipps = 0, patzer = 0;

  /// Wie weit man selbst zieht: null ist schlaff, eins ist ordentlich.
  double zug = 0;

  /// Wie lange er schon fühlt oder dagegenhält, null bis eins.
  double fest = 0;

  /// Wo der Knoten beim Tauziehen steht: minus eins ist bei ihm, eins bei dir.
  double lage = 0;

  /// Wie stark er gerade zieht, und wohin er gleich will.
  double kraft = 0, will = 0;
  bool leicht = false, geschafft = false, _wankt = false;
  double _soll = 0, _bis = 0, _ab = 0, _zuviel = 0, _seit = 0;

  Faustding? get ding => dinge.where((d) => d.id == inDerFaust).firstOrNull;
  bool get alleProbiert => dinge.every((d) => d.probiert);

  /// Im zweiten Durchgang sucht man das eine.
  bool zweites = false;

  HandgriffErgebnis get ergebnis {
    final last = tipps + fehler + math.max(0, patzer - 1);
    return HandgriffErgebnis(geschafft: geschafft, guete: last == 0 ? 3 : last < 3 ? 2 : 1);
  }

  bool darf(Faustding d) => phase == Faustphase.waehlen && !d.gestrichen && (zweites || !d.probiert);

  /// Legt ihm [id] in die Faust.
  bool gib(String id) {
    final d = dinge.where((d) => d.id == id).firstOrNull;
    if (d == null || !darf(d)) return false;
    inDerFaust = id;
    phase = Faustphase.halten;
    fest = zug = _zuviel = 0;
    notifyListeners();
    return true;
  }

  /// Zurück aufs Tuch.
  void nimmZurueck() {
    if (phase != Faustphase.halten) return;
    inDerFaust = null;
    phase = Faustphase.waehlen;
    zug = fest = 0;
    notifyListeners();
  }

  void ziehe(double z) => zug = z.clamp(0.0, 1.8);

  List<Faustereignis> schritt(double dt) {
    final aus = <Faustereignis>[];
    _seit += dt;
    switch (phase) {
      case Faustphase.halten:
        if (zug >= reisst) {
          if ((_zuviel += dt) > 0.12) {
            inDerFaust = null;
            phase = Faustphase.waehlen;
            zug = fest = 0;
            aus.add(Faustereignis.gerissen);
          }
        } else {
          _zuviel = 0;
          final vor = fest;
          fest = zug >= greift ? fest + dt / dauer : math.max(0, fest - dt * 1.5);
          if (vor == 0 && fest > 0) aus.add(Faustereignis.fuehlt);
          if (fest >= 1) _urteile(aus);
        }
      case Faustphase.sagt:
        if (_seit > 1.1) {
          final war = ding!;
          inDerFaust = null;
          phase = Faustphase.waehlen;
          zug = fest = 0;
          aus.add(Faustereignis.los);
          if (!zweites && alleProbiert) {
            zweites = true;
            aus.add(Faustereignis.alle);
          } else if (zweites) {
            war.gestrichen = true;
          }
        }
      case Faustphase.kampf:
        _kaempfe(dt, aus);
      case Faustphase.waehlen || Faustphase.fertig:
    }
    notifyListeners();
    return aus;
  }

  void _urteile(List<Faustereignis> aus) {
    final d = ding!;
    _seit = 0;
    if (!zweites) {
      d.probiert = true;
      phase = Faustphase.sagt;
      aus.add(Faustereignis.gesagt);
    } else if (d.id != loesung) {
      fehler++;
      phase = Faustphase.sagt;
      aus.add(Faustereignis.falsch);
    } else {
      phase = Faustphase.kampf;
      fest = 0;
      _anfang();
      aus.add(Faustereignis.kampf);
    }
  }

  void _anfang() {
    lage = 0;
    kraft = _soll = will = 0.4;
    _seit = 0;
    _bis = 1.6;
    _wankt = false;
  }

  void _kaempfe(double dt, List<Faustereignis> aus) {
    // Er zieht mal fest, mal locker, und immer sieht man es ihm kurz vorher an.
    if (_seit >= _bis) {
      final vor = will;
      do {
        will = 0.15 + 0.9 * _wurf.nextDouble();
      } while ((will - vor).abs() < 0.26);
      _bis = _seit + 1.25 + 0.9 * _wurf.nextDouble();
      _ab = _seit + vorwarnung;
      if (will > vor) aus.add(Faustereignis.ruck);
    }
    if (_seit >= _ab) _soll = will;
    kraft += (_soll - kraft) * (1 - math.exp(-dt * 6));
    lage += ((zug.clamp(0.0, 1.2) - kraft) * 3 * staerke * (leicht ? 0.55 : 1) - lage * 0.2) * dt;
    if (lage.abs() < mitte) {
      fest = math.min(1, fest + dt / sekunden);
      _wankt = false;
    } else if (!_wankt) {
      _wankt = true;
      aus.add(Faustereignis.wankt);
    }
    if (lage.abs() >= 1) {
      patzer++;
      if (patzer >= 3) leicht = true;
      aus.add(lage < 0 ? Faustereignis.entglitten : Faustereignis.gekippt);
      fest = math.max(0, fest - 0.3);
      _anfang();
    } else if (fest >= 1) {
      geschafft = true;
      phase = Faustphase.fertig;
      aus.add(Faustereignis.geschafft);
    }
  }

  /// Erst alles probieren, dann eins weniger auf dem Tuch, beim Ziehen geht es danach leichter.
  String? tipp() {
    if (geschafft || phase == Faustphase.sagt) return null;
    tipps++;
    notifyListeners();
    if (phase == Faustphase.kampf) {
      leicht = true;
      return 'halte';
    }
    if (phase == Faustphase.halten) return 'zieh';
    if (!zweites) return 'probier';
    final weg = dinge.where((d) => !d.gestrichen && d.id != loesung).toList();
    if (weg.isEmpty) return 'dies';
    (weg..shuffle(math.Random(tipps))).first.gestrichen = true;
    return weg.length == 1 ? 'dies' : 'weniger';
  }
}
