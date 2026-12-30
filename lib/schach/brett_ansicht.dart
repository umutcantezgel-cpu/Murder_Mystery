import 'dart:math' as math;

import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import '../stil/stil.dart';
import 'figuren_bild.dart';
import 'regeln.dart';

/// Das Schachbrett zum Anfassen: antippen oder ziehen, mit der Maus oder den Pfeiltasten.
class Schachbrett extends StatefulWidget {
  const Schachbrett({
    super.key,
    required this.brett,
    required this.stand,
    this.weissUnten = true,
    this.onZug,
    this.rat,
    this.onGewaehlt,
    this.ruht = false,
    required this.beschreibung,
    required this.name,
    required this.verwandeln,
  });

  final Brett brett;

  /// Ändert sich mit jedem Zug: Daran merkt das Brett, dass etwas zu zeigen ist.
  final int stand;
  final bool weissUnten;

  /// Ein erlaubter Zug des Spielers. `null`, solange er nicht dran ist.
  final ValueChanged<Zug>? onZug;

  /// Zwei Felder, die jemand vorschlägt.
  final Zug? rat;

  /// Eine eigene Figur wurde in die Hand genommen.
  final ValueChanged<Figur>? onGewaehlt;

  /// E, Eingabe und Leertaste gelten gerade nicht dem Brett, sondern dem, was daneben steht.
  final bool ruht;

  /// Für Bildschirmleser: das ganze Brett und jede Figur auf ihrem Feld.
  final String beschreibung;
  final String Function(Figur f, bool weiss, String feld) name;

  /// Überschrift der Auswahl, wenn ein Bauer ankommt.
  final String verwandeln;

  @override
  State<Schachbrett> createState() => SchachbrettState();
}

class SchachbrettState extends State<Schachbrett> with SingleTickerProviderStateMixin {
  final _fokus = FocusNode(debugLabel: 'Schachbrett');
  late final _lauf = AnimationController(vsync: this, duration: const Duration(milliseconds: 260), value: 1);

  int? _gewaehlt, _unterMaus;
  Offset? _hand;
  late int _zeiger = widget.weissUnten ? feldVon('e2') : feldVon('e7');
  bool _mitTasten = false;
  List<Zug> _zuege = const [];

  /// Der Bauer ist angekommen: Aus diesen Zügen wird gewählt.
  List<Zug> _wahl = const [];

  /// Wer beim letzten Zug geschlagen wurde und noch verblasst.
  (Figur, bool)? _beute;
  Brett get _b => widget.brett;

  FocusNode get fokus => _fokus;

  @override
  void initState() {
    super.initState();
    // Das Brett braucht alle Pfeile. Zurück an der Fernbedienung führt zu den Knöpfen daneben.
    MFokus.beiZurueck(_fokus, _fokus.nextFocus);
  }

