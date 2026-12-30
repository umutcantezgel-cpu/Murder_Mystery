import 'dart:async';
import 'dart:math' as math;

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart';

import '../game/game_view.dart' show WeltVorhang, weltKulisse;
import '../game/iso_math.dart';
import '../game/mordakte_game.dart';
import '../game/szenen_erweiterung.dart' show SzenenRand, SzenenUmgebung;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../party/daten.dart';
import '../stil/schonung.dart';
import '../stil/stil.dart';
import '../ui/haptics.dart';
import '../ui/widgets/portrait.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'tathergang_buehne.dart';
import 'tathergang_spiel.dart';
import 'zustand.dart';

/// Den Tathergang nachstellen: Für jede Uhrzeit bekommt jede Figur ihren Platz
/// im echten Raum. „Abspielen“ lässt sie gehen, bis etwas nicht stimmen kann.
class Tathergang extends StatefulWidget {
  const Tathergang({super.key, required this.szene, required this.daten, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final PartyDaten daten;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Tathergang> createState() => _TathergangState();
}

class _TathergangState extends HandgriffZustand<Tathergang> {
  late final TathergangSpiel _spiel = TathergangSpiel(widget.szene);
  late final TathergangBuehne _buehne;
  late final MordakteGame _game;
  final Map<String, String> _platzNamen = {};
  final Map<String, LookDef> _looks = {};
  final Map<String, String> _namen = {};

  Offset _zeiger = Offset.zero;
  String? _zug, _platz;
  bool _begonnen = false, _aussagen = false, _ende = false, _spielt = false;
  Timer? _naechster, _funkelt;

  @override
  void initState() {
    super.initState();
    final g = widget.daten.kanon.graph, raster = TileGrid(widget.daten.szenario.map), plaetze = <String, Offset>{};
    Offset frei(double x, double y) {
      if (raster.canStand(x, y, Tuning.playerRadius)) return Offset(x, y);
      for (var r = 1; r < 5; r++) {
        for (var i = 0; i < 8; i++) {
          final p = Offset(x + math.cos(i * math.pi / 4) * r * 0.5, y + math.sin(i * math.pi / 4) * r * 0.5);
          if (raster.canStand(p.dx, p.dy, Tuning.playerRadius)) return p;
        }
      }
      return Offset(x, y);
    }

    Offset? lies(Map<String, Object?> p) => switch (g.orte[p.text('ort')]) {
      final o? => frei(o.x, o.y),
      _ => p['x'] is num ? frei(p.zahl('x'), p.zahl('y')) : null,
    };
    for (final p in widget.szene.liste('plaetze')) {
      final id = p.text('id', p.text('ort'));
      plaetze[id] = lies(p) ?? Offset.zero;
      _platzNamen[id] = p.text('name', g.orte[p.text('ort')]?.name ?? '');
    }
    Offset stelle(String feld) => switch (widget.szene[feld]) {
      final String ort when g.orte[ort] != null => frei(g.orte[ort]!.x, g.orte[ort]!.y),
      final Map<Object?, Object?> m => lies(m.cast()) ?? plaetze.values.first,
      _ => plaetze.values.last,
    };
    _buehne = TathergangBuehne(widget.daten, plaetze: plaetze, tuer: stelle('tuer'), tag: widget.szene['licht'] == 'tag', ohne: {...widget.szene.worte('ohne')});
    _game = MordakteGame(session: _buehne)
      ..umgebung = SzenenUmgebung.nacht
      ..darfLeihen = true;
    for (final id in _spiel.figuren) {
      final f = widget.daten.kanon.figur(id);
      if (f == null) continue;
      _looks[id] = LookDef.fromJson(renderLook(f));
      _namen[id] = f['name'] as String? ?? id;
    }
    _zeige();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _buehne.bewegungReduziert = MediaQuery.disableAnimationsOf(context);
    lebe();
  }

  @override
  void dispose() {
    _naechster?.cancel();
    _funkelt?.cancel();
    _game.dispose();
    unawaited(_buehne.dispose());
    _spiel.dispose();
    super.dispose();
  }

  void _zeige() => _buehne.stelle(_spiel.moment.stellung, _spiel.moment.haltung);

  // Die Kreise folgen der Kamera, darum läuft die Uhr hier immer.
  @override
  bool schritt(double dt) {
    if (_spielt && !_buehne.inBewegung && _naechster == null) _naechster = Timer(const Duration(milliseconds: 900), _weiterSpielen);
    return true;
  }

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_zeiger == Offset.zero) _zeiger = frei.center;
    final r = SzenenRand(oben: frei.top * einheit + 34 + _kopfZugabe(context), unten: pixel.height - frei.bottom * einheit + _leistenHoehe(context), links: 6, rechts: 6);
    if (_game.sichtRand != r) _game.sichtRand = r;
    _frei = Rect.fromLTRB(r.links + 8, r.oben + 8, pixel.width - r.rechts - 8, math.max(r.oben + 60, pixel.height - r.unten - 8));
    _buehne
      ..sicht = _frei.size
      ..nah = (pixel.shortestSide / (7.2 * Iso.tileW) * 0.72).clamp(0.7, 2.0);
  }

