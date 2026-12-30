import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/kapitelstimme.dart';
import '../klang/klang.dart';
import '../klang/stimmlage.dart';
import '../l10n/gen/app_localizations.dart';
import '../stil/stil.dart';
import '../ui/haptics.dart';
import 'bild/geraet.dart';
import 'bild/stift.dart';
import 'bild/untergrund.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'stimmprobe_spiel.dart';
import 'tonband_spiel.dart' show Satzwelle;
import 'zustand.dart';

/// Eine verstellte Stimme am Telefon: erst mit drei Reglern zurückholen, dann
/// mit denen vergleichen, die in Frage kommen.
class Stimmprobe extends StatefulWidget {
  const Stimmprobe({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.stimme});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  /// Die Stimmen des Kapitels. Ohne sie lädt die Szene, was `kapitel` nennt.
  final Kapitelstimme? stimme;

  @override
  State<Stimmprobe> createState() => _StimmprobeState();
}

/// Kennung des Anrufs unter den Stimmen; Personen haben ihre eigene.
const _anruf = '*anruf';

class _StimmprobeState extends HandgriffZustand<Stimmprobe> {
  late final StimmprobeSpiel _spiel = StimmprobeSpiel(widget.szene);
  Kapitelstimme? _stimme;
  _Pult? _pult;
  Rect _frei = Rect.zero;
  Size _pixel = Size.zero;
  double _dichte = 1;
  Offset _zeiger = Offset.zero;

  /// Wer gerade zu hören ist und wie weit, in Sekunden der Aufnahme.
  String? _laeuft;
  double _stelle = 0, _netz = 0, _griff = 0;
  Regler _regler = Regler.tempo;
  bool _notizen = false, _begonnen = false, _dreht = false;
  final _bilder = <String, ui.Image>{};
  final _wellen = <String, Satzwelle>{};
  Timer? _anfang;

  @visibleForTesting
  bool get tippErledigt => _spiel.tippRegler == null;

  String get _kapitel => widget.szene.text('kapitel', 'ohne');

  @override
  void initState() {
    super.initState();
    Klang.instanz.musikWeichen(0.12, const Duration(milliseconds: 900));
    unawaited(_lade());
  }

  Future<void> _lade() async {
    final s = widget.stimme ?? await Kapitelstimme.laden(_kapitel);
    if (!mounted) return widget.stimme == null ? s.dispose() : null;
    setState(() => _stimme = s);
    // Der Anruf meldet sich von selbst.
    _anfang = Timer(const Duration(milliseconds: 900), () => _laeuft == null && !_spiel.vergleich ? _spiele(_anruf) : null);
  }

  @override
  void dispose() {
    _anfang?.cancel();
    _stimme?.stopp();
    Klang.instanz
      ..dauertoene()
      ..aufnahmeTempo(1)
      ..musikWeichen(1, const Duration(milliseconds: 1500));
    if (widget.stimme == null) _stimme?.dispose();
    _pult?.dispose();
    for (final b in _bilder.values) {
      b.dispose();
    }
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
    _baue();
  }

  void _baue() {
    _pult?.dispose();
    _pult = _Pult(widget.szene, _spiel, flaeche, _frei, _pixel, einheit, _dichte, L.of(context));
    _zeiger = _pult!.schirm.center;
  }

  // --- Hören ---------------------------------------------------------------------------

  (String? wer, String text) _zeile(String k) {
    if (k == _anruf) return (_spiel.anruf.text('wer'), _spiel.anruf.text('text'));
    final p = _spiel.personen.firstWhere((p) => p.id == k);
    return (p.id, p.text);
  }

  double _dauer(String k) {
    final (wer, text) = _zeile(k);
    return (_stimme?.dauer(wer, text) ?? Kapitelstimme.lesezeit(text)).inMilliseconds / 1000;
  }

  void _spiele(String k) {
    final (wer, text) = _zeile(k);
    if (text.isEmpty) return;
    _stelle = 0;
    setState(() => _laeuft = k);
    _stimmeStellen();
    unawaited(_stimme?.sprich(wer, text));
    lebe();
  }

  void _halt() {
    _stimme?.stopp();
    setState(() => _laeuft = null);
    _stimmeStellen();
    lebe();
  }

