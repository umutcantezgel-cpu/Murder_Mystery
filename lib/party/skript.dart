import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:mordakte_core/mordakte_core.dart';
import 'package:mordakte_core/runden.dart';

import 'bildschirme/rundgang.dart';
import 'sitzung.dart';
import 'streifzug_steuerung.dart';

/// Entwickler-Einstieg des Partymodus (F4-ORCH-02):
/// `?party=schlosskeller&pfad=ahmet&n=7&detektiv=w&skript=best,a,richtig&dauer=20&takt=700&zeitraffer=60`.
///
/// - `code` oder `pfad`: Fall-Code bzw. Täter-Pfad (für Testläufe)
/// - `n`: Personenzahl, `detektiv`: m oder w, `dauer`: Rundendauer in Sekunden
/// - `skript`: Entscheidungen (`best`, `schlecht`, `erste`), Gruppe (`a`, `b`,
///   `gemischt`), Anklage (`richtig`, `falsch` oder eine Kennung)
/// - `takt`: Pause zwischen zwei Schritten in Millisekunden
/// - `zeitraffer`: Spielsekunden je echter Sekunde in der Rückblende
/// - `fotos=0`: Fotostellen nur melden, ohne auf den Fotografen zu warten
/// - `fotonur=vorspiel,morgen`: nur an Fotostellen mit diesen Anfängen auf den
///   Fotografen warten, die übrigen nur melden
/// - `fotopause`: Wartezeit an einer Fotostelle in Millisekunden (Vorgabe 1200)
/// - `salz`: Salz des Abends (Würfel), für zwei Läufe desselben Abends; sonst Zufall
/// - `bis=<phase>` (ohne Skript): bis zu diesem Abschnitt vorspielen (beste Wahl, alle A, richtige Anklage)
/// - `at=x,y`: Detektiv auf der Karte an diese Stelle setzen; `zoom`: Zoom der Karte
/// - `gespraech=<figur>[,<schritte>]` (mit `bis`): in Runde 1 ein Randgespräch mit
///   dieser Figur beginnen und je Schritt die erste Wahl nehmen; liegt `bis`
///   hinter den Entscheidungen, wird es zu Ende geführt (Nachspiel)
/// - `fassung=lang`: der lange Abend (M7b), nur in Akten mit Langfassung;
///   sonst und ohne Angabe der kurze. Mit Skript geht er Vorspiel und Morgen
///   Station für Station ab (Fotostellen `vorspiel` und `morgen` in der Mitte
///   des Rundgangs); `bis=` überspringt sie
/// - `kombinieren=1`: Das Resümee nennt niemanden, den Ermittlungsbogen füllt der Tisch.
/// - `einstimmung=1`: Vorgeschichte und Vorstellung (A-063), nur in Akten mit
///   Einstimmung. Mit Skript geht es sie Schritt für Schritt durch
///   (Fotostellen `vorgeschichte` und `vorstellung` am ersten Schritt jedes
///   Teils); `bis=` überspringt sie
/// - `stimme=1`: die Erzählerstimme liest vor, `solo=1`: allein mit Bots (mit `bis=gespraeche` bis zu ihren Aussagen)
/// - `einfluss=1`: „Dein Moment“ (Finale §3), wie der Assistent ihn einschaltet,
///   nur in Akten mit dem Zusatz `einfluss`. Mit Skript zieht in den Gesprächen
///   jede Rolle verdeckt den Zug, den ein Bot an ihrer Stelle zöge
///   (Fotostelle `moment_r<n>` an der ersten verdeckten Ansicht), zu Beginn
///   der Ermittlung werden die Folgen gelesen (`folgen_r<n>`), eine endgültige
///   Wahl mit Tischwert heißt `endgueltig_<entscheidung>_abzeichen`, und vor
///   der Anklage nutzt es eine offene Nachfrage (`nachfrage`). Mit `bis=`
///   ziehen die Bots ohne Fotostellen; die Gruppenwahl entfällt
///
/// Im Modell befragung erledigt das Skript die Befragungen jeder Runde selbst
/// (erste Frage, feste und so viele freie wie erlaubt). Im langen Abend geht
/// es dafür über den Streifzug: je Befragung zum Treffpunkt, über die Runden
/// verteilt zu allen Erkundungsorten, vor jeder Entscheidung zurück in den
/// Keller (Fotostellen `streifzug_r<n>`, `treffpunkt_r<n>`, `erkundung_r<n>`).
class PartyDev {
  final String fall;
  final String? code;
  final String? pfad;
  final int? rollen;
  final String detektiv;
  final List<String>? skript;
  final int? dauerSekunden;
  final int takt;
  final double? zeitraffer;
  final bool fotos;

