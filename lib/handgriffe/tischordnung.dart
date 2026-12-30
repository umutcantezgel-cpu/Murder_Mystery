import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../ermittlung/bausteine.dart' show Sprecher;
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../stil/stil.dart';
import '../ui/haptics.dart';
import 'aufgabe.dart';
import 'bild/fundstuecke.dart';
import 'bild/stift.dart';
import 'bild/untergrund.dart';
import 'handgriff.dart';
import 'rahmen.dart';
import 'tischordnung_spiel.dart';

/// Leute an einen Tisch setzen. Man zieht jeden auf einen Stuhl oder tippt erst
/// die Person und dann den Stuhl an. Neben jedem Wunsch steht sofort, ob er
/// erfüllt ist; sind es alle, gehen die Kerzen an. Mit `bild: beet` sind es
/// Pflanzen in einem Beet, und zum Schluss scheint die Sonne darauf.
class Tischordnung extends StatefulWidget {
  const Tischordnung({super.key, required this.szene, required this.onFertig, required this.onZurueck, this.leute, this.vorher, this.onStand});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback onZurueck;

  /// Name und Aussehen zu einer Kennung. Wer unbekannt ist, ist ein Teller.
  final Sprecher? Function(String id)? leute;
  final Object? vorher;
  final ValueChanged<Object>? onStand;

  @override
  State<Tischordnung> createState() => _TischordnungState();
}

class _TischordnungState extends AufgabeZustand<Tischordnung> {
  late final TischordnungSpiel _spiel = TischordnungSpiel(widget.szene)..uebernimm(widget.vorher);
  late final bool _beet = szene.text('bild') == 'beet';
  late final List<Sprecher?> _leute = [for (final g in _spiel.gaeste) widget.leute?.call(g)];
  _Tischbild? _bild;

  /// Wer angetippt ist und wer gerade am Finger hängt.
  int? _gewaehlt, _hand;
  Offset _handOrt = Offset.zero;

  /// Wo die Tasten stehen: erst die Wartenden, dann die Stühle.
  int _marke = 0;
  bool _tastatur = false;
  double _kerzen = 0;
  VoidCallback? _danach;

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
  bool get richtig => _spiel.geloest;
  @override
  bool get beschaeftigt => _hand != null;
  @override
  String anleitung(L l) => _beet ? l.handgriff_beet_hilfe : l.handgriff_tisch_hilfe;
  @override
  void uebernimm() => _spiel.uebernimm(widget.vorher);

  @override
  void dispose() {
    _bild?.dispose();
    super.dispose();
  }

  @override
  bool takt(double dt) {
    if (!ende || _kerzen == 1) return false;
    _kerzen = ruhig ? 1 : math.min(1, _kerzen + dt / 1.3);
    if (_kerzen == 1) _danach?.call();
    return true;
  }

  @override
  void feiere(VoidCallback danach) {
    _danach = danach;
    Haptics.heavy();
    Klang.instanz.spiele(_beet ? 'blatt' : 'streichholz', laut: 0.7);
  }

  @override
  String? hilf(L l) {
    final i = _spiel.hilf();
    if (i == null) return null;
    _gewaehlt = null;
    _nachZug();
    return _beet ? l.handgriff_beet_tipp(_name(i)) : l.handgriff_tisch_tipp(_name(i));
  }

  String _name(int i) => _leute[i]?.name ?? szene.liste('gaeste')[i].text('name');
  List<int> get _warten => [
    for (var i = 0; i < _spiel.gaeste.length; i++)
      if (_spiel.sitz[i] == null) i,
  ];

  void _setze(int gast, int? stuhl) {
    if (ende) return;
    setState(() {
      _spiel.setze(gast, stuhl);
      _gewaehlt = null;
    });
    Haptics.medium();
    Klang.instanz.spiele(_beet ? 'blatt' : _leute[gast] == null ? 'regung_geschirr' : (stuhl == null ? 'karte' : 'regung_stuhl'), laut: 0.6);
    merke();
    _nachZug();
  }

