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
import 'bild/untergrund.dart';
import 'frage_auflage.dart';
import 'funk_spiel.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'tonband_spiel.dart' show Satzwelle;
import 'zustand.dart';

/// Ein altes Funkgerät: Im Rauschen liegen Stimmen und Morsezeichen. Das
/// magische Auge schließt sich, je näher man einem Sender kommt.
class Funk extends StatefulWidget {
  const Funk({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.stimme});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  /// Die Stimmen des Kapitels. Ohne sie lädt die Szene, was `kapitel` nennt.
  final Kapitelstimme? stimme;

  @override
  State<Funk> createState() => _FunkState();
}

class _FunkState extends HandgriffZustand<Funk> {
  late final FunkSpiel _spiel = FunkSpiel(widget.szene);
  Kapitelstimme? _stimme;
  _Pult? _pult;
  Rect _frei = Rect.zero;
  Size _pixel = Size.zero;
  double _dichte = 1;
  Offset _zeiger = Offset.zero;

  /// Welcher Sender gerade spricht und wie weit, in Sekunden.
  Sender? _spricht;
  double _stelle = 0, _griff = 0;
  bool _notizen = false, _begonnen = false;
  _Griff _fasst = _Griff.nichts;

  /// Die Zeichen, die gerade gesendet werden, und wo man darin steht.
  final _taste = _Morsetakt();

  /// Feld der Tafel, auf dem Pfeiltasten und Controller stehen.
  int _feld = 0;
  bool _feldSichtbar = false;
  String? _daneben;
  double _danebenSeit = 0;

