import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart';
import 'package:mordakte_core/runden.dart' show EinflussRegeln, EinflussZielQuelle;

import '../detektei/akten.dart';
import '../game/szenen_erweiterung.dart' show Ruhestatt;
import '../l10n/sprache.dart';
import 'handarbeit.dart';

/// Alles, was ein Partyabend aus dem Kanon braucht: Kanon, Textsammlung,
/// Karte und das Renderer-Szenario. Wird einmal geladen und nie verändert.
class PartyDaten {
  final String fall;
  final Kanon kanon;
  final Texte texte;
  final PartyKarte karte;
  final ScenarioDef szenario;

  /// Renderer-Kennung je Kanon-Person (Opfer und Rollen).
  final Map<String, String> npcKennung;

  /// Kanon-Person je Renderer-Kennung.
  final Map<String, String> kanonKennung;

  /// Gespräche mit Wahl und Nachspiel (`content/erzaehlung/<fall>/`); `null`
  /// bei Akten ohne Gespräche.
  final Erzaehlung? erzaehlung;

  /// Eintrag der Akte in `content/party/akten.json` (Zusätze je Akte); `null`,
  /// wenn er nicht gelesen wurde (Tests): dann gilt der Grundabend.
  final AkteInfo? akte;

  /// Gerüchte der Klassenfähigkeit (`content/welt/<fall>/geruechte.json`, in
  /// `welt.json` unter `geruechte` genannt); `null` bei Akten ohne Gerüchte.
  final Geruechte? geruechte;

  /// Diashow zur Einleitung (`content/welt/<fall>/diashow.json`, M4), nur bei
  /// Akten mit dem Zusatz `diashow`; `null`: Die Einleitung bleibt wie bisher.
  final Diashow? diashow;

  /// Vorspiel und Morgen des langen Abends (`content/welt/<fall>/vorspiel_morgen.json`,
  /// M7b), nur bei Akten mit dem Zusatz `langfassung`, wenn `welt.json` die
  /// Datei unter `vorspielMorgen` nennt; `null`: kein Rundgang (kurze Akten,
  /// Tests ohne Datei). Gespielt wird er nur im langen Abend.
  final VorspielMorgen? vorspielMorgen;

  /// Regeln von „Dein Moment“ (Finale §3, `content/party/zusatz/<fall>/einfluss.json`), nur bei Akten
  /// mit dem Zusatz `einfluss`; `null`: Die Akte kennt die Schicht nicht, jeder Abend bleibt wie bisher.
  final EinflussRegeln? einfluss;

  /// Erzählerakte (A-063, `erzaehlerakte.json`), nur bei Akten mit dem Zusatz
  /// `erzaehlerakte`; `null` sonst. Sichtbar nur dem Erzähler-Platz
  /// (`erzaehlerakte_ansicht.dart`), nie Teil des Spielzustands. Kennt die Akte
  /// „Dein Moment“, stehen hier die Sterne als Ziele; welche Fassung ein Abend
  /// zeigt, sagt [erzaehlerakteFuer].
  final Erzaehlerakte? erzaehlerakte;

  /// Dieselbe Akte mit den Zielen des Kanons (`persoenlichesZiel`) für Abende
  /// ohne die Schicht; ohne Sterne dieselbe wie [erzaehlerakte].
  final Erzaehlerakte? _erzaehlerakteKanon;

  /// Die Erzählerakte des Abends (Finale §2, §3.1): mit „Dein Moment“ die
  /// Sterne der Schicht, sonst die Ziele des Kanons, wie Rollenkarte und Dossier.
  Erzaehlerakte? erzaehlerakteFuer({required bool einfluss}) => einfluss ? erzaehlerakte : (_erzaehlerakteKanon ?? erzaehlerakte);

  /// Steckbriefe der Akte (`steckbriefe.json`), nur geladen, wenn die
  /// Einstimmung sie für die Vorstellungskarten braucht; sonst `null`.
  final Steckbriefe? steckbriefe;

  /// Stellen, die man selbst absuchen kann (`content/handgriffe/`); `null`, wenn
  /// die Akte keine hat.
  final Handarbeit? handarbeit;

