import 'package:flutter/material.dart';
import 'package:mordakte_core/runden.dart';

import '../../stil/mappe/abend1_bausteine.dart';
import '../../l10n/sprache.dart';
import '../../stil/stil.dart';
import '../../ui/widgets/portrait.dart';
import '../aussage_stimme.dart';
import '../ersthinweis.dart';
import '../erzaehler_szene.dart';
import '../gespraechsbuehne.dart';
import '../party_stil.dart';
import '../schon_gesagt.dart';
import '../sitzung.dart';
import '../umhoeren/seite.dart';

/// Der Mensch bleibt Detektiv: eine öffentliche Aussage nach der anderen,
/// ohne Rollenwechsel, Gesprächsuhr oder Zugriff auf ein fremdes Dossier.
///
/// Die Runde beginnt mit der Titelkarte und dem Erzähler. Danach stehen je
/// Gespräch zwei Leute groß im Bild; was sie sagen, läuft als Untertitel.
/// Gespräche, in denen niemand etwas zur Nacht sagt, stehen am Ende zur Wahl:
/// Wer mag, hört hinein.
///
/// Im Spiel läuft man dafür selbst durchs Haus ([Umhoeren]); die Seiten hier bekommt, wer lieber liest.
class SoloGespraecheBildschirm extends StatefulWidget {
  const SoloGespraecheBildschirm({super.key, required this.sitzung});
  final PartySitzung sitzung;

  @override
  State<SoloGespraecheBildschirm> createState() => _SoloGespraecheBildschirmState();
}

class _SoloGespraecheBildschirmState extends State<SoloGespraecheBildschirm> {
  /// Das Gespräch, das gerade läuft. Ein fortgesetzter Abend beginnt beim ersten ungehörten.
  late int _nummer = _ersteUngehoerte();

  /// Steht noch der Erzähler zum Beginn der Runde da?
  late bool _beginn = _nummer == 0 && s.erzaehler.any(s.hatText);

  PartySitzung get s => widget.sitzung;

  /// Das offene Gespräch am Rande.
  String? _amRande;

  int _ersteUngehoerte() {
    final liste = s.soloPflicht, gehoert = {for (final n in s.soloNotizen) n.id};
    final i = liste.indexWhere((g) => !gehoert.contains(g.id));
    return i < 0 ? liste.length : i;
  }

  /// Gespräche, die schon unten im Haus gehört sind: Die Seiten überspringen sie.
  Set<String> _ausDemHaus = const {};

  void _lies() => setState(() {
        Umhoeren.lieberLesen = true;
        _ausDemHaus = {for (final n in s.soloNotizen) n.id};
        _nummer = _ersteUngehoerte();
      });

  String get _runde => s.ui('ui.allgemein.runde', {'nr': '${s.runde}'});

