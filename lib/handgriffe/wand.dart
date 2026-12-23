import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/kapitelstimme.dart';
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../stil/stil.dart';
import '../ui/haptics.dart';
import 'bild/geraet.dart';
import 'bild/stift.dart';
import 'frage_auflage.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'tonband_spiel.dart' show Satzwelle;
import 'wand_spiel.dart';
import 'zustand.dart';

/// Mit dem Glas an der Wand lauschen: Nebenan gehen sie beim Reden umher, und
/// das Glas muss mit.
class Wand extends StatefulWidget {
  const Wand({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.stimme});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  /// Die Stimmen des Kapitels. Ohne sie lädt die Szene, was `kapitel` nennt.
  final Kapitelstimme? stimme;

  @override
  State<Wand> createState() => _WandState();
}

class _WandState extends HandgriffZustand<Wand> {
  WandSpiel? _spiel;
  Kapitelstimme? _stimme;
  _Zimmer? _zimmer;
  Rect _frei = Rect.zero;
  Size _pixel = Size.zero;
  double _dichte = 1;
  Offset _zeiger = Offset.zero;
  final _wellen = <String, Satzwelle>{};
  bool _notizen = false;
  double _pegel = -1;

  @override
  void initState() {
    super.initState();
    Klang.instanz.musikWeichen(0.08, const Duration(milliseconds: 900));
    // Ohne Stimmen gelten die Lesezeiten; mit ihnen läuft das Gespräch so schnell, wie sie reden.
    if (widget.stimme case final s?) {
      _beginne(s);
    } else {
      unawaited(Kapitelstimme.laden(widget.szene.text('kapitel', 'ohne')).then((s) => mounted ? setState(() => _beginne(s)) : s.dispose()));
    }
  }

  void _beginne(Kapitelstimme s) {
    _stimme = s;
    _spiel = WandSpiel(widget.szene, dauer: s.dauer);
    _setzeZeiger();
  }

