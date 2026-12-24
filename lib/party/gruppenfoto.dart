import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart';
import 'package:mordakte_core/runden.dart' hide KartenQuelle;

import '../game/game_view.dart';
import '../game/szenen_erweiterung.dart';
import '../game/welt_szene.dart';
import '../stil/mappe/material.dart' show PapierMaler;
import '../stil/stil.dart';
import 'daten.dart';
import 'karten_quelle.dart';
import 'sitzung.dart';

/// Die Szene des Gruppenfotos am Ende des Abends: Alle Figuren der Runde stehen
/// in Reihen in einem Raum ihres Falls, der Detektiv mit der Lupe in der Mitte.
/// Nur Darstellung nach dem Ende, ohne Eingabe und ohne Ermittlung.
class GruppenfotoSzene extends WeltSzene implements GefuehrteSzene, SzenenFoto {
  GruppenfotoSzene(PartyDaten daten, this.rollen, {required this.jubel, String taeter = '', this.unterTitel = false}) : taeter = daten.npcKennung[taeter], super(daten, const _Ende()) {
    aufstellung = Fotoaufstellung.finde(raster, daten.szenario.map.rooms, rollen.length);
    final d = aufstellung.detektiv;
    stelleDetektiv(d.dx, d.dy);
    zeigeFall();
    _timer = Timer.periodic(const Duration(milliseconds: 250), (_) => zeigeWelt());
  }

  /// Wer auf dem Bild ist (Kanon-Kennungen), in der Reihenfolge der Plätze.
  final List<String> rollen;

  @override
  final bool jubel;

  @override
  final String? taeter;

  /// Über den Köpfen bleibt Platz für einen Titel.
  final bool unterTitel;

  late final Fotoaufstellung aufstellung;
  late final Timer _timer;

  @override
  Size get ausschnitt => unterTitel ? Size(aufstellung.ausschnitt.width, aufstellung.ausschnitt.height * 1.3) : aufstellung.ausschnitt;

  @override
  bool get zeigtErmittlung => false;

  @override
  String get detektivName => '';

  @override
  ({List<NpcView> npcs, Set<String> gehend}) figurenAnsicht() => (
    npcs: [
      for (final (i, r) in rollen.indexed)
        if (daten.npcKennung[r] case final npc?) NpcView(id: npc, x: aufstellung.plaetze[i].dx, y: aufstellung.plaetze[i].dy, alive: true),
    ],
    gehend: const <String>{},
  );

  @override
  Offset? get kamera => unterTitel ? aufstellung.mitte - const Offset(0.7, 0.7) : aufstellung.mitte;

  static const _warm = Color(0xFFFFDDB0), _lampe = Color(0xFFE6B57A);

  /// Festlich hell: jede Lampe an, dazu ein weiches Licht von vorn auf die Gruppe.
  @override
  SzenenLicht? get licht {
    final m = aufstellung.mitte;
    return SzenenLicht(
      dunkel: 0.24,
      taschenlampe: false,
      punkte: [
        ...dekoKerzen,
        for (final r in daten.kanon.graph.raeume.values) SzenenLichtpunkt(r.x + r.b / 2, r.y + r.l / 2, z: 2.2, radius: math.max(r.b, r.l) * 0.7, farbe: _lampe),
        SzenenLichtpunkt(m.dx + 0.8, m.dy + 0.8, z: 2, radius: 5.5, farbe: _warm),
      ],
    );
  }

  @override
  void move(double x, double y, double facing) {}

  @override
  void send(Command command) {}

  @override
  String? npcAktion(String npcId) => null;

  @override
  bool npcUntersuchen(String npcId) => false;

  @override
  String? hotspotAktion(String hotspotId) => null;

  @override
  bool get eingabeGesperrt => true;

  @override
  SzenenPose? get figurenPose => null;

  @override
  double get posenFortschritt => 0;

  @override
  Offset? get handlungsZiel => null;

  @override
  void szenenSchritt(double sekunden) {}

  @override
  Future<void> dispose() async {
    if (entsorgt) return;
    _timer.cancel();
    await super.dispose();
  }
}

/// Wer auf dem Gruppenfoto wo steht: Reihen quer durchs Bild, auf Lücke
/// versetzt, die hintere zuerst.
class Fotoaufstellung {
  Fotoaufstellung._(this.plaetze, this.reihen, this.detektiv, this.mitte, this.ausschnitt);

  /// Plätze der Rollen in Kacheln, reihenweise von links nach rechts.
  final List<Offset> plaetze;

  /// Länge jeder Reihe (hinten zuerst), ohne den Detektiv.
  final List<int> reihen;
  final Offset detektiv, mitte;
  final Size ausschnitt;

  /// Abstand nebeneinander (entlang x − y) und hintereinander (entlang x + y).
  static const quer = 0.44, tief = 0.62;

  /// Teilt [n] Leute in Reihen von höchstens [breit]; die vordere ist nie länger.
  static List<int> teile(int n, int breit) {
    final zahl = math.max(1, (n / breit).ceil());
    return [for (var i = 0; i < zahl; i++) n ~/ zahl + (i < n % zahl ? 1 : 0)];
  }

