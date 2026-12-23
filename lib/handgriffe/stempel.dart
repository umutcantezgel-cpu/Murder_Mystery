import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'aufgabe.dart';
import 'bild/stift.dart';
import 'handgriff.dart';
import 'pinnwand.dart';

/// Den Stempel auf die Zettel drücken, die stimmen (`optionen`, richtig sind
/// die Stellen in `loesung`, von 0 gezählt).
class StempelDruecken extends StatefulWidget {
  const StempelDruecken({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.vorher, this.onStand});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;
  final Object? vorher;
  final ValueChanged<Object>? onStand;

  @override
  State<StempelDruecken> createState() => _StempelDrueckenState();
}

class _StempelDrueckenState extends PinnwandZustand<StempelDruecken> {
  static const _tinte = Color(0xFF34479B);

  @override
  late final List<WandStueck> stuecke = [for (final (i, t) in szene.worte('optionen').indexed) WandStueck(t, i * 5 + 2 + t.length % 5)];
  late final Set<int> _loesung = {
    for (final e in (szene['loesung'] as List?) ?? const [])
      if (e is num) e.round(),
  };

  /// Was gestempelt ist, in der Reihenfolge des Stempelns.
  late final List<int> _an = _vorher();

  /// Deckkraft der Abdrücke auf dem Papier.
  late final List<double> _druck = [for (var i = 0; i < stuecke.length; i++) _an.contains(i) ? 1 : 0];

  // Der Stempel: wo er steht, wohin er will und wie tief er drückt.
  Offset _ort = Offset.zero, _heim = Offset.zero;
  int? _auf;
  double _hub = 1, _pause = 0;
  bool _gezogen = false;

