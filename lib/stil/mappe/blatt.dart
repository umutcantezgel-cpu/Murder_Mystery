import 'package:flutter/material.dart';

import '../../ui/als_bild.dart';
import '../kino.dart';
import '../tokens.dart';
import '../widgets/m_ganze_worte.dart';
import 'material.dart';
import 'zeichen.dart';

/// Eine Tafel: dunkles Glas über der Kulisse, darauf helle Schrift. Mit [PapierArt.foto] oder
/// [echt] ein richtiges Blatt Papier (Beweisstück, Abzug, Druck) mit Tinte und Zierde.
///
/// Klammer, Klebestreifen, Reißnagel, Knick und Neigung gibt es nur auf echtem Papier; sie
/// bleiben für den Bildschirmleser stumm.
class MBlatt extends StatelessWidget {
  const MBlatt({
    super.key,
    required this.child,
    this.art = PapierArt.akte,
    this.padding = const EdgeInsets.fromLTRB(20, 18, 20, 20),
    this.neigung = 0,
    this.klammer = false,
    this.klebestreifen = false,
    this.reissnagel = false,
    this.stempel,
    this.stempelFarbe = MRoh.stempelRot,
    this.aktenzeichen,
    this.knick = false,
    this.samen = 7,
    this.randFarbe,
    this.onTap,
    this.hervorgehoben = false,
    this.kopfLinie,
    this.linien = true,
    this.echt = false,
    this.ruht = false,
  });

  final Widget child;
  final PapierArt art;
  final EdgeInsets padding;

  /// Leichte Drehung in Bogenmaß (z. B. −0,012), wie ein hingelegtes Blatt.
  final double neigung;

  /// Büroklammer links oben.
  final bool klammer;

  /// Klebestreifen mittig oben.
  final bool klebestreifen;

  /// Reißnagel mittig oben (Korkwand).
  final bool reissnagel;

  /// Stempel rechts oben (z. B. „Geheim“, „Ermittelt“).
  final String? stempel;
  final Color stempelFarbe;

  /// Kleine Schreibmaschinenzeile oben rechts (z. B. „Akte 03 · Blatt 2“).
  final String? aktenzeichen;

  /// Waagerechter Knick in der Mitte.
  final bool knick;

  /// Samen der Papiertextur (gleicher Samen, gleiches Blatt).
  final int samen;

  /// Farbiger Rand links (z. B. Farbcode einer Figur), wie ein Registerstreifen.
  final Color? randFarbe;

  /// Tippen auf das ganze Blatt.
  final VoidCallback? onTap;

  /// Hervorgehobenes Blatt (gewählt): Akzentrahmen und stärkerer Schatten.
  final bool hervorgehoben;

  /// Lage der roten Kopflinie einer Karteikarte (Vorgabe 38; klein für Listenzeilen).
  final double? kopfLinie;

  /// Blaue Linien auf Karteikarte und Notiz.
  final bool linien;

  /// Echtes, helles Papier statt einer Tafel.
  final bool echt;

  /// Auf dem Papier regt sich nichts: Es liegt im Browser samt Inhalt als Bild bereit, siehe [AlsBild].
  final bool ruht;

  bool get _papier => echt || art == PapierArt.foto;

  @override
  Widget build(BuildContext context) => _papier ? _blatt(context) : _tafel(context);

  /// Schrift und Symbole für den Untergrund darunter.
  Widget _beschriftet(Widget kind) => Builder(
        builder: (context) => DefaultTextStyle.merge(
          style: MSchrift.von(context).text,
          child: IconTheme.merge(data: IconThemeData(color: MFarben.von(context).papier), child: kind),
        ),
      );

