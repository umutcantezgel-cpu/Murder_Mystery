import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../stil/stil.dart';
import '../ui/haptics.dart';
import 'aufgabe.dart';
import 'bild/stift.dart';
import 'bild/untergrund.dart';
import 'handgriff.dart';
import 'knoten_spiel.dart';
import 'rahmen.dart';
import 'vorleser.dart';

/// Zwei Taue verbinden ([KnotenSpiel]). Erst führt man das dünne Ende um das
/// dicke Tau herum, dann tippt man jede Kreuzung an, bis sie richtig liegt, und
/// zuletzt zieht man fest, immer wenn die Welle das Tau durchhängen lässt.
class Knoten extends StatefulWidget {
  const Knoten({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.vorher, this.onStand});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;
  final Object? vorher;
  final ValueChanged<Object>? onStand;

  @override
  State<Knoten> createState() => _KnotenState();
}

class _KnotenState extends AufgabeZustand<Knoten> {
  late final KnotenSpiel _spiel = KnotenSpiel(widget.szene)..uebernimm(widget.vorher);
  _Grund? _grund;

  /// Wie weit das Ende geführt ist (0 bis 1), wie fest der Knoten sitzt, wie weit er gerade wieder aufspringt.
  double _wie = 0, _fest = 0, _uhr = 0, _probe = 0;
  bool _zieht = false, _tastatur = false;
  int _marke = 0, _tippKreuzung = -1;

  @override
  Map<String, Object?> get szene => widget.szene;
  @override
  ValueChanged<HandgriffErgebnis> get onFertig => widget.onFertig;
  @override
  VoidCallback get onZurueck => widget.onZurueck;
  @override
  ValueChanged<Object>? get onStand => widget.onStand;
  @override
  Object? get vorher => widget.vorher;
  @override
  Object get stand => _spiel.stand;
  @override
  bool get beschaeftigt => _zieht;
  @override
  bool get richtig => _spiel.fertig;
  @override
  String anleitung(L l) => l.handgriff_knoten_hilfe;
  @override
  void uebernimm() {
    _spiel.uebernimm(widget.vorher);
    if (_spiel.gefuehrt) _wie = 1;
  }

