import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show PropDef, Pt, RoomDef;

import '../ermittlung/zitat.dart';
import '../game/iso_math.dart';
import '../game/scene/palette.dart' show parseHex;
import '../game/scene/prop_painter.dart';
import '../game/scene/static_scene.dart';
import '../game/scene/wall_painter.dart' show kDoorTop;
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../party/daten.dart';
import '../stil/fokus_rahmen.dart';
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import 'karte.dart';
import 'leben.dart';
import 'moebel.dart';
import 'seite.dart' show Sternschild;
import 'stand.dart';

/// Einrichten: das ganze Haus von oben, die Wände heruntergeklappt. Möbel zieht man an ihren Platz,
/// neue liegen in der Schublade.
class EinrichtenSeite extends StatefulWidget {
  const EinrichtenSeite({super.key, required this.daten, required this.leben, required this.titelVon, required this.blick, required this.onFertig});

  final PartyDaten daten;
  final Bueroleben leben;

  /// Titel eines Kapitels, für Andenken, die noch fehlen.
  final String Function(String kapitel) titelVon;

  /// Kachel, auf die man zuerst sieht.
  final (double, double) blick;
  final VoidCallback onFertig;

  @override
  State<EinrichtenSeite> createState() => EinrichtenSeiteState();
}

class EinrichtenSeiteState extends State<EinrichtenSeite> {
  Buero get buero => widget.leben.buero;

  /// Bild des Hauses mit allem, was darin steht, und wo es in der Welt liegt.
  ui.Image? _bild;
  Rect _feld = Rect.zero;
  PropPainter? maler;

  /// Mitte des Bilds in der Welt und Vergrößerung.
  late Offset _mitte = Iso.toScreen(widget.blick.$1, widget.blick.$2);
  double _zoom = 0;
  Size _groesse = Size.zero;

  Stueck? _wahl;

  /// Was gerade an Finger, Maus oder Tasten hängt, und die Kachel darunter. [_neu]: aus der Schublade.
  Moebel? _hand;
  Stueck? _von;
  Pt _kachel = const Pt(0, 0);
  int _farbe = 0;
  bool _mitTasten = false;

  /// Kacheln, auf denen das Möbel in der Hand stehen könnte.
  Set<Pt> _frei = const {};

  Moebelgruppe? _fach = Moebelgruppe.sitzen;
  late RoomDef _raum = buero.plan.map.roomAt(widget.blick.$1.floor(), widget.blick.$2.floor()) ?? buero.plan.map.rooms.first;
  String? _hinweis;
  Timer? _hinweisZeit;

  final _fokus = FocusNode(debugLabel: 'Einrichten');

  /// Hier liegen die Knöpfe zum gewählten Möbel und die Dinge in der Schublade; X am Controller führt dorthin.
  final _amMoebel = FocusNode(debugLabel: 'Möbelblatt', canRequestFocus: false, skipTraversal: true);
  final _inDerSchublade = FocusNode(debugLabel: 'Schublade', canRequestFocus: false, skipTraversal: true);

  @override
  void initState() {
    super.initState();
    MFokus.alsSzene(_fokus);
    buero.addListener(_baue);
    _kachel = Pt(widget.blick.$1.floor(), widget.blick.$2.floor());
    if (buero.katalog.alle.values.any((m) => m.gruppe == Moebelgruppe.andenken && buero.freigespielt(m) && buero.stehenVon(m) == 0)) _fach = Moebelgruppe.andenken;
    _baue();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Beim ersten Mal steht dabei, wie es geht. Am PC steht es ohnehin neben dem Bild.
    if (_hinweis == null && buero.unberuehrt && MediaQuery.sizeOf(context).width < 900) _hinweis = L.of(context).buero_hilfe_tippen;
  }

  @override
  void dispose() {
    buero.removeListener(_baue);
    _hinweisZeit?.cancel();
    _fokus.dispose();
    _amMoebel.dispose();
    _inDerSchublade.dispose();
    _bild?.dispose();
    super.dispose();
  }

  // --- Das Haus als Bild ------------------------------------------------------------------

