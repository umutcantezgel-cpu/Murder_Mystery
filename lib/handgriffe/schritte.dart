import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_klang/mordakte_klang.dart' show geraeuschNamen;

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../stil/stil.dart';
import '../ui/haptics.dart';
import 'bild/geraet.dart';
import 'bild/stift.dart';
import 'bild/untergrund.dart';
import 'frage_auflage.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'schritte_spiel.dart';
import 'zustand.dart';

/// „Schritte in der Nacht“: wach liegen, zuhören und auf dem Grundriss
/// nachzeichnen, wo jemand ging. Jeder Boden klingt anders, jede Tür auch, und
/// was links ist, hört man links. Die Mitschrift zeigt dasselbe ohne Ton.
class Schritte extends StatefulWidget {
  const Schritte({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Schritte> createState() => _SchritteState();
}

/// Was gerade läuft: der Gang in der Nacht oder die eigene Spur.
enum _Lauf { nacht, spur }

class _SchritteState extends HandgriffZustand<Schritte> {
  late final SchritteSpiel _spiel = SchritteSpiel(widget.szene);
  _Plan? _plan;
  Rect _frei = Rect.zero;
  Size _pixel = Size.zero;
  Offset _zeiger = Offset.zero;

  /// Ohne Ton steht die Mitschrift von Anfang an da.
  late bool _mitschrift = !Klang.instanz.an.value;
  bool _notizen = false, _begonnen = false;

  _Lauf? _lauf;
  List<Gehlaut> _laute = const [];
  int _naechster = 0;
  double _uhr = 0;

  /// Der Laut, der zuletzt fiel, und wann.
  Gehlaut? _eben;
  double _ebenUm = -9;

  /// Das Stück, das gerade läuft oder ausgesucht ist.
  int? _stueck;

  /// Hier klang es anders.
  int? _falsch;
  Timer? _danach;

  /// Mit Tasten ausgesuchter Nachbarraum.
  String? _ziel;

  @override
  void initState() {
    super.initState();
    Klang.instanz.musikWeichen(0.05, const Duration(milliseconds: 900));
  }

  @override
  void dispose() {
    _danach?.cancel();
    Klang.instanz
      ..einmalStopp()
      ..musikWeichen(1, const Duration(milliseconds: 1500));
    _plan?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_plan?.pixel == pixel && _frei == frei) return;
    _frei = frei;
    _pixel = pixel;
    _plan?.dispose();
    _plan = _Plan(widget.szene, _spiel, flaeche, frei, _pixel, einheit, math.min(dichte, 2));
  }

  // --- Hören ---------------------------------------------------------------------------

  void _hoere(_Lauf was, [int ab = 0]) {
    final alle = _spiel.laute(was == _Lauf.nacht ? _spiel.weg : _spiel.spur, mitGeraeusch: was == _Lauf.nacht);
    final erster = alle.indexWhere((l) => l.stueck >= ab);
    if (erster < 0) return;
    setState(() {
      _begonnen = true;
      _lauf = was;
      _laute = alle;
      _naechster = erster;
      _uhr = alle[erster].zeit - 0.35;
      _stueck = ab;
    });
    lebe();
  }

  void _halt() {
    Klang.instanz.einmalStopp();
    setState(() {
      _lauf = null;
      _stueck = null;
    });
  }

  @override
  bool schritt(double dt) {
    if (_lauf case final lauf?) {
      _uhr += dt;
      while (_naechster < _laute.length && _laute[_naechster].zeit <= _uhr) {
        final l = _laute[_naechster++];
        _toene(l);
        _eben = l;
        _ebenUm = zeit.value;
        if (l.stueck != _stueck) setState(() => _stueck = l.stueck);
        if (lauf == _Lauf.nacht) _spiel.hoere(l.stueck);
      }
      if (_naechster >= _laute.length && _uhr > (_laute.lastOrNull?.zeit ?? 0) + 0.9) {
        setState(() {
          _lauf = null;
          _stueck = null;
        });
      }
    }
    return _lauf != null || _falsch != null || zeit.value - _ebenUm < 0.9;
  }

  static void _toene(Gehlaut l) => geraeuschNamen.containsKey(l.klang)
      ? Klang.instanz.spiele(l.klang, laut: l.laut, lage: l.lage, tonhoehe: l.tonhoehe, streuung: 0.03, spuerbar: false)
      : Klang.instanz.einmal(l.klang, laut: l.laut);

  // --- Finger, Maus, Tasten ---------------------------------------------------------------

  bool get _ruht => _falsch != null || _spiel.phase != SchrittePhase.hoeren;

  @override
  void druecke(Offset p) {
    _zeiger = p;
    if (_ruht) return;
    final b = _plan!, i = b.karten.indexWhere((r) => r.contains(p));
    if (i >= 0) {
      Haptics.selection();
      _hoere(_Lauf.nacht, i);
      return;
    }
    final h = b.zumHaus(p), raum = _spiel.raeume.values.where((r) => r.feld.contains(h)).firstOrNull;
    if (raum == null) return;
    // Noch einmal auf den letzten Raum: einen zurück.
    if (raum.id == _spiel.spur.last && !_spiel.nachbarn.contains(raum.id)) {
      _zurueck();
    } else {
      _gehe(raum.id);
    }
  }

  @override
  void bewege(Offset p) => _zeiger = p;

  @override
  void lasse(Offset p, {required bool kurz}) {}

  void _gehe(String id) {
    final von = _spiel.spur.length - 1;
    if (!_spiel.gehe(id)) {
      if (!_spiel.voll) melde(L.of(context).handgriff_schritte_kein_weg);
      Haptics.light();
      return;
    }
    Haptics.selection();
    setState(() {
      _ziel = null;
      _begonnen = true;
    });
    // Man hört, wie es klingt, dort zu gehen.
    if (_lauf != _Lauf.nacht) _hoere(_Lauf.spur, von);
    lebe();
  }

  void _zurueck() {
    if (!_spiel.zurueck()) return;
    Haptics.selection();
    if (_lauf == _Lauf.spur) _halt();
    Klang.instanz.spiele('figur', laut: 0.5);
    setState(() => _ziel = null);
  }

  /// Pfeile suchen den Nachbarraum in dieser Richtung aus, die Drucktaste geht hinein.
  bool _tastatur(KeyEvent e) {
    final k = e.logicalKey;
    if (_ruht) return false;
    if (k == LogicalKeyboardKey.backspace || k == LogicalKeyboardKey.delete) {
      if (e is KeyDownEvent) _zurueck();
      return true;
    }
    if (handgriffDruck.contains(k)) {
      if (e is KeyDownEvent) {
        if (_ziel case final z?) {
          _gehe(z);
        } else if (_spiel.voll) {
          _pruefe();
        } else {
          _lauf == null ? _hoere(_Lauf.nacht) : _halt();
        }
      }
      return true;
    }
    if (!handgriffPfeile.contains(k)) return false;
    if (e is KeyUpEvent) return true;
    final d = switch (k) {
      LogicalKeyboardKey.arrowLeft => const Offset(-1, 0),
      LogicalKeyboardKey.arrowRight => const Offset(1, 0),
      LogicalKeyboardKey.arrowUp => const Offset(0, -1),
      _ => const Offset(0, 1),
    };
    final hier = _spiel.raeume[_ziel ?? _spiel.spur.last]!.feld.center;
    String? bester;
    var wert = 1e9;
    for (final n in _spiel.nachbarn) {
      if (n == _ziel) continue;
      final w = _spiel.raeume[n]!.feld.center - hier, vor = w.dx * d.dx + w.dy * d.dy, quer = (w.dx * d.dy - w.dy * d.dx).abs();
      if (vor > 0.2 && vor + 2 * quer < wert) {
        wert = vor + 2 * quer;
        bester = n;
      }
    }
    if (bester != null) setState(() => _ziel = bester);
    return true;
  }

  // --- Rätsel -------------------------------------------------------------------------------

  void _pruefe() {
    _halt();
    final n = _spiel.pruefe(), l = L.of(context);
    if (n == null) {
      Haptics.medium();
      Klang.instanz.spiele('rasten', laut: 0.9);
      zeigeEffekt(_plan!.vomHaus(_spiel.raeume[_spiel.weg.last]!.feld.center), funkeln: true);
      melde(null);
      return;
    }
    Haptics.light();
    Klang.instanz.spiele('stiftfall', laut: 0.7);
    melde(l.handgriff_schritte_falsch(_spiel.raeume[_spiel.spur.last]!.name));
    setState(() => _falsch = n);
    _danach = Timer(const Duration(milliseconds: 1500), () => mounted ? setState(() => _falsch = null) : null);
    lebe();
  }

  void _antwort(int i) {
    _spiel.waehle(i);
    if (_spiel.schliesse()) {
      Haptics.medium();
      Klang.instanz.spiele('stempel', laut: 0.8);
    } else {
      Haptics.light();
      Klang.instanz.spiele('stiftfall', laut: 0.7);
    }
  }

  void _tipp() {
    _halt();
    _spiel.tipp();
    Klang.instanz.spiele('figur', laut: 0.6);
    setState(() => _ziel = null);
    melde(L.of(context).handgriff_schritte_tipp(_spiel.raeume[_spiel.spur.last]!.name));
  }

  String _zeile(L l, Hoerstueck h) => l.handgriff_schritte_zeile(h.schritte, l.handgriff_schritte_boden(h.boden.name), h.seite.name, h.nah ? 'nah' : 'fern');
  String _durch(L l, Hoerstueck h) => h.durch == null ? '' : l.handgriff_schritte_durch(h.durch!.name, h.stufen);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), notizen = widget.szene.worte('notizen'), s = _spiel;
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) => HandgriffRahmen(
        titel: widget.szene.text('titel'),
        auftrag: widget.szene.text('auftrag'),
        stand: l.handgriff_stand(s.spur.length, s.weg.length),
        onZurueck: widget.onZurueck,
        onTipp: _ruht ? null : _tipp,
        onTaste: _tastatur,
        tasten: HandgriffTaste.waehlen(l),
        onBlaettern: (um) => _ruht ? null : _hoere(_Lauf.nacht, ((_stueck ?? (um > 0 ? -1 : 0)) + um) % s.weg.length),
        meldung: meldung ?? (_begonnen ? null : l.handgriff_schritte_hilfe(s.raeume[s.weg.first]!.name)),
        werkzeuge: [
          _lauf == _Lauf.nacht
              ? HandgriffWerkzeug(l.handgriff_schritte_halt, Icons.pause_rounded, gewaehlt: true, onTap: _halt)
              : HandgriffWerkzeug(l.handgriff_schritte_hoeren, Icons.hearing_rounded, gewaehlt: false, onTap: _ruht ? () {} : () => _hoere(_Lauf.nacht)),
          if (s.spur.length > 1) HandgriffWerkzeug(l.handgriff_schritte_spur, Icons.directions_walk_rounded, gewaehlt: _lauf == _Lauf.spur, onTap: _ruht ? () {} : () => _lauf == _Lauf.spur ? _halt() : _hoere(_Lauf.spur)),
          HandgriffWerkzeug(l.handgriff_schritte_mitschrift, Icons.subject_rounded, gewaehlt: _mitschrift, onTap: () => setState(() => _mitschrift = !_mitschrift)),
          if (notizen.isNotEmpty) HandgriffWerkzeug(l.handgriff_notizen, Icons.sticky_note_2_outlined, gewaehlt: false, onTap: () => setState(() => _notizen = true)),
        ],
        fertig: !_ruht && s.voll ? HandgriffFertig(l.handgriff_schritte_vergleich, _pruefe, schluessel: const Key('schritte-vergleich')) : null,
        auflage: _notizen
            ? HandgriffAuflage(titel: l.handgriff_notizen, zettel: notizen, knopf: l.handgriff_weiter, onKnopf: () => setState(() => _notizen = false))
            : switch (s.phase) {
                SchrittePhase.frage => FrageAuflage(
                    frage: s.frage,
                    notizen: [for (final h in s.band) (s.raeume[h.raum]!.name, [_zeile(l, h), if (h.text.isNotEmpty) h.text, if (h.durch != null) _durch(l, h)].join(' · '))],
                    onAntwort: _antwort,
                    onTipp: s.tipp,
                    onZurueck: widget.onZurueck),
                SchrittePhase.geschafft => HandgriffAuflage(titel: l.handgriff_geschafft, text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)),
                _ => null,
              },
        szene: spielflaeche(flaechenKey: const Key('schritte-flaeche'), cursor: SystemMouseCursors.click, maler: () => _Maler(this, l)),
      ),
    );
  }
}

