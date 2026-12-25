import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../alibi/auftritt.dart' show Kopf;
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart' show MetaStore;
import '../stil/mappe/material.dart' show PapierArt, PapierMaler;
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import 'haus.dart';
import 'hausstimmen.dart';
import 'vorrat.dart';
import 'werk.dart' show Seite;
import 'zwillinge.dart';

/// Ein halber Brief: links abgerissen heißt Wilhelmine, rechts abgerissen Anselm.
class Briefhaelfte extends StatelessWidget {
  const Briefhaelfte({super.key, required this.seite, required this.text, this.von});
  final Seite seite;
  final String text;

  /// Wer schreibt; sonst die beiden Unruhs.
  final String? von;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), anselm = seite == Seite.schrank, breit = MRahmen.doppelseite(context);
    return ClipPath(
      clipper: _Riss(rechts: anselm),
      child: Stack(
        children: [
          Positioned.fill(child: AlsBild(child: CustomPaint(painter: PapierMaler(samen: anselm ? 5 : 11, art: anselm ? PapierArt.notiz : PapierArt.akte, zeilenAbstand: 30)))),
          Padding(
            padding: EdgeInsets.fromLTRB(anselm ? 26 : 34, 18, anselm ? 34 : 24, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    if (von == null) ...[
                      Kopf((look: anselm ? anselmUnruh : wilhelmineUnruh, name: ''), anselm ? const Color(0xFF6B4A2E) : const Color(0xFF6A4C86), groesse: breit ? 58 : 48, name: false),
                      const SizedBox(width: 10),
                    ],
                    Expanded(child: Text(von ?? (anselm ? l.unruh_anselm : l.unruh_wilhelmine), style: MDruckSchrift.leise.copyWith(fontSize: 16, fontWeight: FontWeight.w700))),
                    if (von == null) _Vorlesen(wer: anselm ? Hausstimmen.anselm : Hausstimmen.wilhelmine, text: text),
                  ],
                ),
                const SizedBox(height: 6),
                Text(text, style: (anselm ? MDruckSchrift.maschine : MDruckSchrift.hand).copyWith(fontSize: anselm ? (breit ? 20 : 17.5) : (breit ? 27 : 23.5), height: anselm ? 1.45 : 1.18)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Liest den Brief mit der Stimme vor, die ihn geschrieben hat. Ohne Aufnahme gibt es keinen Knopf.
class _Vorlesen extends StatelessWidget {
  const _Vorlesen({required this.wer, required this.text});
  final String wer, text;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Hausstimmen.instanz,
    builder: (context, _) {
      final h = Hausstimmen.instanz, l = L.of(context), liest = h.liest(text);
      if (!h.hat(wer, text)) return const SizedBox.shrink();
      return IconButton(
        tooltip: liest ? l.unruh_vorlesen_halt : l.unruh_vorlesen,
        style: IconButton.styleFrom(foregroundColor: MDruck.tinte, minimumSize: const Size.square(MMass.tippflaeche)),
        icon: Icon(liest ? Icons.stop_circle_rounded : Icons.volume_up_rounded, size: 28),
        onPressed: () => liest ? h.still() : h.sag([(wer, text)]),
      );
    },
  );
}

class _Riss extends CustomClipper<Path> {
  const _Riss({required this.rechts});
  final bool rechts;

  @override
  Path getClip(Size s) {
    final n = (s.height / 9).ceil(), p = Path();
    double x(int i) => const [2.0, 8.0, 4.0, 11.0, 6.0, 1.0, 9.0][i * 3 % 7];
    if (rechts) {
      p
        ..moveTo(0, 0)
        ..lineTo(s.width - x(0), 0);
      for (var i = 1; i <= n; i++) {
        p.lineTo(s.width - x(i), s.height * i / n);
      }
      p.lineTo(0, s.height);
    } else {
      p
        ..moveTo(s.width, 0)
        ..lineTo(x(0), 0);
      for (var i = 1; i <= n; i++) {
        p.lineTo(x(i), s.height * i / n);
      }
      p.lineTo(s.width, s.height);
    }
    return p..close();
  }

  @override
  bool shouldReclip(_Riss alt) => alt.rechts != rechts;
}

/// Alle Briefhälften, die man kennt, und wo die andere noch fehlt.
class Briefwand extends StatelessWidget {
  const Briefwand({super.key, required this.vorrat});
  final Unruhvorrat vorrat;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), stand = context.watch<MetaStore>().unruh, s = MSchrift.von(context), breit = MRahmen.doppelseite(context);
    final da = [for (var i = 0; i < Bauplan.haus.length; i++) if (stand.gelesen(i, Seite.schrank) || stand.gelesen(i, Seite.buch)) i];
    Widget haelfte(int i, Seite seite) => stand.gelesen(i, seite)
        ? Briefhaelfte(seite: seite, text: seite == Seite.schrank ? vorrat.anselm(i) : vorrat.wilhelmine(i))
        : Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(border: Border.all(color: MFarben.von(context).linieStark, width: 1.4), borderRadius: BorderRadius.circular(6)),
            child: Text(seite == Seite.schrank ? l.unruh_fehlt_anselm : l.unruh_fehlt_wilhelmine, textAlign: TextAlign.center, style: s.text.copyWith(fontSize: breit ? 19 : 16.5, height: 1.3)),
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (da.isEmpty) Text(l.unruh_briefe_leer, style: s.text.copyWith(fontSize: 19)),
        for (final i in da) ...[
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 8),
            child: Text('${i + 1}. ${vorrat.schrankname(i)}', style: s.ueberschrift.copyWith(fontSize: breit ? 26 : 21, height: 1.15)),
          ),
          if (breit)
            IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [Expanded(child: haelfte(i, Seite.schrank)), const SizedBox(width: 6), Expanded(child: haelfte(i, Seite.buch))]),
            )
          else ...[haelfte(i, Seite.schrank), const SizedBox(height: 6), haelfte(i, Seite.buch)],
          const SizedBox(height: 14),
        ],
      ],
    );
  }
}

/// Nach dem zwanzigsten Schrank: Wer hat vor vierzig Jahren die letzte Pflaume gegessen?
class Pflaumenfrage extends StatefulWidget {
  const Pflaumenfrage({super.key, required this.vorrat});
  final Unruhvorrat vorrat;

  /// Ab diesem Schrank, von null an gezählt, kennt man beide Spuren.
  static const abSchrank = 19;
  static const richtig = 2;

  @override
  State<Pflaumenfrage> createState() => _PflaumenfrageState();
}

class _PflaumenfrageState extends State<Pflaumenfrage> {
  int? _wahl;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), breit = MRahmen.doppelseite(context), namen = widget.vorrat.stimmen('pflaume');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.unruh_pflaume, style: s.ueberschrift.copyWith(fontSize: breit ? 28 : 23, height: 1.15)),
        const SizedBox(height: 10),
        for (final (i, n) in namen.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: MKnopf(
              key: ValueKey('pflaume-$i'),
              text: n,
              art: _wahl == i ? MKnopfArt.haupt : MKnopfArt.zweit,
              breit: true,
              onPressed: () {
                Klang.instanz.spiele(i == Pflaumenfrage.richtig ? 'erfolg' : 'blatt');
                setState(() => _wahl = i);
                if (i == Pflaumenfrage.richtig) context.read<MetaStore>().unruh.merkePflaume();
              },
            ),
          ),
        if (_wahl case final w?) Semantics(liveRegion: true, child: Text(widget.vorrat.stimmen('pflaume_antwort')[w], style: s.text.copyWith(fontSize: breit ? 21 : 18, height: 1.35))),
      ],
    );
  }
}
