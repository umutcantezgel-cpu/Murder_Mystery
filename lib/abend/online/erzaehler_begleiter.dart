import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show Befragungsplan, PartyPhase, RundgangTeil, erzaehlerPaket;
import 'package:mordakte_core/runden.dart' show AbendRaum, PartyRaumFehler, RundenZugPhase, Sitz, UhrAktion, istSuche;
import 'package:mordakte_netz/mordakte_netz.dart' show RelayHost, RelayParameter;

import '../../l10n/lookup.dart';
import '../../l10n/sprache.dart';
import '../../netz/relay_einstellung.dart';
import '../../party/erzaehler_begleitung.dart';
import '../../party/sitzung.dart';
import '../../stil/stil.dart';
import 'ansicht.dart' show inhaltsKennung;
import 'gastgeber_lobby.dart' show OnlineCodeTafel;
import 'online_teile.dart' show OnlineWarteNotiz;

/// Namen im Raum stehen deutsch, auch ohne Lokalisierung im Baum.
L get _de => oberflaeche;

/// Der Raum des Erzähler-Begleiters (Langer Abend M3b): zwei Plätze, das
/// Reihum-Gerät ([tisch], es hält den Abend) und der Erzähler am eigenen Handy.
///
/// Die Ansicht des Erzählers hat die Form eines Erzähler-Sitzes im
/// Online-Abend (`SchlosskellerRaum`), damit sein Handy die gewohnte Gastseite
/// zeigt: die Erzähltexte des Schritts, sein pfadfreies Erzählerpaket (A-052),
/// mit „Dein Moment“ die Zug-Tafel der Runde (wie am offenen Pult),
/// wen der Detektiv befragt, die Ermittlung, wie sie am Tisch offen liegt
/// (Frage, Optionen, Zug, Nachtzeit, Marken, Funde, Würfe, Verdächtige), und
/// „Weiter“, sobald der Abschnitt fertig ist. Nie Dossier, Tarnung,
/// Spickzettel, Pfad oder Salz: Die Ansicht entsteht nur aus öffentlichen
/// Angaben, den Erzähltexten und dem Paket.
///
/// Den Erzähler-Sitz hält das erste Gerät, das beitritt; danach nimmt der Raum
/// kein anderes Gerät mehr an, auch nicht, wenn dieses geht. Nur es selbst
/// kommt zurück. Das Gerät am Tisch nennt den Namen, mit dem es beitrat.
class BegleiterRaum implements AbendRaum {
  BegleiterRaum(this.raumCode, this.sitzung, {this.beiAenderung});

  /// Platz des Reihum-Geräts.
  static const tisch = 'tisch';

  @override
  final String raumCode;
  final PartySitzung sitzung;

  /// Nach Beitritt, Trennung oder Verlassen des Erzählers.
  final void Function()? beiAenderung;

  String? _erzaehler;
  String _name = '';
  bool _online = false;
  bool _weg = false;
  bool _zu = false;
  int _version = 0;
  late final Befragungsplan _plan = Befragungsplan(sitzung.daten.texte);
  final Map<(int, int), Map<String, Object?>> _pakete = {};

  /// Platz des Erzählers, sobald er beigetreten ist.
  String? get erzaehler => _erzaehler;

  /// Name, mit dem der Erzähler beigetreten ist (leer vor dem Beitritt).
  String get erzaehlerName => _name;

  /// Ist der Erzähler beigetreten und gerade verbunden?
  bool get erzaehlerOnline => !_zu && _erzaehler != null && _online;

  /// Hat der Erzähler den Abend verlassen (oder war er zu lange getrennt)? Sein
  /// Sitz bleibt; zurück kommt nur sein Gerät.
  bool get erzaehlerWeg => _erzaehler != null && _weg;

  /// Schließt den Raum: kein Beitritt, keine Nachricht mehr.
  void schliessen() {
    _zu = true;
    _version++;
  }

  @override
  int get version => _version;

  @override
  int get maxSpieler => 2;

  /// Bis der Erzähler beigetreten ist, ist der Raum offen; danach kommt nur er zurück.
  @override
  bool get vorStart => !_zu && _erzaehler == null;

  @override
  bool get beendet => _zu;

  @override
  List<String> get spielerIds => [tisch, ?_erzaehler];

  void _geaendert() {
    _version++;
    beiAenderung?.call();
  }

