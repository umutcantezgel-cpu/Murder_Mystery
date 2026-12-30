import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../boule/kunst.dart';
import '../boule/partie.dart';
import '../boule/platz_bild.dart';
import '../boule/platz_leute.dart';
import '../boule/regeln.dart';
import '../einsatz/bausteine.dart' show RundKnopf;
import '../game/scene/figur_rig.dart' show Taetigkeit;
import '../game/scene/figure_painter.dart' show FigureLook;
import '../klang/geschichte.dart';
import '../klang/klang.dart';
import '../klang/szenenstimmen.dart';
import '../l10n/lookup.dart';
import '../schach/brett_ansicht.dart' show SchachbrettState;
import '../stil/stil.dart';
import '../ui/widgets/portrait.dart';
import 'boule.dart';
import 'leben.dart';

/// Was auf dem Platz gerade geschieht.
enum Boulephase { laedt, wahl, zielen, holtAus, denkt, fliegt, liegt, gezaehlt, aus }

/// Auf dem Bouleplatz im Stadtpark: eine Partie bis sieben mit [wer]. Ohne [wer] sucht man sich an der Kiste jemanden aus.
class Boulespiel extends StatefulWidget {
  const Boulespiel({super.key, required this.leben, required this.wer, required this.onZu, this.ich = const LookDef(), this.stimmen, this.zufall});
  final Stadtleben leben;
  final String? wer;

  /// Der eigene Detektiv: Sein Ärmel ist beim Werfen zu sehen.
  final LookDef ich;
  final VoidCallback onZu;

  /// Wer hier redet, hat eine Stimme, und Emil liest seine Karten vor. Ohne Aufnahme bleibt es beim Text.
  final Szenenstimmen? stimmen;

  /// Für Tests: So ist jede Partie dieselbe.
  final math.Random? zufall;

  @override
  State<Boulespiel> createState() => BoulespielState();
}

class BoulespielState extends State<Boulespiel> with SingleTickerProviderStateMixin {
  Bouleheft? heft;
  Boulepartie? partie;
  String? wer;

  /// Allein auf dem Platz: Emils Karte, der wievielte Versuch, und was beim Werfen bisher zusammenstieß.
  Kunststueck? kunst;
  int versuch = 1;
  final Set<Stoss> _gehoert = {};
  bool _brief = false;
  Boulephase phase = Boulephase.laedt;

  late final math.Random _r = widget.zufall ?? math.Random();
  late final Ticker _uhr = createTicker(_tick);
  Duration _zuletzt = Duration.zero;
  final Platzbild bild = Platzbild();
  Platzkulisse? _kulisse;
  final FocusNode _kies = FocusNode(debugLabel: 'Kies');

  /// Wohin gezielt wird, und wie lange die Hand schon ausgeholt hat. Gezählt wird Bild für Bild: Es gilt der Ring, den man sieht.
  Wurfart art = Wurfart.legen;
  double zielX = 0, zielY = 7;
  double _schwung = 0;
  bool _nah = false, _tippt = false;
  final Set<LogicalKeyboardKey> _pfeile = {};
  double _pfeilZeit = 0;

  Blick _blickZiel = Blick.werfen;
  Kugel? _wurf;
  Wurfziel? _gewollt;
  double _armZiel = 0, _seit = 0, _ruhe = 0, _atem = 0, _gansZeit = 4;

  /// Hat man die Kugel schon ausrollen hören? Und wie lange wartet die eigene Hand schon?
  bool _gelandet = false, _rollt = false;
  double _wartet = 0;

  /// Die beste Kugel des anderen vor dem Wurf: Wurde sie weggeschossen?
  (Kugel, double, double)? _vorher;

  final List<String> _saetze = [];
  String? _meldung;
  PortraitStimmung _miene = PortraitStimmung.ruhig;
  bool _spricht = false;
  Timer? _mund, _naechster;
  int _n = 0;

  Boulestand get _stand => widget.leben.stand.boule;
  Boulegegner get gegner => heft!.gegner[wer]!;
  String get _name => widget.leben.stadt.leute[wer]!.name;
  Platzlicht get _licht => Platzlicht(widget.leben.zeit, widget.leben.wetter);

  /// Wie groß der Ring ist, wenn man so lange ausgeholt hat: Er schließt sich und geht wieder auf.
  static double ring(double s) => 0.03 + 0.5 * (0.5 + 0.5 * math.cos(2 * math.pi * s / umlauf));
  static const umlauf = 1.8;

  @override
  void initState() {
    super.initState();
    // Zum Zielen gehören alle Pfeile dem Platz. Zurück an der Fernbedienung führt zu den Knöpfen.
    MFokus.beiZurueck(_kies, _kies.nextFocus);
    unawaited(_lade());
  }

  Future<void> _lade() async {
    final h = await Bouleheft.laden();
    if (!mounted) return;
    heft = h;
    _kulisse = Platzkulisse(_licht);
    final ich = FigureLook.fromLook(widget.ich);
    bild
      ..ich = (aermel: ich.coat, haut: ich.skin)
      ..art = _stand.kugeln;
    unawaited(_uhr.start());
    if (widget.wer case final w?) return beginne(w);
    Klang.instanz.spiele('boule_kiste', laut: 0.5);
    setState(() => phase = Boulephase.wahl);
  }

  @override
  void dispose() {
    _mund?.cancel();
    _naechster?.cancel();
    _uhr.dispose();
    _kies.dispose();
    _kulisse?.dispose();
    bild.dispose();
    super.dispose();
  }

  // --- Ablauf ------------------------------------------------------------------------------