  /// Der Teil des Bildes, in dem der Schauplatz zu sehen ist, in Bildpunkten.
  Rect _frei = Rect.zero;

  /// Die Kamera folgt dem Zeiger: oben im Bild sieht man das obere Ende des Schauplatzes, unten das untere.
  void _schau(Offset p) {
    if (_frei.isEmpty) return;
    double t(double wo, double von, double weite) => (((wo - von) / weite - 0.14) / 0.72).clamp(0.0, 1.0);
    _buehne.blick = Offset(t(p.dx, _frei.left, _frei.width), t(p.dy, _frei.top, _frei.height));
  }

  /// Was eine größere Schrift an Höhe dazu braucht: oben der Auftrag, in der Leiste Namen und Uhrzeiten.
  static double _kopfZugabe(BuildContext context) => math.max(0, MediaQuery.textScalerOf(context).scale(14) - 14) * 2.6;
  static double _namenHoehe(BuildContext context) => 70 + math.max(0, MediaQuery.textScalerOf(context).scale(11) - 11) * 1.4;
  static double _leistenHoehe(BuildContext context) => 48 + _namenHoehe(context) + math.max(0, MediaQuery.textScalerOf(context).scale(13) - 13) * 1.4;

  Offset _aufBild(Offset kachel) => _game.worldToScreen(kachel.dx, kachel.dy);

  /// Wo jeder Platz im Bild steht. Was gerade außerhalb liegt, wartet mit seinem Namen am Rand.
  Map<String, ({Offset ort, bool drin})> _marken() {
    final aus = <String, ({Offset ort, bool drin})>{}, oben = <String>[], unten = <String>[], wandert = _buehne.wandert;
    _buehne.plaetze.forEach((id, k) {
      final o = _aufBild(k);
      final hoch = wandert && o.dy < _frei.top + 56, tief = wandert && o.dy > _frei.bottom - 26;
      if (hoch) oben.add(id);
      if (tief) unten.add(id);
      aus[id] = (ort: Offset(o.dx.clamp(_frei.left + 40, math.max(_frei.left + 40, _frei.right - 40)), hoch ? _frei.top + 30 : (tief ? _frei.bottom - 12 : o.dy)), drin: !hoch && !tief);
    });
    // Am Rand rücken die Namen auseinander.
    for (final reihe in [oben, unten]) {
      reihe.sort((a, b) => aus[a]!.ort.dx.compareTo(aus[b]!.ort.dx));
      for (var i = 1; i < reihe.length; i++) {
        final vor = aus[reihe[i - 1]]!.ort, o = aus[reihe[i]]!.ort;
        if (o.dx - vor.dx < 116) aus[reihe[i]] = (ort: Offset(vor.dx + 116, o.dy), drin: false);
      }
    }
    return aus;
  }

  /// Der Platz unter dem Bildpunkt [p].
  String? _platzBei(Offset p, {double weite = 46}) {
    String? bester;
    var d = weite;
    _marken().forEach((id, m) {
      // Auch der Kopf der Figur zählt, nicht nur der Kreis am Boden.
      final o = m.ort, a = math.min((o - p).distance, m.drin ? (o - const Offset(0, 34) - p).distance : double.infinity);
      if (a < d) {
        d = a;
        bester = id;
      }
    });
    return bester;
  }

  String? _figurAuf(String? platz) => _spiel.moment.stellung.entries.where((e) => e.value == platz).firstOrNull?.key;

