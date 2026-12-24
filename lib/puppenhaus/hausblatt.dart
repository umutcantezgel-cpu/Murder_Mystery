import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../ermittlung/bausteine.dart' show ZuKnopf;
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/haptics.dart';
import 'buehne.dart';
import 'haeuser.dart';
import 'nacht.dart';

/// Eine Seite mit Puppenhaus: am PC links das Haus in voller Höhe, rechts der Text, am Handy untereinander.
class Hausblatt extends StatelessWidget {
  const Hausblatt({super.key, required this.titel, this.unter = '', required this.haus, required this.text, this.fuss, required this.onZu});
  final String titel, unter;
  final Widget haus, text;

  /// Womit es weitergeht. Am Handy bleibt es am unteren Rand stehen.
  final Widget? fuss;
  final VoidCallback onZu;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), s = MSchrift.von(context), breit = MRahmen.doppelseite(context), rand = MediaQuery.paddingOf(context);
    final kopf = Padding(
      padding: breit ? const EdgeInsets.fromLTRB(0, 22, 16, 10) : const EdgeInsets.fromLTRB(16, 4, 4, 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(header: true, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(titel, style: s.titel.copyWith(fontSize: breit ? 40 : 25, height: 1.1)))),
                if (unter.isNotEmpty) Text(unter, style: s.marke.copyWith(fontSize: breit ? 18 : 14.5)),
              ],
            ),
          ),
          ZuKnopf(onZu: onZu),
        ],
      ),
    );
    return Scaffold(
      backgroundColor: f.grund,
      body: MHintergrund(
        child: Padding(
          padding: EdgeInsets.only(top: rand.top),
          child: LayoutBuilder(
            builder: (context, box) {
              // Unter dem Haus stehen noch die Uhren.
              final b = breit ? math.min(box.maxWidth * 0.5, PuppenBuehne.breiteFuer(box.maxHeight - 96, brett: false)) : math.min(box.maxWidth - 16, PuppenBuehne.breiteFuer(box.maxHeight * 0.46, brett: false));
              final bild = Center(child: SizedBox(width: b, child: haus));
              if (breit) {
                return Row(
                  children: [
                    Expanded(child: bild),
                    SizedBox(
                      width: math.min(box.maxWidth * 0.46, 640),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        kopf,
                        Expanded(
                          child: RollFlaeche(
                            child: Padding(
                              padding: const EdgeInsets.only(right: 40, bottom: 32),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [text, if (fuss case final x?) Padding(padding: const EdgeInsets.only(top: MMass.s24), child: x)],
                              ),
                            ),
                          ),
                        ),
                      ]),
                    ),
                  ],
                );
              }
              final unten = rand.bottom + (fuss == null ? MMass.s24 : MMass.s12);
              return Column(
                children: [
                  Expanded(
                    child: RollFlaeche(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [kopf, bild, Padding(padding: EdgeInsets.fromLTRB(16, 10, 16, fuss == null ? unten : MMass.s16), child: text)],
                      ),
                    ),
                  ),
                  if (fuss case final x?) Padding(padding: EdgeInsets.fromLTRB(16, MMass.s8, 16, unten), child: Align(alignment: Alignment.centerLeft, child: x)),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Ein ganzer Abend im Puppenhaus, so wie er war: läuft einmal von selbst ab, danach blättert man mit den Uhren.
class NachtFilm extends StatefulWidget {
  const NachtFilm({super.key, required this.welt, required this.nacht});
  final Puppenwelt welt;
  final Nacht nacht;

  @override
  State<NachtFilm> createState() => _NachtFilmState();
}

class _NachtFilmState extends State<NachtFilm> {
  int _zeit = 0;
  Timer? _film;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_film != null) return;
    if (MBewegung.ruhig(context)) _zeit = widget.nacht.zeit;
    _film = Timer.periodic(const Duration(milliseconds: 1500), (t) {
      if (_zeit >= Haus.zeiten - 1) return t.cancel();
      setState(() => _zeit++);
      Klang.instanz.spiele('figur', laut: 0.4);
    });
    if (MBewegung.ruhig(context)) _film!.cancel();
  }

  @override
  void dispose() {
    _film?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.nacht, haus = widget.welt.haeuser[n.haus], breit = MRahmen.doppelseite(context);
    final stunden = L.of(context).phaus_stunden.split(',');
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PuppenBuehne(
          welt: widget.welt,
          haus: haus,
          klemmt: n.saetze.where((s) => s.art == Art.zu).map((s) => s.a).firstOrNull,
          wege: n.wege,
          zeit: _zeit,
          ding: n.ding,
          ort: n.ort,
          wann: [n.zeit],
          beute: _zeit >= n.zeit ? n.dieb : null,
          brett: false,
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            for (var t = 0; t < Haus.zeiten; t++)
              Expanded(
                child: Uhrknopf(
                  stunde: t,
                  text: stunden[t],
                  an: t == _zeit,
                  tatzeit: t == n.zeit,
                  groesse: breit ? 40 : 34,
                  onTap: () {
                    _film?.cancel();
                    Haptics.selection();
                    setState(() => _zeit = t);
                  },
                ),
              ),
          ],
        ),
      ],
    );
  }
}
