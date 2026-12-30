import 'package:flutter/material.dart';
import 'package:mordakte_core/runden.dart';

import '../../handgriffe/handgriff_szene.dart';
import '../../handgriffe/vorleser.dart';
import '../../klang/kapitelstimme.dart';
import '../../stil/stil.dart';
import '../sitzung.dart';

/// Öffnet die Szenen der gewählten Stelle über dem ganzen Bildschirm. Sind sie
/// geschafft, gilt das Ergebnis statt eines Wurfs; wer zurückgeht, würfelt wie
/// bisher oder fängt noch einmal an.
Future<void> selbstSuchen(BuildContext context, PartySitzung s) async {
  final szenen = s.handszenen, stelle = s.zug?.aktion;
  if (szenen.isEmpty) return;
  final navigator = Navigator.of(context);
  // Die Seite liegt über dem Abend, behält aber die Farben der Akte.
  final farben = InheritedTheme.capture(from: context, to: navigator.context), stimme = Vorleser.von(context);
  final guete = await navigator.push<int>(
    PageRouteBuilder(
      transitionDuration: MBewegung.langsam(context),
      reverseTransitionDuration: MBewegung.normal(context),
      pageBuilder: (_, _, _) => farben.wrap(SelbstSuchen(szenen: szenen, sitzung: s, stimme: stimme)),
      transitionsBuilder: (_, a, _, kind) => FadeTransition(
        opacity: CurvedAnimation(parent: a, curve: Curves.easeInOut),
        child: kind,
      ),
    ),
  );
  // Nur, wenn noch derselbe Wurf ansteht.
  if (guete == null || s.zug?.aktion != stelle || s.zug?.phase != RundenZugPhase.wurf) return;
  selbstGeschafft(s, guete);
}

/// Wertet, wie gut etwas von Hand gelang. Wer gründlich sucht, hat einen Tipp frei.
void selbstGeschafft(PartySitzung s, int guete) => s.vonHand(guete >= (s.gruendlich ? 2 : 3) ? Stufe.erfolg : Stufe.teilerfolg);

/// Die Szenen einer Stelle nacheinander. Gibt die schwächste Güte zurück.
class SelbstSuchen extends StatefulWidget {
  const SelbstSuchen({super.key, required this.szenen, required this.sitzung, this.stimme});

  final List<Map<String, Object?>> szenen;
  final PartySitzung sitzung;

  /// Liest vor, was auf den Fundstücken steht.
  final Kapitelstimme? stimme;

  @override
  State<SelbstSuchen> createState() => _SelbstSuchenState();
}

class _SelbstSuchenState extends State<SelbstSuchen> {
  int _i = 0, _guete = 3;

  void _fertig(HandgriffErgebnis e) {
    if (e.guete < _guete) _guete = e.guete;
    if (_i + 1 < widget.szenen.length) {
      setState(() => _i++);
    } else {
      Navigator.of(context).pop(_guete);
    }
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: const Color(0xFF07060A),
    child: AnimatedSwitcher(
      layoutBuilder: mBlendstapel,
      duration: MBewegung.langsam(context),
      switchInCurve: const Interval(0.5, 1),
      switchOutCurve: const Interval(0.5, 1),
      child: HandgriffSzene(key: ValueKey(_i), szene: widget.szenen[_i], daten: widget.sitzung.daten, stimme: widget.stimme, onFertig: _fertig, onZurueck: () => Navigator.of(context).pop()),
    ),
  );
}