  @override
  void initState() {
    super.initState();
    Klang.instanz.musikWeichen(0.08, const Duration(milliseconds: 900));
    unawaited(_lade());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Klang.instanz.spiele('schalter', laut: 0.7);
      _toene();
      lebe();
    });
  }

  Future<void> _lade() async {
    final s = widget.stimme ?? await Kapitelstimme.laden(widget.szene.text('kapitel', 'ohne'));
    if (!mounted) return widget.stimme == null ? s.dispose() : null;
    setState(() => _stimme = s);
  }

  @override
  void dispose() {
    _stimme?.stopp();
    Klang.instanz
      ..dauertoene()
      ..aufnahmeTempo(1)
      ..musikWeichen(1, const Duration(milliseconds: 1500));
    if (widget.stimme == null) _stimme?.dispose();
    _pult?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_pult?.pixel == pixel && _frei == frei) return;
    _frei = frei;
    _pixel = pixel;
    _dichte = math.min(dichte, 2);
    _pult?.dispose();
    _pult = _Pult(widget.szene, flaeche, _frei, _pixel, einheit, _dichte);
    _zeiger = _pult!.knopf;
  }

  // --- Hören ---------------------------------------------------------------------------

  double _dauer(Sender s) => (_stimme?.dauer(s.wer, s.text) ?? Kapitelstimme.lesezeit(s.text)).inMilliseconds / 1000;

  /// Rauschen und Pfeifen, so wie der Zeiger steht.
  void _toene() {
    final s = _spiel, n = s.stark, nah = n == null ? 0.0 : s.naehe(n), weg = n == null ? 9.0 : (s.ort(n) - s.stellung).abs();
    final still = s.phase == FunkPhase.frage || s.phase == FunkPhase.geschafft || _notizen;
    Klang.instanz
      ..aufnahmeTempo(1, pegel: 0.15 + 0.85 * nah)
      ..dauertoene({
        'quelle_rauschen': (laut: still ? 0.12 : 0.85 - 0.7 * nah, tonhoehe: 1),
        // Wer danebenliegt, hört es pfeifen, und je näher, desto tiefer.
        if (!still && nah > 0.02 && weg > 0.12) 'quelle_pfeifton': (laut: 0.9 * math.sin(math.pi * math.sqrt(nah)), tonhoehe: (0.12 + weg * 0.55).clamp(0.12, 2.4)),
      });
  }

  void _schweige() {
    if (_spricht == null) return;
    _spricht = null;
    _stimme?.stopp();
  }

  @override
  bool schritt(double dt) {
    final s = _spiel;
    if (s.phase == FunkPhase.frage || s.phase == FunkPhase.geschafft || _notizen) return false;
    s.uhr += dt;
    final auf = s.auf;
    if (auf == null || auf.tastet) {
      _schweige();
    } else if (_spricht != auf) {
      // Eingefangen: Er redet von vorn.
      Haptics.light();
      _spricht = auf;
      _stelle = 0;
      unawaited(_stimme?.sprich(auf.wer, auf.text));
    } else {
      _stelle += dt;
      final d = _dauer(auf);
      if (s.hoere(auf, _stelle / d)) _imBuch(auf);
      if (_stelle > d + 1.6) _spricht = null;
    }
    _morse(dt, auf != null && auf.tastet ? auf : null);
    if (s.sender.any((x) => x.wandert > 0) || auf != null) _toene();
    return true;
  }

  /// Sendet Zeichen: an der Tafel immer wieder denselben Buchstaben, sonst die ganze Botschaft.
  void _morse(double dt, Sender? s) {
    if (s == null) return _taste.ruhe();
    final b = _spiel.phase == FunkPhase.tasten ? _spiel.dran! : s.morse;
    _taste.sende(b, einzeln: _spiel.phase == FunkPhase.tasten);
    switch (_taste.schritt(dt)) {
      case '.':
        Klang.instanz.spiele('morse_kurz', laut: 0.3 + 0.7 * _spiel.naehe(s), streuung: 0);
      case '-':
        Klang.instanz.spiele('morse_lang', laut: 0.3 + 0.7 * _spiel.naehe(s), streuung: 0);
    }
  }

  void _imBuch(Sender s) {
    Haptics.medium();
    Klang.instanz.spiele('stift', laut: 0.8);
    zeigeEffekt(_pult!.auge, funkeln: true);
    melde(s.pflicht ? L.of(context).handgriff_funk_steht : L.of(context).handgriff_funk_andere);
    if (_spiel.phase == FunkPhase.geschafft) _toene();
  }

  // --- Finger, Maus, Tasten ---------------------------------------------------------------

  void _drehe(double um) {
    final s = _spiel, alt = s.stellung.floor();
    if (s.phase == FunkPhase.frage || s.phase == FunkPhase.geschafft) return;
    s.drehe(um);
    if (s.stellung.floor() != alt) Klang.instanz.spiele('ticken', laut: 0.16, tonhoehe: 1.7);
    if (!_begonnen) setState(() => _begonnen = true);
    _toene();
    lebe();
  }

  @override
  void druecke(Offset p) {
    final b = _pult!, s = _spiel;
    _zeiger = p;
    _feldSichtbar = false;
    if (s.phase == FunkPhase.geschafft || s.phase == FunkPhase.frage) return;
    if ((p - b.knopf).distance < b.r * 1.5) {
      _fasst = _Griff.knopf;
      _griff = (p - b.knopf).direction;
    } else if (b.skala.inflate(2).contains(p)) {
      _fasst = _Griff.skala;
      _griff = p.dx;
    } else if (s.phase == FunkPhase.tasten) {
      final i = b.felder.indexWhere((r) => r.contains(p));
      if (i >= 0) _schreibe(i);
    } else if (s.auf case final a? when a.tastet && b.buch.contains(p)) {
      _setzDich();
    }
    lebe();
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    if (!gedrueckt) return;
    final b = _pult!;
    switch (_fasst) {
      case _Griff.knopf:
        if ((p - b.knopf).distance < b.r * 0.25) return;
        final w = (p - b.knopf).direction;
        var um = w - _griff;
        if (um > math.pi) um -= 2 * math.pi;
        if (um < -math.pi) um += 2 * math.pi;
        _griff = w;
        // Drei Umdrehungen über die ganze Skala.
        _drehe(um / (2 * math.pi) * 33);
      case _Griff.skala:
        _drehe((p.dx - _griff) / b.weg.width * 100);
        _griff = p.dx;
      case _Griff.nichts:
    }
  }

  @override
  void lasse(Offset p, {required bool kurz}) => _fasst = _Griff.nichts;

  @override
  void verwerfe() => _fasst = _Griff.nichts;

  void _setzDich() {
    final s = _spiel;
    s.taste();
    if (s.phase != FunkPhase.tasten) return;
    _schweige();
    _taste.ruhe();
    Haptics.selection();
    Klang.instanz.spiele('blatt', laut: 0.7);
    melde(L.of(context).handgriff_funk_tafel);
    lebe();
  }

  void _schreibe(int i) {
    final s = _spiel, b = _Pult.buchstaben[i], vorher = s.auf;
    if (s.tippTafel != null && !s.tippTafel!.contains(b)) return;
    if (s.schreibe(b)) {
      Haptics.selection();
      Klang.instanz.spiele('stift', laut: 0.6);
      _daneben = null;
      _taste.ruhe(kurz: true);
      if (vorher != null && s.gehoert.contains(vorher.nr)) _imBuch(vorher);
    } else {
      Haptics.light();
      Klang.instanz.spiele('ticken', laut: 0.7, tonhoehe: 0.6);
      _daneben = b;
      _danebenSeit = zeit.value;
    }
    lebe();
  }

  bool _tastatur(KeyEvent e) {
    final k = e.logicalKey, s = _spiel, um = k == LogicalKeyboardKey.arrowRight || k == LogicalKeyboardKey.arrowDown ? 1 : -1;
    if (s.phase == FunkPhase.tasten) {
      final z = k.keyLabel.toUpperCase();
      if (z.length == 1 && morseTafel.containsKey(z)) {
        if (e is KeyDownEvent) _schreibe(_Pult.buchstaben.indexOf(z));
        return true;
      }
      if (handgriffPfeile.contains(k)) {
        if (e is! KeyUpEvent) {
          final n = _Pult.buchstaben.length, quer = k == LogicalKeyboardKey.arrowLeft || k == LogicalKeyboardKey.arrowRight;
          var f = _feld;
          do {
            f = (f + um * (quer ? 1 : _pult!.spalten)) % n;
          } while (quer && s.tippTafel != null && !s.tippTafel!.contains(_Pult.buchstaben[f]) && f != _feld);
          setState(() {
            _feld = f;
            _feldSichtbar = true;
          });
        }
        return true;
      }
      if (handgriffDruck.contains(k)) {
        if (e is KeyDownEvent && _feldSichtbar) _schreibe(_feld);
        return true;
      }
      return false;
    }
    if (handgriffDruck.contains(k)) {
      if (e is KeyDownEvent) s.auf?.tastet == true && !s.gehoert.contains(s.auf!.nr) ? _setzDich() : (s.alles ? _schliesse() : null);
      return true;
    }
    if (!handgriffPfeile.contains(k)) return false;
    // Links und rechts weit, hoch und runter fein.
    if (e is! KeyUpEvent) _drehe(um * (k == LogicalKeyboardKey.arrowLeft || k == LogicalKeyboardKey.arrowRight ? 0.8 : 0.2));
    return true;
  }

  // --- Rätsel -------------------------------------------------------------------------------

  void _schliesse() {
    _schweige();
    Haptics.medium();
    Klang.instanz.spiele('blatt', laut: 0.8);
    _spiel.schliesse();
    melde(null);
    _toene();
  }

  void _antwort(int i) {
    _spiel.waehle(i);
    if (_spiel.lege()) {
      Haptics.medium();
      Klang.instanz.spiele('stempel', laut: 0.8);
    } else {
      Haptics.light();
      Klang.instanz.spiele('stiftfall', laut: 0.7);
    }
  }

  void _tipp() {
    _spiel.tipp();
    final l = L.of(context);
    melde(_spiel.phase == FunkPhase.tasten ? l.handgriff_funk_tipp_tafel : l.handgriff_funk_tipp);
    lebe();
  }

  List<(String, String)> get _eintraege => [
        for (final s in _spiel.sender)
          if (_spiel.gehoert.contains(s.nr)) (s.name, s.tastet ? (s.text.isEmpty ? s.morse : s.text) : s.text),
      ];

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), notizen = widget.szene.worte('notizen'), s = _spiel;
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) {
        final morse = s.auf?.tastet == true && !s.gehoert.contains(s.auf!.nr), pflicht = s.sender.where((x) => x.pflicht);
        return HandgriffRahmen(
          titel: widget.szene.text('titel'),
          auftrag: widget.szene.text('auftrag'),
          stand: l.handgriff_stand(pflicht.where((x) => s.gehoert.contains(x.nr)).length, pflicht.length),
          onZurueck: s.phase == FunkPhase.tasten ? () => _drehe(0) : widget.onZurueck,
          onTipp: s.phase == FunkPhase.tasten || s.phase == FunkPhase.suchen && !s.alles ? _tipp : null,
          onTaste: _tastatur,
          tasten: _spiel.phase != FunkPhase.tasten ? [HandgriffTaste(l.handgriff_tasten_drehen)] : [if (!Eingabe.pad.value) HandgriffTaste(l.handgriff_tasten_tippen, taste: 'A–Z'), ...HandgriffTaste.waehlen(l)],
          onBlaettern: (um) => _drehe(um * 6),
          meldung: meldung ?? (morse && s.phase == FunkPhase.suchen ? l.handgriff_funk_morse : (_begonnen ? null : l.handgriff_funk_hilfe)),
          werkzeuge: [if (notizen.isNotEmpty) HandgriffWerkzeug(l.handgriff_notizen, Icons.sticky_note_2_outlined, gewaehlt: false, onTap: () => setState(() => _notizen = true))],
          fertig: s.phase != FunkPhase.suchen
              ? null
              : (s.alles
                  ? HandgriffFertig(l.handgriff_funk_fertig, _schliesse, schluessel: const Key('funk-fertig'))
                  : (morse ? HandgriffFertig(l.handgriff_funk_mitschreiben, _setzDich, schluessel: const Key('funk-tafel')) : null)),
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
                  FunkPhase.frage => FrageAuflage(
                      frage: s.frage,
                      notizen: _eintraege,
                      onAntwort: _antwort,
                      onTipp: _spiel.tipp,
                      onZurueck: () {
                        s
                          ..phase = FunkPhase.suchen
                          ..drehe(0);
                        lebe();
                      }),
                  FunkPhase.geschafft => HandgriffAuflage(titel: l.handgriff_geschafft, text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)),
                  _ => null,
                },
          szene: spielflaeche(flaechenKey: const Key('funk-flaeche'), cursor: SystemMouseCursors.click, onRad: (d) => _drehe(d > 0 ? 0.4 : -0.4), maler: () => _Maler(this)),
        );
      },
    );
  }
}

