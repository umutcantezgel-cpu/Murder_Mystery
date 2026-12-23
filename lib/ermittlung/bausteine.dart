import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' hide Fakt;

import '../geschichte/schattenriss.dart';
import '../klang/geschichte.dart';
import '../klang/kapitelstimme.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'kapitel.dart';

/// Wer im Kapitel spricht: Name, Rolle und Bild.
typedef Sprecher = ({String name, String rolle, LookDef look});

/// Das Fenster über der Spielwelt: unten auf dem Handy, rechts am PC. Kopf mit
/// Titel und Schließen, darunter rollt der Inhalt, unten stehen die Knöpfe fest.
class ErmittlungsFenster extends StatelessWidget {
  const ErmittlungsFenster({super.key, required this.titel, this.unter, this.look, required this.kinder, this.knoepfe = const [], this.onZu});

  final String titel;
  final String? unter;

  /// Porträt neben dem Titel.
  final LookDef? look;
  final List<Widget> kinder;
  final List<Widget> knoepfe;
  final VoidCallback? onZu;

  @override
  Widget build(BuildContext context) {
    final s = MSchrift.von(context);
    final breit = MRahmen.doppelseite(context);
    final hoehe = MediaQuery.sizeOf(context).height;
    return Align(
      alignment: breit ? Alignment.centerRight : Alignment.bottomCenter,
      child: SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: breit ? 560 : MMass.breite, maxHeight: breit ? hoehe : hoehe * 0.82),
          child: Padding(
            padding: EdgeInsets.all(breit ? MMass.s16 : MMass.s8),
            child: MFokusFang(
              onZurueck: onZu,
              child: MTafel(
                padding: EdgeInsets.zero,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(MMass.s16, MMass.s12, MMass.s4, MMass.s8),
                      child: Row(
                        children: [
                          if (look case final l?) ...[MPortrait(look: l, groesse: breit ? 128 : 84), const SizedBox(width: MMass.s12)],
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Semantics(header: true, child: MGanzeWorte(titel, stil: s.ueberschrift)),
                                if (unter case final u?) Text(u, style: s.leise),
                              ],
                            ),
                          ),
                          if (onZu != null)
                            IconButton(onPressed: onZu, icon: const Icon(Icons.close_rounded), tooltip: L.of(context).ermittlung_schliessen),
                        ],
                      ),
                    ),
                    Flexible(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(MMass.s16, 0, MMass.s16, MMass.s16),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: kinder),
                      ),
                    ),
                    if (knoepfe.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(MMass.s16, 0, MMass.s16, MMass.s16),
                        child: Wrap(spacing: MMass.s8, runSpacing: MMass.s8, alignment: WrapAlignment.end, children: knoepfe),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Eine antippbare Zeile: Frage, Handgriff, Fakt, Ort.
class WahlZeile extends StatelessWidget {
  const WahlZeile(this.text, {super.key, required this.onTap, this.icon, this.unter, this.erledigt = false, this.gewaehlt = false, this.neu = false, this.stil});

  final String text;
  final VoidCallback? onTap;
  final IconData? icon;
  final String? unter;

  /// Schon getan: bleibt antippbar, tritt aber zurück.
  final bool erledigt;
  final bool gewaehlt;
  final bool neu;
  final TextStyle? stil;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final s = MSchrift.von(context);
    final farbe = erledigt ? f.papierLeise : f.papier;
    return Padding(
      padding: const EdgeInsets.only(top: MMass.s8),
      child: Semantics(
        button: onTap != null,
        selected: gewaehlt,
        child: Material(
          color: gewaehlt ? f.akzentSchwach : f.flaecheHoch.withValues(alpha: erledigt ? 0.35 : 0.8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(MMass.r6), side: BorderSide(color: gewaehlt ? f.akzent : f.linie, width: gewaehlt ? 1.6 : 1)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: MMass.tippflaeche),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: MMass.s12, vertical: MMass.s8),
                child: Row(
                  children: [
                    if (icon != null || erledigt) ...[
                      Icon(erledigt ? Icons.check_rounded : icon, size: 20, color: erledigt ? f.papierLeise : f.akzentHell),
                      const SizedBox(width: MMass.s12),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(text, style: (stil ?? s.text).copyWith(color: farbe)),
                          if (unter case final u?) Text(u, style: s.leise),
                        ],
                      ),
                    ),
                    if (neu) Container(width: 9, height: 9, decoration: BoxDecoration(color: f.akzentHell, shape: BoxShape.circle)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Erzählung und Gespräch: Zeile um Zeile, die sprechende Person groß im Bild.
/// Am Ende zeigt die Szene, was neu im Notizbuch steht.
class Lesung extends StatefulWidget {
  const Lesung({super.key, this.titel, required this.zeilen, this.neu = const [], this.stimme, this.kopf, required this.sprecher, required this.ich, required this.onFertig});

  final String? titel;

  /// Liest die Zeilen vor, soweit es Aufnahmen gibt.
  final Kapitelstimme? stimme;

  /// Steht zwischen Titel und Text, etwa der Stand der Stimmen.
  final Widget? kopf;
  final List<Zeile> zeilen;
  final List<Fakt> neu;
  final Sprecher? Function(String wer) sprecher;
  final Sprecher ich;
  final VoidCallback onFertig;

  @override
  State<Lesung> createState() => _LesungState();
}

class _LesungState extends State<Lesung> {
  int _da = 1;
  final _roll = ScrollController();

  bool get _ende => _da >= widget.zeilen.length + (widget.neu.isEmpty || widget.zeilen.isEmpty ? 0 : 1);

  @override
  void initState() {
    super.initState();
    _klinge();
  }

  /// Spricht die neueste Zeile; kommen Funde dazu, klingen sie an.
  void _klinge() {
    if (_da <= widget.zeilen.length) {
      final z = widget.zeilen[_da - 1];
      widget.stimme?.sprich(z.wer, z.text);
      return;
    }
    widget.stimme?.stopp();
    if (widget.neu.isEmpty) return;
    if (widget.neu.any((f) => f.id.startsWith('blatt_') && f.id.endsWith('_ganz'))) return Kapitelton.haelfte();
    widget.neu.any((f) => f.id.startsWith('riss_')) ? Kapitelton.riss() : Kapitelton.fund();
  }

  void _weiter() {
    if (_ende) {
      widget.stimme?.stopp();
      return widget.onFertig();
    }
    setState(() => _da++);
    _klinge();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_roll.hasClients) return;
      final ziel = _roll.position.maxScrollExtent;
      if (MediaQuery.disableAnimationsOf(context)) {
        _roll.jumpTo(ziel);
      } else {
        _roll.animateTo(ziel, duration: const Duration(milliseconds: 220), curve: Curves.easeOut);
      }
    });
  }

  @override
  void dispose() {
    _roll.dispose();
    super.dispose();
  }

  Sprecher? _wer(String? wer) => switch (wer) { null => null, 'ich' => widget.ich, final w => widget.sprecher(w) };

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context);
    final s = MSchrift.von(context);
    final breit = MRahmen.doppelseite(context);
    final gezeigt = widget.zeilen.take(_da).toList();
    final jetzt = gezeigt.isEmpty ? null : gezeigt.last;
    final wer = _wer(jetzt?.wer);
    final funde = widget.neu.isNotEmpty && (widget.zeilen.isEmpty || _da > widget.zeilen.length);
    final bild = breit ? 220.0 : 116.0;
    final hoehe = MediaQuery.sizeOf(context).height;
    return Align(
      alignment: Alignment.bottomCenter,
      child: SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 900, maxHeight: hoehe * (breit ? 0.6 : 0.7)),
          child: Padding(
            padding: const EdgeInsets.all(MMass.s8),
            child: MFokusFang(
              onZurueck: _weiter,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: wer == null || breit ? 0 : bild * 0.62),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _weiter,
                      child: MTafel(
                        padding: EdgeInsets.fromLTRB(breit && wer != null ? bild + MMass.s32 : MMass.s20, MMass.s16, MMass.s20, MMass.s12),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (widget.titel case final t?) ...[Semantics(header: true, child: MGanzeWorte(t, stil: s.titel)), const SizedBox(height: MMass.s8)],
                            ?widget.kopf,
                            if (wer != null)
                              Padding(
                                padding: EdgeInsets.only(left: breit ? 0 : bild + MMass.s4, bottom: breit ? MMass.s4 : MMass.s20),
                                child: Row(children: [
                                  Flexible(child: Text(wer.name, style: s.ueberschrift.copyWith(color: f.akzentHell), maxLines: 1, overflow: TextOverflow.ellipsis)),
                                  if (widget.stimme case final st?)
                                    ListenableBuilder(
                                      listenable: st,
                                      builder: (_, _) => st.klingt(jetzt?.wer, jetzt?.text ?? '')
                                          ? Padding(padding: const EdgeInsets.only(left: MMass.s8), child: Icon(Icons.graphic_eq_rounded, size: 20, color: f.akzentHell))
                                          : const SizedBox.shrink(),
                                    ),
                                ]),
                              ),
                            Flexible(
                              child: SingleChildScrollView(
                                controller: _roll,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    for (final (i, z) in gezeigt.indexed)
                                      Padding(
                                        padding: const EdgeInsets.only(bottom: MMass.s8),
                                        child: AnimatedOpacity(
                                          opacity: i == gezeigt.length - 1 && !funde ? 1 : 0.6,
                                          duration: const Duration(milliseconds: 180),
                                          child: Text.rich(TextSpan(children: [
                                            if (z.wer != null && z.wer != jetzt?.wer) TextSpan(text: '${_wer(z.wer)?.name ?? z.wer}: ', style: s.leise.copyWith(color: f.akzentHell)),
                                            TextSpan(text: z.text),
                                          ]), style: z.wer == null ? s.erzaehler : s.text.copyWith(fontSize: (s.text.fontSize ?? 16) + 1)),
                                        ),
                                      ),
                                    if (funde) ...[
                                      const SizedBox(height: MMass.s4),
                                      Text(l.ermittlung_neu_notiert, style: s.marke),
                                      for (final x in widget.neu) FaktKarte(x),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: MMass.s8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: MKnopf(text: l.ermittlung_weiter, icon: Icons.chevron_right_rounded, onPressed: _weiter),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (wer != null)
                    Positioned(
                      left: breit ? MMass.s16 : MMass.s12,
                      top: breit ? null : 0,
                      bottom: breit ? MMass.s16 : null,
                      child: AnimatedSwitcher(
                        duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 200),
                        // Das Nachtradio ist nur eine Stimme: Es zeigt sein Zeichen.
                        child: jetzt!.wer == 'nachtradio' ? EulenZeichen(key: const ValueKey('nachtradio'), groesse: bild) : MPortrait(key: ValueKey(jetzt.wer), look: wer.look, groesse: bild),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Zeichen einer Faktart.
IconData faktZeichen(FaktArt a) => switch (a) {
      FaktArt.ding => Icons.search_rounded,
      FaktArt.aussage => Icons.chat_bubble_outline_rounded,
      FaktArt.schrift => Icons.description_outlined,
      FaktArt.gedanke => Icons.lightbulb_outline_rounded,
    };

/// Ein Fakt mit Titel und Text.
class FaktKarte extends StatelessWidget {
  const FaktKarte(this.fakt, {super.key});
  final Fakt fakt;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final s = MSchrift.von(context);
    final riss = fakt.id.startsWith('riss_') ? fakt.id.substring(5) : null;
    return Padding(
      padding: const EdgeInsets.only(top: MMass.s8),
      child: MTafel(
        hervorgehoben: true,
        padding: const EdgeInsets.all(MMass.s12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            schattenrisse.containsKey(riss) ? Schattenriss(wer: riss!, breite: 84) : Icon(faktZeichen(fakt.art), color: f.akzentHell),
            const SizedBox(width: MMass.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(fakt.titel, style: s.ueberschrift.copyWith(fontSize: 17)),
                  if (fakt.text.isNotEmpty) Text(fakt.text, style: s.text),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