  void _nachZug() {
    if (_spiel.geloest) WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? pruefe() : null);
  }

  void _tippeGast(int i) {
    if (ende) return;
    final g = _gewaehlt, s = _spiel.sitz[i];
    if (g != null && g != i && s != null) return _setze(g, s);
    Haptics.light();
    setState(() => _gewaehlt = g == i ? null : i);
  }

  void _tippeStuhl(int s) {
    if (ende) return;
    if (_gewaehlt case final g?) return _setze(g, s);
    if (_spiel.gastAuf(s) case final i?) return _tippeGast(i);
    melde(anleitung(L.of(context)));
  }

  bool _taste(KeyEvent e) {
    if (ende) return true;
    final k = e.logicalKey, w = _warten, n = w.length + _spiel.stuehle;
    if (handgriffPfeile.contains(k)) {
      if (e is KeyUpEvent) return true;
      final vor = k == LogicalKeyboardKey.arrowRight || k == LogicalKeyboardKey.arrowDown;
      setState(() {
        _tastatur = true;
        _marke = (_marke + (vor ? 1 : -1)) % n;
      });
      return true;
    }
    if (handgriffDruck.contains(k)) {
      if (e is! KeyDownEvent) return true;
      final nahm = _gewaehlt == null;
      setState(() => _tastatur = true);
      _marke < w.length ? _tippeGast(w[_marke]) : _tippeStuhl(_marke - w.length);
      // Wer jemanden hochgehoben hat, will gleich zu den Stühlen.
      if (nahm && _gewaehlt != null && _marke < w.length) setState(() => _marke = w.length);
      return true;
    }
    return false;
  }

  void _lasse(int gast) {
    final b = _bild!, wo = _handOrt;
    int? stuhl;
    var nah = b.r * 1.7;
    for (var s = 0; s < _spiel.stuehle; s++) {
      final d = (b.stuhl(s) - wo).distance;
      if (d < nah) {
        nah = d;
        stuhl = s;
      }
    }
    _hand = null;
    if (stuhl != null) return _setze(gast, stuhl);
    if (b.ablage.inflate(20).contains(wo)) return _setze(gast, null);
    setState(() {});
  }

  /// „Frau Doktor Yilmaz“ passt nur in zwei Zeilen unter einen Kopf.
  static String _zweizeilig(String name) {
    final i = name.length > 9 ? name.lastIndexOf(' ') : -1;
    return i < 0 ? name : '${name.substring(0, i)}\n${name.substring(i + 1)}';
  }

  Widget _gast(int i, _Tischbild b, List<int> warten) {
    final zieht = _hand == i, sitz = _spiel.sitz[i];
    final mitte = zieht ? _handOrt : (sitz != null ? b.stuhl(sitz) : b.warteplatz(warten.indexOf(i), warten.length));
    final an = _gewaehlt == i || zieht, marke = _tastatur && (sitz == null ? _marke == warten.indexOf(i) : _marke == warten.length + sitz);
    final r = b.r * (an ? 1.14 : 1), f = MFarben.von(context), name = _name(i), breite = b.r * 2.9, schild = sitz == null || zieht ? b.warteBreite(warten.length) : b.schildBreite;
    final bild = _leute[i] == null
        ? CustomPaint(size: Size.square(r * 2), painter: fundstuecke.containsKey(_spiel.gaeste[i]) ? _PflanzenMaler(_spiel.gaeste[i], sitz == null ? 0 : _kerzen) : const _TellerMaler())
        : MPortrait(look: _leute[i]!.look, groesse: r * 2, kreis: true, rahmen: false);
    return AnimatedPositioned(
      key: ValueKey('gast-$i'),
      duration: zieht || ruhig ? Duration.zero : const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      left: mitte.dx - breite / 2,
      top: mitte.dy - r - 3,
      width: breite,
      child: Semantics(
        container: true,
        button: true,
        selected: an,
        label: sitz == null ? name : _beet ? L.of(context).handgriff_beet_platz(name, sitz + 1) : L.of(context).handgriff_tisch_platz(name, sitz + 1),
        excludeSemantics: true,
        onTap: () => _tippeGast(i),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _tippeGast(i),
          onPanStart: ende
              ? null
              : (d) {
                  Haptics.light();
                  setState(() {
                    _hand = i;
                    _gewaehlt = null;
                    _tastatur = false;
                    _handOrt = mitte;
                  });
                },
          onPanUpdate: (d) => _hand == i ? setState(() => _handOrt += d.delta) : null,
          onPanEnd: (_) => _hand == i ? _lasse(i) : null,
          onPanCancel: () => _hand == i ? setState(() => _hand = null) : null,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: an ? f.akzentHell : (marke ? f.papier : const Color(0xFF6B4A24)),
                  boxShadow: [BoxShadow(color: const Color(0xAA000000), blurRadius: an ? 14 : 6, offset: Offset(0, an ? 8 : 3))],
                ),
                child: bild,
              ),
              const SizedBox(height: 2),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: math.min(schild, breite)),
                child: DecoratedBox(
                  decoration: const BoxDecoration(color: Color(0xCC120D0A), borderRadius: BorderRadius.all(Radius.circular(6))),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(_zweizeilig(name), textAlign: TextAlign.center, style: MSchrift.von(context).leise.copyWith(fontSize: 12, height: 1.12, color: f.papier)),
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

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), erfuellt = _spiel.regeln.where((r) => _spiel.stimmt(r) ?? false).length;
    return HandgriffRahmen(
      titel: szene.text('titel'),
      auftrag: szene.text('auftrag', anleitung(l)),
      stand: l.handgriff_stand(erfuellt, _spiel.regeln.length),
      onZurueck: onZurueck,
      onTipp: ende ? null : tipp,
      onTaste: _taste,
      tasten: HandgriffTaste.waehlen(l),
      meldung: meldung ?? (_spiel.sitz.nonNulls.isEmpty && _gewaehlt == null ? anleitung(l) : null),
      szene: LayoutBuilder(
        builder: (context, box) {
          final s = box.biggest, polster = MediaQuery.paddingOf(context), scaler = MediaQuery.textScalerOf(context), breit = s.width >= 760 && s.width > s.height;
          final oben = polster.top + HandgriffRahmen.oben + math.max(0.0, scaler.scale(14) - 14) * 2.6, unten = s.height - polster.bottom - HandgriffRahmen.unten - 36;
          final blattBreite = breit ? math.min(360.0, s.width * 0.32) : math.min(s.width - 24, 560.0);
          final blattHoehe = _Wunschblatt.hoehe(_spiel.regeln, blattBreite, scaler);
          final frei = breit ? Rect.fromLTRB(blattBreite + 44, oben, s.width - 20, unten) : Rect.fromLTRB(8, oben + blattHoehe + 8, s.width - 8, math.max(unten, oben + blattHoehe + 300));
          if (_bild?.pixel != s || _bild?.frei != frei) {
            _bild?.dispose();
            _bild = _Tischbild(_spiel, s, frei, math.min(MediaQuery.devicePixelRatioOf(context), 2));
          }
          final b = _bild!, warten = _warten;
          final reihe = [for (var i = 0; i < _spiel.gaeste.length; i++) if (i != _hand) i, ?_hand];
          return Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(painter: _TischMaler(b, _kerzen, _gewaehlt != null || _hand != null, _spiel, _tastatur ? _marke - warten.length : -1)),
              for (final m in _spiel.marken)
                if (b.marke(m) case final o)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomSingleChildLayout(
                        delegate: _SchildOrt(o),
                        child: DecoratedBox(
                          decoration: BoxDecoration(color: const Color(0xE6F3EAD6), borderRadius: BorderRadius.circular(4), boxShadow: const [BoxShadow(color: Color(0x88000000), blurRadius: 4, offset: Offset(0, 2))]),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            child: Text(m.name, style: MDruckSchrift.maschine.copyWith(fontSize: 12, color: const Color(0xFF2F251E))),
                          ),
                        ),
                      ),
                    ),
                  ),
              for (var i = 0; i < _spiel.stuehle; i++)
                Positioned.fromRect(
                  key: ValueKey('stuhl-$i'),
                  rect: Rect.fromCircle(center: b.stuhl(i), radius: b.r * 1.25),
                  child: Semantics(
                    container: true,
                    button: true,
                    label: _beet ? l.handgriff_beet_stelle(i + 1) : l.handgriff_tisch_stuhl(i + 1),
                    child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => _tippeStuhl(i)),
                  ),
                ),
              for (final i in reihe) _gast(i, b, warten),
              Positioned(
                left: breit ? 20 : (s.width - blattBreite) / 2,
                top: breit ? math.max(oben, frei.center.dy - blattHoehe / 2) : oben,
                width: blattBreite,
                height: blattHoehe,
                child: IgnorePointer(child: _Wunschblatt(_spiel)),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Was sich die Leute wünschen, mit einem Haken, sobald es stimmt.
class _Wunschblatt extends StatelessWidget {
  const _Wunschblatt(this.spiel);

  final TischordnungSpiel spiel;

  static TextStyle get _stil => MDruckSchrift.text.copyWith(fontSize: 14, height: 1.22, color: const Color(0xFF2F251E));

  static double hoehe(List<Tischregel> regeln, double breite, TextScaler scaler) {
    var h = 18.0;
    for (final r in regeln) {
      final p = TextPainter(text: TextSpan(text: r.text, style: _stil), textDirection: TextDirection.ltr, textScaler: scaler)..layout(maxWidth: breite - 50);
      h += p.height + 5;
      p.dispose();
    }
    return h;
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: const BlattMaler(),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 14, 0),
      child: Column(
        children: [
          for (final r in spiel.regeln)
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 24,
                    child: AnimatedSwitcher(
                      duration: MBewegung.schnell(context),
                      layoutBuilder: mBlendstapel,
                      child: switch (spiel.stimmt(r)) {
                        true => const Icon(Icons.check_rounded, key: ValueKey(1), size: 18, color: Color(0xFF3E7A3A)),
                        false => const Icon(Icons.close_rounded, key: ValueKey(2), size: 17, color: Color(0xFFB03A30)),
                        null => const Icon(Icons.circle_outlined, key: ValueKey(3), size: 12, color: Color(0xFF8B7355)),
                      },
                    ),
                  ),
                  Expanded(child: Text(r.text, style: _stil)),
                ],
              ),
            ),
        ],
      ),
    ),
  );
}