  Widget _zurKarte() => PartyKnopf(text: s.ui('ui.runde.weiter'), onPressed: s.weiter);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: s,
        builder: (context, _) {
          final liste = s.soloPflicht, amRande = s.soloAmRande;
          if (_beginn) return _erzaehler(context);
          if (!Umhoeren.lieberLesen && Umhoeren.moeglich(context, s)) return Umhoeren(sitzung: s, onNacheinander: _lies);
          if (_nummer < liste.length) return _gespraech(liste);
          final offen = amRande.where((g) => g.id == _amRande).firstOrNull;
          if (offen != null) return _randgespraech(offen);
          return amRande.isEmpty ? _schluss() : _wahl(amRande);
        },
      );

  Widget _erzaehler(BuildContext context) => ErzaehlerSzene(
        sitzung: s,
        kennungen: s.erzaehler,
        kulisse: 1 + s.runde,
        figuren: (context, nr) => nr == 0 ? rundenTitel(context, s) : null,
        hinweis: const ErstHinweis(Ersthinweis.zuhoeren, solo: true, rand: EdgeInsets.only(bottom: 16)),
        onEnde: _beginne,
        danach: [
          if (Umhoeren.lieberLesen && Umhoeren.moeglich(context, s))
            PartyKnopf(
              key: const ValueKey('solo-umhoeren'),
              text: oberflaeche.umhoeren_selbst,
              haupt: false,
              onPressed: () {
                Umhoeren.lieberLesen = false;
                _beginne();
              },
            ),
          PartyKnopf(key: const ValueKey('solo-beginnen'), text: oberflaeche.einstimmung_weiter, icon: Icons.arrow_forward_rounded, onPressed: _beginne),
        ],
      );

  void _beginne() => setState(() => _beginn = false);

  Widget _gespraech(List<BotGespraech> liste) {
    final g = liste[_nummer];
    void gehoert() {
      s.soloGespraechGelesen(g.id);
      setState(() {
        do {
          _nummer++;
        } while (_nummer < liste.length && _ausDemHaus.contains(liste[_nummer].id));
      });
    }

    return GespraechsAnsicht(
      sitzung: s,
      gespraech: g,
      marke: '$_runde  ·  ${s.ui('ui.solo.fortschritt', {'nr': '${_nummer + 1}', 'gesamt': '${liste.length}'})}',
      onTippen: gehoert,
      aktionen: [
        if (_nummer > 0) PartyKnopf(text: s.ui('ui.solo.vorheriges'), haupt: false, onPressed: () => setState(() => _nummer--)),
        if (s.zweifelhaft(g)) ZweifelKnopf(sitzung: s, gespraech: g),
        PartyKnopf(text: s.ui(_nummer + 1 < liste.length ? 'ui.solo.gehoert' : 'ui.allgemein.weiter'), onPressed: gehoert),
      ],
    );
  }

  Widget _randgespraech(BotGespraech g) => GespraechsAnsicht(
        sitzung: s,
        gespraech: g,
        marke: '$_runde  ·  ${oberflaeche.solo_am_rande}',
        aktionen: [
          PartyKnopf(text: s.ui('ui.allgemein.zurueck'), haupt: false, icon: Icons.arrow_back_rounded, onPressed: () => setState(() => _amRande = null)),
          if (s.kannWeiter) _zurKarte(),
        ],
      );

  Widget _schluss() => PartySzene(
        kulisse: 1 + s.runde,
        marke: _runde,
        titel: s.ui('ui.solo.gespraeche'),
        aktionen: [if (s.kannWeiter) _zurKarte()],
        text: Text(s.ui('ui.solo.fertig'), style: MRohSchrift.erzaehler.copyWith(fontSize: 25)),
      );

  /// Genug gehört: Die Gespräche am Rande stehen als Leute zur Wahl.
  Widget _wahl(List<BotGespraech> amRande) => MKulisse(
        bild: 1 + s.runde,
        offen: 0.55,
        child: PartyRahmen(
          marke: _runde,
          titel: oberflaeche.solo_am_rande,
          untertitel: '${oberflaeche.solo_genug_gehoert} ${oberflaeche.solo_am_rande_hinweis(amRande.length)}',
          aktionen: [if (s.kannWeiter) _zurKarte()],
          child: MSpalten(
            abstand: MMass.s12,
            kinder: [
              for (final g in amRande)
                Padding(
                  key: ValueKey('rand-${g.id}'),
                  padding: const EdgeInsets.only(bottom: MMass.s12),
                  child: PersonenZeile(
                    look: s.figurAussehen(g.rolle),
                    farbe: s.figurFarbe(g.rolle),
                    name: oberflaeche.solo_am_rande_wer(s.figurName(g.rolle), s.personAmTisch(g.anrede)),
                    dazu: g.thema,
                    erledigt: s.soloNotizen.any((n) => n.id == g.id),
                    onTap: () {
                      s.soloGespraechGelesen(g.id);
                      setState(() => _amRande = g.id);
                    },
                  ),
                ),
            ],
          ),
        ),
      );
}

/// „Das glaube ich nicht“ unter einer Aussage zur Nacht, und zurück.
class ZweifelKnopf extends StatelessWidget {
  const ZweifelKnopf({super.key, required this.sitzung, required this.gespraech});

  final PartySitzung sitzung;
  final BotGespraech gespraech;

  @override
  Widget build(BuildContext context) {
    final s = sitzung, g = gespraech;
    return PartyKnopf(
      key: const ValueKey('solo-zweifeln'),
      text: s.zweifelt(g.id) ? oberflaeche.solo_glauben : oberflaeche.solo_zweifeln,
      haupt: false,
      icon: s.zweifelt(g.id) ? Icons.undo_rounded : Icons.psychology_alt_rounded,
      onPressed: () => s.zweifeln(g.id, an: !s.zweifelt(g.id)),
    );
  }
}

/// Eine öffentliche Aussage als Szene: wer spricht, wer zuhört, worum es geht, was gesagt wird.
class GespraechsAnsicht extends StatefulWidget {
  const GespraechsAnsicht({super.key, required this.sitzung, required this.gespraech, required this.marke, required this.aktionen, this.onTippen, this.ueberKarte = false});

  final PartySitzung sitzung;
  final BotGespraech gespraech;
  final String marke;

  /// Dahinter ist schon das Haus zu sehen, in dem die beiden stehen.
  final bool ueberKarte;
  final List<Widget> aktionen;
  final VoidCallback? onTippen;

  @override
  State<GespraechsAnsicht> createState() => _GespraechsAnsichtState();
}

class _GespraechsAnsichtState extends State<GespraechsAnsicht> {
  bool _spricht = false;

