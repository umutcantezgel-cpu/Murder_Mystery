import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../alibi/auftritt.dart' show Kopf, Platz;
import '../../alibi/gemeinsam/am_tisch.dart';
import '../../alibi/gemeinsam/leiste.dart';
import '../../alibi/teile.dart' show Tischseite;
import '../../alibi/zeichen.dart' show stiftfarben;
import '../../app/router.dart';
import '../../app/wartebild.dart';
import '../../augenzeuge/tischrunde.dart' show Schritte;
import '../../ermittlung/gemeinsam/runde.dart';
import '../../ermittlung/gemeinsam/teile.dart';
import '../../geraet/schwerkraft.dart';
import '../../kabinett/siegerehrung.dart';
import '../../klang/klang.dart';
import '../../l10n/lookup.dart';
import '../../l10n/sprache.dart';
import '../../puppenhaus/tage.dart' show Nachtkalender;
import '../../stammrunde/melden.dart' show spitze;
import '../../stammrunde/stand.dart' show Glanz;
import '../../stil/stil.dart';
import '../runde.dart';
import '../spiel.dart' show Gesuchtspiel;
import '../teile.dart';
import '../vorrat.dart';
import 'buehne.dart';
import 'gross.dart';
import 'tisch.dart';

/// „Gesucht!“ mit einem Gerät für jeden (Route `/gesucht/runde`). Ohne Runde geht es dorthin, wo man sich trifft.
class FahndungsrundeSeite extends StatefulWidget {
  const FahndungsrundeSeite({super.key, this.vorrat});

  /// Nur für Tests und Bilder.
  final Gesuchtvorrat? vorrat;

  @override
  State<FahndungsrundeSeite> createState() => _FahndungsrundeSeiteState();
}

class _FahndungsrundeSeiteState extends State<FahndungsrundeSeite> with FolgtRunde {
  @override
  String get rundenId => RundenKapitel.gesucht;

  @override
  Widget build(BuildContext context) {
    if (runde case final r?) return AkteThema(akte: 'gesucht', child: FahndungsrundeTisch(key: ValueKey(lauf), runde: r, vorrat: widget.vorrat));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && runde == null) context.go(Routes.gesuchtTreffen);
    });
    return Scaffold(backgroundColor: MFarben.von(context).grund);
  }
}

class FahndungsrundeTisch extends StatefulWidget {
  const FahndungsrundeTisch({super.key, required this.runde, this.vorrat, this.neben});
  final Ermittlungsrunde runde;
  final Nebentisch? neben;
  final Gesuchtvorrat? vorrat;

  @override
  State<FahndungsrundeTisch> createState() => FahndungsrundeTischState();
}

class FahndungsrundeTischState extends State<FahndungsrundeTisch> with Inhaltholer<FahndungsrundeTisch>, AmTisch<FahndungsrundeTisch, Fahndungstisch> {
  @override
  Ermittlungsrunde get runde => widget.runde;
  @override
  Nebentisch? get neben => widget.neben;
  @override
  String get spielId => RundenKapitel.gesucht;
  @override
  Fahndungstisch neuerTisch() => Fahndungstisch(Fahndungstisch.fassungVon(_v!), imProgramm: neben != null);
  @override
  List<Tischruf> zurufe(L l) => [
    (id: 'gut', text: l.alibi_ruf_gut),
    (id: 'was', text: l.alibi_ruf_was),
    (id: 'nie', text: l.alibi_ruf_nie),
    (id: 'aha', text: l.alibi_ruf_aha),
    (id: 'schnell', text: l.alibi_ruf_schnell),
  ];

  @override
  Duration get geduldsfaden => tisch.phase == Fahndungsphase.raten ? Duration(seconds: tisch.sekunden + 12) : super.geduldsfaden;

  Gesuchtvorrat? _v;
  bool _stelltAuf = false, _mitVorschriften = true;
  int _durchgaenge = 1, _sekunden = 45;

  @override
  void initState() {
    super.initState();
    if (widget.vorrat case final v?) {
      _v = v;
      setzDich();
    } else {
      hole(() async {
        final v = await Gesuchtvorrat.laden(sprache.value);
        if (!mounted) return;
        setState(() => _v = v);
        setzDich();
      });
    }
  }

  @override
  Object? stelle() => (tisch.phase, tisch.zug);