/// Maße des Tischs und alles, was sich nicht ändert, einmal gerastert.
class _Tischbild {
  _Tischbild(this.spiel, this.pixel, this.frei, double dichte) {
    final mehr = math.max(spiel.oben, spiel.unten), wartend = spiel.gaeste.length;
    // Die Wartenden stehen unten in einer Reihe, notfalls in zweien.
    reihen = frei.width / wartend < 52 ? 2 : 1;
    r = math.min(math.min(40, frei.height * (beet ? 0.06 : 0.07)), frei.width / (mehr + 1.4) / 2.35);
    final zeile = r * 2 + _namen;
    ablage = Rect.fromLTRB(frei.left, frei.bottom - zeile * reihen - 4, frei.right, frei.bottom);
    // Schilder unter der unteren Reihe brauchen Platz, sonst liegen sie unter den Wartenden.
    final vorn = spiel.oben + spiel.rechts, schilder = !beet && spiel.marken.any((m) => m.stellen.any((i) => i >= vorn && i < vorn + spiel.unten));
    final feld = Rect.fromLTRB(frei.left, frei.top, frei.right, ablage.top - (schilder ? 32 : 6)), seite = r * 2.3;
    final hoch = math.min(feld.height - r * 4.7 - 52, 190.0), breite = math.min(feld.width - seite * 2 + r * 0.7, mehr * r * 3.4);
    tisch = Rect.fromCenter(center: Offset(feld.center.dx, feld.center.dy + r * 0.35 - 6), width: breite, height: math.max(60, hoch));
    grund = rastere(pixel * dichte, (c) {
      const u = 6.0;
      c.scale(dichte * u);
      final g = pixel / u;
      beet ? Untergrund(c, g, 57, farbe: const Color(0xFF46652E)).male('gras') : Untergrund(c, g, 57, farbe: const Color(0xFF6A4526)).male('dielen');
      c.scale(1 / u);
      beet ? _maleBeet(c) : _male(c, Stift(c, 12));
      c.drawRect(Offset.zero & pixel, Paint()..shader = ui.Gradient.radial(tisch.center, pixel.longestSide * 0.62, const [Color(0x22FFC878), Color(0x33080402), Color(0xD9050302)], const [0, 0.5, 1]));
    });
  }

