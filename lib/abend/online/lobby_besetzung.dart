import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show Besetzung, LookDef;
import 'package:mordakte_core/runden.dart' show KartenKatalog, Sitz;
import 'package:provider/provider.dart';

import '../../abend/einrichtung/klasse_zeile.dart';
import '../../l10n/lookup.dart';
import '../../meta/meta_store.dart';
import '../../party/daten.dart';
import '../../stil/mappe/assistent_formular.dart' show MAnkreuzWahl;
import '../../stil/stil.dart';
import 'ansicht.dart';
import 'online_teile.dart';

/// Schickt eine Raumnachricht der Lobby; Ablehnungen meldet der Aufrufer.
typedef LobbyBefehl = Future<void> Function(Map<String, Object?> nachricht);

/// Die Gästeliste der Akte auf diesem Gerät (Langer Abend M5, im [MetaStore]):
/// wer welche Figur spielt und wie viele am Tisch sitzen. Die Lobby des
/// Gastgebers nimmt daraus die Rollenzahl, belegt die Figuren der Gäste vor
/// und gibt einem Gast den Detektiv-Sitz, wenn die Liste ihn dort führt. Ohne
/// MetaStore (Tests) leer.
GaesteListe gaestelisteFuer(BuildContext context, String akte) => context.read<MetaStore?>()?.gaesteliste(akte) ?? const GaesteListe();

/// Die Lobby aus der Ansicht des Raums (Langer Abend M3): Plätze mit Sitz,
/// zugeteilter Figur und Wunsch, die Rollenzahl im Raum und was dieses Gerät
/// darf. Rein lesend; Änderungen gehen als Nachrichten `sitz`, `besetzung`,
/// `zuteilen` und `wunsch` an den Raum.
class LobbyStand {
  LobbyStand({required this.spieler, required this.rollen, required this.daten, required this.ichId, this.detektivGeschlecht, int? vorgabe})
      : vorgabe = vorgabe ?? standardVorgabe;

  /// Aus der Ansicht `zustandFuer` (Lobby) dieses Geräts [ichId]; [vorgabe] ist
  /// die Rollenzahl, solange der Raum keine hat (etwa aus der Gästeliste).
  factory LobbyStand.aus(Map<String, Object?> ansicht, PartyDaten daten, String ichId, {int? vorgabe}) => LobbyStand(
        spieler: spielerAusAnsicht(ansicht),
        rollen: ansicht['rollen'] is int ? ansicht['rollen'] as int : null,
        daten: daten,
        ichId: ichId,
        detektivGeschlecht: ansicht['detektivGeschlecht'] is String ? ansicht['detektivGeschlecht'] as String : null,
        vorgabe: vorgabe,
      );

  final List<SpielerInfo> spieler;

  /// Rollenzahl im Raum (`besetzung`), sonst `null`.
  final int? rollen;
  final PartyDaten daten;
  final String ichId;

  /// Detektivin (`w`) oder Detektiv, wie der Raum es zeigt.
  final String? detektivGeschlecht;

  /// Rollenzahl, wenn noch niemand eine festgelegt hat: die der Gästeliste,
  /// sonst [standardVorgabe].
  final int vorgabe;

  /// Rollenzahl ohne Gästeliste.
  static const standardVorgabe = 7;

  int get minRollen => daten.texte.besetzung.minRollen;
  int get maxRollen => daten.texte.besetzung.maxRollen;

  /// Geräte ohne Sitz: Sie bekommen beim Start eine Figur, soweit die Rollen reichen.
  List<SpielerInfo> get ohneSitz => [for (final s in spieler) if (s.sitz == null) s];

  /// Mindestens so viele Rollen wie Geräte ohne Sitz, höchstens die Besetzung der Akte.
  int get min => math.max(minRollen, math.min(ohneSitz.length, maxRollen));
  int get max => maxRollen;

  /// Die Rollenzahl, mit der der Abend startet.
  int get anzahl => (rollen ?? vorgabe).clamp(min, max).toInt();

  /// Muss die Rollenzahl im Raum nachziehen (zu klein für die Gäste, noch keine)?
  bool get rollenNachziehen => rollen != anzahl;

  /// Die besetzten Figuren bei [anzahl] (feste Besetzungsreihenfolge).
  List<String> get besetzt => daten.texte.besetzung.besetzt(anzahl);

