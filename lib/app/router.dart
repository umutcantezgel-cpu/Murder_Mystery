import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../abend/abend_halter.dart';
import '../abend/abend_seite.dart';
import '../abend/belohnung_seite.dart';
import '../abend/einrichtung/abend_neu_seite.dart';
import '../abend/online/beitreten_seite.dart';
import '../abend/online/gast_seite.dart';
import '../abend/online/gastgeber_lobby.dart';
import '../abend/online/online_halter.dart';
import '../auf_sendung/auf_sendung_seite.dart';
import '../auf_sendung/runde_seite.dart';
import '../buero/rueckweg.dart';
import '../buero/seite.dart';
import '../bunterabend/reihum_seite.dart';
import '../bunterabend/seite.dart';
import '../stummfilm/kino_seite.dart';
import '../geruecht/geruecht_seite.dart';
import '../geruecht/seite.dart';
import '../gesucht/gemeinsam/seite.dart';
import '../gesucht/gesucht_seite.dart';
import '../generalprobe/probe_seite.dart';
import '../grosse_buehne/seite.dart';
import '../hotel/gemeinsam/seite.dart';
import '../hotel/hotel_seite.dart';
import '../maulwurf/maulwurf_seite.dart';
import '../maulwurf/seite.dart';
import '../unruh/handbuchseite.dart';
import '../unruh/runde.dart';
import '../unruh/unruh_seite.dart';
import '../detektei/akte_seite.dart';
import '../detektei/detektei_seite.dart';
import '../detektei/druckmappe_seite.dart';
import '../detektei/einladung_seite.dart';
import '../detektei/gastgeber_seite.dart';
import '../detektei/sammlung_seite.dart';
import '../detektei/steckbrief_seite.dart';
import '../detektei/titelbild.dart';
import '../geraet/schnellstart.dart';
import '../geraet/weiter_seite.dart';
import '../krimidinner/gewoelbe_seite.dart';
import '../kalender/kalender_seite.dart';
import '../kasse/kasse_seite.dart';
import '../karten/deck_seite.dart';
import '../klang/regie.dart';
import '../klang/spielmusik.dart';
import '../elstern/elstern_seite.dart';
import '../butler/butler_seite.dart';
import '../butler/gemeinsam/seite.dart';
import '../handschuh/handschuh_seite.dart';
import '../rueckwaerts/rueckwaerts_seite.dart';
import '../rueckwaerts/runde_seite.dart';
import '../vogelfrei/runde_seite.dart';
import '../vogelfrei/vogelfrei_seite.dart';
import '../passagiere/passagiere_seite.dart';
import '../peilwagen/jagd_haus.dart';
import '../peilwagen/jagd_runde.dart';
import '../peilwagen/peilwagen_seite.dart';
import '../party/ebenen_vorschau.dart';
import '../party/party_seite.dart';
import '../alibi/alibi_seite.dart';
import '../alibi/gemeinsam/seite.dart';
import '../augenzeuge/augenzeuge_seite.dart';
import '../augenzeuge/gemeinsam/seite.dart';
import '../altstadt/seite.dart';
import '../beschattung/beschattung_seite.dart';
import '../beschattung/uebersicht.dart';
import '../einsatz/einsatz_seite.dart';
import '../einsatz/uebersicht.dart';
import '../party/skript.dart';
import '../ohrenzeuge/ohrenzeuge_seite.dart';
import '../kabinett/gemeinsam/seite.dart';
import '../kabinett/kabinett_seite.dart';
import '../zeitung/zeitung_seite.dart';
import '../puppenhaus/gemeinsam/seite.dart';
import '../puppenhaus/puppenhaus_seite.dart';
import '../puppenhaus/tage.dart';
import '../stil/tokens.dart';
import '../geschichte/abzeichen.dart';
import '../geschichte/asservate.dart';
import '../geschichte/gericht_seite.dart';
import '../geschichte/wege.dart';
import '../geschichte/geschichte_seite.dart';
import '../geschichte/kartei.dart';
import '../geschichte/nachtradio.dart';
import '../geschichte/zustellung.dart';
import '../ermittlung/gemeinsam/lobby.dart';
import '../ermittlung/gemeinsam/partyspiel.dart';
import '../ermittlung/gemeinsam/runde.dart' show Ermittlungsrunde, RundenKapitel;
import '../ermittlung/seite.dart';
import '../stammrunde/seite.dart';
import '../tagesfall/tagesfall_seite.dart';
import '../ui/screens/cases_screen.dart';
import '../ui/screens/collection_screen.dart';
import '../ui/screens/game_screen.dart';
import '../ui/screens/hub_screen.dart';
import '../ui/screens/lobby_screen.dart';
import '../ui/screens/online_screen.dart';
import '../ui/screens/profile_screen.dart';
import '../vierhaendig/sammlung.dart';
import 'app_state.dart';

