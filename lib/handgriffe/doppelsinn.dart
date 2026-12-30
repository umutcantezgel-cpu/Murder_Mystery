import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../ermittlung/bausteine.dart' show Sprecher;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/doppelsinn.dart';
import 'bild/mime.dart';
import 'doppelsinn_spiel.dart';
import 'handgriff.dart';
import 'pantomime_spiel.dart' show Geste;
import 'rahmen.dart';
import 'vorleser.dart';
import 'zustand.dart';

/// Eine Durchsage, die alle hören und nur einer versteht ([DoppelsinnSpiel]).
class Doppelsinn extends StatefulWidget {
  const Doppelsinn({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.leute});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;
  final Sprecher? Function(String id)? leute;

  @override
  State<Doppelsinn> createState() => _DoppelsinnState();
}

class _DoppelsinnState extends HandgriffZustand<Doppelsinn> {
  late final _spiel = DoppelsinnSpiel(widget.szene);

  /// Für Tests.
  DoppelsinnSpiel get spiel => _spiel;
  Funkplan get plan => _plan!;

  Funkplan? _plan;
  Funkmaler? _maler;
  Size? _groesse;
  Offset _zeiger = Offset.zero, _griff = Offset.zero;
  bool _ende = false;
  int? _haelt;

  /// Wo die Zettel gerade liegen, und wie weit sie im Mikrofon verschwunden sind.
  final _ort = <int, Offset>{};
  late final _weg = List.filled(_spiel.saetze.length, 0.0);
  double _denkt = 0, _notiz = 1;

