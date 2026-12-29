import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import '../ui/pfade.dart';
import 'spiel.dart';
import 'vorrat.dart';
import 'zeichen.dart';

/// Was auf einer geheimen Karte steht.
class Kartentext {
  const Kartentext({required this.zeichen, required this.farbe, required this.titel, required this.text, this.fuss, this.marke, this.bild});
  final IconData zeichen;
  final Color farbe;
  final String titel, text;
  final String? fuss, marke;

  /// Ein gemaltes Bild statt des Zeichens, quadratisch mit dieser Kantenlänge.
  final Widget Function(double groesse)? bild;

  static const leer = Color(0xFF4A4038);

  /// Die Karte von [wer] in dieser Runde.
  static Kartentext fuer(L l, Alibispiel spiel, int wer) {
    final r = spiel.r, ahnungslos = spiel.ahnungslos(wer);
    if (r.motiv case (final t, final m)) {
      final thema = spiel.vorrat.motive[t];
      return ahnungslos
          ? Kartentext(zeichen: Icons.question_mark_rounded, farbe: leer, marke: thema.thema, titel: l.alibi_unbekannt, text: l.alibi_skizze_leer)
          : Kartentext(zeichen: Icons.draw_rounded, farbe: const Color(0xFF2F6F7A), marke: thema.thema, titel: thema.motive[m], text: l.alibi_motiv_text);
    }
    final ort = spiel.ortVon(wer);
    if (ort == null) return Kartentext(zeichen: Icons.question_mark_rounded, farbe: leer, titel: l.alibi_leer_titel, text: l.alibi_leer);
    return Kartentext(
      zeichen: ortszeichen[ort.zeichen]!,
      farbe: ort.farbe,
      titel: ort.name,
      text: '${l.alibi_du_warst(ort.wo)} ${ort.rollen[r.rollen[wer]]}',
      fuss: r.art == Rundenart.geschichten ? l.alibi_zwei_fuss : null,
    );
  }
}

/// Eine Karte, die nur offen liegt, solange jemand sie gedrückt hält: mit dem Finger, der Maus oder der Leertaste.
/// Wer mit einem Bildschirmleser oder dem Controller spielt, deckt sie auf und wieder zu.
class Geheimkarte extends StatefulWidget {
  const Geheimkarte({super.key, required this.name, required this.vorn, required this.onGesehen, required this.breite});

  /// Für wen die Karte ist, steht hinten drauf.
  final String name;
  final Kartentext vorn;

  /// Die Karte lag lange genug offen, um sie zu lesen.
  final VoidCallback onGesehen;
  final double breite;

  static const seiten = 0.74;

  @override
  State<Geheimkarte> createState() => GeheimkarteState();
}