  /// Einmal gemalt, danach nur noch geschoben. Neu, sobald sich etwas geändert hat.
  void _baue() {
    final s = StaticScene.build(bueroWelt(widget.daten, buero), resolution: 1.2, bogenAufloesung: 0);
    const fein = 1.5;
    final feld = s.worldBounds.inflate(24);
    final rec = ui.PictureRecorder();
    final c = Canvas(rec)
      ..scale(fein)
      ..translate(-feld.left, -feld.top);
    final p = Paint()..filterQuality = FilterQuality.medium;
    for (final f in s.floors) {
      if (f.image case final img?) {
        c.drawImageRect(img, Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()), f.dst, p);
      } else if (f.picture case final bild?) {
        c.drawPicture(bild);
      }
    }
    for (final d in [...s.drawables]..sort((a, b) => a.depth.compareTo(b.depth))) {
      // Nur die Außenwände hinten bleiben stehen, sonst sähe man die halben Zimmer nicht.
      final hinten = d.x == 0 || d.y == 0;
      final bild = hinten ? d.picture : d.lowPicture ?? d.picture;
      if (bild != null) c.drawPicture(bild);
      if (d.door case final t? when !t.locked) s.wallPainter.paintDoorLeaf(c, t, 0.32, hinten && t.tall ? kDoorTop : 0.6);
    }
    final alt = _bild;
    final bild = rec.endRecording();
    _bild = bild.toImageSync((feld.width * fein).ceil(), (feld.height * fein).ceil());
    bild.dispose();
    _feld = feld;
    maler = s.propPainter;
    s.dispose();
    if (_wahl case final w?) _wahl = buero.steht.where((x) => x.moebel.id == w.moebel.id && x.x == w.x && x.y == w.y).firstOrNull;
    if (mounted) setState(() {});
    if (alt != null) WidgetsBinding.instance.addPostFrameCallback((_) => alt.dispose());
  }

  // --- Von der Kachel zum Bild und zurück ---------------------------------------------------

  Offset _zumBild(double x, double y, [double z = 0]) => (Iso.toScreen(x, y, z) - _mitte) * _zoom + _groesse.center(Offset.zero);

  Pt _zurKachel(Offset o) {
    final w = (o - _groesse.center(Offset.zero)) / _zoom + _mitte;
    final a = w.dx / Iso.halfW, b = w.dy / Iso.halfH;
    return Pt(((a + b) / 2).floor(), ((b - a) / 2).floor());
  }

  /// Das vorderste Möbel unter dem Zeiger; ein Teppich nur, wenn sonst nichts da ist.
  Stueck? _unter(Offset o) {
    Stueck? best;
    for (final s in buero.steht) {
      if (s.moebel.teppich) continue;
      final m = _zumBild(s.x + 0.5, s.y + 0.5), hoch = PropPainter.topZ(s.moebel.alsProp(s.x, s.y)) * Iso.unitZ * _zoom, seite = (o.dx - m.dx).abs();
      final schraeg = Iso.halfH * _zoom - seite * 0.5;
      if (seite > Iso.halfW * 0.85 * _zoom || o.dy > m.dy + schraeg || o.dy < m.dy - hoch - schraeg) continue;
      if (best == null || s.x + s.y > best.x + best.y) best = s;
    }
    if (best != null) return best;
    final k = _zurKachel(o);
    return buero.an(k.x, k.y, teppich: true);
  }

  void _begrenze() => _mitte = Offset(_mitte.dx.clamp(_feld.left, _feld.right), _mitte.dy.clamp(_feld.top, _feld.bottom));

  void _zoome(double mal, Offset bei) {
    final alt = _zoom, neu = (_zoom * mal).clamp(0.45, 2.6);
    final ort = (bei - _groesse.center(Offset.zero));
    setState(() {
      _mitte += ort / alt - ort / neu;
      _zoom = neu;
      _begrenze();
    });
  }

  // --- In die Hand nehmen und hinstellen -----------------------------------------------------

  void _sage(String text) {
    _hinweisZeit?.cancel();
    setState(() => _hinweis = text);
    _hinweisZeit = Timer(const Duration(seconds: 3), () => mounted ? setState(() => _hinweis = null) : null);
  }

  String _warum(L l, Einwand e) => switch (e) {
    Einwand.keinBoden => l.buero_einwand_boden,
    Einwand.besetzt => l.buero_einwand_besetzt,
    Einwand.nurDraussen => l.buero_einwand_draussen,
    Einwand.nurDrinnen => l.buero_einwand_drinnen,
    Einwand.tuer => l.buero_einwand_tuer,
    Einwand.imWeg => l.buero_einwand_weg,
  };

  void _nimm(Moebel m, {Stueck? von, int farbe = 0}) {
    final map = buero.plan.map;
    setState(() {
      _hand = m;
      _von = von;
      _farbe = von?.farbe ?? farbe;
      _wahl = null;
      _frei = {
        for (var y = 0; y < map.height; y++)
          for (var x = 0; x < map.width; x++)
            if (buero.einwand(m, x, y, ohne: von) == null) Pt(x, y),
      };
    });
    Klang.instanz.spiele('regung_stuhl', laut: 0.35);
  }

  void _loslassen() => setState(() {
    _hand = null;
    _von = null;
    _mitTasten = false;
    _frei = const {};
  });

  /// Stellt ab, was in der Hand ist, oder sagt, warum es nicht geht.
  void _stelleAb() {
    final m = _hand, von = _von, k = _kachel;
    if (m == null) return;
    if (von != null && von.x == k.x && von.y == k.y) {
      _loslassen();
      return setState(() => _wahl = von);
    }
    if (buero.einwand(m, k.x, k.y, ohne: von) case final e?) {
      _sage(_warum(L.of(context), e));
      Klang.instanz.spiele('pech', laut: 0.3);
      if (!_mitTasten) _loslassen();
      return;
    }
    final farbe = _farbe;
    _loslassen();
    von == null ? buero.stelle(m, k.x, k.y, farbe: farbe) : buero.ruecke(von, k.x, k.y);
    setState(() => _wahl = m.teppich && von == null ? null : buero.an(k.x, k.y, teppich: m.teppich));
    Klang.instanz.spiele(m.teppich ? 'regung_stoff' : 'rasten', laut: 0.5);
  }

  /// Holt [s] in die Mitte und zeigt, was man damit tun kann.
  void waehle(Stueck s) => setState(() {
    _wahl = s;
    _mitte = Iso.toScreen(s.x + 0.5, s.y + 0.5);
  });

  /// Aus der Schublade: gleich an die nächste freie Stelle in der Mitte des Bilds.
  void _ausDerSchublade(Moebel m) {
    final l = L.of(context);
    if (!buero.freigespielt(m)) return _sage(l.buero_nach_kapitel(zitat(l, widget.titelVon(m.nach!))));
    if (buero.stehenVon(m) >= m.anzahl) {
      final s = buero.steht.firstWhere((s) => s.moebel.id == m.id);
      _kachel = s.ort;
      _insZimmer();
      return waehle(s);
    }
    if (m.preis > buero.uebrig) return _sage(l.buero_zu_teuer(m.preis - buero.uebrig));
    final k = _zurKachel(_groesse.center(Offset.zero));
    final platz = buero.plan.platzFuer(m, buero.steht, x: k.x, y: k.y);
    if (platz == null) return _sage(l.buero_einwand_besetzt);
    buero.stelle(m, platz.$1, platz.$2);
    setState(() {
      _wahl = buero.an(platz.$1, platz.$2, teppich: m.teppich);
      _kachel = Pt(platz.$1, platz.$2);
    });
    _holeInsBild(_kachel);
    _insZimmer();
    Klang.instanz.spiele(m.teppich ? 'regung_stoff' : 'rasten', laut: 0.5);
  }

  void _holeInsBild(Pt k) {
    final o = _zumBild(k.x + 0.5, k.y + 0.5);
    if (!(Offset.zero & _groesse).deflate(80).contains(o)) setState(() => _mitte = Iso.toScreen(k.x + 0.5, k.y + 0.5));
  }

  void _raeumeWeg(Stueck s) {
    buero.raeumeWeg(s);
    setState(() => _wahl = null);
    _insZimmer();
    Klang.instanz.spiele('schublade', laut: 0.4);
  }

  /// Am Controller gehören die Pfeile danach wieder dem Zimmer.
  void _insZimmer() {
    if (!Eingabe.pad.value) return;
    _mitTasten = true;
    FokusRahmen.waehle(_fokus);
  }

  /// Vom Zimmer zu den Knöpfen: erst zu dem, was man mit dem gewählten Möbel tun kann, sonst in die Schublade.
  void _zuDenKnoepfen() {
    if (_hand != null) return;
    FokusRahmen.zeigen();
    final ziel = (_wahl == null ? null : MFokus.hauptknopf(_amMoebel, szene: false)) ?? MFokus.hauptknopf(_inDerSchublade, szene: false);
    if (ziel != null) FokusRahmen.waehle(ziel);
  }

  /// Zurück aus den Knöpfen führt erst wieder ins Zimmer.
  KeyEventResult _randTaste(FocusNode _, KeyEvent e) {
    if (e is! KeyDownEvent || e.logicalKey != LogicalKeyboardKey.escape || _fokus.hasPrimaryFocus || !Eingabe.pad.value) return KeyEventResult.ignored;
    _insZimmer();
    return KeyEventResult.handled;
  }

  Future<void> _allesZurueck() async {
    final l = L.of(context);
    if (!await frageKarteikarte(context, titel: l.buero_zuruecksetzen, text: l.buero_zuruecksetzen_frage, ja: l.buero_zuruecksetzen, nein: l.common_cancel, gefaehrlich: true) || !mounted) return;
    setState(() => _wahl = null);
    buero.wieAmAnfang();
  }

  // --- Zeiger und Tasten -----------------------------------------------------------------------

  Offset? _letzter;
  double _zoomStart = 1;
  bool _zieht = false;

  void _anfassen(ScaleStartDetails d) {
    _letzter = d.localFocalPoint;
    _zoomStart = _zoom;
    _zieht = false;
    _mitTasten = false;
    if (d.pointerCount > 1) return;
    final s = _unter(d.localFocalPoint);
    if (s == null || s.moebel.fest) return;
    // Mit dem Finger erst antippen, dann ziehen: sonst rückt beim Umsehen das halbe Büro.
    if (d.kind != PointerDeviceKind.mouse && !identical(s, _wahl)) return;
    if (s.moebel.teppich && !identical(s, _wahl)) return;
    _kachel = s.ort;
    _nimm(s.moebel, von: s);
    _zieht = true;
  }

  void _bewege(ScaleUpdateDetails d) {
    if (d.pointerCount > 1 && _zieht) {
      _zieht = false;
      _loslassen();
    }
    if (_zieht) return setState(() => _kachel = _zurKachel(d.localFocalPoint));
    final weg = d.localFocalPoint - (_letzter ?? d.localFocalPoint);
    _letzter = d.localFocalPoint;
    setState(() {
      _mitte -= weg / _zoom;
      _begrenze();
    });
    if (d.scale != 1) _zoome((_zoomStart * d.scale) / _zoom, d.localFocalPoint);
  }

  void _ende(ScaleEndDetails d) {
    if (_zieht) _stelleAb();
    _zieht = false;
  }

  void _tippe(TapUpDetails d) {
    _fokus.requestFocus();
    if (_hand != null) {
      _kachel = _zurKachel(d.localPosition);
      return _stelleAb();
    }
    final s = _unter(d.localPosition), k = _zurKachel(d.localPosition);
    setState(() {
      _wahl = identical(s, _wahl) ? null : s;
      _kachel = k;
      _raum = buero.plan.raum(k.x, k.y) ?? _raum;
    });
    if (s != null && s.moebel.fest) _sage(L.of(context).buero_fest);
  }

  KeyEventResult _taste(FocusNode _, KeyEvent e) {
    if (e is KeyUpEvent) return KeyEventResult.ignored;
    final (dx, dy) = switch (e.logicalKey) {
      LogicalKeyboardKey.arrowUp || LogicalKeyboardKey.keyW => (0, -1),
      LogicalKeyboardKey.arrowDown || LogicalKeyboardKey.keyS => (0, 1),
      LogicalKeyboardKey.arrowLeft || LogicalKeyboardKey.keyA => (-1, 0),
      LogicalKeyboardKey.arrowRight || LogicalKeyboardKey.keyD => (1, 0),
      _ => (0, 0),
    };
    if (dx != 0 || dy != 0) {
      final map = buero.plan.map;
      setState(() {
        _mitTasten = true;
        _kachel = Pt((_kachel.x + dx).clamp(0, map.width - 1), (_kachel.y + dy).clamp(0, map.height - 1));
        if (_hand == null) _wahl = buero.an(_kachel.x, _kachel.y) ?? buero.an(_kachel.x, _kachel.y, teppich: true);
        _raum = buero.plan.raum(_kachel.x, _kachel.y) ?? _raum;
      });
      _holeInsBild(_kachel);
      return KeyEventResult.handled;
    }
    if (e is! KeyDownEvent) return KeyEventResult.ignored;
    switch (e.logicalKey) {
      case LogicalKeyboardKey.enter || LogicalKeyboardKey.space || LogicalKeyboardKey.keyE || LogicalKeyboardKey.gameButtonA:
        if (_hand != null) {
          _stelleAb();
        } else if (_wahl case final s?) {
          if (s.moebel.fest) {
            _sage(L.of(context).buero_fest);
          } else {
            _kachel = s.ort;
            _nimm(s.moebel, von: s);
            _mitTasten = true;
          }
        }
      case LogicalKeyboardKey.delete || LogicalKeyboardKey.backspace || LogicalKeyboardKey.keyX || LogicalKeyboardKey.gameButtonX when _wahl != null && !_wahl!.moebel.fest:
        _raeumeWeg(_wahl!);
      case LogicalKeyboardKey.keyF || LogicalKeyboardKey.keyN || LogicalKeyboardKey.gameButtonY when _wahl != null && _wahl!.moebel.farben.length > 1:
        _faerbe(_wahl!, (_wahl!.farbe + 1) % _wahl!.moebel.farben.length);
      case LogicalKeyboardKey.escape || LogicalKeyboardKey.gameButtonB when _hand != null:
        _loslassen();
      case LogicalKeyboardKey.keyL when Eingabe.pad.value:
        _zuDenKnoepfen();
      case LogicalKeyboardKey.pageUp:
        _zoome(1.2, _groesse.center(Offset.zero));
      case LogicalKeyboardKey.pageDown:
        _zoome(1 / 1.2, _groesse.center(Offset.zero));
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  void _faerbe(Stueck s, int farbe) {
    buero.faerbe(s, farbe);
    setState(() => _wahl = buero.an(s.x, s.y, teppich: s.moebel.teppich));
    Klang.instanz.spiele('pinsel', laut: 0.4);
  }

  // --- Aufbau ------------------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), l = L.of(context);
    final groesse = MediaQuery.sizeOf(context), breit = groesse.width >= 900 && groesse.width > groesse.height;
    final schublade = _Schublade(this, breit: breit);
    final buehne = LayoutBuilder(
      builder: (context, box) {
        _groesse = box.biggest;
        if (_zoom == 0) _zoom = breit ? (box.maxHeight / 620).clamp(0.9, 1.7) : 1.0;
        return Stack(
          children: [
            Positioned.fill(
              child: Focus(
                focusNode: _fokus,
                autofocus: true,
                onKeyEvent: _taste,
                child: DragTarget<Moebel>(
                  onWillAcceptWithDetails: (d) => buero.zuHaben(d.data),
                  onMove: (d) {
                    final o = _lokal(context, d.offset);
                    if (_hand != d.data) _nimm(d.data);
                    setState(() => _kachel = _zurKachel(o));
                  },
                  onLeave: (_) => _loslassen(),
                  onAcceptWithDetails: (d) {
                    _kachel = _zurKachel(_lokal(context, d.offset));
                    _stelleAb();
                  },
                  builder: (context, _, _) => Listener(
                    onPointerSignal: (e) {
                      if (e is PointerScrollEvent) _zoome(math.exp(-e.scrollDelta.dy / 500), e.localPosition);
                    },
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onScaleStart: _anfassen,
                      onScaleUpdate: _bewege,
                      onScaleEnd: _ende,
                      onTapUp: _tippe,
                      child: CustomPaint(painter: _Hausmaler(this, f), size: Size.infinite),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: MMass.s12,
              right: MMass.s12,
              top: MediaQuery.paddingOf(context).top + MMass.s12,
              child: Row(
                children: [
                  Sternschild(buero.uebrig),
                  const SizedBox(width: MMass.s12),
                  Expanded(child: _hinweis == null ? const SizedBox.shrink() : _Hinweis(_hinweis!)),
                  const SizedBox(width: MMass.s12),
                  MKnopf(key: const ValueKey('fertig'), text: l.buero_fertig, icon: Icons.check_rounded, onPressed: widget.onFertig),
                ],
              ),
            ),
            if (_wahl case final s? when _hand == null) Positioned(left: MMass.s12, right: MMass.s12, bottom: MMass.s12, child: Focus(focusNode: _amMoebel, child: _Wahlblatt(this, s))),
          ],
        );
      },
    );
    return Focus(
      onKeyEvent: _randTaste,
      canRequestFocus: false,
      child: ColoredBox(
        color: f.grund,
        child: breit
            ? Row(children: [Expanded(child: ClipRect(child: buehne)), SizedBox(width: math.min(430, groesse.width * 0.34), child: schublade)])
            : Column(children: [Expanded(child: ClipRect(child: buehne)), schublade]),
      ),
    );
  }

  /// Mitte des Bilds unter dem Finger, in der Bühne.
  Offset _lokal(BuildContext context, Offset o) => (context.findRenderObject() as RenderBox).globalToLocal(o) + const Offset(_Kachel.bildgroesse / 2, _Kachel.bildgroesse * 0.7);
}

/// Malt das Haus, die freien Kacheln, die Wahl und was gerade in der Hand ist.
class _Hausmaler extends CustomPainter {
  _Hausmaler(this.s, this.f);
  final EinrichtenSeiteState s;
  final MFarben f;

  @override
  void paint(Canvas c, Size groesse) {
    final bild = s._bild;
    if (bild == null) return;
    c.save();
    c.translate(groesse.width / 2, groesse.height / 2);
    c.scale(s._zoom);
    c.translate(-s._mitte.dx, -s._mitte.dy);
    c.drawImageRect(bild, Rect.fromLTWH(0, 0, bild.width.toDouble(), bild.height.toDouble()), s._feld, Paint()..filterQuality = FilterQuality.medium);

    void kachel(Pt k, Color farbe, {bool voll = true, double weg = 0.04}) {
      c.save();
      Iso.applyGround(c);
      final r = RRect.fromRectAndRadius(Rect.fromLTWH(k.x + weg, k.y + weg, 1 - 2 * weg, 1 - 2 * weg), const Radius.circular(0.12));
      if (voll) c.drawRRect(r, Paint()..color = farbe.withValues(alpha: farbe.a * 0.35));
      c.drawRRect(
        r,
        Paint()
          ..color = farbe
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.05,
      );
      c.restore();
    }

    const gut = Color(0xFF7FD29A), schlecht = Color(0xFFF0705F);
    if (s._hand case final m?) {
      for (final k in s._frei) {
        kachel(k, gut.withValues(alpha: 0.3), weg: 0.1);
      }
      final von = s._von, k = s._kachel;
      if (von != null) kachel(von.ort, f.akzentHell.withValues(alpha: 0.6), voll: false);
      final geht = s._frei.contains(k) || von != null && von.ort == k;
      kachel(k, geht ? gut : schlecht);
      final feld = Iso.tileBounds(k.x, k.y, 3, 40);
      c.saveLayer(feld, Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: geht ? 0.95 : 0.6));
      _male(c, m.alsProp(k.x, k.y, s._farbe));
      c.restore();
    } else {
      if (s._wahl case final w?) kachel(w.ort, f.akzentHell);
      if (s._mitTasten && s._wahl == null) kachel(s._kachel, f.papier.withValues(alpha: 0.8), voll: false);
    }
    c.restore();
  }

  void _male(Canvas c, PropDef p) => maleMoebel(c, s.maler!, p);

  @override
  bool shouldRepaint(_Hausmaler alt) => true;
}

/// Ein Möbel auf seiner Kachel; Teppiche als Raute, weil sie zum Boden gehören.
void maleMoebel(Canvas c, PropPainter maler, PropDef p) {
  if (p.type != 'rug') return maler.paint(c, p);
  c.save();
  Iso.applyGround(c);
  final r = Rect.fromLTWH(p.x + 0.04, p.y + 0.04, 0.92, 0.92), farbe = parseHex(p.color) ?? const Color(0xFF6E2430);
  c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.05)), Paint()..color = farbe);
  c.drawRect(
    r.deflate(0.11),
    Paint()
      ..color = const Color(0xFFC9A24C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.04,
  );
  c.restore();
}