const _tinte = Color(0xFF2E241B), _papier = Color(0xFFEFE4CB), _rost = Color(0xFF9A3B22), _blau = Color(0xFF274766);

/// Wie die Böden auf dem Papier aussehen.
const _farben = {
  Boden.holz: Color(0xFFDDBD8C),
  Boden.stein: Color(0xFFCFCCC2),
  Boden.teppich: Color(0xFFC98974),
  Boden.kies: Color(0xFFDAD3C0),
  Boden.gras: Color(0xFFB3C08F),
  Boden.schnee: Color(0xFFE6EDF4),
  Boden.sand: Color(0xFFE8D19B),
};

void _maleBoden(Canvas c, Rect r, Boden b, int samen, {double k = 1}) {
  final z = MaterialZufall(samen), f = _farben[b]!, dunkel = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.13
    ..color = ton(f, -0.42).withValues(alpha: 0.75);
  c
    ..save()
    ..clipRect(r)
    ..drawRect(r, Paint()..color = f);
  switch (b) {
    case Boden.holz:
      for (var y = r.top + 1.3 * k; y < r.bottom; y += 1.3 * k) {
        c.drawLine(Offset(r.left, y), Offset(r.right, y), dunkel);
        for (var x = r.left + z.zwischen(1, 6) * k; x < r.right; x += z.zwischen(4, 8) * k) {
          c.drawLine(Offset(x, y - 1.3 * k), Offset(x, y), dunkel);
        }
      }
    case Boden.stein:
      final g = 2.3 * k;
      for (var y = r.top, i = 0; y < r.bottom; y += g, i++) {
        c.drawLine(Offset(r.left, y), Offset(r.right, y), dunkel);
        for (var x = r.left + (i.isEven ? 0 : g / 2); x < r.right; x += g) {
          c.drawLine(Offset(x, y), Offset(x, y + g), dunkel);
        }
      }
    case Boden.teppich:
      for (final e in [0.7, 1.15]) {
        c.drawRect(r.deflate(e * k), dunkel);
      }
      final g = 2.2 * k;
      for (var y = r.top + 2.4 * k, i = 0; y < r.bottom - 1.6 * k; y += g * 0.8, i++) {
        for (var x = r.left + (i.isEven ? 2.4 : 2.4 + 1.1) * k; x < r.right - 1.6 * k; x += g) {
          c.drawPath(vieleck([Offset(x, y - 0.55 * k), Offset(x + 0.55 * k, y), Offset(x, y + 0.55 * k), Offset(x - 0.55 * k, y)]), dunkel);
        }
      }
    case Boden.kies || Boden.sand:
      final n = (r.width * r.height * (b == Boden.kies ? 0.75 : 1.3) / (k * k)).round();
      for (var i = 0; i < n; i++) {
        c.drawCircle(Offset(z.zwischen(r.left, r.right), z.zwischen(r.top, r.bottom)), (b == Boden.kies ? z.zwischen(0.18, 0.42) : 0.1) * k, b == Boden.kies ? dunkel : (Paint()..color = dunkel.color));
      }
    case Boden.gras:
      for (var i = 0; i < r.width * r.height * 0.4 / (k * k); i++) {
        final o = Offset(z.zwischen(r.left, r.right), z.zwischen(r.top, r.bottom));
        for (final d in const [-0.4, 0.0, 0.4]) {
          c.drawLine(o, o + Offset(d, -0.8) * k, dunkel);
        }
      }
    case Boden.schnee:
      for (var i = 0; i < r.width * r.height * 0.06 / (k * k); i++) {
        final o = Offset(z.zwischen(r.left, r.right), z.zwischen(r.top, r.bottom));
        c.drawArc(Rect.fromCenter(center: o, width: 3 * k, height: 1.2 * k), math.pi, math.pi, false, dunkel);
      }
  }
  c.restore();
}

