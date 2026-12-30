import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../klang/durchsage.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import '../ui/haptics.dart';
import '../ui/widgets/portrait.dart';
import 'gesicht.dart';
import 'vorrat.dart';

/// Ein Abzug auf Fotopapier, mit einer Zeile darunter.
class Abzug extends StatelessWidget {
  const Abzug(this.gesicht, {super.key, required this.breite, this.zeile, this.dreh = 0, this.akzent});
  final Gesicht gesicht;
  final double breite, dreh;
  final String? zeile;

  /// Farbe des Rands, sonst weiß.
  final Color? akzent;

  @override
  Widget build(BuildContext context) {
    final rand = breite * 0.045, b = breite - 2 * rand;
    return Semantics(
      image: true,
      label: zeile,
      excludeSemantics: true,
      child: Transform.rotate(
        angle: dreh,
        child: AlsBild(
          rand: 14,
          child: Container(
            width: breite,
            padding: EdgeInsets.fromLTRB(rand, rand, rand, zeile == null ? rand : rand * 0.4),
            decoration: BoxDecoration(
              color: akzent ?? const Color(0xFFF6F1E6),
              borderRadius: BorderRadius.circular(3),
              boxShadow: const [BoxShadow(color: Color(0x77000000), blurRadius: 10, offset: Offset(0, 5))],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomPaint(painter: const _Messwand(), child: Portrait(look: gesicht.look, size: b, background: false)),
                if (zeile case final z?)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: FittedBox(fit: BoxFit.scaleDown, child: Text(z, maxLines: 1, style: MDruckSchrift.text.copyWith(fontSize: math.max(15, breite * 0.085), height: 1.25, fontWeight: FontWeight.w600))),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Die Wand, vor der auf der Wache fotografiert wird, mit Strichen für die Körpergröße.
class _Messwand extends CustomPainter {
  const _Messwand();

  @override
  void paint(Canvas canvas, Size s) {
    final alles = Offset.zero & s;
    canvas.drawRect(alles, Paint()..shader = const RadialGradient(center: Alignment(-0.1, -0.3), radius: 0.95, colors: [Color(0xFFE6DAC2), Color(0xFFC4B392), Color(0xFF9A8767)]).createShader(alles));
    for (var i = 1; i < 10; i++) {
      final y = s.height * i / 10, lang = i.isEven;
      canvas.drawLine(Offset(0, y), Offset(lang ? s.width : s.width * 0.1, y), Paint()..color = Color(lang ? 0x2A3B2A18 : 0x553B2A18)..strokeWidth = s.width * 0.006);
    }
  }

  @override
  bool shouldRepaint(_Messwand oldDelegate) => false;
}

/// Oben das Bild, darunter die Griffe und zu jedem seine Teile.
class Baukasten extends StatefulWidget {
  const Baukasten({super.key, required this.gesicht, required this.onGesicht, required this.vorrat, this.kopf});
  final Gesicht gesicht;
  final ValueChanged<Gesicht> onGesicht;
  final Zeugenvorrat vorrat;

  /// Steht am Handy über dem Bild, am Rechner daneben.
  final Widget? kopf;

  @override
  State<Baukasten> createState() => BaukastenState();
}

class BaukastenState extends State<Baukasten> {
  Griff _griff = Griff.haare;

  void _nimm(int teil) {
    if (widget.gesicht[_griff] == teil) return;
    Klang.instanz.spiele('blatt', laut: 0.5, tonhoehe: 0.94 + teil * 0.02);
    Haptics.selection();
    widget.onGesicht(widget.gesicht.mit(_griff, teil));
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final hoch = MediaQuery.sizeOf(context).height, b = box.maxWidth, neben = b >= 640;
      final bild = neben ? math.min(b * 0.44, hoch - 210) : math.min(b * 0.62, hoch * 0.29);
      final foto = Abzug(widget.gesicht, breite: bild);
      if (neben) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(children: [foto, if (widget.kopf case final k?) Padding(padding: const EdgeInsets.only(top: MMass.s20), child: SizedBox(width: bild, child: k))]),
            const SizedBox(width: 28),
            Expanded(child: _teile(context, b - bild - 28)),
          ],
        );
      }
      final kopf = widget.kopf == null ? null : Padding(padding: const EdgeInsets.only(bottom: MMass.s12), child: widget.kopf);
      // Wo es eng wird, stehen die Griffe neben dem Bild, damit man es beim Tippen noch sieht.
      if (hoch < (kopf == null ? 720 : 960)) {
        return Column(
          children: [
            ?kopf,
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Abzug(widget.gesicht, breite: b * 0.44), const SizedBox(width: 12), Expanded(child: _griffe(context, 15))]),
            const SizedBox(height: MMass.s12),
            _kacheln(context, b),
          ],
        );
      }
      return Column(children: [?kopf, foto, const SizedBox(height: MMass.s16), _teile(context, b)]);
    },
  );

  Widget _teile(BuildContext context, double b) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [_griffe(context, b > 420 ? 18 : 16.5), const SizedBox(height: MMass.s16), _kacheln(context, b)],
  );

