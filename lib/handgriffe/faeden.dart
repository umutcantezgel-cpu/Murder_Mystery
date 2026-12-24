import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../klang/kapitelstimme.dart';
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'handgriff.dart';
import 'pinnwand.dart';

/// Wollfäden zwischen Karten spannen: `links[i]` gehört zu `rechts[i]`. Mit
/// `hinweise` wird daraus eine Denkaufgabe, deren Sätze sich durchstreichen lassen.
/// Nennt `stimme` ein Kapitel, reden die linken Karten, wenn man sie anfasst.
class FadenSpannen extends StatefulWidget {
  const FadenSpannen({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.vorher, this.onStand});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;
  final Object? vorher;
  final ValueChanged<Object>? onStand;

  @override
  State<FadenSpannen> createState() => _FadenSpannenState();
}

class _FadenSpannenState extends PinnwandZustand<FadenSpannen> {
  late final _links = szene.worte('links'), _rechts = szene.worte('rechts');
  late final int _n = _links.length;

  /// Erst die linken Karten, dann die rechten, beide in der Reihenfolge der Lösung.
  @override
  late final List<WandStueck> stuecke = [
    for (final (i, t) in _links.indexed) WandStueck(t, i * 5 + 1 + t.length % 5),
    for (final (i, t) in _rechts.indexed) WandStueck(t, i * 5 + 3 + t.length % 5),
  ];
  late final _lage = mischeFest(_rechts.length, szene.text('id'));

  /// Zu welcher rechten Karte der Faden jeder linken läuft, sonst -1.
  late final List<int> _wert = _vorher() ?? List.filled(_n, -1);

  int? _gewaehlt, _zug;
  bool _zugVonRechts = false;
  Offset _finger = Offset.zero;

  Kapitelstimme? _stimme;

  @override
  void initState() {
    super.initState();
    final kapitel = szene.text('stimme');
    if (kapitel.isNotEmpty) unawaited(Kapitelstimme.laden(kapitel).then((s) => mounted ? _stimme = s : s.dispose()));
  }

  @override
  void dispose() {
    if (_klaenge.isNotEmpty) Klang.instanz.einmalStopp();
    _stimme
      ?..stopp()
      ..dispose();
    super.dispose();
  }

  /// Was eine rechte Karte beim Berühren hören lässt, etwa ein gesummtes Lied.
  late final _klaenge = szene.worte('klaenge');

  void _rede(int i) {
    if (i < _n) return unawaited(_stimme?.sprich(null, _links[i]) ?? Future.value());
    if (_klaenge.elementAtOrNull(i - _n) case final k?) Klang.instanz.einmal(k, laut: 0.9);
  }