/// Ein Schuhabdruck, der nach [w] zeigt.
void _sohle(Canvas c, Offset o, double w, double g, Color f, {required bool links}) {
  final p = Paint()..color = f;
  c
    ..save()
    ..translate(o.dx, o.dy)
    ..rotate(w)
    ..translate(0, (links ? -0.42 : 0.42) * g)
    ..drawOval(Rect.fromCenter(center: Offset(0.28 * g, 0), width: 0.95 * g, height: 0.52 * g), p)
    ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(-0.5 * g, 0), width: 0.42 * g, height: 0.42 * g), Radius.circular(0.16 * g)), p)
    ..restore();
}

/// Zeichen für einen Durchgang, quer zur Laufrichtung in ein Feld der Höhe [h] um [m].
void _maleDurchgang(Canvas c, Durchgang d, Offset m, double h, {bool senkrecht = true, Color farbe = _tinte, double dick = 0.42}) {
  c
    ..save()
    ..translate(m.dx, m.dy);
  if (!senkrecht) c.rotate(math.pi / 2);
  final p = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = dick
    ..color = farbe;
  final o = Offset(0, -h / 2), u = Offset(0, h / 2);
  switch (d) {
    case Durchgang.tuer:
      c
        ..drawLine(o, o + Offset(h * 0.92, 0), p)
        ..drawArc(Rect.fromCircle(center: o, radius: h * 0.92), 0, math.pi / 2, false, p..strokeWidth = dick * 0.45);
    case Durchgang.glas:
      p.strokeWidth = dick * 0.5;
      for (final x in const [-0.13, 0.13]) {
        c.drawLine(o + Offset(x * h, 0), u + Offset(x * h, 0), p);
      }
      for (var i = 0; i <= 3; i++) {
        final y = -h / 2 + h * i / 3;
        c.drawLine(Offset(-0.13 * h, y), Offset(0.13 * h, y), p);
      }
    case Durchgang.gitter:
      for (var i = 0; i < 5; i++) {
        final y = -h / 2 + h * (i + 0.5) / 5;
        c.drawCircle(Offset(0, y), dick * 0.62, Paint()..color = farbe);
      }
      c.drawLine(o, u, p..strokeWidth = dick * 0.35);
    case Durchgang.vorhang:
      final w = Path()..moveTo(0, -h / 2);
      for (var i = 0; i < 6; i++) {
        final y = -h / 2 + h * i / 6;
        w.quadraticBezierTo(i.isEven ? h * 0.2 : -h * 0.2, y + h / 12, 0, y + h / 6);
      }
      c.drawPath(w, p..strokeWidth = dick * 0.75);
    case Durchgang.treppe:
      p.strokeWidth = dick * 0.6;
      c.drawRect(Rect.fromCenter(center: Offset.zero, width: h * 1.1, height: h * 0.8), p);
      for (var i = 1; i < 5; i++) {
        final x = -h * 0.55 + h * 1.1 * i / 5;
        c.drawLine(Offset(x, -h * 0.4), Offset(x, h * 0.4), p);
      }
    case Durchgang.schwelle:
      final w = Path()..moveTo(0, -h / 2);
      for (var i = 1; i <= 6; i++) {
        w.lineTo(i.isOdd ? h * 0.12 : -h * 0.12, -h / 2 + h * i / 6);
      }
      c.drawPath(w, p..strokeWidth = dick * 0.6);
    case Durchgang.offen:
      break;
  }
  c.restore();
}

