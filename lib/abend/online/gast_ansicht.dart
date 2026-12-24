import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:mordakte_core/mordakte_core.dart' show Abendfassung, Besetzung, Einstimmung, Enden, EndeRegel, LookDef;
import 'package:mordakte_core/runden.dart' show KartenArt, Sitz, Stufe;
import 'package:mordakte_netz/mordakte_netz.dart' show VerbindungsStatus;

import '../../karten/widgets/karten_ansicht.dart' show KartenTexte;
import '../../l10n/lookup.dart';
import '../../netz/relay_einstellung.dart';
import '../../party/bildschirme/erzaehlerpult.dart' show VorleserKarte;
import '../../party/aufloesungsblatt.dart';
import '../../party/daten.dart';
import '../../party/einstimmungsbilder.dart';
import '../../party/ersthinweis.dart';
import '../../party/gruppenfoto.dart';
import '../../party/pinnwand.dart';
import '../../party/rueckblende_ansicht.dart';
import '../../party/rueckblendebilder.dart';
import '../../party/schon_gesagt.dart';
import '../../stil/mappe/online_bausteine.dart';
import '../../stil/stil.dart';
import 'ansicht.dart';
import 'gast_befragung.dart';
import 'gast_diashow.dart';
import 'gast_dienst.dart';
import 'gast_einstimmung.dart';
import 'gast_erzaehler.dart';
import 'gast_ermittlung.dart';
import 'gast_lese_sitzung.dart';
import 'gast_lobby.dart';
import 'gast_moment.dart';
import 'gast_rundgang.dart';
import 'gast_streifzug.dart';
import 'gast_uhr.dart';
import 'nacht_seite.dart';
import 'online_teile.dart';

/// Schickt eine Raumnachricht; Ablehnungen zeigt die Seite selbst als Meldung.
typedef GastBefehl = Future<void> Function(Map<String, Object?> nachricht);

/// Was die Gastseite für den aktuellen Abschnitt zeigt: Kopfzeilen, Inhalt und
/// Aktionsleiste. Alles stammt aus der Ansicht des Raums ([GastDienst.ansicht]),
/// der Positivliste für dieses Gerät, nie aus eigenem Wissen über den Fall.
class GastSeiteninhalt {
  const GastSeiteninhalt({this.marke, this.titel, this.schriftzug, this.untertitel, this.auftritt, this.kinder = const [], this.aktionen = const []});

  final String? marke;
  final String? titel;

  /// Statt [titel] der Schriftzug der Akte (Lobby).
  final Widget? schriftzug;
  final String? untertitel;

  /// Wer groß im Raum steht; `null`, wenn der Inhalt selbst das Bild ist.
  final GastAuftritt? auftritt;
  final List<Widget> kinder;
  final List<Widget> aktionen;

  GastSeiteninhalt mitAuftritt(GastAuftritt? a) =>
      GastSeiteninhalt(marke: marke, titel: titel, schriftzug: schriftzug, untertitel: untertitel, auftritt: a, kinder: kinder, aktionen: aktionen);
}

/// Die große Figur eines Abschnitts: wie viel Höhe sie hochkant bekommt und ob am PC neben dem
/// Inhalt Platz für sie bleibt.
class GastAuftritt {
  const GastAuftritt({required this.figur, this.hoehe = 0.3, this.amPc = false});

  final Widget figur;
  final double hoehe;
  final bool amPc;
}

/// Wer im laufenden Abschnitt groß im Raum steht: in der Rolle und den stillen Abschnitten du selbst,
/// in den Gesprächen dein Gegenüber, bei der Ermittlung der Detektiv, in der Auflösung der Täter.
/// Wer gerade vorliest oder ermittelt, braucht den Platz für den Text.
GastAuftritt? _auftritt(GastKontext c) {
  final id = c.rolle ?? (c.ermittelt ? c.detektivId : null);
  GastAuftritt? buesten(Iterable<String?> wer, {double hoehe = 0.3, bool amPc = false}) {
    final looks = [for (final w in wer) ?c.aussehen(w)];
    return looks.isEmpty ? null : GastAuftritt(figur: Buesten(looks, key: ValueKey(wer.join(','))), hoehe: hoehe, amPc: amPc);
  }

  final still = c.ermittelt || c.erzaehlerTexte.isNotEmpty;
  return switch (c.phase) {
    'rollen' => buesten([id], hoehe: 0.44, amPc: true),
    'intro' when !still && gastEinstimmungSchritt(c) == null && gastRundgang(c) == null && !gastMitDiashow(c) => buesten([id]),
    'gespraeche' when !still => buesten({for (final g in jMaps(c.privat['gespraeche'])) jText(g['partner'])}.take(3).toList().nichtLeerOder([id]), hoehe: 0.34, amPc: true),
    'entscheidungen' when !still => buesten([c.detektivId], hoehe: 0.26),
    'gruppenwahl' when !still => buesten([id], hoehe: 0.34, amPc: true),
    'bonus' || 'resuemee' when !still => buesten([id], hoehe: 0.26),
    'aufloesung' => buesten([jText(jMap(c.v['aufloesung'])['pfad'])], hoehe: 0.42),
    _ => null,
  };
}

extension on List<String?> {
  List<String?> nichtLeerOder(List<String?> sonst) => isEmpty ? sonst : this;
}

