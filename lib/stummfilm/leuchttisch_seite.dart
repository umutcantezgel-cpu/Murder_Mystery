import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'abend.dart';
import 'film.dart';
import 'filmbild.dart';
import 'kulissen.dart' show buehne;
import 'orte.dart';

/// Einzelbilder aus dem Film, einmal gemalt und dann nur noch hingelegt.
class Filmstreifen {
  Filmstreifen(this.film, {this.schaerfe = 0.8});
  final List<Szene> film;
  final double schaerfe;
  final Map<(int, double, bool, String), ui.Image> _bilder = {};
  final Map<int, Filmbild> _szenen = {};

  /// Das Bild der Szene [szene] beim Schlag [t]. [zeichen] ist in die Ecke geritzt.
  ui.Image bild(int szene, double t, {bool verkehrt = false, String zeichen = ''}) => _bilder[(szene, t, verkehrt, zeichen)] ??= () {
        final rec = ui.PictureRecorder(), c = Canvas(rec)..scale(schaerfe);
        c.clipRect(Offset.zero & buehne);
        if (verkehrt) {
          c.translate(buehne.width, 0);
          c.scale(-1, 1);
        }
        (_szenen[szene] ??= Filmbild(film[szene], schaerfe: schaerfe)).male(c, t.clamp(0.02, film[szene].laenge));
        if (zeichen.isNotEmpty) _ritze(c, zeichen);
        final p = rec.endRecording(), b = p.toImageSync((buehne.width * schaerfe).round(), (buehne.height * schaerfe).round());
        p.dispose();
        return b;
      }();

  /// Mit der Nadel in die Schicht gekratzt: hell und ein wenig zittrig.
  static void _ritze(Canvas c, String z) {
    final t = TextPainter(text: TextSpan(text: z, style: TextStyle(fontFamily: MSchriftFamilie.papierHand, fontSize: 96, height: 1, color: const Color(0xFFFFF6D8), shadows: const [Shadow(color: Color(0xFF120605), blurRadius: 3), Shadow(color: Color(0xFFFFF6D8), offset: Offset(1.2, 0.6))])), textDirection: TextDirection.ltr)..layout();
    c.save();
    c.translate(buehne.width - 30 - t.width, 16);
    c.rotate(0.07);
    t.paint(c, Offset.zero);
    c.restore();
  }

  void dispose() {
    for (final b in _bilder.values) {
      b.dispose();
    }
    for (final s in _szenen.values) {
      s.dispose();
    }
    _bilder.clear();
    _szenen.clear();
  }
}

enum _Stand { sucht, waehlt, laeuft, fertig }

/// Am Leuchttisch: erst den Schnitt finden, dann das richtige Stück aus der Dose einkleben.
class LeuchttischSeite extends StatefulWidget {
  const LeuchttischSeite({super.key, required this.abend, required this.onFertig, required this.onZu});
  final Abend abend;

  /// Mit der Zahl der Fehlgriffe.
  final void Function(int fehler) onFertig;
  final VoidCallback onZu;

  @override
  State<LeuchttischSeite> createState() => LeuchttischSeiteState();
}

class LeuchttischSeiteState extends State<LeuchttischSeite> {
  late final Filmstreifen _film;
  late final Leuchttisch _t = widget.abend.tisch!;
  late final List<Streifen> _dose = [_t.richtig, ..._t.falsche]..shuffle(math.Random(widget.abend.nr * 7 + 3));

  int get richtigesStueck => _dose.indexOf(_t.richtig);

  _Stand _stand = _Stand.sucht;

  /// Welches Bild gerade groß gezeigt wird.
  int _zeigt = 0;
  int? _eingelegt;
  int fehler = 0;
  String? _sagt;
  Timer? _lauf;

  @override
  void initState() {
    super.initState();
    _film = Filmstreifen(widget.abend.film, schaerfe: 0.9);
  }

  @override
  void dispose() {
    _lauf?.cancel();
    _film.dispose();
    super.dispose();
  }