/// Der Grundriss auf Papier und die Karten der Hörstücke, ohne alles, was sich bewegt.
class _Plan {
  _Plan(this.szene, this.spiel, this.flaeche, this.frei, this.pixel, double u, double dichte) {
    final hoch = frei.height > frei.width, n = spiel.weg.length;
    final Rect blatt, feld;
    if (hoch) {
      // Der Plan nimmt, was er braucht, den Rest bekommen die Karten.
      final zeilen = (n / 2).ceil(), plan = math.min((frei.width - 2.4) / spiel.haus.width * spiel.haus.height + 4.4, frei.height * 0.62), karten = math.min(frei.height - plan - 5, zeilen * 14.0);
      final oben = frei.top + math.max(0, (frei.height - plan - karten - 5) / 2);
      blatt = Rect.fromLTRB(frei.left - 1, oben, frei.right + 1, oben + plan);
      feld = Rect.fromLTRB(frei.left, blatt.bottom + 1.6, frei.right, blatt.bottom + 1.6 + karten);
    } else {
      feld = Rect.fromLTRB(frei.left + frei.width * 0.63, frei.top, frei.right, frei.bottom);
      blatt = Rect.fromLTRB(frei.left, frei.top - 0.5, feld.left - 2, frei.bottom);
    }
    final h = spiel.haus, innen = blatt.deflate(2.2);
    k = math.min(innen.width / h.width, innen.height / h.height);
    ursprung = innen.center - h.center * k;
    papier = vomHausFeld(h).inflate(2.2);
    karten = _raster(feld, n, hoch ? 3.4 : 2.9, hoch ? 2 : 2);
    bild = rastere(pixel * dichte, (c) {
      c.scale(u * dichte);
      _male(c, u);
    });
  }

