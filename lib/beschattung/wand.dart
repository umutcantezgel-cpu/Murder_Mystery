import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'auftrag.dart';
import 'karte.dart';
import 'strasse.dart';

/// Die Fotowand: Die eigenen Bilder hängen da, und zu jeder Frage braucht es
/// eine Antwort und das Bild, das sie zeigt.
class Fotowand extends StatefulWidget {
  const Fotowand({super.key, required this.auftrag, required this.aufnahmen, required this.onFertig});
  final Beschattungsauftrag auftrag;
  final List<Aufnahme> aufnahmen;

  /// [aufAnhieb]: jede Antwort und jedes Bild beim ersten Mal richtig.
  final void Function(bool aufAnhieb) onFertig;

  @override
  State<Fotowand> createState() => _FotowandState();
}

enum _Schritt { antwort, bild, beleg }

class _FotowandState extends State<Fotowand> {
  int _nr = 0;
  _Schritt _schritt = _Schritt.antwort;
  final Set<int> _falsch = {};
  int? _antwort;
  String? _satz;
  bool _anhieb = true;

  /// Womit eine Frage belegt ist: Aufnahme und was darauf zu sehen ist.
  final Map<Aufnahme, String> _belege = {};
  Aufnahme? _gross;

  /// Das zuletzt gewählte Bild, das nicht gepasst hat, und der wievielte Fehlgriff es war.
  (Aufnahme, int)? _daneben;

  Wandfrage get _frage => widget.auftrag.wand[_nr];

  void _antworte(int i) {
    final a = _frage.antworten[i];
    setState(() {
      _antwort = i;
      _satz = a.darauf;
      if (!a.richtig) {
        _falsch.add(i);
        _anhieb = false;
      } else {
        _schritt = _frage.beweis.isEmpty || widget.aufnahmen.isEmpty ? _Schritt.beleg : _Schritt.bild;
        if (_schritt == _Schritt.beleg && _frage.beweis.isNotEmpty) _satz = '${a.darauf}\n${_frage.offen}';
      }
    });
  }

  void _zeige(Aufnahme? a) {
    if (a != null) {
      if (!_frage.belegtVon(a.leute, a.augenblicke)) {
        final was = a.augenblicke.keys.map((k) => widget.auftrag.augenblicke[k]?.name).nonNulls.firstOrNull;
        return setState(() {
          _anhieb = false;
          _daneben = (a, (_daneben?.$2 ?? 0) + 1);
          _satz = was == null ? L.of(context).beschattung_beweis_falsch : L.of(context).beschattung_beweis_anderes(was);
        });
      }
      final passt = _frage.beweis.where(a.augenblicke.containsKey).firstOrNull;
      _belege[a] = passt == null ? a.ort : widget.auftrag.augenblicke[passt]!.name;
    }
    setState(() {
      _satz = a == null ? _frage.offen : _frage.belegt;
      _schritt = _Schritt.beleg;
    });
  }