  @override
  void geaendert(Object? vorher) {
    if (vorher == stelle()) return;
    final t = tisch, klang = Klang.instanz;
    switch (t.phase) {
      case Fahndungsphase.fach:
        _stelltAuf = false;
        klang.spiele('zettel', laut: 0.7);
      case Fahndungsphase.raten:
        klang.spiele('schublade', laut: 0.6);
      case Fahndungsphase.stern:
        final f = _v!.faecher[t.fach], nr = [for (final x in t.treffer) x.nr];
        WidgetsBinding.instance.addPostFrameCallback((_) => meta.gesucht.merkeGesehen(f, nr));
        klang.spiele('glocke', laut: 0.5);
      case Fahndungsphase.ende:
        klang.spiele('bunt_tusch', laut: 0.8);
        if (neben != null) return;
        meta.gesucht.merkeEnde(Nachtkalender.schreibe(Nachtkalender.heute));
        final rang = t.rangfolge;
        insBuch(
          [for (final m in rang) (m.id, m.name)],
          sieger: spitze(rang, (m) => m.punkte),
          glanz: {Glanz.zunge: spitze(rang, (m) => m.sterne), Glanz.auge: spitze(rang, (m) => m.erraten)},
        );
    }
  }

  @override
  void neuerSchritt() {}

  void los() => ziehFrei([
    'los',
    math.Random().nextInt(1 << 30),
    _durchgaenge,
    _sekunden,
    _mitVorschriften ? 1 : 0,
    0,
    Fahndungstisch.packe([for (final f in _v!.faecher) meta.gesucht.gesehen(f.id)]),
    Fahndungstisch.fassungVon(_v!),
  ]);

  Gesuchtvorrat get vorrat => _v!;
  String get marke => _marke;
  Platz _platz(Fahnder m) => (look: lookVon(m.id), name: m.name);
  bool get _ichRate => tisch.platz(meineId) == tisch.raet;
  String get _marke => neben?.marke ?? L.of(context).fahnd_zug(tisch.zug + 1, tisch.zuegeGanz);

  /// Die eigene Vorschrift, sofern in diesem Fach geredet wird.
  String? _vorschrift(int? platz, {Fach? fach}) => switch (tisch.vorschriften[platz]) {
    final n? when fach == null || fach.art == Fachart.erklaeren => _v!.vorschriften[n],
    _ => null,
  };

