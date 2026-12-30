import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:mordakte_core/mordakte_core.dart' show Rng;
import 'package:provider/provider.dart';

import '../alibi/teile.dart' show Tischseite;
import '../app/wartebild.dart';
import '../handgriffe/handgriff_szene.dart';
import '../kabinett/verschicken.dart' show gibWeiter, spielAdresse;
import '../kabinett/werkstatt.dart';
import '../klang/durchsage.dart';
import '../klang/klang.dart';
import '../klang/spielmusik.dart';
import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../meta/meta_store.dart' show MetaStore;
import '../passagiere/teile.dart' show Bildzeile, Blatt, papierschrift;
import '../puppenhaus/knobel_seite.dart' show Sterne;
import '../puppenhaus/tage.dart';
import '../stil/stil.dart';
import '../ui/widgets/portrait.dart';
import 'abteil.dart';
import 'beute.dart';
import 'fuehrer.dart';
import 'halle.dart';
import 'halt.dart';
import 'jagd.dart';
import 'netz.dart';
import 'notizen.dart';
import 'stadtseite.dart';
import 'stand.dart';
import 'steckbrief.dart';
import 'tafel.dart';
import 'teile.dart';
import 'vorrat.dart';
import 'zugriff.dart';

/// „Die Elstern“ (Route `/elstern`): mit Nachtzug und Kursbuch einer sehr höflichen Diebesbande hinterher.
class ElsternSeite extends StatefulWidget {
  const ElsternSeite({super.key, required this.zurueck, this.tag, this.los, this.vorrat});
  final String zurueck;

  /// Öffnet gleich die Jagd dieses Tages.
  final DateTime? tag;

  /// Eine geschickte Jagd: Saat und Stufe.
  final (int, int)? los;

  /// Nur für Tests und Bilder.
  final Elsternvorrat? vorrat;

  /// Liest `saat-stufe` aus einer Adresse.
  static (int, int)? lies(String? text) {
    final t = text?.split('-') ?? const [];
    if (t.length != 2) return null;
    final saat = int.tryParse(t[0]), stufe = int.tryParse(t[1]);
    return saat == null || stufe == null || saat < 0 || saat >= 1 << 30 || stufe < 1 || stufe > Stufe.alle.length ? null : (saat, stufe);
  }

  @override
  State<ElsternSeite> createState() => ElsternSeiteState();
}

enum Wo { halle, akten, frei, regal, stueck, kartei, person, buch, blatt, hallenkarte, auftrag, stadt, zeuge, aufgabe, tafel, fuehrer, brief, jagdkarte, abteil, zugriff, verpasst, gefasst, entwischt, halt }

class ElsternSeiteState extends State<ElsternSeite> with Inhaltholer<ElsternSeite> {
  Elsternvorrat? _v;
  Werkstatt? _werkstatt;
  Wo _wo = Wo.halle;
  Jagd? jagd;
  Auftrag? auftrag;

  /// Von wo man zum Steckbrief oder Reiseführer kam.
  Wo _davor = Wo.stadt;
  int _ort = 0, _stufe = 1, _seite = 0;
  int? _vonZeit;
  String? _vonName;
  Elster? _person;
  Stadt? _stueck;
  Fahrt? _fahrt;
  int _begegnung = 0;
  ({int ort, int art, int saat})? _fund;
  Object? _fundstand;
  List<Notiz> _neu = const [];

  /// Diese Elster hatte man noch nie, und dieses Stück fehlte noch.
  bool _neueElster = false, _neueBeute = false;

  /// Nach der Seite aus dem Kursbuch kommt gleich dieser Auftrag.
  Auftrag? _danach;

  Elsternstand get _stand => context.read<MetaStore>().elstern;

  @override
  void initState() {
    super.initState();
    if (widget.vorrat case final v?) {
      _v = v;
      _anfang();
    } else {
      hole(() async {
        final v = await Elsternvorrat.laden(sprache.value);
        if (!mounted) return;
        setState(() {
          _v = v;
          _anfang();
        });
      });
    }
  }

  void _anfang() {
    if (_stand.jagd case final j?) {
      try {
        auftrag = Auftrag.aus(j['auftrag']! as Map);
        jagd = _gesicht(Jagd.aus(j, _v!.netz, _v!.zeichen));
      } on Object {
        auftrag = jagd = null;
      }
    }
    _stufe = _stand.stufen;
    if (widget.tag case final t?) _nimmAn(tagesauftrag(t));
    if (widget.los case (final saat, final stufe)) _nimmAn(Auftrag.frei(saat: saat, stufe: stufe));
  }

  static Auftrag tagesauftrag(DateTime tag) => Auftrag.tag(Nachtkalender.schreibe(tag), saat: Rng.hashString('elsternjagd ${Nachtkalender.schreibe(tag)}') % (1 << 30), stufe: const [2, 3, 3, 4, 5, 6, 7][tag.weekday - 1]);

  Jagd _gesicht(Jagd j) {
    final e = _v!.bande[j.fall.dieb];
    j.fall.gesicht(weiblich: e.weiblich, haut: hautVon(e));
    return j;
  }

  void _hin(Wo wo) => setState(() => _wo = wo);
  void _sichere() {
    setState(() {});
    if (!jagd!.vorbei) _stand.merkeJagd(auftrag!, jagd!);
  }

  // --- Aufträge ---

  Auftrag? _angeboten;
  Fall? _angebot;