  SpielerInfo? get ich => _platz(ichId);
  SpielerInfo? get gastgeber => spieler.where((s) => s.istGastgeber).firstOrNull;
  SpielerInfo? get detektiv => spieler.where((s) => s.sitz == Sitz.detektiv).firstOrNull;
  SpielerInfo? get erzaehler => spieler.where((s) => s.sitz == Sitz.erzaehler).firstOrNull;

  SpielerInfo? _platz(String id) => spieler.where((s) => s.id == id).firstOrNull;

  /// Darf dieses Gerät Sitze vergeben? Nur der Gastgeber.
  bool get ichVergebeSitze => ich?.istGastgeber ?? false;

  /// Darf dieses Gerät Rollenzahl und Figuren festlegen? Gastgeber, Detektiv- und Erzähler-Sitz.
  bool get ichTeileZu => (ich?.istGastgeber ?? false) || ich?.sitz != null;

  /// Kennt die Akte einen Erzähler-Sitz?
  bool get erzaehlerMoeglich => daten.mitErzaehlerSitz;

  /// Ist die Lobby startklar? Es braucht einen Detektiv, und der Gastgeber sitzt.
  bool get sitzeKlar => detektiv != null && gastgeber?.sitz != null;

  /// Was dem Start fehlt, als Hinweis unter dem Register: erst der Detektiv,
  /// dann ein Platz für den Gastgeber selbst; `null`, wenn die Sitze stehen.
  String? sitzHinweis(L l) => detektiv == null
      ? l.online_lobby_detektiv_fehlt
      : gastgeber?.sitz == null
          ? l.online_lobby_gastgeber_platz
          : null;

  /// Die Plätze, die der Gastgeber [s] geben kann: Detektiv, Erzähler (nur in
  /// Akten mit Erzähler-Sitz) und eine Figur spielen (nie der Gastgeber, er
  /// hält Salz und Pfad). Ohne Erzähler-Sitz ermittelt immer der Gastgeber,
  /// denn er braucht selbst einen Platz: Gäste spielen dort eine Figur.
  List<Sitz?> sitzWahl(SpielerInfo s) => [
        if (s.istGastgeber || erzaehlerMoeglich) Sitz.detektiv,
        if (erzaehlerMoeglich) Sitz.erzaehler,
        if (!s.istGastgeber) null,
      ];

  /// Gibt der Gastgeber den Detektiv-Sitz an [an] ab, liest er selbst vor,
  /// solange der Erzähler-Sitz frei ist: So hat er gleich wieder einen Platz.
  bool gastgeberRuecktNach(SpielerInfo an) =>
      !an.istGastgeber && erzaehlerMoeglich && gastgeber?.sitz == Sitz.detektiv && erzaehler == null;

  /// Gerät, dem [figur] zugeteilt ist, sonst `null`.
  SpielerInfo? inhaberVon(String figur) => spieler.where((s) => s.figur == figur).firstOrNull;

  /// Geräte, die sich [figur] wünschen.
  List<SpielerInfo> wuenschenSich(String figur) => [for (final s in spieler) if (s.wunsch == figur) s];

  /// Zuteilungen aus der Gästeliste ([gaestelisteFuer], Name → Figur): Gast ohne
  /// Sitz und ohne Figur, dessen Name dort mit einer besetzten Figur steht, die
  /// noch frei ist. Groß- und Kleinschreibung zählen nicht.
  Map<String, String> vorschlagAus(Map<String, String> figurJeName) {
    final frei = {for (final f in besetzt) if (inhaberVon(f) == null) f};
    final namen = _namen(figurJeName);
    final ergebnis = <String, String>{};
    for (final s in ohneSitz) {
      final f = namen[s.name.trim().toLowerCase()];
      if (s.figur == null && f != null && frei.remove(f)) ergebnis[s.id] = f;
    }
    return ergebnis;
  }

  /// Der Gast, den die Gästeliste als Detektiv führt ([Besetzung.detektiv]), wenn
  /// der Detektiv-Sitz frei ist und die Akte Gäste dort sitzen lässt
  /// ([sitzWahl]); sonst `null`. Nur der Gastgeber vergibt Sitze.
  SpielerInfo? detektivAus(Map<String, String> figurJeName) {
    if (detektiv != null || !erzaehlerMoeglich) return null;
    final namen = _namen(figurJeName);
    return ohneSitz.where((s) => !s.istGastgeber && namen[s.name.trim().toLowerCase()] == Besetzung.detektiv).firstOrNull;
  }

