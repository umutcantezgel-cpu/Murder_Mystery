import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../ermittlung/bausteine.dart' show Sprecher;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/milchglas.dart';
import 'bild/mime.dart';
import 'bild/stift.dart' show rastere;
import 'handgriff.dart';
import 'milchglas_spiel.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Von drinnen auf das Milchglas der Haustür sehen und herausfinden, wer dort stehen und was er sagen muss ([MilchglasSpiel]).
class Milchglas extends StatefulWidget {
  const Milchglas({super.key, required this.szene, this.leute, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final Sprecher? Function(String id)? leute;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Milchglas> createState() => _MilchglasState();
}

class _MilchglasState extends HandgriffZustand<Milchglas> {
  late final _spiel = MilchglasSpiel(widget.szene);

  /// Für Tests.
  MilchglasSpiel get spiel => _spiel;
  Glasplan get plan => _plan!;

  Glasplan? _plan;
  Size? _groesse;
  ui.Image? _flur, _abend, _morgen, _glas;
  final _bilder = <Schatten, Schattenbild>{};
  Schattenbild? _kindFern;

  /// Das Kind von damals in lauter kleinen Bildern. Sie entstehen eins nach dem anderen, während man noch mit den Leuten zu tun hat.
  final _kind = <Schattenbild>[];
  Mime? _mime;
  static const _bilderJe = 16;
  static const _runde = 1.6;
  double _dichte = 1;

  Offset _zeiger = Offset.zero;
  bool _begonnen = false, _ende = false;

  /// Was vom Beschlag schon abgewischt ist, in Einheiten.
  final _bahn = Path();
  bool _wischt = false;

  int? _zettel;
  Offset _griff = Offset.zero, _los = Offset.zero;
  late final _ort = List<Offset>.filled(_spiel.worte.length, Offset.zero);
  double _grad = 2;

  // Sanfte Übergänge, alle von null bis eins.
  double _duckt = 0, _hebt = 0, _beschlag = 0, _erinnert = 0, _zettelDa = 0, _allein = 0;

  /// Was die Wanduhr zeigt. Um zehn vor sechs fängt es an.
  double _stunde = _jetzt;
  static const _jetzt = 5 + 50 / 60, _frueh = -4.75;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    _raeume();
    _spiel.dispose();
    super.dispose();
  }

  void _raeume() {
    for (final b in [_flur, _abend, _morgen, _glas]) {
      b?.dispose();
    }
    for (final b in _bilder.values) {
      b.dispose();
    }
    _bilder.clear();
    for (final b in _kind) {
      b.dispose();
    }
    _kind.clear();
    _kindFern?.dispose();
    _mime?.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  static Color _farbe(String t, Color sonst) => t.length == 7 ? Color(0xFF000000 | (int.tryParse(t.substring(1), radix: 16) ?? 0)) : sonst;

  LookDef _look(String id) {
    final a = widget.szene['aussehen'];
    return widget.leute?.call(id)?.look ?? (a is Map && a[id] is Map ? LookDef.fromJson((a[id] as Map).cast<String, dynamic>()) : const LookDef());
  }

  static const _haar = Color(0xFF7A4526);
  static const _damals = LookDef(coat: '#d9a53c', skin: '#f2cdb0', hair: '#7a4526', build: 'child', outfit: 'dress', gender: 'w', clothing: 'Gelbes Kleid', feature: 'zwei Zöpfe, ohne Brille');

  Schattenbild _damalsbild(double u, {double weich = 0.32, double dunkel = 0}) {
    final m = _mime!, r = _plan!.scheibe;
    return Schattenbild(m, Glasmaler.damals(m, u), breite: r.width * 0.6, hoehe: r.height * 0.6, dichte: _dichte * (weich > 0.5 ? 0.6 : 0.9), weich: weich, dunkel: dunkel, leib: const Color(0xFFC08E30), davor: (c) {
      Glasmaler.rock(c, m);
      Glasmaler.zoepfe(c, m, _haar);
    });
  }

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    final erst = _groesse == null;
    _groesse = pixel;
    _raeume();
    final p = _plan = Glasplan(frei, flaeche), d = math.min(dichte, 2.0), k = einheit * d, r = p.scheibe;
    ui.Image bild(Size g, void Function(Canvas c) male) => rastere(g * k, (c) {
      c.scale(k);
      male(c);
    });
    _flur = bild(flaeche, (c) => Glasmaler.flur(c, p));
    final hier = Offset.zero & r.size;
    _abend = bild(r.size, (c) => Glasmaler.strasse(c, hier, frueher: false));
    _morgen = bild(r.size, (c) => Glasmaler.strasse(c, hier, frueher: true));
    _glas = bild(r.size, (c) => Glasmaler.glas(c, hier));
    Color haut(LookDef l) => _farbe(l.skin, const Color(0xFFE0B89A));
    for (final (i, s) in [..._spiel.leute, _spiel.bleibt].indexed) {
      final look = _look(s.id), klein = look.build == 'small' || look.build == 'child', allein = s == _spiel.bleibt, b = r.width * (klein ? 0.44 : (allein ? 0.58 : 0.5));
      final m = Mime(look, b, k, haut: haut(look));
      _bilder[s] = Schattenbild(
        m,
        allein ? (ruhe(m, 0)..ha = Hand.flach.mit(w: 1.3)) : Glasmaler.draussen(m, i),
        breite: b,
        hoehe: r.height * (klein ? 0.62 : (allein ? 0.74 : 0.79 + 0.035 * (i * 2 % 3))),
        dichte: k * 0.6,
        weich: allein ? 1.1 : 0.62 + 0.34 * (i % 3),
        dunkel: allein ? 0.7 : 0.46 + 0.06 * (i % 3),
      );
      m.dispose();
    }
    _dichte = k;
    _mime = Mime(_damals, r.width * 0.6, k, haut: const Color(0xFFF2CDB0));
    _kindFern = _damalsbild(0, weich: 0.9, dunkel: 0.5);
    _kind.add(_damalsbild(0));
    final z = p.zettel(0);
    _grad = Glasmaler.grad([for (final w in _spiel.worte) w.text], z.width - 2.6, z.height);
    for (var i = 0; i < _ort.length; i++) {
      _ort[i] = p.zettel(i).center;
    }
    if (erst) _zeiger = p.fuss(_spiel.leute.firstOrNull?.x ?? 0.5) - Offset(0, r.height * 0.4);
  }

  // ------------------------------------------------------------------- Finger

  double _x(Offset p) => (p.dx - _plan!.scheibe.left) / _plan!.scheibe.width;

  /// Wer an dieser Stelle steht. Vorn ist, wer zuletzt gemalt wird.
  Schatten? _bei(Offset p) {
    final r = _plan!.scheibe;
    if (!r.inflate(3).contains(p)) return null;
    Schatten? wer;
    var nah = 0.2;
    for (final s in _spiel.leute) {
      final d = (s.x - _x(p)).abs();
      if (s.weg || s.geht || d > nah || p.dy < r.bottom + _bilder[s]!.rand.top + 2) continue;
      nah = d;
      wer = s;
    }
    return wer ?? ((_x(p) - 0.5).abs() < 0.24 && _spiel.da.isNotEmpty ? _spiel.bleibt : null);
  }

  @override
  void druecke(Offset p) {
    _zeiger = p;
    if (!_begonnen) setState(() => _begonnen = true);
    lebe();
    switch (_spiel.phase) {
      case Glasphase.gedraenge:
        if (_bei(p) case final s?) _hoere(_spiel.fass(s, _x(p)), wer: s);
      case Glasphase.wischen:
        _wischt = _plan!.scheibe.inflate(3).contains(p);
        if (_wischt) {
          _bahn.moveTo(p.dx, p.dy);
          _wische(p);
        }
      case Glasphase.fluestern when _spiel.heute:
        for (var i = 0; i < _ort.length; i++) {
          if (_spiel.zerknuellt[i] || !_plan!.zettel(i).shift(_ort[i] - _plan!.zettel(i).center).inflate(0.5).contains(p)) continue;
          _zettel = i;
          _griff = _ort[i] - p;
          Haptics.selection();
          Klang.instanz.spiele('zettel', laut: 0.4, spuerbar: false);
        }
      case Glasphase.fluestern || Glasphase.still:
    }
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    if (!gedrueckt) return;
    lebe();
    if (_spiel.phase == Glasphase.gedraenge) _spiel.zieh(_x(p));
    if (_wischt) _wische(p);
    if (_zettel case final i?) _ort[i] = p + _griff;
  }

  void _wische(Offset p) {
    final r = _plan!.scheibe, b = _breit;
    _bahn.lineTo(p.dx + 0.01, p.dy);
    streicht();
    _hoere(_spiel.wisch(_x(p), (p.dy - r.top) / r.height, b / 2 / r.width, b / 2 / r.height));
  }

  /// So breit wischt eine Hand.
  double get _breit => _plan!.scheibe.width * 0.27;

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    _wischt = false;
    if (_spiel.phase == Glasphase.gedraenge) _hoere(_spiel.lass(kurz: kurz));
    if (_zettel case final i?) {
      _zettel = null;
      _los = _ort[i];
      // Antippen genügt, sonst muss der Zettel bis zum Schatten.
      if (kurz || (_los - _plan!.ohr).distance < _plan!.scheibe.width * 0.42) _hoere(_spiel.fluestere(i), zettel: i);
    }
  }