  // --- Seiten ----------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    if (_v == null) return MZurueck(onZurueck: raus, child: wartebild(raus));
    if (runde.buehne) return MZurueck(onZurueck: raus, child: Gesuchtsaal(this));
    return MZurueck(onZurueck: raus, child: mitZuruf(context, tisch.leute.isEmpty || _stelltAuf ? _aufstellung(context) : _inhalt(context)));
  }

  Widget _inhalt(BuildContext context) {
    final l = L.of(context), t = tisch;
    if (t.andereFassung) return meldung(context, titel: l.gesucht_titel, text: l.alibi_fassung, zeichen: Icons.system_update_rounded);
    if (t.ruht) return meldung(context, titel: l.alibi_ruht, text: l.fahnd_ruht_text, zeichen: Icons.event_seat_rounded);
    return switch (t.phase) {
      Fahndungsphase.fach => _ichRate ? _waehlt(context) : _bereitet(context),
      Fahndungsphase.raten => t.einGeraet ? _anDerStirn(context) : _raet(context),
      Fahndungsphase.stern => _stern(context),
      Fahndungsphase.ende => _ende(context),
    };
  }

  Widget _seite(BuildContext context, {Key? key, String? marke, required String titel, String? text, required List<Widget> knoepfe, required Widget child}) {
    final l = L.of(context), t = tisch, ich = t.platz(meineId);
    return Tischseite(
      key: key,
      marke: marke ?? _marke,
      titel: titel,
      text: text,
      onZu: raus,
      kopf: tischkopf(
        context,
        Tischleiste(
          leute: [for (final m in t.leute) _platz(m)],
          da: [for (final m in t.leute) t.sitzt(m.id)],
          dran: t.laeuft ? {t.raet} : const {},
          fertig: const {},
          blase: leistenruf(context),
          rufe: runde.einGeraet ? const [] : zurufe(l),
          onRuf: rufe,
        ),
      ),
      knoepfe: [
        if (ungeduldig && t.laeuft && ich != null && ich != t.raet) MKnopf(key: const ValueKey('fahnd-ohne'), text: l.gemeinsam_ohne, art: MKnopfArt.leise, icon: Icons.skip_next_rounded, onPressed: () => zieh('ohne')),
        ...knoepfe,
      ],
      child: child,
    );
  }

  TextStyle _ueber(BuildContext context) => MSchrift.von(context).ueberschrift.copyWith(fontSize: MRahmen.doppelseite(context) ? 28 : 23, height: 1.15);
  TextStyle _text(BuildContext context) => MSchrift.von(context).text.copyWith(fontSize: MRahmen.doppelseite(context) ? 20 : 17, height: 1.3);

  Widget _aufstellung(BuildContext context) {
    final l = L.of(context), breit = MRahmen.doppelseite(context), fehlt = tisch.sitze.length < Fahndungstisch.mindestens, text = _text(context);
    return Tischseite(
      key: const ValueKey('fahnd-tisch'),
      marke: '${l.gemeinsam_code} ${runde.codeSchoen}',
      titel: l.gesucht_titel,
      text: fuehrt ? l.fahnd_unter : l.alibi_stellt_auf(wirt),
      onZu: raus,
      kopf: tischkopf(context),
      knoepfe: [if (fuehrt) MKnopf(key: const ValueKey('fahnd-los'), text: l.fahnd_hin, icon: Icons.campaign_rounded, gross: true, onPressed: fehlt ? null : los)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [for (final (i, (id, name)) in tisch.sitze.indexed) Kopf((look: lookVon(id), name: name), stiftfarben[i % stiftfarben.length], groesse: breit ? 118 : 74)],
          ),
          const SizedBox(height: MMass.s12),
          if (fehlt) Text(l.gemeinsam_ab_zwei, style: text.copyWith(fontWeight: FontWeight.w700, color: MFarben.von(context).akzentHell)),
          const SizedBox(height: MMass.s20),
          Schritte([l.fahnd_1, l.fahnd_2, l.fahnd_3]),
          const SizedBox(height: MMass.s8),
          Text(l.fahnd_punkte, style: text),
          if (fuehrt) ...[
            const SizedBox(height: MMass.s20),
            Zusatzzettel(key: const ValueKey('fahnd-vorschriften'), titel: l.fahnd_schalter, text: l.fahnd_schalter_text, an: _mitVorschriften, onTap: () => setState(() => _mitVorschriften = !_mitVorschriften)),
            const SizedBox(height: MMass.s16),
            Reglerreihe(titel: l.gesucht_zeit, kennung: 'zeit', werte: Gesuchtspiel.zeiten, jetzt: _sekunden, wort: l.geruecht_sekunden, onWahl: (n) => setState(() => _sekunden = n)),
            const SizedBox(height: MMass.s16),
            Reglerreihe(titel: l.gesucht_runden, kennung: 'runden', werte: Gesuchtspiel.runden, jetzt: _durchgaenge, wort: (n) => '$n', onWahl: (n) => setState(() => _durchgaenge = n)),
          ],
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  String? _sternzeile(L l) => switch (tisch.letzterStern) {
    null => null,
    final p when tisch.leute[p].id == meineId && !runde.einGeraet => l.fahnd_stern_dir,
    final p => l.fahnd_stern_ging(tisch.leute[p].name),
  };

  /// Auf dem Weg zum nächsten Wort steht hier noch einmal, wer eben gelobt wurde.
  Widget _lob(BuildContext context) => switch (_sternzeile(L.of(context))) {
    final z? => Padding(
      padding: const EdgeInsets.only(bottom: MMass.s16),
      child: Row(children: [const Icon(Icons.star_rounded, size: 30, color: Color(0xFFFFCF66)), const SizedBox(width: 8), Expanded(child: Text(z, style: _ueber(context)))]),
    ),
    null => const SizedBox.shrink(),
  };

  Widget _waehlt(BuildContext context) {
    final l = L.of(context), t = tisch;
    return _seite(
      context,
      key: ValueKey('fahnd-wahl-${t.schritt}'),
      titel: runde.einGeraet ? l.fahnd_raet(t.leute[t.raet].name) : l.fahnd_du_raetst,
      text: runde.einGeraet ? l.fahnd_stirn_text : l.fahnd_du_raetst_text,
      knoepfe: const [],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _lob(context),
          Schubladenreihe(
            breiteJe: 230,
            mindestens: 1,
            kinder: [
              for (final i in t.angebot)
                Schublade(
                  _v!.faecher[i],
                  key: ValueKey('fahnd-fach-$i'),
                  gross: true,
                  offen: true,
                  stand: artname(l, _v!.faecher[i].art),
                  onTap: () async {
                    // An der Stirn zählt das Nicken, und Safari fragt danach nur, wenn jemand gerade getippt hat.
                    if (runde.einGeraet) await Schwerkraft.erlauben();
                    if (mounted) zieh('fach', i);
                  },
                ),
            ],
          ),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  Widget _bereitet(BuildContext context) {
    final l = L.of(context), t = tisch, v = _vorschrift(t.platz(meineId)), breit = MRahmen.doppelseite(context), m = t.leute[t.raet];
    return _seite(
      context,
      key: ValueKey('fahnd-bereit-${t.schritt}'),
      titel: l.fahnd_raet(m.name),
      text: l.fahnd_raet_text,
      knoepfe: const [],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _lob(context),
          if (v != null) ConstrainedBox(constraints: const BoxConstraints(maxWidth: 640), child: Vorschriftzettel(v, gross: true)),
          const SizedBox(height: MMass.s24),
          Center(child: Fahndungsfoto(look: lookVon(m.id), name: m.name, farbe: stiftVon(m.id), breite: breit ? 210 : 150, dreh: 0.02)),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  Widget _raet(BuildContext context) {
    final t = tisch, f = _v!.faecher[t.fach], ich = t.platz(meineId), schritt = t.schritt;
    return Ratebuehne(
      key: ValueKey('fahnd-raten-$schritt'),
      marke: _marke,
      fach: f,
      begriff: t.begriff,
      treffer: t.treffer,
      raet: _ichRate,
      wer: t.leute[t.raet].name,
      vorschrift: _vorschrift(ich, fach: f),
      sekunden: t.sekunden,
      gesperrt: ich == null,
      leise: schautHoch,
      onWort: (k, gut) => zieh('wort', k, gut ? 1 : 0),
      onUm: () {
        if (ich != null && tisch.schritt == schritt) zieh('um');
      },
      onRaus: raus,
    );
  }

  Widget _anDerStirn(BuildContext context) {
    final t = tisch;
    return Stirnrunde(
      key: ValueKey('fahnd-stirn-${t.schritt}'),
      fach: _v!.faecher[t.fach],
      stapel: t.stapel,
      sekunden: t.sekunden,
      onFertig: (liste) => ziehFrei([
        'stirn',
        t.schritt,
        for (final x in liste) [x.nr, x.richtig ? 1 : 0],
      ]),
    );
  }

  Widget _stern(BuildContext context) {
    final l = L.of(context), t = tisch, f = _v!.faecher[t.fach], breit = MRahmen.doppelseite(context), darf = _ichRate || t.einGeraet, wer = t.leute[t.raet].name;
    void gib(int p) {
      Klang.instanz.spiele(p < 0 ? 'tippen' : 'erfolg', laut: 0.6);
      zieh('stern', p);
    }

    return _seite(
      context,
      key: ValueKey('fahnd-stern-${t.schritt}'),
      marke: '$wer: ${l.gesucht_treffer(t.richtige)}',
      titel: t.sternlos ? l.fahnd_woerter : (darf ? l.fahnd_stern : l.fahnd_stern_andere(wer)),
      text: t.sternlos || !darf ? null : (f.art == Fachart.erklaeren && t.vorschriften.isNotEmpty ? l.fahnd_stern_text : l.fahnd_stern_nur),
      knoepfe: [
        if (darf) MKnopf(key: const ValueKey('fahnd-kein-stern'), text: t.sternlos ? l.ermittlung_weiter : l.fahnd_niemand, art: t.sternlos ? MKnopfArt.haupt : MKnopfArt.zweit, icon: t.sternlos ? Icons.arrow_forward_rounded : null, onPressed: () => gib(-1)),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!t.sternlos)
            LayoutBuilder(
              builder: (context, box) {
                final spalten = math.max(breit ? 3 : 2, math.min(t.redner.length, breit ? 5 : 2)), b = math.min((box.maxWidth - 12 * (spalten - 1)) / spalten, breit ? 230.0 : 190.0);
                return Wrap(
                  spacing: 12,
                  runSpacing: 14,
                  children: [
                    for (final (n, i) in t.redner.indexed) SizedBox(width: b, child: _rednerkarte(context, i, b, _vorschrift(i, fach: f), n.isEven ? -0.012 : 0.014, darf ? () => gib(i) : null)),
                  ],
                );
              },
            ),
          const SizedBox(height: MMass.s20),
          if (!t.sternlos) Text(l.fahnd_woerter, style: _ueber(context)),
          const SizedBox(height: MMass.s8),
          Wortspur(woerter: [for (final x in t.treffer) (f.begriffe[x.nr], x.richtig)]),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  /// Ein Foto mit der Vorschrift darunter. Wer geraten hat, tippt es an.
  Widget _rednerkarte(BuildContext context, int i, double breite, String? vorschrift, double dreh, VoidCallback? onTap) {
    final m = tisch.leute[i], foto = Fahndungsfoto(look: lookVon(m.id), name: m.name, farbe: stiftVon(m.id), breite: breite, dreh: dreh, dazu: vorschrift);
    return Semantics(
      button: onTap != null,
      label: [m.name, ?vorschrift].join('. '),
      excludeSemantics: true,
      onTap: onTap,
      child: onTap == null ? foto : MTipp(key: ValueKey('fahnd-stern-an-$i'), onTap: onTap, child: foto),
    );
  }

  Widget _ende(BuildContext context) {
    final l = L.of(context), t = tisch, rang = t.rangfolge, f = MFarben.von(context), text = _text(context), ohren = spitze(rang, (m) => m.erraten), sterne = spitze(rang, (m) => m.sterne), gleichauf = rang.length > 1 && rang[0].punkte == rang[1].punkte;
    return _seite(
      context,
      key: const ValueKey('fahnd-ende'),
      marke: l.gesucht_titel,
      titel: gleichauf ? l.gesucht_ende : l.kab_turnier_sieg(rang.first.name),
      knoepfe: [
        if (fuehrt) ...[
          MKnopf(key: const ValueKey('fahnd-nochmal'), text: l.kab_turnier_revanche, icon: Icons.replay_rounded, onPressed: t.sitze.length < Fahndungstisch.mindestens ? null : los),
          MKnopf(text: l.alibi_andere_runden, art: MKnopfArt.leise, onPressed: () => setState(() => _stelltAuf = true)),
        ],
        MKnopf(key: const ValueKey('fahnd-raus'), text: l.gemeinsam_runde, art: MKnopfArt.leise, icon: Icons.groups_rounded, onPressed: raus),
      ],
      child: Column(
        children: [
          LayoutBuilder(builder: (context, box) => Treppchen(rang: [for (final m in rang.take(3)) (lookVon(m.id), m.name)], breite: math.min(box.maxWidth, 720))),
          const SizedBox(height: MMass.s20),
          for (final (i, m) in rang.indexed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 34, child: Text('${i + 1}.', style: text)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(m.name, style: text.copyWith(fontWeight: FontWeight.w700)),
                        for (final (wer, wofuer) in [(ohren, l.fahnd_ehre_ohr), (sterne, l.fahnd_ehre_stern)])
                          if (wer.contains(i)) Text(wofuer, style: text.copyWith(color: f.akzentHell, fontSize: text.fontSize! - 1.5)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(l.kab_turnier_punkte(m.punkte), style: text),
                ],
              ),
            ),
          pokalzeile,
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }
}

/// Alle Wörter eines Zugs nebeneinander: grün, was erraten wurde.
class Wortspur extends StatelessWidget {
  const Wortspur({super.key, required this.woerter});
  final List<(String, bool)> woerter;

  @override
  Widget build(BuildContext context) {
    final stil = MSchrift.von(context).text.copyWith(fontSize: MRahmen.doppelseite(context) ? 19 : 16.5, height: 1.2);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (wort, gut) in woerter)
          Container(
            padding: const EdgeInsets.fromLTRB(10, 6, 13, 7),
            decoration: BoxDecoration(color: gut ? const Color(0xFF2E7D3C) : const Color(0x33000000), borderRadius: BorderRadius.circular(19), border: Border.all(color: gut ? const Color(0xFF9FE08A) : MFarben.von(context).linieStark, width: 1.5)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(gut ? Icons.check_rounded : Icons.redo_rounded, size: 20, color: const Color(0xFFFFF1D2)),
                const SizedBox(width: 6),
                Flexible(child: Text(wort, style: stil.copyWith(color: const Color(0xFFFFF8E8), fontWeight: gut ? FontWeight.w700 : FontWeight.w400))),
              ],
            ),
          ),
      ],
    );
  }
}