/// Ein Teil der Gastseite, der am breiten Bildschirm in die linke Spalte wandert (die Runde am Tisch).
class GastRand extends StatelessWidget {
  const GastRand({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// Lesezugriff auf Ansicht, Akte und Texte für die Bausteine unten.
class GastKontext {
  GastKontext({required this.context, required this.dienst, required this.befehl, required this.belohnung});

  final BuildContext context;
  final GastDienst dienst;
  final GastBefehl befehl;

  /// Wechselt nach dem Ende des Abends zur Belohnung (`null`: noch nicht möglich).
  final VoidCallback? belohnung;

  L get l => L.of(context);
  MSchrift get t => MSchrift.von(context);
  MFarben get f => MFarben.von(context);

  Map<String, Object?> get v => dienst.ansicht;
  Map<String, Object?> get privat => jMap(v['privat']);
  String get phase => jText(v['phase'], 'lobby');
  int get runde => jZahl(v['runde']);

  /// Kurzer oder langer Abend (M7b): Der Raum zeigt `fassung` nur beim
  /// langen Abend; ohne den Schlüssel ist es der kurze.
  Abendfassung get fassung => Abendfassung.lesen(v['fassung']);

  /// Gehört die Rundenuhr zum laufenden Abschnitt? Kurz in den Gesprächen,
  /// lang im ganzen Streifzug (Gespräche und Entscheidungen), wie im Raum.
  bool get uhrInPhase => phase == 'gespraeche' || (fassung.istLang && phase == 'entscheidungen');
  bool get verbunden => dienst.status == VerbindungsStatus.verbunden;
  PartyDaten? get daten => dienst.daten;
  List<SpielerInfo> get spieler => spielerAusAnsicht(v);
  String get ichId => dienst.spielerId;

  SpielerInfo? get ich {
    for (final s in spieler) {
      if (s.id == ichId) return s;
    }
    return null;
  }

  /// Dossier dieses Geräts (`null` für Detektiv, Erzähler und Assistenz).
  Map<String, Object?>? get dossier => privat['dossier'] is Map ? jMap(privat['dossier']) : null;
  String? get rolle => privat['rolle'] is String ? privat['rolle'] as String : null;

  /// Sitz dieses Geräts (Langer Abend M3); in der Lobby ohne Sitz `null`.
  Sitz? get sitz => ich?.sitz;

  /// Liest dieses Gerät vor (Vorleser-Sitz: Erzähler, sonst Detektiv)?
  bool get vorleser => privat['vorleser'] == true;

  /// Erzähltext für dieses Gerät: vor dem Finale nur beim Vorleser (privat),
  /// ab dem Finale für alle (öffentlich).
  List<String> get erzaehlerTexte => privat['erzaehler'] is List ? jTexte(privat['erzaehler']) : jTexte(v['erzaehler']);

  /// `w` für eine Detektivin; für einen Detektiv und in der Lobby `null` (die Figur aus dem Kanon).
  String? get detektivGeschlecht => v['detektivGeschlecht'] is String ? v['detektivGeschlecht'] as String : null;

  /// Wer gerade leitet („Weiter“) und vorliest, wie im Raum
  /// (`SchlosskellerRaum.vorleser`): der Erzähler-Sitz, solange er verbunden
  /// ist, sonst der Detektiv-Sitz, sonst der Gastgeber. In der Lobby niemand.
  String? get leiterId {
    if (phase == 'lobby') return null;
    for (final sitz in [Sitz.erzaehler, Sitz.detektiv]) {
      for (final s in spieler) {
        if (s.sitz == sitz && s.online) return s.id;
      }
    }
    return jText(v['host']).isEmpty ? null : jText(v['host']);
  }

  /// Leitet dieses Gerät gerade den Abend?
  bool get leitet => leiterId == ichId;

  /// Name dessen, der gerade leitet und vorliest.
  String get leiterName => nameVon(leiterId);

  /// Ermittelt dieses Gerät (Detektiv-Sitz oder Vertretung, privat `detektiv`)?
  bool get ermittelt => privat['detektiv'] == true;

  /// Kennt die Akte einen Erzähler-Sitz (heute der Schlosskeller)? Solange sie
  /// lädt, verrät es die Ansicht: Nur dort steht `erzaehlerLiest`.
  bool get mitErzaehlerSitz => daten?.mitErzaehlerSitz ?? v.containsKey('erzaehlerLiest');

  /// Wie die Akte den Ermittler nennt (Etikett des Detektiv-Sitzes): in den
  /// Noir-Akten „Inspektor“, im Gewölbe „Geburtstagskind“, im Schlosskeller
  /// „Detektiv“ (`ui.allgemein.detektiv`). Altakten bleiben so unverändert.
  String get detektivWort => detektivBezeichnung(l, daten);

  /// Nummer dieses Platzes am Tisch, zweistellig (Reiter der Mappe).
  String get platzNr {
    final i = spieler.indexWhere((s) => s.id == ichId);
    return '${i < 0 ? 1 : i + 1}'.padLeft(2, '0');
  }

  /// Name eines Platzes (Gerätekennung → Name), sonst leer.
  String nameVon(String? id) {
    for (final s in spieler) {
      if (s.id == id) return s.name;
    }
    return '';
  }

  String figurName(String? id) {
    if (id == null || id.isEmpty) return '';
    final n = daten?.kanon.figur(id)?['name'];
    return n is String ? n : id;
  }

  String figurTitel(String? id) {
    if (id == null) return '';
    final n = daten?.kanon.figur(id);
    final titel = n?['roleTitle'] ?? n?['title'];
    return titel is String ? titel : '';
  }

  Color? figurFarbe(String? id) {
    if (id == null) return null;
    final code = daten?.kanon.figur(id)?['colorCode'];
    if (code is String && RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(code)) return Color(int.parse(code.substring(1), radix: 16) | 0xFF000000);
    return null;
  }

  /// Aussehen einer Figur für Fotoabzüge (`null`: Schattenriss).
  LookDef? aussehen(String? id) => onlineAussehen(daten, id, detektiv: detektivGeschlecht);

  /// Kennung der Detektivfigur der Akte (das Gerät auf dem Detektiv-Sitz spielt sie).
  String? get detektivId => onlineDetektivId(daten);

  /// Name am Tisch zu einer Figur: Gast mit dieser Rolle, der Platz auf dem
  /// Detektiv-Sitz für den Detektiv, sonst der Figurenname (ein Bot spielt sie).
  String personAmTisch(String id) {
    if (id == detektivId) {
      if (onlineDetektivPlatz(spieler) case final d?) return d.name;
    }
    for (final s in spieler) {
      if (s.rolle == id) return s.name;
    }
    return figurName(id);
  }

  String stufeWort(String kurz) {
    final stufe = Stufe.values.where((s) => s.kurz == kurz).firstOrNull;
    return switch (stufe) {
      Stufe.erfolg => l.online_stufe_erfolg,
      Stufe.teilerfolg => l.online_stufe_teilerfolg,
      Stufe.pech => l.online_stufe_pech,
      null => kurz,
    };
  }

  String stufeName(String name) => switch (name) {
        'erfolg' => l.online_stufe_erfolg,
        'teilerfolg' => l.online_stufe_teilerfolg,
        'pech' => l.online_stufe_pech,
        _ => name,
      };

  /// Die Regel des erreichten Endes aus der Akte (Name, richtige Anklage), sobald sie geladen ist.
  EndeRegel? endeRegel(String id) {
    final d = daten;
    if (d == null) return null;
    for (final r in Enden(d.kanon).regeln) {
      if (r.id == id) return r;
    }
    return null;
  }
}

/// Baut den Inhalt für den aktuellen Abschnitt der Ansicht.
GastSeiteninhalt baueGastSeite(GastKontext c) {
  final inhalt = _inhalt(c);
  return inhalt.auftritt != null ? inhalt : inhalt.mitAuftritt(_auftritt(c));
}

GastSeiteninhalt _inhalt(GastKontext c) {
  final l = c.l;
  final marke = l.online_gast_marke(raumCodeAnzeige(c.dienst.raumCode));
  final phase = c.phase;
  final rundenMarke = c.runde > 0 ? l.online_runde(c.runde) : marke;
  switch (phase) {
    case 'lobby':
      return gastLobby(c, marke);
    case 'rollen':
      return _rollen(c);
    // Einstimmung (A-063): Vorgeschichte und Vorstellung vor Vorspiel und Diashow (gast_einstimmung.dart).
    case 'intro' when gastEinstimmungSchritt(c) != null:
      return _abschnitt(c, rundenMarke, gastEinstimmungTitel(c, gastEinstimmungSchritt(c)!), [?gastVorstellungAmRand(c), GastEinstimmung(kontext: c)],
          mitErzaehlertext: false, vorleserKarte: false, weiter: false, aktionen: gastEinstimmungAktionen(c));
    // Langer Abend (M7b): erst das Vorspiel, dann die Diashow (gast_rundgang.dart).
    case 'intro' when gastRundgang(c) != null:
      return _abschnitt(c, rundenMarke, l.rundgang_vorspiel, [GastRundgang(kontext: c)],
          mitErzaehlertext: false, vorleserKarte: false, weiter: false, aktionen: gastRundgangAktionen(c));
    // Diashow zur Einleitung (M4): Bild für alle, Text nur beim Vorleser (gast_diashow.dart).
    case 'intro' when gastMitDiashow(c):
      return _abschnitt(c, rundenMarke, l.online_phase_intro, [GastDiashow(kontext: c)], mitErzaehlertext: false);
    case 'intro':
      final bild = _auftaktBild(c);
      return _abschnitt(c, rundenMarke, l.online_phase_intro, [?bild], vorleserKarte: bild == null);
    // Langer Abend (M7b): Der Gast-Detektiv geht auf Streifzug (gast_streifzug.dart).
    case 'gespraeche' || 'entscheidungen' when c.ermittelt && c.fassung.istLang && c.v['streifzug'] is Map:
      return _abschnitt(c, rundenMarke, phase == 'gespraeche' ? l.online_phase_gespraeche : l.online_phase_entscheidungen, [?gastMomentAufruf(c), gastDetektivStreifzug(c)]);
    // Der Gast auf dem Detektiv-Sitz ermittelt selbst (M3, gast_ermittlung.dart).
    // „Dein Moment“ (Finale §3): wer leitet, gibt den letzten Aufruf; wer eine Figur spielt, zieht.
    case 'gespraeche' when c.ermittelt:
      return _abschnitt(c, rundenMarke, l.online_phase_gespraeche, [?gastMomentAufruf(c), gastDetektivGespraeche(c)]);
    case 'gespraeche':
      return _abschnitt(c, rundenMarke, l.online_phase_gespraeche,
          [?gastStreifzugStatus(c), ?gastMomentAufruf(c), ?gastMomentKarte(c), ?gastMomentHinweis(c), _gespraeche(c)]);
    case 'entscheidungen' when c.ermittelt:
      return _abschnitt(c, rundenMarke, l.online_phase_entscheidungen, [GastErmittlung(key: ValueKey('ermittlung-${c.runde}'), kontext: c)]);
    case 'entscheidungen':
      return _abschnitt(c, rundenMarke, l.online_phase_entscheidungen, [?gastStreifzugStatus(c), _ermittlung(c)]);
    case 'gruppenwahl':
      return _abschnitt(c, rundenMarke, l.online_phase_gruppenwahl, [GastGruppenwahl(key: ValueKey('wahl-${c.runde}'), kontext: c)]);
    case 'bonus':
      return _abschnitt(c, rundenMarke, l.online_phase_bonus, [?_funde(c)]);
    // „Dein Moment“: im Zwischenresümee die Leisten und Gerüchte der Runde für alle.
    case 'resuemee':
      return _abschnitt(c, rundenMarke, l.online_phase_resuemee, [if (c.ermittelt) GastResuemeeBogen(kontext: c), ?gastEinflussWirkungen(c), ?_funde(c)]);
    case 'anklage' when c.ermittelt:
      return _abschnitt(c, marke, l.online_phase_anklage, [GastAnklage(kontext: c), ?_funde(c, eigenesNotizbuch: true)]);
    case 'anklage':
      return _abschnitt(c, marke, l.online_phase_anklage, [if (c.dossier != null) gastHinweis(Ersthinweis.gastAnklage), ..._anklage(c)]);
    case 'finale':
      return _abschnitt(c, marke, l.online_phase_finale, [?_rueckblende(c), _erzaehler(c, nebeneinander: true)],
          mitErzaehlertext: false, aktionen: _belohnungOhneGastgeber(c));
    case 'aufloesung':
      return _abschnitt(c, marke, l.online_phase_aufloesung, [..._aufloesungsBlaetter(c), _aufloesung(c), ?gastEinflussAufloesung(c)],
          mitErzaehlertext: false, aktionen: _belohnungOhneGastgeber(c));
    // Langer Abend (M7b): nach der Auflösung der Morgen, dann das Schlussbild.
    case 'ende' when gastRundgang(c) != null:
      return _abschnitt(c, marke, l.rundgang_morgen, [GastRundgang(kontext: c)],
          mitErzaehlertext: false, vorleserKarte: false, weiter: false, aktionen: [...gastRundgangAktionen(c), ..._belohnungOhneGastgeber(c)]);
    case 'ende':
      return _ende(c, marke);
    default:
      return _abschnitt(c, marke, l.online_phase_unbekannt, []);
  }
}

// ---------------------------------------------------------------- Bausteine

/// Hinweiszettel für Neulinge auf der Gastseite. Der Schlüssel hält ihn fest, wenn darüber etwas
/// dazukommt: Sonst gälte er als gelesen, sobald die Ansicht sich ändert.
Widget gastHinweis(Ersthinweis hinweis) =>
    ErstHinweis(hinweis, key: ValueKey('gast-hinweis-${hinweis.name}'), solo: true, rand: const EdgeInsets.only(top: MMass.s8, bottom: MMass.s20));

/// Ein Abschnitt des Inhalts mit Überschrift. Nur was gerade zählt ([hervorgehoben]) liegt auf einer
/// Tafel, alles andere steht frei auf dem Raum.
class _Block extends StatelessWidget {
  const _Block({required this.titel, required this.kinder, this.hervorgehoben = false});

  final String? titel;
  final List<Widget> kinder;
  final bool hervorgehoben;

  @override
  Widget build(BuildContext context) {
    final kopf = titel;
    final spalte = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (kopf != null) OnlineRegisterKopf(kopf.toUpperCase()),
        ...kinder,
      ],
    );
    return Padding(
      padding: EdgeInsets.only(bottom: hervorgehoben ? MMass.s20 : MMass.s24),
      child: hervorgehoben ? MBlatt(hervorgehoben: true, child: spalte) : spalte,
    );
  }
}

/// Zeile zum Warten mit Abstand nach unten.
Widget _notiz(String text, {Key? textKey, String? titel, String? stempel, bool gross = false, bool uhr = true}) => Padding(
      padding: const EdgeInsets.only(bottom: MMass.s20),
      child: OnlineWarteNotiz(text: text, textKey: textKey, titel: titel, stempel: stempel, gross: gross, uhr: uhr),
    );

/// Kopf einer Figur in einer Liste.
Widget _foto(GastKontext c, String? id, {double groesse = 56}) => OnlineKopf(look: c.aussehen(id), groesse: groesse, farbe: c.figurFarbe(id));

/// Erzähltext (fertige Texte aus der Ansicht) frei auf dem Raum, der erste Satz im Licht. Vor dem
/// Finale hat ihn nur der Vorleser-Sitz.
Widget _erzaehler(GastKontext c, {bool nebeneinander = false}) {
  final bloecke = c.erzaehlerTexte;
  if (bloecke.isEmpty) return const SizedBox.shrink();
  final spalten = nebeneinander && bloecke.length > 1 && MRahmen.doppelseite(c.context);
  final blaetter = [
    for (var i = 0; i < bloecke.length; i++)
      Padding(
        padding: const EdgeInsets.only(bottom: MMass.s20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (i == 0) OnlineRegisterKopf(c.l.online_erzaehler_titel.toUpperCase()),
            // Schmal und mit großer Schrift bricht kein Wort mitten durch (wie am Tisch).
            MGanzeWorte(bloecke[i], stil: spalten ? MPapierSchrift.erzaehler.copyWith(fontSize: 18) : MPapierSchrift.erzaehler, minimum: 14),
          ],
        ),
      ),
  ];
  return spalten ? MSpalten(ab: 0, kinder: blaetter) : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: blaetter);
}