enum _Griff { nichts, knopf, skala }

/// Zerlegt Buchstaben in Töne und Pausen und sagt, wann einer beginnt.
class _Morsetakt {
  String _was = '';
  final _toene = <(double ab, String zeichen)>[];
  double _ende = 0, uhr = 0;
  int _nr = 0;

  static const punkt = 0.09, strich = 0.27, luecke = 0.14;

  void ruhe({bool kurz = false}) {
    _was = '';
    _toene.clear();
    uhr = kurz ? -0.35 : 0;
  }

  void sende(String was, {required bool einzeln}) {
    if (_was == was) return;
    _was = was;
    _toene.clear();
    _nr = 0;
    if (uhr >= 0) uhr = -0.25;
    var t = 0.0;
    for (final b in was.split('')) {
      if (b == ' ') {
        t += 0.45;
        continue;
      }
      for (final z in morseTafel[b]!.split('')) {
        _toene.add((t, z));
        t += (z == '.' ? punkt : strich) + luecke;
      }
      t += 0.3;
    }
    _ende = t + (einzeln ? 0.9 : 2);
  }

  /// Das Zeichen, das jetzt beginnt.
  String? schritt(double dt) {
    if (_toene.isEmpty) return null;
    uhr += dt;
    if (_nr < _toene.length && uhr >= _toene[_nr].$1) return _toene[_nr++].$2;
    if (uhr > _ende) {
      uhr = 0;
      _nr = 0;
    }
    return null;
  }