  final TischordnungSpiel spiel;
  final Size pixel;
  final Rect frei;
  late final bool beet = spiel.szene.text('bild') == 'beet';
  late final double r;
  late final int reihen;
  late final Rect tisch, ablage;
  late final ui.Image grund;

  /// Höhe für ein Namensschild mit zwei Zeilen.
  static const _namen = 36.0;

  /// So breit darf ein Schild sein, ohne an das des Nachbarn zu stoßen.
  double get schildBreite => tisch.width / math.max(1, math.max(spiel.oben, spiel.unten)) - 4;
  double warteBreite(int von) => math.min(ablage.width / math.max(1, (von / reihen).ceil()), r * 3.1) - 4;

  Offset stuhl(int s) => spiel.ort(s, tisch, r * 0.95);

  Offset warteplatz(int i, int von) {
    final jeReihe = (von / reihen).ceil(), zeile = i ~/ math.max(1, jeReihe), inZeile = math.min(jeReihe, von - zeile * jeReihe);
    final weit = math.min(ablage.width / math.max(1, jeReihe), r * 3.1);
    return Offset(ablage.center.dx + (i - zeile * jeReihe - (inZeile - 1) / 2) * weit, ablage.top + r + 5 + zeile * (r * 2 + _namen));
  }

  /// Ein Schild außen neben den Stühlen, zu denen die Marke gehört.
  Offset marke(Tischmarke m) {
    var o = Offset.zero;
    for (final s in m.stellen) {
      o += spiel.ort(s, tisch, r * 0.95);
    }
    o = o / m.stellen.length.toDouble();
    // Im Beet liegt ein Schild für beide Reihen auf dem Brett dazwischen.
    if (beet && (o.dy - tisch.center.dy).abs() < 1) return o;
    if (m.stellen.length == 1 && (o.dy - tisch.center.dy).abs() < 1) return o + Offset(0, r + _namen + 12);
    return o + Offset(0, o.dy < tisch.center.dy ? -r * 1.65 : r + _namen + 12);
  }

