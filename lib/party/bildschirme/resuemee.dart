import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart';

import '../../l10n/sprache.dart';
import '../../stil/stil.dart';
import '../ersthinweis.dart';
import '../erzaehler_ausgabe.dart';
import '../erzaehler_szene.dart';
import '../gespraechsbuehne.dart';
import '../party_stil.dart';
import '../pinnwand.dart';
import '../sitzung.dart';
import 'einfluss_teile.dart' show EinflussResuemee;
import 'ermittlungsbogen.dart';
import 'erzaehlerpult.dart' show ErzaehlerpultZudecken;

/// Bonus-Hinweis (Phase bonus) und Zwischenresümee (Phase resuemee), Master 7.6
/// Schritt 5 und 7.12. Der Hinweis zeigt nie, ob er stimmt (E-024), und das
/// Resümee nennt keine Stimmen.
///
/// Im Bonus steht die ganze Runde im Dunkeln, während der Erzähler flüstert. Im
/// Resümee stehen die vier Verdächtigen vorn; wer nach dem vorgelesenen Stand
/// heraus ist, tritt ins Dunkel. Von dort geht es zur Fallwand ([Pinnwand]).
class ResuemeeBildschirm extends StatefulWidget {
  const ResuemeeBildschirm({super.key, required this.sitzung});

  final PartySitzung sitzung;

  @override
  State<ResuemeeBildschirm> createState() => _ResuemeeBildschirmState();
}

class _ResuemeeBildschirmState extends State<ResuemeeBildschirm> {
  bool _wand = false;

  PartySitzung get s => widget.sitzung;

  @override
  Widget build(BuildContext context) {
    if (s.phase == PartyPhase.bonus) return _bonus(context);
    final inhalt = PinnwandInhalt.ausSitzung(s);
    return _wand && inhalt.zettel.isNotEmpty ? _fallwand(inhalt) : _resuemee(context, inhalt);
  }

  /// Rahmen und Hinweis aus dem Erzähler, ohne Angabe der Qualität.
  Widget _bonus(BuildContext context) => ErzaehlerSzene(
        sitzung: s,
        kennungen: s.erzaehler,
        kulisse: 3,
        marke: _runde,
        titel: s.solo ? oberflaeche.solo_fluestern : s.ui('ui.resuemee.bonus_titel'),
        figuren: (context, nr) => Personenreihe(leute: [for (final r in s.besetzt) (look: s.figurAussehen(r), farbe: s.figurFarbe(r), hell: false)]),
        danach: [PartyKnopf(text: s.ui('ui.allgemein.weiter'), onPressed: s.kannWeiter ? s.weiter : null)],
      );