  /// Nur an Fotostellen mit diesen Anfängen auf den Fotografen warten (`fotonur=`); `null`: an allen.
  final List<String>? fotoNur;
  final int fotopause;

  /// Salz des Abends (`salz=`); `null`: Zufall wie im Spiel.
  final String? salz;
  final PartyPhase? bis;
  final (double, double)? at;
  final double? zoom;
  final String? gespraech;
  final int gespraechSchritte;

  /// Kurzer oder langer Abend (`fassung=lang`).
  final Abendfassung fassung;

  /// Erzählerstimme an (`stimme=1`).
  final bool stimme;

  /// Allein mit Bots (`solo=1`).
  final bool solo;

  /// Vorgeschichte und Vorstellung (`einstimmung=1`, A-063).
  final bool einstimmung;

  /// „Dein Moment“ (`einfluss=1`, Finale §3).
  final bool einfluss;

  /// Der Tisch zieht die Schlüsse selbst (`kombinieren=1`).
  final bool kombinieren;

  const PartyDev({
    this.fall = 'schlosskeller',
    this.code,
    this.pfad,
    this.rollen,
    this.detektiv = 'w',
    this.skript,
    this.dauerSekunden,
    this.takt = 700,
    this.zeitraffer,
    this.fotos = true,
    this.fotoNur,
    this.fotopause = 1200,
    this.salz,
    this.bis,
    this.at,
    this.zoom,
    this.gespraech,
    this.gespraechSchritte = 0,
    this.fassung = Abendfassung.kurz,
    this.stimme = false,
    this.solo = false,
    this.einstimmung = false,
    this.einfluss = false,
    this.kombinieren = false,
  });

  /// Aus den URL-Parametern; `null` ohne `party=`.
  static PartyDev? ausUrl(Map<String, String> q) {
    final fall = q['party'];
    if (fall == null) return null;
    return PartyDev(
      fall: fall.isEmpty ? 'schlosskeller' : fall,
      code: q['code'],
      pfad: q['pfad'],
      rollen: int.tryParse(q['n'] ?? ''),
      detektiv: q['detektiv'] == 'm' ? 'm' : 'w',
      skript: q['skript']?.split(','),
      dauerSekunden: int.tryParse(q['dauer'] ?? ''),
      takt: int.tryParse(q['takt'] ?? '') ?? 700,
      zeitraffer: double.tryParse(q['zeitraffer'] ?? ''),
      fotos: q['fotos'] != '0',
      fotoNur: q['fotonur']?.split(',').where((x) => x.isNotEmpty).toList(),
      fotopause: int.tryParse(q['fotopause'] ?? '') ?? 1200,
      salz: (q['salz'] ?? '').isEmpty ? null : q['salz'],
      bis: PartyPhase.values.where((p) => p.name == q['bis']).firstOrNull,
      at: switch ((q['at'] ?? '').split(',').map(double.tryParse).toList()) {
        [final double x, final double y] => (x, y),
        _ => null,
      },
      zoom: double.tryParse(q['zoom'] ?? ''),
      gespraech: q['gespraech']?.split(',').first,
      gespraechSchritte: int.tryParse(q['gespraech']?.split(',').elementAtOrNull(1) ?? '') ?? 0,
      fassung: Abendfassung.lesen(q['fassung']),
      stimme: q['stimme'] == '1',
      solo: q['solo'] == '1',
      einstimmung: q['einstimmung'] == '1',
      einfluss: q['einfluss'] == '1',
      kombinieren: q['kombinieren'] == '1',
    );
  }

  /// Fassung für die Sitzung [s]: lang nur, wenn die Akte eine Langfassung hat.
  Abendfassung fassungFuer(PartySitzung s) => s.daten.hat('langfassung') ? fassung : Abendfassung.kurz;

  /// Einstimmung für die Sitzung [s]: nur, wenn die Akte eine hat.
  bool einstimmungFuer(PartySitzung s) => einstimmung && s.daten.einstimmung != null;

  /// „Dein Moment“ für die Sitzung [s]: nur, wenn die Akte ihn hat.
  bool einflussFuer(PartySitzung s) => einfluss && s.daten.einfluss != null;

  /// Wartet das Skript an der Fotostelle [name] auf den Fotografen?
  bool fotoMitPause(String name) => fotos && (fotoNur?.any(name.startsWith) ?? true);

