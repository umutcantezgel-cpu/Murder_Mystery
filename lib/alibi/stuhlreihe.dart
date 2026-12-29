import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../kabinett/siegerehrung.dart';
import '../l10n/lookup.dart';
import '../stil/fokus_rahmen.dart';
import '../stil/stil.dart';
import 'vorrat.dart';
import 'zeichen.dart';

/// Ein Platz in der Aufstellung: ein Gesicht und der Name dazu.
class Stuhl {
  Stuhl(this.gast, String name) : name = TextEditingController(text: name);
  String gast;
  final TextEditingController name;
}

/// Wer an einem gemeinsamen Gerät mitspielt: Gesicht antippen zum Tauschen, Namen eintragen, Leute dazu oder weg.
class Stuhlreihe extends StatefulWidget {
  const Stuhlreihe({super.key, required this.stuehle, required this.vorrat, required this.mindestens, required this.hoechstens, required this.onNeu});

  /// Gehört der Seite darum herum. Ändert sich etwas, meldet es [onNeu].
  final List<Stuhl> stuehle;
  final Alibivorrat vorrat;
  final int mindestens, hoechstens;
  final VoidCallback onNeu;

  /// Die Leute vom letzten Mal, sonst die ersten vier Gäste. Hat jemand an der Abendkasse schon gesagt, wie viele es
  /// [heute] sind, stehen genau so viele Stühle da.
  static List<Stuhl> zuletzt(Alibivorrat v, List<(String, String)> gemerkt, {required int mindestens, required int hoechstens, int? heute}) {
    final reihe = [for (final (gast, name) in gemerkt.take(hoechstens)) if (v.leute.containsKey(gast)) Stuhl(gast, name)];
    final zahl = heute?.clamp(mindestens, hoechstens) ?? (gemerkt.isEmpty ? math.min(4, hoechstens) : reihe.length.clamp(mindestens, hoechstens));
    for (final MapEntry(key: g, value: p) in v.leute.entries) {
      if (reihe.length >= zahl) break;
      if (!reihe.any((s) => s.gast == g)) reihe.add(Stuhl(g, p.name));
    }
    while (reihe.length > zahl) {
      reihe.removeLast().name.dispose();
    }
    return reihe;
  }

  /// Gesicht und Name; wer nichts einträgt, heißt wie der Gast.
  static List<(String, String)> leute(Alibivorrat v, List<Stuhl> stuehle) => [for (final p in stuehle) (p.gast, p.name.text.trim().isEmpty ? v.leute[p.gast]!.name : p.name.text.trim())];

  @override
  State<Stuhlreihe> createState() => _StuhlreiheState();
}

class _StuhlreiheState extends State<Stuhlreihe> {
  List<Stuhl> get _stuehle => widget.stuehle;
  String _name(String gast) => widget.vorrat.leute[gast]!.name;

  void _aendere(VoidCallback tue) {
    setState(tue);
    widget.onNeu();
  }

  String? _frei([String? nach]) {
    final gaeste = widget.vorrat.leute.keys.toList(), besetzt = {for (final p in _stuehle) p.gast}, i = nach == null ? 0 : gaeste.indexOf(nach) + 1;
    return [...gaeste.skip(i), ...gaeste.take(i)].where((g) => !besetzt.contains(g)).firstOrNull;
  }

  void _tausche(Stuhl p) {
    final neu = _frei(p.gast);
    if (neu == null) return;
    _aendere(() {
      if (p.name.text.trim() == _name(p.gast)) p.name.text = _name(neu);
      p.gast = neu;
    });
  }

  void _dazu() {
    final g = _frei();
    if (g != null) _aendere(() => _stuehle.add(Stuhl(g, _name(g))));
  }

