import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/fundstuecke.dart';
import 'bild/stift.dart';
import 'bild/untergrund.dart';
import 'brief_satz.dart';
import 'brief_spiel.dart' show Briefstelle;
import 'handgriff.dart';
import 'rahmen.dart';
import 'schraffur_spiel.dart';
import 'zustand.dart';

/// Ein leeres Blatt, auf dem darüber jemand fest aufgedrückt hat ([SchraffurSpiel]): Man reibt mit der flachen Mine
/// darüber, und die Schrift bleibt weiß stehen.
class Schraffur extends StatefulWidget {
  const Schraffur({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Schraffur> createState() => _SchraffurState();
}

class _SchraffurState extends HandgriffZustand<Schraffur> {
  late final SchraffurSpiel _spiel = SchraffurSpiel(widget.szene);
  late final String _stift = widget.szene.text('stift', 'bleistift');
  late final BriefSatz _satz = BriefSatz({...widget.szene, 'tinte': 'ffffff'}, _spiel.blatt);
  late final BriefSatz _tief = BriefSatz({...widget.szene, 'tinte': '000000'}, _spiel.blatt);
  _Bilder? _bilder;

  /// Alles, was schon geschwärzt ist, als Bild; dazu der Strich, der gerade läuft.
  ui.Image? _maske;
  final _zug = <Offset>[];

  Offset _zeiger = Offset.zero, _mitte = Offset.zero;
  double _mass = 1;
  Briefstelle? _stelle;
  bool _begonnen = false, _ende = false;

  @override
  void initState() {
    super.initState();
    _spiel
      ..stellen.removeWhere((s) => _satz.kaesten(s).isEmpty)
      ..beschrifte(_satz.zeilen);
  }

  @override
  void dispose() {
    _bilder?.dispose();
    _maske?.dispose();
    _satz.dispose();
    _tief.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  @override
  bool schritt(double dt) => _spiel.schritt(dt);

  Offset _nachBlatt(Offset p) => (p - _mitte) / _mass;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    final b = _spiel.blatt;
    _mass = math.min(frei.width * 0.96 / b.width, frei.height * 0.94 / b.height);
    if (_mitte == Offset.zero) _zeiger = frei.center + Offset(b.width * 0.3, b.height * 0.36) * _mass;
    _mitte = frei.center;
    if (_bilder?.groesse == pixel) return;
    _bilder?.dispose();
    _bilder = _Bilder(_spiel, _satz, _tief, flaeche, pixel, einheit, _mitte, _mass, dichte);
  }

  @override
  void druecke(Offset p) {
    _zeiger = p;
    if (_spiel.gelegt) return;
    if (!_begonnen) setState(() => _begonnen = true);
    _zug
      ..clear()
      ..add(_nachBlatt(p));
    _reibe(_nachBlatt(p));
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    if (gedrueckt && !_spiel.gelegt) {
      _reibe(_nachBlatt(p));
    } else {
      _spiel.beruehre();
    }
  }

  final _kratzt = Stopwatch();

  void _reibe(Offset q) {
    final von = _zug.isEmpty ? q : _zug.last;
    final neu = _spiel.reibe(von, q);
    _zug.add(q);
    if (_zug.length > 70) _backe();
    if ((q - von).distance > 0.4 && (!_kratzt.isRunning || _kratzt.elapsedMilliseconds > 190)) {
      _kratzt
        ..reset()
        ..start();
      Klang.instanz.spiele('stift', laut: 0.45, tonhoehe: 0.82, streuung: 0.12, spuerbar: false);
      if (neu) Haptics.selection();
    }
    if (_spiel.gelegt) {
      _backe();
      ruheTasten();
      Haptics.heavy();
      Klang.instanz.spiele('erfolg', laut: 0.6);
      melde(null);
      setState(() {});
      lebe();
    }
  }

  /// Legt den laufenden Strich zu dem, was schon da ist.
  void _backe() {
    if (_zug.isEmpty) return;
    final b = _spiel.blatt, alt = _maske;
    const k = 7.0;
    _maske = rastere(b.size * k, (c) {
      if (alt != null) c.drawImage(alt, Offset.zero, Paint());
      c
        ..scale(k)
        ..translate(-b.left, -b.top);
      _maleZug(c, _zug);
    });
    alt?.dispose();
    final letzter = _zug.last;
    _zug
      ..clear()
      ..add(letzter);
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    if (_spiel.gelegt) {
      if (kurz) _lies(_nachBlatt(p));
      return;
    }
    _backe();
    _zug.clear();
  }

  @override
  void verwerfe() {
    _backe();
    _zug.clear();
  }

  void _lies(Offset q) {
    final luft = rand * 0.35 / _mass;
    for (final s in _spiel.stellen) {
      if (s.gefunden || !_satz.kaesten(s).any((k) => k.inflate(luft).contains(q))) continue;
      Haptics.medium();
      Klang.instanz.spiele('stempel', laut: 0.5);
      _spiel.finde(s);
      melde(null);
      setState(() => _stelle = s);
      return;
    }
    if (_spiel.stellen.every((s) => s.gefunden) || !_satz.aufText(q)) return;
    _spiel.irre();
    zeigeEffekt(q * _mass + _mitte);
    Klang.instanz.spiele('tippen', varianten: 3, laut: 0.4);
    melde(L.of(context).handgriff_brief_nichts);
  }

  void _tipp() {
    final l = L.of(context);
    if (_spiel.gelegt) {
      _spiel.tipp();
      melde(l.handgriff_tipp_lies);
      return lebe();
    }
    if (_spiel.tipp() case (final a, final b)?) {
      // Eine Zeile reibt sich von selbst frei, in engen Zacken wie von Hand.
      setState(() => _begonnen = true);
      _zug.clear();
      final n = math.max(6, ((b.dx - a.dx) / 1.6).ceil());
      for (var i = 0; i <= n && !_spiel.gelegt; i++) {
        _reibe(Offset(ui.lerpDouble(a.dx, b.dx, i / n)!, a.dy + (i.isEven ? -0.7 : 0.7)));
      }
      _backe();
      _zug.clear();
      if (!_spiel.gelegt) melde(l.handgriff_schraffur_tipp);
      zeigeEffekt(a * _mass + _mitte, funkeln: true);
    }
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), sucht = _spiel.gelegt && _spiel.stellen.isNotEmpty, stelle = _stelle;
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: sucht ? widget.szene.text('frage', l.handgriff_brief_lesen) : widget.szene.text('auftrag'),
      stand: sucht ? l.handgriff_stand(_spiel.stellen.where((s) => s.gefunden).length, _spiel.stellen.length) : null,
      onZurueck: widget.onZurueck,
      onTipp: _spiel.fertig ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldung: meldung ?? (_begonnen || _spiel.gelegt ? null : l.handgriff_schraffur_hilfe),
      fertig: _spiel.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('schraffur-fertig')) : null,
      auflage: stelle != null
          ? HandgriffAuflage(
              key: ValueKey(stelle.id),
              titel: stelle.name.isEmpty ? '„${stelle.worte}“' : stelle.name,
              text: stelle.text,
              knopf: l.handgriff_weiter,
              onKnopf: () => setState(() => _stelle = null),
            )
          : _ende
          ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(_spiel.ergebnis))
          : null,
      szene: Semantics(
        label: _spiel.gelegt ? widget.szene.text('text') : null,
        child: spielflaeche(
          flaechenKey: const Key('schraffur-flaeche'),
          cursor: _spiel.gelegt ? SystemMouseCursors.click : SystemMouseCursors.none,
          maler: () => _Maler(this, tasten: zeigerSichtbar),
        ),
      ),
    );
  }
}

