import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../ermittlung/bausteine.dart' show Sprecher;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../stil/tokens.dart' show MSchriftFamilie;
import '../ui/haptics.dart';
import 'bild/geraeuschecke.dart';
import 'bild/mime.dart';
import 'bild/stift.dart' show rastere;
import 'handgriff.dart';
import 'pantomime_spiel.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Was gerade zu sehen ist: eine Geste, eine Pause, der Blick auf die Karte, das Urteil oder Jubel.
enum Mimenlage { ruht, zeigt, schaut, urteilt, jubelt }

/// Jemand darf nicht reden und macht vor, was fehlt ([PantomimenSpiel]).
class Pantomime extends StatefulWidget {
  const Pantomime({super.key, required this.szene, this.leute, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final Sprecher? Function(String id)? leute;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Pantomime> createState() => _PantomimeState();
}

class _PantomimeState extends HandgriffZustand<Pantomime> {
  late final _spiel = PantomimenSpiel(widget.szene);

  /// Für Tests.
  PantomimenSpiel get spiel => _spiel;
  Eckenplan get plan => _plan!;
  Mimenlage get lage => _lage;
  int get haltungVon => _nummer;
  Eckenplan? _plan;
  Mime? _mime;
  ui.Image? _raum, _vorn;
  final _karten = <String, ui.Image>{};
  late final _orte = {for (final k in _spiel.karten) k.id: Offset.zero};
  late final _nah = {for (final k in _spiel.karten) k.id: 0.0};
  Size? _groesse;
  double _dichte = 2;
  Offset _zeiger = Offset.zero, _griff = Offset.zero;
  String _ruhe = '';

  /// Die Karte in der Hand und die, die er sich gerade ansieht.
  String? _hand, _gehalten;
  bool _begonnen = false, _ende = false, _knapp = false;
  int _falsch = 0;

  Mimenlage _lage = Mimenlage.ruht;
  double _seit = 0, _pause = 0.7;
  int _nummer = 0;
  Haltung? _von;
  double _ueber = 1;

  /// Klänge nach dem Raten kommen einen Moment später.
  Timer? _gleich;

  static const _luft = 1.6;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    _gleich?.cancel();
    Klang.instanz.einmalStopp();
    _wegDamit();
    _spiel.dispose();
    super.dispose();
  }

  void _wegDamit() {
    _mime?.dispose();
    for (final b in [?_raum, ?_vorn, ..._karten.values]) {
      b.dispose();
    }
    _karten.clear();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final r = L.of(context).handgriff_pantomime_ruhe;
    if (r == _ruhe) return;
    _ruhe = r;
    _groesse = null;
  }

  @override
  Object? dingBei(Offset p) => _frei ? _kartenBei(p) : null;

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    final p = _plan = Eckenplan(frei, flaeche, _spiel.karten.length), d = _dichte = math.min(dichte, 2.0);
    _zeiger = p.platz(0);
    _wegDamit();
    _mime = Mime(widget.leute?.call(widget.szene.text('wer'))?.look ?? const LookDef(), p.breite, einheit * d);
    _raum = rastere(pixel * d, (c) {
      c.scale(einheit * d);
      if (_salon case final f?) {
        Geraeuschecke.salon(c, p, f);
      } else {
        Geraeuschecke.raum(c, p);
        Geraeuschecke.schild(c, p, _ruhe);
      }
    });
    _vorn = rastere(pixel * d, (c) {
      c.scale(einheit * d);
      if (_salon case final f?) {
        Geraeuschecke.tischtuch(c, p);
        Geraeuschecke.tablett(c, p, f);
      } else {
        Geraeuschecke.tisch(c, p);
        Geraeuschecke.deckel(c, p);
      }
    });
    for (final (i, k) in _spiel.karten.indexed) {
      _orte[k.id] = p.platz(i);
    }
  }

  ui.Image _karte(int i) => _karten[_spiel.karten[i].id] ??= () {
    final k = _spiel.karten[i], m = _plan!.nah * einheit * _dichte;
    return rastere(Size(Eckenplan.karte.width + 2 * _luft, Eckenplan.karte.height + 2 * _luft) * m, (c) {
      c
        ..scale(m)
        ..translate(Eckenplan.karte.width / 2 + _luft, Eckenplan.karte.height / 2 + _luft);
      Geraeuschecke.karte(c, k.was, k.name, i);
    });
  }();

