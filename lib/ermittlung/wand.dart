import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../geschichte/schattenriss.dart';
import '../handgriffe/rahmen.dart' show FundBild;
import '../klang/wandton.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/haptics.dart';
import '../ui/widgets/portrait.dart' show PortraitPainter;
import 'bausteine.dart';
import 'fundbilder.dart';
import 'kapitel.dart';
import 'stand.dart';

/// Woher ein Fakt stammt: von einer Person oder von einer Stelle auf der Karte.
typedef Herkunft = ({String? person, String? stelle});

/// Zu jedem Fakt des Kapitels seine Herkunft. Aussagen gehören zuerst zu der Person, die sie
/// macht, alles andere zuerst an den Ort, an dem es liegt.
Map<String, Herkunft> herkunftVon(Kapitel k) {
  final person = <String, String>{}, stelle = <String, String>{};
  for (final g in k.gespraeche) {
    for (final f in [for (final t in g.themen) ...t.gibt, for (final r in g.reaktionen) ...r.gibt]) {
      person.putIfAbsent(f, () => g.person);
    }
  }
  for (final v in k.verhoere) {
    for (final f in [...v.gibt, for (final r in v.runden) for (final b in r.behauptungen) ...b.gibt]) {
      person.putIfAbsent(f, () => v.person);
    }
  }
  for (final s in k.stellen) {
    void hier(Iterable<String> gibt) {
      for (final f in gibt) {
        stelle.putIfAbsent(f, () => s.titel);
      }
    }

    hier(s.gibt);
    for (final h in s.handgriffe) {
      hier(h.gibt);
      if (k.raetselVon[h.raetsel] case final r?) hier([...r.gibt, for (final f in r.funde.values) ...f]);
    }
  }
  return {
    for (final f in k.fakten)
      f.id: (
        person: f.art == FaktArt.aussage || !stelle.containsKey(f.id) ? person[f.id] : null,
        stelle: stelle[f.id],
      ),
  };
}

/// Was die Wand sich merkt, solange das Kapitel offen ist: wohin man zuletzt sah, was schon hing
/// und ob man lieber in der Liste blättert.
class WandMerk {
  bool liste = false;
  Matrix4? blick;
  Set<String>? bekannt;

  /// Zwei Karten, die zusammengehören, denen aber noch eine dritte fehlt.
  Set<String> lose = {};
}

/// Eine Karte an der Wand.
class _Karte {
  _Karte(this.fakt, this.unter, this.look, this.nummer);
  final Fakt fakt;
  final String? unter;
  final Sprecher? look;
  final int nummer;
  Offset ort = Offset.zero;
  Size groesse = Size.zero;

  double get neigung => ((fakt.id.hashCode % 11) - 5) * 0.0042;
  Rect get feld => ort & groesse;
  /// Zettel hängen oben, Gedanken unten: So läuft kein Faden über den Text.
  Offset get nadel => ort + Offset(groesse.width / 2 + ((fakt.id.length * 5) % 9) - 4, fakt.art == FaktArt.gedanke ? groesse.height - 7 : 7);
}

class _Gruppe {
  _Gruppe(this.titel, {this.sprecher, this.karten = const []});
  final String titel;
  final Sprecher? sprecher;
  final List<_Karte> karten;
  Offset ort = Offset.zero;
  double hoehe = 0;
}

const _kartenBreite = 156.0, _spalt = 16.0, _gruppenBreite = 2 * _kartenBreite + _spalt, _rand = 28.0, _abstand = 44.0;
const _papier = Color(0xFFF3ECDD), _tinte = Color(0xFF211B17), _tinteLeise = Color(0xFF5B5047);

/// Die Fallwand: Alles, was man in diesem Kapitel weiß, hängt als Foto, Zettel oder Gedanke an der Wand,
/// geordnet nach den Leuten, von denen es stammt. Von Nadel zu Nadel spannt man rote Fäden; ergibt sich
/// daraus etwas, hängt danach ein neuer Gedanke daneben.
class Fallwand extends StatefulWidget {
  const Fallwand({super.key, required this.stand, required this.sprecher, required this.merk, required this.onKarte, required this.onVerbinde, this.offen, this.faden, this.oben = 0, this.rechts = 0, this.unten = 0});

  final ErmittlungsStand stand;
  final Sprecher? Function(String wer) sprecher;
  final WandMerk merk;

  /// Eine Karte wurde angetippt.
  final void Function(String id) onKarte;

  /// Ein Faden ist gespannt. `true`: Es passt. `null`: Es fehlt noch etwas. `false`: Er hält nicht.
  final bool? Function(Set<String> fakten) onVerbinde;

  /// Liegt gerade groß daneben.
  final String? offen;

  /// Von hier geht ein Faden aus, dessen Ende noch gesucht wird.
  final String? faden;