  void _weiter() {
    if (_nr + 1 >= widget.auftrag.wand.length) return widget.onFertig(_anhieb);
    setState(() {
      _nr++;
      _schritt = _Schritt.antwort;
      _antwort = _satz = null;
      _falsch.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), t = MSchrift.von(context), q = _frage;
    final fragen = Column(
      key: ValueKey('frage-$_nr'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(_schritt == _Schritt.bild ? l.beschattung_beweis_frage : q.frage, style: t.zwischentitel.copyWith(fontSize: 26, height: 1.2)),
        if (_schritt != _Schritt.antwort) ...[
          const SizedBox(height: MMass.s8),
          Text(
            q.antworten[_antwort!].text,
            style: t.text.copyWith(color: f.akzentHell, fontWeight: FontWeight.w700),
          ),
        ],
        const SizedBox(height: MMass.s12),
        if (_satz case final satz?)
          Padding(
            padding: const EdgeInsets.only(bottom: MMass.s16),
            child: Semantics(
              liveRegion: true,
              child: Text(satz, key: ValueKey(satz), style: t.text.copyWith(fontSize: 18, height: 1.45)),
            ),
          ),
        if (_schritt == _Schritt.antwort)
          for (final (i, a) in q.antworten.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: MMass.s8),
              child: MKnopf(key: ValueKey('antwort-$i'), text: a.text, art: MKnopfArt.zweit, breit: true, onPressed: _falsch.contains(i) ? null : () => _antworte(i)),
            ),
        if (_schritt == _Schritt.bild) MKnopf(key: const ValueKey('kein-bild'), text: l.beschattung_beweis_keins, art: MKnopfArt.leise, breit: true, onPressed: () => _zeige(null)),
        if (_schritt == _Schritt.beleg) MKnopf(key: const ValueKey('wand-weiter'), text: l.beschattung_weiter, icon: Icons.chevron_right_rounded, breit: true, onPressed: _weiter),
        const SizedBox(height: MMass.s16),
      ],
    );
    return PopScope(
      canPop: _gross == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _gross = null);
      },
      child: Stack(
        children: [
          MRahmen(
            weit: true,
            marke: '${widget.auftrag.titel}  ·  ${_nr + 1}/${widget.auftrag.wand.length}',
            titel: l.beschattung_wand_titel,
            linkeSpalte: fragen,
            child: widget.aufnahmen.isEmpty ? Text(l.beschattung_wand_leer, style: t.leise) : _wand(context),
          ),
          if (_gross case final a?)
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _gross = null),
                child: ColoredBox(
                  color: const Color(0xCC000000),
                  child: MFokusFang(
                    onZurueck: () => setState(() => _gross = null),
                    child: SafeArea(
                      child: Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(MMass.s16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              LayoutBuilder(
                                builder: (context, box) {
                                  final g = MediaQuery.sizeOf(context);
                                  return Abzug(a, breite: [box.maxWidth, 620.0, (g.height - 190) * 1.25].reduce((x, y) => x < y ? x : y).clamp(200.0, 620.0), unten: _unter(a));
                                },
                              ),
                              const SizedBox(height: MMass.s16),
                              MKnopf(text: l.common_back, icon: Icons.close_rounded, onPressed: () => setState(() => _gross = null)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _unter(Aufnahme a) => _belege[a] ?? '${a.nr}. ${a.ort}';

  Widget _wand(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final f = MFarben.von(context);
      // Wenige Bilder hängen groß, solange zwei Reihen in den Bildschirm passen.
      final gross = box.maxWidth < 620 || MediaQuery.sizeOf(context).height > box.maxWidth * 0.86 + 40;
      final n = widget.aufnahmen.length,
          spalten = math.min((box.maxWidth / 170).floor(), n <= 4 && gross ? 2 : (n <= 9 ? 3 : 4)).clamp(2, 4),
          breite = (box.maxWidth - MMass.s16 * (spalten - 1) - MMass.s24) / spalten;
      return Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: f.flaeche,
          borderRadius: BorderRadius.circular(MMass.r20),
          border: Border.all(color: f.linie),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(MMass.s12, MMass.s20, MMass.s12, MMass.s20),
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: MMass.s16,
            runSpacing: MMass.s20,
            children: [
              for (final a in widget.aufnahmen)
                TweenAnimationBuilder(
                  // Passt es nicht, wackelt das Bild an seiner Nadel.
                  key: ValueKey('haengt-${a.nr}-${_daneben?.$1 == a ? _daneben!.$2 : 0}'),
                  tween: Tween(begin: _daneben?.$1 == a ? 1.0 : 0.0, end: 0.0),
                  duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 520),
                  // Kein Bild hängt ganz gerade.
                  builder: (context, k, bild) => Transform.rotate(angle: ((a.nr * 37) % 11 - 5) * 0.008 + 0.07 * k * math.sin(k * 4 * math.pi), alignment: Alignment.topCenter, child: bild),
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.topCenter,
                    children: [
                      Semantics(
                        button: true,
                        child: InkWell(
                          key: ValueKey('bild-${a.nr}'),
                          onTap: () => _schritt == _Schritt.bild ? _zeige(a) : setState(() => _gross = a),
                          child: Abzug(a, breite: breite - 4, unten: _unter(a), gewaehlt: _belege.containsKey(a)),
                        ),
                      ),
                      Positioned(
                        top: -7,
                        child: IgnorePointer(
                          child: Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(center: const Alignment(-0.4, -0.5), colors: [Color.lerp(f.akzentHell, Colors.white, 0.5)!, _belege.containsKey(a) ? f.akzent : f.signal]),
                              boxShadow: const [BoxShadow(color: Color(0x88000000), blurRadius: 4, offset: Offset(1, 3))],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}
