import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../app/router.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../stil/stil.dart';
import 'tagesfall.dart';

/// Wie ein Fall des Tages ausging.
String tagesfallErgebnis(L l, int ergebnis) => switch (ergebnis) {
      2 => l.tagesfall_sofort,
      1 => l.tagesfall_mit_hinweis,
      _ => l.tagesfall_entwischt,
    };

/// Die letzten sieben Tage als Filmstreifen: jeder in der Farbe seines Raums. Gelöste leuchten,
/// entwischte sind durchgestrichen, offene lassen sich nachholen.
class TagesfallWoche extends StatelessWidget {
  const TagesfallWoche({super.key, required this.alle, this.offen, this.titel = true});

  final List<Kurzfall> alle;

  /// Der Tag, der gerade aufgeschlagen ist.
  final DateTime? offen;
  final bool titel;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final meta = context.watch<MetaStore>();
    final worte = MaterialLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (titel) ...[Semantics(header: true, child: Text(l.tagesfall_rueckblick, style: MSchrift.von(context).marke)), const SizedBox(height: MMass.s12)],
        Row(
          children: [
            for (var i = Tagesfall.rueckblick; i >= 0; i--)
              Expanded(
                child: Builder(
                  builder: (context) {
                    final tag = Tagesfall.vor(i), kennung = Tagesfall.kennung(tag);
                    final stand = meta.tagesfall(kennung);
                    final fall = Tagesfall.fuer(alle, tag, gespielt: stand?.fall);
                    return _Tag(
                      key: ValueKey('tag-$kennung'),
                      wort: worte.narrowWeekdays[tag.weekday % 7],
                      zahl: '${tag.day}',
                      farbe: AkteStil.fuer(Tagesfall.raum(tag).$1).akzent,
                      ergebnis: stand?.ergebnis,
                      offen: tag == offen,
                      semantik: '${worte.formatMediumDate(tag)}, ${fall.titel}, ${stand == null ? l.tagesfall_offen : tagesfallErgebnis(l, stand.ergebnis)}',
                      onTap: tag == offen ? null : () => context.go(Routes.tagesfallVon(kennung)),
                    );
                  },
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({super.key, required this.wort, required this.zahl, required this.farbe, required this.ergebnis, required this.offen, required this.semantik, required this.onTap});

  final String wort, zahl, semantik;
  final Color farbe;
  final int? ergebnis;
  final bool offen;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final geloest = (ergebnis ?? 0) > 0;
    final grund = geloest ? farbe : Color.lerp(f.grund, farbe, ergebnis == null ? 0.1 : 0.22)!;
    final auf = geloest ? (farbe.computeLuminance() > 0.4 ? f.grund : Colors.white) : f.papier;
    return Semantics(
      button: onTap != null,
      selected: offen,
      label: semantik,
      excludeSemantics: true,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(right: 3),
        child: Material(
          color: grund,
          clipBehavior: Clip.antiAlias,
          shape: MSchraege(schraege: 8, links: true, side: BorderSide(color: offen ? f.papier : farbe.withValues(alpha: 0.75), width: offen ? 3 : 1.5)),
          child: InkWell(
            onTap: onTap,
            child: CustomPaint(
              foregroundPainter: ergebnis == 0 ? _Durch(f.signal) : null,
              child: SizedBox(
                height: 62,
                child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.3,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(wort, style: MPapierSchrift.leise.copyWith(fontSize: 12, height: 1.1, color: auf)),
                        Text(zahl, style: MPapierSchrift.ueberschrift.copyWith(fontSize: 21, height: 1.1, color: auf)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Durch extends CustomPainter {
  _Durch(this.farbe);

  final Color farbe;

  @override
  void paint(Canvas canvas, Size s) => canvas.drawLine(Offset(4, s.height * 0.82), Offset(s.width - 4, s.height * 0.18), Paint()..color = farbe..strokeWidth = 4);

  @override
  bool shouldRepaint(_Durch alt) => alt.farbe != farbe;
}
