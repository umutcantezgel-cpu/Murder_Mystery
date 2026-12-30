import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/fundstuecke.dart';
import 'bild/stift.dart';
import 'bild/untergrund.dart';
import 'brief_satz.dart';
import 'brief_spiel.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'schnitt.dart';
import 'zustand.dart';

/// Ein zerrissenes oder zerschnittenes Schriftstück zusammenlegen: Schnipsel
/// ziehen und drehen, bis sie einrasten. Danach liegt das Blatt groß da und
/// man tippt an, was darin verräterisch ist.
class ZerrissenerBrief extends StatefulWidget {
  const ZerrissenerBrief({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<ZerrissenerBrief> createState() => _ZerrissenerBriefState();
}

class _ZerrissenerBriefState extends HandgriffZustand<ZerrissenerBrief> {
  late final BriefSpiel _spiel = BriefSpiel(widget.szene);
  late final BriefSatz _satz = BriefSatz(widget.szene, _spiel.blatt);
  _BriefBilder? _bilder;
  Briefstelle? _stelle;
  bool _ende = false, _begonnen = false, _gelegt = false;

  @override
  void initState() {
    super.initState();
    // Stellen, die auf dem fehlenden Teil stehen oder im Text nicht vorkommen,
    // kann niemand finden.
    _spiel.stellen.removeWhere((s) => !_satz.kaesten(s).any((k) => _spiel.umriss.contains(k.center)));
  }

  @override
  void dispose() {
    _bilder?.dispose();
    _satz.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _spiel.zeiger;

  @override
  Object? dingBei(Offset p) => _gelegt ? _wortBei(p) : _spiel.bei(p);

  /// Beim Lesen rückt das Fadenkreuz von Wort zu Wort.
  int? _wortBei(Offset p) => _spiel.stellen.every((s) => s.gefunden) ? null : _satz.wortBei(_spiel.nachBlatt(_blatt, p));

  Stueck get _blatt => _spiel.stuecke.firstWhere((s) => !s.fremd);

  @override
  Object? get getippt => switch (_gelegt ? _spiel.tippStelle : null) {
    final s? => switch (_satz.kaesten(s).firstOrNull) { final k? => _spiel.vonBlatt(_blatt, k.center), _ => null },
    _ => null,
  };

  @override
  bool schritt(double dt) => _spiel.schritt(dt);

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    _spiel.vermesse(frei);
    if (_bilder?.groesse != pixel) {
      _bilder?.dispose();
      _bilder = _BriefBilder(_spiel, _satz, flaeche, pixel, einheit, dichte);
    }
  }

  @override
  void druecke(Offset p) {
    if (!_spiel.druecke(p, rand: rand * 0.7)) return;
    if (!_begonnen) setState(() => _begonnen = true);
    Haptics.selection();
    Klang.instanz.spiele('blatt', laut: 0.3, tonhoehe: 1.15);
  }

  @override
  void bewege(Offset p) => _spiel.bewege(p);

  @override
  void verwerfe() => _spiel.lasse();

  @override
  void lasse(Offset p, {required bool kurz}) {
    if (_gelegt) {
      if (kurz) _lies(p);
      return;
    }
    if (kurz) {
      _spiel
        ..inHand = null
        ..passt = null;
      _drehe(p);
    } else {
      _nachZug(_spiel.lasse());
    }
  }

  void _drehe(Offset p, [int um = 1]) {
    final r = _spiel.drehe(p, rand: rand * 0.7, um: um);
    if (r == null) return;
    if (!r.gefangen) Klang.instanz.spiele('blatt', laut: 0.22, tonhoehe: 1.3);
    _nachZug(r.gefangen);
  }

  void _nachZug(bool gefangen) {
    lebe();
    if (gefangen) {
      Haptics.medium();
      Klang.instanz.spiele('rasten', laut: 0.7);
      zeigeEffekt(_spiel.zeiger, funkeln: true);
    }
    setState(() {});
    if (_spiel.gelegt && !_gelegt) {
      _gelegt = true;
      ruheTasten();
      Haptics.heavy();
      Klang.instanz.spiele('erfolg', laut: 0.6);
      melde(null);
    }
  }

  void _lies(Offset p) {
    final q = _spiel.nachBlatt(_blatt, p), luft = rand * 0.35 / _spiel.zeigeMass;
    for (final s in _spiel.stellen) {
      if (s.gefunden || !_satz.kaesten(s).any((k) => k.inflate(luft).contains(q))) continue;
      Haptics.medium();
      Klang.instanz.spiele('stempel', laut: 0.5);
      _spiel.finde(s);
      melde(null);
      setState(() => _stelle = s.name.isEmpty && s.text.isEmpty ? null : s);
      return;
    }
    if (_spiel.stellen.every((s) => s.gefunden) || !_satz.aufText(q)) return;
    _spiel.irre();
    zeigeEffekt(p);
    Klang.instanz.spiele('tippen', varianten: 3, laut: 0.4);
    melde(L.of(context).handgriff_brief_nichts);
  }

  void _tipp() {
    final l = L.of(context), liest = _gelegt, ort = _spiel.tipp();
    if (ort == null) return;
    lebe();
    if (liest) {
      melde(l.handgriff_tipp_lies);
      return;
    }
    _begonnen = true;
    melde(l.handgriff_tipp_lege);
    zeigeEffekt(ort, funkeln: true);
    _nachZug(false);
  }

  @override
  bool taste(KeyEvent e) {
    if (e is! KeyDownEvent || e.logicalKey != LogicalKeyboardKey.keyR) return false;
    _drehe(_spiel.zeiger);
    return true;
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), sucht = _gelegt && _spiel.stellen.isNotEmpty, stelle = _stelle;
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: sucht ? widget.szene.text('frage', l.handgriff_brief_lesen) : widget.szene.text('auftrag'),
      stand: !_gelegt
          ? l.handgriff_stand(_spiel.groesstes < 2 ? 0 : _spiel.groesstes, _spiel.teile.length)
          : sucht
          ? l.handgriff_stand(_spiel.stellen.where((s) => s.gefunden).length, _spiel.stellen.length)
          : null,
      onZurueck: widget.onZurueck,
      onTipp: _spiel.fertig ? null : mitTipp(_tipp),
      onTaste: verarbeiteTaste,
      meldung: meldung ?? (_begonnen || _gelegt ? null : l.handgriff_brief_hilfe),
      fertig: _spiel.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('brief-fertig')) : null,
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
      szene: spielflaeche(
        flaechenKey: const Key('brief-flaeche'),
        cursor: _gelegt ? SystemMouseCursors.click : (_spiel.inHand != null ? SystemMouseCursors.grabbing : SystemMouseCursors.grab),
        onRad: (d) => _drehe(_spiel.zeiger, d > 0 ? 1 : -1),
        maler: () => _BriefMaler(_spiel, _satz, _bilder!, einheit, zeit, effekte, tasten: zeigerSichtbar),
      ),
    );
  }
}

