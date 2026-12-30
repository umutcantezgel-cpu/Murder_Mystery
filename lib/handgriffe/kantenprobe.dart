import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/kantenprobe.dart';
import 'handgriff.dart';
import 'kantenprobe_spiel.dart';
import 'rahmen.dart';
import 'vorleser.dart';
import 'zustand.dart';

/// Papier schneiden, reißen und falten, bis die eigene Kante aussieht wie die alte ([KantenSpiel]).
class Kantenprobe extends StatefulWidget {
  const Kantenprobe({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Kantenprobe> createState() => _KantenprobeState();
}

class _KantenprobeState extends HandgriffZustand<Kantenprobe> {
  late final _spiel = KantenSpiel(widget.szene);

  /// Für Tests.
  KantenSpiel get spiel => _spiel;
  Kantenplan get plan => _plan!;

  Kantenplan? _plan;
  Kantenmaler? _maler;
  Size? _groesse;

  Offset _zeiger = Offset.zero;
  bool _begonnen = false, _ende = false, _zieht = false, _gefahren = false, _verglichen = false;
  int? _fach;
  bool _aufKarte = false;
  Offset? _hand;

  /// Was eben abgetrennt wurde, fällt noch herunter.
  Kantenform? _gefallen, _arbeit;
  String _gefallenText = '';
  double _y = 0, _xAlt = 9;

  @override
  void dispose() {
    _maler?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  @override
  double get tastenTempo => 34;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    _maler?.dispose();
    final p = _plan = Kantenplan(frei, flaeche, _spiel), l = L.of(context);
    _maler = Kantenmaler(
      p,
      _spiel,
      dichte: math.min(einheit * math.min(dichte, 2.4), 2600 / flaeche.longestSide),
      namen: {
        Kantenart.schere: l.handgriff_kantenprobe_schere,
        Kantenart.messer: l.handgriff_kantenprobe_messer,
        Kantenart.lineal: l.handgriff_kantenprobe_lineal,
        Kantenart.hand: l.handgriff_kantenprobe_hand,
        Kantenart.falz: l.handgriff_kantenprobe_falz,
        Kantenart.wasser: l.handgriff_kantenprobe_wasser,
        Kantenart.zacken: l.handgriff_kantenprobe_zacken,
        Kantenart.kranich: l.handgriff_kantenprobe_kranich,
        Kantenart.fisch: l.handgriff_kantenprobe_fisch,
        Kantenart.stick: l.handgriff_kantenprobe_stick,
        Kantenart.gebiss: l.handgriff_kantenprobe_gebiss,
      },
    );
    if (!_begonnen) _zeiger = p.geraet(0);
  }

  String get _text => _spiel.wiederholt ? _spiel.nochmal[_spiel.gemacht] : '';

  /// Die Kante, die gerade entsteht.
  Kantenform? get _entsteht {
    final w = _spiel.werkzeug;
    if (w == null || _spiel.fort <= 0) return null;
    if (_arbeit?.art != w) _arbeit = Kantenform(w, 40 + w.index);
    return _arbeit;
  }

  @override
  void druecke(Offset p) {
    _zeiger = p;
    if (!_begonnen) setState(() => _begonnen = true);
    lebe();
    final plan = _plan!, s = _spiel;
    _fach = null;
    if (s.geschafft || s.laeuft) return;
    if (plan.blatt.inflate(3 * plan.m).contains(p)) {
      if (s.werkzeug == null) {
        melde(L.of(context).handgriff_kantenprobe_los);
        return;
      }
      _zieht = true;
      _xAlt = 9;
      _fahre(p);
      return;
    }
    final i = plan.faecher.indexWhere((f) => f.contains(p));
    if (i < 0) return;
    _fach = i;
    _aufKarte = plan.karte(i).inflate(0.8 * plan.m).contains(p) && s.proben.containsKey(s.werkzeuge[i]);
    if (!_aufKarte) _nimm(i);
  }

  void _nimm(int i) {
    final s = _spiel;
    if (s.werkzeug == s.werkzeuge[i] || !s.nimm(s.werkzeuge[i])) return;
    _arbeit = null;
    Haptics.selection();
    Klang.instanz.spiele('hand_tuch', laut: 0.3, tonhoehe: 1.3, spuerbar: false);
    setState(() {});
  }

  void _fahre(Offset p) {
    final plan = _plan!, s = _spiel, x = (p.dx - plan.blatt.left) / plan.blatt.width, y = (p.dy - plan.linie) / plan.mm;
    _y = s.werkzeug == Kantenart.hand ? y.clamp(-3, 3) : 0;
    // Schnelle Finger springen, das Papier reißt trotzdem Stück für Stück.
    // Wer mitten aufs Blatt tippt, trennt aber nichts: Man muss dort ansetzen, wo es noch zusammenhängt.
    final von = s.fort, links = math.min(_xAlt, x);
    _xAlt = x;
    if (links > von + 0.16) return;
    for (var q = von; q < x;) {
      q = math.min(x, q + 0.04);
      final text = _text, form = _entsteht, was = s.fahre(q, y);
      if (was == Kantending.probe || was == Kantending.zettel || was == Kantending.letzter) {
        _gefallen = was == Kantending.probe ? s.proben[s.werkzeug] : (form ?? Kantenform(s.werkzeug ?? s.kanten.last.art, 40));
        _gefallenText = text;
        _zieht = false;
        _y = 0;
        _hoere(was);
        return;
      }
      if (was != null) _hoere(was);
    }
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    if (!gedrueckt) return;
    lebe();
    if (_zieht) {
      _fahre(p);
      return;
    }
    if (_fach == null || !gezogen) return;
    if (_aufKarte) {
      _hand = p;
    } else if (_plan!.blatt.inflate(2).contains(p) && _spiel.werkzeug == _spiel.werkzeuge[_fach!]) {
      // Aus dem Kasten gleich aufs Papier gezogen.
      _fach = null;
      _zieht = true;
      _xAlt = 9;
      _fahre(p);
    }
  }

  @override
  void lasse(Offset p, {required bool kurz}) {
    _zeiger = p;
    lebe();
    final i = _fach, s = _spiel;
    if (_zieht) {
      _zieht = false;
      _y = 0;
      if (s.fort < 0.1 && s.seitProbe > 0.7) melde(L.of(context).handgriff_kantenprobe_ziehen);
    } else if (i != null && _aufKarte && (kurz || (_hand != null && !_plan!.faecher[i].contains(p)))) {
      _hoere(s.lege(s.werkzeuge[i]));
    }
    _fach = null;
    _hand = null;
    _aufKarte = false;
    setState(() {});
  }

  @override
  void verwerfe() {
    _zieht = false;
    _fach = null;
    _hand = null;
    _aufKarte = false;
    _y = 0;
  }

  void _hoere(Kantending? was) {
    if (was == null) return;
    final k = Klang.instanz, l = L.of(context), s = _spiel;
    void klinge(String n, double laut, [double hoehe = 1, int nach = 0]) => k.spiele(n, laut: laut, tonhoehe: hoehe, nach: Duration(milliseconds: nach), spuerbar: false);
    switch (was) {
      case Kantending.schnipp:
        Haptics.selection();
        switch (s.werkzeug) {
          case Kantenart.zacken:
            klinge('rasten', 0.35, 1.5);
          case Kantenart.gebiss:
            k.einmal('szene_birnenbiss', laut: 0.55, tonhoehe: 1 + 0.06 * (s.fort * 3).floor());
          case final w:
            klinge('regung_schere', w == Kantenart.fisch ? 0.8 : 0.6, (w == Kantenart.fisch ? 0.72 : (w == Kantenart.stick ? 1.45 : 1)) + 0.04 * (s.fort * 5).floor());
        }
        return;
      case Kantending.hopst:
        Haptics.light();
        klinge('regung_schere', 0.5, 1.15);
        klinge('rasten', 0.6, 1.9, 60);
        return;
      case Kantending.reisst:
        switch (s.werkzeug) {
          case Kantenart.messer:
            klinge('hand_messer', 0.45);
          case Kantenart.wasser:
            klinge('hand_pinsel', 0.7);
          case Kantenart.falz:
            klinge('hand_kratzen', 0.4, 1.3);
          case _:
            k.einmal('szene_zerreisst', laut: 0.6, tonhoehe: s.werkzeug == Kantenart.hand ? 0.94 : 1.1);
        }
        return;
      case Kantending.probe:
        _gefahren = true;
        Haptics.light();
        klinge('hand_blatt', 0.5, 1.2);
        if (!_verglichen) melde(l.handgriff_kantenprobe_probe);
      case Kantending.zettel || Kantending.letzter:
        Haptics.light();
        klinge('hand_blatt', 0.5, 1.2);
        k.taste(const [72, 76, 79, 84][math.min(3, s.gemacht)], art: 'klavier', laut: 0.3, nach: const Duration(milliseconds: 260));
        Vorleser.lies(context, _gefallenText);
        if (was == Kantending.letzter) _schluss();
      case Kantending.passt || Kantending.alle:
        _verglichen = true;
        Haptics.medium();
        klinge('hand_blatt', 0.5, 1.1);
        k.taste(74, art: 'klavier', laut: 0.35, nach: const Duration(milliseconds: 700));
        final text = s.kanten.lastWhere((b) => b.erkannt && b.art == s.daneben).text;
        if (s.geschafft) {
          klinge('erfolg', 0.35, 1, 1300);
          ruheTasten();
          melde(text.isNotEmpty ? text : widget.szene.text('ganz', l.handgriff_kantenprobe_ganz));
        } else {
          melde(text.isNotEmpty ? text : l.handgriff_kantenprobe_passt);
        }
      case Kantending.anders:
        _verglichen = true;
        Haptics.light();
        klinge('hand_blatt', 0.5, 0.9);
        klinge('hand_tuch', 0.3, 1.1, 1300);
        melde(switch (KantenSpiel.unterschied(s.jetzt!.art, s.daneben!)) {
          Kantenunterschied.zuGlatt => l.handgriff_kantenprobe_zuglatt,
          Kantenunterschied.zuPelzig => l.handgriff_kantenprobe_zupelzig,
          Kantenunterschied.zuKrumm => l.handgriff_kantenprobe_zukrumm,
          Kantenunterschied.zuGerade => l.handgriff_kantenprobe_zugerade,
          Kantenunterschied.zacken => l.handgriff_kantenprobe_hatzacken,
          Kantenunterschied.keineZacken => l.handgriff_kantenprobe_keinezacken,
          Kantenunterschied.schuppen => l.handgriff_kantenprobe_hatschuppen,
          Kantenunterschied.keineSchuppen => l.handgriff_kantenprobe_keineschuppen,
          Kantenunterschied.biss => l.handgriff_kantenprobe_hatbiss,
          Kantenunterschied.keinBiss => l.handgriff_kantenprobe_keinbiss,
          Kantenunterschied.boegen => l.handgriff_kantenprobe_hatboegen,
          Kantenunterschied.keineBoegen => l.handgriff_kantenprobe_keineboegen,
          Kantenunterschied.scharte => l.handgriff_kantenprobe_hatscharte,
          Kantenunterschied.keineScharte => l.handgriff_kantenprobe_keinescharte,
          Kantenunterschied.falte => l.handgriff_kantenprobe_hatfalte,
          Kantenunterschied.keineFalte => l.handgriff_kantenprobe_keinefalte,
          Kantenunterschied.hopser => l.handgriff_kantenprobe_hopser,
          Kantenunterschied.keinHopser => l.handgriff_kantenprobe_keinhopser,
          Kantenunterschied.faserLang => l.handgriff_kantenprobe_faserlang,
          Kantenunterschied.faserKurz => l.handgriff_kantenprobe_faserkurz,
        });
      case Kantending.ohneProbe || Kantending.fertig:
        break;
    }
    setState(() {});
    lebe();
  }

  void _schluss() {
    Klang.instanz.spiele('erfolg', laut: 0.35, nach: const Duration(milliseconds: 900), spuerbar: false);
    ruheTasten();
    melde(widget.szene.text('ganz', L.of(context).handgriff_kantenprobe_ganz));
  }

  void _tipp() {
    if (!_begonnen) setState(() => _begonnen = true);
    final s = _spiel, l = L.of(context), text = _text, w = s.wiederholt ? s.kanten.last.art : s.jetzt?.art, was = s.tipp();
    if (was != null) {
      if (was == Kantending.probe || was == Kantending.zettel || was == Kantending.letzter) {
        _gefallen = was == Kantending.probe ? s.proben[w] : Kantenform(w!, 40);
        _gefallenText = text;
      }
      _hoere(was);
    } else if (s.hilfe == 1) {
      melde(s.wiederholt ? l.handgriff_kantenprobe_ziehen : (s.proben.containsKey(w) ? l.handgriff_kantenprobe_tippkarte : l.handgriff_kantenprobe_tippwerkzeug));
    }
    setState(() {});
    lebe();
  }

  @override
  bool schritt(double dt) {
    final p = _plan, s = _spiel;
    if (p == null) return true;
    final zu = s.fertig;
    s.schritt(dt, _hoere);
    if (zu != s.fertig) setState(() {});
    return true;
  }

  void _fertig() => widget.szene.text('ende').isEmpty ? widget.onFertig(_spiel.ergebnis) : setState(() => _ende = true);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel;
    final zeile = s.geschafft
        ? ''
        : !_begonnen
        ? widget.szene.text('anfang', l.handgriff_kantenprobe_los)
        : s.wiederholt
        ? widget.szene.text('nochwie', l.handgriff_kantenprobe_nochmal)
        : s.proben.isEmpty
        ? (s.werkzeug == null ? l.handgriff_kantenprobe_los : l.handgriff_kantenprobe_ziehen)
        : (_gefahren && !_verglichen ? l.handgriff_kantenprobe_probe : '');
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_kantenprobe_auftrag),
      stand: s.geschafft || (s.kanten.length == 1 && s.nochmal.isEmpty) ? null : (s.wiederholt ? '${s.gemacht} / ${s.nochmal.length}' : (s.kanten.length == 1 ? null : '${s.erkannt} / ${s.kanten.length}')),
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: verarbeiteTaste,
      meldungUnten: g.height > g.width * 0.9 ? null : Kantenplan.teil,
      meldung: meldung ?? (zeile.isEmpty ? null : zeile),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('kantenprobe-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('kantenprobe-flaeche'), maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _KantenprobeState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, m = z._maler!, p = z._plan!, t = z.zeit.value;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit)
      ..drawImageRect(m.grund, Rect.fromLTWH(0, 0, m.grund.width.toDouble(), m.grund.height.toDouble()), Offset.zero & p.g, Paint()..filterQuality = FilterQuality.medium);
    // Unter der Lupe.
    final b = s.gezeigt, daneben = s.daneben, i = daneben == null ? -1 : s.werkzeuge.indexOf(daneben);
    c
      ..save()
      ..clipRect(p.lupe.deflate(1.3 * p.m));
    m.altes(c, b);
    if (daneben == null || !s.laeuft) m.platz(c, t);
    c.restore();
    m.glas(c, b.name);
    // Der Kasten.
    for (final (n, w) in s.werkzeuge.indexed) {
      final benutzt = s.werkzeug == w && !s.geschafft;
      m.ruht(c, n, w, blass: benutzt ? 0.25 : 1);
      if (s.proben[w] case final f?) {
        final neu = s.seitProbe < 0.9 && s.werkzeug == w && !s.wiederholt;
        if (!neu || s.seitProbe > 0.45) m.karte(c, n, f, alpha: (s.laeuft && n == i) || (z._hand != null && z._fach == n) ? 0.25 : 1, gross: neu ? 1.5 - 0.5 * ((s.seitProbe - 0.45) / 0.45).clamp(0, 1) : 1);
      }
      if (benutzt) m.leuchte(c, p.faecher[n].deflate(0.6 * p.m), t);
    }
    // Das Blatt und das Werkzeug darauf.
    final faellt = s.seitProbe < 0.7;
    m.blatt(c, z._entsteht, s.fort, text: z._text, falltSeit: faellt ? s.seitProbe : 9, gefallen: z._gefallen, gefallenText: z._gefallenText, kommt: ((s.seitProbe - 0.7) / 0.3).clamp(0, 1), bleibt: s.geschafft && s.nochmal.isNotEmpty);
    if (s.werkzeug case final w? when !s.geschafft && s.seitProbe > 0.9 && !s.laeuft) m.arbeitet(c, w, s.fort, t, zieht: z._zieht, y: z._y);
    if (daneben != null && s.laeuft) {
      final f = s.proben[daneben]!, q = (s.seitDaneben / 0.45).clamp(0.0, 1.0), weg = s.falsch ? ((s.seitDaneben - 1.2) / 0.3).clamp(0.0, 1.0) : 0.0;
      m.neues(c, f, z._hand ?? p.karte(i).center, q, alpha: 1 - weg, wackel: s.falsch && q >= 1 ? math.sin(s.seitDaneben * 30) * 0.5 * p.m * math.exp(-(s.seitDaneben - 0.45) * 5) : 0);
    } else if (s.alleErkannt && s.proben[s.kanten.last.art] != null) {
      m.neues(c, s.proben[s.kanten.last.art]!, Offset.zero, 1);
    }
    if (z._hand case final h? when z._fach != null) {
      if (s.proben[s.werkzeuge[z._fach!]] case final f?) m.neues(c, f, h, 0.12);
    }
    if (!s.geschafft) {
      if (!z._begonnen) maleTippRing(c, p.geraet(0), t, r: 6 * p.m);
      if (s.hilfe == 1) {
        if (s.wiederholt) {
          maleTippRing(c, p.punkt(s.fort), t, r: 6 * p.m);
        } else {
          final n = s.werkzeuge.indexOf(s.jetzt!.art);
          if (n >= 0) maleTippRing(c, s.proben.containsKey(s.jetzt!.art) ? p.karte(n).center : p.geraet(n), t, r: 6 * p.m);
        }
      }
    }
    if (z.zeigerSichtbar && !s.geschafft) maleZeiger(c, z._zeiger);
    maleEffekte(c, z.effekte, t);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