  /// So viel verdecken Kopf, Blatt und Knöpfe.
  final double oben, rechts, unten;

  @override
  State<Fallwand> createState() => FallwandState();
}

class FallwandState extends State<Fallwand> with TickerProviderStateMixin {
  late final _blick = TransformationController(widget.merk.blick ?? Matrix4.identity());
  late final AnimationController _fahrt = AnimationController(vsync: this, duration: const Duration(milliseconds: 520));
  late final AnimationController _auftritt = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
  late final Ticker _uhr = createTicker(_takt);
  final _bewegt = ValueNotifier(0);
  Animation<Matrix4>? _weg;

  List<_Gruppe> _gruppen = const [];
  final Map<String, _Karte> _karten = {};
  Size _welt = Size.zero;
  Size _fenster = Size.zero;
  (int, double, TextScaler)? _mass;
  Set<String> _frisch = {};

  /// Der Faden am Finger: von welcher Karte, wohin (in der Welt), und wo der Finger auf dem Glas liegt.
  String? _von, _ueber;
  Offset _ende = Offset.zero, _finger = Offset.zero;

  /// Gespannte Fäden zittern nach, gerissene fallen.
  final Map<String, double> _zittern = {};
  final List<({Offset a, Offset b, double t})> _fallend = [];
  Duration _zuletzt = Duration.zero;

  ErmittlungsStand get stand => widget.stand;

  @override
  void initState() {
    super.initState();
    _fahrt.addListener(() => _blick.value = _weg!.value);
    _blick.addListener(() => widget.merk.blick = _blick.value);
    final da = {for (final f in stand.notizbuch) f.id};
    _frisch = widget.merk.bekannt == null ? {} : da.difference(widget.merk.bekannt!);
    widget.merk.bekannt = da;
  }

  @override
  void dispose() {
    Wandton.still();
    _uhr.dispose();
    _fahrt.dispose();
    _auftritt.dispose();
    _blick.dispose();
    _bewegt.dispose();
    super.dispose();
  }

  // --- Aufhängen -----------------------------------------------------------------

