import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;

import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'bausteine.dart';
import 'fenster.dart' show HilfeSatz, Meldung;
import 'kapitel.dart';
import 'stand.dart';

/// Ein Rätsel des Kapitels. Der Zwischenstand bleibt gespeichert, Hilfen gibt es
/// der Reihe nach; ein falscher Versuch kostet nur Sterne.
class RaetselFenster extends StatefulWidget {
  const RaetselFenster({super.key, required this.stand, required this.raetsel, required this.onGeloest, required this.onZu});
  final ErmittlungsStand stand;
  final Raetsel raetsel;
  final VoidCallback onGeloest, onZu;

  @override
  State<RaetselFenster> createState() => _RaetselFensterState();
}

class _RaetselFensterState extends State<RaetselFenster> {
  Raetsel get r => widget.raetsel;
  Json get d => r.daten;
  String? _meldung;

  /// Durchgestrichene Hinweise eines Gitterrätsels.
  final _gestrichen = <int>{};
  late int? _griff = switch (r.art) {
    // Beim Zuordnen ist die erste freie Zeile schon aufgeklappt.
    RaetselArt.zuordnen || RaetselArt.gitter when _wert.contains(-1) => _wert.indexOf(-1),
    _ => null,
  };

  /// Belegung: je nach Art Radstellungen, Reihenfolge oder Zuordnung (-1 frei).
  late List<int> _wert = (widget.stand.raetselStand(r.id) as List?)?.cast<int>() ?? _anfang();

  List<String> _texte(String feld) => (d[feld] as List).cast<String>();
  List<String> get _zeichen => (d['zeichen'] as String? ?? '0123456789').split('');

  /// Mischt immer gleich, damit eine Hilfe und ein Neustart dasselbe zeigen, und nie in die Lösung.
  late final List<int> _gemischt = () {
    final n = switch (r.art) { RaetselArt.reihe => _texte('teile').length, RaetselArt.zuordnen || RaetselArt.gitter => _texte('rechts').length, _ => 0 };
    final l = [for (var i = 0; i < n; i++) i]..shuffle(math.Random(r.id.codeUnits.fold(7, (a, b) => a! * 31 + b & 0xffff)));
    if (n > 1 && [for (var i = 0; i < n; i++) l[i] == i].every((x) => x)) l.add(l.removeAt(0));
    return l;
  }();

  List<int> _anfang() => switch (r.art) {
        RaetselArt.schloss => List.filled((d['loesung'] as String).length, 0),
        RaetselArt.reihe => [..._gemischt],
        RaetselArt.zuordnen || RaetselArt.gitter => List.filled(_texte('links').length, -1),
        RaetselArt.scheibe => [0],
        RaetselArt.auswahl => [],
        RaetselArt.handgriff || RaetselArt.schleichen => const [],
      };

  void _setze(VoidCallback f) {
    setState(() {
      f();
      _meldung = null;
    });
    widget.stand.merkeRaetsel(r.id, _wert);
  }

  bool get _bereit => switch (r.art) {
        RaetselArt.zuordnen || RaetselArt.gitter => !_wert.contains(-1),
        RaetselArt.auswahl => _wert.isNotEmpty,
        _ => true,
      };

  bool get _richtig => switch (r.art) {
        RaetselArt.schloss => [for (final i in _wert) _zeichen[i]].join() == d['loesung'],
        RaetselArt.reihe => [for (var i = 0; i < _wert.length; i++) _wert[i] == i].every((x) => x),
        RaetselArt.zuordnen || RaetselArt.gitter => [for (var i = 0; i < _wert.length; i++) _texte('rechts')[_wert[i]] == _texte('rechts')[i]].every((x) => x),
        RaetselArt.scheibe => _wert.single == d['schluessel'],
        RaetselArt.auswahl => {..._wert}.length == (d['loesung'] as List).length && (d['loesung'] as List).every(_wert.contains),
        RaetselArt.handgriff || RaetselArt.schleichen => false,
      };

