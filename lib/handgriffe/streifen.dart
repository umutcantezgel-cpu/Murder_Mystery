import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/stift.dart' show rastere;
import 'bild/streifen.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'streifen_spiel.dart';
import 'vorleser.dart';
import 'zustand.dart';

/// Papierstreifen aneinanderlegen, bis die Kanten passen ([StreifenSpiel]).
class StreifenFuegen extends StatefulWidget {
  const StreifenFuegen({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<StreifenFuegen> createState() => _StreifenFuegenState();
}

class _Lage {
  Offset ort = Offset.zero;
  double neigung = 0, wende = 0, leuchtet = 0;
}

class _StreifenFuegenState extends HandgriffZustand<StreifenFuegen> {
  late final _spiel = StreifenSpiel(widget.szene);
  late final _art = Streifenart.aus(widget.szene.text('bild'));

  /// Für Tests.
  StreifenSpiel get spiel => _spiel;
  Streifenplan get plan => _plan!;
  Streifenplan? _plan;
  ui.Image? _raum;
  List<ui.Image> _bilder = [];
  late final _lagen = [for (var i = 0; i < _spiel.zeilen.length; i++) _Lage()..wende = _spiel.verkehrt.contains(i) ? 1 : 0];
  Size? _groesse;
  double? _schriftgrad;
  Offset _zeiger = Offset.zero, _griff = Offset.zero;

  /// Der Streifen, den man angefasst hat. Mit ihm kommt alles, was daran hängt.
  int? _hand;
  bool _begonnen = false, _ende = false;
  double _eile = 0, _tempo = 0;
  int _falsch = 0;

  /// Zum Schluss wird alles noch einmal gelesen, Zeile für Zeile.
  int _liest = -1;
  Timer? _naechste;
  bool _gelesen = false;

  static const _luft = 2.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final s = MediaQuery.textScalerOf(context).scale(1);
    if (s != _schriftgrad) _groesse = null;
    _schriftgrad = s;
  }

  @override
  void dispose() {
    _naechste?.cancel();
    _wegDamit();
    _spiel.dispose();
    super.dispose();
  }

  void _wegDamit() {
    for (final b in [?_raum, ..._bilder]) {
      b.dispose();
    }
    _bilder = [];
  }

  @override
  Object? get getippt => _spiel.gezeigt?.$1;

  @override
  Object? dingBei(Offset p) => _bei(p);

  @override
  Offset get zeiger => _zeiger;

  @override
  double get tastenTempo => _spiel.heikel ? 20 : 34;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    final p = _plan = Streifenplan(frei, flaeche, _spiel.zeilen, _art, _schriftgrad ?? 1), d = math.min(dichte, 2.0), orte = p.orte(_spiel.gruppen);
    _wegDamit();
    _raum = rastere(pixel * d, (c) {
      c.scale(einheit * d);
      Streifenmaler.raum(c, p);
    });
    _bilder = [
      for (var i = 0; i < _spiel.zeilen.length; i++)
        rastere(Size(p.breite + 2 * _luft, p.hoehen[i] + 2 * _luft) * einheit * d, (c) {
          c
            ..scale(einheit * d)
            ..translate(p.breite / 2 + _luft, p.hoehen[i] / 2 + _luft);
          Streifenmaler.streifen(c, p, i);
        }),
    ];
    for (final (i, l) in _lagen.indexed) {
      l.ort = orte[i]!;
    }
    _zeiger = orte[_spiel.gruppen.first.first]!;
  }

  int? _bei(Offset p) {
    for (final g in _spiel.gruppen) {
      for (final i in g) {
        final d = p - _lagen[i].ort;
        if (d.dx.abs() < _plan!.breite / 2 + 1 && d.dy.abs() < _plan!.hoehen[i] / 2 + _plan!.luecke / 2) return i;
      }
    }
    return null;
  }

  @override
  void druecke(Offset p) {
    if (!_begonnen) setState(() => _begonnen = true);
    _zeiger = p;
    _eile = _tempo = 0;
    lebe();
    if (_spiel.geschafft) return;
    if (_bei(p) case final i?) {
      _hand = i;
      _griff = _lagen[i].ort - p;
      Haptics.selection();
      Klang.instanz.spiele('blatt', laut: 0.25, tonhoehe: 1.3, spuerbar: false);
    }
  }