  /// Figuren der Gästeliste, die bei [anzahl] Rollen nicht besetzt sind, je
  /// mit dem Namen ihres Gastes (Figur → Name, in der Reihenfolge der Akte).
  /// Der Detektiv zählt nicht: Er ist immer dabei.
  Map<String, String> wegfallendAus(GaesteListe liste) {
    final namen = liste.namenJeFigur;
    return {
      for (final f in daten.texte.besetzung.reihenfolge)
        if (namen[f] case final name? when !besetzt.contains(f)) f: name,
    };
  }

  static Map<String, String> _namen(Map<String, String> figurJeName) =>
      {for (final e in figurJeName.entries) e.key.trim().toLowerCase(): e.value};
}

/// Wie ein Platz in der Lobby heißt: Sitz, sonst zugeteilte Figur oder Zufall,
/// dazu der Wunsch; beim Gastgeber „Gastgeber“.
String lobbyUnterzeile(L l, LobbyStand stand, SpielerInfo s) {
  final teile = <String>[
    switch (s.sitz) {
      Sitz.detektiv => detektivBezeichnung(l, stand.daten),
      Sitz.erzaehler => l.abend_platz_erzaehler,
      _ => s.figur != null ? figurName(stand.daten, s.figur!) : l.online_lobby_zufall,
    },
    if (s.sitz == null && s.wunsch != null && s.wunsch != s.figur) l.online_lobby_wunsch(figurName(stand.daten, s.wunsch!)),
    if (s.istGastgeber) l.online_lobby_gastgeber,
  ];
  return teile.join(' · ');
}

/// Name einer Figur der Akte, sonst die Kennung.
String figurName(PartyDaten daten, String id) {
  final n = daten.kanon.figur(id)?['name'];
  return n is String ? n : id;
}

/// Farbe einer Figur der Akte, sonst `null`.
Color? figurFarbe(PartyDaten daten, String? id) {
  final code = id == null ? null : daten.kanon.figur(id)?['colorCode'];
  return code is String && RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(code) ? Color(0xFF000000 | int.parse(code.substring(1), radix: 16)) : null;
}

/// Aussehen eines Platzes: die Figur des Detektivs auf dem Detektiv-Sitz, sonst
/// die zugeteilte Figur; Erzähler und Zufall bleiben Schattenriss.
LookDef? lobbyAussehen(LobbyStand stand, SpielerInfo s) => switch (s.sitz) {
      Sitz.detektiv => onlineAussehen(stand.daten, onlineDetektivId(stand.daten), detektiv: stand.detektivGeschlecht),
      Sitz.erzaehler => null,
      _ => onlineAussehen(stand.daten, s.figur),
    };

/// Die Plätze der Lobby. Wer zuteilen darf, tippt einen Platz
/// an und wählt Sitz und Figur ([zeigeLobbyWahl]).
class LobbyTisch extends StatelessWidget {
  const LobbyTisch({super.key, required this.stand, required this.befehl, this.fuss});

  final LobbyStand stand;
  final LobbyBefehl befehl;

  /// Unter dem Register (Wartezettel „alle bereit“ o. Ä.).
  final Widget? fuss;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final spieler = stand.spieler;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OnlineRegisterKopf('${l.online_tisch_titel} (${spieler.length})'),
        PlatzReihe(kinder: [for (final s in spieler) LobbyPlatz(key: ValueKey(s.id), stand: stand, spieler: s, befehl: befehl)]),
        const SizedBox(height: MMass.s12),
        ?fuss,
      ],
    );
  }
}

/// Ein Platz der Lobby: die Figur groß (Detektiv, zugeteilte Figur, sonst ein Würfel), darunter Name, Sitz oder
/// Figur, Wunsch und Zustand. Darf dieses Gerät zuteilen, ist die Kachel eine Tippfläche.
class LobbyPlatz extends StatelessWidget {
  const LobbyPlatz({super.key, required this.stand, required this.spieler, required this.befehl});

  final LobbyStand stand;
  final SpielerInfo spieler;
  final LobbyBefehl befehl;

