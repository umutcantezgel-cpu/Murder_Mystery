import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../alibi/auftritt.dart' show Bedenkzeit, Kopf, Platz;
import '../alibi/gemeinsam/am_tisch.dart';
import '../alibi/gemeinsam/leiste.dart';
import '../alibi/karte.dart';
import '../alibi/teile.dart' show Tischseite;
import '../alibi/weiterreichen.dart';
import '../alibi/zeichen.dart' show stiftfarben;
import '../app/router.dart';
import '../app/wartebild.dart';
import '../augenzeuge/tischrunde.dart' show Schritte;
import '../bunterabend/ansagerin.dart';
import '../ermittlung/gemeinsam/reihum.dart';
import '../ermittlung/gemeinsam/runde.dart';
import '../ermittlung/gemeinsam/teile.dart';
import '../klang/klang.dart';
import '../klang/regie.dart';
import '../grosse_buehne/nachlauf.dart';
import '../grosse_buehne/saalseiten.dart';
import '../l10n/lookup.dart';
import '../l10n/sprache.dart';
import '../puppenhaus/tage.dart' show Nachtkalender;
import '../stammrunde/stand.dart' show Glanz;
import '../stil/stil.dart';
import 'bericht.dart';
import 'gross.dart';
import 'nachtbild.dart';
import 'teile.dart';
import 'tisch.dart';
import 'vorrat.dart';

/// „Maulwurf im Haus“ mit einem Gerät für jeden (Route `/maulwurf/runde`). Ohne Runde geht es dorthin, wo man sich trifft.
class MaulwurfrundeSeite extends StatefulWidget {
  const MaulwurfrundeSeite({super.key, this.vorrat});

  /// Nur für Tests und Bilder.
  final Maulwurfvorrat? vorrat;

  @override
  State<MaulwurfrundeSeite> createState() => _MaulwurfrundeSeiteState();
}

class _MaulwurfrundeSeiteState extends State<MaulwurfrundeSeite> with FolgtRunde {
  @override
  String get rundenId => RundenKapitel.maulwurf;

  @override
  Widget build(BuildContext context) {
    if (runde case final r?) return AkteThema(akte: 'maulwurf', child: MaulwurfTisch(key: ValueKey(lauf), runde: r, vorrat: widget.vorrat));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && runde == null) context.go(Routes.maulwurfTreffen);
    });
    return Scaffold(backgroundColor: MFarben.von(context).grund);
  }
}

class MaulwurfTisch extends StatefulWidget {
  const MaulwurfTisch({super.key, required this.runde, this.vorrat, this.start, this.onRaus, this.saat});
  final Ermittlungsrunde runde;
  final Maulwurfvorrat? vorrat;

  /// Die Stufe, mit der es an einem gemeinsamen Gerät sofort losgeht.
  final int? start;

  /// Wohin es hinausgeht, wenn nicht zur Runde.
  final VoidCallback? onRaus;

  /// Nur für Tests und Bilder.
  final int? saat;

  @override
  State<MaulwurfTisch> createState() => MaulwurfTischState();
}

class MaulwurfTischState extends State<MaulwurfTisch> with Inhaltholer<MaulwurfTisch>, AmTisch<MaulwurfTisch, Maulwurftisch> {
  @override
  Ermittlungsrunde get runde => widget.runde;
  @override
  String get spielId => RundenKapitel.maulwurf;
  @override
  Maulwurftisch neuerTisch() => Maulwurftisch(_v!.fassung, _v!.orte.length);
  @override
  List<Tischruf> zurufe(L l) => [
    (id: 'unschuldig', text: l.maul_ruf_unschuldig),
    (id: 'verdacht', text: l.maul_ruf_verdacht),
    (id: 'vertrau', text: l.maul_ruf_vertrau),
    (id: 'nein', text: l.maul_ruf_nein),
    (id: 'gut', text: l.maul_ruf_gut),
    (id: 'schnell', text: l.alibi_ruf_schnell),
  ];

  /// Hier wird geredet, gedrängt wird erst spät.
  @override
  Duration get geduldsfaden => switch (tisch.phase) { Maulwurfphase.wahl || Maulwurfphase.leser || Maulwurfphase.anklage || Maulwurfphase.jagd => const Duration(minutes: 3), _ => const Duration(seconds: 60) };

  Maulwurfvorrat? _v;
  late final _zentrale = Ansagerin(band: 'maulwurf', stimme: 'zapf');
  bool _stelltAuf = false;
  int _stufe = 0;

  /// Was gerade auf diesem Gerät angetippt ist, aber noch nicht gilt.
  Set<int> _auswahl = {};
  bool? _tat;
  bool _sichtbar = false, _gesehen = false, _offen = false;

  /// An wen die Person mit der Lampe gerade denkt. Das sehen alle, damit sie mitreden können.
  Set<int> vorgemerkt = {};

  Maulwurfvorrat get vorrat => _v!;
  Einsatzort get ort => _ort;
  List<Platz> get leute => _leute;

  /// Was die Zentrale gerade sagt.
  String? get wort => _wort();

  /// Sind alle Umschläge aufgerissen?
  bool get offen => _offen;

  @override
  void wink(String von, List<Object?> was) {
    if (was case ['waehlt', final int schritt, ...final wer] when schritt == tisch.schritt && tisch.platz(von) == tisch.leiter) {
      setState(() => vorgemerkt = {for (final i in wer) if (i is int && i >= 0 && i < tisch.leute.length) i});
    }
  }

  /// Wer das gemeinsame Gerät wofür schon übernommen hat.
  (int, Maulwurfphase, String)? _uebernommen;

  @override
  void initState() {
    super.initState();
    _stufe = widget.start ?? meta.maulwurf.stufe;
    if (widget.vorrat case final v?) {
      _v = v;
      _setz();
    } else {
      hole(() async {
        final v = await Maulwurfvorrat.laden(sprache.value);
        if (!mounted) return;
        setState(() => _v = v);
        _setz();
      });
    }
  }

  @override
  void dispose() {
    _zentrale.dispose();
    super.dispose();
  }