/// Eine Zeile Text mit kleinem Keil davor.
Widget _punkt(String text) => Padding(
      padding: const EdgeInsets.only(bottom: MMass.s8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 9, right: 10),
            child: MSignalstrich(breite: 11, hoehe: 7),
          ),
          Expanded(child: Text(text, style: MPapierSchrift.text)),
        ],
      ),
    );

/// Alle am Tisch: am Handy eine Reihe zum Wischen, am PC eine Liste in der linken Spalte.
Widget _tisch(GastKontext c) {
  final spieler = c.spieler;
  final breit = MRahmen.doppelseite(c.context);
  return GastRand(
    child: Padding(
      padding: const EdgeInsets.only(top: MMass.s8, bottom: MMass.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OnlineRegisterKopf(c.l.online_tisch_titel.toUpperCase()),
          if (breit)
            for (var i = 0; i < spieler.length; i++) _platz(c, spieler[i], i)
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [for (final (i, s) in spieler.indexed) Padding(padding: EdgeInsets.only(left: i == 0 ? 0 : 14), child: _platzKachel(c, s))],
              ),
            ),
        ],
      ),
    ),
  );
}

/// Was unter dem Namen eines Platzes steht: Sitz, sonst Figur; dazu das Zeichen ohne Gesicht.
({String text, IconData icon}) _platzAngabe(GastKontext c, SpielerInfo s) {
  final l = c.l;
  final figur = s.rolle == null ? '' : c.figurName(s.rolle);
  return switch (s.sitz) {
    Sitz.erzaehler => (text: l.abend_platz_erzaehler, icon: Icons.menu_book_rounded),
    Sitz.detektiv => (text: c.detektivWort, icon: Icons.search_rounded),
    _ when s.istGastgeber => (text: l.online_spielleitung, icon: Icons.star_rounded),
    Sitz.assistenz => (text: l.online_assistenz, icon: Icons.visibility_outlined),
    _ when s.rolle == null => (text: l.online_assistenz, icon: Icons.visibility_outlined),
    _ => (text: figur == s.name ? '' : figur, icon: Icons.person_rounded),
  };
}

/// Der Detektiv-Sitz spielt den Detektiv: Sein Bild zeigt ihn, auch wenn er keine Rolle hat.
String? _platzFigur(GastKontext c, SpielerInfo s) => s.rolle ?? (s.sitz == Sitz.detektiv ? c.detektivId : null);

Widget _platzKachel(GastKontext c, SpielerInfo s) {
  final l = c.l;
  final (:text, :icon) = _platzAngabe(c, s);
  final figur = _platzFigur(c, s);
  final ich = s.id == c.ichId;
  return SizedBox(
    width: 88,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        OnlineKopf(look: c.aussehen(figur), groesse: 84, farbe: c.figurFarbe(figur), blass: !s.online, icon: icon),
        const SizedBox(height: 6),
        MGanzeWorte(s.name, textAlign: TextAlign.center, stil: MPapierSchrift.ueberschrift.copyWith(fontSize: 17, color: ich ? c.f.akzentHell : null), minimum: 10),
        MGanzeWorte(
          s.online ? [if (ich) l.common_you, if (text.isNotEmpty) text].join(' · ') : l.online_getrennt,
          textAlign: TextAlign.center,
          stil: MPapierSchrift.leise.copyWith(fontSize: 13, color: s.online ? null : onlineWarnTinte),
          minimum: 8,
        ),
      ],
    ),
  );
}

Widget _platz(GastKontext c, SpielerInfo s, int nr) {
  final l = c.l;
  final (:text, :icon) = _platzAngabe(c, s);
  final figur = _platzFigur(c, s);
  return OnlinePlatzKarte(
    name: s.name,
    notiz: s.id == c.ichId ? '(${l.common_you})' : null,
    unter: text,
    look: c.aussehen(figur),
    farbe: c.figurFarbe(figur),
    zustand: s.online ? null : MChip(l.online_getrennt, icon: Icons.wifi_off_rounded, farbe: onlineWarnTinte),
    blass: !s.online,
    icon: icon,
    nr: nr,
  );
}

/// „Meine Rolle“ als geschlossene Tafel; ein Tipp öffnet sie und
/// zeigt das Dossier (während des Abends nachlesbar).
Widget _meineRolle(GastKontext c) {
  if (c.dossier == null) return const SizedBox.shrink();
  return _MeineRolle(key: const ValueKey('meine-rolle'), kontext: c);
}

class _MeineRolle extends StatefulWidget {
  const _MeineRolle({super.key, required this.kontext});

  final GastKontext kontext;

  @override
  State<_MeineRolle> createState() => _MeineRolleState();
}