  /// Fall-Code aus `code` oder `pfad`.
  String? fallCode(Kanon kanon) => code ?? (pfad == null ? null : FallCode.fuerPfad(pfad!, kanon.pfade).code);
}

/// Spielt einen Abend automatisch durch (E2E-Läufe). Benutzt nur die
/// öffentliche API der Sitzung und meldet Fotostellen als `PARTY foto=<name>`.
class PartySkript {
  PartySkript(this.sitzung, this.dev);

  final PartySitzung sitzung;
  final PartyDev dev;
  bool _laeuft = false;
  final _fotografierteAktionen = <int>{};

  /// Die eine Nachfrage vor der Anklage ist genutzt („Dein Moment“, §3.5).
  bool _nachgefragt = false;

  String get _entscheidungen => (dev.skript?.elementAtOrNull(0) ?? 'best');
  String get _gruppe => (dev.skript?.elementAtOrNull(1) ?? 'a');
  String get _anklage => (dev.skript?.elementAtOrNull(2) ?? 'richtig');

  Future<void> _warte([double faktor = 1]) => Future<void>.delayed(Duration(milliseconds: (dev.takt * faktor).round()));

  /// Fotostelle melden und dem Fotografen Zeit lassen (mindestens 1,2 s).
  /// Gemeldet wird erst nach dem nächsten Frame: Dann zeigen Foto und
  /// Bildschirmtext den neuen Bildschirm, auch wenn der Rechner ausgelastet ist.
  Future<void> _foto(String name) async {
    await SchedulerBinding.instance.endOfFrame;
    debugPrint('PARTY foto=$name');
    await Future<void>.delayed(Duration(milliseconds: dev.fotoMitPause(name) && dev.takt < dev.fotopause ? dev.fotopause : dev.takt));
  }

  /// Kennung des Abends für den Vergleich zweier Läufe (kurz gegen lang, M7b):
  /// FNV-Hash über Würfe, Wahlen, bekannte Fakten, Nachtminuten, Marken,
  /// Qualitäten und Abstecher. Gleiches Salz und gleiche Wahlen ergeben in
  /// beiden Fassungen dieselbe Kennung; sie verrät keinen Inhalt.
  static String abendKennung(PartySitzung s) {
    final sp = s.spiel;
    final teile = [
      for (final w in s.wuerfe) w.zeile,
      for (final e in (sp.gewaehlt.entries.toList()..sort((a, b) => a.key.compareTo(b.key)))) '${e.key}=${e.value}',
      ...(sp.bekannteFakten().toList()..sort()),
      'nacht=${s.restMinuten}/${s.reserveMinuten}',
      'marken=${s.marken}',
      for (final e in (sp.qualitaeten.entries.toList()..sort((a, b) => a.key.compareTo(b.key)))) 'q${e.key}=${e.value.name}',
      for (final e in (s.abstecherErgebnis.entries.toList()..sort((a, b) => a.key.compareTo(b.key)))) 'a:${e.key}=${e.value.name}',
    ];
    return Rng.hashString(teile.join('|')).toRadixString(16).padLeft(8, '0');
  }

  Future<void> starten() async {
    if (_laeuft) return;
    _laeuft = true;
    try {
      // Im langen Abend läuft im Ende noch der Morgen (M7b), dann erst das Schlussbild.
      while (sitzung.phase != PartyPhase.ende || sitzung.rundgang != null) {
        await _schritt();
        await _warte();
      }
      await _foto('ende');
      final s = sitzung.spiel;
      // Nach `rollen=` Würfe, Nachtminuten und die Kennung des Abends: zwei Läufe mit gleichem Salz vergleichbar.
      debugPrint('PARTY fertig pfad=${s.pfad} ende=${s.ende.id} punkte=${s.punkte} rollen=${s.einstellungen.rollen} '
          'wuerfe=${sitzung.wuerfe.length} nacht=${sitzung.restMinuten} abend=${abendKennung(sitzung)}');
    } catch (e, st) {
      debugPrint('PARTY fehler $e\n$st');
    }
  }

