import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../ermittlung/bausteine.dart' show Sprecher;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/kuerzen.dart';
import 'bild/kuerzen_orte.dart';
import 'bild/mime.dart';
import 'bild/stift.dart' show rastere;
import 'handgriff.dart';
import 'kuerzen_spiel.dart';
import 'rahmen.dart';
import 'vorleser.dart';
import 'zustand.dart';

/// Am Telefon, durch die Tür, am Pult oder am Tisch: alles streichen, was keiner braucht ([KuerzenSpiel]).
class Kuerzen extends StatefulWidget {
  const Kuerzen({super.key, required this.szene, this.leute, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final Sprecher? Function(String id)? leute;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Kuerzen> createState() => _KuerzenState();
}

class _KuerzenState extends HandgriffZustand<Kuerzen> {
  late final _spiel = KuerzenSpiel(widget.szene);
  late final _ort = Kuerzort.von(widget.szene.text('ort'));

  /// Wer nur lauscht, sagt nichts. Dann wird erzählt, was man von drüben hört.
  late final _wer0 = widget.szene['stumm'] == true ? '' : widget.szene.text('wer');

  /// Für Tests.
  KuerzenSpiel get spiel => _spiel;
  Kuerzplan get plan => _plan!;

  /// Wo das [n]te Wort auf dem großen Blatt steht.
  Rect wort(int n) => _lang!.orte[n].shift(Kuerzmaler.feld(_plan!.gross).topLeft);

  Kuerzplan? _plan;
  Size? _groesse;
  double _dichte = 2;
  ui.Image? _raum;
  Mime? _wer;
  final _zettel = <int, ui.Image>{};
  Umbruch? _lang, _knapp;
  Offset _zeiger = Offset.zero, _davor = Offset.zero;
  bool _begonnen = false, _ende = false, _unten = false, _gesagt = false;

  /// Welche Wörter der Stift in diesem Zug berührt hat, und wie weit.
  final _zug = <int, (double, double)>{};

  /// Wie weit jeder Strich schon gezogen ist, wie nah der Zettel schon ist, und der Zettel, der gerade davonfliegt.
  final _strich = <int, double>{};
  double _nah = 0, _schnee = 0, _druck = 0, _ueber = 1, _laune = 0, _wackel = 0, _klappert = 0;
  int? _falsch;
  (int, double)? _fort;
  String _stimmung = '', _zuletzt = '';
  Haltung? _von, _letzte;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    _wegDamit();
    _spiel.dispose();
    super.dispose();
  }

  void _wegDamit() {
    _wer?.dispose();
    _raum?.dispose();
    for (final b in _zettel.values) {
      b.dispose();
    }
    _zettel.clear();
  }

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    final p = _plan = Kuerzplan(frei, flaeche, _spiel.saetze.length), d = _dichte = math.min(dichte, 2.0);
    if (!_begonnen) _zeiger = p.zettel(0).$1.center;
    _wegDamit();
    final aussehen = widget.szene['aussehen'], look = widget.leute?.call(widget.szene.text('wer'))?.look ?? (aussehen is Map ? LookDef.fromJson(aussehen.cast<String, dynamic>()) : const LookDef());
    _wer = Mime(look, p.breite, einheit * d, haut: _ort == Kuerzort.amt || _ort == Kuerzort.besuch ? Kuerzorte.haut(look) : null);
    _raum = rastere(pixel * d, (c) {
      c.scale(einheit * d);
      Kuerzmaler.raum(c, p, _ort);
    });
    if (_spiel.hand != null) _setze();
  }

  void _setze() {
    final s = _spiel.saetze[_spiel.hand!], f = Kuerzmaler.feld(_plan!.gross);
    _lang = Umbruch([for (final w in s.worte) w.wort], f.size, _plan!.hoch ? 4.4 : 4.6);
    _knapp = Umbruch([for (final w in s.worte) ?w.kurz], f.size, _plan!.hoch ? 5 : 5.2);
  }