/// Routen des Spiels.
///
/// Das Spiel ist ein Spiel: Start ist die Detektei (`/`), von dort führen
/// Akten, der Assistent für neue Abende, die Sammlung und das Profil weiter.
/// Die übrigen Routen (klassische Fälle, Online, Gewölbe-Begleiter, alter
/// Partystart `/party`) gehören nicht zur Navigation des Spiels; sie bleiben
/// für Entwickler und die Browserprüfungen über URL-Parameter erreichbar.
abstract final class Routes {
  /// Die Detektei: Start des Spiels.
  static const detektei = '/';

  /// Einstieg der App ohne Parameter.
  static const start = detektei;

  /// Titelbild, mit dem das Spiel am Rechner beginnt.
  static const titel = '/titel';

  /// Rücksprung der klassischen Bildschirme: ebenfalls die Detektei.
  static const hub = detektei;

  /// Alter Hub der klassischen Fälle (nur `?screen=hub`).
  static const klassik = '/hub';

  /// Der Abreißkalender: drei Aufgaben am Tag, auf der Rückseite ein Fundstück.
  static const heute = '/heute';

  /// Die Abendkasse: Leute, Zeit und Laune sagen, drei Spiele zur Auswahl bekommen.
  static const kasse = '/kasse';

  static const akte = '/akte/:id';
  static String akteVon(String id) => '/akte/$id';
  static const druckmappe = '/akte/:id/druck';

  /// Druckmappe der Akte [id]; mit [ausDetektei] führt „Zurück“ in die Detektei
  /// (dorthin, woher man kam), sonst auf die Akte.
  static String druckmappeVon(String id, {bool ausDetektei = false}) => ausDetektei ? '/akte/$id/druck?von=detektei' : '/akte/$id/druck';

  /// Steckbriefe und Charakterübersicht einer Akte (M5), ohne Einrichtung und Fall-Code.
  static const steckbriefe = '/akte/:id/steckbriefe';
  static String steckbriefeVon(String id) => '/akte/$id/steckbriefe';
  static const ideen = '/akte/:id/ideen';
  static String ideenVon(String id) => '/akte/$id/ideen';

  static const ermittlung = '/ermittlung/:akte/:nr';

  /// Seite des Ermittlungskapitels [kapitel] (`ravensmoor_01`).
  static String ermittlungVon(String kapitel) {
    final schnitt = kapitel.lastIndexOf('_');
    return '/ermittlung/${kapitel.substring(0, schnitt)}/${kapitel.substring(schnitt + 1)}';
  }

  /// Fall des Tages; mit `?tag=2027-01-31` ein verpasster Tag.
  static const tagesfall = '/tagesfall';
  static String tagesfallVon(String tag) => '/tagesfall?tag=$tag';

  /// Nachteinsätze: Auswahl und ein einzelner Einsatz.
  static const einsaetze = '/einsaetze';
  static const einsatz = '/einsatz/:id';
  static String einsatzVon(String id) => '/einsatz/$id';

  /// Beschattungen: Auswahl und ein einzelner Auftrag.
  static const altstadt = '/altstadt';
  static const ohrenzeuge = '/ohrenzeuge';
  static const aufSendung = '/auf-sendung';

  /// Kurbel und Klavier: ein Stummfilmkino, Wien 1928.
  static const stummfilm = '/stummfilm';
  static const peilwagen = '/peilwagen';
  static const buero = '/buero';
  static const puppenhaus = '/puppenhaus';
  static const kabinett = '/kabinett';
  static const bunterabend = '/bunterabend';
  static const bunterabendReihum = '/bunterabend/reihum';
  /// Die kurzen Nummern daraus für eine Person, vor einem Saal voller Mäuse.
  static const generalprobe = '/generalprobe';
  static const bunterabendTreffen = '/gemeinsam?ziel=${RundenKapitel.bunterabend}';
  /// Die Stammrunde: Hinterzimmer, Wanderpokal und Protokollbuch für alle Partyspiele.
  static const stammrunde = '/stammrunde';
  static const maulwurf = '/maulwurf';
  static const maulwurfrunde = '/maulwurf/runde';
  static const maulwurfTreffen = '/gemeinsam?ziel=${RundenKapitel.maulwurf}';
  static const geruecht = '/geruecht';
  static const geruechtrunde = '/geruecht/runde';
  static const geruechtTreffen = '/gemeinsam?ziel=${RundenKapitel.geruecht}';
  static const gesucht = '/gesucht';
  static const gesuchtrunde = '/gesucht/runde';
  static const gesuchtTreffen = '/gemeinsam?ziel=${RundenKapitel.gesucht}';
  static const passagiere = '/passagiere';
  static const elstern = '/elstern';
  static const butler = '/butler';

  /// „Großer Empfang“: alle zugleich, jeder am eigenen Gerät, und wo man sich dafür trifft.
  static const butlerrunde = '/butler/runde';
  static const butlerTreffen = '/gemeinsam?ziel=${RundenKapitel.butler}';
  static const handschuh = '/handschuh';
  static const rueckwaerts = '/rueckwaerts';
  static const rueckwaertsrunde = '/rueckwaerts/runde';
  static const rueckwaertsTreffen = '/gemeinsam?ziel=${RundenKapitel.rueckwaerts}';
  static const vogelfrei = '/vogelfrei';
  static const vogelfreirunde = '/vogelfrei/runde';
  static const vogelfreiTreffen = '/gemeinsam?ziel=${RundenKapitel.vogelfrei}';
  static const hotel = '/hotel';
  static const hotelRunde = '/hotel?runde=1';