  Future<void> _schritt() async {
    final s = sitzung;
    switch (s.phase) {
      case PartyPhase.titel:
        await _foto('titel');
        s.zurEinrichtung();
      case PartyPhase.einrichtung:
        await _foto('einrichtung');
        s.einrichten(rollen: dev.rollen ?? 7, detektiv: dev.detektiv, solo: dev.solo, code: dev.fallCode(s.kanon), fassung: dev.fassungFuer(s), einstimmung: dev.einstimmungFuer(s), einfluss: dev.einflussFuer(s), kombinieren: dev.kombinieren);
        if (dev.dauerSekunden != null) s.rundendauer = Duration(seconds: dev.dauerSekunden!);
        if (dev.zeitraffer != null) s.zeitraffer = dev.zeitraffer!;
      case PartyPhase.intro when s.einstimmung != null:
        await _einstimmung();
      case PartyPhase.intro || PartyPhase.ende when s.rundgang != null:
        await _rundgang();
      case PartyPhase.rollen:
        await _foto('rollen');
        s.zeigeVerdeckt(s.besetzt.last);
        await _warte();
        await _foto('dossier');
        s.verdecken();
        // Die Täteransicht einmal im Fotosatz, damit Lesbarkeit und Verdecktheit prüfbar sind (F6-SPIEL-01).
        s.zeigeVerdeckt(s.spiel.pfad);
        await _warte();
        await _foto('dossier_taeter');
        s.verdecken();
        s.weiter();
      // Langer Abend (M7b): Gespräche und Entscheidungen über den Streifzug.
      case PartyPhase.gespraeche when s.streifzugLaeuft:
        await _streifzugGespraeche();
      case PartyPhase.entscheidungen when s.streifzugLaeuft:
        await _streifzugEntscheiden();
      case PartyPhase.entscheidungen:
        await _entscheiden();
      // „Dein Moment“ (Finale §3): Nach den Befragungen zieht jede Rolle ihren Moment.
      case PartyPhase.gespraeche when s.einfluss:
        await _foto('gespraeche_r${s.runde}');
        befragungenErledigen(s);
        await _momentZiehen();
        s.weiter();
      case PartyPhase.gruppenwahl:
        if (s.verdeckt != null) {
          final i = s.besetzt.indexOf(s.verdeckt!);
          final a = switch (_gruppe) { 'b' => false, 'gemischt' => i.isEven, _ => true };
          if (i == 0) {
            await _foto('wahl_verdeckt_r${s.runde}');
          }
          if (s.verdeckt == s.spiel.pfad) {
            await _foto('wahl_taeter_r${s.runde}');
          }
          s.stimme(s.verdeckt!, kooperativ: a);
        } else if (s.offeneWaehler.isNotEmpty) {
          s.zeigeVerdeckt(s.offeneWaehler.first);
        } else {
          await _foto('gruppenwahl_r${s.runde}');
          s.weiter();
        }
      case PartyPhase.anklage:
        // „Dein Moment“ (§3.5): Ist eine Nachfrage offen, nutzt das Skript eine, dann klagt es an.
        if (s.angeklagt == null && !_nachgefragt && s.nachfragenOffen > 0 && s.nachfrageOptionen.isNotEmpty) {
          _nachgefragt = true;
          s.nachfrage(s.nachfrageOptionen.first);
          await _foto('nachfrage');
        } else if (s.angeklagt == null) {
          await _foto('anklage');
          final pfad = s.spiel.pfad;
          final wer = switch (_anklage) {
            'richtig' => pfad,
            'falsch' => s.kernverdaechtige.firstWhere((p) => p != pfad),
            final x => x,
          };
          s.anklagen(wer);
        } else {
          s.weiter();
        }
      case PartyPhase.finale:
        await _foto('finale');
        if (!s.hatRueckblende) {
          // Akte ohne Simulation: nur ein Text als Rückblende, kein Zeitraffer.
          await _foto('rueckblende_text');
          s.weiter();
          return;
        }
        final dauer = s.rueckblende.schritte.last.minus(s.rueckblende.schritte.first) / (dev.zeitraffer ?? 25);
        // Das erste Rückblendenfoto liegt im Stromausfall, kurz nach dem Knall, in jedem
        // Pfad zur selben Kanon-Uhrzeit (F6-SICHT-04 Nr. 3). Höchstens 20 s warten.
        final stromausfall = Uhrzeit.parse('23:58:05');
        for (var i = 0; i < 400 && (s.rueckblendeZeit == null || s.rueckblendeZeit! < stromausfall); i++) {
          await Future<void>.delayed(const Duration(milliseconds: 50));
        }
        await _foto('rueckblende_1');
        for (var i = 2; i <= 3; i++) {
          await Future<void>.delayed(Duration(milliseconds: (dauer * 1000 * 0.2).round()));
          await _foto('rueckblende_$i');
        }
        await Future<void>.delayed(Duration(milliseconds: (dauer * 1000 * 0.45).round()));
        s.weiter();
      case PartyPhase.ende:
        return;
      default:
        await _foto('${s.phase.name}${s.runde > 0 ? '_r${s.runde}' : ''}');
        befragungenErledigen(s);
        s.weiter();
    }
  }