  void _pruefe() {
    if (_richtig) return widget.onGeloest();
    widget.stand.fehler++;
    setState(() => _meldung = L.of(context).ermittlung_noch_nicht);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final s = MSchrift.von(context);
    final hilfen = widget.stand.hilfenGelesen('raetsel:${r.id}');
    return ErmittlungsFenster(
      titel: r.titel,
      breite: r.art == RaetselArt.zuordnen || r.art == RaetselArt.gitter ? 860 : 660,
      onZu: widget.onZu,
      kinder: [
        for (final z in r.text) Padding(padding: const EdgeInsets.only(bottom: MMass.s8), child: Text(z.text, style: s.text.copyWith(fontSize: MRahmen.doppelseite(context) ? 20 : 17))),
        const SizedBox(height: MMass.s8),
        ...switch (r.art) {
          RaetselArt.schloss => [_schloss()],
          RaetselArt.reihe => _reihe(l),
          RaetselArt.zuordnen => _zuordnen(l),
          RaetselArt.gitter => [
              _hinweise(),
              ..._zuordnen(l),
            ],
          RaetselArt.scheibe => _scheibe(l),
          RaetselArt.auswahl => [
              for (final (i, o) in _texte('optionen').indexed)
                WahlZeile(o, gewaehlt: _wert.contains(i), onTap: () => _setze(() {
                      if ((d['loesung'] as List).length == 1) _wert = [];
                      if (!_wert.remove(i)) _wert.add(i);
                    })),
            ],
          RaetselArt.handgriff || RaetselArt.schleichen => const [],  // spielt in HandgriffSzene
        },
        if (_meldung case final m?) Meldung(m),
        for (final h in r.hilfen.take(hilfen)) HilfeSatz(h),
      ],
      knoepfe: [
        if (hilfen < r.hilfen.length) MKnopf(text: hilfen == 0 ? l.ermittlung_hilfe : l.ermittlung_mehr_hilfe, art: MKnopfArt.leise, onPressed: () => widget.stand.hilfGelesen('raetsel:${r.id}')),
        MKnopf(text: l.ermittlung_pruefen, onPressed: _bereit ? _pruefe : null),
      ],
    );
  }