  Widget _griffe(BuildContext context, double schrift) {
    final f = MFarben.von(context), text = MSchrift.von(context).text, v = widget.vorrat, w = widget.gesicht.weiblich;
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final g in Griff.values)
          Semantics(
            button: true,
            selected: g == _griff,
            label: v.griff(g, weiblich: w),
            excludeSemantics: true,
            onTap: () => setState(() => _griff = g),
            child: MTipp(
              key: ValueKey('griff-${g.name}'),
              onTap: () => setState(() => _griff = g),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: schrift < 16 ? 8 : 11, vertical: 9),
                decoration: BoxDecoration(color: g == _griff ? f.akzent : f.flaeche, borderRadius: BorderRadius.circular(MMass.r6)),
                child: Text(v.griff(g, weiblich: w), style: text.copyWith(fontSize: schrift, height: 1.2, fontWeight: FontWeight.w600, color: g == _griff ? f.akzentAuf : f.papier)),
              ),
            ),
          ),
      ],
    );
  }

  Widget _kacheln(BuildContext context, double b) {
    final spalten = b < 300 ? 3 : 4, kachel = (b - (spalten - 1) * 8) / spalten;
    return SizedBox(
      width: b,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (var i = 0; i < _griff.teile; i++)
            // Eine Glatze gibt es im Baukasten nur für Männer.
            if (!(widget.gesicht.weiblich && _griff == Griff.haare && i == 6)) SizedBox(width: kachel, child: _kachel(context, i, kachel)),
        ],
      ),
    );
  }

  Widget _kachel(BuildContext context, int i, double b) {
    final f = MFarben.von(context), v = widget.vorrat, an = widget.gesicht[_griff] == i, name = v.teil(_griff, i, weiblich: widget.gesicht.weiblich);
    final Widget bild = switch (_griff) {
      Griff.haarfarbe || Griff.farbe => Padding(
        padding: EdgeInsets.all(b * 0.16),
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: hexFarbe((_griff == Griff.farbe ? Gesicht.farben : Gesicht.haarfarben)[i]),
            border: Border.all(color: const Color(0x66FFFFFF), width: 1.5),
          ),
          child: SizedBox.square(dimension: b * 0.68 - 4),
        ),
      ),
      // Eine Musterperson trägt jedes Teil einzeln: So ändern sich die Kacheln nicht mit.
      _ => ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(MMass.r6 - 2)),
        child: SizedBox(
          width: b - 4,
          height: b * 0.86,
          child: DecoratedBox(
            decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFD9CBB0), Color(0xFFB39F80)])),
            // Nah genug heran, dass man nur das Teil sieht, um das es geht.
            child: OverflowBox(
              alignment: switch (_griff) { Griff.kleidung => const Alignment(0, 1), Griff.extra => Alignment(0, i > 5 ? -0.5 : 1), Griff.hut || Griff.haare => const Alignment(0, -1), _ => Alignment(0, widget.gesicht.weiblich && _griff == Griff.bart ? 1 : -0.5) },
              maxWidth: double.infinity,
              maxHeight: double.infinity,
              child: Portrait(look: Gesicht.anfang(widget.gesicht).mit(_griff, i).look, size: (b - 4) * (_griff == Griff.hut || _griff == Griff.haare ? 1.2 : 1.45), background: false),
            ),
          ),
        ),
      ),
    };
    return Semantics(
      button: true,
      selected: an,
      label: name,
      excludeSemantics: true,
      onTap: () => _nimm(i),
      child: MTipp(
        key: ValueKey('teil-$i'),
        onTap: () => _nimm(i),
        child: DecoratedBox(
          decoration: BoxDecoration(color: an ? f.flaecheHoch : f.flaeche, borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: an ? f.akzent : f.linie, width: 2)),
          child: Column(
            children: [
              SizedBox(height: b * 0.86, child: Center(child: bild)),
              Padding(
                padding: const EdgeInsets.fromLTRB(3, 4, 3, 6),
                child: SizedBox(
                  height: 20,
                  child: FittedBox(fit: BoxFit.scaleDown, child: Text(name, style: MSchrift.von(context).text.copyWith(fontSize: 15.5, height: 1.2, fontWeight: an ? FontWeight.w700 : FontWeight.w500))),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Color hexFarbe(String hex) => Color(0xFF000000 | int.parse(hex.substring(1), radix: 16));

/// Wie die Person beschreiben muss, auf einem Zettel.
class Vorgabezettel extends StatelessWidget {
  const Vorgabezettel(this.text, {super.key, this.gross = false});
  final String text;
  final bool gross;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: -0.012,
    child: Container(
      padding: EdgeInsets.fromLTRB(16, gross ? 18 : 11, 16, gross ? 18 : 12),
      decoration: const BoxDecoration(
        color: Color(0xFFFFE08A),
        borderRadius: BorderRadius.all(Radius.circular(2)),
        boxShadow: [BoxShadow(color: Color(0x55000000), blurRadius: 8, offset: Offset(0, 4))],
      ),
      child: Text(text, textAlign: TextAlign.center, style: MDruckSchrift.text.copyWith(fontSize: gross ? 23 : 18, height: 1.25, fontWeight: FontWeight.w600)),
    ),
  );
}

/// Ein Sofortbild: erst weiß, dann kommt langsam das Gesicht heraus. [stand] läuft von null bis eins.
class Entwicklung extends StatelessWidget {
  const Entwicklung(this.gesicht, {super.key, required this.stand, required this.breite, this.zeile, this.dreh = 0});
  final Gesicht gesicht;
  final Animation<double> stand;
  final double breite, dreh;
  final String? zeile;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Abzug(gesicht, breite: breite, zeile: zeile, dreh: dreh),
      // Ein Schleier über dem fertigen Bild statt eines durchsichtigen Bildes: Das kostet den Browser nichts.
      Positioned.fill(
        child: IgnorePointer(
          child: Transform.rotate(
            angle: dreh,
            child: Padding(
              padding: EdgeInsets.fromLTRB(breite * 0.045, breite * 0.045, breite * 0.045, zeile == null ? breite * 0.045 : 0),
              child: Align(
                alignment: Alignment.topCenter,
                child: AnimatedBuilder(
                  animation: stand,
                  builder: (context, _) => SizedBox.square(
                    dimension: breite * 0.91,
                    child: stand.value >= 1 ? null : ColoredBox(color: Color.lerp(const Color(0xFF3B3F45), const Color(0xFFB9B4A2), stand.value)!.withValues(alpha: 1 - Curves.easeIn.transform(stand.value))),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

/// Das echte Gesicht neben dem gebauten, darunter Teil für Teil, was stimmt.
class Vergleich extends StatefulWidget {
  const Vergleich({super.key, required this.ziel, required this.gebaut, required this.vorrat, required this.grund, required this.urteil, this.meins, this.onGezeigt});
  final Gesicht ziel, gebaut;
  final Zeugenvorrat vorrat;

  /// Weshalb die Person gesucht wird, und was der Schaffner dazu meint.
  final String grund, urteil;

  /// Unter dem gebauten Bild; sonst „Dein Bild“.
  final String? meins;

  /// Alles liegt offen.
  final VoidCallback? onGezeigt;

  @override
  State<Vergleich> createState() => _VergleichState();
}

class _VergleichState extends State<Vergleich> with SingleTickerProviderStateMixin {
  static const _entwickeln = 1100, _jeTeil = 170, _dauer = _entwickeln + _jeTeil * 9;
  late final _uhr = AnimationController(vsync: this, duration: const Duration(milliseconds: _dauer));
  late final _foto = CurvedAnimation(parent: _uhr, curve: const Interval(0, _entwickeln / _dauer));
  int _offen = 0;

  @override
  void initState() {
    super.initState();
    _uhr
      ..addListener(_schau)
      ..addStatusListener((s) {
        if (s == AnimationStatus.completed) widget.onGezeigt?.call();
      });
    Klang.instanz.spiele('foto', laut: 0.7);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      MediaQuery.disableAnimationsOf(context) ? _uhr.value = 1 : _uhr.forward();
    });
  }

  void _schau() {
    final n = ((_uhr.value * _dauer - _entwickeln) / _jeTeil).floor().clamp(0, Griff.values.length);
    if (n == _offen) return;
    if (_uhr.isAnimating) {
      final g = Griff.values[n - 1], gut = widget.gebaut.trifft(g, widget.ziel);
      Klang.instanz.spiele(gut ? 'tippen' : 'stiftfall', laut: gut ? 0.8 : 0.35, tonhoehe: gut ? 0.9 + n * 0.05 : 1);
    }
    setState(() => _offen = n);
  }

  @override
  void dispose() {
    _foto.dispose();
    _uhr.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), text = MSchrift.von(context).text, breit = MRahmen.doppelseite(context), alles = _offen >= Griff.values.length;
    return LayoutBuilder(
      builder: (context, box) {
        final b = math.min((box.maxWidth - 18) / 2, breit ? 330.0 : 210.0);
        return Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Entwicklung(widget.ziel, stand: _foto, breite: b, zeile: l.zeuge_echt, dreh: -0.015),
                const SizedBox(width: 18),
                Abzug(widget.gebaut, breite: b, zeile: widget.meins ?? l.zeuge_deins, dreh: 0.015),
              ],
            ),
            const SizedBox(height: MMass.s20),
            // Der Lautsprecher am Bahnsteig sucht noch, während das Bild schon Teil für Teil auskommt.
            Durchsage(
              zeilen: [('schaffner', alles ? widget.urteil : '${l.zeuge_gesucht}: ${widget.grund}')],
              danach: true,
              child: Text(l.zeuge_gesucht, textAlign: TextAlign.center, style: MRohSchrift.knopf.copyWith(fontSize: breit ? 26 : 21, color: f.akzent)),
            ),
            const SizedBox(height: 4),
            Text(widget.grund, textAlign: TextAlign.center, style: text.copyWith(fontSize: breit ? 23 : 19, height: 1.3)),
            const SizedBox(height: MMass.s16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [for (final g in Griff.values) _punkt(context, g, g.index < _offen)],
            ),
            const SizedBox(height: MMass.s12),
            Text(widget.urteil, textAlign: TextAlign.center, style: MSchrift.von(context).leise.copyWith(fontSize: breit ? 18 : 16, height: 1.3, color: alles ? null : Colors.transparent)),
          ],
        );
      },
    );
  }

  /// Solange noch nicht [offen], steht das Feld schon da, aber ohne Urteil: So springt nichts.
  Widget _punkt(BuildContext context, Griff g, bool offen) {
    final l = L.of(context), f = MFarben.von(context), v = widget.vorrat, ziel = widget.ziel, w = ziel.weiblich, stimmt = widget.gebaut.trifft(g, ziel);
    final was = v.griff(g, weiblich: w), teil = v.teil(g, ziel[g], weiblich: w), wort = was == teil ? was : '$was: $teil';
    return Semantics(
      label: '$wort. ${stimmt ? l.zeuge_stimmt : l.zeuge_falsch}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(8, 6, 12, 6),
        decoration: BoxDecoration(
          color: f.flaeche.withValues(alpha: offen && stimmt ? 1 : 0.55),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: offen && stimmt ? f.erfolg : f.linieStark, width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(!offen ? Icons.circle_outlined : (stimmt ? Icons.check_circle_rounded : Icons.cancel_rounded), size: 20, color: offen && stimmt ? f.erfolg : f.papier.withValues(alpha: 0.6)),
            const SizedBox(width: 6),
            Text(wort, style: MSchrift.von(context).text.copyWith(fontSize: 16, height: 1.2, color: offen ? null : Colors.transparent)),
          ],
        ),
      ),
    );
  }
}