  @override
  void dispose() {
    _stimme?.stopp();
    Klang.instanz
      ..dauertoene()
      ..aufnahmeTempo(1)
      ..einmalStopp()
      ..musikWeichen(1, const Duration(milliseconds: 1500));
    if (widget.stimme == null) _stimme?.dispose();
    _zimmer?.dispose();
    _spiel?.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_zimmer?.pixel == pixel && _frei == frei) return;
    _frei = frei;
    _pixel = pixel;
    _dichte = math.min(dichte, 2);
    _zimmer?.dispose();
    _zimmer = _Zimmer(widget.szene, flaeche, _frei, _pixel, einheit, _dichte);
    _setzeZeiger();
  }

  void _setzeZeiger() {
    if ((_zimmer, _spiel) case (final z?, final s?)) _zeiger = z.punkt(s.glas);
  }

  // --- Lauschen ------------------------------------------------------------------------

  void _los() {
    final s = _spiel!;
    if (s.phase != WandPhase.bereit) return;
    Haptics.light();
    Klang.instanz.spiele('szene_glas', laut: 0.2);
    s.beginne();
    melde(null);
    Klang.instanz.dauertoene({'quelle_glas': (laut: 0.55, tonhoehe: 1)});
    lebe();
  }

  @override
  bool schritt(double dt) {
    final s = _spiel;
    if (s == null || _notizen || s.phase != WandPhase.lauschen) return s != null && s.phase == WandPhase.bereit;
    final neu = s.schritt(dt);
    if (neu != null) {
      unawaited(_stimme?.sprich(neu.wer, neu.text));
      if (neu.stoerung.isNotEmpty) Klang.instanz.einmal(neu.stoerung, laut: 0.8);
      if (neu.lautstaerke < 0.75) melde(L.of(context).handgriff_glas_leise);
    }
    final p = s.redet ? 0.05 + 0.95 * s.klar : 1.0;
    if ((p - _pegel).abs() > 0.015) Klang.instanz.aufnahmeTempo(1, pegel: _pegel = p);
    if (s.phase != WandPhase.lauschen) _rundeVorbei();
    return true;
  }

  void _rundeVorbei() {
    Klang.instanz.dauertoene();
    if (_spiel!.phase == WandPhase.bereit) {
      Klang.instanz.spiele('stift', laut: 0.5);
      melde(L.of(context).handgriff_glas_luecke);
    } else {
      Haptics.medium();
      Klang.instanz.spiele('blatt', laut: 0.8);
      melde(null);
    }
  }

  // --- Finger, Maus, Tasten ---------------------------------------------------------------

  void _glas(Offset p) {
    final z = _zimmer!, s = _spiel;
    // Unter dem Finger wäre das Glas nicht zu sehen.
    final o = finger && gedrueckt ? p - Offset(0, 34 / einheit) : p;
    final (x, y) = z.anteil(o);
    s?.setze(x, y);
  }

  @override
  void druecke(Offset p) => bewege(p);

  @override
  void bewege(Offset p) {
    _zeiger = p;
    if (finger && !gedrueckt) return;
    if (_zimmer!.wand.inflate(4).contains(p) || zeigerSichtbar) _glas(p);
    lebe();
  }

  @override
  void lasse(Offset p, {required bool kurz}) {}

  bool _tastatur(KeyEvent e) {
    if (handgriffDruck.contains(e.logicalKey) && _spiel?.phase == WandPhase.bereit) {
      if (e is KeyDownEvent) _los();
      return true;
    }
    return verarbeiteTaste(e);
  }

  // --- Rätsel -------------------------------------------------------------------------------

  void _antwort(int i) {
    final s = _spiel!..waehle(i);
    if (s.lege()) {
      Haptics.medium();
      Klang.instanz.spiele('stempel', laut: 0.8);
    } else {
      Haptics.light();
      Klang.instanz.spiele('stiftfall', laut: 0.7);
    }
  }

  void _tipp() {
    _spiel!.tipp();
    melde(L.of(context).handgriff_glas_tipp);
    lebe();
  }

  Satzwelle _welle(String text) => _wellen[text] ??= Satzwelle(text);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), notizen = widget.szene.worte('notizen'), s = _spiel;
    if (s == null) return const ColoredBox(color: MRoh.schwarz);
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) {
        final wichtig = s.saetze.where((x) => x.wichtig);
        return HandgriffRahmen(
          titel: widget.szene.text('titel'),
          auftrag: widget.szene.text('auftrag'),
          stand: wichtig.isEmpty ? null : l.handgriff_stand(wichtig.where(s.sitzt).length, wichtig.length),
          onZurueck: widget.onZurueck,
          onTipp: s.phase == WandPhase.bereit || s.phase == WandPhase.lauschen ? (s.tippAn ? null : _tipp) : null,
          onTaste: _tastatur,
          meldung: meldung ?? (s.phase == WandPhase.bereit ? (s.runde == 1 ? l.handgriff_glas_hilfe : l.handgriff_glas_luecke) : null),
          werkzeuge: [if (notizen.isNotEmpty) HandgriffWerkzeug(l.handgriff_notizen, Icons.sticky_note_2_outlined, gewaehlt: false, onTap: () => setState(() => _notizen = true))],
          fertig: s.phase == WandPhase.bereit ? HandgriffFertig(s.runde == 1 ? l.handgriff_glas_beginn : l.handgriff_glas_wieder, _los, schluessel: const Key('wand-los')) : null,
          auflage: _notizen
              ? HandgriffAuflage(
                  titel: l.handgriff_notizen,
                  zettel: notizen,
                  knopf: l.handgriff_weiter,
                  onKnopf: () {
                    setState(() => _notizen = false);
                    lebe();
                  })
              : switch (s.phase) {
                  WandPhase.frage => FrageAuflage(frage: s.frage, notizen: [for (final x in s.saetze) if (s.anteil(x) > 0) (x.name, s.mitschrieb(x))], onAntwort: _antwort, onTipp: s.tipp, onZurueck: widget.onZurueck),
                  WandPhase.geschafft => HandgriffAuflage(titel: l.handgriff_geschafft, text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)),
                  _ => null,
                },
          szene: spielflaeche(flaechenKey: const Key('wand-flaeche'), cursor: SystemMouseCursors.none, maler: () => _Maler(this)),
        );
      },
    );
  }
}

/// Die Wand mit Tapete, Bilderleiste und Täfelung, darunter oder daneben der Notizblock.
class _Zimmer {
  _Zimmer(this.szene, this.flaeche, this.frei, this.pixel, double u, double dichte) {
    final hoch = frei.height > frei.width;
    if (hoch) {
      wand = Rect.fromLTRB(frei.left + 2, frei.top + 3, frei.right - 2, frei.top + frei.height * 0.54);
      block = Rect.fromLTRB(frei.left, wand.bottom + 6, frei.right, frei.bottom - 3.4);
    } else {
      wand = Rect.fromLTRB(frei.left + 3, frei.top + 1, frei.left + frei.width * 0.6, frei.bottom - 5);
      block = Rect.fromLTRB(wand.right + 7, frei.top - 1, frei.right, frei.bottom - 1);
    }
    bild = rastere(pixel * dichte, (c) {
      c.scale(u * dichte);
      _male(c, u);
    });
  }

