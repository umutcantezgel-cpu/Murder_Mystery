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
import 'handgriff.dart';
import 'rahmen.dart';
import 'tonband_spiel.dart';
import 'zustand.dart';

enum _Lauf { steht, spielt, vor, zurueck, hand }

/// Ein Tonband abhören: den Schnitt finden und den fehlenden Schnipsel einsetzen.
class Tonband extends StatefulWidget {
  const Tonband({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.stimme});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  /// Die Stimmen des Kapitels. Ohne sie lädt die Szene, was `kapitel` nennt.
  final Kapitelstimme? stimme;

  @override
  State<Tonband> createState() => _TonbandState();
}

class _TonbandState extends HandgriffZustand<Tonband> {
  Kapitelstimme? _stimme;
  TonbandSpiel? _spiel;
  _Geraetebild? _bild;
  Offset _zeiger = Offset.zero;
  _Lauf _lauf = _Lauf.steht;
  bool _langsam = false, _notizen = false, _begonnen = false;
  double _tempo = 0, _dreh = 0, _griff = 0, _griffAb = 0;
  int _taste = -1;
  (int, bool)? _spricht;

  /// Bis hierher läuft die Probe eines Schnipsels.
  double? _bis;

  final _wellen = <String, Satzwelle>{};

  @override
  void initState() {
    super.initState();
    Klang.instanz.musikWeichen(0.12, const Duration(milliseconds: 900));
    unawaited(_lade());
  }

  Future<void> _lade() async {
    final s = widget.stimme ?? await Kapitelstimme.laden(widget.szene.text('kapitel', 'ohne'));
    if (!mounted) return widget.stimme == null ? s.dispose() : null;
    setState(() {
      _stimme = s;
      _spiel = TonbandSpiel(widget.szene, dauer: s.dauer);
    });
  }