  /// Geht den laufenden Rundgang (Vorspiel oder Morgen, M7b) Station für
  /// Station ab: Je Station geht der Detektiv sichtbar los; wie im Streifzug
  /// kürzt das Skript den Weg nach [_wegFrist] ab, dann steht er an der
  /// Station. In der Mitte des Rundgangs ist die Fotostelle `vorspiel` bzw.
  /// `morgen`.
  Future<void> _rundgang() async {
    final s = sitzung;
    final teil = s.rundgang;
    if (teil == null) return;
    final mitte = s.rundgangStationen.length ~/ 2;
    const schritt = Duration(milliseconds: 50);
    while (s.rundgang == teil) {
      final nr = s.rundgangStation;
      await _warte();
      for (var i = 0; i * schritt.inMilliseconds < _wegFrist.inMilliseconds && (RundgangBildschirm.letzteKarte.value?.laeuft ?? false); i++) {
        await Future<void>.delayed(schritt);
      }
      RundgangBildschirm.letzteKarte.value?.abkuerzen();
      if (nr == mitte) await _foto(teil.name);
      if (s.rundgang != teil || s.rundgangStation != nr) continue;
      s.rundgangWeiter();
    }
  }

  /// Geht die Einstimmung (A-063) Schritt für Schritt durch. Am ersten Schritt
  /// jedes Teils ist eine Fotostelle (`vorgeschichte`, `vorstellung`).
  Future<void> _einstimmung() async {
    final s = sitzung;
    while (s.einstimmung != null) {
      final e = s.einstimmung!;
      if (e.nr == 1) await _foto(e.teil.name);
      await _warte();
      if (s.einstimmung != e) continue;
      s.einstimmungWeiter();
    }
  }

  /// „Dein Moment“ (Finale §3, `einfluss=1`): Reihum öffnet jede Rolle, die
  /// noch nicht gezogen hat, ihren Moment verdeckt und zieht den Zug, den ein
  /// Bot an ihrer Stelle zöge ([momentBotZug]). An der ersten verdeckten
  /// Ansicht der Runde ist die Fotostelle `moment_r<n>`. Ohne Schicht geschieht nichts.
  Future<void> _momentZiehen() async {
    final s = sitzung;
    final e = s.einflussAbend;
    if (e == null || !s.einfluss) return;
    // Alle Bots sehen dasselbe öffentliche Bild vor der Runde (wie beim Wechsel in die Ermittlung).
    final lage = e.botLage();
    var erste = true;
    for (final rolle in [...s.momentOffen]) {
      s.momentZeigen(rolle);
      await _warte();
      if (erste) await _foto('moment_r${s.runde}');
      erste = false;
      final z = momentBotZug(s, rolle, lage);
      s.momentZug(rolle, z.art, ziel: z.ziel, tipp: z.tipp);
    }
  }

  /// Der Zug, den ein Bot für [rolle] zöge ([botZug] aus dem Salz des Abends,
  /// öffentliches Bild [lage]). Passt er nicht zu dem, was die verdeckte Ansicht
  /// erlaubt, hilft die Rolle (in der Tipp-Runde mit dem ersten Tipp). Nur bei
  /// offener verdeckter Ansicht von [rolle].
  static ({ZugArt art, String? ziel, String? tipp}) momentBotZug(PartySitzung s, String rolle, BotLage lage) {
    final e = s.einflussAbend!;
    final m = s.momentSicht(rolle);
    final z = botZug(e.regeln, salz: e.salz, rolle: rolle, runde: s.runde, lage: lage);
    final ziele = m.ziele[z.art] ?? const <String>[];
    final passt = m.arten.contains(z.art) && (ziele.isEmpty ? z.ziel == null : ziele.contains(z.ziel)) && (m.tipps.isEmpty ? z.tipp == null : m.tipps.contains(z.tipp));
    if (passt) return (art: z.art, ziel: z.ziel, tipp: z.tipp);
    return (art: ZugArt.helfen, ziel: null, tipp: m.tipps.firstOrNull);
  }

  /// Wie [_momentZiehen], ohne Pausen und Fotostellen (Standbild-Einstieg `bis=`).
  static void momenteZiehen(PartySitzung s) {
    final e = s.einflussAbend;
    if (e == null || !s.einfluss) return;
    final lage = e.botLage();
    for (final rolle in [...s.momentOffen]) {
      s.momentZeigen(rolle);
      final z = momentBotZug(s, rolle, lage);
      s.momentZug(rolle, z.art, ziel: z.ziel, tipp: z.tipp);
    }
  }