  @override
  void druecke(Offset p) {
    if (_spielt) return _buehne.eile();
    _zeiger = p;
    _zug = _figurAuf(_platzBei(p * einheit));
    if (_zug != null) {
      Haptics.selection();
      setState(() => _spiel.waehle(_zug!));
    }
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    if (_inLeiste) setState(() => _inLeiste = false);
    if (!_spielt) _schau(p * einheit);
    _platz = _spielt ? null : _platzBei(p * einheit);
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    final f = _zug;
    _zug = null;
    if (_spielt || _zu) return;
    final ziel = _platzBei(p * einheit);
    if (kurz) {
      // Angetippt: die gewählte Figur hierher, oder die stehende wählen.
      if (f != null || ziel == null || _spiel.figur == null) return;
      if (finger) _buehne.schauAuf(ziel);
      _setze(_spiel.figur!, ziel);
    } else if (f != null) {
      _setze(f, ziel);
    }
  }

  // --- Tasten: Die Pfeile springen von Platz zu Platz, unter dem letzten liegt die Reihe der Figuren.

  bool _inLeiste = false;

  /// Der nächste Platz von [von] aus in Richtung [d] (Bildrichtung).
  String? _nachbar(String von, Offset d) {
    Offset bild(String id) => Iso.toScreen(_buehne.plaetze[id]!.dx, _buehne.plaetze[id]!.dy);
    final o = bild(von);
    String? bester;
    var wert = double.infinity;
    for (final id in _buehne.plaetze.keys) {
      if (id == von) continue;
      final v = bild(id) - o, vor = v.dx * d.dx + v.dy * d.dy, quer = (v.dx * d.dy - v.dy * d.dx).abs();
      if (vor < 1 || quer > vor * 3) continue;
      final w = vor + quer * 1.8;
      if (w < wert) {
        wert = w;
        bester = id;
      }
    }
    return bester;
  }

  /// Der Vorhang ist noch zu: Was man jetzt drückt, sähe man nicht.
  bool get _zu => Schonung.an && !_game.bereit.value;

  /// Alle stehen, und die Gewählte steht genau hier: Dann führt E weiter, erst durch die Uhrzeiten, dann zum Abspielen.
  bool get _stehtSchon => !_inLeiste && _platz != null && _spiel.figuren.every(_spiel.moment.stellung.containsKey) && _spiel.moment.stellung[_spiel.figur] == _platz;

  bool _tastatur(KeyEvent e) {
    final k = e.logicalKey, pfeil = handgriffPfeile.contains(k);
    if (!pfeil && !handgriffDruck.contains(k)) return verarbeiteTaste(e);
    if (_spielt && !pfeil && e is KeyDownEvent) _buehne.eile();
    if (_spielt || _zu || e is KeyUpEvent || (!pfeil && e is! KeyDownEvent)) return true;
    final d = switch (k) {
      LogicalKeyboardKey.arrowLeft => const Offset(-1, 0),
      LogicalKeyboardKey.arrowRight => const Offset(1, 0),
      LogicalKeyboardKey.arrowUp => const Offset(0, -1),
      _ => const Offset(0, 1),
    };
    finger = false;
    if (_inLeiste) {
      if (!pfeil || d.dy < 0) {
        setState(() => _inLeiste = false);
      } else if (d.dx != 0) {
        final f = _spiel.figuren, i = f.indexOf(_spiel.figur ?? f.first);
        Haptics.selection();
        setState(() => _spiel.waehle(f[(i + d.dx.toInt()) % f.length]));
      }
    } else if (_platz == null) {
      // Der erste Druck zeigt nur, wo man ist.
      final m = _frei.center, marken = _marken();
      _platz = marken.keys.reduce((a, b) => (marken[a]!.ort - m).distance <= (marken[b]!.ort - m).distance ? a : b);
    } else if (pfeil) {
      final n = _nachbar(_platz!, d);
      if (n != null) {
        Haptics.selection();
        _platz = n;
      } else if (d.dy > 0) {
        Haptics.selection();
        setState(() => _inLeiste = true);
      }
    } else if (_stehtSchon) {
      _spiel.nr < _spiel.momente.length - 1 ? _geheZu(_spiel.nr + 1) : _abspielen();
    } else if (_spiel.figur case final f? when !_spiel.moment.stellung.containsKey(f)) {
      _setze(f, _platz);
    } else if (_figurAuf(_platz) case final f?) {
      Haptics.selection();
      // Steht die Gewählte schon hier, kommt die nächste dran, die noch fehlt.
      final fehlt = _spiel.figuren.where((g) => !_spiel.moment.stellung.containsKey(g)).firstOrNull;
      setState(() => _spiel.waehle(_spiel.moment.stellung[_spiel.figur] == _platz ? fehlt ?? f : f));
    } else if (_spiel.figur case final f?) {
      _setze(f, _platz);
    }
    if (_platz case final p?) _buehne.schauAuf(p);
    lebe();
    return true;
  }