  /// Farbe der Tapete, wenn er nicht im Studio steht, sondern in einem Salon.
  late final Color? _salon = switch (int.tryParse(widget.szene.text('salon'), radix: 16)) {
    final f? => Color(0xFF000000 | f),
    _ => null,
  };

  /// Wie er jetzt dasteht.
  Haltung get _haltung {
    final m = _mime!, ziel = switch (_lage) {
      Mimenlage.ruht => ruhe(m, zeit.value),
      Mimenlage.zeigt => geste(_spiel.runde.gesten[_nummer], _seit, m),
      Mimenlage.schaut => schaut(m, _seit),
      Mimenlage.urteilt => _knapp ? beinahe(m, _seit) : nein(m, _seit),
      Mimenlage.jubelt => jubel(m, _seit),
    };
    return _von == null || _ueber >= 1 ? ziel : Haltung.mische(_von!, ziel, Curves.easeInOut.transform(_ueber));
  }

  void _wechsle(Mimenlage l) {
    if (_mime != null) _von = _haltung;
    _ueber = _seit = 0;
    _lage = l;
  }

  void _zeigeAb(int i) {
    _nummer = i;
    _wechsle(Mimenlage.zeigt);
  }

  bool get _frei => _gehalten == null && !_spiel.geschafft && _lage != Mimenlage.jubelt;

  int? _kartenBei(Offset p) {
    final g = Eckenplan.karte * _plan!.mass;
    for (final (i, k) in _spiel.karten.indexed) {
      if (_spiel.gebraucht.contains(k.id)) continue;
      final d = p - _plan!.platz(i);
      if (d.dx.abs() < g.width / 2 + 0.7 && d.dy.abs() < g.height / 2 + 0.7) return i;
    }
    return null;
  }

  @override
  void druecke(Offset p) {
    if (!_begonnen) {
      setState(() => _begonnen = true);
      if (_spiel.runde.text.isNotEmpty) melde(_spiel.runde.text);
    }
    _zeiger = p;
    lebe();
    if (!_frei) return;
    if (_kartenBei(p) case final i?) {
      _hand = _spiel.karten[i].id;
      _griff = _plan!.platz(i) - p;
      Haptics.selection();
      return;
    }
    // Ein Täfelchen zeigt seine Geste noch einmal, wer ihn selbst antippt, sieht alles von vorn.
    final n = _spiel.runde.gesten.length;
    for (var i = 0; i < n; i++) {
      if ((p - _plan!.schild(i, n)).distance < 4.6) {
        Haptics.selection();
        return _zeigeAb(i);
      }
    }
    if (_plan!.buehne.contains(p)) {
      Haptics.selection();
      _zeigeAb(0);
    }
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    if (_hand != null) lebe();
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    final h = _hand;
    _hand = null;
    if (h == null) return;
    final buehne = _plan!.hoch ? p.dy < _plan!.deckel.top : p.dx < _plan!.deckel.left;
    if (kurz || buehne) _halteHoch(h);
  }

  @override
  void verwerfe() => _hand = null;

  void _halteHoch(String id) {
    if (!_frei) return;
    _gehalten = id;
    Klang.instanz.spiele('karte', laut: 0.6);
    melde(null);
    _wechsle(Mimenlage.schaut);
  }

  void _urteile() {
    final k = _spiel.karten.firstWhere((k) => k.id == _gehalten), l = L.of(context);
    if (_spiel.zeige(k)) {
      _wechsle(Mimenlage.jubelt);
      Haptics.heavy();
      zeigeEffekt(_plan!.halt, funkeln: true);
      final r = _spiel.runde;
      if (r.klang.isEmpty) {
        Klang.instanz.spiele('glocke', laut: 0.4, tonhoehe: 1.4);
      } else {
        _gleich = Timer(const Duration(milliseconds: 900), () => _klinge(r.klang));
      }
      if (r.gut.isNotEmpty) melde(r.gut);
    } else {
      _knapp = _spiel.runde.gesten.any(k.passt.contains);
      _wechsle(Mimenlage.urteilt);
      Haptics.light();
      Klang.instanz.spiele('ruettel', laut: 0.25);
      final f = widget.szene.worte('falsch');
      melde(
        k.falsch.isNotEmpty
            ? k.falsch
            : _knapp
            ? l.handgriff_pantomime_knapp
            : f.isEmpty
            ? l.handgriff_pantomime_falsch
            : f[_falsch++ % f.length],
      );
    }
    setState(() {});
  }

