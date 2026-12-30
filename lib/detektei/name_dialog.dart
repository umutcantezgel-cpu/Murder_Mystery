import 'dart:async' show unawaited;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:provider/provider.dart';

import '../abend/online/nacht_seite.dart';
import '../klang/eigene_stimme.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../stil/stil.dart';
import '../ui/widgets/portrait.dart';
import 'dienstausweis.dart' show detektivAussehen;

/// Fragt den Spielernamen ab. Beim ersten Start ([first]) ist es eine ganze Seite, auf der man
/// auch gleich aussucht, wer ermittelt; später ein kleines Fenster nur für den Namen.
Future<void> showNameDialog(BuildContext context, {bool first = false}) async {
  if (first) {
    await Navigator.of(context, rootNavigator: true).push(
      PageRouteBuilder<void>(
        fullscreenDialog: true,
        transitionDuration: Duration.zero,
        reverseTransitionDuration: const Duration(milliseconds: 260),
        pageBuilder: (_, _, _) => const ErsterAusweis(),
        transitionsBuilder: (_, a, _, kind) => FadeTransition(opacity: a, child: kind),
      ),
    );
    return;
  }
  final meta = context.read<MetaStore>();
  final l = L.of(context);
  final ctrl = TextEditingController(text: meta.name ?? '');
  await showDialog<void>(
    context: context,
    barrierColor: const Color(0xCC000000),
    builder: (c) {
      void sichern() {
        meta.name = _gekuerzt(ctrl.text, l);
        Navigator.of(c).pop();
      }

      return MDialogTafel(
        titel: l.name_edit,
        hoechstBreite: 460,
        aktionen: [MKnopf(text: l.common_save, icon: Icons.badge_rounded, onPressed: sichern)],
        child: NamensFeld(ctrl: ctrl, hinweis: l.name_prompt_hint, autofokus: true, fertig: sichern),
      );
    },
  );
}

const _laenge = 16;

String _gekuerzt(String roh, L l) {
  final v = roh.trim();
  return v.isEmpty ? l.name_default : (v.length > _laenge ? v.substring(0, _laenge) : v);
}

/// Der erste Moment des Spiels: acht Gesichter zur Wahl, das gewählte steht groß im Raum,
/// darunter der Name. Alles Weitere (Kleidung, Haare, Klasse) kommt später im Profil.
class ErsterAusweis extends StatefulWidget {
  const ErsterAusweis({super.key});

  /// Holt das Bild des Raums, bevor die Seite steht (`main`).
  static void vorladen() => AssetImage(Kulissenbild.pfad('schlosskeller', 2))
      .resolve(ImageConfiguration.empty)
      .addListener(ImageStreamListener((bild, _) => bild.dispose(), onError: (_, _) {}));

  static const gesichter = [
    Gesicht(weich: true, haut: 1, haar: 1, frisur: 'lang'),
    Gesicht(haut: 2, haar: 2),
    Gesicht(weich: true, haut: 5, haar: 0, frisur: 'locken', schal: false),
    Gesicht(haut: 4, haar: 0, frisur: 'kurz', bart: 2, schal: false),
    Gesicht(weich: true, haut: 0, haar: 6, frisur: 'zopf', brille: true),
    Gesicht(haut: 6, haar: 0, frisur: 'glatze', bart: 1),
    Gesicht(weich: true, haut: 3, haar: 7, frisur: 'zurueck', brille: true, schal: false),
    Gesicht(haut: 1, haar: 7, frisur: 'zurueck', bart: 2, brille: true),
  ];

  @override
  State<ErsterAusweis> createState() => _ErsterAusweisState();
}