/// Einmal gerastert: der Tisch, dazu jeder Schnipsel mit seinem Schatten.
class _BriefBilder {
  _BriefBilder(this.spiel, BriefSatz satz, Size flaeche, this.groesse, double u, double dichte) {
    final d = math.min(dichte, 3.0), szene = spiel.szene, samen = szene.ganz('samen', 5);
    tisch = _raster(groesse * math.min(d, 2), (c) {
      c.scale(u * math.min(d, 2));
      Untergrund(c, flaeche, samen + 1, farbe: _farbe(szene.text('grundfarbe'))).male(szene.text('grund', 'schreibtisch'));
      c.drawRect(Offset.zero & flaeche, Paint()..color = const Color(0x4D05040A));
    });
    k = math.min(u * spiel.leseMass * d, 2400 / spiel.blatt.longestSide);
    final papier = _farbe(szene.text('papier')) ?? const Color(0xFFEFE3C6);
    final bogen = _bogen(papier, samen, (c) {
      satz.male(c);
      for (final z in szene.liste('zier')) {
        c
          ..save()
          ..translate(spiel.blatt.left + spiel.blatt.width * z.zahl('x', 50) / 100, spiel.blatt.top + spiel.blatt.height * z.zahl('y', 80) / 100)
          ..rotate(z.zahl('dreh') * math.pi / 180)
          ..scale(z.zahl('gross', 1));
        maleFundstueck(c, z.text('was'), samen, farbe: _farbe(z.text('farbe')));
        c.restore();
      }
    });
    for (final t in spiel.teile) {
      _schneide(t, bogen, spiel.zerlegung, papier);
    }
    bogen.dispose();
    if (spiel.fremd.isNotEmpty) {
      final anders = _farbe(szene.text('fremdpapier')) ?? ton(misch(papier, const Color(0xFFB9C2C4), 0.45), -0.04);
      final b = _bogen(anders, samen + 3, (c) => Stift(c, samen + 8).schrift(spiel.blatt.deflate(3), 15, const Color(0xCC4A3A34), breite: 0.2));
      for (final t in spiel.fremd) {
        _schneide(t, b, spiel.fremdZerlegung!, anders);
      }
      b.dispose();
    }
  }