  /// Zahlenschloss: je Stelle ein Rad, zum Drehen mit Finger, Mausrad oder Pfeil.
  Widget _schloss() => FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          for (final (i, w) in _wert.indexed) _Rad(zeichen: _zeichen, wert: w, nummer: i + 1, onDreh: (neu) => _setze(() => _wert[i] = neu)),
        ]),
      );

  void _rueckeEin(int von, int nach) => _setze(() {
        _griff = null;
        _wert.insert(nach, _wert.removeAt(von));
      });

  /// Reihenfolge: Zeilen an ihren Platz ziehen, oder ein Stück antippen und dann die Stelle.
  List<Widget> _reihe(L l) {
    final teile = _texte('teile');
    return [
      Text(l.ermittlung_reihe_anleitung, style: MSchrift.von(context).leise.copyWith(fontSize: 16)),
      for (final (i, t) in _wert.indexed)
        Ablage<int>(
          nimmt: (von) => von != i,
          onAblegen: (von) => _rueckeEin(von, i),
          child: Ziehbar(
            data: i,
            schild: teile[t],
            child: WahlZeile(
              teile[t],
              vorn: _Nummer(i + 1),
              hinten: Icon(Icons.drag_indicator_rounded, color: MFarben.von(context).papierLeise),
              gewaehlt: _griff == i,
              onTap: () {
                final g = _griff;
                if (g != null) return _rueckeEin(g, i);
                _setze(() => _griff = i);
              },
            ),
          ),
        ),
    ];
  }

  /// Hinweise eines Gitterrätsels auf einem Zettel; was man verbraucht hat, streicht man durch.
  Widget _hinweise() => MBlatt(
        echt: true,
        art: PapierArt.notiz,
        linien: false,
        samen: r.id.length,
        padding: const EdgeInsets.fromLTRB(20, 16, 18, 18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (final (i, h) in _texte('hinweise').indexed)
            Semantics(
              button: true,
              checked: _gestrichen.contains(i),
              child: InkWell(
                onTap: () => setState(() => _gestrichen.remove(i) || _gestrichen.add(i)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Text(
                    h,
                    style: MDruckSchrift.maschine.copyWith(
                      fontSize: MRahmen.doppelseite(context) ? 16 : 14,
                      height: 1.3,
                      decoration: _gestrichen.contains(i) ? TextDecoration.lineThrough : null,
                      color: _gestrichen.contains(i) ? MDruck.tinte.withValues(alpha: 0.4) : null,
                    ),
                  ),
                ),
              ),
            ),
        ]),
      );

  void _ordneZu(int zeile, int karte) => _setze(() {
        // Gleiche Wörter dürfen mehrfach vorkommen; jedes Kärtchen gibt es einmal.
        final alt = _wert.indexOf(karte);
        if (alt >= 0) _wert[alt] = -1;
        _wert[zeile] = karte;
        final frei = _wert.indexOf(-1);
        _griff = frei < 0 ? null : frei;
      });

  /// Zuordnen: Kärtchen auf die Zeilen ziehen, oder eine Zeile antippen und darunter wählen.
  List<Widget> _zuordnen(L l) {
    final links = _texte('links'), rechts = _texte('rechts');
    final s = MSchrift.von(context);
    Widget karte(int g, int zeile) => Ziehbar(
          data: g,
          schild: rechts[g],
          child: Wortkarte(rechts[g], gewaehlt: _wert[zeile] == g, vergeben: _wert.contains(g), onTap: () => _ordneZu(zeile, g)),
        );
    return [
      const SizedBox(height: MMass.s8),
      Text(l.ermittlung_zuordnen_anleitung, style: s.leise.copyWith(fontSize: 16)),
      for (final (i, t) in links.indexed) ...[
        Ablage<int>(
          nimmt: (_) => true,
          onAblegen: (g) => _ordneZu(i, g),
          child: WahlZeile(
            t,
            gewaehlt: _griff == i,
            unter: _wert[i] < 0 ? '…' : rechts[_wert[i]],
            onTap: () => _setze(() => _griff = _griff == i ? null : i),
          ),
        ),
        if (_griff == i)
          Padding(
            padding: const EdgeInsets.fromLTRB(MMass.s20, MMass.s12, 0, MMass.s8),
            child: Wrap(spacing: MMass.s8, runSpacing: MMass.s8, children: [for (final g in _gemischt) karte(g, i)]),
          ),
      ],
    ];
  }

  /// Geheimschrift: Die Scheibe verschiebt jeden Buchstaben gleich weit.
  List<Widget> _scheibe(L l) {
    final weit = (_wert.single - (d['schluessel'] as int)) % 26;
    void dreh(int um) => _setze(() => _wert = [(_wert.single + um) % 26]);
    return [
      MBlatt(
        echt: true,
        samen: r.id.length,
        child: Text(geheim(d['klartext'] as String, weit), style: MDruckSchrift.maschine.copyWith(fontSize: MRahmen.doppelseite(context) ? 21 : 17, letterSpacing: 1.5)),
      ),
      const SizedBox(height: MMass.s16),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        IconButton(icon: const Icon(Icons.rotate_left_rounded), iconSize: 34, tooltip: l.ermittlung_zurueckdrehen, onPressed: () => dreh(25)),
        Flexible(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 320), child: Drehscheibe(stellung: _wert.single, onDreh: (neu) => _setze(() => _wert = [neu])))),
        IconButton(icon: const Icon(Icons.rotate_right_rounded), iconSize: 34, tooltip: l.ermittlung_weiterdrehen, onPressed: () => dreh(1)),
      ]),
    ];
  }
}

/// Verschiebt jeden Buchstaben von A bis Z um [um] Stellen.
String geheim(String t, int um) => String.fromCharCodes([
      for (final c in t.toUpperCase().codeUnits) c >= 65 && c <= 90 ? (c - 65 + um + 26) % 26 + 65 : c,
    ]);

/// Platznummer vor einer Zeile.
class _Nummer extends StatelessWidget {
  const _Nummer(this.nr);
  final int nr;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return SizedBox(
      width: 34,
      child: Text('$nr', textAlign: TextAlign.center, style: MSchrift.von(context).titel.copyWith(fontSize: 30, height: 1, color: f.akzent)),
    );
  }
}

/// Ein Rad des Zahlenschlosses. Es läuft unter dem Finger mit und rastet auf dem nächsten Zeichen ein.
class _Rad extends StatefulWidget {
  const _Rad({required this.zeichen, required this.wert, required this.nummer, required this.onDreh});
  final List<String> zeichen;
  final int wert, nummer;
  final ValueChanged<int> onDreh;

  @override
  State<_Rad> createState() => _RadState();
}

class _RadState extends State<_Rad> {
  static const _hoehe = 58.0;

  /// Weg des Fingers seit dem letzten Einrasten.
  double _zug = 0;

  int _um(int n) => (widget.wert + n + widget.zeichen.length) % widget.zeichen.length;

