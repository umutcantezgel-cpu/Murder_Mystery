// Bildwerkstatt: Aufgaben an der Pinnwand (Reihe, Fäden, Stempel), dazu Zahlenschloss und Scheibe, je am Anfang,
// mitten im Zug und gelöst. Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test tool/bild/wand_bogen_test.dart   →  build/bild/wand_<id>_<n>.png
//   GERAET=pc für den PC, GERAET=quer für ein quer gehaltenes Handy, NUR=<id>[,<id>], DATEI=<kapitel.json> nimmt die Rätsel eines langen
//   Kapitels, SCHRIFT=2 doppelt so große Schrift.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bilderschrift.dart';
import 'package:mordakte/handgriffe/bilderschrift_spiel.dart';
import 'package:mordakte/handgriffe/bild/blumentopf.dart';
import 'package:mordakte/handgriffe/giessen.dart';
import 'package:mordakte/handgriffe/giessen_spiel.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/handgriffe/nahaufnahme.dart';
import 'package:mordakte/handgriffe/raetsel_szene.dart';
import 'package:mordakte/handgriffe/bild/faustbank.dart';
import 'package:mordakte/handgriffe/bild/kasten.dart';
import 'package:mordakte/handgriffe/bild/blitz.dart';
import 'package:mordakte/handgriffe/bild/comic.dart';
import 'package:mordakte/handgriffe/bild/dienst.dart';
import 'package:mordakte/handgriffe/bild/drahtschatten.dart';
import 'package:mordakte/handgriffe/bild/kuerzen.dart';
import 'package:mordakte/handgriffe/bild/magnettafel.dart';
import 'package:mordakte/handgriffe/bild/protokoll.dart';
import 'package:mordakte/handgriffe/bild/diktat.dart';
import 'package:mordakte/handgriffe/bild/dunkelgang.dart';
import 'package:mordakte/handgriffe/bild/kette.dart';
import 'package:mordakte/handgriffe/bild/knuell.dart';
import 'package:mordakte/handgriffe/bild/kochstelle.dart';
import 'package:mordakte/handgriffe/bild/labor.dart';
import 'package:mordakte/handgriffe/bild/maschinen.dart';
import 'package:mordakte/handgriffe/chemie.dart';
import 'package:mordakte/handgriffe/chemie_spiel.dart';
import 'package:mordakte/handgriffe/bild/schreiber.dart';
import 'package:mordakte/handgriffe/maschine.dart';
import 'package:mordakte/handgriffe/maschine_spiel.dart';
import 'package:mordakte/handgriffe/kochen.dart';
import 'package:mordakte/handgriffe/kochen_spiel.dart';
import 'package:mordakte/handgriffe/bild/taschenuhr.dart';
import 'package:mordakte/handgriffe/taschenuhr.dart';
import 'package:mordakte/handgriffe/tasten.dart';
import 'package:mordakte/handgriffe/bild/bilderreihe.dart';
import 'package:mordakte/handgriffe/bild/streifen.dart';
import 'package:mordakte/handgriffe/bild/geraeuschecke.dart';
import 'package:mordakte/handgriffe/bild/zaehltisch.dart';
import 'package:mordakte/handgriffe/faust.dart';
import 'package:mordakte/handgriffe/faust_spiel.dart';
import 'package:mordakte/handgriffe/kasse.dart';
import 'package:mordakte/handgriffe/kasse_spiel.dart';
import 'package:mordakte/handgriffe/blitz.dart';
import 'package:mordakte/handgriffe/blitz_spiel.dart';
import 'package:mordakte/handgriffe/comic.dart';
import 'package:mordakte/handgriffe/comic_spiel.dart';
import 'package:mordakte/handgriffe/dienst.dart';
import 'package:mordakte/handgriffe/dienst_spiel.dart';
import 'package:mordakte/handgriffe/diktat.dart';
import 'package:mordakte/handgriffe/drahtschatten.dart';
import 'package:mordakte/handgriffe/drahtschatten_spiel.dart';
import 'package:mordakte/handgriffe/augen.dart';
import 'package:mordakte/handgriffe/augen_spiel.dart';
import 'package:mordakte/handgriffe/bild/fragestreifen.dart';
import 'package:mordakte/handgriffe/bild/krapfen.dart';
import 'package:mordakte/handgriffe/bild/zweimonde.dart';
import 'package:mordakte/handgriffe/bild/milchglas.dart';
import 'package:mordakte/handgriffe/bild/steckdosen.dart';
import 'package:mordakte/handgriffe/fragestreifen.dart';
import 'package:mordakte/handgriffe/fragestreifen_spiel.dart';
import 'package:mordakte/handgriffe/krapfen.dart';
import 'package:mordakte/handgriffe/krapfen_spiel.dart';
import 'package:mordakte/handgriffe/bild/faehrte.dart';
import 'package:mordakte/handgriffe/bild/landkarte.dart';
import 'package:mordakte/handgriffe/bild/scherenschnitt.dart';
import 'package:mordakte/handgriffe/bild/buecherwand.dart';
import 'package:mordakte/handgriffe/bild/packen.dart';
import 'package:mordakte/handgriffe/bild/haelften.dart';
import 'package:mordakte/handgriffe/bild/kantenprobe.dart';
import 'package:mordakte/handgriffe/bild/handyfoto.dart';
import 'package:mordakte/handgriffe/bild/hausordnung.dart';
import 'package:mordakte/handgriffe/bild/kastanien.dart';
import 'package:mordakte/handgriffe/bild/mitschrift.dart';
import 'package:mordakte/handgriffe/bild/zwilling.dart';
import 'package:mordakte/handgriffe/bild/wochenplan.dart';
import 'package:mordakte/handgriffe/bild/schreibprobe.dart';
import 'package:mordakte/handgriffe/bild/laufweg.dart';
import 'package:mordakte/handgriffe/bild/kleiderstange.dart';
import 'package:mordakte/handgriffe/bild/tuchprobe.dart';
import 'package:mordakte/handgriffe/bild/laermstreifen.dart';
import 'package:mordakte/handgriffe/bild/kurbelrechner.dart';
import 'package:mordakte/handgriffe/bild/kerbzettel.dart';
import 'package:mordakte/handgriffe/bild/stoppuhr.dart';
import 'package:mordakte/handgriffe/bild/tischdecken.dart';
import 'package:mordakte/handgriffe/faehrte.dart';
import 'package:mordakte/handgriffe/faehrte_spiel.dart';
import 'package:mordakte/handgriffe/landkarte.dart';
import 'package:mordakte/handgriffe/landkarte_spiel.dart';
import 'package:mordakte/handgriffe/scherenschnitt.dart';
import 'package:mordakte/handgriffe/scherenschnitt_spiel.dart';
import 'package:mordakte/handgriffe/haelften.dart';
import 'package:mordakte/handgriffe/haelften_spiel.dart';
import 'package:mordakte/handgriffe/kantenprobe.dart';
import 'package:mordakte/handgriffe/kantenprobe_spiel.dart';
import 'package:mordakte/handgriffe/kastanien.dart';
import 'package:mordakte/handgriffe/handyfoto.dart';
import 'package:mordakte/handgriffe/handyfoto_spiel.dart';
import 'package:mordakte/handgriffe/hausordnung.dart';
import 'package:mordakte/handgriffe/hausordnung_spiel.dart';
import 'package:mordakte/handgriffe/kastanien_spiel.dart';
import 'package:mordakte/handgriffe/mitschrift.dart';
import 'package:mordakte/handgriffe/mitschrift_spiel.dart';
import 'package:mordakte/handgriffe/statuen.dart';
import 'package:mordakte/handgriffe/statuen_spiel.dart';
import 'package:mordakte/handgriffe/schwimmprobe.dart';
import 'package:mordakte/handgriffe/schwimmprobe_spiel.dart';
import 'package:mordakte/handgriffe/spiegellicht.dart';
import 'package:mordakte/handgriffe/spiegellicht_spiel.dart';
import 'package:mordakte/handgriffe/zuruf.dart';
import 'package:mordakte/handgriffe/zuruf_spiel.dart';
import 'package:mordakte/handgriffe/zwilling.dart';
import 'package:mordakte/handgriffe/zwilling_spiel.dart';
import 'package:mordakte/handgriffe/wochenplan.dart';
import 'package:mordakte/handgriffe/wochenplan_spiel.dart';
import 'package:mordakte/handgriffe/schreibprobe.dart';
import 'package:mordakte/handgriffe/schreibprobe_spiel.dart';
import 'package:mordakte/handgriffe/laufweg.dart';
import 'package:mordakte/handgriffe/laufweg_spiel.dart';
import 'package:mordakte/handgriffe/kleiderstange.dart';
import 'package:mordakte/handgriffe/kleiderstange_spiel.dart';
import 'package:mordakte/handgriffe/tuchprobe.dart';
import 'package:mordakte/handgriffe/tuchprobe_spiel.dart';
import 'package:mordakte/handgriffe/laermstreifen.dart';
import 'package:mordakte/handgriffe/laermstreifen_spiel.dart';
import 'package:mordakte/handgriffe/packen.dart';
import 'package:mordakte/handgriffe/packen_spiel.dart';
import 'package:mordakte/handgriffe/stofflupe.dart';
import 'package:mordakte/handgriffe/stofflupe_spiel.dart';
import 'package:mordakte/handgriffe/buecherwand.dart';
import 'package:mordakte/handgriffe/buecherwand_spiel.dart';
import 'package:mordakte/handgriffe/kurbelrechner.dart';
import 'package:mordakte/handgriffe/kurbelrechner_spiel.dart';
import 'package:mordakte/handgriffe/kerbzettel.dart';
import 'package:mordakte/handgriffe/kerbzettel_spiel.dart';
import 'package:mordakte/handgriffe/stoppuhr.dart';
import 'package:mordakte/handgriffe/stoppuhr_spiel.dart';
import 'package:mordakte/handgriffe/tischdecken.dart';
import 'package:mordakte/handgriffe/tischdecken_spiel.dart';
import 'package:mordakte/handgriffe/zweimonde.dart';
import 'package:mordakte/handgriffe/zweimonde_spiel.dart';
import 'package:mordakte/handgriffe/milchglas.dart';
import 'package:mordakte/handgriffe/milchglas_spiel.dart';
import 'package:mordakte/handgriffe/steckdosen.dart';
import 'package:mordakte/handgriffe/steckdosen_spiel.dart';
import 'package:mordakte/handgriffe/bild/augen.dart';
import 'package:mordakte/handgriffe/tanz.dart';
import 'package:mordakte/handgriffe/tanz_spiel.dart';
import 'package:mordakte/handgriffe/doppellupe.dart';
import 'package:mordakte/handgriffe/doppellupe_spiel.dart';
import 'package:mordakte/handgriffe/bild/doppellupe.dart';
import 'package:mordakte/handgriffe/klebelade.dart';
import 'package:mordakte/handgriffe/klebelade_spiel.dart';
import 'package:mordakte/handgriffe/bild/klebelade.dart';
import 'package:mordakte/handgriffe/zeitraffer.dart';
import 'package:mordakte/handgriffe/zeitraffer_spiel.dart';
import 'package:mordakte/handgriffe/bild/zeitraffer.dart';
import 'package:mordakte/handgriffe/kuerzen.dart';
import 'package:mordakte/handgriffe/kuerzen_spiel.dart';
import 'package:mordakte/handgriffe/magnettafel.dart';
import 'package:mordakte/handgriffe/magnettafel_spiel.dart';
import 'package:mordakte/handgriffe/protokoll.dart';
import 'package:mordakte/handgriffe/protokoll_spiel.dart';
import 'package:mordakte/handgriffe/diktat_spiel.dart';
import 'package:mordakte/handgriffe/dunkelgang.dart';
import 'package:mordakte/handgriffe/dunkelgang_spiel.dart';
import 'package:mordakte/handgriffe/kette.dart';
import 'package:mordakte/handgriffe/kette_spiel.dart';
import 'package:mordakte/handgriffe/knuell.dart';
import 'package:mordakte/handgriffe/knuell_spiel.dart';
import 'package:mordakte/handgriffe/pantomime.dart';
import 'package:mordakte/handgriffe/pantomime_spiel.dart';
import 'package:mordakte/handgriffe/streifen.dart';
import 'package:mordakte/handgriffe/streifen_spiel.dart';
import 'package:mordakte/handgriffe/bilderreihe.dart';
import 'package:mordakte/handgriffe/bilderreihe_spiel.dart';
import 'package:mordakte/handgriffe/waage.dart';
import 'package:mordakte/handgriffe/waage_spiel.dart';
import 'package:mordakte/handgriffe/bild/laufwaage.dart';
import 'package:mordakte/handgriffe/bild/souffleur.dart';
import 'package:mordakte/handgriffe/tasten_spiel.dart';
import 'package:mordakte/handgriffe/bild/tastuhr.dart';
import 'package:mordakte/handgriffe/bild/nachtragen.dart';
import 'package:mordakte/handgriffe/bild/querschnitt.dart';
import 'package:mordakte/handgriffe/bild/verteilen.dart';
import 'package:mordakte/handgriffe/taschenuhr_spiel.dart';
import 'package:mordakte/handgriffe/sicherungen.dart';
import 'package:mordakte/handgriffe/sicherungen_spiel.dart';
import 'package:mordakte/handgriffe/kurve.dart';
import 'package:mordakte/handgriffe/kurve_spiel.dart';
import 'package:mordakte/handgriffe/souffleur.dart';
import 'package:mordakte/handgriffe/souffleur_spiel.dart';
import 'package:mordakte/handgriffe/tragen.dart';
import 'package:mordakte/handgriffe/tragen_spiel.dart';
import 'package:mordakte/handgriffe/nachtragen.dart';
import 'package:mordakte/handgriffe/bild/hausstrom.dart';
import 'package:mordakte/handgriffe/bild/kopfhoerer.dart';
import 'package:mordakte/handgriffe/bild/klappbuch.dart';
import 'package:mordakte/handgriffe/bild/fleckenprobe.dart';
import 'package:mordakte/handgriffe/bild/gegenton.dart';
import 'package:mordakte/handgriffe/bild/anschrauben.dart';
import 'package:mordakte/handgriffe/bild/tischrunde.dart';
import 'package:mordakte/handgriffe/bild/regiebuch.dart';
import 'package:mordakte/handgriffe/bild/treppenhaus.dart';
import 'package:mordakte/handgriffe/bild/ausprobieren.dart';
import 'package:mordakte/handgriffe/bild/doppelsinn.dart';
import 'package:mordakte/handgriffe/doppelsinn.dart';
import 'package:mordakte/handgriffe/doppelsinn_spiel.dart';
import 'package:mordakte/handgriffe/bild/stricken.dart';
import 'package:mordakte/handgriffe/stricken.dart';
import 'package:mordakte/handgriffe/stricken_spiel.dart';
import 'package:mordakte/handgriffe/bild/kerzen.dart';
import 'package:mordakte/handgriffe/kerzen.dart';
import 'package:mordakte/handgriffe/kerzen_spiel.dart';
import 'package:mordakte/handgriffe/bild/nachstellen.dart';
import 'package:mordakte/handgriffe/bild/dirigieren.dart';
import 'package:mordakte/handgriffe/bild/herauslocken.dart';
import 'package:mordakte/handgriffe/bild/schlupfloch.dart';
import 'package:mordakte/handgriffe/bild/zauberwand.dart';
import 'package:mordakte/handgriffe/zauberwand.dart';
import 'package:mordakte/handgriffe/zauberwand_spiel.dart';
import 'package:mordakte/handgriffe/bild/sprechstunde.dart';
import 'package:mordakte/handgriffe/schlupfloch.dart';
import 'package:mordakte/handgriffe/schlupfloch_spiel.dart';
import 'package:mordakte/handgriffe/sprechstunde.dart';
import 'package:mordakte/handgriffe/sprechstunde_spiel.dart';
import 'package:mordakte/handgriffe/herauslocken.dart';
import 'package:mordakte/handgriffe/herauslocken_spiel.dart';
import 'package:mordakte/handgriffe/dirigieren.dart';
import 'package:mordakte/handgriffe/dirigieren_spiel.dart';
import 'package:mordakte/handgriffe/nachstellen.dart';
import 'package:mordakte/handgriffe/nachstellen_spiel.dart';
import 'package:mordakte/handgriffe/bild/zustellen.dart';
import 'package:mordakte/handgriffe/zustellen.dart';
import 'package:mordakte/handgriffe/zustellen_spiel.dart';
import 'package:mordakte/handgriffe/bild/zuzweit.dart';
import 'package:mordakte/handgriffe/bild/papagei.dart';
import 'package:mordakte/handgriffe/bild/planrolle.dart';
import 'package:mordakte/handgriffe/bild/radiobau.dart';
import 'package:mordakte/handgriffe/bild/tastenplan.dart';
import 'package:mordakte/handgriffe/bild/entlasten.dart';
import 'package:mordakte/handgriffe/hausstrom.dart';
import 'package:mordakte/handgriffe/hausstrom_spiel.dart';
import 'package:mordakte/handgriffe/kopfhoerer.dart';
import 'package:mordakte/handgriffe/kopfhoerer_spiel.dart';
import 'package:mordakte/handgriffe/radiobau.dart';
import 'package:mordakte/handgriffe/klappbuch.dart';
import 'package:mordakte/handgriffe/klappbuch_spiel.dart';
import 'package:mordakte/handgriffe/fleckenprobe.dart';
import 'package:mordakte/handgriffe/fleckenprobe_spiel.dart';
import 'package:mordakte/handgriffe/gegenton.dart';
import 'package:mordakte/handgriffe/gegenton_spiel.dart';
import 'package:mordakte/handgriffe/anschrauben.dart';
import 'package:mordakte/handgriffe/tischrunde.dart';
import 'package:mordakte/handgriffe/regiebuch.dart';
import 'package:mordakte/handgriffe/treppenhaus.dart';
import 'package:mordakte/handgriffe/ausprobieren.dart';
import 'package:mordakte/handgriffe/zuzweit.dart';
import 'package:mordakte/handgriffe/zuzweit_spiel.dart';
import 'package:mordakte/handgriffe/ausprobieren_spiel.dart';
import 'package:mordakte/handgriffe/treppenhaus_spiel.dart';
import 'package:mordakte/handgriffe/regiebuch_spiel.dart';
import 'package:mordakte/handgriffe/tischrunde_spiel.dart';
import 'package:mordakte/handgriffe/anschrauben_spiel.dart';
import 'package:mordakte/handgriffe/papagei.dart';
import 'package:mordakte/handgriffe/papagei_spiel.dart';
import 'package:mordakte/handgriffe/planrolle.dart';
import 'package:mordakte/handgriffe/planrolle_spiel.dart';
import 'package:mordakte/handgriffe/radiobau_spiel.dart';
import 'package:mordakte/handgriffe/tastenplan.dart';
import 'package:mordakte/handgriffe/tastenplan_spiel.dart';
import 'package:mordakte/handgriffe/entlasten.dart';
import 'package:mordakte/handgriffe/entlasten_spiel.dart';
import 'package:mordakte/handgriffe/bild/schluesselbund.dart';
import 'package:mordakte/handgriffe/schluesselbund.dart';
import 'package:mordakte/handgriffe/schluesselbund_spiel.dart';
import 'package:mordakte/handgriffe/querschnitt.dart';
import 'package:mordakte/handgriffe/zeichensprache.dart';
import 'package:mordakte/handgriffe/zeichensprache_spiel.dart';
import 'package:mordakte/handgriffe/bild/zeichensprache.dart';
import 'package:mordakte/handgriffe/nachtragen_spiel.dart';
import 'package:mordakte/handgriffe/querschnitt_spiel.dart';
import 'package:mordakte/handgriffe/verteilen.dart';
import 'package:mordakte/handgriffe/verteilen_spiel.dart';
import 'package:mordakte/handgriffe/zwerge.dart';
import 'package:mordakte/handgriffe/zwerge_spiel.dart';
import 'package:mordakte/handgriffe/zustand.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/stil/thema.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef, renderLook;

import '../../test/handgriffe/szenen.dart';
import '../../test/party_widgets/hilfe.dart';
import '../../test/party_widgets/klasse_hilfe.dart';

final _rahmen = GlobalKey(), _umgebung = Platform.environment;
final _pc = _umgebung['GERAET'] == 'pc', _quer = _umgebung['GERAET'] == 'quer';

Future<void> _bild(WidgetTester t, String name) => t.runAsync(() async {
  final b = await (_rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: _pc ? 1.5 : 2);
  final png = await b.toByteData(format: ui.ImageByteFormat.png);
  File('build/bild/wand_$name${_pc ? '_pc' : _quer ? '_quer' : ''}.png')
    ..createSync(recursive: true)
    ..writeAsBytesSync(png!.buffer.asUint8List());
  b.dispose();
});

Future<void> _ruhe(WidgetTester t, [int n = 14]) async {
  for (var i = 0; i < n; i++) {
    await t.pump(const Duration(milliseconds: 40));
  }
}

/// Wo auf dem Schirm die gesuchten Zeichen einer Grabwand liegen.
List<Offset> bilderschriftZiele(WidgetTester t) {
  final zustand = t.state(find.byType(Bilderwand)) as dynamic, spiel = zustand.spiel as BilderschriftSpiel;
  return [for (final z in spiel.zeichen) if (z.gesucht) z.ort.center * (zustand.einheit as double)];
}

List<Map<String, Object?>> _szenen() {
  final datei = _umgebung['DATEI'];
  if (datei == null) return const [reiheSzene, faedenSzene, stempelSzene, zahlenschlossSzene, scheibeSzene, sterneSzene, magnetSzene, blickeSzene, randSzene, geboteSzene, kuhSzene, schraffurSzene];
  final r = (jsonDecode(File(datei).readAsStringSync()) as Map)['raetsel'];
  return [
    for (final e in (r is Map ? r.values : r as List).cast<Map<String, Object?>>())
      if (e['szene'] case final Map szene) {...szene.cast<String, Object?>(), 'id': e['id']} else ?raetselSzene(e['art']! as String, e),
  ];
}

/// Eine Person aus der Karte des Kapitels, `du` ist die Detektei selbst.
({String name, String rolle, LookDef look})? _wer(Object? person) {
  if (person == null) return null;
  final akte = _umgebung['DATEI'] == null ? 'museum_herbst' : (jsonDecode(File(_umgebung['DATEI']!).readAsStringSync()) as Map)['akte'];
  final eigen = File('content/ermittlung/orte/$akte/figuren.json');
  final j = jsonDecode((eigen.existsSync() ? eigen : File('content/party/$akte/figuren.json')).readAsStringSync()) as Map;
  if (person == 'du') return (name: 'Du', rolle: '', look: LookDef.fromJson(renderLook((j['detektiv'] as Map).cast())));
  // Wer nur in diesem Kapitel vorkommt, steht bei ihm unter `neue`.
  final neue = _umgebung['DATEI'] == null ? const [] : (jsonDecode(File(_umgebung['DATEI']!).readAsStringSync()) as Map)['neue'] as List? ?? const [];
  for (final n in neue.cast<Map<String, Object?>>()) {
    if (n['id'] == person) return (name: n['name']! as String, rolle: n['titel'] as String? ?? '', look: LookDef.fromJson((n['look']! as Map).cast()));
  }
  final f = [?j['opfer'], ...j['figuren'] as List].cast<Map<String, Object?>>().where((f) => f['id'] == person).firstOrNull;
  return f == null ? null : (name: f['name']! as String, rolle: f['roleTitle'] as String? ?? '', look: LookDef.fromJson(renderLook(f)));
}