  String get _schluss => L.of(context).handgriff_doppelsinn_ganz;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    _maler?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  LookDef _look(String wer) {
    if (widget.szene['${wer}_aussehen'] case final Map a) return LookDef.fromJson(a.cast<String, dynamic>());
    return widget.leute?.call(widget.szene.text(wer))?.look ?? const LookDef();
  }

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    final erst = _groesse == null;
    _groesse = pixel;
    final p = _plan = Funkplan(frei, flaeche, _spiel.saetze.length);
    _maler?.dispose();
    _maler = Funkmaler(p, _spiel, _look('freund'), _look('fremd'), dichte: math.min(einheit * math.min(dichte, 2.2), 2400 / flaeche.longestSide));
    _ort.clear();
    if (erst) _zeiger = zettel(0).center;
  }

  /// Was gesagt ist, macht Platz. Am Ende liegt die fertige Ansage da: alle gesagten Sätze in ihrer Reihenfolge.
  Rect zettel(int i) => _plan!.zettel(i, _spiel.geschafft && _spiel.saetze[i].gesagt ? [for (final b in _spiel.botschaften) _spiel.saetze.indexWhere((z) => z.fuer == b.id)] : [for (final z in _spiel.uebrig) z.nr]);

  int? _zettelBei(Offset p) {
    for (final s in _spiel.uebrig) {
      if (zettel(s.nr).inflate(0.3).contains(p)) return s.nr;
    }
    return null;
  }

  // ------------------------------------------------------------------- Finger

  @override
  void druecke(Offset p) {
    _zeiger = p;
    lebe();
    if (_spiel.lage != Funklage.still || _spiel.geschafft) return;
    if (_zettelBei(p) case final i?) {
      Haptics.selection();
      _klinge('blatt', 0.4);
      setState(() {
        _haelt = i;
        _griff = p - zettel(i).center;
      });
    }
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    lebe();
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final i = _haelt;
    if (i == null) return;
    setState(() => _haelt = null);
    // Antippen genügt. Gezogen gilt alles, was über dem Bild landet.
    if (kurz || _plan!.alles.contains(p)) _spiel.sende(i, _hoere);
  }

  @override
  void verwerfe() => _haelt = null;

  bool _tastatur(KeyEvent e) {
    if (e is KeyDownEvent && !zeigerSichtbar && handgriffDruck.contains(e.logicalKey)) {
      setState(() => zeigerSichtbar = true);
      _zeiger = zettel(_spiel.uebrig.first.nr).center;
    }
    return verarbeiteTaste(e);
  }

  // -------------------------------------------------------------------- Klang

  void _klinge(String n, double laut, [double hoehe = 1, int nach = 0]) => Klang.instanz.spiele(n, laut: laut, tonhoehe: hoehe, nach: Duration(milliseconds: nach), spuerbar: false);

  void _hoere(Funksagt was, Doppelsatz? satz) {
    final l = L.of(context), s = _spiel, stimme = widget.szene.text('stimme');
    switch (was) {
      case Funksagt.botschaft:
        _notiz = 0;
        _klinge('zettel', 0.5);
      case Funksagt.sendet:
        ruheTasten();
        Haptics.light();
        _klinge('hand_sprechtaste', 0.6);
        final wer = stimme.isEmpty ? null : stimme;
        s.sendezeit = math.max(1.2, (Vorleser.dauer(context, satz!.text, wer: wer)?.inMilliseconds ?? 0) / 1000 + 0.2);
        melde(satz.text, wer: wer);
      case Funksagt.denkt:
        _klinge('regung_stoff', 0.3);
        _klinge('knopf', 0.3, 1.5);
        _klinge('knopf', 0.3, 1.2, 350);
      case Funksagt.versteht:
        Haptics.medium();
        for (final (i, t) in const [0, 4, 7, 12].indexed) {
          Klang.instanz.taste(60 + s.nummer * 2 + t, art: 'spieluhr', laut: 0.24, nach: Duration(milliseconds: 90 * i));
        }
        zeigeEffekt(_plan!.gedanke(true).center, funkeln: true);
        melde(satz!.folge.isEmpty ? l.handgriff_doppelsinn_gut : satz.folge);
      case Funksagt.daneben:
        Haptics.light();
        final gut = satz!.art == Satzart.gut;
        _klinge(satz.art == Satzart.klar ? 'stift' : 'eigen_raeusper', 0.5);
        zeigeEffekt(_plan!.gedanke(satz.art != Satzart.klar).center);
        melde(gut ? l.handgriff_doppelsinn_anders : (satz.folge.isNotEmpty ? satz.folge : (satz.art == Satzart.klar ? l.handgriff_doppelsinn_klar : l.handgriff_doppelsinn_wirr)));
      case Funksagt.geschafft:
        _notiz = 0;
        melde(null);
        _klinge('eigen_kicher', 0.35);
    }
    setState(() {});
  }

  void _tipp() {
    _haelt = null;
    _spiel.tipp(_hoere);
    if (_spiel.glimmt != null) melde(L.of(context).handgriff_doppelsinn_tipp);
    setState(() {});
    lebe();
  }

  // ---------------------------------------------------------------------- Uhr

  @override
  bool schritt(double dt) {
    final s = _spiel, p = _plan;
    if (p == null) return true;
    final vorher = (s.fertig, s.lage, s.nummer);
    s.schritt(dt, _hoere);
    double zu(double von, double nach, double tempo) => von + (nach - von) * (1 - math.exp(-dt * tempo));
    _notiz = math.min(1, _notiz + dt * 2.6);
    final denkt = s.lage == Funklage.denkt || s.lage == Funklage.versteht || s.lage == Funklage.daneben;
    _denkt = denkt ? math.min(1, _denkt + dt * 2.4) : math.max(0, _denkt - dt * 5);
    for (final z in s.saetze) {
      final i = z.nr, zieht = _haelt == i && gezogen && gedrueckt, imMikro = !s.geschafft && (s.satz == i || z.gesagt);
      final platz = zettel(i), ziel = imMikro ? p.mikro - Offset(0, p.breite * 0.22) : (zieht ? _zeiger - _griff - Offset(0, finger ? 4 : 0) : platz.center), alt = _ort[i] ?? ziel;
      final tempo = zieht ? 26.0 : (imMikro ? 11.0 : 8.0);
      _ort[i] = Offset(zu(alt.dx, ziel.dx, tempo), zu(alt.dy, ziel.dy, tempo));
      _weg[i] = zu(_weg[i], imMikro || s.geschafft && !z.gesagt ? 1 : 0, imMikro ? 7 : 9);
    }
    if (vorher != (s.fertig, s.lage, s.nummer)) setState(() {});
    return true;
  }

  Haltung _haltung(bool links, Mime m, double t) {
    final s = _spiel, r = ruhe(m, t + (links ? 0 : 1.4)), z = s.satz == null ? null : s.saetze[s.satz!], hin = links ? 1.0 : -1.0;
    if (s.geschafft) {
      return r
        ..kopf = 0.05 * math.sin(t * 2.4) * hin
        ..mund = links ? math.max(0, 0.6 * math.sin(t * 5)) : 0
        ..miene = 'froh';
    }
    switch (s.lage) {
      case Funklage.still:
        return r;
      case Funklage.sendet:
        // Beide heben den Kopf und horchen.
        return r
          ..kopf = 0.07 * hin
          ..kopfweg = Offset(1.4 * hin, -0.8)
          ..miene = 'hoch';
      case Funklage.denkt:
        return r
          ..kopf = 0.05 * hin * math.sin(t * 2)
          ..miene = 'schief';
      case Funklage.versteht:
        if (links) {
          return r
            ..weg = Offset(0, -3.4 * math.sin(s.seit * 7).abs() * math.exp(-s.seit))
            ..mund = 0.4 + 0.4 * math.sin(s.seit * 14)
            ..nick = 0.5 * math.sin(s.seit * 9)
            ..miene = 'froh';
        }
        return r
          ..kopf = -0.06 + 0.04 * math.sin(t * 2.4)
          ..miene = 'froh';
      case Funklage.daneben:
        if (z!.art == Satzart.klar) {
          return links
              ? (r
                  ..weg = const Offset(0, 5)
                  ..miene = 'staunt')
              : (geste(Geste.schreiben, s.seit % gestendauer(Geste.schreiben), m)..miene = 'boese');
        }
        return r
          ..kopf = 0.1 * math.sin(s.seit * 5) * math.exp(-s.seit * 0.7)
          ..miene = links ? 'schief' : (z.art == Satzart.wirr ? 'schief' : 'froh');
    }
  }

  void _fertig() {
    if (widget.szene.text('ende').isEmpty) return widget.onFertig(_spiel.ergebnis);
    setState(() => _ende = true);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_doppelsinn_auftrag),
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: _tastatur,
      stand: '${s.nummer}/${s.botschaften.length}',
      meldungUnten: g.height > g.width * 0.9 ? null : Funkplan.teil,
      meldung: meldung ?? (s.geschafft || s.nummer > 0 ? null : widget.szene.text('anfang', l.handgriff_doppelsinn_anfang)),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('doppelsinn-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('doppelsinn-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _DoppelsinnState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, p = z._plan!, m = z._maler!, t = z.zeit.value, zieht = z._haelt != null && z.gezogen && z.gedrueckt ? z._haelt : null;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(m.grund, Offset.zero & Size(m.grund.width.toDouble(), m.grund.height.toDouble()), Offset.zero & p.g, Paint()..filterQuality = FilterQuality.medium);
    final jetzt = s.satz == null ? null : s.saetze[s.satz!];
    for (final links in const [true, false]) {
      m.rahme(c, links, () {
        m
          ..figur(c, links, z._haltung(links, m.leute[links ? 0 : 1], t))
          ..davor(c, links, t);
        if (jetzt == null || z._denkt <= 0) return;
        final da = Curves.easeOutBack.transform((z._denkt * 1.6 - (links ? 0 : 0.6)).clamp(0.0, 1.0)), erwischt = !links && jetzt.art == Satzart.klar && s.lage == Funklage.daneben;
        m.gedanke(c, links, links ? jetzt.freund : jetzt.fremd, da, t, zeichen: jetzt.art == Satzart.wirr ? '?' : (erwischt ? '!' : (links && s.lage == Funklage.versteht ? 'ja' : '')));
      });
    }
    m.merke(c, s.geschafft ? z._schluss : s.jetzt.text, z._notiz);
    m.mikrofon(c, an: s.lage == Funklage.sendet, t: t, ruft: zieht != null ? 1 : 0);
    for (final satz in s.saetze) {
      final i = satz.nr, w = z._weg[i];
      if (i == zieht || w > 0.96) continue;
      final o = z._ort[i] ?? z.zettel(i).center;
      m.zettel(c, i, o, gross: 1 - w * 0.94, leuchtet: s.glimmt == i, t: t, schatten: z._haelt == i ? 0.5 : 0);
    }
    if (zieht != null) m.zettel(c, zieht, z._ort[zieht]!, w: 0.02 * math.sin(t * 3), schatten: 0.9, gross: p.alles.contains(z._zeiger) ? (p.hoch ? 0.8 : 0.66) : 1);
    maleEffekte(c, z.effekte, t);
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
