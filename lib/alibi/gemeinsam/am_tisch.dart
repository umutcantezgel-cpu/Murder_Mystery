import 'dart:async';

import 'package:flutter/foundation.dart' show ChangeNotifier, listEquals;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:provider/provider.dart';

import '../../app/router.dart';
import '../../ermittlung/gemeinsam/runde.dart';
import '../../ermittlung/gemeinsam/teile.dart';
import '../../ermittlung/gemeinsam/zugfolge.dart';
import '../../geraet/wach_bleiben.dart';
import '../../grosse_buehne/leinwand.dart';
import '../../grosse_buehne/reihe.dart';
import '../../klang/klang.dart';
import '../../klang/regie.dart';
import '../../l10n/lookup.dart';
import '../../meta/meta_store.dart';
import '../../stammrunde/melden.dart';
import '../../stammrunde/stand.dart' show Glanz;
import '../../stil/stil.dart';
import '../teile.dart';
import '../zeichen.dart';
import 'leiste.dart';

/// Die Regeln eines Spiels, das sich nur durch Züge ändert: Nach denselben Zügen steht auf jedem Gerät dasselbe.
abstract interface class Tischregeln {
  /// Kennung und Name aller am Tisch, in fester Reihenfolge.
  List<(String, String)> get sitze;

  /// Zählt mit allem, was den Tisch weiterbringt.
  int get schritt;

  /// Wird gerade gespielt, sodass sich das Merken lohnt?
  bool get laeuft;

  /// Der Platz im Spiel; `null`, wer nur zusieht.
  int? platz(String wer);
  bool darf(Zug z);
  bool wende(Zug z);
}

/// Dasselbe Spiel als Nummer in einem größeren: Die Züge gehen durch dessen Liste, und das Merken, die Plätze und der
/// Ausgang sind seine Sache (`lib/bunterabend/`).
class Nebentisch {
  const Nebentisch({required this.folge, required this.marke, required this.raus});
  final Tischfolge folge;

  /// Steht statt der Runde über jeder Seite.
  final String marke;
  final VoidCallback raus;
}

/// Die Züge eines Spiels, das in einem größeren steckt: gelesen wird, was dessen Tisch dafür aufhebt, und was die Seite
/// anmeldet, geht verpackt in die große Liste.
class Innenfolge extends ChangeNotifier implements Tischfolge {
  Innenfolge({required this.aussen, required this.lies, required this.huelle});
  final Tischfolge Function() aussen;
  final List<Zug> Function() lies;
  final List<Object?> Function() huelle;

  @override
  List<Zug> get zuege => lies();
  @override
  int get laenge => zuege.length;
  @override
  int get fassung => aussen().fassung;
  @override
  bool Function() get leitet => aussen().leitet;
  @override
  void bestehe(List<Object?> was) => aussen().bestehe([...huelle(), ...was]);

  /// Der große Tisch hat neue Züge.
  void melde() => notifyListeners();
}