  @override
  void bewege(Offset p) {
    final h = _hand;
    if (h != null && gezogen) {
      _eile += (p - _zeiger).distance;
      final g = _spiel.gruppeVon(h), gruppe = _spiel.gruppen[g];
      // Wo die Mitte der Gruppe in der Hand gerade ist, zwischen welchen anderen.
      final oben = [for (final i in gruppe.takeWhile((i) => i != h)) _plan!.hoehen[i]].fold(0.0, (a, b) => a + b);
      final mitte = p.dy + _griff.dy - _plan!.hoehen[h] / 2 - oben + _plan!.hoehe(gruppe) / 2;
      final andere = [for (final (i, x) in _spiel.gruppen.indexed) if (i != g) x], orte = _plan!.orte(_spiel.sicht);
      var platz = 0;
      for (final x in andere) {
        final m = (orte[x.first]!.dy - _plan!.hoehen[x.first] / 2 + orte[x.last]!.dy + _plan!.hoehen[x.last] / 2) / 2;
        if (m < mitte) platz++;
      }
      if (_spiel.halte(g, platz)) {
        Haptics.selection();
        Klang.instanz.spiele('karte', laut: 0.2, tonhoehe: 1.3, spuerbar: false);
      }
      lebe();
    }
    _zeiger = p;
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    final h = _hand;
    _hand = null;
    if (h == null) return;
    if (kurz) {
      _spiel.lasse();
      if (_spiel.gespiegelt) {
        final lesbar = _spiel.wende(h);
        Klang.instanz.spiele('blatt', laut: 0.6);
        _geschlossen(_spiel.fuege());
        if (lesbar) _lies(h);
      } else {
        _lies(h);
      }
    } else {
      final vergeblich = _spiel.vergeblich;
      _geschlossen(_spiel.lege());
      if (_spiel.vergeblich > vergeblich) {
        Klang.instanz.spiele('karte', laut: 0.4);
        final f = widget.szene.worte('falsch');
        if (_spiel.vergeblich % 4 == 3) melde(f.isEmpty ? L.of(context).handgriff_streifen_falsch : f[_falsch++ % f.length]);
      }
    }
    setState(() {});
    lebe();
  }

  /// Wer einen Streifen antippt, hört ihn und sieht, welchen.
  void _lies(int i) {
    _lagen[i].leuchtet = 1;
    if (mounted) Vorleser.lies(context, _spiel.zeilen[i]);
  }

  void _geschlossen(List<int> naehte) {
    if (naehte.isEmpty) return;
    Haptics.medium();
    Klang.instanz.spiele('rasten', laut: 0.6, tonhoehe: 0.8 + _spiel.gruppen.length * 0.03);
    for (final i in naehte) {
      final o = _plan!.orte(_spiel.gruppen)[i]!;
      _lagen[i].leuchtet = _lagen[i + 1].leuchtet = 1;
      zeigeEffekt(o + Offset(0, _plan!.hoehen[i] / 2));
    }
    if (_spiel.geschafft) {
      ruheTasten();
      melde(null);
      Klang.instanz.spiele('glocke', laut: 0.35);
      _naechste = Timer(const Duration(milliseconds: 900), _weiterLesen);
    }
  }

  void _weiterLesen() {
    if (!mounted) return;
    if (_liest + 1 >= _spiel.zeilen.length) {
      return setState(() {
        _liest = -1;
        _gelesen = true;
      });
    }
    setState(() => _liest++);
    final t = _spiel.zeilen[_liest], ms = Vorleser.lies(context, t)?.inMilliseconds;
    _naechste = Timer(Duration(milliseconds: ms == null ? 420 + t.length * 14 : ms + 160), _weiterLesen);
    lebe();
  }

  @override
  void verwerfe() {
    _hand = null;
    _spiel.lasse();
  }

  @override
  bool schritt(double dt) {
    final p = _plan;
    if (p == null) return false;
    final h = _hand, orte = p.orte(_spiel.sicht);
    var lebt = h != null || _liest >= 0;
    // Verkohltes Papier verträgt keine Eile.
    _tempo += (_eile / math.max(dt, 1 / 60) - _tempo) * (1 - math.exp(-dt * 9));
    if (_spiel.heikel && h != null && gezogen && _tempo > 90) {
      _hand = null;
      _spiel.bricht();
      Haptics.heavy();
      Klang.instanz.spiele('blatt', laut: 0.8, tonhoehe: 0.7);
      zeigeEffekt(_lagen[h].ort);
      melde(widget.szene.text('bricht', L.of(context).handgriff_streifen_bricht));
    }
    _eile = 0;
    final hand = _hand == null || !gezogen ? null : _spiel.gruppen[_spiel.gruppeVon(_hand!)], schub = hand == null ? Offset.zero : _zeiger + _griff - orte[_hand!]!;
    for (final (i, l) in _lagen.indexed) {
      final mit = hand != null && hand.contains(i), ziel = orte[i]! + (mit ? schub : Offset.zero), alt = l.ort;
      l.ort += (ziel - l.ort) * (1 - math.exp(-dt * (mit ? 28 : 12)));
      final lose = _spiel.gruppen[_spiel.gruppeVon(i)].length == 1;
      l.neigung += ((lose ? math.sin(i * 3.1 + 0.4) * 0.018 : 0) - l.neigung) * (1 - math.exp(-dt * 10));
      l.wende += ((_spiel.verkehrt.contains(i) ? 1 : 0) - l.wende) * (1 - math.exp(-dt * 10));
      l.leuchtet = _liest == i ? 1 : math.max(0, l.leuchtet - dt * 1.4);
      if ((l.ort - alt).distance > 0.004 || l.leuchtet > 0 || (l.wende - (_spiel.verkehrt.contains(i) ? 1 : 0)).abs() > 0.005) lebt = true;
    }
    return lebt || _spiel.gezeigt != null;
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    final l = L.of(context), t = _spiel.tipp();
    melde(t == null ? l.handgriff_streifen_tipp_drehen : l.handgriff_streifen_tipp);
    if (t == null) _geschlossen(_spiel.geschafft ? [0] : const []);
    lebe();
  }