  void _wechsle() {
    Klang.instanz.spiele('bandtaste', laut: 0.6);
    Haptics.selection();
    final k = _spiel.vergleich ? (_spiel.wahl == null || _spiel.wahl!.isEmpty ? _anruf : _spiel.wahl!) : _anruf;
    _laeuft == k ? _halt() : _spiele(k);
  }

  /// Tempo und Störungen, so wie die Regler stehen.
  void _stimmeStellen() {
    final s = _spiel, an = _laeuft != null, roh = _laeuft == _anruf && !s.vergleich;
    Klang.instanz
      ..aufnahmeTempo(roh ? s.tempo : 1, pegel: roh ? 0.45 + 0.55 * s.deutlich : 1)
      ..dauertoene({
        if (an) 'quelle_band': (laut: roh ? 0.35 + 1.5 * s.daneben(Regler.rauschen) : 0.35, tonhoehe: roh ? s.tempo.clamp(0.5, 2) : 1),
        if (roh && s.daneben(Regler.brummen) > 0.02) 'quelle_brummen': (laut: 0.15 + 1.2 * s.daneben(Regler.brummen), tonhoehe: s.tempo.clamp(0.5, 2)),
      });
  }

  @override
  bool schritt(double dt) {
    final s = _spiel;
    if (!s.vergleich) _netz += (s.tempo - 1) * dt;
    if (_laeuft case final k?) {
      _stelle += dt * (k == _anruf && !s.vergleich ? s.tempo : 1);
      if (_stelle > _dauer(k) + 0.9) {
        if (k == _anruf && !s.vergleich) {
          _spiele(k);
        } else {
          _halt();
        }
      }
    }
    return _laeuft != null || gedrueckt || s.tippRegler != null || !s.vergleich && !s.sitzt(Regler.tempo);
  }

  // --- Finger, Maus, Tasten ---------------------------------------------------------------

  void _drehe(Regler r, double um) {
    final s = _spiel, vorher = s.sitzt(r), alt = (s.stellung[r]! * 28).floor();
    s.stelle(r, s.stellung[r]! + um);
    if (!vorher && s.sitzt(r)) {
      Haptics.medium();
      Klang.instanz.spiele('rasten', laut: 0.7);
      if (s.klar) {
        melde(L.of(context).handgriff_stimme_klar);
        zeigeEffekt(_pult!.schirm.center, funkeln: true);
      }
    } else if ((s.stellung[r]! * 28).floor() != alt) {
      Klang.instanz.spiele('ticken', laut: 0.25, tonhoehe: 1.5);
    }
    setState(() => _begonnen = true);
    _stimmeStellen();
    lebe();
  }

  @override
  void druecke(Offset p) {
    final b = _pult!;
    _zeiger = p;
    _dreht = false;
    if (_spiel.geschafft) return;
    for (final MapEntry(key: r, value: m) in b.knoepfe.entries) {
      if ((p - m).distance > b.r * 1.5) continue;
      setState(() => _regler = r);
      _dreht = true;
      _griff = (p - m).direction;
      return;
    }
    if (b.taste.inflate(1).contains(p)) return _wechsle();
    final i = b.reihen.indexWhere((r) => r.contains(p));
    if (i >= 0) return _waehle(i);
    if (_spiel.vergleich && b.schirm.contains(p)) _laeuft == _anruf ? _halt() : _spiele(_anruf);
    lebe();
  }

  @override
  void bewege(Offset p) {
    if (_dreht && gedrueckt) {
      final m = _pult!.knoepfe[_regler]!;
      if ((p - m).distance > _pult!.r * 0.25) {
        final w = (p - m).direction;
        var um = w - _griff;
        if (um > math.pi) um -= 2 * math.pi;
        if (um < -math.pi) um += 2 * math.pi;
        _griff = w;
        _drehe(_regler, um / _Pult.weite);
      }
    }
    _zeiger = p;
  }

  @override
  void lasse(Offset p, {required bool kurz}) => setState(() => _dreht = false);

  @override
  void verwerfe() => _dreht = false;

