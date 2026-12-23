import 'package:flutter/material.dart';

import '../kino.dart';
import '../tokens.dart';
import '../widgets/m_tipp.dart';
import 'zeichen.dart';

/// Große Tafel einer Akte: oben ein Streifen Licht in ihrer Farbe, darüber [reiter] als Marke.
class MAktenmappe extends StatelessWidget {
  const MAktenmappe({
    super.key,
    required this.child,
    this.reiter,
    this.farbe,
    this.stempel,
    this.padding = const EdgeInsets.fromLTRB(22, 20, 22, 22),
    this.onTap,
  });

  final Widget child;

  /// Marke über dem Inhalt (z. B. „Akte Nr. 03“).
  final String? reiter;

  /// Farbe des Lichtstreifens (ohne Angabe: Signalton des Themas).
  final Color? farbe;

  /// Stempel in der rechten oberen Ecke (z. B. „Ungelöst“).
  final String? stempel;

  final EdgeInsets padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final s = MSchrift.von(context);
    final licht = farbe ?? f.signal;
    Widget mappe = MTafelGrund(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(MMass.r6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 5,
              child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(colors: [licht, licht.withValues(alpha: 0)]))),
            ),
            Padding(
              padding: padding,
              child: MFlaeche.dunkel(
                child: DefaultTextStyle.merge(
                  style: s.text,
                  child: IconTheme.merge(
                    data: IconThemeData(color: f.papier),
                    child: reiter == null
                        ? child
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            mainAxisSize: MainAxisSize.min,
                            children: [Text(reiter!, style: s.marke), const SizedBox(height: 10), child],
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (stempel != null) {
      mappe = Stack(
        clipBehavior: Clip.none,
        children: [mappe, Positioned(top: 18, right: 14, child: MStempel(text: stempel!, groesse: 16, winkel: -0.1))],
      );
    }
    if (onTap == null) return mappe;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
        hoverColor: Colors.transparent,
        focusColor: Colors.transparent,
        child: mappe,
      ),
    );
  }
}

/// Reiter zum Umblättern zwischen Abschnitten
/// (z. B. „Wer ich bin“, „Was ich weiß“, „Was ich verberge“).
class MReiterleiste extends StatelessWidget {
  const MReiterleiste({super.key, required this.reiter, required this.gewaehlt, required this.onWahl, this.farbe});

  final List<String> reiter;
  final int gewaehlt;
  final ValueChanged<int> onWahl;
  final Color? farbe;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final akzent = farbe ?? f.akzent;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < reiter.length; i++)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Semantics(
                selected: i == gewaehlt,
                button: true,
                child: MTipp(
                  onTap: () => onWahl(i),
                  child: AnimatedContainer(
                    duration: MBewegung.schnell(context),
                    constraints: const BoxConstraints(minHeight: MMass.tippflaeche),
                    padding: const EdgeInsets.fromLTRB(16, 12, 26, 10),
                    decoration: ShapeDecoration(
                      color: i == gewaehlt ? akzent : f.flaeche.withValues(alpha: 0.7),
                      shape: const MSchraege(),
                    ),
                    child: Text(
                      reiter[i],
                      style: MRohSchrift.zwischentitel.copyWith(fontSize: 18, color: i == gewaehlt ? f.akzentAuf : f.papierLeise),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