  void _male(Canvas c, Stift s) {
    // Stühle.
    for (var i = 0; i < spiel.stuehle; i++) {
      final o = stuhl(i), p = RRect.fromRectAndRadius(Rect.fromCircle(center: o, radius: r * 0.98), Radius.circular(r * 0.36));
      c
        ..drawRRect(p.shift(const Offset(2, 5)), Paint()..color = const Color(0x88000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5))
        ..drawRRect(p, Paint()..color = [const Color(0xFF7B3F2A), const Color(0xFF4F6148), const Color(0xFF8A6A34), const Color(0xFF3F4F66)][i % 4])
        ..drawRRect(p.deflate(r * 0.16), Paint()..color = const Color(0x22FFFFFF))
        ..drawRRect(p, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.4..color = const Color(0x66000000));
    }
    // Tisch und Tuch.
    final t = RRect.fromRectAndRadius(tisch, const Radius.circular(16));
    c
      ..drawRRect(t.shift(const Offset(3, 9)), Paint()..color = const Color(0xAA000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10))
      ..drawRRect(t, Paint()..shader = ui.Gradient.linear(tisch.topLeft, tisch.bottomRight, const [Color(0xFFF7F0E1), Color(0xFFDCD0B8)]))
      ..drawRRect(t.deflate(7), Paint()..style = PaintingStyle.stroke..strokeWidth = 1.6..color = const Color(0x88A9302C))
      ..drawRRect(t.deflate(11), Paint()..style = PaintingStyle.stroke..strokeWidth = 0.7..color = const Color(0x66A9302C));
    for (var i = 1; i < 6; i++) {
      final x = tisch.left + tisch.width * i / 6;
      c.drawLine(Offset(x, tisch.top + 12), Offset(x, tisch.bottom - 12), Paint()..color = const Color(0x12000000)..strokeWidth = 2);
    }
    // Teller mit Löffel, einer je Stuhl.
    for (var i = 0; i < spiel.stuehle; i++) {
      final innen = spiel.ort(i, tisch, -math.min(r * 0.72, tisch.height * 0.2)), k = math.min(r * 0.5, tisch.height * 0.15);
      _teller(c, innen, k);
      final dir = i.isEven ? 1.0 : -1.0;
      c
        ..drawLine(innen + Offset(k * 1.35 * dir, k * 0.7), innen + Offset(k * 1.35 * dir, -k * 0.4), Paint()..color = const Color(0xFF9A9BA0)..strokeWidth = 1.7..strokeCap = StrokeCap.round)
        ..drawOval(Rect.fromCenter(center: innen + Offset(k * 1.35 * dir, -k * 0.65), width: k * 0.36, height: k * 0.56), Paint()..color = const Color(0xFFB9BAC0));
    }
    // Der Topf in der Mitte.
    final m = tisch.center, q = math.min(tisch.height * 0.2, 27.0);
    c
      ..drawCircle(m + const Offset(2, 4), q * 1.05, Paint()..color = const Color(0x55000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4))
      ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: m, width: q * 2.7, height: q * 0.5), Radius.circular(q * 0.2)), Paint()..color = const Color(0xFF9E2F2B))
      ..drawCircle(m, q, Paint()..color = const Color(0xFFC6443C))
      ..drawCircle(m, q * 0.82, Paint()..color = const Color(0xFFE0A24A))
      ..drawCircle(m + Offset(-q * 0.2, -q * 0.24), q * 0.3, Paint()..color = const Color(0x55FFF1C4));
    for (final (x, y, w) in [(-0.3, 0.3, 0.12), (0.36, -0.1, 0.1), (0.1, 0.42, 0.09), (-0.45, -0.1, 0.1)]) {
      c.drawCircle(m + Offset(q * x, q * y), q * w, Paint()..color = const Color(0xFF6E8B3D));
    }
    for (final k in kerzen) {
      c
        ..drawCircle(k + const Offset(1, 2), 6, Paint()..color = const Color(0x44000000))
        ..drawCircle(k, 6, Paint()..color = const Color(0xFFC79A3F))
        ..drawCircle(k, 3.6, Paint()..color = const Color(0xFFF6EFDD));
    }
  }

  /// Ein Hochbeet aus Brettern, die Pflanzlöcher am Rand, in der Mitte ein Brett zum Treten.
  void _maleBeet(Canvas c) {
    const u = 6.0;
    var aussen = tisch;
    for (var i = 0; i < spiel.stuehle; i++) {
      aussen = aussen.expandToInclude(Rect.fromCenter(center: stuhl(i) + const Offset(0, _namen * 0.4), width: r * 2.5, height: r * 2.4 + _namen * 0.8));
    }
    final s = Stift(c, 12), e = aussen.inflate(4);
    c
      ..save()
      ..scale(u);
    Rect k(Rect x) => Rect.fromLTRB(x.left / u, x.top / u, x.right / u, x.bottom / u);
    final rahmen = k(e.inflate(9)), erde = k(e);
    s
      ..koerper(eckPfad(rahmen.center, rahmen.width, rahmen.height, 0.8), const Color(0xFF7D5A37), h: 1.1)
      ..koerper(eckPfad(erde.center, erde.width, erde.height, 0.4), const Color(0xFF3A271A), h: 0.1);
    s.koernung(eckPfad(erde.center, erde.width - 0.6, erde.height - 0.6), 1100, const Color(0xFF6A4C32), const Color(0xFF1C120B), r: 0.2);
    final brett = k(tisch.deflate(math.min(r * 0.3, 10)));
    s.koerper(eckPfad(brett.center, brett.width, brett.height * 0.36, 0.3), const Color(0xFF9A7A52), h: 0.5);
    for (var i = 0; i < 4; i++) {
      final y = brett.center.dy + brett.height * (-0.12 + i * 0.08);
      s.strich(Offset(brett.left + 1, y), Offset(brett.right - 1, y + 0.2), const Color(0x44432A14), 0.12);
    }
    for (var i = 0; i < spiel.stuehle; i++) {
      final o = stuhl(i) / u, w = r / u;
      s
        ..koerper(s.klecks(o, w * 1.12, w * 1.05, ecken: 13, unruhe: 0.1), const Color(0xFF50372A), h: 0.35, glanz: 0.12)
        ..koerper(ovalPfad(o, w * 1.6, w * 1.5), const Color(0xFF1E130C), h: 0.05);
    }
    c.restore();
  }

  late final kerzen = [for (final x in [-0.26, 0.26]) tisch.center + Offset(tisch.width * x, 0)];

  void dispose() => grund.dispose();
}