class _Hinweis extends StatelessWidget {
  const _Hinweis(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return Semantics(
      liveRegion: true,
      child: Align(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: MMass.s16, vertical: MMass.s8),
          decoration: BoxDecoration(color: f.grund.withValues(alpha: 0.9), borderRadius: BorderRadius.circular(MMass.r20), border: Border.all(color: f.akzent)),
          child: Text(text, textAlign: TextAlign.center, style: MSchrift.von(context).text.copyWith(fontSize: 17)),
        ),
      ),
    );
  }
}

/// Was man mit dem gewählten Möbel tun kann.
class _Wahlblatt extends StatelessWidget {
  const _Wahlblatt(this.s, this.stueck);
  final EinrichtenSeiteState s;
  final Stueck stueck;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), t = MSchrift.von(context), m = stueck.moebel;
    return Align(
      alignment: Alignment.bottomCenter,
      heightFactor: 1,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 560),
        padding: const EdgeInsets.all(MMass.s12),
        decoration: BoxDecoration(color: Color.alphaBlend(f.flaeche.withValues(alpha: 0.96), f.grund), borderRadius: BorderRadius.circular(MMass.r20), border: Border.all(color: f.linieStark)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(m.name, style: t.zwischentitel.copyWith(color: f.akzentHell)),
            Text(m.text, style: t.text.copyWith(fontSize: 16, height: 1.35)),
            if (!m.fest) ...[
              const SizedBox(height: MMass.s8),
              Wrap(
                spacing: MMass.s8,
                runSpacing: MMass.s8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (m.farben.length > 1)
                    for (final (i, farbe) in m.farben.indexed)
                      _Farbtupfer(
                        key: ValueKey('farbe-$i'),
                        farbe: parseHex(farbe) ?? s.maler!.pal.accent,
                        an: i == stueck.farbe,
                        name: '${l.buero_farbe} ${i + 1}',
                        onTap: () => s._faerbe(stueck, i),
                      ),
                  MKnopf(
                    key: const ValueKey('weg'),
                    text: m.gruppe == Moebelgruppe.haus ? l.buero_ins_lager : l.buero_zurueckgeben,
                    icon: Icons.unarchive_rounded,
                    art: MKnopfArt.zweit,
                    onPressed: () => s._raeumeWeg(stueck),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Farbtupfer extends StatelessWidget {
  const _Farbtupfer({super.key, required this.farbe, required this.an, required this.name, required this.onTap});
  final Color farbe;
  final bool an;
  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return Semantics(
      button: true,
      selected: an,
      label: name,
      child: MTipp(
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(color: farbe, shape: BoxShape.circle, border: Border.all(color: an ? f.akzentHell : f.linieStark, width: an ? 4 : 2)),
        ),
      ),
    );
  }
}

/// Fächer mit Möbeln, Wandfarben und Böden: am PC rechts, auf dem Handy unten.
class _Schublade extends StatelessWidget {
  const _Schublade(this.s, {required this.breit});
  final EinrichtenSeiteState s;
  final bool breit;

  static String name(L l, Moebelgruppe? g) => switch (g) {
    Moebelgruppe.andenken => l.buero_gruppe_andenken,
    Moebelgruppe.sitzen => l.buero_gruppe_sitzen,
    Moebelgruppe.tische => l.buero_gruppe_tische,
    Moebelgruppe.schraenke => l.buero_gruppe_schraenke,
    Moebelgruppe.licht => l.buero_gruppe_licht,
    Moebelgruppe.gruen => l.buero_gruppe_gruen,
    Moebelgruppe.boden => l.buero_gruppe_boden,
    Moebelgruppe.klang => l.buero_gruppe_klang,
    Moebelgruppe.kurios => l.buero_gruppe_kurios,
    Moebelgruppe.hof => l.buero_gruppe_hof,
    Moebelgruppe.haus => l.buero_gruppe_haus,
    null => l.buero_gruppe_farbe,
  };

  static IconData bild(Moebelgruppe? g) => switch (g) {
    Moebelgruppe.andenken => Icons.auto_awesome_rounded,
    Moebelgruppe.sitzen => Icons.chair_rounded,
    Moebelgruppe.tische => Icons.table_restaurant_rounded,
    Moebelgruppe.schraenke => Icons.shelves,
    Moebelgruppe.licht => Icons.light_rounded,
    Moebelgruppe.gruen => Icons.eco_rounded,
    Moebelgruppe.boden => Icons.grid_4x4_rounded,
    Moebelgruppe.klang => Icons.music_note_rounded,
    Moebelgruppe.kurios => Icons.theater_comedy_rounded,
    Moebelgruppe.hof => Icons.park_rounded,
    Moebelgruppe.haus => Icons.inventory_2_rounded,
    null => Icons.format_paint_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), t = MSchrift.von(context), b = s.buero, fach = s._fach;
    final liste = [
      for (final m in b.katalog.alle.values)
        if (m.gruppe == fach && (fach != Moebelgruppe.haus || b.stehenVon(m) == 0)) m,
    ]..sort((x, y) => (b.freigespielt(x) ? 0 : 1).compareTo(b.freigespielt(y) ? 0 : 1));
    final reiter = [
      for (final g in [null, ...Moebelgruppe.values])
        Padding(
          padding: const EdgeInsets.only(right: 6, bottom: 6),
          child: Semantics(
            button: true,
            selected: g == fach,
            label: name(l, g),
            child: Tooltip(
              message: name(l, g),
              child: MTipp(
                key: ValueKey('fach-${g?.name ?? 'farbe'}'),
                onTap: () => s._oeffne(g),
                child: Container(
                  width: g == fach && !breit ? null : 48,
                  height: 48,
                  padding: g == fach && !breit ? const EdgeInsets.symmetric(horizontal: MMass.s12) : null,
                  decoration: BoxDecoration(color: g == fach ? f.akzent : f.flaecheHoch, borderRadius: BorderRadius.circular(MMass.r10)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(bild(g), color: g == fach ? f.akzentAuf : f.papier, size: 26),
                      if (g == fach && !breit) ...[const SizedBox(width: 6), Text(name(l, g), style: t.knopf.copyWith(color: f.akzentAuf))],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
    ];
    final kacheln = [for (final m in liste) _Kachel(s, m, key: ValueKey('moebel-${m.id}'))];
    Widget imFach(Widget kind) => Focus(focusNode: s._inDerSchublade, child: kind);
    final lager = fach != Moebelgruppe.haus
        ? null
        : Padding(
            padding: const EdgeInsets.all(MMass.s12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (liste.isEmpty) Text(l.buero_lager_leer, style: t.text.copyWith(fontSize: 17)) else Wrap(spacing: 8, runSpacing: 8, children: kacheln),
                const SizedBox(height: MMass.s16),
                MKnopf(key: const ValueKey('zuruecksetzen'), text: l.buero_zuruecksetzen, icon: Icons.restart_alt_rounded, art: MKnopfArt.zweit, ganzeWorte: true, onPressed: s._allesZurueck),
              ],
            ),
          );
    return Material(
      color: Color.alphaBlend(f.flaeche.withValues(alpha: 0.9), f.grund),
      child: SafeArea(
        top: false,
        left: !breit,
        child: breit
            ? Padding(
                padding: EdgeInsets.fromLTRB(MMass.s16, MediaQuery.paddingOf(context).top + MMass.s12, MMass.s8, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(name(l, fach), style: t.titel.copyWith(fontSize: 34)),
                    const SizedBox(height: MMass.s8),
                    Wrap(children: reiter),
                    const SizedBox(height: MMass.s4),
                    Expanded(
                      child: RollFlaeche(
                        key: ValueKey(fach),
                        padding: const EdgeInsets.only(right: 12, bottom: MMass.s24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            imFach(fach == null ? _Farben(s) : lager ?? Wrap(spacing: 8, runSpacing: 8, children: kacheln)),
                            const SizedBox(height: MMass.s20),
                            ValueListenableBuilder(valueListenable: Eingabe.pad, builder: (context, amPad, _) => Text(amPad ? l.buero_hilfe_pad : l.buero_hilfe_tasten, style: t.leise)),
                            const SizedBox(height: MMass.s8),
                            Text(l.buero_woher, style: t.leise),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SingleChildScrollView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.fromLTRB(MMass.s12, MMass.s8, MMass.s12, 0), child: Row(children: reiter)),
                  SizedBox(
                    height: 176,
                    child: imFach(
                      fach == null || lager != null
                          ? SingleChildScrollView(key: ValueKey(fach), padding: const EdgeInsets.symmetric(horizontal: MMass.s12), child: lager ?? _Farben(s))
                          : ListView.separated(
                              key: ValueKey(fach),
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(horizontal: MMass.s12, vertical: 2),
                              itemCount: kacheln.length,
                              separatorBuilder: (_, _) => const SizedBox(width: 8),
                              itemBuilder: (_, i) => kacheln[i],
                            ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

extension on EinrichtenSeiteState {
  // ignore: invalid_use_of_protected_member
  void _oeffne(Moebelgruppe? g) => setState(() => _fach = g);
}

/// Ein Möbel in der Schublade: antippen stellt es hin, ziehen trägt es ins Zimmer.
class _Kachel extends StatelessWidget {
  const _Kachel(this.s, this.m, {super.key});
  final EinrichtenSeiteState s;
  final Moebel m;

  static const bildgroesse = 96.0;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), t = MSchrift.von(context), b = s.buero;
    final frei = b.freigespielt(m), da = b.stehenVon(m) >= m.anzahl, teuer = m.preis > b.uebrig;
    final unter = !frei
        ? l.buero_nach_kapitel(zitat(l, s.widget.titelVon(m.nach!)))
        : da
        ? l.buero_steht_schon
        : m.preis == 0
        ? l.buero_umsonst
        : null;
    final bild = Opacity(
      opacity: frei ? (da || teuer ? 0.55 : 1) : 0.28,
      child: AlsBild(rand: 4, child: CustomPaint(size: const Size.square(bildgroesse), painter: _Moebelbild(s.maler!, m))),
    );
    final karte = Container(
      width: 122,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(color: f.flaecheHoch, borderRadius: BorderRadius.circular(MMass.r10), border: Border.all(color: f.linie)),
      child: Column(
        children: [
          bild,
          const SizedBox(height: 2),
          Text(m.name, maxLines: 2, textAlign: TextAlign.center, overflow: TextOverflow.ellipsis, style: t.leise.copyWith(fontSize: 14, height: 1.15, color: f.papier)),
          const Spacer(),
          if (unter != null)
            Text(unter, maxLines: 2, textAlign: TextAlign.center, overflow: TextOverflow.ellipsis, style: t.leise.copyWith(fontSize: 12.5, height: 1.1))
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('${m.preis}', style: t.leise.copyWith(fontSize: 16, color: teuer ? f.papierLeise : f.akzentHell)),
                Icon(Icons.star_rounded, size: 18, color: teuer ? f.papierLeise : f.akzentHell),
              ],
            ),
        ],
      ),
    );
    final tipp = MTipp(onTap: () => s._ausDerSchublade(m), child: karte);
    return SizedBox(
      width: 122,
      height: 172,
      child: Semantics(
        button: true,
        label: '${m.name}, ${unter ?? l.buero_kostet(m.preis)}',
        excludeSemantics: true,
        child: !frei || da || teuer
            ? tipp
            : Draggable<Moebel>(
                data: m,
                affinity: Axis.vertical,
                dragAnchorStrategy: (_, _, _) => const Offset(bildgroesse / 2, bildgroesse * 0.7),
                feedback: const SizedBox.square(dimension: bildgroesse),
                onDragEnd: (_) => s._hand == null ? null : s._loslassen(),
                child: tipp,
              ),
      ),
    );
  }
}

class _Moebelbild extends CustomPainter {
  _Moebelbild(this.maler, this.m);
  final PropPainter maler;
  final Moebel m;

  @override
  void paint(Canvas c, Size g) {
    final p = m.alsProp(0, 0), hoch = m.teppich ? 0.1 : math.max(0.4, PropPainter.topZ(p) + 0.25);
    final feld = Iso.tileBounds(0, 0, hoch, 6), k = math.min(1.5, math.min(g.width / feld.width, g.height / feld.height));
    c.translate(g.width / 2, g.height - 4);
    c.scale(k);
    c.translate(-feld.center.dx, -feld.bottom);
    maleMoebel(c, maler, p);
  }

  @override
  bool shouldRepaint(_Moebelbild alt) => alt.m.id != m.id;
}

/// Wände für das ganze Haus, der Boden für das Zimmer, das man zuletzt angetippt hat.
class _Farben extends StatelessWidget {
  const _Farben(this.s);
  final EinrichtenSeiteState s;

  static String wand(L l, String id) => switch (id) {
    'nachtblau' => l.buero_wand_nachtblau,
    'kirschrot' => l.buero_wand_kirschrot,
    'senf' => l.buero_wand_senf,
    'petrol' => l.buero_wand_petrol,
    'altrosa' => l.buero_wand_altrosa,
    'grau' => l.buero_wand_grau,
    'hell' => l.buero_wand_hell,
    _ => l.buero_wand_gruen,
  };

  static String boden(L l, String art) => switch (art) {
    'planks' => l.buero_boden_planks,
    'carpet' => l.buero_boden_carpet,
    'checker' => l.buero_boden_checker,
    'tiles' => l.buero_boden_tiles,
    'linoleum' => l.buero_boden_linoleum,
    'stone' => l.buero_boden_stone,
    'gravel' => l.buero_boden_gravel,
    'grass' => l.buero_boden_grass,
    'gasse' => l.buero_boden_gasse,
    'snow' => l.buero_boden_snow,
    _ => l.buero_boden_parquet,
  };

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), t = MSchrift.von(context), b = s.buero, r = s._raum;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${l.buero_wand}: ${wand(l, b.wandfarbe.id)}', style: t.zwischentitel.copyWith(fontSize: 20)),
        const SizedBox(height: MMass.s8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (i, w) in wandfarben.indexed)
              _Farbtupfer(key: ValueKey('wand-${w.id}'), farbe: parseHex(w.oben) ?? const Color(0xFF4A5A50), an: i == b.wand, name: wand(l, w.id), onTap: () => b.streiche(i)),
          ],
        ),
        const SizedBox(height: MMass.s16),
        Text(l.buero_boden_in(r.name.resolve()), style: t.zwischentitel.copyWith(fontSize: 20)),
        const SizedBox(height: MMass.s8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final a in {r.floor, ...(r.outdoor ? boedenDraussen : boeden)})
              Semantics(
                button: true,
                selected: a == b.bodenIn(r),
                child: MTipp(
                  key: ValueKey('boden-$a'),
                  onTap: () => b.verlege(r, a),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: MMass.s12, vertical: 10),
                    decoration: BoxDecoration(color: a == b.bodenIn(r) ? f.akzent : f.flaecheHoch, borderRadius: BorderRadius.circular(MMass.r10)),
                    child: Text(boden(l, a), style: t.text.copyWith(fontSize: 17, color: a == b.bodenIn(r) ? f.akzentAuf : f.papier)),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