  /// Die Bilder, wie sie gerade auf dem Tisch liegen.
  List<ui.Image> get _bilder {
    final s = _t.streifen, l = <ui.Image>[];
    for (var i = 0; i < s.zahl; i++) {
      if (i >= _t.schnitt && i < _t.schnitt + _t.fehlt) {
        final e = _eingelegt;
        if (e == null) continue;
        final st = _dose[e], k = i - _t.schnitt;
        l.add(_film.bild(st.szene, Leuchttisch.schlag(st, k), verkehrt: st.verkehrt, zeichen: st == _t.richtig && k == _t.fehlt ~/ 2 ? widget.abend.zeichen : ''));
      } else {
        l.add(_film.bild(s.szene, Leuchttisch.schlag(s, i)));
      }
    }
    return l;
  }

  void _tippe(int i) {
    setState(() => _zeigt = i);
    if (_stand != _Stand.sucht) return;
  }

  /// „Hier fehlt etwas“, vor dem gezeigten Bild.
  void schneide() {
    final l = L.of(context);
    if (_zeigt == _t.schnitt) {
      Klang.instanz.spiele('kino_klebt');
      setState(() {
        _stand = _Stand.waehlt;
        _sagt = null;
      });
    } else {
      fehler++;
      Klang.instanz.spiele('blatt');
      setState(() => _sagt = _zeigt == 0 ? l.kino_schnitt_anfang : l.kino_schnitt_nein);
    }
  }

  void lege(int i) {
    if (_stand != _Stand.waehlt) return;
    Klang.instanz.spiele('kino_klebt');
    setState(() {
      _eingelegt = i;
      _stand = _Stand.laeuft;
      _sagt = null;
    });
    _spiele(math.max(0, _t.schnitt - 4), math.min(_t.streifen.zahl, _t.schnitt + _t.fehlt + 4), () {
      if (_dose[i] == _t.richtig) {
        HapticFeedback.mediumImpact();
        Klang.instanz.spiele('kino_staunt', laut: 0.7);
        setState(() {
          _stand = _Stand.fertig;
          _zeigt = _t.schnitt + _t.fehlt ~/ 2;
        });
      } else {
        fehler++;
        setState(() {
          _stand = _Stand.waehlt;
          _eingelegt = null;
          _zeigt = _t.schnitt;
          _sagt = L.of(context).kino_stueck_nein;
        });
      }
    });
  }