  void _waehle(int i) {
    final id = i < _spiel.personen.length ? _spiel.personen[i].id : '';
    if (_spiel.ausgeschieden.contains(id)) return;
    Haptics.selection();
    Klang.instanz.spiele('bandtaste', laut: 0.5);
    _spiel.waehle(id);
    id.isEmpty ? _halt() : _spiele(id);
  }

  /// Vor und zurück: der nächste Regler oder die nächste Stimme.
  void _blaettern(int um) {
    final s = _spiel;
    if (!s.vergleich) {
      return setState(() => _regler = s.regler[(s.regler.indexOf(_regler) + um) % s.regler.length]);
    }
    final n = _pult!.reihen.length, wer = [for (final p in s.personen) p.id, if (n > s.personen.length) ''];
    var i = s.wahl == null ? (um > 0 ? -1 : n) : wer.indexOf(s.wahl!);
    for (var k = 0; k < n; k++) {
      i = (i + um) % n;
      if (!s.ausgeschieden.contains(wer[i])) return _waehle(i);
    }
  }

  bool _tastatur(KeyEvent e) {
    final k = e.logicalKey;
    if (handgriffDruck.contains(k)) {
      if (e is KeyDownEvent) _wechsle();
      return true;
    }
    if (!handgriffPfeile.contains(k)) return false;
    if (e is KeyUpEvent) return true;
    final quer = k == LogicalKeyboardKey.arrowLeft || k == LogicalKeyboardKey.arrowRight, um = k == LogicalKeyboardKey.arrowRight || k == LogicalKeyboardKey.arrowDown ? 1 : -1;
    if (_spiel.vergleich) {
      if (e is KeyDownEvent) _blaettern(um);
    } else if (quer) {
      _drehe(_regler, um * 0.014);
    } else if (e is KeyDownEvent) {
      _blaettern(um);
    }
    return true;
  }

  // --- Rätsel -------------------------------------------------------------------------------

  void _vergleiche() {
    _halt();
    Haptics.medium();
    Klang.instanz.spiele('schalter', laut: 0.8);
    _spiel.beginneVergleich();
    melde(null);
    setState(_baue);
    _spiele(_anruf);
  }

  void _lege() {
    final s = _spiel, id = s.wahl, l = L.of(context);
    if (id == null) return;
    _halt();
    if (s.lege()) {
      Haptics.medium();
      Klang.instanz.spiele('stempel', laut: 0.8);
      zeigeEffekt(_pult!.schirm.center, funkeln: true);
    } else {
      Haptics.light();
      Klang.instanz.spiele('stiftfall', laut: 0.7);
      final warum = s.warum(id);
      melde(warum.isEmpty ? l.handgriff_stimme_falsch : warum);
    }
    setState(() {});
  }

  void _tipp() {
    _spiel.tipp();
    final l = L.of(context);
    if (_spiel.tippRegler case final r?) {
      setState(() => _regler = r);
      melde(r == Regler.tempo ? l.handgriff_stimme_tipp_tempo : l.handgriff_stimme_tipp_regler);
    } else {
      melde(l.handgriff_stimme_tipp_weg);
    }
    lebe();
  }

