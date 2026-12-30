import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../alibi/teile.dart' show Tischseite;
import '../app/router.dart';
import '../app/wartebild.dart';
import '../augenzeuge/tischrunde.dart' show Schritte;
import '../bunterabend/ansagerin.dart';
import '../ermittlung/bausteine.dart' show ZuKnopf;
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../meta/meta_store.dart' show MetaStore;
import '../stammrunde/melden.dart';
import '../stil/stil.dart';
import '../ui/widgets/portrait.dart';
import 'empfang.dart';
import 'gespraech.dart';
import 'nachtpult.dart';
import 'portierpult.dart';
import 'stand.dart';
import 'teile.dart';
import 'vorrat.dart';

/// „Hotel Sonderbar“ (Route `/hotel`): neunundvierzig Schlüssel, zu jedem eine Geschichte. Allein fragt man Herrn Leise
/// aus, in der Runde spielt ihn jemand, der das Gerät hält.
class HotelSeite extends StatefulWidget {
  const HotelSeite({super.key, required this.zurueck, this.runde = false, this.vorrat});
  final String zurueck;

  /// Gleich an das Pult für die Runde.
  final bool runde;

  /// Nur für Tests und Bilder.
  final Hotelvorrat? vorrat;

  @override
  State<HotelSeite> createState() => HotelSeiteState();
}

enum _Wo { brett, pult, nachlesen, tee, runde, portier }

class HotelSeiteState extends State<HotelSeite> with Inhaltholer<HotelSeite> {
  Hotelvorrat? _v;
  late _Wo _wo;
  Gespraech? gespraech;
  int _nr = 1, _stock = 0;
  String? _gruss;

  /// Wie oft jemand die Glocke geläutet hat.
  int _gelaeutet = 0;

  /// Was heute Nacht in der Runde schon erzählt wurde.
  final List<Rundenzimmer> _heute = [];
  int _portiere = 0;
  final stimme = Ansagerin(band: 'hotel', stimme: 'leise');

  Hotelstand get _stand => context.read<MetaStore>().hotel;

  @override
  void initState() {
    super.initState();
    _wo = widget.runde ? _Wo.runde : _Wo.brett;
    if (widget.vorrat case final v?) {
      _v = v;
    } else {
      hole(() async {
        final v = await Hotelvorrat.laden(sprache.value);
        if (!mounted) return;
        setState(() => _v = v);
        if (_wo == _Wo.brett) stimme.sag([_begruessung(L.of(context))], warte: const Duration(milliseconds: 900));
      });
    }
  }

  @override
  void dispose() {
    stimme.dispose();
    super.dispose();
  }

  Zimmer _zimmer(int nr) => _v!.zimmer[nr - 1];

  /// Nimmt einen Schlüssel vom Brett: Was man kennt, liest man nach, sonst geht es ans Pult.
  void nimm(int nr, {bool nochmal = false}) {
    final stand = _stand;
    if (!stand.offen(nr)) {
      final l = L.of(context);
      Klang.instanz.spiele('klopfen', varianten: 2);
      stimme.sag([l.hotel_letzter_zu]);
      return setState(() => _gruss = l.hotel_letzter_zu);
    }
    Klang.instanz.spiele('eigen_schluessel', varianten: 2, laut: 0.8);
    final alt = stand.gespraech(nr);
    setState(() {
      _nr = nr;
      _gruss = null;
      if (stand.bekannt(nr) && !nochmal && alt == null) {
        _wo = _Wo.nachlesen;
      } else {
        gespraech = Gespraech(_zimmer(nr), nochmal ? null : alt);
        _wo = _Wo.pult;
      }
    });
  }

  void laeute() {
    final l = L.of(context), sagt = [l.hotel_glocke_1, l.hotel_glocke_2, l.hotel_glocke_3, l.hotel_glocke_4];
    Klang.instanz.spiele('tisch_glocke', varianten: 2);
    final satz = sagt[math.min(_gelaeutet, sagt.length - 1)];
    stimme.sag([satz], warte: const Duration(milliseconds: 500));
    setState(() {
      _gruss = satz;
      _gelaeutet++;
    });
  }

  void trinkTee(int stock) {
    Klang.instanz.spiele('schublade', laut: 0.6);
    setState(() {
      _stock = stock;
      _wo = _Wo.tee;
    });
  }

