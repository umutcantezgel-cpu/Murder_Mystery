import 'package:flutter/material.dart';

import '../ermittlung/bausteine.dart' show Sprecher;
import '../klang/kapitelstimme.dart';
import '../klang/klang.dart';
import '../party/daten.dart';
import 'abdruck.dart';
import 'anschrauben.dart';
import 'augen.dart';
import 'aufschneiden.dart';
import 'ausprobieren.dart';
import 'befragen.dart';
import 'beistand.dart';
import 'bilderreihe.dart';
import 'bilderschrift.dart';
import 'blicke.dart';
import 'blindekuh.dart';
import 'blinken.dart';
import 'blitz.dart';
import 'brief.dart';
import 'buecherwand.dart';
import 'chemie.dart';
import 'comic.dart';
import 'daneben.dart';
import 'dietrich.dart';
import 'dienst.dart';
import 'diktat.dart';
import 'drahtschatten.dart';
import 'dunkelgang.dart';
import 'einschenken.dart';
import 'faeden.dart';
import 'faehrte.dart';
import 'faust.dart';
import 'fernrohr.dart';
import 'fragestreifen.dart';
import 'funk.dart';
import 'gebote.dart';
import 'geraeusche.dart';
import 'giessen.dart';
import 'gluehbirnen.dart';
import 'haelften.dart';
import 'handgriff.dart';
import 'kastanien.dart';
import 'kerbzettel.dart';
import 'kerzen.dart';
import 'kette.dart';
import 'klavier.dart';
import 'kleiderstange.dart';
import 'klopfen.dart';
import 'knoten.dart';
import 'knuell.dart';
import 'kochen.dart';
import 'krapfen.dart';
import 'kurbelrechner.dart';
import 'kurve.dart';
import 'laermstreifen.dart';
import 'lampen.dart';
import 'landkarte.dart';
import 'laufweg.dart';
import 'leitung.dart';
import 'herauslocken.dart';
import 'locken.dart';
import 'magnet.dart';
import 'magnettafel.dart';
import 'maschine.dart';
import 'milchglas.dart';
import 'mitschrift.dart';
import 'nachstellen.dart';
import 'nachtragen.dart';
import 'hausstrom.dart';
import 'querschnitt.dart';
import 'schluesselbund.dart';
import 'zeichensprache.dart';
import 'nahaufnahme.dart';
import 'handyfoto.dart';
import 'hausordnung.dart';
import 'kantenprobe.dart';
import 'kasse.dart';
import 'dirigieren.dart';
import 'doppellupe.dart';
import 'doppelsinn.dart';
import 'tanz.dart';
import 'entlasten.dart';
import 'fleckenprobe.dart';
import 'gegenton.dart';
import 'klappbuch.dart';
import 'klebelade.dart';
import 'kopfhoerer.dart';
import 'kuerzen.dart';
import 'packen.dart';
import 'pantomime.dart';
import 'papagei.dart';
import 'planrolle.dart';
import 'protokoll.dart';
import 'radiobau.dart';
import 'regiebuch.dart';
import 'regler.dart';
import 'reihe.dart';
import 'rohrpost.dart';
import 'scheibe.dart';
import 'scherenschnitt.dart';
import 'schleifen.dart';
import 'schraffur.dart';
import 'schreibprobe.dart';
import 'schritte.dart';
import 'sicherungen.dart';
import 'schwimmprobe.dart';
import 'souffleur.dart';
import 'spiegellicht.dart';
import 'stempel.dart';
import 'schlupfloch.dart';
import 'sprechstunde.dart';
import 'steckdosen.dart';
import 'sterne.dart';
import 'stille.dart';
import 'stimmprobe.dart';
import 'streifen.dart';
import 'takt.dart';
import 'taschenuhr.dart';
import 'tasten.dart';
import 'tathergang.dart';
import 'tischordnung.dart';
import 'tonband.dart';
import 'tragen.dart';
import 'tresor.dart';
import 'trocknen.dart';
import 'tuchprobe.dart';
import 'vermittlung.dart';
import 'vorleser.dart';
import 'waehlscheibe.dart';
import 'waage.dart';
import 'wand.dart';
import 'wenden.dart';
import 'wochenplan.dart';
import 'wunderkerzen.dart';
import 'zustellen.dart';
import 'zahlenschloss.dart';
import 'zeitraffer.dart';
import 'zuruf.dart';
import 'zwerge.dart';
import 'statuen.dart';
import 'stofflupe.dart';
import 'stoppuhr.dart';
import 'stricken.dart';
import 'tastenplan.dart';
import 'tischdecken.dart';
import 'tischrunde.dart';
import 'treppenhaus.dart';
import 'verteilen.dart';
import 'zauberwand.dart';
import 'zuzweit.dart';
import 'zweimonde.dart';
import 'zwilling.dart';
import 'zwinkern.dart';