  /// Das Stimmbild von [wer] zu [text], einmal gezeichnet. 2,4 Sekunden breit;
  /// dieselbe Person geht am Rand eines anderen Bilds nahtlos weiter.
  ui.Image _stimmbild(String wer, String text) => _bilder['$wer|$text'] ??= rastere(const Size(480, 200), (c) {
        final b = Stimmbild(wer, lage: stimmlage(_kapitel, wer)), w = _wellen[text] ??= Satzwelle(text);
        const hoch = 3400.0, breit = 2.4, spalten = 160;
        c.drawRect(const Rect.fromLTWH(0, 0, 480, 200), Paint()..color = const Color(0xFF06140F));
        final p = Paint()..strokeCap = StrokeCap.butt;
        for (var i = 0; i < spalten; i++) {
          final t = i / spalten * breit, laut = 0.2 + 0.8 * w.bei(0.02 + 0.96 * i / spalten), f0 = b.ton(t), f1 = b.ton(t + breit / spalten), x = i * 480 / spalten;
          for (var k = 1; k * f0 < hoch; k++) {
            final h = b.hell(k * f0, t, laut).clamp(0.0, 1.0);
            if (h < 0.04) continue;
            p
              ..strokeWidth = math.min(3.4, f0 / hoch * 200 * 0.55)
              ..color = Color.lerp(Color.lerp(const Color(0xFF0E5A46), const Color(0xFF6BE3A0), (h * 1.6).clamp(0, 1)), const Color(0xFFFFF3B8), ((h - 0.55) * 2.2).clamp(0, 1))!.withValues(alpha: (0.25 + h).clamp(0, 1));
            c.drawLine(Offset(x, 200 * (1 - k * f0 / hoch)), Offset(x + 480 / spalten + 0.4, 200 * (1 - k * f1 / hoch)), p);
          }
        }
      });

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), notizen = widget.szene.worte('notizen'), s = _spiel;
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) => HandgriffRahmen(
        titel: widget.szene.text('titel'),
        auftrag: s.vergleich ? widget.szene.text('frage', l.handgriff_stimme_frage) : widget.szene.text('auftrag'),
        onZurueck: widget.onZurueck,
        onTipp: s.geschafft || !s.vergleich && s.klar ? null : _tipp,
        onTaste: _tastatur,
        tasten: [HandgriffTaste(l.handgriff_tasten_drehen), HandgriffTaste.druck(l.handgriff_tasten_hoeren)],
        onBlaettern: _blaettern,
        meldung: meldung ?? (s.vergleich ? (s.wahl == null && !s.geschafft ? l.handgriff_stimme_vergleich : null) : (_begonnen ? null : l.handgriff_stimme_hilfe)),
        werkzeuge: [if (notizen.isNotEmpty) HandgriffWerkzeug(l.handgriff_notizen, Icons.sticky_note_2_outlined, gewaehlt: false, onTap: () => setState(() => _notizen = true))],
        fertig: s.geschafft
            ? null
            : !s.vergleich
                ? (s.klar ? HandgriffFertig(l.handgriff_stimme_weiter, _vergleiche, schluessel: const Key('stimme-weiter')) : null)
                : (s.wahl != null ? HandgriffFertig(l.handgriff_stimme_wahl, _lege, schluessel: const Key('stimme-wahl')) : null),
        auflage: _notizen
            ? HandgriffAuflage(titel: l.handgriff_notizen, zettel: notizen, knopf: l.handgriff_weiter, onKnopf: () => setState(() => _notizen = false))
            : s.geschafft
                ? HandgriffAuflage(titel: l.handgriff_geschafft, text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis))
                : null,
        szene: spielflaeche(flaechenKey: const Key('stimme-flaeche'), cursor: SystemMouseCursors.click, onRad: (d) => s.vergleich ? _blaettern(d > 0 ? 1 : -1) : _drehe(_regler, d > 0 ? -0.02 : 0.02), maler: () => _Maler(this)),
      ),
    );
  }
}