  void _zurueck() {
    stimme.still();
    if (_wo == _Wo.brett || _wo == _Wo.runde && widget.runde) return context.go(widget.zurueck);
    setState(() {
      gespraech = null;
      _wo = _wo == _Wo.portier ? _Wo.runde : _Wo.brett;
    });
  }

  void _zumBrett() => setState(() {
    stimme.still();
    gespraech = null;
    _wo = _Wo.brett;
  });

  /// So viele Zimmer von heute stehen schon im Buch der Stammrunde.
  int _imBuch = 0;

  void _insBuch() {
    final neu = _heute.skip(_imBuch);
    if (neu.isEmpty) return;
    meldeHeutige(context.read<MetaStore>(), spiel: 'hotel', geschafft: neu.any((z) => z.geloest));
    _imBuch = _heute.length;
  }

  void _zurRunde() => setState(() {
    stimme.still();
    _wo = _Wo.runde;
  });

  @override
  Widget build(BuildContext context) => MZurueck(
    onZurueck: _zurueck,
    child: AkteThema(akte: 'hotel', child: Builder(builder: _inhalt)),
  );

  Widget _inhalt(BuildContext context) {
    final v = _v;
    if (v == null) return wartebild(() => context.go(widget.zurueck));
    return switch (_wo) {
      _Wo.brett => _brett(context, v),
      _Wo.pult => Nachtpult(
        key: ObjectKey(gespraech),
        gespraech: gespraech!,
        stimme: stimme,
        onZu: _zurueck,
        onStand: (s) => _stand.merkeGespraech(s),
        onGeloest: () => _stand.merke(_nr, gespraech!.sterne),
        knoepfe: _danach,
      ),
      _Wo.nachlesen => _nachlesen(context),
      _Wo.tee => Teestunde(key: ValueKey('tee-$_stock'), kapitel: v.nacht[_stock], stimme: stimme, onZu: _zurueck, onEnde: () {
        _stand.merkeTee(_stock);
        _zumBrett();
      }),
      _Wo.runde => _runde(context),
      _Wo.portier => Portierpult(
        key: ValueKey('portier-$_portiere'),
        vorrat: v,
        stand: context.watch<MetaStore>().hotel,
        heute: _heute,
        onZu: _zurueck,
        onErzaehlt: (z) {
          _stand.merkeErzaehlt(z.nr);
          _heute.add(z);
        },
        onNaechster: () => setState(() => _portiere++),
        onSchluss: () {
          _insBuch();
          _zurRunde();
        },
      ),
    };
  }

  /// Wartet Herr Leise mit dem Tee, geht das vor.
  List<Widget> _danach(BuildContext context) {
    final l = L.of(context), stand = context.watch<MetaStore>().hotel, tee = stand.wartenderTee, naechstes = stand.naechstes(_nr);
    return [
      if (tee != null)
        MKnopf(key: const ValueKey('hotel-tee'), text: l.hotel_tee, icon: Icons.emoji_food_beverage_rounded, onPressed: () => trinkTee(tee))
      else if (naechstes != null)
        MKnopf(key: const ValueKey('hotel-naechstes'), text: l.hotel_naechstes(naechstes), icon: Icons.key_rounded, onPressed: () => nimm(naechstes)),
      MKnopf(key: const ValueKey('hotel-zum-brett'), text: l.hotel_brett, art: MKnopfArt.zweit, icon: Icons.grid_view_rounded, onPressed: _zumBrett),
    ];
  }

  String _begruessung(L l) => _stand.bekannte == 0 ? l.hotel_gruss : ((_stand.angefangen ?? _stand.naechstes()) == null ? l.hotel_alle : l.hotel_wieder);