  void _nimmAn(Auftrag a) {
    _angeboten = a;
    _angebot = Fall.lose(_v!.netz, _v!.zeichen, saat: a.saat, stufe: a.stufe, start: a.start, dieb: a.dieb);
    _wo = Wo.auftrag;
  }

  /// Der nächste Fall der Geschichte. Fängt damit ein Kapitel an, wird erst vorgelesen.
  void _naechster(Auftrag a) {
    Klang.instanz.spiele('tippen', varianten: 6, laut: 0.7);
    setState(() {
      if (_stand.gelesen <= a.kapitel) {
        _danach = a;
        _schlagAuf(a.kapitel);
      } else {
        _nimmAn(a);
      }
    });
  }

  void losFahren() {
    Klang.instanz.spiele('els_pfiff', varianten: 2, laut: 0.8);
    setState(() {
      auftrag = _angeboten;
      jagd = _gesicht(Jagd(_angebot!));
      _betreteStadt(name: '');
      _vonZeit = Fall.anfang - 120;
    });
    _sichere();
  }

  void _betreteStadt({int? von, String? name}) {
    _vonZeit = von;
    _vonName = name;
    _neu = const [];
    _wo = Wo.stadt;
  }

  String _auftragsname(L l, Auftrag a) => switch (a.art) {
    Auftragsart.kapitel => l.els_kapitel_fall(a.kapitel + 1, a.nummer + 1),
    Auftragsart.tag => l.els_tagesjagd,
    Auftragsart.frei => l.els_stufe(a.stufe),
  };

  @visibleForTesting
  void stelleAuf(Auftrag a) {
    setState(() => _nimmAn(a));
    losFahren();
  }

  @visibleForTesting
  void zurStadt() => setState(_betreteStadt);

  @visibleForTesting
  void zumEnde() => setState(_ende);

  // --- Unterwegs ---

  void steigEin(Fahrt f, {bool gueter = false, bool heizer = false}) {
    final j = jagd!, v = _v!;
    final passend = [
      for (final (i, b) in v.abteil.indexed)
        if (!j.begegnet.contains(i) && (b.wo == 'ueberall' || b.wo == switch (f.art) { Zugart.schiff => 'schiff', Zugart.nachtzug => 'nacht', _ => 'zug' })) i,
    ];
    setState(() {
      final n = j.route.length;
      _fahrt = j.steigEin(f, gueter: gueter, heizer: heizer);
      if (j.vorbei) return _ende();
      _begegnung = j.fall.begegnung(n, passend.isEmpty ? [for (var i = 0; i < v.abteil.length; i++) i] : passend);
      j.begegnet.add(_begegnung);
      _wo = Wo.abteil;
    });
    if (!j.vorbei) _sichere();
  }

  void _pruefe() {
    if (jagd!.vorbei) setState(_ende);
  }

  int get _kilometer {
    final r = jagd!.route;
    return [for (var i = 0; i + 1 < r.length; i++) jagd!.netz.entfernung(r[i], r[i + 1])].fold(0.0, (a, b) => a + b).round();
  }

  void _ende() {
    final j = jagd!, gut = j.ausgang == Ausgang.gefasst;
    _neueElster = gut && !_stand.kartei.contains(j.fall.dieb);
    _neueBeute = gut && !_stand.beute.contains(j.fall.weg.first.stadt);
    _wo = gut ? Wo.gefasst : Wo.entwischt;
    if (gut) {
      Klang.instanz
        ..spiele('bunt_tusch', varianten: 2)
        ..spiele('bunt_applaus', varianten: 3, laut: 0.6, nach: const Duration(milliseconds: 1300));
    } else {
      Klang.instanz.spiele('els_faehrt_weg', varianten: 2, laut: 0.9);
    }
    final a = auftrag!, km = _kilometer;
    // Nicht mitten im Aufbau der Seite.
    scheduleMicrotask(() => mounted ? _stand.merke(a, j, km) : null);
  }

  Future<void> _aufgabe(({int ort, int art, int saat}) f) async {
    _werkstatt ??= await Werkstatt.laden(sprache.value);
    if (!mounted) return;
    setState(() {
      if (_fund != f) _fundstand = null;
      _fund = f;
      _wo = Wo.aufgabe;
    });
  }

  void _fundGeloest() {
    Klang.instanz.spiele('stempel', varianten: 3, laut: 0.8);
    setState(() {
      _vonZeit = jagd!.zeit;
      _neu = jagd!.fundGeloest();
      _wo = Wo.zeuge;
    });
    _sichere();
    _pruefe();
  }

  void _schlagAuf(int seite) {
    Klang.instanz.spiele('blatt', varianten: 4);
    scheduleMicrotask(() => mounted ? _stand.merkeGelesen(seite + 1) : null);
    _seite = seite;
    _wo = Wo.blatt;
  }

  void _zurueck() {
    switch (_wo) {
      case Wo.halle:
        context.go(widget.zurueck);
      case Wo.stueck:
        _hin(Wo.regal);
      case Wo.person:
        _hin(Wo.kartei);
      case Wo.blatt when _danach == null && _seite < Auftrag.kapitelzahl:
        _hin(Wo.buch);
      case Wo.zeuge || Wo.tafel || Wo.jagdkarte || Wo.zugriff || Wo.verpasst:
        setState(_betreteStadt);
      case Wo.aufgabe:
        _hin(Wo.zeuge);
      case Wo.fuehrer || Wo.brief:
        _hin(_davor);
      case Wo.gefasst || Wo.entwischt:
        setState(() {
          jagd = auftrag = null;
          _wo = Wo.halle;
        });
      default:
        _danach = null;
        _hin(Wo.halle);
    }
  }