  @override
  void initState() {
    super.initState();
    if (_spiel.gefuehrt) _wie = 1;
    _fest = _soll;
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? lebe() : null);
  }

  @override
  void dispose() {
    _grund?.dispose();
    super.dispose();
  }

  double get _soll => _spiel.zuege / math.max(1, _spiel.geruettelt);

  /// Das Meer hebt und senkt das Boot: Bei 1 hängt das Tau durch.
  double get _lose => ruhig ? 1 : 0.5 + 0.5 * math.sin(_uhr * 1.45);

  @override
  bool takt(double dt) {
    _uhr += dt;
    _fest += (_soll - _fest) * math.min(1, dt * 7);
    _probe = math.max(0, _probe - dt * 1.6);
    return !ruhig || (_soll - _fest).abs() > 0.004 || _probe > 0;
  }

  void _fuehre(double wie) {
    if (ende || _spiel.gefuehrt) return;
    final vor = _wie;
    setState(() => _wie = wie.clamp(0.0, 1.0));
    for (final k in _Weg.kreuzungen) {
      if ((vor < k.bei) != (_wie < k.bei)) {
        Klang.instanz.spiele('regung_stoff', laut: 0.6);
        Haptics.light();
      }
    }
    // Milo sagt die Zeile, deren Stück das Ende gerade hinter sich hat.
    for (final (i, g) in KnotenSpiel.gruppen.values.indexed) {
      final bei = _Weg.kreuzungen[g.last].bei;
      if (vor < bei && _wie >= bei && i < _spiel.spruch.length) Vorleser.lies(context, _spiel.spruch[i], wer: 'milo');
    }
    if (_wie >= 0.995) {
      _wie = 1;
      _spiel.gefuehrt = true;
      _zieht = false;
      Haptics.medium();
      Klang.instanz.spiele('knopf', laut: 0.5);
      melde(null);
      merke();
    }
  }

  void _kippe(int i) {
    if (ende || _spiel.zuege > 0 || _Weg.kreuzungen[i].bei > _wie) return;
    setState(() {
      _spiel.kippe(i);
      _tippKreuzung = -1;
    });
    Klang.instanz.spiele('regung_seide', laut: 0.8);
    Haptics.light();
    melde(null);
    merke();
    lebe();
  }

  void _ziehFest() {
    if (ende || !_spiel.gefuehrt || _spiel.fertig) return;
    final l = L.of(context), f = _spiel.falsch;
    if (f != null) {
      fehler++;
      _probe = 1;
      Haptics.heavy();
      Klang.instanz.spiele('tau', laut: 0.7, tonhoehe: 1.3);
      melde(_spiel.fehler[KnotenSpiel.gruppe(f)] ?? l.handgriff_wand_nicht, sekunden: 9);
      return lebe();
    }
    if (_lose < 0.55) {
      Haptics.light();
      Klang.instanz.spiele('tau', laut: 0.35, tonhoehe: 1.15);
      return melde(l.handgriff_knoten_warte, sekunden: 5);
    }
    setState(_spiel.zieh);
    Haptics.medium();
    Klang.instanz.spiele('tau');
    melde(null);
    merke();
    lebe();
    if (_spiel.fertig) pruefe();
  }

  @override
  void feiere(VoidCallback danach) => Future<void>.delayed(Duration(milliseconds: ruhig ? 200 : 900), () => mounted ? danach() : null);

  @override
  String? hilf(L l) {
    if (!_spiel.gefuehrt) {
      _fuehre((_Weg.kreuzungen.where((k) => k.bei > _wie + 0.01).firstOrNull?.bei ?? 0.98) + 0.02);
      return l.handgriff_knoten_hilfe;
    }
    final f = _spiel.falsch;
    if (f == null) return l.handgriff_knoten_stimmt;
    setState(() {
      _spiel.kippe(f);
      _tippKreuzung = f;
    });
    Klang.instanz.spiele('regung_seide', laut: 0.8);
    return l.handgriff_knoten_tipp;
  }

  void _vonVorn() {
    if (ende) return;
    setState(() {
      _spiel
        ..gefuehrt = false
        ..zuege = 0
        ..unter.fillRange(0, _spiel.unter.length, false);
      _wie = 0;
      _tippKreuzung = -1;
    });
    melde(null);
    merke();
    lebe();
  }

  bool _taste(KeyEvent e) {
    if (ende) return e.logicalKey != LogicalKeyboardKey.escape;
    final k = e.logicalKey, vor = k == LogicalKeyboardKey.arrowRight || k == LogicalKeyboardKey.arrowDown;
    if (handgriffPfeile.contains(k)) {
      if (e is KeyUpEvent) return true;
      if (!_spiel.gefuehrt) {
        _fuehre(_wie + (vor ? 0.035 : -0.035));
      } else {
        setState(() {
          if (_tastatur) _marke = (_marke + (vor ? 1 : -1)) % _spiel.unter.length;
          _tastatur = true;
        });
      }
      return true;
    }
    if (handgriffDruck.contains(k)) {
      if (e is KeyDownEvent) _spiel.gefuehrt && _tastatur && _spiel.zuege == 0 ? _kippe(_marke) : (_spiel.gefuehrt ? _ziehFest() : _fuehre(_wie + 0.05));
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return HandgriffRahmen(
      titel: szene.text('titel'),
      auftrag: szene.text('auftrag', anleitung(l)),
      stand: _spiel.zuege > 0 ? l.handgriff_klopfen_stand(_spiel.zuege, _spiel.geruettelt) : null,
      onZurueck: onZurueck,
      onTipp: ende ? null : tipp,
      onTaste: _taste,
      werkzeuge: [if (!ende) HandgriffWerkzeug(l.handgriff_locken_vorn, Icons.replay_rounded, gewaehlt: false, onTap: _vonVorn)],
      fertig: ende || !_spiel.gefuehrt || _spiel.fertig ? null : HandgriffFertig(l.handgriff_knoten_ziehen, _ziehFest, schluessel: const Key('knoten-ziehen')),
      meldung: meldung ?? (ende ? null : (!_spiel.gefuehrt ? l.handgriff_knoten_hilfe : (_spiel.zuege == 0 ? l.handgriff_knoten_hilfe_kreuzung : l.handgriff_knoten_hilfe_ziehen))),
      leiste: _spiel.spruch.isEmpty ? null : _Spruch(_spiel.spruch, da: [for (final g in KnotenSpiel.gruppen.values) _Weg.kreuzungen[g.last].bei <= _wie]),
      szene: LayoutBuilder(
        builder: (context, box) {
          final s = box.biggest, polster = MediaQuery.paddingOf(context), oben = polster.top + HandgriffRahmen.oben;
          final frei = Rect.fromLTRB(0, oben, s.width, math.max(oben + 180, s.height - polster.bottom - HandgriffRahmen.unten - 100));
          if (_grund?.pixel != s) {
            _grund?.dispose();
            _grund = _Grund(s, math.min(MediaQuery.devicePixelRatioOf(context), 2));
          }
          final k = math.min(frei.width / 92, frei.height / 84), mitte = frei.center;
          final weg = _Weg(_fest + _probe * 0.4 * math.sin(_probe * math.pi), _spiel.gefuehrt && !ende ? _lose : 0);
          Offset aufs(Offset o) => mitte + (o - _Weg.mitte) * k;
          Offset zurueck(Offset o) => (o - mitte) / k + _Weg.mitte;
          return Stack(
            fit: StackFit.expand,
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTapUp: (d) {
                  if (_tastatur) setState(() => _tastatur = false);
                  final i = weg.kreuzungBei(zurueck(d.localPosition), _wie, 34 / k);
                  if (i != null) _kippe(i);
                },
                onPanStart: (d) => _zieht = !_spiel.gefuehrt && (zurueck(d.localPosition) - weg.stelle(_wie)).distance < 60 / k,
                onPanUpdate: (d) {
                  if (_zieht) _fuehre(weg.naechste(zurueck(d.localPosition), _wie));
                },
                onPanEnd: (_) => _zieht = false,
                onPanCancel: () => _zieht = false,
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _KnotenMaler(_grund!.bild, weg, mitte: mitte, k: k, wie: _wie, uhr: ruhig ? 0 : _uhr, unter: [..._spiel.unter], ringe: _spiel.zuege == 0 && !ende, marke: _tastatur && _spiel.gefuehrt ? _marke : _tippKreuzung, zieht: _zieht, gefuehrt: _spiel.gefuehrt),
                  ),
                ),
              ),
              if (_spiel.gefuehrt && _spiel.zuege == 0)
                for (var i = 0; i < _spiel.unter.length; i++)
                  Positioned.fromRect(
                    key: ValueKey('kreuzung-$i'),
                    rect: Rect.fromCircle(center: aufs(weg.stelle(_Weg.kreuzungen[i].bei)), radius: 20),
                    child: Semantics(container: true, button: true, label: l.handgriff_knoten_ansage(i + 1, _spiel.unter[i] ? 'unten' : 'oben'), onTap: () => _kippe(i), child: const IgnorePointer(child: SizedBox.expand())),
                  ),
            ],
          );
        },
      ),
    );
  }
}