  @override
  Widget build(BuildContext context) {
    final s = widget.sitzung, g = widget.gespraech;
    final merken = [for (final z in g.preisgaben) if (!schonGesagt(g.text, z.text)) z.text];
    return PartySzene(
      kulisse: 1 + (s.runde + g.id.hashCode) % 4,
      offen: 0.8,
      durchsichtig: widget.ueberKarte,
      marke: widget.marke,
      titel: g.thema,
      onTippen: widget.onTippen,
      aktionen: widget.aktionen,
      figuren: Gespraechsbuehne(
        sprecher: s.figurAussehen(g.rolle),
        farbe: s.figurFarbe(g.rolle),
        partner: s.kanon.figur(g.anrede) == null ? null : s.figurAussehen(g.anrede),
        partnerFarbe: s.kanon.figur(g.anrede) == null ? null : s.figurFarbe(g.anrede),
        // Wer nicht geglaubt wird, zieht dasselbe Gesicht, ob es stimmt oder nicht.
        stimmung: s.zweifelt(g.id) ? PortraitStimmung.aergerlich : stimmungZu(g.text),
        spricht: _spricht,
        stempel: s.zweifelt(g.id) ? oberflaeche.solo_zweifel_stempel : null,
      ),
      text: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Bauchbinde(
              name: s.figurName(g.rolle),
              farbe: s.figurFarbe(g.rolle),
              dazu: [
                if (s.figurTitel(g.rolle) case final titel when titel.isNotEmpty) titel,
                s.ui('ui.rollen.gespraech_mit', {'name': s.personAmTisch(g.anrede)}),
              ].join(' · '),
            ),
          ),
          const SizedBox(height: MMass.s12),
          Gesprochenes(
            key: ValueKey(g.id),
            sitzung: s,
            kennung: g.id,
            text: g.text,
            onSpricht: (an) {
              if (mounted && an != _spricht) setState(() => _spricht = an);
            },
          ),
          if (merken.isNotEmpty) ...[
            const SizedBox(height: MMass.s8),
            Text(oberflaeche.solo_notiert.toUpperCase(), style: context.schrift.marke),
            for (final m in merken) Merksatz(m),
          ],
        ],
      ),
    );
  }
}

/// Eine öffentliche Aussage zum Nachlesen im Notizbuch: wer mit wem, worüber und was. Darunter
/// steht, was davon zählt: Das ist die knappe Fassung ohne Gegenfrage, mit der auch die
/// Ermittlung rechnet.
class BotSprechblase extends StatelessWidget {
  const BotSprechblase({super.key, required this.sitzung, required this.gespraech});
  final PartySitzung sitzung;
  final BotGespraech gespraech;

  @override
  Widget build(BuildContext context) {
    final s = sitzung;
    final g = gespraech;
    final farbe = s.figurFarbe(g.rolle);
    final foto = MPortrait(look: s.figurAussehen(g.rolle), groesse: 64, akzent: farbe);
    final namen = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        MGanzeWorte(s.figurName(g.rolle), stil: MPapierSchrift.ueberschrift.copyWith(fontSize: 20)),
        const SizedBox(height: 2),
        MGanzeWorte(s.ui('ui.rollen.gespraech_mit', {'name': s.personAmTisch(g.anrede)}), stil: MPapierSchrift.leise),
      ],
    );
    final hoeren = AussageStimme(sitzung: s, kennung: g.id, text: g.text);
    return MBlatt(
      key: ValueKey(g.id),
      randFarbe: farbe,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          LayoutBuilder(
            // Schmal oder mit großer Schrift steht das Bild über dem Namen.
            builder: (context, box) => schmalFuerSchrift(context, box.maxWidth)
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [foto, hoeren]), const SizedBox(height: 10), namen],
                  )
                : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [foto, const SizedBox(width: 14), Expanded(child: namen), hoeren]),
          ),
          const SizedBox(height: 12),
          MGanzeWorte(g.thema.toUpperCase(), stil: MPapierSchrift.marke),
          const SizedBox(height: 4),
          MGanzeWorte(g.text, stil: MPapierSchrift.kursiv),
          for (final z in g.preisgaben)
            if (!schonGesagt(g.text, z.text)) Merksatz(z.text),
          if (s.zweifelhaft(g)) ...[
            const SizedBox(height: 4),
            MSchalterZeile(
              key: ValueKey('zweifel-${g.id}'),
              text: oberflaeche.solo_zweifeln,
              semantik: '${s.figurName(g.rolle)}, ${g.thema}: ${oberflaeche.solo_zweifeln}',
              wert: s.zweifelt(g.id),
              onChanged: (an) => s.zweifeln(g.id, an: an),
            ),
          ],
        ],
      ),
    );
  }
}