  ui.Image _bild(int i) => _zettel[i] ??= () {
    final g = _plan!.zettel(0).$1.size, m = einheit * _dichte;
    return rastere(Size(g.width + 2, g.height + 2) * m, (c) {
      c
        ..scale(m)
        ..translate(g.width / 2 + 1, g.height / 2 + 1);
      Kuerzmaler.zettel(c, g, _spiel.saetze[i], i, _ort);
    });
  }();

  // ------------------------------------------------------------------- Finger

  @override
  void druecke(Offset p) {
    _zeiger = _davor = p;
    _unten = true;
    _zug.clear();
    if (!_begonnen) setState(() => _begonnen = true);
    lebe();
    final s = _spiel;
    if (s.phase == Kuerzphase.weg) {
      if ((p - _plan!.apparat).distance < 17) _hoere(s.klopf());
      return;
    }
    if (s.phase == Kuerzphase.streicht) return _beruehre(p, p);
    if (s.phase != Kuerzphase.waehlt) return;
    for (final (n, i) in s.stapel.indexed) {
      if (!s.offen(i) || !_plan!.zettel(n).$1.contains(p)) continue;
      _falsch = i;
      return _hoere(s.nimm(i));
    }
  }

  @override
  void bewege(Offset p) {
    final von = _davor;
    _zeiger = _davor = p;
    lebe();
    if (_unten && _spiel.phase == Kuerzphase.streicht) _beruehre(von, p);
  }

  /// Der Stift fährt von [a] nach [b]. Hat er ein Wort zur Hälfte überstrichen, ist es weg.
  void _beruehre(Offset a, Offset b) {
    if (_nah < 0.9 || _lang == null) return;
    final schritte = math.max(1, ((b - a).distance / 1.2).ceil());
    for (var k = 0; k <= schritte; k++) {
      final p = Offset.lerp(a, b, k / schritte)!;
      for (var n = 0; n < _lang!.orte.length; n++) {
        final r = wort(n);
        if (p.dx < r.left - 0.3 || p.dx > r.right + 0.3 || p.dy < r.top || p.dy > r.bottom) continue;
        final (l, m) = _zug[n] ?? (p.dx, p.dx);
        _zug[n] = (math.min(l, p.dx), math.max(m, p.dx));
        if (_zug[n]!.$2 - _zug[n]!.$1 > math.min(r.width * 0.5, 6)) _streiche(n);
      }
    }
  }

  void _streiche(int n) {
    if (_spiel.phase != Kuerzphase.streicht) return;
    if (_spiel.streich(n) case final was?) {
      _strich[n] = 0;
      _hoere(was);
    }
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    _unten = false;
    lebe();
    if (!kurz || _spiel.phase != Kuerzphase.streicht || _nah < 0.9) return;
    for (var n = 0; n < _lang!.orte.length; n++) {
      if (wort(n).inflate(0.4).contains(p)) return _streiche(n);
    }
  }

  @override
  void verwerfe() => _unten = false;

  void _launig(String was, double dauer) {
    _stimmung = was;
    _laune = dauer;
  }