/// Das Messgerät ohne alles, was sich bewegt, in einem der beiden Zustände.
class _Pult {
  _Pult(this.szene, this.spiel, this.flaeche, this.frei, this.pixel, double u, double dichte, this.l) {
    final hoch = frei.height > frei.width, h = frei.height - (hoch ? 6 : 5);
    final innen = Rect.fromLTWH(frei.left + 2, frei.top + 1, frei.width - 4, h);
    zettel = null;
    if (!spiel.vergleich) {
      final n = spiel.regler.length;
      final Rect feld;
      if (hoch) {
        schirm = Rect.fromLTWH(innen.left + 1, innen.top + 1, innen.width - 2, h * 0.36);
        zettel = Rect.fromLTRB(innen.left + 1, schirm.bottom + 3, innen.right - 1, innen.top + h * 0.6);
        feld = Rect.fromLTRB(innen.left, zettel!.bottom + 2, innen.right, innen.bottom);
        r = math.min(feld.width / n * 0.33, feld.height * 0.27);
        taste = Rect.fromCenter(center: Offset(feld.center.dx, feld.bottom - feld.height * 0.13), width: 20, height: feld.height * 0.17);
        knoepfe = {for (final (i, k) in spiel.regler.indexed) k: Offset(feld.left + feld.width * (i + 0.5) / n, feld.top + feld.height * 0.41)};
      } else {
        final mitte = innen.left + innen.width * 0.56;
        schirm = Rect.fromLTRB(innen.left + 1, innen.top + 1, mitte, innen.top + h * 0.52);
        zettel = Rect.fromLTRB(mitte + 3.5, innen.top + 1, innen.right - 1, schirm.bottom);
        feld = Rect.fromLTRB(innen.left, schirm.bottom + 1.5, innen.right, innen.bottom);
        r = math.min(feld.width / (n + 1) * 0.3, feld.height * 0.235);
        taste = Rect.fromCenter(center: Offset(feld.right - feld.width / (n + 1) * 0.5, feld.center.dy), width: feld.width / (n + 1) * 0.62, height: feld.height * 0.34);
        knoepfe = {for (final (i, k) in spiel.regler.indexed) k: Offset(feld.left + feld.width * (i + 0.5) / (n + 1), feld.top + feld.height * 0.46)};
      }
      reihen = const [];
    } else {
      final n = spiel.personen.length + (szene.ja('keine', spiel.personen.every((p) => p.id != spiel.loesung)) ? 1 : 0);
      final Rect feld;
      if (hoch) {
        schirm = Rect.fromLTWH(innen.left + 1, innen.top + 1, innen.width - 2, h * 0.34);
        feld = Rect.fromLTRB(innen.left, schirm.bottom + 2.4, innen.right, innen.bottom);
      } else {
        final mitte = innen.left + innen.width * 0.52;
        schirm = Rect.fromLTRB(innen.left + 1, innen.top + 1, mitte, innen.bottom - 1);
        feld = Rect.fromLTRB(mitte + 3, innen.top, innen.right, innen.bottom);
      }
      final j = math.min(feld.height / n, 15.0);
      reihen = [for (var i = 0; i < n; i++) Rect.fromLTWH(feld.left + 0.8, feld.top + (feld.height - j * n) / 2 + j * i + 0.7, feld.width - 1.6, j - 1.4)];
      knoepfe = const {};
      taste = Rect.zero;
      r = 1;
    }
    bild = rastere(pixel * dichte, (c) {
      c.scale(u * dichte);
      _male(c, u);
    });
  }

  /// So weit dreht sich ein Knopf insgesamt.
  static const weite = math.pi * 1.5;

  final Map<String, Object?> szene;
  final StimmprobeSpiel spiel;
  final Size flaeche, pixel;
  final Rect frei;
  final L l;
  late final Rect schirm, taste;
  Rect? zettel;
  late final double r;
  late final Map<Regler, Offset> knoepfe;
  late final List<Rect> reihen;
  late final ui.Image bild;

  /// Etikett an der Stimme mit der Nummer [i]: links auf der Reihe.
  Rect etikett(int i) => Rect.fromLTWH(reihen[i].left, reihen[i].top, reihen[i].width * 0.38, reihen[i].height);
  Rect streifen(int i) => Rect.fromLTRB(reihen[i].left + reihen[i].width * 0.4, reihen[i].top + 0.5, reihen[i].right - 0.5, reihen[i].bottom - 0.5);