  /// Sucht den schönsten freien Platz: im größten Raum mit Dach zuerst, nahe
  /// seiner Mitte und ohne Möbel vor den Beinen. Findet sich keiner, rücken die Reihen zusammen.
  static Fotoaufstellung finde(TileGrid raster, List<RoomDef> raeume, int n) {
    final sortiert = [...raeume]..sort((a, b) => a.outdoor != b.outdoor ? (a.outdoor ? 1 : -1) : (b.w * b.h).compareTo(a.w * a.h));
    for (final breit in [if (n > 12) 8, 7, 6, 5, 4]) {
      final reihen = teile(n, breit);
      for (final r in sortiert) {
        Fotoaufstellung? beste;
        var weit = double.infinity;
        for (var y = r.y + 0.5; y < r.y + r.h; y += 0.5) {
          for (var x = r.x + 0.5; x < r.x + r.w; x += 0.5) {
            final d = (Offset(x, y) - Offset(r.cx, r.cy)).distance;
            if (d >= weit) continue;
            final a = _bei(Offset(x, y), reihen), alle = [...a.plaetze, a.detektiv];
            // Ein Bild, ein Raum: Niemand steht in der Tür oder dahinter.
            final raum = Rect.fromLTWH(r.x.toDouble(), r.y.toDouble(), r.w.toDouble(), r.h.toDouble());
            if (!alle.every((p) => raum.contains(p) && raster.canStand(p.dx, p.dy, 0.16))) continue;
            final davor = d + 1.4 * alle.where((p) => !raster.canStand(p.dx + 1, p.dy + 1, 0.1)).length;
            if (davor >= weit) continue;
            beste = a;
            weit = davor;
          }
        }
        if (beste != null) return beste;
      }
    }
    final r = sortiert.first;
    return _bei(Offset(r.cx, r.cy), teile(n, 6));
  }

  static Fotoaufstellung _bei(Offset mitte, List<int> reihen) {
    // Der Detektiv steht mitten in der vordersten Reihe.
    final plaetze = <Offset>[];
    var detektiv = mitte;
    var laengste = 0, vorige = 0;
    var versatz = 0.0;
    for (final (i, zahl) in reihen.indexed) {
      final vorn = i == reihen.length - 1, plaetzeHier = vorn ? zahl + 1 : zahl;
      laengste = math.max(laengste, plaetzeHier);
      final t = (i - (reihen.length - 1) / 2) * tief;
      // Gleich lange Reihen rücken gegeneinander um einen halben Platz.
      if (i > 0 && plaetzeHier.isEven == vorige.isEven) versatz = 0.5 - versatz;
      vorige = plaetzeHier;
      for (var k = 0; k < plaetzeHier; k++) {
        final q = (k - (plaetzeHier - 1) / 2 + versatz) * quer;
        final p = mitte + Offset(t + q, t - q);
        vorn && k == plaetzeHier ~/ 2 ? detektiv = p : plaetze.add(p);
      }
    }
    return Fotoaufstellung._(plaetze, reihen, detektiv, mitte, Size(math.max(190, laengste * quer * 64 + 70), 104 + reihen.length * tief * 32));
  }
}

/// Das Ende als Quelle der Karte: keine Runde, keine Entscheidung, kein Zug.
class _Ende implements KartenQuelle {
  const _Ende();

  @override
  PartyPhase get phase => PartyPhase.ende;

  @override
  int get runde => 0;

  @override
  Entscheidung? get laufendeEntscheidung => null;

  @override
  Map<String, String> get gewaehlt => const {};

  @override
  RundenZug? get zug => null;

  @override
  List<AbstecherOrt> get abstecherOffen => const [];
}

/// Gruppenfoto als Abzug mit weißem Rand. Er entwickelt sich beim Öffnen wie
/// ein Sofortbild; darunter stehen die Namen am Tisch, Reihe für Reihe wie im Bild.
class Gruppenfoto extends StatefulWidget {
  const Gruppenfoto({super.key, required this.daten, required this.rollen, required this.name, required this.jubel, this.taeter = '', this.rahmenlos = false});

  /// Das Foto des Abends am Tisch und beim Gastgeber.
  Gruppenfoto.sitzung(PartySitzung s, {super.key, this.rahmenlos = false}) : daten = s.daten, rollen = s.besetzt, name = s.spielerName, jubel = s.ende.richtig, taeter = s.pfad;

  final PartyDaten daten;

  /// Besetzte Rollen (Kanon-Kennungen).
  final List<String> rollen;

  /// Name am Tisch zu einer Rolle.
  final String Function(String rolle) name;

  /// Fall gelöst: Alle reißen die Arme hoch, und es regnet Konfetti.
  final bool jubel;

  /// Wer es war (Kanon-Kennung), leer solange es offen ist.
  final String taeter;

  /// Nur das Bild, so groß wie der Platz, ohne Abzug und Namen (Schlussbild des Abends).
  final bool rahmenlos;

