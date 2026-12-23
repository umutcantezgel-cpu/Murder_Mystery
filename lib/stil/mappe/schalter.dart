import 'package:flutter/material.dart';

import '../kino.dart';
import '../tokens.dart';
import '../widgets/m_rahmen.dart' show RahmenNebensache;
import '../widgets/m_tipp.dart';

/// Schalter in den Farben der Akte. Für den Bildschirmleser ein Schalter mit Zustand.
class MSchalter extends StatelessWidget implements RahmenNebensache {
  const MSchalter({super.key, required this.wert, required this.onChanged, this.semantik, this.symbolAn, this.symbolAus});

  final bool wert;
  final ValueChanged<bool>? onChanged;
  final String? semantik;
  final IconData? symbolAn;
  final IconData? symbolAus;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final dauer = MBewegung.schnell(context);
    return Semantics(
      toggled: wert,
      enabled: onChanged != null,
      label: semantik,
      onTap: onChanged == null ? null : () => onChanged!(!wert),
      excludeSemantics: true,
      child: MTipp(
        onTap: onChanged == null ? null : () => onChanged!(!wert),
        child: SizedBox(
          width: 64,
          height: MMass.tippflaeche,
          child: Center(
            child: AnimatedContainer(
              duration: dauer,
              width: 62,
              height: 30,
              decoration: ShapeDecoration(
                color: wert ? f.akzent : f.papier.withValues(alpha: 0.12),
                shape: MSchraege(links: true, schraege: 9, side: BorderSide(color: wert ? f.akzent : f.linieStark, width: 1.4)),
              ),
              child: AnimatedAlign(
                duration: dauer,
                curve: Curves.easeOutCubic,
                alignment: wert ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  width: 34,
                  margin: const EdgeInsets.symmetric(vertical: 3, horizontal: 4),
                  decoration: ShapeDecoration(color: wert ? f.akzentAuf : f.papierLeise, shape: const MSchraege(links: true, schraege: 7)),
                  child: Icon(wert ? (symbolAn ?? Icons.check) : (symbolAus ?? Icons.close), size: 16, color: wert ? f.akzentHell : f.grund),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Formularzeile: Beschriftung links, Kippschalter rechts. Die ganze Zeile schaltet
/// und ist ein einziger Halt für die Pfeiltasten.
class MSchalterZeile extends StatelessWidget implements RahmenNebensache {
  const MSchalterZeile({super.key, required this.text, required this.wert, required this.onChanged, required this.semantik, this.symbolAn, this.symbolAus});

  final String text;
  final bool wert;
  final ValueChanged<bool> onChanged;
  final String semantik;
  final IconData? symbolAn;
  final IconData? symbolAus;

  @override
  Widget build(BuildContext context) => Semantics(
        toggled: wert,
        label: semantik,
        onTap: () => onChanged(!wert),
        excludeSemantics: true,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: () => onChanged(!wert),
            splashFactory: NoSplash.splashFactory,
            highlightColor: MRoh.papier.withValues(alpha: 0.06),
            child: Row(
              children: [
                Expanded(child: Text(text, style: MPapierSchrift.text)),
                ExcludeFocus(child: MSchalter(wert: wert, onChanged: onChanged, symbolAn: symbolAn, symbolAus: symbolAus)),
              ],
            ),
          ),
        ),
      );
}

/// Ankreuzfeld mit gezeichnetem Haken (statt einer Material-Checkbox), mit Beschriftung.
class MHaken extends StatelessWidget {
  const MHaken({super.key, required this.wert, required this.onChanged, required this.text, this.hinweis});

  final bool wert;
  final ValueChanged<bool>? onChanged;
  final String text;
  final String? hinweis;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final s = MSchrift.von(context);
    final aufPapier = MFlaeche.hellVon(context);
    final tinte = aufPapier ? MDruck.tinteBlau : f.akzentHell;
    return Semantics(
      checked: wert,
      enabled: onChanged != null,
      label: text,
      hint: hinweis,
      onTap: onChanged == null ? null : () => onChanged!(!wert),
      excludeSemantics: true,
      child: InkWell(
        onTap: onChanged == null ? null : () => onChanged!(!wert),
        splashFactory: NoSplash.splashFactory,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: MMass.tippflaeche),
          child: Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(border: Border.all(color: f.papier.withValues(alpha: 0.7), width: 1.6), borderRadius: BorderRadius.circular(2)),
                child: wert ? CustomPaint(painter: _HakenMaler(tinte)) : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(text, style: s.text.copyWith(fontSize: 16)),
                    if (hinweis != null) Text(hinweis!, style: s.leise),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HakenMaler extends CustomPainter {
  _HakenMaler(this.farbe);

  final Color farbe;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Path()
      ..moveTo(size.width * 0.12, size.height * 0.55)
      ..quadraticBezierTo(size.width * 0.3, size.height * 0.62, size.width * 0.42, size.height * 0.86)
      ..quadraticBezierTo(size.width * 0.6, size.height * 0.35, size.width * 1.05, -size.height * 0.05);
    canvas.drawPath(
      p,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = farbe,
    );
  }

  @override
  bool shouldRepaint(covariant _HakenMaler alt) => alt.farbe != farbe;
}