  void _male(Canvas c, double u) {
    final f = Offset.zero & flaeche, farbe = farbeAus(szene.text('farbe')) ?? const Color(0xFF7E8A84);
    Untergrund(c, flaeche, 41, farbe: farbeAus(szene.text('grundfarbe'))).male(szene.text('grund', 'schreibtisch'));
    final s = Stift(c, 17), kasten = Rect.fromLTRB(frei.left - 0.6, frei.top - 1.6, frei.right + 0.6, frei.bottom - 2.4);
    maleHolz(s, Path()..addRRect(RRect.fromRectAndRadius(kasten, const Radius.circular(2))), const Color(0xFF4A2E20));
    final platte = kasten.deflate(1.3);
    maleBlech(s, Path()..addRRect(RRect.fromRectAndRadius(platte, const Radius.circular(1.1))), farbe);
    for (final o in [platte.topLeft + const Offset(1.2, 1.2), platte.topRight + const Offset(-1.2, 1.2), platte.bottomLeft + const Offset(1.2, -1.2), platte.bottomRight + const Offset(-1.2, -1.2)]) {
      maleSchraube(s, o, 0.6);
    }
    for (final MapEntry(key: k, value: m) in knoepfe.entries) {
      for (var i = 0; i <= 20; i++) {
        final d = Offset.fromDirection(-math.pi / 2 - weite / 2 + weite * i / 20), lang = i % 5 == 0;
        s.strich(m + d * r * 1.16, m + d * r * (lang ? 1.36 : 1.27), const Color(0xE6F6F1E2), lang ? 0.3 : 0.18);
      }
      maleKnauf(s, m, r);
      final name = switch (k) { Regler.tempo => l.handgriff_stimme_tempo, Regler.rauschen => l.handgriff_stimme_rauschen, Regler.brummen => l.handgriff_stimme_brummen };
      final o = m + Offset(0, r * 1.5 + 0.8), gross = math.max(2.0, 12.5 / u);
      final schild = Rect.fromCenter(center: o, width: math.max(r * 2, name.length * gross * 0.62 + 2), height: gross * 1.7);
      s.metall(Path()..addRRect(RRect.fromRectAndRadius(schild, const Radius.circular(0.4))), const Color(0xFF26282A), h: 0.15);
      maleText(c, name, o, gross, kreide);
    }
    if (zettel case final z?) s.papier(Path()..addRect(z), const Color(0xFFEFE4CB), h: 0.6, fasern: 140);
    c.drawRect(f, Paint()..shader = ui.Gradient.radial(Offset(f.center.dx, frei.top + frei.height * 0.3), f.longestSide * 0.72, const [Color(0x14FFD9A0), Color(0x1A000000), Color(0xB3000000)], const [0, 0.5, 1]));
  }

  void dispose() => bild.dispose();
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _StimmprobeState z;

  static const _gruen = Color(0xFF7DFFB2);

  @override
  void paint(Canvas c, Size size) {
    final b = z._pult!, s = z._spiel;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(b.bild, Offset.zero & Size(b.bild.width.toDouble(), b.bild.height.toDouble()), Offset.zero & z.flaeche, Paint()..filterQuality = FilterQuality.medium);
    if (s.vergleich) {
      _vergleich(c, b, s);
    } else {
      maleSchirm(c, b.schirm, (c) => _wellen(c, b.schirm, s));
      _knoepfe(c, b, s);
      _mitschrieb(c, b.zettel!, s);
      final an = z._laeuft != null;
      maleGeraetetaste(c, b.taste, gedrueckt: an, zeichen: an ? zeichenPause : zeichenSpielen);
    }
    maleEffekte(c, z.effekte, z.zeit.value);
    c.restore();
  }

  /// Oben die Stimme, halb verschüttet. Unten zwei Wellen: das Brummen des
  /// Stromnetzes und das Brummen auf dem Band. Stimmt das Tempo, liegen sie aufeinander.
  void _wellen(Canvas c, Rect r, StimmprobeSpiel s) {
    final t = z.zeit.value, klang = z._laeuft != null, rausch = s.daneben(Regler.rauschen), brumm = s.daneben(Regler.brummen);
    final mitte = r.top + r.height * 0.33, hub = r.height * 0.24, text = s.anruf.text('text'), dauer = z._dauer(_anruf), welle = z._wellen[text] ??= Satzwelle(text);
    const n = 260, fenster = 3.2;
    final p = Path();
    for (var i = 0; i <= n; i++) {
      final x = i / n, wo = z._stelle + (x - 0.5) * fenster * s.tempo;
      final traeger = math.sin(wo * 61) * 0.65 + math.sin(wo * 113 + 1) * 0.35;
      final zisch = math.sin(i * 12.9898 + (t * 24).floor() * 78.233) * 43758.5453;
      final y = (klang ? welle.bei(wo / dauer) * traeger * (1 - 0.35 * rausch) : 0) + rausch * 0.75 * ((zisch - zisch.floor()) * 2 - 1) + brumm * 0.7 * math.sin(x * 34 + t * 9 * s.tempo);
      final o = Offset(r.left + r.width * x, mitte - hub * y.clamp(-1.25, 1.25));
      i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
    }
    leuchtspur(c, p, _gruen, breite: 0.26);
    c.drawLine(Offset(r.left, r.top + r.height * 0.64), Offset(r.right, r.top + r.height * 0.64), Paint()..strokeWidth = 0.2..color = const Color(0x669CFFC8));
    final sitzt = s.sitzt(Regler.tempo), tief = r.top + r.height * 0.82, h = r.height * 0.11;
    Path sinus(double dichte, double phase) {
      final p = Path();
      for (var i = 0; i <= 160; i++) {
        final x = i / 160, o = Offset(r.left + r.width * x, tief - h * math.sin((x - 0.5) * 2 * math.pi * 5 * dichte + phase));
        i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
      }
      return p;
    }

    leuchtspur(c, sinus(1, 0), const Color(0xFFFFC95E), breite: 0.3);
    leuchtspur(c, sinus(s.tempo, sitzt ? 0 : z._netz * 9), sitzt ? _gruen : const Color(0xFF6FD8FF), breite: 0.3);
  }