export 'handgriff.dart';

/// Die eine Tür zu allen Handgriffen: baut aus [szene] die passende Spielszene.
/// Das Feld `handgriff` nennt die Art ([HandgriffArt]). [onFertig] kommt, wenn
/// die Szene gelöst ist, [onZurueck], wenn man sie verlässt (sonst schließt
/// sich die Seite).
class HandgriffSzene extends StatelessWidget {
  const HandgriffSzene({super.key, required this.szene, required this.onFertig, this.onZurueck, this.daten, this.wer, this.leute, this.stand, this.onStand, this.stimme, this.onAbgeben});

  final Map<String, Object?> szene;
  final ValueChanged<HandgriffErgebnis> onFertig;
  final VoidCallback? onZurueck;

  /// Die Akte, in deren Räumen die Szene spielt; nur der Tathergang und das Befragen brauchen sie.
  final PartyDaten? daten;

  /// Mit wem man beim Befragen spricht, wenn die Person nicht im Kanon steht.
  final Sprecher? wer;

  /// Name und Aussehen aller, die bei der Tischordnung, den Geboten, der Blinden Kuh oder den Wunderkerzen vorkommen.
  final Sprecher? Function(String id)? leute;

  /// Ein früher gemeldeter Zwischenstand, mit dem es weitergeht, und wohin ein
  /// neuer kommt. Das kennen die Aufgaben an der Pinnwand,
  /// das Zahlenschloss, die Scheibe, die Tischordnung, die Karten, das Locken, die Lampen, das Klopfen, die Sterne,
  /// der Magnet, die Blicke, die Gebote, das Fernrohr, das Vorbeisehen, die Blinde Kuh, die Rohrpost, das Blinken
  /// und der Knoten.
  final Object? stand;
  final ValueChanged<Object>? onStand;

  /// Liest vor, was auf den Funden steht, und spricht für die Befragten.
  final Kapitelstimme? stimme;

  /// Wer nach vielen Tipps nicht weiterkommt, darf die Aufgabe abgeben ([Beistand]). Ohne das wird es nicht angeboten.
  final VoidCallback? onAbgeben;

  String get _id => '${szene['id'] ?? ''} ${szene['handgriff']} ${szene['titel']}';