  static Color? _farbe(String t) => t.length == 6 ? Color(0xFF000000 | int.parse(t, radix: 16)) : null;
  static const luft = 1.6;

  final BriefSpiel spiel;
  final Size groesse;
  late final ui.Image tisch;
  late final double k;
  final Map<Schnipsel, (ui.Image bild, ui.Image schatten)> teile = {};

  static ui.Image _raster(Size s, void Function(Canvas c) male) {
    final r = ui.PictureRecorder(), c = Canvas(r);
    male(c);
    final p = r.endRecording(), b = p.toImageSync(math.max(1, s.width.ceil()), math.max(1, s.height.ceil()));
    p.dispose();
    return b;
  }

  ui.Image _bogen(Color papier, int samen, void Function(Canvas c) inhalt) {
    final b = spiel.blatt;
    return _raster(b.size * k, (c) {
      c
        ..scale(k)
        ..translate(-b.left, -b.top);
      final s = Stift(c, samen), p = Path()..addRect(b);
      s.papier(p, papier, h: 0.01, fasern: 420);
      c.clipRect(b);
      // Alter: dunklere Ränder, zwei Knicke vom Falten.
      c.drawRect(b, Paint()..shader = RadialGradient(radius: 0.9, colors: [const Color(0x00000000), const Color(0x00000000), ton(papier, -0.6).withValues(alpha: 0.28)], stops: const [0, 0.62, 1]).createShader(b));
      for (final a in const [0.335, 0.668]) {
        final y = b.top + b.height * a;
        c
          ..drawRect(Rect.fromLTRB(b.left, y - 0.7, b.right, y), Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x00000000), Color(0x22301C08)]).createShader(Rect.fromLTRB(b.left, y - 0.7, b.right, y)))
          ..drawRect(Rect.fromLTRB(b.left, y, b.right, y + 0.7), Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x44FFFFFF), Color(0x00FFFFFF)]).createShader(Rect.fromLTRB(b.left, y, b.right, y + 0.7)));
      }
      inhalt(c);
    });
  }

  void _schneide(Schnipsel t, ui.Image bogen, Zerlegung z, Color papier) {
    final b = spiel.blatt, r = t.kasten.inflate(luft);
    ui.Image auf(void Function(Canvas c) male, double k) => _raster(r.size * k, (c) {
      c
        ..scale(k)
        ..translate(-r.left, -r.top);
      male(c);
    });
    final bild = auf((c) {
      c
        ..save()
        ..clipPath(t.form)
        ..drawImageRect(bogen, Rect.fromLTWH(0, 0, bogen.width.toDouble(), bogen.height.toDouble()), b, Paint()..filterQuality = FilterQuality.medium);
      final s = Stift(c, t.nr * 13 + 5);
      if (z.gerissen) {
        // An der Risskante liegen die hellen Fasern frei, mal breiter, mal schmaler.
        final faser = misch(papier, const Color(0xFFFFFFFF), 0.72);
        for (final kante in z.kanten) {
          var breite = 0.16;
          for (var i = 1; i < kante.length; i++) {
            breite = (breite + s.z.zwischen(-0.07, 0.07)).clamp(0.06, 0.34);
            if (r.contains(kante[i])) s.strich(kante[i - 1], kante[i], faser, breite * 2);
          }
        }
      }
      c.restore();
      s.linie(t.form, ton(papier, -0.55).withValues(alpha: 0.5), 0.09);
    }, k);
    final schatten = auf((c) => c.drawPath(t.form, Paint()..color = const Color(0xFF000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.5)), k / 4);
    teile[t] = (bild, schatten);
  }

  void dispose() {
    tisch.dispose();
    for (final (a, b) in teile.values) {
      a.dispose();
      b.dispose();
    }
  }
}