  Widget _brett(BuildContext context, Hotelvorrat v) {
    final l = L.of(context), stand = context.watch<MetaStore>().hotel, neu = stand.bekannte == 0, angefangen = stand.angefangen, naechstes = angefangen ?? stand.naechstes(), tee = stand.wartenderTee;
    final gruss = _gruss ?? _begruessung(l), breit = MRahmen.doppelseite(context);
    return Tischseite(
      key: const ValueKey('hotel-brett'),
      titel: l.hotel_titel,
      text: l.hotel_unter,
      onZu: _zurueck,
      knoepfe: [
        if (tee != null)
          MKnopf(key: const ValueKey('hotel-tee'), text: l.hotel_tee, gross: true, icon: Icons.emoji_food_beverage_rounded, onPressed: () => trinkTee(tee))
        else if (naechstes != null)
          MKnopf(key: const ValueKey('hotel-weiter'), text: neu && angefangen == null ? l.hotel_erster : (naechstes == Hotelstand.letzter ? l.hotel_letzter : l.hotel_weiter(naechstes)), gross: true, icon: Icons.key_rounded, onPressed: () => nimm(naechstes)),
        MKnopf(key: const ValueKey('hotel-runde'), text: l.hotel_in_runde, art: MKnopfArt.zweit, icon: Icons.groups_rounded, onPressed: () => setState(() => _wo = _Wo.runde)),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              height: breit ? 250 : 168,
              child: ListenableBuilder(listenable: stimme, builder: (context, _) => Empfang(spricht: stimme.redet, wach: _gelaeutet > 3, onGlocke: laeute, stimmung: _gruss == null ? PortraitStimmung.freundlich : PortraitStimmung.misstrauisch)),
            ),
          ),
          Sprechzettel(text: gruss, spitze: 0.41),
          const SizedBox(height: 18),
          for (var stock = 0; stock < Hotelstand.stockwerke; stock++) Padding(padding: const EdgeInsets.only(bottom: 12), child: _stockbrett(context, v, stand, stock, naechstes, breit)),
        ],
      ),
    );
  }

  Widget _stockbrett(BuildContext context, Hotelvorrat v, Hotelstand stand, int stock, int? dran, bool breit) {
    final l = L.of(context), fertig = stand.teeFertig(stock), letzte = stock == Hotelstand.stockwerke - 1;
    Widget haken(int nr) => Hakenschluessel(
      key: ValueKey('hotel-schluessel-$nr'),
      nr: nr,
      name: nr == Hotelstand.letzter ? l.hotel_letzter : (stand.bekannt(nr) ? '${l.hotel_zimmer(nr)}: ${v.zimmer[nr - 1].titel}' : l.hotel_zimmer(nr)),
      sterne: stand.sterne(nr),
      erzaehlt: stand.erzaehlt(nr),
      dran: nr == dran,
      schild: nr != Hotelstand.letzter,
      onTap: () => nimm(nr),
    );
    return Brett(
      saat: 20 + stock,
      titel: stockname(l, stock),
      spalten: breit ? Hotelstand.jeStock : Hotelstand.jeStock ~/ 2,
      kinder: [for (final nr in Hotelstand.imStock(stock)) haken(nr)],
      fuss: Row(
        children: [
          Expanded(
            child: MKnopf(
              key: ValueKey('hotel-tee-$stock'),
              text: fertig ? v.nacht[stock].titel : l.hotel_tee_zu(Hotelstand.fuerTee - stand.bekannteIn(stock)),
              art: fertig && !stand.tees.contains(stock) ? MKnopfArt.haupt : MKnopfArt.zweit,
              icon: Icons.emoji_food_beverage_rounded,
              onPressed: fertig ? () => trinkTee(stock) : null,
            ),
          ),
          // Der eine Haken zu viel.
          if (letzte) ...[const SizedBox(width: 12), SizedBox(width: breit ? 84 : 54, child: haken(Hotelstand.letzter))],
        ],
      ),
    );
  }

  Widget _nachlesen(BuildContext context) {
    final l = L.of(context), z = _zimmer(_nr), stand = context.watch<MetaStore>().hotel;
    return Tischseite(
      key: ValueKey('hotel-nachlesen-$_nr'),
      marke: zimmername(l, _nr),
      titel: z.titel,
      onZu: _zurueck,
      knoepfe: [
        ..._danach(context),
        MKnopf(key: const ValueKey('hotel-wieder'), text: l.hotel_wieder_fragen, art: MKnopfArt.leise, icon: Icons.replay_rounded, onPressed: () => nimm(_nr, nochmal: true)),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Sprechzettel(text: z.raetsel),
          const SizedBox(height: 16),
          Aufloesung(zimmer: z, sterne: stand.sterne(_nr)),
        ],
      ),
    );
  }

  Widget _runde(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), breit = MRahmen.doppelseite(context), text = MSchrift.von(context).text.copyWith(fontSize: breit ? 20 : 17, height: 1.3);
    return Tischseite(
      key: const ValueKey('hotel-runde-start'),
      titel: l.hotel_in_runde,
      text: l.hotel_runde_unter,
      onZu: _zurueck,
      knoepfe: [
        MKnopf(
          key: const ValueKey('hotel-runde-los'),
          text: _heute.isEmpty ? l.hotel_hin : l.hotel_naechster_portier,
          gross: true,
          icon: Icons.key_rounded,
          onPressed: () {
            Klang.instanz.spiele('tisch_glocke', varianten: 2);
            setState(() {
              _portiere++;
              _wo = _Wo.portier;
            });
          },
        ),
        if (!widget.runde) MKnopf(key: const ValueKey('hotel-zum-brett'), text: l.hotel_brett, art: MKnopfArt.zweit, icon: Icons.grid_view_rounded, onPressed: _zumBrett),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(height: breit ? 250 : 168, child: const Empfang()),
          ),
          const SizedBox(height: 18),
          Schritte([l.hotel_runde_1, l.hotel_runde_2, l.hotel_runde_3]),
          Text(l.hotel_runde_auto, style: text.copyWith(color: f.akzentHell)),
          const SizedBox(height: 16),
          MKnopf(key: const ValueKey('hotel-jeder'), text: l.alibi_jeder, art: MKnopfArt.zweit, icon: Icons.phonelink_ring_rounded, onPressed: () => context.go(Routes.hotelTreffen)),
          if (_heute.isNotEmpty) ...[const SizedBox(height: 18), Nachtliste(vorrat: _v!, heute: _heute)],
          if (_imBuch > 0) const Pokalzeile(spiel: 'hotel'),
        ],
      ),
    );
  }
}