  /// Darf dieses Gerät hier etwas ändern? Sitze nur der Gastgeber (wenn es für
  /// diesen Platz eine andere Wahl gibt), Figuren zusätzlich Detektiv und
  /// Erzähler, und nur für Plätze ohne Sitz.
  bool get _antippbar =>
      (stand.ichVergebeSitze && stand.sitzWahl(spieler).any((w) => w != spieler.sitz)) || (stand.ichTeileZu && spieler.sitz == null);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final s = spieler;
    // Der Gastgeber startet den Abend; „bereit“ gibt es für ihn nicht (seine Zeile sagt „Gastgeber“).
    final (PlatzZustand? zustand, String text) = !s.online
        ? (PlatzZustand.getrennt, l.online_getrennt)
        : s.istGastgeber
            ? (null, '')
            : s.bereit
                ? (PlatzZustand.fertig, l.online_bereit)
                : (PlatzZustand.offen, l.online_nicht_bereit);
    final karte = PlatzKachel(
      name: s.id == stand.ichId ? '${s.name} · (${l.common_you})' : s.name,
      unter: lobbyUnterzeile(l, stand, s),
      look: lobbyAussehen(stand, s),
      farbe: figurFarbe(stand.daten, s.figur),
      zustand: zustand,
      zustandText: text,
      icon: s.sitz == Sitz.erzaehler ? Icons.menu_book_rounded : Icons.casino_rounded,
    );
    if (!_antippbar) return KeyedSubtree(key: ValueKey('lobby-platz-${s.id}'), child: karte);
    return Semantics(
      button: true,
      hint: l.online_lobby_wahl_hinweis,
      child: MTipp(
        key: ValueKey('lobby-platz-${s.id}'),
        onTap: () => zeigeLobbyWahl(context, stand: stand, spieler: s, befehl: befehl),
        child: karte,
      ),
    );
  }
}

/// Karteikarte „Platz und Figur“ für [spieler]: Der Gastgeber setzt den Sitz
/// (Detektiv, Erzähler oder eine Figur spielen); wer zuteilen darf, wählt die
/// Figur oder Zufall. Jede Wahl geht sofort an den Raum; die Karte schließt.
Future<void> zeigeLobbyWahl(BuildContext context, {required LobbyStand stand, required SpielerInfo spieler, required LobbyBefehl befehl}) {
  final l = L.of(context);
  return showDialog<void>(
    context: context,
    builder: (c) {
      void senden(Map<String, Object?> nachricht) {
        Navigator.of(c).pop();
        unawaited(befehl(nachricht));
      }

      final wahl = stand.sitzWahl(spieler);
      return MKarteikartenDialog(
        titel: l.online_lobby_wahl_titel(spieler.name),
        inhalt: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (stand.ichVergebeSitze && wahl.any((w) => w != spieler.sitz)) ...[
              Text(l.online_lobby_platz.toUpperCase(), style: MPapierSchrift.marke),
              const SizedBox(height: MMass.s4),
              MAnkreuzWahl<Sitz?>(
                optionen: [
                  for (final w in wahl)
                    (w, switch (w) {
                      Sitz.detektiv => detektivBezeichnung(l, stand.daten),
                      Sitz.erzaehler => l.abend_platz_erzaehler,
                      _ => l.online_lobby_figur_spielen,
                    }),
                ],
                gewaehlt: spieler.sitz,
                onWahl: (sitz) {
                  if (sitz == spieler.sitz) return;
                  final gastgeber = stand.gastgeber;
                  final nachruecken = sitz == Sitz.detektiv && gastgeber != null && stand.gastgeberRuecktNach(spieler);
                  Navigator.of(c).pop();
                  unawaited(() async {
                    await befehl({'typ': 'sitz', 'spieler': spieler.id, 'sitz': sitz?.name});
                    if (nachruecken) await befehl({'typ': 'sitz', 'spieler': gastgeber.id, 'sitz': Sitz.erzaehler.name});
                  }());
                },
              ),
              const SizedBox(height: MMass.s16),
            ],
            if (spieler.sitz == null && stand.ichTeileZu) ...[
              Text(l.online_lobby_figur.toUpperCase(), style: MPapierSchrift.marke),
              const SizedBox(height: MMass.s8),
              FigurWahl(
                stand: stand,
                gewaehlt: spieler.figur,
                fuer: spieler.id,
                onWahl: (figur) => senden({'typ': 'zuteilen', 'spieler': spieler.id, 'rolle': figur}),
              ),
            ],
          ],
        ),
        aktionen: [MKnopf(text: l.common_close, art: MKnopfArt.zweit, onPressed: () => Navigator.of(c).pop())],
      );
    },
  );
}

/// Die besetzten Figuren zur Wahl, dazu „Zufall“. Eine Figur, die
/// schon ein anderes Gerät hat, nennt dessen Namen (wer sie wählt, tauscht);
/// Wünsche stehen leise darunter. [onWahl] bekommt `null` für Zufall.
class FigurWahl extends StatelessWidget {
  const FigurWahl({super.key, required this.stand, required this.gewaehlt, required this.onWahl, this.fuer, this.zufallText, this.reihe = false});