class _MeineRolleState extends State<_MeineRolle> {
  bool _offen = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.kontext;
    final rolle = c.rolle;
    final deckel = Semantics(
      button: true,
      expanded: _offen,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => setState(() => _offen = !_offen),
          splashFactory: NoSplash.splashFactory,
          highlightColor: Colors.transparent,
          child: MTafelGrund(
            gewaehlt: _offen,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
              child: Row(
                children: [
                  // Das Bild ist Zierde: Der Knopf heißt nur „Meine Rolle: …“.
                  ExcludeSemantics(child: _foto(c, rolle, groesse: 52)),
                  const SizedBox(width: MMass.s12),
                  Expanded(child: Text(c.l.online_meine_rolle(c.figurName(rolle)), style: MPapierSchrift.ueberschrift.copyWith(fontSize: 21))),
                  const SizedBox(width: MMass.s8),
                  Icon(_offen ? Icons.expand_less_rounded : Icons.expand_more_rounded, color: c.f.akzentHell),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(top: MMass.s8, bottom: MMass.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          deckel,
          AnimatedSize(
            duration: MBewegung.normal(context),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: _offen
                ? Padding(padding: const EdgeInsets.only(top: MMass.s16), child: DossierAnsicht(kontext: c, verdeckt: true))
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

/// Rahmen eines Abschnitts: Erzähler, Spezifisches, dann Rolle und Tisch.
///
/// Vorleser-Sitz (M3): Liest ein anderes Gerät vor, steht statt des Texts die
/// [VorleserKarte]. Der Erzähler-Sitz bekommt dazu sein Erzählerpaket
/// ([gastErzaehlerTeile]); wer leitet, hat „Weiter“ ([gastWeiter]).
///
/// [mitErzaehlertext] `false`: Der spezifische Teil zeigt den Erzähltext selbst (Diashow).
GastSeiteninhalt _abschnitt(GastKontext c, String marke, String titel, List<Widget> spezifisch,
    {List<Widget> aktionen = const [], bool mitErzaehlertext = true, bool vorleserKarte = true, bool weiter = true}) {
  final l = c.l;
  // Ein Rundgang (M7b) zeigt selbst, wer vorliest; die Karte zu den Texten der Einleitung käme zu früh.
  final liestAnderswo = vorleserKarte && c.erzaehlerTexte.isEmpty && c.v['erzaehlerLiest'] == true;
  return GastSeiteninhalt(
    marke: marke,
    titel: titel,
    untertitel: c.phase == 'lobby'
        ? null
        : c.sitz == Sitz.erzaehler
            ? l.online_erzaehler_hinweis
            : (c.rolle == null && c.sitz == Sitz.assistenz ? l.online_assistenz_text : null),
    kinder: [
      // Die gemeinsame Rundenuhr steht oben, solange sie läuft (M4, gast_uhr.dart).
      ?gastRundenUhr(c),
      if (c.leitet && c.phase == 'intro') gastHinweis(Ersthinweis.gastVorlesen),
      if (mitErzaehlertext) _erzaehler(c),
      if (liestAnderswo)
        Padding(
          padding: const EdgeInsets.only(bottom: MMass.s16),
          child: VorleserKarte(name: c.leiterName, texte: jZahl(c.v['bausteinZahl'])),
        ),
      ...spezifisch,
      if (c.sitz == Sitz.erzaehler) ...gastErzaehlerTeile(c),
      // „Dein Moment“: Die Zug-Tafel der Runde sieht nur der Erzähler-Sitz.
      if (c.sitz == Sitz.erzaehler) ?gastEinflussTafel(c),
      if (spezifisch.isEmpty && c.erzaehlerTexte.isEmpty && !liestAnderswo && !c.leitet) _notiz(l.online_warten_spielleitung),
      _meineRolle(c),
      _tisch(c),
    ],
    aktionen: [...aktionen, if (weiter) ...gastWeiter(c)],
  );
}

/// Während die Einleitung anderswo vorgelesen wird, liegt am PC das Bild des
/// Abends auf dem Tisch, darauf die Karte, wer liest. Am Handy steht nur die Karte (`null`).
Widget? _auftaktBild(GastKontext c) {
  final daten = c.daten;
  final kapitel = daten?.einstimmung?.teile.lastOrNull;
  if (kapitel == null || !MRahmen.doppelseite(c.context) || c.erzaehlerTexte.isNotEmpty || c.v['erzaehlerLiest'] != true) return null;
  return Padding(
    padding: const EdgeInsets.only(bottom: MMass.s16),
    child: EinstimmungsSeite(
      key: const ValueKey('gast-auftakt-bild'),
      daten: daten,
      kennung: Einstimmung.teilKennung(kapitel),
      detektiv: c.detektivGeschlecht,
      textHoehe: 330,
      blatt: VorleserKarte(name: c.leiterName, texte: jZahl(c.v['bausteinZahl'])),
    ),
  );
}

/// „Weiter“ für das Gerät, das gerade leitet (meist der Erzähler-Sitz); frei,
/// sobald der Raum weiter kann (`kannWeiter`).
List<Widget> gastWeiter(GastKontext c) => [
      if (c.leitet)
        MKnopf(
          key: const ValueKey('gast-weiter'),
          text: c.l.online_weiter,
          icon: Icons.arrow_forward_rounded,
          // „Dein Moment“: Während des letzten Aufrufs wartet „Weiter“ auf den Countdown.
          onPressed: c.verbunden && c.v['kannWeiter'] == true && !gastMomentWartet(c) ? () => c.befehl({'typ': 'weiter'}) : null,
        ),
    ];

/// Schließt der Raum, bevor dieses Gerät die Phase „ende“ erhalten hat, bleiben
/// Finale oder Auflösung die letzte Ansicht, und sie enthält alles für die
/// Belohnung: Ist der Gastgeber weg oder der Raum zu, lässt sie sich hier abholen.
List<Widget> _belohnungOhneGastgeber(GastKontext c) => [
      if (c.belohnung != null && !c.verbunden) MKnopf(text: c.l.abend_belohnung_ansehen, icon: Icons.style_rounded, onPressed: c.belohnung),
    ];

// ------------------------------------------------------------------- Rollen

GastSeiteninhalt _rollen(GastKontext c) {
  final l = c.l;
  final d = c.dossier;
  if (d == null && (c.sitz == Sitz.erzaehler || c.ermittelt)) {
    // Erzähler und Detektiv lesen keine Rolle; wer leitet, führt weiter, sobald alle gelesen haben.
    return _abschnitt(c, l.online_gast_marke(raumCodeAnzeige(c.dienst.raumCode)), l.online_phase_rollen, [
      if (c.ermittelt) ...gastDetektivRollen(c),
      _notiz(l.online_sitz_rollen, textKey: const ValueKey('sitz-rollen')),
    ]);
  }
  if (d == null) {
    // Assistenz: keine eigene Rolle, nur der öffentliche Teil.
    return GastSeiteninhalt(
      marke: l.online_gast_marke(raumCodeAnzeige(c.dienst.raumCode)),
      titel: l.online_phase_rollen,
      untertitel: l.online_assistenz_text,
      kinder: [_tisch(c)],
    );
  }
  final gelesen = c.privat['gelesen'] == true;
  final titel = c.figurTitel(c.rolle);
  return GastSeiteninhalt(
    marke: l.online_rolle_marke,
    titel: c.figurName(c.rolle),
    untertitel: titel.isEmpty ? null : titel,
    kinder: [
      gastHinweis(Ersthinweis.gastRolle),
      Padding(padding: const EdgeInsets.only(bottom: MMass.s24), child: DossierAnsicht(kontext: c)),
      if (gelesen) _notiz(l.online_gelesen_warten, textKey: const ValueKey('rolle-gelesen')),
    ],
    aktionen: [
      if (!gelesen)
        MKnopf(
          text: l.online_gelesen_knopf,
          icon: Icons.check_rounded,
          onPressed: c.verbunden ? () => c.befehl({'typ': 'rollenGelesen'}) : null,
        ),
    ],
  );
}

/// Das eigene Dossier: wer du bist, dein Ziel, was du weißt und was du verbirgst. Tarnung und
/// Tatwissen stehen nur für Täterin oder Täter da, aber ohne eigene Überschrift unter „Was ich
/// verberge“: Ein Blick über die Schulter sieht dieselben Abschnitte in derselben Folge (K-22,
/// E-041). [verdeckt] macht das Geheime unscharf, bis man es antippt: für den Tisch, an dem andere
/// mitschauen könnten.
class DossierAnsicht extends StatelessWidget {
  const DossierAnsicht({super.key, required this.kontext, this.verdeckt = false});

  final GastKontext kontext;
  final bool verdeckt;

  @override
  Widget build(BuildContext context) {
    final c = kontext;
    final l = c.l;
    final d = c.dossier;
    if (d == null) return const SizedBox.shrink();
    final tarnung = jText(d['tarnung']);
    final tatwissen = jTexte(d['tatwissen']);
    final besetzung = jText(d['besetzung']);
    final geheim = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (tarnung.isNotEmpty) ...[
          Text(l.online_dossier_tarnung, style: MPapierSchrift.leise),
          Text(tarnung, style: MPapierSchrift.text),
          const SizedBox(height: 10),
        ],
        if (tatwissen.isNotEmpty) ...[
          Text(l.online_dossier_tatwissen, style: MPapierSchrift.leise),
          ..._zeilen(tatwissen),
        ],
        ..._zeilen(jTexte(d['verbirgt'])),
      ],
    );
    return Column(
      key: const ValueKey('dossier'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(alignment: Alignment.centerLeft, child: MChip(l.online_dossier_stempel, icon: Icons.lock_rounded, gefuellt: true)),
        const SizedBox(height: MMass.s16),
        _abschnitt(l.online_dossier_wer, [MGanzeWorte(jText(d['wer']), stil: MPapierSchrift.erzaehler, minimum: 14)]),
        Padding(
          padding: const EdgeInsets.only(bottom: MMass.s24),
          child: MBlatt(
            randFarbe: c.figurFarbe(c.rolle),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OnlineRegisterKopf(l.online_dossier_ziel),
                Text(jText(d['ziel']), style: MPapierSchrift.erzaehler),
                // „Dein Moment“ (Finale §3.9): die zwei Sterne und eine kurze Erklärung.
                if (gastZiele(c) case final z?) ...[const SizedBox(height: MMass.s20), OnlineRegisterKopf(l.moment_ziele), z],
              ],
            ),
          ),
        ),
        _abschnitt(l.online_dossier_weiss, _zeilen(jTexte(d['weiss']))),
        _abschnitt(l.online_dossier_verbirgt, [verdeckt ? _Verdeckt(child: geheim) : geheim]),
        if (besetzung.isNotEmpty) _abschnitt(l.online_dossier_besetzung, [Text(besetzung, style: MPapierSchrift.leise)]),
      ],
    );
  }

  Widget _abschnitt(String titel, List<Widget> kinder) => Padding(
        padding: const EdgeInsets.only(bottom: MMass.s24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [OnlineRegisterKopf(titel), ...kinder]),
      );

  List<Widget> _zeilen(List<String> zeilen) => [for (final z in zeilen) _punkt(z)];
}

/// Geheimes am offenen Tisch: unscharf, bis man es antippt; ein zweiter Tipp deckt es wieder zu.
class _Verdeckt extends StatefulWidget {
  const _Verdeckt({required this.child});

  final Widget child;

  @override
  State<_Verdeckt> createState() => _VerdecktState();
}

class _VerdecktState extends State<_Verdeckt> {
  bool _offen = false;

  void _tippen() {
    HapticFeedback.selectionClick();
    setState(() => _offen = !_offen);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final knopf = MKnopf(
      key: const ValueKey('dossier-aufdecken'),
      text: _offen ? l.online_dossier_zudecken : l.online_dossier_aufdecken,
      icon: _offen ? Icons.visibility_off_rounded : Icons.visibility_rounded,
      art: _offen ? MKnopfArt.leise : MKnopfArt.zweit,
      onPressed: _tippen,
    );
    if (_offen) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [widget.child, Align(alignment: Alignment.centerLeft, child: knopf)],
      );
    }
    return Stack(
      alignment: Alignment.center,
      children: [
        ExcludeSemantics(child: ClipRect(child: ImageFiltered(imageFilter: ui.ImageFilter.blur(sigmaX: 9, sigmaY: 9), child: widget.child))),
        knopf,
      ],
    );
  }
}

// ---------------------------------------------------------------- Gespräche

Widget _gespraeche(GastKontext c) {
  // Modell befragung (A-051): eigene Karte mit Stichpunkten statt Eröffnung, keine Sprechblasen der Bots.
  if (c.v.containsKey('tisch')) return GastBefragung(c: c);
  final l = c.l;
  final eigene = jMaps(c.privat['gespraeche']);
  final bots = jMaps(c.v['botGespraeche']);
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (c.dossier != null) ...[
        gastHinweis(Ersthinweis.gastGespraech),
        const SizedBox(height: MMass.s8),
        OnlineRegisterKopf(l.online_gespraeche_titel.toUpperCase()),
        if (eigene.isEmpty) _notiz(l.online_gespraeche_keine, uhr: false),
        for (var i = 0; i < eigene.length; i++)
          Padding(padding: const EdgeInsets.only(top: MMass.s8, bottom: MMass.s16), child: _Gespraech(c: c, g: eigene[i])),
      ],
      if (bots.isNotEmpty) ...[
        const SizedBox(height: MMass.s8),
        OnlineRegisterKopf(l.online_bots_titel.toUpperCase()),
        for (var i = 0; i < bots.length; i++) Padding(padding: const EdgeInsets.only(bottom: MMass.s16), child: _BotBlase(c: c, g: bots[i])),
      ],
    ],
  );
}