  final Map<String, Object?> szene;
  final Size flaeche, pixel;
  final Rect frei;
  late final Rect wand, block;
  late final ui.Image bild;

  Offset punkt((double, double) p) => Offset(wand.left + wand.width * p.$1, wand.top + wand.height * p.$2);
  (double, double) anteil(Offset o) => (((o.dx - wand.left) / wand.width).clamp(0, 1), ((o.dy - wand.top) / wand.height).clamp(0, 1));

  void _male(Canvas c, double u) {
    final f = Offset.zero & flaeche, s = Stift(c, 61), hoch = frei.height > frei.width;
    final farbe = farbeAus(szene.text('farbe')) ?? const Color(0xFF2F4A43), sockel = hoch ? wand.bottom + 3.4 : flaeche.height - 7.5;
    c.drawRect(f, Paint()..shader = ui.Gradient.linear(f.topLeft, f.bottomRight, [ton(farbe, 0.12), farbe, ton(farbe, -0.3)], const [0, 0.45, 1]));
    // Tapete: Streifen, dazwischen Ranken mit Blüten.
    const b = 7.0, hoehe = 9.0;
    final hell = ton(farbe, 0.16), dunkel = ton(farbe, -0.22);
    for (var x = -b; x < f.width + b; x += b) {
      c.drawRect(Rect.fromLTWH(x, 0, 0.5, f.height), Paint()..color = dunkel.withValues(alpha: 0.55));
      c.drawRect(Rect.fromLTWH(x + 0.7, 0, 0.18, f.height), Paint()..color = hell.withValues(alpha: 0.6));
      final versetzt = (x / b).round().isEven ? 0.0 : hoehe / 2;
      for (var y = -hoehe + versetzt; y < sockel + hoehe; y += hoehe) {
        final m = Offset(x + b / 2 + 0.3, y);
        s.linie(Path()..moveTo(m.dx, m.dy - 4.5)..cubicTo(m.dx + 1.9, m.dy - 2.6, m.dx - 1.9, m.dy + 1.6, m.dx, m.dy + 4.5), hell.withValues(alpha: 0.75), 0.2);
        for (final (w, d) in const [(0.5, -2.2), (2.6, -0.6), (0.4, 1.3), (2.7, 2.8)]) {
          final o = m + Offset(0.7 * math.cos(w * 2) * (d < 0 ? 1 : -1), d);
          c
            ..save()
            ..translate(o.dx, o.dy)
            ..rotate(w)
            ..drawPath(Path()..moveTo(0, 0)..quadraticBezierTo(0.9, -0.7, 1.9, 0)..quadraticBezierTo(0.9, 0.6, 0, 0), Paint()..color = hell.withValues(alpha: 0.7))
            ..restore();
        }
        for (var i = 0; i < 6; i++) {
          c.drawOval(Rect.fromCenter(center: m + Offset.fromDirection(i * math.pi / 3) * 0.72, width: 0.95, height: 0.95), Paint()..color = hell);
        }
        c.drawCircle(m, 0.42, Paint()..color = ton(farbe, 0.42));
      }
    }
    // Zwei Bahnen lösen sich ein wenig, da hat schon einmal jemand gelauscht.
    for (final x in [wand.left + wand.width * 0.31, wand.left + wand.width * 0.78]) {
      s
        ..strich(Offset(x, 0), Offset(x, sockel), const Color(0x40000000), 0.18)
        ..strich(Offset(x + 0.2, 0), Offset(x + 0.2, sockel), const Color(0x26FFFFFF), 0.12);
    }
    for (var i = 0; i < 5; i++) {
      s.hauch(Offset(s.z.zwischen(wand.left, wand.right), s.z.zwischen(wand.top, wand.bottom)), s.z.zwischen(4, 11), const Color(0x1F000000));
    }
    final holz = farbeAus(szene.text('holz')) ?? const Color(0xFF4A2F1E);
    maleHolz(s, Path()..addRect(Rect.fromLTRB(-2, sockel, f.width + 2, f.height + 4)), holz, h: 0.6);
    s.koerper(Path()..addRect(Rect.fromLTRB(-2, sockel - 0.4, f.width + 2, sockel + 1.1)), ton(holz, 0.12), h: 0.5);
    // Der Notizblock.
    final p = RRect.fromRectAndRadius(block, const Radius.circular(0.5));
    s.papier(Path()..addRRect(p), const Color(0xFFF1E8D2), h: 1, fasern: 150);
    final linie = Paint()..strokeWidth = 0.08..color = const Color(0x3334507E);
    for (var y = block.top + 5.2; y < block.bottom - 1; y += math.max(2.9, 20 / u)) {
      c.drawLine(Offset(block.left + 0.8, y), Offset(block.right - 0.8, y), linie);
    }
    for (var x = block.left + 2; x < block.right - 1; x += 2.6) {
      s
        ..kreis(Offset(x, block.top + 1.1), 0.42, const Color(0xFF3A3028))
        ..linie(Path()..moveTo(x, block.top + 1.1)..quadraticBezierTo(x + 0.7, block.top - 1.2, x + 0.1, block.top - 1), const Color(0xFFB9BEC2), 0.24);
    }
    c.drawRect(f, Paint()..shader = ui.Gradient.radial(wand.center, f.longestSide * 0.66, const [Color(0x24FFD9A0), Color(0x20000000), Color(0xC7000000)], const [0, 0.5, 1]));
  }

