import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../ermittlung/bausteine.dart' show Sprecher;
import '../game/scene/figure_painter.dart' show FigureLook;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/comic.dart';
import 'bild/stift.dart' show rastere;
import 'comic_spiel.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'zustand.dart';

/// Eine Geschichte Bild für Bild auf eine Seite kleben und jedes Bild selbst nachspielen ([ComicSpiel]).
class Comicseite extends StatefulWidget {
  const Comicseite({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.leute});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;
  final Sprecher? Function(String id)? leute;

  @override
  State<Comicseite> createState() => _ComicseiteState();
}

/// Was in einem Bild zu hören ist: bei jedem Tipp, nach jedem Zug und am Ende, dazu etwas, das unterwegs [oft] mal klingt.
typedef _Ton = ({String? tipp, String? zug, String ende, String? unterwegs, int oft});

class _ComicseiteState extends HandgriffZustand<Comicseite> {
  late final _spiel = ComicSpiel(widget.szene);

  /// Für Tests.
  ComicSpiel get spiel => _spiel;
  Comicplan get plan => _plan!;
  Comicplan? _plan;
  ui.Image? _tisch, _seite;

  /// Jedes Bild zweimal: grau auf dem Stapel und fertig auf der Seite.
  List<ui.Image> _grau = [], _bunt = [];
  Size? _groesse;
  Offset _zeiger = Offset.zero;

  /// Wo das Bild gerade ist, das groß zu sehen ist, und welches.
  Rect? _gross;
  int? _wer;

  /// Ein loses Bild am Finger, und eins, das nicht passte und zurückfliegt.
  int? _gehoben;
  ({int bild, Offset von, double t})? _zurueck;
  double _dunkel = 0, _ruhe = 0, _quietscht = 0, _haelt = 0, _schluss = 0, _taste = 0;
  bool _begonnen = false, _ende = false;

  static const _toene = <Comicmotiv, _Ton>{
    Comicmotiv.schaukasten: (tipp: null, zug: 'blatt', ende: 'blatt', unterwegs: null, oft: 0),
    Comicmotiv.brief: (tipp: null, zug: null, ende: 'zettel', unterwegs: 'hand_blatt', oft: 3),
    Comicmotiv.einstecken: (tipp: null, zug: null, ende: 'zettel', unterwegs: 'hand_blatt', oft: 2),
    Comicmotiv.schere: (tipp: null, zug: null, ende: 'zettel', unterwegs: 'regung_schere', oft: 6),
    Comicmotiv.einwurf: (tipp: null, zug: 'hand_blatt', ende: 'zettel', unterwegs: null, oft: 0),
    Comicmotiv.wiegen: (tipp: null, zug: null, ende: 'hand_blatt', unterwegs: 'regung_stoff', oft: 3),
    Comicmotiv.komma: (tipp: null, zug: 'blatt', ende: 'stiftsitz', unterwegs: null, oft: 0),
    Comicmotiv.taschentuch: (tipp: null, zug: null, ende: 'regung_seide', unterwegs: 'regung_stoff', oft: 8),
    Comicmotiv.zehen: (tipp: 'schritt_holz', zug: null, ende: 'regung_stoff', unterwegs: null, oft: 0),
    Comicmotiv.kuchen: (tipp: 'tippen', zug: null, ende: 'regung_geschirr', unterwegs: null, oft: 0),
    Comicmotiv.tuer: (tipp: null, zug: null, ende: 'tuer', unterwegs: null, oft: 0),
    Comicmotiv.liste: (tipp: null, zug: 'glocke', ende: 'zettel', unterwegs: 'tippen', oft: 18),
    Comicmotiv.seilbahn: (tipp: null, zug: null, ende: 'tuer', unterwegs: 'schritt_gras', oft: 5),
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    _wegDamit();
    _spiel.dispose();
    super.dispose();
  }

  void _wegDamit() {
    for (final b in [?_tisch, ?_seite, ..._grau, ..._bunt]) {
      b.dispose();
    }
    _grau = [];
    _bunt = [];
  }