  final Map<String, Object?> szene;
  final SchritteSpiel spiel;
  final Size flaeche, pixel;
  final Rect frei;

  /// Einheiten je Meter.
  late final double k;
  late final Offset ursprung;
  late final Rect papier;
  late final List<Rect> karten;
  late final ui.Image bild;

  Offset vomHaus(Offset o) => ursprung + o * k;
  Offset zumHaus(Offset o) => (o - ursprung) / k;
  Rect vomHausFeld(Rect r) => Rect.fromPoints(vomHaus(r.topLeft), vomHaus(r.bottomRight));

  static List<Rect> _raster(Rect r, int n, double form, int hoechstens) {
    var spalten = 1, bester = 1e9;
    for (var s = 1; s <= hoechstens; s++) {
      final z = (n / s).ceil(), f = (r.width / s) / (r.height / z), w = (math.log(f / form)).abs() + (s * z - n) * 0.06;
      if (w < bester) {
        bester = w;
        spalten = s;
      }
    }
    final zeilen = (n / spalten).ceil(), b = r.width / spalten, h = math.min(r.height / zeilen, 14.0), oben = r.center.dy - h * zeilen / 2;
    return [for (var i = 0; i < n; i++) Rect.fromLTWH(r.left + i % spalten * b, oben + i ~/ spalten * h, b, h).deflate(0.55)];
  }