  List<int>? _vorher() {
    final v = widget.vorher;
    if (v is! List || v.length != _n) return null;
    final l = v.whereType<int>().toList();
    return l.length == _n && l.every((i) => i >= -1 && i < _rechts.length) ? l : null;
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
  Object get stand => [..._wert];
  @override
  String anleitung(L l) => l.handgriff_faeden_hilfe;
  @override
  List<String> get hinweise => szene.worte('hinweise');
  @override
  bool get bereit => _zug == null && !_wert.contains(-1);
  @override
  bool get richtig => [for (var i = 0; i < _n; i++) _rechts[_wert[i]] == _rechts[i]].every((x) => x);
  @override
  bool get querZiehen => true;
  @override
  int get goldAnzahl => _n;
  @override
  String? standText(L l) => l.handgriff_stand(_wert.where((w) => w >= 0).length, _n);

  @override
  void uebernimm() {
    final neu = _vorher();
    if (neu == null) return;
    _wert.setAll(0, neu);
    for (var i = 0; i < _n; i++) {
      stuecke[i].fest = stuecke[i].fest && _wert[i] >= 0 && _rechts[_wert[i]] == _rechts[i];
    }
    for (var j = 0; j < _rechts.length; j++) {
      final i = _wert.indexOf(j);
      stuecke[_n + j].fest = i >= 0 && stuecke[i].fest;
    }
  }

  @override
  double get polsterLinks => 15;
  @override
  double get polsterRechts => 15;

  @override
  double ordne(Size flaeche, double oben) {
    final rand = breit ? 40.0 : 12.0, luecke = breit ? math.min(230.0, flaeche.width * 0.2) : 46.0;
    final b = math.min((flaeche.width - rand * 2 - luecke) / 2, 380.0), x = (flaeche.width - b * 2 - luecke) / 2;
    final lang = stuecke.fold(0, (m, s) => math.max(m, s.text.length)), schrift = breit ? 16.0 : (lang > 60 ? 12.0 : 13.5), abstand = (breit ? 15.0 : 11.0) + luft;
    double hoehe(Iterable<int> r) {
      var h = -abstand;
      for (final i in r) {
        messe(stuecke[i], b, schrift);
        h += stuecke[i].groesse.height + abstand;
      }
      return h;
    }

    final li = [for (var i = 0; i < _n; i++) i], re = [for (final i in _lage) _n + i];
    final hl = hoehe(li), hr = hoehe(re), h = math.max(hl, hr);
    for (final (spalte, eigene, dx) in [(li, hl, x), (re, hr, x + b + luecke)]) {
      // Die kürzere Spalte bekommt mehr Luft, damit beide gleich hoch hängen.
      final mehr = spalte.length < 2 ? 0.0 : (h - eigene) / (spalte.length - 1);
      var y = oben;
      for (final i in spalte) {
        stuecke[i].ziel = Offset(dx + (stuecke[i].samen % 3 - 1) * 2, y);
        y += stuecke[i].groesse.height + abstand + mehr;
      }
    }
    return oben + h;
  }

  Offset _nadel(int i) {
    final f = stuecke[i].feld;
    return i < _n ? Offset(f.right - 3, f.center.dy) : Offset(f.left + 3, f.center.dy);
  }

  Color _farbe(int links) => garnfarben[links % garnfarben.length];

  @override
  List<WandFaden> faeden() => [
    for (var i = 0; i < _n; i++)
      if (_wert[i] >= 0 && !(_zug == i && !_zugVonRechts)) WandFaden(_nadel(i), _nadel(_n + _wert[i]), _farbe(i), schwung: schwung(i)),
    if (_zug case final z?)
      WandFaden(_nadel(_zugVonRechts ? _n + z : z), _finger, _zugVonRechts ? const Color(0xFFD9CDB5) : _farbe(z), lose: true)
    else if (_gewaehlt case final g? when g >= _n || _wert[g] < 0)
      WandFaden(_nadel(g), _nadel(g) + Offset(g < _n ? 16 : -16, 34), g < _n ? _farbe(g) : const Color(0xFFD9CDB5), schwung: schwung(), lose: true),
  ];

  @override
  List<WandNadel> nadeln() => [
    for (var i = 0; i < _n; i++) WandNadel(_nadel(i), _farbe(i), gold: stuecke[i].fest || i < gold),
    for (var j = 0; j < _rechts.length; j++)
      if (_wert.indexOf(j) case final i) WandNadel(_nadel(_n + j), i < 0 ? const Color(0xFFD9CDB5) : _farbe(i), gold: stuecke[_n + j].fest || (i >= 0 && i < gold)),
  ];

  void _spanne(int links, int rechts) {
    setState(() {
      for (var i = 0; i < _n; i++) {
        if (_wert[i] == rechts) _wert[i] = -1;
      }
      _wert[links] = rechts;
    });
    stoss = 0;
    Haptics.medium();
    Klang.instanz.spiele('nadelstich');
  }

  void _loese(int links) {
    if (_wert[links] < 0) return;
    setState(() => _wert[links] = -1);
    Haptics.light();
    Klang.instanz.spiele('karte', laut: 0.4);
  }

  void _waehle(int? i) {
    if (_gewaehlt case final g?) stuecke[g].hochZiel = 0;
    setState(() => _gewaehlt = i);
    if (i != null) stuecke[i].hochZiel = 1;
  }

  @override
  void beginneZug(int i, Offset p) {
    _waehle(null);
    _finger = p;
    setState(() {
      // An einer schon verbundenen rechten Karte fasst man das Ende des Fadens.
      final an = i < _n ? i : _wert.indexOf(i - _n);
      _zugVonRechts = an < 0;
      _zug = an < 0 ? i - _n : an;
      if (i >= _n && an >= 0) _wert[an] = -1;
    });
    marke = i;
    Haptics.light();
    Klang.instanz.spiele('karte', laut: 0.4);
    _rede(i);
  }

  /// Die Karte der anderen Seite unter dem Finger, mit etwas Nachsicht.
  int? _unter(Offset p) {
    int? nah;
    var abstand = 26.0;
    for (var i = _zugVonRechts ? 0 : _n; i < (_zugVonRechts ? _n : stuecke.length); i++) {
      if (stuecke[i].fest) continue;
      final f = stuecke[i].feld, d = (p - Offset(p.dx.clamp(f.left, f.right), p.dy.clamp(f.top, f.bottom))).distance;
      if (d < abstand) {
        abstand = d;
        nah = i;
      }
    }
    return nah;
  }

  int? _ueber;

  @override
  void zieheZug(int i, Offset p) {
    _finger = p;
    final u = _unter(p);
    if (u == _ueber) return;
    if (_ueber case final a?) stuecke[a].hochZiel = 0;
    if (u != null) {
      stuecke[u].hochZiel = 0.7;
      Haptics.selection();
    }
    _ueber = u;
  }

  @override
  void beendeZug(int i, Offset p) {
    final z = _zug!, u = _unter(p);
    if (_ueber case final a?) stuecke[a].hochZiel = 0;
    _ueber = null;
    if (u != null) {
      _zugVonRechts ? _spanne(u, z) : _spanne(z, u - _n);
    } else if (!_zugVonRechts) {
      _loese(z);
    }
    setState(() => _zug = null);
  }

  @override
  void tippeAn(int i) {
    if (stuecke[i].fest) return;
    final g = _gewaehlt;
    marke = i;
    if (g == null || (g < _n) == (i < _n) && g != i) {
      _waehle(i);
      Haptics.light();
      Klang.instanz.spiele('karte', laut: 0.5);
      _rede(i);
    } else if (g == i) {
      _waehle(null);
      final an = i < _n ? i : _wert.indexOf(i - _n);
      if (an >= 0) _loese(an);
      merke();
    } else {
      _waehle(null);
      _spanne(math.min(g, i), math.max(g, i) - _n);
      merke();
    }
    lebe();
  }

  @override
  void wandere(int dx, int dy) {
    final links = marke < _n, spalte = links ? [for (var i = 0; i < _n; i++) i] : [for (final i in _lage) _n + i];
    if ((dx > 0 && links) || (dx < 0 && !links)) {
      final y = stuecke[marke].feld.center.dy, andere = links ? [for (final i in _lage) _n + i] : [for (var i = 0; i < _n; i++) i];
      setState(() => marke = andere.reduce((a, b) => (stuecke[a].feld.center.dy - y).abs() <= (stuecke[b].feld.center.dy - y).abs() ? a : b));
    } else if (dy != 0) {
      setState(() => marke = spalte[(spalte.indexOf(marke) + dy).clamp(0, spalte.length - 1)]);
    }
  }

  @override
  String beschreibe(int i, L l) {
    final an = i < _n ? _wert[i] : _wert.indexOf(i - _n);
    return an < 0 ? stuecke[i].text : l.handgriff_faden_an(stuecke[i].text, i < _n ? _rechts[an] : _links[an]);
  }

  @override
  String? hilf(L l) {
    final i = [for (var i = 0; i < _n; i++) i].indexWhere((i) => !stuecke[i].fest && (_wert[i] < 0 || _rechts[_wert[i]] != _rechts[i]));
    if (i < 0) return null;
    // Bei gleichlautenden Karten rechts zählt eine, die noch frei ist.
    final j = [for (var j = 0; j < _rechts.length; j++) j].firstWhere((j) => _rechts[j] == _rechts[i] && !stuecke[_n + j].fest);
    _waehle(null);
    _spanne(i, j);
    setState(() => stuecke[i].fest = stuecke[_n + j].fest = true);
    return l.handgriff_tipp_faden;
  }
}
