import 'package:flutter/material.dart';

import '../l10n/lookup.dart';
import '../puppenhaus/knobel_seite.dart' show Sterne;
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import '../unruh/bild/holz.dart';
import 'empfang.dart' show Antwortschild;
import 'schluessel.dart';
import 'stand.dart';
import 'vorrat.dart';

// Was am Pult, beim Tee und in der Runde gleich aussieht.

String zimmername(L l, int nr) => nr == Hotelstand.letzter ? l.hotel_letzter : l.hotel_zimmer(nr);

String stockname(L l, int stock) => [l.hotel_stock_1, l.hotel_stock_2, l.hotel_stock_3, l.hotel_stock_4][stock];

/// Was Herr Leise sagt: ein Zettel mit einer Spitze, die zu ihm zeigt.
class Sprechzettel extends StatelessWidget {
  const Sprechzettel({super.key, this.kopf, required this.text, this.notiz, this.spitze, this.gross = false});

  /// Fett davor, etwa die Antwort.
  final String? kopf;
  final String text;

  /// Was dabei ins Gästebuch kam.
  final String? notiz;

  /// Wie weit von links die Spitze sitzt, zwischen null und eins. Ohne Angabe hat er keine.
  final double? spitze;
  final bool gross;

  @override
  Widget build(BuildContext context) {
    final breit = MRahmen.doppelseite(context), stil = MDruckSchrift.text.copyWith(fontSize: (breit ? 21 : 16.5) + (gross ? 1.5 : 0), height: 1.36);
    return Semantics(
      liveRegion: true,
      child: CustomPaint(
        painter: _Zettel(spitze),
        child: Padding(
          padding: EdgeInsets.fromLTRB(breit ? 22 : 16, spitze == null ? 14 : 22, breit ? 22 : 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text.rich(TextSpan(children: [if (kopf case final k?) TextSpan(text: text.isEmpty ? k : '$k ', style: const TextStyle(fontWeight: FontWeight.w800)), TextSpan(text: text)]), style: stil),
              if (notiz case final n?)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.edit_note_rounded, size: breit ? 28 : 24, color: MDruck.tinteBlau),
                      const SizedBox(width: 6),
                      Expanded(child: Text(n, style: stil.copyWith(color: MDruck.tinteBlau, fontWeight: FontWeight.w700))),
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

class _Zettel extends CustomPainter {
  const _Zettel(this.spitze);
  final double? spitze;

  @override
  void paint(Canvas c, Size s) {
    final oben = spitze == null ? 0.0 : 9.0, form = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(0, oben, s.width, s.height), const Radius.circular(10)));
    if (spitze case final wo?) {
      final x = (s.width * wo).clamp(28.0, s.width - 28);
      form.addPolygon([Offset(x - 13, oben + 1), Offset(x + 2, 0), Offset(x + 13, oben + 1)], true);
    }
    c
      ..drawPath(form.shift(const Offset(0, 4)), Paint()..color = const Color(0x55000000))
      ..drawPath(form, Paint()..color = const Color(0xFFF7EDD6));
  }

  @override
  bool shouldRepaint(_Zettel alt) => alt.spitze != spitze;
}

/// Das Gästebuch: Je Zeile steht dort, was man herausgefunden hat, oder noch nichts.
class Gaestebuch extends StatelessWidget {
  const Gaestebuch({super.key, required this.zimmer, required this.funde, this.onTipp, this.alles = false});
  final Zimmer zimmer;
  final Set<int> funde;

  /// In der Runde hakt der Portier selbst ab.
  final ValueChanged<int>? onTipp;

  /// Zeigt auch, was noch fehlt.
  final bool alles;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), breit = MRahmen.doppelseite(context), hand = MDruckSchrift.text.copyWith(fontSize: breit ? 19 : 16.5, height: 1.25);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 14, 12),
      decoration: BoxDecoration(color: const Color(0xFFF3E7CD), borderRadius: BorderRadius.circular(6), border: const Border(left: BorderSide(color: Color(0xFF8A2433), width: 8))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.hotel_buch, style: MDruckSchrift.leise.copyWith(fontWeight: FontWeight.w700, fontSize: breit ? 17 : 15)),
          for (final (i, f) in zimmer.funde.indexed)
            _zeile(
              context,
              i,
              Container(
                constraints: BoxConstraints(minHeight: onTipp == null ? 34 : 50),
                padding: const EdgeInsets.symmetric(vertical: 5),
                decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0x553A5A86)))),
                child: Row(
                  children: [
                    Icon(funde.contains(i) ? Icons.check_circle_rounded : Icons.circle_outlined, size: 22, color: funde.contains(i) ? const Color(0xFF1F7A5A) : const Color(0x88554433)),
                    const SizedBox(width: 10),
                    Expanded(child: Text(funde.contains(i) || alles ? f : l.hotel_buch_leer, style: funde.contains(i) || alles ? hand : hand.copyWith(color: const Color(0xAA554433)))),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _zeile(BuildContext context, int i, Widget kind) => onTipp == null
      ? kind
      : Semantics(
          button: true,
          checked: funde.contains(i),
          label: zimmer.funde[i],
          excludeSemantics: true,
          onTap: () => onTipp!(i),
          child: MTipp(key: ValueKey('hotel-fund-$i'), onTap: () => onTipp!(i), child: kind),
        );
}

/// Eine Frage zum Antippen. Ist sie gestellt, steht die Antwort daran.
class Fragekarte extends StatelessWidget {
  const Fragekarte({super.key, required this.frage, required this.gestellt, required this.neu, required this.onTap});
  final Frage frage;
  final bool gestellt, neu;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), breit = MRahmen.doppelseite(context), text = MSchrift.von(context).text.copyWith(fontSize: breit ? 20 : 17, height: 1.22);
    final wort = Antwortschild.wort(l, frage.antwort);
    return Semantics(
      button: true,
      label: '${frage.text}${gestellt ? ' $wort.' : (neu ? ' (${l.hotel_neu})' : '')}',
      excludeSemantics: true,
      onTap: onTap,
      child: MTipp(
        onTap: onTap,
        child: Container(
          constraints: BoxConstraints(minHeight: breit ? 60 : 52),
          padding: const EdgeInsets.fromLTRB(14, 8, 10, 8),
          decoration: BoxDecoration(color: gestellt ? f.flaeche.withValues(alpha: 0.55) : f.flaecheHoch, borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: neu && !gestellt ? f.akzent : f.linieStark, width: neu && !gestellt ? 2 : 1.2)),
          child: Row(
            children: [
              Expanded(child: Text(frage.text, style: gestellt ? text.copyWith(color: f.papier.withValues(alpha: 0.72)) : text)),
              const SizedBox(width: 8),
              if (gestellt)
                Container(
                  constraints: const BoxConstraints(minWidth: 52),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: Antwortschild.farbe(frage.antwort), borderRadius: BorderRadius.circular(6)),
                  child: Text(wort, style: text.copyWith(fontSize: breit ? 18 : 15.5, height: 1.1, fontWeight: FontWeight.w800, color: const Color(0xFFFFF6E0))),
                )
              else if (neu)
                Icon(Icons.key_rounded, size: 24, color: f.akzent)
              else
                Icon(Icons.chat_bubble_outline_rounded, size: 21, color: f.akzentHell.withValues(alpha: 0.75)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Der Schlüssel zu einem Zimmer am Brett.
class Hakenschluessel extends StatelessWidget {
  const Hakenschluessel({super.key, required this.nr, required this.name, required this.sterne, required this.erzaehlt, this.dran = false, this.schild = true, required this.onTap});
  final int nr;
  final String name;
  final int sterne;
  final bool erzaehlt, schild;

  /// Der nächste, er leuchtet.
  final bool dran;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '$name${sterne > 0 ? ', $sterne/3' : ''}',
    excludeSemantics: true,
    onTap: onTap,
    child: MTipp(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.only(top: 3, bottom: 3),
        decoration: dran ? BoxDecoration(borderRadius: BorderRadius.circular(8), color: const Color(0x55FFD36B), border: Border.all(color: const Color(0xFFFFE09A), width: 2)) : BoxDecoration(borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0x00000000), width: 2)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              constraints: const BoxConstraints(minWidth: 30),
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(gradient: const LinearGradient(colors: [Holz.messingHell, Holz.messing]), borderRadius: BorderRadius.circular(3)),
              child: Text(schild ? '$nr' : '?', textAlign: TextAlign.center, style: MRohSchrift.titel.copyWith(fontSize: 16, height: 1.15, color: Holz.tinte)),
            ),
            AspectRatio(
              aspectRatio: 0.78,
              child: CustomPaint(painter: Schluesselbild(sterne > 0 ? Schluesselart.gold : (erzaehlt ? Schluesselart.silber : Schluesselart.eisen), fahne: nr)),
            ),
            SizedBox(height: 14, child: sterne > 0 ? FittedBox(child: Sterne(sterne, groesse: 14)) : null),
          ],
        ),
      ),
    ),
  );
}

/// Ein Stück Schlüsselbrett aus Holz.
class Brett extends StatelessWidget {
  const Brett({super.key, required this.saat, required this.titel, required this.kinder, this.spalten = 6, this.fuss});
  final int saat, spalten;
  final String titel;
  final List<Widget> kinder;
  final Widget? fuss;

  @override
  Widget build(BuildContext context) => AlsBild(
    child: CustomPaint(
      painter: Holzflaeche(saat: saat, radius: 10, quer: true),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 9, 10, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(titel, style: MRohSchrift.titel.copyWith(fontSize: MRahmen.doppelseite(context) ? 25 : 21, height: 1.1, color: const Color(0xFFFFEFD0))),
            const SizedBox(height: 6),
            for (var i = 0; i < kinder.length; i += spalten)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [for (var j = i; j < i + spalten; j++) Expanded(child: j < kinder.length ? kinder[j] : const SizedBox.shrink())]),
              ),
            if (fuss case final w?) Padding(padding: const EdgeInsets.only(top: 4), child: w),
          ],
        ),
      ),
    ),
  );
}