/// Wenn neun Zimmer eines Stockwerks erzählt sind, setzt Herr Leise Tee auf und erzählt von sich.
class Teestunde extends StatefulWidget {
  const Teestunde({super.key, required this.kapitel, required this.stimme, required this.onZu, required this.onEnde});
  final Nachtkapitel kapitel;
  final Ansagerin stimme;
  final VoidCallback onZu, onEnde;

  @override
  State<Teestunde> createState() => _TeestundeState();
}

class _TeestundeState extends State<Teestunde> {
  int _bis = 1;

  @override
  void initState() {
    super.initState();
    widget.stimme.sag([widget.kapitel.absaetze.first], warte: const Duration(milliseconds: 700));
  }

  void _weiter() {
    if (_bis >= widget.kapitel.absaetze.length) return widget.onEnde();
    Klang.instanz.spiele('blatt', varianten: 4, laut: 0.5);
    widget.stimme.sag([widget.kapitel.absaetze[_bis]], warte: const Duration(milliseconds: 300));
    setState(() => _bis++);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), breit = MRahmen.doppelseite(context), s = MSchrift.von(context), f = MFarben.von(context), h = MediaQuery.sizeOf(context).height, unten = MediaQuery.paddingOf(context).bottom, oben = MediaQuery.paddingOf(context).top;
    return Scaffold(
      backgroundColor: f.grund,
      body: Column(
        children: [
          SizedBox(
            height: h * (breit ? 0.42 : 0.32) + oben,
            width: double.infinity,
            child: Stack(
              children: [
                Positioned.fill(child: ListenableBuilder(listenable: widget.stimme, builder: (context, _) => Empfang(spricht: widget.stimme.redet, stimmung: PortraitStimmung.freundlich))),
                Positioned(top: oben + 8, right: 12, child: ZuKnopf(onZu: widget.onZu)),
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  children: [
                    Text(widget.kapitel.titel, style: s.ueberschrift.copyWith(fontSize: breit ? 34 : 26, height: 1.12)),
                    const SizedBox(height: 10),
                    for (final (i, a) in widget.kapitel.absaetze.take(_bis).indexed)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Sprechzettel(key: ValueKey('tee-absatz-$i'), text: a, spitze: i == 0 ? 0.41 : null, gross: true),
                      ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16, 6, 16, 14 + unten),
            child: MKnopf(
              key: const ValueKey('hotel-tee-weiter'),
              text: _bis < widget.kapitel.absaetze.length ? l.hotel_tee_weiter : l.hotel_tee_ende,
              gross: true,
              icon: Icons.emoji_food_beverage_rounded,
              onPressed: _weiter,
            ),
          ),
        ],
      ),
    );
  }
}