  /// Dasselbe Hotel mit einem Gerät für jeden, und wo man sich dafür trifft.
  static const hotelrunde = '/hotel/runde';
  static const hotelTreffen = '/gemeinsam?ziel=${RundenKapitel.hotel}';
  static const unruh = '/unruh';
  static const unruhBuch = '/unruh/handbuch';
  static const unruhRunde = '/unruh/runde';
  static const unruhTreffen = '/gemeinsam?ziel=${RundenKapitel.unruh}';
  static const wettrunde = '/kabinett/runde';
  static const wettrundeTreffen = '/gemeinsam?ziel=${RundenKapitel.kabinett}';
  static const alibi = '/alibi';
  static const alibirunde = '/alibi/runde';
  static const augenzeuge = '/augenzeuge';
  static const zeugenrunde = '/augenzeuge/runde';
  static const zeugenrundeTreffen = '/gemeinsam?ziel=${RundenKapitel.augenzeuge}';
  static const alibirundeTreffen = '/gemeinsam?ziel=${RundenKapitel.alibi}';
  static const fuchsjagd = '/peilwagen/jagd';
  static const jagdrunde = '/peilwagen/jagd/runde';
  static const jagdrundeTreffen = '/gemeinsam?ziel=${RundenKapitel.fuchsjagd}';
  static const zeitung = '/zeitung';
  static const puppenrunde = '/puppenhaus/runde';
  static const sendungsrunde = '/auf-sendung/runde';
  static String sendungsrundeTreffen(int nr) => '/gemeinsam?ziel=${RundenKapitel.sendungId(nr)}';
  static const puppenrundeTreffen = '/gemeinsam?ziel=${RundenKapitel.puppenhaus}';
  static const beschattungen = '/beschattungen';
  static const beschattung = '/beschattung/:id';
  static String beschattungVon(String id) => '/beschattung/$id';

  /// Die große Geschichte: Übersicht, eine Folge des Nachtradios, eine Zustellung.
  static const geschichte = '/geschichte';
  static const geschichteAbzeichen = '/geschichte/abzeichen';
  static const geschichteAbzeichenAusProfil = '/geschichte/abzeichen?aus=profil';
  static const geschichteKartei = '/geschichte/kartei';
  static const geschichteAsservate = '/geschichte/asservate';
  static const geschichteRand = '/geschichte/randnotizen';
  static const geschichteWege = '/geschichte/wege';
  static const geschichteGericht = '/geschichte/gericht';
  static String gerichtVon(String akte) => '$geschichteGericht?akte=$akte';

  /// „Gemeinsam ermitteln“: Runde eröffnen, beitreten, Kapitel aufschlagen.
  static const gemeinsam = '/gemeinsam';

  /// Ein großer Bildschirm für alle; gespielt wird auf den Handys (`lib/grosse_buehne/`).
  static const grosseBuehne = '/buehne';
  static String gemeinsamMit(String code) => '/gemeinsam?raum=$code';

  /// Wohin es geht, wenn die Runde [id] aufschlägt: in ein Kapitel oder in eine Verhandlung.
  static String rundeIn(String id) => switch (id) {
    _ when RundenKapitel.gerichtAus(id) != null => gerichtVon(RundenKapitel.gerichtAus(id)!),
    _ when RundenKapitel.sendungAus(id) != null => '$sendungsrunde?folge=${RundenKapitel.sendungAus(id)}',
    _ => Partyspiel.von(id)?.weg ?? ermittlungVon(id),
  };
  static String geschichteTeil(String id) => '/geschichte?teil=$id';
  static String geschichteRadio(int nr) => '/geschichte/radio/$nr';
  static String geschichtePost(String id) => '/geschichte/post/$id';

  /// Einladungskarte zu einer Akte.
  static const einladung = '/akte/:id/einladung';
  static String einladungVon(String id) => '/akte/$id/einladung';

  /// Assistent für einen neuen Abend; `?akte=<id>` wählt die Akte vor.
  static const abendNeu = '/abend/neu';

  /// Mit [weise] („solo“, „reihum“, „eigene“) ist auch die Spielweise schon gewählt.
  static String abendNeuMit(String id, {String? weise}) => '/abend/neu?akte=$id${weise == null ? '' : '&weise=$weise'}';

  /// Der laufende Abend (Schlosskeller-Runden).
  static const abend = '/abend';

  /// Setzt den abgelegten Abend ohne Umweg fort; ohne einen führt sie zum Start.
  static const weiter = '/weiter';

  /// Lobby des Gastgebers eines Online-Abends („Jeder am eigenen Gerät“): Raumcode,
  /// QR-Code, Gäste, Rollen. Ohne geöffneten Raum führt sie in die Detektei zurück.
  static const abendLobby = '/abend/lobby';