  @override
  bool beitreten(String id, String name) {
    if (_zu) return false;
    if (id == tisch) return true;
    if (_erzaehler == null) {
      _erzaehler = id;
      _name = name.trim();
    } else if (id != _erzaehler) {
      return false;
    }
    _online = true;
    _weg = false;
    _geaendert();
    return true;
  }

  /// Der Erzähler geht oder war zu lange getrennt. Der Sitz bleibt bei seinem
  /// Gerät: Ein anderes, das den Code am Tisch gesehen hat, liest nie mit.
  @override
  void verlassen(String id) {
    if (id != _erzaehler) return;
    _online = false;
    _weg = true;
    _geaendert();
  }

  @override
  void verbunden(String id, bool ja) {
    if (id != _erzaehler || _online == ja) return;
    _online = ja;
    _geaendert();
  }

  /// Abschnitte, die der Erzähler vom Handy aus beendet. Die Rollen (jede
  /// Person liest verdeckt am Gerät), die Anklage und das Ende führt das Gerät.
  static const _fuehrt = {
    PartyPhase.intro,
    PartyPhase.gespraeche,
    PartyPhase.entscheidungen,
    PartyPhase.gruppenwahl,
    PartyPhase.bonus,
    PartyPhase.resuemee,
    PartyPhase.finale,
  };

  /// Darf der Erzähler jetzt „Weiter“ drücken? Nur, wenn das Gerät selbst
  /// weiter könnte und gerade niemand verdeckt liest.
  bool get kannWeiter => !_zu && _fuehrt.contains(sitzung.phase) && sitzung.verdeckt == null && sitzung.kannWeiter;

  @override
  void nachricht(String id, Map<String, Object?> inhalt) {
    if (_zu) throw const PartyRaumFehler('invalid_phase');
    if (id != _erzaehler) throw const PartyRaumFehler('not_host');
    switch (inhalt['typ']) {
      case 'weiter':
        if (!kannWeiter) throw const PartyRaumFehler('not_ready');
        sitzung.weiter();
        _version++;
      // Diashow und Rundenuhr (M4): Der Erzähler schaltet die Bilder und stellt die Uhr am Handy;
      // das Gerät zeigt beides. Die Abendzeit stempelt der Transport dieses Geräts.
      case 'dia':
        final nr = inhalt['nr'];
        final d = sitzung.diashow;
        if (d == null || sitzung.phase != PartyPhase.intro) throw const PartyRaumFehler('invalid_phase');
        if (nr is! int || nr < 0 || nr >= d.dias.length) throw const PartyRaumFehler('invalid');
        sitzung.diaSetzen(nr);
        _version++;
      // Einstimmung (A-063): Der Erzähler liest am Handy und schaltet weiter, wie online, wer leitet.
      case 'einstimmung':
        if (sitzung.einstimmung == null) throw const PartyRaumFehler('invalid_phase');
        final ueberspringen = inhalt['ueberspringen'], schritt = inhalt['schritt'];
        if (ueberspringen != null) {
          if (ueberspringen != true || schritt != null) throw const PartyRaumFehler('invalid');
          sitzung.einstimmungUeberspringen();
        } else {
          if (schritt is! int) throw const PartyRaumFehler('invalid');
          if (schritt != sitzung.einstimmungNr) throw const PartyRaumFehler('stale');
          sitzung.einstimmungWeiter();
        }
        _version++;
      // Vorspiel (M7b): Der Erzähler führt am Handy durch den Rundgang, wie online, wer leitet.
      case 'rundgang':
        if (sitzung.rundgang != RundgangTeil.vorspiel) throw const PartyRaumFehler('invalid_phase');
        final ueberspringen = inhalt['ueberspringen'], station = inhalt['station'];
        if (ueberspringen != null) {
          if (ueberspringen != true || station != null) throw const PartyRaumFehler('invalid');
          sitzung.rundgangUeberspringen();
        } else {
          if (station is! int) throw const PartyRaumFehler('invalid');
          if (station != sitzung.rundgangStation) throw const PartyRaumFehler('stale');
          sitzung.rundgangWeiter();
        }
        _version++;
      case 'uhr':
        final aktion = UhrAktion.lesen(inhalt['aktion']);
        final minuten = inhalt['minuten'], zeit = inhalt['zeit'];
        // Kurz nur in den Gesprächen, lang im ganzen Streifzug (M7b, [PartySitzung.uhrInPhase]).
        if (!sitzung.uhrInPhase) throw const PartyRaumFehler('invalid_phase');
        if (aktion == null || zeit is! int || (minuten != null && minuten is! int)) throw const PartyRaumFehler('invalid');
        if (!sitzung.uhrAktion(aktion, minuten: minuten as int?, zeit: zeit)) throw const PartyRaumFehler('invalid_phase');
        _version++;
      default:
        throw const PartyRaumFehler('invalid');
    }
  }