  @override
  Widget build(BuildContext context) {
    void zurueck() {
      stimme?.stopp();
      onZurueck != null ? onZurueck!() : Navigator.maybeOf(context)?.maybePop();
    }

    void onFertig(HandgriffErgebnis e) {
      stimme?.stopp();
      Beistand.vergiss(_id);
      this.onFertig(e);
    }

    void abgeben() {
      stimme?.stopp();
      Beistand.vergiss(_id);
      onAbgeben!();
    }

    final art = HandgriffArt.von(szene['handgriff']);
    if (art != null) Klang.instanz.halteBereit('handgriff/${art.name}');
    final spiel = Material(
      type: MaterialType.transparency,
      child: switch (art) {
        HandgriffArt.brief => ZerrissenerBrief(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.abdruck => Fingerabdruck(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.tathergang when daten != null => Tathergang(szene: szene, daten: daten!, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.befragen when daten != null || wer != null => Befragen(szene: szene, daten: daten, wer: wer, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.dietrich => Dietrich(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.reihe => ReiheLegen(szene: szene, onFertig: onFertig, onZurueck: zurueck, vorher: stand, onStand: onStand),
        HandgriffArt.faeden => FadenSpannen(szene: szene, onFertig: onFertig, onZurueck: zurueck, vorher: stand, onStand: onStand),
        HandgriffArt.stempel => StempelDruecken(szene: szene, onFertig: onFertig, onZurueck: zurueck, vorher: stand, onStand: onStand),
        HandgriffArt.zahlenschloss => Zahlenschloss(szene: szene, onFertig: onFertig, onZurueck: zurueck, vorher: stand, onStand: onStand),
        HandgriffArt.scheibe => Geheimscheibe(szene: szene, onFertig: onFertig, onZurueck: zurueck, vorher: stand, onStand: onStand),
        HandgriffArt.tresor => Tresor(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.tonband => Tonband(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.klavier => Klavier(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.stimmprobe => Stimmprobe(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.funk => Funk(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.wand => Wand(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.geraeusche => Geraeusche(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.schritte => Schritte(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.tischordnung => Tischordnung(szene: szene, onFertig: onFertig, onZurueck: zurueck, leute: leute, vorher: stand, onStand: onStand),
        HandgriffArt.wenden => KartenWenden(szene: szene, onFertig: onFertig, onZurueck: zurueck, vorher: stand, onStand: onStand),
        HandgriffArt.leitung => Leitung(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.locken => Locken(szene: szene, onFertig: onFertig, onZurueck: zurueck, vorher: stand, onStand: onStand),
        HandgriffArt.lampen => Lampen(szene: szene, onFertig: onFertig, onZurueck: zurueck, vorher: stand, onStand: onStand),
        HandgriffArt.klopfen => Klopfen(szene: szene, onFertig: onFertig, onZurueck: zurueck, vorher: stand, onStand: onStand),
        HandgriffArt.sterne => Sterne(szene: szene, onFertig: onFertig, onZurueck: zurueck, vorher: stand, onStand: onStand),
        HandgriffArt.magnet => Magnet(szene: szene, onFertig: onFertig, onZurueck: zurueck, vorher: stand, onStand: onStand),
        HandgriffArt.blicke => Blicke(szene: szene, onFertig: onFertig, onZurueck: zurueck, vorher: stand, onStand: onStand),
        HandgriffArt.gebote => Gebote(szene: szene, onFertig: onFertig, onZurueck: zurueck, leute: leute, vorher: stand, onStand: onStand),
        HandgriffArt.fernrohr => Fernrohr(szene: szene, onFertig: onFertig, onZurueck: zurueck, vorher: stand, onStand: onStand),
        HandgriffArt.stille => Stille(szene: szene, leute: leute, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.daneben => Daneben(szene: szene, onFertig: onFertig, onZurueck: zurueck, vorher: stand, onStand: onStand),
        HandgriffArt.schraffur => Schraffur(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.aufschneiden => Aufschneiden(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.gluehbirnen => Gluehbirnen(szene: szene, wer: wer, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.schleifen => Schleifstein(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.vermittlung => Vermittlung(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.regler => Reglerfahrt(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.einschenken => Einschenken(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.giessen => Giessen(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.zwinkern => Zwinkern(szene: szene, leute: leute, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.bilderschrift => Bilderwand(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.zwerge => Zwergenregal(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.trocknen => HutTrocknen(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.tragen => TorteTragen(szene: szene, leute: leute, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.kurve => KurveLesen(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.bilderreihe || HandgriffArt.hoerfolge => BilderOrdnen(szene: szene, leute: leute, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.faust => FaustSzene(szene: szene, leute: leute, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.blitz => Blitzkamera(szene: szene, leute: leute, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.dunkelgang => Dunkelgang(szene: szene, leute: leute, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.protokoll => Protokolltippen(szene: szene, leute: leute, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.statuen => Statuen(szene: szene, leute: leute, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.spiegellicht => Spiegellicht(szene: szene, leute: leute, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.schwimmprobe => SchwimmprobeSzene(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.zuruf => ZurufSzene(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.tanz => Tanz(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.doppellupe => Doppellupe(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.fragestreifen => Fragestreifen(szene: szene, leute: leute, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.steckdosen => Steckdosen(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.zweimonde => ZweiMonde(szene: szene, leute: leute, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.faehrte => Faehrte(szene: szene, leute: leute, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.stoppuhr => Stoppuhr(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.landkarte => Landkarte(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.scherenschnitt => Scherenschnitt(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.kerbzettel => Kerbzettel(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.kurbelrechner => Kurbelrechner(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.buecherwand => Buecherwand(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.stofflupe => Stofflupe(szene: szene, leute: leute, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.packen => Packen(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.laermstreifen => Laermstreifen(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.kantenprobe => Kantenprobe(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.kastanien => Kastanien(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.tuchprobe => Tuchprobe(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.kleiderstange => Kleiderstange(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.handyfoto => Handyfoto(szene: szene, leute: leute, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.hausordnung => Hausordnung(szene: szene, leute: leute, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.laufweg => Laufweg(szene: szene, leute: leute, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.schreibprobe => Schreibprobe(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.wochenplan => Wochenplan(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.zwilling => Zwillingsbild(szene: szene, leute: leute, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.mitschrift => Mitschreiben(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.nachtragen => Nachtragen(szene: szene, leute: leute, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.schluesselbund => Schluesselbund(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.hausstrom => Hausstrom(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.kopfhoerer => Kopfhoerer(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.radiobau => Radiobau(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.tastenplan => Tastenplan(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.entlasten => Entlasten(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.fleckenprobe => Fleckenprobe(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.zuzweit => Zuzweit(szene: szene, onFertig: onFertig, onZurueck: zurueck, leute: leute),
        HandgriffArt.kerzen => Kerzen(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.zustellen => Zustellen(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.zauberwand => Zauberwand(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.schlupfloch => Schlupfloch(szene: szene, leute: leute, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.sprechstunde => Sprechstunde(szene: szene, leute: leute, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.herauslocken => Herauslocken(szene: szene, leute: leute, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.dirigieren => Dirigieren(szene: szene, leute: leute, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.nachstellen => Nachstellen(szene: szene, leute: leute, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.stricken => Stricken(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.doppelsinn => Doppelsinn(szene: szene, onFertig: onFertig, onZurueck: zurueck, leute: leute),
        HandgriffArt.ausprobieren => Ausprobieren(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.treppenhaus => Treppenhaus(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.regiebuch => Regiebuch(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.tischrunde => Tischrunde(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.anschrauben => Anschrauben(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.papagei => Papagei(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.gegenton => Gegenton(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.planrolle => Planrolle(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.klappbuch => Klappbuch(szene: szene, leute: leute, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.zeichensprache => Zeichensprache(szene: szene, leute: leute, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.querschnitt => Querschnitt(szene: szene, leute: leute, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.verteilen => Verteilen(szene: szene, leute: leute, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.haelften => Haelften(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.tischdecken => TischDecken(szene: szene, leute: leute, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.krapfen => KrapfenEssen(szene: szene, leute: leute, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.milchglas => Milchglas(szene: szene, leute: leute, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.augen => Augen(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.klebelade => Klebelade(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.zeitraffer => Zeitraffer(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.kuerzen => Kuerzen(szene: szene, leute: leute, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.drahtschatten => Drahtschatten(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.magnettafel => Magnettafel(szene: szene, leute: leute, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.diktat => Diktat(szene: szene, leute: leute, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.dienst => Dienstabend(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.souffleur => Souffleur(szene: szene, leute: leute, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.comic => Comicseite(szene: szene, leute: leute, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.knuell => Knuellpapiere(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.kette => Menschenkette(szene: szene, leute: leute, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.kasse => Kasse(szene: szene, leute: leute, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.pantomime => Pantomime(szene: szene, leute: leute, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.streifen => StreifenFuegen(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.waage => Teppichwaage(szene: szene, leute: leute, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.tasten => UhrErtasten(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.sicherungen => Sicherungskasten(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.taschenuhr => UhrOeffnen(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.kochen => Kochen(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.maschine || HandgriffArt.handwerk => Maschine(szene: szene, onFertig: onFertig, onZurueck: zurueck, leute: leute),
        HandgriffArt.chemie => Chemie(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.waehlscheibe => Waehlscheibe(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.takt => TaktGeben(szene: szene, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.wunderkerzen => Wunderkerzen(szene: szene, leute: leute, onFertig: onFertig, onZurueck: zurueck),
        HandgriffArt.blindekuh => BlindeKuh(szene: szene, onFertig: onFertig, onZurueck: zurueck, leute: leute, vorher: stand, onStand: onStand),
        HandgriffArt.blinken => Blinken(szene: szene, onFertig: onFertig, onZurueck: zurueck, vorher: stand, onStand: onStand),
        HandgriffArt.knoten => Knoten(szene: szene, onFertig: onFertig, onZurueck: zurueck, vorher: stand, onStand: onStand),
        HandgriffArt.rohrpost => Rohrpost(szene: szene, onFertig: onFertig, onZurueck: zurueck, vorher: stand, onStand: onStand),
        _ => Nahaufnahme(szene: szene, onFertig: onFertig, onZurueck: zurueck),
      },
    );
    return Vorleser(stimme: stimme, child: Beistand(id: _id, uebernimmt: onAbgeben == null ? null : abgeben, child: spiel));
  }
}