  void beginne(String mit) {
    wer = mit;
    kunst = null;
    final alt = _stand.partie, weiter = alt != null && alt.gegner == mit;
    final p = partie = Boulepartie(Platz.bei(widget.leben.wetter), anwurf: weiter ? alt.anwurf : (_stand.gespielt(mit).isEven ? Seite.ich : Seite.gegner), zufall: _r);
    if (weiter) {
      p
        ..punkte[Seite.ich] = alt.ich
        ..punkte[Seite.gegner] = alt.er
        ..runde = alt.runde;
    }
    final er = FigureLook.fromLook(widget.leben.stadt.leute[mit]!.look);
    bild
      ..er = (aermel: er.coat, haut: er.skin)
      ..welt = p.welt;
    _stelleAuf(er, mit);
    _raeume();
    _sage(gegner.satz('start', _stand.gespielt(mit)), PortraitStimmung.freundlich);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _kies.requestFocus();
    });
    _reihum(begruesst: true);
  }

  /// Wer daneben steht: Der andere wartet, zwei Nachbarn sitzen auf der Bank, und die Gans ist sowieso da.
  Platzgast? _gast, _selbst;
  void _stelleAuf(FigureLook er, String mit) {
    final leute = widget.leben.stadt.leute, andere = [for (final n in Bouleheft.spieler) if (n != mit && leute.containsKey(n)) n], um = _stand.gespielt(mit) + mit.length;
    bild.gaeste
      ..clear()
      ..addAll([
        _gast = Platzgast(er, x: Platzgast.wartet.$1, y: Platzgast.wartet.$2),
        _selbst = Platzgast(FigureLook.fromLook(widget.ich), x: Platzgast.vorn.$1, y: Platzgast.vorn.$2, versatz: 2.1),
        for (final (i, x) in const [(0, 3.05), (1, 4.15)]) Platzgast(FigureLook.fromLook(leute[andere[(um + i * 2) % andere.length]]!.look), x: x, y: 10.12, sitzt: true, versatz: 4.0 + i * 1.7)
            ..blickX = -0.45
            ..blickY = 0.85,
        _gans(),
      ]);
  }

  static Platzgast _gans() => Platzgast.gans(x: -4.3, y: 9.9)..tempo = 0.55;

  /// Wer wirft, geht nach vorn. Der andere stellt sich daneben.
  void _tauscheAus() {
    final gleich = _still;
    _gast?.geh(partie!.dran == Seite.gegner ? Platzgast.vorn : Platzgast.wartet, gleich: gleich);
    _selbst?.geh(partie!.dran == Seite.ich ? Platzgast.vorn : Platzgast.wartet, gleich: gleich);
  }

  /// Wie knapp es steht: 0, solange beide unter vier Punkten sind, 1 bei sechs zu sechs.
  double get knapp {
    if (partie case final p? when kunst == null) {
      final ich = p.punkte[Seite.ich]!, er = p.punkte[Seite.gegner]!, vorn = math.max(ich, er);
      return ((vorn - 3) / 3).clamp(0.0, 1.0) * (1 - (ich - er).abs() / 4).clamp(0.0, 1.0);
    }
    return 0;
  }

  bool get _still => MBewegung.ruhig(context);

  // --- Emils Karten ------------------------------------------------------------------------

  /// Nimmt eine Karte vom Stapel: [k], sonst die erste, die noch nicht geschafft ist.
  void nimmKarte([Kunststueck? k]) {
    final alle = heft!.kunst;
    kunst = k ?? alle.firstWhere((x) => !_stand.kunst.contains(x.id), orElse: () => alle.first);
    wer = null;
    _gast = _selbst = null;
    bild.gaeste
      ..clear()
      ..add(_gans());
    versuch = 1;
    _brief = false;
    widget.stimmen?.sprich('emil', kunst!.text);
    _saetze.clear();
    _meldung = null;
    final erster = kunst!.sau;
    art = Wurfart.legen;
    zielX = erster[0];
    zielY = erster[1] - 0.12;
    _legeAus();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _kies.requestFocus();
    });
  }

  /// Legt alles so hin, wie es auf der Karte steht. Wohin man zuletzt gezielt hat, bleibt stehen.
  void _legeAus() {
    final k = kunst!, p = partie = Boulepartie(const Platz(), jeder: k.wuerfe, anwurf: Seite.ich, zufall: _r);
    p
      ..rest[Seite.gegner] = 0
      ..welt = k.welt(p.platz);
    _raeume();
    _gehoert.clear();
    bild
      ..welt = p.welt
      ..zaehlt = k.gemeint
      ..kreis = k.kreis;
    _kunstZielt();
  }

  void _kunstZielt() {
    final k = kunst!, nr = k.wuerfe - partie!.rest[Seite.ich]!;
    bild
      ..hand = Seite.ich
      ..handSau = false
      ..arm = -0.6
      ..stern = _hilft ? (x: k.loesung[nr].x, y: k.loesung[nr].y) : null;
    _armZiel = 0;
    _nah = false;
    _blickZiel = Blick.werfen;
    setState(() => phase = Boulephase.zielen);
    _zeigeZiel();
  }

  /// Nach vier Versuchen zeigt Emil, wie er es gemacht hat.
  bool get _hilft => versuch > 4;

  void _kunstLiegt(Kugel wurf) {
    final k = kunst!, p = partie!, l = L.of(context);
    if (p.rest[Seite.ich]! > 0) {
      _meldung = l.boule_noch_wurf;
      setState(() => phase = Boulephase.liegt);
      _naechster = Timer(const Duration(milliseconds: 700), _kunstZielt);
      return;
    }
    if (!k.geschafft(p.welt, wurf, _gehoert)) {
      _meldung = l.boule_nicht_ganz;
      versuch++;
      setState(() => phase = Boulephase.liegt);
      _naechster = Timer(const Duration(milliseconds: 1300), _legeAus);
      return;
    }
    final alle = heft!.kunst, vorher = _stand.kunst.length;
    _stand.kunst.add(k.id);
    _brief = _stand.kunst.length == alle.length && vorher < alle.length;
    bild
      ..zaehlt = {...k.gemeint, wurf.nr}
      ..stern = null;
    final sau = p.welt.sau!;
    _blickZiel = Blick.zwischen(Blick.werfen, Blick.auf((wurf.x + sau.x) / 2, (wurf.y + sau.y) / 2), 0.7);
    _meldung = l.boule_geschafft;
    Klang.instanz.spiele('erfolg', laut: 0.5);
    widget.stimmen?.sprich('emil', k.rueck);
    setState(() => phase = Boulephase.gezaehlt);
    widget.leben.gesichert();
  }

  /// Die nächste Karte im Stapel, auch wenn diese noch nicht geschafft ist. Nach einer geschafften die nächste offene.
  void andereKarte([int um = 1]) {
    if (kunst == null || phase == Boulephase.fliegt || phase == Boulephase.holtAus) return;
    _naechster?.cancel();
    final alle = heft!.kunst, i = alle.indexOf(kunst!), offen = [for (var n = 1; n < alle.length; n++) alle[(i + n * um) % alle.length]];
    nimmKarte(phase == Boulephase.gezaehlt ? offen.firstWhere((k) => !_stand.kunst.contains(k.id), orElse: () => offen.first) : offen.first);
  }

  /// Zurück zur Kiste: jemand anderen fragen oder andere Kugeln nehmen.
  void zurKiste() {
    widget.stimmen?.still();
    _naechster?.cancel();
    _mund?.cancel();
    kunst = null;
    partie = null;
    wer = null;
    bild.welt = null;
    setState(() => phase = Boulephase.wahl);
  }

  void nimmKugeln(Kugelsatz k) {
    setState(() => bild.art = _stand.kugeln = k.art);
    Klang.instanz.spiele('boule_hand', laut: 0.6);
    widget.leben.gesichert();
  }

  void _raeume() {
    bild
      ..kreis = null
      ..stern = null
      ..spuren.clear()
      ..staub.clear()
      ..zaehlt = const {}
      ..band = null;
  }

  /// Wer jetzt wirft.
  /// [begruesst]: Gerade wurde die Hand gegeben. Dann wirft der andere das Schweinchen ohne ein weiteres Wort.
  void _reihum({bool begruesst = false}) {
    final p = partie!;
    _naechster?.cancel();
    _tauscheAus();
    bild
      ..hand = p.dran
      ..handSau = p.ohneSau
      ..arm = -0.6;
    _armZiel = 0;
    _nah = false;
    _blickZiel = Blick.werfen;
    if (p.dran == Seite.ich) {
      final sau = p.welt.sau;
      art = Wurfart.legen;
      zielX = sau?.x ?? 0;
      zielY = sau == null ? 7 : sau.y - 0.12;
      setState(() => phase = Boulephase.zielen);
      _zeigeZiel();
    } else {
      setState(() => phase = Boulephase.denkt);
      bild.ziel = null;
      if (p.ohneSau && !begruesst) _sage(gegner.satz('sau', p.runde), PortraitStimmung.freundlich);
      unawaited(_gegnerWirft(p));
    }
  }

  Future<void> _gegnerWirft(Boulepartie p) async {
    final uhr = Stopwatch()..start();
    final z = await Boulekopf(p, gegner.hand).denke(pause: () => Future<void>.delayed(Duration.zero));
    if (!mounted || !identical(p, partie)) return;
    _armZiel = -1;
    _dann(math.max(350, 1300 - uhr.elapsedMilliseconds), () => _werfe(z));
  }

  /// Nach [ms] geht es weiter. Ist der andere mitten im Satz, darf er ihn zu Ende sagen, höchstens fünf Sekunden lang.
  void _dann(int ms, VoidCallback los, {int noch = 25}) => _naechster = Timer(Duration(milliseconds: ms), () {
    if (noch > 0 && wer != null && _saetze.isNotEmpty && (widget.stimmen?.klingt(wer, _saetze.first) ?? false)) return _dann(200, los, noch: noch - 1);
    los();
  });

  /// Die Hand geht zurück, der Ring schließt sich.
  void holeAus() {
    if (phase != Boulephase.zielen) return;
    _schwung = 0;
    _armZiel = -1;
    setState(() => phase = Boulephase.holtAus);
  }

  /// Losgelassen: Wie groß der Ring gerade ist, so weit kann die Kugel danebengehen.
  void lassLos() {
    if (phase != Boulephase.holtAus) return;
    final s = _schwung, daneben = math.max(0.0, ring(s) - 0.05) * (partie!.ohneSau ? 0.6 : 1), a = _r.nextDouble() * 2 * math.pi, l = L.of(context);
    _stand.kann = true;
    _meldung = ring(s) < 0.12 ? l.boule_ruhig : (s % umlauf < umlauf / 2 ? l.boule_frueh : l.boule_spaet);
    _werfe((art: art, x: zielX + math.cos(a) * daneben * 0.62, y: zielY + math.sin(a) * daneben));
  }

  void _werfe(Wurfziel z) {
    _wartet = 0;
    final p = partie!, w = p.welt;
    final besser = w.sau == null ? null : w.reihe(Boulepartie.andere(p.dran)).firstOrNull;
    _vorher = besser == null ? null : (besser, besser.x, besser.y);
    _gewollt = z;
    _seit = 0;
    _armZiel = 1;
    bild.ziel = null;
    setState(() => phase = Boulephase.fliegt);
  }

  /// Der Arm ist vorn, die Kugel verlässt die Hand.
  void _los() {
    final p = partie!, k = _wurf = p.wirf(_gewollt!);
    _gewollt = null;
    _gelandet = _rollt = false;
    bild
      ..spuren.add([])
      ..arm = 1;
    if (bild.spuren.length > 10) bild.spuren.removeAt(0);
    Klang.instanz.spiele('boule_schwung', laut: k.istSau ? 0.3 : 0.5);
  }

  void _stoss(Stoss was, double fest) {
    final k = _wurf;
    _gehoert.add(was);
    switch (was) {
      case Stoss.boden:
        _gelandet = true;
        Klang.instanz.spiele(_licht.schnee ? 'boule_schnee' : k != null && k.istSau ? 'boule_sau_kies' : 'boule_kies', laut: 0.3 + fest * 0.6);
        if (k != null) bild.staub.add((x: k.x, y: k.y, kraft: fest, seit: 0));
      case Stoss.kugel:
        Klang.instanz.spiele('boule_klack', laut: 0.2 + fest * 0.8);
      case Stoss.sau:
        Klang.instanz.spiele('boule_sau', laut: 0.2 + fest * 0.6);
      case Stoss.balken:
        Klang.instanz.spiele('boule_balken', laut: 0.3 + fest * 0.7);
    }
  }

  /// Alles liegt still: Was sagt der andere dazu, und wer ist dran?
  void _ausgerollt() {
    final p = partie!, k = _wurf!, ich = !k.istSau && k.seite == Seite.ich, l = L.of(context);
    _wurf = null;
    if (kunst != null) {
      bild
        ..hand = null
        ..neu();
      return _kunstLiegt(k);
    }
    final gut = p.liegt();
    bild
      ..hand = null
      ..neu();
    String? satz;
    var miene = PortraitStimmung.ruhig;
    var toll = false;
    if (k.istSau) {
      _meldung = gut ? null : l.boule_sau_kurz;
    } else {
      final st = p.welt.stand!, weit = k.bis(p.welt.sau!), vorn = st.seite == k.seite && p.welt.reihe(k.seite!).first == k;
      final weg = switch (_vorher) { (final b, final x, final y) => math.sqrt(math.pow(b.x - x, 2) + math.pow(b.y - y, 2)) > 0.4, _ => false };
      _n++;
      if (weg && st.seite == k.seite) {
        satz = gegner.satz(ich ? 'weg' : 'schuss', _n);
        toll = true;
        miene = ich ? PortraitStimmung.erschrocken : PortraitStimmung.freundlich;
      } else if (vorn && (weit < 0.35 || _n.isEven)) {
        satz = gegner.satz(ich ? 'lob' : 'gut', _n);
        toll = true;
        miene = PortraitStimmung.freundlich;
      } else if (weit > 1.1 || !vorn && !ich && _n % 3 == 0) {
        satz = gegner.satz(ich ? 'trost' : 'schlecht', _n);
        miene = ich ? PortraitStimmung.freundlich : PortraitStimmung.erschrocken;
      }
      _meldung = st.seite == Seite.ich ? l.boule_vorn_ich : l.boule_vorn_er(_name);
    }
    if (toll) {
      (ich ? _selbst : _gast)?.reagiert(Taetigkeit.hurra);
      _bankFreut(vielleicht: true);
    }
    setState(() => phase = Boulephase.liegt);
    if (satz != null) _sage(satz, miene);
    // Wer selbst dran ist, muss nicht warten, bis der andere ausgeredet hat.
    p.rundeAus ? _dann(1100, _zaehle) : _naechster = Timer(Duration(milliseconds: k.istSau ? 700 : 1500), _reihum);
  }

  void _zaehle() {
    final p = partie!, w = p.welt, ich = w.reihe(Seite.ich), er = w.reihe(Seite.gegner), sau = w.sau!;
    final eng = (ich.first.bis(sau) - er.first.bis(sau)).abs() < 0.06, z = p.zaehle(), l = L.of(context);
    final gut = (z.seite == Seite.ich ? ich : er).take(z.punkte).toList();
    _blickZiel = Blick.auf(sau.x, sau.y);
    bild
      ..zaehlt = {for (final k in gut) k.nr}
      ..band = (kugel: gut.first, text: l.boule_cm((gut.first.bis(sau) * 100 - (gut.first.r + sau.r) * 100).clamp(0, 999).round()))
      ..hand = null;
    Klang.instanz.spiele('boule_mass', laut: 0.6);
    _meldung = z.seite == Seite.ich ? l.boule_runde_ich(z.punkte) : l.boule_runde_er(z.punkte, _name);
    Klang.instanz.spiele(z.seite == Seite.ich ? 'erfolg' : 'glocke', laut: 0.5);
    if (p.sieger case final s?) {
      final gewonnen = s == Seite.ich, n = _stand.gespielt(wer!);
      final neu = gewonnen && _stand.mit(wer!)[0] == 0 ? heft!.saetze.where((k) => k.von == wer).firstOrNull : null;
      _stand.mit(wer!)[gewonnen ? 0 : 1]++;
      _stand.partie = null;
      setState(() => phase = Boulephase.aus);
      _naechster = Timer(const Duration(milliseconds: 2600), () => _schlussbild(gewonnen));
      _sageAlle([gegner.satz(gewonnen ? 'gewonnen' : 'verloren', n), if (n < gegner.geschichten.length) ...gegner.geschichten[n], if (neu != null) '# ${l.boule_kugeln_neu(neu.name)}'], PortraitStimmung.freundlich);
    } else {
      _stand.partie = (gegner: wer!, ich: p.punkte[Seite.ich]!, er: p.punkte[Seite.gegner]!, anwurf: p.anwurf, runde: p.runde + 1);
      setState(() => phase = Boulephase.gezaehlt);
      _sage(eng ? gegner.satz('messen', p.runde) : gegner.satz(z.seite == Seite.ich ? 'runde_ich' : 'runde_er', p.runde), PortraitStimmung.freundlich);
    }
    widget.leben.gesichert();
  }

  /// Am Ende stehen beide auf dem Platz, und die Bank klatscht.
  void _schlussbild(bool gewonnen) {
    if (!mounted || phase != Boulephase.aus) return;
    _blickZiel = Blick.werfen;
    bild.band = null;
    for (final (g, x) in [(_selbst, -0.62), (_gast, 0.62)]) {
      g
        ?..x = x * 2.2
        ..y = 4.4
        ..geh((x, 5.7), gleich: _still)
        ..ruheX = -x
        ..ruheY = 0.9
        ..reagiert((g == _selbst) == gewonnen ? Taetigkeit.hurra : Taetigkeit.winken, 5);
    }
    _bankFreut();
  }

  void _bankFreut({bool vielleicht = false}) {
    for (final g in bild.gaeste) {
      if (g.sitzt && (!vielleicht || _r.nextBool())) g.reagiert(_r.nextBool() ? Taetigkeit.lachen : Taetigkeit.winken, 2.8);
    }
  }

  /// Weiter zuhören, die nächste Runde oder noch eine Partie.
  void weiter() {
    if (kunst != null) {
      if (phase != Boulephase.gezaehlt) return;
      if (_brief) {
        // Der Brief ist absatzweise gesprochen.
        if (widget.stimmen case final w?) unawaited(w.lies([for (final a in heft!.brief.split('\n\n')) ('', a)]));
        return setState(() => phase = Boulephase.aus);
      }
      return andereKarte();
    }
    if (_saetze.length > 1) {
      setState(() => _saetze.removeAt(0));
      return _rede();
    }
    if (phase == Boulephase.aus) return beginne(wer!);
    if (phase != Boulephase.gezaehlt) return;
    final p = partie!..naechsteRunde();
    bild.welt = p.welt;
    _raeume();
    _meldung = null;
    _reihum();
  }

  // --- Bild für Bild -----------------------------------------------------------------------

  void _tick(Duration jetzt) {
    final dt = math.min((jetzt - _zuletzt).inMicroseconds / 1e6, 0.1);
    _zuletzt = jetzt;
    var neu = false;
    if (phase == Boulephase.fliegt) {
      neu = true;
      _seit += dt;
      if (_gewollt != null && _seit > 0.16) _los();
      final k = _wurf, p = partie!;
      if (k != null) {
        p.welt.weiter(dt, _stoss);
        // Im Schnee bleibt sie leise liegen, auf Kies hört man sie bis zuletzt.
        if (!_rollt && _gelandet && !_licht.schnee && k.z < k.r + 0.01) {
          final tempo = math.sqrt(k.vx * k.vx + k.vy * k.vy);
          if (tempo > 0.5) Klang.instanz.spiele('boule_rollt', laut: (0.12 + tempo * 0.1).clamp(0.0, 0.5) * (k.istSau ? 0.5 : 1));
          _rollt = true;
        }
        final s = bild.spuren.last;
        if (k.z < k.r + 0.03 && k.y > 0.5 && (s.isEmpty || (s.last.$1 - k.x).abs() + (s.last.$2 - k.y).abs() > 0.09)) s.add((k.x, k.y));
        // Der Blick geht mit, sobald sie halb da ist.
        final sau = p.welt.sau!;
        if (k.y > sau.y * 0.42 || k.istSau && k.y > 3) _blickZiel = Blick.zwischen(Blick.werfen, Blick.auf(k.istSau ? k.x : sau.x, k.istSau ? math.max(k.y, 5) : sau.y), 0.72);
        if (_seit > 0.45) bild.hand = null;
        _ruhe = p.welt.ruhig ? _ruhe + dt : 0;
        if (_ruhe > 0.25 || _seit > Boulewelt.hoechstens) {
          p.welt.zuEnde();
          _ruhe = 0;
          _ausgerollt();
        }
      }
    }
    if (phase == Boulephase.zielen || phase == Boulephase.holtAus) {
      // Wer lange überlegt, lässt zwei Kugeln in der Hand klicken.
      if ((_wartet += dt) > 9) {
        _wartet = -4;
        if (!partie!.ohneSau && partie!.rest[Seite.ich]! > 1) Klang.instanz.spiele('boule_hand', laut: 0.3);
      }
      if (_pfeile.isNotEmpty) {
        _pfeilZeit += dt;
        final v = math.min(0.35 + _pfeilZeit * 1.8, 2.4) * dt;
        double richtung(LogicalKeyboardKey plus, LogicalKeyboardKey minus) => (_pfeile.contains(plus) ? 1.0 : 0) - (_pfeile.contains(minus) ? 1.0 : 0);
        _ziele(zielX + richtung(LogicalKeyboardKey.arrowRight, LogicalKeyboardKey.arrowLeft) * v, zielY + richtung(LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.arrowDown) * v * 1.3);
        neu = true;
      } else {
        _pfeilZeit = 0;
      }
      if (phase == Boulephase.holtAus) {
        _schwung += dt;
        _zeigeZiel();
        neu = true;
      }
    }
    if ((bild.arm - _armZiel).abs() > 0.004 && bild.hand != null) {
      final schritt = dt * (_armZiel > 0 ? 9 : 3.2);
      bild.arm += (_armZiel - bild.arm).clamp(-schritt, schritt);
      neu = true;
    }
    final b = bild.blick, z = _nah && (phase == Boulephase.zielen || phase == Boulephase.holtAus) ? Blick.auf(zielX, zielY) : _blickZiel;
    if ((b.y - z.y).abs() + (b.z - z.z).abs() + (b.x - z.x).abs() + (b.neig - z.neig).abs() > 0.004) {
      bild.blick = Blick.zwischen(b, z, 1 - math.exp(-dt * 5));
      neu = true;
    }
    var regt = false;
    for (final g in bild.gaeste) {
      if (g.look == null && !_still && g.gang == 0 && (_gansZeit -= dt) < 0) {
        _gansZeit = 5 + _r.nextDouble() * 9;
        g.geh((-5.4 + _r.nextDouble() * 2.6, 8.4 + _r.nextDouble() * 2.2));
      }
      regt = g.weiter(dt) || regt;
    }
    // Atmen sieht man auch mit zehn Bildern in der Sekunde. Wer es still mag, sieht sie still stehen.
    if (bild.gaeste.isNotEmpty && !_still) {
      bild.zeit += dt;
      if ((_atem += dt) > 0.1 || regt) {
        _atem = 0;
        neu = true;
      }
    } else if (regt) {
      neu = true;
    }
    if (bild.staub.isNotEmpty) {
      final alt = [...bild.staub];
      bild.staub
        ..clear()
        ..addAll([for (final s in alt) if (s.seit + dt < 0.7) (x: s.x, y: s.y, kraft: s.kraft, seit: s.seit + dt)]);
      neu = true;
    }
    if (neu) bild.neu();
  }

  void _ziele(double x, double y) {
    zielX = x.clamp(-Platz.breite / 2 + 0.1, Platz.breite / 2 - 0.1);
    zielY = y.clamp(3.0, Platz.laenge - 0.2);
    _zeigeZiel();
  }

  void _zeigeZiel() {
    bild
      ..ziel = (ziel: (art: art, x: zielX, y: zielY), ring: phase == Boulephase.holtAus ? ring(_schwung) : 0.5, holtAus: phase == Boulephase.holtAus)
      ..neu();
  }

  void waehle(Wurfart a) {
    if (phase != Boulephase.zielen || partie!.ohneSau) return;
    setState(() => art = a);
    _zeigeZiel();
  }

  void _naeher() {
    if (phase != Boulephase.zielen) return;
    setState(() => _nah = !_nah);
  }

  // --- Reden -------------------------------------------------------------------------------

  void _sage(String satz, PortraitStimmung miene) => _sageAlle([satz], miene);

  void _sageAlle(List<String> saetze, PortraitStimmung miene) {
    setState(() {
      _saetze
        ..clear()
        ..addAll(saetze);
      _miene = miene;
    });
    _rede();
  }

  void _rede() {
    _mund?.cancel();
    final s = _saetze.first;
    setState(() => _spricht = !s.startsWith('# ') && !s.startsWith('> '));
    s.startsWith('> ') ? widget.stimmen?.sprich('ich', s.substring(2)) : widget.stimmen?.sprich(_spricht ? wer : '', _spricht ? s : s.substring(2));
    _mund = Timer(Duration(milliseconds: 500 + s.length * 45), () {
      if (mounted) setState(() => _spricht = false);
    });
  }

  // --- Eingabe -----------------------------------------------------------------------------

  static final _richtungen = {
    LogicalKeyboardKey.keyA: LogicalKeyboardKey.arrowLeft,
    LogicalKeyboardKey.keyD: LogicalKeyboardKey.arrowRight,
    LogicalKeyboardKey.keyW: LogicalKeyboardKey.arrowUp,
    LogicalKeyboardKey.keyS: LogicalKeyboardKey.arrowDown,
  };

  KeyEventResult _taste(FocusNode n, KeyEvent e) {
    final k = _richtungen[e.logicalKey] ?? e.logicalKey, zielt = _zielt;
    if (_richtungen.containsValue(k)) {
      e is KeyUpEvent ? _pfeile.remove(k) : _pfeile.add(k);
      return zielt || e is KeyUpEvent ? KeyEventResult.handled : KeyEventResult.ignored;
    }
    if (SchachbrettState.druck(k)) {
      if (!_kies.hasPrimaryFocus || phase == Boulephase.aus && kunst != null) return KeyEventResult.ignored;
      if (e is KeyDownEvent) {
        // Wer nur tippt, statt zu halten, holt mit dem ersten Druck aus und wirft mit dem zweiten.
        if (phase == Boulephase.holtAus) {
          lassLos();
        } else if (phase == Boulephase.zielen) {
          holeAus();
        } else {
          weiter();
        }
      } else if (e is KeyUpEvent && phase == Boulephase.holtAus && _schwung > 0.26) {
        lassLos();
      }
      return KeyEventResult.handled;
    }
    if (e is! KeyDownEvent) return KeyEventResult.ignored;
    switch (k) {
      case LogicalKeyboardKey.digit1 || LogicalKeyboardKey.numpad1:
        waehle(Wurfart.rollen);
      case LogicalKeyboardKey.digit2 || LogicalKeyboardKey.numpad2:
        waehle(Wurfart.legen);
      case LogicalKeyboardKey.digit3 || LogicalKeyboardKey.numpad3:
        waehle(Wurfart.schiessen);
      case LogicalKeyboardKey.keyN:
        waehle(Wurfart.values[(art.index + 1) % 3]);
      case LogicalKeyboardKey.keyL:
        _naeher();
      case LogicalKeyboardKey.keyK || LogicalKeyboardKey.pageDown when kunst != null:
        andereKarte();
      case LogicalKeyboardKey.pageUp when kunst != null:
        andereKarte(-1);
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  void _zeigt(Offset o, Size s) {
    if (phase != Boulephase.zielen && phase != Boulephase.holtAus) return;
    // Aus der Nähe wandert der Blick mit, da zöge die Maus sonst sich selbst hinterher.
    if (_nah && !_tippt) return;
    if (bild.blick.fuer(s).boden(o) case (final x, final y)) _ziele(x, y);
  }

  // --- Aufbau ------------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) => KapitelMusik(
    akte: 'altstadt',
    szene: Kapitelszene.erkunden,
    kapitel: widget.leben.lage,
    tag: widget.leben.zeit == 'tag',
    tut: partie == null ? null : 'boule',
    druck: knapp,
    child: Builder(builder: _seite),
  );

  Widget _seite(BuildContext context) {
    final f = MFarben.von(context);
    return Actions(
      actions: {MZurueckIntent: CallbackAction<MZurueckIntent>(onInvoke: (_) => widget.onZu())},
      child: ColoredBox(
        color: f.grund,
        child: switch (phase) {
          Boulephase.laedt => const SizedBox.expand(),
          Boulephase.wahl => _Wahl(leben: widget.leben, heft: heft!, onMit: beginne, onKarten: nimmKarte, onKugeln: nimmKugeln, onZu: widget.onZu),
          Boulephase.aus when kunst != null => _Umschlag(text: heft!.brief, kugeln: heft!.saetze.last, onZu: zurKiste),
          _ => Focus(
            focusNode: _kies,
            onKeyEvent: _taste,
            child: LayoutBuilder(builder: (context, platz) => platz.maxWidth > platz.maxHeight * 1.05 ? _quer(context, platz) : _hoch(context, platz)),
          ),
        },
      ),
    );
  }

  Widget _feld(BuildContext context) {
    final f = MFarben.von(context), t = MSchrift.von(context);
    return LayoutBuilder(
      builder: (context, p) {
        final s = p.biggest;
        return MouseRegion(
          cursor: phase == Boulephase.zielen || phase == Boulephase.holtAus ? SystemMouseCursors.precise : MouseCursor.defer,
          onHover: (e) => _zeigt(e.localPosition, s),
          child: Listener(
            key: const ValueKey('boule-kies'),
            behavior: HitTestBehavior.opaque,
            onPointerDown: (e) {
              _kies.requestFocus();
              final maus = e.kind == PointerDeviceKind.mouse;
              _tippt = !maus;
              _zeigt(e.localPosition, s);
              if (maus) phase == Boulephase.holtAus ? lassLos() : holeAus();
            },
            onPointerMove: (e) => _zeigt(e.localPosition, s),
            onPointerUp: (e) {
              if (!_tippt && _schwung > 0.26) lassLos();
              _tippt = false;
            },
            child: RepaintBoundary(
              child: CustomPaint(
                size: Size.infinite,
                painter: Platzmaler(bild, _kulisse!, schrift: t.text.copyWith(fontSize: 19, fontWeight: FontWeight.w700, color: f.papier), akzent: f.akzentHell),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _quer(BuildContext context, BoxConstraints platz) {
    // Ein quer gehaltenes Handy: Alles Reden und Wählen steht rechts, der Kies bleibt frei.
    if (platz.maxHeight < 480) {
      return SafeArea(
        minimum: const EdgeInsets.all(MMass.s8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(borderRadius: BorderRadius.circular(MMass.r10), child: _feld(context)),
                  Positioned(left: MMass.s8, top: MMass.s8, child: _tafel(context, true)),
                ],
              ),
            ),
            const SizedBox(width: MMass.s8),
            SizedBox(
              width: (platz.maxWidth * 0.4).clamp(216.0, 330.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [_gegenueber(context, bild: 56), const SizedBox(height: MMass.s8), ..._ansage(context, true)],
                      ),
                    ),
                  ),
                  ..._griffe(context),
                ],
              ),
            ),
          ],
        ),
      );
    }
    const rand = MMass.s20;
    return Stack(
      fit: StackFit.expand,
      children: [
        _feld(context),
        SafeArea(
          minimum: const EdgeInsets.all(rand),
          child: Stack(
            children: [
              // Rechts oben sitzen die Nachbarn auf der Bank. Wer redet, steht deshalb gleich neben dem Spielstand.
              Align(
                alignment: Alignment.topLeft,
                child: Row(
                  mainAxisAlignment: kunst == null ? MainAxisAlignment.start : MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _tafel(context, false),
                    const SizedBox(width: MMass.s12),
                    Flexible(child: ConstrainedBox(constraints: BoxConstraints(maxWidth: math.min(platz.maxWidth * (kunst == null ? 0.37 : 0.42), 470)), child: _gegenueber(context, bild: 124))),
                  ],
                ),
              ),
              Align(
                alignment: Alignment.bottomLeft,
                child: ConstrainedBox(constraints: BoxConstraints(maxWidth: platz.maxWidth * 0.5), child: _leiste(context, false)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _hoch(BuildContext context, BoxConstraints platz) => SafeArea(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(padding: const EdgeInsets.all(MMass.s8), child: _tafel(context, true)),
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [
              _feld(context),
              Positioned(left: MMass.s8, right: MMass.s8, top: MMass.s8, child: _gegenueber(context, bild: 72)),
            ],
          ),
        ),
        Padding(padding: const EdgeInsets.all(MMass.s8), child: _leiste(context, true)),
      ],
    ),
  );

  /// Wie es steht und wie viele Kugeln jeder noch hat.
  Widget _tafel(BuildContext context, bool klein) {
    final l = L.of(context), f = MFarben.von(context), t = MSchrift.von(context), p = partie!;
    Widget zeile(Seite s, String name) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(width: klein ? 24 : 30, child: Text('${p.punkte[s]}', key: ValueKey('boule-punkte-${s.name}'), textAlign: TextAlign.center, style: t.zwischentitel.copyWith(fontSize: klein ? 22 : 28, color: f.akzentHell))),
        const SizedBox(width: MMass.s8),
        SizedBox(width: klein ? 92 : 128, child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: t.text.copyWith(fontSize: klein ? 16 : 18, fontWeight: p.dran == s && phase != Boulephase.aus ? FontWeight.w700 : FontWeight.w400))),
        SizedBox(width: 66, height: 22, child: CustomPaint(painter: _Vorrat(s, p.rest[s]!, bild.art))),
      ],
    );
    final tafel = BoxDecoration(color: f.flaeche.withValues(alpha: 0.9), borderRadius: BorderRadius.circular(MMass.r10));
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RundKnopf(key: const ValueKey('boule-zu'), icon: Icons.arrow_back_rounded, text: l.boule_platz_verlassen, onTap: widget.onZu),
        const SizedBox(width: MMass.s8),
        if (kunst != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: MMass.s12, vertical: MMass.s8),
            decoration: tafel,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.boule_karten, style: t.text.copyWith(fontSize: klein ? 16 : 18, fontWeight: FontWeight.w700)),
                Text(l.boule_karten_stand(_stand.kunst.length, heft!.kunst.length), key: const ValueKey('boule-karten-stand'), style: t.leise),
                SizedBox(width: 66, height: 22, child: CustomPaint(painter: _Vorrat(Seite.ich, p.rest[Seite.ich]!, bild.art))),
              ],
            ),
          )
        else Semantics(
          container: true,
          label: l.boule_stand(p.punkte[Seite.ich]!, _name, p.punkte[Seite.gegner]!),
          excludeSemantics: true,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: MMass.s12, vertical: MMass.s8),
            decoration: tafel,
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [zeile(Seite.ich, l.boule_ich), zeile(Seite.gegner, _name)]),
          ),
        ),
      ],
    );
  }

  Widget _gegenueber(BuildContext context, {required double bild}) {
    if (kunst case final k?) return _Karte(k: k, nr: heft!.kunst.indexOf(k) + 1, alle: heft!.kunst.length, hinten: phase == Boulephase.gezaehlt, war: _stand.kunst.contains(k.id), klein: bild < 100);
    final f = MFarben.von(context), t = MSchrift.von(context), m = widget.leben.stadt.leute[wer]!, klein = bild < 100;
    final satz = _saetze.firstOrNull ?? '', erzaehlt = satz.startsWith('# '), ich = satz.startsWith('> '), mehr = _saetze.length > 1;
    return Container(
      padding: const EdgeInsets.all(MMass.s8),
      decoration: BoxDecoration(color: f.flaeche.withValues(alpha: 0.92), borderRadius: BorderRadius.circular(MMass.r10)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(MMass.r10),
              child: ColoredBox(
                color: f.flaecheHoch,
                child: ListenableBuilder(
                  listenable: Listenable.merge([widget.stimmen]),
                  builder: (_, _) {
                    final band = !ich && !erzaehlt && (widget.stimmen?.hat(wer, satz) ?? false);
                    return LebendesPortrait(look: m.look, size: bild, spricht: band ? widget.stimmen!.klingt(wer, satz) : _spricht, stimmung: _miene, kante: f.akzent, accent: f.akzent);
                  },
                ),
              ),
            ),
          ),
          const SizedBox(width: MMass.s12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!klein) Text(m.name, style: t.zwischentitel.copyWith(color: f.akzentHell)),
                MTipp(
                  onTap: mehr ? weiter : null,
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      ich || erzaehlt ? satz.substring(2) : satz,
                      key: const ValueKey('boule-satz'),
                      style: MRohSchrift.erzaehler.copyWith(color: erzaehlt ? f.papierLeise : (ich ? f.akzentHell : f.papier), fontSize: klein ? 16 : 19, height: 1.3, fontStyle: erzaehlt ? MKlareSchrift.kursive : FontStyle.normal),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _dran(L l) {
    final p = partie!;
    if (kunst != null) return _zielt ? (versuch == 1 && _meldung != null ? _meldung! : l.boule_versuch(versuch)) : _meldung ?? '';
    return switch (phase) {
      Boulephase.zielen || Boulephase.holtAus => p.ohneSau ? l.boule_sau_du : l.boule_du,
      Boulephase.denkt => p.ohneSau ? l.boule_sau_er(_name) : l.boule_er(_name),
      Boulephase.aus => p.sieger == Seite.ich ? l.boule_gewonnen : l.boule_verloren(_name),
      _ => _meldung ?? '',
    };
  }

  Widget _leiste(BuildContext context, bool klein) {
    final griffe = _griffe(context);
    // Gibt es nichts zu sagen und nichts zu drücken, steht dort auch kein leeres Kästchen.
    if (griffe.isEmpty && _dran(L.of(context)).isEmpty) return const SizedBox.shrink();
    return Container(
      padding: EdgeInsets.all(klein ? MMass.s8 : MMass.s12),
      decoration: BoxDecoration(color: MFarben.von(context).flaeche.withValues(alpha: 0.9), borderRadius: BorderRadius.circular(MMass.r10)),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [..._ansage(context, klein), ...griffe]),
    );
  }

  bool get _zielt => phase == Boulephase.zielen || phase == Boulephase.holtAus;

  /// Wer dran ist, und beim ersten Mal, wie man wirft.
  List<Widget> _ansage(BuildContext context, bool klein) {
    final l = L.of(context), f = MFarben.von(context), t = MSchrift.von(context), p = partie!;
    final hilfe = !_zielt
        ? null
        : kunst != null && _hilft
        ? l.boule_tipp_emil(_wurfname(l, kunst!.loesung[kunst!.wuerfe - p.rest[Seite.ich]!].art))
        : !_stand.kann
        ? (Eingabe.fernbedienung.value ? l.boule_hilfe_fern : Eingabe.ohneFinger ? l.boule_hilfe_pc : l.boule_hilfe_finger)
        : p.ohneSau
        ? null
        : switch (art) { Wurfart.rollen => l.boule_tipp_rollen, Wurfart.legen => l.boule_tipp_legen, Wurfart.schiessen => l.boule_tipp_schiessen };
    return [
      Semantics(
        liveRegion: true,
        child: Text(_dran(l), key: const ValueKey('boule-dran'), style: t.zwischentitel.copyWith(fontSize: klein ? 18 : 22, color: phase == Boulephase.gezaehlt || phase == Boulephase.aus ? f.akzentHell : f.papier)),
      ),
      if (hilfe != null) Padding(padding: const EdgeInsets.only(top: MMass.s4), child: Text(hilfe, style: t.text.copyWith(fontSize: klein ? 15 : 17, height: 1.3))),
    ];
  }

  static String _wurfname(L l, Wurfart a) => switch (a) { Wurfart.rollen => l.boule_rollen, Wurfart.legen => l.boule_legen, Wurfart.schiessen => l.boule_schiessen };

  /// Wurfart, Blick, Werfen und Weiter.
  List<Widget> _griffe(BuildContext context) {
    final l = L.of(context), reden = _saetze.length > 1;
    return [
      if (_zielt)
        Padding(
          padding: const EdgeInsets.only(top: MMass.s8),
          child: Wrap(
            spacing: MMass.s8,
            runSpacing: MMass.s8,
            children: [
              if (!partie!.ohneSau)
                for (final (i, a) in Wurfart.values.indexed)
                  _Wahlknopf(key: ValueKey('boule-${a.name}'), text: _wurfname(l, a), taste: '${i + 1}', an: art == a, onTap: () => waehle(a)),
              _Wahlknopf(key: const ValueKey('boule-nah'), text: l.boule_naeher, taste: 'L', an: _nah, onTap: _naeher),
              if (kunst != null) _Wahlknopf(key: const ValueKey('boule-andere-karte'), text: l.boule_andere_karte, taste: 'K', an: false, onTap: andereKarte),
            ],
          ),
        ),
      if (_zielt && !Eingabe.ohneFinger)
        Padding(
          padding: const EdgeInsets.only(top: MMass.s8),
          child: Listener(
            onPointerDown: (_) => phase == Boulephase.holtAus ? lassLos() : holeAus(),
            onPointerUp: (_) {
              if (_schwung > 0.26) lassLos();
            },
            child: MKnopf(key: const ValueKey('boule-werfen'), text: l.boule_werfen, icon: Icons.sports_handball_rounded, breit: true, onPressed: () {}),
          ),
        ),
      if (phase == Boulephase.gezaehlt || phase == Boulephase.aus || reden)
        Padding(
          padding: const EdgeInsets.only(top: MMass.s8),
          child: Wrap(
            spacing: MMass.s8,
            runSpacing: MMass.s8,
            children: [
              if (kunst != null)
                MKnopf(key: const ValueKey('boule-weiter'), text: _brief ? l.boule_umschlag : l.boule_naechste_karte, icon: _brief ? Icons.mail_rounded : Icons.style_rounded, taste: 'E', onPressed: weiter)
              else
                MKnopf(key: const ValueKey('boule-weiter'), text: phase == Boulephase.aus && !reden ? l.boule_noch : l.beschattung_weiter, icon: phase == Boulephase.aus && !reden ? Icons.replay_rounded : Icons.chevron_right_rounded, taste: 'E', onPressed: weiter),
              if (phase == Boulephase.aus || kunst != null) MKnopf(key: const ValueKey('boule-kiste'), text: l.boule_zur_kiste, icon: Icons.inventory_2_rounded, art: MKnopfArt.leise, onPressed: zurKiste),
              if (phase == Boulephase.aus) MKnopf(key: const ValueKey('boule-gehen'), text: l.boule_platz_verlassen, icon: Icons.directions_walk_rounded, art: MKnopfArt.leise, taste: 'Esc', onPressed: widget.onZu),
            ],
          ),
        ),
    ];
  }
}