  void _male(Canvas c, double u) {
    final f = Offset.zero & flaeche;
    Untergrund(c, flaeche, 83, farbe: farbeAus(szene.text('grundfarbe'))).male(szene.text('grund', 'schreibtisch'));
    final s = Stift(c, 41);
    s.papier(eckPfad(papier.center, papier.width, papier.height, 0.3), _papier, h: 0.9, fasern: 160);
    for (final (i, r) in spiel.raeume.values.indexed) {
      _maleBoden(c, vomHausFeld(r.feld), r.boden, 200 + i, k: math.max(0.8, k / 3.4));
    }
    final wand = math.max(0.5, k * 0.16);
    for (final r in spiel.raeume.values) {
      c.drawRect(vomHausFeld(r.feld), Paint()..style = PaintingStyle.stroke..strokeWidth = wand..strokeJoin = StrokeJoin.miter..color = _tinte);
    }
    final g = math.min(k * 1.05, 5.0);
    for (final d in spiel.durchgaenge) {
      final a = vomHaus(d.hier), b = vomHaus(d.dort);
      if (d.art == Durchgang.treppe) {
        if (a != b) {
          final n = ((b - a).distance / 1.3).round();
          for (var i = 1; i < n; i++) {
            c.drawCircle(Offset.lerp(a, b, i / n)!, 0.2, Paint()..color = _tinte.withValues(alpha: 0.6));
          }
        }
        for (final o in {a, b}) {
          c.drawRect(Rect.fromCenter(center: o, width: g * 1.1, height: g * 0.8), Paint()..color = _papier);
          _maleDurchgang(c, d.art, o, g);
        }
        continue;
      }
      final v = spiel.raeume[d.von]!.feld, senkrecht = (d.hier.dx - v.left).abs() < 0.06 || (d.hier.dx - v.right).abs() < 0.06;
      final boden = spiel.raeume[d.von]!.boden;
      c.drawLine(a + (senkrecht ? Offset(0, -g / 2) : Offset(-g / 2, 0)), a + (senkrecht ? Offset(0, g / 2) : Offset(g / 2, 0)), Paint()..strokeWidth = wand * 1.25..color = d.art == Durchgang.offen ? _farben[boden]! : _papier);
      _maleDurchgang(c, d.art, a, g, senkrecht: senkrecht, dick: math.max(0.32, wand * 0.8));
    }
    for (final r in spiel.raeume.values) {
      final feld = vomHausFeld(r.feld);
      final gross = math.min(math.max(1.5, 11.5 / u), math.min(feld.width / math.max(4, r.name.length) * 1.75, feld.height * 0.3));
      final p = TextPainter(text: TextSpan(text: r.name, style: TextStyle(fontFamily: MSchriftFamilie.titel, fontSize: 30, fontWeight: FontWeight.w600, height: 1.05, color: _tinte)), textDirection: TextDirection.ltr)..layout();
      final m = gross / 30, o = feld.topLeft + Offset(wand + 0.3, wand + 0.25);
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(o.dx, o.dy, p.width * m + 0.8, p.height * m + 0.3), const Radius.circular(0.25)), Paint()..color = _papier.withValues(alpha: 0.86));
      c
        ..save()
        ..translate(o.dx + 0.4, o.dy + 0.15)
        ..scale(m);
      p.paint(c, Offset.zero);
      c.restore();
      p.dispose();
    }
    for (final r in karten) {
      s.papier(Path()..addRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.4))), const Color(0xFFEDE1C6), h: 0.5, fasern: 30);
    }
    c.drawRect(f, Paint()..shader = ui.Gradient.radial(f.center, f.longestSide * 0.75, const [Color(0x22FFD9A0), Color(0x18000000), Color(0xC0000008)], const [0, 0.5, 1]));
  }

  void dispose() => bild.dispose();
}

class _Maler extends CustomPainter {
  _Maler(this.z, this.l) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _SchritteState z;
  final L l;

  @override
  void paint(Canvas c, Size size) {
    final b = z._plan!, s = z._spiel;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(b.bild, Offset.zero & Size(b.bild.width.toDouble(), b.bild.height.toDouble()), Offset.zero & z.flaeche, Paint()..filterQuality = FilterQuality.medium);
    if (s.phase == SchrittePhase.hoeren) {
      for (final n in s.nachbarn) {
        final r = b.vomHausFeld(s.raeume[n]!.feld).deflate(0.5), an = n == z._ziel;
        c.drawRect(r, Paint()..color = const Color(0xFFFFD682).withValues(alpha: an ? 0.4 : 0.13));
        c.drawRect(r, Paint()..style = PaintingStyle.stroke..strokeWidth = an ? 0.6 : 0.28..color = an ? gold : const Color(0xB3A9762A));
      }
    }
    _spur(c, b, s);
    _ohr(c, b, s);
    for (final (i, r) in b.karten.indexed) {
      _karte(c, r, s, i);
    }
    maleEffekte(c, z.effekte, z.zeit.value);
    c.restore();
  }