  @override
  void dispose() {
    _ton(0);
    _stimme?.stopp();
    Klang.instanz
      ..aufnahmeTempo(1)
      ..musikWeichen(1, const Duration(milliseconds: 1500));
    if (widget.stimme == null) _stimme?.dispose();
    _bild?.dispose();
    _spiel?.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_bild?.pixel == pixel) return;
    _bild?.dispose();
    _bild = _Geraetebild(widget.szene, flaeche, frei, pixel, einheit, math.min(dichte, 2));
    _zeiger = _bild!.streifen.center;
  }

  // --- Laufwerk -------------------------------------------------------------------

  double get _soll => switch (_lauf) {
        _Lauf.spielt => _langsam ? 0.5 : 1,
        _Lauf.vor => 9,
        _Lauf.zurueck => -9,
        _ => 0,
      };

  /// Rauschen und Motor zum Tempo des Bands.
  void _ton(double tempo) {
    final spult = tempo.abs() > 1.6;
    Klang.instanz.dauertoene({
      if (tempo > 0.05 && !spult) ...{
        'quelle_band': (laut: 1, tonhoehe: math.max(0.4, tempo)),
        'quelle_brummen': (laut: 0.4, tonhoehe: math.max(0.4, tempo)),
      },
      if (spult) 'quelle_umspulen': (laut: math.min(1, tempo.abs() / 6), tonhoehe: 0.55 + tempo.abs() / 14),
    });
  }

  @override
  bool schritt(double dt) {
    final s = _spiel;
    if (s == null) return false;
    final alt = _tempo;
    _tempo += (_soll - _tempo) * (1 - math.exp(-dt * (_soll.abs() > 1.6 ? 5 : 16)));
    if ((_tempo - _soll).abs() < 0.01) _tempo = _soll;
    if (_tempo != alt) _ton(_tempo);
    if (_tempo != 0) _fahre(_tempo * dt);
    return _tempo != 0 || _soll != 0 || gedrueckt;
  }

  /// Bewegt das Band um [um] Sekunden und lässt hören, was dabei vorbeikommt.
  void _fahre(double um) {
    final s = _spiel!, von = s.stelle, nach = (von + um).clamp(0.0, s.laenge);
    _dreh += nach - von;
    s.setze(nach);
    final hoert = _lauf == _Lauf.spielt;
    if (hoert || _lauf == _Lauf.hand) {
      for (final (_, tick) in s.schlaege(math.min(von, nach), math.max(von, nach))) {
        Klang.instanz.spiele('ticken', laut: hoert ? 0.95 : 0.6, tonhoehe: (tick ? 1.06 : 0.92) * (_langsam ? 0.5 : 1), streuung: 0);
      }
      for (final t in s.stoerungen) {
        if (t >= math.min(von, nach) && t < math.max(von, nach)) Klang.instanz.spiele('bandstopp', laut: 0.35, tonhoehe: 1.5);
      }
    }
    if (hoert) _folge();
    if (_bis case final bis? when nach >= bis) {
      _bis = null;
      _halt();
      if (s.phase == BandPhase.ganz) _zuEnde();
    } else if (nach >= s.laenge && um > 0) {
      _halt();
      if (s.phase == BandPhase.ganz) _zuEnde();
    }
  }

  /// Lässt den Satz erklingen, der gerade über den Tonkopf läuft.
  void _folge() {
    final s = _spiel!;
    final (nr, t) = s.hier;
    final b = s.band[nr], im = t >= b.vor && t < b.vor + b.dauer;
    if (_spricht == (nr, im)) return;
    _spricht = (nr, im);
    if (!im) return;
    Klang.instanz.aufnahmeTempo(_langsam ? 0.5 : 1);
    unawaited(_stimme!.sprich(b.wer, b.text, ab: Duration(milliseconds: ((t - b.vor) * 1000).round())));
  }

  void _starte(_Lauf l) {
    final s = _spiel;
    if (s == null || s.phase == BandPhase.fertig) return;
    if (l == _Lauf.spielt && s.stelle >= s.laenge - 0.05) s.setze(0);
    if (l != _Lauf.spielt) {
      _stimme?.stopp();
      _spricht = null;
      _bis = null;
    }
    if (l == _Lauf.spielt || _lauf == _Lauf.steht) {
      Klang.instanz.spiele('bandtaste', laut: 0.7);
      Haptics.selection();
    }
    setState(() {
      _lauf = l;
      _begonnen = true;
    });
    lebe();
  }

  void _halt() {
    if (_lauf == _Lauf.steht) return;
    if (_lauf != _Lauf.hand) Klang.instanz.spiele('bandstopp', laut: 0.6);
    _stimme?.stopp();
    _spricht = null;
    setState(() => _lauf = _Lauf.steht);
    lebe();
  }

  void _wechsle() {
    _bis = null;
    _lauf == _Lauf.spielt ? _halt() : _starte(_Lauf.spielt);
  }

  void _bremse() {
    setState(() => _langsam = !_langsam);
    Klang.instanz.aufnahmeTempo(_langsam ? 0.5 : 1);
    lebe();
  }

  // --- Finger, Maus, Tasten ---------------------------------------------------------

  @override
  void druecke(Offset p) {
    final b = _bild!;
    _zeiger = p;
    _taste = b.tasten.indexWhere((r) => r.inflate(1).contains(p));
    if (_taste == 0) _starte(_Lauf.zurueck);
    if (_taste == 1) _wechsle();
    if (_taste == 2) _starte(_Lauf.vor);
    if (_taste < 0 && _spiel != null && (b.streifen.inflate(3).contains(p) || b.spulen.any((m) => (p - m).distance < b.r))) {
      if (_lauf != _Lauf.steht) _halt();
      _starte(_Lauf.hand);
      _griff = p.dx;
      _griffAb = _spiel!.stelle;
    }
    lebe();
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    if (_lauf != _Lauf.hand || !gedrueckt) return;
    final ziel = _griffAb - (p.dx - _griff) / _bild!.jeSekunde;
    _fahre(ziel - _spiel!.stelle);
    lebe();
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    if (_taste == 0 || _taste == 2 || _lauf == _Lauf.hand) _halt();
    setState(() => _taste = -1);
  }

  @override
  void verwerfe() => lasse(_zeiger, kurz: false);

  /// Links und rechts spulen, Enter spielt und hält an.
  bool _tastatur(KeyEvent e) {
    final k = e.logicalKey;
    final l = k == LogicalKeyboardKey.arrowRight || k == LogicalKeyboardKey.arrowDown ? _Lauf.vor : (k == LogicalKeyboardKey.arrowLeft || k == LogicalKeyboardKey.arrowUp ? _Lauf.zurueck : null);
    if (l != null) {
      if (e is KeyDownEvent) _starte(l);
      if (e is KeyUpEvent && _lauf == l) _halt();
      return true;
    }
    if (handgriffDruck.contains(k)) {
      if (e is KeyDownEvent) _wechsle();
      return true;
    }
    return false;
  }

  /// Ein Satz vor oder zurück.
  void _blaettern(int um) {
    final s = _spiel;
    if (s == null) return;
    if (s.phase == BandPhase.einsetzen) {
      final i = s.probe == null ? (um > 0 ? 0 : s.schnipsel.length - 1) : (s.schnipsel.indexOf(s.probe!) + um) % s.schnipsel.length;
      return _lege(s.schnipsel[i]);
    }
    final weiter = _lauf == _Lauf.spielt;
    if (weiter) _halt();
    final (nr, t) = s.hier;
    s.setze(s.beginn((um > 0 ? nr + 1 : (t > 1.2 ? nr : nr - 1)).clamp(0, s.band.length - 1)) + 0.02);
    if (weiter) _starte(_Lauf.spielt);
    lebe();
  }

  // --- Rätsel -------------------------------------------------------------------------

  void _markiere() {
    final s = _spiel!, l = L.of(context);
    setState(() => _begonnen = true);
    if (!s.markiere()) {
      Haptics.light();
      Klang.instanz.spiele('tippen', varianten: 3, laut: 0.7, tonhoehe: 0.6);
      melde(l.handgriff_band_nichts);
      return;
    }
    _halt();
    Haptics.medium();
    Klang.instanz.spiele('folie', laut: 0.8);
    zeigeEffekt(_bild!.streifen.center, funkeln: true);
    if (s.phase == BandPhase.fertig) {
      _zuEnde();
    } else {
      melde(s.phase == BandPhase.einsetzen ? null : l.handgriff_band_gefunden);
    }
  }

  void _lege(int k) {
    final s = _spiel!;
    _halt();
    Klang.instanz.spiele('rasten', laut: 0.5);
    s.lege(k);
    melde(null);
    _starte(_Lauf.spielt);
    final nr = s.schnitte[s.offen];
    _bis = s.beginn(nr) + s.band[nr].laenge + 2.2;
  }

  void _klebe() {
    final s = _spiel!, k = s.probe, l = L.of(context);
    if (k == null) return;
    _halt();
    if (!s.klebe()) {
      Haptics.light();
      Klang.instanz.spiele('stiftfall', laut: 0.7);
      final warum = s.warum(k);
      melde(warum.isEmpty ? l.handgriff_band_falsch : warum);
      return;
    }
    Haptics.medium();
    Klang.instanz.spiele('folie', laut: 0.8);
    zeigeEffekt(_bild!.streifen.center, funkeln: true);
    if (s.phase == BandPhase.ganz) {
      melde(l.handgriff_band_ganz);
      _starte(_Lauf.spielt);
      final nr = s.hier.$1;
      _bis = s.beginn(math.min(nr + 3, s.band.length)) - 0.2;
    }
  }

  void _zuEnde() {
    _spiel!.hoerZuEnde();
    setState(() {});
  }

  void _tipp() {
    final s = _spiel!, l = L.of(context);
    setState(() => _begonnen = true);
    if (s.phase == BandPhase.einsetzen) {
      s.tipps++;
      _lege(s.loesung[s.offen]!);
      melde(l.handgriff_band_tipp_teil);
      return;
    }
    _halt();
    s.tipp();
    s.setze(s.tippFeld!.$1);
    melde(l.handgriff_band_tipp);
    lebe();
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), notizen = widget.szene.worte('notizen'), s = _spiel;
    return HandgriffRahmen(
        titel: widget.szene.text('titel'),
        auftrag: widget.szene.text('auftrag'),
        stand: s == null || s.schnitte.length < 2 ? null : l.handgriff_stand(s.gefunden.length, s.schnitte.length),
        onZurueck: widget.onZurueck,
        onTipp: s != null && s.phase.index < BandPhase.ganz.index ? _tipp : null,
        onTaste: _tastatur,
        tasten: [HandgriffTaste(l.handgriff_tasten_spulen), HandgriffTaste.druck(l.handgriff_tasten_hoeren)],
        onBlaettern: _blaettern,
        meldung: meldung ?? (s?.phase == BandPhase.einsetzen ? l.handgriff_band_schnipsel : (_begonnen ? null : l.handgriff_band_hilfe)),
        leiste: s?.phase == BandPhase.einsetzen ? _Schnipselleiste(s!, _lege) : null,
        werkzeuge: [
          HandgriffWerkzeug(l.handgriff_band_langsam, Icons.slow_motion_video_rounded, gewaehlt: _langsam, onTap: _bremse),
          if (notizen.isNotEmpty) HandgriffWerkzeug(l.handgriff_notizen, Icons.sticky_note_2_outlined, gewaehlt: false, onTap: () => setState(() => _notizen = true)),
        ],
        fertig: switch (s?.phase) {
          BandPhase.suchen => HandgriffFertig(l.handgriff_band_schnitt, _markiere, schluessel: const Key('band-schnitt')),
          BandPhase.einsetzen when s!.probe != null => HandgriffFertig(l.handgriff_band_kleben, _klebe, schluessel: const Key('band-kleben')),
          BandPhase.ganz => HandgriffFertig(l.handgriff_weiter, () {
              _halt();
              _zuEnde();
            }, schluessel: const Key('band-weiter')),
          _ => null,
        },
        auflage: _notizen
            ? HandgriffAuflage(titel: l.handgriff_notizen, zettel: notizen, knopf: l.handgriff_weiter, onKnopf: () => setState(() => _notizen = false))
            : s?.phase == BandPhase.fertig
                ? HandgriffAuflage(titel: l.handgriff_geschafft, text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s!.ergebnis))
                : null,
        szene: spielflaeche(flaechenKey: const Key('band-flaeche'), cursor: SystemMouseCursors.grab, onRad: (d) => _blaettern(d > 0 ? 1 : -1), maler: () => _BandMaler(this)),
    );
  }
}