  /// Einem Online-Abend beitreten; `?raum=<CODE>` füllt den Raumcode vor (QR-Code).
  static const beitreten = '/beitreten';
  static String beitretenMit(String code) => '/beitreten?raum=$code';

  /// Der Abend auf dem Gerät eines Gastes (nur mit bestehender Verbindung).
  static const gast = '/gast';

  /// Belohnung nach dem Abend: Karten, Erfahrung, Rang (nur nach einem beendeten Abend).
  static const abendBelohnung = '/abend/belohnung';
  static const sammlung = '/sammlung';

  /// Deck-Bau der Sammlung (drei Plätze).
  static const sammlungDeck = '/sammlung/deck';
  static const profile = '/profile';
  static const profilErfolge = '/profile?reiter=erfolge';

  // Entwickler- und Altrouten.
  static const cases = '/cases';
  static const collection = '/collection';
  static const online = '/online';
  static const lobby = '/lobby';
  static const game = '/game';
  static const party = '/party';
  static const ebenen = '/ebenen';
  static const gewoelbe = '/gewoelbe';
}

CustomTransitionPage<void> _fade(BuildContext context, GoRouterState state, Widget child) {
  final ruhig = MBewegung.ruhig(context);
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: SpielMusik.um(state.matchedLocation, child),
    transitionDuration: ruhig ? Duration.zero : const Duration(milliseconds: 380),
    reverseTransitionDuration: ruhig ? Duration.zero : const Duration(milliseconds: 260),
    transitionsBuilder: (context, animation, secondary, child) {
      if (ruhig) return child;
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween(begin: const Offset(0, 0.03), end: Offset.zero).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Hält die System-Zurück-Taste (Android) in der App: Die Seiten der obersten
/// Ebene liegen allein im Navigator (der Wechsel läuft über `go`), die Taste
/// würde sonst die App schließen. Sie führt stattdessen nach [ziel]; liegt unter
/// der Seite eine andere (Deck-Bau per `push`), schließt sie nur die Seite.
/// Wohin es von einer Seite zurückgeht, die von mehreren Orten aus zu erreichen ist (`?aus=zeitung`).
/// Wie viele heute mitspielen, wenn es an der Abendkasse schon jemand gesagt hat (`?leute=5`).
int? _leute(GoRouterState s) => int.tryParse(s.uri.queryParameters['leute'] ?? '');

String _woher(GoRouterState s) => switch (s.uri.queryParameters['aus']) { 'geschichte' => Routes.geschichte, 'zeitung' => Routes.zeitung, 'heute' => Routes.heute, _ => Routes.detektei };

Widget _zurueckNach(String ziel, Widget seite) => Builder(
  builder: (context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (didPop) return;
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(ziel);
      }
    },
    child: seite,
  ),
);