/// Eine Wurfart oder der nähere Blick: Text, Taste, und ob es gerade gilt.
class _Wahlknopf extends StatelessWidget {
  const _Wahlknopf({super.key, required this.text, required this.taste, required this.an, required this.onTap});
  final String text, taste;
  final bool an;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), t = MSchrift.von(context);
    return Semantics(
      button: true,
      selected: an,
      label: text,
      excludeSemantics: true,
      onTap: onTap,
      // Die Pfeile gehören dem Zielen, deshalb nimmt der Knopf keinen Fokus an.
      child: ExcludeFocus(
        child: MTipp(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: MMass.tippflaeche),
            padding: const EdgeInsets.symmetric(horizontal: MMass.s12, vertical: MMass.s8),
            decoration: BoxDecoration(
              color: an ? f.akzent : f.flaecheHoch,
              borderRadius: BorderRadius.circular(MMass.r10),
              border: Border.all(color: an ? f.akzentHell : f.linieStark),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(text, style: t.text.copyWith(fontSize: 17, fontWeight: FontWeight.w600, color: an ? f.akzentAuf : f.papier)),
                if (Eingabe.tastatur) ...[const SizedBox(width: MMass.s8), MTaste(taste, pad: taste == 'L' ? 'X' : null, farbe: an ? f.akzentAuf : f.papier)],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Die Kugeln, die noch in der Hand sind.
class _Vorrat extends CustomPainter {
  const _Vorrat(this.seite, this.rest, this.art);
  final Seite seite;
  final int rest;
  final Kugelart art;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < rest; i++) {
      Platzmaler.kugel(canvas, Offset(11 + i * 21.0, size.height / 2), 9, seite, const Platzlicht('tag', 'clear'), art: art);
    }
  }

  @override
  bool shouldRepaint(_Vorrat alt) => alt.rest != rest || alt.seite != seite || alt.art != art;
}

/// An der Kiste: Wer von denen, die gerade unterwegs sind, spielt mit?
class _Wahl extends StatelessWidget {
  const _Wahl({required this.leben, required this.heft, required this.onMit, required this.onKarten, required this.onKugeln, required this.onZu});
  final Stadtleben leben;
  final Bouleheft heft;
  final ValueChanged<String> onMit;
  final VoidCallback onKarten;
  final ValueChanged<Kugelsatz> onKugeln;
  final VoidCallback onZu;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), t = MSchrift.von(context), stand = leben.stand.boule;
    final alle = [for (final g in heft.gegner.values) if (leben.kennt(g.id)) g], da = [for (final g in alle) if (leben.planVon(g.id) != null) g];
    final breit = MediaQuery.sizeOf(context).width >= 1000;
    final leute = <Widget>[
      Text(da.isEmpty ? l.boule_keiner : l.boule_wer, style: t.zwischentitel.copyWith(color: f.akzentHell)),
      const SizedBox(height: MMass.s8),
      for (final (i, g) in da.indexed)
        Padding(
          padding: const EdgeInsets.only(bottom: MMass.s8),
          child: MTipp(
            key: ValueKey('boule-mit-${g.id}'),
            onTap: () => onMit(g.id),
            child: Container(
              padding: const EdgeInsets.all(MMass.s8),
              decoration: BoxDecoration(color: f.flaeche.withValues(alpha: 0.95), borderRadius: BorderRadius.circular(MMass.r10), border: Border.all(color: f.linieStark)),
              child: Row(
                children: [
                  ExcludeSemantics(child: Portrait(look: leben.stadt.leute[g.id]!.look, size: 64, circle: true)),
                  const SizedBox(width: MMass.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(leben.stadt.leute[g.id]!.name, style: t.text.copyWith(fontSize: 19, fontWeight: FontWeight.w700)),
                        Text(g.art, style: t.leise),
                        if (stand.gespielt(g.id) > 0) Text(l.boule_bilanz(stand.mit(g.id)[0], stand.mit(g.id)[1]), style: t.leise),
                      ],
                    ),
                  ),
                  const SizedBox(width: MMass.s8),
                  Semantics(
                    label: l.boule_stufe(g.stufe),
                    child: SizedBox(width: 5 * 19, height: 20, child: CustomPaint(painter: _Staerke(g.stufe, f.linieStark))),
                  ),
                  if (Eingabe.tastatur) ...[const SizedBox(width: MMass.s12), MTaste('${i + 1}', farbe: f.papier)],
                ],
              ),
            ),
          ),
        ),
      if (da.length < alle.length) Text(l.boule_andere, style: t.leise),
    ];
    final kiste = <Widget>[
      Text(l.boule_allein, style: t.zwischentitel.copyWith(color: f.akzentHell)),
      const SizedBox(height: MMass.s8),
      MTipp(
        key: const ValueKey('boule-karten'),
        onTap: onKarten,
        child: Container(
          padding: const EdgeInsets.all(MMass.s8),
          decoration: BoxDecoration(color: f.flaeche.withValues(alpha: 0.95), borderRadius: BorderRadius.circular(MMass.r10), border: Border.all(color: f.linieStark)),
          child: Row(
            children: [
              const ExcludeSemantics(child: SizedBox(width: 64, height: 64, child: CustomPaint(painter: _Stapel()))),
              const SizedBox(width: MMass.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.boule_karten, style: t.text.copyWith(fontSize: 19, fontWeight: FontWeight.w700)),
                    Text(heft.karten, style: t.leise),
                    Text(l.boule_karten_stand(stand.kunst.length, heft.kunst.length), style: t.leise.copyWith(color: f.akzentHell)),
                  ],
                ),
              ),
              if (Eingabe.tastatur) ...[const SizedBox(width: MMass.s12), MTaste('K', farbe: f.papier)],
            ],
          ),
        ),
      ),
      const SizedBox(height: MMass.s16),
      Text(l.boule_kugeln, style: t.zwischentitel.copyWith(color: f.akzentHell)),
      const SizedBox(height: MMass.s8),
      _Kugelwahl(leben: leben, heft: heft, onKugeln: onKugeln),
    ];
    return CallbackShortcuts(
      bindings: {
        for (final (i, g) in da.indexed) ...{
          SingleActivator(LogicalKeyboardKey(LogicalKeyboardKey.digit1.keyId + i)): () => onMit(g.id),
          SingleActivator(LogicalKeyboardKey(LogicalKeyboardKey.numpad1.keyId + i)): () => onMit(g.id),
        },
        const SingleActivator(LogicalKeyboardKey.keyK): onKarten,
      },
      child: MFokusFang(
        child: Stack(
          fit: StackFit.expand,
          children: [
            const Kulissenbild(akte: 'altstadt', bild: 2),
            ColoredBox(color: f.grund.withValues(alpha: 0.82)),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(MMass.s20),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: breit ? 1180 : 760),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(l.boule_titel, style: t.titel),
                        const SizedBox(height: MMass.s8),
                        Text(heft.kiste, style: t.text),
                        const SizedBox(height: MMass.s8),
                        Text(l.boule_regel, style: t.leise.copyWith(fontSize: 17, height: 1.35)),
                        const SizedBox(height: MMass.s16),
                        if (breit)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 6, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: leute)),
                              const SizedBox(width: MMass.s24),
                              Expanded(flex: 5, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: kiste)),
                            ],
                          )
                        else ...[...leute, const SizedBox(height: MMass.s12), ...kiste],
                        const SizedBox(height: MMass.s12),
                        Align(alignment: Alignment.centerLeft, child: MKnopf(key: const ValueKey('boule-doch-nicht'), text: l.boule_platz_verlassen, icon: Icons.directions_walk_rounded, art: MKnopfArt.leise, taste: 'Esc', onPressed: onZu)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Eine bis fünf Kugeln: wie gut jemand wirft.
class _Staerke extends CustomPainter {
  const _Staerke(this.n, this.leer);
  final int n;
  final Color leer;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < 5; i++) {
      final o = Offset(9 + i * 19.0, size.height / 2);
      i < n ? Platzmaler.kugel(canvas, o, 8, Seite.ich, const Platzlicht('tag', 'clear')) : canvas.drawCircle(o, 6.5, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.5..color = leer);
    }
  }

  @override
  bool shouldRepaint(_Staerke alt) => alt.n != n || alt.leer != leer;
}