  void _setz() {
    setzDich();
    if (folge case final Reihumfolge f) f.fuerAlle = (was) => was.first == 'fertig' && tisch.phase == Maulwurfphase.ergebnis;
    if (widget.start != null && !tisch.laeuft) los();
    if (runde.einGeraet) WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _lampeHoltGeraet() : null);
  }

  @override
  void raus() => widget.onRaus == null ? super.raus() : widget.onRaus!();

  @override
  Object? stelle() => (tisch.spiel, tisch.phase, tisch.nacht, tisch.leute.isEmpty ? 0 : tisch.versuch);

  @override
  void geaendert(Object? vorher) {
    if (vorher == stelle()) return;
    final t = tisch, klang = schautHoch ? null : Klang.instanz;
    _offen = false;
    _lampeHoltGeraet();
    _graebt();
    switch (t.phase) {
      case Maulwurfphase.rollen:
        _stelltAuf = false;
        klang?.spiele('karte', laut: 0.7);
      case Maulwurfphase.wahl:
        final ruftAn = t.nacht == 0 && t.versuch == 0;
        klang?.spiele(ruftAn ? 'maul_zentrale' : 'rasten', laut: ruftAn ? 0.8 : 0.6, streuung: 0);
        _sage(_wort(), nach: Duration(milliseconds: ruftAn ? 1500 : 700));
      case Maulwurfphase.einsatz:
        klang?.spiele('regung_stoff', laut: 0.7);
      case Maulwurfphase.leser:
        klang?.spiele('schublade', laut: 0.6);
        _sage(_wort(), nach: const Duration(milliseconds: 500));
      case Maulwurfphase.anklage || Maulwurfphase.jagd:
        klang?.spiele('glocke', laut: 0.6);
        _sage(_wort(), nach: const Duration(milliseconds: 900));
      case Maulwurfphase.ende:
        klang?.spiele(t.laterneSiegt! ? 'erfolg' : 'pech', laut: 0.8);
        _sage(_wort(), nach: const Duration(milliseconds: 1600));
        meta.maulwurf.merkeEnde(Nachtkalender.schreibe(Nachtkalender.heute), laterne: t.laterneSiegt!);
        // Die Seite, die gewonnen hat, steht vorn.
        final gut = t.laterneSiegt!;
        bool vorn(int i) => gut ? !t.rollen[i].graebt : t.rollen[i].graebt;
        final plaetze = [for (var i = 0; i < t.sitze.length; i++) i], reihe = [...plaetze.where(vorn), ...plaetze.where((i) => !vorn(i))], sieger = [for (var n = 0; n < plaetze.where(vorn).length; n++) n];
        insBuch([for (final i in reihe) t.sitze[i]], sieger: sieger, glanz: gut ? {Glanz.geheim: [reihe.indexOf(t.quelle)]} : {Glanz.unschuld: sieger});
      default:
    }
  }

  double _druck = -1;

  /// Mit jedem Hügel gräbt die Musik ein Stück näher. Solange die Umschläge zu sind, verrät sie nichts.
  void _graebt() {
    final t = tisch, zu = t.phase == Maulwurfphase.ergebnis && !_offen;
    if (zu) return;
    final druck = switch (t.phase) {
      Maulwurfphase.rollen => 0.0,
      Maulwurfphase.anklage || Maulwurfphase.jagd => 1.0,
      Maulwurfphase.ende => t.laterneSiegt! ? 0.0 : 0.6,
      _ => const [0.12, 0.45, 0.8, 1.0][t.huegel.clamp(0, 3)],
    };
    if (druck != _druck) Musikregie.instanz.spieldruck(_druck = druck);
  }

  @override
  void neuerSchritt() {
    _auswahl = {};
    vorgemerkt = {};
    _tat = null;
    _sichtbar = false;
    _gesehen = false;
  }

  /// In einem Zimmer redet nur ein Gerät.
  void _sage(String? was, {Duration nach = Duration.zero}) {
    if (was != null && (runde.einGeraet || runde.fuehrtKlang)) _zentrale.sag([was], warte: nach);
  }

  /// Was die Nachtzentrale zu dieser Stelle sagt. Auf jedem Gerät dasselbe, weil es sich aus der Saat ergibt.
  String? _wort() {
    final t = tisch, v = _v!;
    return switch (t.phase) {
      Maulwurfphase.wahl when t.versuch == 2 => v.zentrale(Anlass.zwang, t.saat + t.nacht),
      Maulwurfphase.wahl when t.versuch == 1 => v.zentrale(Anlass.abgelehnt, t.saat + t.nacht),
      Maulwurfphase.wahl when t.nacht == 0 => v.zentrale(Anlass.auftakt, t.saat),
      Maulwurfphase.ergebnis => t.jetzt.geglueckt! ? v.zentrale(Anlass.gut, t.saat + t.laternen) : v.zentrale(Anlass.schlecht, t.saat + t.huegel),
      Maulwurfphase.leser => v.zentrale(Anlass.fund, t.saat + t.nacht),
      Maulwurfphase.anklage => v.zentrale(Anlass.anklage, t.saat),
      Maulwurfphase.jagd => v.zentrale(Anlass.jagd, t.saat),
      Maulwurfphase.ende => v.zentrale(t.laterneSiegt! ? Anlass.siegLaterne : Anlass.siegMaulwurf, t.saat),
      _ => null,
    };
  }

  void los() {
    final v = _v!, st = meta.maulwurf, w = math.Random(widget.saat);
    var frei = [for (final (i, o) in v.orte.indexed) if (!st.orte.contains(o.id)) i];
    final vonVorn = frei.length < Maulwurftisch.naechte;
    if (vonVorn) frei = [for (var i = 0; i < v.orte.length; i++) i];
    final wo = (frei..shuffle(w)).take(Maulwurftisch.naechte).toList();
    // Erst nach dem laufenden Bild, denn an einem gemeinsamen Gerät geht es sofort los.
    scheduleMicrotask(() => st.merkeStart([for (final i in wo) v.orte[i].id], _stufe, vonVorn: vonVorn));
    ziehFrei(['los', w.nextInt(1 << 30), _stufe, runde.einGeraet ? 1 : 0, wo, v.fassung]);
  }

  // --- Ein Gerät für alle -----------------------------------------------------------

  static const _offenePhasen = {Maulwurfphase.wahl, Maulwurfphase.abstimmung, Maulwurfphase.leser, Maulwurfphase.anklage};

  /// Was offen auf dem Tisch geschieht, trägt ein, wer die Lampe hat. Dafür muss niemand etwas bestätigen.
  void _lampeHoltGeraet() {
    if (runde case final Reihumrunde r when _offenePhasen.contains(tisch.phase)) r.gibWeiter(tisch.leute[tisch.leiter].id);
  }

  /// Wem das Gerät erst noch in die Hand gegeben werden muss, weil gleich etwas Geheimes darauf steht.
  int? get _verdeckt {
    final t = tisch;
    if (!runde.einGeraet || !const {Maulwurfphase.rollen, Maulwurfphase.einsatz, Maulwurfphase.lesen}.contains(t.phase)) return null;
    final ab = t.platz(meineId) ?? 0, n = t.leute.length, fehlen = t.fehlen;
    if (fehlen.isEmpty) return null;
    // Von hier aus im Kreis, damit es so selten wie möglich quer über den Tisch muss.
    final i = fehlen.reduce((a, b) => (b - ab) % n < (a - ab) % n ? b : a);
    return _uebernommen == (t.nacht, t.phase, t.leute[i].id) && t.leute[i].id == meineId ? null : i;
  }

  // --- Seiten -----------------------------------------------------------------------

  List<Platz> get _leute => [for (final h in tisch.leute) (look: lookVon(h.id), name: h.name)];
  Einsatzort get _ort => _v!.orte[tisch.jetzt.ort];
  int? get _ich => tisch.platz(meineId);

  @override
  Widget build(BuildContext context) {
    if (_v == null) return MZurueck(onZurueck: raus, child: wartebild(raus));
    if (runde.buehne) return MZurueck(onZurueck: raus, child: Maulwurfsaal(this));
    return MZurueck(onZurueck: raus, child: mitZuruf(context, tisch.leute.isEmpty || _stelltAuf ? _aufstellung(context) : _inhalt(context)));
  }

  Widget _inhalt(BuildContext context) {
    final l = L.of(context), t = tisch;
    if (t.andereFassung) return meldung(context, titel: l.maul_titel, text: l.alibi_fassung, zeichen: Icons.system_update_rounded);
    if (t.ruht) return meldung(context, titel: l.alibi_ruht, text: l.maul_ruht_text, zeichen: Icons.event_seat_rounded);
    if (_verdeckt case final i?) return _weiterreichen(context, i);
    return switch (t.phase) {
      Maulwurfphase.rollen => _rolle(context),
      Maulwurfphase.wahl => _waehlen(context),
      Maulwurfphase.abstimmung => _abstimmen(context),
      Maulwurfphase.urteil => _urteil(context),
      Maulwurfphase.einsatz => t.jetzt.team.contains(_ich) && !t.gemeldet.containsKey(_ich) ? _einsatz(context) : _unterwegs(context),
      Maulwurfphase.ergebnis => _ergebnis(context),
      Maulwurfphase.leser => _leserWaehlen(context),
      Maulwurfphase.lesen => _ich == t.jetzt.leser ? _lesen(context) : _wartet(context, l.maul_liest(t.leute[t.jetzt.leser!].name), null, child: schautHoch ? handblick() : null),
      Maulwurfphase.anklage => _anklagen(context),
      Maulwurfphase.jagd => _jagen(context),
      Maulwurfphase.ende => _ende(context),
    };
  }

  Widget _seite(BuildContext context, {Key? key, String? marke, required String titel, String? text, required List<Widget> knoepfe, bool rollt = true, required Widget child}) {
    final l = L.of(context), t = tisch, fehlen = t.fehlen, ich = _ich;
    return Tischseite(
      key: key,
      marke: marke ?? l.maul_auftrag(t.nacht + 1, Maulwurftisch.naechte),
      titel: titel,
      text: text,
      rollt: rollt,
      onZu: raus,
      kopf: runde.einGeraet
          ? null
          : tischkopf(
              context,
              Tischleiste(
                leute: _leute,
                da: [for (final m in t.leute) t.sitzt(m.id)],
                dran: _offenePhasen.contains(t.phase) ? {t.leiter} : const {},
                fertig: t.laeuft && !const {Maulwurfphase.wahl, Maulwurfphase.leser, Maulwurfphase.lesen, Maulwurfphase.jagd, Maulwurfphase.einsatz}.contains(t.phase) ? {for (var i = 0; i < t.leute.length; i++) if (t.da(i) && !fehlen.contains(i)) i} : const {},
                blase: leistenruf(context),
                rufe: zurufe(l),
                onRuf: rufe,
              ),
            ),
      knoepfe: [
        if (ungeduldig && fehlen.isNotEmpty && ich != null && !fehlen.contains(ich))
          MKnopf(key: const ValueKey('maul-ohne'), text: l.gemeinsam_ohne, art: MKnopfArt.leise, icon: Icons.skip_next_rounded, onPressed: () => zieh('ohne')),
        ...knoepfe,
      ],
      child: child,
    );
  }

  Widget _wartet(BuildContext context, String titel, String? text, {Widget? child}) => _seite(
    context,
    key: ValueKey('maul-wartet-${tisch.schritt}'),
    titel: titel,
    text: text,
    knoepfe: const [],
    child: child ?? Column(children: [Laternenreihe(tisch), const SizedBox(height: MMass.s20), Kopfwahl(leute: _leute, gewaehlt: const {}, marke: _lampenmarke, lampe: tisch.leiter)]),
  );

  static const _lampenmarke = (zeichen: Icons.directions_walk_rounded, farbe: Color(0xFFFFCB62)), _rot = (zeichen: Icons.hardware_rounded, farbe: Color(0xFFB5472C));

  Widget _aufstellung(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), breit = MRahmen.doppelseite(context), n = tisch.sitze.length, fehlt = n < Maulwurftisch.mindestens;
    return Tischseite(
      key: const ValueKey('maul-tisch'),
      marke: runde.einGeraet ? l.reihum_titel : '${l.gemeinsam_code} ${runde.codeSchoen}',
      titel: l.maul_titel,
      text: fuehrt ? l.maul_unter : l.alibi_stellt_auf(wirt),
      onZu: raus,
      kopf: tischkopf(context),
      knoepfe: [if (fuehrt) MKnopf(key: const ValueKey('maul-los'), text: l.maul_hin, icon: Icons.flashlight_on_rounded, gross: true, onPressed: fehlt ? null : los)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [for (final (i, (id, name)) in tisch.sitze.indexed) Kopf((look: lookVon(id), name: name), stiftfarben[i % stiftfarben.length], groesse: breit ? 104 : 70)],
          ),
          const SizedBox(height: MMass.s12),
          if (fehlt) Text(l.maul_ab_fuenf, style: s.text.copyWith(fontSize: breit ? 20 : 17, fontWeight: FontWeight.w700, color: MFarben.von(context).akzentHell)),
          const SizedBox(height: MMass.s16),
          Schritte([l.maul_1, l.maul_2, l.maul_3]),
          if (fuehrt) ...[const SizedBox(height: MMass.s16), Stufenwahl(leute: n, stufe: _stufe, onStufe: (x) => setState(() => _stufe = x))],
          const SizedBox(height: MMass.s16),
          Rollenliste(leute: n.clamp(Maulwurftisch.mindestens, Maulwurftisch.hoechstens), stufe: _stufe),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }

  Widget _weiterreichen(BuildContext context, int platz) {
    final l = L.of(context), t = tisch, wer = t.leute[platz];
    return _seite(
      context,
      key: ValueKey('maul-reihum-${t.schritt}-$platz'),
      titel: l.reihum_dran(wer.name),
      text: l.alibi_weg(wer.name),
      knoepfe: [
        MKnopf(
          key: const ValueKey('reihum-ich'),
          text: l.alibi_bin_ich(wer.name),
          icon: Icons.person_rounded,
          gross: true,
          onPressed: () {
            Klang.instanz.spiele('zettel_weiter', varianten: 3, laut: 0.6);
            setState(() => _uebernommen = (t.nacht, t.phase, wer.id));
            (runde as Reihumrunde).gibWeiter(wer.id);
          },
        ),
      ],
      child: Weiterreichen(leute: _leute, zu: platz, ausser: null),
    );
  }

  /// Etwas Geheimes, das nur offen liegt, solange man es festhält.
  Widget _geheim(BuildContext context, {required Kartentext vorn, required String hilfe}) {
    final maus = defaultTargetPlatform != TargetPlatform.android && defaultTargetPlatform != TargetPlatform.iOS, l = L.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        final b = math.min(math.min(box.maxWidth * 0.86, 380.0), (box.maxHeight - 74) * Geheimkarte.seiten);
        return Column(
          children: [
            Expanded(
              child: Center(
                child: Geheimkarte(
                  key: ValueKey('maul-karte-${tisch.schritt}-$_ich'),
                  name: tisch.leute[_ich!].name,
                  vorn: vorn,
                  breite: b,
                  onGesehen: () => mounted ? setState(() => _gesehen = true) : null,
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(height: 62, child: Text(maus ? l.alibi_druecken : hilfe, textAlign: TextAlign.center, style: MSchrift.von(context).text.copyWith(fontSize: 17, height: 1.25))),
          ],
        );
      },
    );
  }

  Widget _rolle(BuildContext context) {
    final l = L.of(context), t = tisch, ich = _ich;
    if (ich == null || t.gemeldet.containsKey(ich)) return _wartet(context, l.maul_wer_bist_du, null, child: Rollenliste(leute: t.leute.length, stufe: t.stufe));
    return _seite(
      context,
      key: ValueKey('maul-rolle-$ich'),
      marke: l.maul_titel,
      titel: l.maul_wer_bist_du,
      rollt: false,
      knoepfe: [
        MKnopf(
          key: const ValueKey('maul-bescheid'),
          text: l.maul_bescheid,
          icon: Icons.check_rounded,
          gross: true,
          onPressed: _gesehen
              ? () {
                  _gesehen = false;
                  zieh('fertig');
                }
              : null,
        ),
      ],
      child: _geheim(context, vorn: rollenkarte(l, t, ich), hilfe: l.maul_wer_text),
    );
  }

  /// Wohin es geht, und was dort zu tun ist.
  Widget _auftrag(BuildContext context, {bool? hell, bool gross = false}) {
    final s = MSchrift.von(context), breit = MRahmen.doppelseite(context), o = _ort;
    final worte = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(o.name, style: s.ueberschrift.copyWith(fontSize: breit ? 28 : 21, height: 1.1)),
        const SizedBox(height: 4),
        Text(o.auftrag, style: s.text.copyWith(fontSize: breit ? 19 : 15.5, height: 1.28)),
      ],
    );
    return LayoutBuilder(
      builder: (context, box) {
        final b = gross ? box.maxWidth : box.maxWidth * (breit ? 0.42 : 0.4), bild = SizedBox(width: b, height: gross ? math.min(b * 0.52, 300) : b * 0.76, child: Nachtbild(haus: o.haus, zeichen: o.zeichen, hell: hell, saat: tisch.nacht));
        return gross ? bild : Row(children: [bild, const SizedBox(width: 14), Expanded(child: worte)]);
      },
    );
  }

  Widget _hinweis(BuildContext context, IconData zeichen, String text, {bool stark = false}) {
    final f = MFarben.von(context), breit = MRahmen.doppelseite(context);
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Icon(zeichen, size: breit ? 26 : 21, color: stark ? f.akzent : f.akzentHell.withValues(alpha: 0.85)),
          const SizedBox(width: 9),
          Expanded(child: Text(text, style: MSchrift.von(context).text.copyWith(fontSize: breit ? 18 : 15.5, height: 1.25, fontWeight: stark ? FontWeight.w700 : null, color: stark ? f.akzentHell : null))),
        ],
      ),
    );
  }

  void _tippe(int i, int hoechstens) => setState(() {
    Klang.instanz.spiele('tippen', varianten: 3, laut: 0.5);
    if (_auswahl.remove(i)) return;
    // Ist alles vergeben, macht die zuletzt gewählte Person Platz.
    if (_auswahl.length >= hoechstens) _auswahl.remove(_auswahl.last);
    _auswahl.add(i);
  });

  /// Wie [_tippe], nur sehen die anderen gleich, an wen man denkt.
  void _merkeVor(int i, int hoechstens) {
    _tippe(i, hoechstens);
    runde.winke(['waehlt', tisch.schritt, ..._auswahl]);
  }

  Widget _waehlen(BuildContext context) {
    final l = L.of(context), t = tisch, name = t.leute[t.leiter].name, ich = _ich == t.leiter, n = t.gebraucht, fund = Maulwurftisch.fundIn(t.nacht), vorige = t.nacht > 0 ? t.nachtbuch[t.nacht - 1] : null;
    final genug = _auswahl.length == n;
    return _seite(
      context,
      key: ValueKey('maul-wahl-${t.schritt}'),
      titel: l.maul_lampe(name),
      text: ich ? l.maul_wahl_text(n, name) : l.maul_wahl_warten(name),
      knoepfe: [
        if (ich)
          MKnopf(
            key: const ValueKey('maul-vorschlagen'),
            text: !genug ? l.maul_noch(n - _auswahl.length) : (t.ohneAbstimmung ? l.maul_schicken : l.maul_vorschlagen),
            icon: Icons.directions_walk_rounded,
            gross: true,
            onPressed: genug ? () => ziehFrei(['team', t.schritt, ..._auswahl.toList()..sort()]) : null,
          ),
      ],
      child: schautHoch && !ich ? Column(children: [handblick(), Rollenliste(leute: t.leute.length, stufe: t.stufe, kurz: true), const SizedBox(height: MMass.s16)]) : Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!schautHoch) ...[
          Laternenreihe(t),
          const SizedBox(height: MMass.s12),
          if (_wort() case final w?) Padding(padding: const EdgeInsets.only(bottom: MMass.s12), child: Zentralenwort(w)),
          _auftrag(context),
          ],
          if (t.ohneAbstimmung) _hinweis(context, Icons.gavel_rounded, l.maul_gilt_sofort, stark: true),
          if (Maulwurftisch.noetig(t.leute.length, t.nacht) > 1) _hinweis(context, Icons.exposure_plus_2_rounded, l.maul_zwei_patzer, stark: true),
          if (vorige?.leser case final wer? when vorige!.gezeigt.isNotEmpty && t.versuch == 0) _hinweis(context, Icons.forum_rounded, l.maul_hat_gesehen(t.leute[wer].name), stark: true),
          if (fund != null && t.laternen < Maulwurftisch.zumSieg - 1) _hinweis(context, fundzeichen(fund), switch (fund) { Fund.zettel => l.maul_vor_zettel, Fund.foto => l.maul_vor_foto, Fund.kartei => l.maul_vor_kartei }),
          const SizedBox(height: MMass.s16),
          Kopfwahl(leute: _leute, gewaehlt: ich ? _auswahl : vorgemerkt, marke: _lampenmarke, lampe: t.leiter, darf: t.da, onTipp: ich ? (i) => _merkeVor(i, n) : null),
          const SizedBox(height: MMass.s12),
          Rollenliste(leute: t.leute.length, stufe: t.stufe, kurz: true),
          const SizedBox(height: MMass.s16),
        ],
      ),
    );
  }

  /// Die Vorgeschlagenen in einer Reihe.
  Widget _mannschaft(BuildContext context, List<int> wer) {
    final leute = _leute, breit = MRahmen.doppelseite(context);
    return Center(
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: breit ? 18 : 10,
        runSpacing: 6,
        children: [for (final i in wer) Kopf(leute[i], stiftfarben[i % stiftfarben.length], groesse: breit ? 116 : (wer.length > 4 ? 56 : 72))],
      ),
    );
  }

  Widget _abstimmen(BuildContext context) {
    final l = L.of(context), t = tisch, f = MFarben.von(context), ein = runde.einGeraet, da = [for (var i = 0; i < t.leute.length; i++) if (t.da(i)) i], nein = _auswahl.length, ja = da.length - nein, angenommen = ja * 2 > da.length;
    final gestimmt = !ein && (_ich == null || t.gemeldet.containsKey(_ich));
    return _seite(
      context,
      key: ValueKey('maul-abstimmung-${t.schritt}'),
      titel: l.maul_abst_titel,
      text: ein ? l.maul_abst_ein : (gestimmt ? l.maul_gestimmt : l.maul_abst_jeder),
      knoepfe: [
        if (ein)
          MKnopf(
            key: const ValueKey('maul-haende'),
            text: '${angenommen ? l.maul_angenommen : l.maul_abgelehnt}, $ja : $nein',
            icon: angenommen ? Icons.thumb_up_rounded : Icons.thumb_down_rounded,
            gross: true,
            onPressed: () => ziehFrei(['haende', t.schritt, ..._auswahl.toList()..sort()]),
          )
        else if (!gestimmt) ...[
          MKnopf(key: const ValueKey('maul-dagegen'), text: l.maul_dagegen, icon: Icons.thumb_down_rounded, art: MKnopfArt.zweit, onPressed: () => zieh('hand', 0)),
          MKnopf(key: const ValueKey('maul-dafuer'), text: l.maul_dafuer, icon: Icons.thumb_up_rounded, gross: true, onPressed: () => zieh('hand', 1)),
        ],
      ],
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            decoration: BoxDecoration(color: f.flaeche, borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: f.akzent, width: 1.5)),
            child: _mannschaft(context, t.team),
          ),
          const SizedBox(height: MMass.s12),
          if (!schautHoch) _auftrag(context),
          if (ein) ...[
            const SizedBox(height: MMass.s20),
            Kopfwahl(
              kennung: 'maul-daumen',
              leute: _leute,
              gewaehlt: _auswahl,
              marke: (zeichen: Icons.thumb_down_rounded, farbe: f.signal),
              lampe: t.leiter,
              darf: t.da,
              onTipp: (i) => setState(() {
                Klang.instanz.spiele('tippen', varianten: 3, laut: 0.5);
                if (!_auswahl.remove(i)) _auswahl.add(i);
              }),
            ),
          ],
          const SizedBox(height: MMass.s16),
        ],
      ),
    );
  }

  Widget _urteil(BuildContext context) {
    final l = L.of(context), t = tisch, v = t.jetzt.vorschlaege.last, fertig = _ich == null || t.gemeldet.containsKey(_ich);
    if (schautHoch) return _obenGeht(context, 'urteil', l.maul_abst_titel, Daumenschau.dauer(t.leute.length) + const Duration(milliseconds: 4200));
    return _seite(
      context,
      key: ValueKey('maul-urteil-${t.schritt}'),
      titel: v.angenommen ? l.maul_angenommen : l.maul_abgelehnt,
      text: l.maul_zaehlt(v.dafuer!.length, t.leute.length - v.dafuer!.length),
      knoepfe: [MKnopf(key: const ValueKey('maul-weiter'), text: l.alibi_weiter, icon: Icons.arrow_forward_rounded, gross: true, onPressed: fertig ? null : () => zieh('fertig'))],
      child: Column(
        children: [
          _mannschaft(context, v.team),
          const SizedBox(height: MMass.s20),
          Kopfwahl(
            leute: _leute,
            gewaehlt: {for (var i = 0; i < t.leute.length; i++) if (!v.dafuer!.contains(i)) i},
            marke: (zeichen: Icons.thumb_down_rounded, farbe: MFarben.von(context).signal),
            lampe: t.leiter,
            dazu: (i) => Icon(v.dafuer!.contains(i) ? Icons.thumb_up_rounded : Icons.thumb_down_rounded, size: 20, color: v.dafuer!.contains(i) ? const Color(0xFFB9CF6A) : MFarben.von(context).signal),
          ),
          const SizedBox(height: MMass.s16),
        ],
      ),
    );
  }

  Widget _einsatz(BuildContext context) {
    final l = L.of(context), t = tisch, ich = _ich!, darf = t.rollen[ich].graebt, stolpert = t.stolpert(ich), s = MSchrift.von(context), f = MFarben.von(context), breit = MRahmen.doppelseite(context);
    return _seite(
      context,
      key: ValueKey('maul-einsatz-$ich'),
      titel: _ort.name,
      text: l.maul_einsatz_text,
      knoepfe: [
        MKnopf(
          key: const ValueKey('maul-abgeben'),
          text: l.maul_abgeben,
          icon: Icons.mail_rounded,
          gross: true,
          onPressed: _tat == null
              ? null
              : () {
                  final daneben = _tat!;
                  _tat = null;
                  _sichtbar = false;
                  Klang.instanz.spiele('blatt', laut: 0.6);
                  zieh('tat', daneben ? 1 : 0);
                },
        ),
      ],
      child: Column(
        children: [
          const SizedBox(height: MMass.s8),
          Einsatzkarten(
            danebenLinks: math.Random(t.saat + t.schritt * 31 + ich).nextBool(),
            wahl: _tat,
            onWahl: (daneben) {
              Klang.instanz.spiele('karte', laut: 0.5);
              setState(() {
                _sichtbar = daneben && !darf;
                _tat = _sichtbar ? null : daneben;
              });
            },
          ),
          const SizedBox(height: MMass.s16),
          SizedBox(
            height: breit ? 90 : 84,
            child: Text(
              _sichtbar ? l.maul_geht_nicht : (stolpert ? l.maul_stolpert : ''),
              textAlign: TextAlign.center,
              style: s.text.copyWith(fontSize: breit ? 20 : 17, height: 1.3, fontWeight: FontWeight.w600, color: f.akzentHell),
            ),
          ),
        ],
      ),
    );
  }

  Widget _unterwegs(BuildContext context) {
    final l = L.of(context);
    if (schautHoch) return _wartet(context, l.maul_unterwegs, l.maul_unterwegs_text, child: handblick());
    return _wartet(context, l.maul_unterwegs, l.maul_unterwegs_text, child: Column(children: [_auftrag(context, gross: true), const SizedBox(height: MMass.s16), _mannschaft(context, tisch.jetzt.team)]));
  }

  /// Der letzte Umschlag ist auf: Jetzt wissen es alle.
  void umschlaegeOffen() {
    if (_offen || !mounted) return;
    final gut = tisch.jetzt.geglueckt!, laterne = const ['eins', 'zwei', 'drei'][(tisch.laternen - 1).clamp(0, 2)];
    Klang.instanz.spiele(gut ? 'maul_laterne_$laterne' : 'maul_huegel', varianten: gut ? 0 : 2, laut: 0.8, streuung: gut ? 0 : 0.04);
    setState(() => _offen = true);
    _graebt();
    _sage(_wort(), nach: Duration(milliseconds: gut ? 1300 : 1700));
  }

  /// Zum Nachlesen, was noch einmal vorgelesen werden soll, wenn etwas schiefging.
  String get nachfrage => _v!.nachfragen[(tisch.saat ~/ 7 + tisch.huegel) % _v!.nachfragen.length];

  /// Auf der Bühne wird etwas gezeigt. Danach geht es von selbst weiter, außer jemand hat es eilig.
  Widget _obenGeht(BuildContext context, String was, String titel, Duration dauer) {
    final fertig = _ich == null || tisch.gemeldet.containsKey(_ich);
    void weiter() {
      if (mounted && _ich != null && !tisch.gemeldet.containsKey(_ich)) zieh('fertig');
    }

    return _seite(
      context,
      key: ValueKey('maul-$was-${tisch.schritt}'),
      titel: titel,
      knoepfe: [MKnopf(key: const ValueKey('maul-weiter'), text: L.of(context).alibi_weiter, art: MKnopfArt.zweit, icon: Icons.arrow_forward_rounded, onPressed: fertig ? null : weiter)],
      child: fertig ? handblick() : Nachlauf(key: ValueKey('maul-lauf-${tisch.schritt}'), dauer: dauer, onUm: weiter, child: handblick()),
    );
  }

  Widget _ergebnis(BuildContext context) {
    final l = L.of(context), t = tisch, n = t.jetzt, o = _ort, gut = n.geglueckt!, s = MSchrift.von(context), breit = MRahmen.doppelseite(context), f = MFarben.von(context);
    final fertig = !runde.einGeraet && (_ich == null || t.gemeldet.containsKey(_ich));
    if (schautHoch) return _obenGeht(context, 'ergebnis', l.maul_umschlaege, Umschlagreihe.dauer(n.team.length) + const Duration(seconds: 11));
    return _seite(
      context,
      key: ValueKey('maul-ergebnis-${t.schritt}'),
      titel: !_offen ? l.maul_umschlaege : (gut ? l.maul_geglueckt : l.maul_schief),
      text: !_offen ? o.name : l.maul_patzer(n.patzer),
      knoepfe: [MKnopf(key: const ValueKey('maul-weiter'), text: l.alibi_weiter, icon: Icons.arrow_forward_rounded, gross: true, onPressed: !_offen || fertig ? null : () => zieh('fertig'))],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Umschlagreihe(
              key: ValueKey('umschlag-${t.spiel}-${t.nacht}'),
              zahl: n.team.length,
              patzer: n.patzer,
              sofort: MediaQuery.disableAnimationsOf(context),
              onOffen: umschlaegeOffen,
            ),
          ),
          const SizedBox(height: MMass.s16),
          AnimatedSwitcher(duration: const Duration(milliseconds: 500), child: KeyedSubtree(key: ValueKey(_offen), child: _auftrag(context, gross: true, hell: _offen ? gut : null))),
          if (_offen) ...[
            const SizedBox(height: MMass.s12),
            Text(gut ? o.gut : o.schlecht, style: s.text.copyWith(fontSize: breit ? 22 : 18, height: 1.3, fontWeight: FontWeight.w600)),
            const SizedBox(height: MMass.s12),
            Zentralenwort(_wort()!),
            if (!gut && t.huegel < Maulwurftisch.zumSieg) ...[
              const SizedBox(height: MMass.s16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                decoration: BoxDecoration(color: f.flaeche, borderRadius: BorderRadius.circular(MMass.r6), border: Border(left: BorderSide(color: f.signal, width: 5))),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.maul_nachfrage, style: s.marke.copyWith(color: f.akzentHell)),
                    const SizedBox(height: 4),
                    Text(nachfrage, style: s.text.copyWith(fontSize: breit ? 20 : 17.5, height: 1.3)),
                  ],
                ),
              ),
            ],
            const SizedBox(height: MMass.s16),
            Laternenreihe(t),
          ],
          const SizedBox(height: MMass.s16),
        ],
      ),
    );
  }

  Widget _leserWaehlen(BuildContext context) {
    final l = L.of(context), t = tisch, name = t.leute[t.leiter].name, ich = _ich == t.leiter, wen = _auswahl.firstOrNull, art = Maulwurftisch.fundIn(t.nacht)!;
    return _seite(
      context,
      key: ValueKey('maul-leser-${t.schritt}'),
      titel: '${l.maul_fund}: ${fundname(l, art)}',
      text: l.maul_leser_text(name),
      knoepfe: [
        if (ich)
          MKnopf(
            key: const ValueKey('maul-gib-fund'),
            text: wen == null ? l.maul_wer_ansehen : l.maul_soll_ansehen(t.leute[wen].name),
            icon: fundzeichen(art),
            gross: true,
            onPressed: wen == null ? null : () => zieh('leser', wen),
          ),
      ],
      child: schautHoch && !ich ? handblick() : Column(
        children: [
          if (!schautHoch) ...[Zentralenwort(_wort()!), const SizedBox(height: MMass.s20)],
          Kopfwahl(leute: _leute, gewaehlt: _auswahl, marke: (zeichen: fundzeichen(art), farbe: const Color(0xFFFFCB62)), lampe: t.leiter, darf: t.darfLesen, onTipp: ich ? (i) => _tippe(i, 1) : null),
          const SizedBox(height: MMass.s16),
        ],
      ),
    );
  }

  Widget _lesen(BuildContext context) {
    final l = L.of(context), t = tisch, art = Maulwurftisch.fundIn(t.nacht)!, n = t.jetzt;
    if (n.gezeigt.isEmpty) {
      final zahl = art == Fund.foto ? 2 : 1, genug = _auswahl.length == zahl;
      return _seite(
        context,
        key: ValueKey('maul-zeig-${t.schritt}'),
        titel: fundname(l, art),
        text: art == Fund.foto ? l.maul_foto_wahl : l.maul_kartei_wahl,
        knoepfe: [
          MKnopf(key: const ValueKey('maul-ansehen'), text: genug ? l.maul_ansehen : l.maul_noch(zahl - _auswahl.length), icon: Icons.visibility_rounded, gross: true, onPressed: genug ? () => ziehFrei(['zeig', t.schritt, ..._auswahl.toList()..sort()]) : null),
        ],
        child: Kopfwahl(leute: _leute, gewaehlt: _auswahl, marke: (zeichen: fundzeichen(art), farbe: const Color(0xFFFFCB62)), darf: (i) => i != _ich, onTipp: (i) => _tippe(i, zahl)),
      );
    }
    return _seite(
      context,
      key: ValueKey('maul-lesen-${t.schritt}'),
      titel: fundname(l, art),
      rollt: false,
      knoepfe: [MKnopf(key: const ValueKey('maul-gelesen'), text: l.maul_gelesen, icon: Icons.check_rounded, gross: true, onPressed: _gesehen ? () => zieh('fertig') : null)],
      child: _geheim(
        context,
        vorn: Kartentext(zeichen: fundzeichen(art), farbe: const Color(0xFF6B4A2A), titel: fundname(l, art), text: fundtext(l, t, n, art)),
        hilfe: l.maul_fund_text,
      ),
    );
  }

  Widget _anklagen(BuildContext context) {
    final l = L.of(context), t = tisch, zahl = t.graeber.length, ein = runde.einGeraet, fertig = !ein && (_ich == null || t.gemeldet.containsKey(_ich)), genug = _auswahl.length == zahl, breit = MRahmen.doppelseite(context);
    return _seite(
      context,
      key: ValueKey('maul-anklage-${t.schritt}'),
      titel: l.maul_anklage,
      text: ein ? l.maul_anklage_ein(zahl, t.leute[t.leiter].name) : l.maul_anklage_jeder(zahl),
      knoepfe: [
        if (!fertig)
          MKnopf(
            key: const ValueKey('maul-verdacht'),
            text: genug ? l.maul_das_sind_sie : l.maul_noch(zahl - _auswahl.length),
            icon: Icons.hardware_rounded,
            gross: true,
            onPressed: genug ? () => ziehFrei(['verdacht', t.schritt, ..._auswahl.toList()..sort()]) : null,
          ),
      ],
      child: Column(
        children: [
          if (!schautHoch) ...[
            Row(children: [Expanded(child: Zentralenwort(_wort()!)), const SizedBox(width: 12), Bedenkzeit(sekunden: 180, groesse: breit ? 120 : 84, haelt: ein)]),
            const SizedBox(height: MMass.s16),
            Laternenreihe(t),
            const SizedBox(height: MMass.s16),
          ],
          Kopfwahl(kennung: 'maul-verdaechtig', leute: _leute, gewaehlt: _auswahl, marke: _rot, onTipp: fertig ? null : (i) => _tippe(i, zahl)),
          const SizedBox(height: MMass.s16),
        ],
      ),
    );
  }

  Widget _jagen(BuildContext context) {
    final l = L.of(context), t = tisch, darf = runde.einGeraet || (_ich != null && t.rollen[_ich!].graebt), wen = _auswahl.firstOrNull;
    return _seite(
      context,
      key: ValueKey('maul-jagd-${t.schritt}'),
      titel: l.maul_jagd,
      text: l.maul_jagd_text(aufzaehlung(l, [for (final i in t.graeber) t.leute[i].name])),
      knoepfe: [
        if (darf)
          MKnopf(
            key: const ValueKey('maul-jagd'),
            text: wen == null ? l.maul_noch(1) : l.maul_das_ist_sie,
            icon: Icons.visibility_rounded,
            gross: true,
            onPressed: wen == null ? null : () => zieh('jagd', wen),
          ),
      ],
      child: schautHoch && !darf ? Column(children: [handblick(), _hinweis(context, Icons.visibility_rounded, l.maul_jagd_warten)]) : Column(
        children: [
          if (!schautHoch) ...[
            Zentralenwort(_wort()!),
            _hinweis(context, Icons.visibility_rounded, l.maul_jagd_warten),
            const SizedBox(height: MMass.s16),
            Laternenreihe(t),
            const SizedBox(height: MMass.s16),
          ],
          Kopfwahl(
            kennung: 'maul-quelle',
            leute: _leute,
            gewaehlt: _auswahl,
            marke: (zeichen: Icons.visibility_rounded, farbe: const Color(0xFFFFCB62)),
            darf: (i) => !t.rollen[i].graebt,
            onTipp: darf ? (i) => _tippe(i, 1) : null,
            dazu: (i) => SizedBox(height: 20, child: t.rollen[i].graebt ? Icon(Icons.hardware_rounded, size: 19, color: MFarben.von(context).signal) : null),
          ),
          const SizedBox(height: MMass.s16),
        ],
      ),
    );
  }

  /// Die ganze Wahrheit steht auf der Bühne. Hier bleibt, wer man war und wofür man in Erinnerung bleibt.
  Widget _endeAmHandy(BuildContext context) {
    final l = L.of(context), t = tisch, ich = _ich;
    return Column(
      children: [
        const SizedBox(height: MMass.s8),
        if (ich != null)
          handblick(
            zeile: '${l.saal_maul_rolle(rollenname(l, t.rollen[ich]))} ${t.rollen[ich].graebt != t.laterneSiegt! ? l.saal_gewonnen : l.saal_nicht_gewonnen}',
            ehren: [for (final u in t.urkunden) if (u.wer == ich) urkundenname(l, u.art)],
          ),
        pokalzeile,
        const SizedBox(height: MMass.s24),
      ],
    );
  }

  Widget _ende(BuildContext context) {
    final l = L.of(context), t = tisch, s = MSchrift.von(context), f = MFarben.von(context), breit = MRahmen.doppelseite(context), leute = _leute, text = s.text.copyWith(fontSize: breit ? 19 : 16.5, height: 1.3), urkunden = t.urkunden;
    return _seite(
      context,
      key: ValueKey('maul-ende-${t.spiel}'),
      marke: l.maul_bericht,
      titel: t.laterneSiegt! ? l.maul_gerettet : l.maul_untergraben,
      text: schlusssatz(l, t),
      knoepfe: [
        MKnopf(key: const ValueKey('maul-teilen'), text: l.maul_teilen, art: MKnopfArt.zweit, icon: Icons.ios_share_rounded, onPressed: () => unawaited(zeigeNachtbericht(context, tisch: t, leute: leute))),
        if (fuehrt) MKnopf(key: const ValueKey('maul-nochmal'), text: l.maul_nochmal, icon: Icons.flashlight_on_rounded, gross: true, onPressed: () => runde.einGeraet ? los() : setState(() => _stelltAuf = true)),
      ],
      child: schautHoch ? _endeAmHandy(context) : Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Zentralenwort(_wort()!),
          const SizedBox(height: MMass.s20),
          Enthuellung(key: ValueKey('enthuellung-${t.spiel}'), tisch: t, leute: leute),
          const SizedBox(height: MMass.s20),
          if (urkunden.isNotEmpty) ...[
            Text(l.maul_urkunden, style: s.ueberschrift.copyWith(fontSize: breit ? 28 : 23, height: 1.15)),
            const SizedBox(height: MMass.s8),
            for (final u in urkunden)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Kopf(leute[u.wer], stiftfarben[u.wer % stiftfarben.length], groesse: breit ? 60 : 48, name: false),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text.rich(
                        TextSpan(children: [TextSpan(text: '${urkundenname(l, u.art)}. ', style: text.copyWith(fontWeight: FontWeight.w700, color: f.akzentHell)), TextSpan(text: '${leute[u.wer].name} ${urkundentext(l, u.art)}.')]),
                        style: text,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: MMass.s12),
          ],
          pokalzeile,
          const SizedBox(height: MMass.s20),
          Wahrheitsblatt(tisch: t, vorrat: _v!),
          const SizedBox(height: MMass.s24),
        ],
      ),
    );
  }
}