/// Ein Pflichtgespräch dieses Geräts: das Gegenüber, Thema, Ziel und der erste Satz.
class _Gespraech extends StatelessWidget {
  const _Gespraech({required this.c, required this.g});

  final GastKontext c;
  final Map<String, Object?> g;

  @override
  Widget build(BuildContext context) {
    final l = c.l;
    final partner = jText(g['partner']);
    return MBlatt(
      randFarbe: c.figurFarbe(partner),
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          MOnlineBildZeile(
            bild: _foto(c, partner, groesse: 64),
            text: Text(l.online_gespraech_mit(c.personAmTisch(partner)), style: MPapierSchrift.ueberschrift),
          ),
          const SizedBox(height: MMass.s16),
          MFeld(name: l.online_gespraech_thema, wert: jText(g['thema'])),
          MFeld(name: l.online_gespraech_ziel, wert: jText(g['ziel'])),
          MFeld(name: l.online_gespraech_eroeffnung, wert: jText(g['text']), kursiv: true),
        ],
      ),
    );
  }
}

/// Öffentlicher Wortwechsel, den ein Bot führt: wer mit wem spricht, das Thema,
/// der Satz und was dabei herauskommt.
class _BotBlase extends StatelessWidget {
  const _BotBlase({required this.c, required this.g});

  final GastKontext c;
  final Map<String, Object?> g;

  @override
  Widget build(BuildContext context) {
    final l = c.l;
    final rolle = jText(g['rolle']);
    final thema = jText(g['thema']);
    final preis = jMaps(g['preisgaben']);
    return MOnlineProtokoll(
      randFarbe: c.figurFarbe(rolle),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          MOnlineBildZeile(
            abstand: MMass.s12,
            bild: _foto(c, rolle, groesse: 48),
            text: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l.online_bot_spricht(c.figurName(rolle), c.personAmTisch(jText(g['partner']))), style: MPapierSchrift.ueberschrift.copyWith(fontSize: 17)),
                if (thema.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 2), child: Text(thema, style: MPapierSchrift.leise)),
              ],
            ),
          ),
          const SizedBox(height: MMass.s12),
          Text(jText(g['text']), style: MPapierSchrift.kursiv),
          for (final p in preis)
            if (!schonGesagt(jText(g['text']), jText(p['text'])))
              Padding(
                padding: const EdgeInsets.only(top: MMass.s8),
                child: Text('${l.online_preisgabe}: ${jText(p['text'])}', style: MPapierSchrift.text.copyWith(color: c.f.akzentHell)),
              ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- Ermittlung

/// Die Frage einer Entscheidung aus der Akte (leer, solange sie lädt).
String _frageZu(GastKontext c, String id) {
  try {
    return c.daten?.karte.ermittlung.entscheidung(id).frage ?? '';
  } catch (_) {
    return '';
  }
}

/// Das Notizbuch der Runde: alle Funde, die am Tisch schon bekannt sind.
Widget? _notizbuch(GastKontext c) {
  final funde = jMap(c.v['notizbuch']);
  // „Dein Moment“: ausgepackte Fakten zählen wie ein Fund (§3.6).
  final ausgepackt = gastAusgepackt(c);
  if (funde.isEmpty && ausgepackt == null) return null;
  return _Block(
    titel: c.l.online_notizbuch_titel,
    kinder: [
      for (final eintrag in funde.entries)
        Padding(
          padding: const EdgeInsets.only(bottom: MMass.s12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_frageZu(c, eintrag.key).isNotEmpty) Text(_frageZu(c, eintrag.key), style: MPapierSchrift.leise),
              for (final f in jTexte(eintrag.value)) _punkt(f),
            ],
          ),
        ),
      ?ausgepackt,
    ],
  );
}