/// Womit man wirft: alle Sätze nebeneinander, darunter steht, was es mit dem gewählten auf sich hat.
class _Kugelwahl extends StatefulWidget {
  const _Kugelwahl({required this.leben, required this.heft, required this.onKugeln});
  final Stadtleben leben;
  final Bouleheft heft;
  final ValueChanged<Kugelsatz> onKugeln;

  @override
  State<_Kugelwahl> createState() => _KugelwahlState();
}

class _KugelwahlState extends State<_Kugelwahl> {
  Kugelsatz? _zeigt;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), t = MSchrift.von(context), stand = widget.leben.stand.boule;
    final k = _zeigt ?? widget.heft.saetze.firstWhere((k) => k.art == stand.kugeln);
    String text(Kugelsatz k) => widget.heft.frei(k, stand) ? k.text : (k.von == 'karten' ? l.boule_kugeln_karten : l.boule_kugeln_zu(widget.leben.stadt.leute[k.von]!.name));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: MMass.s8,
          runSpacing: MMass.s8,
          children: [
            for (final s in widget.heft.saetze)
              Semantics(
                button: true,
                selected: s.art == stand.kugeln,
                label: '${s.name}. ${text(s)}',
                excludeSemantics: true,
                child: MTipp(
                  key: ValueKey('boule-kugeln-${s.id}'),
                  onTap: () {
                    if (widget.heft.frei(s, stand)) widget.onKugeln(s);
                    setState(() => _zeigt = s);
                  },
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: f.flaeche.withValues(alpha: 0.95),
                      borderRadius: BorderRadius.circular(MMass.r10),
                      border: Border.all(color: s.art == stand.kugeln ? f.akzentHell : f.linieStark, width: s.art == stand.kugeln ? 3 : 1),
                    ),
                    child: CustomPaint(painter: _Einzelkugel(s.art, widget.heft.frei(s, stand), f.linieStark)),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: MMass.s8),
        Text(k.name, style: t.text.copyWith(fontWeight: FontWeight.w700)),
        Text(text(k), key: const ValueKey('boule-kugeln-text'), style: t.leise),
      ],
    );
  }
}

