import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../alibi/auftritt.dart' show Bedenkzeit;
import '../alibi/stuhlreihe.dart';
import '../alibi/teile.dart' show Tischseite;
import '../alibi/vorrat.dart';
import '../app/wartebild.dart';
import '../detektei/filmplakat.dart' show Filmtitel;
import '../detektei/programm.dart';
import '../ermittlung/gemeinsam/partyspiel.dart';
import '../kabinett/siegerehrung.dart' show Brustbild;
import '../kasse/angebot.dart';
import '../kasse/karte.dart';
import '../kasse/kasse_seite.dart' show kartendruck;
import '../klang/klang.dart';
import '../klang/regie.dart';
import '../klang/szenenstimmen.dart';
import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../maulwurf/vorrat.dart' show Grossetafel, Maulwurfvorrat;
import '../meta/meta_store.dart';
import '../stil/stil.dart';
import 'abendbild.dart';
import 'buch.dart';
import 'feier.dart';
import 'melden.dart';
import 'pokal.dart';
import 'stand.dart';
import 'vorrat.dart';
import 'wand.dart';
import 'zimmer.dart';

enum _Wo { zimmer, wer, wahl, fremd, pokalgang, rede, klatschen, beifall, neues, buch, leute, vorhaben, pokal }

/// „Die Stammrunde“ (Route `/stammrunde`): das Hinterzimmer, in dem alle Partyspiele zusammenlaufen. Hier sagt man, wer
/// heute da ist, sucht das nächste Spiel aus und sieht den Pokal wandern.
class StammrundeSeite extends StatefulWidget {
  const StammrundeSeite({super.key, required this.zurueck, this.spiel, this.tafel, this.vorrat, this.saat});
  final String zurueck;

  /// Kommt von diesem Spiel und sagt gleich, wer gewonnen hat; siehe [nachgefragt].
  final String? spiel;

  /// Nur für Tests und Bilder.
  final Alibivorrat? tafel;
  final Stammrundenvorrat? vorrat;
  final int? saat;

  @override
  State<StammrundeSeite> createState() => StammrundeSeiteState();
}

class StammrundeSeiteState extends State<StammrundeSeite> with Inhaltholer<StammrundeSeite>, SingleTickerProviderStateMixin {
  Alibivorrat? _tafel;
  Stammrundenvorrat? _v;
  Programm? _programm;
  late final MetaStore _meta = context.read<MetaStore>();
  late final _flug = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
  late final _zufall = math.Random(widget.saat);
  late int _spruch = _zufall.nextInt(1 << 16), _saat = _zufall.nextInt(1 << 30);
  late final int _redesaat = _zufall.nextInt(1 << 30);

  _Wo _wo = _Wo.zimmer;

  /// Bis hierher war das Buch vor dieser Feier gefeiert.
  int _vorher = 0;
  int? _beifall;

  // Wer heute da ist.
  Set<String> _dabei = {};
  List<Stuhl> _neue = [];
  final _name = TextEditingController(), _fremdname = TextEditingController();
  Set<String> _sieger = {};
  bool _zusammen = false;

  // Was gespielt wird.
  bool _jeder = false;
  String? _reisst;
  final _gesehen = <String>{};

  Stammrundenstand get _stand => _meta.stammrunde;

  // Willibald Zwirn redet, sobald man hereinkommt, jeden Satz nur einmal.
  final _stimmen = Szenenstimmen(const ['stammrunde']);
  String? _gesagt;
  double _druck = -1;