/// Der Merkspruch. Was das Ende schon hinter sich hat, wird hell.
class _Spruch extends StatelessWidget {
  const _Spruch(this.zeilen, {required this.da});

  final List<String> zeilen;
  final List<bool> da;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), schrift = MSchrift.von(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(MMass.s12, 0, MMass.s12, MMass.s8),
      child: DecoratedBox(
        decoration: BoxDecoration(color: const Color(0xB3120E10), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0x55F3EAD6))),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: MMass.s16, vertical: MMass.s8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (i, z) in zeilen.indexed)
                Text(z, textAlign: TextAlign.center, style: schrift.text.copyWith(fontSize: 15, height: 1.3, color: i < da.length && da[i] ? f.akzentHell : f.papier.withValues(alpha: 0.86))),
            ],
          ),
        ),
      ),
    );
  }
}

/// Die beiden Taue in Hundertsteln. [fest] 0 liegt alles locker, 1 ist es zugezogen;
/// [lose] sagt, wie weit das lange Ende gerade durchhängt.
class _Weg {
  _Weg(double fest, double lose) {
    final t = Curves.easeInOut.transform(fest.clamp(0.0, 1.0));
    List<Offset> misch(List<Offset> a, List<Offset> b) => [for (var i = 0; i < a.length; i++) Offset.lerp(a[i], b[i], t)!];
    final d = misch(_duenn, _duennFest);
    d[1] += Offset(0, 15 * lose);
    d[2] += Offset(0, 5 * lose);
    duenn = _rund(d).computeMetrics().first;
    dick = _rund(misch(_dick, _dickFest)).computeMetrics().first;
    // Der Anfang des Wegs liegt weit draußen; geführt wird erst ab hier.
    _von = _offsetBei(duenn, d[2], 0, duenn.length);
    final f = _fest = [for (final (i, p) in [d[3], d[5], d[9], d[11], d[15], d[16], d[17]].indexed) _offsetBei(duenn, p, i == 0 ? _von : 0, duenn.length, bei: kreuzungen[i].bei * (duenn.length - _von) + _von)];
    // Wo das Ende unter sich selbst hindurchmuss.
    selbst = _naechstes(duenn, duenn.getTangentForOffset(f[5])!.position, f[0], f[1]);
  }

