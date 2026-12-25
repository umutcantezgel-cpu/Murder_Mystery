import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../klang/kapitelstimme.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/widgets/portrait.dart';
import 'buehne.dart';
import 'leute.dart';
import 'nacht.dart';

/// Ein Gespräch vor einem Bild, Satz für Satz. Gesprochene Sätze blättern selbst weiter, der letzte
/// wartet.
class PeilSzene extends StatefulWidget {
  const PeilSzene({super.key, required this.reden, required this.stimmen, required this.stimme, required this.ort, this.heim, this.schnee = false, this.titel, this.unter, this.weiter, required this.onFertig});
  final List<Rede> reden;
  final Map<String, Stimme> stimmen;
  final Kapitelstimme stimme;
  final Schauplatz ort;
  final Heim? heim;
  final bool schnee;

  /// Über dem ersten Satz: Name der Nacht und Datum.
  final String? titel, unter;

  /// Was auf dem Knopf am letzten Satz steht.
  final String? weiter;
  final VoidCallback onFertig;

  @override
  State<PeilSzene> createState() => _PeilSzeneState();
}

class _PeilSzeneState extends State<PeilSzene> {
  int _nr = 0;
  bool _fertig = false;
  Timer? _bald;

  Rede get _r => widget.reden[_nr];
  bool get _letzte => _nr == widget.reden.length - 1;

  @override
  void initState() {
    super.initState();
    unawaited(_sprich());
  }

  @override
  void dispose() {
    _bald?.cancel();
    widget.stimme.stopp();
    super.dispose();
  }

  Future<void> _sprich() async {
    final nr = _nr;
    if (!await widget.stimme.sprich(_r.wer, _r.text.text) || !mounted || nr != _nr || _letzte) return;
    _bald = Timer(const Duration(milliseconds: 420), _weiter);
  }

  void _weiter() {
    _bald?.cancel();
    if (_fertig) return;
    if (_letzte) return _schluss();
    setState(() => _nr++);
    unawaited(_sprich());
  }

  void _schluss() {
    if (_fertig) return;
    _fertig = true;
    _bald?.cancel();
    widget.stimme.stopp();
    widget.onFertig();
  }