  @override
  void didUpdateWidget(Schachbrett oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.stand == widget.stand && identical(oldWidget.brett, widget.brett)) return;
    _lass();
    if (_b.verlauf.isNotEmpty && identical(oldWidget.brett, widget.brett) && widget.stand > oldWidget.stand && !_gezogen) {
      MBewegung.ruhig(context) ? _lauf.value = 1 : _lauf.forward(from: 0);
    } else {
      _lauf.value = 1;
    }
    _gezogen = false;
  }

  /// Der Spieler hat die Figur selbst hinübergezogen, sie muss nicht noch einmal laufen.
  bool _gezogen = false;

  @override
  void dispose() {
    _fokus.dispose();
    _lauf.dispose();
    super.dispose();
  }

  void _lass() {
    _gewaehlt = _hand = null;
    _zuege = _wahl = const [];
  }

  bool _eigene(int feld) => !_b.leer(feld) && _b.istWeiss(feld) == _b.weiss;

  void _waehle(int feld) {
    if (widget.onZug == null) return;
    if (_wahl.isNotEmpty) return setState(_lass);
    final hin = [for (final z in _zuege) if (z.nach == feld) z];
    if (_gewaehlt != null && hin.isNotEmpty) {
      if (hin.length > 1) return setState(() => _wahl = hin);
      return _ziehe(hin.single);
    }
    if (_gewaehlt == feld || !_eigene(feld)) return setState(_lass);
    _nimm(feld);
  }

  void _nimm(int feld) {
    setState(() {
      _gewaehlt = feld;
      _zuege = [for (final z in _b.zuege()) if (z.von == feld) z];
    });
    widget.onGewaehlt?.call(_b.figur(feld)!);
  }

  void _ziehe(Zug z) {
    _beute = _b.leer(z.nach) ? null : (_b.figur(z.nach)!, _b.istWeiss(z.nach));
    setState(_lass);
    widget.onZug?.call(z);
  }

  int? _feldBei(Offset o, double seite) {
    final f = seite / 8, x = (o.dx / f).floor(), y = (o.dy / f).floor();
    if (x < 0 || y < 0 || x > 7 || y > 7) return null;
    return widget.weissUnten ? (7 - y) * 8 + x : y * 8 + 7 - x;
  }

  KeyEventResult _taste(FocusNode n, KeyEvent e) {
    if (e is KeyUpEvent) return KeyEventResult.ignored;
    final s = widget.weissUnten ? 1 : -1, k = e.logicalKey;
    final (dx, dy) = switch (k) {
      LogicalKeyboardKey.arrowLeft || LogicalKeyboardKey.keyA => (-s, 0),
      LogicalKeyboardKey.arrowRight || LogicalKeyboardKey.keyD => (s, 0),
      LogicalKeyboardKey.arrowUp || LogicalKeyboardKey.keyW => (0, s),
      LogicalKeyboardKey.arrowDown || LogicalKeyboardKey.keyS => (0, -s),
      _ => (0, 0),
    };
    if (_wahl.isNotEmpty) {
      if (e is! KeyDownEvent) return KeyEventResult.handled;
      if (dx != 0) {
        setState(() => _wahl = dx == s ? [..._wahl.skip(1), _wahl.first] : [_wahl.last, ..._wahl.take(_wahl.length - 1)]);
      } else if (druck(k)) {
        _ziehe(_wahl.first);
      } else {
        setState(_lass);
      }
      return KeyEventResult.handled;
    }
    if (dx != 0 || dy != 0) {
      final x = (_zeiger & 7) + dx, y = (_zeiger >> 3) + dy;
      // Am Rand führt der Pfeil weiter zu den Knöpfen neben dem Brett.
      if (x < 0 || y < 0 || x > 7 || y > 7) return KeyEventResult.ignored;
      setState(() {
        _zeiger = y * 8 + x;
        _mitTasten = true;
      });
      return KeyEventResult.handled;
    }
    if (e is! KeyDownEvent) return KeyEventResult.ignored;
    if (druck(k)) {
      if (widget.ruht) return KeyEventResult.ignored;
      if (!_mitTasten) {
        setState(() => _mitTasten = true);
      } else {
        _waehle(_zeiger);
      }
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.escape && _gewaehlt != null) {
      setState(_lass);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  /// Eine Taste, mit der man etwas anfasst.
  static bool druck(LogicalKeyboardKey k) => k == LogicalKeyboardKey.enter || k == LogicalKeyboardKey.keyE || k == LogicalKeyboardKey.space || k == LogicalKeyboardKey.numpadEnter;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, platz) {
      final seite = platz.biggest.shortestSide;
      return Center(
        child: SizedBox.square(
          dimension: seite,
          child: Semantics(
            container: true,
            label: widget.beschreibung,
            child: Focus(
              focusNode: _fokus,
              autofocus: true,
              onKeyEvent: _taste,
              onFocusChange: (_) => setState(() {}),
              child: MouseRegion(
                cursor: _unterMaus != null && widget.onZug != null && (_eigene(_unterMaus!) || _zuege.any((z) => z.nach == _unterMaus)) ? SystemMouseCursors.click : MouseCursor.defer,
                onHover: (e) {
                  final f = _feldBei(e.localPosition, seite);
                  if (f != _unterMaus || _mitTasten) {
                    setState(() {
                      _unterMaus = f;
                      _mitTasten = false;
                    });
                  }
                },
                onExit: (_) => setState(() => _unterMaus = null),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (_) => _fokus.requestFocus(),
                  onTapUp: (d) {
                    final f = _feldBei(d.localPosition, seite);
                    _mitTasten = false;
                    if (_wahl.isNotEmpty) return _waehleVerwandlung(d.localPosition, seite);
                    if (f != null) _waehle(f);
                  },
                  onPanStart: (d) {
                    final f = _feldBei(d.localPosition, seite);
                    if (f == null || widget.onZug == null || !_eigene(f) || _wahl.isNotEmpty) return;
                    _mitTasten = false;
                    _nimm(f);
                    _hand = d.localPosition;
                  },
                  onPanUpdate: (d) {
                    if (_hand != null) setState(() => _hand = d.localPosition);
                  },
                  onPanEnd: (_) {
                    final o = _hand;
                    if (o == null) return;
                    final f = _feldBei(o, seite);
                    _hand = null;
                    if (f == null || f == _gewaehlt || !_zuege.any((z) => z.nach == f)) return setState(() {});
                    _gezogen = true;
                    _waehle(f);
                  },
                  onPanCancel: () => setState(() => _hand = null),
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: _Brettmaler(this, seite / 8, MFarben.von(context), Listenable.merge([_lauf])),
                      size: Size.square(seite),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );

  Rect _feldRect(int feld, double f) {
    final x = widget.weissUnten ? feld & 7 : 7 - (feld & 7), y = widget.weissUnten ? 7 - (feld >> 3) : feld >> 3;
    return Rect.fromLTWH(x * f, y * f, f, f);
  }

  /// Wo die vier Figuren zur Auswahl stehen, wenn ein Bauer ankommt.
  Rect _wahlRect(int i, double f) => Rect.fromLTWH(f * 1.4 + i * f * 1.3, f * 3.35, f * 1.3, f * 1.3);

  void _waehleVerwandlung(Offset o, double seite) {
    for (var i = 0; i < _wahl.length; i++) {
      if (_wahlRect(i, seite / 8).contains(o)) return _ziehe(_wahl[i]);
    }
    setState(_lass);
  }
}

class _Brettmaler extends CustomPainter {
  _Brettmaler(this.s, this.f, this.farben, Listenable lauf)
    : stand = s.widget.stand,
      gewaehlt = s._gewaehlt,
      hand = s._hand,
      maus = s._unterMaus,
      zeiger = s._mitTasten && s._fokus.hasFocus ? s._zeiger : null,
      wahl = s._wahl,
      rat = s.widget.rat,
      ziele = {for (final z in s._zuege) z.nach},
      super(repaint: lauf);

  final SchachbrettState s;
  final double f;
  final MFarben farben;
  final int stand;
  final int? gewaehlt, maus, zeiger;
  final Offset? hand;
  final List<Zug> wahl;
  final Zug? rat;
  final Set<int> ziele;

  static const _hell = Color(0xFFD9B98A), _dunkel = Color(0xFF8A5A3C);

  @override
  void paint(Canvas c, Size size) {
    final b = s._b, w = s.widget.weissUnten;
    final ganz = Offset.zero & size;
    c.drawRect(ganz, Paint()..color = _hell);
    final dunkel = Paint()..color = _dunkel..isAntiAlias = false;
    for (var i = 0; i < 64; i++) {
      if (((i & 7) + (i >> 3)).isEven) c.drawRect(s._feldRect(i, f), dunkel);
    }
    _maserung(c, size);
    // Buchstaben und Zahlen am Rand
    for (var i = 0; i < 8; i++) {
      _text(c, '${w ? i + 1 : 8 - i}', Offset(f * 0.06, size.height - (i + 1) * f + f * 0.04), i.isEven ? _hell : _dunkel);
      _text(c, 'abcdefgh'[w ? i : 7 - i], Offset((i + 0.82) * f, size.height - f * 0.27), i.isEven ? _hell : _dunkel);
    }
    void toene(int feld, Color farbe) => c.drawRect(s._feldRect(feld, f), Paint()..color = farbe);
    final letzter = b.verlauf.lastOrNull;
    if (letzter != null) {
      toene(letzter.von, const Color(0x3DFFE27A));
      toene(letzter.nach, const Color(0x5CFFE27A));
    }
    if (gewaehlt case final g?) toene(g, const Color(0x7AFFD54A));
    if (rat case final r?) {
      for (final feld in [r.von, r.nach]) {
        c.drawRect(s._feldRect(feld, f).deflate(f * 0.05), Paint()..color = const Color(0xFF6FE0C2)..style = PaintingStyle.stroke..strokeWidth = f * 0.08);
      }
    }
    if (b.schach) {
      for (var i = 0; i < 64; i++) {
        if (b.figur(i) == Figur.koenig && b.istWeiss(i) == b.weiss) {
          final r = s._feldRect(i, f);
          c.drawRect(r, Paint()..shader = RadialGradient(colors: const [Color(0xE6FF5A3C), Color(0x00FF5A3C)]).createShader(r));
        }
      }
    }
    if (maus case final m? when s.widget.onZug != null && hand == null) toene(m, const Color(0x24FFFFFF));

    final lauf = s._lauf.value, k = Curves.easeInOutCubic.transform(lauf);
    final laeuft = lauf < 1 && letzter != null ? letzter : null;
    if (laeuft != null && s._beute != null) Figurenbild.male(c, s._feldRect(laeuft.nach, f).deflate(f * 0.04), s._beute!.$1, weiss: s._beute!.$2, deckung: 1 - k);
    for (var y = 7; y >= 0; y--) {
      for (var x = 0; x < 8; x++) {
        final i = w ? y * 8 + x : (7 - y) * 8 + x;
        if (b.leer(i) || i == laeuft?.nach || (hand != null && i == gewaehlt)) continue;
        Figurenbild.male(c, s._feldRect(i, f).deflate(f * 0.04), b.figur(i)!, weiss: b.istWeiss(i));
      }
    }
    // Wohin die Figur darf: ein Punkt, und ein Ring um alles, was sie schlagen kann.
    for (final z in ziele) {
      final r = s._feldRect(z, f);
      if (b.leer(z)) {
        c
          ..drawCircle(r.center, f * 0.15, Paint()..color = const Color(0x8C1A0F0A))
          ..drawCircle(r.center, f * 0.11, Paint()..color = const Color(0xFFFFE27A));
      } else {
        c.drawCircle(r.center, f * 0.44, Paint()..color = const Color(0xFFFFE27A)..style = PaintingStyle.stroke..strokeWidth = f * 0.07);
      }
    }
    if (laeuft != null) {
      final von = s._feldRect(laeuft.von, f), nach = s._feldRect(laeuft.nach, f);
      final hoch = math.sin(k * math.pi) * f * 0.14;
      Figurenbild.male(c, Rect.lerp(von, nach, k)!.deflate(f * 0.04).translate(0, -hoch), b.figur(laeuft.nach)!, weiss: b.istWeiss(laeuft.nach));
    }
    if (zeiger case final z?) {
      final r = s._feldRect(z, f).deflate(f * 0.04);
      c
        ..drawRect(r, Paint()..color = const Color(0xFF1A0F0A)..style = PaintingStyle.stroke..strokeWidth = f * 0.11)
        ..drawRect(r, Paint()..color = farben.akzentHell..style = PaintingStyle.stroke..strokeWidth = f * 0.06);
    }
    if (hand case final h? when gewaehlt != null) {
      Figurenbild.male(c, Rect.fromCenter(center: h.translate(0, -f * 0.2), width: f * 1.16, height: f * 1.16), b.figur(gewaehlt!)!, weiss: b.istWeiss(gewaehlt!));
    }
    if (wahl.isNotEmpty) {
      c.drawRect(ganz, Paint()..color = const Color(0x99120A07));
      final kasten = s._wahlRect(0, f).expandToInclude(s._wahlRect(wahl.length - 1, f));
      c
        ..drawRRect(RRect.fromRectAndRadius(kasten.inflate(f * 0.18), Radius.circular(f * 0.2)), Paint()..color = const Color(0xFF3A2419))
        ..drawRRect(RRect.fromRectAndRadius(kasten.inflate(f * 0.18), Radius.circular(f * 0.2)), Paint()..color = farben.akzent..style = PaintingStyle.stroke..strokeWidth = 2);
      _text(c, s.widget.verwandeln, kasten.topLeft.translate(0, -f * 0.75), const Color(0xFFFFF0D2), groesse: f * 0.32);
      for (final (i, z) in wahl.indexed) {
        final r = s._wahlRect(i, f);
        if (i == 0 && zeiger != null) c.drawRRect(RRect.fromRectAndRadius(r.deflate(2), Radius.circular(f * 0.12)), Paint()..color = const Color(0x40FFE27A));
        Figurenbild.male(c, r.deflate(f * 0.1), z.wird!, weiss: b.weiss);
      }
    }
  }

  void _maserung(Canvas c, Size g) {
    final p = Paint()..color = const Color(0x14000000)..strokeWidth = math.max(1, f * 0.02)..style = PaintingStyle.stroke;
    for (var i = 0; i < 64; i++) {
      final r = s._feldRect(i, f), z = math.Random(i * 7 + 3);
      for (var n = 0; n < 3; n++) {
        final y = r.top + f * (0.15 + 0.7 * z.nextDouble());
        c.drawLine(Offset(r.left + f * 0.08, y), Offset(r.right - f * 0.08, y + f * (z.nextDouble() - 0.5) * 0.12), p);
      }
    }
  }

  void _text(Canvas c, String t, Offset o, Color farbe, {double? groesse}) {
    final p = TextPainter(
      text: TextSpan(text: t, style: TextStyle(fontFamily: 'Inter', fontSize: groesse ?? f * 0.2, fontWeight: FontWeight.w700, color: farbe)),
      textDirection: TextDirection.ltr,
    )..layout();
    p
      ..paint(c, o)
      ..dispose();
  }

  @override
  bool shouldRepaint(_Brettmaler alt) =>
      stand != alt.stand || !identical(s._b, alt.s._b) || f != alt.f || gewaehlt != alt.gewaehlt || hand != alt.hand || maus != alt.maus || zeiger != alt.zeiger || wahl != alt.wahl || rat != alt.rat || !setEquals(ziele, alt.ziele);

  @override
  SemanticsBuilderCallback get semanticsBuilder => (size) => [
    for (var i = 0; i < 64; i++)
      if (!s._b.leer(i) || ziele.contains(i))
        CustomPainterSemantics(
          rect: s._feldRect(i, f),
          properties: SemanticsProperties(
            label: s._b.leer(i) ? feldname(i) : s.widget.name(s._b.figur(i)!, s._b.istWeiss(i), feldname(i)),
            button: true,
            selected: i == gewaehlt,
            textDirection: TextDirection.ltr,
            onTap: () => s._waehle(i),
          ),
        ),
  ];

  @override
  bool shouldRebuildSemantics(_Brettmaler alt) => shouldRepaint(alt);
}