/// Alle Funde zum Mitgrübeln: am breiten Bildschirm die Pinnwand mit den
/// Verdächtigen, sonst das Notizbuch.
/// Liegt das [eigenesNotizbuch] schon auf der Seite, kommt nur die Pinnwand dazu.
Widget? _funde(GastKontext c, {bool eigenesNotizbuch = false}) {
  final daten = c.daten;
  if (daten == null) return eigenesNotizbuch ? null : _notizbuch(c);
  final inhalt = PinnwandInhalt(
    daten: daten,
    look: (p) => c.aussehen(p)!,
    farbe: c.figurFarbe,
    funde: {for (final f in jMap(c.v['notizbuch']).entries) f.key: jTexte(f.value)},
    gewaehlt: {for (final g in jMap(c.v['gewaehlt']).entries) g.key: jText(g.value)},
  );
  if (!Pinnwand.zeigt(c.context, inhalt)) return eigenesNotizbuch ? null : _notizbuch(c);
  final ausgepackt = eigenesNotizbuch ? null : gastAusgepackt(c);
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      Padding(padding: const EdgeInsets.only(bottom: MMass.s16), child: Pinnwand(inhalt: inhalt)),
      if (ausgepackt != null) _Block(titel: c.l.online_notizbuch_titel, kinder: [ausgepackt]),
    ],
  );
}

Widget _ermittlung(GastKontext c) {
  final l = c.l;
  final z = c.v['zug'] is Map ? jMap(c.v['zug']) : null;
  final e = c.v['entscheidung'] is Map ? jMap(c.v['entscheidung']) : null;
  final daten = c.daten;
  final restMin = jZahl(c.v['restMinuten']);
  final marken = jZahl(c.v['marken']);
  final wuerfe = jMaps(c.v['wuerfe']);

  String optionText(String id, String option) {
    try {
      return daten?.karte.ermittlung.entscheidung(id).option(option).text ?? '';
    } catch (_) {
      return '';
    }
  }

  final kinder = <Widget>[
    // Der Erzähler-Sitz ermittelt nicht mit; er liest vor.
    if (c.sitz != Sitz.erzaehler) gastHinweis(Ersthinweis.gastErmittlung),
    Padding(
      padding: const EdgeInsets.only(bottom: MMass.s16),
      child: Wrap(
        spacing: MMass.s8,
        runSpacing: MMass.s8,
        // Wird es eng, schrumpft das Etikett, statt die Zahl abzuschneiden.
        children: [
          for (final (text, icon) in [(l.online_nachtzeit(restMin), Icons.nightlight_round), (l.online_marken(marken), Icons.sell_outlined)])
            FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: MChip(text, icon: icon, passend: true)),
        ],
      ),
    ),
  ];

  if (z != null) {
    final id = jText(z['id']);
    final option = z['option'] is String ? z['option'] as String : null;
    final zugPhase = jText(z['phase']);
    // Altakten (ohne Erzähler-Sitz) sagen wie vor M3 „Spielleitung“, nie das Wort des Schlosskellers.
    final neu = c.mitErzaehlerSitz;
    final frage = id == 'auftakt' ? l.online_auftakt : (id.startsWith('abstecher:') ? (neu ? l.online_abstecher : l.online_abstecher_leitung) : _frageZu(c, id));
    final gewaehlt = option == null ? '' : optionText(id, option);
    final wurf = z['wurf'] is Map ? jMap(z['wurf']) : null;
    kinder.add(_Block(
      titel: l.online_frage_titel,
      hervorgehoben: true,
      kinder: [
        if (frage.isNotEmpty) Text(frage, style: MPapierSchrift.ueberschrift),
        if (gewaehlt.isNotEmpty) ...[
          const SizedBox(height: MMass.s12),
          Text(l.online_gewaehlt_titel.toUpperCase(), style: MPapierSchrift.marke),
          const SizedBox(height: MMass.s4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(padding: EdgeInsets.only(top: 4, right: MMass.s8), child: Icon(Icons.check_rounded, size: 20, color: MRoh.erfolg)),
              Expanded(child: Text(gewaehlt, style: MPapierSchrift.text)),
            ],
          ),
        ],
      ],
    ));
    switch (zugPhase) {
      case 'aktion':
        kinder.add(_notiz(neu ? l.online_zug_aktion : l.online_zug_aktion_leitung));
      case 'wurf':
        kinder.add(GastWuerfel(kontext: c, zug: z));
      case 'tischruf':
        if (wurf != null) kinder.add(_wurfBlock(c, wurf));
        kinder.add(_notiz(neu ? l.online_tischruf_wartet : l.online_tischruf_wartet_leitung));
      case 'fund':
        if (wurf != null) kinder.add(_wurfBlock(c, wurf));
        final funde = jTexte(z['funde']);
        final neben = jText(z['nebenfund']);
        if (funde.isNotEmpty || neben.isNotEmpty) {
          kinder.add(_Block(
            titel: l.online_fund_titel,
            // „Dein Moment“: Randnotizen und Ertappt sind öffentlich.
            kinder: [for (final f in funde) _punkt(f), if (neben.isNotEmpty) Text(neben, style: MPapierSchrift.text), ?gastFundZusatz(c, z)],
          ));
        } else {
          kinder.add(_notiz(neu ? l.online_fund_wartet : l.online_fund_wartet_leitung));
        }
    }
  } else if (e != null) {
    final optionen = jMaps(e['optionen']);
    kinder.add(_Block(
      titel: l.online_frage_titel,
      hervorgehoben: true,
      kinder: [
        Text(jText(e['frage']), style: MPapierSchrift.ueberschrift),
        const SizedBox(height: MMass.s12),
        Text(l.online_optionen_titel.toUpperCase(), style: MPapierSchrift.marke),
        const SizedBox(height: MMass.s8),
        for (final o in optionen) ...[_punkt(jText(o['text'])), ?gastAbzeichen(c, jText(o['id']))],
        const SizedBox(height: MMass.s8),
        Row(
          children: [
            const MOnlineTaschenuhr(groesse: 28),
            const SizedBox(width: MMass.s12),
            Expanded(child: Text(c.mitErzaehlerSitz ? l.online_ermittlung_wartet : l.online_ermittlung_wartet_leitung, style: MPapierSchrift.leise)),
          ],
        ),
      ],
    ));
  } else {
    // „Dein Moment“ (Finale §3.1): ohne Gruppenwahl geht es direkt zum Flüstern.
    kinder.add(_notiz(c.v['einfluss'] is Map ? l.online_ermittlung_fertig_moment : l.online_ermittlung_fertig));
  }

  if (_notizbuch(c) case final buch?) kinder.add(buch);
  if (wuerfe.isNotEmpty) {
    kinder.add(_Block(
      titel: l.online_wuerfe_titel,
      kinder: [
        for (final w in wuerfe)
          Padding(
            padding: const EdgeInsets.only(bottom: MMass.s4),
            child: Text(
              l.online_wurf_zeile(c.stufeWort(jText(w['stufe'])), jZahl(w['a']), jZahl(w['b']), jZahl(w['mod']), jZahl(w['a']) + jZahl(w['b']) + jZahl(w['mod'])),
              style: MPapierSchrift.maschine.copyWith(fontSize: 14),
            ),
          ),
      ],
    ));
  }
  return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: kinder);
}

/// Das Ergebnis eines Wurfs: Stufe groß, darunter die Rechnung in Schreibmaschine.
Widget _wurfBlock(GastKontext c, Map<String, Object?> w) {
  final l = c.l;
  final summe = jZahl(w['a']) + jZahl(w['b']) + jZahl(w['mod']);
  return _Block(
    titel: l.online_wurf_titel,
    hervorgehoben: true,
    kinder: [
      Text(c.stufeWort(jText(w['stufe'])), key: const ValueKey('wurf-stufe'), style: MPapierSchrift.titel),
      const SizedBox(height: MMass.s4),
      Text(l.online_wurf_rechnung(jZahl(w['a']), jZahl(w['b']), jZahl(w['mod']), summe), style: MPapierSchrift.maschine),
      if (w['garantie'] == true) Padding(padding: const EdgeInsets.only(top: MMass.s4), child: Text(l.online_wurf_garantie, style: MPapierSchrift.leise)),
    ],
  );
}

/// Würfelbühne: Ist dieses Gerät die Würfelpatin oder der Würfelpate, kann es
/// Marke und Werkzeugkarte wählen und würfeln; sonst steht da, wer würfelt.
class GastWuerfel extends StatefulWidget {
  const GastWuerfel({super.key, required this.kontext, required this.zug});

  final GastKontext kontext;
  final Map<String, Object?> zug;

  @override
  State<GastWuerfel> createState() => _GastWuerfelState();
}

class _GastWuerfelState extends State<GastWuerfel> {
  bool? _marke;
  String? _karte;
  bool _laeuft = false;

  GastKontext get c => widget.kontext;
  Map<String, Object?> get z => widget.zug;

  bool get _meinWurf => jText(c.v['wuerfelPate']) == c.ichId;
  bool get _auftakt => jText(z['id']) == 'auftakt';
  bool get _abstecher => jText(z['id']).startsWith('abstecher:');

  /// Werkzeugkarten des Tischvorrats, die noch Ladungen haben.
  List<Map<String, Object?>> get _werkzeuge => [
        for (final k in jMaps(c.v['vorrat']))
          if (k['art'] == KartenArt.werkzeug.name && jZahl(k['rest']) > 0) k,
      ];

