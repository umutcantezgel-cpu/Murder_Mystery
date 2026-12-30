import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/geraet/lagerplatz_io.dart';
import 'package:mordakte/geraet/stimmen_anzeige.dart';
import 'package:mordakte/geraet/stimmlager.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Ablage im Speicher; [voll] wirft wie ein Gerät ohne Platz.
class _Ablage implements Lagerplatz {
  final inhalt = <String, Uint8List>{};
  bool voll = false;

  @override
  Directory get ordner => Directory('/lager');
  @override
  String pfad(String name) => '/lager/$name';
  @override
  Future<Set<String>> dateien() async => inhalt.keys.toSet();
  @override
  Future<void> schreiben(String name, Uint8List bytes) async => voll ? throw const FileSystemException('voll') : inhalt[name] = bytes;
  @override
  Future<void> entfernen(Set<String> namen) async => namen.forEach(inhalt.remove);
}

Uint8List _ton(String text) => utf8.encode(text * 40);

/// Die Aufnahmen der Web-Fassung, wie `tool/stimmen/liste.py` sie auflistet.
final _web = {
  for (final o in ['siegel_02', 'siegel_03', 'en/siegel_02'])
    for (final d in ['a.ogg', 'b.ogg']) '$o/$d': _ton('$o $d'),
};

String _liste(Map<String, Uint8List> dateien) {
  final liste = <String, Map<String, List<int>>>{};
  for (final MapEntry(key: pfad, value: bytes) in dateien.entries) {
    final schnitt = pfad.lastIndexOf('/');
    (liste[pfad.substring(0, schnitt)] ??= {})[pfad.substring(schnitt + 1)] = [bytes.length, Stimmlager.pruefsumme(bytes)];
  }
  return jsonEncode(liste);
}