  @override
  Widget build(BuildContext context) => MZurueck(onZurueck: _zurueck, child: AkteThema(akte: 'elstern', child: Sprechbaender(namen: const ['elstern', 'elstern_zeugen'], child: Builder(builder: _inhalt))));

  Widget _inhalt(BuildContext context) {
    final v = _v;
    if (v == null) return wartebild(() => context.go(widget.zurueck));
    final seite = _baue(context, v);
    return switch (_wo) {
      Wo.abteil => SpielMusik(ort: _fahrt!.art == Zugart.schiff ? elsternAufDemSchiff : elsternImZug, child: seite),
      Wo.stadt || Wo.zeuge || Wo.tafel || Wo.fuehrer || Wo.brief || Wo.jagdkarte || Wo.aufgabe => SpielMusik(ort: elsternInDerStadt, child: seite),
      Wo.zugriff => SpielMusik(ort: elsternAmGleis, child: seite),
      _ => seite,
    };
  }

  Widget _baue(BuildContext context, Elsternvorrat v) {
    final l = L.of(context);
    return switch (_wo) {
      Wo.halle => _halle(context, v),
      Wo.akten => _akten(context, v),
      Wo.frei => _frei(context, v),
      Wo.regal => _regal(context, v),
      Wo.stueck => Tischseite(key: ValueKey('els-stueck-${_stueck!.id}'), marke: l.els_regal, titel: _stueck!.name, onZu: _zurueck, knoepfe: [MKnopf(key: const ValueKey('els-zum-regal'), text: l.els_regal, icon: Icons.arrow_back_rounded, onPressed: _zurueck)], child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [Beuteblatt(_stueck!), const SizedBox(height: 14), Fuehrerblatt(_stueck!)])),
      Wo.kartei => _kartei(context, v),
      Wo.person => Tischseite(key: ValueKey('els-person-${_person!.nr}'), marke: l.els_kartei, titel: _person!.name, onZu: _zurueck, knoepfe: [MKnopf(key: const ValueKey('els-zur-kartei'), text: l.els_kartei, icon: Icons.arrow_back_rounded, onPressed: _zurueck)], child: Karteiblatt(_person!, gestaendnis: _stand.kartei.contains(_person!.nr))),
      Wo.buch => _buch(context, v),
      Wo.blatt => _blatt(context, v),
      Wo.hallenkarte => Kartenseite(vorrat: v, onZurueck: _zurueck, beute: _stand.beute, neu: _stand.ende, zurueckText: l.els_ins_dienstzimmer),
      Wo.auftrag => _auftrag(context, v),
      Wo.stadt => Stadtseite(
        key: ValueKey('stadt-${jagd!.stadt}-${jagd!.route.length}'),
        jagd: jagd!,
        vorrat: v,
        auftrag: _auftragsname(l, auftrag!),
        von: _vonZeit,
        vonName: _vonName,
        onStand: () {
          _sichere();
          _pruefe();
        },
        onOrt: (i) {
          if (jagd!.vorbei) return;
          setState(() {
            _ort = i;
            _neu = const [];
            _wo = Wo.zeuge;
          });
        },
        onTafel: () => _hin(Wo.tafel),
        onZugriff: () => _hin(Wo.zugriff),
        onKarte: () => _hin(Wo.jagdkarte),
        onFuehrer: () => _nebenbei(Wo.fuehrer),
        onBrief: () => _nebenbei(Wo.brief),
        onZu: () => _hin(Wo.halle),
      ),
      Wo.zeuge => Zeugenseite(
        key: ValueKey('zeuge-${jagd!.stadt}-$_ort'),
        jagd: jagd!,
        vorrat: v,
        ort: _ort,
        neu: _neu,
        onStand: () {
          _sichere();
          _pruefe();
        },
        onAufgabe: (f) => unawaited(_aufgabe(f)),
        onLupe: () {
          jagd!.sachen.remove(Sache.lupe);
          _fundGeloest();
        },
        onZurueck: _zurueck,
      ),
      Wo.aufgabe => _loese(context),
      Wo.tafel => Abfahrtstafel(key: ValueKey('tafel-${jagd!.stadt}-${jagd!.zeit}'), jagd: jagd!, vorrat: v, onEinsteigen: steigEin, onFuehrer: () => _nebenbei(Wo.fuehrer), onZurueck: _zurueck),
      Wo.fuehrer => Reisefuehrer(jagd: jagd!, vorrat: v, onStand: _sichere, onZurueck: _zurueck),
      Wo.brief => Steckbriefseite(jagd: jagd!, vorrat: v, onStand: _sichere, onZurueck: _zurueck),
      Wo.jagdkarte => Kartenseite(vorrat: v, jagd: jagd, onZurueck: _zurueck),
      Wo.abteil => Abteil(
        key: ValueKey('abteil-${_fahrt!.ab}-${_fahrt!.nach}'),
        jagd: jagd!,
        vorrat: v,
        fahrt: _fahrt!,
        begegnung: _begegnung,
        onStand: _sichere,
        onAussteigen: () => setState(() {
          _betreteStadt(name: v.staedte[_fahrt!.von]!.name);
          if (jagd!.vorbei) _ende();
        }),
        onZu: () => _hin(Wo.halle),
      ),
      Wo.zugriff => Zugriffsseite(
        key: ValueKey('zugriff-${jagd!.stadt}'),
        jagd: jagd!,
        vorrat: v,
        onStand: _sichere,
        onGefasst: () => setState(_ende),
        onVerpasst: () {
          if (!jagd!.vorbei) jagd!.verpasst();
          setState(() => jagd!.vorbei ? _ende() : _wo = Wo.verpasst);
          _sichere();
        },
        onBrief: () => _nebenbei(Wo.brief),
        onZurueck: _zurueck,
      ),
      Wo.verpasst => _verpasst(context, v),
      Wo.gefasst => _gefasst(context, v),
      Wo.entwischt => _entwischt(context, v),
      Wo.halt => ErsterHalt(vorrat: v, onZu: _zurueck, onFertig: () {
        _stand.merkeEnde();
        setState(() => _schlagAuf(Auftrag.kapitelzahl));
      }),
    };
  }

  void _nebenbei(Wo wo) => setState(() {
    _davor = _wo;
    _wo = wo;
  });

  TextStyle _text(BuildContext context) => MSchrift.von(context).text.copyWith(fontSize: MRahmen.doppelseite(context) ? 20 : 17, height: 1.32);
  TextStyle _ueber(BuildContext context) => MSchrift.von(context).ueberschrift.copyWith(fontSize: MRahmen.doppelseite(context) ? 26 : 21, height: 1.15);

  Widget _insDienstzimmer(BuildContext context, {MKnopfArt art = MKnopfArt.haupt}) => MKnopf(key: const ValueKey('els-dienstzimmer'), text: L.of(context).els_ins_dienstzimmer, art: art, icon: Icons.home_work_rounded, onPressed: () {
    if (_wo == Wo.gefasst || _wo == Wo.entwischt) jagd = auftrag = null;
    _danach = null;
    _hin(Wo.halle);
  });

  // --- Dienstzimmer ---

  Widget _halle(BuildContext context, Elsternvorrat v) {
    final l = L.of(context), stand = context.watch<MetaStore>().elstern, j = jagd, breit = MRahmen.doppelseite(context), heute = Nachtkalender.heute, sterne = stand.tag(Nachtkalender.schreibe(heute)) ?? 0, naechster = stand.naechster;
    final h = breit ? 26.0 : 19.0, spalte = math.max(l.els_brett_gefasst.length, l.els_brett_km.length);
    return Tischseite(
      key: const ValueKey('els-halle'),
      titel: l.els_titel,
      text: l.els_unter,
      onZu: _zurueck,
      knoepfe: [
        if (j != null) MKnopf(key: const ValueKey('els-weiter'), text: l.els_weiter(v.staedte[j.stadt]!.name), gross: true, icon: Icons.train_rounded, onPressed: () => setState(_betreteStadt)),
        if (naechster != null)
          MKnopf(key: const ValueKey('els-naechster'), text: stand.gefasst == 0 && j == null ? l.els_erster : l.els_naechster(naechster.kapitel + 1), gross: j == null, art: j == null ? MKnopfArt.haupt : MKnopfArt.zweit, icon: Icons.outgoing_mail, onPressed: () => _naechster(naechster))
        else if (!stand.ende)
          MKnopf(key: const ValueKey('els-zum-halt'), text: l.els_halt, gross: true, icon: Icons.schedule_rounded, onPressed: () => _hin(Wo.halt))
        else
          MKnopf(key: const ValueKey('els-frei'), text: l.els_frei, gross: j == null, art: j == null ? MKnopfArt.haupt : MKnopfArt.zweit, icon: Icons.casino_rounded, onPressed: () => _hin(Wo.frei)),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              height: breit ? 340 : 216,
              child: Stack(
                children: [
                  const Positioned.fill(child: RepaintBoundary(child: CustomPaint(isComplex: true, painter: Hallenbild()))),
                  Positioned(
                    left: 12,
                    top: 12,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(color: const Color(0xFF0A0C14), borderRadius: BorderRadius.circular(5), border: Border.all(color: const Color(0xFF39405A), width: 2)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Klappen('${l.els_brett_gefasst.padRight(spalte)} ${'${stand.gefasst}'.padLeft(6)}', hoehe: h, von: ''),
                          const SizedBox(height: 3),
                          Klappen('${l.els_brett_km.padRight(spalte)} ${'${stand.kilometer}'.padLeft(6)}', hoehe: h, von: '', warte: 6, farbe: Bahn.gold),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Weichselwort(stand.ende ? l.els_gruss_ende : (stand.gefasst == 0 && stand.entwischt == 0 ? l.els_gruss_neu : l.els_gruss([l.els_gruss_0, l.els_gruss_1, l.els_gruss_2, l.els_gruss_3][(stand.gefasst + stand.entwischt) % 4]))),
          const SizedBox(height: 16),
          _zeile(Icons.today_rounded, 'heute', l.els_tagesjagd, sterne == 0 ? l.els_tagesjagd_text : l.els_tagesjagd_fertig, () => setState(() => _nimmAn(tagesauftrag(heute))), hinten: sterne == 0 ? null : Sterne(sterne, groesse: 22), farbe: Bahn.rot),
          _zeile(Icons.folder_copy_rounded, 'akten', l.els_akten, l.els_akten_stand(stand.kapitel, Auftrag.kapitelzahl), () => _hin(Wo.akten)),
          _zeile(Icons.casino_rounded, 'freie', l.els_frei, l.els_frei_text(stand.stufen), () => _hin(Wo.frei)),
          _zeile(Icons.inventory_2_rounded, 'regal', l.els_regal, l.els_regal_stand(stand.beute.length, v.staedte.length), () => _hin(Wo.regal)),
          _zeile(Icons.contact_page_rounded, 'kartei', l.els_kartei, l.els_kartei_stand(stand.kartei.length, v.bande.length), () => _hin(Wo.kartei)),
          _zeile(Icons.map_rounded, 'hallenkarte', l.els_karte, l.els_staedte_stand(stand.staedte.length, v.staedte.length), () => _hin(Wo.hallenkarte)),
          _zeile(Icons.auto_stories_rounded, 'buch', l.els_buch, l.els_buch_text, () => _hin(Wo.buch)),
        ],
      ),
    );
  }

  Widget _zeile(IconData icon, String key, String titel, String text, VoidCallback tu, {Widget? hinten, Color? farbe, bool leise = false}) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: Bildzeile.icon(icon, titel, text, key: ValueKey('els-$key'), hinten: hinten, farbe: farbe, leise: leise, onTap: leise ? null : () {
      Klang.instanz.spiele('karte', varianten: 3, laut: 0.7);
      tu();
    }),
  );

  Widget _akten(BuildContext context, Elsternvorrat v) {
    final l = L.of(context), stand = context.watch<MetaStore>().elstern;
    return Tischseite(
      key: const ValueKey('els-akten-seite'),
      titel: l.els_akten,
      text: l.els_akten_text,
      onZu: _zurueck,
      knoepfe: [_insDienstzimmer(context, art: MKnopfArt.zweit)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var k = 0; k < Auftrag.kapitelzahl; k++) ...[
            Padding(padding: EdgeInsets.only(top: k == 0 ? 0 : 14, bottom: 8), child: Text(stand.offen(k) ? '${k + 1}. ${v.geschichte[k].titel}' : l.els_kapitel_zu(k + 1), style: _ueber(context).copyWith(color: stand.offen(k) ? null : MFarben.von(context).papier.withValues(alpha: 0.5)))),
            if (stand.offen(k))
              for (var n = 0; n < Auftrag.jeKapitel; n++)
                () {
                  final a = Auftrag.kapitel(k, n), s = stand.sterneFuer(k, n), stadt = v.staedte[a.start]!;
                  return _zeile(s > 0 ? Icons.task_alt_rounded : Icons.train_rounded, 'fall-$k-$n', l.els_tatort(stadt.name), s > 0 ? grossVorn(stadt.beute.name) : l.els_offen_fall, () => _naechster(a), hinten: s == 0 ? null : Sterne(s, groesse: 22), farbe: s > 0 ? Bahn.gold : Bahn.rot);
                }(),
          ],
        ],
      ),
    );
  }

  Widget _frei(BuildContext context, Elsternvorrat v) {
    final l = L.of(context), stand = context.watch<MetaStore>().elstern;
    return Tischseite(
      key: const ValueKey('els-frei-seite'),
      titel: l.els_frei,
      text: l.els_frei_unter,
      onZu: _zurueck,
      knoepfe: [
        MKnopf(key: const ValueKey('els-frei-los'), text: l.els_auslosen, gross: true, icon: Icons.casino_rounded, onPressed: () => setState(() => _nimmAn(Auftrag.frei(saat: math.Random().nextInt(1 << 30), stufe: math.min(_stufe, stand.stufen))))),
        _insDienstzimmer(context, art: MKnopfArt.leise),
      ],
      child: Column(
        children: [
          for (final (i, s) in Stufe.alle.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Bildzeile.icon(
                i < stand.stufen ? Icons.train_rounded : Icons.lock_rounded,
                l.els_stufe(i + 1),
                i < stand.stufen ? [l.els_stufe_weg(s.staedte, s.leute), if (s.verkleidet > 0) l.els_stufe_verkleidet(s.verkleidet), if (s.helfer > 0) l.els_stufe_helfer(s.helfer)].join(' ') : l.els_stufe_zu(i),
                key: ValueKey('els-stufe-$i'),
                gewaehlt: _stufe == i + 1,
                leise: i >= stand.stufen,
                onTap: i >= stand.stufen
                    ? null
                    : () {
                        Klang.instanz.spiele('rasten', varianten: 3, laut: 0.6);
                        setState(() => _stufe = i + 1);
                      },
              ),
            ),
        ],
      ),
    );
  }

  Widget _regal(BuildContext context, Elsternvorrat v) {
    final l = L.of(context), stand = context.watch<MetaStore>().elstern;
    return Tischseite(
      key: const ValueKey('els-regal-seite'),
      titel: l.els_regal,
      text: l.els_regal_text,
      onZu: _zurueck,
      knoepfe: [_insDienstzimmer(context)],
      child: _Raster(
        fach: MRahmen.doppelseite(context) ? 124 : 76,
        rand: 6,
        bau: (g) => [
          for (final s in v.staedte.values)
            if (stand.beute.contains(s.id))
              () {
                void tu() {
                  Klang.instanz.spiele('karte', varianten: 3);
                  setState(() {
                    _stueck = s;
                    _wo = Wo.stueck;
                  });
                }

                return Semantics(
                  button: true,
                  label: '${s.beute.name}, ${s.name}',
                  excludeSemantics: true,
                  onTap: tu,
                  child: MTipp(key: ValueKey('els-stueck-knopf-${s.id}'), onTap: tu, child: _Fach(name: s.name, groesse: g, child: Beutebild(s.beute.was, groesse: g * 0.86))),
                );
              }()
            else
              Semantics(label: l.els_fehlt(s.name), excludeSemantics: true, child: _Fach(name: s.name, groesse: g, leer: true, child: Icon(Icons.question_mark_rounded, size: g * 0.4, color: const Color(0x55FFFFFF)))),
        ],
      ),
    );
  }

  Widget _kartei(BuildContext context, Elsternvorrat v) {
    final l = L.of(context), stand = context.watch<MetaStore>().elstern, breit = MRahmen.doppelseite(context);
    return Tischseite(
      key: const ValueKey('els-kartei-seite'),
      titel: l.els_kartei,
      text: l.els_kartei_text,
      onZu: _zurueck,
      knoepfe: [_insDienstzimmer(context)],
      child: _Raster(
        fach: breit ? 124 : 100,
        bau: (g) => [
          for (final e in v.bande)
            () {
              final da = stand.kartei.contains(e.nr);
              void tu() {
                Klang.instanz.spiele('karte', varianten: 3);
                setState(() {
                  _person = e;
                  _wo = Wo.person;
                });
              }

              return Semantics(
                button: true,
                label: da ? l.els_gefasst_name(e.name) : e.name,
                excludeSemantics: true,
                onTap: tu,
                child: MTipp(
                  key: ValueKey('els-kartei-${e.nr}'),
                  onTap: tu,
                  child: Container(
                    width: g,
                    padding: const EdgeInsets.fromLTRB(5, 5, 5, 6),
                    decoration: BoxDecoration(color: Bahn.papier, borderRadius: BorderRadius.circular(6)),
                    child: Column(
                      children: [
                        Stack(
                          children: [
                            ClipRRect(borderRadius: BorderRadius.circular(4), child: ColoredBox(color: const Color(0xFFB9CBE4), child: Elsternkopf(e, groesse: g - 10))),
                            if (da) Positioned(right: 0, bottom: 2, child: Transform.rotate(angle: -0.2, child: Container(padding: const EdgeInsets.fromLTRB(5, 2, 5, 2), decoration: BoxDecoration(color: const Color(0xE6FBF4E2), border: Border.all(color: Bahn.rot, width: 2), borderRadius: BorderRadius.circular(3)), child: Text(l.els_gefasst_stempel, style: MRohSchrift.marke.copyWith(fontSize: breit ? 12 : 10, height: 1.05, color: Bahn.rot))))),
                          ],
                        ),
                        const SizedBox(height: 4),
                        FittedBox(child: Text(e.name.split(' ').last, maxLines: 1, style: MDruckSchrift.text.copyWith(fontSize: 16, height: 1.1, fontWeight: FontWeight.w800, color: Bahn.tinte))),
                      ],
                    ),
                  ),
                ),
              );
            }(),
        ],
      ),
    );
  }

  Widget _buch(BuildContext context, Elsternvorrat v) {
    final l = L.of(context), stand = context.watch<MetaStore>().elstern;
    return Tischseite(
      key: const ValueKey('els-buch-seite'),
      titel: l.els_buch,
      text: l.els_buch_text,
      onZu: _zurueck,
      knoepfe: [_insDienstzimmer(context)],
      child: Column(
        children: [
          for (final (i, s) in v.geschichte.indexed)
            if (i < stand.gelesen && (i < Auftrag.kapitelzahl || stand.ende)) _zeile(Icons.auto_stories_rounded, 'blatt-$i', s.titel, '', () => setState(() => _schlagAuf(i))) else _zeile(Icons.lock_rounded, 'blatt-$i', l.els_blatt_zu(i + 1), i == stand.gelesen ? l.els_blatt_zu_text : '', () {}, leise: true),
        ],
      ),
    );
  }

  Widget _blatt(BuildContext context, Elsternvorrat v) {
    final l = L.of(context), s = v.geschichte[_seite], ende = _seite == Auftrag.kapitelzahl, danach = _danach;
    return Tischseite(
      key: ValueKey('els-blatt-seite-$_seite'),
      marke: ende ? l.els_buch : l.els_blatt(_seite + 1, Auftrag.kapitelzahl),
      titel: s.titel,
      onZu: _zurueck,
      knoepfe: [
        if (danach != null) MKnopf(key: const ValueKey('els-zum-auftrag'), text: l.els_zum_auftrag, gross: true, icon: Icons.outgoing_mail, onPressed: () => setState(() {
          _danach = null;
          _nimmAn(danach);
        })),
        _insDienstzimmer(context, art: danach == null ? MKnopfArt.haupt : MKnopfArt.leise),
      ],
      child: Durchsage(
        zeilen: [for (final a in s.absaetze) (null, a)],
        nach: const Duration(milliseconds: 700),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [for (final a in s.absaetze) Padding(padding: const EdgeInsets.only(bottom: 12), child: Blatt(rand: Bahn.blau, child: Text(a, style: papierschrift(context, plus: 1))))],
        ),
      ),
    );
  }

  // --- Auftrag und Ende ---

  Widget _auftrag(BuildContext context, Elsternvorrat v) {
    final l = L.of(context), a = _angeboten!, f = _angebot!, stadt = v.staedte[f.weg.first.stadt]!, r = f.regeln, s = papierschrift(context);
    final hinweise = [if (a.kapitel == 0 && a.art == Auftragsart.kapitel && a.nummer == 0) ...[l.els_regel_1, l.els_regel_2, l.els_regel_3], if (r.verkleidet > 0) l.els_stufe_verkleidet(r.verkleidet), if (r.helfer > 0) l.els_stufe_helfer(r.helfer)];
    return Tischseite(
      key: const ValueKey('els-auftrag-seite'),
      marke: a.tag == null ? _auftragsname(l, a) : '${l.els_tagesjagd}, ${DateFormat.MMMMd(sprache.value).format(DateTime.parse(a.tag!))}',
      titel: l.els_tatort(stadt.name),
      text: jagd == null ? null : l.els_alte_endet,
      onZu: _zurueck,
      knoepfe: [MKnopf(key: const ValueKey('els-los'), text: l.els_hinfahren, gross: true, icon: Icons.train_rounded, onPressed: losFahren), _insDienstzimmer(context, art: MKnopfArt.leise)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Weichselwort(v.rede('zentrale start', f.saat, {'beute': stadt.beute.name, 'stadt': stadt.name})),
          const SizedBox(height: 12),
          Beuteblatt(stadt),
          const SizedBox(height: 12),
          Blatt(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.els_frist(tagname(l, f.frist), Uhr.schreibe(f.frist)), style: s.copyWith(fontWeight: FontWeight.w800)),
                for (final h in hinweise) Padding(padding: const EdgeInsets.only(top: 5), child: Text(h, style: s)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _loese(BuildContext context) {
    final w = _werkstatt!, f = _fund!;
    return Scaffold(
      backgroundColor: MFarben.von(context).grund,
      body: HandgriffSzene(
        key: ValueKey('els-aufgabe-${f.saat}'),
        szene: w.baue(_v!.fundarten[f.art], f.saat, 1 + jagd!.fall.stufe ~/ 2),
        leute: (id) => switch (w.leute[id]) { null => null, final p => (name: p.name, rolle: p.text, look: p.look) },
        stand: _fundstand,
        onStand: (s) => _fundstand = s,
        onZurueck: () => _hin(Wo.zeuge),
        onFertig: (_) => _fundGeloest(),
      ),
    );
  }

  Widget _verpasst(BuildContext context, Elsternvorrat v) {
    final l = L.of(context), j = jagd!, n = j.notizen.last;
    return Tischseite(
      key: const ValueKey('els-verpasst'),
      marke: v.staedte[j.stadt]!.name,
      titel: l.els_verpasst,
      onZu: _zurueck,
      knoepfe: [MKnopf(key: const ValueKey('els-hinterher'), text: l.els_tafel, gross: true, icon: Icons.departure_board_rounded, onPressed: () => _hin(Wo.tafel)), MKnopf(key: const ValueKey('els-verpasst-stadt'), text: l.els_in_die_stadt, art: MKnopfArt.leise, icon: Icons.arrow_back_rounded, onPressed: _zurueck)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(borderRadius: BorderRadius.circular(8), child: SizedBox(height: MRahmen.doppelseite(context) ? 320 : 210, child: TweenAnimationBuilder<double>(tween: Tween(begin: 0, end: 1), duration: const Duration(milliseconds: 2600), curve: Curves.easeInCubic, builder: (_, t, _) => CustomPaint(painter: Hallenbild(elster: false, weg: t))))),
          const SizedBox(height: 14),
          Weichselwort(l.els_verpasst_text, miene: PortraitStimmung.traurig),
          const SizedBox(height: 12),
          if (n.art == Notizart.abteil) Notizzettel(n, vorrat: v),
        ],
      ),
    );
  }

  Widget _gefasst(BuildContext context, Elsternvorrat v) {
    final l = L.of(context), j = jagd!, a = auftrag!, wer = v.bande[j.fall.dieb], tatort = v.staedte[j.fall.weg.first.stadt]!, stand = context.watch<MetaStore>().elstern, s = papierschrift(context), text = _text(context);
    final kapitelfertig = a.art == Auftragsart.kapitel && stand.geschafft(a.kapitel), naechster = a.art == Auftragsart.kapitel ? stand.naechster : null, dauerText = _dauer(l, j.zeit - Fall.anfang);
    return Tischseite(
      key: const ValueKey('els-gefasst'),
      marke: _auftragsname(l, a),
      titel: l.els_gefasst,
      onZu: _zurueck,
      knoepfe: [
        if (naechster != null) MKnopf(key: const ValueKey('els-gleich-weiter'), text: kapitelfertig && naechster.nummer == 0 ? l.els_neues_kapitel(naechster.kapitel + 1) : l.els_naechster(naechster.kapitel + 1), gross: true, icon: Icons.outgoing_mail, onPressed: () {
          jagd = auftrag = null;
          _naechster(naechster);
        }),
        if (a.art == Auftragsart.kapitel && stand.alles && !stand.ende) MKnopf(key: const ValueKey('els-gefasst-halt'), text: l.els_halt, gross: true, icon: Icons.schedule_rounded, onPressed: () => setState(() {
          jagd = auftrag = null;
          _wo = Wo.halt;
        })),
        if (a.art == Auftragsart.frei) MKnopf(key: const ValueKey('els-noch-eine'), text: l.els_noch_eine, gross: true, icon: Icons.casino_rounded, onPressed: () => setState(() {
          jagd = auftrag = null;
          _nimmAn(Auftrag.frei(saat: math.Random().nextInt(1 << 30), stufe: a.stufe));
        })),
        if (a.art != Auftragsart.kapitel)
          Builder(
            builder: (knopf) => MKnopf(
              key: const ValueKey('els-verschicken'),
              text: l.els_verschicken,
              art: MKnopfArt.zweit,
              icon: Icons.ios_share_rounded,
              onPressed: () => gibWeiter(knopf, '${l.els_verschicken_text(tatort.name, v.staedte[j.stadt]!.name, dauerText, '★' * j.sterne + '☆' * (3 - j.sterne))}\n${spielAdresse(a.tag == null ? '/elstern?los=${a.saat}-${a.stufe}' : '/elstern?tag=${a.tag}')}', betreff: l.els_titel),
            ),
          ),
        _insDienstzimmer(context, art: naechster == null && a.art == Auftragsart.kapitel && stand.ende ? MKnopfArt.haupt : MKnopfArt.leise),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(child: Sterne(j.sterne, groesse: 54)),
          const SizedBox(height: 4),
          Text(l.els_gefasst_in(v.staedte[j.stadt]!.name, dauerText, _kilometer), textAlign: TextAlign.center, style: text),
          const SizedBox(height: 14),
          Durchsage(
            zeilen: [(elsternstimme(wer), _neueElster ? wer.gestaendnis : v.rede('erwischt', j.fall.saat)), ('weichsel', v.rede('zentrale gut', j.fall.saat ~/ 7, {'stadt': tatort.name}))],
            nach: const Duration(milliseconds: 2400),
            ruhe: elsternruhe,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Karteiblatt(wer, gestaendnis: _neueElster, stumm: true),
                if (!_neueElster) ...[const SizedBox(height: 10), Blatt(rand: Bahn.rot, child: Text(v.rede('erwischt', j.fall.saat), style: s))],
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(_neueBeute ? l.els_beute_neu : l.els_beute_zurueck, style: _ueber(context)),
          const SizedBox(height: 8),
          Beuteblatt(tatort),
          const SizedBox(height: 14),
          Weichselwort(v.rede('zentrale gut', j.fall.saat ~/ 7, {'stadt': tatort.name}), stumm: true),
        ],
      ),
    );
  }

  String _dauer(L l, int minuten) => l.els_tage_stunden(minuten ~/ Uhr.tag, minuten % Uhr.tag ~/ 60);

  Widget _entwischt(BuildContext context, Elsternvorrat v) {
    final l = L.of(context), j = jagd!, a = auftrag!, wer = v.bande[j.fall.dieb];
    return Tischseite(
      key: const ValueKey('els-entwischt'),
      marke: _auftragsname(l, a),
      titel: l.els_entwischt,
      onZu: _zurueck,
      knoepfe: [
        MKnopf(key: const ValueKey('els-nochmal'), text: l.els_nochmal, gross: true, icon: Icons.replay_rounded, onPressed: () => setState(() {
          jagd = auftrag = null;
          _nimmAn(a);
        })),
        _insDienstzimmer(context, art: MKnopfArt.zweit),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Weichselwort(v.rede('zentrale schlecht', j.fall.saat), miene: PortraitStimmung.traurig),
          const SizedBox(height: 14),
          Text(l.els_so_war_es, style: _ueber(context)),
          const SizedBox(height: 8),
          Blatt(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.els_es_war(wer.name), style: papierschrift(context).copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                for (final h in j.fall.weg)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      children: [
                        Icon(j.route.contains(h.stadt) ? Icons.check_circle_rounded : Icons.circle_outlined, size: 22, color: j.route.contains(h.stadt) ? Bahn.gruen : Bahn.rot),
                        const SizedBox(width: 10),
                        Expanded(child: Text(v.staedte[h.stadt]!.name, style: papierschrift(context))),
                        Text('${tagname(l, h.ab)} ${Uhr.schreibe(h.ab)}', style: papierschrift(context).copyWith(fontSize: 15.5, color: const Color(0xFF6B5A35))),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// So viele Fächer nebeneinander, wie hineinpassen, und alle zusammen so breit wie die Seite.
class _Raster extends StatelessWidget {
  const _Raster({required this.fach, this.rand = 0, required this.bau});

  /// Schmaler wird kein Fach. [rand] kommt bei jedem noch dazu.
  final double fach, rand;
  final List<Widget> Function(double breite) bau;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, c) {
      final n = math.max(1, (c.maxWidth + 9) ~/ (fach + rand + 9));
      return Wrap(spacing: 9, runSpacing: 9, children: bau(((c.maxWidth - 9 * (n - 1)) / n - rand).floorToDouble()));
    },
  );
}

class _Fach extends StatelessWidget {
  const _Fach({required this.name, required this.groesse, required this.child, this.leer = false});
  final String name;
  final double groesse;
  final Widget child;
  final bool leer;

  @override
  Widget build(BuildContext context) => Container(
    width: groesse + 6,
    padding: const EdgeInsets.fromLTRB(3, 3, 3, 5),
    decoration: BoxDecoration(color: leer ? const Color(0x33FFFFFF) : Bahn.papier, borderRadius: BorderRadius.circular(6)),
    child: Column(
      children: [
        Container(width: groesse, height: groesse, alignment: Alignment.center, decoration: BoxDecoration(color: leer ? const Color(0x33000000) : Bahn.blau, borderRadius: BorderRadius.circular(4)), child: child),
        const SizedBox(height: 4),
        FittedBox(child: Text(name, maxLines: 1, style: MDruckSchrift.text.copyWith(fontSize: 14.5, height: 1.1, fontWeight: FontWeight.w800, color: leer ? const Color(0xAAFFFFFF) : Bahn.tinte))),
      ],
    ),
  );
}