  void _klinge(String was) {
    for (final w in was.split(',')) {
      final teile = w.split(':'), name = teile.first, v = teile.length < 2 ? 1.0 : double.tryParse(teile[1]) ?? 1;
      name.startsWith('szene_') ? Klang.instanz.einmal(name, laut: v) : Klang.instanz.spiele(name, laut: v);
    }
  }

  @override
  bool schritt(double dt) {
    final p = _plan;
    if (p == null) return true;
    _seit += dt;
    _ueber = math.min(1, _ueber + dt / 0.24);
    switch (_lage) {
      case Mimenlage.ruht:
        if (_seit > _pause && !_spiel.geschafft) _zeigeAb(_nummer);
      case Mimenlage.zeigt:
        if (_seit > gestendauer(_spiel.runde.gesten[_nummer])) {
          _nummer = (_nummer + 1) % _spiel.runde.gesten.length;
          _pause = _nummer == 0 ? 1.2 : 0.35;
          _wechsle(Mimenlage.ruht);
        }
      case Mimenlage.schaut:
        if (_seit > 0.8) _urteile();
      case Mimenlage.urteilt:
        if (_seit > 0.55) _gehalten = null;
        if (_seit > 1.5) {
          // Was nicht gepasst hat, macht er gleich noch einmal vor.
          _nummer = _spiel.achte ?? 0;
          _pause = 0.2;
          _wechsle(Mimenlage.ruht);
        }
      case Mimenlage.jubelt:
        if (_seit > 0.5) _gehalten = null;
        if (_seit > (_spiel.nummer == _spiel.runden.length - 1 ? 1.8 : 3.4)) _weiter();
    }
    for (final (i, k) in _spiel.karten.indexed) {
      final hoch = _gehalten == k.id, ziel = _hand == k.id && gezogen ? _zeiger + _griff : hoch ? p.halt : p.platz(i), f = 1 - math.exp(-dt * (_hand == k.id ? 30 : 13));
      _orte[k.id] = Offset.lerp(_orte[k.id], ziel, f)!;
      _nah[k.id] = _nah[k.id]! + ((hoch ? 1 : 0) - _nah[k.id]!) * f;
    }
    return true;
  }