class GeheimkarteState extends State<Geheimkarte> with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final _dreht = AnimationController(vsync: this, duration: const Duration(milliseconds: 260), reverseDuration: const Duration(milliseconds: 150));
  Timer? _liest;
  bool _offen = false;

  /// Welcher Finger die Karte hält. Ein zweiter ändert nichts.
  int? _finger;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _liest?.cancel();
    _dreht.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _zeige(false);
  }

  void _zeige(bool offen) {
    if (offen == _offen || !mounted) return;
    setState(() => _offen = offen);
    Klang.instanz.spiele('karte', laut: offen ? 0.6 : 0.4, tonhoehe: offen ? 1 : 0.86);
    _liest?.cancel();
    if (offen) {
      _dreht.forward();
      _liest = Timer(const Duration(milliseconds: 700), widget.onGesehen);
    } else {
      _dreht.reverse();
    }
  }

  static final _tasten = {LogicalKeyboardKey.space, LogicalKeyboardKey.enter, LogicalKeyboardKey.numpadEnter};

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), b = widget.breite, h = b / Geheimkarte.seiten, ruhig = MediaQuery.disableAnimationsOf(context), v = widget.vorn;
    final vorn = AlsBild(rand: 14, child: Eintrittskarte(widget.vorn, breite: b, hoehe: h)), hinten = AlsBild(rand: 14, child: _Hinten(widget.name, breite: b, hoehe: h));
    return Semantics(
      button: true,
      container: true,
      label: _offen ? [?v.marke, v.titel, v.text, ?v.fuss].join('. ') : '${l.alibi_nur_fuer(widget.name)}. ${l.alibi_karte_zeigen}',
      hint: _offen ? l.alibi_karte_zu : null,
      liveRegion: _offen,
      excludeSemantics: true,
      onTap: () => _zeige(!_offen),
      child: Actions(
        actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => _zeige(!_offen))},
        child: Focus(
          includeSemantics: false,
          onFocusChange: (da) => da ? null : _zeige(false),
          onKeyEvent: (_, e) {
            if (!_tasten.contains(e.logicalKey)) return KeyEventResult.ignored;
            if (e is KeyDownEvent) _zeige(true);
            if (e is KeyUpEvent) _zeige(false);
            return KeyEventResult.handled;
          },
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: (e) {
                if (_finger != null) return;
                _finger = e.pointer;
                _zeige(true);
              },
              onPointerUp: (e) => _los(e.pointer),
              onPointerCancel: (e) => _los(e.pointer),
              child: AnimatedBuilder(
                animation: _dreht,
                builder: (context, _) {
                  final t = Curves.easeOut.transform(_dreht.value), auf = t >= 0.5;
                  if (ruhig) return auf ? vorn : hinten;
                  return Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.0011)
                      ..rotateY(auf ? (t - 1) * math.pi : t * math.pi),
                    child: auf ? vorn : hinten,
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _los(int finger) {
    if (finger != _finger) return;
    _finger = null;
    _zeige(false);
  }
}

/// Eine Eintrittskarte: oben der Ort in seiner Farbe, unter der gelochten Linie, was man dort gemacht hat.
class Eintrittskarte extends StatelessWidget {
  const Eintrittskarte(this.text, {super.key, required this.breite, required this.hoehe});
  final Kartentext text;
  final double breite, hoehe;

  @override
  Widget build(BuildContext context) {
    final b = breite, kopf = hoehe * 0.5, hell = const Color(0xFFFFF6E3);
    return CustomPaint(
      painter: _Kartenmaler(text.farbe, naht: 0.5),
      child: SizedBox(
        width: b,
        height: hoehe,
        child: Column(
          children: [
            SizedBox(
              height: kopf,
              child: Padding(
                padding: EdgeInsets.fromLTRB(b * 0.07, b * 0.05, b * 0.07, b * 0.03),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (text.marke case final m?) Text(m, textAlign: TextAlign.center, maxLines: 2, style: MDruckSchrift.leise.copyWith(color: hell, fontSize: b * 0.058, height: 1.15, fontWeight: FontWeight.w600)),
                    Expanded(child: FittedBox(child: text.bild?.call(200) ?? Icon(text.zeichen, color: hell, size: 100))),
                    const SizedBox(height: 4),
                    MGanzeWorte(text.titel, stil: MRohSchrift.titel.copyWith(color: hell, fontSize: b * 0.125, height: 1), minimum: 15, textAlign: TextAlign.center),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(b * 0.08, b * 0.05, b * 0.08, b * 0.05),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: SizedBox(width: b * 0.84, child: Text(text.text, textAlign: TextAlign.center, style: MDruckSchrift.text.copyWith(fontSize: b * 0.066, height: 1.32))),
                      ),
                    ),
                    if (text.fuss case final f?)
                      Padding(
                        padding: EdgeInsets.only(top: b * 0.03),
                        child: Text(f, textAlign: TextAlign.center, style: MDruckSchrift.leise.copyWith(fontSize: b * 0.05, height: 1.2, fontWeight: FontWeight.w600)),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Die Rückseite: ein Fingerabdruck, auf den der Daumen gehört.
class _Hinten extends StatelessWidget {
  const _Hinten(this.name, {required this.breite, required this.hoehe});
  final String name;
  final double breite, hoehe;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: const _Rueckenmaler(),
    child: SizedBox(
      width: breite,
      height: hoehe,
      child: Padding(
        padding: EdgeInsets.fromLTRB(breite * 0.1, breite * 0.14, breite * 0.1, breite * 0.1),
        child: Column(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(color: MDruck.karteikarte, borderRadius: BorderRadius.circular(3)),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: breite * 0.05, vertical: breite * 0.025),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(L.of(context).alibi_nur_fuer(name), maxLines: 1, style: MDruckSchrift.maschine.copyWith(fontSize: breite * 0.075, height: 1.2)),
                ),
              ),
            ),
            Expanded(child: Center(child: Icon(Icons.fingerprint_rounded, size: breite * 0.5, color: const Color(0xFFFFD98A)))),
          ],
        ),
      ),
    ),
  );
}

Path _kartenform(Size g, {double? naht}) {
  final ecke = Radius.circular(g.width * 0.045);
  final karte = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & g, ecke));
  if (naht == null) return karte;
  final y = g.height * naht, r = g.width * 0.04;
  return verschneide(
    PathOperation.difference,
    karte,
    Path()
      ..addOval(Rect.fromCircle(center: Offset(0, y), radius: r))
      ..addOval(Rect.fromCircle(center: Offset(g.width, y), radius: r)),
  );
}

class _Kartenmaler extends CustomPainter {
  const _Kartenmaler(this.farbe, {required this.naht});
  final Color farbe;
  final double naht;