  void dispose() => bild.dispose();
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _WandState z;

  static const _tinte = Color(0xFF27324F), _rost = Color(0xFF9A3B22);

  @override
  void paint(Canvas c, Size size) {
    final b = z._zimmer!, s = z._spiel!;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(b.bild, Offset.zero & Size(b.bild.width.toDouble(), b.bild.height.toDouble()), Offset.zero & z.flaeche, Paint()..filterQuality = FilterQuality.medium);
    _glas(c, b, s);
    _block(c, b, s);
    maleEffekte(c, z.effekte, z.zeit.value);
    c.restore();
  }

  void _glas(Canvas c, _Zimmer b, WandSpiel s) {
    final m = b.punkt(s.glas), t = z.zeit.value, satz = s.satz, redet = s.redet, r = math.max(3.4, 30 / z.einheit);
    final laut = redet && satz != null ? z._welle(satz.text).bei((s.stelle / satz.dauer).clamp(0.001, 0.999)) : 0.0, klar = redet ? s.klar : 0.0;
    final hin = b.punkt(s.stimme) - m, weit = math.exp(-0.5 * math.pow(s.abstand / 0.5, 2));
    if (s.tippAn && s.phase == WandPhase.lauschen) {
      final o = b.punkt(s.stimme), g = 7 + 2 * laut;
      c.drawCircle(o, g, Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.radial(o, g, [Color.fromRGBO(255, 214, 130, 0.4 + 0.2 * laut), const Color(0x00FFD682)]));
    }
    // Die Wand zittert um das Glas, wo gesprochen wird.
    if (redet) {
      for (var i = 0; i < 4; i++) {
        final k = (t * 1.5 + i / 4) % 1;
        c.drawCircle(m, r * (1.15 + 1.9 * k), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.34..color = Color.fromRGBO(255, 236, 196, (1 - k) * klar * (0.25 + 0.6 * laut)));
      }
    }
    // Schräg von vorn: der Rand an der Tapete, der Boden zu uns.
    const kipp = Offset(0.9, 1.3);
    c
      ..drawCircle(m + const Offset(1.6, 2.3), r * 1.08, Paint()..color = const Color(0x73000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.1))
      ..drawCircle(m, r, Paint()..color = const Color(0x2EDCEBEE))
      ..drawCircle(m, r, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.5..shader = ui.Gradient.linear(m - Offset(r, r), m + Offset(r, r), const [Color(0xF2FFFFFF), Color(0x668FB3BC)]));
    for (var i = 1; i <= 5; i++) {
      final k = i / 5;
      c.drawCircle(m + kipp * k, r * (1 - 0.18 * k), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.13..color = Color.fromRGBO(226, 242, 246, 0.16 + 0.1 * k));
    }
    final o = m + kipp, rb = r * 0.8;
    c.drawCircle(o, rb, Paint()..shader = ui.Gradient.radial(o - Offset(rb * 0.3, rb * 0.4), rb * 1.5, const [Color(0x59FFFFFF), Color(0x2E9CC0C8), Color(0x59456870)], const [0, 0.55, 1]));
    // Im Boden schwimmt ein Lichtrand auf der Seite, von der die Stimme kommt.
    if (redet && hin.distance > 0.6 && klar < 0.93) {
      final w = hin.direction, a = (0.25 + 0.75 * laut) * (0.25 + 0.75 * weit) * (1 - 0.6 * klar);
      c.drawArc(Rect.fromCircle(center: o, radius: rb * 0.86), w - 0.6, 1.2, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.9..strokeCap = StrokeCap.round..color = Color.fromRGBO(255, 224, 150, a.clamp(0, 1)));
    }
    if (klar > 0.5) c.drawCircle(o, rb * 0.9, Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.radial(o, rb, [Color.fromRGBO(255, 214, 130, (klar - 0.5) * (0.5 + 0.7 * laut)), const Color(0x00FFD682)]));
    c
      ..drawCircle(o, rb, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.3..color = const Color(0xCCEAF6F8))
      ..drawArc(Rect.fromCircle(center: o, radius: rb * 0.72), -2.6, 0.8, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.5..strokeCap = StrokeCap.round..color = const Color(0xCCFFFFFF));
    // Das Wort, das man gerade hört.
    if (redet && satz != null) {
      var i = 0;
      while (i < satz.worte.length - 1 && satz.wann(i + 1) * satz.dauer - s.stelle < s.stelle - satz.wann(i) * satz.dauer) {
        i++;
      }
      final da = klar > 0.5, wort = da ? satz.worte[i] : satz.worte[i].replaceAll(RegExp(r'[^\s.,?!…]'), '·'), g = math.max(2.8, 21 / z.einheit), breit = wort.length * g * 0.3;
      final ort = Offset(m.dx.clamp(b.wand.left + breit, math.max(b.wand.left + breit, b.wand.right - breit)), m.dy - r - 3.4 < b.wand.top - 2 ? m.dy + r + 4.4 : m.dy - r - 3);
      maleText(c, wort, ort + const Offset(0.15, 0.2), g, Color.fromRGBO(0, 0, 0, 0.6 * (0.3 + klar * 0.7)), schrift: MSchriftFamilie.erzaehlung);
      maleText(c, wort, ort, g, kreide.withValues(alpha: 0.3 + 0.7 * klar), schrift: MSchriftFamilie.erzaehlung);
    }
  }