  /// Erledigt die Befragungen der laufenden Runde (Modell befragung, A-051): jede
  /// feste und so viele freie, wie die Runde erlaubt, je mit der ersten Frage.
  /// Reihum ist die Person danach beantwortet. Ohne Befragungen geschieht nichts.
  static void befragungenErledigen(PartySitzung s) {
    // Im Druckspiel stehen die Befragungen auf dem Bogen; die App führt sie nicht.
    if (s.phase != PartyPhase.gespraeche || s.befragungAufPapier) return;
    var frei = s.befragungenFrei;
    for (final k in s.befragungen) {
      if (k.erledigt) continue;
      if (!k.gefragt) {
        if (!k.pflicht) {
          if (frei <= 0) continue;
          frei--;
        }
        s.befragen(k.id, 0);
      }
      if (k.mensch) s.befragungErledigt(k.id);
    }
    // Allein in den Akten ohne Streifzug stehen hier Gespräche, die gelesen sein wollen.
    if (s.solo) {
      for (final g in s.soloGespraeche) {
        s.soloGespraechGelesen(g.id);
      }
    }
  }

  /// Wie [vorspielen], mit dem Randgespräch aus `gespraech=`: Es beginnt in den
  /// Entscheidungen der ersten Runde; liegt [ziel] dahinter, wird es beendet.
  static void vorspielenMitGespraech(PartySitzung s, PartyDev dev, PartyPhase ziel) {
    final figur = dev.gespraech;
    if (figur == null || ziel.index < PartyPhase.entscheidungen.index) return vorspielen(s, dev, ziel);
    vorspielen(s, dev, PartyPhase.entscheidungen);
    // Ein laufender Auftakt-Zug sperrt die Karte: erst zu Ende spielen.
    for (var i = 0; s.zug != null && i < 12; i++) {
      final z = s.zug!;
      switch (z.phase) {
        case RundenZugPhase.aktion: s.aktionFertig(z.aktion);
        case RundenZugPhase.wurf: s.wuerfeln();
        case RundenZugPhase.tischruf: s.tischruf(Tischruf.umweg);
        case RundenZugPhase.fund: s.fundGelesen();
      }
    }
    if (s.letzterFund != null) s.fundGelesen();
    if (s.randgespraechBeginnen(figur)) {
      final weiter = ziel != PartyPhase.entscheidungen;
      for (var i = 0; (weiter || i < dev.gespraechSchritte) && !s.gespraech!.fertig; i++) {
        s.randgespraechWaehlen(s.gespraech!.wahlen.first);
      }
      if (weiter) s.randgespraechBeenden();
    }
    if (ziel != PartyPhase.entscheidungen) vorspielen(s, dev, ziel);
  }