  void _setze(String f, String? platz) {
    if (_spiel.moment.stellung[f] == platz) return;
    Haptics.light();
    Klang.instanz.spiele('figur', laut: 0.7, tonhoehe: platz == null ? 0.85 : 1);
    setState(() {
      _begonnen = true;
      _spiel.setze(f, platz);
    });
    melde(null);
    _zeige();
  }

  void _geheZu(int nr) {
    if (_spielt || nr < 0 || nr >= _spiel.momente.length) return;
    Klang.instanz.spiele('tippen', varianten: 3, laut: 0.4);
    _buehne.widerspricht = null;
    setState(() => _spiel.geheZu(nr));
    melde(null);
    _zeige();
  }

  void _abspielen() {
    if (_spielt) return;
    Klang.instanz.spiele('blatt', laut: 0.5);
    for (var i = 0; i < _spiel.momente.length; i++) {
      if (!_spiel.momente[i].gesehen) _spiel.geheZu(i);
    }
    _buehne
      ..widerspricht = null
      ..spielt = true;
    melde(null);
    setState(() {
      _spielt = true;
      _begonnen = true;
      _spiel.nr = _spiel.anfang;
    });
    _zeige();
    lebe();
  }

  /// Ein Augenblick steht: prüfen, dann gehen alle weiter.
  void _weiterSpielen() {
    _naechster = null;
    if (!mounted || !_spielt) return;
    final nr = _spiel.nr, e = _spiel.pruefe(nr);
    if (e != null) {
      final l = L.of(context), m = _spiel.moment, name = _namen[e.figur] ?? e.figur;
      Haptics.heavy();
      Klang.instanz.spiele('stempel', laut: 0.6);
      _buehne
        ..widerspricht = e.figur
        ..spielt = false;
      if (_spiel.moment.stellung[e.figur] case final p?) _buehne.schauAuf(p);
      setState(() {
        _spielt = false;
        _spiel
          ..merke(nr, einwand: e.art)
          ..waehle(e.figur);
      });
      melde(
        e.art == Einwand.fehlt
            ? l.handgriff_tat_fehlt(m.zeit, name)
            : m.einwaende[e.figur] ?? (e.art == Einwand.woanders ? l.handgriff_tat_woanders(m.zeit, name) : l.handgriff_tat_nichthier(m.zeit, name)),
      );
      return;
    }
    if (nr == _spiel.momente.length - 1) {
      Haptics.heavy();
      Klang.instanz.spiele('erfolg', laut: 0.7);
      setState(() {
        _spielt = false;
        _spiel.merke(nr);
        _ende = true;
      });
      return;
    }
    setState(() => _spiel.nr = nr + 1);
    _buehne.geheZu(_spiel.moment.stellung, _spiel.moment.haltung);
  }

  void _tipp() {
    if (_spielt) return;
    final t = _spiel.tipp(), l = L.of(context);
    if (t == null) return;
    setState(() => _begonnen = true);
    _zeige();
    final name = _namen[t.figur] ?? t.figur;
    melde(t.platz == null ? l.handgriff_tipp_weg(name) : l.handgriff_tipp_figur(name));
    if (t.platz case final p?) {
      // Erst fährt die Kamera hin, dann funkelt es.
      _buehne.schauAuf(p);
      _funkelt?.cancel();
      _funkelt = Timer(Duration(milliseconds: _buehne.bewegungReduziert ? 0 : 420), () => mounted ? zeigeEffekt(_aufBild(_buehne.plaetze[p]!) / einheit, funkeln: true) : null);
    }
  }

