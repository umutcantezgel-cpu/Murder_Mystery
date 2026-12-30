import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../ui/haptics.dart';
import 'bild/radiobau.dart' show Radiomaler;
import 'bild/tastenplan.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'tastenplan_spiel.dart';
import 'zustand.dart';

/// Ein Haus liegt auf einer Tastatur: zum Ton das Zimmer finden, dann zu jedem Zimmer den Ton vorhersagen ([TastenplanSpiel]).
class Tastenplan extends StatefulWidget {
  const Tastenplan({super.key, required this.szene, required this.onFertig, required this.onZurueck});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  @override
  State<Tastenplan> createState() => _TastenplanState();
}

class _TastenplanState extends HandgriffZustand<Tastenplan> {
  late final _spiel = TastenplanSpiel(widget.szene);

  /// Für Tests.
  TastenplanSpiel get spiel => _spiel;
  Tastenblatt get blatt => _blatt!;

  Tastenblatt? _blatt;
  Planmaler? _maler;
  Size? _groesse;
  Offset _zeiger = Offset.zero;
  bool _begonnen = false, _ende = false, _leise = false, _eigen = false;

  /// Wie hell es in jedem Zimmer ist, und wie lange die letzte Welle her ist.
  late final _hell = [for (final _ in _spiel.raeume) 0.0];
  double _seitWelle = 99, _punkte = 1;

  @override
  void initState() {
    super.initState();
    _leise = true;
    Klang.instanz.musikWeichen(0.12, const Duration(milliseconds: 900));
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    if (_leise) Klang.instanz.musikWeichen(1, const Duration(milliseconds: 1500));
    _maler?.dispose();
    _spiel.dispose();
    super.dispose();
  }

  @override
  Offset get zeiger => _zeiger;

  @override
  void vermessen(Rect frei, Size pixel, double dichte) {
    if (_groesse == pixel) return;
    _groesse = pixel;
    final l = L.of(context), b = _blatt = Tastenblatt(frei, flaeche, _spiel), rand = widget.szene.text('rand');
    _maler?.dispose();
    _maler = Planmaler(b, _spiel, (
      regeln: [_spiel.schwarzIstBerg ? l.handgriff_tastenplan_schwarz : l.handgriff_tastenplan_weiss, _spiel.spiegel ? l.handgriff_tastenplan_gespiegelt : l.handgriff_tastenplan_gerade, if (rand.isNotEmpty) rand],
      berg: l.handgriff_tastenplan_berg,
      tal: l.handgriff_tastenplan_tal,
    ), dichte: math.min(einheit * math.min(dichte, 2.4), 2600 / flaeche.longestSide));
    if (!_begonnen) _zeiger = _weiter;
  }

  Offset get _weiter => _spiel.phase == Hausphase.hoeren ? _blatt!.flur.center : _blatt!.griff(plantasten[6]);

  // ------------------------------------------------------------------- Finger

  @override
  void druecke(Offset p) {
    _zeiger = p;
    if (!_begonnen) setState(() => _begonnen = true);
    lebe();
    final t = _blatt!.tasteBei(p);
    if (t != null) return _schlage(t);
    if (_blatt!.raumBei(p) case final r?) {
      if (_spiel.phase == Hausphase.hoeren) {
        _hoere(_spiel.zeige(r), raum: r);
      } else if (_spiel.phase == Hausphase.spielen) {
        melde(L.of(context).handgriff_tastenplan_unten);
      }
    }
  }

  void _schlage(Plantaste t) {
    _eigen = true;
    Haptics.selection();
    // Auf dem Papier klingt nur ein Klopfen, und im Kopf ein leiser Ton.
    _klinge('stiftsitz', 0.3, 1.3);
    Klang.instanz.taste(t.note, art: 'spieluhr', laut: 0.22);
    final was = _spiel.spiele(t);
    if (was == null && _spiel.phase == Hausphase.hoeren) melde(L.of(context).handgriff_tastenplan_oben);
    _hoere(was, raum: was == null ? null : _spiel.raumVon(t), taste: t);
  }