  /// Letzte Ansicht je Platz (ohne Version): Ändert sie sich, zählt [version]
  /// hoch. Das Handy nimmt nur Ansichten mit höherer Version an; das Gerät
  /// ändert den Abend aber ohne Nachricht an den Raum.
  final Map<String, String> _letzte = {};

  @override
  Map<String, Object?> zustandFuer(String id) {
    final ansicht = _ansicht(id);
    final text = jsonEncode(ansicht);
    if (_letzte[id] != text) {
      _letzte[id] = text;
      _version++;
    }
    return {'version': _version, ...ansicht};
  }

  Map<String, Object?> _ansicht(String id) {
    final kopf = {
      't': 'abend', 'protokoll': 1, 'spiel': sitzung.daten.fall, 'akte': sitzung.daten.fall, 'raum': raumCode,
      // Wie im Online-Raum nur beim langen Abend (M7b).
      if (sitzung.lang) 'fassung': sitzung.fassung.name,
      if (sprache.value != 'de') 'sprache': sprache.value,
    };
    if (id == tisch) return {...kopf, 'phase': _phase, 'privat': {'spieler': id}};
    if (id != _erzaehler) throw const PartyRaumFehler('not_in_room');
    final s = sitzung;
    final runde = s.runde;
    return {
      ...kopf,
      'phase': _phase,
      'runde': runde,
      'host': tisch,
      'erzaehlerLiest': true,
      'kannWeiter': kannWeiter,
      'spieler': [
        {'id': tisch, 'name': s.detektivName.trim().isEmpty ? _de.abend_platz_detektiv : s.detektivName.trim(), 'sitz': Sitz.detektiv.name, 'online': true},
        // Reihum ist öffentlich, wer welche Figur spielt (Einrichtung).
        for (final rolle in s.besetzt) {'id': 'rolle:$rolle', 'name': s.personAmTisch(rolle), 'rolle': rolle, 'online': true},
        {'id': id, 'name': _name, 'sitz': Sitz.erzaehler.name, 'online': _online},
      ],
      // Wen der Detektiv befragt (öffentlich: Person, Thema, Stand).
      'befragungen': [
        for (final b in s.befragungen)
          if (b.pflicht || b.frage != null) {'rolle': b.rolle, 'thema': b.thema, 'erledigt': b.erledigt},
      ],
      ..._ermittlung(s),
      // Diashow und Rundenuhr wie im Online-Raum (M4): Nummer des Bildes, Zustand der Uhr;
      // lang auch in den Entscheidungen (M7b).
      if (s.phase == PartyPhase.intro && s.diashow != null) 'dia': s.dia,
      if (s.uhrInPhase) 'uhr': s.uhr.toJson(),
      // Vorspiel (M7b) wie im Online-Raum: Station und Karte für alle, der Vorlesetext privat.
      ...?_rundgang(s),
      // Einstimmung (A-063) wie im Online-Raum: Schritt und Kennung für alle, der Text privat.
      ...?_einstimmung(s),
      'privat': {
        'spieler': id,
        'vorleser': true,
        if (s.rundgang == RundgangTeil.vorspiel) 'rundgangText': ?s.rundgangText?.vorlesen,
        if (s.einstimmung case final e?) 'einstimmungText': s.text(e.kennung),
        // „Dein Moment“ (Finale §3.12): Die Zug-Tafel der Runde sieht nur dieses Handy, wie das offene
        // Pult; dazu, dass der Abend die Schicht spielt (Sterne in der Erzählerakte).
        if (s.einfluss) ...{'deinMoment': true, 'einflussTafel': ?s.einflussTafelBegleiter},
        'erzaehler': [
          for (final k in s.erzaehler)
            if (s.hatText(k)) s.text(k),
        ],
        if (s.befragungsmodell && runde >= 1) 'erzaehlerPaket': _paket(s.einstellungen.rollen, runde.clamp(1, Befragungsplan.runden)),
      },
    };
  }