class _Einzelkugel extends CustomPainter {
  const _Einzelkugel(this.art, this.frei, this.leer);
  final Kugelart art;
  final bool frei;
  final Color leer;

  @override
  void paint(Canvas canvas, Size size) {
    final o = size.center(Offset.zero), r = size.shortestSide * 0.34;
    if (frei) {
      canvas.drawOval(Rect.fromCenter(center: o.translate(3, r * 0.95), width: r * 1.7, height: r * 0.4), Paint()..color = const Color(0x66000000));
      return Platzmaler.kugel(canvas, o, r, Seite.ich, const Platzlicht('tag', 'clear'), art: art);
    }
    canvas
      ..drawCircle(o, r, Paint()..color = art.mitte.withValues(alpha: 0.18))
      ..drawCircle(o, r, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.5..color = leer)
      // Ein kleines Vorhängeschloss.
      ..drawArc(Rect.fromCenter(center: o.translate(0, -3), width: 12, height: 15), math.pi, math.pi, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.5..color = leer)
      ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o.translate(0, 4), width: 18, height: 13), const Radius.circular(2.5)), Paint()..color = leer);
  }

  @override
  bool shouldRepaint(_Einzelkugel alt) => alt.art != art || alt.frei != frei || alt.leer != leer;
}

/// Drei Karten übereinander, auf der obersten eine Kugel und ein Kreuz.
class _Stapel extends CustomPainter {
  const _Stapel();