  void _haenge(Size fenster) {
    final skala = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3);
    final mass = (stand.notizbuch.length, fenster.width, skala);
    if (mass == _mass) return;
    final erstes = _mass == null;
    _mass = mass;
    _fenster = fenster;
    final l = L.of(context);
    final herkunft = herkunftVon(stand.kapitel);
    final leute = <String, List<_Karte>>{}, funde = <_Karte>[], gedanken = <_Karte>[], frueher = <_Karte>[];
    _karten.clear();
    for (final (i, f) in stand.notizbuch.indexed) {
      final h = herkunft[f.id];
      final wer = h?.person == null ? null : widget.sprecher(h!.person!);
      final k = _karten[f.id] = _Karte(f, h?.stelle, wer, i + 1)..groesse = Size(_kartenBreite, _hoehe(f, h?.stelle, skala));
      if (f.art == FaktArt.gedanke) {
        gedanken.add(k);
      } else if (stand.mitgebracht(f.id)) {
        frueher.add(k);
      } else if (wer != null) {
        (leute[h!.person!] ??= []).add(k);
      } else {
        funde.add(k);
      }
    }
    _gruppen = [
      _Gruppe(l.ermittlung_wand_gedanken, karten: gedanken),
      for (final e in leute.entries) _Gruppe(widget.sprecher(e.key)!.name, sprecher: widget.sprecher(e.key), karten: e.value),
      // Viele Funde verteilen sich auf mehrere Gruppen, damit die Wand in die Breite wächst.
      for (var i = 0; i < funde.length; i += 8) _Gruppe(l.ermittlung_wand_funde, karten: funde.sublist(i, math.min(i + 8, funde.length))),
      if (frueher.isNotEmpty) _Gruppe(l.ermittlung_wand_frueher, karten: frueher),
    ];
    final breit = fenster.width >= 900;
    final spalten = breit ? math.max(3, ((fenster.width - 2 * _rand + _abstand) / (_gruppenBreite + _abstand)).floor()) : 2;
    final oben = widget.oben + 26;
    final unterkante = List.filled(spalten, oben);
    for (final g in _gruppen) {
      var s = 0;
      for (var i = 1; i < spalten; i++) {
        if (unterkante[i] < unterkante[s] - 1) s = i;
      }
      g.ort = Offset(_rand + s * (_gruppenBreite + _abstand), unterkante[s]);
      final kante = [g.ort.dy + (g.sprecher == null ? 44 : _fotoHoehe + 14), g.ort.dy + (g.sprecher == null ? 44 : 10)];
      for (final k in g.karten) {
        final i = kante[1] < kante[0] - 1 ? 1 : 0;
        k.ort = Offset(g.ort.dx + i * (_kartenBreite + _spalt) + (k.nummer * 7 % 5) - 2, kante[i]);
        kante[i] += k.groesse.height + 18;
      }
      g.hoehe = math.max(math.max(kante[0], kante[1]) - g.ort.dy, g.karten.isEmpty ? 150 : 0);
      unterkante[s] += g.hoehe + _abstand;
    }
    _welt = Size(2 * _rand + spalten * _gruppenBreite + (spalten - 1) * _abstand, unterkante.reduce(math.max) + 90);
    if (!erstes) return;
    final start = widget.merk.blick;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final s = breit ? math.max(_kleinste, math.min(1.0, _fenster.width / _welt.width)) : math.max(_kleinste, 0.82);
      if (start == null) _blick.value = _an(Offset.zero, s);
      final neu = [for (final id in _frisch) ?_karten[id]];
      if (neu.isEmpty) return;
      Wandton.haengt(neu.length);
      neu.sort((a, b) => (b.fakt.art == FaktArt.gedanke ? 1 : 0) - (a.fakt.art == FaktArt.gedanke ? 1 : 0));
      zeige(neu.first.fakt.id);
      _auftritt.forward(from: 0);
      for (final s in stand.kapitel.schluesse) {
        if (stand.verbunden(s) && s.gibt.any(_frisch.contains)) _zittern[_schluessel(s)] = 0;
      }
      _los();
    });
  }

  static const _fotoHoehe = 172.0;

  double _hoehe(Fakt f, String? unter, TextScaler skala) {
    double text(String t, TextStyle stil, double breite, int zeilen) {
      final p = TextPainter(text: TextSpan(text: t, style: stil), textDirection: TextDirection.ltr, textScaler: skala, maxLines: zeilen, ellipsis: '…')..layout(maxWidth: breite);
      final h = p.height;
      p.dispose();
      return h;
    }

    final innen = _kartenBreite - 24;
    final titel = text(f.titel, _titelStil, f.art == FaktArt.gedanke ? innen - 12 : innen, 4);
    if (f.id.startsWith('riss_') && schattenrisse.containsKey(f.id.substring(5))) return 150 + titel + 16;
    return 24 +
        titel +
        switch (f.art) {
          FaktArt.gedanke => 8,
          FaktArt.ding => 104 + (unter == null ? 0 : text(unter, _unterStil, innen, 1)),
          FaktArt.schrift => 62,
          FaktArt.aussage => f.text.isEmpty ? 4 : 5 + text(f.text, _textStil, innen, 3),
        };
  }

  // --- Blick ---------------------------------------------------------------------

  double get _kleinste => math.min(0.9, math.min(_fenster.width / _welt.width, (_fenster.height - widget.oben) / _welt.height)).clamp(0.28, 0.9);
  double get _skala => _blick.value.getMaxScaleOnAxis();

  /// Der Blick, bei dem [ecke] links oben liegt.
  Matrix4 _an(Offset ecke, double s) {
    final double x = ecke.dx.clamp(0.0, math.max(0.0, _welt.width - _fenster.width / s)), y = ecke.dy.clamp(0.0, math.max(0.0, _welt.height - _fenster.height / s));
    return Matrix4.identity()
      ..scaleByDouble(s, s, s, 1)
      ..translateByDouble(-x, -y, 0, 1);
  }

  /// Wo die Nadel einer Karte auf dem Bildschirm sitzt.
  Offset nadel(String id) => (context.findRenderObject()! as RenderBox).localToGlobal(MatrixUtils.transformPoint(_blick.value, _karten[id]!.nadel));

  /// Fährt eine Karte in die freie Mitte.
  void zeige(String id) {
    final k = _karten[id];
    if (k == null || _fenster.isEmpty) return;
    final s = math.max(_skala, _fenster.width >= 900 ? 0.9 : 0.82);
    final mitte = Offset((_fenster.width - widget.rechts) / 2, widget.oben + (_fenster.height - widget.oben - widget.unten) / 2);
    final ziel = _an(k.feld.center - mitte / s, s);
    if (MBewegung.ruhig(context)) {
      _blick.value = ziel;
      return;
    }
    _weg = Matrix4Tween(begin: _blick.value, end: ziel).animate(CurvedAnimation(parent: _fahrt, curve: Curves.easeInOutCubic));
    _fahrt.forward(from: 0);
  }

  void _imBlick(String id) {
    final k = _karten[id]!;
    final feld = MatrixUtils.transformRect(_blick.value, k.feld);
    if (feld.left < 0 || feld.top < widget.oben || feld.right > _fenster.width - widget.rechts || feld.bottom > _fenster.height - widget.unten) zeige(id);
  }

  /// Auf welcher Seite eine Karte klingt, -1 bis 1.
  double _lage(String id) => (MatrixUtils.transformPoint(_blick.value, _karten[id]!.nadel).dx / _fenster.width * 2 - 1).clamp(-1.0, 1.0) * 0.7;

  // --- Fäden -----------------------------------------------------------------------

  static String _schluessel(Schluss s) => (s.aus.toList()..sort()).join('+');

  void _los() {
    if (_uhr.isActive) return;
    _zuletzt = Duration.zero;
    _uhr.start();
  }

  void _takt(Duration jetzt) {
    final dt = math.min(0.04, (jetzt - _zuletzt).inMicroseconds / 1e6);
    _zuletzt = jetzt;
    // Am Rand rollt die Wand unter dem Faden weiter.
    if (_von != null) {
      const zone = 56.0;
      double drang(double p, double von, double bis) => p < von + zone ? -(von + zone - p) / zone : (p > bis - zone ? (p - bis + zone) / zone : 0);
      final d = Offset(drang(_finger.dx, 0, _fenster.width - widget.rechts), drang(_finger.dy, widget.oben, _fenster.height - widget.unten));
      if (d != Offset.zero) {
        final s = _skala, ecke = _blick.toScene(Offset.zero) + Offset(d.dx.clamp(-1.0, 1.0), d.dy.clamp(-1.0, 1.0)) * (620 * dt / s);
        _blick.value = _an(ecke, s);
      }
      _greife();
      Wandton.gezogen((_ende - _karten[_von]!.nadel).distance * _skala / _fenster.width);
    }
    for (final id in [..._zittern.keys]) {
      final t = _zittern[id]! + dt;
      t > 1.1 ? _zittern.remove(id) : _zittern[id] = t;
    }
    for (var i = _fallend.length - 1; i >= 0; i--) {
      final f = _fallend[i];
      f.t + dt > 0.7 ? _fallend.removeAt(i) : _fallend[i] = (a: f.a, b: f.b, t: f.t + dt);
    }
    _bewegt.value++;
    if (_von == null && _zittern.isEmpty && _fallend.isEmpty) _uhr.stop();
  }

  /// Folgt dem Finger und merkt sich, welche Karte darunter liegt.
  void _greife() {
    _ende = _blick.toScene(_finger);
    String? naechste;
    var nah = double.infinity;
    for (final k in _karten.values) {
      if (k.fakt.id == _von || !k.feld.inflate(10).contains(_ende)) continue;
      final d = (k.nadel - _ende).distance;
      if (d < nah) (naechste, nah) = (k.fakt.id, d);
    }
    if (naechste == _ueber) return;
    if (naechste != null) {
      Haptics.selection();
      Wandton.ueber(_karten[naechste]!.nummer, lage: _lage(naechste));
    }
    setState(() => _ueber = naechste);
  }

  Drag _ziehe(String id, Offset global) {
    Wandton.beginnt(_karten[id]!.nummer, lage: _lage(id));
    setState(() {
      _von = id;
      _ueber = null;
    });
    _folge(global);
    _los();
    return _Zug(_folge, _lasse);
  }

  void _folge(Offset global) => _finger = (context.findRenderObject()! as RenderBox).globalToLocal(global);

  void _lasse(bool ab) {
    _greife();
    final von = _von, bis = _ueber, ende = _ende;
    setState(() => _von = _ueber = null);
    if (von == null) return;
    if (ab || bis == null) return _reisst(von, ende);
    verbinde(von, bis);
  }

  void _reisst(String von, Offset ende) {
    Wandton.reisst(lage: _lage(von));
    if (MBewegung.ruhig(context)) return;
    _fallend.add((a: _karten[von]!.nadel, b: ende, t: 0));
    _los();
  }

  /// Spannt einen Faden zwischen zwei Karten und fragt, ob er hält.
  void verbinde(String von, String bis) {
    final lose = widget.merk.lose;
    final fakten = {von, bis, if (lose.contains(von) || lose.contains(bis)) ...lose};
    var passt = widget.onVerbinde(fakten);
    // Mit der dritten Karte stimmt es nicht: Vielleicht ergeben die beiden allein etwas.
    if (passt == false && fakten.length > 2) passt = widget.onVerbinde({von, bis});
    if (passt == false) {
      Haptics.light();
      return _reisst(von, _karten[bis]!.nadel);
    }
    Haptics.medium();
    final alle = stand.kapitel.schluesse;
    passt == null
        ? Wandton.offen(lage: _lage(bis))
        : Wandton.haelt(alle.where(stand.verbunden).length, alle.length, von: _lage(von), bis: _lage(bis));
    setState(() => widget.merk.lose = passt == null ? fakten : {});
    if (passt == null) _zittern['lose'] = 0;
    _los();
  }

  // --- Bild --------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return LayoutBuilder(
      builder: (context, box) {
        _haenge(box.biggest);
        final faden = widget.faden ?? _von;
        return Stack(
          fit: StackFit.expand,
          children: [
            _Wandflaeche(akte: stand.kapitel.akte, blick: _blick),
            InteractiveViewer(
              transformationController: _blick,
              constrained: false,
              minScale: _kleinste,
              maxScale: 2,
              onInteractionStart: (_) => _fahrt.stop(),
              child: SizedBox(
                width: math.max(_welt.width, _fenster.width / 2),
                height: math.max(_welt.height, _fenster.height / 2),
                child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.3,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(child: RepaintBoundary(child: CustomPaint(painter: _Faeden(this, f.signal, _bewegt, vorn: false)))),
                      for (final g in _gruppen) ..._kopf(context, g),
                      for (final g in _gruppen)
                        for (final k in g.karten) _haengende(k, faden),
                      Positioned.fill(
                        child: IgnorePointer(
                          child: RepaintBoundary(
                            child: CustomPaint(painter: _Faeden(this, f.signal, _bewegt, vorn: true)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Iterable<Widget> _kopf(BuildContext context, _Gruppe g) sync* {
    final f = MFarben.von(context);
    final s = MSchrift.von(context);
    if (g.sprecher case final wer?) {
      yield Positioned(
        left: g.ort.dx,
        top: g.ort.dy,
        width: _kartenBreite,
        height: _fotoHoehe,
        child: Transform.rotate(angle: -0.018, child: _Foto(wer)),
      );
      return;
    }
    yield Positioned(
      left: g.ort.dx,
      top: g.ort.dy,
      width: _gruppenBreite,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(g.titel.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: s.ueberschrift.copyWith(fontFamily: MSchriftFamilie.titel, fontSize: 25, height: 1.1, color: f.papier.withValues(alpha: 0.9))),
          ),
          if (g.karten.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(L.of(context).ermittlung_wand_hilfe, style: s.leise.copyWith(fontSize: 18, height: 1.3)),
            ),
        ],
      ),
    );
  }

  Widget _haengende(_Karte k, String? faden) {
    final id = k.fakt.id;
    final karte = _KartenBild(
      k,
      key: ValueKey('wand-$id'),
      neu: stand.neu(id),
      gewaehlt: id == widget.offen || id == faden || id == _ueber,
      onTap: () => widget.onKarte(id),
      onFokus: () => _imBlick(id),
      onNadel: (global) => _ziehe(id, global),
    );
    final bild = Transform.rotate(angle: k.neigung, child: karte);
    return Positioned(
      left: k.ort.dx,
      top: k.ort.dy,
      width: k.groesse.width,
      height: k.groesse.height,
      child: !_frisch.contains(id) || MBewegung.ruhig(context)
          ? bild
          : AnimatedBuilder(
              animation: _auftritt,
              child: bild,
              builder: (context, kind) {
                final t = Curves.easeOutBack.transform(((_auftritt.value - 0.3) / 0.7).clamp(0.0, 1.0));
                return Opacity(opacity: t.clamp(0.0, 1.0), child: Transform.scale(scale: 1.5 - 0.5 * t, child: kind));
              },
            ),
    );
  }
}

/// Reicht die Bewegung des Fingers weiter.
class _Zug extends Drag {
  _Zug(this.folge, this.lasse);
  final void Function(Offset global) folge;
  final void Function(bool abgebrochen) lasse;

  @override
  void update(DragUpdateDetails details) => folge(details.globalPosition);
  @override
  void end(DragEndDetails details) => lasse(false);
  @override
  void cancel() => lasse(true);
}

/// Dunkler Putz mit einem Lichtkegel, dahinter kaum zu ahnen der Raum der Akte. Er wandert langsamer als die Karten.
class _Wandflaeche extends StatelessWidget {
  const _Wandflaeche({required this.akte, required this.blick});
  final String akte;
  final TransformationController blick;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return ColoredBox(
      color: f.grund,
      child: ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            AnimatedBuilder(
              animation: blick,
              builder: (context, kind) {
                final v = blick.value.getTranslation();
                return Transform.translate(offset: Offset((v.x * 0.04).clamp(-40.0, 0.0), (v.y * 0.04).clamp(-40.0, 0.0)), child: Transform.scale(scale: 1.12, child: kind));
              },
              child: Opacity(opacity: 0.2, child: Kulissenbild(akte: akte, bild: 3)),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(-0.1, -0.75),
                  radius: 1.25,
                  colors: [Color.lerp(f.nachtOben, f.schein, 0.22)!.withValues(alpha: 0.72), f.grund.withValues(alpha: 0.55), f.grund.withValues(alpha: 0.9)],
                  stops: const [0, 0.55, 1],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Das Foto einer Person, unten ihr Name auf dem schrägen Balken.
class _Foto extends StatelessWidget {
  const _Foto(this.wer);
  final Sprecher wer;

  @override
  Widget build(BuildContext context) {
    final farbe = sprecherFarbe(wer.look);
    return Semantics(
      header: true,
      label: wer.name,
      excludeSemantics: true,
      child: RepaintBoundary(
        child: DecoratedBox(
          decoration: const BoxDecoration(color: Color(0xFFE9E1D0), boxShadow: [BoxShadow(color: Color(0x88000000), blurRadius: 10, offset: Offset(2, 6))]),
          child: Stack(
            children: [
              Positioned.fill(
                left: 7,
                top: 7,
                right: 7,
                bottom: 22,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color.lerp(farbe, const Color(0xFF15120F), 0.55)!, const Color(0xFF15120F)]),
                  ),
                  child: ClipRect(
                    clipBehavior: Clip.antiAlias,
                    child: OverflowBox(
                      maxWidth: 156,
                      maxHeight: 156,
                      alignment: const Alignment(0, -0.6),
                      child: CustomPaint(size: const Size.square(156), painter: PortraitPainter(look: wer.look, background: false)),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: -6,
                right: 10,
                bottom: 6,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(color: MFarben.von(context).signal, shape: const MSchraege(schraege: 8)),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 5, 18, 5),
                      child: Text(wer.name.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: MSchriftFamilie.titel, fontWeight: FontWeight.w800, fontSize: 18, height: 1.05, color: MFarben.von(context).signalAuf)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Ohne geerbte Abstände, damit die Karten genau so hoch werden wie vorher gemessen.
TextStyle get _titelStil => TextStyle(inherit: false, textBaseline: TextBaseline.alphabetic, fontFamily: MSchriftFamilie.maschine, fontSize: 15.5, height: 1.16, fontWeight: FontWeight.w700, color: _tinte);
TextStyle get _textStil => TextStyle(inherit: false, textBaseline: TextBaseline.alphabetic, fontFamily: MSchriftFamilie.maschine, fontSize: 13, height: 1.2, fontWeight: FontWeight.w500, color: _tinteLeise);
TextStyle get _unterStil => _textStil.copyWith(fontSize: 12);

/// Zettel, Foto, Schriftstück oder Gedanke, oben die Nadel, an der man den Faden zieht.
class _KartenBild extends StatefulWidget {
  const _KartenBild(this.karte, {super.key, required this.neu, required this.gewaehlt, required this.onTap, required this.onFokus, required this.onNadel});
  final _Karte karte;
  final bool neu, gewaehlt;
  final VoidCallback onTap, onFokus;
  final Drag Function(Offset global) onNadel;

  @override
  State<_KartenBild> createState() => _KartenBildState();
}

class _KartenBildState extends State<_KartenBild> {
  bool _an = false;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final k = widget.karte, x = k.fakt;
    final gedanke = x.art == FaktArt.gedanke;
    final hell = widget.gewaehlt || _an;
    final schatten = [
      BoxShadow(color: Colors.black.withValues(alpha: hell ? 0.62 : 0.5), blurRadius: hell ? 18 : 8, offset: Offset(2, hell ? 9 : 5)),
      if (hell) BoxShadow(color: f.signal, spreadRadius: 2.5),
    ];
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: Semantics(
            button: true,
            selected: widget.gewaehlt,
            label: [x.titel, if (k.look case final p?) p.name, ?k.unter].join(', '),
            excludeSemantics: true,
            child: AnimatedContainer(
              duration: MBewegung.schnell(context),
              decoration: gedanke ? ShapeDecoration(color: f.signal, shape: const MSchraege(schraege: 10), shadows: schatten) : BoxDecoration(color: x.art == FaktArt.ding ? Colors.white : _papier, boxShadow: schatten),
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: widget.onTap,
                  onHover: (an) => setState(() => _an = an),
                  onFocusChange: (an) {
                    setState(() => _an = an);
                    if (an) widget.onFokus();
                  },
                  focusColor: Colors.transparent,
                  hoverColor: Colors.transparent,
                  child: RepaintBoundary(child: _inhalt(context, x, k)),
                ),
              ),
            ),
          ),
        ),
        if (widget.neu)
          Positioned(
            right: -5,
            top: -5,
            child: DecoratedBox(
              decoration: BoxDecoration(color: f.akzent, shape: BoxShape.circle, border: Border.all(color: f.grund, width: 2)),
              child: const SizedBox.square(dimension: 15),
            ),
          ),
        // Die Nadel: groß genug für einen Daumen, zieht sofort.
        Positioned(
          left: k.nadel.dx - k.ort.dx - 30,
          top: k.nadel.dy - k.ort.dy - 23,
          width: 60,
          height: 48,
          child: MouseRegion(
            cursor: SystemMouseCursors.grab,
            child: RawGestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              gestures: {
                ImmediateMultiDragGestureRecognizer: GestureRecognizerFactoryWithHandlers<ImmediateMultiDragGestureRecognizer>(ImmediateMultiDragGestureRecognizer.new, (r) => r.onStart = widget.onNadel),
                TapGestureRecognizer: GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(TapGestureRecognizer.new, (r) => r.onTap = widget.onTap),
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _inhalt(BuildContext context, Fakt x, _Karte k) {
    final riss = x.id.startsWith('riss_') ? x.id.substring(5) : null;
    if (schattenrisse.containsKey(riss)) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(12, 14, 12, 8),
        child: Column(children: [Schattenriss(wer: riss!, breite: 98), const SizedBox(height: 8), Text(x.titel, maxLines: 4, textAlign: TextAlign.center, overflow: TextOverflow.ellipsis, style: _titelStil)]),
      );
    }
    return switch (x.art) {
      FaktArt.gedanke => Padding(
        padding: const EdgeInsets.fromLTRB(13, 10, 23, 18),
        child: Text(x.titel, maxLines: 4, overflow: TextOverflow.ellipsis, style: _titelStil.copyWith(color: MFarben.von(context).signalAuf)),
      ),
      FaktArt.aussage => Stack(
        children: [
          if (k.look case final p?) Positioned(left: 0, top: 0, bottom: 0, width: 5, child: ColoredBox(color: sprecherFarbe(p.look))),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 17, 10, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(x.titel, maxLines: 4, overflow: TextOverflow.ellipsis, style: _titelStil),
                if (x.text.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 5), child: Text(x.text, maxLines: 3, overflow: TextOverflow.ellipsis, style: _textStil)),
              ],
            ),
          ),
        ],
      ),
      FaktArt.schrift => Padding(
        padding: const EdgeInsets.fromLTRB(12, 17, 12, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(x.titel, maxLines: 4, overflow: TextOverflow.ellipsis, style: _titelStil),
            const SizedBox(height: 7),
            Expanded(
              child: ClipRect(
                child: ShaderMask(
                  shaderCallback: (r) => const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.white, Colors.white, Colors.transparent], stops: [0, 0.5, 1]).createShader(r),
                  child: Text((x.zeilen.isEmpty ? [x.text] : x.zeilen).join('\n'), overflow: TextOverflow.clip, textScaler: TextScaler.noScaling, style: MDruckSchrift.maschine.copyWith(fontSize: 8.5, height: 1.35, color: _tinteLeise)),
                ),
              ),
            ),
          ],
        ),
      ),
      FaktArt.ding => Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 96,
              width: double.infinity,
              child: ClipRect(
                clipBehavior: Clip.antiAlias,
                child: ColoredBox(
                  color: const Color(0xFF1B1612),
                  child: switch (fundbild(x.id)) {
                    null => CustomPaint(painter: _Spurenschild(k.nummer)),
                    final was => FundBild(was, x.id.length),
                  },
                ),
              ),
            ),
            const SizedBox(height: 7),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: Text(x.titel, maxLines: 4, overflow: TextOverflow.ellipsis, style: _titelStil)),
            if (k.unter case final u?) Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: Text(u, maxLines: 1, overflow: TextOverflow.ellipsis, style: _unterStil)),
          ],
        ),
      ),
    };
  }
}