  @override
  void paint(Canvas canvas, Size size) {
    final form = _kartenform(size, naht: naht), y = size.height * naht, b = size.width;
    canvas
      ..drawPath(form.shift(const Offset(0, 4)), Paint()..color = const Color(0x66000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6))
      ..drawPath(form, Paint()..color = MDruck.karteikarte)
      ..save()
      ..clipPath(form)
      ..drawRect(
        Rect.fromLTWH(0, 0, b, y),
        Paint()..shader = LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color.lerp(farbe, Colors.white, 0.12)!, farbe, Color.lerp(farbe, Colors.black, 0.22)!]).createShader(Rect.fromLTWH(0, 0, b, y)),
      );
    // Strahlen hinter dem Zeichen, wie auf alten Eintrittskarten.
    final strahl = Paint()..color = const Color(0x14FFFFFF), mitte = Offset(b / 2, y * 0.46);
    for (var i = 0; i < 12; i++) {
      final w = i * math.pi / 6;
      canvas.drawPath(
        Path()
          ..moveTo(mitte.dx, mitte.dy)
          ..lineTo(mitte.dx + math.cos(w) * b, mitte.dy + math.sin(w) * b)
          ..lineTo(mitte.dx + math.cos(w + math.pi / 14) * b, mitte.dy + math.sin(w + math.pi / 14) * b)
          ..close(),
        strahl,
      );
    }
    final loch = Paint()..color = const Color(0x55000000)..strokeWidth = 2..strokeCap = StrokeCap.round;
    for (var x = b * 0.07; x < b * 0.93; x += b * 0.034) {
      canvas.drawLine(Offset(x, y), Offset(x + b * 0.014, y), loch);
    }
    canvas
      ..restore()
      ..drawPath(form, Paint()..style = PaintingStyle.stroke..strokeWidth = 1..color = const Color(0x40000000));
  }

  @override
  bool shouldRepaint(_Kartenmaler alt) => alt.farbe != farbe || alt.naht != naht;
}

class _Rueckenmaler extends CustomPainter {
  const _Rueckenmaler();

  @override
  void paint(Canvas canvas, Size size) {
    final form = _kartenform(size), b = size.width, innen = Offset.zero & size;
    canvas
      ..drawPath(form.shift(const Offset(0, 4)), Paint()..color = const Color(0x66000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6))
      ..drawPath(form, Paint()..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF2C6F70), Color(0xFF1B4B50)]).createShader(innen))
      ..save()
      ..clipPath(form);
    final linie = Paint()..color = const Color(0x1FFFE9B8)..strokeWidth = 1.4;
    for (var x = -size.height; x < b; x += b * 0.075) {
      canvas
        ..drawLine(Offset(x, 0), Offset(x + size.height, size.height), linie)
        ..drawLine(Offset(x + size.height, 0), Offset(x, size.height), linie);
    }
    canvas
      ..restore()
      ..drawRRect(RRect.fromRectAndRadius(innen.deflate(b * 0.045), Radius.circular(b * 0.03)), Paint()..style = PaintingStyle.stroke..strokeWidth = 1.8..color = const Color(0xAAFFD98A));
  }

  @override
  bool shouldRepaint(_Rueckenmaler alt) => false;
}

/// Ein Ort oder Motiv zum Antippen, wenn geraten wird, und als Andenken an die Runde.
class Kartenschild extends StatelessWidget {
  const Kartenschild({super.key, required this.text, this.ort, this.richtig, this.gewaehlt = false, this.onTap, this.gross = false});
  final String text;
  final Ort? ort;

  /// Null, solange noch geraten wird.
  final bool? richtig;
  final bool gewaehlt;
  final VoidCallback? onTap;

  /// Höher und mit größerer Schrift, für breite Schirme.
  final bool gross;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), farbe = ort?.farbe ?? const Color(0xFF2F6F7A), matt = richtig == false && !gewaehlt, schrift = Color(matt ? 0x99FFF6E3 : 0xFFFFF6E3);
    return Semantics(
      button: onTap != null,
      selected: gewaehlt,
      label: text,
      excludeSemantics: true,
      onTap: onTap,
      child: MTipp(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: gross ? 150 : 88,
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 7),
          decoration: BoxDecoration(
            color: matt ? Color.lerp(farbe, f.grund, 0.62) : farbe,
            borderRadius: BorderRadius.circular(MMass.r6),
            border: Border.all(
              color: switch (richtig) { true => const Color(0xFF9BE08A), false when gewaehlt => const Color(0xFFFF8A78), _ => const Color(0x33FFFFFF) },
              width: richtig == true || gewaehlt ? 3 : 1.2,
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Column(
                children: [
                  Expanded(child: FittedBox(child: Icon(ort == null ? Icons.draw_rounded : ortszeichen[ort!.zeichen], color: schrift))),
                  const SizedBox(height: 4),
                  MGanzeWorte(text, textAlign: TextAlign.center, stil: MSchrift.von(context).text.copyWith(color: schrift, fontSize: gross ? 21 : 17, height: 1.1, fontWeight: FontWeight.w600)),
                ],
              ),
              if (richtig == true) const Positioned(right: 0, top: 0, child: Icon(Icons.check_circle_rounded, color: Color(0xFFCFF5C4))),
              if (richtig == false && gewaehlt) const Positioned(right: 0, top: 0, child: Icon(Icons.cancel_rounded, color: Color(0xFFFFD0C8))),
            ],
          ),
        ),
      ),
    );
  }
}