  void _knoepfe(Canvas c, _Pult b, StimmprobeSpiel s) {
    for (final MapEntry(key: k, value: m) in b.knoepfe.entries) {
      final an = s.sitzt(k), u = s.stellung[k]!;
      if (k == z._regler) c.drawCircle(m, b.r * 1.1, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.45..color = gold);
      if (s.tippRegler == k) {
        maleTippRing(c, m, z.zeit.value, r: b.r * 1.7);
        final d = Offset.fromDirection(-math.pi / 2 - _Pult.weite / 2 + _Pult.weite * s.ziel[k]!);
        c.drawCircle(m + d * b.r * 1.3, 0.8, Paint()..color = gold);
      }
      maleZeigerstrich(c, m, b.r, (u - 0.5) * _Pult.weite);
      final o = m - Offset(0, b.r * 1.62);
      c
        ..drawCircle(o, 1.25, Paint()..color = const Color(0xFF17181A))
        ..drawCircle(o, 0.95, Paint()..shader = ui.Gradient.radial(o - const Offset(0.3, 0.3), 1.2, an ? const [Color(0xFFE9FFF0), Color(0xFF3BE27E)] : const [Color(0xFF9A4038), Color(0xFF4A1512)]));
      if (an) c.drawCircle(o, 3.2, Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.radial(o, 3.2, const [Color(0x803BE27E), Color(0x003BE27E)]));
    }
  }

  /// Der Mitschrieb: Was man noch nicht versteht, bleibt ein Strich.
  void _mitschrieb(Canvas c, Rect r, StimmprobeSpiel s) {
    final worte = s.anruf.text('text').split(' '), klar = s.klar ? 1.0 : s.deutlich * 0.92;
    final zeile = [for (final (i, w) in worte.indexed) (i * 0.618 + 0.31) % 1 < klar * klar ? w : w.replaceAll(RegExp(r'[^\s.,?!…]'), '–')].join(' ');
    c
      ..save()
      ..clipRect(r);
    final gross = math.min(r.height * 0.2, 17 / z.einheit), name = s.anruf.text('name');
    var y = r.top + 1.6;
    if (name.isNotEmpty) y += maleText(c, name.toUpperCase(), Offset(r.left + 2, y), gross * 0.66, const Color(0xFF9A3B22), mittig: false, dick: FontWeight.w700).height + 0.3;
    maleText(c, zeile, Offset(r.left + 2, y), gross, const Color(0xFF2E241B), breite: r.width - 4, mittig: false, schrift: MSchriftFamilie.maschine, dick: FontWeight.w400);
    c.restore();
  }