  void _hoere(Kuerzding? was) {
    if (was == null) return;
    final l = L.of(context), k = Klang.instanz, s = _spiel, w = widget.szene;
    void klinge(String n, double laut, [double hoehe = 1]) => k.spiele(n, laut: laut, tonhoehe: hoehe, spuerbar: false);
    void sagt(String t, [String sonst = '']) => t.isEmpty ? melde(sonst.isEmpty ? null : sonst) : melde(t, wer: _wer0.isEmpty ? null : _wer0);
    switch (was) {
      case Kuerzding.genommen:
        Haptics.selection();
        klinge('zettel', 0.5);
        _nah = 0;
        _strich.clear();
        _setze();
        // Mit Tasten steht der Stift danach gleich auf dem Blatt.
        if (zeigerSichtbar) _zeiger = _davor = wort(0).center;
        _unten = false;
        if (!_gesagt) {
          _gesagt = true;
          if (_ort == Kuerzort.besuch) klinge('regung_schere', 0.5);
          _launig('fragt', 1.8);
          sagt(w.text('zulang'), l.handgriff_kuerzen_zulang);
        } else {
          melde(null);
        }
      case Kuerzding.frueh:
        Haptics.medium();
        klinge('regung_taste', 0.4);
        _wackel = 0.5;
        _launig('nein', 1.6);
        sagt(s.saetze[_falsch!].frueh, l.handgriff_kuerzen_frueh);
      case Kuerzding.gestrichen:
        Haptics.selection();
        klinge('stift', 0.55, 0.9);
      case Kuerzding.gefragt:
        Haptics.medium();
        klinge('stift', 0.5);
        if (_ort == Kuerzort.besuch) klinge('regung_schere', 0.5);
        _launig('fragt', 1.8);
        final f = w.worte('fehlt');
        sagt(f.isEmpty ? '' : f[(s.fragen - 1) % f.length], l.handgriff_kuerzen_fehlt);
      case Kuerzding.zurueck:
        klinge('hand_kratzen', 0.3, 1.5);
        _strich.removeWhere((n, _) => !s.weg.contains(n));
      case Kuerzding.kurz:
        Haptics.light();
        klinge('stift', 0.6);
        zeigeEffekt(_plan!.gross.center, funkeln: true);
        melde(null);
        s.dauer = math.max(1.9, (Vorleser.lies(context, s.saetze[s.hand!].kurz)?.inMilliseconds ?? 0) / 1000 + 0.9);
      case Kuerzding.gesagt:
        klinge('zettel', 0.4, 1.2);
        _fort = (s.durch.last, 0);
        _launig('gut', 1.8);
        _klappert = 1;
        if (_ort == Kuerzort.halle) klinge('gang_holz', 0.5, 1.5);
        if (_ort == Kuerzort.amt) klinge('eigen_schluessel', 0.35);
        if (s.phase == Kuerzphase.weg) {
          klinge('bandstopp', 0.5);
          melde(w.text('weg'));
        } else {
          sagt(s.saetze[s.durch.last].gut);
        }
      case Kuerzding.weg:
        break;
      case Kuerzding.klopf:
        Haptics.light();
        _druck = 1;
        klinge('knopf', 0.7);
      case Kuerzding.wieder:
        Haptics.medium();
        _druck = 1;
        klinge('knopf', 0.7);
        _launig('gut', 1.6);
        sagt(w.text('wieder'));
      case Kuerzding.fertig:
        Haptics.heavy();
        klinge(_ort == Kuerzort.halle ? 'eigen_knie' : 'zettel', 0.4, 1.2);
        _klappert = 1;
        _fort = (s.durch.last, 0);
        sagt(s.saetze[s.durch.last].gut);
        ruheTasten();
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    final l = L.of(context), s = _spiel, phase = s.phase, zuviel = [...s.zuviel];
    if (phase == Kuerzphase.sagt || phase == Kuerzphase.streicht && _nah < 0.9) return;
    final was = s.tipp();
    for (final n in zuviel) {
      if (s.weg.contains(n)) _strich.putIfAbsent(n, () => 0);
    }
    _strich.removeWhere((n, _) => !s.weg.contains(n));
    _hoere(was);
    final t = switch (phase) { Kuerzphase.waehlt => l.handgriff_kuerzen_tipp_zettel, Kuerzphase.streicht => l.handgriff_kuerzen_tipp_streich, _ => null };
    if (t != null && was != Kuerzding.kurz && was != Kuerzding.genommen) melde(t);
    setState(() {});
    lebe();
  }

  // ---------------------------------------------------------------------- Uhr

  Haltung get _haltung {
    final s = _spiel, was = s.geschafft && s.seit > 0.4 ? 'still' : (_laune > 0 ? _stimmung : (s.phase == Kuerzphase.sagt ? 'hin' : 'wartet'));
    if (was != _zuletzt) {
      _von = _zuletzt.isEmpty ? null : _letzte;
      _ueber = 0;
      _zuletzt = was;
    }
    final h = _ort == Kuerzort.telefon ? amHoerer(_wer!, zeit.value, was: was) : Kuerzorte.haltung(_ort, _wer!, zeit.value, was: was);
    return _letzte = _von == null || _ueber >= 1 ? h : Haltung.mische(_von!, h, Curves.easeInOut.transform(_ueber));
  }

  @override
  bool schritt(double dt) {
    if (_plan == null) return true;
    final s = _spiel, stand = s.stand, phase = s.phase, zu = s.fertig;
    if (s.schritt(dt) case final was?) _hoere(was);
    _nah = math.min(1, _nah + dt / 0.28);
    _laune = math.max(0, _laune - dt);
    _wackel = math.max(0, _wackel - dt);
    _klappert = math.max(0, _klappert - dt / 2.6);
    _druck = math.max(0, _druck - dt * 5);
    _ueber = math.min(1, _ueber + dt / 0.24);
    _schnee += ((s.phase == Kuerzphase.weg ? 1 - 0.22 * s.geklopft : 0) - _schnee) * (1 - math.exp(-dt * 12));
    for (final n in [..._strich.keys]) {
      _strich[n] = math.min(1, _strich[n]! + dt / 0.14);
    }
    if (_fort case (final i, final t)) _fort = t > 0.5 ? null : (i, t + dt);
    if (stand != s.stand || phase != s.phase || zu != s.fertig) setState(() {});
    return true;
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: switch (s.phase) {
        Kuerzphase.fertig => '',
        Kuerzphase.weg => l.handgriff_kuerzen_klopf,
        Kuerzphase.waehlt => widget.szene.text('auftrag', l.handgriff_kuerzen_auftrag),
        _ => widget.szene.text('streich', l.handgriff_kuerzen_streich),
      },
      stand: '${s.stand} / ${s.saetze.length}',
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldungUnten: g.height > g.width * 0.9 ? null : Kuerzplan.teil(g),
      meldung: meldung ?? (_begonnen ? null : widget.szene.text('anfang', l.handgriff_kuerzen_hilfe)),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('kuerzen-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('kuerzen-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _KuerzenState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, t = z.zeit.value, fein = Paint()..filterQuality = FilterQuality.medium, ganz = Offset.zero & (size / z.einheit);
    Rect voll(ui.Image b) => Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble());
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(z._raum!, voll(z._raum!), ganz, fein);

    // Drüben.
    final drueben = Path()..addPolygon(p.drueben, true);
    c
      ..save()
      ..clipPath(drueben);
    if (z._schnee < 0.98) {
      final h = z._haltung;
      z._wer!.male(c, Offset(p.steht.dx - p.breite / 2, p.steht.dy - p.breite * Mime.hoehe * 0.84), p.breite, h, davor: () => z._ort == Kuerzort.telefon ? Kuerzmaler.hoerer(c, z._wer!, h.kopfweg) : Kuerzorte.davor(c, z._ort, z._wer!, h, t, z._zuletzt));
      z._ort == Kuerzort.telefon ? Kuerzmaler.flimmern(c, p, t) : Kuerzorte.vorn(c, p, z._ort, t, z._klappert);
    }
    Kuerzmaler.schnee(c, p, t, z._schnee);
    c.restore();
    Kuerzmaler.kante(c, p, z._ort);

    // Der Tisch mit allen Zetteln, die noch nicht gesagt sind.
    final vorn = s.hand != null, matt = vorn || s.phase == Kuerzphase.weg;
    for (final (n, i) in s.stapel.indexed) {
      if (!s.offen(i) || i == s.hand) continue;
      final (r, w) = p.zettel(n);
      final b = z._bild(i), wackel = z._wackel > 0 && z._falsch == i ? math.sin(z._wackel * 40) * z._wackel : 0.0;
      c
        ..save()
        ..translate(r.center.dx + wackel, r.center.dy)
        ..rotate(w)
        ..drawImageRect(b, voll(b), Rect.fromCenter(center: Offset.zero, width: r.width + 2, height: r.height + 2), fein);
      if (s.glimmt == i) {
        c.drawRect(Rect.fromCenter(center: Offset.zero, width: r.width, height: r.height), Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.7
          ..color = Color.fromRGBO(140, 240, 155, 0.7 + 0.3 * math.sin(t * 6)));
      }
      c.restore();
    }
    if (matt) c.drawPath(Path()..fillType = PathFillType.evenOdd..addRect(ganz)..addPolygon(p.drueben, true), Paint()..color = Color.fromRGBO(20, 11, 5, 0.55 * (vorn ? z._nah : z._schnee)));
    if (s.phase == Kuerzphase.weg) {
      c
        ..save()
        ..translate(p.apparat.dx, p.apparat.dy)
        ..scale(p.hoch ? 1.15 : 0.95);
      c.drawOval(const Rect.fromLTRB(-15, 7, 15, 12), Paint()..color = const Color(0x77000000));
      Kuerzmaler.telefon(c, z._druck);
      maleTippRing(c, const Offset(0, -8.4), t, r: 6);
      c.restore();
    }
    if (vorn) _blatt(c, p, t);
    if (z._fort case (final i, final u)) _fliegt(c, p, i, u / 0.5);
    if (s.phase == Kuerzphase.streicht && z._nah >= 0.9 && (z._unten || !z.finger || z.zeigerSichtbar)) {
      c
        ..save()
        ..translate(z._zeiger.dx, z._zeiger.dy);
      Kuerzmaler.bleistift(c);
      c.restore();
    } else if (z.zeigerSichtbar && !s.geschafft) {
      maleZeiger(c, z._zeiger);
    }
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  void _blatt(Canvas c, Kuerzplan p, double t) {
    final s = z._spiel, i = s.hand!, satz = s.saetze[i], nah = Curves.easeOutCubic.transform(z._nah), von = p.zettel(s.stapel.indexOf(i)).$1, r = Rect.lerp(von, p.gross, nah)!;
    c
      ..save()
      ..translate(r.center.dx, r.center.dy)
      ..scale(r.width / p.gross.width, r.height / p.gross.height)
      ..translate(-p.gross.center.dx, -p.gross.center.dy);
    Kuerzmaler.blatt(c, p.gross, i, ort: z._ort);
    final f = Kuerzmaler.feld(p.gross).topLeft, lang = z._lang!, knapp = z._knapp!, u = s.phase == Kuerzphase.sagt ? Curves.easeInOut.transform(((s.seit - 0.25) / 0.6).clamp(0.0, 1.0)) : 0.0;
    var k = 0;
    for (final (n, w) in satz.worte.indexed) {
      final o = lang.orte[n].shift(f);
      if (w.kurz == null) {
        if (u >= 1) continue;
        final a = 1 - u, weg = s.weg.contains(n), w0 = Kuerzmaler.wort(w.wort, lang.grad, farbe: Color.fromRGBO(58, 58, 64, a * (weg ? 0.55 : 1)));
        w0
          ..paint(c, o.topLeft + Offset(0, (o.height - w0.height) / 2 + 2 * u))
          ..dispose();
        if (z._strich[n] case final x?) Kuerzmaler.strich(c, o.translate(0, 2 * u), n + i * 20, x, alpha: a);
        continue;
      }
      final ziel = knapp.orte[k++].shift(f), q = Rect.lerp(o, ziel, u)!, grad = lang.grad + (knapp.grad - lang.grad) * u, frage = s.frage == n;
      final w0 = Kuerzmaler.wort(u > 0.5 ? w.kurz! : w.wort, grad, farbe: frage ? const Color(0xFFB4552A) : const Color(0xFF3A3A40));
      w0
        ..paint(c, q.topLeft + Offset(0, (q.height - w0.height) / 2))
        ..dispose();
      if (frage) Kuerzmaler.strich(c, o, n + i * 20, math.min(1, s.frageSeit / 0.14), alpha: ((KuerzenSpiel.radiert - s.frageSeit) / 0.3).clamp(0.0, 1.0));
    }
    c.restore();
  }

  /// Gesagt ist gesagt: Der Zettel fliegt durch die Leitung.
  void _fliegt(Canvas c, Kuerzplan p, int i, double u) {
    final a = Curves.easeIn.transform(u.clamp(0.0, 1.0)), o = Offset.lerp(p.gross.center, p.steht - Offset(0, p.breite * 0.5), a)!, k = 1 - 0.86 * a;
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(-0.5 * a)
      ..scale(k)
      ..translate(-p.gross.center.dx, -p.gross.center.dy);
    Kuerzmaler.blatt(c, p.gross, i, ort: z._ort);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