  static const mitte = Offset(48, 48);

  /// Grob, wo die Kreuzungen auf dem lockeren Weg liegen (0 bis 1).
  static final kreuzungen = [for (final (i, o) in const [3, 5, 9, 11, 15, 16, 17].indexed) (nr: i, bei: _anteil(o))];

  static double _anteil(int punkt) {
    final m = _rund(_duenn).computeMetrics().first, von = _offsetBei(m, _duenn[2], 0, m.length);
    return (_offsetBei(m, _duenn[punkt], von, m.length) - von) / (m.length - von);
  }

  static const _duenn = [
    Offset(190, 50), Offset(104, 50), Offset(90, 50), Offset(78, 50), Offset(66, 47), Offset(50, 36), Offset(42, 22), Offset(31, 16), Offset(22, 24), Offset(20, 36), //
    Offset(19, 50), Offset(20, 64), Offset(28, 78), Offset(42, 82), Offset(53, 75), Offset(58, 64), Offset(61.5, 45), Offset(66, 36), Offset(71, 22), Offset(74, 11),
  ];
  static const _duennFest = [
    Offset(190, 50), Offset(104, 50), Offset(86, 50), Offset(73, 50), Offset(65, 48), Offset(54, 43), Offset(47, 35), Offset(40, 32), Offset(34.6, 36), Offset(33, 43), //
    Offset(32.4, 50), Offset(33, 57), Offset(38, 65), Offset(45, 67.4), Offset(52, 63.6), Offset(55.6, 57), Offset(60.5, 46.6), Offset(64, 43), Offset(68, 33), Offset(70, 23),
  ];
  static const _dick = [Offset(-90, 64), Offset(-30, 64), Offset(30, 64), Offset(62, 64), Offset(73.6, 60), Offset(78, 50), Offset(73.6, 40), Offset(62, 36), Offset(38, 36), Offset(12, 36), Offset(2, 33)];
  static const _dickFest = [Offset(-90, 57), Offset(-30, 57), Offset(30, 57), Offset(60, 57), Offset(69.6, 55.4), Offset(73, 50), Offset(69.6, 44.6), Offset(60, 43), Offset(38, 43), Offset(12, 43), Offset(2, 40)];

  late final ui.PathMetric duenn, dick;
  late final double _von, selbst;
  late final List<double> _fest;

  /// Weich durch alle Punkte.
  static Path _rund(List<Offset> p) {
    final w = Path()..moveTo(p.first.dx, p.first.dy);
    for (var i = 0; i < p.length - 1; i++) {
      final a = p[math.max(0, i - 1)], b = p[i], c = p[i + 1], d = p[math.min(p.length - 1, i + 2)];
      // Kurze Stücke neben langen: Die Tangente richtet sich nach der Länge des Stücks.
      final l = (c - b).distance, vor = (c - a) / math.max(1, (c - a).distance) * l / 3, nach = (d - b) / math.max(1, (d - b).distance) * l / 3;
      final q = b + vor, r = c - nach;
      w.cubicTo(q.dx, q.dy, r.dx, r.dy, c.dx, c.dy);
    }
    return w;
  }

  static double _naechstes(ui.PathMetric m, Offset o, double von, double bis) {
    var gut = von, nah = double.infinity;
    for (var a = von; a <= bis; a += 0.4) {
      final d = (m.getTangentForOffset(a)!.position - o).distanceSquared;
      if (d < nah) {
        nah = d;
        gut = a;
      }
    }
    return gut;
  }

  static double _offsetBei(ui.PathMetric m, Offset o, double von, double bis, {double? bei}) => bei == null ? _naechstes(m, o, von, bis) : _naechstes(m, o, math.max(von, bei - 24), math.min(bis, bei + 24));

  double _bei(double wie) => _von + (duenn.length - _von) * wie;
  Offset stelle(double wie) => duenn.getTangentForOffset(_bei(wie))!.position;
  double kreuzung(int i) => _fest[i];
  double tip(double wie) => _bei(wie);
  double get anfang => _von;

  /// Wie weit das Ende ist, wenn es [o] am nächsten kommt; es springt dabei nicht.
  double naechste(Offset o, double wie) {
    final a = _naechstes(duenn, o, math.max(_von, _bei(wie) - 14), math.min(duenn.length, _bei(wie) + 14));
    return (a - _von) / (duenn.length - _von);
  }