void _teller(Canvas c, Offset o, double k) {
  c
    ..drawCircle(o + const Offset(1, 2), k * 1.02, Paint()..color = const Color(0x44000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2))
    ..drawCircle(o, k, Paint()..color = const Color(0xFFFDFBF5))
    ..drawCircle(o, k * 0.9, Paint()..style = PaintingStyle.stroke..strokeWidth = math.max(0.8, k * 0.06)..color = const Color(0xFF6C93B8))
    ..drawCircle(o, k * 0.64, Paint()..color = const Color(0xFFEDE8DC));
}

/// Der Teller, den man für jemanden hinstellt, der noch nicht da ist.
class _TellerMaler extends CustomPainter {
  const _TellerMaler();

  @override
  void paint(Canvas c, Size g) {
    final m = g.center(Offset.zero), r = g.width / 2;
    c.drawCircle(m, r, Paint()..color = const Color(0xFF7FA9C9));
    _teller(c, m, r * 0.82);
    final stern = Path();
    for (var i = 0; i < 10; i++) {
      final o = m + Offset.fromDirection(-math.pi / 2 + i * math.pi / 5, i.isEven ? r * 0.44 : r * 0.19);
      i == 0 ? stern.moveTo(o.dx, o.dy) : stern.lineTo(o.dx, o.dy);
    }
    c.drawPath(stern..close(), Paint()..color = const Color(0xFFD8A63C));
  }

