import 'package:flutter/material.dart';

import '../game/schleichen.dart';
import '../l10n/gen/app_localizations.dart';
import '../stil/stil.dart';

/// Untertitel zum Belauschen und Folgen: Wer spricht und was man davon
/// versteht, sonst ein Satz, was gerade zu tun ist. Füllt die Fläche über der
/// Spielwelt und sucht sich darin seinen Platz: im Hochformat oben, im
/// Querformat unten zwischen Joystick und Aktionsknopf. Tippen geht hindurch.
class LauschTafel extends StatelessWidget {
  const LauschTafel(this.gang, {super.key, required this.nameVon});

  final Schleichen gang;

  /// Anzeigename zu einer Kennung im Renderer.
  final String Function(String id) nameVon;

  @override
  Widget build(BuildContext context) => SafeArea(
        child: LayoutBuilder(builder: (context, platz) {
          final quer = platz.maxWidth > platz.maxHeight;
          return Align(
            alignment: quer ? Alignment.bottomCenter : Alignment.topCenter,
            child: Padding(
              padding: quer ? const EdgeInsets.fromLTRB(168, 0, 168, MMass.s16) : const EdgeInsets.all(MMass.s16),
              child: ListenableBuilder(listenable: gang, builder: _baue),
            ),
          );
        }),
      );

  Widget _baue(BuildContext context, _) {
    final schrift = MSchrift.von(context), f = MFarben.von(context), l = L.of(context);
    final g = gang;
    final gefahr = g.ende == null && g.hinweis == SchleichHinweis.gesehen;
    final (:wer, :text, :rest) = _worte(l);
    final hinweis = wer == null || g.ende != null ? null : _hinweis(l);
    return IgnorePointer(
      child: AnimatedContainer(
        duration: MBewegung.schnell(context),
        constraints: const BoxConstraints(maxWidth: 620),
        padding: const EdgeInsets.fromLTRB(MMass.s16, MMass.s12, MMass.s16, MMass.s12),
        decoration: BoxDecoration(
          color: const Color(0xD9110D15),
          borderRadius: BorderRadius.circular(MMass.s12),
          border: Border.all(color: gefahr ? const Color(0xFFFF5A48) : const Color(0x33FFF3D6), width: gefahr ? 1.6 : 1),
        ),
        child: Semantics(
          liveRegion: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (wer != null) ...[
                Text(wer, style: schrift.marke.copyWith(color: f.akzentHell)),
                const SizedBox(height: MMass.s4),
              ],
              Text.rich(
                TextSpan(children: [
                  TextSpan(text: text),
                  // Was noch nicht gefallen ist, hält schon seinen Platz frei.
                  if (rest.isNotEmpty) TextSpan(text: ' $rest', style: const TextStyle(color: Color(0x00000000)), semanticsLabel: ''),
                ]),
                textAlign: TextAlign.center,
                style: wer == null ? schrift.text : schrift.text.copyWith(fontSize: 18, height: 1.35),
              ),
              if (hinweis != null && (gefahr || g.hinweis == SchleichHinweis.gleich)) ...[
                const SizedBox(height: MMass.s4),
                Text(hinweis, textAlign: TextAlign.center, style: schrift.leise.copyWith(color: gefahr ? const Color(0xFFFF8A78) : f.akzentHell)),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// Sprecher und Satz, oder ohne Sprecher eine Anweisung.
  ({String? wer, String text, String rest}) _worte(L l) {
    final g = gang;
    if (g is Belauschen && g.ende == null && g.naehe > 0 && (g.fortschritt > 0 || g.nahGenug)) {
      final satz = g.saetze[g.satz], alle = satz.text.split(' ');
      final da = alle.take(g.worte).toList();
      return g.nahGenug ? (wer: nameVon(satz.person), text: da.join(' '), rest: alle.skip(g.worte).join(' ')) : (wer: nameVon(satz.person), text: _fetzen(da), rest: '');
    }
    return (wer: null, text: _hinweis(l), rest: '');
  }

  /// Aus der Ferne versteht man nur jedes vierte Wort.
  static String _fetzen(List<String> worte) {
    final aus = <String>[];
    for (final (i, w) in worte.indexed) {
      if (i % 4 == 2) {
        aus.add(w);
      } else if (aus.isEmpty || aus.last != '…') {
        aus.add('…');
      }
    }
    return aus.isEmpty ? '…' : aus.join(' ');
  }

  String _hinweis(L l) {
    final g = gang;
    final name = g is Verfolgen ? nameVon(g.figur.id) : '';
    return switch (g.ende) {
      SchleichEnde.gelungen => g is Verfolgen ? l.schleichen_gefolgt(name) : l.schleichen_belauscht,
      SchleichEnde.entdeckt => l.schleichen_entdeckt,
      SchleichEnde.verloren => l.schleichen_verloren(name),
      null => switch (g.hinweis) {
          SchleichHinweis.gesehen => l.schleichen_gesehen,
          SchleichHinweis.gleich => l.schleichen_gleich,
          SchleichHinweis.spurKalt => l.schleichen_folgen_kalt(name),
          SchleichHinweis.naeher => g is Verfolgen ? l.schleichen_folgen_naeher(name) : l.schleichen_lauschen_naeher,
          SchleichHinweis.weiter => g is Verfolgen ? l.schleichen_folgen_weiter : l.schleichen_lauschen_weiter,
        },
    };
  }
}