  int? kreuzungBei(Offset o, double wie, double nah) {
    int? gut;
    var best = nah;
    for (final (i, a) in _fest.indexed) {
      if (kreuzungen[i].bei > wie) continue;
      final d = (duenn.getTangentForOffset(a)!.position - o).distance;
      if (d < best) {
        best = d;
        gut = i;
      }
    }
    return gut;
  }
}

/// Nasses Deck im Laternenlicht, einmal gerastert.
class _Grund {
  _Grund(this.pixel, double dichte) {
    bild = rastere(pixel * dichte, (c) {
      c.scale(dichte);
      final u = math.sqrt(pixel.width * pixel.height) / 84;
      c
        ..save()
        ..scale(u);
      Untergrund(c, pixel / u, 31, farbe: const Color(0xFF5A4638)).male('dielen');
      c.restore();
      final ganz = Offset.zero & pixel, s = Stift(c, 8);
      c.drawRect(ganz, Paint()..color = const Color(0x8A0A1226));
      for (var i = 0; i < 26; i++) {
        final rand = i.isEven, o = Offset(s.z.zwischen(0, pixel.width), rand ? s.z.zwischen(0, pixel.height * 0.16) : s.z.zwischen(pixel.height * 0.8, pixel.height));
        s.hauch(o, s.z.zwischen(u * 3, u * 9), const Color(0x2EE4EDFA));
      }
      c.drawRect(ganz, Paint()..shader = ui.Gradient.radial(Offset(pixel.width * 0.3, pixel.height * 0.24), pixel.longestSide * 0.75, const [Color(0x5CFFC272), Color(0x1AFFB65E), Color(0x99040610)], const [0, 0.42, 1]));
    });
  }

  final Size pixel;
  late final ui.Image bild;
  void dispose() => bild.dispose();
}

class _KnotenMaler extends CustomPainter {
  _KnotenMaler(this.grund, this.weg, {required this.mitte, required this.k, required this.wie, required this.uhr, required this.unter, required this.ringe, required this.marke, required this.zieht, required this.gefuehrt});

  final ui.Image grund;
  final _Weg weg;
  final Offset mitte;
  final double k, wie, uhr;
  final List<bool> unter;
  final bool ringe, zieht, gefuehrt;
  final int marke;

  static const _breitDick = 8.4, _breitDuenn = 4.6;
  static const _hanf = Color(0xFFC29A5E), _wurf = Color(0xFFE8E2D2), _rot = Color(0xFFC0392B);

  @override
  void paint(Canvas c, Size size) {
    c
      ..drawImageRect(grund, Offset.zero & Size(grund.width.toDouble(), grund.height.toDouble()), Offset.zero & size, Paint()..filterQuality = FilterQuality.medium)
      ..save()
      ..translate(mitte.dx, mitte.dy)
      ..rotate(math.sin(uhr * 1.45) * 0.012)
      ..scale(k)
      ..translate(-_Weg.mitte.dx, -_Weg.mitte.dy);
    final tip = weg.tip(wie);
    // Der Weg, der noch vor dem Ende liegt.
    if (!gefuehrt) {
      for (var a = tip + 3.6; a < weg.duenn.length; a += 3.2) {
        c.drawCircle(weg.duenn.getTangentForOffset(a)!.position, 0.62, Paint()..color = const Color(0x99FFF3D6));
      }
    }
    _schatten(c, weg.duenn.extractPath(0, tip), _breitDuenn);
    _schatten(c, weg.dick.extractPath(0, weg.dick.length), _breitDick);
    // Erst alles Dünne, darüber das dicke Tau, und wo das dünne oben liegt, noch einmal ein Stück.
    _tau(c, weg.duenn, 0, tip, _breitDuenn, _wurf, faden: _rot);
    _tau(c, weg.dick, 0, weg.dick.length, _breitDick, _hanf);
    _takling(c, weg.dick, weg.dick.length, _breitDick);
    void oben(double bei, double halb) {
      final a = math.max(0.0, bei - halb), b = math.min(tip, bei + halb);
      if (b <= a) return;
      _schatten(c, weg.duenn.extractPath(a + 0.6, b - 0.6), _breitDuenn, nah: true);
      _tau(c, weg.duenn, a, b, _breitDuenn, _wurf, faden: _rot);
    }

    for (final i in const [0, 1, 2, 3, 4, 6]) {
      if (!unter[i] && weg.kreuzung(i) < tip + _breitDick * 0.6) oben(weg.kreuzung(i), _breitDick * 0.86);
    }
    // Die Kreuzung mit sich selbst.
    if (weg.kreuzung(5) < tip + _breitDuenn) oben(unter[5] ? weg.selbst : weg.kreuzung(5), _breitDuenn * 0.95);
    _takling(c, weg.duenn, tip, _breitDuenn);
    if (ringe) {
      final puls = 0.5 + 0.5 * math.sin(uhr * 3);
      for (var i = 0; i < unter.length; i++) {
        if (weg.kreuzung(i) > tip) continue;
        final o = weg.duenn.getTangentForOffset(weg.kreuzung(i))!.position;
        c
          ..drawCircle(o, 5, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.5..color = const Color(0x66080504))
          ..drawCircle(o, 5, Paint()..style = PaintingStyle.stroke..strokeWidth = i == marke ? 1.1 : 0.55..color = i == marke ? const Color(0xFFFFC46B) : const Color(0xFFFFF3D6).withValues(alpha: gefuehrt ? 0.5 + 0.35 * puls : 0.35));
      }
    }
    if (!gefuehrt) {
      final o = weg.stelle(wie);
      c.drawCircle(o, 5.4 + math.sin(uhr * 4) * 0.7, Paint()..style = PaintingStyle.stroke..strokeWidth = 0.8..color = const Color(0xFFFFC46B).withValues(alpha: zieht ? 1 : 0.75));
    }
    c.restore();
  }