  @override
  void bewege(Offset p) {
    _zeiger = p;
    lebe();
  }

  @override
  void lasse(Offset p, {required bool kurz}) => _zeiger = p;

  @override
  void verwerfe() {}

  bool _tastatur(KeyEvent e) {
    if (e is KeyDownEvent && !zeigerSichtbar && handgriffDruck.contains(e.logicalKey)) {
      setState(() => zeigerSichtbar = true);
      _zeiger = _weiter;
    }
    return verarbeiteTaste(e);
  }

  // -------------------------------------------------------------------- Klang

  void _klinge(String n, double laut, [double hoehe = 1, int nach = 0]) => Klang.instanz.spiele(n, laut: laut, tonhoehe: hoehe, nach: Duration(milliseconds: nach), spuerbar: false);

  /// Das echte Klavier. Je weiter das Zimmer weg ist, desto leiser.
  void _klavier(Plantaste t, [double laut = 0.75]) {
    _eigen = false;
    _seitWelle = 0;
    Klang.instanz.taste(t.note, laut: laut);
  }

  void _hoere(Tastending? was, {Planraum? raum, Plantaste? taste, String text = ''}) {
    final l = L.of(context), b = _blatt!;
    switch (was) {
      case null:
        return;
      case Tastending.ton:
        _klavier(taste!);
      case Tastending.raum || Tastending.alle:
        Haptics.medium();
        _klinge('stiftsitz', 0.5, 0.9);
        zeigeEffekt(b.raeume[raum!.nr].center, funkeln: true);
        if (raum.text.isNotEmpty) melde(raum.text);
        if (was == Tastending.alle && _spiel.phase == Hausphase.spielen) {
          _klinge('zettel', 0.5, 1, 500);
          if (zeigerSichtbar) _zeiger = _weiter;
        }
      case Tastending.nein:
        Haptics.light();
        _klinge('stiftfall', 0.4, 0.9);
        melde(raum!.berg == _spiel.gesucht!.berg ? l.handgriff_tastenplan_platz : l.handgriff_tastenplan_seite);
      case Tastending.da:
        _klinge('tuer', 0.25, 1.2);
        Haptics.selection();
      case Tastending.taste:
        Haptics.light();
      case Tastending.echo:
        Haptics.medium();
        final weit = (b.raeume[raum!.nr].center - b.klavier).distance / b.haus.width;
        _klavier(taste!, 0.8 - 0.35 * weit.clamp(0.0, 1.0));
        zeigeEffekt(b.hut, funkeln: true);
        melde(text.isEmpty ? l.handgriff_tastenplan_stimmt : text);
      case Tastending.anders:
        Haptics.light();
        _klinge('stiftfall', 0.4, 0.9);
        melde(l.handgriff_tastenplan_anders);
      case Tastending.spaet:
        Haptics.light();
        _klavier(_spiel.tasteFuer(raum!), 0.6);
        melde(l.handgriff_tastenplan_spaet);
      case Tastending.geschafft:
        ruheTasten();
        Haptics.medium();
        _klinge('erfolg', 0.45, 1, 500);
    }
    setState(() {});
    lebe();
  }

  void _tipp() {
    _begonnen = true;
    _spiel.tipp(_hoere);
    setState(() {});
    lebe();
  }

  // ---------------------------------------------------------------------- Uhr

  @override
  bool schritt(double dt) {
    final s = _spiel;
    if (_blatt == null) return true;
    final fertig = s.fertig, phase = s.phase;
    // Erst lesen, dann spielt er los.
    if (_begonnen || s.seitTon != 99 || zeit.value > 1.2) s.schritt(dt, _hoere, langsam: zeigerSichtbar);
    _seitWelle += dt;
    if (s.phase != Hausphase.hoeren) _punkte *= math.exp(-dt * 2.5);
    for (final r in s.raeume) {
      final double ziel = s.geschafft ? 0.9 : (s.besucht == r ? 1 : (s.phase == Hausphase.hoeren && r.gefunden ? 0.7 : (s.phase == Hausphase.spielen && s.warDa(r) ? 0.28 : 0)));
      _hell[r.nr] += (ziel - _hell[r.nr]) * (1 - math.exp(-dt * 5));
    }
    if (s.fertig != fertig || s.phase != phase) setState(() {});
    return true;
  }