  void _sagt(String satz) {
    if (satz == _gesagt) return;
    _gesagt = satz;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _wo == _Wo.zimmer) _stimmen.sprich('zwirn', satz);
    });
  }

  /// Je mehr im Zimmer steht, desto näher rückt die Kapelle.
  void _spielt() {
    final druck = _stand.lauf.geschafft.length / Vorhaben.values.length;
    if (druck != _druck) Musikregie.instanz.spieldruck(_druck = druck);
  }

  @override
  void initState() {
    super.initState();
    if ((widget.tafel, widget.vorrat) case (final a?, final v?)) {
      _tafel = a;
      _v = v;
      _beginne();
      unawaited(Programm.laden().then((p) => mounted ? setState(() => _programm = p) : null));
    } else {
      hole(() async {
        final s = sprache.value;
        final (a, m, v, p) = await (Alibivorrat.laden(s), Maulwurfvorrat.laden(s), Stammrundenvorrat.laden(s), Programm.laden()).wait;
        if (!mounted) return;
        setState(() {
          _tafel = Grossetafel(a, m);
          _v = v;
          _programm = p;
          _beginne();
        });
      });
    }
  }

  /// Kam seit dem letzten Besuch heute etwas dazu, wird erst einmal gefeiert.
  void _beginne() {
    final s = _stand, neu = s.runden.length > s.gefeiert, letzte = s.runden.lastOrNull;
    _vorher = s.gefeiert;
    if (_offenesSpiel != null) {
      if (s.heute(rundentag).length >= 2) {
        _wo = _Wo.fremd;
      } else {
        _waehleLeute();
        _wo = _Wo.wer;
      }
      return;
    }
    if (!neu) return;
    scheduleMicrotask(() => _meta.stammrunde.merkeGefeiert(s.runden.length));
    if (letzte!.tag == rundentag) _feiere();
  }

  void _feiere() {
    _wo = _Wo.pokalgang;
    _flug.value = 0;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final g = _letzterGang;
      Klang.instanz.spiele(g == null ? (_stand.runden.last.geschafft ?? true ? 'erfolg' : 'pech') : 'bunt_tusch', laut: 0.7);
      if (MediaQuery.disableAnimationsOf(context) || g == null || g.verteidigt) {
        _flug.value = 1;
        if (g != null) Klang.instanz.spiele('stamm_pokal_steht', laut: 0.7, nach: const Duration(milliseconds: 500));
      } else {
        // Je mehr am Pokal hängt, desto lauter klimpert er unterwegs.
        Klang.instanz.spiele('stamm_pokal', laut: 0.45 + 0.5 * (g.dinge / 20).clamp(0.0, 1.0));
        unawaited(_flug.forward().orCancel.then((_) => Klang.instanz.spiele('stamm_pokal_steht', laut: 0.8), onError: (_) {}));
      }
    });
  }

  @override
  void dispose() {
    _stimmen.dispose();
    _flug.dispose();
    _name.dispose();
    _fremdname.dispose();
    for (final p in _neue) {
      p.name.dispose();
    }
    super.dispose();
  }

  Pokalgang? get _letzterGang => _stand.lauf.gangVon(_stand.runden.length - 1);
  List<Vorhaben> get _geschafft => [for (final MapEntry(:key, :value) in _stand.lauf.geschafft.entries) if (value >= _vorher) key];

  void _geh(_Wo wo) {
    MFokus.loslassen();
    _stimmen.still();
    Klang.instanz.spiele(wo == _Wo.pokal ? 'stamm_pokal' : 'blatt', laut: 0.6);
    setState(() => _wo = wo);
  }

  void _zurueck() => switch (_wo) {
    _Wo.zimmer => context.go(widget.zurueck),
    _ => _geh(_Wo.zimmer),
  };

  // --- Wer ist da? ---

  void _frageWer() {
    _waehleLeute();
    _geh(_Wo.wer);
  }

  void _waehleLeute() {
    final s = _stand, heute = s.heute(rundentag);
    for (final p in _neue) {
      p.name.dispose();
    }
    _dabei = {for (final p in heute.isNotEmpty ? heute : (s.runden.isEmpty ? s.aktive : [for (final id in s.runden.last.leute) ?s.wer(id)])) if (!p.ruht) p.id};
    // Beim ersten Mal sitzen schon die da, die zuletzt irgendwo zusammen gespielt haben.
    _neue = s.aktive.isEmpty ? Stuhlreihe.zuletzt(_tafel!, _meta.alibi.leute, mindestens: 2, hoechstens: Hinterzimmer.plaetze) : [];
    _name.text = s.name;
  }

  int get _zahl => _dabei.length + _neue.length;

  void _setze() {
    final s = _stand, neue = Stuhlreihe.leute(_tafel!, _neue), name = _name.text.trim();
    if (name != s.name) s.nenne(name);
    _meta.stammrunde.merkeHeute(rundentag, [
      for (final p in s.aktive)
        if (_dabei.contains(p.id)) (name: p.name, look: p.look),
      for (final (gast, name) in neue) (name: name, look: _tafel!.leute[gast]!.look),
    ]);
    Klang.instanz.spiele('regung_stuhl', laut: 0.7);
    _mische();
    _geh(_offenesSpiel != null ? _Wo.fremd : _Wo.wahl);
  }

  // --- Was wird gespielt? ---

  void _mische() {
    _gesehen.clear();
    _reisst = null;
    _saat++;
  }

  /// Wer beim letzten Spiel hinten lag, sucht aus. Vor dem ersten ist es, wer am längsten auf den Pokal wartet.
  Mitglied _waehlt(List<Mitglied> da) {
    final s = _stand, letzte = s.rundenAm(rundentag).lastOrNull, hinten = letzte == null || letzte.sieger.isEmpty ? null : [for (final id in letzte.leute.reversed) ?da.where((m) => m.id == id && !letzte.sieger.contains(id)).firstOrNull].firstOrNull;
    if (hinten != null) return hinten;
    int zuletzt(Mitglied m) => s.lauf.gaenge.lastIndexWhere((g) => g.wer == m.id);
    return da.reduce((a, b) => zuletzt(b) < zuletzt(a) ? b : a);
  }

  Wunsch _wunsch(int leute) => Wunsch(leute: leute.clamp(1, Wunsch.viele), jeder: _jeder);

  List<Angebot> _karten(int leute) {
    final p = _programm;
    if (p == null) return const [];
    final akten = {for (final a in p.akten) a.id: a.maxRollen ?? 8}, gespielt = _stand.lauf.arten;
    List<Angebot> lege() => Kassenbuch.lege(_wunsch(leute), [for (final a in Kassenbuch.alle(akten)) if (a.womit != Womit.allein) a], saat: _saat, gesehen: _gesehen, neu: (f) => !gespielt.contains(f) && !akten.containsKey(f), akten: akten.keys.toSet());
    final jetzt = lege();
    if (jetzt.length >= 3 || _gesehen.isEmpty) return jetzt;
    _gesehen.clear();
    return lege();
  }

  /// Setzt die Runde in allen Spielen an den Tisch, damit niemand die Namen noch einmal eintippt.
  void _spiele(Angebot a, Filmtitel f, List<Mitglied> da) {
    final tafel = _tafel!, frei = [...tafel.leute.keys], alibi = _meta.alibi;
    String gesicht(Mitglied m) {
      final eigenes = frei.where((g) => '${tafel.leute[g]!.look.toJson()}' == '${m.look.toJson()}').firstOrNull ?? frei.first;
      frei.remove(eigenes);
      return eigenes;
    }

    alibi.merkeTisch([for (final m in da.take(tafel.leute.length)) (gesicht(m), m.name)], alibi.runden, alibi.arten);
    _meta.merkeGespielt(a.film);
    a.weg == null ? f.spielen() : context.go(a.zu(da.length)!);
  }

  // --- Ein Spiel von draußen ---

  /// Das Spiel, das noch auf seinen Eintrag wartet.
  late String? _offenesSpiel = nachgefragt.contains(widget.spiel) ? widget.spiel : null;

  void _frageFremd() {
    _offenesSpiel = null;
    _sieger = {};
    _zusammen = false;
    _fremdname.clear();
    _geh(_Wo.fremd);
  }

  void _trageFremdesEin(List<Mitglied> da) {
    final l = L.of(context), name = _fremdname.text.trim(), spiel = _offenesSpiel;
    _offenesSpiel = null;
    final leute = [for (final m in da) if (_sieger.contains(m.id)) m, for (final m in da) if (!_sieger.contains(m.id)) m];
    MFokus.loslassen();
    _vorher = _stand.runden.length;
    _stand.trageEin(tag: rundentag, stunde: rundenuhr().hour, spiel: spiel ?? Spielrunde.fremd, titel: spiel != null ? null : (name.isEmpty ? l.stamm_fremd_ohne : name), leute: [for (final m in leute) (name: m.name, look: m.look)], sieger: [for (var i = 0; i < _sieger.length; i++) i], geschafft: _zusammen ? true : null);
    _meta.stammrunde.merkeGefeiert(_stand.runden.length);
    setState(_feiere);
  }

  // --- Namen ---

  String _spielname(Spielrunde r) => r.titel ?? _artname(r.spiel);
  String _artname(String spiel) {
    final l = L.of(context);
    return switch (spiel) {
      Spielrunde.fremd => l.stamm_fremd_ohne,
      'gesucht' => l.gesucht_titel,
      'butler' => l.but_titel,
      'hotel' => l.hotel_titel,
      'krimi' => l.stamm_spiel_krimi,
      _ => Partyspiel.von(spiel)?.titel(l) ?? spiel,
    };
  }

  // --- Seiten ---

  @override
  Widget build(BuildContext context) => MZurueck(
    onZurueck: _zurueck,
    child: AkteThema(akte: 'stammrunde', child: Builder(builder: _inhalt)),
  );

  Widget _inhalt(BuildContext context) {
    final v = _v;
    if (v == null) return wartebild(() => context.go(widget.zurueck));
    context.watch<MetaStore>();
    _spielt();
    final l = L.of(context), s = _stand, da = s.heute(rundentag);
    // Ist über Nacht niemand mehr da, geht es im leeren Zimmer weiter.
    final wo = da.length < 2 && const {_Wo.wahl, _Wo.fremd}.contains(_wo) ? _Wo.zimmer : _wo;
    final zurueck = MKnopf(key: const ValueKey('stamm-zurueck'), text: l.stamm_zurueck, art: MKnopfArt.zweit, icon: Icons.meeting_room_rounded, onPressed: () => _geh(_Wo.zimmer));
    return KeyedSubtree(
      key: ValueKey(wo),
      child: switch (wo) {
        _Wo.zimmer => _zimmer(context, v, s, da),
        _Wo.wer => _wer(context, s),
        _Wo.wahl => _wahl(context, s, da),
        _Wo.fremd => _fremd(context, da),
        _Wo.pokalgang || _Wo.rede || _Wo.klatschen || _Wo.beifall || _Wo.neues => _feier(context, v, s, da),
        _Wo.buch => _blatt(titel: l.stamm_buch, text: l.stamm_buch_text, knoepfe: [zurueck], child: Buchseiten(buch: Protokollbuch(v, s.lauf, s.nameVon, _spielname), stimmen: _stimmen)),
        _Wo.leute => _blatt(
          titel: l.stamm_leute,
          text: l.stamm_leute_text,
          knoepfe: [zurueck],
          child: Leutewand(stand: s, vorrat: v, spielname: _artname, onRuhe: (m) => s.aendere(m.mit(ruht: !m.ruht))),
        ),
        _Wo.vorhaben => _blatt(titel: l.stamm_vorhaben, text: l.stamm_vorhaben_text(s.lauf.geschafft.length, Vorhaben.values.length), knoepfe: [zurueck], child: Vorhabenwand(lauf: s.lauf, vorrat: v)),
        _Wo.pokal => _blatt(titel: l.stamm_pokal, text: s.lauf.halter == null ? l.stamm_pokal_frei : l.stamm_pokal_bei(s.nameVon(s.lauf.halter!)), knoepfe: [zurueck], child: Pokalvitrine(stand: s, vorrat: v)),
      },
    );
  }

  Widget _blatt({required String titel, String? text, required List<Widget> knoepfe, required Widget child}) => Tischseite(marke: L.of(context).stamm_titel, titel: titel, text: text, knoepfe: knoepfe, onZu: _zurueck, child: child);

  /// Wer im Bild am Tisch sitzt: die von heute, sonst die Treuesten.
  List<Mitglied> _amTisch(Stammrundenstand s, List<Mitglied> da) => da.isNotEmpty ? da : s.aktive.take(9).toList();

  Widget _bild(Stammrundenstand s, List<Mitglied> da, {Animation<double>? flug, String? vorher}) =>
      Zimmerblick(da: {...s.lauf.geschafft.keys}, leute: _amTisch(s, da), halter: s.lauf.halter, dinge: s.lauf.dinge, name: s.name, flug: flug, vorher: vorher);

  String _zwirn(Stammrundenvorrat v, Stammrundenstand s, List<Mitglied> da) {
    final heute = s.rundenAm(rundentag).length, letzte = s.runden.lastOrNull;
    final fach = switch (true) {
      _ when s.lauf.geschafft.containsKey(Vorhaben.stuhl) => 'stuhl',
      _ when letzte == null && da.isEmpty => 'leer',
      _ when heute > 0 => 'weiter',
      _ when da.isNotEmpty => 'heute',
      _ when letzte != null && DateTime.parse(rundentag).difference(DateTime.parse(letzte.tag)).inDays > 20 => 'lange',
      _ => 'wieder',
    };
    final reihe = v.zwirn[fach]!;
    return reihe[_spruch % reihe.length];
  }

  Widget _zimmer(BuildContext context, Stammrundenvorrat v, Stammrundenstand s, List<Mitglied> da) {
    final l = L.of(context), heute = s.rundenAm(rundentag), drin = da.length >= 2, zwirn = _zwirn(v, s, da);
    _sagt(zwirn);
    final breit = MRahmen.doppelseite(context), neben = [
      if (drin) ...[
        MKnopf(key: const ValueKey('stamm-fremd'), text: l.stamm_fremd, art: MKnopfArt.zweit, icon: Icons.extension_rounded, onPressed: _frageFremd),
        if (heute.isNotEmpty)
          MKnopf(
            key: const ValueKey('stamm-bild'),
            text: l.stamm_bild,
            art: MKnopfArt.zweit,
            icon: Icons.photo_camera_rounded,
            onPressed: () => unawaited(zeigeAbendbild(context, stand: s, leute: da, runden: heute, titel: _spielname, vorrat: v)),
          ),
        MKnopf(key: const ValueKey('stamm-umsetzen'), text: l.stamm_umsetzen, art: MKnopfArt.leise, onPressed: _frageWer),
        MKnopf(
          key: const ValueKey('stamm-schluss'),
          text: l.stamm_schluss,
          art: MKnopfArt.leise,
          onPressed: () {
            _spruch++;
            Klang.instanz.spiele('tuer', laut: 0.6);
            s.schlussFuerHeute();
          },
        ),
      ],
    ];
    return Tischseite(
      key: const ValueKey('stamm-zimmer'),
      marke: s.name.isEmpty ? null : l.stamm_titel,
      titel: s.name.isEmpty ? l.stamm_titel : s.name,
      text: zwirn,
      onZu: _zurueck,
      knoepfe: [
        if (drin)
          MKnopf(
            key: const ValueKey('stamm-was'),
            text: l.stamm_was,
            icon: Icons.casino_rounded,
            gross: true,
            onPressed: () {
              _mische();
              _geh(_Wo.wahl);
            },
          )
        else
          MKnopf(key: const ValueKey('stamm-wer'), text: l.stamm_wer, icon: Icons.event_seat_rounded, gross: true, onPressed: _frageWer),
        if (breit) ...neben,
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _bild(s, da),
          if (!breit && drin) ...[const SizedBox(height: MMass.s12), Wrap(spacing: 8, runSpacing: 8, children: neben)],
          const SizedBox(height: MMass.s16),
          _Tueren(
            tueren: [
              (id: 'buch', titel: l.stamm_buch, text: s.runden.isEmpty ? l.stamm_buch_leer : l.stamm_plakat_stand(s.runden.length), bild: const Icon(Icons.menu_book_rounded, size: 40), tun: () => _geh(_Wo.buch)),
              (id: 'pokal', titel: l.stamm_pokal, text: s.lauf.halter == null ? l.stamm_pokal_frei : l.stamm_pokal_bei(s.nameVon(s.lauf.halter!)), bild: Pokalbild(dinge: s.lauf.dinge, breite: 46), tun: () => _geh(_Wo.pokal)),
              (id: 'vorhaben', titel: l.stamm_vorhaben, text: l.stamm_vorhaben_text(s.lauf.geschafft.length, Vorhaben.values.length), bild: const Icon(Icons.checklist_rounded, size: 40), tun: () => _geh(_Wo.vorhaben)),
              if (s.mitglieder.isNotEmpty) (id: 'leute', titel: l.stamm_leute, text: v.reihe(switch (s.aktive) { final a when a.length <= 4 => [for (final m in a) m.name], final a => [for (final m in a.take(3)) m.name, l.stamm_weitere(a.length - 3)] }), bild: const Icon(Icons.badge_rounded, size: 40), tun: () => _geh(_Wo.leute)),
            ],
          ),
          if (s.runden.isEmpty) ...[
            const SizedBox(height: MMass.s20),
            for (final t in [l.stamm_1, l.stamm_2, l.stamm_3])
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(t, style: MSchrift.von(context).text.copyWith(fontSize: MRahmen.doppelseite(context) ? 19 : 16.5, height: 1.32)),
              ),
          ],
          const SizedBox(height: MMass.s20),
        ],
      ),
    );
  }

  Widget _wer(BuildContext context, Stammrundenstand s) {
    final l = L.of(context), f = MFarben.von(context), schrift = MSchrift.von(context), breit = MRahmen.doppelseite(context), aktive = s.aktive, erste = aktive.isEmpty;
    final ueber = schrift.ueberschrift.copyWith(fontSize: breit ? 28 : 23, height: 1.15), text = schrift.text.copyWith(fontSize: breit ? 19 : 16.5, height: 1.3);
    return _blatt(
      titel: l.stamm_wer,
      text: erste ? l.stamm_wer_erste : l.stamm_wer_text,
      knoepfe: [MKnopf(key: const ValueKey('stamm-sitzen'), text: _zahl < 2 ? l.stamm_mehr_leute : l.stamm_sitzen, icon: Icons.check_rounded, gross: true, onPressed: _zahl < 2 || _zahl > Hinterzimmer.plaetze ? null : _setze)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!erste) ...[
            LayoutBuilder(
              builder: (context, box) {
                final spalten = box.maxWidth > 700 ? 5 : 3, b = (box.maxWidth - (spalten - 1) * 10) / spalten;
                return Wrap(spacing: 10, runSpacing: 12, children: [for (final m in aktive) SizedBox(width: b, child: _platz(context, m, b, text))]);
              },
            ),
            const SizedBox(height: MMass.s12),
            Text(l.stamm_zahl(_zahl), style: text.copyWith(color: f.akzentHell)),
            const SizedBox(height: MMass.s20),
            Text(l.stamm_neue, style: ueber),
            const SizedBox(height: MMass.s8),
          ],
          Stuhlreihe(stuehle: _neue, vorrat: _tafel!, mindestens: erste ? 2 : 0, hoechstens: math.max(erste ? 2 : 0, Hinterzimmer.plaetze - _dabei.length), onNeu: () => setState(() {})),
          const SizedBox(height: MMass.s24),
          Text(l.stamm_name, style: ueber),
          const SizedBox(height: MMass.s8),
          _feld(context, _name, l.stamm_titel, const ValueKey('stamm-name'), hoechstens: 32),
          const SizedBox(height: MMass.s8),
          MKnopf(
            text: l.stamm_name_vorschlag,
            art: MKnopfArt.leise,
            icon: Icons.casino_rounded,
            onPressed: () {
              final namen = _v!.namen;
              _name.text = namen[(namen.indexOf(_name.text) + 1 + _zufall.nextInt(namen.length - 1)) % namen.length];
            },
          ),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  Widget _platz(BuildContext context, Mitglied m, double b, TextStyle text) {
    final f = MFarben.von(context), an = _dabei.contains(m.id);
    void schalte() {
      Klang.instanz.spiele('knopf', laut: 0.5);
      setState(() => an ? _dabei.remove(m.id) : _dabei.add(m.id));
    }

    return Semantics(
      checked: an,
      label: m.name,
      excludeSemantics: true,
      onTap: schalte,
      child: MTipp(
        key: ValueKey('stamm-da-${m.id}'),
        onTap: schalte,
        child: Column(
          children: [
            Stack(
              children: [
                Opacity(opacity: an ? 1 : 0.42, child: Brustbild(m.look, breite: b, hoehe: b * 0.86)),
                Positioned(right: 5, top: 5, child: Icon(an ? Icons.check_circle_rounded : Icons.circle_outlined, size: 28, color: an ? f.akzent : f.papier.withValues(alpha: 0.7))),
              ],
            ),
            const SizedBox(height: 5),
            Text(m.name, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.copyWith(fontWeight: an ? FontWeight.w700 : FontWeight.w400)),
          ],
        ),
      ),
    );
  }

  Widget _feld(BuildContext context, TextEditingController was, String hinweis, Key key, {int hoechstens = 24}) {
    final f = MFarben.von(context);
    OutlineInputBorder linie(Color c, double w) => OutlineInputBorder(borderRadius: BorderRadius.circular(3), borderSide: BorderSide(color: c, width: w));
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 520),
      child: TextField(
        key: key,
        controller: was,
        maxLength: hoechstens,
        textCapitalization: TextCapitalization.sentences,
        textInputAction: TextInputAction.done,
        style: MSchrift.von(context).text.copyWith(fontSize: 20, height: 1.2),
        cursorColor: f.akzent,
        decoration: InputDecoration(counterText: '', contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15), hintText: hinweis, filled: true, fillColor: f.flaeche, enabledBorder: linie(f.linieStark, 1.5), focusedBorder: linie(f.akzent, 2.5)),
      ),
    );
  }

  Widget _wahl(BuildContext context, Stammrundenstand s, List<Mitglied> da) {
    final l = L.of(context), p = _programm, wer = _waehlt(da), wunsch = _wunsch(da.length), breit = MediaQuery.sizeOf(context).width >= 1000;
    final filme = p == null ? const <String, Filmtitel>{} : {for (final (_, reihe) in p.gruppen(context, l, _meta)) for (final f in reihe) f.id: f};
    final karten = [for (final a in _karten(da.length)) if (filme.containsKey(a.film)) a];
    Widget karte(int i) => Einlasskarte(
      key: ValueKey('stamm-karte-$i-${karten[i].id}'),
      hoehe: breit ? 214 : 166,
      druck: kartendruck(l, karten[i], filme[karten[i].film]!, wunsch),
      gesperrt: _reisst != null && _reisst != karten[i].id,
      onEinlass: () {
        _reisst = karten[i].id;
        _spiele(karten[i], filme[karten[i].film]!, da);
      },
    );
    Widget schalter(bool jeder, String text, IconData bild) => Semantics(
      selected: _jeder == jeder,
      child: MKnopf(
        key: ValueKey('stamm-jeder-$jeder'),
        text: text,
        icon: bild,
        art: _jeder == jeder ? MKnopfArt.haupt : MKnopfArt.zweit,
        onPressed: () => setState(() {
          _jeder = jeder;
          _mische();
        }),
      ),
    );
    return _blatt(
      titel: l.stamm_sucht_aus(wer.name),
      text: l.stamm_sucht_aus_text,
      knoepfe: [
        MKnopf(
          key: const ValueKey('stamm-andere'),
          text: l.stamm_andere,
          art: MKnopfArt.zweit,
          icon: Icons.refresh_rounded,
          onPressed: () {
            Klang.instanz.spiele('blatt', laut: 0.6);
            setState(() {
              _gesehen.addAll([for (final a in karten) a.id]);
              _saat++;
            });
          },
        ),
        MKnopf(key: const ValueKey('stamm-zurueck'), text: l.stamm_zurueck, art: MKnopfArt.leise, onPressed: () => _geh(_Wo.zimmer)),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Brustbild(wer.look, breite: breit ? 150 : 104, hoehe: breit ? 150 : 104),
              const SizedBox(width: 18),
              Expanded(
                child: Wrap(spacing: 10, runSpacing: 10, children: [schalter(false, l.stamm_ein_geraet, Icons.smartphone_rounded), schalter(true, l.stamm_jeder, Icons.phonelink_ring_rounded)]),
              ),
            ],
          ),
          const SizedBox(height: MMass.s20),
          for (var i = 0; i < karten.length; i++) Padding(padding: const EdgeInsets.only(bottom: 14), child: karte(i)),
        ],
      ),
    );
  }

  Widget _fremd(BuildContext context, List<Mitglied> da) {
    final l = L.of(context), text = MSchrift.von(context).text.copyWith(fontSize: MRahmen.doppelseite(context) ? 19 : 16.5, height: 1.3), f = MFarben.von(context);
    void gemeinsam() => setState(() {
      _zusammen = !_zusammen;
      if (_zusammen) _sieger = {};
    });
    return _blatt(
      titel: _offenesSpiel == null ? l.stamm_fremd : _artname(_offenesSpiel!),
      text: _offenesSpiel == null ? l.stamm_fremd_text : l.stamm_wer_gewann_seite,
      knoepfe: [
        MKnopf(key: const ValueKey('stamm-eintragen'), text: l.stamm_eintragen, icon: Icons.edit_rounded, gross: true, onPressed: _sieger.isEmpty && !_zusammen ? null : () => _trageFremdesEin(da)),
        MKnopf(key: const ValueKey('stamm-zurueck'), text: l.stamm_zurueck, art: MKnopfArt.leise, onPressed: () => _geh(_Wo.zimmer)),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_offenesSpiel == null) ...[_feld(context, _fremdname, l.stamm_fremd_name, const ValueKey('stamm-fremdname')), const SizedBox(height: MMass.s16)],
          LayoutBuilder(
            builder: (context, box) {
              final spalten = box.maxWidth > 700 ? 5 : 3, b = (box.maxWidth - (spalten - 1) * 10) / spalten;
              return Wrap(
                spacing: 10,
                runSpacing: 12,
                children: [
                  for (final m in da)
                    if (_sieger.contains(m.id) case final an)
                      SizedBox(
                        width: b,
                        child: Semantics(
                          checked: an,
                          label: m.name,
                          excludeSemantics: true,
                          child: MTipp(
                            key: ValueKey('stamm-sieg-${m.id}'),
                            onTap: () => setState(() {
                              _zusammen = false;
                              an ? _sieger.remove(m.id) : _sieger.add(m.id);
                            }),
                            child: Column(
                              children: [
                                Stack(
                                  children: [
                                    Brustbild(m.look, breite: b, hoehe: b * 0.86),
                                    if (an) Positioned(right: 4, top: 4, child: Icon(Icons.emoji_events_rounded, size: 34, color: f.akzent)),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                Text(m.name, textAlign: TextAlign.center, style: text.copyWith(fontWeight: an ? FontWeight.w700 : FontWeight.w400)),
                              ],
                            ),
                          ),
                        ),
                      ),
                ],
              );
            },
          ),
          const SizedBox(height: MMass.s16),
          Semantics(
            checked: _zusammen,
            child: MKnopf(key: const ValueKey('stamm-gemeinsam'), text: l.stamm_fremd_zusammen, icon: _zusammen ? Icons.check_circle_rounded : Icons.circle_outlined, art: _zusammen ? MKnopfArt.haupt : MKnopfArt.zweit, onPressed: gemeinsam),
          ),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  // --- Die Feier nach einem Spiel ---

  void _nachDerRede() => _geschafft.isEmpty ? _geh(_Wo.zimmer) : _geh(_Wo.neues);

  Widget _feier(BuildContext context, Stammrundenvorrat v, Stammrundenstand s, List<Mitglied> da) {
    final l = L.of(context), r = s.runden.last, g = _letzterGang, name = g == null ? '' : s.nameVon(g.wer), schrift = MSchrift.von(context), breit = MRahmen.doppelseite(context);
    final gross = schrift.text.copyWith(fontSize: breit ? 23 : 18.5, height: 1.32), seite = Protokollbuch(v, s.lauf, s.nameVon, _spielname).seiten.last;
    Widget rahmen({required String titel, String? text, required List<Widget> knoepfe, required Widget child, bool flug = false}) => _blatt(
      titel: titel,
      text: text,
      knoepfe: knoepfe,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Bei Rede und Beifall ist auf dem Handy nur für die Hauptperson Platz.
          if (!breit && const {_Wo.rede, _Wo.klatschen}.contains(_wo) && s.wer(s.lauf.halter ?? '') != null)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Brustbild(s.wer(s.lauf.halter!)!.look, breite: 112, hoehe: 108),
                const SizedBox(width: 14),
                Pokalbild(dinge: s.lauf.dinge, name: name, breite: 72),
                if (_wo == _Wo.rede) ...const [SizedBox(width: 16), Bedenkzeit(sekunden: 30, groesse: 104)],
              ],
            )
          else
            _bild(s, da.isEmpty ? [for (final id in r.leute) ?s.wer(id)] : da, flug: flug ? _flug : null, vorher: g?.verteidigt ?? true ? g?.wer : g?.vorher),
          const SizedBox(height: MMass.s20),
          child,
          const SizedBox(height: MMass.s20),
        ],
      ),
    );
    switch (_wo) {
      case _Wo.rede:
        final w = math.Random(_redesaat + s.runden.length), worte = [...v.rede]..shuffle(w);
        return rahmen(
          titel: l.stamm_rede(name),
          text: l.stamm_rede_text,
          knoepfe: [MKnopf(key: const ValueKey('stamm-rede-fertig'), text: l.stamm_rede_fertig, icon: Icons.sign_language_rounded, gross: true, onPressed: () => _geh(_Wo.klatschen))],
          child: Column(children: [Redezettel(worte.take(3).toList()), if (breit) ...const [SizedBox(height: MMass.s20), Bedenkzeit(sekunden: 30, groesse: 132)]]),
        );
      case _Wo.klatschen:
        return rahmen(
          titel: l.stamm_rede_fertig,
          text: l.stamm_klatschen_text,
          knoepfe: const [],
          child: Beifallmesser(
            onFertig: (n) {
              if (!mounted) return;
              _beifall = n;
              _meta.stammrunde.merkeBeifall(_stand.runden.length - 1, n);
              setState(() => _wo = _Wo.beifall);
            },
          ),
        );
      case _Wo.beifall:
        return rahmen(
          titel: [l.stamm_beifall_0, l.stamm_beifall_1, l.stamm_beifall_2, l.stamm_beifall_3][_beifall ?? 0],
          knoepfe: [MKnopf(key: const ValueKey('stamm-weiter'), text: l.stamm_weiter, icon: Icons.arrow_forward_rounded, gross: true, onPressed: _nachDerRede)],
          child: Text(seite.eintraege.last.saetze.last, textAlign: TextAlign.center, style: gross),
        );
      case _Wo.neues:
        return rahmen(
          titel: _geschafft.length == 1 ? v.vorhaben(_geschafft.first).titel : l.stamm_vorhaben,
          knoepfe: [MKnopf(key: const ValueKey('stamm-weiter'), text: l.stamm_weiter, icon: Icons.arrow_forward_rounded, gross: true, onPressed: () => _geh(_Wo.zimmer))],
          child: Column(
            children: [
              for (final n in _geschafft)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        if (_geschafft.length > 1) TextSpan(text: '${v.vorhaben(n).titel}. ', style: const TextStyle(fontWeight: FontWeight.w700)),
                        TextSpan(text: l.stamm_neu_im_zimmer(v.vorhaben(n).ding)),
                      ],
                    ),
                    textAlign: TextAlign.center,
                    style: gross,
                  ),
                ),
            ],
          ),
        );
      default:
        final eintrag = seite.eintraege.last;
        return rahmen(
          flug: g != null,
          titel: g == null ? (r.geschafft == false ? l.stamm_zusammen_nein : r.geschafft == true ? l.stamm_zusammen_ja : l.stamm_steht_im_buch) : (g.verteidigt ? l.stamm_bleibt_bei(name) : l.stamm_geht_an(name)),
          text: g == null
              ? null
              : g.verteidigt
              ? l.stamm_mal(g.serie)
              : g.dinge <= v.dinge.length
              ? l.stamm_ding_neu(v.dinge[g.dinge - 1])
              : null,
          knoepfe: [
            if (g != null) MKnopf(key: const ValueKey('stamm-rede'), text: l.stamm_rede_los, icon: Icons.mic_rounded, gross: true, onPressed: () => _geh(_Wo.rede)),
            MKnopf(key: const ValueKey('stamm-weiter'), text: g == null ? l.stamm_weiter : l.stamm_rede_nein, art: g == null ? MKnopfArt.haupt : MKnopfArt.leise, onPressed: _nachDerRede),
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DecoratedBox(
                decoration: const BoxDecoration(color: Color(0xFFFAF1DC), borderRadius: BorderRadius.all(Radius.circular(3)), boxShadow: [BoxShadow(color: Color(0x88000000), blurRadius: 8, offset: Offset(0, 3))]),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_spielname(r), style: MDruckSchrift.maschine.copyWith(fontSize: 17, fontWeight: FontWeight.w700, color: const Color(0xFF9B2F1E))),
                      const SizedBox(height: 3),
                      Text(eintrag.saetze.join(' '), style: MDruckSchrift.text.copyWith(fontSize: breit ? 20 : 17, height: 1.4)),
                      if (eintrag.notiz case final n?) Randnotiz(n, breit: breit, stimmen: _stimmen),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
    }
  }
}