  void _schatten(Canvas c, Path p, double b, {bool nah = false}) => c.drawPath(
    p.shift(nah ? const Offset(0.5, 0.8) : const Offset(1.2, 1.9)),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = b * (nah ? 1.12 : 1)
      ..color = Color.fromRGBO(6, 6, 10, nah ? 0.5 : 0.45)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, nah ? 0.5 : 1.1),
  );

  /// Geschlagenes Tau: dunkler Rand, heller Rücken, schräge Kardeele. Sie sitzen
  /// immer an derselben Stelle, darum passt ein zweites Mal gemalt aufs erste.
  void _tau(Canvas c, ui.PathMetric m, double von, double bis, double b, Color f, {Color? faden}) {
    if (bis - von < 0.2) return;
    final p = m.extractPath(von, bis), s = Stift(c, 3);
    s
      ..linie(p, ton(f, -0.68), b, rund: false)
      ..linie(p, ton(f, -0.2), b * 0.86, rund: false)
      ..linie(p.shift(Offset(-b * 0.07, -b * 0.1)), f, b * 0.56, rund: false);
    final weite = b * 0.62;
    for (var i = (von / weite).ceil(); i * weite <= bis; i++) {
      final t = m.getTangentForOffset(i * weite)!, d = t.vector, n = Offset(-d.dy, d.dx), o = t.position;
      final a = o - n * b * 0.42 - d * b * 0.34, e = o + n * b * 0.42 + d * b * 0.34;
      final z = Path()
        ..moveTo(a.dx, a.dy)
        ..quadraticBezierTo(o.dx - d.dx * b * 0.1, o.dy - d.dy * b * 0.1, e.dx, e.dy);
      s
        ..linie(z, ton(f, -0.55).withValues(alpha: 0.75), b * 0.09)
        ..linie(z.shift(Offset(d.dx * b * 0.13, d.dy * b * 0.13)), ton(f, 0.45).withValues(alpha: 0.5), b * 0.08);
      if (faden != null && i % 3 == 0) s.linie(z.shift(Offset(d.dx * b * 0.3, d.dy * b * 0.3)), faden.withValues(alpha: 0.85), b * 0.16);
    }
  }

  /// Das umwickelte Ende, damit es nicht aufgeht.
  void _takling(Canvas c, ui.PathMetric m, double bis, double b) {
    final t = m.getTangentForOffset(bis)!, p = m.extractPath(math.max(0, bis - b * 0.8), bis), s = Stift(c, 2);
    s
      ..linie(p, const Color(0xFF3B1512), b * 1.08, rund: false)
      ..linie(p, _rot, b * 0.92, rund: false)
      ..linie(p.shift(Offset(-b * 0.12, -b * 0.16)), ton(_rot, 0.35).withValues(alpha: 0.7), b * 0.2, rund: false)
      ..kreis(t.position, b * 0.44, ton(_rot, -0.25));
  }

  @override
  bool shouldRepaint(_KnotenMaler alt) => true;
}