  /// Drei Fächer in fester Reihenfolge: Gruppenergebnis, Stand, Lage. Ein
  /// Erzählerfeld liest alle drei nacheinander vor; die Spalten zeigen sie. Ein
  /// leeres Fach fehlt: Mit „Dein Moment“ gibt es kein Gruppenergebnis, wenn
  /// niemand flüsterte (Finale §3.8).
  Widget _resuemee(BuildContext context, PinnwandInhalt inhalt) {
    final rest = _bausteinVon('resuemee.rest.');
    final faecher = [
      ('ui.resuemee.fach_gruppe', _bausteinVon('resuemee.gruppe.')),
      ('ui.resuemee.fach_rest', rest),
      ('ui.resuemee.fach_lage', _bausteinVon('resuemee.lage.')),
    ].where((f) => f.$2.isNotEmpty || s.kombinieren && f.$1 == 'ui.resuemee.fach_rest').toList();
    // „Dein Moment“ (Finale „Änderungen“ 7): Kommen wartende Funde jetzt dazu, steht `einfluss.wieder` vorn.
    final wieder = [for (final k in s.erzaehler) if (k == 'einfluss.wieder') k];
    final kennungen = [...wieder, for (final (_, k) in faecher) ...k];
    // Den Stand sieht nur, wer den Text sieht; wer selbst kombiniert, bekommt keinen.
    final stand = s.kombinieren || !erzaehltextOffen(s) ? null : _nochVerdaechtig(rest.firstOrNull);
    return PartySzene(
      kulisse: 2,
      marke: _runde,
      titel: s.ui('ui.resuemee.titel'),
      textBreite: 1000,
      figuren: Personenreihe(leute: [
        for (final p in s.kernverdaechtige) (look: s.figurAussehen(p), farbe: s.figurFarbe(p), hell: stand == null || stand.contains(p)),
      ]),
      aktionen: [
        PartyKnopf(text: _weiterText, onPressed: s.kannWeiter ? s.weiter : null),
        if (inhalt.zettel.isNotEmpty) PartyKnopf(key: const ValueKey('zur-fallwand'), text: oberflaeche.fallwand, icon: Icons.hub_rounded, haupt: false, onPressed: () => setState(() => _wand = true)),
        if (s.detektivAmGeraet) ErmittlungsbogenKnopf(sitzung: s, art: MKnopfArt.zweit),
      ],
      text: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Der Hinweis erklärt die Liste der Verdächtigen; wer selbst kombiniert, bekommt keine.
          if (!s.kombinieren) ErstHinweis(Ersthinweis.resuemee, solo: s.solo, rand: const EdgeInsets.only(bottom: MMass.s16)),
          // „Gelesen, zudecken“ gehört unter den Bericht, nicht über ihn.
          ErzaehlerFeld(sitzung: s, kennungen: kennungen, film: true, verborgen: kennungen.toSet(), zudecken: false),
          // Der Bericht ist Erzähltext: Ihn sieht nur, wer vorliest (Vorleser-Sitz, M3).
          if (erzaehltextOffen(s)) ...[
            for (final k in wieder) Padding(padding: const EdgeInsets.only(bottom: MMass.s12), child: Text(s.text(k), style: _stil(context))),
            _faecher(context, faecher),
          ],
          if (s.erzaehlerAmPult && erzaehltextOffen(s)) ...[const SizedBox(height: 12), ErzaehlerpultZudecken(sitzung: s)],
          // „Dein Moment“ (Finale §3.8): Leisten, Ereignisse und nachgereichte Funde für alle.
          if (s.einfluss) ...[const SizedBox(height: MMass.s16), EinflussResuemee(sitzung: s)],
        ],
      ),
    );
  }

  Widget _fallwand(PinnwandInhalt inhalt) => MFokusFang(
        onZurueck: () => setState(() => _wand = false),
        child: PartyRahmen(
          weit: true,
          marke: _runde,
          titel: oberflaeche.fallwand_titel,
          aktionen: [
            PartyKnopf(text: _weiterText, onPressed: s.kannWeiter ? s.weiter : null),
            PartyKnopf(key: const ValueKey('wand-zurueck'), text: oberflaeche.wand_zurueck, icon: Icons.arrow_back_rounded, haupt: false, onPressed: () => setState(() => _wand = false)),
          ],
          child: Pinnwand(inhalt: inhalt),
        ),
      );

  /// Am PC stehen die Fächer nebeneinander wie drei Untertitel.
  Widget _faecher(BuildContext context, List<(String, List<String>)> faecher) {
    final teile = [
      for (final (titel, bausteine) in faecher)
        if (s.kombinieren && titel == 'ui.resuemee.fach_rest')
          // Wer selbst kombiniert, liest hier statt der Restverdächtigen, wie es weitergeht.
          KeyedSubtree(key: const ValueKey('resuemee-selbst'), child: _fach(context, titel, [oberflaeche.resuemee_selbst(s.solo ? 'ja' : 'nein')]))
        else
          _fach(context, titel, [for (final k in bausteine) if (s.hatText(k)) s.text(k)]),
    ];
    return MRahmen.doppelseite(context) && MediaQuery.textScalerOf(context).scale(1) < 1.5
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [for (final (i, t) in teile.indexed) ...[if (i > 0) const SizedBox(width: MMass.s32), Expanded(child: t)]],
          )
        : Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: teile);
  }

  /// Ein Fach: sein Name, darunter genau ein Baustein. Der Name nennt nur das Fach, nie eine Wertung.
  Widget _fach(BuildContext context, String titel, List<String> texte) => Padding(
        padding: const EdgeInsets.only(bottom: MMass.s12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(s.ui(titel), style: context.schrift.marke),
            const SizedBox(height: 4),
            for (final t in texte) MGanzeWorte(t, stil: _stil(context), minimum: 14),
          ],
        ),
      );

  static TextStyle _stil(BuildContext context) =>
      MRohSchrift.erzaehler.copyWith(fontSize: MRahmen.doppelseite(context) ? 21 : 17, height: 1.4, shadows: const [Shadow(color: Color(0xCC000000), blurRadius: 10)]);

  /// Wer nach dem vorgelesenen Stand noch in Frage kommt (`resuemee.rest.<a>_<b>`). `null`: alle.
  Set<String>? _nochVerdaechtig(String? kennung) {
    if (kennung == null) return null;
    final ende = '_${kennung.substring('resuemee.rest.'.length)}_';
    final noch = {for (final p in s.kernverdaechtige) if (ende.contains('_${p}_')) p};
    return noch.isEmpty ? null : noch;
  }

  /// Der Baustein mit diesem Präfix. Die Reihenfolge der Erzählerbausteine ist egal.
  List<String> _bausteinVon(String praefix) => [
        for (final k in s.erzaehler)
          if (k.startsWith(praefix)) k,
      ].take(1).toList();

  String get _runde => s.ui('ui.allgemein.runde', {'nr': '${s.runde}'});

  /// Nach der letzten Runde folgt die Anklage.
  String get _weiterText => s.runde == _letzteRunde ? s.ui('ui.resuemee.zur_anklage') : s.ui('ui.resuemee.naechste_runde');

  int get _letzteRunde => (s.kanon.fall['runden'] as List).length;
}