  final LobbyStand stand;

  /// Die gewählte Figur, `null` für Zufall.
  final String? gewaehlt;

  /// Gerät, für das gewählt wird (seine eigene Figur gilt nicht als vergeben).
  final String? fuer;
  final ValueChanged<String?> onWahl;

  /// Beschriftung für „keine Figur“ (Vorgabe: „Zufall“).
  final String? zufallText;

  /// Alle in einer Reihe zum Wischen statt untereinander.
  final bool reihe;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final kacheln = [
      _FigurKachel(
        key: const ValueKey('figur-zufall'),
        name: zufallText ?? l.online_lobby_zufall,
        look: null,
        gewaehlt: gewaehlt == null,
        onTap: () => onWahl(null),
      ),
      for (final f in stand.besetzt)
        _FigurKachel(
          key: ValueKey('figur-$f'),
          name: figurName(stand.daten, f),
          look: onlineAussehen(stand.daten, f),
          gewaehlt: gewaehlt == f,
          vermerk: [
            if (stand.inhaberVon(f) case final i? when i.id != fuer) l.online_lobby_vergeben(i.name),
            for (final w in stand.wuenschenSich(f))
              if (w.id != fuer || stand.ichId != fuer) l.online_lobby_wunsch(w.name),
          ].join(' · '),
          onTap: () => onWahl(f),
        ),
    ];
    if (!reihe) return Wrap(spacing: MMass.s12, runSpacing: MMass.s12, children: kacheln);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [for (final (i, k) in kacheln.indexed) Padding(padding: EdgeInsets.only(left: i == 0 ? 0 : MMass.s12), child: k)],
      ),
    );
  }
}

/// Eine Figur zur Wahl: ihr Bild groß, darunter Name und ein leiser Vermerk. Die gewählte steht
/// im Licht, die übrigen treten zurück.
class _FigurKachel extends StatelessWidget {
  const _FigurKachel({super.key, required this.name, required this.look, required this.gewaehlt, required this.onTap, this.vermerk = ''});

  final String name;
  final LookDef? look;
  final bool gewaehlt;
  final String vermerk;
  final VoidCallback onTap;

  static const _breite = 92.0;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return Semantics(
      button: true,
      selected: gewaehlt,
      label: vermerk.isEmpty ? name : '$name, $vermerk',
      excludeSemantics: true,
      onTap: onTap,
      child: MTipp(
        onTap: onTap,
        child: SizedBox(
          width: _breite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedScale(
                scale: gewaehlt ? 1 : 0.92,
                duration: MBewegung.schnell(context),
                curve: Curves.easeOutCubic,
                child: AnimatedOpacity(
                  opacity: gewaehlt ? 1 : 0.72,
                  duration: MBewegung.schnell(context),
                  child: OnlineKopf(look: look, groesse: _breite, farbe: gewaehlt ? f.akzent : null, icon: Icons.casino_rounded),
                ),
              ),
              const SizedBox(height: MMass.s8),
              MGanzeWorte(name, textAlign: TextAlign.center, stil: MPapierSchrift.ueberschrift.copyWith(fontSize: 17, color: gewaehlt ? f.akzentHell : null), minimum: 10),
              // Die Kachel ist schmal: Mit großer Schrift wird der Vermerk kleiner, statt „Wunsch:“ zu teilen.
              if (vermerk.isNotEmpty) MGanzeWorte(vermerk, textAlign: TextAlign.center, stil: MPapierSchrift.leise.copyWith(fontSize: 13), minimum: 7),
            ],
          ),
        ),
      ),
    );
  }
}

/// Zahl der Rollen und wer dann mitspielt: mindestens so viele wie Geräte ohne Sitz, höchstens die
/// Besetzung der Akte. Freie Rollen übernehmen Bots. Ohne [onAendern] nur zum Lesen (Gäste ohne Sitz).
class LobbyRollenTafel extends StatelessWidget {
  const LobbyRollenTafel({super.key, required this.stand, this.onAendern});