  /// Die Ermittlung, wie sie am Tisch offen liegt, mit den Schlüsseln des
  /// Online-Raums: Ohne sie hielte das Handy die Runde für abgeschlossen.
  /// Gewürfelt wird am Gerät; die Chancen stehen ohne Marke und Karte, wie das
  /// Würfelbrett sie zuerst zeigt.
  Map<String, Object?> _ermittlung(PartySitzung s) {
    final zug = s.zug;
    final e = s.laufendeEntscheidung;
    final pate = s.wuerfelRolle;
    return {
      'restMinuten': s.restMinuten,
      'marken': s.marken,
      'notizbuch': {for (final f in s.funde.entries) f.key: [for (final a in f.value) a.text]},
      'wuerfe': [for (final w in s.wuerfe) w.toJson()],
      if (pate != null) 'wuerfelPate': 'rolle:$pate',
      if (e != null) 'entscheidung': {
        'id': e.id, 'frage': e.frage, 'suche': istSuche(e),
        'optionen': [for (final o in s.optionen(e.id)) {'id': o.id, 'text': o.text}],
      },
      if (zug != null) 'zug': {
        'id': zug.id, 'option': zug.option, 'suche': zug.suche,
        'phase': zug.phase.name, 'aktion': zug.aktion, 'ruf': zug.ruf?.name,
        'wurf': zug.wurf?.toJson(), 'funde': [for (final f in zug.funde) f.text],
        if (zug.istAbstecher) ...{'abstecher': zug.abstecher, 'nebenfund': zug.nebenfund},
        if (zug.phase == RundenZugPhase.wurf) ...{
          'mod': s.wuerfelVorschau().mod,
          'chancen': {for (final v in s.wuerfelVorschau().prozent.entries) v.key.name: v.value},
        },
      },
      if (s.phase == PartyPhase.anklage) 'verdaechtige': [...s.kernverdaechtige],
    };
  }

  /// Das laufende Vorspiel mit dem Schlüssel des Online-Raums (`rundgang`):
  /// Teil, Station, Zahl, Uhrzeit und Karte nach R17, nie der Vorlesetext. Den
  /// Morgen liest das Gerät selbst vor (ab dem Finale lesen alle).
  Map<String, Object?>? _rundgang(PartySitzung s) {
    final st = s.rundgangAktuell, text = s.rundgangText;
    if (s.rundgang != RundgangTeil.vorspiel || st == null || text == null) return null;
    return {
      'rundgang': {
        'teil': RundgangTeil.vorspiel.name,
        'station': s.rundgangStation,
        'anzahl': s.rundgangStationen.length,
        'id': st.id,
        'zeit': '${st.zeit}',
        'karte': text.karteJson(),
      },
    };
  }

  /// Die laufende Einstimmung mit dem Schlüssel des Online-Raums (`einstimmung`):
  /// Teil, Schritt, Zahl, Nummer im Teil, Kennung und Figur, nie der Text.
  /// Dazu die Rollenzahl (öffentlich wie im Raum) für die Erzählerakte am Handy.
  Map<String, Object?>? _einstimmung(PartySitzung s) {
    final e = s.einstimmung;
    if (e == null) return null;
    return {
      'rollen': s.einstellungen.rollen,
      'einstimmung': {
        'teil': e.teil.name,
        'schritt': s.einstimmungNr,
        'anzahl': s.einstimmungAnzahl,
        'nr': e.nr,
        'von': e.von,
        'kennung': e.kennung,
        'figur': ?e.figur,
      },
    };
  }

  /// Abschnitt in der Schreibweise des Online-Raums; vor den Rollen „lobby“,
  /// das Ende zeigt das Handy wie die Auflösung (das Gerät schließt den Raum dann).
  String get _phase => switch (sitzung.phase) {
        PartyPhase.titel || PartyPhase.einrichtung => 'lobby',
        PartyPhase.ende => PartyPhase.aufloesung.name,
        final p => p.name,
      };

  Map<String, Object?> _paket(int n, int runde) =>
      _pakete.putIfAbsent((n, runde), () => erzaehlerPaket(sitzung.daten.texte, _plan, n: n, runde: runde).toJson());
}