  @override
  void paint(Canvas canvas, Size size) {
    for (final (dreh, f) in const [(-0.22, Color(0xFFC9B98F)), (0.13, Color(0xFFDFD0A8)), (-0.03, Color(0xFFF3E8CC))]) {
      canvas
        ..save()
        ..translate(size.width / 2, size.height / 2)
        ..rotate(dreh);
      final r = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: size.width * 0.58, height: size.height * 0.8), const Radius.circular(4));
      canvas
        ..drawRRect(r.shift(const Offset(1.5, 2)), Paint()..color = const Color(0x55000000))
        ..drawRRect(r, Paint()..color = f)
        ..restore();
    }
    final o = size.center(Offset.zero), tinte = Paint()..style = PaintingStyle.stroke..strokeWidth = 2..strokeCap = StrokeCap.round..color = const Color(0xFF233F7A);
    canvas
      ..drawPath(Path()..moveTo(o.dx - 11, o.dy + 15)..quadraticBezierTo(o.dx - 4, o.dy - 14, o.dx + 8, o.dy - 8), tinte)
      ..drawLine(o.translate(5, -11), o.translate(11, -5), tinte)
      ..drawLine(o.translate(11, -11), o.translate(5, -5), tinte);
    Platzmaler.kugel(canvas, o.translate(-10, 15), 6, Seite.ich, const Platzlicht('tag', 'clear'));
  }

  @override
  bool shouldRepaint(_Stapel alt) => false;
}