  final LobbyStand stand;
  final ValueChanged<int>? onAendern;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context);
    final anzahl = stand.anzahl, min = stand.min, max = stand.max;
    final aendern = onAendern;
    final bots = (anzahl - stand.ohneSitz.length).clamp(0, anzahl).toInt();
    Widget knopf(IconData icon, String text, bool frei, int neu) => IconButton(
          tooltip: text,
          onPressed: frei ? () => aendern!(neu) : null,
          iconSize: 30,
          icon: Icon(icon),
          color: f.akzent,
          disabledColor: f.papier.withValues(alpha: 0.2),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(container: true, child: Text(l.online_rollen_anzahl(anzahl), style: MPapierSchrift.ueberschrift.copyWith(fontSize: 30))),
        Text(l.online_rollen_bots(bots), style: MPapierSchrift.leise),
        if (aendern != null)
          Row(
            children: [
              knopf(Icons.remove_circle_outline, l.online_rollen_weniger, anzahl > min, anzahl - 1),
              Expanded(
                child: min >= max
                    ? const SizedBox.shrink()
                    : MQuerRegler(
                        child: Slider(
                          value: anzahl.toDouble(),
                          min: min.toDouble(),
                          max: max.toDouble(),
                          divisions: max - min,
                          activeColor: f.akzent,
                          inactiveColor: f.papier.withValues(alpha: 0.18),
                          thumbColor: f.akzentHell,
                          semanticFormatterCallback: (v) => l.online_rollen_anzahl(v.round()),
                          onChanged: (v) => aendern(v.round()),
                        ),
                      ),
              ),
              knopf(Icons.add_circle_outline, l.online_rollen_mehr, anzahl < max, anzahl + 1),
            ],
          )
        else
          const SizedBox(height: MMass.s12),
        _Mitspielende(stand: stand),
        if (aendern != null) ...[
          const SizedBox(height: MMass.s8),
          Text(l.online_rollen_hinweis, style: MPapierSchrift.leise),
        ],
      ],
    );
  }
}

/// Die Köpfe der besetzten Figuren; wer schon jemandem gehört, trägt dessen Namen im Licht der Akte.
class _Mitspielende extends StatelessWidget {
  const _Mitspielende({required this.stand});

  final LobbyStand stand;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    Widget kopf(String figur) {
      final gast = stand.inhaberVon(figur);
      final name = figurName(stand.daten, figur);
      return Semantics(
        label: gast == null ? name : '$name, ${gast.name}',
        excludeSemantics: true,
        child: SizedBox(
          width: 62,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              OnlineKopf(look: onlineAussehen(stand.daten, figur), groesse: 58, farbe: gast == null ? null : f.akzent),
              const SizedBox(height: 4),
              MGanzeWorte(name, textAlign: TextAlign.center, stil: MPapierSchrift.text.copyWith(fontSize: 14, height: 1.15), minimum: 7),
              if (gast != null) Text(gast.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: MPapierSchrift.leise.copyWith(fontSize: 13, color: f.akzentHell)),
            ],
          ),
        ),
      );
    }

    return Wrap(spacing: 8, runSpacing: 10, children: [for (final r in stand.besetzt) kopf(r)]);
  }
}

/// Die Klasse des Detektiv-Sitzes (M6.4): nur auf dem Gerät, das ermittelt. Die
/// Wahl liegt wie bisher im [MetaStore] dieses Geräts; weicht sie von der
/// Klasse im Raum ([klasseImRaum]) ab, geht sie mit `sitz` an den Raum (sie
/// reist mit dem Sitz). Ohne MetaStore (Tests) nichts.
class LobbyKlasse extends StatefulWidget {
  const LobbyKlasse({super.key, required this.ichId, required this.klasseImRaum, required this.befehl, this.karte = false, this.katalog});

  final String ichId;
  final String? klasseImRaum;
  final LobbyBefehl befehl;
  final bool karte;
  final KartenKatalog? katalog;

  @override
  State<LobbyKlasse> createState() => _LobbyKlasseState();
}

class _LobbyKlasseState extends State<LobbyKlasse> {
  /// Zuletzt gesendete Klasse (je Wert nur einmal, bis der Raum sie trägt).
  String? _gesendet;

  @override
  Widget build(BuildContext context) {
    final meta = context.watch<MetaStore?>();
    if (meta == null) return const SizedBox.shrink();
    final klasse = meta.loadout.cls;
    if (klasse != widget.klasseImRaum && klasse != _gesendet) {
      _gesendet = klasse;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(widget.befehl({'typ': 'sitz', 'spieler': widget.ichId, 'sitz': Sitz.detektiv.name, 'klasse': klasse}));
      });
    }
    return KlasseZeile(karte: widget.karte, katalog: widget.katalog);
  }
}