void main() {
  const wurzel = 'assets/klang/stimme/';
  late _Ablage ablage;
  late List<String> geholt;
  var netz = true;

  Future<Uint8List?> holen(Uri adresse) async {
    final kurz = adresse.path.substring('/assets/$wurzel'.length);
    geholt.add(kurz);
    if (!netz) throw const SocketException('kein Netz');
    return _web[kurz];
  }

  Future<Stimmlager> lager({Map<String, Uint8List>? liste}) async {
    final s = Stimmlager(platz: ablage, holen: holen, aktiv: true);
    await s.laden(liste: _liste(liste ?? _web));
    return s;
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ablage = _Ablage();
    geholt = [];
    netz = true;
  });

  test('Die Prüfsumme ist dieselbe wie zlib.crc32 im Werkzeug', () {
    expect(Stimmlager.pruefsumme(utf8.encode('123456789')), 0xcbf43926);
  });

  test('Die Liste passt zu den Aufnahmen im Bündel', () {
    final lauf = Process.runSync('python3', ['tool/stimmen/liste.py', '--pruefen']);
    expect(lauf.exitCode, 0, reason: '${lauf.stderr}');
  });

  test('Ein Kapitel lädt seine Stimmen und dann die des nächsten, der Rest bleibt in der App', () async {
    final s = await lager();
    expect(s.da('${wurzel}schlosskeller/x.ogg'), isTrue);
    expect(s.ort('${wurzel}schlosskeller/x.ogg'), isNull);
    expect(s.da('${wurzel}siegel_02/a.ogg'), isFalse);

    s.vorbereiten('siegel_02', danach: 'siegel_03');
    expect(s.stand('siegel_02')!.laeuft, isTrue);
    await pumpEventQueue();
    expect(geholt, ['siegel_02/a.ogg', 'siegel_02/b.ogg', 'siegel_03/a.ogg', 'siegel_03/b.ogg']);
    final ort = s.ort('${wurzel}siegel_02/a.ogg')!;
    expect(ablage.inhalt[ort.substring('/lager/'.length)], _web['siegel_02/a.ogg']);
    expect(s.gesamt, (da: s.gesamt!.gesamt, gesamt: s.gesamt!.gesamt, laeuft: false, hindernis: null));

    s.sprache = 'en';
    expect(s.gesamt!.da, 0);
    s.vorbereiten('siegel_02', danach: 'siegel_03');
    await pumpEventQueue();
    expect(s.da('${wurzel}en/siegel_02/b.ogg'), isTrue);

    // Nach einem Neustart ist alles noch da. Was neu eingesprochen wurde, zählt nicht mehr und verschwindet.
    final neu = await lager(liste: {..._web, 'siegel_02/a.ogg': _ton('neu')});
    expect(neu.da('${wurzel}siegel_02/a.ogg'), isFalse);
    expect(neu.da('${wurzel}siegel_02/b.ogg'), isTrue);
    expect(ablage.inhalt, hasLength(5));

    // Die Web-Fassung hat noch die alte Aufnahme: nicht nehmen und nicht immer wieder fragen.
    geholt.clear();
    neu.vorbereiten('siegel_02');
    await pumpEventQueue();
    neu.vorbereiten('siegel_02');
    await pumpEventQueue();
    expect(neu.da('${wurzel}siegel_02/a.ogg'), isFalse);
    expect(geholt, ['siegel_02/a.ogg']);

    await neu.leeren();
    expect(ablage.inhalt, isEmpty);
    expect(neu.gesamt!.da, 0);
  });

  test('Mit eigener Ablage kommen die Stimmen von dort, und erst wenn sie fehlen, von der Web-Fassung', () async {
    final oben = <String, Uint8List>{}, gefragt = <String>[];
    var gestoert = false;
    String name(String kurz, Uint8List ton) => '${kurz.substring(0, kurz.length - 4)}.${Stimmlager.pruefsumme(ton).toRadixString(16)}.ogg';
    Future<Stimmlager> mitAblage() async {
      final s = Stimmlager(
        platz: ablage,
        aktiv: true,
        ablage: 'https://stimmen.example',
        holen: (adresse) async {
          if (adresse.host != 'stimmen.example') return holen(adresse);
          gefragt.add(adresse.path.substring(1));
          if (gestoert) throw const SocketException('gestört');
          return oben[adresse.path.substring(1)];
        },
      );
      await s.laden(liste: _liste(_web), nurAblage: _liste({'en/siegel_03/a.ogg': _ton('nur dort')}));
      return s;
    }

    final alt = _web['siegel_02/a.ogg']!;
    oben[name('siegel_02/a.ogg', alt)] = alt;
    oben[name('en/siegel_03/a.ogg', _ton('nur dort'))] = _ton('nur dort');
    final s = await mitAblage();
    s.holen('siegel_02');
    await pumpEventQueue();
    expect(gefragt, [name('siegel_02/a.ogg', alt), name('siegel_02/b.ogg', _web['siegel_02/b.ogg']!)]);
    expect(geholt, ['siegel_02/b.ogg'], reason: 'nur, was der Ablage fehlt');
    expect(s.stand('siegel_02')!.da, s.stand('siegel_02')!.gesamt);

    // Kapitel, die der Web-Fassung fehlen, werden dort auch nicht gesucht.
    s.sprache = 'en';
    s.holen('siegel_03');
    await pumpEventQueue();
    expect(s.da('${wurzel}en/siegel_03/a.ogg'), isTrue);
    expect(geholt, hasLength(1));

    // Ist die Ablage gestört und die Web-Fassung hat nichts, heißt das: später noch einmal, nicht „gibt es nicht“.
    await s.leeren();
    gestoert = true;
    s.holen('siegel_03');
    await pumpEventQueue();
    expect(s.stand('siegel_03')!.hindernis, StimmHindernis.netz);
    s.anhalten();
  });

  test('Ohne eigene Ablage bleiben Kapitel ohne Stimmen in der Web-Fassung ganz weg', () async {
    final s = Stimmlager(platz: ablage, holen: holen, aktiv: true, ablage: '');
    await s.laden(liste: _liste(_web), nurAblage: _liste({'en/siegel_03/a.ogg': _ton('nur dort')}));
    s.sprache = 'en';
    expect(s.stand('siegel_03'), isNull);
  });

  test('Wer nach einer fehlenden Aufnahme fragt, bekommt gleich ihren ganzen Ordner', () async {
    final s = await lager();
    expect(s.da('${wurzel}siegel_02/a.ogg'), isFalse);
    expect(s.da('${wurzel}siegel_02/b.ogg'), isFalse);
    await pumpEventQueue();
    expect(geholt, ['siegel_02/a.ogg', 'siegel_02/b.ogg']);
    expect(s.da('${wurzel}siegel_02/a.ogg'), isTrue);
  });

  test('Ohne Erlaubnis lädt nichts von selbst, auf Wunsch schon', () async {
    await (await lager()).erlauben(false);
    final s = await lager();
    s.vorbereiten('siegel_02');
    await pumpEventQueue();
    expect(geholt, isEmpty);
    s.holen('siegel_02');
    await pumpEventQueue();
    expect(s.da('${wurzel}siegel_02/a.ogg'), isTrue);
  });

  test('Auf dem Gerät: vom Server in den Ordner', () async {
    HttpOverrides.global = null;
    final ordner = Directory.systemTemp.createTempSync('stimmen');
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((frage) {
      final bytes = _web[frage.uri.path.substring(1)];
      frage.response.statusCode = frage.uri.path == '/voll' ? 503 : (bytes == null ? 404 : 200);
      if (bytes != null) frage.response.add(bytes);
      frage.response.close();
    });
    Uri bei(String pfad) => Uri.parse('http://127.0.0.1:${server.port}/$pfad');
    final s = Stimmlager(platz: Lagerplatz(Directory('${ordner.path}/stimmen')), holen: (a) => ausDemNetz(bei(a.path.substring('/assets/$wurzel'.length))), aktiv: true);
    await s.laden(liste: _liste(_web));
    final fertig = ValueNotifier(false);
    s.addListener(() => fertig.value = s.stand('siegel_02')!.da == s.stand('siegel_02')!.gesamt);
    s.vorbereiten('siegel_02');
    while (!fertig.value) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    expect(File(s.ort('${wurzel}siegel_02/b.ogg')!).readAsBytesSync(), _web['siegel_02/b.ogg']);
    expect(await ausDemNetz(bei('fehlt')), isNull);
    await expectLater(ausDemNetz(bei('voll')), throwsA(isA<HttpException>()));
    await server.close(force: true);
    ordner.deleteSync(recursive: true);
  });

  Widget seite(Widget kind) => MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: L.localizationsDelegates,
        supportedLocales: L.supportedLocales,
        home: Scaffold(body: SingleChildScrollView(child: kind)),
      );

  testWidgets('Zeile am Kapitel: kein Netz, neuer Versuch, danach verschwindet sie', (tester) async {
    netz = false;
    final s = await lager();
    await tester.pumpWidget(seite(StimmenZeile(kapitel: 'siegel_02', lager: s)));
    expect(find.text('Laden'), findsOneWidget);
    s.vorbereiten('siegel_02');
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('kein Netz'), findsOneWidget);
    netz = true;
    await tester.pump(const Duration(seconds: 16));
    await tester.pump();
    expect(find.byType(Text), findsNothing);
    expect(s.da('${wurzel}siegel_02/a.ogg'), isTrue);
  });

  testWidgets('Karte im Profil: alles laden, löschen, kein Platz, abschalten', (tester) async {
    final s = await lager();
    await tester.pumpWidget(seite(StimmenKarte(lager: s)));
    await tester.tap(find.text('Alle laden'));
    await tester.pumpAndSettle();
    expect(find.text('Alle laden'), findsNothing);
    await tester.tap(find.text('Vom Gerät löschen'));
    await tester.pumpAndSettle();
    expect(find.text('Vom Gerät löschen'), findsNothing);
    ablage.voll = true;
    await tester.tap(find.text('Alle laden'));
    await tester.pumpAndSettle();
    expect(find.textContaining('kein Platz'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Stimmen von selbst laden'));
    await tester.pumpAndSettle();
    expect(s.erlaubt, isFalse);
  });

  testWidgets('Bringt die App alle Stimmen mit, zeigt das Profil keine Karte', (tester) async {
    await tester.pumpWidget(seite(StimmenKarte(lager: Stimmlager(aktiv: false))));
    expect(find.byType(Text), findsNothing);
  });

  test('Vom Tagesfall kommt nur der Fall, der aufliegt', () async {
    final faelle = {for (final d in ['mantel.ogg', 'mantel-0.ogg', 'mantel-tipp.ogg', 'mantel-loesung.ogg', 'alter-atlas.ogg', 'alter-atlas-0.ogg', 'alter-0.ogg']) 'tagesfall/$d': _ton(d)};
    final s = Stimmlager(platz: ablage, aktiv: true, holen: (a) async {
      final kurz = a.path.substring('/assets/$wurzel'.length);
      geholt.add(kurz);
      return faelle[kurz];
    });
    await s.laden(liste: _liste(faelle));
    expect(s.da('${wurzel}tagesfall/mantel.ogg'), isFalse);
    expect(s.da('${wurzel}tagesfall/mantel-0.ogg'), isFalse);
    await pumpEventQueue();
    expect(geholt, ['tagesfall/mantel.ogg', 'tagesfall/mantel-0.ogg', 'tagesfall/mantel-tipp.ogg', 'tagesfall/mantel-loesung.ogg']);
    expect(s.da('${wurzel}tagesfall/mantel-tipp.ogg'), isTrue);
    geholt.clear();
    expect(s.da('${wurzel}tagesfall/alter-atlas-0.ogg'), isFalse);
    await pumpEventQueue();
    expect(geholt, ['tagesfall/alter-atlas.ogg', 'tagesfall/alter-atlas-0.ogg']);
  });

  test('Aus dem Klangordner kommt nur, was gebraucht wird, und wer wartet, bekommt Bescheid', () async {
    final mitKlang = {..._web, for (final d in ['atmo_hafen.ogg', 'atmo_dach.ogg', 'szene_funk.ogg']) 'schauplatz/$d': _ton(d)};
    final s = Stimmlager(platz: ablage, aktiv: true, holen: (a) async {
      final kurz = a.path.substring('/assets/$wurzel'.length);
      geholt.add(kurz);
      return kurz.endsWith('dach.ogg') ? null : mitKlang[kurz];
    });
    await s.laden(liste: _liste(mitKlang));
    expect(await s.kommt('${wurzel}schauplatz/atmo_hafen.ogg'), isTrue);
    expect(geholt, ['schauplatz/atmo_hafen.ogg']);
    expect(await s.kommt('${wurzel}schauplatz/atmo_dach.ogg'), isFalse);
    expect(s.alleOrdner, contains('schauplatz'));
    await s.erlauben(false);
    expect(await s.kommt('${wurzel}schauplatz/szene_funk.ogg'), isFalse);
    await s.erlauben(true);
    s.einzeln(['${wurzel}schauplatz/szene_funk.ogg']);
    expect(await s.kommt('${wurzel}schauplatz/szene_funk.ogg'), isTrue);
  });
}