/// Vier Türen aus dem Hinterzimmer: Buch, Pokal, Vorhaben, Leute.
class _Tueren extends StatelessWidget {
  const _Tueren({required this.tueren});
  final List<({String id, String titel, String text, Widget bild, VoidCallback tun})> tueren;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final f = MFarben.von(context), s = MSchrift.von(context), spalten = box.maxWidth >= 620 ? 2 : 1, b = (box.maxWidth - (spalten - 1) * 12) / spalten;
      return Wrap(
        spacing: 12,
        runSpacing: 10,
        children: [
          for (final t in tueren)
            SizedBox(
              width: b,
              child: Semantics(
                button: true,
                label: '${t.titel}. ${t.text}',
                excludeSemantics: true,
                onTap: t.tun,
                child: MTipp(
                  key: ValueKey('stamm-${t.id}'),
                  onTap: t.tun,
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 82),
                    padding: const EdgeInsets.fromLTRB(12, 9, 14, 9),
                    decoration: BoxDecoration(color: f.flaeche, borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: f.linieStark, width: 1.2)),
                    child: Row(
                      children: [
                        SizedBox(width: 52, child: Center(child: IconTheme(data: IconThemeData(color: f.akzent), child: t.bild))),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(t.titel, style: s.text.copyWith(fontSize: 20, height: 1.15, fontWeight: FontWeight.w700)),
                              Text(t.text, style: s.text.copyWith(fontSize: 16.5, height: 1.25)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}