  void _spur(Canvas c, _Plan b, SchritteSpiel s) {
    final g = math.min(1.5, b.k * 0.42);
    for (var i = 0; i < s.spur.length; i++) {
      final f = i < s.fest ? _blau : _rost, p = s.strecke(s.spur, i);
      if (p.length < 2) continue;
      final n = math.max(2, s.stuecke(s.spur)[i].schritte);
      var links = true;
      for (var k = 0; k < n; k++) {
        final o = SchritteSpiel.auf(p, (k + 0.5) / n), v = SchritteSpiel.auf(p, (k + 0.6) / n) - SchritteSpiel.auf(p, (k + 0.4) / n);
        _sohle(c, b.vomHaus(o), v.direction, g, f.withValues(alpha: 0.9), links: links);
        if (s.stock && links) c.drawCircle(b.vomHaus(o) + Offset.fromDirection(v.direction + math.pi / 2, g * 1.15), g * 0.2, Paint()..color = f);
        links = !links;
      }
      if (i + 1 < s.spur.length) {
        if (s.zwischen(s.spur[i], s.spur[i + 1]) case final d? when d.hier != d.dort) {
          c.drawLine(b.vomHaus(d.hier), b.vomHaus(d.dort), Paint()..strokeWidth = 0.4..color = f.withValues(alpha: 0.6));
        }
      }
    }
    // Hier steht er zuletzt.
    final m = b.vomHaus(s.raeume[s.spur.last]!.feld.center), puls = 0.5 + 0.5 * math.sin(z.zeit.value * 4), f = s.spur.length <= s.fest ? _blau : _rost;
    c
      ..drawCircle(m, g * (1.5 + 0.25 * puls), Paint()..color = f.withValues(alpha: 0.2))
      ..drawCircle(m, g * 1.5, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.32..color = f);
    if (z._lauf == _Lauf.spur && z._eben != null) {
      c.drawCircle(b.vomHaus(z._eben!.ort), g * 0.8, Paint()..color = gold);
    }
  }

  /// Wo man liegt. Mit der Mitschrift zeigt ein Bogen, aus welcher Richtung es kam.
  void _ohr(Canvas c, _Plan b, SchritteSpiel s) {
    final o = b.vomHaus(s.ohr), g = math.max(2.0, 13 / z.einheit), e = z._eben, alt = z.zeit.value - z._ebenUm;
    c
      ..drawCircle(o + const Offset(0.2, 0.35), g, Paint()..color = const Color(0x66000000))
      ..drawCircle(o, g, Paint()..color = const Color(0xFF26343F))
      ..drawCircle(o, g, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.22..color = const Color(0xFFF3EAD6));
    final icon = TextPainter(text: TextSpan(text: String.fromCharCode(Icons.hearing_rounded.codePoint), style: TextStyle(fontFamily: Icons.hearing_rounded.fontFamily, package: Icons.hearing_rounded.fontPackage, fontSize: 30, color: const Color(0xFFF3EAD6))), textDirection: TextDirection.ltr)..layout();
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(g * 1.3 / 30);
    icon.paint(c, Offset(-icon.width / 2, -icon.height / 2));
    c.restore();
    icon.dispose();
    if (e == null || alt > 0.8 || z._lauf == null) return;
    // Alle sehen, dass es klingt; woher, zeigt erst die Mitschrift.
    final w = z._mitschrift ? (e.lage < -0.2 ? math.pi : e.lage > 0.2 ? 0.0 : -math.pi / 2) : 0.0, weit = z._mitschrift ? 1.1 : math.pi * 2;
    for (var i = 0; i < 2; i++) {
      final x = ((alt / 0.8) - i * 0.18).clamp(0.0, 1.0);
      if (x <= 0) continue;
      c.drawArc(Rect.fromCircle(center: o, radius: g * (1.2 + 1.5 * x)), w - weit / 2, weit, false, Paint()..style = PaintingStyle.stroke..strokeCap = StrokeCap.round..strokeWidth = 0.45..color = const Color(0xFF274766).withValues(alpha: (1 - x) * (0.4 + 0.6 * e.laut)));
    }
  }

