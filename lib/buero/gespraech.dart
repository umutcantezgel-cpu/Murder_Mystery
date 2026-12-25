import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../einsatz/bausteine.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/widgets/portrait.dart';
import 'besuch.dart';
import 'stimmen.dart';

/// Ein Gespräch Satz für Satz, am Ende die Antworten.
class Gespraechsblatt extends StatefulWidget {
  const Gespraechsblatt({super.key, required this.saetze, required this.person, this.antworten = const [], this.stimmen, required this.onEnde});

  final List<Satz> saetze;

  /// Name und Aussehen zu einer Kennung.
  final (String, LookDef)? Function(String wer) person;
  final List<Antwortweg> antworten;

  /// Liest jeden Satz vor, sobald er dasteht.
  final Buerostimmen? stimmen;

  /// Mit der Nummer der Antwort, wenn es welche gab.
  final void Function(int? antwort) onEnde;

  @override
  State<Gespraechsblatt> createState() => GespraechsblattState();
}

class GespraechsblattState extends State<Gespraechsblatt> {
  int _i = 0;
  int? _antwort;
  late List<Satz> _saetze = widget.saetze;

  bool get _letzter => _i + 1 >= _saetze.length;
  bool get _fragt => _letzter && _antwort == null && widget.antworten.isNotEmpty;

  @override
  void initState() {
    super.initState();
    widget.stimmen?.sprich(_saetze[_i]);
  }

  @override
  void dispose() {
    widget.stimmen?.still();
    super.dispose();
  }

  /// Weiter zum nächsten Satz; mitten in einer Frage geht es nur mit einer Antwort weiter.
  void weiter() {
    if (_fragt) return;
    if (_letzter) return widget.onEnde(_antwort);
    setState(() => _i++);
    widget.stimmen?.sprich(_saetze[_i]);
  }

  void _waehle(int i) {
    final danach = widget.antworten[i].saetze;
    _antwort = i;
    if (danach.isEmpty) return widget.onEnde(i);
    setState(() {
      _saetze = danach;
      _i = 0;
    });
    widget.stimmen?.sprich(danach.first);
  }

  String? _imBild;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), t = MSchrift.von(context);
    final satz = _saetze[_i], wer = satz.wer;
    // Im Bild bleibt, wer zuletzt sprach, auch wenn man selbst antwortet.
    if (wer != null && widget.person(wer) != null) _imBild = wer;
    _imBild ??= [..._saetze, ...widget.saetze].map((s) => s.wer).whereType<String>().where((w) => widget.person(w) != null).firstOrNull;
    final person = _imBild == null ? null : widget.person(_imBild!), spricht = wer == _imBild;
    final name = wer == null ? null : (wer == 'du' ? l.ermittlung_du : widget.person(wer)?.$1);
    final schmal = MediaQuery.sizeOf(context).width < 560, bild = schmal ? 92.0 : 148.0;
    return ColoredBox(
      color: const Color(0x4D000000),
      child: Auflage(
        key: ValueKey((identityHashCode(_saetze), _fragt)),
        unten: true,
        breite: 780,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _fragt ? null : weiter,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (person != null) ...[
                    ExcludeSemantics(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(MMass.r10),
                        child: ColoredBox(
                          color: f.flaecheHoch,
                          child: AnimatedOpacity(
                            opacity: spricht ? 1 : 0.6,
                            duration: MBewegung.schnell(context),
                            // Mit Aufnahme bewegt sich der Mund, solange sie läuft, sonst, solange der Satz dasteht.
                            child: ListenableBuilder(
                              listenable: Listenable.merge([widget.stimmen]),
                              builder: (_, _) => LebendesPortrait(
                                key: ValueKey(_imBild),
                                look: person.$2,
                                size: bild,
                                stimmung: PortraitStimmung.freundlich,
                                spricht: spricht && (!(widget.stimmen?.hat(satz) ?? false) || widget.stimmen!.klingt(satz)),
                                kante: f.akzent,
                                accent: f.akzent,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: MMass.s16),
                  ],
                  Expanded(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: person == null ? 0 : bild),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (name != null) Text(name, style: t.zwischentitel.copyWith(color: wer == 'du' ? f.papier : f.akzentHell)),
                          const SizedBox(height: MMass.s4),
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              satz.text,
                              key: ValueKey(satz),
                              style: MRohSchrift.erzaehler.copyWith(
                                color: name == null ? f.papierLeise : f.papier,
                                fontSize: schmal ? 18 : 21,
                                height: 1.38,
                                fontStyle: name == null ? MKlareSchrift.kursive : FontStyle.normal,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: MMass.s16),
            if (_fragt)
              for (final (i, a) in widget.antworten.indexed)
                Padding(
                  padding: EdgeInsets.only(top: i == 0 ? 0 : MMass.s8),
                  child: MKnopf(key: ValueKey('antwort-$i'), text: a.text, breit: true, ganzeWorte: true, onPressed: () => _waehle(i)),
                )
            else
              MKnopf(key: const ValueKey('gespraech-weiter'), text: l.beschattung_weiter, icon: Icons.chevron_right_rounded, onPressed: weiter),
          ],
        ),
      ),
    );
  }
}