  @override
  bool taste(KeyEvent e) {
    if (e is! KeyDownEvent || (e.logicalKey != LogicalKeyboardKey.delete && e.logicalKey != LogicalKeyboardKey.backspace)) return false;
    if (_spiel.figur case final f?) _setze(f, null);
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), aussagen = widget.szene.worte('aussagen');
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag'),
      onZurueck: widget.onZurueck,
      onTipp: _spielt ? null : _tipp,
      onTaste: _tastatur,
      tasten: _spielt ? [HandgriffTaste.druck(l.handgriff_tasten_weiter)] : [HandgriffTaste(l.handgriff_tasten_waehlen), HandgriffTaste.druck(_stehtSchon ? l.handgriff_tasten_weiter : l.handgriff_tasten_hinstellen), HandgriffTaste(l.handgriff_tasten_uhrzeit, taste: l.handgriff_taste_blaettern, pad: 'LB RB')],
      onBlaettern: (um) => _geheZu(_spiel.nr + um),
      meldung: meldung ?? (_begonnen ? null : l.handgriff_tat_hilfe),
      werkzeuge: [
        if (aussagen.isNotEmpty) HandgriffWerkzeug(l.handgriff_tat_aussagen, Icons.format_quote_rounded, gewaehlt: false, onTap: () => _spielt ? null : setState(() => _aussagen = true)),
      ],
      fertig: _spielt ? null : HandgriffFertig(l.handgriff_tat_los, _abspielen, schluessel: const Key('tathergang-los')),
      auflage: _aussagen
          ? HandgriffAuflage(titel: l.handgriff_tat_aussagen, zettel: aussagen, knopf: l.handgriff_weiter, onKnopf: () => setState(() => _aussagen = false))
          : _ende
          ? HandgriffAuflage(titel: l.handgriff_tat_stimmt, text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(_spiel.ergebnis))
          : null,
      leiste: _Leiste(spiel: _spiel, looks: _looks, namen: _namen, ruht: _spielt, gewaehlt: _inLeiste, onMoment: _geheZu, onFigur: (f) => setState(() => _spiel.waehle(f)), onZiehen: (o) {
        _schau(o);
        _platz = _platzBei(o);
      }, onAblegen: (f, o) {
        _platz = null;
        // Neben der Bühne losgelassen heißt: weg aus dem Raum.
        _setze(f, _platzBei(o));
      }),
      szene: Stack(
        fit: StackFit.expand,
        children: [
          IgnorePointer(child: GameWidget(key: ObjectKey(_game), game: _game, autofocus: false)),
          if (Schonung.an) WeltVorhang(bereit: _game.bereit, child: ColoredBox(color: _game.backgroundColor(), child: weltKulisse(context))),
          spielflaeche(
            flaechenKey: const Key('tathergang-flaeche'),
            cursor: _spielt ? SystemMouseCursors.basic : SystemMouseCursors.click,
            maler: () => _TatMaler(this, MediaQuery.paddingOf(context).top + HandgriffRahmen.oben + _kopfZugabe(context)),
          ),
        ],
      ),
    );
  }
}

/// Unten: die Figuren zum Aufstellen und die Zeitleiste.
class _Leiste extends StatelessWidget {
  const _Leiste({required this.spiel, required this.looks, required this.namen, required this.ruht, required this.gewaehlt, required this.onMoment, required this.onFigur, required this.onZiehen, required this.onAblegen});

  final TathergangSpiel spiel;
  final Map<String, LookDef> looks;
  final Map<String, String> namen;
  final bool ruht;