  FigureLook? _look(String id) => switch (widget.leute?.call(id)?.look) {
    final l? => FigureLook.fromLook(l),
    _ => null,
  };

  @override
  Object? dingBei(Offset p) => _spiel.phase == Comicphase.waehlen ? _losesBei(p) : null;

  @override
  Offset get zeiger => _zeiger;

  /// Mit den Pfeiltasten soll die Tür nicht schon beim ersten Schritt quietschen.
  @override
  double get tastenTempo => _spiel.phase == Comicphase.spielen ? 17 * _mal(_plan!.spielt) : 46;

  static double _mal(Rect r) => r.width / Comicgriff.breit;
  Offset _imBild(Offset p) => (p - _plan!.spielt.topLeft) / _mal(_plan!.spielt);
  Offset _amSchirm(Offset p) => _plan!.spielt.topLeft + p * _mal(_plan!.spielt);

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    final n = _spiel.bilder.length, p = _plan = Comicplan(frei, flaeche, n), d = math.min(dichte, 2.0);
    _wegDamit();
    _tisch = rastere(pixel * d, (c) {
      c.scale(einheit * d);
      Comicmaler.tisch(c, p, widget.szene.text('ort', 'nacht'));
    });
    _seite = rastere(p.seite.inflate(_rand).size * einheit * d, (c) {
      c
        ..scale(einheit * d)
        ..translate(_rand - p.seite.left, _rand - p.seite.top);
      Comicmaler.seite(c, p);
    });
    List<ui.Image> alle(Rect r, double t) => [
      for (final b in _spiel.bilder)
        rastere(Size(_bildmass.width, _bildmass.height) * _mal(r) * einheit * d, (c) {
          c
            ..scale(_mal(r) * einheit * d)
            ..translate(-_bildmass.left, -_bildmass.top);
          Comicmaler.bild(c, b.motiv, Comicstand(t: t, schau: t, leute: _look), farbe: t);
        }),
    ];
    _grau = alle(p.lose.first, 0);
    _bunt = alle(p.feld.first, 1);
    if (_wer != null) _gross = _ziel;
    if (!_begonnen) _zeiger = p.lose[0].center;
  }

  static const _rand = 1.5;
  static final _bildmass = Comicmaler.flaeche.inflate(1.2);

  /// Wohin das große Bild gerade gehört.
  Rect? get _ziel {
    final p = _plan!;
    return switch (_spiel.phase) {
      Comicphase.waehlen when _wer == _spiel.gewaehlt && _wer != null => p.ansicht,
      Comicphase.spielen || Comicphase.schauen => p.spielt,
      // Es klebt schon, oder es liegt wieder bei den anderen.
      _ => switch (_wer) {
        null => null,
        final i when i < _spiel.geklebt => p.feld[i],
        final i => p.lose[_spiel.stapel.indexOf(i)],
      },
    };
  }

  int? _losesBei(Offset p) {
    for (final (k, i) in _spiel.stapel.indexed) {
      if (i >= _spiel.geklebt && _plan!.lose[k].inflate(0.6).contains(p)) return i;
    }
    return null;
  }

  // ------------------------------------------------------------------- Finger

  @override
  void druecke(Offset p) {
    if (!_begonnen) setState(() => _begonnen = true);
    _zeiger = p;
    _ruhe = 0;
    lebe();
    if (_spiel.phase == Comicphase.waehlen) {
      _gehoben = _losesBei(p);
    } else {
      _hoere(_spiel.druecke(_imBild(p)));
    }
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    if (_spiel.phase == Comicphase.spielen && gedrueckt) {
      final war = _spiel.t;
      _hoere(_spiel.bewege(_imBild(p)), war: war);
      if (_spiel.t > war) _ruhe = 0;
    }
    lebe();
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    final g = _gehoben;
    _gehoben = null;
    if (_spiel.phase == Comicphase.waehlen) {
      if (kurz && g != null) {
        _spiel.gewaehlt == g ? _klebe() : _nimm(g);
      } else if (g != null && gezogen) {
        if (_plan!.seite.contains(p)) {
          _nimm(g, von: p);
          _klebe();
        } else {
          _zurueck = (bild: g, von: p, t: 0);
        }
      } else if (kurz && _spiel.gewaehlt != null) {
        _plan!.ansicht.inflate(1).contains(p) ? _klebe() : _nimm(null);
      }
    } else {
      _spiel.lasse();
    }
    lebe();
  }

  @override
  void verwerfe() {
    _gehoben = null;
    _spiel.lasse();
  }

  void _nimm(int? i, {Offset? von}) {
    _spiel.nimm(i);
    if (i != null) {
      final p = _plan!, r = p.lose[_spiel.stapel.indexOf(i)];
      _wer = i;
      _gross = von == null ? r : r.shift(von - r.center);
      Haptics.selection();
      Klang.instanz.spiele('karte', laut: 0.5);
      melde(null);
    }
    setState(() {});
  }

  void _klebe() {
    final i = _spiel.gewaehlt;
    if (i == null) return;
    if (_spiel.klebe()) {
      Haptics.light();
      Klang.instanz.spiele('zettel', laut: 0.6);
      _los();
    } else {
      Haptics.medium();
      Klang.instanz.spiele('pech', laut: 0.4);
      final frueh = _spiel.bilder[i].frueh;
      melde(frueh.isEmpty ? L.of(context).handgriff_comic_frueh : frueh);
    }
    setState(() {});
    lebe();
  }

  /// Ein Bild fängt an. Wer mit Tasten spielt, hat die Hand gleich an der richtigen Stelle.
  void _los() {
    _ruhe = _quietscht = _haelt = 0;
    _wer = _spiel.geklebt;
    melde(null);
    if (zeigerSichtbar) _zeiger = _amSchirm(_wink(0));
  }

  void _hoere(Comicding? was, {double? war}) {
    final b = _spiel.bild, ton = _toene[b.motiv]!;
    void klinge(String? n, double laut, [double hoehe = 1]) => n == null ? null : Klang.instanz.spiele(n, laut: laut, tonhoehe: hoehe, spuerbar: false);
    if (ton.oft > 0 && war != null && (_spiel.t * ton.oft).floor() > (war * ton.oft).floor()) klinge(ton.unterwegs, 0.4, 0.95 + 0.1 * ((_spiel.t * ton.oft).floor() % 2));
    switch (was) {
      case Comicding.tipp:
        Haptics.selection();
        klinge(ton.tipp, 0.5, 0.94 + 0.12 * (((_spiel.t * 20).round() * 7) % 5) / 4);
      case Comicding.zug:
        Haptics.light();
        klinge(ton.zug, 0.45, 1.1);
      case Comicding.quietscht:
        Haptics.medium();
        klinge('tuer_quietsch', 0.6);
        _quietscht = 1;
        melde(widget.szene.text('quietscht', L.of(context).handgriff_comic_quietscht));
      case Comicding.geschafft:
        Haptics.medium();
        klinge(ton.tipp, 0.5);
        klinge(ton.ende, b.motiv == Comicmotiv.tuer ? 0.25 : 0.6);
        zeigeEffekt(_plan!.spielt.topRight + const Offset(-3, 3), funkeln: true);
        melde(b.gut.isEmpty ? null : b.gut);
        ruheTasten();
        setState(() {});
      case null:
    }
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    final l = L.of(context), war = _spiel.gewaehlt;
    if (_spiel.phase == Comicphase.waehlen && war != _spiel.geklebt) {
      _spiel.tipp();
      _nimm(_spiel.gewaehlt);
      melde(l.handgriff_comic_tipp_wahl);
    } else {
      _spiel.tipp();
      if (_spiel.selbst) {
        melde(l.handgriff_comic_tipp_spiel);
      } else {
        Klang.instanz.spiele('zettel', laut: 0.6);
        _los();
      }
    }
    setState(() {});
    lebe();
  }

  /// Wo die Hand des Winks zu sehen ist, [t] von null bis eins. In Bildeinheiten.
  Offset _wink(double t) => switch (_spiel.bild.motiv.griff) {
    Fuehren(:final zuege) => Offset.lerp(_spiel.ort, zuege[_spiel.zug].$2, Curves.easeInOut.transform(t))!,
    Antippen() => const Offset(20, 16),
    Reiben(:final wo) => wo.center + Offset(math.sin(t * math.pi * 2) * wo.width * 0.3, 2),
    Halten(:final wo) => wo.center + const Offset(0, 2),
  };

  String _hinweis(L l) => switch (_spiel.bild.motiv.griff) {
    Fuehren(leise: true) => l.handgriff_comic_leise,
    Fuehren() => l.handgriff_comic_fuehren,
    Antippen() => l.handgriff_comic_tippen,
    Reiben() => l.handgriff_comic_reiben,
    Halten() => l.handgriff_comic_halten,
  };

  // ---------------------------------------------------------------------- Uhr

  @override
  bool schritt(double dt) {
    final phase = _spiel.phase, zu = _spiel.fertig, ruhig = MediaQuery.disableAnimationsOf(context), war = _spiel.t;
    var lebt = false;
    double hin(double a, double b, double k) {
      final n = a + (b - a) * (1 - math.exp(-dt * (ruhig ? 30 : k)));
      if ((n - b).abs() < 0.004) return b;
      lebt = true;
      return n;
    }

    if (phase == Comicphase.spielen || phase == Comicphase.schauen) {
      _hoere(_spiel.schritt(dt), war: war);
    } else {
      _spiel.schritt(dt);
    }
    final spielt = _spiel.phase == Comicphase.spielen || _spiel.phase == Comicphase.schauen;
    _dunkel = hin(_dunkel, spielt ? 1 : 0, 7);
    _quietscht = hin(_quietscht, 0, 2.5);
    _haelt = hin(_haelt, spielt && (_spiel.greift || _spiel.selbst) && _spiel.bild.motiv.griff is Halten ? 1 : 0, 6);
    _taste = hin(_taste, spielt && gedrueckt ? 1 : 0, 14);
    if ((_gross, _ziel) case (final a?, final b?)) {
      _gross = Rect.fromLTRB(hin(a.left, b.left, 11), hin(a.top, b.top, 11), hin(a.right, b.right, 11), hin(a.bottom, b.bottom, 11));
      // Angekommen: Ab jetzt liegt dort wieder das kleine Bild.
      if (_gross == b && b != _plan!.ansicht && b != _plan!.spielt) {
        _gross = null;
        _wer = null;
      }
    }
    if (_zurueck case (:final bild, :final von, :final t)?) {
      _zurueck = t >= 1 ? null : (bild: bild, von: von, t: math.min(1, t + dt * 4));
      lebt = true;
    }
    if (_spiel.geschafft && _gross == null) _schluss = hin(_schluss, 1, 4);
    if (phase != _spiel.phase || zu != _spiel.fertig) {
      if (_spiel.geschafft && phase != Comicphase.fertig) Klang.instanz.spiele('erfolg', laut: 0.5);
      setState(() {});
    }
    _ruhe += dt;
    return lebt || spielt || _gehoben != null || _spiel.phase == Comicphase.waehlen && _spiel.geklebt == 0 && _spiel.gewaehlt == null || _spiel.geschafft && !_spiel.fertig;
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: _spiel.phase == Comicphase.spielen ? _hinweis(l) : widget.szene.text('auftrag'),
      stand: '${_spiel.geklebt + (_spiel.phase == Comicphase.schauen ? 1 : 0)} / ${_spiel.bilder.length}',
      onZurueck: widget.onZurueck,
      onTipp: _spiel.geschafft || _spiel.phase == Comicphase.schauen || _spiel.selbst && _spiel.phase == Comicphase.spielen ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldung: meldung ?? (_begonnen ? null : widget.szene.text('anfang', l.handgriff_comic_hilfe)),
      fertig: _spiel.fertig
          ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('comic-fertig'))
          : _spiel.phase == Comicphase.waehlen && _spiel.gewaehlt != null
          ? HandgriffFertig(l.handgriff_comic_kleben, _klebe, schluessel: const Key('comic-kleben'))
          : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(_spiel.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('comic-flaeche'), maler: () => _Maler(this, ruhig: MediaQuery.disableAnimationsOf(context))),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z, {required this.ruhig}) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _ComicseiteState z;
  final bool ruhig;

  ComicSpiel get spiel => z._spiel;
  Comicplan get p => z._plan!;

  void _abzug(Canvas c, ui.Image b, Rect r, {double dreht = 0}) {
    final k = _ComicseiteState._mal(r), m = _ComicseiteState._bildmass;
    c
      ..save()
      ..translate(r.center.dx, r.center.dy)
      ..rotate(dreht)
      ..drawImageRect(b, Offset.zero & Size(b.width.toDouble(), b.height.toDouble()), Rect.fromCenter(center: Offset.zero, width: m.width * k, height: m.height * k), Paint()..filterQuality = FilterQuality.medium)
      ..restore();
  }

  void _schatten(Canvas c, Rect r, double h, {double dreht = 0}) {
    c
      ..save()
      ..translate(r.center.dx + h * 0.5, r.center.dy + h)
      ..rotate(dreht)
      ..drawRect(
        Rect.fromCenter(center: Offset.zero, width: r.width * 1.03, height: r.height * 1.04),
        Paint()
          ..color = const Color(0x661A0E08)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 0.5 + h * 0.5),
      )
      ..restore();
  }

  double _schief(int i) => math.sin(i * 2.7 + 1) * 0.05;

  @override
  void paint(Canvas c, Size size) {
    final t = z.zeit.value, g = Offset.zero & size;
    c
      ..save()
      ..clipRect(g)
      ..drawImageRect(z._tisch!, Offset.zero & Size(z._tisch!.width.toDouble(), z._tisch!.height.toDouble()), g, Paint()..filterQuality = FilterQuality.medium)
      ..scale(z.einheit);
    _seite(c, t);
    for (final (k, i) in spiel.stapel.indexed) {
      if (i < spiel.geklebt || i == z._wer || i == z._gehoben && z.gezogen || z._zurueck?.bild == i) continue;
      final r = p.lose[k], unter = !ruhig && !z.finger && spiel.phase == Comicphase.waehlen && r.contains(z._zeiger);
      _schatten(c, r, unter ? 1.1 : 0.5, dreht: _schief(i));
      _abzug(c, z._grau[i], unter ? r.shift(const Offset(0, -0.5)) : r, dreht: _schief(i));
    }
    if (z._zurueck case (:final bild, :final von, :final t)?) {
      final r = p.lose[spiel.stapel.indexOf(bild)];
      _abzug(c, z._grau[bild], r.shift(Offset.lerp(von - r.center, Offset.zero, Curves.easeOut.transform(t))!), dreht: _schief(bild));
    }
    if (z._dunkel > 0) c.drawRect(Offset.zero & p.g, Paint()..color = Color.fromRGBO(16, 10, 14, 0.62 * z._dunkel));
    if ((z._gross, z._wer) case (final r?, final i?)) _grosses(c, r, i, t);
    if (z._gehoben case final i? when z.gezogen) {
      final r = Rect.fromCenter(center: z._zeiger, width: p.lose.first.width * 1.15, height: p.lose.first.height * 1.15);
      _schatten(c, r, 1.8);
      _abzug(c, z._grau[i], r, dreht: _schief(i) * 0.4);
    }
    if (z.zeigerSichtbar && !spiel.geschafft) maleZeiger(c, z._zeiger, an: z.dingBei(z._zeiger) != null);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  void _seite(Canvas c, double t) {
    final u = Curves.easeInOut.transform(z._schluss), s = p.seite;
    c.save();
    if (u > 0) {
      final r = Rect.lerp(s, p.schluss, u)!;
      c
        ..translate(r.left, r.top)
        ..scale(r.width / s.width)
        ..translate(-s.left, -s.top);
    }
    final b = z._seite!;
    c.drawImageRect(b, Offset.zero & Size(b.width.toDouble(), b.height.toDouble()), s.inflate(_ComicseiteState._rand), Paint()..filterQuality = FilterQuality.medium);
    for (var i = 0; i < spiel.geklebt; i++) {
      if (i != z._wer) _abzug(c, z._bunt[i], p.feld[i], dreht: _schief(i + 3) * 0.16);
    }
    if (spiel.phase == Comicphase.waehlen && spiel.gewaehlt == null) Comicmaler.naechstes(c, p.feld[spiel.geklebt], ruhig ? 0.6 : 0.5 + 0.5 * math.sin(t * 3));
    c.restore();
  }

  /// Das eine Bild, das groß zu sehen ist: zum Ansehen, zum Spielen oder auf dem Weg an seinen Platz.
  void _grosses(Canvas c, Rect r, int i, double t) {
    final k = _ComicseiteState._mal(r), b = spiel.bilder[i], dran = z._dunkel > 0 && i == spiel.geklebt && (spiel.phase == Comicphase.spielen || spiel.phase == Comicphase.schauen);
    final klebt = i < spiel.geklebt, schau = klebt ? 1.0 : spiel.schau * (dran ? 1 : 0), liegt = !dran && !klebt;
    _schatten(c, r, 1.4);
    c
      ..save()
      ..translate(r.left, r.top)
      ..scale(k);
    final unten = dran && z.gedrueckt || z._taste > 0.5;
    Comicmaler.bild(
      c,
      b.motiv,
      Comicstand(
        t: klebt ? 1 : (dran ? spiel.t : 0),
        zeit: ruhig ? 0 : t,
        ort: dran && spiel.phase == Comicphase.spielen ? spiel.ort : null,
        hand: unten && dran && spiel.phase == Comicphase.spielen ? spiel.hand : null,
        haelt: z._haelt,
        quietscht: z._quietscht,
        schau: schau,
        leute: z._look,
      ),
    );
    if (dran && spiel.phase == Comicphase.spielen && !spiel.selbst && !z.gedrueckt && z._ruhe > 0.6) {
      final zug = b.motiv.griff is Fuehren || b.motiv.griff is Reiben, u = (z._ruhe - 0.6) % 2.2 / 2.2;
      if (zug && !ruhig) Comicmaler.spur(c, [for (var n = 0; n < 9; n++) z._wink(((u - n * 0.022) * 1.35).clamp(0.0, 1.0))], u > 0.86 ? (1 - u) / 0.14 : 1);
      Comicmaler.ring(c, z._wink(0), ruhig ? 0.3 : t);
    }
    c.restore();
    // Der Satz zum Bild: beim Ansehen darunter, danach auf dem Bild.
    final nah = liegt ? (1 - (r.width - p.ansicht.width).abs() / p.ansicht.width * 4).clamp(0.0, 1.0) : 0.0, grad = p.hoch ? 3.1 : (p.frei.height < 32 ? 2.6 : 2.7);
    if (nah > 0) Comicmaler.kasten(c, b.text, Offset(p.ansicht.center.dx, r.bottom - 0.4), p.seite.width - 1, grad, a: nah);
    if (dran && spiel.phase == Comicphase.schauen) {
      // Hochkant ist über dem Bild noch Platz, quer sitzt der Kasten auf dem oberen Rand.
      final hoch = p.hoch ? Comicmaler.kasten(c, b.text, Offset.zero, r.width - 2, grad, a: 0) - 1.6 : 0.6;
      Comicmaler.kasten(c, b.text, Offset(r.center.dx, r.top - hoch), r.width - 2, grad, a: (spiel.schau * 5).clamp(0.0, 1.0));
    }
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