  void _weiter() {
    _spiel.weiter();
    _nummer = 0;
    _pause = 0.5;
    _wechsle(Mimenlage.ruht);
    if (_spiel.geschafft) {
      ruheTasten();
    } else if (_spiel.runde.text.isNotEmpty) {
      melde(_spiel.runde.text);
    }
    setState(() {});
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    if (_lage == Mimenlage.jubelt) return;
    final l = L.of(context), was = _spiel.tipp();
    if (was == 'geste') _zeigeAb(_spiel.achte!);
    melde(switch (was) { 'geste' => l.handgriff_pantomime_tipp_geste, 'weniger' => l.handgriff_pantomime_tipp_weniger, _ => l.handgriff_pantomime_tipp_karte });
    lebe();
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_pantomime_auftrag),
      stand: _spiel.runden.length < 2 ? null : l.handgriff_pantomime_stand(math.min(_spiel.nummer + 1, _spiel.runden.length), _spiel.runden.length),
      onZurueck: widget.onZurueck,
      onTipp: _spiel.geschafft ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldung: meldung ?? (_begonnen ? null : widget.szene.text('anfang', l.handgriff_pantomime_hilfe)),
      fertig: _spiel.geschafft ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('pantomime-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(_spiel.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('pantomime-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _PantomimeState z;

  @override
  void paint(Canvas c, Size size) {
    final spiel = z._spiel, p = z._plan!, t = z.zeit.value, fein = Paint()..filterQuality = FilterQuality.medium, ganz = Offset.zero & (size / z.einheit);
    Rect voll(ui.Image b) => Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble());
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(z._raum!, voll(z._raum!), ganz, fein);
    z._mime!.male(c, p.ecke, p.breite, z._haltung, davor: () {
      // Der Tisch steht zwischen Leib und Händen, die Karten liegen darauf.
      final m = z._mime!.masse, k = p.breite / 100 * m.mass, h = z._haltung.weg;
      c
        ..save()
        ..translate(-h.dx, -h.dy)
        ..translate(50, 50)
        ..scale(1 / k)
        ..translate(-p.ecke.dx - p.breite / 2, -p.ecke.dy - m.hoch * p.breite / 100)
        ..drawImageRect(z._vorn!, voll(z._vorn!), ganz, fein)
        ..restore();
    });
    _schilder(c, p, spiel, t);

    void karte(int i) {
      final k = spiel.karten[i], b = z._karte(i), weg = spiel.durchgestrichen.contains(k.id), m = p.mass + (p.nah - p.mass) * z._nah[k.id]!;
      final leer = spiel.gebraucht.contains(k.id) && z._gehalten != k.id;
      if (leer && z._nah[k.id]! < 0.02) return;
      c
        ..save()
        ..translate(z._orte[k.id]!.dx, z._orte[k.id]!.dy)
        ..rotate(((i * 37) % 11 - 5) * 0.006 * (1 - z._nah[k.id]!))
        ..scale(m * (leer ? z._nah[k.id]! : 1));
      if (spiel.gezeigt == k.id) maleTippRing(c, Offset.zero, t, r: 11);
      final g = Size(Eckenplan.karte.width + 2 * _PantomimeState._luft, Eckenplan.karte.height + 2 * _PantomimeState._luft);
      c.drawImageRect(b, voll(b), Rect.fromCenter(center: Offset.zero, width: g.width, height: g.height), weg && z._gehalten != k.id ? (Paint()..filterQuality = FilterQuality.medium..color = const Color(0x8CFFFFFF)) : fein);
      if (weg && z._gehalten != k.id) Geraeuschecke.kreuz(c);
      if (z.zeigerSichtbar && z._frei && z._kartenBei(z._zeiger) == i) {
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: 14, height: 17), const Radius.circular(1.2)), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.6..color = const Color(0xFFFFD682));
      }
      c.restore();
    }

    for (final (i, k) in spiel.karten.indexed) {
      if (k.id != z._hand && k.id != z._gehalten) karte(i);
    }
    for (final (i, k) in spiel.karten.indexed) {
      if (k.id == z._hand || k.id == z._gehalten) karte(i);
    }
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger, an: z.dingBei(z._zeiger) != null);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  /// Kleine Messingschilder mit den Nummern der Gesten. Das der laufenden leuchtet.
  void _schilder(Canvas c, Eckenplan p, PantomimenSpiel spiel, double t) {
    if (spiel.geschafft) return;
    final n = spiel.runde.gesten.length;
    for (var i = 0; i < n; i++) {
      final o = p.schild(i, n), an = z._lage == Mimenlage.zeigt && z._nummer == i;
      if (spiel.achte == i) {
        final k = 0.5 + 0.5 * math.sin(t * 4);
        c.drawCircle(o, 3.4, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.5..color = Color.fromRGBO(255, 214, 130, 0.35 + 0.55 * k));
      }
      if (an) c.drawCircle(o, 6, Paint()..shader = const RadialGradient(colors: [Color(0x99FFD682), Color(0x00FFD682)]).createShader(Rect.fromCircle(center: o, radius: 6)));
      c
        ..drawCircle(o + const Offset(0.3, 0.4), 2.6, Paint()..color = const Color(0x66000000))
        ..drawCircle(o, 2.6, Paint()..color = an ? const Color(0xFFFFE0A0) : const Color(0xFFB08A48))
        ..drawCircle(o, 2.6, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.3..color = const Color(0xFF5E431C));
      final w = TextPainter(text: TextSpan(text: '${i + 1}', style: const TextStyle(fontFamily: MSchriftFamilie.ui, fontSize: 30, height: 1, fontWeight: FontWeight.w800, color: Color(0xFF3A260C))), textDirection: TextDirection.ltr)..layout();
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..scale(0.1);
      w.paint(c, Offset(-w.width / 2, -w.height / 2));
      c.restore();
      w.dispose();
    }
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