  void _vergleich(Canvas c, _Pult b, StimmprobeSpiel s) {
    final wahl = s.wahl == null || s.wahl!.isEmpty ? null : s.personen.firstWhere((p) => p.id == s.wahl);
    final anruf = z._stimmbild(s.anruf.text('wer'), s.anruf.text('text')), glatt = Paint()..filterQuality = FilterQuality.medium;
    // Der große Schirm: links der Anruf, rechts die gewählte Stimme. Ist es dieselbe, laufen die Linien über die Naht.
    maleSchirm(c, b.schirm, (c) {
      final r = b.schirm, m = r.center.dx;
      c.drawImageRect(anruf, Rect.fromLTWH(0, 0, wahl == null ? 480 : 240, 200), wahl == null ? r : Rect.fromLTRB(r.left, r.top, m, r.bottom), glatt);
      if (wahl != null) {
        c
          ..drawImageRect(z._stimmbild(wahl.id, wahl.text), const Rect.fromLTWH(240, 0, 240, 200), Rect.fromLTRB(m, r.top, r.right, r.bottom), glatt)
          ..drawLine(Offset(m, r.top), Offset(m, r.bottom), Paint()..strokeWidth = 0.35..color = gold);
      }
      final gross = math.max(1.9, 12 / z.einheit);
      _schild(c, z._pult!.l.handgriff_stimme_anruf, Offset(r.left + 1.2, r.top + 1.2), gross, z._laeuft == _anruf);
      if (wahl != null) _schild(c, wahl.name, Offset(m + 1.2, r.top + 1.2), gross, z._laeuft == wahl.id);
      _strich(c, r, _anruf, wahl == null ? 0 : null);
    });
    for (var i = 0; i < b.reihen.length; i++) {
      final p = i < s.personen.length ? s.personen[i] : null, id = p?.id ?? '', weg = s.ausgeschieden.contains(id), an = s.wahl == id, r = b.reihen[i], e = b.etikett(i);
      final rr = RRect.fromRectAndRadius(r, const Radius.circular(0.8));
      c
        ..drawRRect(rr.shift(const Offset(0.4, 0.6)), Paint()..color = const Color(0x66000000))
        ..drawRRect(rr, Paint()..color = const Color(0xFF1C1D1F));
      final papier = p == null ? r : e;
      c.drawRRect(RRect.fromRectAndRadius(papier.deflate(0.5), const Radius.circular(0.5)), Paint()..color = an ? const Color(0xFFFFEBBB) : const Color(0xFFE9DDC1));
      final gross = math.min(r.height * 0.34, 16 / z.einheit);
      maleText(c, p?.name ?? b.l.handgriff_stimme_keine, papier.center, gross, const Color(0xFF2A2018), breite: papier.width - 2, zeilen: 2, zeile: 1.1);
      if (p != null) {
        final st = b.streifen(i);
        c
          ..save()
          ..clipRRect(RRect.fromRectAndRadius(st, const Radius.circular(0.5)))
          ..drawImageRect(z._stimmbild(p.id, p.text), const Rect.fromLTWH(0, 0, 480, 200), st, glatt);
        _strich(c, st, p.id, 0);
        c.restore();
        if (z._laeuft != p.id && !weg) {
          c.drawCircle(st.center, 2, Paint()..color = const Color(0x99000000));
          zeichenSpielen(c, st.center + const Offset(0.1, 0), 0.8, Paint()..color = kreide);
        }
      }
      if (weg) {
        c
          ..drawRRect(rr, Paint()..color = const Color(0xB3141416))
          ..drawLine(r.centerLeft + const Offset(1.5, 0), e.centerRight - const Offset(1, 0), Paint()..strokeWidth = 0.5..strokeCap = StrokeCap.round..color = const Color(0xFFC8372D));
      }
      if (an) c.drawRRect(rr.inflate(0.3), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.55..color = gold);
    }
  }

  /// Der Lichtstrich läuft mit der Aufnahme.
  void _strich(Canvas c, Rect r, String wer, double? ab) {
    if (z._laeuft != wer || ab == null) return;
    final x = r.left + r.width * (z._stelle / z._dauer(wer)).clamp(0.0, 1.0);
    c.drawLine(Offset(x, r.top), Offset(x, r.bottom), Paint()..strokeWidth = 0.35..color = const Color(0xFFFFFFFF));
  }

  void _schild(Canvas c, String t, Offset o, double gross, bool klingt) {
    final w = t.length * gross * 0.58 + 2.4;
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(o.dx, o.dy, w, gross * 1.7), const Radius.circular(0.5)), Paint()..color = klingt ? gold : const Color(0xD9101814));
    maleText(c, t, Offset(o.dx + w / 2, o.dy + gross * 0.85), gross, klingt ? const Color(0xFF2A2018) : kreide);
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