/// Ein Strich mit der flachen Mine: eine satte Bahn, die an den Rändern in schräge Striche ausläuft.
void _maleZug(Canvas c, List<Offset> zug) {
  if (zug.isEmpty) return;
  const r = SchraffurSpiel.mine, hin = Offset(0.64, -0.77);
  final satt = Paint()..style = PaintingStyle.stroke..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round..strokeWidth = r * 1.35..color = const Color(0xFF000000);
  final duenn = Paint()..strokeCap = StrokeCap.round..strokeWidth = 0.42..color = const Color(0xD8000000);
  final p = Path()..moveTo(zug.first.dx, zug.first.dy);
  if (zug.length == 1) p.lineTo(zug.first.dx + 0.01, zug.first.dy);
  for (var i = 1; i < zug.length; i++) {
    final a = zug[i - 1], b = zug[i], n = math.max(1, ((b - a).distance / 0.42).ceil());
    p.lineTo(b.dx, b.dy);
    for (var k = 0; k < n; k++) {
      final m = Offset.lerp(a, b, k / n)!, z = MaterialZufall((m.dx * 91).round() * 31 + (m.dy * 77).round());
      c.drawLine(m - hin * r * z.zwischen(0.72, 1.06), m + hin * r * z.zwischen(0.72, 1.06), duenn);
    }
  }
  c.drawPath(p, satt);
}