  @override
  void verwerfe() {
    _wischt = false;
    _zettel = null;
    if (_spiel.phase == Glasphase.gedraenge) _spiel.lass();
  }

  void _hoere(Glasding? was, {Schatten? wer, int? zettel}) {
    if (was == null) return;
    final k = Klang.instanz, w = widget.szene, s = _spiel;
    void klinge(String n, double laut, [double hoehe = 1]) => k.spiele(n, laut: laut, tonhoehe: hoehe, spuerbar: false);
    void sage(String t) => t.isEmpty ? null : melde(t);
    switch (was) {
      case Glasding.ruft:
        Haptics.light();
        // Die Scheibe zittert, und wer dahinter sitzt, macht sich klein.
        klinge('regung_glas', 0.5, 0.8);
        klinge('klopfen', 0.4, 0.9 + 0.05 * (s.leute.where((x) => x.gerufen).length % 4));
        _duckt = 1;
        sage(wer?.text ?? '');
      case Glasding.geht:
        klinge('schritt_stein', 0.5);
      case Glasding.wieder:
        klinge('schritt_stein', 0.5, 1.2);
        sage(s.leute.lastWhere((x) => x.warDa && !x.weg && !x.geht).wieder);
      case Glasding.bleibt:
        Haptics.light();
        klinge('regung_fuss', 0.4);
        sage(w.text('falsch'));
      case Glasding.allein:
        klinge('tau', 0.5);
        sage(w.text('allein'));
      case Glasding.damals:
        Haptics.medium();
        klinge('regung_uhr', 0.7);
        klinge('bunt_glueck', 0.18);
        sage(w.text('damals'));
      case Glasding.heute:
        klinge('zettel', 0.5);
        sage(w.text('heute'));
      case Glasding.falsch:
        Haptics.light();
        klinge('blatt', 0.6, 0.8);
        _duckt = 1;
        if (zettel != null) sage(s.worte[zettel].sagt);
      case Glasding.richtig:
        Haptics.heavy();
        klinge('regung_stoff', 0.5);
        klinge('erfolg', 0.3);
        zeigeEffekt(_plan!.ohr, funkeln: true);
        sage(w.text('stimmt'));
        ruheTasten();
      case Glasding.fertig:
        break;
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    final s = _spiel, l = L.of(context), vor = s.phase, war = s.glimmt, voll = {for (var i = 0; i < s.worte.length; i++) if (s.zerknuellt[i]) i};
    final was = s.tipp();
    if (vor == Glasphase.gedraenge) {
      if (was == null && s.glimmt != null) melde(l.handgriff_milchglas_tipp);
      _hoere(was, wer: war == null ? null : s.leute[war]);
    } else if (vor == Glasphase.wischen) {
      // Eine ganze Bahn wischt sich von selbst.
      final r = _plan!.scheibe, y = r.top + r.height * (s.anteil.clamp(0.0, 1.0) - 0.08).clamp(0.05, 0.95);
      _bahn
        ..moveTo(r.left, y - _breit * 0.3)
        ..lineTo(r.right, y - _breit * 0.3)
        ..lineTo(r.left, y);
      streicht();
      _hoere(was);
    } else {
      for (var i = 0; i < s.worte.length; i++) {
        if (s.zerknuellt[i] && !voll.contains(i)) {
          _hoere(Glasding.falsch, zettel: i);
          return;
        }
      }
      _hoere(was);
    }
    setState(() {});
    lebe();
  }

  // ---------------------------------------------------------------------- Uhr

  @override
  bool schritt(double dt) {
    if (_plan == null) return true;
    final s = _spiel, zu = s.fertig, phase = s.phase, p = _plan!;
    if (_begonnen && _kind.length < _bilderJe) _kind.add(_damalsbild(_kind.length / _bilderJe));
    if (s.schritt(dt) case final was?) _hoere(was);
    double hin(double von, double bis, double je) => von + (bis - von) * (1 - math.exp(-dt * je));
    final ruft = s.leute.isEmpty ? 1.0 : s.leute.where((x) => x.gerufen).length / s.leute.length, damals = phase == Glasphase.fluestern && !s.heute;
    _duckt = hin(_duckt, 0, 0.9);
    _hebt = hin(_hebt, s.geschafft ? 1 : (damals ? 0.45 : 0), 2.2);
    _beschlag = hin(_beschlag, switch (phase) { Glasphase.gedraenge => 0.5 * ruft, Glasphase.wischen => 1, _ => 0 }, 2.4);
    _erinnert = hin(_erinnert, phase == Glasphase.wischen || damals ? 1 : 0, phase == Glasphase.wischen ? 6 : 2);
    _allein = hin(_allein, s.geschafft ? 1 : 0, 2);
    _zettelDa = hin(_zettelDa, s.heute && !s.geschafft ? 1 : 0, 5);
    // Beim Wischen läuft die Uhr zurück bis zum Morgen, danach wieder vor.
    _stunde = hin(_stunde, _jetzt + (_frueh - _jetzt) * switch (phase) { Glasphase.wischen => (s.anteil / MilchglasSpiel.genug).clamp(0.0, 1.0), Glasphase.fluestern when damals => 1, _ => 0 }, 3);
    for (var i = 0; i < _ort.length; i++) {
      if (_zettel != i) _ort[i] = Offset.lerp(_ort[i], p.zettel(i).center + Offset(0, s.zerknuellt[i] ? 6 : 0), 1 - math.exp(-dt * 9))!;
    }
    if (zu != s.fertig || phase != s.phase) setState(() {});
    return true;
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: switch (s.phase) {
        Glasphase.gedraenge => widget.szene.text('auftrag', l.handgriff_milchglas_auftrag),
        Glasphase.wischen => l.handgriff_milchglas_wischen,
        Glasphase.fluestern when s.heute => l.handgriff_milchglas_fluestern,
        _ => '',
      },
      stand: s.phase == Glasphase.gedraenge ? '${s.gegangen} / ${s.leute.length}' : null,
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldungUnten: g.height > g.width * 0.9 ? null : Glasplan.teil(g),
      meldung: meldung ?? (_begonnen ? null : widget.szene.text('anfang', l.handgriff_milchglas_hilfe)),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('milchglas-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('milchglas-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _MilchglasState z;

  static void _bild(Canvas c, ui.Image b, Rect r, [double deckt = 1]) => c.drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()), r, Paint()
    ..filterQuality = FilterQuality.medium
    ..color = Color.fromRGBO(0, 0, 0, deckt.clamp(0, 1)));

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, t = z.zeit.value, r = p.scheibe;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    c
      ..save()
      ..clipRect(r);
    _scheibe(c, s, p, r, t);
    c.restore();
    _bild(c, z._flur!, Offset.zero & p.g);
    Glasmaler.uhr(c, p.uhr, z._stunde);
    Glasmaler.sessel(c, p, t, duckt: z._duckt, hebt: z._hebt);
    _zettel(c, s, p, t);
    if (!z._begonnen && s.leute.isNotEmpty) maleTippRing(c, p.fuss(s.leute.first.x) - Offset(0, r.height * 0.42), t, r: 5);
    if (z.zeigerSichtbar && !s.geschafft) maleZeiger(c, z._zeiger);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  void _scheibe(Canvas c, MilchglasSpiel s, Glasplan p, Rect r, double t) {
    final wischt = s.phase == Glasphase.wischen;
    if (z._erinnert > 0.01) {
      // So war es damals. Man sieht es nur, wo gewischt ist.
      _bild(c, z._morgen!, r);
      _kind(c, p, t);
      c.saveLayer(r, Paint()..color = Color.fromRGBO(0, 0, 0, wischt ? 1 : 1 - z._erinnert));
    }
    _bild(c, z._abend!, r);
    final allein = z._bilder[s.bleibt]!, fuss = p.fuss(s.bleibt.x);
    if (z._allein > 0.01) z._kindFern!.male(c, fuss, deckt: z._allein * 0.75, gross: 1.12);
    allein.male(c, fuss, deckt: 1 - z._allein * 0.35, gross: s.da.isEmpty ? 1 : 0.94);
    for (final (i, x) in s.leute.indexed) {
      if (x.weg) continue;
      // Wer ruft, wippt dabei.
      final wippt = x.geht ? 0.5 * math.sin(x.x * 30).abs() : 0.3 * math.sin(t * (1.7 + 0.3 * i) + i);
      z._bilder[x]!.male(c, p.fuss(x.x) + Offset(0, wippt));
      if (s.phase == Glasphase.gedraenge && s.glimmt == i) maleTippRing(c, p.fuss(x.x) + Offset(0, z._bilder[x]!.rand.top * 0.62), t, r: 6);
    }
    if (z._beschlag > 0.01) {
      final a = z._beschlag;
      c.drawRect(r, Paint()..color = Color.fromRGBO(206, 218, 224, 0.66 * a));
      for (final (x, y, w) in const [(0.3, 0.42, 0.5), (0.72, 0.36, 0.44), (0.5, 0.66, 0.6)]) {
        final o = Offset(r.left + r.width * x, r.top + r.height * y);
        c.drawCircle(o, r.width * w, Paint()..shader = ui.Gradient.radial(o, r.width * w, [Color.fromRGBO(240, 246, 248, 0.42 * a), const Color(0x00F0F6F8)]));
      }
      // Ein paar Tropfen laufen hinunter.
      for (var i = 0; i < 5; i++) {
        final x = r.left + r.width * (0.13 + 0.19 * i), u = (t * (0.05 + 0.013 * i) + i * 0.37) % 1, y = r.top + r.height * u;
        c.drawLine(Offset(x, y - 7 * u), Offset(x, y), Paint()
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 0.5
          ..color = Color.fromRGBO(96, 112, 132, 0.4 * a));
        c.drawCircle(Offset(x, y), 0.5, Paint()..color = Color.fromRGBO(240, 248, 252, 0.7 * a));
      }
    }
    if (z._erinnert > 0.01) {
      if (wischt) {
        final b = Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..blendMode = BlendMode.dstOut;
        c
          ..drawPath(z._bahn, b
            ..strokeWidth = z._breit * 1.18
            ..color = const Color(0x55000000))
          ..drawPath(z._bahn, b
            ..strokeWidth = z._breit * 0.94
            ..color = const Color(0xFF000000));
      }
      c.restore();
    }
    _bild(c, z._glas!, r);
  }

  /// Das Kind auf der Stufe, nur halb so verschwommen wie alle anderen.
  void _kind(Canvas c, Glasplan p, double t) {
    final u = t / _MilchglasState._runde % 1 * z._kind.length, i = u.floor() % z._kind.length, fuss = p.fuss(0.5);
    z._kind[i].male(c, fuss);
    if (z._kind.length > 1) z._kind[(i + 1) % z._kind.length].male(c, fuss, deckt: u - u.floor());
    c.drawRect(p.scheibe, Paint()..color = const Color(0x2EFFF3D0));
  }

  void _zettel(Canvas c, MilchglasSpiel s, Glasplan p, double t) {
    if (z._zettelDa < 0.01) return;
    final glimmt = s.glimmt;
    for (var i = 0; i < s.worte.length; i++) {
      if (i == z._zettel) continue;
      Glasmaler.zettel(c, z._ort[i] + Offset((1 - z._zettelDa) * 20, 0), p.zettel(i), s.worte[i].text, z._grad, dreh: 0.012 * (i.isEven ? 1 : -1), deckt: z._zettelDa * (s.zerknuellt[i] ? 0 : 1), glimmt: glimmt == i && s.phase == Glasphase.fluestern, t: t);
    }
    if (z._zettel case final i?) {
      final o = p.ohr, nah = (z._ort[i] - o).distance < p.scheibe.width * 0.42;
      c.drawCircle(o, 5 + 0.4 * math.sin(t * 5), Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = nah ? 0.7 : 0.4
        ..color = nah ? const Color(0xEEFFE09A) : const Color(0x88FFE9BE));
      Glasmaler.zettel(c, z._ort[i], p.zettel(i), s.worte[i].text, z._grad, hoch: 1);
    }
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