  @override
  bool shouldRepaint(_TellerMaler alt) => false;
}

/// Eine Pflanze auf einem runden Fleck Erde. [wachs] lässt sie zum Schluss größer werden.
class _PflanzenMaler extends CustomPainter {
  const _PflanzenMaler(this.was, this.wachs);

  final String was;
  final double wachs;

  @override
  void paint(Canvas c, Size g) {
    final r = g.width / 2, f = fundstuecke[was]!, k = r * 1.62 / math.max(f.breite, f.hoehe) * (1 + 0.24 * Curves.easeOutBack.transform(wachs));
    c
      ..translate(r, r)
      ..drawCircle(Offset.zero, r, Paint()..shader = ui.Gradient.radial(Offset(-r * 0.3, -r * 0.4), r * 1.7, const [Color(0xFFB79A6C), Color(0xFF6E5233)]))
      ..scale(k);
    maleFundstueck(c, was, 9);
  }

  @override
  bool shouldRepaint(_PflanzenMaler alt) => alt.was != was || alt.wachs != wachs;
}

class _TischMaler extends CustomPainter {
  _TischMaler(this.b, this.kerzen, this.sucht, this.spiel, this.marke);

  final _Tischbild b;
  final double kerzen;
  final bool sucht;
  final TischordnungSpiel spiel;
  final int marke;

  @override
  void paint(Canvas c, Size size) {
    c.drawImageRect(b.grund, Offset.zero & Size(b.grund.width.toDouble(), b.grund.height.toDouble()), Offset.zero & size, Paint()..filterQuality = FilterQuality.medium);
    for (var i = 0; i < spiel.stuehle; i++) {
      final leer = spiel.gastAuf(i) == null;
      if (!(sucht && leer) && i != marke) continue;
      c.drawCircle(b.stuhl(i), b.r * 1.08, Paint()..style = PaintingStyle.stroke..strokeWidth = i == marke ? 3.4 : 2..color = i == marke ? const Color(0xFFF3EAD6) : const Color(0xCCFFC95E));
    }
    if (kerzen == 0) return;
    final t = Curves.easeOut.transform(kerzen);
    if (b.beet) {
      final weit = b.tisch.longestSide * (0.5 + 0.35 * t);
      c.drawCircle(b.tisch.center, weit, Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.radial(b.tisch.center, weit, [Color.fromRGBO(255, 214, 120, 0.4 * t), const Color(0x00FFC860)]));
      return;
    }
    for (final k in b.kerzen) {
      c
        ..drawCircle(k, b.tisch.width * 0.42 * t, Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.radial(k, b.tisch.width * 0.42 * t + 1, [Color.fromRGBO(255, 190, 96, 0.42 * t), const Color(0x00FFB050)]))
        ..drawOval(Rect.fromCenter(center: k - Offset(0, 5 * t), width: 6 * t, height: 13 * t), Paint()..color = const Color(0xFFFFE9A8))
        ..drawOval(Rect.fromCenter(center: k - Offset(0, 3 * t), width: 3 * t, height: 7 * t), Paint()..color = const Color(0xFFFF9D3C));
    }
  }

  @override
  bool shouldRepaint(_TischMaler alt) => true;
}

/// Ein Schild mittig auf einem Punkt, aber nie über den Rand hinaus.
class _SchildOrt extends SingleChildLayoutDelegate {
  const _SchildOrt(this.mitte);
  final Offset mitte;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints c) => BoxConstraints(maxWidth: math.min(120, c.maxWidth));

  @override
  Offset getPositionForChild(Size feld, Size schild) => Offset((mitte.dx - schild.width / 2).clamp(4.0, math.max(4.0, feld.width - schild.width - 4)), mitte.dy - schild.height / 2);

  @override
  bool shouldRelayout(_SchildOrt alt) => alt.mitte != mitte;
}
