import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'handgriff.dart';
import 'pinnwand.dart';

/// Zettel an der Wand in die richtige Reihenfolge hängen (`teile`, in der
/// richtigen Ordnung). Ein roter Faden läuft durch alle Nadeln und zeigt, was
/// auf was folgt.
class ReiheLegen extends StatefulWidget {
  const ReiheLegen({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.vorher, this.onStand});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;
  final Object? vorher;
  final ValueChanged<Object>? onStand;

  @override
  State<ReiheLegen> createState() => _ReiheLegenState();
}

class _ReiheLegenState extends PinnwandZustand<ReiheLegen> {
  late final _teile = szene.worte('teile');
  @override
  late final List<WandStueck> stuecke = [for (final (i, t) in _teile.indexed) WandStueck(t, i * 5 + t.length)];

  /// Welcher Zettel an welcher Stelle hängt.
  late final List<int> _folge = _vorher() ?? mischeFest(_teile.length, szene.text('id'));

  /// Angehoben und noch nicht wieder angesteckt.
  int? _traegt;

  List<int>? _vorher() {
    final v = widget.vorher;
    if (v is! List || v.length != _teile.length || v.toSet().length != v.length) return null;
    final l = v.whereType<int>().toList();
    return l.length == v.length && l.every((i) => i >= 0 && i < _teile.length) ? l : null;
  }

  @override
  Map<String, Object?> get szene => widget.szene;
  @override
  ValueChanged<HandgriffErgebnis> get onFertig => widget.onFertig;
  @override
  VoidCallback get onZurueck => widget.onZurueck;
  @override
  ValueChanged<Object>? get onStand => widget.onStand;
  @override
  Object? get vorher => widget.vorher;
  @override
  Object get stand => [..._folge];
  @override
  String anleitung(L l) => l.handgriff_reihe_hilfe;
  @override
  bool get bereit => _traegt == null;
  @override
  bool get richtig => [for (var i = 0; i < _folge.length; i++) _folge[i] == i].every((x) => x);
  @override
  bool get zettelWandern => true;
  @override
  double get polsterLinks => breit ? 20 : 34;
  @override
  double get polsterRechts => breit ? 18 : 14;

  @override
  void initState() {
    super.initState();
    marke = _folge.isEmpty ? 0 : _folge.first;
  }

  @override
  bool get beschaeftigt => _traegt != null || super.beschaeftigt;

  @override
  void uebernimm() {
    final neu = _vorher();
    if (neu == null) return;
    _folge.setAll(0, neu);
    // Was ein Tipp festgesteckt hat, bleibt nur fest, solange davor alles stimmt.
    var bis = 0;
    while (bis < _folge.length && _folge[bis] == bis) {
      bis++;
    }
    for (var i = bis; i < stuecke.length; i++) {
      stuecke[i].fest = false;
    }
  }

  int get _feste => stuecke.where((s) => s.fest).length;
  int get _spalten => breit ? (_teile.length <= 5 ? _teile.length : (_teile.length / 2).ceil()) : 1;

  @override
  double ordne(Size flaeche, double oben) {
    final n = _teile.length;
    if (n == 0) return oben;
    if (_spalten == 1) {
      final b = math.min(flaeche.width - 40, 470.0), x = (flaeche.width - b) / 2;
      var y = oben;
      for (final i in _folge) {
        final s = stuecke[i];
        messe(s, b, 14.5);
        s.ziel = Offset(x + (s.samen % 3 - 1) * 5, y);
        y += s.groesse.height + 13 + luft;
      }
      return y;
    }
    final spalten = _spalten, b = math.min((flaeche.width - 80 - (spalten - 1) * 44) / spalten, 300.0);
    final links = (flaeche.width - spalten * b - (spalten - 1) * 44) / 2;
    var y = oben + 10;
    for (var r = 0; r * spalten < n; r++) {
      final zeile = [for (var i = r * spalten; i < math.min(n, (r + 1) * spalten); i++) stuecke[_folge[i]]];
      var h = 0.0;
      for (final s in zeile) {
        messe(s, b, 16.5);
        s.groesse = Size(b, math.max(104, s.groesse.height + 20));
        h = math.max(h, s.groesse.height);
      }
      for (final (i, s) in zeile.indexed) {
        s.ziel = Offset(links + i * (b + 44), y + (i.isOdd ? 14 : 0));
      }
      y += h + 34 + luft;
    }
    return y;
  }

  /// Auf schmalen Schirmen hängt jeder Zettel an einer Nadel links. Auf breiten
  /// läuft der Faden rechts heraus und links in den nächsten hinein.
  Offset _nadel(WandStueck s, {bool rechts = false}) =>
      s.ort + (_spalten == 1 ? Offset(16, s.groesse.height / 2) : Offset(rechts ? s.groesse.width - 5 : 5, s.groesse.height / 2)) - Offset(0, s.hoch * 5);