/// Einmal gerastert: Tisch mit Block, das leere Blatt mit seinen Rillen und das geschwärzte Blatt mit weißer Schrift.
class _Bilder {
  _Bilder(SchraffurSpiel spiel, BriefSatz hell, BriefSatz tief, Size flaeche, this.groesse, double u, Offset mitte, double mass, double dichte) {
    final d = math.min(dichte, 2.5), szene = spiel.szene, b = spiel.blatt, samen = szene.ganz('samen', 5);
    final papier = _farbe(szene.text('papier')) ?? const Color(0xFFF1EADA);
    tisch = rastere(groesse * math.min(d, 2), (c) {
      c.scale(u * math.min(d, 2));
      Untergrund(c, flaeche, samen + 1, farbe: _farbe(szene.text('grundfarbe'))).male(szene.text('grund', 'schreibtisch'));
      c
        ..drawRect(Offset.zero & flaeche, Paint()..color = const Color(0x3305040A))
        ..translate(mitte.dx, mitte.dy)
        ..scale(mass);
      final s = Stift(c, samen);
      // Der Block: ein paar Blätter darunter, oben der Leimstreifen.
      s.schatten(Path()..addRect(b.inflate(0.7).translate(0.9, 1.3)), h: 1.6, staerke: 0.55);
      for (var i = 4; i > 0; i--) {
        s.koerper(Path()..addRect(b.translate(0.16 * i + s.z.zwischen(-0.1, 0.1), 0.26 * i)), ton(papier, -0.05 - 0.02 * i), h: 0.12, kante: 0.08);
      }
    });
    final k = math.min(u * mass * d, 2400 / b.longestSide);
    ui.Image bogen(void Function(Canvas c) inhalt) => rastere(b.size * k, (c) {
      c
        ..scale(k)
        ..translate(-b.left, -b.top)
        ..clipRect(b);
      inhalt(c);
    });
    void satz(Canvas c, BriefSatz s, Offset um, double deckt, [BlendMode art = BlendMode.srcOver]) {
      c
        ..saveLayer(b, Paint()..color = Color.fromRGBO(0, 0, 0, deckt)..blendMode = art)
        ..translate(um.dx, um.dy);
      s.male(c);
      c.restore();
    }

    leer = bogen((c) {
      Stift(c, samen).papier(Path()..addRect(b), papier, h: 0.01, fasern: 340);
      if (szene['liniert'] == true) {
        for (var y = b.top + 7; y < b.bottom - 2; y += 3.4) {
          c.drawLine(Offset(b.left, y), Offset(b.right, y), Paint()..strokeWidth = 0.08..color = const Color(0x446A86A8));
        }
      }
      // Man ahnt die Rillen, lesen kann man sie nicht.
      satz(c, tief, const Offset(-0.07, -0.07), 0.028);
      satz(c, hell, const Offset(0.09, 0.09), 0.15);
      final leim = Rect.fromLTRB(b.left, b.top, b.right, b.top + 2.1);
      c.drawRect(leim, Paint()..shader = ui.Gradient.linear(leim.topLeft, leim.bottomLeft, [ton(_farbe(szene.text('leim')) ?? const Color(0xFF7A3B34), 0.12), ton(_farbe(szene.text('leim')) ?? const Color(0xFF7A3B34), -0.18)]));
      c.drawRect(Rect.fromLTRB(b.left, b.top + 2.1, b.right, b.top + 2.7), Paint()..shader = ui.Gradient.linear(Offset(0, b.top + 2.1), Offset(0, b.top + 2.7), const [Color(0x44000000), Color(0x00000000)]));
    });
    graphit = bogen((c) {
      // Auf dem Leimstreifen färbt nichts ab.
      c
        ..clipRect(Rect.fromLTRB(b.left, b.top + 2.1, b.right, b.bottom))
        ..saveLayer(b, Paint());
      final z = MaterialZufall(samen + 77);
      c.drawRect(b, Paint()..color = const Color(0xD9595A63));
      final strich = Paint()..strokeCap = StrokeCap.round;
      for (var i = 0; i < 2100; i++) {
        final m = Offset(z.zwischen(b.left - 2, b.right + 2), z.zwischen(b.top - 2, b.bottom + 2)), l = z.zwischen(0.8, 3.4), w = z.zwischen(-0.1, 0.1);
        c.drawLine(m - Offset(0.64 + w, -0.77 + w) * l, m + Offset(0.64 + w, -0.77 + w) * l, strich..strokeWidth = z.zwischen(0.06, 0.24)..color = i % 3 == 0 ? const Color(0x33F1EADA) : const Color(0x3A26262E));
      }
      // Die Körnung des Papiers scheint durch.
      for (var i = 0; i < 2600; i++) {
        c.drawCircle(Offset(z.zwischen(b.left, b.right), z.zwischen(b.top, b.bottom)), z.zwischen(0.04, 0.11), Paint()..color = const Color(0x55F1EADA));
      }
      for (final um in const [Offset(0.08, 0), Offset(-0.08, 0), Offset(0, 0.08), Offset(0, -0.08)]) {
        satz(c, hell, um, 1, BlendMode.dstOut);
      }
      c.restore();
    });
  }