  Widget _antippbar(BuildContext context, Widget kind) => onTap == null
      ? kind
      : Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            splashFactory: NoSplash.splashFactory,
            highlightColor: MFarben.von(context).akzentSchwach,
            hoverColor: Colors.white.withValues(alpha: 0.05),
            focusColor: Colors.transparent,
            child: kind,
          ),
        );

  Widget _tafel(BuildContext context) {
    final f = MFarben.von(context);
    Widget inhalt = MFlaeche.dunkel(child: _beschriftet(child));
    if (aktenzeichen != null) {
      inhalt = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Align(alignment: Alignment.centerRight, child: Text(aktenzeichen!, style: MRohSchrift.leise.copyWith(fontSize: 14))),
          const SizedBox(height: 6),
          inhalt,
        ],
      );
    }
    final streifen = randFarbe ?? (art == PapierArt.notiz ? f.akzent.withValues(alpha: 0.8) : null);
    inhalt = Padding(padding: padding.copyWith(left: padding.left + (streifen == null ? 0 : 4)), child: inhalt);
    if (streifen != null) {
      inhalt = Stack(children: [Positioned(left: 0, top: 0, bottom: 0, width: 5, child: ColoredBox(color: streifen)), inhalt]);
    }
    Widget tafel = MTafelGrund(
      gewaehlt: hervorgehoben,
      staerke: art == PapierArt.notiz ? 0.62 : 0.92,
      ton: art == PapierArt.telegramm ? f.akzent : null,
      rand: art == PapierArt.telegramm ? f.akzent.withValues(alpha: 0.4) : null,
      child: ClipRRect(borderRadius: BorderRadius.circular(MMass.r6), child: inhalt),
    );
    tafel = _antippbar(context, tafel);
    if (stempel == null) return tafel;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        tafel,
        Positioned(top: 6, right: 8, child: MStempel(text: stempel!, farbe: stempelFarbe, groesse: 14)),
      ],
    );
  }

  Widget _blatt(BuildContext context) {
    final f = MFarben.von(context);
    final kopf = art == PapierArt.karteikarte ? (kopfLinie ?? 38.0) : 0.0;
    var innen = padding;
    if (klammer && innen.top < 28) innen = innen.copyWith(top: 28);
    if (art == PapierArt.notiz && innen.left < 40) innen = innen.copyWith(left: 40);
    if (art == PapierArt.foto) innen = const EdgeInsets.fromLTRB(10, 10, 10, 34);

    Widget inhalt = MFlaeche.papier(child: _beschriftet(child));
    if (aktenzeichen != null) {
      inhalt = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Align(alignment: Alignment.centerRight, child: Text(aktenzeichen!, style: MDruckSchrift.maschine.copyWith(fontSize: 12, color: MDruck.tinteLeise))),
          const SizedBox(height: 6),
          inhalt,
        ],
      );
    }
    final papier = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(2),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.5), blurRadius: hervorgehoben ? 24 : 14, offset: const Offset(0, 7))],
        border: hervorgehoben ? Border.all(color: f.akzent, width: 2) : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(2),
        child: CustomPaint(
          painter: PapierMaler(art: art, samen: samen, knick: knick, kopf: kopf, zeilenAbstand: linien ? 26 : 100000),
          child: randFarbe == null ? null : Align(alignment: Alignment.centerLeft, child: SizedBox(width: 5, height: double.infinity, child: ColoredBox(color: randFarbe!))),
        ),
      ),
    );
    // So weit reicht der Schatten.
    final rand = hervorgehoben ? 48.0 : 32.0;
    Widget blatt = _antippbar(
      context,
      Stack(
        children: [
          // Fasern, Flecken und Schatten sind teuer und ändern sich nie.
          Positioned.fill(child: ruht ? papier : AlsBild(rand: rand, child: papier)),
          Padding(padding: innen.copyWith(left: innen.left + (randFarbe != null ? 4 : 0)), child: inhalt),
        ],
      ),
    );
    blatt = ruht ? AlsBild(rand: rand, feinheit: neigung == 0 ? 1 : 1.5, child: blatt) : RepaintBoundary(child: blatt);
    if (klammer || klebestreifen || reissnagel || stempel != null) {
      blatt = Stack(
        clipBehavior: Clip.none,
        children: [
          blatt,
          if (klebestreifen) const Positioned(top: -10, left: 0, right: 0, child: Center(child: MKlebestreifen())),
          if (reissnagel) const Positioned(top: -6, left: 0, right: 0, child: Center(child: MReissnagel())),
          if (klammer) const Positioned(top: -14, left: 18, child: MBueroklammer()),
          if (stempel != null) Positioned(top: 6, right: 8, child: MStempel(text: stempel!, farbe: MDruck.rot, groesse: 13)),
        ],
      );
    }
    return neigung == 0 ? blatt : Transform.rotate(angle: neigung, child: blatt);
  }
}

/// Kopf einer Tafel: Marke (z. B. „Vernehmung“), darunter optional ein Titel.
class MBlattKopf extends StatelessWidget {
  const MBlattKopf({super.key, this.zeile, this.titel, this.unter});

  /// Kleine Zeile über dem Titel, in Originalschreibung.
  final String? zeile;
  final String? titel;
  final String? unter;

  @override
  Widget build(BuildContext context) {
    final s = MSchrift.von(context);
    final f = MFarben.von(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (zeile != null) ...[
          MGanzeWorte(zeile!, stil: s.zwischentitel.copyWith(color: f.akzent)),
          const SizedBox(height: 6),
        ],
        if (titel != null) MGanzeWorte(titel!, stil: s.ueberschrift, minimum: 15),
        if (unter != null) ...[const SizedBox(height: 4), Text(unter!, style: s.leise)],
        if (titel != null || unter != null) const SizedBox(height: 12),
      ],
    );
  }
}

/// Zeile aus Feldname und Wert.
class MFeld extends StatelessWidget {
  const MFeld({super.key, required this.name, required this.wert, this.kursiv = false});

  final String name;
  final String wert;
  final bool kursiv;

  @override
  Widget build(BuildContext context) {
    final s = MSchrift.von(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(name, style: s.leise.copyWith(fontSize: 15)),
          const SizedBox(height: 2),
          MGanzeWorte(wert, stil: kursiv ? s.kursiv : s.text),
        ],
      ),
    );
  }
}