  List<int> _vorher() {
    final v = widget.vorher;
    if (v is! List) return [];
    return [
      for (final i in v.whereType<int>())
        if (i >= 0 && i < stuecke.length) i,
    ];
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
  Object get stand => [..._an];
  @override
  String anleitung(L l) => l.handgriff_stempel_hilfe(_loesung.length);
  @override
  String? standText(L l) => _loesung.length < 2 ? null : l.handgriff_stand(_an.length, _loesung.length);
  @override
  bool get bereit => _an.isNotEmpty && _an.length == _loesung.length;
  @override
  bool get richtig => _an.length == _loesung.length && _an.every(_loesung.contains);
  @override
  bool get beschaeftigt => _gezogen;

  @override
  void uebernimm() {
    _an
      ..clear()
      ..addAll(_vorher());
    _auf = null;
    for (final (i, s) in stuecke.indexed) {
      _druck[i] = _an.contains(i) ? 1 : 0;
      if (_an.contains(i) && s.weg) {
        s
          ..weg = false
          ..hochZiel = 0;
      }
    }
  }

  @override
  int get goldAnzahl => _an.length;
  @override
  double get polsterRechts => 70;

  /// Der Stempel unten soll noch im Licht stehen.
  @override
  double get freiOben => 0.12;

  int get _spalten => breit && stuecke.length > 3 ? 2 : 1;
  List<int> get _da => [
    for (var i = 0; i < stuecke.length; i++)
      if (!stuecke[i].weg) i,
  ];

  @override
  bool darfZiehen(int i) => false;

  @override
  double ordne(Size flaeche, double oben) {
    final spalten = _spalten, b = math.min((flaeche.width - 40 - (spalten - 1) * 30) / spalten, 500.0);
    final links = (flaeche.width - spalten * b - (spalten - 1) * 30) / 2, da = _da;
    var y = oben;
    for (var r = 0; r * spalten < da.length; r++) {
      var h = 0.0;
      for (var k = 0; k < spalten && r * spalten + k < da.length; k++) {
        final s = stuecke[da[r * spalten + k]];
        messe(s, b, breit ? 16.5 : 14.5);
        s
          ..groesse = Size(b, math.max(68, s.groesse.height))
          ..ziel = Offset(links + k * (b + 30) + (s.samen % 3 - 1) * 4, y);
        h = math.max(h, s.groesse.height);
      }
      y += h + 14 + luft * 0.4;
    }
    _heim = Offset(flaeche.width / 2, y + 84);
    return y + 96;
  }

  Offset get _zuhause => _heim + Offset(0, frei);
  Offset _ring(int i) => stuecke[i].feld.centerRight - const Offset(37, 0);

  @override
  bool schritt(double dt) {
    var lebt = false;
    for (var i = 0; i < _druck.length; i++) {
      final an = _an.contains(i) && _auf != i;
      if (!an && !_an.contains(i) && _druck[i] > 0) {
        _druck[i] = ruhig ? 0 : math.max(0, _druck[i] - dt * 5);
        lebt = true;
      }
    }
    if (_gezogen) return true;
    final ziel = _auf == null ? _zuhause : _ring(_auf!);
    if (ruhig) {
      _ort = ziel;
      if (_auf != null) _lande();
      _hub = 1;
      return lebt;
    }
    if (_pause > 0) {
      _pause -= dt;
      _hub = 0;
      if (_pause <= 0) _auf = null;
      return true;
    }
    _ort += (ziel - _ort) * (1 - math.exp(-dt * (_auf == null ? 9 : 22)));
    if (_auf != null && (_ort - ziel).distance < 5) {
      _hub -= dt * 14;
      if (_hub <= 0) _lande();
      return true;
    }
    _hub += (1 - _hub) * (1 - math.exp(-dt * 14));
    return lebt || _auf != null || (_ort - ziel).distance > 0.5 || _hub < 0.99;
  }

  /// Gummi auf Papier.
  void _lande() {
    final i = _auf!;
    if (_an.contains(i)) _druck[i] = 1;
    _hub = 0;
    if (ruhig) {
      _auf = null;
    } else {
      _ort = _ring(i);
      _pause = 0.11;
    }
    Haptics.heavy();
    Klang.instanz.spiele('stempel', laut: 0.9);
  }

  void _stemple(int i) {
    final l = L.of(context);
    if (stuecke[i].weg) return;
    // Ist der vorige Abdruck noch unterwegs, sitzt er jetzt.
    if (_auf case final a? when _an.contains(a)) _druck[a] = 1;
    if (_an.contains(i)) {
      setState(() {
        _an.remove(i);
        if (_auf == i) _auf = null;
        _pause = 0;
      });
      Haptics.light();
      Klang.instanz.spiele('blatt', laut: 0.35);
    } else if (_loesung.length > 1 && _an.length >= _loesung.length) {
      Haptics.light();
      melde(l.handgriff_stempel_voll);
    } else {
      setState(() {
        if (_loesung.length == 1) _an.clear();
        _an.add(i);
        _auf = i;
        _pause = 0;
      });
    }
    merke();
    lebe();
  }

  @override
  void tippeAn(int i) {
    marke = i;
    _stemple(i);
  }

  @override
  void wandere(int dx, int dy) {
    final da = _da;
    if (da.isEmpty) return;
    setState(() => marke = da[(math.max(0, da.indexOf(marke)) + dx + dy * _spalten).clamp(0, da.length - 1)]);
  }

  @override
  String beschreibe(int i, L l) => _an.contains(i) ? l.handgriff_stempel_an(stuecke[i].text) : stuecke[i].text;

  @override
  String? hilf(L l) {
    // Erst fallen Zettel ohne Abdruck, zuletzt ein falsch gestempelter.
    final falsch = [
      for (final i in _da)
        if (!_loesung.contains(i)) i,
    ]..sort((a, b) => (_an.contains(a) ? 1 : 0) - (_an.contains(b) ? 1 : 0));
    if (falsch.isEmpty) return null;
    final i = falsch.first;
    setState(() {
      _an.remove(i);
      if (_auf == i) _auf = null;
      stuecke[i]
        ..weg = true
        ..hochZiel = 1;
      if (marke == i) marke = _da.first;
    });
    Klang.instanz.spiele('blatt', laut: 0.8);
    return l.handgriff_tipp_faellt;
  }

  @override
  List<WandNadel> nadeln() => [
    for (final i in _da) WandNadel(stuecke[i].feld.topCenter + Offset((stuecke[i].samen % 5 - 2) * 9.0, 6), garnfarben[i % 2], gold: _an.contains(i) && _an.indexOf(i) < gold),
  ];

  int? _unter(Offset p) {
    for (final i in _da) {
      if (stuecke[i].feld.inflate(7).contains(p)) return i;
    }
    return null;
  }

  @override
  List<Widget> zusatz(Size flaeche) {
    final o = _zuhause;
    return [
      Positioned(
        left: o.dx - 46,
        top: o.dy - 90,
        width: 92,
        height: 100,
        child: ExcludeSemantics(
          child: MouseRegion(
            cursor: SystemMouseCursors.grab,
            child: RawGestureDetector(
              behavior: HitTestBehavior.opaque,
              gestures: {
                ImmediateMultiDragGestureRecognizer: GestureRecognizerFactoryWithHandlers<ImmediateMultiDragGestureRecognizer>(ImmediateMultiDragGestureRecognizer.new, (r) => r.onStart = _nimm),
              },
            ),
          ),
        ),
      ),
    ];
  }

  Drag? _nimm(Offset global) {
    if (ende || _gezogen) return null;
    int? ueber;
    // Der Gummi sitzt über dem Finger, sonst sähe man nicht, worauf er zielt.
    Offset spitze(Offset g) => lokal(g) - const Offset(0, 22);
    void zeige(int? i) {
      if (ueber == i) return;
      if (ueber != null) stuecke[ueber!].hochZiel = 0;
      if (i != null) {
        stuecke[i].hochZiel = 0.6;
        Haptics.selection();
      }
      ueber = i;
    }

    if (_auf case final a?) _druck[a] = 1;
    _auf = null;
    _pause = 0;
    _gezogen = true;
    tastatur = false;
    Haptics.light();
    _ort = spitze(global);
    lebe();
    return WandZug(
      global,
      ziehe: (g) {
        _ort = spitze(g);
        zeige(_unter(_ort));
        lebe();
      },
      los: () {
        _gezogen = false;
        if (!mounted) return;
        final i = ueber;
        zeige(null);
        if (i != null && !_an.contains(i)) _stemple(i);
        lebe();
      },
    );
  }

  @override
  void maleDarueber(Canvas c) {
    for (final i in _da) {
      final o = _ring(i), d = _druck[i];
      if (d < 1) {
        // Hier gehört ein Abdruck hin: ein gestrichelter Kreis, wie vorgedruckt.
        final p = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = const Color(0x55604830);
        for (var k = 0; k < 14; k++) {
          c.drawArc(Rect.fromCircle(center: o, radius: 21), k * math.pi / 7, math.pi / 12, false, p);
        }
      }
      if (d > 0) _abdruck(c, o, d, stuecke[i].samen);
    }
    if (_ort == Offset.zero) _ort = _zuhause;
    _stempel(c, _ort);
  }

  void _abdruck(Canvas c, Offset o, double d, int samen) {
    final z = MaterialZufall(samen * 17 + 3);
    c
      ..saveLayer(Rect.fromCircle(center: o, radius: 34), Paint()..color = Color.fromRGBO(0, 0, 0, d * 0.86))
      ..translate(o.dx, o.dy)
      ..rotate(-0.16 + samen % 4 * 0.07);
    Paint strich(double b) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = b
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = _tinte;
    c
      ..drawCircle(Offset.zero, 23, strich(3))
      ..drawCircle(Offset.zero, 18.6, strich(1.1))
      ..drawPath(
        Path()
          ..moveTo(-9, 0.5)
          ..lineTo(-2.6, 7.6)
          ..lineTo(10, -8),
        strich(5),
      );
    // Der Gummi trifft nie überall gleich.
    for (var i = 0; i < 46; i++) {
      c.drawCircle(Offset(z.zwischen(-25, 25), z.zwischen(-25, 25)), z.zwischen(0.3, 1.1), Paint()..blendMode = BlendMode.dstOut..color = const Color(0xB3000000));
    }
    c.restore();
  }

  /// Holzgriff mit Messingring über einer runden Gummiplatte; [p] ist die Mitte der Platte.
  void _stempel(Canvas c, Offset p) {
    final h = _gezogen ? 13.0 : _hub * (_auf == null ? 0 : 16);
    c
      ..drawOval(
        Rect.fromCenter(center: p + Offset(5 + h * 0.6, 6 + h * 0.7), width: 58, height: 30),
        Paint()
          ..color = Color.fromRGBO(8, 4, 2, 0.55 - h * 0.012)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 4 + h * 0.4),
      )
      ..save()
      ..translate(p.dx, p.dy - h);
    const holz = Color(0xFF7A3F22), messing = Color(0xFFC79A3C);
    Shader quer(Rect r, Color f) => LinearGradient(colors: [ton(f, -0.35), ton(f, 0.28), f, ton(f, -0.5)], stops: const [0, 0.28, 0.6, 1]).createShader(r);
    final platte = Rect.fromCenter(center: const Offset(0, 1), width: 52, height: 24);
    c
      ..drawOval(platte.shift(const Offset(0, 5)), Paint()..color = const Color(0xFF231B2E))
      ..drawOval(platte.shift(const Offset(0, 2)), Paint()..shader = quer(platte, const Color(0xFF4B2A18)))
      ..drawOval(platte.shift(const Offset(0, -3)), Paint()..shader = quer(platte, holz))
      ..drawOval(Rect.fromCenter(center: const Offset(-6, -5), width: 26, height: 7), Paint()..color = const Color(0x33FFE0B0));
    final hals = Path()
      ..moveTo(-15, -6)
      ..quadraticBezierTo(-7, -14, -7, -26)
      ..quadraticBezierTo(-7, -36, -14, -46)
      ..quadraticBezierTo(-20, -68, 0, -70)
      ..quadraticBezierTo(20, -68, 14, -46)
      ..quadraticBezierTo(7, -36, 7, -26)
      ..quadraticBezierTo(7, -14, 15, -6)
      ..quadraticBezierTo(0, 0, -15, -6)
      ..close();
    c
      ..drawPath(hals, Paint()..shader = quer(const Rect.fromLTRB(-18, -70, 18, 0), holz))
      ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-8.5, -30, 8.5, -24), const Radius.circular(2.5)), Paint()..shader = quer(const Rect.fromLTRB(-9, -30, 9, -24), messing))
      ..drawOval(Rect.fromCenter(center: const Offset(-5, -58), width: 7, height: 13), Paint()..color = const Color(0x77FFF0D8))
      ..restore();
  }
}