  void _karte(Canvas c, Rect r, SchritteSpiel s, int i) {
    final h = s.band[i], offen = z._mitschrift || s.gehoert.contains(i), an = z._lauf == _Lauf.nacht && z._stueck == i, falsch = z._falsch == i;
    final rr = RRect.fromRectAndRadius(r, const Radius.circular(0.4)), gross = math.max(1.45, 11 / z.einheit);
    maleText(c, '${i + 1}', Offset(r.left + 1.5, r.top + 1.5), gross, const Color(0x992E241B), schrift: MSchriftFamilie.titel);
    final tuerfeld = Rect.fromLTRB(r.right - r.height * 0.62, r.top, r.right, r.bottom), schmal = r.width * z.einheit < 250, text = z._mitschrift ? gross * (schmal ? 2.7 : 1.5) : 0.0;
    final feld = Rect.fromLTRB(r.left + 3, r.top + 0.8, h.durch == null ? r.right - 1 : tuerfeld.left - 0.3, r.bottom - 0.8 - text), gang = Rect.fromLTRB(feld.left, feld.top, feld.right - (h.klang.isEmpty ? 0 : 3), feld.bottom);
    if (!offen) {
      maleText(c, '?', r.center, math.min(r.height * 0.55, 5), const Color(0x662E241B), schrift: MSchriftFamilie.titel);
    } else {
      if (z._mitschrift) _maleBoden(c, feld, h.boden, 900 + i, k: 0.7);
      // Schritte im Zickzack, bei vielen in zwei Reihen.
      final n = h.schritte, reihen = n > 9 ? 2 : 1, je = (n / reihen).ceil(), g = math.min(gang.width / (je + 1) * 0.72, gang.height / reihen * 0.52);
      // Der gerade gehörte Schritt leuchtet.
      final bis = an ? z._laute.take(z._naechster).where((e) => e.stueck == i && e.klang.startsWith('schritt_')).length : -1;
      for (var k = 0; k < n; k++) {
        // In der Mitschrift sieht man auch den Gang: ein Bein kurz und schwer, oder der Stock daneben.
        final zieht = z._mitschrift && s.hinkt && k.isOdd, o = Offset(gang.left + gang.width * (k % je + (zieht ? 1.0 : 0.7)) / (je + 0.4), gang.top + gang.height * (k ~/ je + 0.5) / reihen), f = an && k < bis ? _rost : _tinte;
        if (zieht) c.drawLine(o + Offset(-g * 0.7, g * 0.42), o + Offset(-g * 2.1, g * 0.42), Paint()..strokeWidth = g * 0.22..strokeCap = StrokeCap.round..color = f.withValues(alpha: 0.55));
        _sohle(c, o, 0, g, f, links: k.isEven);
        if (z._mitschrift && s.stock && k.isEven) c.drawCircle(o + Offset(g * 0.3, g * 0.55), g * 0.2, Paint()..color = f);
      }
      if (h.klang.isNotEmpty) {
        final o = Offset(feld.right - 1.6, feld.top + 1.6);
        c.drawCircle(o, 1.35, Paint()..color = _rost);
        maleText(c, '!', o, 2, const Color(0xFFFFFFFF), schrift: MSchriftFamilie.titel);
      }
      if (h.durch case final d?) {
        final m = tuerfeld.center - Offset(0, text / 2);
        if (d == Durchgang.treppe || z._mitschrift) {
          _maleDurchgang(c, d, m - Offset(d == Durchgang.tuer ? r.height * 0.14 : 0, 0), math.min((r.height - text) * 0.56, 5), dick: 0.36);
        } else if (d != Durchgang.offen) {
          // Nur gehört: Hier war etwas. Was es war, muss man selbst erkennen.
          c.drawLine(m - Offset(0, r.height * 0.28), m + Offset(0, r.height * 0.28), Paint()..strokeWidth = 0.6..strokeCap = StrokeCap.round..color = _tinte);
        }
      }
      if (z._mitschrift) {
        final worte = [z._zeile(l, h), if (h.text.isNotEmpty) h.text, if (h.durch != null && h.durch != Durchgang.offen) z._durch(l, h)].join(' · ');
        maleText(c, worte, Offset(r.center.dx + (schmal ? 0 : 1), r.bottom - 0.5 - text / 2), schmal ? gross : math.min(gross, (r.width - 3) / worte.length * 1.95), _tinte, breite: r.width - 1.6, zeilen: schmal ? 2 : 1, zeile: 1.1);
      }
    }
    if (falsch) c.drawRRect(rr, Paint()..color = Color.fromRGBO(200, 55, 45, 0.24 + 0.12 * math.sin(z.zeit.value * 12)));
    if (an || falsch) c.drawRRect(rr.inflate(0.3), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.5..color = falsch ? _rost : gold);
    if (i < s.fest && i > 0 || s.phase != SchrittePhase.hoeren) {
      final o = r.topRight + const Offset(-0.9, 0.9);
      c
        ..drawCircle(o, 0.95, Paint()..color = const Color(0xFF2F8A55))
        ..drawPath(Path()..moveTo(o.dx - 0.42, o.dy)..lineTo(o.dx - 0.1, o.dy + 0.35)..lineTo(o.dx + 0.46, o.dy - 0.38), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.24..color = const Color(0xFFFFFFFF));
    }
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