  /// Wer in dieser Szene vorkommt, in der Reihenfolge des ersten Worts. Im Wagen sitzen immer beide.
  List<String> get _leute {
    final alle = <String>[if (widget.ort == Schauplatz.wagen) ...['vrba', 'sperl']];
    for (final r in widget.reden) {
      if (!alle.contains(r.wer) && hatGesicht(r.wer)) alle.add(r.wer);
    }
    if (widget.ort == Schauplatz.wagen) return alle;
    // An der Tür stehen die zwei vom Amt außen, wer dort wohnt, in der Mitte.
    final wohnt = [for (final a in alle) if (a != 'vrba' && a != 'sperl') a];
    return [if (alle.contains('vrba')) 'vrba', ...wohnt, if (alle.contains('sperl')) 'sperl'];
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), breit = MRahmen.doppelseite(context), rand = MediaQuery.paddingOf(context);
    final bild = Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(child: CustomPaint(painter: BuehnenMaler(widget.ort, heim: widget.heim, schnee: widget.schnee))),
        _Koepfe(leute: _leute, spricht: _r.wer, stimmen: widget.stimmen),
        if (widget.titel case final t? when _nr == 0)
          Align(
            alignment: Alignment.topLeft,
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(breit ? 48 : 18, rand.top + (breit ? 26 : 14), 64, 40),
              decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xE60A0F12), Color(0x000A0F12)])),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(widget.unter ?? '', style: s.marke.copyWith(fontSize: breit ? 21 : 16, color: f.akzentHell)),
                  Semantics(header: true, child: Text(t, style: s.titel.copyWith(fontSize: breit ? 60 : 36, height: 1.05, color: const Color(0xFFFFF3D6)))),
                ],
              ),
            ),
          ),
      ],
    );
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(widget.stimmen[_r.wer]?.name.text ?? '', style: s.marke.copyWith(fontSize: breit ? 22 : 17, color: f.akzentHell)),
        const SizedBox(height: 4),
        Text(_r.text.text, style: s.text.copyWith(fontSize: breit ? 31 : 22, height: 1.27)),
      ],
    );
    final knoepfe = Wrap(
      spacing: 10,
      runSpacing: 8,
      children: [
        MKnopf(key: const ValueKey('peil-weiter'), text: _letzte ? widget.weiter ?? l.peil_weiter : l.peil_weiter, icon: Icons.chevron_right_rounded, onPressed: _weiter),
        if (!_letzte) MKnopf(key: const ValueKey('peil-skip'), text: l.peil_ueberspringen, art: MKnopfArt.leise, onPressed: _schluss),
      ],
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: _weiter,
      child: Column(
        children: [
          Expanded(child: bild),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(color: f.grund, border: Border(top: BorderSide(color: f.akzent.withValues(alpha: 0.7), width: 2))),
            padding: EdgeInsets.fromLTRB(breit ? 48 : 18, breit ? 22 : 14, breit ? 48 : 18, rand.bottom + (breit ? 26 : 16)),
            height: breit ? 236 : null,
            constraints: breit ? null : BoxConstraints(minHeight: math.min(236, MediaQuery.sizeOf(context).height * 0.4), maxHeight: MediaQuery.sizeOf(context).height * 0.6),
            child: breit
                ? Row(crossAxisAlignment: CrossAxisAlignment.end, children: [Expanded(child: Align(alignment: Alignment.topLeft, child: SingleChildScrollView(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1000), child: text)))), const SizedBox(width: 24), knoepfe])
                : Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [Flexible(child: ConstrainedBox(constraints: BoxConstraints(minHeight: math.min(124, MediaQuery.sizeOf(context).height * 0.16)), child: SingleChildScrollView(child: text))), const SizedBox(height: 10), knoepfe]),
          ),
        ],
      ),
    );
  }
}

class _Koepfe extends StatelessWidget {
  const _Koepfe({required this.leute, required this.spricht, required this.stimmen});
  final List<String> leute;
  final String spricht;
  final Map<String, Stimme> stimmen;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final n = leute.length, d = math.min(box.maxWidth * 0.96 / (n < 2 ? 1.3 : 0.62 * n + 0.2), box.maxHeight * 0.74), ruhig = MBewegung.ruhig(context);
      final platz = n < 2 ? 0.0 : (box.maxWidth * 0.94 - d) / (n - 1), schritt = platz.clamp(0.0, d * 1.25), links = (box.maxWidth - schritt * (n - 1) - d) / 2;
      Widget kopf(int i) {
        final wer = leute[i], an = wer == spricht;
        return Positioned(
          left: links + i * schritt,
          bottom: -d * 0.04,
          child: AnimatedScale(
            scale: an ? 1.07 : 0.93,
            alignment: Alignment.bottomCenter,
            duration: ruhig ? Duration.zero : const Duration(milliseconds: 190),
            curve: Curves.easeOutBack,
            child: Semantics(
              label: stimmen[wer]?.name.text,
              child: ColorFiltered(
                // Wer zuhört, steht im Halbdunkel.
                colorFilter: ColorFilter.mode(an ? const Color(0x00000000) : const Color(0x730B1216), BlendMode.srcATop),
                child: an && !ruhig ? LebendesPortrait(look: aussehen(wer), size: d, spricht: true, stimmung: PortraitStimmung.freundlich) : Portrait(look: aussehen(wer), size: d, background: false),
              ),
            ),
          ),
        );
      }

      final vorn = leute.indexOf(spricht);
      return Stack(clipBehavior: Clip.none, children: [for (var i = 0; i < n; i++) if (i != vorn) kopf(i), if (vorn >= 0) kopf(vorn)]);
    },
  );
}