  /// Töne, die schon auf dem Papierstreifen stehen: Beginn, Länge.
  Iterable<(double, double)> get streifen sync* {
    for (final (ab, z) in _toene) {
      if (ab > uhr) return;
      yield (ab, math.min(uhr - ab, z == '.' ? punkt : strich));
    }
  }

  bool get tonAn => _toene.any((t) => uhr >= t.$1 && uhr < t.$1 + (t.$2 == '.' ? punkt : strich));
}

/// Das Gerät und das Buch, ohne alles, was sich bewegt.
class _Pult {
  _Pult(this.szene, this.flaeche, this.frei, this.pixel, double u, double dichte) {
    final hoch = frei.height > frei.width;
    if (hoch) {
      kasten = Rect.fromLTWH(frei.left, frei.top, frei.width, frei.height * 0.46);
      buch = Rect.fromLTRB(frei.left + 0.6, kasten.bottom + 2, frei.right - 0.6, frei.bottom - 3.4);
      spalten = 6;
    } else {
      kasten = Rect.fromLTWH(frei.left, frei.top - 1, frei.width * 0.56, frei.height - 1);
      buch = Rect.fromLTRB(kasten.right + 3, frei.top - 0.5, frei.right, frei.bottom - 2);
      spalten = 7;
    }
    final innen = kasten.deflate(2.2);
    skala = Rect.fromLTWH(innen.left + 0.6, innen.top + 0.6, innen.width - 1.2, innen.height * 0.38);
    weg = Rect.fromLTRB(skala.left + 3, skala.top, skala.right - 3, skala.bottom);
    final unten = Rect.fromLTRB(innen.left, skala.bottom + 2, innen.right, innen.bottom);
    r = math.min(unten.height * 0.42, unten.width * 0.17);
    knopf = Offset(unten.right - r * 1.45, unten.center.dy);
    augeR = math.min(unten.height * 0.2, unten.width * 0.085);
    auge = Offset(knopf.dx - r * 1.35 - augeR * 1.6, unten.center.dy);
    stoff = Rect.fromLTRB(unten.left + 0.8, unten.top + 0.8, auge.dx - augeR * 1.9, unten.bottom - 0.8);
    streifen = Rect.fromLTWH(buch.left + 1.6, buch.top + 1.6, buch.width - 3.2, math.min(8, buch.height * 0.17));
    final reihen = (buchstaben.length / spalten).ceil(), ab = streifen.bottom + buch.height * 0.17;
    final fb = (buch.width - 3.2) / spalten, fh = (buch.bottom - 1.2 - ab) / reihen;
    felder = [for (var i = 0; i < buchstaben.length; i++) Rect.fromLTWH(buch.left + 1.6 + i % spalten * fb, ab + i ~/ spalten * fh, fb, fh).deflate(0.3)];
    bild = rastere(pixel * dichte, (c) {
      c.scale(u * dichte);
      _male(c, u);
    });
  }