  List<WandFaden> _faeden({required bool umbruch}) => [
    for (var i = 0; i + 1 < _folge.length; i++)
      if ((_spalten > 1 && (i + 1) % _spalten == 0) == umbruch) WandFaden(_nadel(stuecke[_folge[i]], rechts: true), _nadel(stuecke[_folge[i + 1]]), garnfarben[0], schwung: schwung(i)),
  ];

  @override
  List<WandFaden> faeden() => _faeden(umbruch: false);
  @override
  List<WandFaden> faedenHinten() => _faeden(umbruch: true);

  @override
  List<WandNadel> nadeln() => [
    for (final (i, t) in _folge.indexed) ...[
      WandNadel(_nadel(stuecke[t]), garnfarben[i == 0 ? 1 : 0], gold: stuecke[t].fest || i < gold),
      if (_spalten > 1 && i + 1 < _folge.length) WandNadel(_nadel(stuecke[t], rechts: true), garnfarben[0], gold: stuecke[t].fest || i < gold),
    ],
  ];

  void _setze(int teil, int stelle) {
    final von = _folge.indexOf(teil), nach = stelle.clamp(_feste, _folge.length - 1);
    if (von == nach) return;
    setState(() {
      _folge
        ..removeAt(von)
        ..insert(nach, teil);
    });
    Haptics.selection();
    Klang.instanz.spiele('karte', laut: 0.45);
  }

  @override
  void beginneZug(int i, Offset p) {
    if (_traegt case final t?) stuecke[t].hochZiel = 0;
    _traegt = null;
    marke = i;
    Haptics.light();
    Klang.instanz.spiele('karte', laut: 0.6);
  }

  @override
  void zieheZug(int i, Offset p) {
    final m = stuecke[i].feld.center;
    if (_spalten == 1) {
      // So viele Zettel hängen gerade höher als dieser.
      return _setze(i, stuecke.where((s) => s != stuecke[i] && s.zielFeld.center.dy < m.dy).length);
    }
    var nah = _folge.indexOf(i), abstand = double.infinity;
    for (final (s, t) in _folge.indexed) {
      if (t == i) continue;
      final d = (stuecke[t].zielFeld.center - m).distance;
      if (d < abstand && d < stuecke[t].groesse.width * 0.55) {
        abstand = d;
        nah = s;
      }
    }
    _setze(i, nah);
  }

  @override
  void beendeZug(int i, Offset p) => _stecke();

  void _stecke() {
    Haptics.medium();
    Klang.instanz.spiele('nadel', laut: 0.7);
    stoss = math.max(stoss, 0.55);
  }

  @override
  void tippeAn(int i) {
    final t = _traegt;
    if (t == null) {
      if (stuecke[i].fest) return;
      setState(() => _traegt = marke = i);
      stuecke[i].hochZiel = 1;
      Haptics.light();
      Klang.instanz.spiele('karte', laut: 0.6);
    } else {
      if (t != i) _setze(t, _folge.indexOf(i));
      stuecke[t].hochZiel = 0;
      setState(() => _traegt = null);
      marke = t;
      _stecke();
      merke();
    }
    lebe();
  }

  @override
  void wandere(int dx, int dy) {
    final schritt = _spalten == 1 ? dy : dx + dy * _spalten;
    if (_traegt case final t?) {
      _setze(t, _folge.indexOf(t) + schritt);
    } else {
      setState(() => marke = _folge[(_folge.indexOf(marke) + schritt).clamp(0, _folge.length - 1)]);
    }
  }

  @override
  void schiebe(int i, int um) {
    if (stuecke[i].fest) return;
    _setze(i, _folge.indexOf(i) + um);
    merke();
    lebe();
  }

  @override
  String beschreibe(int i, L l) => '${_folge.indexOf(i) + 1}. ${_teile[i]}';

  @override
  String? hilf(L l) {
    if (_feste == _folge.length) return null;
    // Was davor schon stimmt, wird nur fest; der erste falsche Zettel kommt an seinen Platz.
    final falsch = [for (var i = 0; i < _folge.length; i++) i].indexWhere((i) => _folge[i] != i);
    if (_traegt case final t?) stuecke[t].hochZiel = 0;
    setState(() {
      _traegt = null;
      final bis = falsch < 0 ? _folge.length - 1 : falsch;
      _folge
        ..remove(bis)
        ..insert(bis, bis);
      for (var k = 0; k <= bis; k++) {
        stuecke[k].fest = true;
      }
      marke = _folge[math.min(bis + 1, _folge.length - 1)];
    });
    Klang.instanz.spiele('nadel', laut: 0.7);
    return l.handgriff_tipp_reihe;
  }
}