  /// Lässt die Bilder von [ab] bis [bis] einmal laufen.
  void _spiele(int ab, int bis, [VoidCallback? danach]) {
    _lauf?.cancel();
    setState(() => _zeigt = ab);
    Klang.instanz.dauertoene(const {'quelle_projektor': (laut: 0.16, tonhoehe: 0.8)});
    _lauf = Timer.periodic(const Duration(milliseconds: 190), (t) {
      if (_zeigt + 1 >= bis) {
        t.cancel();
        _lauf = null;
        Klang.instanz.dauertoene(const {});
        setState(() {});
        danach?.call();
      } else {
        setState(() => _zeigt++);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final rand = MediaQuery.paddingOf(context);
    return Scaffold(
      backgroundColor: const Color(0xFF241A1C),
      body: Stack(
        children: [
          const Positioned.fill(child: RepaintBoundary(child: CustomPaint(painter: Ortsbild(Ort.leuchttisch)))),
          const Positioned.fill(child: ColoredBox(color: Color(0x99160E0E))),
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.fromLTRB(rand.left, rand.top, rand.right, rand.bottom),
              child: LayoutBuilder(builder: (context, box) => box.maxWidth > box.maxHeight * 1.1 ? _quer(context, box) : _hoch(context, box)),
            ),
          ),
          Positioned(top: rand.top + 6, right: rand.right + 6, child: IconButton(onPressed: widget.onZu, icon: const Icon(Icons.close_rounded, size: 28), tooltip: L.of(context).ermittlung_schliessen, style: IconButton.styleFrom(foregroundColor: const Color(0xFFF7E9CF), minimumSize: const Size.square(MMass.tippflaeche)))),
        ],
      ),
    );
  }

  Widget _quer(BuildContext context, BoxConstraints box) => Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(flex: 46, child: Column(children: [Expanded(child: _gross()), const SizedBox(height: 10), _knoepfe(context)])),
            const SizedBox(width: 18),
            Expanded(flex: 54, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Padding(padding: const EdgeInsets.only(right: 60), child: _frage(context, box.maxHeight > 560)), const SizedBox(height: 10), Expanded(child: _unten(context))])),
          ],
        ),
      );

  Widget _hoch(BuildContext context, BoxConstraints box) => Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(padding: const EdgeInsets.only(right: 56), child: _frage(context, false)),
            const SizedBox(height: 8),
            SizedBox(height: math.min(box.maxWidth * 0.62, box.maxHeight * 0.32), child: _gross()),
            const SizedBox(height: 8),
            _knoepfe(context),
            const SizedBox(height: 8),
            Expanded(child: _unten(context)),
          ],
        ),
      );

  Widget _gross() => Center(
        child: AspectRatio(
          aspectRatio: 4 / 3,
          child: DecoratedBox(
            decoration: BoxDecoration(color: const Color(0xFFFFF6DC), borderRadius: BorderRadius.circular(8), boxShadow: const [BoxShadow(color: Color(0x66FFE9B8), blurRadius: 26)]),
            child: Padding(padding: const EdgeInsets.all(7), child: ClipRRect(borderRadius: BorderRadius.circular(4), child: RawImage(image: _bilder[_zeigt], fit: BoxFit.cover))),
          ),
        ),
      );

  Widget _frage(BuildContext context, bool weit) {
    final l = L.of(context), s = MSchrift.von(context);
    final (titel, text) = switch (_stand) {
      _Stand.sucht => (l.kino_tisch_wo, _sagt ?? l.kino_tisch_wo_text),
      _Stand.waehlt => (l.kino_tisch_was, _sagt ?? l.kino_tisch_was_text),
      _Stand.laeuft => (l.kino_tisch_was, ''),
      _Stand.fertig => (l.kino_tisch_da(widget.abend.zeichen), l.kino_tisch_da_text),
    };
    return Semantics(
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(titel, style: s.ueberschrift.copyWith(fontSize: weit ? 32 : 23, height: 1.1, color: const Color(0xFFFFF3D6))),
          const SizedBox(height: 4),
          Text(text, style: s.text.copyWith(fontSize: weit ? 20 : 17, height: 1.25, color: _sagt != null ? const Color(0xFFFFB08A) : const Color(0xFFE8D6B4))),
        ],
      ),
    );
  }

  Widget _knoepfe(BuildContext context) {
    final l = L.of(context);
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 10,
      runSpacing: 8,
      children: [
        if (_stand == _Stand.fertig)
          MKnopf(key: const ValueKey('tisch-weiter'), text: l.kino_naechster, icon: Icons.chevron_right_rounded, onPressed: () => widget.onFertig(fehler))
        else ...[
          MKnopf(key: const ValueKey('tisch-los'), text: l.kino_tisch_los, icon: Icons.play_arrow_rounded, art: MKnopfArt.zweit, onPressed: _stand == _Stand.laeuft || _lauf != null ? null : () => _spiele(0, _bilder.length)),
          if (_stand == _Stand.sucht) MKnopf(key: const ValueKey('tisch-schnitt'), text: l.kino_tisch_hier, icon: Icons.content_cut_rounded, onPressed: _lauf != null ? null : schneide),
        ],
      ],
    );
  }

  Widget _unten(BuildContext context) => _stand == _Stand.waehlt || _stand == _Stand.laeuft
      ? LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            child: Column(
              children: [
                for (final (i, st) in _dose.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _Stueck(
                      key: ValueKey('tisch-stueck-$i'),
                      bilder: [for (var k = 0; k < st.zahl; k++) _film.bild(st.szene, Leuchttisch.schlag(st, k), verkehrt: st.verkehrt)],
                      breite: math.min(box.maxWidth, st.zahl * (math.max(60, (box.maxHeight / _dose.length - 14)) * 1.15)),
                      gewaehlt: _eingelegt == i,
                      onTap: _stand == _Stand.waehlt ? () => lege(i) : null,
                    ),
                  ),
              ],
            ),
          ),
        )
      : LayoutBuilder(
          builder: (context, box) {
            final b = _bilder, n = b.length;
            // So viele nebeneinander, dass alles ohne Schieben auf den Tisch passt.
            var spalten = 3;
            while (spalten < n && (n / spalten).ceil() * (box.maxWidth / spalten * 0.75 + 10) > box.maxHeight) {
              spalten++;
            }
            final w = box.maxWidth / spalten;
            return SingleChildScrollView(
              child: Wrap(
                runSpacing: 6,
                children: [
                  for (var i = 0; i < n; i++)
                    SizedBox(
                      width: w,
                      height: w * 0.75 + 4,
                      child: Einzelbild(key: ValueKey('tisch-bild-$i'), bild: b[i], nr: i + 1, gewaehlt: i == _zeigt, neu: _stand == _Stand.fertig && i >= _t.schnitt && i < _t.schnitt + _t.fehlt, onTap: () => _tippe(i)),
                    ),
                ],
              ),
            );
          },
        );
}