  static final buchstaben = [...morseTafel.keys];

  final Map<String, Object?> szene;
  final Size flaeche, pixel;
  final Rect frei;
  late final Rect kasten, buch, skala, weg, stoff, streifen;
  late final Offset knopf, auge;
  late final double r, augeR;
  late final int spalten;
  late final List<Rect> felder;
  late final ui.Image bild;

  double x(double stellung) => weg.left + weg.width * stellung / 100;

  void _male(Canvas c, double u) {
    final f = Offset.zero & flaeche;
    Untergrund(c, flaeche, 23, farbe: farbeAus(szene.text('grundfarbe'))).male(szene.text('grund', 'schreibtisch'));
    final s = Stift(c, 29);
    maleHolz(s, Path()..addRRect(RRect.fromRectAndRadius(kasten, const Radius.circular(3))), farbeAus(szene.text('farbe')) ?? const Color(0xFF6A3B1F));
    final platte = kasten.deflate(1.5);
    s.koerper(Path()..addRRect(RRect.fromRectAndRadius(platte, const Radius.circular(2))), const Color(0xFF2B1D16), h: 0, glanz: 0.12);
    // Die Skala aus schwarzem Glas mit Licht dahinter.
    final rr = RRect.fromRectAndRadius(skala, const Radius.circular(1));
    c
      ..drawRRect(rr.inflate(0.5), Paint()..shader = ui.Gradient.linear(skala.topLeft, skala.bottomRight, const [Color(0xFFF1D58A), Color(0xFF8A6424), Color(0xFFE2C274)], const [0, 0.5, 1]))
      ..save()
      ..clipRRect(rr)
      ..drawRect(skala, Paint()..shader = ui.Gradient.linear(skala.topCenter, skala.bottomCenter, const [Color(0xFF2B1605), Color(0xFF6B3A0C), Color(0xFF241204)], const [0, 0.55, 1]))
      ..drawOval(Rect.fromCenter(center: skala.center, width: skala.width * 1.1, height: skala.height * 1.5), Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.radial(skala.center, skala.width * 0.5, const [Color(0x70FFB347), Color(0x00FFB347)]));
    final von = szene.zahl('von', 3), bis = szene.zahl('bis', 8), mitte = skala.top + skala.height * 0.42;
    for (var i = 0; i <= 50; i++) {
      final lang = i % 5 == 0, o = Offset(x(i * 2), mitte);
      s.strich(o, o - Offset(0, skala.height * (lang ? 0.16 : 0.09)), const Color(0xE6FFE9BE), lang ? 0.2 : 0.12);
      if (i % 10 == 0) {
        final wert = von + (bis - von) * i / 50;
        maleText(c, wert == wert.roundToDouble() ? '${wert.round()}' : wert.toStringAsFixed(1), o - Offset(0, skala.height * 0.27), math.max(1.7, 11 / u), const Color(0xFFFFE9BE));
      }
    }
    c.drawLine(Offset(weg.left, mitte), Offset(weg.right, mitte), Paint()..strokeWidth = 0.16..color = const Color(0xCCFFE9BE));
    maleText(c, szene.text('mass', 'MHz'), Offset(skala.right - 3, skala.top + skala.height * 0.88), math.max(1.5, 10 / u), const Color(0x99FFE9BE), mittig: true);
    c.restore();
    // Lautsprecherstoff mit Zierleisten.
    final st = Path()..addRRect(RRect.fromRectAndRadius(stoff, const Radius.circular(1)));
    c
      ..drawPath(st, Paint()..color = const Color(0xFF8C7347))
      ..save()
      ..clipPath(st);
    for (var y = stoff.top; y < stoff.bottom; y += 0.42) {
      for (var k = 0; k < 2; k++) {
        c.drawLine(Offset(stoff.left, y + k * 0.2), Offset(stoff.right, y + k * 0.2), Paint()..strokeWidth = 0.1..color = k == 0 ? const Color(0x55352210) : const Color(0x33FFE8B0));
      }
    }
    for (var i = 0; i < stoff.width * 2.4; i++) {
      final q = stoff.left + i / 2.4;
      c.drawLine(Offset(q, stoff.top), Offset(q, stoff.bottom), Paint()..strokeWidth = 0.09..color = const Color(0x40291A0A));
    }
    c.drawRect(stoff, Paint()..shader = ui.Gradient.linear(stoff.topCenter, stoff.bottomCenter, const [Color(0x80000000), Color(0x00000000), Color(0x33000000)], const [0, 0.3, 1]));
    c.restore();
    for (var i = 1; i < 4; i++) {
      final y = stoff.top + stoff.height * i / 4;
      s.metall(Path()..addRect(Rect.fromLTRB(stoff.left, y - 0.22, stoff.right, y + 0.22)), messing, h: 0.25, kante: 0.05);
    }
    s
      ..linie(st, const Color(0xFF17100B), 0.5)
      ..metall(kreisPfad(auge, augeR * 1.35), messing, h: 0.3)
      ..kreis(auge, augeR * 1.12, const Color(0xFF0A0C0A));
    maleKnauf(s, knopf, r, farbe: const Color(0xFF3A2015));
    // Das Buch.
    c.save();
    s.papier(Path()..addRRect(RRect.fromRectAndRadius(buch, const Radius.circular(0.5))), const Color(0xFFEFE3C8), h: 0.8, fasern: 160);
    c.restore();
    c.drawRect(f, Paint()..shader = ui.Gradient.radial(Offset(skala.center.dx, skala.center.dy), f.longestSide * 0.8, const [Color(0x1FFFC777), Color(0x14000000), Color(0xC0000000)], const [0, 0.5, 1]));
  }