  /// Die Pfeiltasten wählen gerade hier unten.
  final bool gewaehlt;
  final ValueChanged<int> onMoment;
  final ValueChanged<String> onFigur;
  final ValueChanged<Offset> onZiehen;
  final void Function(String figur, Offset ort) onAblegen;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), s = MSchrift.von(context);
    Widget kopf(String id, double g, {bool hell = false}) => Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: MRoh.schwarz,
        border: Border.all(color: hell ? f.akzentHell : f.papier.withValues(alpha: 0.45), width: hell ? 2.5 : 1),
        boxShadow: [if (hell) BoxShadow(color: f.akzent.withValues(alpha: gewaehlt ? 1 : 0.6), blurRadius: gewaehlt ? 20 : 12, spreadRadius: gewaehlt ? 3 : 0)],
      ),
      child: Portrait(look: looks[id]!, size: g, circle: true),
    );
    return SizedBox(
      height: _TathergangState._leistenHoehe(context) - 6,
      child: Column(
        children: [
          SizedBox(
            height: _TathergangState._namenHoehe(context),
            child: Center(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: MMass.s12),
                child: Row(
                  children: [
                    for (final id in spiel.figuren)
                      if (looks[id] != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          child: Semantics(
                            button: true,
                            selected: spiel.figur == id,
                            label: namen[id],
                            excludeSemantics: true,
                            child: Draggable<String>(
                              data: id,
                              maxSimultaneousDrags: ruht ? 0 : 1,
                              affinity: Axis.vertical,
                              dragAnchorStrategy: pointerDragAnchorStrategy,
                              feedback: FractionalTranslation(translation: const Offset(-0.5, -0.9), child: kopf(id, 58, hell: true)),
                              childWhenDragging: Opacity(opacity: 0.25, child: kopf(id, 46)),
                              onDragStarted: () {
                                Haptics.selection();
                                onFigur(id);
                              },
                              onDragUpdate: (d) => onZiehen(d.globalPosition),
                              onDragEnd: (d) => onAblegen(id, d.offset),
                              child: GestureDetector(
                                key: ValueKey('tatfigur-$id'),
                                onTap: ruht ? null : () => onFigur(id),
                                child: Opacity(
                                  opacity: spiel.moment.stellung.containsKey(id) && spiel.figur != id ? 0.5 : 1,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Transform.scale(scale: gewaehlt && spiel.figur == id ? 1.12 : 1, child: kopf(id, 46, hell: spiel.figur == id && !ruht)),
                                      Text(namen[id] ?? '', maxLines: 1, style: s.leise.copyWith(fontSize: 11, height: 1.3, color: f.papier)),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Row(
                children: [
                  for (final (i, m) in spiel.momente.indexed)
                    Expanded(
                      child: InkWell(
                        key: ValueKey('tatzeit-$i'),
                        onTap: ruht ? null : () => onMoment(i),
                        child: CustomPaint(
                          painter: _Zeitpunkt(
                            erster: i == 0,
                            letzter: i == spiel.momente.length - 1,
                            jetzt: i == spiel.nr,
                            farbe: m.falsch ? f.gefahr : (m.stimmt ? f.erfolg : (i == spiel.nr ? f.akzentHell : f.papierLeise)),
                            linie: f.papierLeise.withValues(alpha: 0.4),
                          ),
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: Text(m.zeit, maxLines: 1, style: s.marke.copyWith(fontSize: 13, color: i == spiel.nr ? f.akzentHell : f.papierLeise)),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Zeitpunkt extends CustomPainter {
  _Zeitpunkt({required this.erster, required this.letzter, required this.jetzt, required this.farbe, required this.linie});

  final bool erster, letzter, jetzt;
  final Color farbe, linie;

  @override
  void paint(Canvas c, Size s) {
    final o = Offset(s.width / 2, 11), p = Paint()..strokeWidth = 2..color = linie;
    c
      ..drawLine(Offset(erster ? o.dx : 0, o.dy), Offset(letzter ? o.dx : s.width, o.dy), p)
      ..drawCircle(o, jetzt ? 8 : 5.5, Paint()..color = MRoh.schwarz)
      ..drawCircle(o, jetzt ? 6 : 4, Paint()..color = farbe);
    if (jetzt) c.drawCircle(o, 8.5, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.5..color = farbe);
  }

  @override
  bool shouldRepaint(_Zeitpunkt alt) => alt.farbe != farbe || alt.jetzt != jetzt || alt.erster != erster || alt.letzter != letzter;
}

/// Kreidekreise am Boden mit ihren Namen, oben die Uhrzeit des Augenblicks.
class _TatMaler extends CustomPainter {
  _TatMaler(this.z, this.oben) : super(repaint: z.zeit);

  final _TathergangState z;
  final double oben;

  /// [nicht]: Dort steht schon etwas, dann rückt dieser Text darunter und kommt selbst dazu.
  static void _text(Canvas c, String t, Offset mitte, TextStyle stil, {double breite = 120, bool grund = false, List<Rect>? nicht}) {
    final p = TextPainter(text: TextSpan(text: t, style: stil), textAlign: TextAlign.center, textDirection: TextDirection.ltr, maxLines: 2, ellipsis: '…')..layout(maxWidth: breite);
    var o = mitte - Offset(p.width / 2, 0);
    if (nicht != null) {
      Rect feld() => Rect.fromLTWH(o.dx - 6, o.dy - 2, p.width + 12, p.height + 4);
      for (final r in [...nicht]..sort((a, b) => a.top.compareTo(b.top))) {
        if (feld().overlaps(r)) o = Offset(o.dx, r.bottom + 3);
      }
      nicht.add(feld());
    }
    if (grund) c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(o.dx - 6, o.dy - 2, p.width + 12, p.height + 4), const Radius.circular(5)), Paint()..color = const Color(0xA607060A));
    p
      ..paint(c, o)
      ..dispose();
  }

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, m = s.moment;
    const kreide = Color(0xFFF3EAD6), gold = Color(0xFFFFC25A), rot = Color(0xFFE0563F);
    final zoom = (z._aufBild(const Offset(1, 0)) - z._aufBild(Offset.zero)).distance;
    if (!z._spielt && z._game.bereit.value) {
      final marken = z._marken(), hierBei = z._inLeiste ? null : z._platz;
      marken.forEach((id, wo) {
        if (!wo.drin) return;
        final o = wo.ort, belegt = m.stellung.containsValue(id), hier = id == hierBei;
        final falsch = z._buehne.widerspricht != null && m.stellung[z._buehne.widerspricht] == id;
        final farbe = falsch ? rot : (hier ? gold : kreide), b = zoom * 1.05;
        final r = Rect.fromCenter(center: o, width: b, height: b / 2);
        if (hier) c.drawOval(r, Paint()..color = gold.withValues(alpha: 0.22));
        // Kreide: gestrichelt, leicht unruhig.
        final stift = Paint()..style = PaintingStyle.stroke..strokeWidth = hier || falsch ? 2.6 : 1.8..strokeCap = StrokeCap.round..color = farbe.withValues(alpha: belegt && !hier && !falsch ? 0.4 : 0.9);
        for (var i = 0; i < 12; i++) {
          c.drawArc(r, i * math.pi / 6 + 0.05 * math.sin(i * 2.3), math.pi / 9, false, stift);
        }
      });
      final belegt = <Rect>[];
      marken.forEach((id, wo) {
        final o = wo.ort, farbe = id == hierBei ? gold : kreide;
        final stil = TextStyle(fontFamily: MSchriftFamilie.ui, fontSize: zoom > 60 ? 13.5 : 11.5, height: 1.15, fontWeight: FontWeight.w600, color: farbe);
        if (wo.drin) return _text(c, z._platzNamen[id] ?? '', o + Offset(0, zoom * 0.3), stil, breite: 110, grund: true, nicht: belegt);
        // Außerhalb: ein Pfeil dorthin und der Name.
        final hoch = o.dy < z._frei.center.dy, y = o.dy + (hoch ? -8.0 : 8);
        c.drawPath(Path()..moveTo(o.dx - 7, y)..lineTo(o.dx + 7, y)..lineTo(o.dx, y + (hoch ? -7 : 7))..close(), Paint()..color = farbe);
        _text(c, z._platzNamen[id] ?? '', o + Offset(0, hoch ? -3 : -12), stil, breite: 110, grund: true);
      });
    }
    final uhr = TextStyle(fontFamily: MSchriftFamilie.titel, fontSize: 30, fontWeight: FontWeight.w700, color: gold, shadows: const [Shadow(color: Color(0xE6000000), blurRadius: 10)]);
    _text(c, m.zeit, Offset(size.width / 2, oben - 6), uhr, breite: size.width - 40);
    if (m.text.isNotEmpty) _text(c, m.text, Offset(size.width / 2, oben + 34), TextStyle(fontFamily: MSchriftFamilie.lesen, fontSize: 15, height: 1.25, color: kreide, shadows: const [Shadow(color: Color(0xE6000000), blurRadius: 8)]), breite: math.min(size.width - 48, 460), grund: true);
    c
      ..save()
      ..scale(z.einheit);
    maleEffekte(c, z.effekte, z.zeit.value);
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger);
    c.restore();
  }

  @override
  bool shouldRepaint(_TatMaler alt) => true;
}