  /// Wo das Opfer während der Ermittlung ruht (`opfer` in `welt.json`), dann wo es
  /// zuerst gefunden wurde, wenn man es umgebettet hat (`zuerst`). Leer: Es hat den
  /// Schlag überlebt und steht bei den anderen.
  final List<Ruhestatt> fundorte;

  PartyDaten._(this.fall, this.kanon, this.texte, this.karte, this.szenario, this.npcKennung, this.erzaehlung, this.akte, this.geruechte, this.diashow,
      this.vorspielMorgen, this.einfluss, {this.erzaehlerakte, this._erzaehlerakteKanon, this.steckbriefe, this.handarbeit, this.fundorte = const []})
      : kanonKennung = {for (final e in npcKennung.entries) e.value: e.key};

  /// Einstimmung der Akte (Vorgeschichte und Vorstellung, A-063), nur mit dem
  /// Zusatz `einstimmung`; `null` sonst. Ob ein Abend sie spielt, legt die
  /// Einrichtung fest (`PartySitzung.einrichten(einstimmung:)`).
  late final Einstimmung? einstimmung = (akte?.mitEinstimmung ?? false) ? Einstimmung.aus(kanon) : null;

  /// Hat die Akte den Zusatz [faehigkeit] (`AkteInfo.hat`)?
  bool hat(String faehigkeit) => akte?.hat(faehigkeit) ?? false;

  /// Kennt die Akte einen Erzähler-Sitz (Langer Abend M3)? Wie beim Raum
  /// (`SchlosskellerRaum.vorleserSitz`) die Akten im Gesprächsmodell befragung,
  /// heute nur der Schlosskeller. Die übrigen Akten bieten keinen Erzähler an und
  /// zeigen ihre Texte wie bisher (Besitzerentscheidung 1).
  bool get mitErzaehlerSitz => texte.besetzung.befragungsmodell;

  /// Aus einem synchronen Leser (Tests) und der Szenario-Vorlage. Für Akten
  /// außer dem Schlosskeller ergänzt [basis] fehlende Oberflächentexte aus
  /// der eingefrorenen Basis `content/party/basis-ui` (A-061).
  factory PartyDaten.aus(
    KanonLeser lies,
    Map<String, dynamic> vorlage, {
    String fall = 'schlosskeller',
    KanonLeser? basis,
    Map<String, Object?>? welt,
    Map<String, Object?>? erzaehlung,
    AkteInfo? akte,
    Map<String, Object?>? geruechte,
    Map<String, Object?>? diashow,
    Map<String, Object?>? vorspielMorgen,
    Map<String, Object?>? einfluss,
    Map<String, Object?>? erzaehlerakte,
    Map<String, Object?>? erzaehlerZiele,
    Map<String, Object?>? steckbriefe,
    Map<String, Object?>? handarbeit,
  }) {
    final kanon = Kanon.lade(lies);
    final sammlung = Textsammlung.lade(lies);
    if (basis != null) sammlung.ergaenzeUi(Textsammlung.lade(basis));
    final texte = Texte(kanon, sammlung);
    final karte = PartyKarte(kanon);
    final szenario = ScenarioDef.fromJson(partySzenarioJson(kanon, vorlage, id: 'party_$fall', welt: welt));
    final regeln = einfluss == null ? null : EinflussRegeln.ausJson(einfluss, karte.ermittlung);
    final akteKanon = erzaehlerakte == null ? null : Erzaehlerakte.ausJson(erzaehlerakte, kanon);
    return PartyDaten._(
      fall,
      kanon,
      texte,
      karte,
      szenario,
      partyNpcKennungen(kanon, vorlage),
      erzaehlung == null ? null : Erzaehlung.ausJson(erzaehlung),
      akte,
      geruechte == null ? null : Geruechte.ausJson(geruechte),
      diashow == null ? null : Diashow.ausJson(diashow),
      vorspielMorgen == null ? null : VorspielMorgen.ausJson(vorspielMorgen),
      regeln,
      erzaehlerakte: _erzaehlerakte(erzaehlerakte, regeln ?? (erzaehlerZiele == null ? null : EinflussRegeln.ausJson(erzaehlerZiele, karte.ermittlung)), kanon, texte) ?? akteKanon,
      erzaehlerakteKanon: akteKanon,
      steckbriefe: steckbriefe == null ? null : Steckbriefe.ausJson(steckbriefe),
      handarbeit: handarbeit == null ? null : Handarbeit.ausJson(handarbeit),
      fundorte: [
        if (welt?['opfer'] case final Map<String, Object?> o) ...[
          Ruhestatt.ausJson(o),
          if (o['zuerst'] case final Map<String, Object?> z) Ruhestatt.ausJson(z),
        ],
      ],
    );
  }