class _ErsterAusweisState extends State<ErsterAusweis> {
  final _name = TextEditingController();
  int _wahl = 0;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _fertig() {
    final meta = context.read<MetaStore>();
    meta.loadout = meta.loadout.mit(gesicht: ErsterAusweis.gesichter[_wahl]);
    meta.name = _gekuerzt(_name.text, L.of(context));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context);
    final meta = context.read<MetaStore>();
    LookDef look(int i) => detektivAussehen(meta, gesicht: ErsterAusweis.gesichter[i]);
    return PopScope(
      canPop: false,
      child: MKulisse(
        akte: 'schlosskeller',
        bild: 2,
        offen: 0.6,
        child: Scaffold(
          backgroundColor: f.grund,
          body: NachtSeite(
            figur: Buesten([look(_wahl)], key: ValueKey(_wahl), tiefe: true),
            marke: l.name_prompt_marke,
            titel: l.name_prompt_title_du,
            untertitel: l.name_prompt_text_du,
            hoehe: 0.36,
            aktionen: [MKnopf(key: const ValueKey('ausweis-fertig'), text: l.name_prompt_confirm, icon: Icons.arrow_forward_rounded, gross: true, onPressed: _fertig)],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LayoutBuilder(
                  builder: (context, box) {
                    const abstand = 10.0;
                    final breite = ((box.maxWidth - 3 * abstand) / 4).floorToDouble();
                    return Wrap(
                      spacing: abstand,
                      runSpacing: abstand,
                      children: [
                        for (var i = 0; i < ErsterAusweis.gesichter.length; i++)
                          Gesichtskachel(
                            key: ValueKey('gesicht-$i'),
                            look: look(i),
                            name: l.name_prompt_gesicht(i + 1),
                            breite: breite,
                            gewaehlt: i == _wahl,
                            onTap: () {
                              setState(() => _wahl = i);
                              // Zum Gesicht gehört eine Stimme.
                              unawaited(Eigenstimme.vorstellen(ErsterAusweis.gesichter[i].weich ? 'hell' : 'dunkel', l.stimme_probe));
                            },
                          ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: MMass.s24),
                NamensFeld(ctrl: _name, hinweis: l.name_prompt_hint, fertig: _fertig),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Ein Gesicht zur Wahl, gerahmt, wenn es gewählt ist.
class Gesichtskachel extends StatelessWidget {
  const Gesichtskachel({super.key, required this.look, required this.name, required this.breite, required this.gewaehlt, required this.onTap});

  final LookDef look;
  final String name;
  final double breite;
  final bool gewaehlt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return Semantics(
      button: true,
      selected: gewaehlt,
      label: name,
      excludeSemantics: true,
      child: Material(
        color: gewaehlt ? f.signal : f.flaeche.withValues(alpha: 0.86),
        child: InkWell(
          onTap: onTap,
          child: Container(
            width: breite,
            height: breite * 1.08,
            decoration: BoxDecoration(
              border: Border.all(color: gewaehlt ? f.papier : f.linie, width: gewaehlt ? 3 : 1),
            ),
            clipBehavior: Clip.hardEdge,
            child: OverflowBox(
              alignment: Alignment.bottomCenter,
              maxWidth: breite * 1.1,
              maxHeight: breite * 1.1,
              child: Portrait(look: look, size: breite * 1.04, background: false, stimmung: PortraitStimmung.freundlich),
            ),
          ),
        ),
      ),
    );
  }
}

/// Das Feld für den eigenen Namen, eine Zeile in großer Schrift.
class NamensFeld extends StatelessWidget {
  const NamensFeld({super.key, required this.ctrl, required this.hinweis, required this.fertig, this.autofokus = false});

  final TextEditingController ctrl;
  final String hinweis;
  final VoidCallback fertig;
  final bool autofokus;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final stil = MSchrift.von(context).text.copyWith(fontSize: 24, height: 1.3, color: f.papier);
    UnderlineInputBorder linie(Color farbe, double breite) => UnderlineInputBorder(
      borderRadius: BorderRadius.zero,
      borderSide: BorderSide(color: farbe, width: breite),
    );
    return Semantics(
      label: hinweis,
      child: TextField(
        controller: ctrl,
        autofocus: autofokus,
        maxLength: _laenge,
        textCapitalization: TextCapitalization.words,
        textInputAction: TextInputAction.done,
        style: stil,
        cursorColor: f.akzent,
        decoration: InputDecoration(
          hintText: hinweis,
          hintStyle: stil.copyWith(color: f.papierLeise.withValues(alpha: 0.6)),
          counterText: '',
          filled: true,
          fillColor: f.flaeche.withValues(alpha: 0.8),
          contentPadding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          border: linie(f.linieStark, 2),
          enabledBorder: linie(f.linieStark, 2),
          focusedBorder: linie(f.akzent, 3),
        ),
        onSubmitted: (_) => fertig(),
      ),
    );
  }
}