void main() {
  setUpAll(() async {
    await echteSchriften();
    await echteSymbole();
  });
  for (final s in _szenen()) {
    final id = s['id']! as String;
    if (_umgebung['NUR'] case final nur? when !nur.split(',').contains(id)) continue;
    testWidgets(id, (t) async {
      t.view.physicalSize = (_pc ? const Size(1280, 720) : _quer ? const Size(844, 390) : const Size(390, 844)) * 2;
      t.view.devicePixelRatio = 2;
      addTearDown(t.view.reset);
      await t.pumpWidget(RepaintBoundary(
        key: _rahmen,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildMordakteTheme(),
          locale: const Locale('de'),
          localizationsDelegates: L.localizationsDelegates,
          supportedLocales: L.supportedLocales,
          builder: (context, kind) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(double.parse(_umgebung['SCHRIFT'] ?? '1'))),
            child: kind!,
          ),
          home: Scaffold(body: HandgriffSzene(szene: s, daten: s['handgriff'] == 'tathergang' ? klassenDaten((jsonDecode(File(_umgebung['DATEI']!).readAsStringSync()) as Map)['akte'] as String) : null, wer: _wer(s['person']), leute: _wer, onFertig: (_) {}, onZurueck: () {})),
        ),
      ));
      await _ruhe(t);
      await _bild(t, '${id}_1');
      if (s['handgriff'] == 'tathergang') {
        // Mit Tipps stellen, jeden Augenblick zeigen, dann das Ende abspielen.
        await _ruhe(t, 30);
        await _bild(t, '${id}_1');
        if (_umgebung['TASTEN'] == '1') {
          // Nur mit den Pfeilen: von Platz zu Platz, E stellt hin.
          debugDefaultTargetPlatformOverride = TargetPlatform.linux;
          for (final (n, k) in const [LogicalKeyboardKey.arrowDown, LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.keyE, LogicalKeyboardKey.arrowDown, LogicalKeyboardKey.arrowDown, LogicalKeyboardKey.keyE, LogicalKeyboardKey.arrowDown, LogicalKeyboardKey.arrowDown, LogicalKeyboardKey.arrowDown].indexed) {
            await t.sendKeyEvent(k);
            await _ruhe(t, 20);
            await _bild(t, '${id}_t$n');
          }
          debugDefaultTargetPlatformOverride = null;
          await t.pumpWidget(const SizedBox());
          return;
        }
        for (var i = 0; i < 40; i++) {
          await t.tap(find.byKey(const Key('handgriff-tipp')), warnIfMissed: false);
          await _ruhe(t, 2);
        }
        for (var i = 0; i < (s['momente']! as List).length; i++) {
          await t.tap(find.byKey(ValueKey('tatzeit-$i')), warnIfMissed: false);
          await _ruhe(t, 20);
          await _bild(t, '${id}_${i + 2}');
        }
        await t.tap(find.byKey(const Key('tathergang-los')), warnIfMissed: false);
        for (var i = 0; i < 6; i++) {
          await _ruhe(t, 45);
          await _bild(t, '${id}_film$i');
        }
        await _ruhe(t, 300);
        await _bild(t, '${id}_9');
        await t.pumpWidget(const SizedBox());
        return;
      }
      if (s['handgriff'] == 'nahaufnahme') {
        // Erst alles Lose beiseite, dann jeden Fund mit seinem Werkzeug ansehen; zuletzt die Karte dazu.
        Offset platz(Map e, [double dx = 0]) => Offset(16 + (t.view.physicalSize.width / 2 - 32) * ((e['x'] as num) + dx) / 100, 104 + (t.view.physicalSize.height / 2 - 216) * (e['y'] as num) / 100);
        // Was `auf` einem Ding sitzt, zählt in dessen Einheiten (hochkant 57 über die Breite).
        Offset an(Map e, [double dx = 0]) {
          if (e['auf'] == null) return platz(e, dx);
          final t0 = [...?(s['dinge'] as List?)?.cast<Map>()].firstWhere((d) => d['id'] == e['auf']);
          final u = Offset((e['x'] as num).toDouble(), (e['y'] as num).toDouble()) * ((t0['gross'] as num?) ?? 1).toDouble() * t.state<HandgriffZustand>(find.byType(Nahaufnahme)).einheit;
          final w = ((t0['dreh'] as num?) ?? 0) * math.pi / 180;
          return platz(t0) + Offset(u.dx * math.cos(w) - u.dy * math.sin(w), u.dx * math.sin(w) + u.dy * math.cos(w));
        }

        Future<void> nimm(String name) async => find.text(name).evaluate().isEmpty ? null : await t.tap(find.text(name), warnIfMissed: false);
        final dinge = [...?(s['dinge'] as List?)?.cast<Map>()];
        await nimm('Hand');
        for (final (i, d) in dinge.where((d) => d['ueber'] != null).indexed) {
          final f = (s['funde']! as List).cast<Map>().firstWhere((f) => f['id'] == d['ueber']);
          await t.timedDragFrom(an(f), const [Offset(120, -190), Offset(-130, -170), Offset(-120, 190), Offset(110, 200)][i % 4], const Duration(milliseconds: 200));
          await _ruhe(t, 4);
        }
        final maus = await t.createGesture(kind: ui.PointerDeviceKind.mouse);
        await maus.addPointer(location: Offset.zero);
        for (final (i, f) in (s['funde']! as List).cast<Map>().indexed) {
          await nimm(switch (f['sicht']) { 'lupe' => 'Lupe', 'lampe' => 'Lampe', 'uv' => 'UV-Licht', 'pinsel' => 'Pinsel', _ => s['licht'] == 'dunkel' ? 'Lampe' : 'Hand' });
          if (f['sicht'] == 'pinsel') {
            final z = await t.startGesture(an(f, -14));
            for (var k = 0; k < 14; k++) {
              await z.moveTo(an(f, k.isEven ? 12 : -12) + Offset(0, k * 9 - 60));
              await t.pump(const Duration(milliseconds: 20));
            }
            await z.up();
          }
          await maus.moveTo(an(f));
          await _ruhe(t, 3);
          await _bild(t, '${id}_${i + 2}');
          if (i == (s['funde']! as List).length - 1) {
            await t.tapAt(an(f));
            await _ruhe(t, 14);
            await _bild(t, '${id}_${i + 3}');
          }
        }
        return;
      }
      if (s['handgriff'] == 'stille') {
        // Eine halbe Weile je Bild, bis er ganz nah ist, und zwei vom Ende.
        final n = (s['momente']! as List).length, weile = ((s['weile'] as num?) ?? 5.5) * 25;
        for (var i = 0; i < n; i++) {
          await _ruhe(t, (weile * (i == 0 ? 0.4 : 1)).round());
          await _bild(t, '${id}_${i + 2}');
        }
        await _ruhe(t, 100);
        await _bild(t, '${id}_${n + 2}');
        return;
      }
      if (s['handgriff'] == 'befragen') {
        // Den Knopf halten: das Schweigen auf halbem Weg.
        if (find.byKey(const Key('befragen-halten')).evaluate().isNotEmpty) {
          final g = await t.startGesture(t.getCenter(find.byKey(const Key('befragen-halten'))));
          await _ruhe(t, 100);
          await _bild(t, '${id}_2');
          await g.up();
        }
        await _ruhe(t);
      }

      if (s['handgriff'] == 'locken') {
        await t.tap(find.byKey(const Key('handgriff-tipp')), warnIfMissed: false);
        for (var k = 0; k < 14; k++) {
          await t.pump(const Duration(milliseconds: 50));
        }
        await _bild(t, '${id}_2');
        for (var k = 0; k < 6; k++) {
          for (var n = 0; n < 160; n++) {
            await t.pump(const Duration(milliseconds: 50));
          }
          if (find.byKey(const Key('handgriff-tipp')).evaluate().isEmpty) break;
          await t.tap(find.byKey(const Key('handgriff-tipp')), warnIfMissed: false);
        }
        await _ruhe(t, 20);
        await _bild(t, '${id}_3');
      }
      if (s['handgriff'] == 'lampen') {
        for (final (n, bild) in const [(4, 2), (40, 3)]) {
          for (var k = 0; k < n && find.byKey(const Key('handgriff-tipp')).evaluate().isNotEmpty; k++) {
            await t.tap(find.byKey(const Key('handgriff-tipp')), warnIfMissed: false);
            await _ruhe(t, 12);
          }
          await _ruhe(t, 60);
          await _bild(t, '${id}_$bild');
        }
      }
      if (s['handgriff'] == 'klopfen') {
        await _ruhe(t, 420);
        await _bild(t, '${id}_2');
        for (var k = 0; k < 40 && find.byKey(const ValueKey('tafel-A')).evaluate().isNotEmpty; k++) {
          await t.tap(find.byKey(ValueKey('tafel-${'ABCDEFGHIKLMNOPQRSTUVWXYZ'[k % 25]}')), warnIfMissed: false);
          await _ruhe(t, 2);
        }
        await _ruhe(t, 40);
        await _bild(t, '${id}_3');
      }
      if (s['handgriff'] == 'sterne') {
        for (final (n, bild) in const [(5, '2'), (9, '3'), (2, '4'), (4, '5'), (7, '6'), (20, '7')]) {
          for (var k = 0; k < n && find.byKey(const Key('handgriff-tipp')).evaluate().isNotEmpty; k++) {
            await t.tap(find.byKey(const Key('handgriff-tipp')), warnIfMissed: false);
            await _ruhe(t, 4);
          }
          await _ruhe(t, 50);
          await _bild(t, '${id}_$bild');
        }
      }
      if (s['handgriff'] == 'magnet') {
        final f = ((s['funde']! as List).first as Map), feld = t.getRect(find.byKey(const Key('see')));
        final z = await t.startGesture(feld.center);
        await _ruhe(t, 25);
        await _bild(t, '${id}_2');
        for (var k = 0; k < 40; k++) {
          await z.moveTo(Offset(feld.left + 12 + (feld.width - 24) * (f['x']! as num) / 100, feld.top + feld.height * (0.5 + 0.0105 * k)));
          await _ruhe(t, 2);
        }
        await _ruhe(t, 20);
        for (var k = 0; k < 30; k++) {
          await z.moveBy(const Offset(0.5, -5));
          await _ruhe(t, 2);
        }
        await _bild(t, '${id}_3');
        await z.up();
        for (var k = 0; k < 30 && find.byKey(const Key('handgriff-tipp')).evaluate().isNotEmpty; k++) {
          await t.tap(find.byKey(const Key('handgriff-tipp')), warnIfMissed: false);
          await _ruhe(t, 20);
        }
        await _bild(t, '${id}_4');
      }
      if (s['handgriff'] == 'gebote') {
        for (final (n, bild) in const [(0, '2'), (1, '3'), (2, '4'), (1, '5'), (2, '6')]) {
          for (var k = 0; k < n && find.byKey(const Key('handgriff-tipp')).evaluate().isNotEmpty; k++) {
            await _ruhe(t, 40);
            await t.tap(find.byKey(const Key('handgriff-tipp')), warnIfMissed: false);
          }
          await _ruhe(t, n == 0 ? 18 : 12);
          await _bild(t, '${id}_$bild');
        }
      }
      if (s['handgriff'] == 'blicke') {
        final feld = find.byKey(const Key('hochzeitsbild')), rand = s['rand'] == true;
        if (rand) {
          final z = await t.startGesture(t.getCenter(feld));
          await z.moveBy(Offset(0, t.getSize(feld).height * 0.17));
          await _ruhe(t, 6);
          await _bild(t, '${id}_2');
          await z.up();
        }
        for (final (n, bild) in rand ? const [(1, '3'), (1, '4')] : const [(1, '2'), (4, '3'), (9, '4'), (1, '5'), (1, '6')]) {
          for (var k = 0; k < n && find.byKey(const Key('handgriff-tipp')).evaluate().isNotEmpty; k++) {
            if (!rand && find.byWidgetPredicate((w) => w is Text && (w.data ?? '').startsWith('9 ')).evaluate().isNotEmpty && n == 9) break;
            await t.tap(find.byKey(const Key('handgriff-tipp')), warnIfMissed: false);
            await _ruhe(t, 12);
          }
          await _ruhe(t, rand ? 66 : 20);
          await _bild(t, '${id}_$bild');
        }
      }
      if (s['handgriff'] == 'schraffur') {
        // In Zacken von oben nach unten.
        final r = t.getRect(find.byKey(const Key('schraffur-flaeche')));
        final z = await t.startGesture(Offset(r.left + r.width * 0.12, r.top + r.height * 0.2));
        for (var i = 0; i < 70 && find.text('Tipp').evaluate().isNotEmpty; i++) {
          await z.moveTo(Offset(r.left + r.width * (i.isEven ? 0.9 : 0.1), r.top + r.height * (0.16 + 0.009 * i)));
          await t.pump(const Duration(milliseconds: 30));
          if (i == 24) await _bild(t, '${id}_2');
        }
        await z.up();
        await _ruhe(t, 30);
        await _bild(t, '${id}_3');
        await t.tap(find.byKey(const Key('handgriff-tipp')), warnIfMissed: false);
        await _ruhe(t, 12);
        await _bild(t, '${id}_4');
      }
      if (s['handgriff'] == 'wunderkerzen') {
        final tipp = find.byKey(const Key('handgriff-tipp')), n = (s['paare']! as List).length;
        await t.tap(tipp);
        await _ruhe(t, 34);
        await _bild(t, '${id}_2');
        await _ruhe(t, 50);
        for (var i = 1; i < n; i++) {
          await t.tap(tipp, warnIfMissed: false);
          await _ruhe(t, i == n ~/ 2 ? 16 : 75);
          if (i == n ~/ 2) {
            await _bild(t, '${id}_3');
            await _ruhe(t, 60);
          }
        }
        await _ruhe(t, 70);
        await _bild(t, '${id}_4');
        await t.pumpWidget(const SizedBox());
        return;
      }
      if (s['handgriff'] == 'tanz') {
        final zustand = t.state(find.byType(Tanz)) as dynamic, spiel = zustand.spiel as TanzSpiel, u = zustand.einheit as double;
        var n = 1, bei = -1;
        await _ruhe(t, 30);
        for (var i = 0; i < 6000 && !spiel.fertig; i++) {
          await t.pump(const Duration(milliseconds: 20));
          final marke = spiel.stand * 1000 + spiel.phase.index * 100 + spiel.uhr.floor() ~/ 3;
          if (marke != bei && spiel.uhr % 1 > 0.6) {
            bei = marke;
            await _bild(t, '${id}_${'${n++}'.padLeft(2, '0')}');
          }
          final ziel = spiel.ziel;
          if (ziel == null || spiel.uhr < ziel + 0.05) continue;
          final g = await t.startGesture((zustand.weg as Tanzweg).ziel(ziel) * u);
          await _ruhe(t, spiel.jetzt == Tanzschritt.verbeugung ? 10 : 1);
          if (spiel.jetzt == Tanzschritt.verbeugung) {
            await _bild(t, '${id}_${'${n++}'.padLeft(2, '0')}');
            await _ruhe(t, 20);
          }
          await g.up();
        }
        await _bild(t, '${id}_zz');
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 9));
        return;
      }
      if (s['handgriff'] == 'statuen') {
        final zustand = t.state(find.byType(Statuen)) as dynamic, spiel = zustand.spiel as StatuenSpiel, u = zustand.einheit as double, fuesse = zustand.fuesse as List<Offset>, hoch = 14 * (zustand.g as double);
        var n = 1;
        Future<void> bild() => _bild(t, '${id}_${'${n++}'.padLeft(2, '0')}');
        await _ruhe(t, 30);
        await bild();
        final maus = await t.createGesture(kind: PointerDeviceKind.mouse);
        await maus.addPointer(location: Offset.zero);
        for (final (k, i) in spiel.karten.indexed) {
          // Die Laterne steht zwei Plätze daneben, bis er sich verrät.
          final daneben = fuesse[i] + Offset(((i % 4) < 2 ? 1.5 : -1.5) * (zustand.abstand as double), -hoch);
          await maus.moveTo(daneben * u);
          for (var x = 0; x < 900 && (spiel.regung[i] ?? 0) < 0.4 * spiel.statuen[i].art.dauer; x++) {
            await t.pump(const Duration(milliseconds: 20));
          }
          await bild();
          for (var x = 0; x < 12; x++) {
            await t.pump(const Duration(milliseconds: 20));
          }
          await bild();
          await maus.moveTo((fuesse[i] - Offset(0, hoch)) * u);
          await t.pump(const Duration(milliseconds: 60));
          if (k == 0) {
            // Einmal der Falsche.
            spiel
              ..waehleFigur(spiel.statuen.indexWhere((x) => !x.zappelt))
              ..waehleKarte(k);
            for (var x = 0; x < 50; x++) {
              await t.pump(const Duration(milliseconds: 20));
            }
            await maus.moveTo((fuesse[spiel.hebt!] - Offset(0, hoch)) * u);
            await t.pump(const Duration(milliseconds: 60));
            await bild();
          }
          spiel.waehleFigur(i);
          await t.pump(const Duration(milliseconds: 60));
          if (k == 1) await bild();
          spiel.waehleKarte(k);
          for (var x = 0; x < 45; x++) {
            await t.pump(const Duration(milliseconds: 20));
          }
          await bild();
        }
        await _ruhe(t, 60);
        await bild();
        await maus.removePointer();
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 9));
        return;
      }
      if (s['handgriff'] == 'schwimmprobe') {
        final zustand = t.state(find.byType(SchwimmprobeSzene)) as dynamic, spiel = zustand.spiel as SchwimmprobeSpiel, u = zustand.einheit as double;
        var n = 1;
        Future<void> bild() => _bild(t, '${id}_${'${n++}'.padLeft(2, '0')}');
        Future<void> warte(int x) async {
          for (var k = 0; k < x; k++) {
            await t.pump(const Duration(milliseconds: 20));
          }
        }

        await _ruhe(t, 40);
        await bild();
        // Bei der ersten Puppe geht erst einiges schief.
        for (final k in const [<int>{}, {0, 2, 4}, {2, 3, 4, 5}]) {
          for (final i in {...spiel.korken}) {
            spiel.stecke(i);
          }
          k.forEach(spiel.stecke);
          await warte(4);
          await t.tapAt((zustand.kurbel as Offset) * u);
          await warte(82);
          if (k.isEmpty) await bild();
          await warte(420);
          await bild();
          await t.tapAt((zustand.kurbel as Offset) * u);
          await warte(60);
        }
        while (!spiel.geschafft) {
          for (final i in {...spiel.korken}) {
            spiel.stecke(i);
          }
          SchwimmprobeSpiel.loesungen(spiel.puppe).reduce((a, b) => b.length < a.length ? b : a).forEach(spiel.stecke);
          await warte(20);
          await bild();
          await t.tapAt((zustand.kurbel as Offset) * u);
          for (var k = 0; k < 900 && spiel.lage != Schwimmlage.gut; k++) {
            await t.pump(const Duration(milliseconds: 20));
          }
          await warte(40);
          await bild();
          await warte(260);
        }
        await bild();
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 9));
        return;
      }
      if (s['handgriff'] == 'spiegellicht') {
        final zustand = t.state(find.byType(Spiegellicht)) as dynamic, spiel = zustand.spiel as SpiegellichtSpiel;
        var n = 1;
        Future<void> bild() => _bild(t, '${id}_${'${n++}'.padLeft(2, '0')}');
        Future<void> warte(int x) async {
          for (var k = 0; k < x; k++) {
            await t.pump(const Duration(milliseconds: 20));
          }
        }

        await _ruhe(t, 40);
        await bild();
        for (final w in [...spiel.wand.where((w) => !w.ziel), spiel.ziel]) {
          final l = spiel.loese(w.id)!;
          // Vor dem letzten Dreh sieht man, wohin das Licht sonst fällt.
          for (final (k, e) in l.entries.indexed) {
            if (k == l.length - 1) await warte(20);
            spiel.stelle(e.key, e.value);
          }
          await warte(70);
          await bild();
          if (!w.ziel) {
            await warte(190);
            if (w == spiel.wand.first) await bild();
          }
        }
        await warte(70);
        await bild();
        await warte(110);
        await bild();
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 9));
        return;
      }
      if (s['handgriff'] == 'zuruf') {
        final zustand = t.state(find.byType(ZurufSzene)) as dynamic, spiel = zustand.spiel as ZurufSpiel, u = zustand.einheit as double;
        var n = 1;
        Future<void> bild() => _bild(t, '${id}_${'${n++}'.padLeft(2, '0')}');
        await _ruhe(t, 40);
        await bild();
        // Erst ein falsches Wort, beim zweiten Mal in den Wind, dann das richtige.
        Future<void> ruf(int i, {required bool wind}) async {
          final g = await t.startGesture((zustand.zettel as List<Rect>)[i].center * u);
          for (var k = 0; k < 900 && (spiel.luft < 0.95 || spiel.stuermt != wind); k++) {
            await t.pump(const Duration(milliseconds: 20));
          }
          await bild();
          await g.up();
          for (final x in const [30, 25, 20]) {
            for (var k = 0; k < x; k++) {
              await t.pump(const Duration(milliseconds: 20));
            }
            await bild();
          }
          for (var k = 0; k < 90; k++) {
            await t.pump(const Duration(milliseconds: 20));
          }
          await bild();
          spiel.weiter();
          await _ruhe(t, 6);
        }

        for (var r = 0; r < spiel.rufe.length; r++) {
          final worte = spiel.ruf.worte, richtig = worte.indexWhere((w) => w.richtig);
          if (r < 2) await ruf(worte.indexWhere((w) => !w.richtig), wind: r == 1);
          await ruf(richtig, wind: false);
        }
        await _ruhe(t, 30);
        await bild();
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 9));
        return;
      }
      if (s['handgriff'] == 'takt') {
        await _ruhe(t, 36);
        await _bild(t, '${id}_1');
        for (var i = 0; i < 6; i++) {
          await t.tap(find.byKey(const Key('handgriff-tipp')), warnIfMissed: false);
          await _ruhe(t, 25);
          if (i == 3 || i == 5) await _bild(t, '${id}_${i == 3 ? 2 : 3}');
        }
        await _ruhe(t, 60);
        await _bild(t, '${id}_4');
        await t.pumpWidget(const SizedBox());
        return;
      }
      if (s['handgriff'] == 'vermittlung') {
        for (var i = 0; i < 24 && find.byKey(const Key('handgriff-tipp')).evaluate().isNotEmpty; i++) {
          await t.tap(find.byKey(const Key('handgriff-tipp')), warnIfMissed: false);
          await _ruhe(t, 30);
          if (i == 0 || i == 3 || i == 8) await _bild(t, '${id}_${i + 2}');
          await _ruhe(t, 40);
        }
        await _bild(t, '${id}_30');
        await t.pumpWidget(const SizedBox());
        return;
      }
      if (s['handgriff'] == 'waehlscheibe') {
        for (var i = 0; i < 8 && find.byKey(const Key('handgriff-tipp')).evaluate().isNotEmpty; i++) {
          await t.tap(find.byKey(const Key('handgriff-tipp')), warnIfMissed: false);
          await _ruhe(t, 12);
          if (i == 1) await _bild(t, '${id}_2');
          await _ruhe(t, 70);
        }
        await _ruhe(t, 30);
        await _bild(t, '${id}_3');
        await t.pumpWidget(const SizedBox());
        return;
      }
      if (s['handgriff'] == 'chemie') {
        final zustand = t.state(find.byType(Chemie)) as dynamic, spiel = zustand.spiel as ChemieSpiel, plan = zustand.plan as Laborplan, u = zustand.einheit as double;
        var n = 2;
        for (var i = 0; i < 300 && !spiel.geschafft; i++) {
          final vorher = spiel.stand;
          if (i % 9 == 0) await t.tapAt(plan.weg(plan.ruhe(spiel.jetzt!.was.ding)) * u);
          if (spiel.jetzt!.was == Probe.zaehlen) await t.tapAt(plan.weg(plan.ruhe(Labording.glas)) * u);
          await _ruhe(t, 14);
          if (spiel.stand != vorher || i % 5 == 2) await _bild(t, '${id}_${n++}');
        }
        expect(spiel.geschafft, isTrue);
        for (var i = 0; i < 4; i++) {
          await _ruhe(t, 22);
          await _bild(t, '${id}_${n++}');
        }
        await t.pumpWidget(const SizedBox());
        return;
      }
      if (s['handgriff'] == 'maschine' || s['handgriff'] == 'handwerk') {
        final zustand = t.state(find.byType(Maschine)) as dynamic, spiel = zustand.spiel as MaschinenSpiel, bild = zustand.bild as Maschinenbild, u = zustand.einheit as double;
        var n = 2;
        for (var i = 0; i < 300 && !spiel.geschafft; i++) {
          final j = spiel.jetzt!, vorher = spiel.stand;
          if (j.art == Bedienung.warten || j.art == Bedienung.halten && spiel.zahl < j.bei - 3) {
            await _ruhe(t, 5);
            if (i % 6 == 0) await _bild(t, '${id}_${n++}');
            continue;
          }
          final teil = j.teile.firstWhere((x) => !spiel.erledigt.contains(x));
          if (j.art == Bedienung.wischen) {
            final f = bild.teile[teil]!.flecken, g = await t.startGesture((bild.ecke + f.first * bild.m) * u);
            for (var k = 1; k < f.length && spiel.stand == vorher; k++) {
              await g.moveTo((bild.ecke + f[k] * bild.m) * u);
              await _ruhe(t, 1);
              if (k == f.length ~/ 4) {
                await _ruhe(t, 8);
                await _bild(t, '${id}_${n++}');
              }
            }
            await g.up();
            await _ruhe(t, 6);
            continue;
          }
          if (j.art == Bedienung.tragen && i % 3 == 0) {
            final a = bild.ort(teil, 0) * u, b = bild.ort(teil, 1) * u, g = await t.startGesture(a);
            for (var k = 1; k <= 20; k++) {
              await g.moveTo(Offset.lerp(a, b, k / 20)!);
              await _ruhe(t, 2);
              if (k == 11) await _bild(t, '${id}_${n++}');
            }
            await g.up();
            await _ruhe(t, 6);
            continue;
          }
          if (j.art == Bedienung.druecken) {
            final g = await t.startGesture(bild.ort(teil, 0) * u);
            await _ruhe(t, (j.sek * 12).round());
            await _bild(t, '${id}_${n++}');
            await _ruhe(t, (j.sek * 14).round());
            await g.up();
            await _ruhe(t, 6);
            continue;
          }
          await t.tapAt(bild.ort(teil, spiel.wert(teil)) * u + (j.art == Bedienung.kurbeln ? const Offset(20, 0) : Offset.zero));
          await _ruhe(t, j.art == Bedienung.laeuten ? 14 : 6);
          if (spiel.stand != vorher || j.mal > 5 && spiel.runden == 5) await _bild(t, '${id}_${n++}');
        }
        expect(spiel.geschafft, isTrue);
        await _ruhe(t, 50);
        await _bild(t, '${id}_${n++}');
        await t.pumpWidget(const SizedBox());
        return;
      }
      if (s['handgriff'] == 'kochen') {
        final zustand = t.state(find.byType(Kochen)) as dynamic, spiel = zustand.spiel as KochSpiel, plan = zustand.plan as Kochplan, u = zustand.einheit as double;
        var n = 2;
        Future<void> bild() => _bild(t, '${id}_${n++}');
        for (var i = 0; i < 400 && !spiel.geschafft; i++) {
          final vorher = spiel.stufe;
          if (spiel.offen > 0) {
            await t.tapAt((spiel.knetet ? plan.topf + Offset(8 * math.cos(i * 2.0), 5 * math.sin(i * 2.0)) * plan.m : plan.topf) * u);
            await _ruhe(t, 7);
            if ((spiel.glatt - 0.45).abs() < 0.2 && spiel.gesamt > 3) await bild();
            continue;
          }
          final s = spiel.dran.first;
          if (s.tat == Kochtat.deckel && s.menge >= 1) {
            await _ruhe(t, 10);
            if (spiel.bedeckt > 1 && spiel.bedeckt < 1.7) await bild();
            continue;
          }
          await t.tapAt(plan.platz(spiel.dinge.indexOf(s)) * u);
          await _ruhe(t, 11);
          if (s.tat != Kochtat.schneiden && s.tat != Kochtat.formen) await bild();
          await _ruhe(t, 14);
          if (s.tat == Kochtat.schneiden) {
            var gezeigt = false;
            for (var k = 0; k < 90 && s.schnitte < s.alleSchnitte; k++) {
              await t.tapAt(plan.topf * u);
              await _ruhe(t, 5);
              if (s.schnitte == 6 && !gezeigt) {
                gezeigt = true;
                await bild();
              }
            }
            await _ruhe(t, 13);
            await bild();
            await _ruhe(t, 24);
          }
          if (s.tat == Kochtat.formen) {
            for (var k = 0; k < s.anzahl; k++) {
              await t.tapAt(plan.fladen(k) * u);
              await _ruhe(t, 4);
              if (k == 4) await bild();
            }
            await _ruhe(t, 12);
          }
          if (spiel.stufe == vorher && i > 390) break;
        }
        expect(spiel.geschafft, isTrue);
        await _ruhe(t, 30);
        await bild();
        await t.pumpWidget(const SizedBox());
        return;
      }
      if (s['handgriff'] == 'taschenuhr') {
        final zustand = t.state(find.byType(UhrOeffnen)) as dynamic, spiel = zustand.spiel as TaschenuhrSpiel, plan = zustand.plan as Uhrplan, u = zustand.einheit as double;
        await t.tapAt(plan.krone * u);
        await _ruhe(t, 2);
        await t.tapAt(plan.uhr * u);
        await _ruhe(t, 3);
        await _bild(t, '${id}_2');
        await t.tapAt(plan.krone * u);
        await _ruhe(t, 2);
        await t.tapAt(plan.kerbe * u);
        await _ruhe(t, 2);
        await t.tapAt(plan.kerbe * u);
        await _ruhe(t, 3);
        await _bild(t, '${id}_3');
        await t.tapAt(plan.kerbe * u);
        await _ruhe(t, 20);
        for (var i = 0; i < 5; i++) {
          await t.tapAt(plan.sperrrad * u);
          await _ruhe(t, 3);
        }
        await t.tap(find.byIcon(Icons.lightbulb_outline_rounded).first);
        await _ruhe(t, 3);
        await _bild(t, '${id}_4');
        for (var i = 0; i < 9; i++) {
          await t.tapAt(plan.sperrrad * u);
          await _ruhe(t, 3);
        }
        for (var i = 0; i < 3; i++) {
          for (var k = 0; k < 3; k++) {
            await t.tapAt(plan.schraube(i) * u);
            await _ruhe(t, 2);
            if (i == 2 && k == 1) await _bild(t, '${id}_5');
          }
        }
        await _ruhe(t, 12);
        final g = await t.startGesture(plan.uhr * u);
        await g.moveBy(const Offset(20, 30));
        await g.moveTo((Offset.lerp(plan.uhr, plan.werkplatz, 0.5)!) * u);
        await _ruhe(t, 3);
        await _bild(t, '${id}_6');
        await g.moveTo(plan.werkplatz * u);
        await g.up();
        await _ruhe(t, 40);
        expect(spiel.fertig, isTrue);
        await _bild(t, '${id}_7');
        await t.pumpWidget(const SizedBox());
        return;
      }
      if (s['handgriff'] == 'streifen') {
        final zustand = t.state(find.byType(StreifenFuegen)) as dynamic, spiel = zustand.spiel as StreifenSpiel, plan = zustand.plan as Streifenplan, u = zustand.einheit as double;
        await _ruhe(t, 8);
        await _bild(t, '${id}_1');
        for (final i in [...spiel.verkehrt]) {
          await t.tapAt(plan.orte(spiel.gruppen)[i]! * u);
          await _ruhe(t, 10);
        }
        final n = spiel.zeilen.length;
        for (var i = 1; i < n; i++) {
          // Der nächste kommt unter das, was schon hängt.
          final von = plan.orte(spiel.gruppen)[i]!, ziel = plan.orte(spiel.gruppen)[i - 1]! + Offset(0, plan.hoehen[i - 1] / 2 + 1.4);
          if (spiel.gruppen.any((g) => g.contains(i) && g.contains(i - 1))) continue;
          final g = await t.startGesture(von * u);
          final weit = von.dy < ziel.dy ? 0.0 : plan.hoehen[i] / 2;
          for (var k = 1; k <= 24; k++) {
            await g.moveTo((Offset.lerp(von, ziel + Offset(0, weit), k / 24)! + const Offset(2, 0)) * u);
            await _ruhe(t, 1);
            if (i == 2 && k == 15) await _bild(t, '${id}_2');
          }
          await g.up();
          await _ruhe(t, 12);
          if (i == 1) await _bild(t, '${id}_3');
        }
        await _ruhe(t, 40);
        await _bild(t, '${id}_4');
        await t.pumpWidget(const SizedBox());
        return;
      }
      if (s['handgriff'] == 'faust') {
        final zustand = t.state(find.byType(FaustSzene)) as dynamic, spiel = zustand.spiel as FaustSpiel, plan = zustand.plan as Faustplan, u = zustand.einheit as double;
        await _ruhe(t, 10);
        await _bild(t, '${id}_0');
        Future<void> gib(int i, String name) async {
          final g = await t.startGesture(plan.platz(i) * u);
          await _ruhe(t, 2);
          await g.moveTo((plan.platz(i) + (zustand.faustOrt as Offset)) / 2 * u);
          await _ruhe(t, 3);
          if (i == 0) await _bild(t, '${name}_traegt');
          await g.moveTo((zustand.faustOrt as Offset) * u);
          await _ruhe(t, 4);
          final von = zustand.faustOrt as Offset, ende = zustand.endeOrt as Offset, r = plan.richtung;
          await g.moveTo((von + r * 3) * u);
          await _ruhe(t, 6);
          for (var k = 0; k < 40 && spiel.phase == Faustphase.halten; k++) {
            await g.moveTo((von + (von + r * (plan.schlaff + plan.weg * 0.62) - ende)) * u);
            await _ruhe(t, 1);
            if (k == 9) await _bild(t, '${name}_zieht');
          }
          await _ruhe(t, 5);
          await _bild(t, '${name}_sagt');
          if (spiel.phase == Faustphase.kampf) {
            for (var k = 0; k < 900 && spiel.phase == Faustphase.kampf; k++) {
              final zug = (0.62 - spiel.lage * 0.9).clamp(0.05, 1.1);
              await g.moveTo((von + (von + r * (plan.schlaff + plan.weg * zug) - ende)) * u);
              await _ruhe(t, 1);
              if (k == 20 || k == 70 || k == 130) await _bild(t, '${name}_kampf$k');
            }
          }
          await g.up();
          await _ruhe(t, 36);
        }

        for (var i = 0; i < spiel.dinge.length; i++) {
          await gib(i, '${id}_${i + 1}');
        }
        await _bild(t, '${id}_alle');
        await gib(0, '${id}_falsch');
        await _bild(t, '${id}_gestrichen');
        await gib(spiel.dinge.indexWhere((d) => d.id == spiel.loesung), '${id}_richtig');
        await _bild(t, '${id}_ende');
        await t.pumpWidget(const SizedBox());
        return;
      }
      if (s['handgriff'] == 'dunkelgang') {
        final zustand = t.state(find.byType(Dunkelgang)) as dynamic, spiel = zustand.spiel as DunkelgangSpiel, u = zustand.einheit as double, g = zustand.flaeche as Size;
        Offset am(double x, double y) => Offset(g.width * x, g.height * y) * u;
        Gangblick blick() => zustand.blick as Gangblick;
        Future<void> tritt() async {
          await t.tapAt(am(spiel.links ? 0.35 : 0.65, 0.7));
          await _ruhe(t, 2);
        }

        Future<void> zieh(Offset a, Offset b, {int n = 20, bool halten = false, String? halb}) async {
          final f = await t.startGesture(a);
          for (var i = 1; i <= n; i++) {
            await f.moveTo(Offset.lerp(a, b, i / n)!);
            await t.pump(const Duration(milliseconds: 40));
            if (halb != null && i == n * 6 ~/ 10) await _bild(t, '${id}_$halb');
          }
          await f.up();
        }

        await _bild(t, '${id}_00');
        for (var i = 0; i < 6; i++) {
          await tritt();
          if (i == 2) await _bild(t, '${id}_01');
          await _ruhe(t, 9);
        }
        await _ruhe(t, 10);
        await _bild(t, '${id}_02');
        await zieh(am(0.6, 0.7), am(0.6, 0.7) - Offset(0, 0.9 * g.shortestSide * u), halb: '03');
        await t.pump(const Duration(milliseconds: 50));
        await _ruhe(t, 5);
        await _bild(t, '${id}_04');
        for (var k = 0; k < 200 && spiel.kipp == 0; k++) {
          await t.pump(const Duration(milliseconds: 50));
          if (spiel.stueck == Gangstueck.stoss && spiel.t > 0.78 && spiel.t < 0.81) await _bild(t, '${id}_05');
        }
        await _ruhe(t, 3);
        await _bild(t, '${id}_06');
        await t.tapAt(am(0.7, 0.7));
        await _ruhe(t, 26);
        await _bild(t, '${id}_07');
        await zieh(am(0.8, 0.5), am(0.8, 0.5) - Offset(g.shortestSide * u * 0.95, 0), halb: '08');
        await _ruhe(t, 16);
        await _bild(t, '${id}_09');
        for (var i = 0; i < 4; i++) {
          await tritt();
          await _ruhe(t, 9);
          if (i == 1) await _bild(t, '${id}_10');
        }
        await _ruhe(t, 24);
        await _bild(t, '${id}_11');
        for (var i = 0; i < 3; i++) {
          await zieh(am(0.6, 0.6), am(0.6, 0.6) - Offset(g.shortestSide * u * 0.5, 0), halb: '12$i');
          await _ruhe(t, 3);
        }
        await _ruhe(t, 18);
        await _bild(t, '${id}_13');
        Offset hand(Offset o) => blick().ort(o.dx, o.dy, Gangmaler.anrichte + 0.1) * u;
        await zieh(hand(spiel.hand), hand(DunkelgangSpiel.dinge[1]), n: 12);
        await _ruhe(t, 2);
        await _bild(t, '${id}_14');
        await zieh(hand(spiel.hand), hand(DunkelgangSpiel.leuchter), n: 12);
        await t.pump(const Duration(milliseconds: 50));
        await t.pump(const Duration(milliseconds: 50));
        await _bild(t, '${id}_15');
        await _ruhe(t, 60);
        await _bild(t, '${id}_16');
        await zieh(am(0.5, 0.5), am(0.5, 0.5) + Offset(0, g.shortestSide * u * 0.5), halb: '17');
        await _ruhe(t, 20);
        for (var i = 0; i < 6; i++) {
          await tritt();
          if (i == 2) await _bild(t, '${id}_18');
          await _ruhe(t, 2);
        }
        await _ruhe(t, 30);
        await _bild(t, '${id}_19');
        final b = Gangmaler.brotOrt(blick());
        await zieh((b + spiel.hand * g.shortestSide) * u, b * u);
        await _ruhe(t, 24);
        await _bild(t, '${id}_20');
        final f = await t.startGesture(am(0.5, 0.6));
        for (var k = 0; k < 80 && !spiel.geschafft; k++) {
          await t.pump(const Duration(milliseconds: 50));
          if (k == 24) await _bild(t, '${id}_21');
        }
        await f.up();
        await _ruhe(t, 45);
        await _bild(t, '${id}_22');
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 9));
        return;
      }
      if (s['handgriff'] == 'faehrte') {
        final zustand = t.state(find.byType(Faehrte)) as dynamic, spiel = zustand.spiel as FaehrteSpiel, plan = zustand.plan as Hofplan, u = zustand.einheit as double;
        await _ruhe(t, 8);
        await _bild(t, '${id}_00');
        final maus = await t.startGesture(plan.zu(spiel.licht) * u);
        for (final (i, spur) in spiel.spuren.indexed) {
          for (final (k, a) in spur.drucke.indexed) {
            await maus.moveTo((plan.zu(a.ort) + const Offset(0, 4)) * u);
            await _ruhe(t, 4);
            if (i == 0 && k == spur.drucke.length * 2 ~/ 3) await _bild(t, '${id}_01');
          }
          await _ruhe(t, 12);
        }
        await _bild(t, '${id}_02');
        await maus.up();
        for (final (i, spur) in spiel.spuren.indexed) {
          if (!spur.muss) continue;
          final d = spur.drucke, m = d.length ~/ 5, k = m + (d[m].links ? 0 : 1);
          await t.tapAt(plan.zu(d[k].ort) * u);
          await _ruhe(t, 14);
          if (i == 0) await _bild(t, '${id}_03');
          await t.tapAt(plan.zu(d[k].ort) * u);
          await _ruhe(t, 6);
        }
        if (spiel.phase == Faehrtenphase.suche) {
          final such = await t.startGesture(plan.zu(spiel.zellen.first) * u);
          for (final (i, o) in spiel.zellen.indexed) {
            await such.moveTo((plan.zu(o) + const Offset(0, 4)) * u);
            await _ruhe(t, 4);
            if (i == spiel.zellen.length ~/ 2) await _bild(t, '${id}_04');
          }
          await such.up();
          await _ruhe(t, 6);
        }
        if (spiel.phase == Faehrtenphase.folge) {
          final schild = await t.startGesture((zustand.schildplatz(0) as Offset) * u);
          await schild.moveBy(const Offset(12, 0));
          await schild.moveTo(plan.zu(spiel.spuren[0].drucke[3].ort) * u);
          await _ruhe(t, 12);
          await _bild(t, '${id}_05');
          await schild.up();
          await _ruhe(t, 6);
        }
        if (spiel.phase == Faehrtenphase.wo) {
          await _ruhe(t, 20);
          await _bild(t, '${id}_06');
          await t.tapAt(plan.zu(FaehrteSpiel.tueren[spiel.wo]!) * u);
        }
        for (var i = 0; i < 12; i++) {
          await _ruhe(t, 10);
          if (spiel.laufspur == spiel.laeufe.length - 1 && spiel.schritte > 7) break;
        }
        await _bild(t, '${id}_07');
        for (var i = 0; i < 40 && !spiel.fertig; i++) {
          await _ruhe(t, 20);
        }
        await _bild(t, '${id}_08');
        expect(spiel.geschafft, isTrue);
        return;
      }
      if (s['handgriff'] == 'landkarte') {
        final zustand = t.state(find.byType(Landkarte)) as dynamic, spiel = zustand.spiel as LandkarteSpiel, plan = zustand.plan as Kartenplan, u = zustand.einheit as double;
        await _ruhe(t, 8);
        await _bild(t, '${id}_00');
        var n = 1;
        for (final (i, z) in spiel.zeichen.indexed) {
          if (z.fehlt) continue;
          for (final (j, o) in (z.weg.isEmpty ? z.orte : [z.weg.first]).indexed) {
            final g = await t.startGesture(plan.schilder[i].center * u);
            await _ruhe(t, 2);
            await g.moveTo(plan.zu(o) * u);
            await _ruhe(t, 6);
            if (j == 0) await _bild(t, '${id}_0${n++}');
            await g.up();
            await _ruhe(t, 6);
          }
          if (z.weg.isEmpty) continue;
          final g = await t.startGesture(plan.zu(z.weg.first) * u);
          for (var s = 0.0; spiel.unterwegs != null; s += 3) {
            await g.moveTo(plan.zu(z.bei(s)) * u);
            await _ruhe(t, 5);
          }
          await g.up();
          await _ruhe(t, 6);
        }
        await _ruhe(t, 60);
        final g = await t.startGesture(plan.schilder[spiel.zeichen.indexOf(spiel.uebrig)].center * u);
        await g.moveTo(plan.zu(const Offset(26, 1)) * u);
        await g.up();
        await _ruhe(t, 50);
        await _bild(t, '${id}_07');
        final oben = zustand.fetzenort as Offset, h = await t.startGesture(plan.zu(oben + const Offset(0, 2)) * u);
        for (var i = 1; i < 14; i++) {
          await h.moveTo(plan.zu(oben + Offset(0, 2.0 + i)) * u);
          await _ruhe(t, 2);
        }
        await h.up();
        await _ruhe(t, 40);
        await _bild(t, '${id}_08');
        expect(spiel.geschafft, isTrue);
        return;
      }
      if (s['handgriff'] == 'scherenschnitt') {
        final zustand = t.state(find.byType(Scherenschnitt)) as dynamic, spiel = zustand.spiel as ScherenSpiel, plan = zustand.plan as Scherenplan, u = zustand.einheit as double;
        await _ruhe(t, 8);
        await _bild(t, '${id}_00');
        for (var i = 0; i < spiel.namen.length; i++) {
          await t.tapAt(plan.sitz[i] * u);
          await _ruhe(t, 12);
          if (i == 4) await _bild(t, '${id}_01');
        }
        await _ruhe(t, 200);
        await _bild(t, '${id}_02');
        final n = spiel.umriss.length;
        for (var teil = 0; teil < 3 && !spiel.geschafft; teil++) {
          final g = await t.startGesture(plan.zu(spiel.schere) * u);
          final bis = n * (teil + 1) ~/ 3;
          for (var i = (spiel.weg / ScherenSpiel.je).floor(); i <= bis + 6 && !spiel.geschafft; i += 4) {
            await g.moveTo(plan.zu(spiel.umriss[i % n] + Offset(1.4 * math.sin(i * 0.21), 1.4 * math.cos(i * 0.3))) * u);
            await _ruhe(t, 4);
          }
          if (teil < 2) await _bild(t, '${id}_0${3 + teil}');
          await g.up();
          await _ruhe(t, 4);
        }
        await _ruhe(t, 14);
        await _bild(t, '${id}_05');
        await _ruhe(t, 90);
        await _bild(t, '${id}_06');
        expect(spiel.geschafft, isTrue);
        return;
      }
      if (s['handgriff'] == 'kurbelrechner') {
        final zustand = t.state(find.byType(Kurbelrechner)) as dynamic, spiel = zustand.spiel as RechenSpiel, plan = zustand.plan as Rechenplan, u = zustand.einheit as double;
        await _ruhe(t, 8);
        await _bild(t, '${id}_00');
        var n = 0;
        // Erst eine, die stimmt, dann die mit dem Fehler.
        Future<void> rechne(int i) async {
          if (spiel.liegt != i) await t.tapAt(plan.zettel[i].center * u);
          await _ruhe(t, 12);
          for (final schritt in spiel.zettel[i].schritte) {
            spiel.stelleAlle(schritt.setz);
            await _ruhe(t, 12);
            for (var st = RechenSpiel.schlittenMax; st >= 0; st--) {
              for (var j = 0; j < schritt.mal.abs() ~/ [1, 10, 100][st] % 10; j++) {
                spiel.schiebe(st);
                await _ruhe(t, 10);
                final r = schritt.mal.sign, g = await t.startGesture(plan.welt(Rechenplan.griff(0)) * u);
                for (var w = 1; w <= 24; w++) {
                  await g.moveTo(plan.welt(Rechenplan.griff(r * w / 23.5)) * u);
                  await _ruhe(t, 1);
                  if (w == 14 && j == 0) await _bild(t, '${id}_${'${++n}'.padLeft(2, '0')}');
                }
                await g.up();
                await _ruhe(t, 4);
              }
            }
            await _ruhe(t, 20);
            await _bild(t, '${id}_${'${++n}'.padLeft(2, '0')}');
          }
        }

        if (spiel.zettel.length > 1) await rechne(spiel.zettel.indexWhere((z) => !z.falsch));
        await rechne(spiel.zettel.indexWhere((z) => z.falsch));
        await _ruhe(t, 60);
        await _bild(t, '${id}_${'${++n}'.padLeft(2, '0')}');
        expect(spiel.geschafft, isTrue);
        return;
      }
      if (s['handgriff'] == 'buecherwand') {
        final zustand = t.state(find.byType(Buecherwand)) as dynamic, spiel = zustand.spiel as WandSpiel, plan = zustand.plan as Buecherplan, u = zustand.einheit as double;
        Offset wo(Offset q) => plan.flaeche(q, zustand.kamera as Offset) * u;
        await _ruhe(t, 8);
        await _bild(t, '${id}_00');
        // Irgendein Buch mit Titel in der Nähe, dann einmal quer hinauf.
        final nah = spiel.baende.firstWhere((b) => b.titel.isNotEmpty && b.gesucht < 0 && spiel.nah(spiel.ort(b)), orElse: () => spiel.baende.firstWhere((b) => spiel.nah(spiel.ort(b))));
        await t.tapAt(wo(spiel.ort(nah)));
        await _ruhe(t, 16);
        await _bild(t, '${id}_01');
        spiel.gehe(Offset(spiel.breite * 0.2, 20));
        await _ruhe(t, 60);
        await _bild(t, '${id}_02');
        for (final (i, b) in spiel.ziele.indexed) {
          spiel.gehe(spiel.neben(b));
          await _ruhe(t, 70);
          await _bild(t, '${id}_${'${3 + i * 3}'.padLeft(2, '0')}');
          for (var j = 0; j < 3; j++) {
            await t.tapAt(wo(spiel.ort(b)));
            await _ruhe(t, 6);
            if (j == 1) await _bild(t, '${id}_${'${4 + i * 3}'.padLeft(2, '0')}');
          }
        }
        await _ruhe(t, 40);
        await _bild(t, '${id}_12');
        await _ruhe(t, 60);
        await _bild(t, '${id}_13');
        expect(spiel.geschafft, isTrue);
        return;
      }
      if (s['handgriff'] == 'stofflupe') {
        final zustand = t.state(find.byType(Stofflupe)) as dynamic, spiel = zustand.spiel as StofflupeSpiel, u = zustand.einheit as double;
        await _ruhe(t, 8);
        await _bild(t, '${id}_00');
        Future<void> hin(Fotomensch m) async {
          final i = spiel.leute.indexOf(m);
          spiel.lupeNach(zustand.blick(i) as Offset);
          await _ruhe(t, 24);
        }

        final falsch = spiel.leute.where((m) => !m.gesucht).toList();
        await hin(falsch[1]);
        await _bild(t, '${id}_01');
        await t.tapAt(spiel.glas * u);
        await _ruhe(t, 24);
        await _bild(t, '${id}_02');
        for (final (i, m) in [falsch[3], falsch[falsch.length ~/ 2], falsch.last].indexed) {
          await hin(m);
          await _bild(t, '${id}_0${3 + i}');
        }
        await t.tapAt(spiel.lupe * u);
        await _ruhe(t, 12);
        await _bild(t, '${id}_06');
        await _ruhe(t, 50);
        for (final (i, m) in spiel.ziele.indexed) {
          await hin(m);
          await _bild(t, '${id}_0${7 + i}');
          await t.tapAt(spiel.lupe * u);
          await _ruhe(t, 14);
        }
        await _ruhe(t, 24);
        await _bild(t, '${id}_10');
        await _ruhe(t, 60);
        await _bild(t, '${id}_11');
        expect(spiel.geschafft, isTrue);
        return;
      }
      if (s['handgriff'] == 'packen') {
        final zustand = t.state(find.byType(Packen)) as dynamic, spiel = zustand.spiel as PackSpiel, plan = zustand.plan as Packplan, u = zustand.einheit as double;
        await _ruhe(t, 8);
        await _bild(t, '${id}_00');
        final wege = spiel.weg!, gross = spiel.noetig.where((d) => !d.klein).toList();
        Future<TestGesture> trage(Packding d, Packlage l) async {
          for (var i = 0; i < 4 && d.dreh != l.dreh; i++) {
            await t.tapAt((zustand.griffpunkt(d) as Offset) * u);
            await _ruhe(t, 12);
          }
          final hin = zustand.fingerziel(d, plan.mitte(d, l.x, l.y, l.dreh)) as Offset, g = await t.startGesture((zustand.griffpunkt(d) as Offset) * u);
          await g.moveTo(hin * u);
          await _ruhe(t, 14);
          return g;
        }

        for (final (i, d) in gross.indexed) {
          final g = await trage(d, wege[d]!);
          if (i == 1) await _bild(t, '${id}_01');
          await g.up();
          await _ruhe(t, 12);
          if (i == 0) await _bild(t, '${id}_02');
        }
        await _bild(t, '${id}_03');
        if (spiel.dinge.where((d) => d.nein).firstOrNull case final d?) {
          final g = await trage(d, (x: 1, y: 1, dreh: 0));
          await g.up();
          await _ruhe(t, 5);
          await _bild(t, '${id}_04');
        }
        for (final d in spiel.noetig.where((d) => d.klein).toList()) {
          await t.tapAt((zustand.ort(d) as Offset) * u);
          await _ruhe(t, 3);
        }
        await _ruhe(t, 14);
        await _bild(t, '${id}_05');
        expect(spiel.voll, isTrue);
        await _ruhe(t, 40);
        await _bild(t, '${id}_06');
        for (var i = 0; i < 3; i++) {
          await t.tapAt(plan.kasten.center * u);
          await _ruhe(t, 3);
          if (i == 0) await _bild(t, '${id}_07');
          if (i < 2) await _ruhe(t, 40);
          if (i == 1) await _bild(t, '${id}_08');
        }
        await _ruhe(t, 24);
        await _bild(t, '${id}_09');
        await _ruhe(t, 60);
        expect(spiel.fertig, isTrue);
        return;
      }
      if (s['handgriff'] == 'laermstreifen') {
        final zustand = t.state(find.byType(Laermstreifen)) as dynamic, spiel = zustand.spiel as LaermSpiel, plan = zustand.plan as Laermplan, u = zustand.einheit as double;
        await _ruhe(t, 8);
        await _bild(t, '${id}_00');
        var n = 1;
        for (final l in spiel.laute) {
          final o = plan.ding(l.nr) * u, g = await t.startGesture(o);
          final zeigt = l.nr < 3;
          for (var i = 0; i < 90 && !l.geschrieben; i++) {
            final p = switch (l.geste) {
              Lautgeste.schuetteln => o + Offset(math.sin(i * 0.9) * plan.gross * 0.4 * u, 0),
              Lautgeste.ruehren => o + Offset.fromDirection(i * 0.35, plan.gross * 0.24 * u),
              Lautgeste.fallen => o - Offset(0, math.min(i, 9) * plan.m * u),
              _ => o,
            };
            await g.moveTo(p);
            await t.pump(const Duration(milliseconds: 16));
            if (i == 14 && zeigt) await _bild(t, '${id}_0$n');
            if (i == 20 && l.geste == Lautgeste.fallen) await g.up();
            if (l.geste == Lautgeste.klopfen && i % 12 == 11) {
              if (i == 11) await g.up();
              await t.tapAt(o);
            }
          }
          if (l.geste != Lautgeste.fallen && l.geste != Lautgeste.klopfen) await g.up();
          await _ruhe(t, 40);
          expect(l.geschrieben, isTrue, reason: l.name);
          if (zeigt) await _bild(t, '${id}_0${n + 1}');
          spiel.rolleZu(l.minute);
          await _ruhe(t, 70);
          if (zeigt) await _bild(t, '${id}_0${n + 2}');
          if (zeigt) n += 3;
          await t.tapAt((l.da ? plan.stempel : plan.rotstift) * u);
          await _ruhe(t, 14);
          if (l.nr == 2) await _bild(t, '${id}_10');
          await _ruhe(t, 30);
          expect(l.erledigt, isTrue, reason: l.name);
        }
        await _ruhe(t, 100);
        await _bild(t, '${id}_11');
        if (spiel.suchtAnfang) {
          spiel.rolleZu(spiel.taubVon!);
          await _ruhe(t, 90);
          await _bild(t, '${id}_12');
          await t.tapAt(plan.rotstift * u);
          await _ruhe(t, 12);
          await _bild(t, '${id}_13');
        }
        await _ruhe(t, 110);
        await _bild(t, '${id}_14');
        expect(spiel.fertig, isTrue);
        return;
      }
      if (s['handgriff'] == 'kantenprobe') {
        final zustand = t.state(find.byType(Kantenprobe)) as dynamic, spiel = zustand.spiel as KantenSpiel, plan = zustand.plan as Kantenplan, u = zustand.einheit as double;
        await _ruhe(t, 8);
        await _bild(t, '${id}_00');
        var n = 1;
        Future<void> trenne(int i, {bool zeigt = false}) async {
          await t.tapAt(plan.geraet(i) * u);
          await _ruhe(t, 4);
          final g = await t.startGesture((plan.punkt(0) - const Offset(1, 0)) * u);
          for (var x = 0.02; x < 1.03; x += 0.03) {
            await g.moveTo((plan.punkt(x) + Offset(0, spiel.werkzeug == Kantenart.hand ? 1.2 * math.sin(x * 9) : 0)) * u);
            await t.pump(const Duration(milliseconds: 16));
            if (zeigt && (x - 0.56).abs() < 0.014) await _bild(t, '${id}_0${n++}');
          }
          await g.up();
        }

        for (var i = 0; i < spiel.werkzeuge.length; i++) {
          await trenne(i, zeigt: i < 4);
          if (i == 0) {
            await _ruhe(t, 5);
            await _bild(t, '${id}_0${n++}');
          }
          await _ruhe(t, 30);
        }
        await _ruhe(t, 60);
        await _bild(t, '${id}_0${n++}');
        final falsch = spiel.werkzeuge.indexWhere((w) => w != spiel.jetzt!.art);
        await t.tapAt(plan.karte(falsch).center * u);
        await _ruhe(t, 22);
        await _bild(t, '${id}_0${n++}');
        await _ruhe(t, 50);
        while (!spiel.alleErkannt) {
          await t.tapAt(plan.karte(spiel.werkzeuge.indexOf(spiel.jetzt!.art)).center * u);
          await _ruhe(t, 24);
          await _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
          await _ruhe(t, 50);
        }
        while (spiel.wiederholt) {
          await trenne(spiel.werkzeuge.indexOf(spiel.kanten.last.art), zeigt: false);
          await _ruhe(t, 9);
          if (spiel.gemacht == 1) await _bild(t, '${id}_10');
          await _ruhe(t, 30);
        }
        await _ruhe(t, 100);
        await _bild(t, '${id}_11');
        expect(spiel.fertig, isTrue);
        return;
      }
      if (s['handgriff'] == 'kastanien') {
        final zustand = t.state(find.byType(Kastanien)) as dynamic, spiel = zustand.spiel as KastanienSpiel, plan = zustand.plan as Kastanienplan, u = zustand.einheit as double;
        await _ruhe(t, 8);
        await _bild(t, '${id}_00');
        var n = 1;
        Offset an(double x, double y) => plan.welt(x, y) * u;
        Future<void> tue(Kastanienprobe p, {bool zeigt = true}) async {
          final (breite, hoehe, kopf, _) = Kastanienmaler.masse(spiel.da!.art);
          switch (p) {
            case Kastanienprobe.kopf:
              await t.tapAt(an(plan.mitte + kopf.dx, kopf.dy));
            case Kastanienprobe.kippen:
              final g = await t.startGesture(an(plan.mitte - breite * 0.12, -hoehe * 0.36));
              for (var i = 1; i < 10; i++) {
                await g.moveTo(an(plan.mitte - breite * 0.12, -hoehe * 0.36 - i * 1.2));
                await t.pump(const Duration(milliseconds: 16));
              }
              await g.up();
            case Kastanienprobe.licht:
              await t.tapAt(an(plan.laterne.dx, plan.laterne.dy));
            case Kastanienprobe.rufen:
              await t.tapAt(an(plan.tuer, -8));
            case Kastanienprobe.streichen:
              await t.tapAt(an(plan.eimer - 3.6, -2));
            case Kastanienprobe.bahn:
              await t.tapAt(an(plan.schild, -15));
            case Kastanienprobe.hut:
              await t.tapAt(an(plan.mitte + kopf.dx, kopf.dy - 3.6));
          }
          await t.pump(const Duration(milliseconds: 16));
          expect(spiel.probe, p, reason: '${spiel.da!.art} $p');
          final wann = const {Kastanienprobe.kopf: 14, Kastanienprobe.kippen: 24, Kastanienprobe.licht: 30, Kastanienprobe.rufen: 48, Kastanienprobe.streichen: 42, Kastanienprobe.bahn: 50, Kastanienprobe.hut: 8}[p]!;
          await _ruhe(t, wann);
          if (zeigt) await _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
          if (spiel.rueckenlage) await t.tapAt(an(plan.mitte, -4));
          for (var i = 0; i < 200 && spiel.laeuft; i++) {
            await _ruhe(t, 1);
          }
        }

        if (spiel.sortiert) {
          while (!spiel.geschafft) {
            final j = spiel.jetzt!;
            await tue(j.probe);
            await _ruhe(t, 8);
            if (j.nr == 0) await _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
            await t.tapAt(plan.haufen[spiel.da!.passt(j) ? 0 : 1].center * u);
            await _ruhe(t, 16);
          }
        } else {
          for (final f in spiel.figuren.where((f) => f != spiel.gesuchte).followedBy([spiel.gesuchte!])) {
            await t.tapAt(plan.faecher[f.nr].center * u);
            await _ruhe(t, 14);
            final alles = f == spiel.gesuchte;
            for (final x in alles ? spiel.saetze : [spiel.saetze[f.nr % spiel.saetze.length]]) {
              await tue(x.probe);
            }
          }
        }
        await _ruhe(t, 80);
        await _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
        expect(spiel.fertig, isTrue);
        return;
      }
      if (s['handgriff'] == 'tuchprobe') {
        final zustand = t.state(find.byType(Tuchprobe)) as dynamic, spiel = zustand.spiel as TuchSpiel, plan = zustand.plan as Tuchplan, u = zustand.einheit as double;
        await _ruhe(t, 20);
        await _bild(t, '${id}_00');
        var n = 1;
        for (final x in spiel.tuecher.where((x) => x != spiel.gesucht).followedBy([spiel.gesucht])) {
          await t.tapAt(plan.faecher[x.nr].center * u);
          await _ruhe(t, 14);
          final von = plan.welt(plan.anfang), weg = plan.k * u;
          final g = await t.startGesture(von * u);
          Future<void> bis(double a, double b) async {
            for (var q = a; q < b; q += 0.7) {
              await g.moveTo(von * u + Offset(q, math.sin(q * 0.12) * 2.6) * weg);
              await t.pump(const Duration(milliseconds: 40));
            }
          }

          await bis(0, 26);
          await _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
          await bis(26, 47);
          await _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
          await g.up();
          await _ruhe(t, 30);
          expect(spiel.bekannt(x), isTrue, reason: x.name);
        }
        await _ruhe(t, 60);
        await _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
        expect(spiel.fertig, isTrue);
        return;
      }
      if (s['handgriff'] == 'kleiderstange') {
        final zustand = t.state(find.byType(Kleiderstange)) as dynamic, spiel = zustand.spiel as StangenSpiel, plan = zustand.plan as Stangenplan, u = zustand.einheit as double;
        await _ruhe(t, 12);
        await _bild(t, '${id}_00');
        var n = 1;
        for (final (i, h) in spiel.schilder.where((h) => h.zu != null).indexed) {
          await t.tapAt((h.boden ? plan.amBoden : plan.haken(spiel.lage[spiel.haengen.indexOf(h)]) + Offset(0, 6 * plan.m)) * u);
          await _ruhe(t, 5);
          if (i == 1) await _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
          await _ruhe(t, 14);
          expect(spiel.offen, h);
          if (i.isEven) await _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
          final g = await t.startGesture(plan.karte.center * u);
          for (var q = 1; q <= 8; q++) {
            await g.moveTo(Offset.lerp(plan.karte.center, plan.zeilen[h.zu!].center, q / 8)! * u);
            await t.pump(const Duration(milliseconds: 40));
          }
          if (i == 0) await _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
          await g.up();
          await _ruhe(t, 12);
          expect(h.sitzt, h.zu);
        }
        await _ruhe(t, 70);
        await _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
        expect(spiel.fertig, isTrue);
        return;
      }
      if (s['handgriff'] == 'handyfoto') {
        final zustand = t.state(find.byType(Handyfoto)) as dynamic, spiel = zustand.spiel as HandyfotoSpiel, plan = zustand.plan as Handyplan, u = zustand.einheit as double;
        await _ruhe(t, 6);
        await _bild(t, '${id}_00');
        await _ruhe(t, 80);
        await _bild(t, '${id}_01');
        var n = 2;
        for (final d in spiel.gesucht) {
          final mitte = d.bis > 0.99 ? 0.62 : (d.von + d.bis) / 2;
          await t.tapAt(Offset(plan.beiZeit(mitte), plan.streifen.center.dy) * u);
          await _ruhe(t, 4);
          await _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
          await t.tapAt(plan.aufSchirm(HandyfotoSpiel.ort(d.art, spiel.zeit).$1) * u);
          await _ruhe(t, 16);
          final (o, g) = HandyfotoSpiel.ort(d.art, spiel.zeit);
          final ring = HandyfotoSpiel.ring(o, g * 1.2);
          final f = await t.startGesture(plan.aufSchirm(ring.first) * u);
          for (final (i, q) in ring.indexed) {
            await f.moveTo(plan.aufSchirm(q) * u);
            await t.pump(const Duration(milliseconds: 20));
            if (i == 18 && d == spiel.gesucht.first) await _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
          }
          await f.up();
          await _ruhe(t, 20);
          await _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
          expect(d.kreis, isNotNull, reason: d.art);
          await t.tapAt(plan.knoepfe[1].center * u);
          await _ruhe(t, 12);
        }
        await _ruhe(t, 50);
        await _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
        expect(spiel.fertig, isTrue);
        return;
      }
      if (s['handgriff'] == 'hausordnung') {
        final zustand = t.state(find.byType(Hausordnung)) as dynamic, spiel = zustand.spiel as HausordnungSpiel, plan = zustand.plan as Ordnungsplan, u = zustand.einheit as double;
        var n = 1;
        Future<void> knips() => _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
        Future<void> lege(Paragraf r, String ding, {bool halt = false}) async {
          final i = spiel.regeln.indexOf(r);
          zustand.zeigeKarte(i);
          await _ruhe(t, 4);
          final f = await t.startGesture(plan.karte(i, zustand.rollen as double).center * u);
          await f.moveBy((plan.hoch ? const Offset(0, -6) : const Offset(-6, 0)) * u);
          await _ruhe(t, 2);
          await f.moveTo(plan.mitte(ding) * u);
          await _ruhe(t, 4);
          if (halt) await knips();
          await f.up();
          await _ruhe(t, 16);
        }

        await _ruhe(t, 6);
        await _bild(t, '${id}_00');
        await t.tapAt(plan.mitte(spiel.zimmer.da.last) * u);
        await _ruhe(t, 12);
        await knips();
        if (spiel.regeln.where((r) => r.ding == null).firstOrNull case final r?) {
          await lege(r, 'person');
          await knips();
        }
        for (final (i, r) in [...spiel.gesucht].indexed) {
          await lege(r, r.ding!, halt: i == 0);
          await knips();
          while (spiel.offen == r) {
            await t.tapAt(plan.ort(plan.zonen[Zimmer.zeichen[spiel.frage]!]!.first.center) * u);
            await _ruhe(t, spiel.offen == null ? 6 : 14);
            if (i == 0 || spiel.offen == r) await knips();
          }
          expect(r.erlaubt, isTrue, reason: '${r.nr}');
          if (i == 0) {
            await _ruhe(t, 14);
            await knips();
          }
          await _ruhe(t, 30);
        }
        await _ruhe(t, 70);
        await knips();
        expect(spiel.fertig, isTrue);
        return;
      }
      if (s['handgriff'] == 'laufweg') {
        final zustand = t.state(find.byType(Laufweg)) as dynamic, spiel = zustand.spiel as LaufwegSpiel, plan = zustand.plan as Laufplan, u = zustand.einheit as double;
        var n = 1;
        Future<void> knips() => _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
        Future<void> geh(List<Feld> weg, {bool halt = false}) async {
          for (final (i, f) in weg.indexed) {
            await t.tapAt(plan.mitte(f) * u);
            await _ruhe(t, 3);
            if (halt && i == 2) await knips();
            await _ruhe(t, 5);
          }
        }

        await _ruhe(t, 6);
        await _bild(t, '${id}_00');
        await t.tapAt(plan.knopf(plan.gehoert).center * u);
        await _ruhe(t, 34);
        await knips();
        await _ruhe(t, 60);
        final falsch = spiel.tueren.firstWhere((x) => spiel.suche(x, x) == null);
        for (final x in [if (spiel.auch.isEmpty) falsch, ...spiel.tueren.where((x) => spiel.auch.contains(x.nr))]) {
          final hin = spiel.kurz(x.feld, spiel.ziel);
          await geh(hin, halt: true);
          await _ruhe(t, 8);
          await knips();
          await geh(hin.reversed.skip(1).toList());
          await _ruhe(t, 10);
          await knips();
        }
        final (_, _, a, b) = spiel.loesung!;
        spiel.tipp();
        await _ruhe(t, 4);
        await knips();
        await geh([...a, ...b.skip(1)], halt: true);
        await _ruhe(t, 12);
        await knips();
        await _ruhe(t, 60);
        await knips();
        expect(spiel.fertig, isTrue);
        return;
      }
      if (s['handgriff'] == 'schreibprobe') {
        final zustand = t.state(find.byType(Schreibprobe)) as dynamic, spiel = zustand.spiel as SchreibprobeSpiel, plan = zustand.plan as Probenplan, u = zustand.einheit as double;
        var n = 1;
        Future<void> knips() => _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
        await _ruhe(t, 6);
        await _bild(t, '${id}_00');
        for (final (nr, i) in [for (final x in [false, true]) for (var i = 0; i < spiel.zettel.length; i++) if (spiel.gesucht(i) == x) i].indexed) {
          if (nr > 0 && !spiel.gesucht(i)) continue;
          await t.tapAt(plan.ort(i) * u);
          await _ruhe(t, 12);
          if (nr == 0) await knips();
          for (var j = 0; j < 40 && !spiel.getippt; j++) {
            await t.tapAt(plan.taste((j * 7 + 3) % 32) * u);
            await _ruhe(t, 3);
            if (nr == 0 && j == 4) await knips();
          }
          await _ruhe(t, 14);
          await knips();
          final f = await t.startGesture(plan.probe.center * u);
          await f.moveTo(Offset.lerp(plan.probe.center, plan.auflage(spiel.jetzt!.zeilen), 0.6)! * u);
          await _ruhe(t, 3);
          await f.moveTo(plan.auflage(spiel.jetzt!.zeilen) * u);
          await _ruhe(t, 2);
          await f.up();
          await _ruhe(t, 34);
          await knips();
          await _ruhe(t, 40);
          await knips();
        }
        await _ruhe(t, 40);
        await knips();
        expect(spiel.fertig, isTrue);
        return;
      }
      if (s['handgriff'] == 'wochenplan') {
        final zustand = t.state(find.byType(Wochenplan)) as dynamic, spiel = zustand.spiel as WochenplanSpiel, plan = zustand.plan as Wochenbogen, u = zustand.einheit as double;
        var n = 1;
        Future<void> knips() => _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
        await _ruhe(t, 6);
        await _bild(t, '${id}_00');
        for (var i = 0; i < spiel.funde.length; i++) {
          final ziel = plan.kasten(spiel.funde[i].tag).center, f = await t.startGesture(plan.ort(i) * u);
          await _ruhe(t, 2);
          await f.moveTo(Offset.lerp(plan.ort(i), ziel, 0.5)! * u);
          await f.moveTo(ziel * u);
          await _ruhe(t, 4);
          if (i == 0) await knips();
          await f.up();
          await _ruhe(t, 60);
          await knips();
        }
        for (var y = 0; y < spiel.wochen; y++) {
          final x = spiel.offen.where((x) => x.y == y).toList();
          if (x.isEmpty) continue;
          final a = plan.kasten(x.first), b = plan.kasten(x.last);
          final f = await t.startGesture(a.topLeft.translate(a.width * 0.1, a.height * 0.2) * u);
          for (var i = 1; i <= (b.right - a.left) / a.width * 4; i++) {
            await f.moveTo((a.topLeft + Offset(a.width * (0.1 + i * 0.22), a.height * (i.isEven ? 0.2 : 0.8))) * u);
            await _ruhe(t, 1);
            if (y == x.first.y && i == 9) await knips();
          }
          await f.up();
          await _ruhe(t, 40);
          await knips();
        }
        for (final x in spiel.offen.toList()) {
          await t.tapAt(plan.kasten(x).center * u);
          await _ruhe(t, 24);
        }
        await _ruhe(t, 30);
        await knips();
        await t.tapAt(plan.kasten(spiel.loesung).center * u);
        await _ruhe(t, 12);
        await knips();
        await _ruhe(t, 50);
        await knips();
        expect(spiel.fertig, isTrue);
        return;
      }
      if (s['handgriff'] == 'zwilling') {
        final zustand = t.state(find.byType(Zwillingsbild)) as dynamic, spiel = zustand.spiel as ZwillingSpiel, plan = zustand.plan as Zwillingsplan, u = zustand.einheit as double;
        var n = 1;
        Future<void> knips() => _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
        await _ruhe(t, 6);
        await _bild(t, '${id}_00');
        Future<void> zieh(Offset a, Offset b, {double halb = 0}) async {
          final f = await t.startGesture(a * u);
          for (var i = 1; i <= 12; i++) {
            await f.moveTo(Offset.lerp(a, b, i / 12)! * u);
            await _ruhe(t, 1);
            if (halb > 0 && i == (12 * halb).round()) {
              await _ruhe(t, 12);
              await knips();
            }
          }
          await f.up();
          await _ruhe(t, 10);
        }

        if (spiel.zuDunkel) {
          await zieh(plan.knopf(0, spiel.hell), plan.knopf(0, 1));
          await knips();
        }
        await zieh(plan.vonScheibe(spiel.farbe), plan.vonScheibe(spiel.farbziel), halb: 0.5);
        await knips();
        for (var i = 0; i < spiel.regler.length; i++) {
          await zieh(plan.knopf(i + 1, spiel.regler[i].wert / 100), plan.knopf(i + 1, spiel.regler[i].ziel / 100), halb: 0.34);
        }
        await knips();
        await _ruhe(t, 40);
        await knips();
        if (spiel.leute.isNotEmpty) {
          await t.tapAt(plan.gesichter[0] * u);
          await _ruhe(t, 12);
          await knips();
          await t.tapAt(plan.gesichter[spiel.leute.indexWhere((p) => p.richtig)] * u);
        }
        await _ruhe(t, 20);
        await knips();
        await _ruhe(t, 50);
        await knips();
        expect(spiel.fertig, isTrue);
        return;
      }
      if (s['handgriff'] == 'mitschrift') {
        final zustand = t.state(find.byType(Mitschreiben)) as dynamic, spiel = zustand.spiel as MitschriftSpiel, plan = zustand.plan as Mitschriftplan, u = zustand.einheit as double;
        var n = 1;
        Future<void> knips() => _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
        await _ruhe(t, 6);
        await _bild(t, '${id}_00');
        for (final x in spiel.vorlage.stuecke.where((x) => x.laut).toList()) {
          while (spiel.phase == Mitphase.hoert && spiel.zeit < x.von + 0.2) {
            await _ruhe(t, 1);
          }
          final f = await t.startGesture(plan.eigen.center * u);
          while (spiel.phase == Mitphase.hoert && spiel.zeit < x.von + x.dauer * 0.5) {
            await _ruhe(t, 1);
          }
          if (n < 5) await knips();
          while (spiel.phase == Mitphase.hoert && spiel.zeit < x.bis + 0.15) {
            await _ruhe(t, 1);
          }
          await f.up();
          await _ruhe(t, 30);
          if (n < 5) await knips();
        }
        await _ruhe(t, 40);
        await knips();
        await _ruhe(t, 160);
        await knips();
        for (final z in spiel.ziele.toList()) {
          final b = plan.zeile(z.blatt), o = Offset(z.von == null ? b.center.dx : plan.x(z.blatt, (z.von! + z.bis!) / 2), b.center.dy), w = math.min(6.0, b.height * 0.8);
          final f = await t.startGesture((o + Offset(w, 0)) * u);
          for (var i = 1; i <= 14; i++) {
            await f.moveTo((o + Offset(math.cos(i * 0.42) * w, math.sin(i * 0.42) * b.height * 0.4)) * u);
            await _ruhe(t, 1);
            if (i == 9) await knips();
          }
          await f.up();
          await _ruhe(t, 16);
          await knips();
        }
        await _ruhe(t, 40);
        await knips();
        expect(spiel.fertig, isTrue);
        return;
      }
      if (s['handgriff'] == 'schluesselbund') {
        final zustand = t.state(find.byType(Schluesselbund)) as dynamic, spiel = zustand.spiel as SchluesselbundSpiel, plan = zustand.plan as Bundplan, u = zustand.einheit as double;
        var n = 1;
        Future<void> knips() => _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
        Future<void> stecke(Bundschluessel k, Schloss x) async {
          final von = plan.haken[k.nr] + Offset(0, plan.lang(k) * 0.6), hin = plan.loecher[x.nr] + const Offset(0, 7.5), f = await t.startGesture(von * u);
          for (var i = 1; i <= 10; i++) {
            await f.moveTo(Offset.lerp(von, hin, i / 10)! * u);
            await _ruhe(t, 1);
          }
          await _ruhe(t, 6);
          await knips();
          await f.up();
          await _ruhe(t, 5);
        }

        // Mit dem Finger im Kreis, rechts herum.
        Future<void> drehe(Schloss x) async {
          final m = plan.loecher[x.nr], f = await t.startGesture((m + const Offset(5, 0)) * u);
          for (var i = 1; i <= 80 && !x.offen && x.drin != null && x.seitKlemmt > 90; i++) {
            await f.moveTo((m + Offset.fromDirection(i * 0.2, 5)) * u);
            await _ruhe(t, 1);
            if (i == 14) await knips();
          }
          await _ruhe(t, 6);
          await knips();
          await f.up();
          await _ruhe(t, 40);
        }

        await _ruhe(t, 4);
        await _bild(t, '${id}_00');
        for (final x in spiel.schloesser) {
          final k = spiel.richtiger(x)!, falsch = spiel.amBund.where((y) => SchluesselbundSpiel.probe(y, x) == Bunddings.klemmt).firstOrNull;
          if (x.nr.isEven && falsch != null) {
            await stecke(falsch, x);
            await drehe(x);
          }
          await stecke(k, x);
          await drehe(x);
        }
        await _ruhe(t, 40);
        await knips();
        expect(spiel.fertig, isTrue);
        return;
      }
      if (s['handgriff'] == 'entlasten') {
        final zustand = t.state(find.byType(Entlasten)) as dynamic, spiel = zustand.spiel as EntlastenSpiel, plan = zustand.plan as Waagenplan, u = zustand.einheit as double;
        var n = 1;
        Future<void> knips() => _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
        Offset last(Verdachtslast l) => plan.kasten(l, zustand.ort(l) as Offset).center;
        Future<void> fahre(Offset a, Offset b, {int knipsBei = -1}) async {
          final f = await t.startGesture(a * u);
          for (var i = 1; i <= 8; i++) {
            await f.moveTo(Offset.lerp(a, b, i / 8)! * u);
            await _ruhe(t, 1);
            if (i == knipsBei) await knips();
          }
          await f.up();
          await _ruhe(t, 4);
        }

        await _ruhe(t, 4);
        await _bild(t, '${id}_00');
        final nett = spiel.gegen.where((g) => g.nett).firstOrNull;
        if (nett != null) {
          await fahre(plan.zellen[nett.nr].center, last(spiel.lasten.last), knipsBei: 8);
          await knips();
          await _ruhe(t, 14);
        }
        if (spiel.lasten.length > 1) {
          await fahre(plan.zellen[spiel.passend(spiel.lasten[0])!.nr].center, last(spiel.lasten[1]));
          await knips();
          await _ruhe(t, 20);
        }
        for (final (i, l) in spiel.lasten.indexed) {
          await fahre(plan.zellen[spiel.passend(l)!.nr].center, last(l), knipsBei: i == 1 ? 7 : -1);
          await _ruhe(t, 12);
          if (i < 3) await knips();
          await _ruhe(t, 50);
          if (i == 2) await knips();
        }
        await _ruhe(t, 40);
        await knips();
        await fahre(plan.name.centerLeft, plan.name.center + Offset(plan.name.width * 0.4, 0), knipsBei: 5);
        await _ruhe(t, 30);
        await knips();
        await _ruhe(t, 110);
        await knips();
        expect(spiel.fertig, isTrue);
        return;
      }
      if (s['handgriff'] == 'tastenplan') {
        final zustand = t.state(find.byType(Tastenplan)) as dynamic, spiel = zustand.spiel as TastenplanSpiel, plan = zustand.blatt as Tastenblatt, u = zustand.einheit as double;
        var n = 1;
        Future<void> knips() => _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
        await _ruhe(t, 4);
        await _bild(t, '${id}_00');
        await _ruhe(t, 34);
        await knips();
        // Erst ein falsches Zimmer, dann alle richtigen.
        await t.tapAt(plan.raeume[spiel.raeume.firstWhere((r) => r != spiel.gesucht).nr].center * u);
        await _ruhe(t, 5);
        await knips();
        for (var i = 0; spiel.phase == Hausphase.hoeren; i++) {
          await _ruhe(t, 70);
          if (i == 2) await knips();
          await t.tapAt(plan.raeume[spiel.gesucht!.nr].center * u);
          await _ruhe(t, 8);
          if (i < 2) await knips();
        }
        await knips();
        for (var i = 0; spiel.phase == Hausphase.spielen && i < 20; i++) {
          for (var k = 0; k < 400 && !spiel.wartet; k++) {
            if (k == 40 && i < 2) await knips();
            await _ruhe(t, 1);
          }
          await _ruhe(t, 12);
          if (i == 0) {
            await knips();
            await t.tapAt(plan.griff(plantasten.firstWhere((x) => spiel.raumVon(x) != spiel.gesucht)) * u);
            await _ruhe(t, 5);
            await knips();
          }
          await t.tapAt(plan.griff(spiel.tasteFuer(spiel.gesucht!)) * u);
          await _ruhe(t, 5);
          if (i < 2) await knips();
          await _ruhe(t, 18);
          if (i < 2) await knips();
          await _ruhe(t, 10);
        }
        await _ruhe(t, 60);
        await knips();
        expect(spiel.fertig, isTrue);
        return;
      }
      if (s['handgriff'] == 'zauberwand') {
        final zustand = t.state(find.byType(Zauberwand)) as dynamic, spiel = zustand.spiel as ZauberSpiel, plan = zustand.plan as Zauberplan, u = zustand.einheit as double;
        var n = 0;
        Future<void> knips() => _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
        await _ruhe(t, 14);
        await knips();
        while (!spiel.fertig) {
          final (_, von, nach) = spiel.naechstes!;
          if (von == null) {
            await t.tapAt(plan.orte[nach].center * u);
          } else {
            final a = plan.orte[von].center, b = plan.orte[nach].center;
            final f = await t.startGesture(a * u);
            await f.moveTo((a + const Offset(0, -2)) * u);
            await f.moveTo((Offset.lerp(a, b, 0.6)! + Offset(0, plan.hoch ? 4 : 2)) * u);
            await _ruhe(t, 4);
            if (n < 4 || spiel.erledigt == 2) await knips();
            await f.moveTo((b + Offset(0, plan.hoch ? 4 : 2)) * u);
            await _ruhe(t, 2);
            await f.up();
          }
          await _ruhe(t, 5);
          if (von == null) await knips();
          await _ruhe(t, 35);
          await knips();
        }
        await _ruhe(t, 50);
        await knips();
        return;
      }
      if (s['handgriff'] == 'schlupfloch') {
        final zustand = t.state(find.byType(Schlupfloch)) as dynamic, spiel = zustand.spiel as SchlupfSpiel, plan = zustand.plan as Schlupfplan, u = zustand.einheit as double;
        var n = 0;
        Future<void> knips() => _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
        await _ruhe(t, 14);
        await knips();
        while (!spiel.fertig) {
          final da = spiel.hand, w = spiel.wo(spiel.sache.id)!;
          if (spiel.erledigt == 0) {
            // Einmal auf den Satz, der es verbietet.
            await t.tapAt((zustand.satz(spiel.wo(spiel.sache.id, gegen: true)!.$2) as Offset) * u);
            for (final weit in [7, 5, 6]) {
              await _ruhe(t, weit);
              await knips();
            }
          }
          if (w.$1 != spiel.seite) {
            await t.tapAt(plan.reiter[w.$1].center * u);
            await _ruhe(t, 5);
            await knips();
            await _ruhe(t, 12);
          }
          final f = await t.startGesture(plan.platz(da) * u), ziel = zustand.satz(w.$2) as Offset;
          await f.moveTo((plan.platz(da) + const Offset(0, -3)) * u);
          await f.moveTo((ziel + Offset(0, plan.hoch ? 4.5 : 2.5)) * u);
          await _ruhe(t, 4);
          await knips();
          await f.up();
          await _ruhe(t, 11);
          await knips();
          await _ruhe(t, 20);
          await knips();
          await _ruhe(t, 24);
          await knips();
          for (var i = 0; i < 80 && !spiel.fertig && spiel.hand == da; i++) {
            await _ruhe(t, 1);
          }
          await _ruhe(t, 24);
        }
        await _ruhe(t, 40);
        await knips();
        return;
      }
      if (s['handgriff'] == 'sprechstunde') {
        final zustand = t.state(find.byType(Sprechstunde)) as dynamic, spiel = zustand.spiel as SprechSpiel, plan = zustand.plan as Sprechplan, u = zustand.einheit as double;
        var n = 0;
        Future<void> knips() => _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
        await _ruhe(t, 24);
        await knips();
        while (!spiel.fertig) {
          final g = spiel.gast, da = spiel.sitzt;
          if (g.tut == 'schlaefe') {
            await _ruhe(t, 50);
            await knips();
          }
          for (final b in g.befunde) {
            await t.tapAt((zustand.stelle(b.ort) as Offset) * u);
            await _ruhe(t, 45);
            await knips();
          }
          if (spiel.erledigt == 0) {
            // Einmal die falsche Karte, und von Hand gezogen.
            final f = await t.startGesture(plan.karte.center * u);
            await f.moveTo((plan.karte.center + const Offset(0, -3)) * u);
            await f.moveTo((plan.bild.center + const Offset(2, 6)) * u);
            await _ruhe(t, 4);
            await knips();
            await f.up();
            await _ruhe(t, 6);
            await knips();
          }
          for (var i = 0; i < 9 && spiel.karten[spiel.karte].wem != g.wer; i++) {
            await t.tapAt(plan.vor.center * u);
            await _ruhe(t, 4);
          }
          await t.tapAt(plan.heften.center * u);
          await _ruhe(t, 12);
          if (spiel.erledigt == 1) await knips();
          for (var i = 0; i < 80 && !spiel.fertig && spiel.sitzt == da; i++) {
            await _ruhe(t, 1);
          }
          await _ruhe(t, 24);
        }
        await _ruhe(t, 40);
        await knips();
        return;
      }
      if (s['handgriff'] == 'herauslocken') {
        final zustand = t.state(find.byType(Herauslocken)) as dynamic, spiel = zustand.spiel as HerauslockSpiel, plan = zustand.plan as Lockplan, u = zustand.einheit as double;
        var n = 1;
        Future<void> knips() => _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
        await _ruhe(t, 24);
        await _bild(t, '${id}_00');
        Future<void> tue({bool bild = false}) async {
          final m = spiel.nimmt!, f = await t.startGesture(plan.mitte * u);
          if (m.art.haelt) {
            await _ruhe(t, 18);
            if (bild) await knips();
            await _ruhe(t, 12);
          } else if (m.art == Lockart.duft) {
            for (var i = 1; i < 40 && spiel.lage == Locklage.davor; i++) {
              await f.moveTo((plan.mitte + Offset(6 * math.sin(i * 0.7), 0)) * u);
              await _ruhe(t, 2);
              if (bild && i == 10) await knips();
            }
          }
          await f.up();
          for (var i = 1; i < m.zahl && m.art.tippt; i++) {
            await _ruhe(t, 8);
            await t.tapAt(plan.mitte * u);
            await _ruhe(t, 2);
            if (bild && i == 1) await knips();
          }
          for (var i = 0; i < 100 && spiel.lage != Locklage.oeffnet && spiel.lage != Locklage.strasse; i++) {
            await _ruhe(t, 1);
          }
        }

        await t.tapAt(plan.haeuser[0].tuer.center * u);
        await _ruhe(t, 20);
        await knips();
        // Einmal das Falsche.
        await t.tapAt(plan.karten[spiel.fuer(1)].center * u);
        await _ruhe(t, 6);
        await t.tapAt(plan.haeuser[0].tuer.center * u);
        await _ruhe(t, 8);
        await tue();
        await _ruhe(t, 8);
        await knips();
        while (!spiel.fertig) {
          final j = spiel.tueren.indexWhere((x) => !x.offen);
          if (spiel.hand != spiel.fuer(j)) await t.tapAt(plan.karten[spiel.fuer(j)].center * u);
          await _ruhe(t, 6);
          if (j == 1) await knips();
          await t.tapAt(plan.haeuser[j].tuer.center * u);
          await _ruhe(t, 8);
          await tue(bild: true);
          await _ruhe(t, 34);
          await knips();
          for (var i = 0; i < 200 && spiel.lage == Locklage.oeffnet; i++) {
            await _ruhe(t, 1);
          }
        }
        await _ruhe(t, 40);
        await knips();
        return;
      }
      if (s['handgriff'] == 'dirigieren') {
        final zustand = t.state(find.byType(Dirigieren)) as dynamic, spiel = zustand.spiel as DirigierSpiel, plan = zustand.plan as Dirigierplan, u = zustand.einheit as double;
        var n = 1;
        Future<void> knips() => _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
        await _ruhe(t, 24);
        await _bild(t, '${id}_00');
        Future<void> bis(bool Function() da) async {
          for (var i = 0; i < 900 && !da(); i++) {
            await _ruhe(t, 1);
          }
        }

        Future<void> dirigiere(int bis) async {
          var f = await t.startGesture((zustand.ziel as Offset) * u);
          await _ruhe(t, 5);
          while (spiel.lage == Chorlage.dirigieren && spiel.schlag < math.min(bis, spiel.ziel)) {
            if (spiel.licht >= 0) {
              await f.up();
              final war = spiel.erwischt;
              for (var i = 0; i < 90 && !spiel.leuchtet; i++) {
                await _ruhe(t, 1);
              }
              await _ruhe(t, 22);
              await knips();
              if (spiel.nr == 1 && war == 0) {
                await t.tapAt((zustand.ziel as Offset) * u);
                await _ruhe(t, 6);
                await knips();
              }
              for (var i = 0; i < 200 && spiel.licht >= 0; i++) {
                await _ruhe(t, 1);
              }
              f = await t.startGesture((zustand.ziel as Offset) * u);
              await _ruhe(t, 5);
              continue;
            }
            final von = zustand.zeiger as Offset, nach = zustand.ziel as Offset;
            for (var i = 1; i <= 5; i++) {
              await f.moveTo(Offset.lerp(von, nach, i / 5)! * u);
              await _ruhe(t, 2);
            }
          }
          await f.up();
        }

        while (!spiel.fertig) {
          final nr = spiel.nr;
          if (nr == 0) {
            await t.tapAt(plan.blaetter[spiel.richtiges == 0 ? 1 : 0].center * u);
            await _ruhe(t, 10);
            await knips();
            await dirigiere(99);
            await bis(() => spiel.lage == Chorlage.schuettelt);
            await _ruhe(t, 10);
            await knips();
            await bis(() => spiel.lage == Chorlage.waehlen);
          }
          await t.tapAt(plan.blaetter[spiel.richtiges].center * u);
          await _ruhe(t, 10);
          await dirigiere(8);
          await _ruhe(t, 6);
          await knips();
          await dirigiere(99);
          await bis(() => spiel.lage == Chorlage.nickt);
          await _ruhe(t, 16);
          await knips();
          await bis(() => spiel.lage != Chorlage.nickt);
        }
        await _ruhe(t, 40);
        await knips();
        return;
      }
      if (s['handgriff'] == 'nachstellen') {
        final zustand = t.state(find.byType(Nachstellen)) as dynamic, spiel = zustand.spiel as NachstellSpiel, plan = zustand.plan as Nachstellplan, u = zustand.einheit as double;
        var n = 1;
        Future<void> knips() => _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
        await _ruhe(t, 20);
        await _bild(t, '${id}_00');
        Future<void> bis(bool Function() da) async {
          for (var i = 0; i < 900 && !da(); i++) {
            await _ruhe(t, 1);
          }
        }

        while (!spiel.fertig) {
          final g = spiel.dran, a = g.art;
          if (a.dauert) {
            final f = await t.startGesture(plan.griff * u);
            await bis(() => g.weit > 0.45);
            await knips();
            await bis(() => g.fertig);
            await f.up();
          } else {
            for (final fest in a.geht ? [0.3, (a.wirft + math.min(1, a.weckt)) / 2] : [0.25, 0.97]) {
              if (spiel.dran != g || g.fertig) break;
              final f = await t.startGesture(plan.griff * u);
              await bis(() => spiel.kraft >= fest);
              if (fest > 0.5) await knips();
              await f.up();
              await bis(() => spiel.seit > 0.5);
              await knips();
              await bis(() => spiel.seit > 1.5);
              await knips();
              await bis(() => spiel.lage != Nachstellage.wirkt);
            }
          }
          await bis(() => spiel.lage != Nachstellage.klar || spiel.seit > 1.4);
          await knips();
          await bis(() => spiel.lage != Nachstellage.klar);
        }
        await _ruhe(t, 30);
        await knips();
        return;
      }
      if (s['handgriff'] == 'zustellen') {
        final zustand = t.state(find.byType(Zustellen)) as dynamic, spiel = zustand.spiel as ZustellSpiel, plan = zustand.plan as Zustellplan, u = zustand.einheit as double;
        var n = 1;
        Future<void> knips() => _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
        await _ruhe(t, 20);
        await _bild(t, '${id}_00');
        while (spiel.lage == Zustelllage.tuer) {
          final tuer = spiel.nr, was = spiel.tuer.was;
          await t.tapAt(plan.klingel * u);
          for (final e in [was.dauer * 0.5, was.dauer * 0.78, was.dauer]) {
            for (var i = 0; i < 400 && spiel.klingel < e; i++) {
              await _ruhe(t, 1);
            }
            await knips();
          }
          if (tuer == 0) {
            await t.tapAt(plan.plaetze[spiel.passend == 0 ? 1 : 0].center * u);
            await _ruhe(t, 14);
            await knips();
            await _ruhe(t, 40);
          }
          final f = await t.startGesture(plan.plaetze[spiel.passend].center * u);
          for (var i = 1; i <= 8; i++) {
            await f.moveTo(Offset.lerp(plan.plaetze[spiel.passend].center, plan.druck, i / 8)! * u);
            await _ruhe(t, 1);
          }
          if (tuer == 1) await knips();
          await f.up();
          await _ruhe(t, 26);
          await knips();
          for (var i = 0; i < 900 && spiel.lage == Zustelllage.tuer && (spiel.nr == tuer || spiel.unterwegs); i++) {
            await _ruhe(t, 1);
            if (tuer == 0 && spiel.gang > 0.4 && spiel.gang < 0.44) await knips();
          }
        }
        await _ruhe(t, 50);
        await knips();
        if (spiel.lage == Zustelllage.frage) {
          await t.tapAt(plan.klein[spiel.tueren.indexWhere((x) => x.was == spiel.gefragt)].center * u);
          await _ruhe(t, 40);
          await knips();
        }
        return;
      }
      if (s['handgriff'] == 'kerzen') {
        final zustand = t.state(find.byType(Kerzen)) as dynamic, spiel = zustand.spiel as KerzenSpiel, plan = zustand.plan as Kerzenplan, u = zustand.einheit as double;
        var n = 1;
        Future<void> knips() => _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
        await _ruhe(t, 20);
        await _bild(t, '${id}_00');
        await t.tapAt(plan.feld(1).center * u);
        await _ruhe(t, 10);
        await knips();
        while (!spiel.geschafft) {
          final k = spiel.naechste!, f = await t.startGesture((plan.uhr + Offset(0, -plan.radius * 0.8)) * u);
          var w = -math.pi / 2;
          while (spiel.zurueck < k.brennt + (k.nr == 0 ? 0 : -0.5)) {
            w -= math.min(0.35, math.max(0.02, (k.brennt - spiel.zurueck) / 60 * 2 * math.pi));
            await f.moveTo((plan.uhr + Offset.fromDirection(w, plan.radius * 0.8)) * u);
            await _ruhe(t, 1);
          }
          await f.up();
          await _ruhe(t, 5);
          await knips();
          await t.tapAt(plan.feld(k.nr + 1).center * u);
          await _ruhe(t, 9);
          if (k.nr == 0 || k.nr == 2) await knips();
          await _ruhe(t, 22);
        }
        for (var i = 0; i < 400 && spiel.lage != Kerzenlage.vorwaerts; i++) {
          await _ruhe(t, 1);
        }
        for (final z in const [0.8, 0.62, 0.3]) {
          for (var i = 0; i < 400 && spiel.zurueck > spiel.grenze * z; i++) {
            await _ruhe(t, 1);
          }
          await knips();
        }
        for (var i = 0; i < 400 && !spiel.fertig; i++) {
          await _ruhe(t, 1);
        }
        await _ruhe(t, 30);
        await knips();
        return;
      }
      if (s['handgriff'] == 'stricken') {
        final zustand = t.state(find.byType(Stricken)) as dynamic, spiel = zustand.spiel as StrickenSpiel, plan = zustand.plan as Strickplan, u = zustand.einheit as double;
        var n = 1;
        Future<void> knips() => _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
        await _ruhe(t, 20);
        await _bild(t, '${id}_00');
        Future<void> stricke(String garn, double fest, bool Function() genug, {bool faellt = false, bool bild = true}) async {
          final k = plan.knaeuel[spiel.garne.indexWhere((g) => g.id == garn)], weit = (plan.knaeuel.first.dy - plan.nadel.dy) * 0.96, hand = plan.nadel + Offset(plan.hoch ? 9 : 7, weit * (0.3 + 0.68 * fest));
          var f = await t.startGesture(k * u);
          await f.moveTo(hand * u);
          if (faellt) {
            for (var i = 0; i < 200 && spiel.probe!.maschen.length < 13; i++) {
              await _ruhe(t, 1);
            }
            await f.up();
            await _ruhe(t, 8);
            f = await t.startGesture(hand * u);
          }
          for (var i = 0; i < 600 && spiel.lage == Stricklage.strickt && !genug(); i++) {
            await _ruhe(t, 1);
          }
          if (bild) await knips();
          await f.up();
          for (var i = 0; i < 100 && spiel.lage == Stricklage.wartet; i++) {
            await _ruhe(t, 1);
          }
          await _ruhe(t, 18);
          if (bild) await knips();
          for (var i = 0; i < 200 && spiel.lage != Stricklage.still; i++) {
            await _ruhe(t, 1);
          }
          await _ruhe(t, 10);
        }

        // Einmal daneben, dann Karte für Karte.
        final erste = spiel.jetzt;
        await stricke(spiel.garne.last.id, 0.9, () => spiel.probe!.maschen.length > 24);
        expect(spiel.jetzt, erste);
        for (var k = 0; k < 9 && !spiel.geschafft; k++) {
          final j = spiel.jetzt;
          await stricke(j.garn, switch (j.art) { Machart.locker => 0.05, Machart.fest => 0.95, _ => 0.5 }, () => spiel.probe!.maschen.length > (j.art == Machart.halb ? 5 : (j.art == Machart.gleich ? 200 : 26)), faellt: j.art == Machart.gefallen);
          expect(j.da, isTrue, reason: j.name);
        }
        await _ruhe(t, 30);
        await knips();
        expect(spiel.fertig, isTrue);
        return;
      }
      if (s['handgriff'] == 'doppelsinn') {
        final zustand = t.state(find.byType(Doppelsinn)) as dynamic, spiel = zustand.spiel as DoppelsinnSpiel, plan = zustand.plan as Funkplan, u = zustand.einheit as double;
        var n = 1;
        Future<void> knips() => _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
        await _ruhe(t, 30);
        await _bild(t, '${id}_00');
        Future<void> sende(int i, {bool bild = false}) async {
          final von = (zustand.zettel(i) as Rect).center, f = await t.startGesture(von * u);
          for (var k = 1; k <= 8; k++) {
            await f.moveTo(Offset.lerp(von, plan.mikro, k / 8)! * u);
            await _ruhe(t, 1);
            if (bild && k == 7) await knips();
          }
          await f.up();
          await _ruhe(t, 14);
          if (bild) await knips();
          for (var k = 0; k < 400 && spiel.lage == Funklage.sendet; k++) {
            await _ruhe(t, 2);
          }
          await _ruhe(t, 26);
          if (bild) await knips();
          await _ruhe(t, 32);
          if (bild) await knips();
          for (var k = 0; k < 400 && spiel.lage != Funklage.still; k++) {
            await _ruhe(t, 2);
          }
        }

        for (final art in const [Satzart.klar, Satzart.wirr]) {
          final i = spiel.saetze.indexWhere((s) => s.art == art);
          if (i >= 0) await sende(i, bild: true);
        }
        while (!spiel.geschafft) {
          await sende(spiel.saetze.indexWhere((s) => !s.gesagt && s.fuer == spiel.jetzt.id), bild: spiel.nummer < 2);
        }
        await _ruhe(t, 40);
        await knips();
        return;
      }
      if (s['handgriff'] == 'zuzweit') {
        final zustand = t.state(find.byType(Zuzweit)) as dynamic, spiel = zustand.spiel as ZuzweitSpiel, plan = zustand.plan as Festplan, u = zustand.einheit as double;
        var n = 1;
        Future<void> knips() => _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
        await _ruhe(t, 24);
        await _bild(t, '${id}_00');
        Offset mitte(int i) => plan.feld(spiel.gaeste[i].platz).center;
        for (var i = 0; i < spiel.gaeste.length; i++) {
          await t.tapAt(mitte(i) * u);
          await _ruhe(t, i == 3 ? 30 : 10);
          if (i == 3) await knips();
        }
        await _ruhe(t, 20);
        await knips();
        Future<void> fuehre(int a, int b, bool bild) async {
          final von = mitte(a), nach = mitte(b), f = await t.startGesture(von * u);
          for (var i = 1; i <= 8; i++) {
            await f.moveTo(Offset.lerp(von, nach, i / 8)! * u);
            await _ruhe(t, 1);
            if (bild && i == 6) await knips();
          }
          await f.up();
          await _ruhe(t, 34);
          if (bild) await knips();
          await _ruhe(t, 14);
          if (bild) await knips();
          await _ruhe(t, 60);
        }

        final erste = spiel.gaeste.first, falsch = spiel.gaeste.indexWhere((g) => g.nr != 0 && g.nr != erste.partner && g.platz ~/ 2 != erste.platz ~/ 2);
        await fuehre(0, falsch, true);
        for (final (k, g) in [for (final g in spiel.gaeste) if (g.partner > g.nr) g].indexed) {
          await fuehre(g.nr, g.partner, k == 0 || k == 2);
        }
        await knips();
        return;
      }
      if (s['handgriff'] == 'ausprobieren') {
        final zustand = t.state(find.byType(Ausprobieren)) as dynamic, spiel = zustand.spiel as AusprobierenSpiel, plan = zustand.plan as Probierplan, u = zustand.einheit as double;
        var n = 1;
        Future<void> knips() => _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
        await _ruhe(t, 24);
        await _bild(t, '${id}_00');
        Future<void> nimm(int d, bool bild) async {
          final a = plan.plaetze[d].center, b = plan.bild.center, f = await t.startGesture(a * u);
          for (var i = 1; i <= 8; i++) {
            await f.moveTo(Offset.lerp(a, b, i / 8)! * u);
            await _ruhe(t, 1);
            if (bild && i == 6) await knips();
          }
          await f.up();
          await _ruhe(t, 5);
        }

        for (var fall = 0; fall < spiel.faelle.length; fall++) {
          final richtig = spiel.dinge.indexWhere((d) => d.id == spiel.jetzt.art.ding);
          final falsch = spiel.dinge.indexWhere((d) => !d.benannt && d.nr != richtig);
          if (falsch >= 0) {
            await nimm(falsch, fall == 0);
            await knips();
            await _ruhe(t, 54);
          }
          await nimm(richtig, false);
          final a = plan.aussen(Probierplan.griff(spiel.jetzt.art)), f = await t.startGesture(a * u), v = spiel.jetzt.art == Notlage.socke ? 1.0 : -1.0;
          for (var i = 1; i < 60 && spiel.lage == Probelage.benutzt; i++) {
            await f.moveTo((a + (spiel.jetzt.art.geste == Probiergeste.reiben ? Offset(0, 4 * math.sin(i * 0.9)) : Offset(0, v * plan.weg * i / 26))) * u);
            await _ruhe(t, 1);
            if (i == 14) await knips();
          }
          await f.up();
          await _ruhe(t, 34);
          await knips();
          await _ruhe(t, 40);
        }
        await knips();
        return;
      }
      if (s['handgriff'] == 'treppenhaus') {
        final zustand = t.state(find.byType(Treppenhaus)) as dynamic, spiel = zustand.spiel as TreppenhausSpiel, plan = zustand.plan as Treppenplan, u = zustand.einheit as double;
        var n = 1;
        Future<void> knips() => _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
        await _ruhe(t, 12);
        await _bild(t, '${id}_00');
        for (final i in [0, spiel.tueren.length - 1]) {
          var f = await t.startGesture(plan.glas(i).center * u);
          await _ruhe(t, 40);
          await knips();
          await f.up();
          f = await t.startGesture(plan.schlitz(i).center * u);
          await _ruhe(t, 16);
          await knips();
          await f.up();
          await _ruhe(t, 12);
        }
        await t.tapAt(plan.plaetze.first.center * u);
        await _ruhe(t, 24);
        await knips();
        Future<void> bring(int d, int tuer, bool bild) async {
          final a = plan.plaetze[d].center, b = plan.tueren[tuer].center, f = await t.startGesture(a * u);
          for (var i = 1; i <= 10; i++) {
            await f.moveTo(Offset.lerp(a, b, i / 10)! * u);
            await _ruhe(t, 1);
            if (bild && i == 8) await knips();
          }
          await f.up();
          await _ruhe(t, 19);
          if (bild) await knips();
          await _ruhe(t, 12);
          if (bild) await knips();
          await _ruhe(t, 44);
        }

        await bring(0, (spiel.zuHause(spiel.dinge.first).nr + 1) % spiel.tueren.length, true);
        for (final d in spiel.dinge) {
          await bring(d.nr, spiel.zuHause(d).nr, d.nr == 0);
        }
        await _ruhe(t, 40);
        await knips();
        return;
      }
      if (s['handgriff'] == 'regiebuch') {
        final zustand = t.state(find.byType(Regiebuch)) as dynamic, spiel = zustand.spiel as RegiebuchSpiel, plan = zustand.plan as Regieplan, u = zustand.einheit as double;
        var n = 1;
        Future<void> knips() => _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
        await _ruhe(t, 24);
        await _bild(t, '${id}_00');
        Future<void> bisZeichen() async {
          for (var i = 0; i < 400 && !spiel.wartet; i++) {
            await _ruhe(t, 1);
          }
          await _ruhe(t, 12);
        }

        Future<void> tu(Regietat tat, bool bild) async {
          final a = plan.mitte(tat);
          if (tat == Regietat.warten) {
            await t.tapAt(a * u);
            await _ruhe(t, 36);
            if (bild) await knips();
            await _ruhe(t, 34);
          } else {
            final f = await t.startGesture(a * u);
            for (var i = 1; i < 30 && spiel.wartet; i++) {
              final v = i / 24;
              await f.moveTo(switch (tat) {
                    Regietat.fluestern => Offset.lerp(a, plan.ohr + const Offset(0, 4.5), math.min(1, v))!,
                    Regietat.vorhang => a + Offset(0, 9 * plan.k * v),
                    Regietat.schnee => Offset.lerp(a, plan.fuss, math.min(1, v * 1.4))! + Offset(7 * math.sin(i * 0.9), 0),
                    _ => a,
                  } *
                  u);
              await _ruhe(t, 1);
              if (bild && i == 15) await knips();
            }
            await f.up();
          }
          await _ruhe(t, 17);
          if (bild) await knips();
          await _ruhe(t, 50);
        }

        final gesehen = <Regietat>{};
        await bisZeichen();
        await tu(Regietat.schnee, true);
        await tu(Regietat.vorhang, true);
        while (!spiel.geschafft) {
          await bisZeichen();
          final neu = gesehen.add(spiel.dran.tat);
          if (neu) await knips();
          await tu(spiel.dran.tat, neu);
        }
        await _ruhe(t, 40);
        await knips();
        return;
      }
      if (s['handgriff'] == 'tischrunde') {
        final zustand = t.state(find.byType(Tischrunde)) as dynamic, spiel = zustand.spiel as TischrundeSpiel, plan = zustand.plan as Rundenplan, u = zustand.einheit as double;
        var n = 1;
        Future<void> knips() => _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
        await _ruhe(t, 6);
        await _bild(t, '${id}_00');
        Future<void> lies(bool bild) async {
          final f = await t.startGesture(plan.von * u);
          for (var i = 1; i <= 24; i++) {
            await f.moveTo(Offset.lerp(plan.von, plan.nach, i / 24)! * u);
            await _ruhe(t, 1);
            if (bild && i == 15) await knips();
          }
          await _ruhe(t, 6);
          await f.up();
          await _ruhe(t, 8);
          if (bild) await knips();
          await _ruhe(t, 36);
        }

        Future<void> lege(int nr, bool bild) async {
          final a = plan.faecher[spiel.faecher.indexOf(nr)].center, f = await t.startGesture(a * u);
          for (var i = 1; i < 8; i++) {
            await f.moveTo(Offset.lerp(a, plan.rechts, i / 8)! * u);
            await _ruhe(t, 1);
          }
          if (bild) await knips();
          await f.moveTo(plan.rechts * u);
          await f.up();
          await _ruhe(t, 14);
          if (bild) await knips();
        }

        await lege(spiel.stapel.firstWhere((i) => i != spiel.gelegt), true);
        await lies(true);
        while (spiel.gelegt < spiel.blaetter.length) {
          final mitte = spiel.gelegt == 4;
          await lege(spiel.gelegt, mitte);
          await lies(mitte);
        }
        if (spiel.ringschluss) await lies(true);
        await knips();
        await _ruhe(t, 40);
        await knips();
        await _ruhe(t, 60);
        await knips();
        return;
      }
      if (s['handgriff'] == 'anschrauben') {
        final zustand = t.state(find.byType(Anschrauben)) as dynamic, spiel = zustand.spiel as SchraubSpiel, plan = zustand.plan as Schraubplan, u = zustand.einheit as double;
        var n = 1;
        Future<void> knips() => _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
        await _ruhe(t, 6);
        await _bild(t, '${id}_00');
        for (final o in spiel.orte) {
          await t.tapAt(plan.spalten[o.nr].bottomCenter * u - Offset(0, 5 * u));
          await _ruhe(t, 10);
          await knips();
          if (o.nr != 1) continue;
          await t.tapAt(plan.stecker * u);
          await _ruhe(t, 20);
          await knips();
        }
        Future<void> haenge(Schraubschild s, int ort, {bool bild = false}) async {
          final a = plan.schilder[s.nr].center, z = plan.fleck(ort).center, f = await t.startGesture(a * u);
          for (var i = 1; i < 9; i++) {
            await f.moveTo(Offset.lerp(a, z, i / 9)! * u);
            await _ruhe(t, 1);
          }
          if (bild) await knips();
          await f.moveTo(z * u);
          await f.up();
          await _ruhe(t, 12);
          if (bild) await knips();
          for (var j = 0; j < 2; j++) {
            final f = await t.startGesture(plan.schraube(j) * u);
            await _ruhe(t, 24);
            if (bild) await knips();
            await _ruhe(t, 30);
            await f.up();
            await _ruhe(t, 3);
          }
        }

        await haenge(spiel.noetig.first, spiel.noetig.last.ort, bild: true);
        await knips();
        for (final (i, s) in spiel.noetig.indexed) {
          await haenge(s, s.ort);
          if (i == 1) await knips();
        }
        await _ruhe(t, 20);
        await knips();
        await _ruhe(t, 60);
        await knips();
        return;
      }
      if (s['handgriff'] == 'papagei') {
        final zustand = t.state(find.byType(Papagei)) as dynamic, spiel = zustand.spiel as PapageiSpiel, plan = zustand.plan as Papageienplan, u = zustand.einheit as double;
        var n = 1;
        Future<void> knips() => _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
        await _ruhe(t, 6);
        await _bild(t, '${id}_00');
        for (var r = 0; r < spiel.runden.length; r++) {
          final f = await t.startGesture(plan.schale * u);
          await f.moveTo((plan.schale + plan.schnabel) / 2 * u);
          await _ruhe(t, 5);
          if (r == 0) await knips();
          await f.moveTo(plan.schnabel * u);
          await _ruhe(t, 2);
          await f.up();
          for (var i = 0; i < 400 && spiel.dran == Papadran.worte; i++) {
            await _ruhe(t, 3);
            if (i == 18 || i == 34 && r == 0) await knips();
            if (i < 34) continue;
            final w = spiel.federn.where((f) => f.stimme != null && (f.lage == Papalage.liegt || f.lage == Papalage.luft) && f.wort == spiel.stimmen[f.stimme!].worte[spiel.stimmen[f.stimme!].steckt]).firstOrNull;
            if (w == null) continue;
            await t.tapAt((zustand.wo(w) as Offset) * u);
            if (i == 37 && r == 0) await knips();
          }
          await _ruhe(t, 30);
          await knips();
          for (final v in [...spiel.jetzt]) {
            final a = plan.schnuere[spiel.jetzt.indexOf(v)].center, z = plan.dinge[spiel.dinge.indexOf(v)].center, f = await t.startGesture(a * u);
            for (var i = 1; i < 9; i++) {
              await f.moveTo(Offset.lerp(a, z, i / 9)! * u);
              await _ruhe(t, 1);
            }
            if (r == 0 && v == spiel.jetzt.first) await knips();
            await f.moveTo(z * u);
            await f.up();
            await _ruhe(t, 16);
          }
          await knips();
          await _ruhe(t, 50);
        }
        await knips();
        return;
      }
      if (s['handgriff'] == 'fleckenprobe') {
        final zustand = t.state(find.byType(Fleckenprobe)) as dynamic, spiel = zustand.spiel as FleckenSpiel, plan = zustand.plan as Fleckenplan, u = zustand.einheit as double;
        var n = 1;
        Future<void> knips() => _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
        Future<void> mache(Fleckteil w, {bool halb = false}) async {
          if (spiel.hand != w.zeug) await t.tapAt(plan.faecher[w.zeug].center * u);
          await _ruhe(t, 6);
          switch (w.art) {
            case Fleckart.getropft:
              for (final (o, _) in w.punkte.take(5)) {
                await t.tapAt(plan.zu(o) * u);
                await _ruhe(t, 3);
              }
            case Fleckart.gerieben:
              final l = [for (final (i, o) in w.striche.first.indexed) if (i % 2 == 0) plan.zu(o) * u], f = await t.startGesture(l.first);
              for (final (i, o) in l.indexed) {
                await f.moveTo(o);
                await _ruhe(t, 1);
                if (i == 26) await knips();
              }
              await f.up();
            case Fleckart.gedrueckt:
              for (final (o, _) in w.punkte) {
                final f = await t.startGesture(plan.zu(o) * u);
                await _ruhe(t, 8);
                if (halb) await knips();
                await _ruhe(t, 12);
                await f.up();
                await _ruhe(t, 3);
              }
          }
        }

        await _ruhe(t, 6);
        await _bild(t, '${id}_00');
        // Erst etwas Falsches: das andere Zeug, aufgedrückt.
        await mache(Fleckteil((spiel.fund.teile.first.zeug + 1) % spiel.zeug.length, Fleckart.gedrueckt)..punkte.addAll([(const Offset(0.4, 0.5), 1), (const Offset(0.7, 0.6), 1)]), halb: true);
        await _ruhe(t, 28);
        await knips();
        await _ruhe(t, 24);
        await knips();
        await _ruhe(t, 40);
        while (!spiel.geschafft) {
          for (final w in spiel.fund.teile) {
            await mache(w);
          }
          await _ruhe(t, 12);
          await knips();
          await _ruhe(t, 46);
          await knips();
          await _ruhe(t, 40);
        }
        await _ruhe(t, 40);
        await knips();
        expect(spiel.fertig, isTrue);
        return;
      }
      if (s['handgriff'] == 'gegenton') {
        final zustand = t.state(find.byType(Gegenton)) as dynamic, spiel = zustand.spiel as GegentonSpiel, plan = zustand.plan as Gegenplan, u = zustand.einheit as double;
        var n = 1;
        Future<void> knips() => _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
        await _ruhe(t, 6);
        await _bild(t, '${id}_00');
        // Die Spur hinüberziehen: erst fast, dann genau.
        final von = plan.band.center, f = await t.startGesture(von * u), weit = -spiel.versatz * plan.k;
        for (final d in const [0.2, 0.5, 0.8, 0.94]) {
          await f.moveTo((von + Offset(weit * d, 0)) * u);
          await _ruhe(t, 1);
        }
        await knips();
        await f.moveTo((von + Offset(weit, 0)) * u);
        await _ruhe(t, 2);
        await f.up();
        await _ruhe(t, 12);
        await knips();
        // Der Regler.
        final g = await t.startGesture(Offset(plan.griff, plan.regler.center.dy) * u);
        final ziel = plan.regler.left + plan.regler.width * (spiel.lautZiel - GegentonSpiel.leise) / (GegentonSpiel.voll - GegentonSpiel.leise);
        await g.moveTo(Offset((plan.griff + ziel) / 2, plan.regler.center.dy) * u);
        await _ruhe(t, 2);
        await g.moveTo(Offset(ziel, plan.regler.center.dy) * u);
        await _ruhe(t, 2);
        await g.up();
        await _ruhe(t, 12);
        await knips();
        await _ruhe(t, 30);
        await knips();
        await t.tapAt(Offset(plan.zuX(spiel.vomBand.last.um + 3), plan.rest.center.dy) * u);
        await _ruhe(t, 10);
        await knips();
        for (final x in spiel.echte) {
          await t.tapAt(Offset(plan.zuX(x.um + x.lang / 2), plan.rest.center.dy) * u);
          await _ruhe(t, 16);
          await knips();
        }
        await _ruhe(t, 60);
        await knips();
        expect(spiel.fertig, isTrue);
        return;
      }
      if (s['handgriff'] == 'planrolle') {
        final zustand = t.state(find.byType(Planrolle)) as dynamic, spiel = zustand.spiel as PlanrolleSpiel, plan = zustand.plan as Rolltisch, u = zustand.einheit as double;
        var n = 1;
        Future<void> knips() => _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
        await _ruhe(t, 6);
        await _bild(t, '${id}_00');
        await t.tapAt(plan.rollen[0] * u);
        await _ruhe(t, 14);
        await knips();
        // Mit dem Finger aufziehen, loslassen, zusehen, wie es sich zurollt.
        final von = Offset(plan.rand + 2, plan.blatt.center.dy), f = await t.startGesture(von * u);
        for (final d in const [0.04, 0.2, 0.42]) {
          await f.moveTo((von + Offset(plan.blatt.width * d, 0)) * u);
          await _ruhe(t, 1);
        }
        await knips();
        await f.moveTo((von + Offset(plan.blatt.width * 1.02, 0)) * u);
        await _ruhe(t, 4);
        await knips();
        await f.up();
        await _ruhe(t, 40);
        await knips();
        for (final (k, _) in spiel.plaene.indexed) {
          if (k > 0) await t.tapAt(plan.rollen[k] * u);
          await _ruhe(t, 14);
          await t.tapAt(Offset(plan.rand + 1.5, plan.blatt.center.dy) * u);
          await _ruhe(t, 16);
          await t.tapAt(plan.ruhe[0] * u);
          await _ruhe(t, 8);
          if (k == 1) await knips();
          await t.tapAt(plan.ruhe[1] * u);
          await _ruhe(t, 12);
          await knips();
          // Beim ersten Mal die letzten beiden vertauschen.
          final wahl = k == 0 ? spiel.plaene[1].id : (k == 1 ? spiel.plaene[0].id : spiel.plaene[k].id);
          await t.tapAt(plan.rohre[spiel.rohre.indexWhere((r) => r.id == wahl)].center * u);
          await _ruhe(t, k == 0 ? 14 : 30);
          if (k == 0) await knips();
          await _ruhe(t, 16);
        }
        await _ruhe(t, 10);
        await knips();
        if (spiel.rest case final r?) {
          await t.tapAt(plan.rohre[r.nr].center * u);
          await _ruhe(t, 3);
          await knips();
        }
        for (final k in const [0, 1]) {
          await t.tapAt(plan.rollen[k] * u);
          await _ruhe(t, 14);
          await t.tapAt(plan.rohre[spiel.rohre.indexWhere((r) => r.id == spiel.plaene[k].id)].center * u);
          await _ruhe(t, 30);
        }
        await _ruhe(t, 10);
        await knips();
        await _ruhe(t, 36);
        await knips();
        await _ruhe(t, 60);
        expect(spiel.fertig, isTrue);
        return;
      }
      if (s['handgriff'] == 'klappbuch') {
        final zustand = t.state(find.byType(Klappbuch)) as dynamic, spiel = zustand.spiel as KlappbuchSpiel, plan = zustand.plan as Klappplan, u = zustand.einheit as double;
        var n = 1;
        Future<void> knips() => _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
        await _ruhe(t, 6);
        await _bild(t, '${id}_00');
        // Ein Blatt halb umschlagen, dann eine falsche Mischung festklammern.
        final r = plan.streifen(1), f = await t.startGesture(Offset(r.right - 6, r.center.dy) * u);
        for (final d in const [2, 5, 9, 13, 16]) {
          await f.moveTo(Offset(r.right - 6 - d * r.width / 51, r.center.dy) * u);
          await _ruhe(t, 1);
        }
        await knips();
        await f.moveTo(Offset(r.right - 6 - r.width * 0.55, r.center.dy) * u);
        await _ruhe(t, 1);
        await knips();
        await f.up();
        await _ruhe(t, 12);
        await t.tapAt(plan.klammer.center * u);
        await _ruhe(t, 6);
        await knips();
        await _ruhe(t, 30);
        for (var k = 0; !spiel.geschafft && k < 12; k++) {
          for (final i in const [1, 2]) {
            while (spiel.streifen[i].offen != spiel.offen[0]) {
              final z = plan.streifen(i);
              await t.tapAt(Offset(z.right - 5, z.center.dy) * u);
              await _ruhe(t, 12);
            }
          }
          await _ruhe(t, 4);
          await knips();
          await t.tapAt(plan.klammer.center * u);
          await _ruhe(t, 14);
          if (k < 2) await knips();
          await _ruhe(t, 24);
        }
        await _ruhe(t, 12);
        await knips();
        await _ruhe(t, 60);
        await knips();
        expect(spiel.fertig, isTrue);
        return;
      }
      if (s['handgriff'] == 'radiobau') {
        final zustand = t.state(find.byType(Radiobau)) as dynamic, spiel = zustand.spiel as RadiobauSpiel, plan = zustand.plan as Radioplan, u = zustand.einheit as double;
        var n = 1;
        Future<void> knips() => _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
        Future<void> fahre(List<Offset> weg, {int knipsBei = -1}) async {
          final f = await t.startGesture(weg.first * u);
          for (final (i, p) in weg.indexed.skip(1)) {
            await f.moveTo(p * u);
            await _ruhe(t, 1);
            if (i == knipsBei) await knips();
          }
          await f.up();
          await _ruhe(t, 8);
        }

        List<Offset> gerade(Offset a, Offset b) => [for (var i = 0; i <= 8; i++) Offset.lerp(a, b, i / 8)!];
        await _ruhe(t, 4);
        await _bild(t, '${id}_00');
        // Etwas, das nichts taugt, dann die vier richtigen.
        final unnuetz = spiel.teile.where((x) => x.platz == null).firstOrNull;
        if (unnuetz != null) {
          await fahre(gerade(plan.daheim[unnuetz.nr].mitte, plan.auf[Radioplatz.detektor]!), knipsBei: 6);
          await knips();
        }
        for (final (i, x) in spiel.teile.where((x) => x.platz != null).toList().indexed) {
          await fahre(gerade(plan.daheim[x.nr].mitte, plan.auf[x.platz!]!), knipsBei: i == 1 ? 5 : -1);
          if (i == 1) await knips();
        }
        await _ruhe(t, 30);
        await knips();
        final alle = RadiobauSpiel.loesung(spiel.brett, plusRechts: spiel.plusRechts)!;
        // Erst einer, der einen anderen berührt.
        for (final (i, d) in alle.indexed) {
          await fahre([for (var k = 0; k < d.weg.length; k += 2) d.weg[k], d.weg.last], knipsBei: i == 1 ? d.weg.length ~/ 3 : -1);
          if (i == 0) {
            await _ruhe(t, 20);
            await knips();
            final m = d.weg[d.weg.length ~/ 2], a = spiel.brett.ort(alle[1].a);
            await fahre(gerade(a, m + (m - a) * 0.1));
            await knips();
          }
          if (i == 2) await knips();
        }
        await _ruhe(t, 30);
        await knips();
        final falsch = spiel.flecken.where((f) => !f.richtig).firstOrNull, mitte = plan.glas.center;
        for (final (i, z) in [if (falsch != null) falsch.ort, spiel.gesucht.ort].indexed) {
          for (var k = 0; k < 4 && !spiel.geschafft; k++) {
            final d = (z - spiel.nadel) * plan.lupe;
            await fahre(gerade(mitte - d / 2, mitte + d / 2), knipsBei: k == 0 ? 6 : -1);
            await _ruhe(t, 26);
            await knips();
            if (falsch != null && i == 0) break;
            if (k == 0) await _ruhe(t, 12);
          }
        }
        await _ruhe(t, 60);
        await knips();
        expect(spiel.fertig, isTrue);
        return;
      }
      if (s['handgriff'] == 'kopfhoerer') {
        final zustand = t.state(find.byType(Kopfhoerer)) as dynamic, spiel = zustand.spiel as KopfhoererSpiel, plan = zustand.plan as Hoerplan, u = zustand.einheit as double;
        var n = 1;
        Future<void> knips() => _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
        await _ruhe(t, 4);
        await _bild(t, '${id}_00');
        for (final k in spiel.kanaele) {
          final von = plan.stecker, hin = plan.buchsen[k.nr], f = await t.startGesture(von * u);
          for (var i = 1; i <= 8; i++) {
            await f.moveTo(Offset.lerp(von, hin, i / 8)! * u);
            await _ruhe(t, 1);
            if (k.nr < 2 && i == 6) await knips();
          }
          await f.up();
          await _ruhe(t, 10);
          if (k.wackelt) {
            await knips();
            final g = await t.startGesture((hin + const Offset(2.4, 0)) * u);
            for (var i = 1; i <= 60 && spiel.klar(k) < 1; i++) {
              await g.moveTo((hin + Offset.fromDirection(i * 0.12, 2.4)) * u);
              await _ruhe(t, 1);
            }
            await g.up();
          }
          if (k.leise) {
            await _ruhe(t, 50);
            await knips();
            final g = await t.startGesture((plan.knopf + Offset(plan.knopfradius, 0)) * u);
            for (var i = 1; i <= 30; i++) {
              await g.moveTo((plan.knopf + Offset.fromDirection(i * 0.08, plan.knopfradius)) * u);
              await _ruhe(t, 1);
            }
            await g.up();
          }
          await _ruhe(t, 34);
          await knips();
          await _ruhe(t, 46);
          await knips();
          final b = spiel.bild(k), a = plan.daheim[b.nr].mitte, e = plan.felder[k.nr].mitte, h = await t.startGesture(a * u);
          for (var i = 1; i <= 8; i++) {
            await h.moveTo(Offset.lerp(a, e, i / 8)! * u);
            await _ruhe(t, 1);
            if (k.nr == 1 && i == 5) await knips();
          }
          await h.up();
          await _ruhe(t, 12);
          await knips();
          await _ruhe(t, 50);
        }
        await _ruhe(t, 30);
        await knips();
        expect(spiel.fertig, isTrue);
        return;
      }
      if (s['handgriff'] == 'hausstrom') {
        final zustand = t.state(find.byType(Hausstrom)) as dynamic, spiel = zustand.spiel as HausstromSpiel, plan = zustand.plan as Stromplan, u = zustand.einheit as double;
        var n = 1;
        Future<void> knips() => _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
        Future<void> haenge(Leitung l, Leitung an, {bool bild = false}) async {
          final von = plan.platz(l).center, hin = plan.zettel(an.nr).center, f = await t.startGesture(von * u);
          for (var k = 1; k <= 8; k++) {
            await f.moveTo(Offset.lerp(von, hin, k / 8)! * u);
            await _ruhe(t, 1);
            if (bild && k == 6) await knips();
          }
          await f.up();
          await _ruhe(t, 12);
        }

        // Mit dem Finger im Kreis, links herum.
        Future<void> drehe(Leitung l, {bool bild = false}) async {
          final m = plan.sicherungen[l.nr], f = await t.startGesture((m + Offset(plan.radius * 1.1, 0)) * u);
          for (var k = 1; k <= 60 && l.lage == Dreh.drin; k++) {
            await f.moveTo((m + Offset.fromDirection(-k * 0.2, plan.radius * 1.1)) * u);
            await _ruhe(t, 1);
            if (bild && k == 24) await knips();
          }
          await _ruhe(t, 14);
          if (bild) await knips();
          await f.up();
          await _ruhe(t, 26);
          if (bild) await knips();
          await _ruhe(t, 60);
        }

        await _ruhe(t, 4);
        await _bild(t, '${id}_00');
        await haenge(spiel.leitungen[1], spiel.leitungen[0], bild: true);
        await knips();
        await drehe(spiel.leitungen[0], bild: true);
        for (final l in spiel.leitungen) {
          await haenge(l, l);
          await drehe(l, bild: l.nr > 0);
        }
        await knips();
        if (spiel.ziel case final z?) await drehe(z, bild: true);
        await _ruhe(t, 60);
        await knips();
        expect(spiel.fertig, isTrue);
        return;
      }
      if (s['handgriff'] == 'zeichensprache') {
        final zustand = t.state(find.byType(Zeichensprache)) as dynamic, spiel = zustand.spiel as ZeichenspracheSpiel, plan = zustand.plan as Zeichenplan, u = zustand.einheit as double;
        var n = 1;
        Future<void> knips() => _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
        // Eine Hand aus ihrer Karte an die Stelle ziehen und tun, was dort zu tun ist.
        Future<void> mache(Handform form, Handort ort, bool rechts, Handzug? zug, {bool bild = false}) async {
          final von = plan.karten[spiel.formen.indexOf(form)].center, hin = zustand.ziel(form, ort, rechts) as Offset, f = await t.startGesture(von * u);
          for (var k = 1; k <= 8; k++) {
            await f.moveTo(Offset.lerp(von, hin, k / 8)! * u);
            await _ruhe(t, 1);
          }
          await _ruhe(t, 6);
          if (bild) await knips();
          final spur = zug == null ? const <Offset>[] : handspur(zug, rechts: rechts);
          for (final (i, o) in spur.indexed) {
            if (!spiel.frei) break;
            await f.moveTo((zustand.ziel(form, ort, rechts, o) as Offset) * u);
            await _ruhe(t, 1);
            if (bild && i == spur.length ~/ 2) await knips();
          }
          if (zug == Handzug.still) await _ruhe(t, 26);
          await f.up();
          await _ruhe(t, 3);
          if (zug == Handzug.tippen) {
            for (var i = 0; i < 2; i++) {
              await t.tapAt((zustand.ortVon(spiel.haende[rechts ? 1 : 0]) as Offset) * u);
              await _ruhe(t, 4);
            }
          }
        }

        await _ruhe(t, 4);
        await _bild(t, '${id}_00');
        await _ruhe(t, 46);
        await knips();
        for (var i = 0; i < 12 && !spiel.fertig; i++) {
          final z = spiel.jetzt, neu = !spiel.spricht || spiel.stelle == 1;
          if (i > 0 && !spiel.spricht) {
            await _ruhe(t, 34);
            await knips();
          }
          bool seite(Handform f) => (zustand.handFuer(spiel.formen.indexOf(f)) as Eigenhand).rechts;
          if (z.unter case final f?) await mache(f, Handort.brust, seite(f), null);
          if (z.beide) await mache(z.form, z.ort, seite(z.form), null);
          await mache(z.form, z.ort, seite(z.form), z.zug, bild: neu);
          await _ruhe(t, 8);
          if (neu) await knips();
          await _ruhe(t, 60);
        }
        await _ruhe(t, 40);
        await knips();
        expect(spiel.fertig, isTrue);
        return;
      }
      if (s['handgriff'] == 'querschnitt') {
        final zustand = t.state(find.byType(Querschnitt)) as dynamic, spiel = zustand.spiel as QuerschnittSpiel, plan = zustand.plan as Querschnittplan, u = zustand.einheit as double;
        var n = 1;
        Future<void> knips() => _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
        Future<void> trage(Puppe q, Hausplatz p, {bool bilder = false}) async {
          final a = plan.warten[q.nr].center, b = plan.zellen[p.nr].center + Offset(0, plan.u), f = await t.startGesture(a * u);
          for (var k = 1; k <= 12; k++) {
            await f.moveTo(Offset.lerp(a, b, k / 12)! * u);
            await _ruhe(t, 1);
            if (bilder && k == 8) await knips();
          }
          await _ruhe(t, 8);
          if (bilder) await knips();
          await f.up();
          await _ruhe(t, 16);
          if (bilder) await knips();
        }

        await _ruhe(t, 6);
        await _bild(t, '${id}_00');
        await t.tapAt(plan.zellen[1].center * u);
        await _ruhe(t, 14);
        await knips();
        await _ruhe(t, 70);
        final erste = spiel.wartende.first;
        await trage(erste, spiel.plaetze.firstWhere((p) => p.nr != erste.platz), bilder: true);
        await _ruhe(t, 50);
        for (final (i, q) in [...spiel.wartende].indexed) {
          await trage(q, spiel.plaetze[q.platz], bilder: i == 1);
          await _ruhe(t, 10);
          if (i == spiel.puppen.length ~/ 2) await knips();
        }
        await _ruhe(t, 30);
        await knips();
        await _ruhe(t, 60);
        await knips();
        expect(spiel.fertig, isTrue);
        return;
      }
      if (s['handgriff'] == 'nachtragen') {
        final zustand = t.state(find.byType(Nachtragen)) as dynamic, spiel = zustand.spiel as NachtragenSpiel, plan = zustand.plan as Nachtragplan, u = zustand.einheit as double;
        var n = 1;
        Future<void> knips() => _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
        Future<void> reibe(Halbsatz x, {double wie = 12}) async {
          final r = plan.spur(x.nr), f = await t.startGesture((r.topLeft + const Offset(2, 1)) * u);
          for (var k = 0; k < wie && spiel.radierbar(x); k++) {
            for (var q = 1; q <= 4; q++) {
              await f.moveTo((r.topLeft + Offset(k.isEven ? 2 + q * 4 : 18 - q * 4, 1 + q * 0.3)) * u);
              await _ruhe(t, 1);
            }
          }
          if (wie < 4) await knips();
          await f.up();
          await _ruhe(t, 1);
        }

        await _ruhe(t, 6);
        await _bild(t, '${id}_00');
        for (final (i, x) in spiel.saetze.indexed) {
          if (spiel.radierbar(x)) {
            if (i == 0) await reibe(x, wie: 2);
            await reibe(x);
            if (i == 0) {
              await _ruhe(t, 12);
              await knips();
            }
          }
          final recht = spiel.belege.firstWhere((b) => b.zu == i);
          if (i == 1) {
            final falsch = spiel.belege.firstWhere((b) => b.zu != i && b.an == null);
            await t.tapAt(plan.plaetze[falsch.nr].center * u);
            await _ruhe(t, 6);
            await knips();
            await t.tapAt(plan.spur(i).center * u);
            await _ruhe(t, 60);
            await knips();
            await reibe(x);
          }
          final a = plan.plaetze[recht.nr].center, b = plan.spur(i).center, f = await t.startGesture(a * u);
          for (var k = 1; k <= 10; k++) {
            await f.moveTo(Offset.lerp(a, b, k / 10)! * u);
            await _ruhe(t, 1);
          }
          if (i == 0) await knips();
          await f.up();
          await _ruhe(t, 14);
          if (i == 0) await knips();
          await _ruhe(t, 60);
          if (i == 0 || i == spiel.saetze.length - 2) await knips();
        }
        await knips();
        await _ruhe(t, 90);
        await knips();
        expect(spiel.fertig, isTrue);
        return;
      }
      if (s['handgriff'] == 'verteilen') {
        final zustand = t.state(find.byType(Verteilen)) as dynamic, spiel = zustand.spiel as VerteilenSpiel, plan = zustand.plan as Verteilplan, u = zustand.einheit as double;
        var n = 1;
        Future<void> knips() => _bild(t, '${id}_${n < 10 ? '0' : ''}${n++}');
        await _ruhe(t, 6);
        await _bild(t, '${id}_00');
        for (final (i, d) in spiel.dinge.take(2).indexed) {
          await t.tapAt(plan.dingplaetze[d.nr].center * u);
          await _ruhe(t, i == 0 ? 8 : 20);
          await knips();
        }
        await t.tapAt(plan.plaetze[1].center * u);
        await _ruhe(t, 12);
        await knips();
        for (final (i, d) in spiel.dinge.where((d) => !d.herrenlos).indexed) {
          final falsch = spiel.leute.firstWhere((p) => p.wer != d.wem);
          for (final ziel in [if (i == 0) falsch, spiel.wem(d)]) {
            final a = plan.dingplaetze[d.nr].center, b = plan.plaetze[ziel.nr].center + const Offset(0, 3), f = await t.startGesture(a * u);
            for (var k = 1; k <= 12; k++) {
              await f.moveTo(Offset.lerp(a, b, k / 12)! * u);
              await _ruhe(t, 1);
            }
            await _ruhe(t, 8);
            if (i < 2) await knips();
            await f.up();
            await _ruhe(t, 14);
            if (i < 2) await knips();
          }
        }
        await _ruhe(t, 80);
        await knips();
        if (spiel.rest case final d?) {
          await t.tapAt(plan.dingplaetze[d.nr].center * u);
          await _ruhe(t, 7);
          await knips();
        } else if (spiel.leer case final q?) {
          await t.tapAt(plan.plaetze[q.nr].center * u);
          await _ruhe(t, 14);
          await knips();
        }
        await _ruhe(t, 50);
        await knips();
        expect(spiel.fertig, isTrue);
        return;
      }
      if (s['handgriff'] == 'haelften') {
        final zustand = t.state(find.byType(Haelften)) as dynamic, spiel = zustand.spiel as HaelftenSpiel, plan = zustand.plan as Haelftenplan, u = zustand.einheit as double, n = spiel.paare.length;
        await _ruhe(t, 8);
        await _bild(t, '${id}_00');
        Future<void> zieh(int r, int z, [String? bild]) async {
          final war = spiel.zeileVon(r), von = war == null ? plan.lose[spiel.stapel.indexOf(r)] : plan.rechts(war, r), g = await t.startGesture(von * u);
          for (var j = 1; j <= 6; j++) {
            await g.moveTo(Offset.lerp(von, plan.rechts(z, z), j / 6)! * u);
            await _ruhe(t, 2);
            if (j == 4 && bild != null) await _bild(t, bild);
          }
          await g.up();
          await _ruhe(t, 12);
        }

        for (var i = 0; i < n; i++) {
          await zieh(i, i == 1 ? 2 : (i == 2 ? 1 : i), i == 1 ? '${id}_01' : null);
          if (i == 1) await _bild(t, '${id}_02');
        }
        await _ruhe(t, 30);
        await _bild(t, '${id}_03');
        await t.tapAt((plan.kette + Offset(0, plan.kettenlaenge)) * u);
        await _ruhe(t, (HaelftenSpiel.vorher + n * HaelftenSpiel.je) * 25 ~/ 1 + 14);
        await _bild(t, '${id}_04');
        await _ruhe(t, 40);
        await _bild(t, '${id}_05');
        await zieh(1, 1);
        await zieh(2, 2);
        await _ruhe(t, 30);
        await t.tapAt((plan.kette + Offset(0, plan.kettenlaenge)) * u);
        for (var j = 0; j < 400 && !spiel.fertig; j++) {
          await _ruhe(t, 2);
        }
        await _ruhe(t, 10);
        await _bild(t, '${id}_06');
        expect(spiel.geschafft, isTrue);
        return;
      }
      if (s['handgriff'] == 'kerbzettel') {
        final zustand = t.state(find.byType(Kerbzettel)) as dynamic, spiel = zustand.spiel as KerbSpiel, plan = zustand.plan as Kerbplan, u = zustand.einheit as double;
        await _ruhe(t, 8);
        await _bild(t, '${id}_00');
        for (final i in spiel.lose.toList()) {
          while (spiel.stuecke[i].dreh != 0) {
            await t.tapAt(plan.lose[i] * u);
            await _ruhe(t, 10);
          }
          final g = await t.startGesture(plan.lose[i] * u);
          for (var j = 1; j <= 8; j++) {
            await g.moveTo(Offset.lerp(plan.lose[i], plan.zu(spiel.stuecke[i].platz), j / 8 * (j < 8 ? 0.8 : 1))! * u);
            await _ruhe(t, 1);
            if (j == 7 && i == spiel.stuecke.length - 1) await _bild(t, '${id}_01');
          }
          await g.up();
          await _ruhe(t, 6);
        }
        await _bild(t, '${id}_02');
        if (spiel.mitJahren) {
          await _ruhe(t, 230);
          await _bild(t, '${id}_03');
          for (final (i, st) in spiel.stuecke.indexed) {
            for (final b in [if (i == 0) 1, spiel.jahre.indexOf(st.jahr!)]) {
              final von = plan.loch(b), g = await t.startGesture(von * u), ziel = plan.zu(st.platz) + Offset(0, 10 * plan.k);
              for (var j = 1; j <= 6; j++) {
                await g.moveTo(Offset.lerp(von, ziel, j / 6)! * u);
                await _ruhe(t, 3);
              }
              await _ruhe(t, 8);
              if (i < 2) await _bild(t, '${id}_0${4 + i + (i == 0 && b != 1 ? 1 : i)}');
              await g.up();
              await _ruhe(t, 34);
            }
          }
          await _bild(t, '${id}_07');
          for (var j = 0; j < 400 && spiel.stufe < 0; j++) {
            await _ruhe(t, 2);
          }
          await _ruhe(t, 24);
          await _bild(t, '${id}_08');
        }
        for (var j = 0; j < 600 && !spiel.fertig; j++) {
          await _ruhe(t, 2);
        }
        await _ruhe(t, 30);
        await _bild(t, '${id}_09');
        expect(spiel.geschafft, isTrue);
        return;
      }
      if (s['handgriff'] == 'stoppuhr') {
        final zustand = t.state(find.byType(Stoppuhr)) as dynamic, spiel = zustand.spiel as StoppuhrSpiel, plan = zustand.plan as Wandplan, u = zustand.einheit as double;
        Future<void> bis(double wann) async {
          for (var i = 0; i < 400 && (spiel.t < wann || spiel.t > wann + 1); i++) {
            await _ruhe(t, 1);
          }
        }

        await _ruhe(t, 8);
        await _bild(t, '${id}_00');
        await bis(StoppuhrSpiel.vorlauf + 0.1);
        await t.tapAt(plan.ort[spiel.werke.first.art]!.center * u);
        await _ruhe(t, 6);
        await _bild(t, '${id}_01');
        for (final (i, w) in spiel.werke.skip(1).indexed) {
          if (i == 2) {
            await _ruhe(t, 40);
            await bis(StoppuhrSpiel.vorlauf + 0.1);
            await t.tapAt(plan.ort[spiel.werke.first.art]!.center * u);
          }
          await bis(StoppuhrSpiel.vorlauf + w.nach + 0.1);
          await t.tapAt(plan.ort[w.art]!.center * u);
          await _ruhe(t, 4);
          await _bild(t, '${id}_0${i + 2}');
        }
        await _ruhe(t, 200);
        await _bild(t, '${id}_08');
        await t.tapAt(plan.ort[spiel.werk(spiel.wem).art]!.center * u);
        await _ruhe(t, 80);
        await _bild(t, '${id}_09');
        expect(spiel.geschafft, isTrue);
        return;
      }
      if (s['handgriff'] == 'tischdecken') {
        final zustand = t.state(find.byType(TischDecken)) as dynamic, spiel = zustand.spiel as DeckSpiel, plan = zustand.plan as Deckplan, u = zustand.einheit as double;
        await _ruhe(t, 8);
        await _bild(t, '${id}_00');
        for (final f in plan.scheibe) {
          await t.tapAt(f.center * u);
          await _ruhe(t, 12);
        }
        for (var i = 0; i < 6; i++) {
          await t.tapAt(plan.platz[i] * u);
          await _ruhe(t, 6);
        }
        final zug = await t.startGesture(plan.stapel * u);
        await zug.moveTo(plan.platz[6] * u + const Offset(8, 8));
        await _ruhe(t, 4);
        await _bild(t, '${id}_01');
        await zug.up();
        for (final i in const [7, 8]) {
          await t.tapAt(plan.platz[i] * u);
          await _ruhe(t, 6);
        }
        await t.tapAt(plan.glocke * u);
        await _ruhe(t, 40);
        await _bild(t, '${id}_02');
        for (var runde = 0; runde < 2; runde++) {
          final g = await t.startGesture(plan.platz[0] * u);
          for (final i in const [0, 2, 4, 7, 5, 3, 1, 6, 8]) {
            await g.moveTo(plan.platz[i] * u);
            await _ruhe(t, 3);
            if (i == 5 && runde == 1) await _bild(t, '${id}_03');
          }
          await g.up();
          await _ruhe(t, 6);
        }
        await _ruhe(t, 30);
        await _bild(t, '${id}_04');
        expect(spiel.geschafft, isTrue);
        return;
      }
      if (s['handgriff'] == 'zweimonde') {
        final zustand = t.state(find.byType(ZweiMonde)) as dynamic, spiel = zustand.spiel as MondSpiel, plan = zustand.plan as Mondplan, u = zustand.einheit as double;
        await _ruhe(t, 8);
        await _bild(t, '${id}_00');
        for (final x in spiel.sichtungen.take(spiel.sichtungen.length - 1)) {
          await t.tapAt(plan.raum[x.ort]!.center * u);
          await _ruhe(t, 24);
          if (spiel.n == 0 || spiel.dran == x) {
            await t.tapAt((plan.stand(x.ort) - Offset(0, plan.puppe * 0.5)) * u);
            await _ruhe(t, 24);
          }
          if (spiel.n == 3) await _bild(t, '${id}_01');
        }
        final o = spiel.sichtungen.last.ort, von = plan.stand(spiel.ort!) - Offset(0, plan.puppe * 0.5), nach = plan.stand(o) - Offset(0, plan.puppe * 0.5);
        await _ruhe(t, 90);
        for (final n in const [2, 3]) {
          final g = await t.startGesture(von * u);
          await g.moveTo(Offset.lerp(von, nach, 0.3)! * u);
          await _ruhe(t, 8);
          await g.moveTo(Offset.lerp(von, nach, 0.6)! * u);
          await _ruhe(t, 8);
          if (n == 3) await _bild(t, '${id}_03');
          await g.moveTo(nach * u);
          await g.up();
          await _ruhe(t, 24);
          await _bild(t, '${id}_0${n == 2 ? 2 : 4}');
        }
        await t.tapAt(plan.raum['saal']!.center * u);
        await _ruhe(t, 50);
        await _bild(t, '${id}_05');
        return;
      }
      if (s['handgriff'] == 'krapfen') {
        final zustand = t.state(find.byType(KrapfenEssen)) as dynamic, spiel = zustand.spiel as KrapfenSpiel, plan = zustand.plan as Krapfenplan, u = zustand.einheit as double;
        Future<void> iss(int i, {int bisse = 3}) async {
          await t.tapAt(plan.platz(i) * u);
          await _ruhe(t, 14);
          for (var n = 0; n < bisse; n++) {
            await t.tapAt(plan.serviette * u);
            await _ruhe(t, 10);
          }
        }

        await _ruhe(t, 6);
        await _bild(t, '${id}_00');
        await iss(0, bisse: 1);
        await _bild(t, '${id}_01');
        await t.tapAt(plan.serviette * u);
        await _ruhe(t, 10);
        await _bild(t, '${id}_02');
        await t.tapAt(plan.serviette * u);
        await _ruhe(t, 10);
        final g = await t.startGesture(plan.platz(spiel.senf) * u);
        await g.moveTo((plan.platz(spiel.senf) + const Offset(0, 9)) * u);
        await _ruhe(t, 20);
        await _bild(t, '${id}_03');
        await g.moveTo(plan.serviette * u);
        await g.up();
        await _ruhe(t, 14);
        await t.tapAt(plan.serviette * u);
        await _ruhe(t, 30);
        await _bild(t, '${id}_04');
        await _ruhe(t, 90);
        for (var i = 0; i < spiel.reihe.length; i++) {
          if (i != spiel.senf) await iss(i);
        }
        await _ruhe(t, 12);
        await _bild(t, '${id}_05');
        return;
      }
      if (s['handgriff'] == 'steckdosen') {
        final zustand = t.state(find.byType(Steckdosen)) as dynamic, spiel = zustand.spiel as SteckdosenSpiel, plan = zustand.plan as Steckplan, u = zustand.einheit as double;
        Offset geraet(String id) => plan.ort[spiel.geraete.indexWhere((g) => g.id == id)].center * u;
        await _ruhe(t, 6);
        await _bild(t, '${id}_00');
        await t.tapAt(geraet('handy'));
        await _ruhe(t, 30);
        await t.tapAt(geraet('kette'));
        await _ruhe(t, 20);
        await _bild(t, '${id}_01');
        await _ruhe(t, 40);
        await _bild(t, '${id}_02');
        await t.tapAt(geraet('kaffee'));
        await _ruhe(t, 40);
        await _bild(t, '${id}_03');
        await t.tapAt(geraet('handy'));
        await t.tapAt(geraet('kette'));
        await _ruhe(t, 20);
        final frei = spiel.dosen.indexOf(null), i = spiel.geraete.indexWhere((g) => g.id == 'verstaerker'), g = await t.startGesture((plan.anfang[i] + Offset(0, plan.haengt(i) + 4)) * u);
        await g.moveTo((plan.dose(frei) - const Offset(6, 12)) * u);
        await _ruhe(t, 3);
        await g.moveTo((plan.dose(frei) - const Offset(1, 3)) * u);
        await _ruhe(t, 6);
        await _bild(t, '${id}_04');
        await g.up();
        await _ruhe(t, 12);
        await _bild(t, '${id}_05');
        for (var n = 0; n < 80 && spiel.dunkel == null; n++) {
          await _ruhe(t, 1);
        }
        await _ruhe(t, 5);
        await _bild(t, '${id}_06');
        await _ruhe(t, 40);
        await _bild(t, '${id}_07');
        return;
      }
      if (s['handgriff'] == 'milchglas') {
        final zustand = t.state(find.byType(Milchglas)) as dynamic, spiel = zustand.spiel as MilchglasSpiel, plan = zustand.plan as Glasplan, u = zustand.einheit as double;
        await _ruhe(t, 6);
        await _bild(t, '${id}_00');
        for (var i = 0; spiel.phase == Glasphase.gedraenge && i < 12; i++) {
          final x = spiel.leute.firstWhere((s) => !s.weg && !s.geht, orElse: () => spiel.bleibt);
          await t.tapAt((plan.fuss(x.x) - Offset(0, plan.scheibe.height * 0.35)) * u);
          await _ruhe(t, 2);
          if (i == 0) await _bild(t, '${id}_01');
          await _ruhe(t, 26);
          if (i == 3 || i == 5) await _bild(t, '${id}_0${i - 1}');
        }
        await _ruhe(t, 10);
        await _bild(t, '${id}_05');
        final r = plan.scheibe, g = await t.startGesture(r.topLeft * u);
        for (var i = 0; i < 60 && spiel.phase == Glasphase.wischen; i++) {
          final v = i / 4;
          await g.moveTo(Offset(r.left + r.width * (0.5 - 0.5 * math.cos(v * math.pi)), r.top + r.height * (v / 9)) * u);
          await t.pump(const Duration(milliseconds: 40));
          if (i == 16) await _bild(t, '${id}_06');
        }
        await g.up();
        await _ruhe(t, 10);
        await _bild(t, '${id}_07');
        for (var i = 0; i < 300 && !spiel.heute; i++) {
          await _ruhe(t, 1);
        }
        await _ruhe(t, 30);
        await _bild(t, '${id}_08');
        final falsch = spiel.worte.indexWhere((w) => !w.gut), z = await t.startGesture(plan.zettel(falsch).center * u);
        await z.moveTo(Offset.lerp(plan.zettel(falsch).center, plan.ohr, 0.7)! * u);
        await _ruhe(t, 2);
        await _bild(t, '${id}_09');
        await z.moveTo(plan.ohr * u);
        await z.up();
        await _ruhe(t, 8);
        await _bild(t, '${id}_10');
        await t.tapAt(plan.zettel(spiel.worte.indexWhere((w) => w.gut)).center * u);
        await _ruhe(t, 20);
        await _bild(t, '${id}_11');
        await _ruhe(t, 50);
        await _bild(t, '${id}_12');
        return;
      }
      if (s['handgriff'] == 'fragestreifen') {
        final zustand = t.state(find.byType(Fragestreifen)) as dynamic, spiel = zustand.spiel as FragestreifenSpiel, plan = zustand.plan as Frageplan, u = zustand.einheit as double;
        await _ruhe(t, 6);
        await _bild(t, '${id}_00');
        Future<void> stell(List<String> worte, String name) async {
          for (final (i, w) in worte.indexed) {
            while (spiel.wort(i).id != w) {
              final f = plan.fenster(i);
              await t.dragFrom((f.centerRight - const Offset(8, 0)) * u, Offset(-f.width * 0.8 * u, 0));
              await _ruhe(t, 5);
            }
          }
          final g = await t.startGesture((plan.fenster(1).center) * u);
          await g.moveBy(Offset(-plan.fenster(1).width * 0.3 * u, 0));
          await g.moveBy(Offset(-plan.fenster(1).width * 0.06 * u, 0));
          await t.pump(const Duration(milliseconds: 50));
          if (name == '01') await _bild(t, '${id}_0z');
          await g.moveBy(Offset(plan.fenster(1).width * 0.36 * u, 0));
          await g.up();
          await _ruhe(t, 6);
          await t.tapAt(plan.knopf * u);
          await _ruhe(t, 5);
          await _bild(t, '${id}_$name');
        }

        List<String> frage(List<int> richtig) => [for (final (i, x) in spiel.streifen.indexed) richtig.contains(i) ? x.worte[x.richtig].id : x.worte.lastWhere((w) => !w.richtig).id];
        await stell(frage(const []), '01');
        await stell(frage(const [2]), '02');
        await stell(frage(const [0, 2]), '03');
        await stell(frage(const [0, 1, 2]), '04');
        await _ruhe(t, 60);
        await _bild(t, '${id}_30');
        return;
      }
      if (s['handgriff'] == 'augen') {
        final zustand = t.state(find.byType(Augen)) as dynamic, spiel = zustand.spiel as AugenSpiel, plan = zustand.plan as Augenplan, u = zustand.einheit as double;
        await _ruhe(t, 6);
        await _bild(t, '${id}_00');
        final g = await t.startGesture(plan.flaeche.center(const Offset(0, 4)) * u);
        await _ruhe(t, 3);
        for (var n = 0; n < 40 && (zustand.tiefe as double) < 0.55; n++) {
          await t.pump(const Duration(milliseconds: 20));
        }
        await _bild(t, '${id}_01');
        await _ruhe(t, 12);
        await _bild(t, '${id}_02');
        for (final d in spiel.gesucht) {
          await g.moveTo(plan.stellen[d.id]!.center * u);
          await _ruhe(t, 12);
        }
        await _bild(t, '${id}_03');
        await g.up();
        await _ruhe(t, 16);
        final ruhig = spiel.dinge.firstWhere((d) => !d.gesucht && plan.stellen.containsKey(d.id));
        await t.tapAt(plan.stellen[ruhig.id]!.center * u);
        await _ruhe(t, 8);
        await _bild(t, '${id}_04');
        for (final (i, d) in spiel.gesucht.indexed) {
          if (i == 0) {
            await t.tapAt(plan.stellen[d.id]!.center * u);
          } else {
            await t.tap(find.text('Tipp'));
            await _ruhe(t, 6);
            if (i == 1) await _bild(t, '${id}_05');
            await t.tap(find.text('Tipp'));
          }
          await _ruhe(t, 24);
          if (i == 0) await _bild(t, '${id}_06');
        }
        await _ruhe(t, 40);
        await _bild(t, '${id}_07');
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 9));
        return;
      }
      if (s['handgriff'] == 'doppellupe') {
        final zustand = t.state(find.byType(Doppellupe)) as dynamic, spiel = zustand.spiel as DoppellupeSpiel, plan = zustand.plan as Lupenplan, u = zustand.einheit as double;
        await _ruhe(t, 6);
        await _bild(t, '${id}_00');
        final g = await t.startGesture((plan.mitte - Offset(plan.radius * 0.5, 0)) * u);
        await g.moveBy(Offset(-plan.zoom * 0.9 * u, 4));
        await _ruhe(t, 1);
        await _bild(t, '${id}_01');
        await g.up();
        await _ruhe(t, 9);
        // Zwei ganz gewöhnliche Buchstaben.
        for (final (i, x) in spiel.blaetter[0].zeichen.indexed) {
          final k = spiel.blaetter[1].zeichen.indexWhere((y) => y.z == x.z && y.fehler.isEmpty && x.fehler.isEmpty);
          if (k < 0) continue;
          await t.tapAt((zustand.klein(0, i) as Offset) * u);
          await _ruhe(t, 9);
          await _bild(t, '${id}_02');
          await t.tapAt((zustand.klein(1, k) as Offset) * u);
          await _ruhe(t, 30);
          await _bild(t, '${id}_03');
          await t.tapAt(plan.tasten[0].center * u);
          await _ruhe(t, 5);
          break;
        }
        for (var n = 0; n < spiel.paare.length; n++) {
          for (var k = 0; k < 2 && spiel.phase == Lupenphase.sucht; k++) {
            await t.tap(find.text('Tipp'));
            await _ruhe(t, 30);
          }
          await _bild(t, '${id}_${n + 1}a');
          final z = await t.startGesture(plan.knopf(zustand.naht as double) * u);
          for (final (k, x) in const [-0.9, 0.9, 0.1].indexed) {
            await z.moveTo(plan.knopf(plan.weit * x) * u);
            await _ruhe(t, 1);
            if (k < 2) await _bild(t, '${id}_${n + 1}${'bc'[k]}');
          }
          await z.up();
          await t.tap(find.text('Tipp'));
          await _ruhe(t, 7);
          await _bild(t, '${id}_${n + 1}d');
        }
        if (spiel.phase == Lupenphase.liest) {
          await t.tap(find.text('Tipp'));
          await _ruhe(t, 8);
        }
        await _ruhe(t, 16);
        await _bild(t, '${id}_zz');
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 9));
        return;
      }
      if (s['handgriff'] == 'klebelade') {
        final zustand = t.state(find.byType(Klebelade)) as dynamic, spiel = zustand.spiel as KlebeladeSpiel, plan = zustand.plan as Klebeplan, u = zustand.einheit as double;
        await _ruhe(t, 6);
        await _bild(t, '${id}_00');
        await t.tapAt(plan.karte(spiel.haken.indexOf(spiel.stuecke.length - 1)).center * u);
        await _ruhe(t, 3);
        await _bild(t, '${id}_01');
        for (var n = 0; n < spiel.stuecke.length; n++) {
          await t.tapAt(plan.karte(spiel.haken.indexOf(n)).center * u);
          await _ruhe(t, 11);
          final zeigen = n == 0 || n == 2 || n == spiel.stuecke.length - 1;
          if (zeigen) await _bild(t, '${id}_${n + 1}a');
          if (spiel.verkehrt) {
            await t.tapAt(plan.heraus(const Offset(12, 0)) * u);
            await _ruhe(t, 5);
          }
          final g = await t.startGesture(plan.heraus(const Offset(14, 0)) * u);
          for (var k = 0; k < 60 && spiel.ort.abs() > 0.4; k++) {
            // Das alte Band misst mit der echten Uhr, ob jemand reißt.
            await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
            await g.moveBy(Offset(-math.min(0.6, spiel.ort.abs()) * plan.mass * u, 0));
            await t.pump(const Duration(milliseconds: 40));
            if (k == 12 && n == 0) await _bild(t, '${id}_1b');
          }
          await g.up();
          await _ruhe(t, 3);
          if (zeigen) await _bild(t, '${id}_${n + 1}c');
          final m = await t.startGesture(plan.heraus(Klebemaler.klinge) * u);
          await m.moveTo(plan.heraus(const Offset(0, 0)) * u);
          await _ruhe(t, 1);
          if (n == 0) await _bild(t, '${id}_1d');
          await m.moveTo(plan.heraus(const Offset(6, -6)) * u);
          await m.up();
          await _ruhe(t, 2);
          if (n == 0) await _bild(t, '${id}_1e');
          await _ruhe(t, 6);
          if (n == 1) await _bild(t, '${id}_2f');
          final r = await t.startGesture(plan.schlitz * u);
          for (var k = 0; k < 24 && spiel.phase == Klebephase.klebt; k++) {
            await r.moveBy(Offset((k.isEven ? 3 : -3) * plan.mass * u, 0));
            await t.pump(const Duration(milliseconds: 40));
          }
          await r.up();
          await _ruhe(t, 11);
          if (zeigen || n == 3) await _bild(t, '${id}_${n + 1}g');
          for (var k = 0; k < 90 && spiel.phase == Klebephase.spult; k++) {
            await _ruhe(t, 1);
          }
          await _ruhe(t, 4);
        }
        await _ruhe(t, 24);
        await _bild(t, '${id}_zz');
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 9));
        return;
      }
      if (s['handgriff'] == 'zeitraffer') {
        final zustand = t.state(find.byType(Zeitraffer)) as dynamic, spiel = zustand.spiel as ZeitrafferSpiel, plan = zustand.plan as Zeitplan, u = zustand.einheit as double;
        await _ruhe(t, 6);
        await _bild(t, '${id}_00');
        await t.tapAt(plan.uhr * u);
        await _ruhe(t, 8);
        await _bild(t, '${id}_01');
        const halte = {0: [0.4, 0.84], 1: [0.42, 0.6, 0.76], 2: [0.4, 0.86], 3: [0.2, 0.84], 4: [0.16, 0.6], 5: [0.24, 0.7], 6: [0.38, 0.84]};
        for (var n = 0; n < spiel.schritte.length; n++) {
          await _ruhe(t, 20);
          await t.tapAt(plan.karte(spiel.marken.indexOf(n)).center * u);
          await _ruhe(t, 5);
          for (final (k, x) in halte[n]!.indexed) {
            spiel
              ..laeuft = false
              ..ort = n + x;
            await _ruhe(t, 2);
            await _bild(t, '${id}_${n + 1}$k');
          }
          spiel.ort = n + 0.985;
          spiel.laeuft = true;
          await _ruhe(t, 11);
          if (n == 1 || n == 2) await _bild(t, '${id}_${n + 1}9');
        }
        await _ruhe(t, 40);
        await _bild(t, '${id}_zz');
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 9));
        return;
      }
      if (s['handgriff'] == 'kuerzen') {
        final zustand = t.state(find.byType(Kuerzen)) as dynamic, spiel = zustand.spiel as KuerzenSpiel, plan = zustand.plan as Kuerzplan, u = zustand.einheit as double;
        await _ruhe(t, 6);
        await _bild(t, '${id}_00');
        await t.tapAt(plan.zettel(spiel.stapel.indexOf(spiel.saetze.length - 1)).$1.center * u);
        await _ruhe(t, 4);
        await _bild(t, '${id}_01');
        for (var n = 0; n < spiel.saetze.length; n++) {
          await t.tapAt(plan.zettel(spiel.stapel.indexOf(n)).$1.center * u);
          await _ruhe(t, 12);
          if (n == 0) await _bild(t, '${id}_02');
          for (final (k, w) in [...spiel.zuviel].indexed) {
            final r = zustand.wort(w) as Rect, g = await t.startGesture(r.centerLeft * u);
            await g.moveTo(r.center * u);
            await t.pump(const Duration(milliseconds: 50));
            if (n == 0 && k == 4) {
              await _ruhe(t, 3);
              await _bild(t, '${id}_03');
            }
            await g.moveTo(r.centerRight * u);
            await g.up();
            await t.pump(const Duration(milliseconds: 50));
            if (n == 1 && k == 2) {
              await t.tapAt((zustand.wort([for (final (x, w) in spiel.saetze[n].worte.indexed) if (w.kurz != null) x][3]) as Rect).center * u);
              await _ruhe(t, 4);
              await _bild(t, '${id}_04');
              await _ruhe(t, 12);
            }
          }
          await _ruhe(t, 18);
          if (n < 2) await _bild(t, '${id}_1$n');
          for (var k = 0; k < 90 && spiel.phase == Kuerzphase.sagt; k++) {
            await _ruhe(t, 1);
          }
          await _ruhe(t, 14);
          if (n == 3) await _bild(t, '${id}_22');
          if (spiel.phase == Kuerzphase.weg) {
            await _bild(t, '${id}_20');
            for (var k = 0; k < 3; k++) {
              await t.tapAt((plan.apparat - const Offset(0, 6)) * u);
              await _ruhe(t, 3);
            }
            await _bild(t, '${id}_21');
          }
        }
        await _ruhe(t, 45);
        await _bild(t, '${id}_30');
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 9));
        return;
      }
      if (s['handgriff'] == 'drahtschatten') {
        final zustand = t.state(find.byType(Drahtschatten)) as dynamic, spiel = zustand.spiel as DrahtschattenSpiel, plan = zustand.plan as Drahtplan, u = zustand.einheit as double;
        await _ruhe(t, 6);
        await _bild(t, '${id}_00');
        for (final (n, i) in [...spiel.tisch].indexed) {
          await t.tapAt(plan.knaeuel(n) * u);
          await _ruhe(t, 5);
          if (n == 0) await _bild(t, '${id}_01');
          final g = await t.startGesture(plan.licht * u);
          for (var k = 0; k < 40 && !spiel.erkannt.contains(i); k++) {
            final (a, b) = spiel.rest(i);
            await g.moveBy(Offset(-a.clamp(-0.12, 0.12) / 0.046, -b.clamp(-0.12, 0.12) / 0.046) * u);
            await t.pump(const Duration(milliseconds: 50));
            if (n == 0 && k == 7) await _bild(t, '${id}_02');
          }
          await g.up();
          await _ruhe(t, 14);
          await _bild(t, '${id}_1$i');
          await _ruhe(t, 40);
        }
        await _ruhe(t, 16);
        await _bild(t, '${id}_20');
        await t.tapAt((plan.stempel - const Offset(0, 5)) * u);
        await _ruhe(t, 10);
        await _bild(t, '${id}_21');
        for (var k = 0; k < 12 && !spiel.geschafft; k++) {
          for (var n = 0; n < spiel.blatt.length; n++) {
            if (spiel.blatt[n] != n) {
              spiel.ziehe(spiel.blatt.indexOf(n), n);
              break;
            }
          }
          await _ruhe(t, 3);
        }
        await _ruhe(t, 12);
        await t.tapAt((plan.stempel - const Offset(0, 5)) * u);
        await _ruhe(t, 45);
        await _bild(t, '${id}_22');
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 9));
        return;
      }
      if (s['handgriff'] == 'magnettafel') {
        final zustand = t.state(find.byType(Magnettafel)) as dynamic, spiel = zustand.spiel as MagnettafelSpiel, plan = zustand.plan as Tafelplan, u = zustand.einheit as double;
        Offset da(int i) => (zustand.ort(i) as Offset) * u;
        Future<void> haenge(int i, int p, [String? bild]) async {
          final g = await t.startGesture(da(i));
          await t.pump(const Duration(milliseconds: 50));
          await g.moveTo(Offset.lerp(da(i), plan.platz(p).center * u, 0.5)!);
          await t.pump(const Duration(milliseconds: 50));
          await g.moveTo((plan.platz(p).center + Offset(1, plan.zettel.height * 0.4)) * u);
          await _ruhe(t, 5);
          if (bild != null) await _bild(t, '${id}_$bild');
          await g.up();
        }

        await _ruhe(t, 6);
        await _bild(t, '${id}_00');
        final lose = [...spiel.lose];
        await haenge(lose[0], lose[1], '01');
        await _ruhe(t, 10);
        await _bild(t, '${id}_02');
        await _ruhe(t, 14);
        for (final i in lose) {
          await haenge(i, i);
          await _ruhe(t, 6);
          if (i == lose[0]) await _bild(t, '${id}_03');
        }
        await _ruhe(t, 24);
        await _bild(t, '${id}_04');
        for (var k = 0; k < 30 && spiel.tanzt; k++) {
          await _ruhe(t, 6);
          if (k == 1) await _bild(t, '${id}_05');
          if (k == 5) await _bild(t, '${id}_06');
          if (k.isEven) spiel.halte();
        }
        await _ruhe(t, 5);
        await _bild(t, '${id}_07');
        for (final i in [...spiel.lose]) {
          await haenge(i, i);
          await _ruhe(t, 5);
        }
        await _ruhe(t, 45);
        await _bild(t, '${id}_08');
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 9));
        return;
      }
      if (s['handgriff'] == 'protokoll') {
        final zustand = t.state(find.byType(Protokolltippen)) as dynamic, spiel = zustand.spiel as ProtokollSpiel, plan = zustand.plan as Protokollplan, u = zustand.einheit as double;
        Offset platz(int i) => plan.ort(spiel.stapel.indexOf(i)) * u;
        Offset hand(int h) => Offset(plan.x + h * 14 * plan.k, plan.walze + 34 * plan.k) * u;
        await _ruhe(t, 6);
        await _bild(t, '${id}_00');
        await t.tapAt(platz(spiel.saetze.length - 1));
        await _ruhe(t, 3);
        await _bild(t, '${id}_01');
        var gezeigt = <String>{};
        for (var n = 0; n < spiel.saetze.length; n++) {
          await t.tapAt(platz(n));
          await _ruhe(t, 5);
          for (var i = 0; i < 700 && spiel.laeuft; i++) {
            final was = spiel.klemmt > 0 ? 'klemmt' : (spiel.trocken ? 'trocken' : (spiel.amRand ? 'rand' : (spiel.wartetPunkt ? 'punkt' : (i == 14 ? 'tippt$n' : ''))));
            if (was.isNotEmpty && gezeigt.add(was)) {
              if (!was.startsWith('tippt')) await _ruhe(t, 5);
              await _bild(t, '${id}_$was');
            }
            if (spiel.klemmt > 0) {
              final g = await t.startGesture(plan.punkt * u + Offset(0, 10 * u));
              await g.moveBy(Offset(0, 4 * u));
              await g.moveBy(Offset(0, 4 * u));
              await g.up();
            } else if (spiel.trocken) {
              await t.tapAt(plan.spule * u);
            } else if (spiel.amRand) {
              await t.tapAt(Offset(plan.x, plan.walze - 8 * plan.k) * u);
              await _ruhe(t, 3);
            } else if (spiel.wartetPunkt) {
              final g = await t.startGesture(hand(1));
              await _ruhe(t, 8);
              if (gezeigt.add('punkt2')) await _bild(t, '${id}_punkt2');
              await _ruhe(t, 14);
              await g.up();
            } else {
              await t.tapAt(hand(n == 1 && i < 12 ? -1 : spiel.naechste));
              await t.pump(const Duration(milliseconds: 60));
            }
            await t.pump(const Duration(milliseconds: 40));
          }
          await _ruhe(t, 1);
          if (n == spiel.saetze.length - 1) await _bild(t, '${id}_x');
          await _ruhe(t, 9);
          if (n.isOdd || n > 4) await _bild(t, '${id}_${n + 1}d');
        }
        await _ruhe(t, 14);
        await _bild(t, '${id}_y');
        await _ruhe(t, 40);
        await _bild(t, '${id}_zz');
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 9));
        return;
      }
      if (s['handgriff'] == 'diktat') {
        final zustand = t.state(find.byType(Diktat)) as dynamic, spiel = zustand.spiel as DiktatSpiel, plan = zustand.plan as Diktatplan, schrift = zustand.schrift as Diktatschrift, u = zustand.einheit as double;
        Offset platz(int i) => plan.platz(spiel.stapel.indexOf(i)) * u;
        await _ruhe(t, 6);
        await _bild(t, '${id}_00');
        await t.tapAt(platz(spiel.saetze.length - 1));
        await _ruhe(t, 4);
        await _bild(t, '${id}_01');
        for (var n = 0; n < spiel.saetze.length; n++) {
          await t.tapAt(platz(n));
          await _ruhe(t, 9);
          await _bild(t, '${id}_${n + 1}a');
          if (n == 0) {
            await t.tapAt(plan.unten.center * u);
            await _ruhe(t, 1);
            await t.tapAt(plan.unten.center * u);
            await _ruhe(t, 7);
            await _bild(t, '${id}_${n + 1}b');
          }
          if (n == 1) {
            await _ruhe(t, 90);
            await _bild(t, '${id}_${n + 1}c');
          }
          for (var k = 0; k < 400 && spiel.laeuft; k++) {
            if (!spiel.schreibt && spiel.winkt <= 0 && !spiel.ausgeredet) await t.tapAt(plan.unten.center * u);
            await t.pump(const Duration(milliseconds: 50));
          }
          await _ruhe(t, 14);
          await _bild(t, '${id}_${n + 1}d');
          if (n != 1 && spiel.saetze[n].falsch != null) {
            await t.tapAt(schrift.worte[n][spiel.saetze[n].falsch!].center * u);
            await _ruhe(t, 12);
            await _bild(t, '${id}_${n + 1}e');
          }
        }
        await _ruhe(t, 12);
        await _bild(t, '${id}_y');
        await t.tapAt(schrift.worte[1][spiel.saetze[1].falsch!].center * u);
        await _ruhe(t, 5);
        await _bild(t, '${id}_z');
        await _ruhe(t, 50);
        await _bild(t, '${id}_zz');
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 9));
        return;
      }
      if (s['handgriff'] == 'dienst') {
        final zustand = t.state(find.byType(Dienstabend)) as dynamic, spiel = zustand.spiel as DienstSpiel, plan = zustand.plan as Dienstaufteilung, u = zustand.einheit as double;
        Offset da(Offset p) => plan.ausZimmer(p) * u;
        Offset platz(int i) => plan.platz(spiel.blatt.indexOf(i).toDouble()) * u;
        final pc = Platform.environment['GERAET'] == 'pc';
        await _bild(t, '${id}_00');
        await t.tapAt(platz(5));
        await _ruhe(t, 5);
        await _bild(t, '${id}_01');
        for (var n = 0; n < spiel.zeilen.length; n++) {
          await _ruhe(t, n == 4 ? 46 : 20);
          if (n == 4 && !pc) await _bild(t, '${id}_${n + 1}a');
          await t.tapAt(platz(n));
          await _ruhe(t, 16);
          await _bild(t, '${id}_${n + 1}b');
          for (var k = 0; k < spiel.motiv.griffe.length; k++) {
            final halb = spiel.motiv.griffe.length == 1 || !pc;
            switch (spiel.griff) {
              case Traegt(:final von, :final nach, :final leise):
                final f = await t.startGesture(da(von)), m = leise ? 60 : 16;
                for (var i = 1; i <= m; i++) {
                  await f.moveTo(da(Offset.lerp(von, nach, i / m)!));
                  await t.pump(const Duration(milliseconds: 50));
                  if (i == m ~/ 2 && halb) await _bild(t, '${id}_${n + 1}c$k');
                }
                await f.up();
              case Reibt(:final wo):
                final f = await t.startGesture(da(wo.center));
                for (var i = 0; i < 60 && spiel.griffnummer == k; i++) {
                  await f.moveTo(da(wo.center + Offset(12 * math.sin(i * 0.35), 2.0 * math.cos(i * 0.5))));
                  await t.pump(const Duration(milliseconds: 50));
                  if (i == 16 && halb) await _bild(t, '${id}_${n + 1}c$k');
                }
                await f.up();
              case Klopft(:final wo, :final mal):
                for (var i = 0; i < mal; i++) {
                  await t.tapAt(da(wo.center));
                  await _ruhe(t, 2);
                  if (i == 0 && halb) await _bild(t, '${id}_${n + 1}c$k');
                  await _ruhe(t, 7);
                }
              case Wartet():
                final f = await t.startGesture(da(const Offset(30, 26)));
                for (var i = 0; i < 90 && spiel.griffnummer == k && spiel.phase == Dienstphase.tun; i++) {
                  await t.pump(const Duration(milliseconds: 50));
                  if (i == (spiel.motiv == Dienstmotiv.donner ? 40 : 14) && halb) await _bild(t, '${id}_${n + 1}c$k');
                }
                await f.up();
              case Weckt(:final von, :final ziele):
                final f = await t.startGesture(da(von));
                for (final (i, z) in ziele.indexed) {
                  await f.moveTo(da(z + const Offset(0, 6)));
                  await t.pump(const Duration(milliseconds: 50));
                  await f.moveTo(da(z));
                  await _ruhe(t, 3);
                  if (i == 1 && halb) await _bild(t, '${id}_${n + 1}c$k');
                }
                await f.up();
            }
            await t.pump(const Duration(milliseconds: 50));
          }
          await _ruhe(t, 6);
          await _bild(t, '${id}_${n + 1}d');
        }
        await _ruhe(t, 40);
        await _bild(t, '${id}_zz');
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 9));
        return;
      }
      if (s['handgriff'] == 'souffleur') {
        final zustand = t.state(find.byType(Souffleur)) as dynamic, spiel = zustand.spiel as SouffleurSpiel, u = zustand.einheit as double;
        Offset ohr() => (zustand.ohr as Offset) * u;
        Offset platz(int i) => (zustand.plan as Buehnenplan).platz(spiel.stapel.indexOf(i)) * u;
        await _bild(t, '${id}_00');
        Future<void> fluestere(int i, {String? halb}) async {
          final f = await t.startGesture(platz(i));
          await t.pump(const Duration(milliseconds: 50));
          for (var k = 0; k < 200 && spiel.lage == Souffleurlage.wartet; k++) {
            await f.moveTo(ohr());
            await t.pump(const Duration(milliseconds: 50));
            if (k == 22 && halb != null) await _bild(t, '${id}_$halb');
          }
          await f.up();
        }

        for (var n = 0; n < spiel.karten.length; n++) {
          if (n == 0) {
            await t.tapAt(platz(3));
            await _ruhe(t, 2);
          }
          await _ruhe(t, 7);
          // Am großen Bildschirm dauert jedes Bild so lange, dass sonst die Zeit nicht reicht.
          if (Platform.environment['GERAET'] != 'pc') await _bild(t, '${id}_${n + 1}a');
          await _ruhe(t, 9);
          await _bild(t, '${id}_${n + 1}b');
          if (n == 1) {
            await _ruhe(t, 24);
            await _bild(t, '${id}_${n + 1}c');
            await fluestere(4);
            await _ruhe(t, 6);
            await _bild(t, '${id}_${n + 1}d');
            await _ruhe(t, 14);
          }
          if (n == 5) {
            for (final z in ['c', 'd']) {
              await _ruhe(t, 8);
              await _bild(t, '${id}_${n + 1}$z');
            }
          }
          await fluestere(n, halb: '${n + 1}e');
          await _ruhe(t, 10);
          await _bild(t, '${id}_${n + 1}f');
          for (var k = 0; k < 80 && spiel.lage == Souffleurlage.spricht; k++) {
            await t.pump(const Duration(milliseconds: 50));
          }
          if (spiel.lage == Souffleurlage.pause) {
            await _ruhe(t, 12);
            await _bild(t, '${id}_${n + 1}g');
            await t.dragFrom(platz(5), ohr() - platz(5));
            final f = await t.startGesture(ohr());
            await _ruhe(t, 9);
            await f.up();
            await _ruhe(t, 7);
            await _bild(t, '${id}_${n + 1}h');
            for (var k = 0; k < 120 && spiel.lage == Souffleurlage.pause; k++) {
              await t.pump(const Duration(milliseconds: 50));
            }
          }
        }
        await _ruhe(t, 12);
        await _bild(t, '${id}_zz');
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 9));
        return;
      }
      if (s['handgriff'] == 'comic') {
        final zustand = t.state(find.byType(Comicseite)) as dynamic, spiel = zustand.spiel as ComicSpiel, plan = zustand.plan as Comicplan, u = zustand.einheit as double;
        Offset am(Offset p) => (plan.spielt.topLeft + p * (plan.spielt.width / Comicgriff.breit)) * u;
        Future<void> zeig(int i) => t.tapAt(plan.lose[spiel.stapel.indexOf(i)].center * u);
        await _ruhe(t, 8);
        await _bild(t, '${id}_0');
        await zeig(spiel.bilder.length - 1);
        await _ruhe(t, 12);
        await _bild(t, '${id}_0a');
        await t.tap(find.byKey(const Key('comic-kleben')));
        await _ruhe(t, 12);
        await _bild(t, '${id}_0b');
        for (var n = 0; n < spiel.bilder.length; n++) {
          await zeig(n);
          await _ruhe(t, 8);
          await zeig(n);
          await _ruhe(t, 18);
          await _bild(t, '${id}_${n + 1}a');
          final g = spiel.bild.motiv.griff;
          Future<void> halb() => _bild(t, '${id}_${n + 1}b');
          switch (g) {
            case Antippen(:final mal):
              for (var k = 0; k < mal; k++) {
                await t.tapAt(am(const Offset(20, 15)));
                await t.pump(const Duration(milliseconds: 60));
                if (k == mal ~/ 2) await halb();
              }
            case Halten(:final wo):
              final f = await t.startGesture(am(wo.center));
              for (var k = 0; k < 90 && spiel.phase == Comicphase.spielen; k++) {
                await t.pump(const Duration(milliseconds: 50));
                if (k == 26) await halb();
              }
              await f.up();
            case Reiben(:final wo):
              final f = await t.startGesture(am(wo.center));
              for (var k = 0; k < 200 && spiel.phase == Comicphase.spielen; k++) {
                await f.moveTo(am(wo.center + Offset(math.sin(k * 0.5) * 9, math.cos(k * 0.21) * 7)));
                await t.pump(const Duration(milliseconds: 30));
                if (k == 14) await halb();
              }
              await f.up();
            case Fuehren(:final zuege):
              for (final (z, (a, b)) in zuege.indexed) {
                final f = await t.startGesture(am(a));
                for (var k = 1; k <= 40; k++) {
                  await f.moveTo(am(Offset.lerp(a, b, k / 40)!));
                  await t.pump(const Duration(milliseconds: 50));
                  if (z == zuege.length ~/ 2 && k == 20) await halb();
                }
                await f.up();
              }
          }
          await _ruhe(t, 12);
          await _bild(t, '${id}_${n + 1}c');
          for (var k = 0; k < 60 && spiel.phase == Comicphase.schauen; k++) {
            await t.pump(const Duration(milliseconds: 50));
          }
          await _ruhe(t, 14);
          if (n == 2) await _bild(t, '${id}_${n + 1}d');
        }
        for (var k = 0; k < 60 && !spiel.fertig; k++) {
          await t.pump(const Duration(milliseconds: 50));
        }
        await _ruhe(t, 10);
        await _bild(t, '${id}_9');
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 9));
        return;
      }
      if (s['handgriff'] == 'knuell') {
        final zustand = t.state(find.byType(Knuellpapiere)) as dynamic, spiel = zustand.spiel as KnuellSpiel, plan = zustand.plan as Knuellplan, u = zustand.einheit as double;
        Future<void> zieh(Offset a, Offset b, [int n = 16]) async {
          final g = await t.startGesture(a * u);
          for (var i = 1; i <= n; i++) {
            await g.moveTo(Offset.lerp(a, b, i / n)! * u);
            await t.pump(const Duration(milliseconds: 25));
          }
          await g.up();
        }

        await _ruhe(t, 8);
        await _bild(t, '${id}_0');
        for (var n = 0; n < spiel.blaetter.length; n++) {
          final i = n == 0 ? spiel.blaetter.length - 1 : n - 1, b = spiel.blaetter[i], m = plan.mitte;
          await t.tapAt(plan.platz(spiel.plaetze.indexOf(i)) * u);
          await _ruhe(t, 8);
          if (n == 0) {
            for (var k = 0; k < 64; k++) {
              await t.pump(const Duration(milliseconds: 50));
            }
            await _bild(t, '${id}_0p');
          }
          for (var k = 0; spiel.phase == Knuellphase.ziehen; k++) {
            await zieh(m, m + Offset.fromDirection(k * 2.0, plan.blatt.width * 0.3), n == 1 && k == 0 ? 2 : 16);
            if (k == 1 && n < 2) await _bild(t, '${id}_${n}a');
          }
          await _ruhe(t, 2);
          if (n < 3) await _bild(t, '${id}_${n}b');
          for (var k = 0; spiel.phase == Knuellphase.glaetten && k < 40; k++) {
            await zieh(m, m + Offset(math.cos(k * 0.7) * plan.blatt.width * 0.52, math.sin(k * 0.7) * plan.blatt.height * 0.52));
            if (n < 3 && k == 3) await _bild(t, '${id}_${n}c');
          }
          await _ruhe(t, 8);
          if (n < 3) await _bild(t, '${id}_${n}d');
          if (b.fremd) {
            await t.tapAt(m * u);
          } else {
            if (n == 2) {
              await t.tapAt((m + plan.zeilen[i].saetze[b.saetze.indexWhere((s) => !s.stimmt)].first.center) * u);
              await _ruhe(t, 6);
              await _bild(t, '${id}_${n}e');
            }
            await t.tapAt((m + plan.zeilen[i].saetze[b.saetze.indexWhere((s) => s.stimmt)].first.center) * u);
          }
          await _ruhe(t, 3);
          if (n < 3) await _bild(t, '${id}_${n}f');
          await _ruhe(t, 10);
        }
        await _ruhe(t, 12);
        await _bild(t, '${id}_7');
        for (var i = 0; i < spiel.folge.length; i++) {
          spiel
            ..halte(i, i)
            ..stelle();
        }
        spiel
          ..halte(3, 2)
          ..stelle();
        await _ruhe(t, 6);
        await t.tap(find.byKey(const Key('knuell-lies')));
        for (var k = 0; k < 400 && spiel.stockt == null; k++) {
          await t.pump(const Duration(milliseconds: 50));
        }
        await _ruhe(t, 3);
        await _bild(t, '${id}_8');
        spiel
          ..halte(2, 2)
          ..stelle();
        await _ruhe(t, 6);
        await t.tap(find.byKey(const Key('knuell-lies')));
        for (var k = 0; k < 400 && !spiel.fertig; k++) {
          await t.pump(const Duration(milliseconds: 50));
        }
        await _ruhe(t, 3);
        await _bild(t, '${id}_9');
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 7));
        return;
      }
      if (s['handgriff'] == 'blitz') {
        final zustand = t.state(find.byType(Blitzkamera)) as dynamic, spiel = zustand.spiel as BlitzSpiel, plan = zustand.plan as Blitzplan, u = zustand.einheit as double;
        await _ruhe(t, 10);
        await _bild(t, '${id}_0');
        await t.tap(find.byKey(const Key('blitz-los')));
        Future<void> bis(bool Function() w) async {
          for (var k = 0; k < 900 && !w(); k++) {
            await t.pump(const Duration(milliseconds: 50));
          }
        }

        bool offen() => spiel.jetzt != null && !spiel.fotos.containsKey(spiel.jetzt) && spiel.lade >= 1 && spiel.stand(spiel.jetzt!, spiel.zeit).gut;
        Vorbeistand s_() => spiel.stand(spiel.jetzt!, spiel.zeit);
        await bis(() => spiel.zeit > 2.2);
        await _bild(t, '${id}_1');
        await t.tapAt(plan.suppe * u);
        await t.pump(const Duration(milliseconds: 260));
        await _bild(t, '${id}_2');
        for (var n = 0; n < 9 && !spiel.geschafft; n++) {
          await bis(() => spiel.geschafft || offen() || n == 3 && spiel.jetzt == 3 && spiel.zeit > 4.2 && spiel.lade >= 1 || spiel.jetzt == 4 && n == 4 && spiel.zeit > 2.6 && spiel.lade >= 1);
          if (spiel.geschafft) break;
          await t.pump(const Duration(milliseconds: 50));
          await t.pump(const Duration(milliseconds: 50));
          await _bild(t, '${id}_3$n');
          await t.tapAt(plan.brust(s_()) * u);
          await t.pump(const Duration(milliseconds: 50));
          for (var k = 0; k < 6; k++) {
            await t.pump(const Duration(milliseconds: 50));
          }
          await _bild(t, '${id}_4$n');
          for (var k = 0; k < 14; k++) {
            await t.pump(const Duration(milliseconds: 50));
          }
          if (n == 0) await _bild(t, '${id}_5');
        }
        await bis(() => spiel.geschafft);
        await _ruhe(t, 12);
        await _bild(t, '${id}_6');
        await bis(() => spiel.fertig);
        await _ruhe(t, 6);
        await _bild(t, '${id}_7');
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 7));
        return;
      }
      if (s['handgriff'] == 'kette') {
        final zustand = t.state(find.byType(Menschenkette)) as dynamic, spiel = zustand.spiel as KettenSpiel, plan = zustand.plan as Kettenplan, u = zustand.einheit as double;
        Offset an(int platz) => (plan.platz(platz) - Offset(0, 14 * plan.mass)) * u;
        await _ruhe(t, 10);
        await _bild(t, '${id}_0');
        for (var i = 0; i < spiel.glieder.length; i++) {
          await t.tapAt(an(i));
          await _ruhe(t, 12);
          if (i == 0 || i == 4) await _bild(t, '${id}_1$i');
        }
        Future<void> stelle(int glied, int platz, [String? name]) async {
          final g = await t.startGesture(an(spiel.folge.indexOf(glied)));
          await _ruhe(t, 2);
          await g.moveTo((an(spiel.folge.indexOf(glied)) + an(platz)) / 2 - Offset(0, 6 * u));
          await _ruhe(t, 5);
          if (name != null) await _bild(t, name);
          await g.moveTo(an(platz));
          await _ruhe(t, 12);
          await g.up();
          await _ruhe(t, 14);
        }

        // Vorn stimmt es bis zum Vierten, dahinter nicht.
        for (var i = 0; i < 3; i++) {
          if (spiel.folge[i] != i) await stelle(i, i, i == 1 ? '${id}_2' : null);
        }
        if (spiel.folge[3] == 3) await stelle(4, 3);
        await t.tap(find.byKey(const Key('kette-anpacken')));
        await _ruhe(t, 26);
        await _bild(t, '${id}_3');
        await _ruhe(t, 20);
        await _bild(t, '${id}_4');
        for (var i = spiel.fest; i < spiel.glieder.length; i++) {
          if (spiel.folge[i] != i) await stelle(i, i);
        }
        await t.tap(find.byKey(const Key('kette-anpacken')));
        for (var k = 0; k < 200 && !spiel.geschafft; k++) {
          await _ruhe(t, 1);
        }
        await _ruhe(t, 16);
        await _bild(t, '${id}_5');
        await _ruhe(t, 18);
        await _bild(t, '${id}_6');
        await _ruhe(t, 40);
        await _bild(t, '${id}_7');
        await t.pumpWidget(const SizedBox());
        return;
      }
      if (s['handgriff'] == 'kasse') {
        final zustand = t.state(find.byType(Kasse)) as dynamic, spiel = zustand.spiel as KasseSpiel, plan = zustand.plan as Kassenplan, u = zustand.einheit as double;
        await _ruhe(t, 4);
        await _bild(t, '${id}_0');
        for (var i = 0; i < spiel.haufen.length; i++) {
          await t.tapAt(plan.topfOrt(i) * u);
          await _ruhe(t, 24);
          await _bild(t, '${id}_${i + 1}');
          // Im Zickzack über das Tuch.
          final r = plan.tuch, g = await t.startGesture(r.topLeft * u);
          var k = 0;
          for (var y = r.top + 2; y < r.bottom + 3; y += 3.4, k++) {
            await g.moveTo(Offset(k.isEven ? r.right : r.left, y) * u);
            await _ruhe(t, 2);
            if (i == 0 && k == 4) await _bild(t, '${id}_wisch');
          }
          await g.up();
          await _ruhe(t, 14);
          final falsch = spiel.haufen[i].falsch;
          await _bild(t, '${id}_brett$i');
          falsch == null ? await t.tap(find.byKey(const Key('kasse-stimmt'))) : await t.tapAt(plan.inRinne(falsch, 1) * u);
          await _ruhe(t, 8);
          if (i == 0 || falsch != null) await _bild(t, '${id}_urteil$i');
          await _ruhe(t, 90);
        }
        if (spiel.phase == Kassenphase.gehen) {
          await _bild(t, '${id}_gang');
          for (final i in [0, spiel.gaenger.indexWhere((g) => g.hat)]) {
            await t.tapAt((plan.steht(i) - Offset(0, 20 * plan.gross)) * u);
            await _ruhe(t, 37);
            await _bild(t, '${id}_geht$i');
            await t.tap(find.byKey(const Key('kasse-schuh')));
            await _ruhe(t, 12);
            await _bild(t, '${id}_sohle$i');
            if (!spiel.gaenger[i].hat) await _ruhe(t, 80);
          }
          final g = await t.startGesture(plan.klebestelle * u);
          for (var k = 1; k < 30; k++) {
            await g.moveTo((plan.klebestelle + const Offset(1, 0.6) * k.toDouble()) * u);
            await _ruhe(t, 1);
            if (k == 14) await _bild(t, '${id}_zug');
          }
          await g.up();
          await _ruhe(t, 30);
          await _bild(t, '${id}_ab');
        }
        await t.pumpWidget(const SizedBox());
        return;
      }
      if (s['handgriff'] == 'pantomime') {
        final zustand = t.state(find.byType(Pantomime)) as dynamic, spiel = zustand.spiel as PantomimenSpiel, plan = zustand.plan as Eckenplan, u = zustand.einheit as double;
        Future<void> halte(String id) async {
          await t.tapAt(plan.platz(spiel.karten.indexWhere((k) => k.id == id)) * u);
          await _ruhe(t, 5);
        }

        await _ruhe(t, 16);
        await _bild(t, '${id}_0');
        await halte(spiel.karten.firstWhere((k) => k.id != spiel.runde.id).id);
        await _bild(t, '${id}_1');
        await _ruhe(t, 8);
        await _bild(t, '${id}_2');
        for (var n = 0; n < spiel.runden.length; n++) {
          while (zustand.lage == Mimenlage.schaut || zustand.lage == Mimenlage.urteilt) {
            await _ruhe(t, 1);
          }
          await _ruhe(t, 40);
          await _bild(t, '${id}_${3 + n * 2}');
          await halte(spiel.runde.id);
          await _ruhe(t, 8);
          await _bild(t, '${id}_${4 + n * 2}');
          while (zustand.lage == Mimenlage.schaut || zustand.lage == Mimenlage.jubelt) {
            await _ruhe(t, 1);
          }
        }
        await t.pumpWidget(const SizedBox());
        return;
      }
      if (s['handgriff'] == 'hoerfolge') {
        final zustand = t.state(find.byType(BilderOrdnen)) as dynamic, spiel = zustand.spiel as BilderreiheSpiel, plan = zustand.plan as Reihenplan, u = zustand.einheit as double;
        if (spiel.vorspiel) {
          while (spiel.hoert?.stelle != 1 || spiel.hoert!.bis < 0.4) {
            await _ruhe(t, 1);
          }
          await _bild(t, '${id}_0');
          while (spiel.laeuft) {
            await _ruhe(t, 1);
          }
        }
        await _ruhe(t, 6);
        await _bild(t, '${id}_1');
        for (var i = 0; i < spiel.bilder.length; i++) {
          await t.tapAt(plan.platz(spiel.folge.indexOf(i)) * u);
          await _ruhe(t, 7);
          if (i == 2) await _bild(t, '${id}_2');
          await _ruhe(t, 28);
        }
        await _bild(t, '${id}_3');
        final von = plan.platz(spiel.folge.indexOf(0)), g = await t.startGesture(von * u);
        for (var k = 0.2; k <= 1.01; k += 0.2) {
          await g.moveTo(Offset.lerp(von, plan.platz(0), k)! * u);
          await _ruhe(t, 1);
        }
        await g.up();
        await _ruhe(t, 8);
        await t.tap(find.byKey(const Key('bilder-pruefen')));
        while (spiel.laeuft) {
          await _ruhe(t, 1);
        }
        await _ruhe(t, 2);
        await _bild(t, '${id}_4');
        for (var i = 0; i < spiel.bilder.length; i++) {
          spiel
            ..halte(i, i)
            ..lege();
        }
        await _ruhe(t, 14);
        await t.tap(find.byKey(const Key('bilder-pruefen')));
        while (spiel.hoert?.stelle != 3) {
          await _ruhe(t, 1);
        }
        await _ruhe(t, 5);
        await _bild(t, '${id}_5');
        while (!spiel.fertig) {
          await _ruhe(t, 1);
        }
        await _ruhe(t, 20);
        await _bild(t, '${id}_6');
        await t.pumpWidget(const SizedBox());
        return;
      }
      if (s['handgriff'] == 'bilderreihe') {
        final zustand = t.state(find.byType(BilderOrdnen)) as dynamic, spiel = zustand.spiel as BilderreiheSpiel, plan = zustand.plan as Reihenplan, u = zustand.einheit as double;
        await _ruhe(t, 6);
        await _bild(t, '${id}_1');
        for (var i = 0; i < spiel.bilder.length; i++) {
          await t.tapAt(plan.platz(spiel.folge.indexOf(i)) * u);
          await _ruhe(t, 12);
          await _bild(t, '${id}_nah$i');
          await t.tapAt(plan.mitte * u);
          await _ruhe(t, 8);
        }
        final von = plan.platz(spiel.folge.indexOf(0)), g = await t.startGesture(von * u);
        for (var k = 0.2; k < 0.9; k += 0.1) {
          await g.moveTo(Offset.lerp(von, plan.platz(0), k)! * u);
          await _ruhe(t, 1);
        }
        await _bild(t, '${id}_2');
        await g.moveTo(plan.platz(0) * u);
        await g.up();
        await _ruhe(t, 10);
        await t.tap(find.byKey(const Key('bilder-pruefen')));
        await _ruhe(t, 10);
        for (var i = 0; i < spiel.bilder.length; i++) {
          spiel
            ..halte(i, i)
            ..lege();
        }
        await _ruhe(t, 14);
        await _bild(t, '${id}_3');
        await t.tap(find.byKey(const Key('bilder-pruefen')));
        await _ruhe(t, 24);
        await _bild(t, '${id}_4');
        await t.pumpWidget(const SizedBox());
        return;
      }
      if (s['handgriff'] == 'waage') {
        final zustand = t.state(find.byType(Teppichwaage)) as dynamic, spiel = zustand.spiel as WaageSpiel, plan = zustand.plan as Waageplan, u = zustand.einheit as double;
        await _ruhe(t, 12);
        await _bild(t, '${id}_1');
        var n = 2;
        final g = await t.startGesture(plan.her(plan.wartet(0)) * u);
        for (var k = 0.1; k < 0.8; k += 0.1) {
          await g.moveTo(plan.her(Offset.lerp(plan.wartet(0), plan.platz, k)!) * u);
          await _ruhe(t, 1);
        }
        await _bild(t, '${id}_${n++}');
        await g.moveTo(plan.her(plan.platz) * u);
        await g.up();
        await _ruhe(t, 14);
        await _bild(t, '${id}_${n++}');
        for (final i in [0, spiel.luegt]) {
          if (spiel.auf != i) await t.tapAt(plan.her(plan.wartet(i)) * u);
          await _ruhe(t, 6);
          spiel
            ..stelleZehner(spiel.last ~/ 10)
            ..stelleEiner(spiel.last % 10);
          await _ruhe(t, 50);
          await _bild(t, '${id}_${n++}');
        }
        await t.tap(find.byKey(const Key('waage-urteil')));
        await _ruhe(t, 6);
        await _bild(t, '${id}_${n++}');
        await t.pumpWidget(const SizedBox());
        return;
      }
      if (s['handgriff'] == 'tasten') {
        final zustand = t.state(find.byType(UhrErtasten)) as dynamic, spiel = zustand.spiel as TastenSpiel, plan = zustand.plan as Tastplan, u = zustand.einheit as double;
        var n = 2;
        for (var i = 0; i < spiel.uhren.length; i++) {
          final g = await t.startGesture((plan.uhr + Offset(0, -plan.r * 0.9)) * u);
          for (var w = 0.0; w < 7.2; w += 0.12) {
            await g.moveTo((plan.uhr + Offset(math.sin(w), -math.cos(w)) * plan.r * (w > 6.3 ? 0.5 : 0.84)) * u);
            await t.pump(const Duration(milliseconds: 50));
          }
          await _bild(t, '${id}_${n++}');
          for (final w in [Tastuhr.kurz(spiel.uhr.minuten), Tastuhr.lang(spiel.uhr.minuten)]) {
            for (var k = 0.0; k < 0.8; k += 0.05) {
              await g.moveTo((plan.uhr + Offset(math.sin(w + spiel.uhr.dreh), -math.cos(w + spiel.uhr.dreh)) * plan.r * k) * u);
              await t.pump(const Duration(milliseconds: 40));
            }
          }
          await g.up();
          await _ruhe(t, 2);
          await _bild(t, '${id}_${n++}');
          spiel.stelle(spiel.uhr.minuten - spiel.gestellt - 15);
          await _ruhe(t, 2);
          await t.tap(find.byKey(const Key('handgriff-tipp')), warnIfMissed: false);
          await _ruhe(t, 4);
          await _bild(t, '${id}_${n++}');
          spiel.stelle(15);
          await t.tap(find.byKey(const Key('tasten-pruefen')));
          await _ruhe(t, 9);
          await _bild(t, '${id}_${n++}');
          for (var k = 0; k < 40; k++) {
            await t.pump(const Duration(milliseconds: 60));
          }
        }
        await t.pumpWidget(const SizedBox());
        return;
      }
      if (s['handgriff'] == 'sicherungen') {
        final zustand = t.state(find.byType(Sicherungskasten)) as dynamic, spiel = zustand.spiel as SicherungenSpiel, plan = zustand.plan as Kastenplan, u = zustand.einheit as double;
        await t.tapAt(plan.schalter(0) * u);
        await _ruhe(t, 8);
        await t.tapAt(plan.schalter(1) * u);
        await _ruhe(t, 8);
        await _bild(t, '${id}_2');
        await t.tapAt(plan.schalter(4) * u);
        for (var i = 0; i < 100 && spiel.heil; i++) {
          await t.pump(const Duration(milliseconds: 40));
        }
        await t.pump(const Duration(milliseconds: 120));
        await _bild(t, '${id}_3');
        await _ruhe(t, 12);
        await _bild(t, '${id}_4');
        for (final i in [1, 4]) {
          await t.tapAt(plan.schalter(i) * u);
        }
        spiel.drehe(2.2);
        await _ruhe(t, 2);
        await _bild(t, '${id}_5');
        spiel.drehe(9);
        for (final i in spiel.loesung) {
          if (!spiel.an[i]) await t.tapAt(plan.schalter(i) * u);
          await _ruhe(t, 3);
        }
        await _ruhe(t, 40);
        await _bild(t, '${id}_6');
        await t.pumpWidget(const SizedBox());
        return;
      }
      if (s['handgriff'] == 'kurve') {
        final zustand = t.state(find.byType(KurveLesen)) as dynamic, spiel = zustand.spiel as KurvenSpiel, plan = zustand.plan as Schreiberplan, u = zustand.einheit as double;
        var n = 2;
        for (final m in spiel.gesucht) {
          spiel.ziehe(spiel.bis - m.mitte - (plan.papier.center.dy - plan.nadel) / plan.stunde - spiel.rolle);
          await _ruhe(t, 1);
          await t.tapAt(Offset(plan.x(spiel.wert(m.mitte)), plan.y(m.mitte, spiel)) * u);
          await _ruhe(t, 6);
          await _bild(t, '${id}_${n++}');
        }
        await _ruhe(t, 20);
        await _bild(t, '${id}_${n++}');
        await t.pumpWidget(const SizedBox());
        return;
      }
      if (s['handgriff'] == 'tragen') {
        final zustand = t.state(find.byType(TorteTragen)) as dynamic, spiel = zustand.spiel as TragenSpiel;
        await t.tapAt(t.getCenter(find.byKey(const Key('tragen-flaeche'))));
        var n = 2, nummer = -1;
        for (var i = 0; i < 1500 && !spiel.fertig; i++) {
          // Einmal darf sie rutschen, damit man auch das sieht.
          spiel.kippe(spiel.nummer == 4 && spiel.gerutscht == 0 ? 0.6 : -spiel.x * 1.5 - spiel.tempo * 0.5);
          await t.pump(const Duration(milliseconds: 40));
          if (spiel.halt > 1.0 && spiel.halt < 1.05) await _bild(t, '${id}_rutscht');
          if (spiel.nummer != nummer && spiel.lauf > (spiel.jetzt?.art == Wegstueck.tuer || spiel.jetzt?.art == Wegstueck.beine ? 0.3 : 0.42)) {
            nummer = spiel.nummer;
            await _bild(t, '${id}_${n++}');
          }
        }
        await _ruhe(t, 5);
        await _bild(t, '${id}_${n++}');
        await t.pumpWidget(const SizedBox());
        return;
      }
      if (s['handgriff'] == 'trocknen') {
        final o = t.getCenter(find.byKey(const Key('trocknen-flaeche')));
        await t.tapAt(o);
        // Wer nur zusieht, dem brennt er an.
        await _ruhe(t, 190);
        await _bild(t, '${id}_2');
        for (var n = 3, i = 0; i < 60 && find.byKey(const Key('trocknen-fertig')).evaluate().isEmpty; i++) {
          final g = await t.startGesture(o);
          for (var k = 0; k < 8; k++) {
            await g.moveBy(const Offset(7, 0));
            await t.pump(const Duration(milliseconds: 40));
          }
          await g.up();
          await _ruhe(t, 5);
          if (i % 9 == 2 && n < 6) await _bild(t, '${id}_${n++}');
        }
        await _ruhe(t, 10);
        await _bild(t, '${id}_6');
        await t.pumpWidget(const SizedBox());
        return;
      }
      if (s['handgriff'] == 'zwerge') {
        final zustand = t.state(find.byType(Zwergenregal)) as dynamic, spiel = zustand.spiel as ZwergeSpiel, u = zustand.einheit as double;
        await t.tapAt(spiel.zwerge[(spiel.stapel.first + 1) % spiel.gesamt].ort.center * u);
        await _ruhe(t, 3);
        await _bild(t, '${id}_2');
        final g = await t.startGesture(spiel.brett.center * u);
        for (var i = 0; i < 8; i++) {
          await g.moveBy((spiel.zwerge[spiel.stapel.first].ort.center - spiel.brett.center) * u / 8.0);
          await _ruhe(t, 2);
        }
        await _bild(t, '${id}_3');
        await g.up();
        await _ruhe(t, 10);
        for (var i = 0; !spiel.geschafft && i < 20; i++) {
          if (i == 5) {
            await t.tap(find.byKey(const Key('handgriff-tipp')));
            await _ruhe(t, 12);
            await _bild(t, '${id}_4');
          }
          await t.tapAt(spiel.zwerge[spiel.stapel.first].ort.center * u);
          await _ruhe(t, 8);
        }
        await _ruhe(t, 50);
        await _bild(t, '${id}_5');
        await t.pumpWidget(const SizedBox());
        return;
      }
      if (s['handgriff'] == 'bilderschrift') {
        final f = find.byKey(const Key('bilderschrift-flaeche')), g = await t.startGesture(t.getCenter(f));
        for (var i = 0; i < 6; i++) {
          await g.moveBy(const Offset(9, 12));
          await _ruhe(t, 3);
        }
        await _bild(t, '${id}_2');
        await g.up();
        await t.tap(find.byKey(const Key('handgriff-tipp')), warnIfMissed: false);
        await _ruhe(t, 40);
        await _bild(t, '${id}_3');
        for (final o in bilderschriftZiele(t)) {
          final w = await t.startGesture(o - const Offset(24, 0));
          for (var i = 0; i < 14; i++) {
            await w.moveBy(Offset(i.isEven ? 48 : -48, 4 - (i % 3) * 4));
            await t.pump(const Duration(milliseconds: 40));
          }
          await w.up();
          await t.tapAt(o);
          await _ruhe(t, 20);
        }
        await _bild(t, '${id}_4');
        await _ruhe(t, 30);
        await t.pumpWidget(const SizedBox());
        return;
      }
      if (s['handgriff'] == 'zwinkern') {
        final o = t.getCenter(find.byKey(const Key('zwinkern-flaeche')));
        await t.tapAt(o);
        await t.pump(const Duration(milliseconds: 40));
        await t.pump(const Duration(milliseconds: 40));
        await t.pump(const Duration(milliseconds: 40));
        await _bild(t, '${id}_2');
        await _ruhe(t, 100);
        await _bild(t, '${id}_3');
        await _ruhe(t, 55);
        await _bild(t, '${id}_4');
        for (var i = 0, n = 5; i < 60 && find.byKey(const Key('zwinkern-fertig')).evaluate().isEmpty; i++) {
          if (find.byKey(const Key('handgriff-tipp')).evaluate().isNotEmpty) await t.tap(find.byKey(const Key('handgriff-tipp')), warnIfMissed: false);
          await _ruhe(t, 50);
          if (i > 7 && n < 10) await _bild(t, '${id}_${n++}');
        }
        await _bild(t, '${id}_10');
        await t.pumpWidget(const SizedBox());
        return;
      }
      if (s['handgriff'] == 'einschenken') {
        for (var i = 0; i < 9 && find.byKey(const Key('handgriff-tipp')).evaluate().isNotEmpty; i++) {
          await t.tap(find.byKey(const Key('handgriff-tipp')), warnIfMissed: false);
          await _ruhe(t, 34);
          if (i == 0) await _bild(t, '${id}_2');
          await _ruhe(t, 110);
          if (i == 0) await _bild(t, '${id}_3');
        }
        await _bild(t, '${id}_4');
        await t.pumpWidget(const SizedBox());
        return;
      }
      if (s['handgriff'] == 'regler') {
        await t.tap(find.byKey(const Key('handgriff-tipp')), warnIfMissed: false);
        await _ruhe(t, 60);
        await _bild(t, '${id}_2');
        for (var i = 0; i < 20 && find.byKey(const Key('regler-fertig')).evaluate().isEmpty; i++) {
          await _ruhe(t, 50);
          if (i == 5) await _bild(t, '${id}_3');
        }
        await _bild(t, '${id}_4');
        await t.pumpWidget(const SizedBox());
        return;
      }
      if (s['handgriff'] == 'giessen') {
        final zustand = t.state(find.byType(Giessen)) as dynamic, spiel = zustand.spiel as GiessSpiel, plan = zustand.plan as Topfplan, u = zustand.einheit as double;
        await _ruhe(t, 10);
        await _bild(t, '${id}_1');
        final g = await t.startGesture(plan.ort(const Offset(0.3, 0.35)) * u);
        for (var i = 0; !spiel.satt && i < 500; i++) {
          await g.moveTo(plan.ort(Offset.fromDirection(0.4 + i * 0.035, 0.6)) * u);
          await t.pump(const Duration(milliseconds: 40));
          if (i == 40 || i == 120) await _bild(t, '${id}_${i == 40 ? 2 : 3}');
        }
        await g.up();
        await _ruhe(t, 40);
        await _bild(t, '${id}_4');
        for (final f in spiel.funde) {
          await t.tapAt(plan.griff(f).center * u);
          await _ruhe(t, 12);
          await t.tap(find.byKey(const Key('handgriff-knopf')), warnIfMissed: false);
          await _ruhe(t, 12);
        }
        await _ruhe(t, 40);
        await _bild(t, '${id}_5');
        await t.pumpWidget(const SizedBox());
        return;
      }
      if (s['handgriff'] == 'schleifen') {
        for (var i = 0; i < 12 && find.byKey(const Key('handgriff-tipp')).evaluate().isNotEmpty; i++) {
          await t.tap(find.byKey(const Key('handgriff-tipp')), warnIfMissed: false);
          await _ruhe(t, 55);
          if (i < 2) await _bild(t, '${id}_${i + 2}');
          await _ruhe(t, 45);
        }
        await _ruhe(t, 30);
        await _bild(t, '${id}_4');
        await t.pumpWidget(const SizedBox());
        return;
      }
      if (s['handgriff'] == 'aufschneiden') {
        for (var k = 1; k <= 3; k++) {
          await t.tap(find.byKey(const Key('handgriff-tipp')), warnIfMissed: false);
          await _ruhe(t, k == 2 ? 20 : 90);
          if (k == 2) await _bild(t, '${id}_2');
        }
        await _ruhe(t, 12);
        await _bild(t, '${id}_3');
        await _ruhe(t, 60);
        await _bild(t, '${id}_4');
      }
      if (s['handgriff'] == 'gluehbirnen') {
        for (final (n, bild) in const [(3, 2), (3, 3)]) {
          for (var k = 0; k < n; k++) {
            await t.tap(find.byKey(const Key('handgriff-tipp')), warnIfMissed: false);
            await _ruhe(t, 34);
          }
          await _ruhe(t, 40);
          await _bild(t, '${id}_$bild');
        }
      }
      if (s['handgriff'] == 'blindekuh') {
        // Im Kreis gehen, bis jemand am Ärmel hängt, dann horchen und raten.
        final feld = find.byKey(const Key('kuh-feld')), r = t.getRect(feld);
        final z = await t.startGesture(r.center);
        for (var i = 0; i < 400 && feld.evaluate().isNotEmpty; i++) {
          await z.moveTo(r.center + Offset(math.cos(i / 26) * r.width * 0.3, math.sin(i / 26) * r.height * 0.24));
          await t.pump(const Duration(milliseconds: 40));
          if (i == 30 || i == 70) await _bild(t, '${id}_${i == 30 ? 2 : 3}');
        }
        await z.up();
        await _ruhe(t);
        await _bild(t, '${id}_4');
        await t.tap(find.byKey(const Key('handgriff-tipp')), warnIfMissed: false);
        await _ruhe(t, 20);
        await _bild(t, '${id}_5');
        for (var i = 0; i < 9 && find.byKey(const Key('kuh-haende')).evaluate().isNotEmpty; i++) {
          await t.tap(find.byKey(const Key('handgriff-tipp')), warnIfMissed: false);
          await _ruhe(t, 6);
          final frei = find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('kuh-') && w.key != const Key('kuh-haende'));
          if (i > 5) await t.tap(frei.at(i - 6), warnIfMissed: false);
        }
        await _ruhe(t, 20);
        await _bild(t, '${id}_6');
      }
      if (s['handgriff'] == 'tischordnung') {
        for (final (n, bild) in const [(4, 2), (12, 3)]) {
          for (var k = 0; k < n && find.byKey(const Key('handgriff-tipp')).evaluate().isNotEmpty; k++) {
            await t.tap(find.byKey(const Key('handgriff-tipp')), warnIfMissed: false);
            await _ruhe(t, 12);
          }
          await _bild(t, '${id}_$bild');
        }
      }
      if (s['handgriff'] == 'wenden') {
        for (var i = 0; i < (s['karten']! as List).length; i++) {
          final karte = find.byKey(ValueKey('karte-$i'));
          await t.timedDrag(karte, const Offset(200, 0), const Duration(milliseconds: 300), warnIfMissed: false);
          await _ruhe(t, 30);
          if (i == 0) await _bild(t, '${id}_2');
          await t.tapAt(const Offset(8, 200));
          await _ruhe(t, 20);
        }
        await _bild(t, '${id}_3');
      }

      // Aufgaben zum Anfassen: nur ansehen, gespielt werden sie in ihren eigenen Bögen.
      if (!const {'reihe', 'faeden', 'stempel', 'zahlenschloss', 'scheibe'}.contains(s['handgriff'])) return t.pump(const Duration(seconds: 20));

      Finder zettel(int i) => find.byKey(ValueKey('zettel-$i'));
      final n = (s['links'] as List? ?? const []).length;
      if (s['handgriff'] case 'zahlenschloss' || 'scheibe') {
        for (var k = 0; k < 5; k++) {
          await t.tap(find.byKey(const Key('handgriff-tipp')));
          await _ruhe(t, k < 4 ? 2 : 3);
        }
        await _bild(t, '${id}_2');
        for (var k = 0; k < 3; k++) {
          await t.tap(find.byKey(const Key('handgriff-tipp')));
          await _ruhe(t);
        }
        await t.tap(find.byKey(const Key('handgriff-pruefen')));
        await _ruhe(t, 18);
        await _bild(t, '${id}_3');
        return t.pump(const Duration(seconds: 20));
      }
      if (s['handgriff'] == 'stempel') {
        for (final i in s['loesung']! as List) {
          await t.tap(zettel(i as int), warnIfMissed: false);
          await _ruhe(t, i == (s['loesung']! as List).last ? 3 : 14);
        }
        await _bild(t, '${id}_2');
      } else {
        final (von, nach) = s['handgriff'] == 'reihe' ? (zettel(0), zettel(2)) : (zettel(0), zettel(n));
        if (n > 1) {
          await t.tap(zettel(1), warnIfMissed: false);
          await t.tap(zettel(n + 1), warnIfMissed: false);
        }
        final g = await t.startGesture(t.getCenter(von));
        await _ruhe(t, 6);
        for (var k = 1; k <= 8; k++) {
          await g.moveTo(Offset.lerp(t.getCenter(von), t.getCenter(nach), k / 12)! + const Offset(12, 0));
          await t.pump(const Duration(milliseconds: 30));
        }
        await _bild(t, '${id}_2');
        await g.up();
      }
      await _ruhe(t);
      for (var k = 0; k < 9 && s['handgriff'] != 'stempel'; k++) {
        await t.tap(find.byKey(const Key('handgriff-tipp')));
        await _ruhe(t, 4);
      }
      await _ruhe(t);
      await _bild(t, '${id}_3');
      await t.pump(const Duration(seconds: 20));
    });
  }
}