  /// Die Erzählerakte mit den Sternen der Einfluss-Schicht aus Datei und Kanon,
  /// wenn es [regeln] gibt (`einfluss.json` der Akte; in Tests auch ohne die
  /// Schicht über `erzaehlerZiele`); sonst `null` (dann gilt die Fassung mit den
  /// Zielen des Kanons).
  static Erzaehlerakte? _erzaehlerakte(Map<String, Object?>? json, EinflussRegeln? regeln, Kanon kanon, Texte texte) {
    if (json == null || regeln == null) return null;
    return Erzaehlerakte.ausJson(json, kanon, ziele: EinflussZielQuelle(regeln, texte));
  }

  /// Lädt alle Dateien einer Akte aus den Assets (`content/party/<fall>/`), in der Sprache der App.
  ///
  /// In zwei Schritten, jeder ganz zugleich: Im Browser kostet jede Datei einen Weg übers Netz, nacheinander
  /// wartete man Sekunden auf den Ort.
  static Future<PartyDaten> laden(AssetBundle buendel, {String fall = 'schlosskeller'}) async {
    final bundle = inhalte(buendel);
    Future<Map<String, Object?>> json(String pfad) async => jsonDecode(await bundle.loadString(pfad)) as Map<String, Object?>;
    Future<T?> oderNichts<T extends Object>(Future<T?> f) => f.then<T?>((w) => w, onError: (Object _) => null);

    const ueblich = 'content/scenarios/ravensmoor.json';
    final (eigen, basis, welt, verzeichnis, akte, haende, ravensmoor) = await (
      _ordner(bundle, 'content/party/$fall'),
      // Andere Akten ergänzen ui-Texte aus der eingefrorenen Basis (A-061), nie aus dem Schlosskeller.
      fall == 'schlosskeller' ? Future<_Ordner?>.value() : _ordner(bundle, 'content/party/basis-ui', nurTexte: true),
      // Darstellungsschicht der Akte (Außenräume, Wetter); ohne Datei wie bisher.
      oderNichts(json('content/welt/$fall/welt.json')),
      json('content/erzaehlung/index.json'),
      // Zusätze der Akte (Klassen, Druck …); ohne Datei wie bisher.
      oderNichts(AktenKatalog.laden(bundle).then((alle) => alle.where((a) => a.id == fall).firstOrNull)),
      json('content/handgriffe/index.json'),
      json(ueblich),
    ).wait;

    bool zusatz(String name) => akte?.hat(name) ?? false;
    Future<Map<String, Object?>?> wenn(bool gibtEs, String pfad) => gibtEs ? json(pfad) : Future.value();
    final (vorlage, erzaehlung, geruechte, diashow, vorspielMorgen, einfluss, handarbeit, erzaehlteil) = await (
      eigen.vorlage == null || eigen.vorlage == ueblich ? Future.value(ravensmoor) : json(eigen.vorlage!),
      // Gespräche mit Wahl (M6) und Stellen zum Selbstsuchen nur für Akten aus ihrem Verzeichnis.
      wenn((verzeichnis['akten'] as List).contains(fall), 'content/erzaehlung/$fall/gespraeche.json'),
      // Gerüchte der Klassenfähigkeit nur, wenn welt.json sie nennt (nie eine fehlende Datei anfragen).
      wenn(welt?['geruechte'] is String, 'content/welt/$fall/${welt?['geruechte']}'),
      // Die Diashow nur, wenn die Akte den Zusatz hat (akte_pruefen hält Datei und Zusatz zusammen).
      oderNichts(wenn(zusatz('diashow'), 'content/welt/$fall/diashow.json')),
      // Vorspiel und Morgen (M7b) nur mit dem Zusatz langfassung und nur, wenn welt.json die Datei nennt.
      oderNichts(wenn(zusatz('langfassung') && welt?['vorspielMorgen'] is String, 'content/welt/$fall/${welt?['vorspielMorgen']}')),
      // „Dein Moment“ (Finale §3) nur mit dem Zusatz einfluss; die Datei liegt neben den Abstechern.
      // Ihre Sterne sind zugleich die Ziele der Erzählerakte.
      wenn(zusatz('einfluss'), 'content/party/zusatz/$fall/einfluss.json'),
      wenn((haende['akten'] as List).contains(fall), 'content/handgriffe/$fall.json'),
      _erzaehlteil(bundle, fall, akte),
    ).wait;
    return PartyDaten.aus(eigen.lies, vorlage,
        fall: fall,
        basis: basis?.lies,
        welt: welt,
        erzaehlung: erzaehlung,
        akte: akte,
        geruechte: geruechte,
        diashow: diashow,
        vorspielMorgen: vorspielMorgen,
        einfluss: einfluss,
        erzaehlerakte: erzaehlteil.akte,
        steckbriefe: erzaehlteil.steckbriefe,
        handarbeit: handarbeit);
  }