/// Ein Bild im Streifen, mit Löchern an beiden Rändern.
class Einzelbild extends StatelessWidget {
  const Einzelbild({super.key, required this.bild, required this.nr, required this.gewaehlt, this.neu = false, this.drauf, required this.onTap});
  final ui.Image bild;

  /// Was noch auf dem Bild sitzt.
  final CustomPainter? drauf;
  final int nr;
  final bool gewaehlt, neu;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        label: L.of(context).kino_bild(nr),
        button: true,
        selected: gewaehlt,
        child: Material(
          color: const Color(0xFF120A0A),
          child: InkWell(
            onTap: onTap,
            child: CustomPaint(
              painter: const _Loecher(),
              foregroundPainter: gewaehlt || neu ? _Rand(gewaehlt ? const Color(0xFFFFA24A) : const Color(0xFFFFF3D6)) : null,
              child: Padding(padding: const EdgeInsets.fromLTRB(3, 11, 3, 11), child: ClipRRect(borderRadius: BorderRadius.circular(3), child: CustomPaint(foregroundPainter: drauf, child: RawImage(image: bild, fit: BoxFit.cover, width: double.infinity, height: double.infinity)))),
            ),
          ),
        ),
      );
}

class _Rand extends CustomPainter {
  const _Rand(this.farbe);
  final Color farbe;

  @override
  void paint(Canvas c, Size g) => c.drawRRect(
      RRect.fromRectAndRadius((Offset.zero & g).deflate(1.5), const Radius.circular(4)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = farbe);

  @override
  bool shouldRepaint(_Rand alt) => alt.farbe != farbe;
}

class _Loecher extends CustomPainter {
  const _Loecher();

  @override
  void paint(Canvas c, Size g) {
    final p = Paint()..color = const Color(0xFFFFE9B8);
    final n = math.max(4, (g.width / 14).round()), w = g.width / n;
    for (var i = 0; i < n; i++) {
      for (final y in [2.6, g.height - 8.2]) {
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH((i + 0.5) * w - 3, y, 6, 5.6), const Radius.circular(1.4)), p);
      }
    }
  }

  @override
  bool shouldRepaint(_Loecher alt) => false;
}

/// Ein Stück Film aus der Keksdose.
class _Stueck extends StatelessWidget {
  const _Stueck({super.key, required this.bilder, required this.breite, required this.gewaehlt, required this.onTap});
  final List<ui.Image> bilder;
  final double breite;
  final bool gewaehlt;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final w = breite / bilder.length;
    return Semantics(
      label: L.of(context).kino_stueck,
      button: true,
      child: Material(
        color: const Color(0xFF120A0A),
        elevation: 6,
        child: InkWell(
          onTap: onTap,
          child: CustomPaint(
            painter: const _Loecher(),
            foregroundPainter: gewaehlt ? const _Rand(Color(0xFFFFA24A)) : null,
            child: SizedBox(
              width: breite,
              height: w * 0.75 + 4,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 11),
                child: Row(children: [for (final b in bilder) Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 3), child: RawImage(image: b, fit: BoxFit.cover, height: double.infinity)))]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