/// Eine von Emils Karten: vorn die Aufgabe, nach dem Wurf dreht sie sich um, hinten geht seine Geschichte weiter.
class _Karte extends StatelessWidget {
  const _Karte({required this.k, required this.nr, required this.alle, required this.hinten, required this.war, required this.klein});
  final Kunststueck k;
  final int nr, alle;

  /// [hinten]: gerade geschafft. [war]: irgendwann einmal geschafft.
  final bool hinten, war, klein;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    key: ValueKey('karte-${k.id}'),
    tween: Tween(end: hinten ? 1 : 0),
    duration: const Duration(milliseconds: 520),
    curve: Curves.easeInOutCubic,
    builder: (context, d, _) => Transform(
      alignment: Alignment.center,
      transform: Matrix4.diagonal3Values(math.max(0.02, (1 - 2 * d).abs()), 1, 1),
      child: MFlaeche.papier(child: Builder(builder: (context) => _seite(context, d > 0.5))),
    ),
  );

  Widget _seite(BuildContext context, bool rueck) {
    final l = L.of(context);
    return Container(
      padding: EdgeInsets.all(klein ? MMass.s12 : MMass.s16),
      decoration: BoxDecoration(
        color: rueck ? const Color(0xFFEBDDBB) : MDruck.karteikarte,
        borderRadius: BorderRadius.circular(6),
        boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 12, offset: Offset(2, 5))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(l.boule_karte_nr(nr, alle), style: MRohSchrift.leise.copyWith(color: MDruck.tinteLeise, fontSize: klein ? 14 : 16))),
              if (war) const Icon(Icons.check_circle_rounded, size: 20, color: Color(0xFF3E7D45)),
            ],
          ),
          if (!rueck) Text(k.name, style: MRohSchrift.titel.copyWith(color: MDruck.tinte, fontSize: klein ? 20 : 27)),
          const SizedBox(height: MMass.s4),
          Semantics(
            liveRegion: true,
            child: Text(rueck ? k.rueck : k.text, key: const ValueKey('boule-karte'), style: MRohSchrift.handschrift.copyWith(color: rueck ? MDruck.tinteBlau : MDruck.tinte, fontSize: klein ? 16 : 20, height: 1.35)),
          ),
        ],
      ),
    );
  }
}