  void _fertig() {
    if (widget.szene.text('ende').isEmpty) return widget.onFertig(_spiel.ergebnis);
    setState(() => _ende = true);
  }

  String _zeile(L l) => switch (_spiel.phase) {
    Hausphase.hoeren when _spiel.stelle == 0 => widget.szene.text('anfang', l.handgriff_tastenplan_hilfe),
    Hausphase.spielen when _spiel.besuch == 0 => widget.szene.text('dann', l.handgriff_tastenplan_dann),
    _ => '',
  };

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), g = MediaQuery.sizeOf(context), s = _spiel, zeile = _zeile(l);
    return HandgriffRahmen(
      titel: widget.szene.text('titel'),
      auftrag: widget.szene.text('auftrag', l.handgriff_tastenplan_auftrag),
      onZurueck: widget.onZurueck,
      onTipp: s.geschafft ? null : _tipp,
      onTaste: _tastatur,
      stand: '${s.getan}/${s.insgesamt}',
      meldungUnten: g.height > g.width * 0.9 ? null : Tastenblatt.teil,
      meldung: meldung ?? (zeile.isEmpty ? null : zeile),
      fertig: s.fertig ? HandgriffFertig(l.handgriff_weiter, _fertig, schluessel: const Key('tastenplan-fertig')) : null,
      auflage: _ende ? HandgriffAuflage(titel: widget.szene.text('titel'), text: widget.szene.text('ende'), knopf: l.handgriff_weiter, onKnopf: () => widget.onFertig(s.ergebnis)) : null,
      szene: spielflaeche(flaechenKey: const Key('tastenplan-flaeche'), cursor: SystemMouseCursors.click, maler: () => _Maler(this)),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler(this.z) : super(repaint: Listenable.merge([z._spiel, z.zeit]));

  final _TastenplanState z;

  @override
  void paint(Canvas c, Size size) {
    final s = z._spiel, b = z._blatt!, m = z._maler!, t = z.zeit.value;
    c
      ..save()
      ..clipRect(Offset.zero & size)
      ..scale(z.einheit);
    Radiomaler.bild(c, m.grund, Offset.zero & b.g);
    for (final r in s.raeume) {
      m
        ..licht(c, r, z._hell[r.nr])
        ..nein(c, r, r.seitNein < 1.3 ? math.min(1, (1.3 - r.seitNein) * 2) : 0);
      // Die Punkte helfen beim Zuhören. Beim Spielen muss es ohne gehen.
      if (r.gefunden && z._punkte > 0.02) m.merke(c, s.tasteFuer(r), math.min(z._punkte, r.seitJa * 3));
    }
    if (s.klingt case final k?) m.taste(c, k, s.seitTaste < 1.5 ? 1 - s.seitTaste / 1.5 : 0, eigen: z._eigen);
    for (final r in s.raeume) {
      if (r.mit case final k? when r.seitJa < 2.6) m.lot(c, r, k, 1 - r.seitJa / 2.6);
    }
    m
      ..welle(c, z._seitWelle / 1.6)
      ..note(c, z._seitWelle / 1.9);
    if (s.phase == Hausphase.spielen) {
      m.hut(c, b.hut, t, wartet: s.wartet && s.eile > 0, bleibt: s.eile <= 0 ? 1 : (1 - s.wartezeit / (s.eile * (z.zeigerSichtbar ? 2.5 : 1))).clamp(0.0, 1.0), katze: z.widget.szene.text('figur') == 'katze');
    }
    maleEffekte(c, z.effekte, t);
    if (z.zeigerSichtbar) maleZeiger(c, z._zeiger);
    c.restore();
  }

  @override
  bool shouldRepaint(_Maler alt) => true;
}
