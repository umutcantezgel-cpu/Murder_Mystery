import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:provider/provider.dart';

import '../alibi/teile.dart' show Tischseite;
import '../app/router.dart';
import '../app/wartebild.dart';
import '../augenzeuge/tischrunde.dart' show Schritte;
import '../detektei/dienstausweis.dart' show detektivAussehen;
import '../geraet/wach_bleiben.dart';
import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../meta/meta_store.dart';
import '../puppenhaus/tage.dart' show Nachtkalender;
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import 'album.dart';
import 'aufgabe.dart' show Art;
import 'hausbild.dart';
import 'nacht.dart';
import 'nachtspiel.dart';
import 'stand.dart';
import 'teile.dart';
import 'stimme.dart';
import 'vorrat.dart';

enum EinbruchWo { anfang, naechte, album, foto, frei, keller, nacht }

/// „Einbruch rückwärts“ (Route `/rueckwaerts`): von hier aus allein mit Oma am Funkgerät, oder zum Treffpunkt für mehrere.
class RueckwaertsSeite extends StatefulWidget {
  const RueckwaertsSeite({super.key, required this.zurueck, this.tag, this.vorrat, this.saat});
  final String zurueck;

  /// Öffnet gleich den Auftrag dieses Tages.
  final DateTime? tag;

  /// Nur für Tests und Bilder.
  final Nachtvorrat? vorrat;
  final int? saat;

  @override
  State<RueckwaertsSeite> createState() => RueckwaertsSeiteState();
}

class RueckwaertsSeiteState extends State<RueckwaertsSeite> with Inhaltholer<RueckwaertsSeite> {
  late final MetaStore _meta = context.read<MetaStore>();
  late final _z = math.Random(widget.saat);
  Nachtvorrat? _v;
  EinbruchWo _wo = EinbruchWo.anfang;
  int _foto = 0, _stufe = 1;

  /// Die laufende Nacht, allein mit Oma.
  Nachttisch? tisch;
  final _nacht = GlobalKey<NachtspielState>();

  Nachtstand get _stand => _meta.rueckwaerts;

  @override
  void initState() {
    super.initState();
    if (widget.vorrat case final v?) {
      _v = v;
    } else {
      hole(() async {
        final v = await Nachtvorrat.laden(sprache.value);
        if (!mounted) return;
        setState(() {
          _v = v;
          _anfang();
        });
      });
    }
  }