  /// Mitschrieb: der laufende Satz unten, darüber, was schon steht.
  void _block(Canvas c, _Zimmer b, WandSpiel s) {
    final r = Rect.fromLTRB(b.block.left + 2, b.block.top + 2.6, b.block.right - 1.6, b.block.bottom - 1.2), gross = math.max(1.9, 14.5 / z.einheit);
    final zeilen = [for (final x in s.saetze) if (s.verstanden.containsKey(x.nr)) x];
    if (zeilen.isEmpty) return;
    double hoch(Wandsatz x) => ((x.name.length + 2) * gross * 0.5 + x.text.length * gross * 0.47) / r.width;
    // Die letzten, die ganz hinpassen; der laufende ist immer dabei.
    final laeuft = s.redet ? zeilen.indexOf(s.satz!) : -1, ende = laeuft >= 0 ? laeuft : zeilen.length - 1;
    var ab = ende, platz = r.height - hoch(zeilen[ende]).ceil() * gross * 1.32 - gross * 0.5;
    while (ab > 0) {
      final h = hoch(zeilen[ab - 1]).ceil() * gross * 1.32 + gross * 0.5;
      if (platz < h) break;
      platz -= h;
      ab--;
    }
    c
      ..save()
      ..clipRect(b.block);
    var y = r.top;
    for (var i = ab; i < zeilen.length && y < r.bottom - gross; i++) {
      final x = zeilen[i], fehlt = x.wichtig && !s.sitzt(x) && s.phase == WandPhase.bereit;
      if (fehlt) c.drawRect(Rect.fromLTWH(r.left - 1.1, y + 0.2, 0.4, hoch(x).ceil() * gross * 1.32), Paint()..color = _rost);
      if (i == laeuft) c.drawCircle(Offset(r.left - 0.9, y + gross * 0.66), 0.45, Paint()..color = _rost);
      const px = 30.0;
      final k = gross / px;
      final p = TextPainter(
        text: TextSpan(style: const TextStyle(fontSize: px, height: 1.32, color: _tinte), children: [
          if (x.name.isNotEmpty) TextSpan(text: '${x.name}: ', style: const TextStyle(fontFamily: MSchriftFamilie.ui, fontWeight: FontWeight.w700, color: _rost)),
          TextSpan(text: s.mitschrieb(x), style: const TextStyle(fontFamily: MSchriftFamilie.erzaehlung)),
        ]),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: r.width / k);
      c
        ..save()
        ..translate(r.left, y)
        ..scale(k);
      p.paint(c, Offset.zero);
      c.restore();
      y += p.height * k + gross * 0.5;
      p.dispose();
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