/// Erzähler-Begleiter für einen Reihum-Abend mit Erzähler am Tisch
/// ([PartySitzung.erzaehlerAmPult]): öffnet auf Wunsch („Am eigenen Handy
/// lesen“) über das Relais einen Raum nur mit dem Erzählersitz
/// ([BegleiterRaum]). Der Erzähler tritt mit Code oder QR-Code bei wie ein
/// Gast; solange er verbunden ist, zeigt das Gerät statt der Texte „… liest
/// vor“ ([liest]). Ohne Ablage: Nach dem Neuladen tritt er neu bei.
class ErzaehlerBegleiter extends ChangeNotifier implements ErzaehlerBegleitung {
  ErzaehlerBegleiter(this.sitzung, {this.relay, this.log});

  final PartySitzung sitzung;

  /// Relais (Tests: die Attrappe); sonst das der Seite.
  final RelayParameter? relay;

  /// Protokoll des Relais (Tests, Fehlersuche).
  final void Function(String)? log;

  RelayHost? _host;
  BegleiterRaum? _raum;
  Future<void>? _laeuft;
  bool _fehler = false;
  bool _entsorgt = false;
  bool _neuGeplant = false;

  /// Ist der Raum offen (Code steht fest)?
  bool get offen => _host != null;

  /// Öffnet sich der Raum gerade?
  bool get oeffnet => _laeuft != null;

  /// Ließ sich der Raum zuletzt nicht öffnen (kein Netz, Relais weg)?
  bool get fehler => _fehler;

  /// Raumcode (6 Zeichen), solange offen.
  String? get code => _host?.raumCode;

  /// Der Raum (Tests).
  @visibleForTesting
  BegleiterRaum? get raum => _raum;

  /// Das Relais des Raums (Tests).
  @visibleForTesting
  RelayHost? get host => _host;

  /// Name des Erzählers: wie beigetreten, sonst wie in der Einrichtung.
  String get erzaehlerName {
    final n = _raum?.erzaehlerName ?? '';
    return n.isNotEmpty ? n : sitzung.erzaehlerName;
  }

  @override
  bool get liest => _raum?.erzaehlerOnline ?? false;

  @override
  String get name => _raum?.erzaehlerName ?? '';

  /// Öffnet den Raum (einmal; ein zweiter Aufruf wartet auf denselben Lauf).
  /// Ist der Erzähler gegangen, hält sein Gerät den Sitz im alten Raum: Dann
  /// schließt er, und wer jetzt am Handy lesen soll, bekommt einen neuen Code.
  Future<void> oeffnen() async {
    if (_raum?.erzaehlerWeg ?? false) await schliessen();
    if (_host != null || _entsorgt) return;
    return _laeuft ??= _oeffnen().whenComplete(() {
      _laeuft = null;
      if (!_entsorgt) notifyListeners();
    });
  }

  Future<void> _oeffnen() async {
    _fehler = false;
    notifyListeners();
    RelayHost? host;
    try {
      final inhalt = await inhaltsKennung();
      host = await RelayHost.neu(
        fabrik: (code, _) => _raum = BegleiterRaum(code, sitzung, beiAenderung: _raumGeaendert),
        relay: relay ?? relayFuerSeite(),
        akte: sitzung.daten.fall,
        inhalt: inhalt,
        log: log,
        // Der Transport stempelt mit derselben Abendzeit, mit der das Gerät die Uhr zeigt (M4).
        abendzeit: () => sitzung.abendzeit(),
      );
      host.lokaleVerbindung(BegleiterRaum.tisch, sitzung.detektivName);
      await host.starten();
      if (_entsorgt) {
        await host.schliessen();
        return;
      }
      _host = host;
      sitzung.addListener(_sitzungGeaendert);
    } catch (e) {
      debugPrint('BEGLEITER fehler $e');
      _fehler = true;
      _raum = null;
      try {
        await host?.schliessen();
      } catch (_) {}
    }
  }

  /// Das Gerät ist weiter (oder der Erzähler hat „Weiter“ gedrückt): Das Handy
  /// bekommt seine Ansicht neu. Am Ende schließt der Raum.
  void _sitzungGeaendert() {
    if (sitzung.phase == PartyPhase.ende) {
      unawaited(schliessen());
      return;
    }
    if (_neuGeplant) return;
    _neuGeplant = true;
    scheduleMicrotask(() {
      _neuGeplant = false;
      _host?.ansichtenNeu();
    });
  }