  /// Die Namen am Tisch hängen an der Sprache, und die kennt `initState` noch nicht.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_v != null) _anfang();
  }

  /// Im Album erzählt Oma noch einmal.
  final _stimmen = Nachtstimmen();

  bool _begonnen = false;
  void _anfang() {
    if (_begonnen) return;
    _begonnen = true;
    if (widget.tag case final tag?) _oeffne(_v!.tag(tag));
  }

  @override
  void dispose() {
    if (tisch != null) Wachhalter.instanz.aus();
    _stimmen.dispose();
    super.dispose();
  }

  // --- Wege ------------------------------------------------------------------------

  void geh(EinbruchWo wo) => setState(() {
    if (tisch != null) Wachhalter.instanz.aus();
    tisch = null;
    _stimmen.still();
    _wo = wo;
  });

  void _zurueck() => switch (_wo) {
    EinbruchWo.anfang => context.go(widget.zurueck),
    EinbruchWo.foto => geh(EinbruchWo.album),
    _ => geh(EinbruchWo.anfang),
  };

  int get _neueSaat => _z.nextInt(1 << 30);
  static const _ich = 'ich';

  void _oeffne(Nachtplan p, {Angefangen? weiter}) {
    if (tisch == null) Wachhalter.instanz.an();
    final t = tisch = Nachttisch(_v!.gespraech)
      ..wende((von: _ich, was: ['sitz', [_ich, _name], [Nachttisch.oma, _oma]]))
      ..wende((von: _ich, was: ['los', p.kennung, p.saat, Nachtvorrat.fassung, p.stationen]));
    if (weiter case final w?) t.wende((von: _ich, was: ['weiter', w.station, w.weckt, w.hilfen]));
    _wo = EinbruchWo.nacht;
  }

  void spiele(Nachtplan p, {Angefangen? weiter}) => setState(() => _oeffne(p, weiter: weiter));

  late final String _name = L.of(context).ermittlung_du;
  late final String _oma = L.of(context).ein_schild;

  void _zieh(int platz, List<Object?> was) {
    final t = tisch!, vorher = t.phase, station = t.station;
    if (!t.wende((von: t.leute[platz].$1, was: was))) return;
    // Mitten im Bild darf niemand andere Seiten wecken.
    if (t.phase == Nachtphase.morgen && vorher != Nachtphase.morgen) {
      scheduleMicrotask(() => mounted ? _stand.merke(t) : null);
    } else if (t.phase == Nachtphase.karte && (vorher != Nachtphase.karte || station != t.station)) {
      scheduleMicrotask(() => mounted ? _stand.merkeTuer(t) : null);
    }
    _nacht.currentState?.neu();
  }

  // --- Seiten ----------------------------------------------------------------------

  @override
  Widget build(BuildContext context) => AkteThema(
    akte: 'rueckwaerts',
    child: Builder(
      builder: (context) {
        if (_v == null) return MZurueck(onZurueck: () => context.go(widget.zurueck), child: wartebild(() => context.go(widget.zurueck)));
        return MZurueck(
          onZurueck: _zurueck,
          child: switch (_wo) {
            EinbruchWo.naechte => _naechte(context),
            EinbruchWo.album => _album(context),
            EinbruchWo.foto => _fotoseite(context),
            EinbruchWo.frei => _frei(context),
            EinbruchWo.keller => _keller(context),
            EinbruchWo.nacht when tisch != null => _spiel(context),
            _ => _start(context),
          },
        );
      },
    ),
  );

  Widget _spiel(BuildContext context) => Nachtspiel(
    key: _nacht,
    vorrat: _v!,
    tisch: () => tisch!,
    platz: 0,
    looks: [detektivAussehen(_meta), const LookDef()],
    zieh: _zieh,
    winke: (_) {},
    onRaus: () => geh(_heim),
    gefunden: _stand.gefunden,
    onFund: (nr) => _stand.finde(nr),
    schlussknoepfe: _weiter,
  );

  EinbruchWo get _heim => switch (tisch!.plan.kennung) {
    final k when Nachtvorrat.nrAus(k) != null => EinbruchWo.naechte,
    final k when Nachtvorrat.istUebung(k) => EinbruchWo.keller,
    _ => EinbruchWo.anfang,
  };

  List<Widget> _weiter(BuildContext context) {
    final l = L.of(context), p = tisch!.plan, nr = Nachtvorrat.nrAus(p.kennung), uebung = Nachtvorrat.istUebung(p.kennung);
    if (uebung) {
      final (art, stufe) = tisch!.zimmer;
      return [
        MKnopf(key: const ValueKey('nacht-keller'), text: l.ein_uebung, art: MKnopfArt.zweit, icon: Icons.stairs_rounded, onPressed: () => geh(EinbruchWo.keller)),
        MKnopf(key: const ValueKey('nacht-nochmal'), text: l.ein_nochmal, icon: Icons.replay_rounded, gross: true, onPressed: () => spiele(Nachtvorrat.uebung(art, stufe, _neueSaat))),
      ];
    }
    return [
      MKnopf(key: const ValueKey('nacht-heim'), text: l.ein_heim, art: MKnopfArt.zweit, icon: Icons.home_rounded, onPressed: () => geh(_heim)),
      if (nr != null && nr + 1 < Nachtvorrat.naechte)
        MKnopf(key: const ValueKey('nacht-naechste'), text: l.ein_naechste(_v!.titel(nr + 1)), icon: Icons.nightlight_round, gross: true, onPressed: () => spiele(_v!.nacht(nr + 1, _neueSaat)))
      else if (nr != null)
        MKnopf(key: const ValueKey('nacht-album'), text: l.ein_album, icon: Icons.photo_album_rounded, gross: true, onPressed: () => geh(EinbruchWo.album))
      else
        MKnopf(key: const ValueKey('nacht-nochmal'), text: l.ein_neues_haus, icon: Icons.casino_rounded, gross: true, onPressed: () => spiele(_v!.frei(_neueSaat, _stufe))),
    ];
  }

  Widget _start(BuildContext context) {
    final l = L.of(context), st = context.watch<MetaStore>().rueckwaerts, heute = Nachtkalender.heute, tagsterne = st.tag(Nachtkalender.schreibe(heute)), mitten = st.angefangen;
    final nr = st.naechste, auftrag = mitten == null ? null : _v!.auftrag(mitten.plan);
    return Tischseite(
      key: const ValueKey('einbruch-start-seite'),
      titel: l.ein_titel,
      text: l.ein_unter,
      onZu: _zurueck,
      knoepfe: [
        if (mitten != null)
          MKnopf(key: const ValueKey('einbruch-mitten'), text: l.ein_mitten, icon: Icons.sensor_door_rounded, gross: true, onPressed: () => spiele(mitten.plan, weiter: mitten))
        else if (nr < Nachtvorrat.naechte)
          MKnopf(key: const ValueKey('einbruch-nacht'), text: nr == 0 ? l.ein_erste : l.ein_naechste(_v!.titel(nr)), icon: Icons.nightlight_round, gross: true, onPressed: () => spiele(_v!.nacht(nr, _neueSaat)))
        else if (tagsterne == null)
          MKnopf(key: const ValueKey('einbruch-heute'), text: l.ein_tag, icon: Icons.today_rounded, gross: true, onPressed: () => spiele(_v!.tag(heute)))
        else
          MKnopf(key: const ValueKey('einbruch-frei-los'), text: l.ein_frei, icon: Icons.casino_rounded, gross: true, onPressed: () => geh(EinbruchWo.frei)),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(borderRadius: BorderRadius.circular(12), child: Kuechenbild(nr: math.min(nr, Nachtvorrat.naechte - 1), ende: st.ende)),
          if (mitten != null && auftrag != null) Padding(padding: const EdgeInsets.only(top: MMass.s12), child: Text(l.ein_mitten_text(auftrag.titel, mitten.station + 1), style: MSchrift.von(context).text.copyWith(fontSize: MRahmen.doppelseite(context) ? 19 : 16.5, height: 1.3))),
          const SizedBox(height: MMass.s20),
          Nachttuer(key: const ValueKey('einbruch-zu-zweit'), icon: Icons.phonelink_ring_rounded, titel: l.ein_zu_zweit, text: l.ein_zu_zweit_text, onTap: () => context.go(Routes.rueckwaertsTreffen)),
          Nachttuer(key: const ValueKey('einbruch-naechte'), icon: Icons.elderly_woman_rounded, titel: l.ein_naechte, text: l.ein_naechte_text(st.geschafft, Nachtvorrat.naechte), onTap: () => geh(EinbruchWo.naechte)),
          Nachttuer(key: const ValueKey('einbruch-tag'), icon: Icons.today_rounded, titel: l.ein_tag, text: tagsterne == null ? l.ein_tag_text : l.ein_tag_fertig, sterne: tagsterne, onTap: () => spiele(_v!.tag(heute))),
          Nachttuer(key: const ValueKey('einbruch-frei'), icon: Icons.casino_rounded, titel: l.ein_frei, text: l.ein_frei_text, onTap: () => geh(EinbruchWo.frei)),
          Nachttuer(key: const ValueKey('einbruch-keller'), icon: Icons.stairs_rounded, titel: l.ein_uebung, text: l.ein_uebung_text(st.arten, Art.values.length), onTap: () => geh(EinbruchWo.keller)),
          if (st.geschafft > 0) Nachttuer(key: const ValueKey('einbruch-album'), icon: Icons.photo_album_rounded, titel: l.ein_album, text: l.ein_album_text(st.maenner), onTap: () => geh(EinbruchWo.album)),
          const SizedBox(height: MMass.s16),
          Schritte([l.ein_1, l.ein_2, l.ein_3]),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  Widget _naechte(BuildContext context) {
    final l = L.of(context), st = context.watch<MetaStore>().rueckwaerts, nr = st.naechste;
    return Tischseite(
      key: const ValueKey('einbruch-naechte-seite'),
      marke: l.ein_titel,
      titel: l.ein_naechte,
      text: l.ein_naechte_text(st.geschafft, Nachtvorrat.naechte),
      onZu: _zurueck,
      knoepfe: [
        if (nr < Nachtvorrat.naechte)
          MKnopf(key: const ValueKey('einbruch-nacht'), text: nr == 0 ? l.ein_erste : l.ein_naechste(_v!.titel(nr)), icon: Icons.nightlight_round, gross: true, onPressed: () => spiele(_v!.nacht(nr, _neueSaat)))
        else
          MKnopf(key: const ValueKey('einbruch-zum-album'), text: l.ein_album, icon: Icons.photo_album_rounded, gross: true, onPressed: () => geh(EinbruchWo.album)),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < Nachtvorrat.naechte; i++)
            Nachttuer(
              key: ValueKey('einbruch-nacht-$i'),
              ding: i,
              titel: '${i + 1}. ${_v!.titel(i)}',
              text: st.offen(i) ? _v!.ding(i) : '',
              sterne: st.sterneFuer(i) > 0 ? st.sterneFuer(i) : null,
              onTap: st.offen(i) ? () => spiele(_v!.nacht(i, _neueSaat)) : null,
            ),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  Widget _album(BuildContext context) {
    final l = L.of(context), st = context.watch<MetaStore>().rueckwaerts;
    return Tischseite(
      key: const ValueKey('einbruch-album-seite'),
      marke: l.ein_titel,
      titel: l.ein_album,
      text: l.ein_album_text(st.maenner),
      onZu: _zurueck,
      knoepfe: const [],
      child: Padding(
        padding: const EdgeInsets.only(bottom: MMass.s24),
        child: LayoutBuilder(
          builder: (context, box) {
            final spalten = (box.maxWidth / 210).round().clamp(2, 4), b = (box.maxWidth - (spalten - 1) * 14) / spalten;
            return Wrap(
              spacing: 14,
              runSpacing: 14,
              children: [
                for (var i = 0; i < Nachtvorrat.naechte; i++)
                  SizedBox(
                    width: b,
                    child: Semantics(
                      button: st.sterneFuer(i) > 0,
                      label: st.sterneFuer(i) > 0 ? _v!.titel(i) : l.ein_noch_zu,
                      excludeSemantics: true,
                      child: MTipp(
                        key: ValueKey('einbruch-foto-$i'),
                        onTap: st.sterneFuer(i) == 0
                            ? null
                            : () => setState(() {
                                _foto = i;
                                _wo = EinbruchWo.foto;
                              }),
                        child: AlsBild(rand: 4, child: Fotochen(nr: i, da: st.sterneFuer(i) > 0, gefunden: st.gefunden(i))),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _fotoseite(BuildContext context) {
    final l = L.of(context), a = _v!.auftrag(_v!.nacht(_foto, 0));
    final offen = [for (var i = 0; i < Nachtvorrat.naechte; i++) if (_stand.sterneFuer(i) > 0) i], bei = offen.indexOf(_foto);
    _stimmen.seite(('foto', _foto), () => [('oma', a.foto), if (_stand.gefunden(_foto)) ('oma', a.mann), for (final x in a.warum) ('oma', x)]);
    void blaettere(int um) => setState(() => _foto = offen[(bei + um) % offen.length]);
    return Tischseite(
      key: ValueKey('einbruch-foto-seite-$_foto'),
      marke: l.ein_album,
      titel: a.titel,
      onZu: _zurueck,
      knoepfe: [
        if (offen.length > 1) MKnopf(key: const ValueKey('einbruch-foto-weiter'), text: l.but_weiter, icon: Icons.arrow_forward_rounded, gross: true, onPressed: () => blaettere(1)),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Fotoblatt(key: ValueKey('einbruch-blatt-$_foto'), nr: _foto, text: a.foto, mann: a.mann, gefunden: _stand.gefunden(_foto), onFund: () {
              _stimmen.sagt('oma', a.mann);
              _stand.finde(_foto);
            }),
          const SizedBox(height: MMass.s20),
          Omaworte(a.warum),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  Widget _frei(BuildContext context) {
    final l = L.of(context);
    return Tischseite(
      key: const ValueKey('einbruch-frei-seite'),
      marke: l.ein_titel,
      titel: l.ein_frei,
      text: l.ein_frei_text,
      onZu: _zurueck,
      knoepfe: [MKnopf(key: const ValueKey('einbruch-frei-start'), text: l.ein_hin, icon: Icons.back_hand_rounded, gross: true, onPressed: () => spiele(_v!.frei(_neueSaat, _stufe)))],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(borderRadius: BorderRadius.circular(12), child: const Kuechenbild()),
          const SizedBox(height: MMass.s20),
          Stufenreihe(stufe: _stufe, onStufe: (i) => setState(() => _stufe = i)),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  Widget _keller(BuildContext context) {
    final l = L.of(context), st = context.watch<MetaStore>().rueckwaerts;
    return Tischseite(
      key: const ValueKey('einbruch-keller-seite'),
      marke: l.ein_titel,
      titel: l.ein_uebung,
      text: l.ein_uebung_text(st.arten, Art.values.length),
      onZu: _zurueck,
      knoepfe: const [],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stufenreihe(stufe: _stufe, onStufe: (i) => setState(() => _stufe = i)),
          const SizedBox(height: MMass.s16),
          for (final a in Art.values)
            Nachttuer(key: ValueKey('einbruch-uebe-${a.name}'), icon: zeichenFuer(a), titel: _v!.name(a), text: '', onTap: () => spiele(Nachtvorrat.uebung(a, _stufe, _neueSaat))),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }
}