  /// Das Kreuz zum Wegnehmen liegt auf dem Gesicht, von allein führt kein Pfeil dorthin: hoch hinein, runter zurück.
  KeyEventResult _pfeil(FocusNode ecke, KeyEvent e) {
    final hoch = e.logicalKey == LogicalKeyboardKey.arrowUp;
    if (e is KeyUpEvent || !hoch && e.logicalKey != LogicalKeyboardKey.arrowDown) return KeyEventResult.ignored;
    final knoepfe = ecke.traversalDescendants.toList()..sort((a, b) => b.size.width.compareTo(a.size.width));
    if (knoepfe.length < 2 || !(hoch ? knoepfe.first : knoepfe.last).hasPrimaryFocus) return KeyEventResult.ignored;
    FokusRahmen.waehle(hoch ? knoepfe.last : knoepfe.first);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), text = MSchrift.von(context).text.copyWith(fontSize: MRahmen.doppelseite(context) ? 19 : 16.5);
    return LayoutBuilder(
      builder: (context, box) {
        final spalten = box.maxWidth > 700 ? 4 : 3, b = (box.maxWidth - (spalten - 1) * 10) / spalten;
        return Wrap(
          spacing: 10,
          runSpacing: 12,
          children: [
            for (final p in _stuehle) SizedBox(key: ObjectKey(p), width: b, child: _stuhl(context, p, b)),
            if (_stuehle.length < widget.hoechstens)
              SizedBox(
                width: b,
                child: Semantics(
                  button: true,
                  label: l.kab_turnier_dazu,
                  excludeSemantics: true,
                  onTap: _dazu,
                  child: MTipp(
                    key: const ValueKey('alibi-dazu'),
                    onTap: _dazu,
                    child: Container(
                      height: b * 0.86 + 54,
                      alignment: Alignment.center,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(border: Border.all(color: f.linieStark, width: 2), borderRadius: BorderRadius.circular(MMass.r6)),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [Icon(Icons.person_add_alt_1_rounded, size: 34, color: f.akzent), const SizedBox(height: 6), Text(l.kab_turnier_dazu, textAlign: TextAlign.center, style: text.copyWith(height: 1.1))],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _stuhl(BuildContext context, Stuhl p, double b) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), i = _stuehle.indexOf(p);
    OutlineInputBorder linie(Color c, double w) => OutlineInputBorder(borderRadius: BorderRadius.circular(3), borderSide: BorderSide(color: c, width: w));
    return Column(
      children: [
        Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onKeyEvent: _pfeil,
          child: Stack(
            children: [
              Semantics(
                button: true,
                label: l.kab_turnier_gesicht(p.name.text),
                excludeSemantics: true,
                onTap: () => _tausche(p),
                child: MTipp(onTap: () => _tausche(p), child: Brustbild(widget.vorrat.leute[p.gast]!.look, breite: b, hoehe: b * 0.86)),
              ),
              // Die Farbe des Stifts, mit dem jemand gleich zeichnet.
              Positioned(left: 0, right: 0, bottom: 0, child: IgnorePointer(child: Container(height: 5, decoration: BoxDecoration(color: stiftfarben[i], borderRadius: const BorderRadius.vertical(bottom: Radius.circular(MMass.r6)))))),
              if (_stuehle.length > widget.mindestens)
                Positioned(
                  right: 0,
                  top: 0,
                  child: IconButton(
                    tooltip: l.kab_turnier_weg(p.name.text),
                    style: IconButton.styleFrom(backgroundColor: f.grund.withValues(alpha: 0.75), minimumSize: const Size.square(34), padding: EdgeInsets.zero),
                    icon: Icon(Icons.close_rounded, size: 20, color: f.papier),
                    onPressed: () => _aendere(() => _stuehle.remove(p)),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: p.name,
          maxLength: 12,
          textAlign: TextAlign.center,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          style: s.text.copyWith(fontSize: 18, height: 1.2),
          cursorColor: f.akzent,
          onTap: () => p.name.selection = TextSelection(baseOffset: 0, extentOffset: p.name.text.length),
          decoration: InputDecoration(
            counterText: '',
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 13),
            hintText: l.kab_turnier_name,
            filled: true,
            fillColor: f.flaeche,
            enabledBorder: linie(f.linieStark, 1.5),
            focusedBorder: linie(f.akzent, 2.5),
          ),
        ),
      ],
    );
  }
}