/// Die Schnipsel vom Boden: kurze Bänder mit Klebezettel.
class _Schnipselleiste extends StatelessWidget {
  const _Schnipselleiste(this.spiel, this.onWahl);

  final TonbandSpiel spiel;
  final ValueChanged<int> onWahl;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), schrift = MSchrift.von(context);
    return ListenableBuilder(
      listenable: spiel,
      builder: (context, _) => Padding(
        padding: const EdgeInsets.fromLTRB(MMass.s16, 0, MMass.s16, MMass.s8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final (i, k) in spiel.schnipsel.indexed)
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: MMass.s4),
                  child: Semantics(
                    button: true,
                    selected: spiel.probe == k,
                    label: String.fromCharCode(65 + i),
                    excludeSemantics: true,
                    child: GestureDetector(
                      key: Key('schnipsel-$k'),
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onWahl(k),
                      child: AnimatedContainer(
                        duration: MBewegung.schnell(context),
                        constraints: const BoxConstraints(maxWidth: 150),
                        height: 52,
                        transform: Matrix4.translationValues(0, spiel.probe == k ? -6 : 0, 0),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF6E4630), Color(0xFF3B2318), Color(0xFF55331F)]),
                          border: Border.all(color: spiel.probe == k ? f.akzentHell : const Color(0x66000000), width: spiel.probe == k ? 2 : 1),
                          boxShadow: const [BoxShadow(color: Color(0x99000000), blurRadius: 8, offset: Offset(2, 5))],
                        ),
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: MMass.s12, vertical: 3),
                            color: const Color(0xFFF1E7CE),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(spiel.probe == k ? Icons.volume_up_rounded : Icons.play_arrow_rounded, size: 18, color: const Color(0xFF3A2A1C)),
                                const SizedBox(width: MMass.s4),
                                Text(String.fromCharCode(65 + i), style: schrift.text.copyWith(fontFamily: MSchriftFamilie.maschine, color: const Color(0xFF3A2A1C), height: 1.1)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Das Gerät ohne alles, was sich bewegt.
class _Geraetebild {
  _Geraetebild(this.szene, this.flaeche, this.frei, this.pixel, double u, double dichte) {
    final hoch = frei.height > frei.width;
    if (hoch) {
      // Unten braucht die Leiste mit den Schnipseln noch Platz.
      final h = frei.height - 9;
      r = math.min(frei.width * 0.225, h * 0.165);
      spulen = [Offset(frei.left + r + 2, frei.top + r + 3), Offset(frei.right - r - 2, frei.top + r + 3)];
      weg = spulen[0].dy + r + 4.5;
      streifen = Rect.fromLTWH(frei.left + 1.5, weg + 4.5, frei.width - 3, h * 0.17);
      zettel = Rect.fromLTRB(frei.left + 1.5, streifen.bottom + 2.6, frei.right - 1.5, frei.top + h * 0.83);
      final th = h * 0.115, tb = (frei.width - 3 - 3) / 3;
      tasten = [for (var i = 0; i < 3; i++) Rect.fromLTWH(frei.left + 1.5 + i * (tb + 1.5), frei.top + h * 0.86, tb, th)];
    } else {
      final h = frei.height - 5, mitte = frei.left + frei.width * 0.47;
      // Am quer gehaltenen Handy ist es knapp: Erst bekommen die Tasten ihre Höhe, dann die Spulen den Rest.
      final knapp = h < 40, th = knapp ? math.max(5.6, h * 0.2) : h * 0.2, luft = knapp ? 1.0 : 2.0;
      r = math.min(math.min(h * 0.33, (h - th - 7 - 2 * luft) / 2), (mitte - frei.left - 8) * 0.25);
      spulen = [Offset(frei.left + r + 3, frei.top + r + luft), Offset(mitte - r - 3, frei.top + r + luft)];
      weg = spulen[0].dy + r + 1 + luft;
      final tb = (mitte - frei.left - 6 - 3) / 3;
      tasten = [for (var i = 0; i < 3; i++) Rect.fromLTWH(frei.left + 3 + i * (tb + 1.5), frei.top + h - th - 1, tb, th)];
      streifen = Rect.fromLTRB(mitte + 3, frei.top + 3, frei.right - 2, frei.top + h * 0.46);
      zettel = Rect.fromLTRB(mitte + 3, streifen.bottom + 3, frei.right - 2, frei.top + h - 1);
    }
    jeSekunde = streifen.width / (hoch ? 6 : 7.5);
    kopf = Offset((spulen[0].dx + spulen[1].dx) / 2, weg);
    geraet = rastere(pixel * dichte, (c) {
      c.scale(u * dichte);
      _geraet(c, hoch);
    });
    spule = rastere(Size.square(r * 2.1 * u * dichte), (c) {
      c
        ..scale(u * dichte)
        ..translate(r * 1.05, r * 1.05);
      _spule(Stift(c, 9));
    });
  }

  final Map<String, Object?> szene;
  final Size flaeche, pixel;
  final Rect frei;
  late final double r, weg, jeSekunde;
  late final List<Offset> spulen;
  late final List<Rect> tasten;
  late final Rect streifen, zettel;
  late final Offset kopf;
  late final ui.Image geraet, spule;

  void _geraet(Canvas c, bool hoch) {
    final f = Offset.zero & flaeche, farbe = farbeAus(szene.text('farbe')) ?? const Color(0xFF8E9290);
    Untergrund(c, flaeche, 33, farbe: farbeAus(szene.text('grundfarbe'))).male(szene.text('grund', 'schreibtisch'));
    final s = Stift(c, 12);
    // Koffergerät: Holzkasten, darin die Platte.
    final kasten = Rect.fromLTRB(frei.left - 0.6, frei.top - 1.6, frei.right + 0.6, hoch ? tasten[0].bottom + 2.6 : frei.bottom - 2.6);
    maleHolz(s, Path()..addRRect(RRect.fromRectAndRadius(kasten, const Radius.circular(2.2))), const Color(0xFF6A3F22));
    final platte = kasten.deflate(1.4);
    maleBlech(s, Path()..addRRect(RRect.fromRectAndRadius(platte, const Radius.circular(1.2))), farbe);
    for (final o in [platte.topLeft + const Offset(1.7, 1.7), platte.topRight + const Offset(-1.7, 1.7), platte.bottomLeft + const Offset(1.7, -1.7), platte.bottomRight + const Offset(-1.7, -1.7)]) {
      maleSchraube(s, o);
    }
    // Teller unter den Spulen.
    for (final m in spulen) {
      s.kreis(m, r * 1.03, const Color(0x55000000));
      s.metall(kreisPfad(m, r * 0.98), ton(farbe, -0.45), h: 0, kante: 0.1);
    }
    // Tonkopf und Umlenkrollen.
    s.koerper(eckPfad(kopf + const Offset(0, 1.1), 11, 5, 1), const Color(0xFF2B2B2E), h: 0.8);
    s.metall(eckPfad(kopf + const Offset(0, 0.2), 3.4, 2.6, 0.5), const Color(0xFFC9CCD0), h: 0.2);
    for (final x in const [-3.9, 3.9]) {
      s.metall(kreisPfad(kopf + Offset(x, 0.2), 0.8), const Color(0xFFB8BCC0), h: 0.3);
    }
    for (final m in [Offset(spulen[0].dx - r * 0.35, weg), Offset(spulen[1].dx + r * 0.35, weg)]) {
      s.metall(kreisPfad(m, 1.7), const Color(0xFFD0D3D6), h: 0.6);
      s.kreis(m, 0.6, const Color(0xFF34363A));
    }
    // Vertiefung für das vergrößerte Band und den Mitschrieb.
    final mulde = RRect.fromRectAndRadius(streifen.inflate(1), const Radius.circular(1));
    c
      ..drawRRect(mulde, Paint()..color = const Color(0xFF141213))
      ..drawRRect(mulde, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.3..color = const Color(0x73FFFFFF));
    s.papier(Path()..addRect(zettel), const Color(0xFFEFE4CB), h: 0.6, fasern: 160);
    c.drawRect(f, Paint()..shader = ui.Gradient.radial(Offset(f.center.dx, frei.top + frei.height * 0.3), f.longestSide * 0.72, const [Color(0x14FFD9A0), Color(0x1A000000), Color(0xB3000000)], const [0, 0.5, 1]));
  }

  /// Durchsichtige Spule mit drei Fenstern, dazwischen sieht man das Band.
  void _spule(Stift s) {
    final c = s.c, flansch = Path()..fillType = PathFillType.evenOdd..addOval(Rect.fromCircle(center: Offset.zero, radius: r));
    for (var i = 0; i < 3; i++) {
      final w = i * 2 * math.pi / 3 - math.pi / 2, a = 0.42;
      flansch.addPath(
        Path()
          ..arcTo(Rect.fromCircle(center: Offset.zero, radius: r * 0.86), w - a, a * 2, true)
          ..arcTo(Rect.fromCircle(center: Offset.zero, radius: r * 0.42), w + a * 0.8, -a * 1.6, false)
          ..close(),
        Offset.zero,
      );
    }
    c
      ..drawPath(flansch, Paint()..shader = ui.Gradient.linear(Offset(-r, -r), Offset(r, r), const [Color(0x8CF4F6F8), Color(0x59C6CCD2), Color(0x73868C94)], const [0, 0.5, 1]))
      ..drawPath(flansch, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.18..color = const Color(0xB3FFFFFF));
    s.metall(kreisPfad(Offset.zero, r * 0.3), const Color(0xFFD9DCDF), h: 0.3);
    for (var i = 0; i < 3; i++) {
      final d = Offset.fromDirection(i * 2 * math.pi / 3 - math.pi / 2);
      s.strich(d * r * 0.1, d * r * 0.22, const Color(0xFF2A2A2D), r * 0.07);
    }
    s.kreis(Offset.zero, r * 0.08, const Color(0xFF2A2A2D));
  }

  void dispose() {
    geraet.dispose();
    spule.dispose();
  }
}

class _BandMaler extends CustomPainter {
  _BandMaler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _TonbandState z;

  static void _lege(Canvas c, ui.Image b, Rect r) => c.drawImageRect(b, Offset.zero & Size(b.width.toDouble(), b.height.toDouble()), r, Paint()..filterQuality = FilterQuality.medium);

  @override
  void paint(Canvas c, Size size) {
    final b = z._bild!, s = z._spiel;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    _lege(c, b.geraet, Offset.zero & z.flaeche);
    if (s != null) {
      _spulen(c, b, s);
      _streifen(c, b, s);
      _zettel(c, b, s);
    }
    for (final (i, r) in b.tasten.indexed) {
      final an = switch (i) { 0 => z._lauf == _Lauf.zurueck, 1 => z._lauf == _Lauf.spielt, _ => z._lauf == _Lauf.vor };
      maleGeraetetaste(c, r, gedrueckt: an, zeichen: switch (i) { 0 => zeichenZurueck, 1 => an ? zeichenPause : zeichenSpielen, _ => zeichenVor });
    }
    maleEffekte(c, z.effekte, z.zeit.value);
    c.restore();
  }

  void _spulen(Canvas c, _Geraetebild b, TonbandSpiel s) {
    final t = s.laenge == 0 ? 0.0 : s.stelle / s.laenge, innen = b.r * 0.4, aussen = b.r * 0.84;
    double pack(double k) => math.sqrt(innen * innen + k * (aussen * aussen - innen * innen));
    final radien = [pack(0.12 + 0.88 * (1 - t)), pack(0.12 + 0.88 * t)];
    final band = Paint()..style = PaintingStyle.stroke..strokeWidth = 0.62..strokeJoin = StrokeJoin.round..color = const Color(0xFF4A2C1D);
    // Das Band läuft außen von den Wickeln über Rollen und Tonkopf.
    final links = Offset(b.spulen[0].dx - b.r * 0.35 - 1.5, b.weg + 0.4), rechts = Offset(b.spulen[1].dx + b.r * 0.35 + 1.5, b.weg + 0.4);
    final p = Path()
      ..moveTo(b.spulen[0].dx - radien[0], b.spulen[0].dy)
      ..lineTo(links.dx, links.dy)
      ..quadraticBezierTo(links.dx + 0.6, b.weg + 1.9, links.dx + 2.4, b.weg + 1.4)
      ..lineTo(b.kopf.dx, b.weg - 1.1)
      ..lineTo(rechts.dx - 2.4, b.weg + 1.4)
      ..quadraticBezierTo(rechts.dx - 0.6, b.weg + 1.9, rechts.dx, rechts.dy)
      ..lineTo(b.spulen[1].dx + radien[1], b.spulen[1].dy);
    c
      ..drawPath(p.shift(const Offset(0.4, 0.7)), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.7..color = const Color(0x66000000))
      ..drawPath(p, band)
      ..drawPath(p.shift(const Offset(-0.1, -0.14)), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.14..color = const Color(0x80C98E66));
    for (final (i, m) in b.spulen.indexed) {
      final r = radien[i], w = -z._dreh * 26 / r;
      c.drawCircle(m, r, Paint()..shader = ui.Gradient.sweep(m, const [Color(0xFF5A3724), Color(0xFF2E1B12), Color(0xFF6B432C), Color(0xFF2E1B12), Color(0xFF5A3724)], const [0, 0.25, 0.5, 0.75, 1]));
      for (var k = 0; k < 5; k++) {
        c.drawCircle(m, innen + (r - innen) * (k + 0.5) / 5, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.06..color = const Color(0x40FFD9B0));
      }
      c
        ..save()
        ..translate(m.dx, m.dy)
        ..rotate(w);
      _lege(c, b.spule, Rect.fromCircle(center: Offset.zero, radius: b.r * 1.05));
      c.restore();
    }
  }

  /// Das Band unter der Lupe: oben die Stimme, unten die Schläge der Uhr.
  void _streifen(Canvas c, _Geraetebild b, TonbandSpiel s) {
    final r = b.streifen, k = b.jeSekunde, von = s.stelle - r.width / 2 / k, bis = s.stelle + r.width / 2 / k;
    double x(double t) => r.center.dx + (t - s.stelle) * k;
    c
      ..save()
      ..clipRect(r);
    final ganz = Rect.fromLTRB(math.max(r.left, x(0)), r.top + r.height * 0.06, math.min(r.right, x(s.laenge)), r.bottom - r.height * 0.06);
    c.drawRect(ganz, Paint()..shader = ui.Gradient.linear(ganz.topCenter, ganz.bottomCenter, const [Color(0xFF7A4E36), Color(0xFF4A2B1C), Color(0xFF5D3825), Color(0xFF39200F)], const [0, 0.35, 0.7, 1]));
    if (s.tippFeld case (final a, final e)) {
      c.drawRect(Rect.fromLTRB(x(a), ganz.top, x(e), ganz.bottom), Paint()..color = gold.withValues(alpha: 0.24 + 0.08 * math.sin(z.zeit.value * 4)));
    }
    // Die Stimme.
    final mitte = r.top + r.height * 0.37, hub = r.height * 0.25;
    var ab = 0.0;
    for (final (i, st) in s.band.indexed) {
      if (ab + st.laenge > von && ab < bis) {
        final probe = s.probe != null && i == s.schnitte[s.offen];
        if (st.schnipsel != null) {
          c.drawRect(Rect.fromLTRB(x(ab), ganz.top, x(ab + st.laenge), ganz.bottom), Paint()..color = (probe ? gold : const Color(0xFFFFE9C0)).withValues(alpha: probe ? 0.2 : 0.1));
        }
        final welle = z._wellen[st.text] ??= Satzwelle(st.text), a = ab + st.vor;
        final p = Path()..moveTo(x(a), mitte);
        final rueck = <Offset>[];
        const schritt = 0.035;
        for (var t = math.max(0.0, von - a); t < math.min(st.dauer, bis - a); t += schritt) {
          final h = hub * welle.bei(t / st.dauer) * (0.82 + 0.18 * math.sin((a + t) * 97));
          p.lineTo(x(a + t), mitte - h);
          rueck.add(Offset(x(a + t), mitte + h));
        }
        for (final o in rueck.reversed) {
          p.lineTo(o.dx, o.dy);
        }
        c.drawPath(p..close(), Paint()..color = const Color(0xFFF2D9A8).withValues(alpha: 0.88));
      }
      ab += st.laenge;
    }
    c.drawLine(Offset(ganz.left, mitte), Offset(ganz.right, mitte), Paint()..strokeWidth = 0.12..color = const Color(0x80F2D9A8));
    for (final t in s.stoerungen) {
      if (t < von || t > bis) continue;
      final p = Path()..moveTo(x(t) - 1, mitte);
      for (var i = 0; i < 9; i++) {
        p.lineTo(x(t) - 1 + i * 0.25, mitte + (i.isEven ? -1 : 1) * hub * (0.9 - (i - 4).abs() * 0.18));
      }
      c.drawPath(p, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.16..color = const Color(0xFFF2D9A8));
    }
    // Die Uhr.
    final fuss = r.top + r.height * 0.9;
    for (final (t, tick) in s.schlaege(math.max(0, von), bis)) {
      final naehe = z._lauf == _Lauf.spielt ? math.max(0.0, 1 - (s.stelle - t).abs() * 5) : 0.0, h = r.height * (tick ? 0.17 : 0.12);
      c
        ..drawLine(Offset(x(t), fuss), Offset(x(t), fuss - h), Paint()..strokeWidth = 0.42..strokeCap = StrokeCap.round..color = Color.lerp(const Color(0xFFE7F3FF), gold, naehe)!)
        ..drawCircle(Offset(x(t), fuss - h), 0.5 + naehe * 0.7, Paint()..color = Color.lerp(const Color(0xFFE7F3FF), gold, naehe)!);
    }
    // Klebestellen.
    for (final nr in s.gefunden) {
      final o = x(s.schnittstelle(nr));
      if (o < r.left - 4 || o > r.right + 4) continue;
      _klebestelle(c, o, ganz);
      if (s.eingesetzt.contains(nr) || (nr == s.offen && s.probe != null)) {
        final st = s.band[nr == s.offen && s.probe != null ? s.schnitte[nr] : s.schnitte[nr] - 1];
        _klebestelle(c, nr == s.offen && s.probe != null ? o + st.laenge * k : o - st.laenge * k, ganz);
      }
    }
    c.restore();
    // Der Tonkopf.
    final m = r.center.dx;
    c
      ..drawLine(Offset(m, r.top - 0.6), Offset(m, r.bottom + 0.6), Paint()..strokeWidth = 0.9..color = const Color(0x55000000))
      ..drawLine(Offset(m, r.top - 0.6), Offset(m, r.bottom + 0.6), Paint()..strokeWidth = 0.4..color = const Color(0xFFFF4B3A))
      ..drawPath(vieleck([Offset(m - 1.5, r.top - 1.8), Offset(m + 1.5, r.top - 1.8), Offset(m, r.top + 0.7)]), Paint()..color = const Color(0xFFFF4B3A))
      ..drawRect(r, Paint()..shader = ui.Gradient.linear(r.centerLeft, r.centerRight, const [Color(0xB3000000), Color(0x00000000), Color(0x00000000), Color(0xB3000000)], const [0, 0.16, 0.84, 1]));
  }

  void _klebestelle(Canvas c, double x, Rect r) {
    final p = vieleck([Offset(x - 0.4, r.top), Offset(x + 1.8, r.top), Offset(x + 0.4, r.bottom), Offset(x - 1.8, r.bottom)]);
    c
      ..drawPath(p, Paint()..color = const Color(0xE6F5F1E6))
      ..drawLine(Offset(x + 0.7, r.top), Offset(x - 0.7, r.bottom), Paint()..strokeWidth = 0.16..color = const Color(0xFF2A1B12));
  }

  /// Der Mitschrieb: was gerade zu hören ist, Wort für Wort.
  void _zettel(Canvas c, _Geraetebild b, TonbandSpiel s) {
    final (nr, t) = s.hier;
    final r = b.zettel, st = s.band[nr], pad = r.height * 0.09 + 0.6;
    c
      ..save()
      ..clipRect(r);
    var y = r.top + pad;
    const tinte = Color(0xFF2E241B);
    final gross = math.min(r.height * 0.19, 17.5 / z.einheit);
    if (st.name.isNotEmpty) {
      y += maleText(c, st.name.toUpperCase(), Offset(r.left + 2, y), gross * 0.66, const Color(0xFF9A3B22), mittig: false, schrift: MSchriftFamilie.ui, dick: FontWeight.w700).height + 0.4;
    }
    final worte = st.text.split(' '), da = t < st.vor ? 0 : ((t - st.vor) / st.dauer * worte.length).ceil().clamp(0, worte.length);
    final text = da == 0 ? (nr == 0 || z._spiel!.stelle < 0.02 ? '' : '…') : worte.take(da).join(' ');
    if (text.isNotEmpty) maleText(c, text, Offset(r.left + 2, y), gross, tinte, breite: r.width - 4, mittig: false, schrift: MSchriftFamilie.maschine, dick: FontWeight.w400);
    c.restore();
  }

  @override
  bool shouldRepaint(_BandMaler alt) => true;
}