/// Was jede Seite braucht, an der alle mit dem eigenen Gerät am selben Tisch sitzen: Züge holen und schicken, aufschreiben,
/// wer da ist, Zurufe zeigen und nach einer Weile nicht länger auf jemanden warten.
mixin AmTisch<W extends StatefulWidget, T extends Tischregeln> on State<W> {
  Ermittlungsrunde get runde;

  /// Kennung des Spiels in [RundenKapitel].
  String get spielId;

  /// Gesetzt, wenn dieses Spiel nur eine Nummer in einem größeren ist.
  Nebentisch? get neben => null;

  /// Ein leerer Tisch, auf dem gleich alle bisherigen Züge ausgeführt werden.
  T neuerTisch();

  /// Was die Zurufe heißen, je Kennung.
  List<Tischruf> zurufe(L l);

  /// Merkt sich, wo das Spiel steht, bevor neue Züge kommen; [geaendert] bekommt es danach zurück.
  Object? stelle();
  void geaendert(Object? vorher);

  /// Ein neuer Schritt: Was nur dieses Gerät angeht, wird abgeräumt.
  void neuerSchritt();

  /// Was jemand kurz herüberwinkt, außer Zurufen.
  void wink(String von, List<Object?> was) {}

  /// Zurufe gehen an alle in der Runde. Wer nicht am selben Tisch sitzt, bleibt hier ungehört.
  bool hoert(String von) => true;

  late final MetaStore meta = context.read<MetaStore>();
  late final RundenKapitel _lauf = runde.kapitel!;
  late T tisch;
  Tischfolge? _folge;
  int _pos = 0, _fassung = 0, _schritt = -1;

  /// Wer am längsten am Tisch sitzt, auf jedem Gerät dieselbe Person.
  String? _erste;

  /// So lange wartet man höflich, dann darf man die anderen überspringen.
  static const geduld = Duration(seconds: 25);

  /// Läuft im Spiel eine Uhr, wartet man wenigstens, bis sie um ist.
  Duration get geduldsfaden => geduld;
  Timer? _geduld, _rufUhr;
  bool ungeduldig = false;
  ({String von, String ruf})? _ruf;

  String get meineId => runde.ich;

  /// Wer bei der letzten Meldung vor dem Gerät saß.
  late String _wer;

  @override
  void initState() {
    super.initState();
    _wer = meineId;
    if (neben == null) Wachhalter.instanz.an();
  }

  @override
  void dispose() {
    _heim?.cancel();
    _geduld?.cancel();
    _rufUhr?.cancel();
    if (neben == null) Wachhalter.instanz.aus();
    runde.removeListener(_rundeNeu);
    switch (_folge) {
      case final Zugfolge z:
        runde.verlasseSaal(z);
        z.dispose();
      case final z?:
        z.removeListener(_zuegeNeu);
        runde.hoereWeg(_wink);
      case null:
    }
    super.dispose();
  }

  /// Sobald der Vorrat gelesen ist.
  void setzDich() {
    tisch = neuerTisch();
    if (neben case final n?) {
      final z = _folge = n.folge;
      _hole();
      z.addListener(_zuegeNeu);
      runde
        ..addListener(_rundeNeu)
        ..hoereWinke(_wink);
      return _raeumeAuf();
    }
    final alt = meta.ermittlungsStand(rundenPlatz(_lauf.id));
    final z = _folge = runde.verhandle(
      darf: (z) {
        _hole();
        return tisch.darf(z);
      },
      bisher: (alt?['runde'] as Map?)?['lauf'] == _lauf.lauf ? Zugfolge.ausJson(alt!['zuege']) : const [],
    );
    _hole();
    z.addListener(_zuegeNeu);
    runde
      ..addListener(_rundeNeu)
      ..hoereWinke(_wink)
      ..tut(spielId);
    _platziere();
    _raeumeAuf();
  }

  void _hole() {
    final z = _folge;
    if (z == null) return;
    if (_fassung != z.fassung) {
      _fassung = z.fassung;
      tisch = neuerTisch();
      _pos = 0;
    }
    for (final zug in z.zuege.skip(_pos)) {
      tisch.wende(zug);
      if (!tisch.sitze.any((s) => s.$1 == _erste)) _erste = tisch.sitze.firstOrNull?.$1;
    }
    _pos = z.laenge;
  }

  /// Wer die Liste führt, schreibt auf, wer am Tisch sitzt, auch wenn jemand kommt oder geht.
  void _platziere() {
    final z = _folge;
    if (z is! Zugfolge || !z.leitet()) return;
    _hole();
    final wer = [if (!runde.buehne) (meineId, runde.ichName), for (final m in runde.imKapitel) (m.id, m.name)]..sort((a, b) => a.$1.compareTo(b.$1));
    if (wer.isNotEmpty && !listEquals(wer, tisch.sitze)) z.ziehe(['sitz', for (final (id, name) in wer) [id, name]]);
  }

  void _rundeNeu() {
    if (!mounted) return;
    _platziere();
    if (runde.buehne && neben == null) _schauObAlleWeg();
    if (_wer != meineId) {
      // Das Gerät ist weitergewandert: Was die Person davor angetippt hat, geht niemanden etwas an.
      _wer = meineId;
      neuerSchritt();
    }
    setState(() {});
  }

  bool _warenDa = false;
  Timer? _heim;

  /// Sind alle Handys wieder am Treffpunkt, geht auch die Bühne dorthin. Schläft nur jemandem das Handy ein, bleibt sie.
  void _schauObAlleWeg() {
    if (runde.imKapitel.isNotEmpty) {
      _warenDa = true;
      _heim?.cancel();
      _heim = null;
    } else if (_warenDa && runde.anwesend.isNotEmpty) {
      _heim ??= Timer(const Duration(milliseconds: 1500), () {
        if (mounted) raus();
      });
    }
  }

  void _zuegeNeu() {
    if (!mounted) return;
    final vorher = stelle();
    _hole();
    if (_folge case final Zugfolge z) meta.merkeErmittlung(rundenPlatz(_lauf.id), tisch.laeuft ? {'runde': {'lauf': _lauf.lauf}, 'zuege': z.alsJson()} : null);
    geaendert(vorher);
    _raeumeAuf();
    setState(() {});
  }

  void _raeumeAuf() {
    if (_schritt == tisch.schritt) return;
    _schritt = tisch.schritt;
    ungeduldig = false;
    neuerSchritt();
    _geduld?.cancel();
    // Wer noch fehlt, sitzt daneben und sieht es selbst.
    if (runde.einGeraet) return;
    _geduld = Timer(geduldsfaden, () => setState(() => ungeduldig = true));
  }

  void _wink(String von, Object? was) {
    if (!mounted) return;
    switch (was) {
      case ['ruf', final String ruf]:
        if (hoert(von)) _zeigeRuf(von, ruf);
      case final List<Object?> w:
        wink(von, w);
    }
  }

  /// Zurufe, die man nicht nur liest.
  static const _rufklang = {'applaus': 'bunt_applaus', 'bravo': 'bunt_jubel', 'buh': 'bunt_buh', 'glueck': 'bunt_glueck', 'spannend': 'bunt_wirbel', 'schnell': 'bunt_eile'};

  void _zeigeRuf(String von, String ruf) {
    if (!zurufe(L.of(context)).any((r) => r.id == ruf)) return;
    // Beifall und Buhrufe kommen von dem Platz, an dem jemand ruft. Die anderen hören sie
    // nur leise mit, sonst klatschte in einem Zimmer jedes Handy.
    // Hängt eine Bühne an der Wand, kommt alles von dort.
    final nah = runde.buehne || von == meineId && !runde.hatBuehne || Musikregie.instanz.gastHoert.value;
    switch (_rufklang[ruf]) {
      case final name? when nah || runde.fuehrtKlang:
        Klang.instanz.spiele(name, laut: nah ? 0.8 : 0.35);
      case _:
        Klang.instanz.spiele('tippen', varianten: 3, laut: 0.6);
    }
    setState(() => _ruf = (von: von, ruf: ruf));
    _rufUhr?.cancel();
    _rufUhr = Timer(const Duration(milliseconds: 3600), () => setState(() => _ruf = null));
  }

  void rufe(String ruf) {
    runde.winke(['ruf', ruf]);
    _zeigeRuf(meineId, ruf);
  }

  /// Mehrere ziehen zugleich, darum bleibt die Liste an jedem Zug dran, bis er steht oder zu spät kommt.
  void zieh(String was, [Object? mit, Object? dazu]) => _folge!.bestehe([was, tisch.schritt, ?mit, ?dazu]);

  /// Ein Zug, der zu keinem Schritt gehört, etwa der erste.
  void ziehFrei(List<Object?> was) => _folge!.bestehe(was);

  /// Stellt dieses Gerät das Spiel ein? Hat die Bühne eingeladen, tut es, wer zuerst da war.
  bool get fuehrt => !runde.buehne && (runde.gastgeber || (runde.hatBuehne ? _erste == meineId && !runde.imKapitel.any((m) => runde.istGastgeber(m.id)) : _folge!.leitet()));

  /// Eine Bühne zeigt, was alle sehen. Auf dem Handy bleibt, was man selbst zu tun hat.
  bool get schautHoch => runde.hatBuehne && !runde.buehne;
  void raus() => neben == null ? context.go(runde.buehne ? Routes.grosseBuehne : Routes.gemeinsam) : neben!.raus();

  /// Die Liste aller Züge, für Spiele, die andere in sich tragen.
  Tischfolge get folge => _folge!;

  /// Was eben jemand gerufen hat, für die Bühne.
  ({String von, String text})? get ruf => switch (_ruf) { final r? => (von: r.von, text: zurufe(L.of(context)).firstWhere((x) => x.id == r.ruf).text), null => null };
  LookDef lookVon(String id) => id == meineId ? runde.ichLook : runde.wer(id)?.look ?? const LookDef();
  Color stiftVon(String id) => stiftfarben[(tisch.platz(id) ?? tisch.sitze.indexWhere((s) => s.$1 == id)).clamp(0, stiftfarben.length - 1)];

  /// Wer am Tisch die Runden einstellt, für die anderen zum Lesen.
  String get wirt => switch (runde.wirtIstBuehne ? tisch.sitze.where((s) => s.$1 == _erste).firstOrNull?.$2 ?? '' : (runde.gastgeber ? runde.ichName : runde.gastgeberName)) { '' => runde.mitspieler.firstOrNull?.name ?? '', final n => n };

  /// Trägt das Spiel ins Buch der Stammrunde ein. Als Nummer in einem größeren zählt es dort nicht, und wer nur zusieht,
  /// schreibt nichts mit.
  void insBuch(Iterable<(String id, String name)> leute, {Iterable<int> sieger = const [], bool? geschafft, Map<Glanz, Iterable<int>> glanz = const {}}) {
    if (neben != null || !runde.einGeraet && tisch.platz(meineId) == null) return;
    meldeRunde(
      meta,
      spiel: spielId,
      leute: [for (final (id, name) in leute) (name: name, look: lookVon(id))],
      sieger: sieger,
      geschafft: geschafft,
      jeder: !runde.einGeraet,
      glanz: glanz,
      kennung: runde.einGeraet ? null : '${_lauf.lauf}-${tisch.schritt}',
    );
  }

  /// Steht unter dem Ergebnis, sobald [insBuch] gemeldet hat.
  Widget get pokalzeile => neben == null ? Pokalzeile(hin: runde.einGeraet) : const SizedBox.shrink();

  // --- Auf der großen Bühne -----------------------------------------------------------

  /// Eine Seite für den großen Bildschirm (`lib/grosse_buehne/`). Unten sitzen alle, die mitspielen.
  Widget saal(BuildContext context, {Key? key, String? marke, String? titel, String? text, Widget? ecke, Widget? reihe, bool vorhang = true, required Widget child}) => Leinwand(
    onZu: raus,
    vorhang: vorhang,
    child: KeyedSubtree(key: key, child: Builder(builder: (context) => Saalseite(marke: marke, titel: titel, text: text, ecke: ecke, reihe: reihe, child: child))),
  );

  /// Die erste Reihe: [leute] nach Kennung und Name, dazu etwa die Punkte.
  Widget saalreihe(Iterable<(String, String)> leute, {Set<int> dran = const {}, Set<int> fertig = const {}, String? Function(int i)? dazu, bool Function(String id)? da}) {
    final gerufen = ruf;
    return ErsteReihe([
      for (final (i, (id, name)) in leute.indexed)
        (platz: (look: lookVon(id), name: name), farbe: stiftVon(id), da: da?.call(id) ?? tisch.sitze.any((s) => s.$1 == id), dran: dran.contains(i), fertig: fertig.contains(i), dazu: dazu?.call(i), ruf: gerufen?.von == id ? gerufen!.text : null),
    ]);
  }

  // --- Rahmen -----------------------------------------------------------------------

  /// Legt den Tischruf von eben über [seite]. Am Rechner steht er in der Leiste, am Handy ist dort kein Platz.
  Widget mitZuruf(BuildContext context, Widget seite) => Stack(
    children: [
      Positioned.fill(child: seite),
      if (_ruf != null && !runde.buehne && !MRahmen.doppelseite(context))
        Positioned(top: MediaQuery.paddingOf(context).top + 12, left: 16, right: 76, child: IgnorePointer(child: Align(alignment: Alignment.topLeft, child: _blase(context)))),
    ],
  );

  /// Der Tischruf für die Leiste am Rechner.
  Widget? leistenruf(BuildContext context) => _ruf != null && MRahmen.doppelseite(context) ? _blase(context, groesse: 40) : null;

  Widget _blase(BuildContext context, {double groesse = 52}) {
    final l = L.of(context), r = _ruf!;
    return Zurufblase(
      key: ObjectKey(r),
      look: lookVon(r.von),
      farbe: stiftVon(r.von),
      groesse: groesse,
      text: l.alibi_ruft(r.von == meineId ? runde.ichName : runde.nameVon(r.von), zurufe(l).firstWhere((x) => x.id == r.ruf).text),
    );
  }

  /// Über jeder Seite: wer anklopft, ob die Verbindung steht, und die Leiste.
  Widget tischkopf(BuildContext context, [Widget leiste = const SizedBox.shrink()]) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final gast in runde.gastgeber && !runde.buehne ? runde.gruppe.klopfendeJetzt : const []) Padding(padding: const EdgeInsets.only(bottom: MMass.s12), child: KlopfZettel(runde: runde, gast: gast)),
      if (!runde.verbunden) Padding(padding: const EdgeInsets.only(bottom: MMass.s12), child: RundenZettel(text: L.of(context).online_fehler_relay, icon: Icons.cloud_off_rounded)),
      leiste,
    ],
  );

  /// Etwas steht dem Spiel im Weg: zu wenige Leute oder verschiedene Fassungen.
  Widget meldung(BuildContext context, {required String titel, required String text, required IconData zeichen}) => Tischseite(
    titel: titel,
    text: text,
    onZu: raus,
    kopf: tischkopf(context),
    knoepfe: [MKnopf(text: L.of(context).gemeinsam_runde, art: MKnopfArt.zweit, icon: Icons.groups_rounded, onPressed: raus)],
    child: Padding(padding: const EdgeInsets.symmetric(vertical: 40), child: Icon(zeichen, size: 120, color: MFarben.von(context).akzent)),
  );
}