  void dispose() => bild.dispose();
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _FunkState z;

  static const _gruen = Color(0xFF7DFFB2), _tinte = Color(0xFF2E241B), _rost = Color(0xFF9A3B22);

  @override
  void paint(Canvas c, Size size) {
    final b = z._pult!, s = z._spiel;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(b.bild, Offset.zero & Size(b.bild.width.toDouble(), b.bild.height.toDouble()), Offset.zero & z.flaeche, Paint()..filterQuality = FilterQuality.medium);
    _skala(c, b, s);
    _auge(c, b, s);
    maleZeigerstrich(c, b.knopf, b.r, s.stellung / 33 * 2 * math.pi, farbe: const Color(0xFFFFE3A6));
    if (!z._begonnen) maleTippRing(c, b.knopf, z.zeit.value, r: b.r * 1.7);
    s.phase == FunkPhase.tasten ? _tafel(c, b, s) : _buch(c, b, s);
    maleEffekte(c, z.effekte, z.zeit.value);
    c.restore();
  }

  void _skala(Canvas c, _Pult b, FunkSpiel s) {
    final t = b.skala, gross = math.max(1.7, 11 / z.einheit);
    c
      ..save()
      ..clipRect(t);
    final x = b.x(s.stellung);
    c
      ..drawLine(Offset(x, t.top), Offset(x, t.bottom), Paint()..strokeWidth = 1.6..blendMode = BlendMode.plus..color = const Color(0x55FF5A2A))
      ..drawLine(Offset(x, t.top + 0.4), Offset(x, t.bottom - 0.4), Paint()..strokeWidth = 0.42..color = const Color(0xFFFF4A2A));
    // Gefundene Sender bekommen ein Fähnchen.
    for (final x in s.sender) {
      if (!s.gehoert.contains(x.nr)) continue;
      final o = Offset(b.x(s.ort(x)), t.top + t.height * 0.44), w = x.name.length * gross * 0.56 + 1.6;
      final r = Rect.fromLTWH((o.dx - w / 2).clamp(t.left + 0.3, t.right - w - 0.3), t.top + t.height * (x.nr.isEven ? 0.52 : 0.74), w, gross * 1.45);
      c
        ..drawLine(o, Offset(o.dx, r.top), Paint()..strokeWidth = 0.16..color = const Color(0xCCFFE9BE))
        ..drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.3)), Paint()..color = x.pflicht ? const Color(0xFFF3E6C6) : const Color(0x99B7A98A));
      maleText(c, x.name, r.center, gross, _tinte);
    }
    if (s.tippSender case final n?) {
      final o = Offset(b.x(s.ort(s.sender[n])), t.center.dy), k = 0.5 + 0.5 * math.sin(z.zeit.value * 4);
      c.drawOval(Rect.fromCenter(center: o, width: 9, height: t.height * 1.3), Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.radial(o, 5, [Color.fromRGBO(255, 224, 140, 0.35 + 0.3 * k), const Color(0x00FFE08C)]));
    }
    c
      ..drawRect(t, Paint()..shader = ui.Gradient.linear(t.topLeft, t.center, const [Color(0x2EFFFFFF), Color(0x00FFFFFF)]))
      ..restore();
  }

  /// Das magische Auge: Der dunkle Keil schließt sich, je stärker der Sender.
  void _auge(Canvas c, _Pult b, FunkSpiel s) {
    final n = s.stark, nah = n == null ? 0.0 : s.naehe(n), m = b.auge, r = b.augeR;
    final ton = n != null && n.tastet && s.auf == n && !z._taste.tonAn ? 0.45 : 1.0, zittern = 0.05 * math.sin(z.zeit.value * 31) * (1 - nah);
    final weit = math.pi * (0.62 * (1 - nah * ton) + 0.02 + zittern).clamp(0.015, 0.75);
    c
      ..drawCircle(m, r * 1.7, Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.radial(m, r * 1.7, [_gruen.withValues(alpha: 0.18 + 0.3 * nah), _gruen.withValues(alpha: 0)]))
      ..drawCircle(m, r, Paint()..shader = ui.Gradient.radial(m, r, const [Color(0xFF0C3B22), Color(0xFF52E88D), Color(0xFF1C8A4C)], const [0.25, 0.7, 1]))
      ..drawPath(Path()..moveTo(m.dx, m.dy)..arcTo(Rect.fromCircle(center: m, radius: r), math.pi / 2 - weit / 2, weit, false)..close(), Paint()..color = const Color(0xF0061A0E))
      ..drawCircle(m, r * 0.36, Paint()..color = const Color(0xFF0A0B0A))
      ..drawCircle(m - Offset(r * 0.35, r * 0.4), r * 0.2, Paint()..color = const Color(0x55FFFFFF));
  }

  double get _schrift => math.max(2.0, 14.5 / z.einheit);

  /// Das Funkbuch: je Sender ein Eintrag. Was noch fehlt, bleibt ein Strich.
  void _buch(Canvas c, _Pult b, FunkSpiel s) {
    final r = b.buch.deflate(2), zeilen = <(String, String, bool)>[
      for (final x in s.sender)
        if (x.pflicht || s.gehoert.contains(x.nr) || z._spricht == x)
          (
            s.gehoert.contains(x.nr) || (s.mitschrieb[x.nr] ?? 0) > 0 || (s.buchstaben[x.nr] ?? 0) > 0 ? x.name : '?',
            switch (x) {
              _ when s.gehoert.contains(x.nr) => x.tastet && x.text.isEmpty ? x.morse : x.text,
              _ when x.tastet => s.entziffert(x) + x.morse.substring(s.entziffert(x).length).replaceAll(RegExp('[A-Z]'), '–'),
              _ => _halb(x.text, s.mitschrieb[x.nr] ?? 0),
            },
            s.gehoert.contains(x.nr),
          ),
    ];
    // So groß, dass alles auf die Seite passt.
    var gross = _schrift;
    for (var k = 0; k < 6; k++) {
      final brauche = zeilen.fold(0.0, (h, e) => h + gross * 1.5 + (e.$2.length * gross * 0.47 / r.width).ceil() * gross * 1.3 + gross * 0.6);
      if (brauche <= r.height) break;
      gross *= 0.92;
    }
    c
      ..save()
      ..clipRect(b.buch);
    var y = r.top;
    for (final (name, text, da) in zeilen) {
      y += maleText(c, name.toUpperCase(), Offset(r.left, y), gross * 0.72, _rost, mittig: false, dick: FontWeight.w700).height + 0.15;
      y += maleText(c, text, Offset(r.left, y), gross, da ? _tinte : const Color(0xB32E241B), breite: r.width, mittig: false, schrift: MSchriftFamilie.maschine, dick: FontWeight.w400).height + gross * 0.6;
    }
    c.restore();
    if (z._spricht case final x?) {
      // Unten läuft die Stimme als Welle mit.
      final w = Satzwelle(x.text), d = z._dauer(x), p = Path();
      for (var i = 0; i <= 90; i++) {
        final q = i / 90, o = Offset(b.stoff.left + b.stoff.width * q, b.stoff.center.dy + b.stoff.height * 0.36 * w.bei((z._stelle + (q - 0.5) * 2) / d) * math.sin(i * 1.9 + z.zeit.value * 20));
        i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
      }
      c.drawPath(p, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.3..color = Color.fromRGBO(255, 240, 200, 0.55 * s.naehe(x)));
    }
  }

  /// Der Text bis zu [anteil], danach Striche.
  static String _halb(String text, double anteil) {
    final worte = text.split(' '), n = (worte.length * anteil).floor();
    return [for (final (i, w) in worte.indexed) i < n ? w : w.replaceAll(RegExp(r'[^\s.,?!…]'), '–')].join(' ');
  }

  void _tafel(Canvas c, _Pult b, FunkSpiel s) {
    final st = b.streifen, u = z.einheit;
    // Papierstreifen des Schreibers.
    c
      ..drawRect(st.shift(const Offset(0.3, 0.5)), Paint()..color = const Color(0x40000000))
      ..drawRect(st, Paint()..color = const Color(0xFFFBF6E8));
    final skala = st.width / 2.6;
    var letzte = 0.0;
    for (final (ab, lang) in z._taste.streifen) {
      final x = st.left + 1.6 + ab * skala;
      final dick = _Morsetakt.punkt * skala * 0.8;
      c.drawLine(Offset(x, st.center.dy), Offset(x + math.max(0.01, lang * skala - dick), st.center.dy), Paint()..strokeWidth = dick..strokeCap = StrokeCap.round..color = _tinte);
      letzte = x;
    }
    if (z._taste.tonAn) c.drawCircle(Offset(letzte, st.center.dy), 3, Paint()..blendMode = BlendMode.multiply..color = const Color(0x33C8372D));
    // Was schon dasteht.
    final a = s.auf, text = a == null ? '' : '${s.entziffert(a)}_', oben = Rect.fromLTRB(st.left, st.bottom, st.right, b.felder.first.top);
    maleText(c, text, oben.center, math.min(oben.height * 0.5, oben.width / math.max(8, text.length) * 1.35), _rost, schrift: MSchriftFamilie.maschine, dick: FontWeight.w700);
    for (final (i, f) in b.felder.indexed) {
      final k = _Pult.buchstaben[i], weg = s.tippTafel != null && !s.tippTafel!.contains(k), falsch = z._daneben == k && z.zeit.value - z._danebenSeit < 0.7;
      final rr = RRect.fromRectAndRadius(f, const Radius.circular(0.6));
      c.drawRRect(rr, Paint()..color = falsch ? const Color(0x66C8372D) : (weg ? const Color(0x0A2E241B) : const Color(0x1F2E241B)));
      if (z._feldSichtbar && z._feld == i) c.drawRRect(rr, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.5..color = _rost);
      final farbe = weg ? const Color(0x402E241B) : _tinte;
      maleText(c, k, Offset(f.center.dx, f.top + f.height * 0.33), math.min(f.height * 0.46, 22 / u), farbe, dick: FontWeight.w700);
      final code = morseTafel[k]!, e = math.min(f.width / 15, 0.62), laenge = code.split('').fold(0.0, (q, z) => q + (z == '.' ? 1 : 3) * e) + (code.length - 1) * e * 1.2;
      var x = f.center.dx - laenge / 2;
      for (final z in code.split('')) {
        final w = (z == '.' ? 1 : 3) * e;
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, f.top + f.height * 0.74 - e / 2, w, e), Radius.circular(e / 2)), Paint()..color = farbe);
        x += w + e * 1.2;
      }
    }
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