  static Color? _farbe(String t) => t.length == 6 ? Color(0xFF000000 | int.parse(t, radix: 16)) : null;

  final Size groesse;
  late final ui.Image tisch, leer, graphit;

  void dispose() {
    tisch.dispose();
    leer.dispose();
    graphit.dispose();
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z, {required this.tasten}) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _SchraffurState z;
  final bool tasten;

  static Rect _ganz(ui.Image b) => Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble());

  @override
  void paint(Canvas c, Size size) {
    final b = z._spiel.blatt, bilder = z._bilder!, weich = Paint()..filterQuality = FilterQuality.medium;
    c
      ..drawImageRect(bilder.tisch, _ganz(bilder.tisch), Offset.zero & size, weich)
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..save()
      ..translate(z._mitte.dx, z._mitte.dy)
      ..scale(z._mass)
      ..drawImageRect(bilder.leer, _ganz(bilder.leer), b, weich);
    if (z._maske != null || z._zug.isNotEmpty) {
      c
        ..saveLayer(b, Paint())
        ..clipRect(b);
      if (z._maske case final m?) c.drawImageRect(m, _ganz(m), b, weich);
      _maleZug(c, z._zug);
      c
        ..drawImageRect(bilder.graphit, _ganz(bilder.graphit), b, Paint()..filterQuality = FilterQuality.medium..blendMode = BlendMode.srcIn)
        ..restore();
    }
    if (z._spiel.ganz > 0) {
      c.drawImageRect(bilder.graphit, _ganz(bilder.graphit), b, Paint()..filterQuality = FilterQuality.medium..color = Color.fromRGBO(0, 0, 0, Curves.easeOut.transform(z._spiel.ganz)));
      _stellen(c);
    }
    c.restore();
    maleEffekte(c, z.effekte, z.zeit.value);
    if (!z._spiel.gelegt) {
      // Der Stift liegt flach unter der Hand, die Spitze unten links.
      c
        ..save()
        ..translate(z._zeiger.dx, z._zeiger.dy)
        ..rotate(2.42)
        ..scale(2.3 * z._mass.clamp(0.8, 1.6))
        ..translate(-5.2, 0);
      maleFundstueck(c, z._stift, 3);
      c.restore();
    } else if (tasten) {
      maleZeiger(c, z._zeiger);
    }
    c.restore();
  }

  void _stellen(Canvas c) {
    for (final s in z._spiel.stellen) {
      if (s.gefunden) {
        for (final (i, k) in z._satz.kaesten(s).indexed) {
          final p = Path()..moveTo(k.left - 0.3, k.bottom - 0.2);
          for (var j = 1; j <= 6; j++) {
            p.lineTo(k.left - 0.3 + (k.width + 0.6) * j / 6, k.bottom - 0.2 + math.sin(j * 2.1 + i) * 0.16);
          }
          c.drawPath(p, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.4..strokeCap = StrokeCap.round..color = const Color(0xF0F0B23C));
        }
      } else if (s == z._spiel.tippStelle) {
        for (final k in z._satz.kaesten(s)) {
          c.drawRRect(RRect.fromRectAndRadius(k.inflate(0.3), const Radius.circular(0.5)), Paint()..color = Color.fromRGBO(255, 190, 60, 0.3 + 0.2 * math.sin(z.zeit.value * 4)));
        }
      }
    }
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