  /// Erzählteil der Akte (A-063): die Erzählerakte nur mit dem Zusatz
  /// `erzaehlerakte` (ihre Ziele mit dem Zusatz `einfluss` aus den Sternen der
  /// Regeln, die [laden] ohnehin liest), die Steckbriefe nur für die
  /// Vorstellungskarten der Einstimmung. Fehlt eine Datei, bleibt ihr Teil leer.
  static Future<({Map<String, Object?>? akte, Map<String, Object?>? steckbriefe})> _erzaehlteil(
      AssetBundle bundle, String fall, AkteInfo? akte) async {
    Future<Map<String, Object?>?> json(String pfad) async {
      try {
        return jsonDecode(await bundle.loadString(pfad)) as Map<String, Object?>;
      } catch (_) {
        return null;
      }
    }

    final mitAkte = akte?.mitErzaehlerakte ?? false;
    return (
      akte: mitAkte ? await json('content/party/$fall/erzaehlerakte.json') : null,
      steckbriefe: (akte?.mitEinstimmung ?? false) && (akte?.hat('steckbriefe') ?? false) ? await json('content/party/$fall/steckbriefe.json') : null,
    );
  }

  static Future<_Ordner> _ordner(AssetBundle bundle, String basis, {bool nurTexte = false}) async {
    Future<Map<String, Object?>> json(String pfad) async => jsonDecode(await bundle.loadString('$basis/$pfad')) as Map<String, Object?>;
    final dateien = <String, Map<String, Object?>>{};
    Future<void> lade(Iterable<String> pfade) async {
      final liste = pfade.where((p) => !dateien.containsKey(p)).toList();
      final inhalte = await Future.wait(liste.map(json));
      for (var i = 0; i < liste.length; i++) {
        dateien[liste[i]] = inhalte[i];
      }
    }

    await lade([if (!nurTexte) ...Kanon.grunddateien, 'texte/index.json']);
    final index = dateien['texte/index.json']!;
    await lade([
      if (!nurTexte) ...Kanon.simulationsdateien(dateien['fall.json']!),
      for (final d in index['dateien'] as List)
        if (!nurTexte || (d as Map)['datei'].toString().startsWith('ui')) 'texte/${(d as Map)['datei']}',
    ]);
    if (nurTexte) {
      // Nur die Oberflächendateien; der Index wird darauf gekürzt.
      dateien['texte/index.json'] = {
        ...index,
        'dateien': [for (final d in index['dateien'] as List) if ((d as Map)['datei'].toString().startsWith('ui')) d],
      };
    }
    final darstellung = (dateien['setting.json']?['darstellung'] as Map?) ?? const {};
    return _Ordner((p) => dateien[p] ?? (throw StateError('Datei fehlt: $basis/$p')), darstellung['vorlage'] as String?);
  }
}

class _Ordner {
  final KanonLeser lies;
  final String? vorlage;
  const _Ordner(this.lies, this.vorlage);
}