  void _ziehe(DragUpdateDetails d) {
    setState(() => _zug += d.delta.dy);
    if (_zug.abs() < _hoehe * 0.6) return;
    final schritt = _zug > 0 ? -1 : 1;
    _zug += schritt * _hoehe;
    HapticFeedback.selectionClick();
    widget.onDreh(_um(schritt));
  }

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final s = MSchrift.von(context);
    final z = widget.zeichen;
    // Die Schmuckschrift hat Mediävalziffern, eine Null sähe aus wie ein kleines o.
    final stil = s.titel.copyWith(fontSize: 46, height: 1, fontFeatures: const [FontFeature.liningFigures(), FontFeature.tabularFigures()]);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: Column(children: [
        IconButton(iconSize: 34, icon: const Icon(Icons.keyboard_arrow_up_rounded), tooltip: '${widget.nummer}: ${z[_um(1)]}', onPressed: () => widget.onDreh(_um(1))),
        Listener(
          onPointerSignal: (e) {
            if (e is! PointerScrollEvent || e.scrollDelta.dy == 0) return;
            GestureBinding.instance.pointerSignalResolver.register(e, (_) => widget.onDreh(_um(e.scrollDelta.dy > 0 ? 1 : -1)));
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onVerticalDragUpdate: _ziehe,
            onVerticalDragEnd: (_) => setState(() => _zug = 0),
            child: Container(
              width: 72,
              height: _hoehe * 2.5,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: f.messing, width: 2), color: f.flaecheHoch),
              child: Stack(children: [
                for (final n in const [-2, -1, 0, 1, 2])
                  AnimatedPositioned(
                    duration: _zug == 0 ? MBewegung.schnell(context) : Duration.zero,
                    left: 0,
                    right: 0,
                    height: _hoehe,
                    top: _hoehe * 0.75 + n * _hoehe + _zug,
                    child: ExcludeSemantics(
                      excluding: n != 0,
                      child: Center(child: Text(z[(_um(0) + n + z.length * 2) % z.length], style: stil.copyWith(color: n == 0 ? f.papier : f.papierLeise.withValues(alpha: 0.4)))),
                    ),
                  ),
                // Die Rolle wölbt sich: oben und unten liegt sie im Schatten.
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [f.grund, f.grund.withValues(alpha: 0), f.grund.withValues(alpha: 0), f.grund], stops: const [0, 0.34, 0.66, 1]),
                      ),
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ),
        IconButton(iconSize: 34, icon: const Icon(Icons.keyboard_arrow_down_rounded), tooltip: '${widget.nummer}: ${z[_um(-1)]}', onPressed: () => widget.onDreh(_um(-1))),
      ]),
    );
  }
}

/// Chiffrierscheibe aus Messing: außen das feste Alphabet, innen das gedrehte. Man fasst den
/// inneren Ring an und dreht ihn; er rastet bei jedem Buchstaben ein.
class Drehscheibe extends StatefulWidget {
  const Drehscheibe({super.key, required this.stellung, required this.onDreh});

  /// So viele Buchstaben ist der innere Ring verschoben.
  final int stellung;
  final ValueChanged<int> onDreh;

  @override
  State<Drehscheibe> createState() => _DrehscheibeState();
}

class _DrehscheibeState extends State<Drehscheibe> {
  static const _feld = 2 * math.pi / 26;
  double? _winkel;
  double _rest = 0;

  double _zu(Offset ort, double groesse) => math.atan2(ort.dy - groesse / 2, ort.dx - groesse / 2);

  void _ziehe(Offset ort, double groesse) {
    final neu = _zu(ort, groesse);
    var um = neu - (_winkel ?? neu);
    if (um > math.pi) um -= 2 * math.pi;
    if (um < -math.pi) um += 2 * math.pi;
    _winkel = neu;
    setState(() => _rest += um);
    final schritte = (_rest / _feld).round();
    if (schritte == 0) return;
    _rest -= schritte * _feld;
    HapticFeedback.selectionClick();
    // Nach rechts gedreht wandert das A des inneren Rings weiter, das Alphabet also zurück.
    widget.onDreh((widget.stellung - schritte) % 26);
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: AspectRatio(
          aspectRatio: 1,
          child: LayoutBuilder(
            builder: (context, box) => MouseRegion(
              cursor: SystemMouseCursors.grab,
              child: RawGestureDetector(
                behavior: HitTestBehavior.opaque,
                gestures: {
                  // Greift sofort zu, sonst rollte das Fenster unter dem Finger weg.
                  _Griff: GestureRecognizerFactoryWithHandlers<_Griff>(
                    _Griff.new,
                    (g) => g
                      ..onStart = ((d) => _winkel = _zu(d.localPosition, box.maxWidth))
                      ..onUpdate = ((d) => _ziehe(d.localPosition, box.maxWidth))
                      ..onEnd = ((_) => setState(() => _rest = 0)),
                  ),
                },
                child: CustomPaint(painter: _ScheibenMaler(-widget.stellung * _feld + _rest, MFarben.von(context), MSchriftFamilie.papierMaschine)),
              ),
            ),
          ),
        ),
      );
}