  void _fertig() {
    _naechste?.cancel();
    Vorleser.still(context);
    widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag'),
      onZurueck: widget.onZurueck,
      onTipp: _spiel.geschafft ? null : mitTipp(_tipp),
      onTaste: verarbeiteTaste,
      meldung: meldung ?? (_begonnen ? null : widget.szene.text('anfang', _spiel.gespiegelt ? l.handgriff_streifen_hilfe_spiegel : l.handgriff_streifen_hilfe)),
      fertig: _spiel.geschafft && (_gelesen || _liest >= 0) ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('streifen-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(_spiel.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('streifen-flaeche'), maler: () => _Maler(this, ruhig: MediaQuery.disableAnimationsOf(context))),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z, {required this.ruhig}) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _StreifenFuegenState z;
  final bool ruhig;

  @override
  void paint(Canvas c, Size size) {
    final spiel = z._spiel, p = z._plan!, t = z.zeit.value, fein = Paint()..filterQuality = FilterQuality.medium;
    Rect voll(ui.Image b) => Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble());
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..drawImageRect(z._raum!, voll(z._raum!), Offset.zero & size, fein)
      ..scale(z.einheit);
    final h = z._hand, oben = h == null ? const <int>[] : spiel.gruppen[spiel.gruppeVon(h)];
    void gruppe(List<int> g, {bool gehoben = false}) {
      for (final i in g) {
        final l = z._lagen[i], b = z._bilder[i];
        c
          ..save()
          ..translate(l.ort.dx, l.ort.dy + (gehoben ? -0.5 : 0))
          ..rotate(l.neigung);
        final gezeigt = spiel.gezeigt != null && (spiel.gezeigt!.$1 == i || spiel.gezeigt!.$2 == i);
        // Umgedreht wird wie eine Buchseite: in der Mitte ganz schmal.
        final w = 1 - 2 * l.wende, seite = w.abs() < 0.04 ? 0.04 : w;
        c.scale(seite, 1);
        final r = Rect.fromCenter(center: Offset.zero, width: p.breite + 2 * _StreifenFuegenState._luft, height: p.hoehen[i] + 2 * _StreifenFuegenState._luft);
        if (gehoben) {
          final schatten = Paint()
            ..color = const Color(0x55000000)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.9);
          c.drawRect(Rect.fromCenter(center: const Offset(0.6, 1.2), width: p.breite, height: p.hoehen[i]), schatten);
        }
        c.drawImageRect(z._bilder[i], voll(b), r, fein);
        if (l.leuchtet > 0 || gezeigt) {
          final a = math.max(l.leuchtet * 0.34, gezeigt ? (ruhig ? 0.32 : 0.22 + 0.14 * math.sin(t * 5)) : 0.0);
          c.drawPath(Streifenmaler.form(p, i), Paint()..color = Color.fromRGBO(255, 206, 92, a));
        }
        c.restore();
      }
      for (final i in g.take(g.length - 1)) {
        c
          ..save()
          ..translate(z._lagen[i].ort.dx, z._lagen[i].ort.dy + (gehoben ? -0.5 : 0));
        Streifenmaler.naht(c, p, i);
        c.restore();
      }
    }

    for (final g in spiel.gruppen) {
      if (h == null || !g.contains(h)) gruppe(g);
    }
    if (oben.isNotEmpty) gruppe(oben, gehoben: true);
    if (z.zeigerSichtbar && !spiel.geschafft) maleZeiger(c, z._zeiger, an: z.dingBei(z._zeiger) != null);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