  bool get _markeWert => _marke ?? (z['marke'] == true);
  String? get _karteWert => _karte ?? (z['werkzeug'] == true && _werkzeuge.isNotEmpty ? jText(_werkzeuge.first['id']) : null);

  /// Meldet dem Raum Marke und Karte, damit die Chancen für alle stimmen.
  Future<void> _hilfe({bool? marke, String? karte, bool karteLeer = false}) async {
    final m = marke ?? _markeWert;
    final k = karteLeer ? null : (karte ?? _karteWert);
    setState(() {
      _marke = m;
      _karte = k;
    });
    await c.befehl({'typ': 'wuerfelHilfe', 'marke': m, 'karte': ?k});
  }

  Future<void> _wuerfeln() async {
    if (_laeuft) return;
    setState(() => _laeuft = true);
    try {
      // Stimmen Marke und Karte nicht mit dem Raum überein, zuerst melden.
      if (!_auftakt && (_markeWert != (z['marke'] == true) || (_karteWert != null) != (z['werkzeug'] == true))) {
        await c.befehl({'typ': 'wuerfelHilfe', 'marke': _markeWert, 'karte': ?_karteWert});
      }
      await c.befehl({'typ': 'wurf'});
    } finally {
      if (mounted) setState(() => _laeuft = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = c.l;
    final chancen = jMap(z['chancen']);
    final marken = jZahl(c.v['marken']);
    final pate = c.nameVon(jText(c.v['wuerfelPate']));
    final offen = c.verbunden && !_laeuft;
    return _Block(
      titel: l.online_wuerfel_titel,
      hervorgehoben: true,
      kinder: [
        Text(_meinWurf ? l.online_wuerfel_du : l.online_wuerfelt(pate), key: const ValueKey('wuerfel-pate'), style: MPapierSchrift.ueberschrift),
        const SizedBox(height: MMass.s12),
        Text(l.online_chancen(jZahl(z['mod'])), style: MPapierSchrift.leise),
        // „Dein Moment“ (Finale §3.4): Zeile „Tisch“ der Chancenvorschau.
        if (jMap(z['tischVorschau']) case final t when jZahl(t['tisch']) != 0 || jZahl(t['umweg']) != 0)
          Text(
            [
              // Echtes Minuszeichen (U+2212): Alle Schriften der App führen es (Änderungen 11).
              if (jZahl(t['tisch']) != 0) '${l.einfluss_tisch} ${jZahl(t['tisch']) > 0 ? '+' : '\u2212'}${jZahl(t['tisch']).abs()}',
              if (jZahl(t['umweg']) != 0) '${l.einfluss_umweg} +${jZahl(t['umweg'])}',
            ].join(' · '),
            key: const ValueKey('gast-chance-tisch'),
            style: MPapierSchrift.maschine,
          ),
        const SizedBox(height: MMass.s8),
        for (final stufe in ['erfolg', 'teilerfolg', 'pech'])
          Padding(
            padding: const EdgeInsets.only(bottom: MMass.s4),
            child: Row(
              children: [
                Expanded(child: Text(c.stufeName(stufe), style: MPapierSchrift.maschine)),
                const SizedBox(width: MMass.s8),
                Text('${jZahl(chancen[stufe])} %', style: MPapierSchrift.maschine),
              ],
            ),
          ),
        if (_meinWurf) ...[
          const SizedBox(height: MMass.s8),
          if (!_auftakt && _werkzeuge.isNotEmpty)
            for (final k in _werkzeuge)
              MHaken(
                key: ValueKey('werkzeug-${k['id']}'),
                wert: _karteWert == k['id'],
                onChanged: offen ? (v) => _hilfe(karte: v ? jText(k['id']) : null, karteLeer: !v) : null,
                text: l.online_werkzeug_einsetzen(c.dienst.katalog?[jText(k['id'])]?.titel ?? KartenTexte.art(KartenArt.werkzeug)),
              ),
          if (!_auftakt && !_abstecher && marken > 0)
            MHaken(
              key: const ValueKey('marke-einsetzen'),
              wert: _markeWert,
              onChanged: offen ? (v) => _hilfe(marke: v) : null,
              text: l.online_marke_einsetzen,
            ),
          const SizedBox(height: MMass.s12),
          MKnopf(
            text: l.online_wuerfeln_knopf,
            icon: Icons.casino_outlined,
            breit: true,
            onPressed: offen ? _wuerfeln : null,
          ),
        ],
      ],
    );
  }
}

// -------------------------------------------------------------- Gruppenwahl

/// Die eigene Rundenwahl: zwei Antworten, A oder B;
/// niemand sieht, was man wählt.
class GastGruppenwahl extends StatefulWidget {
  const GastGruppenwahl({super.key, required this.kontext});

  final GastKontext kontext;

  @override
  State<GastGruppenwahl> createState() => _GastGruppenwahlState();
}

class _GastGruppenwahlState extends State<GastGruppenwahl> {
  bool? _kooperativ;
  bool _laeuft = false;

  GastKontext get c => widget.kontext;

  Future<void> _abgeben() async {
    final k = _kooperativ;
    if (k == null || _laeuft) return;
    setState(() => _laeuft = true);
    try {
      await c.befehl({'typ': 'stimme', 'kooperativ': k});
    } finally {
      if (mounted) setState(() => _laeuft = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = c.l;
    final wahl = c.privat['wahl'] is Map ? jMap(c.privat['wahl']) : null;
    if (c.dossier == null) {
      // Detektiv und Erzähler wählen nicht mit; Assistenz hat keine Stimme.
      return _notiz(c.sitz == Sitz.erzaehler || c.ermittelt ? l.online_wahl_sitz : l.online_wahl_assistenz);
    }
    if (c.privat['hatGestimmt'] == true) {
      return _notiz(
        l.online_wahl_abgegeben,
        textKey: const ValueKey('wahl-abgegeben'),
        titel: l.online_wahl_titel.toUpperCase(),
        stempel: l.online_wahl_abgegeben_kurz,
        gross: true,
      );
    }
    if (wahl == null) {
      return _notiz(l.online_warten_spielleitung);
    }
    final zettel = _Block(
      titel: l.online_wahl_titel,
      hervorgehoben: true,
      kinder: [
        Text(l.online_wahl_geheim, style: MPapierSchrift.leise),
        const SizedBox(height: MMass.s16),
        _WahlKarte(key: const ValueKey('wahl-a'), text: jText(wahl['a']), gewaehlt: _kooperativ == true, onTippen: () => setState(() => _kooperativ = true)),
        const SizedBox(height: MMass.s12),
        _WahlKarte(key: const ValueKey('wahl-b'), text: jText(wahl['b']), gewaehlt: _kooperativ == false, onTippen: () => setState(() => _kooperativ = false)),
        const SizedBox(height: MMass.s20),
        MKnopf(
          text: l.online_wahl_abgeben,
          breit: true,
          onPressed: _kooperativ != null && c.verbunden && !_laeuft ? _abgeben : null,
        ),
      ],
    );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [gastHinweis(Ersthinweis.gastWahl), zettel]);
  }
}

/// Eine der beiden Antworten: Tippen wählt sie, dann steht sie im Licht.
class _WahlKarte extends StatelessWidget {
  const _WahlKarte({super.key, required this.text, required this.gewaehlt, required this.onTippen});

  final String text;
  final bool gewaehlt;
  final VoidCallback onTippen;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final form = MSchraege(schraege: 16, side: BorderSide(color: gewaehlt ? f.akzent : f.linieStark, width: gewaehlt ? 2.4 : 1.2));
    return Semantics(
      button: true,
      selected: gewaehlt,
      child: AnimatedContainer(
        duration: MBewegung.schnell(context),
        decoration: ShapeDecoration(color: gewaehlt ? f.akzent : f.flaeche.withValues(alpha: 0.85), shape: form),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: () {
              HapticFeedback.selectionClick();
              onTippen();
            },
            customBorder: form,
            splashFactory: NoSplash.splashFactory,
            highlightColor: f.akzent.withValues(alpha: 0.12),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 26, 18),
              child: Row(
                children: [
                  Expanded(child: Text(text, style: MPapierSchrift.text.copyWith(fontSize: 19, color: gewaehlt ? f.akzentAuf : null))),
                  AnimatedOpacity(opacity: gewaehlt ? 1 : 0, duration: MBewegung.schnell(context), child: Icon(Icons.check_rounded, color: f.akzentAuf)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------- Anklage und Auflösung

/// Die Verdächtigen groß nebeneinander, alle gleich gesetzt: kein
/// Ausgrauen, keine Reihenfolge nach Verdacht. Am breiten Bildschirm hängen sie
/// über den Funden an der Pinnwand.
List<Widget> _anklage(GastKontext c) {
  final l = c.l;
  final verdaechtige = jTexte(c.v['verdaechtige']);
  final wartet = c.mitErzaehlerSitz ? l.online_anklage_wartet : l.online_anklage_wartet_leitung;
  final funde = _funde(c);
  if (funde != null && MRahmen.doppelseite(c.context) && c.daten != null) return [_notiz(wartet), funde];
  final liste = _Block(
    titel: l.online_verdaechtige_titel,
    kinder: [
      Text(wartet, style: MPapierSchrift.leise),
      const SizedBox(height: MMass.s16),
      _Gegenueberstellung(c: c, figuren: verdaechtige),
    ],
  );
  return [liste, ?funde];
}

/// Alle Verdächtigen in einer Reihe wie auf der Wache, jede Person gleich groß.
class _Gegenueberstellung extends StatelessWidget {
  const _Gegenueberstellung({required this.c, required this.figuren});

  final GastKontext c;
  final List<String> figuren;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          const luecke = 14.0;
          final spalten = (box.maxWidth / 190).ceil().clamp(2, 4);
          final breite = (box.maxWidth - luecke * (spalten - 1)) / spalten;
          return Wrap(
            spacing: luecke,
            runSpacing: MMass.s20,
            children: [
              for (final f in figuren)
                SizedBox(
                  width: breite,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _foto(c, f, groesse: breite),
                      const SizedBox(height: MMass.s8),
                      MGanzeWorte(c.figurName(f), stil: MPapierSchrift.ueberschrift),
                      if (c.figurTitel(f).isNotEmpty) Text(c.figurTitel(f), style: MPapierSchrift.leise),
                    ],
                  ),
                ),
            ],
          );
        },
      );
}

/// Im Finale zeigt jedes Gerät die Rückblende: als Zeitraffer, bei einer Akte
/// ohne Simulation als Bilder. Den Text dazu liest der Tisch.
Widget? _rueckblende(GastKontext c) {
  final daten = c.daten;
  final s = GastLeseSitzung.fuer(c);
  if (daten == null || s == null || !s.nachFinale) return null;
  final show = rueckblendebilder(daten, s.pfad);
  if (show == null && !s.hatRueckblende) return null;
  return Padding(
    padding: const EdgeInsets.only(bottom: MMass.s16),
    child: MBlatt(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
      child: RueckblendeFoto(
        unterschrift: daten.texte.baustein('ui.finale.rueckblende'),
        child: show == null ? RueckblendeAnsicht(sitzung: s) : RueckblendeBilder(daten: daten, show: show),
      ),
    ),
  );
}

/// Die Auflösung: zuerst der Satz zur Gruppe, dann je Person Bild,
/// Name, Stempel und Text. Der Raum schickt nur die Texte; zu wem einer gehört,
/// steht in der Akte. Solange sie lädt, stehen die Texte für sich.
List<Widget> _aufloesungsBlaetter(GastKontext c) {
  final daten = c.daten;
  final a = c.v['aufloesung'];
  if (daten == null || a is! Map) return [_erzaehler(c)];
  final pfad = jText(a['pfad']);
  final richtig = c.endeRegel(jText(a['ende']))?.richtig ?? false;
  final figuren = {
    for (final r in daten.npcKennung.keys)
      for (final k in ['aufloesung.$r', 'aufloesung.$r.taeter', 'aufloesung.$r.unschuldig', 'aufloesung.$r.unschuldig.$pfad'])
        ?daten.texte.sammlung.bausteine[k]: r,
  };
  final breit = MRahmen.doppelseite(c.context);
  Widget blatt(int i, String text) {
    final rolle = figuren[text];
    final look = rolle == null ? null : c.aussehen(rolle);
    final satz = MGanzeWorte(text, stil: breit ? MPapierSchrift.erzaehler.copyWith(fontSize: 18) : MPapierSchrift.erzaehler, minimum: 14);
    return Padding(
      padding: const EdgeInsets.only(bottom: MMass.s16),
      child: rolle == null || look == null
          ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [if (i == 0) OnlineRegisterKopf(c.l.online_erzaehler_titel.toUpperCase()), satz])
          : MBlatt(
              randFarbe: c.figurFarbe(rolle),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  AufloesungsKopf(
                    look: look,
                    farbe: c.figurFarbe(rolle),
                    name: c.personAmTisch(rolle),
                    unter: c.personAmTisch(rolle) == c.figurName(rolle) ? null : c.figurName(rolle),
                    urteil: AufloesungsUrteil.fuer(daten.kanon, rolle, pfad: pfad, richtig: richtig),
                  ),
                  const SizedBox(height: 14),
                  satz,
                ],
              ),
            ),
    );
  }

  final texte = c.erzaehlerTexte;
  if (texte.isEmpty) return const [];
  return [
    blatt(0, texte.first),
    MSpalten(ab: 640, abstand: MMass.s12, kinder: [for (final (i, x) in texte.skip(1).indexed) blatt(i + 1, x)]),
  ];
}

Widget _aufloesung(GastKontext c) {
  final l = c.l;
  final a = c.v['aufloesung'] is Map ? jMap(c.v['aufloesung']) : null;
  if (a == null) return const SizedBox.shrink();
  final regel = c.endeRegel(jText(a['ende']));
  final pfad = jText(a['pfad']);
  Widget wert(String titel, String w, {TextStyle? stil}) => Padding(
        padding: const EdgeInsets.only(bottom: MMass.s12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(titel.toUpperCase(), style: MPapierSchrift.marke),
            const SizedBox(height: 2),
            Text(w, style: stil ?? MPapierSchrift.ueberschrift),
          ],
        ),
      );
  final werte = [
    wert(l.online_aufloesung_punkte, '${jZahl(a['punkte'])}'),
    if (regel != null) wert(l.online_aufloesung_ende, regel.name),
    // Bei fester Lösung führt kein Code zu einem anderen Abend (wie auf der Abschlusstafel).
    if (c.daten?.kanon.festeLoesung != true)
      wert(l.online_aufloesung_code, jText(a['fallCode']), stil: MPapierSchrift.maschine.copyWith(fontSize: 22, letterSpacing: 3)),
  ];
  // Erst nach dem Finale: Die Akte wird zugestempelt, bei jedem Ausgang mit demselben Stempel.
  Widget stempel(double groesse) => Align(
        alignment: Alignment.centerRight,
        child: Padding(
          padding: const EdgeInsets.only(top: MMass.s4, right: MMass.s4),
          child: MStempel(text: l.ending_case_closed, groesse: groesse, winkel: -0.14, aufschlagen: true),
        ),
      );
  final breit = MRahmen.doppelseite(c.context);
  return _Block(
    titel: l.online_aufloesung_titel,
    hervorgehoben: true,
    kinder: breit
        ? [
            // Aufgeschlagen wie beim Gastgeber: links das große Foto, rechts die Zahlen.
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(padding: const EdgeInsets.fromLTRB(4, 8, 0, 8), child: _foto(c, pfad, groesse: 196)),
                const SizedBox(width: 36),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [wert(l.online_aufloesung_taeter, c.figurName(pfad), stil: MPapierSchrift.titel), ...werte, stempel(20)],
                  ),
                ),
              ],
            ),
          ]
        : [
            MOnlineBildZeile(bild: _foto(c, pfad, groesse: 96), text: wert(l.online_aufloesung_taeter, c.figurName(pfad), stil: MPapierSchrift.titel.copyWith(fontSize: 40))),
            const SizedBox(height: MMass.s8),
            Wrap(spacing: 36, children: werte),
            stempel(15),
          ],
  );
}