  /// Ohne Pausen bis zu [ziel] vorspielen (Sichtprüfung, Fotos einzelner Abschnitte).
  static void vorspielen(PartySitzung s, PartyDev dev, PartyPhase ziel) {
    var schritte = 0;
    while (s.phase != ziel && s.phase != PartyPhase.ende && schritte++ < 500) {
      switch (s.phase) {
        case PartyPhase.titel:
          s.zurEinrichtung();
        case PartyPhase.einrichtung:
          s.einrichten(rollen: dev.rollen ?? 7, detektiv: dev.detektiv, solo: dev.solo, code: dev.fallCode(s.kanon), fassung: dev.fassungFuer(s), einstimmung: dev.einstimmungFuer(s), einfluss: dev.einflussFuer(s), kombinieren: dev.kombinieren);
        case PartyPhase.entscheidungen:
          // Nur der explizite Standbild-Einstieg überspringt das Rendering.
          // Der vollständige E2E-Lauf unten wartet auf echte Kartenaktionen.
          final z = s.zug;
          if (z != null) {
            switch (z.phase) {
              case RundenZugPhase.aktion: s.aktionFertig(z.aktion);
              case RundenZugPhase.wurf: s.wuerfeln();
              case RundenZugPhase.tischruf: s.tischruf(Tischruf.umweg);
              case RundenZugPhase.fund: s.fundGelesen();
            }
            continue;
          }
          final e = s.laufendeEntscheidung;
          if (e == null) {
            s.weiter();
          } else {
            s.schlageVor(e.richtig[s.spiel.pfad]!);
            s.bestaetigen();
            if (!s.mitWuerfel) s.fundGelesen();
          }
        case PartyPhase.gruppenwahl:
          if (s.offeneWaehler.isEmpty) {
            s.weiter();
          } else {
            final r = s.offeneWaehler.first;
            s.zeigeVerdeckt(r);
            s.stimme(r, kooperativ: true);
          }
        case PartyPhase.anklage:
          if (s.angeklagt == null) s.anklagen(s.spiel.pfad);
          s.weiter();
        default:
          // Einstimmung (A-063) und Vorspiel (M7b) überspringt der Standbild-Einstieg.
          if (s.einstimmung != null) {
            s.einstimmungUeberspringen();
            continue;
          }
          if (s.rundgang != null) {
            s.rundgangUeberspringen();
            continue;
          }
          befragungenErledigen(s);
          // „Dein Moment“: Erst ziehen alle ihren Moment, dann geht es in die Ermittlung.
          if (s.phase == PartyPhase.gespraeche) momenteZiehen(s);
          s.weiter();
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Streifzug (Langer Abend M7b)

  /// Fotostellen des Streifzugs, die je Runde schon gemeldet sind.
  final _streifzugFotos = <String>{};

  /// Erkundungsorte, zu denen das Skript schon aufgebrochen ist (ein abgelöster Weg zählt nicht noch einmal).
  final _erkundungVersucht = <String>{};

  /// Seit wann der laufende geführte Weg dauert (abkürzen nach [_wegFrist]).
  DateTime? _wegSeit;

  /// So lange läuft ein Weg sichtbar, dann kürzt das Skript ihn ab.
  static const _wegFrist = Duration(milliseconds: 1500);

  /// Je Runde gehen fünf der fünfzehn Erkundungsorte: drei in den Gesprächen,
  /// zwei zwischen den Entscheidungen (reihum genau der Deckel).
  static const _erkundungenGespraeche = 3, _erkundungenJeRunde = 5;

  /// Die Kennungen der Erkundungsorte in Dateireihenfolge (aus der Welt des Bildschirms).
  List<String> get _erkundungsOrte => sitzung.streifzug.orte;

  /// Erkundungsorte der laufenden Runde: in den Gesprächen die ersten drei, in den Entscheidungen die übrigen zwei.
  List<String> _erkundungsPlan({required bool gespraeche}) {
    final r = sitzung.runde;
    final alle = _erkundungsOrte;
    final runde = [for (var i = (r - 1) * _erkundungenJeRunde; i < r * _erkundungenJeRunde && i < alle.length; i++) alle[i]];
    return gespraeche ? runde.take(_erkundungenGespraeche).toList() : runde.skip(_erkundungenGespraeche).toList();
  }

  Future<void> _fotoEinmal(String name) async {
    if (_streifzugFotos.add(name)) await _foto(name);
  }

  /// Läuft ein geführter Weg? Dann nach [_wegFrist] abkürzen und `true`.
  bool _unterwegs() {
    final st = sitzung.streifzug;
    if (st.unterwegs == null && st.modus != StreifzugModus.rueckweg) {
      _wegSeit = null;
      return false;
    }
    final seit = _wegSeit ??= DateTime.now();
    if (DateTime.now().difference(seit) >= _wegFrist) st.abkuerzen();
    return true;
  }

  /// Eine offene Karte des Streifzugs bearbeiten: Befragung führen, Erkundung lesen, dann zudecken.
  Future<void> _karteBearbeiten(String offen) async {
    final s = sitzung;
    final r = s.runde;
    if (offen.startsWith('treff:')) {
      await _fotoEinmal('treffpunkt_r$r');
      final id = offen.substring('treff:'.length);
      final k = s.befragungen.where((k) => k.id == id).firstOrNull;
      if (k != null && !k.erledigt) {
        if (!k.gefragt) s.befragen(k.id, 0);
        if (k.mensch) s.befragungErledigt(k.id);
      }
    } else if (offen.startsWith('erkunde:')) {
      await _fotoEinmal('erkundung_r$r');
    }
    s.streifzug.schliessen();
  }

  Future<void> _streifzugGespraeche() async {
    final s = sitzung;
    final st = s.streifzug;
    final r = s.runde;
    if (!st.bereit || _unterwegs()) return;
    final offen = st.offen;
    if (offen == 'start') {
      // Rundenstart mit Erzähltext und Uhrzeit: dieselbe Fotostelle wie im kurzen Abend.
      await _fotoEinmal('gespraeche_r$r');
      st.schliessen();
      return;
    }
    if (offen != null) return _karteBearbeiten(offen);
    await _fotoEinmal('gespraeche_r$r');
    await _fotoEinmal('streifzug_r$r');
    var frei = s.befragungenFrei;
    for (final k in s.befragungen) {
      if (k.erledigt) continue;
      if (!k.pflicht && !k.gefragt) {
        if (frei <= 0 || !k.waehlbar) continue;
        frei--;
      }
      if (st.gehe('treff:${k.id}')) return;
      // Ohne Weg zum Treffpunkt (sollte nie sein): die Befragung wie am Tisch führen.
      if (!k.gefragt) s.befragen(k.id, 0);
      if (k.mensch) s.befragungErledigt(k.id);
      return;
    }
    if (await _naechsteErkundung(gespraeche: true)) return;
    await _momentZiehen();
    s.weiter();
  }

  /// Bricht zum nächsten geplanten Erkundungsort der Runde auf; `false`, wenn keiner mehr offen ist.
  Future<bool> _naechsteErkundung({required bool gespraeche}) async {
    final s = sitzung;
    if (!s.erkundungFrei) return false;
    for (final id in _erkundungsPlan(gespraeche: gespraeche)) {
      if (s.erkundet.contains(id) || _erkundungVersucht.contains(id)) continue;
      if (s.streifzug.gehe('erkunde:$id')) {
        _erkundungVersucht.add(id);
        return true;
      }
    }
    return false;
  }

  Future<void> _streifzugEntscheiden() async {
    final s = sitzung;
    final st = s.streifzug;
    if (!st.bereit || _unterwegs()) return;
    if (st.modus == StreifzugModus.entscheidung || s.folgenOffen) return _entscheiden();
    final offen = st.offen;
    if (offen != null) return _karteBearbeiten(offen);
    final entscheidung = s.laufendeEntscheidung != null || s.zug != null;
    // Zwischen den Entscheidungen frei erkunden, dann zurück in den Keller.
    if (await _naechsteErkundung(gespraeche: false)) return;
    if (entscheidung) {
      st.zurEntscheidung();
      return;
    }
    return _entscheiden();
  }

  Future<void> _entscheiden() async {
    final s = sitzung;
    // „Dein Moment“: Zu Beginn der Ermittlung liegen die Folgen offen; erst lesen, dann ermitteln.
    if (s.folgenOffen) {
      await _foto('folgen_r${s.runde}');
      s.folgenGelesen();
      return;
    }
    final zug = s.zug;
    if (zug != null) {
      switch (zug.phase) {
        case RundenZugPhase.aktion:
          if (_fotografierteAktionen.add(zug.aktion)) await _foto('aktion_${zug.id}_${zug.aktion}');
          // Kein Teleport, kein aktionFertig: Flame muss Weg UND Pose abspielen.
          return;
        case RundenZugPhase.wurf:
          await _foto('wurf_${zug.id}_${zug.aktion}');
          s.wuerfeln();
          return;
        case RundenZugPhase.tischruf:
          await _foto('pech_${zug.id}_${zug.aktion}');
          s.tischruf(zug.wurf!.anlauf.isOdd ? Tischruf.umweg : Tischruf.nochmal);
          return;
        case RundenZugPhase.fund:
          if (zug.istAuftakt) {
            await _foto('auftakt_fund');
            s.fundGelesen();
            return;
          }
      }
    }
    final fund = s.letzterFund;
    if (fund != null) {
      await _foto('fund_${fund.entscheidung}');
      s.fundGelesen();
      return;
    }
    final v = s.vorschlag;
    if (v != null) {
      // Mit „Dein Moment“ trägt die Rückfrage das Abzeichen des Tischwerts (§3.3), wenn er nicht 0 ist.
      final abzeichen = (s.tischwert(v.option) ?? 0) != 0 ? '_abzeichen' : '';
      await _foto('endgueltig_${v.entscheidung}$abzeichen');
      s.bestaetigen();
      return;
    }
    final e = s.laufendeEntscheidung;
    if (e == null) {
      if (!s.kannWeiter) throw StateError('Eine offene Aktion darf keine Runde beenden.');
      await _foto('entscheidungen_fertig_r${s.runde}');
      s.weiter();
      return;
    }
    final pfad = s.spiel.pfad;
    final richtig = e.richtig[pfad]!;
    final option = switch (_entscheidungen) {
      'schlecht' => e.optionen.firstWhere((o) => o.id != richtig).id,
      'erste' => s.optionen(e.id).first.id,
      _ => richtig,
    };
    await _foto('ziel_${e.id}');
    s.schlageVor(option);
  }
}