GoRouter buildRouter(AppState app, {String initialLocation = Routes.start, AbendHalter? abend, OnlineHalter? online}) => GoRouter(
  initialLocation: initialLocation,
  refreshListenable: app,
  // Unbekannte Adresse (alter Link, Tippfehler im Browser): zur Startseite statt auf die Fehlerseite des Routers.
  onException: (context, state, router) => router.go(Routes.start),
  redirect: (context, state) {
    if (AppAdresse.ziel(state.uri) case final ziel?) return ziel;
    final loc = state.matchedLocation;
    if ((loc == Routes.lobby || loc == Routes.game) && app.session == null) return Routes.start;
    // Neu geladen oder vom Handy im Hintergrund beendet: Der abgelegte Abend geht weiter, ohne einen zum Start.
    if (loc == Routes.abend && abend != null && !abend.laeuft) return Routes.weiter;
    // Die Belohnung gibt es nur direkt nach einem beendeten Abend.
    if (loc == Routes.abendBelohnung && abend != null && abend.abschluss == null) return Routes.start;
    // Lobby und Gastseite gibt es nur mit einer bestehenden Online-Verbindung.
    if (loc == Routes.abendLobby && online != null && online.dienst == null) return Routes.start;
    if (loc == Routes.gast && online != null && online.gast == null) return Routes.start;
    // Wer aus dem Büro kam, geht auch dorthin zurück.
    return Rueckweg.umleiten(loc, Routes.buero);
  },
  routes: [
    GoRoute(path: Routes.detektei, pageBuilder: (c, s) => _fade(c, s, const DetekteiSeite())),
    GoRoute(path: Routes.titel, pageBuilder: (c, s) => _fade(c, s, const TitelbildSeite())),
    GoRoute(
      path: Routes.akte,
      pageBuilder: (c, s) {
        final id = s.pathParameters['id'] ?? '';
        return _fade(c, s, AktenMusik(akte: id, child: _zurueckNach(Routes.start, AkteSeite(akteId: id))));
      },
    ),
    GoRoute(path: Routes.buero, pageBuilder: (c, s) => _fade(c, s, const BueroSeite())),
    GoRoute(path: Routes.altstadt, pageBuilder: (c, s) => _fade(c, s, const AltstadtSeite())),
    GoRoute(path: Routes.heute, pageBuilder: (c, s) => _fade(c, s, const KalenderSeite(zurueck: Routes.detektei))),
    GoRoute(path: Routes.kasse, pageBuilder: (c, s) => _fade(c, s, const KasseSeite(zurueck: Routes.detektei))),
    GoRoute(path: Routes.puppenrunde, pageBuilder: (c, s) => _fade(c, s, _zurueckNach(Routes.gemeinsam, const PuppenrundeSeite()))),
    GoRoute(
      path: Routes.aufSendung,
      pageBuilder: (c, s) {
        final q = s.uri.queryParameters, zurueck = _woher(s);
        return _fade(c, s, _zurueckNach(zurueck, AufSendungSeite(key: ValueKey(q['fall'] ?? q['band'] ?? q['tag']), los: q['los'] == '1', heute: q['tag'] == 'heute', fall: q['fall'], band: q['band'], von: q['von'], zurueck: zurueck)));
      },
    ),
    GoRoute(
      path: Routes.stummfilm,
      pageBuilder: (c, s) => _fade(c, s, _zurueckNach(_woher(s), KinoSeite(key: ValueKey(s.uri.queryParameters['film']), zuZweit: s.uri.queryParameters['zuzweit'] == '1', film: s.uri.queryParameters['film'], von: s.uri.queryParameters['von'], los: s.uri.queryParameters['los'] == '1', zurueck: _woher(s)))),
    ),
    GoRoute(path: Routes.sendungsrunde, pageBuilder: (c, s) => _fade(c, s, _zurueckNach(Routes.gemeinsam, SendungsrundeSeite(key: ValueKey(Ermittlungsrunde.laufend.value?.kapitel?.lauf))))),
    GoRoute(
      path: Routes.ohrenzeuge,
      pageBuilder: (c, s) {
        final q = s.uri.queryParameters, zurueck = _woher(s);
        return _fade(c, s, OhrenzeugeSeite(key: ValueKey(q['fund']), los: q['los'] == '1', heute: q['tag'] == 'heute', fund: q['fund'], von: q['von'], zurueck: zurueck));
      },
    ),
    GoRoute(
      path: Routes.peilwagen,
      pageBuilder: (c, s) {
        final q = s.uri.queryParameters, zurueck = _woher(s);
        return _fade(c, s, PeilwagenSeite(key: ValueKey(q['fund']), los: q['los'] == '1', heute: q['tag'] == 'heute', fund: q['fund'], von: q['von'], zurueck: zurueck));
      },
    ),
    GoRoute(path: Routes.fuchsjagd, pageBuilder: (c, s) => _fade(c, s, JagdHaus(los: s.uri.queryParameters['los'] == '1', zurueck: Routes.peilwagen))),
    GoRoute(path: Routes.jagdrunde, pageBuilder: (c, s) => _fade(c, s, _zurueckNach(Routes.gemeinsam, JagdrundeSeite(key: ValueKey(Ermittlungsrunde.laufend.value?.kapitel?.lauf))))),
    GoRoute(
      path: Routes.puppenhaus,
      pageBuilder: (c, s) {
        final code = s.uri.queryParameters['nacht'], tag = s.uri.queryParameters['tag'];
        final zurueck = _woher(s);
        return _fade(c, s, PuppenhausSeite(key: ValueKey((code, tag)), code: code, tag: tag, los: s.uri.queryParameters['los'] == '1', zurueck: zurueck));
      },
    ),
    GoRoute(
      path: Routes.kabinett,
      pageBuilder: (c, s) {
        final q = s.uri.queryParameters;
        return _fade(c, s, KabinettSeite(key: ValueKey((q['fach'], q['aufgabe'], q['tag'], q['turnier'])), fach: q['fach'], aufgabe: q['aufgabe'], tag: q['tag'], turnier: q['turnier'] == '1', leute: _leute(s), zurueck: _woher(s)));
      },
    ),
    GoRoute(path: Routes.alibi, pageBuilder: (c, s) => _fade(c, s, AlibiSeite(zurueck: _woher(s), leute: _leute(s)))),
    GoRoute(path: Routes.augenzeuge, pageBuilder: (c, s) => _fade(c, s, AugenzeugeSeite(key: ValueKey(s.uri.queryParameters['tag']), zurueck: _woher(s), heute: s.uri.queryParameters['tag'] == 'heute'))),
    GoRoute(path: Routes.zeugenrunde, pageBuilder: (c, s) => _fade(c, s, const ZeugenrundeSeite())),
    GoRoute(path: Routes.grosseBuehne, pageBuilder: (c, s) => _fade(c, s, _zurueckNach(Routes.detektei, BuehneSeite(raum: s.uri.queryParameters['raum'])))),
    GoRoute(path: Routes.bunterabend, pageBuilder: (c, s) => _fade(c, s, const BunterabendSeite())),
    GoRoute(path: Routes.bunterabendReihum, pageBuilder: (c, s) => _fade(c, s, BunterabendReihumSeite(leute: _leute(s)))),
    GoRoute(
      path: Routes.generalprobe,
      pageBuilder: (c, s) {
        final tag = s.uri.queryParameters['tag'];
        return _fade(c, s, GeneralprobeSeite(key: ValueKey(tag), zurueck: _woher(s), tag: tag == null ? null : Nachtkalender.lies(tag)));
      },
    ),
    GoRoute(path: Routes.stammrunde, pageBuilder: (c, s) => _fade(c, s, StammrundeSeite(zurueck: _woher(s), spiel: s.uri.queryParameters['spiel']))),
    GoRoute(path: Routes.handschuh, pageBuilder: (c, s) => _fade(c, s, HandschuhSeite(key: const ValueKey('handschuh'), zurueck: _woher(s), post: s.uri.queryParameters['h'], club: s.uri.queryParameters['club'] == '1'))),
    GoRoute(path: Routes.butlerrunde, pageBuilder: (c, s) => _fade(c, s, const EmpfangSeite())),
    GoRoute(
      path: Routes.butler,
      pageBuilder: (c, s) {
        final tag = s.uri.queryParameters['tag'], duell = s.uri.queryParameters['duell'] == '1';
        return _fade(c, s, ButlerSeite(key: ValueKey((tag, duell)), zurueck: _woher(s), heute: _leute(s), duell: duell, tag: tag == null ? null : (Nachtkalender.lies(tag) ?? Nachtkalender.heute)));
      },
    ),
    GoRoute(
      path: Routes.vogelfrei,
      pageBuilder: (c, s) {
        final tag = s.uri.queryParameters['tag'];
        return _fade(c, s, VogelfreiSeite(key: ValueKey(tag), zurueck: _woher(s), heute: _leute(s), tag: tag == null ? null : (Nachtkalender.lies(tag) ?? Nachtkalender.heute)));
      },
    ),
    GoRoute(
      path: Routes.rueckwaerts,
      pageBuilder: (c, s) {
        final tag = s.uri.queryParameters['tag'];
        return _fade(c, s, RueckwaertsSeite(key: ValueKey(tag), zurueck: _woher(s), tag: tag == null ? null : (Nachtkalender.lies(tag) ?? Nachtkalender.heute)));
      },
    ),
    GoRoute(path: Routes.rueckwaertsrunde, pageBuilder: (c, s) => _fade(c, s, const NachtrundeSeite())),
    GoRoute(path: Routes.vogelfreirunde, pageBuilder: (c, s) => _fade(c, s, const VogelrundeSeite())),
    GoRoute(path: Routes.maulwurf, pageBuilder: (c, s) => _fade(c, s, MaulwurfSeite(zurueck: _woher(s), heute: _leute(s)))),
    GoRoute(path: Routes.maulwurfrunde, pageBuilder: (c, s) => _fade(c, s, const MaulwurfrundeSeite())),
    GoRoute(path: Routes.geruecht, pageBuilder: (c, s) => _fade(c, s, GeruechtSeite(zurueck: _woher(s), heute: _leute(s)))),
    GoRoute(path: Routes.geruechtrunde, pageBuilder: (c, s) => _fade(c, s, const GeruechtrundeSeite())),
    GoRoute(path: Routes.gesuchtrunde, pageBuilder: (c, s) => _fade(c, s, const FahndungsrundeSeite())),
    GoRoute(path: Routes.gesucht, pageBuilder: (c, s) => _fade(c, s, GesuchtSeite(zurueck: _woher(s), hut: s.uri.queryParameters['hut'] == '1', heute: _leute(s)))),
    GoRoute(
      path: Routes.passagiere,
      pageBuilder: (c, s) {
        final tag = s.uri.queryParameters['tag'];
        return _fade(c, s, PassagiereSeite(key: ValueKey(tag), zurueck: _woher(s), tag: tag == null ? null : (Nachtkalender.lies(tag) ?? Nachtkalender.heute)));
      },
    ),
    GoRoute(
      path: Routes.elstern,
      pageBuilder: (c, s) {
        final tag = s.uri.queryParameters['tag'], los = s.uri.queryParameters['los'];
        return _fade(c, s, ElsternSeite(key: ValueKey('$tag $los'), zurueck: _woher(s), tag: tag == null ? null : (Nachtkalender.lies(tag) ?? Nachtkalender.heute), los: ElsternSeite.lies(los)));
      },
    ),
    GoRoute(path: Routes.hotelrunde, pageBuilder: (c, s) => _fade(c, s, const HotelrundeSeite())),
    GoRoute(path: Routes.hotel, pageBuilder: (c, s) => _fade(c, s, HotelSeite(key: ValueKey(s.uri.queryParameters['runde']), zurueck: _woher(s), runde: s.uri.queryParameters['runde'] == '1'))),
    GoRoute(path: Routes.unruh, pageBuilder: (c, s) => _fade(c, s, UnruhSeite(key: ValueKey(s.uri.queryParameters['tag']), zurueck: _woher(s), heute: s.uri.queryParameters['tag'] == 'heute'))),
    GoRoute(
      path: Routes.unruhBuch,
      pageBuilder: (c, s) => _fade(c, s, HandbuchSeite(key: ValueKey(s.uri), auflage: switch (int.tryParse(s.uri.queryParameters['auflage'] ?? '')) { final n? when n > 0 && n <= HandbuchSeite.hoechste => n, _ => null }, papagei: s.uri.queryParameters['papagei'])),
    ),
    GoRoute(path: Routes.unruhRunde, pageBuilder: (c, s) => _fade(c, s, const UnruhrundeSeite())),
    GoRoute(path: Routes.wettrunde, pageBuilder: (c, s) => _fade(c, s, const WettrundeSeite())),
    GoRoute(path: Routes.alibirunde, pageBuilder: (c, s) => _fade(c, s, const AlibirundeSeite())),
    GoRoute(
      path: Routes.zeitung,
      pageBuilder: (c, s) {
        final q = s.uri.queryParameters;
        return _fade(c, s, ZeitungSeite(key: ValueKey((q['tag'], q['raetsel'])), tag: q['tag'], spiel: q['raetsel'], zurueck: switch (q['aus']) { 'buero' => Routes.buero, 'heute' => Routes.heute, _ => Routes.detektei }));
      },
    ),
    GoRoute(
      path: Routes.beschattungen,
      pageBuilder: (c, s) => _fade(c, s, _zurueckNach(Routes.detektei, const BeschattungenSeite())),
    ),
    GoRoute(
      path: Routes.beschattung,
      pageBuilder: (c, s) {
        final id = s.pathParameters['id'] ?? '';
        return _fade(c, s, BeschattungSeite(key: ValueKey(id), id: id));
      },
    ),
    GoRoute(
      path: Routes.einsaetze,
      pageBuilder: (c, s) => _fade(c, s, _zurueckNach(Routes.detektei, const EinsaetzeSeite())),
    ),
    GoRoute(
      path: Routes.einsatz,
      pageBuilder: (c, s) {
        final id = s.pathParameters['id'] ?? '';
        return _fade(c, s, EinsatzSeite(key: ValueKey(id), id: id));
      },
    ),
    GoRoute(
      path: Routes.druckmappe,
      pageBuilder: (c, s) {
        final id = s.pathParameters['id'] ?? '';
        // Zurück dorthin, woher man kam: aus der Detektei (ganz oben oder unter der Mappe) dorthin, sonst auf die Akte.
        final zurueck = s.uri.queryParameters['von'] == 'detektei' ? Routes.detektei : Routes.akteVon(id);
        return _fade(c, s, _zurueckNach(zurueck, DruckmappeSeite(akteId: id, zurueck: zurueck)));
      },
    ),
    GoRoute(
      path: Routes.steckbriefe,
      pageBuilder: (c, s) {
        final id = s.pathParameters['id'] ?? '';
        return _fade(c, s, AktenMusik(akte: id, child: _zurueckNach(Routes.akteVon(id), SteckbriefSeite(akteId: id))));
      },
    ),
    GoRoute(
      path: Routes.ideen,
      pageBuilder: (c, s) {
        final id = s.pathParameters['id'] ?? '';
        return _fade(c, s, AktenMusik(akte: id, child: _zurueckNach(Routes.akteVon(id), GastgeberSeite(akteId: id))));
      },
    ),
    GoRoute(
      path: Routes.geschichte,
      pageBuilder: (c, s) {
        final teil = s.uri.queryParameters['teil'];
        return _fade(c, s, _zurueckNach(Routes.detektei, GeschichteSeite(key: ValueKey(teil), teil: teil)));
      },
    ),
    GoRoute(
      path: Routes.geschichteAbzeichen,
      pageBuilder: (c, s) {
        final ziel = s.uri.queryParameters['aus'] == 'profil' ? Routes.profilErfolge : Routes.geschichte;
        return _fade(c, s, _zurueckNach(ziel, AbzeichenSeite(zurueck: ziel)));
      },
    ),
    GoRoute(
      path: Routes.geschichteGericht,
      pageBuilder: (c, s) => _fade(c, s, _zurueckNach(Routes.geschichte, GerichtSeite(akte: s.uri.queryParameters['akte'] ?? ''))),
    ),
    GoRoute(
      path: Routes.geschichteWege,
      pageBuilder: (c, s) => _fade(c, s, _zurueckNach(Routes.geschichte, WegeSeite(reihe: s.uri.queryParameters['reihe'], kapitel: s.uri.queryParameters['kapitel']))),
    ),
    GoRoute(
      path: Routes.geschichteAsservate,
      pageBuilder: (c, s) => _fade(c, s, _zurueckNach(Routes.geschichte, AsservatenSeite(reihe: s.uri.queryParameters['reihe']))),
    ),
    GoRoute(
      path: Routes.geschichteRand,
      pageBuilder: (c, s) => _fade(c, s, _zurueckNach(Routes.geschichte, RandnotizenSeite(reihe: s.uri.queryParameters['reihe']))),
    ),
    GoRoute(
      path: Routes.geschichteKartei,
      pageBuilder: (c, s) => _fade(c, s, _zurueckNach(Routes.geschichte, KarteiSeite(reihe: s.uri.queryParameters['reihe']))),
    ),
    GoRoute(
      path: '/geschichte/radio/:nr',
      pageBuilder: (c, s) => _fade(c, s, _zurueckNach(Routes.geschichte, NachtradioSeite(nr: int.tryParse(s.pathParameters['nr'] ?? '') ?? 0))),
    ),
    GoRoute(
      path: '/geschichte/post/:id',
      pageBuilder: (c, s) => _fade(c, s, _zurueckNach(Routes.geschichte, ZustellungSeite(id: s.pathParameters['id'] ?? ''))),
    ),
    GoRoute(
      path: Routes.gemeinsam,
      pageBuilder: (c, s) {
        final raum = s.uri.queryParameters['raum'], ziel = s.uri.queryParameters['ziel'];
        return _fade(c, s, _zurueckNach(GemeinsamSeite.woher(ziel), GemeinsamSeite(key: ValueKey(raum), raum: raum, ziel: ziel)));
      },
    ),
    GoRoute(
      path: Routes.ermittlung,
      pageBuilder: (c, s) {
        final id = '${s.pathParameters['akte']}_${s.pathParameters['nr']}';
        return _fade(c, s, ErmittlungSeite(key: ValueKey(id), kapitel: id));
      },
    ),
    GoRoute(
      path: Routes.tagesfall,
      pageBuilder: (c, s) {
        final tag = s.uri.queryParameters['tag'];
        return _fade(c, s, _zurueckNach(_woher(s), TagesfallSeite(key: ValueKey(tag), tag: tag, zurueck: _woher(s))));
      },
    ),
    GoRoute(
      path: Routes.einladung,
      pageBuilder: (c, s) {
        final id = s.pathParameters['id'] ?? '';
        return _fade(c, s, AktenMusik(akte: id, child: _zurueckNach(Routes.akteVon(id), EinladungSeite(akteId: id))));
      },
    ),
    GoRoute(
      path: Routes.abendNeu,
      pageBuilder: (c, s) => _fade(c, s, AbendNeuSeite(akteId: s.uri.queryParameters['akte'], weise: Spielweise.values.asNameMap()[s.uri.queryParameters['weise']], leute: _leute(s))),
    ),
    GoRoute(
      path: Routes.abend,
      pageBuilder: (c, s) => _fade(c, s, const AbendSeite()),
      // Solo und reihum fragt das Verlassen nach (auch die Browser-Zurück-Taste); die Belohnung ist ausgenommen.
      onExit: (c, s) => abend == null ? true : abendVerlassen(c, abend),
    ),
    GoRoute(path: Routes.weiter, pageBuilder: (c, s) => _fade(c, s, const WeiterSeite())),
    GoRoute(path: Routes.abendLobby, pageBuilder: (c, s) => _fade(c, s, const GastgeberLobbySeite())),
    GoRoute(
      path: Routes.beitreten,
      pageBuilder: (c, s) => _fade(c, s, _zurueckNach(Routes.start, BeitretenSeite(raum: s.uri.queryParameters['raum']))),
    ),
    GoRoute(path: Routes.gast, pageBuilder: (c, s) => _fade(c, s, const GastSeite())),
    GoRoute(path: Routes.abendBelohnung, pageBuilder: (c, s) => _fade(c, s, const BelohnungSeite())),
    GoRoute(path: Routes.sammlung, pageBuilder: (c, s) => _fade(c, s, _zurueckNach(Routes.start, const SammlungSeite()))),
    GoRoute(path: Routes.sammlungDeck, pageBuilder: (c, s) => _fade(c, s, _zurueckNach(Routes.sammlung, const DeckSeite()))),
    GoRoute(path: Routes.profile, pageBuilder: (c, s) => _fade(c, s, _zurueckNach(Routes.start, ProfileScreen(erfolge: s.uri.queryParameters['reiter'] == 'erfolge')))),
    // Entwickler- und Altrouten (nicht im Menü).
    GoRoute(path: Routes.klassik, pageBuilder: (c, s) => _fade(c, s, const HubScreen())),
    GoRoute(path: Routes.cases, pageBuilder: (c, s) => _fade(c, s, const CasesScreen())),
    GoRoute(path: Routes.collection, pageBuilder: (c, s) => _fade(c, s, const CollectionScreen())),
    GoRoute(path: Routes.online, pageBuilder: (c, s) => _fade(c, s, const OnlineScreen())),
    GoRoute(path: Routes.lobby, pageBuilder: (c, s) => _fade(c, s, const LobbyScreen())),
    GoRoute(path: Routes.game, pageBuilder: (c, s) => _fade(c, s, const GameScreen())),
    GoRoute(path: Routes.party, pageBuilder: (c, s) => _fade(c, s, PartySeite(dev: PartyDev.ausUrl(_query)))),
    GoRoute(path: Routes.ebenen, pageBuilder: (c, s) => _fade(c, s, EbenenVorschauSeite.ausUrl(_query))),
    GoRoute(path: Routes.gewoelbe, pageBuilder: (c, s) => _fade(c, s, GewoelbeSeite.ausUrl(_query))),
  ],
);

Map<String, String> get _query {
  try {
    return Uri.base.queryParameters;
  } catch (_) {
    return const {};
  }
}