  /// Die Namen am Tisch, Reihe für Reihe wie im Bild (hinten zuerst).
  static List<String> namen(PartySitzung s) {
    final rollen = [for (final r in s.besetzt) if (s.daten.npcKennung.containsKey(r)) r];
    if (rollen.isEmpty) return const [];
    final auf = Fotoaufstellung.finde(TileGrid(s.daten.szenario.map), s.daten.szenario.map.rooms, rollen.length);
    return _reihen(auf, rollen, s.spielerName);
  }

  static List<String> _reihen(Fotoaufstellung auf, List<String> rollen, String Function(String) name) {
    var ab = 0;
    return [for (final zahl in auf.reihen) [for (final r in rollen.skip((ab += zahl) - zahl).take(zahl)) name(r)].join('  ·  ')];
  }

  @override
  State<Gruppenfoto> createState() => _GruppenfotoState();
}

class _GruppenfotoState extends State<Gruppenfoto> {
  GruppenfotoSzene? _szene;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final rollen = [for (final r in widget.rollen) if (widget.daten.npcKennung.containsKey(r)) r];
    if (rollen.isEmpty) return;
    (_szene ??= GruppenfotoSzene(widget.daten, rollen, jubel: widget.jubel, taeter: widget.taeter, unterTitel: widget.rahmenlos)).bewegungReduziert = MediaQuery.disableAnimationsOf(context);
  }

  @override
  void dispose() {
    _szene?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final szene = _szene;
    if (szene == null) return const SizedBox.shrink();
    final ruhig = szene.bewegungReduziert;
    final bild = ExcludeSemantics(
      child: IgnorePointer(
        child: ClipRect(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: ruhig ? 1 : 0, end: 1),
            duration: Duration(milliseconds: ruhig ? 0 : 2600),
            curve: Curves.easeInOut,
            builder: (context, v, bild) => Stack(
              fit: StackFit.expand,
              children: [
                bild!,
                if (szene.jubel && !ruhig) const _Konfetti(),
                if (v < 1) ColoredBox(color: Color.lerp(const Color(0xFFF7F3E6), const Color(0xFF6B5A3C), (v * 2.2).clamp(0.0, 1.0))!.withValues(alpha: 1 - v)),
              ],
            ),
            child: GameView(session: szene, steuerung: false, umgebung: SzenenUmgebung.nacht),
          ),
        ),
      ),
    );
    if (widget.rahmenlos) return bild;
    final namen = Gruppenfoto._reihen(szene.aufstellung, szene.rollen, widget.name);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Transform.rotate(
          angle: -0.012,
          child: DecoratedBox(
            decoration: const BoxDecoration(boxShadow: [BoxShadow(color: Color(0x99000000), blurRadius: 14, offset: Offset(0, 7))]),
            child: CustomPaint(
              painter: const PapierMaler(art: PapierArt.foto, flecken: false),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AspectRatio(aspectRatio: 1.62, child: bild),
                    const SizedBox(height: 8),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        children: [for (final n in namen) Text(n, maxLines: 1, style: MDruckSchrift.hand.copyWith(fontSize: 19, height: 1.25))],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Konfettiregen, solange sich das Bild entwickelt und ein paar Sekunden danach.
class _Konfetti extends StatefulWidget {
  const _Konfetti();

  @override
  State<_Konfetti> createState() => _KonfettiState();
}

class _KonfettiState extends State<_Konfetti> with SingleTickerProviderStateMixin {
  late final _fall = AnimationController(vsync: this, duration: const Duration(milliseconds: 7500))..forward();

  @override
  void dispose() {
    _fall.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(painter: _KonfettiMaler(_fall));
}

class _KonfettiMaler extends CustomPainter {
  _KonfettiMaler(this.fall) : super(repaint: fall);

  final Animation<double> fall;

  static const _farben = [Color(0xFFF2C25B), Color(0xFFE0564A), Color(0xFF58B8A8), Color(0xFF6F8FE0), Color(0xFFF3EAD6), Color(0xFFD77FB4)];
  static final _teile = [
    for (var i = 0, r = math.Random(7); i < 80; i++)
      (x: r.nextDouble(), ab: r.nextDouble() * 0.5, tempo: 0.75 + r.nextDouble() * 0.5, gross: 0.7 + r.nextDouble() * 0.7, dreh: r.nextDouble() * 6.3, farbe: _farben[i % _farben.length]),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (fall.isCompleted) return;
    final g = size.width / 350, farbe = Paint();
    for (final t in _teile) {
      final y = (fall.value - t.ab) * 2.4 * t.tempo;
      if (y <= 0 || y >= 1.05) continue;
      final w = t.dreh + fall.value * 40 * t.tempo;
      canvas
        ..save()
        ..translate(t.x * size.width + math.sin(w * 0.35) * 9 * g, y * size.height - 4)
        ..rotate(w * 0.4)
        // Die Schnipsel taumeln: Sie zeigen mal die Fläche, mal die Kante.
        ..scale(1, 0.25 + 0.75 * math.cos(w).abs())
        ..drawRect(Rect.fromCenter(center: Offset.zero, width: 5.5 * g * t.gross, height: 3.6 * g * t.gross), farbe..color = t.farbe)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_KonfettiMaler alt) => false;
}