/// Dasselbe Gruppenfoto wie beim Gastgeber: alle besetzten Rollen, auch die
/// ohne eigenes Gerät.
Widget? _gruppenfoto(GastKontext c, {required bool jubel}) {
  final d = c.daten;
  if (d == null || c.v['rollen'] is! int) return null;
  final besetzung = Besetzung(d.kanon);
  final namen = {for (final s in c.spieler) ?s.rolle: s.name};
  return Padding(
    padding: const EdgeInsets.only(top: MMass.s8, bottom: MMass.s20),
    child: Gruppenfoto(
      daten: d,
      rollen: besetzung.besetzt(jZahl(c.v['rollen']).clamp(besetzung.minRollen, besetzung.maxRollen)),
      name: (r) => namen[r] ?? c.figurName(r),
      jubel: jubel,
      taeter: jText(jMap(c.v['aufloesung'])['pfad']),
    ),
  );
}

GastSeiteninhalt _ende(GastKontext c, String marke) {
  final l = c.l;
  final regel = c.endeRegel(jText(jMap(c.v['aufloesung'])['ende']));
  return GastSeiteninhalt(
    marke: marke,
    titel: regel?.name ?? l.online_phase_ende,
    untertitel: l.online_phase_ende,
    kinder: [
      ?_gruppenfoto(c, jubel: regel?.richtig ?? true),
      _erzaehler(c),
      _aufloesung(c),
      ?gastEinflussAufloesung(c),
      _meineRolle(c),
      _tisch(c),
    ],
    aktionen: [
      MKnopf(text: l.abend_belohnung_ansehen, icon: Icons.style_rounded, onPressed: c.belohnung),
    ],
  );
}
