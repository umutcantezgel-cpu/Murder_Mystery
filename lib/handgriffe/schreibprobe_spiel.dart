import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Was gerade geschah.
enum Probeding { nimmt, zurueck, tippt, leer, zeile, getippt, gleich, anders, weg, geschafft, fertig }

/// Etwas Getipptes, von dem man nicht weiß, auf welcher Maschine.
class Schreibzettel {
  Schreibzettel(Map<String, Object?> j, this.maschine)
    : text = j.text('text'),
      gut = j.text('gut'),
      etikett = j.text('form') == 'etikett',
      macken = _macken(j['macken']) ?? maschine {
    var y = 0, x = 0;
    for (final w in text.split(' ')) {
      if (x > 0 && x + 1 + w.length > SchreibprobeSpiel.spalten) {
        y++;
        x = 0;
      }
      if (x > 0) x++;
      for (final z in w.split('')) {
        zeichen.add((z: z, x: x++, y: y));
      }
    }
    zeilen = y + 1;
  }

  /// Welche Zeichen die Maschine, vor der man sitzt, wie verdirbt.
  final Map<String, String> maschine;
  final String text, gut;

  /// Ein Schildchen zum Aufkleben statt eines Zettels an der Wand.
  final bool etikett;

  /// Dasselbe für die Maschine, auf der dieser Zettel getippt wurde.
  final Map<String, String> macken;
  final zeichen = <({String z, int x, int y})>[];
  late final int zeilen;

  /// Welche Zeichen auf dem Zettel anders aussehen als frisch getippt.
  late final List<int> anders = [
    for (final (i, z) in zeichen.indexed)
      if (macken[z.z] != maschine[z.z]) i,
  ];
  bool get vonHier => anders.isEmpty;

  static Map<String, String>? _macken(Object? j) => j is Map ? j.cast<String, String>() : null;
}

/// Zettel auf einer alten Schreibmaschine nachtippen und übereinanderlegen: Was nicht Strich für Strich passt, kommt von einer anderen.
///
/// Macken: `fehlt` (die Type ist abgebrochen), `hoch`, `tief`, `schief`, `blass`, `voll` (zugeschmiert), `doppelt`.
class SchreibprobeSpiel extends ChangeNotifier {
  SchreibprobeSpiel(this.szene) : maschine = Schreibzettel._macken(szene['maschine']) ?? const {}, fremd = szene.text('gesucht', 'fremd') == 'fremd', proben = szene.ganz('proben') {
    zettel.addAll([for (final z in szene.liste('zettel')) Schreibzettel(z, maschine)]);
  }

  final Map<String, Object?> szene;
  final Map<String, String> maschine;

  /// Gesucht ist, was nicht von hier ist, sonst das, was von hier ist.
  final bool fremd;

  /// So viele andere muss man zum Vergleich auch probiert haben.
  final int proben;
  final zettel = <Schreibzettel>[];

  /// Zeichen je Zeile. Drei Zeilen passen auf einen Zettel.
  static const spalten = 18;

  /// Ein Anschlag schreibt so viele Zeichen.
  static const happen = 3;

  int? dran, letzter;
  final urteile = <int, bool>{};
  int fehler = 0, tipps = 0, _soll = 0;
  int? glimmt;
  double da = 0, seit = 9;
  bool gelegt = false, geschafft = false, fertig = false;

  Schreibzettel? get jetzt => dran == null ? null : zettel[dran!];
  bool get getippt => dran != null && da >= jetzt!.zeichen.length;
  bool get tippt => dran != null && !getippt;

  /// Nach so vielen Sekunden ist alles eingekreist.
  double get dauer => 0.7 + 0.16 * math.min(12, jetzt?.anders.length ?? 0);

  bool gesucht(int i) => zettel[i].vonHier != fremd;
  Iterable<int> get _ziele => [for (var i = 0; i < zettel.length; i++) i].where(gesucht);
  bool get gefunden => _ziele.every(urteile.containsKey);
  bool get gegenprobe => gefunden && urteile.keys.where((i) => !gesucht(i)).length < proben;

  Probeding? nimm(int i) {
    if (geschafft || gelegt || dran == i || urteile.containsKey(i)) return null;
    dran = i;
    letzter = i;
    da = 0;
    _soll = 0;
    glimmt = null;
    seit = 0;
    notifyListeners();
    return Probeding.nimmt;
  }

  Probeding? zurueck() {
    if (dran == null || gelegt || geschafft) return null;
    dran = null;
    letzter = null;
    da = 0;
    notifyListeners();
    return Probeding.zurueck;
  }

  /// Ein Anschlag, egal auf welche Taste: Die Finger finden die richtigen allein.
  void schlag([int n = happen]) {
    if (!tippt) return;
    _soll = math.min(jetzt!.zeichen.length, math.max(_soll, da.floor()) + n);
  }

  Probeding? lege() {
    if (!getippt || gelegt || geschafft) return null;
    gelegt = true;
    seit = 0;
    final i = dran!;
    urteile[i] = zettel[i].vonHier;
    // Mit dem ersten lernt man die Maschine kennen, danach soll man hinsehen. Beim Ausschließen gehört das Vergleichen dazu.
    if (!fremd && !gesucht(i) && urteile.length > 1) fehler++;
    notifyListeners();
    return zettel[i].vonHier ? Probeding.gleich : Probeding.anders;
  }

  void tipp() {
    if (geschafft || gelegt) return;
    tipps++;
    final ziel = gegenprobe ? [for (var i = 0; i < zettel.length; i++) i].firstWhere((i) => !gesucht(i) && !urteile.containsKey(i)) : _ziele.firstWhere((i) => !urteile.containsKey(i));
    if (dran == null) {
      if (glimmt == ziel) {
        nimm(ziel);
      } else {
        glimmt = ziel;
      }
    } else if (!getippt) {
      schlag(999);
    } else {
      lege();
    }
    notifyListeners();
  }

  /// [melde] bekommt jedes Zeichen, das gerade angeschlagen wird.
  bool schritt(double dt, void Function(Probeding was, String z) melde) {
    seit += dt;
    if (tippt && da < _soll) {
      final z = jetzt!.zeichen, von = da.floor();
      da = math.min(_soll.toDouble(), da + dt * (_soll - da > 9 ? 40 : 26));
      for (var i = von; i < da.floor(); i++) {
        if (i > 0 && z[i].y != z[i - 1].y) melde(Probeding.zeile, '');
        melde(maschine[z[i].z] == 'fehlt' ? Probeding.leer : Probeding.tippt, z[i].z);
      }
      if (getippt) {
        notifyListeners();
        melde(Probeding.getippt, '');
      }
    }
    if (gelegt && seit > dauer + 1.5) {
      gelegt = false;
      dran = null;
      seit = 0;
      if (gefunden && !gegenprobe) geschafft = true;
      notifyListeners();
      melde(geschafft ? Probeding.geschafft : Probeding.weg, '');
    } else if (geschafft && !fertig && seit > 0.9) {
      fertig = true;
      notifyListeners();
      melde(Probeding.fertig, '');
    }
    return true;
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(geschafft: true, guete: math.max(1, 3 - (fehler + tipps > 2 ? 1 : 0) - (fehler + tipps > 6 ? 1 : 0)));
}