/// Ganz unten in der Kiste: der Umschlag, den Emil elf Jahre lang nicht zustellen konnte.
class _Umschlag extends StatelessWidget {
  const _Umschlag({required this.text, required this.kugeln, required this.onZu});
  final String text;
  final Kugelsatz kugeln;
  final VoidCallback onZu;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), t = MSchrift.von(context);
    return MFokusFang(
      child: Stack(
        fit: StackFit.expand,
        children: [
          const Kulissenbild(akte: 'altstadt', bild: 2),
          ColoredBox(color: f.grund.withValues(alpha: 0.72)),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(MMass.s20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: Column(
                    children: [
                      Transform.rotate(
                        angle: -0.012,
                        child: Container(
                          padding: const EdgeInsets.all(MMass.s24),
                          decoration: const BoxDecoration(color: MDruck.karteikarte, boxShadow: [BoxShadow(color: Color(0x99000000), blurRadius: 22, offset: Offset(4, 10))]),
                          child: Text(text, key: const ValueKey('boule-brief'), style: MRohSchrift.handschrift.copyWith(color: MDruck.tinteBlau, fontSize: 22, height: 1.5)),
                        ),
                      ),
                      const SizedBox(height: MMass.s24),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (var i = 0; i < 3; i++) SizedBox(width: 72, height: 72, child: CustomPaint(painter: _Einzelkugel(kugeln.art, true, f.linieStark))),
                        ],
                      ),
                      const SizedBox(height: MMass.s8),
                      Text(l.boule_kugeln_neu(kugeln.name), style: t.zwischentitel.copyWith(color: f.akzentHell)),
                      const SizedBox(height: MMass.s16),
                      MKnopf(key: const ValueKey('boule-kiste'), text: l.boule_zur_kiste, icon: Icons.inventory_2_rounded, taste: 'E', onPressed: onZu),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