class _Griff extends PanGestureRecognizer {
  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }
}

class _ScheibenMaler extends CustomPainter {
  _ScheibenMaler(this.dreh, this.f, this.schrift);
  final double dreh;
  final MFarben f;
  final String schrift;

  @override
  void paint(Canvas canvas, Size size) {
    final m = size.center(Offset.zero), r = size.width / 2;
    void ring(double aussen, List<Color> farben) {
      canvas.drawCircle(m, aussen, Paint()..shader = RadialGradient(colors: farben, stops: const [0.55, 1]).createShader(Rect.fromCircle(center: m, radius: aussen)));
      canvas.drawCircle(m, aussen, Paint()..color = const Color(0xFF2B1C08)..style = PaintingStyle.stroke..strokeWidth = 2);
    }

    void buchstaben(double radius, double groesse, double um, Color farbe) {
      for (var i = 0; i < 26; i++) {
        final w = -math.pi / 2 + i * 2 * math.pi / 26 + um;
        final t = TextPainter(
          text: TextSpan(text: String.fromCharCode(65 + i), style: TextStyle(fontFamily: schrift, fontSize: groesse, color: farbe, height: 1)),
          textDirection: TextDirection.ltr,
        )..layout();
        canvas
          ..save()
          ..translate(m.dx + radius * math.cos(w), m.dy + radius * math.sin(w))
          ..rotate(w + math.pi / 2);
        t.paint(canvas, Offset(-t.width / 2, -t.height / 2));
        canvas.restore();
        t.dispose();
      }
    }

    void teilung(double innen, double aussen, double um) {
      final p = Paint()..color = const Color(0x662B1C08)..strokeWidth = 1;
      for (var i = 0; i < 26; i++) {
        final w = -math.pi / 2 + (i + 0.5) * 2 * math.pi / 26 + um;
        final v = Offset(math.cos(w), math.sin(w));
        canvas.drawLine(m + v * innen, m + v * aussen, p);
      }
    }

    canvas.drawCircle(m + const Offset(0, 6), r * 0.98, Paint()..color = const Color(0x88000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10));
    ring(r * 0.99, const [Color(0xFFD9B26A), Color(0xFF8F6A2C)]);
    teilung(r * 0.77, r * 0.985, 0);
    buchstaben(r * 0.88, r * 0.135, 0, const Color(0xFF241705));
    ring(r * 0.76, const [Color(0xFFF1DCA8), Color(0xFFC49A4E)]);
    teilung(r * 0.55, r * 0.755, dreh);
    buchstaben(r * 0.655, r * 0.125, dreh, const Color(0xFF7A1420));
    ring(r * 0.53, const [Color(0xFF5B421A), Color(0xFF3A290F)]);
    // Griff zum Drehen und Niete in der Mitte.
    final g = Offset(math.cos(dreh - math.pi / 2), math.sin(dreh - math.pi / 2));
    canvas.drawCircle(m + g * r * 0.4, r * 0.055, Paint()..color = const Color(0xFFF1DCA8));
    canvas.drawCircle(m, r * 0.07, Paint()..color = const Color(0xFFD9B26A));
    // Ablesemarke.
    canvas.drawPath(
      Path()
        ..moveTo(m.dx - r * 0.05, m.dy - r)
        ..lineTo(m.dx + r * 0.05, m.dy - r)
        ..lineTo(m.dx, m.dy - r * 0.93)
        ..close(),
      Paint()..color = f.signal,
    );
  }

  @override
  bool shouldRepaint(_ScheibenMaler alt) => alt.dreh != dreh || alt.f != f;
}
