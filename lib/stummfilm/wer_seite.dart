import 'dart:async';

import 'package:flutter/material.dart';

import '../ermittlung/bausteine.dart' show ZuKnopf;
import '../klang/kapitelstimme.dart';
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'abend.dart';
import 'gespraech.dart' show Kopfbild;
import 'saal.dart';

/// „Wer war es?“ Alle stehen um den Leuchttisch. Man zeigt auf jemanden, und bei den Falschen erfährt man, warum nicht.
class WerSeite extends StatefulWidget {
  const WerSeite({super.key, required this.abend, required this.worte, required this.stimme, required this.onFertig, required this.onZu});
  final Abend abend;
  final Kinoworte worte;
  final Kapitelstimme stimme;
  final VoidCallback onFertig, onZu;

  @override
  State<WerSeite> createState() => _WerSeiteState();
}

class _WerSeiteState extends State<WerSeite> {
  final Set<String> _weg = {};
  String? _gewaehlt;

  bool get _gefunden => _gewaehlt == widget.abend.taeter;

  @override
  void dispose() {
    widget.stimme.stopp();
    super.dispose();
  }

  void _zeige(String wer) {
    if (_gefunden) return;
    setState(() {
      if (_gewaehlt case final alt?) _weg.add(alt);
      _gewaehlt = wer;
    });
    Klang.instanz.spiele(_gefunden ? 'bunt_glueck' : 'kino_raunt');
    unawaited(widget.stimme.sprich('', widget.abend.verdacht.firstWhere((v) => v.$1 == wer).$2.text));
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), breit = MediaQuery.sizeOf(context).width >= 760, flach = MediaQuery.sizeOf(context).height < 520;
    final antwort = widget.abend.verdacht.where((v) => v.$1 == _gewaehlt).firstOrNull?.$2.text;
    final koepfe = LayoutBuilder(
      builder: (context, box) {
        final spalten = box.maxWidth > 700 ? 6 : 3, b = (box.maxWidth - 10 * (spalten - 1)) / spalten - 0.01, h = flach ? 104.0 : (b * 1.15).clamp(96.0, 190.0);
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final (wer, _) in widget.abend.verdacht)
              SizedBox(
                width: b,
                child: Semantics(
                  button: true,
                  selected: wer == _gewaehlt,
                  label: widget.worte.leute[wer]?.text,
                  excludeSemantics: true,
                  child: Opacity(
                    opacity: _weg.contains(wer) && wer != _gewaehlt ? 0.4 : 1,
                    child: Material(
                      color: const Color(0xFF241512),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: BorderSide(color: wer == _gewaehlt ? (_gefunden ? const Color(0xFF9CCB8B) : f.akzent) : const Color(0x66C9923C), width: wer == _gewaehlt ? 3.5 : 1.5),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        key: ValueKey('wer-$wer'),
                        onTap: () => _zeige(wer),
                        child: Column(
                          children: [
                            SizedBox(width: b, height: h, child: ClipRect(child: CustomPaint(painter: Kopfbild(wer, an: true)))),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
                              child: FittedBox(fit: BoxFit.scaleDown, child: Text(widget.worte.leute[wer]?.text ?? wer, maxLines: 1, style: s.ueberschrift.copyWith(fontSize: breit ? 17 : 15, height: 1.1, color: const Color(0xFFF7E9CF)))),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
    return Scaffold(
      backgroundColor: f.grund,
      body: Stack(
        children: [
          Positioned.fill(
            child: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(breit ? 40 : 16, 56, breit ? 40 : 16, 24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1040),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(l.kino_wer_frage, textAlign: TextAlign.center, style: s.titel.copyWith(fontSize: breit ? 46 : 32, height: 1.05, color: const Color(0xFFFFF3D6))),
                        const SizedBox(height: 18),
                        koepfe,
                        const SizedBox(height: 18),
                        ConstrainedBox(
                          constraints: BoxConstraints(minHeight: flach ? 60 : 108),
                          child: Semantics(
                            liveRegion: true,
                            child: Text(antwort ?? l.kino_wer_text, textAlign: TextAlign.center, style: (antwort == null ? s.leise : s.text).copyWith(fontSize: breit ? 24 : 18.5, height: 1.3)),
                          ),
                        ),
                        if (_gefunden) Center(child: MKnopf(key: const ValueKey('wer-weiter'), text: l.kino_naechster, icon: Icons.chevron_right_rounded, onPressed: widget.onFertig)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(top: MediaQuery.paddingOf(context).top + 6, right: MediaQuery.paddingOf(context).right + 6, child: ZuKnopf(onZu: widget.onZu)),
        ],
      ),
    );
  }
}