class _BriefMaler extends CustomPainter {
  _BriefMaler(this.spiel, this.satz, this.bilder, this.u, this.zeit, this.effekte, {required this.tasten}) : super(repaint: Listenable.merge([spiel, zeit]));

  final BriefSpiel spiel;
  final BriefSatz satz;
  final _BriefBilder bilder;
  final double u;
  final ValueNotifier<double> zeit;
  final List<HandgriffEffekt> effekte;
  final bool tasten;

  static Rect _ganz(ui.Image b) => Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble());

  @override
  void paint(Canvas c, Size size) {
    c
      ..drawImageRect(bilder.tisch, _ganz(bilder.tisch), Offset.zero & size, Paint()..filterQuality = FilterQuality.medium)
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(u);
    for (final s in spiel.stuecke) {
      _schatten(c, s);
      _stueck(c, s);
      if (!s.fremd && spiel.gelegt) _gelesen(c, s);
    }
    final a = spiel.inHand, b = spiel.passt;
    if (a != null && b != null) _fuge(c, a, b);
    maleEffekte(c, effekte, zeit.value);
    if (tasten) maleZeiger(c, spiel.zeiger);
    c.restore();
  }

  void _auf(Canvas c, Stueck s, VoidCallback male) {
    final m = spiel.zeigeMass * (s == spiel.inHand ? 1.03 : 1);
    c
      ..save()
      ..translate(s.zeigeOrt.dx, s.zeigeOrt.dy)
      ..rotate(s.zeigeWinkel)
      ..scale(m)
      ..translate(-s.anker.dx, -s.anker.dy);
    male();
    c.restore();
  }

  void _teil(Canvas c, Schnipsel t, ui.Image b, Paint p) {
    final r = t.kasten.inflate(_BriefBilder.luft);
    if (t.rest == Offset.zero && t.restWinkel == 0) {
      c.drawImageRect(b, _ganz(b), r, p);
      return;
    }
    c
      ..save()
      ..translate(t.mitte.dx + t.rest.dx, t.mitte.dy + t.rest.dy)
      ..rotate(t.restWinkel)
      ..translate(-t.mitte.dx, -t.mitte.dy)
      ..drawImageRect(b, _ganz(b), r, p)
      ..restore();
  }

  double _deckung(Stueck s) => s.fremd ? 1 - spiel.ganz : 1;

  void _schatten(Canvas c, Stueck s) {
    final hoch = s == spiel.inHand ? 1.5 : 0.45, a = _deckung(s) * (s == spiel.inHand ? 0.4 : 0.55);
    if (a <= 0) return;
    c
      ..save()
      ..translate(hoch * 0.7, hoch);
    _auf(c, s, () {
      for (final t in s.teile) {
        _teil(c, t, bilder.teile[t]!.$2, Paint()..filterQuality = FilterQuality.medium..color = Color.fromRGBO(0, 0, 0, a));
      }
    });
    c.restore();
  }

  void _stueck(Canvas c, Stueck s) {
    final a = _deckung(s);
    if (a <= 0) return;
    _auf(c, s, () {
      for (final t in s.teile) {
        _teil(c, t, bilder.teile[t]!.$1, Paint()..filterQuality = FilterQuality.medium..color = Color.fromRGBO(0, 0, 0, a));
      }
    });
  }

  /// Wo das gehaltene Stück gleich einrastet, schimmert die Kante.
  void _fuge(Canvas c, Stueck a, Stueck b) {
    final x = {for (final t in a.teile) t.nr}, y = {for (final t in b.teile) t.nr};
    _auf(c, b, () {
      for (final n in spiel.zerlegung.naehte) {
        if (!(x.contains(n.a) && y.contains(n.b) || x.contains(n.b) && y.contains(n.a))) continue;
        final d = Offset(math.cos(n.richtung), math.sin(n.richtung)) * n.laenge * 0.5;
        c.drawLine(n.mitte - d, n.mitte + d, Paint()..strokeWidth = 1.6..strokeCap = StrokeCap.round..blendMode = BlendMode.plus..color = const Color(0x99FFC868)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.9));
      }
    });
  }

  /// Das fertige Blatt: Klebestreifen über den Rissen, rote Striche unter den Fundstellen.
  void _gelesen(Canvas c, Stueck s) {
    final a = Curves.easeOut.transform(spiel.ganz);
    _auf(c, s, () {
      for (final n in spiel.zerlegung.naehte) {
        if (n.laenge < 6) continue;
        c
          ..save()
          ..translate(n.mitte.dx, n.mitte.dy)
          ..rotate(n.richtung + math.pi / 2 + math.sin(n.a * 7.0 + n.b) * 0.12);
        final r = Rect.fromCenter(center: Offset.zero, width: 5.2 + (2 - 2 * a), height: 1.7);
        c
          ..drawRect(r, Paint()..color = Color.fromRGBO(242, 222, 158, 0.34 * a))
          ..drawRect(Rect.fromLTRB(r.left, r.top, r.right, r.top + 0.3), Paint()..color = Color.fromRGBO(255, 255, 255, 0.22 * a))
          ..drawRect(Rect.fromLTRB(r.left, r.bottom - 0.14, r.right, r.bottom), Paint()..color = Color.fromRGBO(90, 62, 20, 0.2 * a))
          ..restore();
      }
      for (final b in spiel.stellen) {
        if (b.gefunden) {
          for (final (i, k) in satz.kaesten(b).indexed) {
            final p = Path()..moveTo(k.left - 0.3, k.bottom - 0.2);
            for (var j = 1; j <= 6; j++) {
              p.lineTo(k.left - 0.3 + (k.width + 0.6) * j / 6, k.bottom - 0.2 + math.sin(j * 2.1 + i) * 0.16);
            }
            c.drawPath(p, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.34..strokeCap = StrokeCap.round..color = const Color(0xE6B3261E));
          }
        } else if (b == spiel.tippStelle) {
          final h = 0.25 + 0.2 * math.sin(zeit.value * 4);
          for (final k in satz.kaesten(b)) {
            c.drawRRect(RRect.fromRectAndRadius(k.inflate(0.3), const Radius.circular(0.5)), Paint()..color = Color.fromRGBO(255, 190, 60, h));
          }
        }
      }
    });
  }

  @override
  bool shouldRepaint(_BriefMaler alt) => alt.bilder != bilder || alt.u != u || alt.tasten != tasten;
}