  /// Der Erzähler ist beigetreten, getrennt oder gegangen. Gemeldet wird nach
  /// dem laufenden Schritt des Relais, nicht mitten darin.
  void _raumGeaendert() => scheduleMicrotask(() {
        if (!_entsorgt) notifyListeners();
      });

  @override
  Future<void> schliessen() async {
    final host = _host;
    _host = null;
    _raum?.schliessen();
    _raum = null;
    sitzung.removeListener(_sitzungGeaendert);
    if (!_entsorgt) notifyListeners();
    if (host != null) {
      try {
        await host.schliessen();
      } catch (_) {}
    }
  }

  @override
  Future<void> zeigen(BuildContext context) {
    if ((!offen && !oeffnet) || (_raum?.erzaehlerWeg ?? false)) unawaited(oeffnen());
    return showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.6),
      builder: (_) => BegleiterKarte(begleiter: this),
    );
  }

  @override
  void dispose() {
    _entsorgt = true;
    if (identical(sitzung.begleitung, this)) sitzung.begleitung = null;
    unawaited(schliessen());
    super.dispose();
  }
}

/// Karte zum Erzähler-Begleiter: erst „verbinde …“, dann Code und QR-Code mit
/// einer Zeile, wie der Erzähler beitritt; sobald er liest, nur das. Bei einem
/// Fehler „noch einmal“; „Wieder am Pult lesen“ schließt den Raum.
class BegleiterKarte extends StatelessWidget {
  const BegleiterKarte({super.key, required this.begleiter});

  final ErzaehlerBegleiter begleiter;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: begleiter,
        builder: (context, _) {
          final l = L.of(context);
          final b = begleiter;
          final name = b.erzaehlerName.trim().isEmpty ? l.vorleser_erzaehler : b.erzaehlerName.trim();
          final code = b.code;
          void zurueck() => Navigator.of(context).pop();
          final zurueckKnopf = MKnopf(key: const ValueKey('begleiter-zurueck'), text: l.begleiter_zurueck, art: MKnopfArt.zweit, onPressed: zurueck);
          final beenden = MKnopf(
            key: const ValueKey('begleiter-beenden'),
            text: l.begleiter_beenden,
            art: MKnopfArt.zweit,
            icon: Icons.menu_book_rounded,
            onPressed: () {
              unawaited(b.schliessen());
              zurueck();
            },
          );
          final (Widget inhalt, List<Widget> aktionen) = switch (b) {
            _ when b.liest => (
                MGanzeWorte(l.begleiter_liest(name), key: const ValueKey('begleiter-liest'), stil: MPapierSchrift.ueberschrift.copyWith(fontSize: 20)),
                [beenden, zurueckKnopf],
              ),
            _ when code != null => (
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l.begleiter_anleitung(name), style: MPapierSchrift.text),
                    const SizedBox(height: MMass.s12),
                    OnlineCodeTafel(key: const ValueKey('begleiter-code'), code: code, link: beitrittsLink(code), sigel: AkteStil.fuer(b.sitzung.daten.fall).sigel),
                    const SizedBox(height: MMass.s12),
                    Text(l.begleiter_hinweis, style: MPapierSchrift.leise),
                  ],
                ),
                [beenden, zurueckKnopf],
              ),
            _ when b.fehler => (
                Text(l.begleiter_fehler, key: const ValueKey('begleiter-fehler'), style: MPapierSchrift.text),
                [
                  zurueckKnopf,
                  MKnopf(key: const ValueKey('begleiter-nochmal'), text: l.begleiter_nochmal, icon: Icons.refresh_rounded, onPressed: () => unawaited(b.oeffnen())),
                ],
              ),
            _ => (OnlineWarteNotiz(text: l.online_lobby_verbinde), [zurueckKnopf]),
          };
          // Die Knöpfe stehen mit im Rollbereich: Schmal und mit großer Schrift
          // passt die Karte so immer auf den Schirm.
          return MKarteikartenDialog(
            titel: l.begleiter_titel,
            inhalt: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                inhalt,
                const SizedBox(height: 18),
                Wrap(alignment: WrapAlignment.end, spacing: 10, runSpacing: 8, children: aktionen),
              ],
            ),
          );
        },
      );
}
