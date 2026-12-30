import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/kurbelrechner.dart';
import 'bild/stift.dart' show farbeAus, rastere;
import 'handgriff.dart';
import 'kurbelrechner_spiel.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Auf einer Rechenmaschine mit Kurbel nachrechnen ([RechenSpiel]).
class Kurbelrechner extends StatefulWidget {
  const Kurbelrechner({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Kurbelrechner> createState() => _KurbelrechnerState();
}

/// Was man gerade anfasst.
enum _Fass { blatt, schieber, kurbel, schlitten, knopf }

class _KurbelrechnerState extends HandgriffZustand<Kurbelrechner> {
  late final _spiel = RechenSpiel(widget.szene);

  /// Für Tests.
  RechenSpiel get spiel => _spiel;
  Rechenplan get plan => _plan!;

  Rechenplan? _plan;
  Size? _groesse;
  ui.Image? _tisch, _gehaeuse, _schlittenbild, _ziffern;
  final _blaetter = <ui.Image>[];
  List<Offset> _striche = const [];

  Offset _zeiger = Offset.zero;
  bool _begonnen = false, _ende = false;

  _Fass? _fass;
  int _nr = 0;
  Offset _griff = Offset.zero;

  /// Welcher Knopf gedrückt bleibt: 1 kurbelt weiter, -1 zurück.
  int _haelt = 0;
  double _seitHalt = 0;

  late final _schieber = List.filled(RechenSpiel.stellen, 0.0);
  double _schlitten = 0, _zug = 0, _heil = 0, _voll = 0;

  /// Wie weit das Fenster auf null zurückgelaufen ist, und was vorher darin stand.
  double _nullt = 1;
  int _vorher = 0;
  late final _tinte = List.filled(_spiel.zettel.length, 0.0), _rest = List.filled(_spiel.zettel.length, 0.0);

  bool get _vorrat => _spiel.zettel.first.vorrat;

  @override
  void dispose() {
    _raeume();
    _spiel.dispose();
    super.dispose();
  }

  void _raeume() {
    for (final b in [_tisch, _gehaeuse, _schlittenbild, _ziffern, ..._blaetter]) {
      b?.dispose();
    }
    _blaetter.clear();
  }

  @override
  Object? dingBei(Offset p) {
    if (_blattBei(p) case final i?) return _spiel.darfLegen(i) ? i : null;
    final q = _plan!.maschine(p), n = _spiel.schlitten.toDouble();
    for (final m in [Rechenplan.plus, Rechenplan.minus, Rechenplan.leeren, Rechenplan.null_(n)]) {
      if ((q - m).distance < 3.3) return m;
    }
    for (final m in [Rechenplan.zurueck(n), Rechenplan.vor(n)]) {
      if (_nah(q, m)) return m;
    }
    if ((q - Rechenplan.nabe).distance < 10.4) return Rechenplan.nabe;
    final i = ((Rechenplan.einer - q.dx) / Rechenplan.teilung).round();
    return q.dy > 2.5 && q.dy < 30.6 && i >= 0 && i < RechenSpiel.stellen && (q.dx - Rechenplan.spalte(i)).abs() < 2.5 ? -1 - i : null;
  }

  @override
  Offset get zeiger => _zeiger;

  /// Eine Zahl, wie sie auf dem Zettel steht: Cent hinter dem Komma, und das Zeichen dort, wo es in der Sprache hingehört.
  String _zahl(int n, {bool zeichen = true}) {
    final l = L.of(context), englisch = l.localeName.startsWith('en'), k = _spiel.komma, geld = zeichen ? widget.szene.text('geld') : '';
    var t = '$n';
    if (k > 0) {
      t = t.padLeft(k + 1, '0');
      t = '${t.substring(0, t.length - k)}${englisch ? '.' : ','}${t.substring(t.length - k)}';
    }
    return geld.isEmpty ? t : (englisch ? '$geld$t' : '$t $geld');
  }

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    _raeume();
    final s = _spiel, l = L.of(context), p = _plan = Rechenplan(frei, flaeche, s.zettel.length, vorrat: _vorrat), fein = einheit * math.min(dichte, 2.6), grob = einheit * math.min(dichte, 2);
    _tisch = rastere(flaeche * grob, (c) {
      c.scale(grob);
      Rechenmaler.tisch(c, p);
    });
    for (final (i, z) in s.zettel.indexed) {
      final r = p.zettel[i];
      _blaetter.add(
        rastere(Size(r.width + 3 * p.e, r.height + 3 * p.e) * fein, (c) {
          c
            ..scale(fein)
            ..translate(p.e, p.e);
          if (z.vorrat) {
            _striche = Rechenmaler.strichliste(c, r.size, z.stueck, titel: z.titel);
          } else {
            Rechenmaler.rechnung(c, r.size, i, titel: z.titel, posten: l.handgriff_kurbelrechner_posten('${z.stueck}', z.ware, _zahl(z.preis)), bezahlt: l.handgriff_kurbelrechner_bezahlt(_zahl(z.bezahlt)));
          }
        }),
      );
    }
    final m = fein * p.k;
    _gehaeuse = rastere(const Size(58, 49) * m, (c) {
      c
        ..scale(m)
        ..translate(3, 1.5);
      Rechenmaler.gehaeuse(c, farbeAus(widget.szene.text('farbe')) ?? const Color(0xFF1F4A44), widget.szene.text('marke', 'KURBELFIX'), s.komma);
    });
    _schlittenbild = rastere(const Size(44, 15) * m, (c) {
      c
        ..scale(m)
        ..translate(33, 6);
      Rechenmaler.schlitten(c, s.komma);
    });
    _ziffern = rastere(Size(Rechenplan.ziffer.width, Rechenplan.ziffer.height * 11) * m, (c) {
      c.scale(m);
      Rechenmaler.ziffern(c);
    });
    if (!_begonnen) _zeiger = s.liegt == null ? p.zettel.first.center : p.welt(Offset(Rechenplan.spalte(0), Rechenplan.schieber(0)));
  }

  int? _blattBei(Offset p) {
    final i = _plan!.zettel.indexWhere((r) => r.contains(p));
    return i < 0 ? null : i;
  }

  @override
  void druecke(Offset p) {
    _zeiger = p;
    if (!_begonnen) setState(() => _begonnen = true);
    lebe();
    final s = _spiel;
    if (s.geschafft) return;
    final q = _plan!.maschine(p);
    _fass = null;
    _griff = p;
    if (_blattBei(p) case final i?) {
      if (s.darfLegen(i)) {
        _fass = _Fass.blatt;
        _nr = i;
      }
      return;
    }
    for (final (m, r) in const [(Rechenplan.plus, 1), (Rechenplan.minus, -1)]) {
      if ((q - m).distance < 3.3) {
        _fass = _Fass.knopf;
        _haelt = r;
        _seitHalt = 0;
        _hoere(s.kurble(r));
        return;
      }
    }
    if ((q - Rechenplan.leeren).distance < 4) {
      _hoere(s.stelleAlle(0));
      return;
    }
    if ((q - Rechenplan.nabe).distance < 10.4) {
      _fass = _Fass.kurbel;
      Haptics.selection();
      return;
    }
    if (q.dy > 30.6 && q.dy < 45) {
      final n = s.schlitten.toDouble();
      if ((q - Rechenplan.null_(n)).distance < 3.4) {
        _loesche(s.loesche());
      } else if (_nah(q, Rechenplan.zurueck(n))) {
        _hoere(s.schiebe(s.schlitten - 1));
      } else if (_nah(q, Rechenplan.vor(n))) {
        _hoere(s.schiebe(s.schlitten + 1));
      } else if (q.dx > -2 && q.dx < 54) {
        _fass = _Fass.schlitten;
        _nr = s.schlitten;
      }
      return;
    }
    final i = ((Rechenplan.einer - q.dx) / Rechenplan.teilung).round();
    if (q.dy > 2.5 && q.dy < 30.6 && i >= 0 && i < RechenSpiel.stellen && (q.dx - Rechenplan.spalte(i)).abs() < 2.5) {
      // Oben auf der Ziffer zählt Antippen eins weiter, unten springt der Schieber dorthin.
      if (q.dy < 9) {
        _hoere(s.stelle(i, (s.stell[i] + 1) % 10));
        return;
      }
      _fass = _Fass.schieber;
      _nr = i;
      _stelle(q);
    }
  }

  bool _nah(Offset q, Offset m) => (q.dx - m.dx).abs() < 4.4 && (q.dy - m.dy).abs() < 3;

  void _stelle(Offset q) => _hoere(_spiel.stelle(_nr, ((q.dy - Rechenplan.schlitzOben) / (Rechenplan.schlitzUnten - Rechenplan.schlitzOben) * 9).round().clamp(0, 9)));

  @override
  void bewege(Offset p) {
    final war = _zeiger;
    _zeiger = p;
    if (!gedrueckt || _fass == null) return;
    lebe();
    final q = _plan!.maschine(p);
    switch (_fass!) {
      case _Fass.schieber:
        _stelle(q);
      case _Fass.kurbel:
        final a = _plan!.maschine(war) - Rechenplan.nabe, b = q - Rechenplan.nabe;
        if (a.distance < 1 || b.distance < 1) return;
        var d = b.direction - a.direction;
        if (d > math.pi) d -= 2 * math.pi;
        if (d < -math.pi) d += 2 * math.pi;
        _spiel.drehe(d / (2 * math.pi), _hoere);
      case _Fass.schlitten:
        _zug = (q.dx - _plan!.maschine(_griff).dx) / Rechenplan.teilung;
        final n = (_nr + _zug).round().clamp(0, RechenSpiel.schlittenMax);
        if (n != _spiel.schlitten) _hoere(_spiel.schiebe(n));
      case _Fass.blatt:
      case _Fass.knopf:
        break;
    }
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final f = _fass;
    _fass = null;
    _haelt = 0;
    switch (f) {
      case _Fass.blatt:
        // Antippen genügt. Oder man zieht ihn vor die Maschine.
        if (kurz || _blattBei(p) != _nr) _lege(_nr);
      case _Fass.kurbel:
        if (kurz && _spiel.kurbel.abs() < 0.03) {
          _spiel.kurbel = 0;
          _hoere(_spiel.kurble(1));
        } else {
          _spiel.lasse();
        }
      default:
        break;
    }
    setState(() {});
  }

  @override
  void verwerfe() {
    if (_fass == _Fass.kurbel) _spiel.lasse();
    _fass = null;
    _haelt = 0;
  }

  void _lege(int i) {
    final war = _spiel.werk, was = _spiel.lege(i);
    if (was == null) return;
    if (war != 0) _laufZurueck(war);
    _hoere(was);
    if (war != 0) Klang.instanz.spiele('hand_rad', laut: 0.45, tonhoehe: 1.2, spuerbar: false);
  }

  void _loesche(Rechending? was) {
    if (was == null) return;
    // Das Fenster steht schon auf null, was vorher darin war, läuft nur noch zurück.
    _nullt = 0;
    _hoere(was);
  }

  void _laufZurueck(int von) {
    _nullt = 0;
    _vorher = von;
  }

  void _hoere(Rechending? was) {
    if (was == null) return;
    final k = Klang.instanz, szene = widget.szene, l = L.of(context), s = _spiel;
    void klinge(String n, double laut, [double hoehe = 1]) => k.spiele(n, laut: laut, tonhoehe: hoehe, spuerbar: false);
    // Wer weiterdreht, wenn ein Zettel fertig ist, verdreht sich nur den nächsten.
    void los() {
      _fass = null;
      _haelt = 0;
    }

    switch (was) {
      case Rechending.gelegt:
        Haptics.selection();
        klinge('hand_blatt', 0.5);
        melde(null);
      case Rechending.gestellt:
        Haptics.selection();
        klinge('rasten', 0.35, 1.25);
      case Rechending.zahn:
        klinge('rasten', 0.16, 0.95 + 0.03 * (s.kurbel.abs() * 10).round());
        return;
      case Rechending.gedreht:
        Haptics.selection();
        klinge('riegel', 0.4, 1.15);
        if (meldung != null && s.jetzt != null) melde(null);
      case Rechending.klemmt:
        Haptics.medium();
        klinge('tisch_glocke', 0.4, 0.8);
        melde(l.handgriff_kurbelrechner_klemmt);
      case Rechending.geschoben:
        Haptics.selection();
        klinge('riegel', 0.35, 0.8);
      case Rechending.leer:
        klinge('hand_rad', 0.5, 1.2);
      case Rechending.voll:
        los();
        klinge('glocke', 0.4, 1.2);
        melde(szene.text('fehlt', l.handgriff_kurbelrechner_voll));
      case Rechending.fehlt:
        los();
        klinge('glocke', 0.5);
        melde(szene.text('fehlt', l.handgriff_kurbelrechner_mehr));
        zeigeEffekt(_plan!.zettel[s.liegt!].bottomRight - Offset(6, 3) * _plan!.e);
      case Rechending.stimmt:
        los();
        Haptics.selection();
        klinge('stift', 0.5);
        k.taste(67 + const [0, 2, 4, 5, 7][s.gerechnet % 5], art: 'klavier', laut: 0.35, nach: const Duration(milliseconds: 180));
        melde(szene.text('stimmt', l.handgriff_kurbelrechner_stimmt));
      case Rechending.ganz:
        los();
        Haptics.medium();
        klinge('erfolg', 0.4);
        melde(szene.text('ganz', l.handgriff_kurbelrechner_ganz));
        zeigeEffekt(_plan!.welt(Offset(Rechenplan.einerUnten(_schlitten), 36)), funkeln: true);
        ruheTasten();
      case Rechending.fertig:
        break;
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    final war = _spiel.werk, lag = _spiel.liegt, was = _spiel.tipp();
    if (was == Rechending.leer || (lag != _spiel.liegt && war != 0)) _laufZurueck(war);
    _hoere(was);
    setState(() {});
    lebe();
  }

  @override
  bool schritt(double dt) {
    final s = _spiel;
    if (_plan == null) return true;
    if (_nullt >= 1) _vorher = s.werk;
    final zu = s.fertig, lag = s.jetzt, zaehler = s.zaehler;
    double hin(double von, double bis, double je) => von + (bis - von) * (1 - math.exp(-dt * je));
    for (var i = 0; i < _schieber.length; i++) {
      _schieber[i] = hin(_schieber[i], s.stell[i].toDouble(), 26);
    }
    // Beim Ziehen gibt er ein wenig nach, sonst rastet er ein.
    final nach = _fass == _Fass.schlitten ? (_nr + _zug - s.schlitten).clamp(-0.4, 0.4) * 0.5 : 0.0;
    _schlitten = hin(_schlitten, s.schlitten + nach, 18);
    _nullt = math.min(1, _nullt + dt * 2.6);
    for (var i = 0; i < _tinte.length; i++) {
      _tinte[i] = hin(_tinte[i], s.stand[i] > 0 || s.fertigGerechnet(i) ? 1 : 0, 5);
      _rest[i] = hin(_rest[i], s.zettel[i].falsch && s.fertigGerechnet(i) ? 1 : 0, 3);
    }
    _heil = hin(_heil, s.geschafft ? 1 : 0, 3);
    if (_vorrat) _voll = _nullt < 1 ? hin(_voll, 0, 6) : hin(_voll, _imFenster / s.zettel.first.voll, 9);
    if (_haelt != 0 && s.ruht && (_seitHalt += dt) > 0.12) _hoere(s.kurble(_haelt));
    s.schritt(dt, _hoere);
    if (zu != s.fertig || lag != s.jetzt || zaehler != s.zaehler) setState(() {});
    return true;
  }

  /// Zwischen einer Drittel- und fast einer ganzen Umdrehung drehen sich die Rollen.
  double get _rollt => Curves.easeInOut.transform(((_spiel.kurbel.abs() - 0.25) / 0.7).clamp(0.0, 1.0));
  int get _danach => _spiel.kurbel == 0 ? _spiel.werk : _spiel.werk + (_spiel.kurbel > 0 ? 1 : -1) * _spiel.wert * _spiel.schub;
  double get _imFenster => _spiel.werk + (_danach - _spiel.werk) * _rollt;

  double _rolle(int von, int nach, int stelle, double f) {
    final m = math.pow(10, stelle).toInt(), a = von ~/ m % 10, b = nach ~/ m % 10;
    if (a == b) return a.toDouble();
    return nach > von ? a + (b - a) % 10 * f : a - (a - b) % 10 * f;
  }

  double _unten(int stelle) => _nullt < 1 ? _rolle(_vorher, 0, stelle, Curves.easeInOut.transform(_nullt)) : _rolle(_spiel.werk, _danach, stelle, _rollt);
  double _gezaehlt(int stelle) {
    final s = _spiel, n = s.zaehler.abs(), dann = s.kurbel == 0 ? n : (s.zaehler + (s.kurbel > 0 ? 1 : -1) * s.schub).abs();
    return _rolle(n, dann, stelle, _rollt);
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  /// Was unten steht, solange niemand sonst etwas sagt: der nächste Handgriff.
  String _zeile(L l) {
    final s = _spiel;
    if (s.geschafft) return '';
    if (!_begonnen) return widget.szene.text('anfang', l.handgriff_kurbelrechner_los);
    final j = s.jetzt;
    if (j == null) return l.handgriff_kurbelrechner_los;
    final mal = j.mal.abs(), zahl = _zahl(j.setz, zeichen: false);
    if (mal >= 10 && s.wert == j.setz && s.schlitten == 0 && s.zaehler.abs() < mal - mal % 10) return l.handgriff_kurbelrechner_schlitten;
    return j.mal > 0 ? l.handgriff_kurbelrechner_vor(zahl, mal) : l.handgriff_kurbelrechner_zurueck(zahl, mal);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel, zeile = _zeile(l);
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_kurbelrechner_auftrag),
      stand: s.geschafft || s.zettel.length == 1 ? null : '${s.gerechnet} / ${s.zettel.length}',
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldungUnten: g.height > g.width * 0.9 ? null : Rechenplan.teil(g),
      meldung: meldung ?? (zeile.isEmpty ? null : zeile),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('kurbelrechner-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('kurbelrechner-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _KurbelrechnerState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, t = z.zeit.value, e = p.e, glatt = Paint()..filterQuality = FilterQuality.medium;
    void bild(ui.Image b, Rect r, [Paint? stift]) => c.drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()), r, stift ?? glatt);
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    bild(z._tisch!, Offset.zero & p.g);
    if (z._vorrat) {
      final v = s.zettel.first, heute = z.widget.szene.ganz('heute', -1);
      Rechenmaler.flasche(c, p.flasche, z._voll, heute < 0 ? null : heute / v.voll, '${v.voll}', t, trifft: s.geschafft);
    }
    for (var i = 0; i < s.zettel.length; i++) {
      if (z._fass == _Fass.blatt && z._nr == i && z.gezogen) continue;
      _blatt(c, bild, i, p.zettel[i], t);
    }
    // Die Maschine.
    c
      ..save()
      ..translate(p.o.dx, p.o.dy)
      ..scale(p.k);
    bild(z._gehaeuse!, const Rect.fromLTWH(-3, -1.5, 58, 49));
    for (var i = 0; i < RechenSpiel.stellen; i++) {
      Rechenmaler.rolle(c, z._ziffern!, Offset(Rechenplan.spalte(i), 6), z._schieber[i]);
      Rechenmaler.griff(c, Offset(Rechenplan.spalte(i), Rechenplan.schieber(z._schieber[i])), gehalten: z._fass == _Fass.schieber && z._nr == i);
    }
    for (var i = 0; i < 3; i++) {
      Rechenmaler.rolle(c, z._ziffern!, Offset(47.6 - 3.4 * i, 5.6), z._gezaehlt(i), g: const Size(2.6, 3.6));
    }
    final x = Rechenplan.einerUnten(z._schlitten);
    bild(z._schlittenbild!, Rect.fromLTWH(x - 33, 30, 44, 15));
    for (var i = 0; i < RechenSpiel.fenster; i++) {
      Rechenmaler.rolle(c, z._ziffern!, Offset(x - Rechenplan.teilung * i, 36), z._unten(i), hell: s.werk ~/ math.pow(10, i) > 0 ? z._heil : 0);
    }
    Rechenmaler.kurbel(c, s.kurbel, gehalten: z._fass == _Fass.kurbel);
    c.restore();
    if (z._fass == _Fass.blatt && z.gezogen) _blatt(c, bild, z._nr, p.zettel[z._nr].shift(z._zeiger - z._griff), t, hebt: true);
    if (!s.geschafft && s.jetzt == null && (!z._begonnen || z.meldung == null)) {
      for (var i = 0; i < s.zettel.length; i++) {
        if (s.darfLegen(i)) {
          maleTippRing(c, p.zettel[i].center, t, r: 5 * e);
          break;
        }
      }
    }
    if (z.zeigerSichtbar && !s.geschafft) maleZeiger(c, z._zeiger, an: z.dingBei(z._zeiger) != null);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  void _blatt(Canvas c, void Function(ui.Image, Rect, [Paint?]) bild, int i, Rect r, double t, {bool hebt = false}) {
    final s = z._spiel, v = s.zettel[i], p = z._plan!, e = p.e, vorn = s.liegt == i && !hebt;
    if (hebt || (vorn && !v.vorrat)) {
      c.drawRect(
        r.inflate(0.4 * e).shift(Offset(0, hebt ? 1.6 * e : 0)),
        Paint()
          ..color = hebt ? const Color(0x66100C08) : const Color(0x8CFFD98A)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 1.2 * e),
      );
    }
    bild(z._blaetter[i], Rect.fromLTWH(r.left - e, r.top - e, r.width + 3 * e, r.height + 3 * e));
    if (v.vorrat) {
      // Jeder Tag, der schon abgezogen ist, leuchtet.
      final n = s.geschafft ? v.stueck : (s.stand[i] == 1 ? s.zaehler.abs() : 0), dy = (r.height / (v.stueck / 10).ceil()) * 0.27;
      final stift = Paint()
        ..strokeWidth = 0.62 * e
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFE0A030);
      for (final o in z._striche.take(n)) {
        c.drawLine(r.topLeft + o + Offset(0.22 * e, -dy), r.topLeft + o + Offset(-0.22 * e, dy), stift);
      }
      return;
    }
    if (z._tinte[i] > 0.02) {
      Rechenmaler.ergebnis(
        c,
        r,
        summe: z._zahl(v.summe, zeichen: false),
        gut: !v.falsch,
        rest: z._rest[i] < 0.02 ? null : L.of(z.context).handgriff_kurbelrechner_fehlt(z._zahl(v.summe - v.bezahlt, zeichen: false)),
        da: z._tinte[i],
      );
    }
    if (!vorn && s.liegt != null && !s.fertigGerechnet(i)) c.drawRect(r, Paint()..color = const Color(0x2E1A0E06));
    if (vorn && !s.fertigGerechnet(i) || vorn && s.geschafft) Rechenmaler.klammer(c, r, e);
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