/// Wo es keine Zeichnung gibt: das gelbe Schild der Spurensicherung am Fundort.
class _Spurenschild extends CustomPainter {
  const _Spurenschild(this.nummer);
  final int nummer;

  @override
  void paint(Canvas canvas, Size size) {
    final m = Offset(size.width / 2, size.height * 0.56);
    canvas.drawRect(Offset.zero & size, Paint()..shader = ui.Gradient.radial(m, size.width * 0.6, const [Color(0xFF6E5B45), Color(0xFF2C231B)]));
    canvas.drawOval(Rect.fromCenter(center: m + const Offset(4, 29), width: 84, height: 13), Paint()..color = const Color(0x77000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
    canvas.drawPath(Path()..addPolygon([m + const Offset(20, -31), m + const Offset(33, -27), m + const Offset(43, 28), m + const Offset(32, 30)], true), Paint()..color = const Color(0xFFB57F0B));
    canvas.drawPath(Path()..addPolygon([m + const Offset(-22, -31), m + const Offset(21, -31), m + const Offset(32, 30), m + const Offset(-33, 30)], true), Paint()..color = const Color(0xFFF3BE1A));
    final t = TextPainter(
      text: TextSpan(text: '$nummer', style: const TextStyle(fontFamily: MSchriftFamilie.titel, fontWeight: FontWeight.w900, fontSize: 44, height: 1, color: Color(0xFF1B1204))),
      textDirection: TextDirection.ltr,
    )..layout();
    t.paint(canvas, m - Offset(t.width / 2, t.height / 2));
    t.dispose();
  }

  @override
  bool shouldRepaint(_Spurenschild alt) => alt.nummer != nummer;
}

/// Wollfäden und Nadeln. Ein Faden läuft hinter den Karten entlang und liegt nur auf den beiden, die er verbindet; was
/// sich bewegt oder zur aufgeschlagenen Karte gehört, liegt ganz vorn.
class _Faeden extends CustomPainter {
  _Faeden(this.w, this.farbe, Listenable takt, {required this.vorn}) : super(repaint: takt);
  final FallwandState w;
  final Color farbe;
  final bool vorn;

  @override
  void paint(Canvas canvas, Size size) {
    final karten = w._karten;
    Offset? nadel(String id) => karten[id]?.nadel;
    void spanne(_Karte a, _Karte b, double? zittern, {bool lose = false}) {
      final ganz = lose || zittern != null || a.fakt.id == w.widget.offen || b.fakt.id == w.widget.offen;
      if (ganz && !vorn) return;
      if (ganz || !vorn) return _faden(canvas, a.nadel, b.nadel, zittern: zittern, lose: lose);
      canvas
        ..save()
        ..clipPath(Path()..addRect(a.feld.inflate(3))..addRect(b.feld.inflate(3)));
      _faden(canvas, a.nadel, b.nadel);
      canvas.restore();
    }

    void kette(Iterable<String> ids, double? zittern, {bool lose = false}) {
      final k = [for (final id in ids) ?karten[id]]..sort((a, b) => a.nadel.dx.compareTo(b.nadel.dx));
      for (var i = 1; i < k.length; i++) {
        spanne(k[i - 1], k[i], zittern, lose: lose);
      }
    }

    for (final s in w.stand.kapitel.schluesse) {
      if (!w.stand.verbunden(s)) continue;
      final t = w._zittern[FallwandState._schluessel(s)];
      final ziele = [for (final g in s.gibt) if (karten.containsKey(g)) g];
      // Jeder Fund führt zu dem Gedanken, der daraus wurde. Ohne Gedanken hängen die Funde aneinander.
      if (ziele.isEmpty) {
        kette(s.aus, t);
      } else {
        for (final id in s.aus) {
          if (karten[id] case final a?) spanne(a, karten[ziele.first]!, t);
        }
      }
    }
    if (!vorn) return;
    if (w.widget.merk.lose.length > 1) kette(w.widget.merk.lose, w._zittern['lose'], lose: true);
    for (final f in w._fallend) {
      final t = f.t;
      _faden(canvas, f.a, Offset.lerp(f.b, f.a + Offset((f.b.dx - f.a.dx) * 0.12, (f.b - f.a).distance * 0.8), Curves.easeIn.transform((t / 0.55).clamp(0.0, 1.0)))!, sichtbar: (1 - t / 0.7).clamp(0.0, 1.0));
    }
    if (w._von case final v?) _faden(canvas, nadel(v)!, w._ueber == null ? w._ende : nadel(w._ueber!)!);
    for (final k in karten.values) {
      _stecke(canvas, k.nadel, k.fakt.art == FaktArt.gedanke ? _papier : farbe, k.fakt.id == w._von || k.fakt.id == w._ueber || k.fakt.id == w.widget.faden);
    }
  }

  void _faden(Canvas c, Offset a, Offset b, {double? zittern, bool lose = false, double sichtbar = 1}) {
    final d = b - a, lang = d.distance;
    if (lang < 2) return;
    final quer = Offset(-d.dy, d.dx) / lang;
    final schwung = zittern == null ? 0.0 : math.sin(zittern * 46) * math.exp(-zittern * 4.6) * math.min(26, lang * 0.09);
    final mitte = (a + b) / 2 + Offset(0, lose ? 14 + lang * 0.13 : 5 + lang * 0.045) + quer * schwung;
    final weg = Path()
      ..moveTo(a.dx, a.dy)
      ..quadraticBezierTo(mitte.dx, mitte.dy, b.dx, b.dy);
    final stift = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    c
      ..drawPath(weg.shift(const Offset(3, 6)), stift..strokeWidth = 3.4..color = Colors.black.withValues(alpha: 0.38 * sichtbar))
      ..drawPath(weg, stift..strokeWidth = 3.4..color = Color.lerp(farbe, Colors.black, 0.25)!.withValues(alpha: sichtbar))
      ..drawPath(weg.shift(const Offset(-0.5, -0.8)), stift..strokeWidth = 1.7..color = Color.lerp(farbe, Colors.white, 0.28)!.withValues(alpha: (lose ? 0.6 : 0.95) * sichtbar));
  }

  void _stecke(Canvas c, Offset p, Color farbe, bool an) {
    final r = an ? 8.5 : 6.5;
    c
      ..drawCircle(p + const Offset(3, 5), r, Paint()..color = const Color(0x66000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2))
      ..drawCircle(p, r, Paint()..color = Color.lerp(farbe, Colors.black, 0.12)!)
      ..drawCircle(p - Offset(r * 0.28, r * 0.32), r * 0.42, Paint()..color = Colors.white.withValues(alpha: an ? 0.9 : 0.55));
  }

  @override
  bool shouldRepaint(_Faeden alt) => true;
}
