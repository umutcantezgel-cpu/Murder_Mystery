import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../app/router.dart';
import '../klang/geschichte.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../stil/stil.dart';
import 'geschichte.dart';
import 'nachtradio.dart';
import 'schattenriss.dart';
import 'zustellung.dart';

typedef _Alles = ({Geschichte g, List<Radiofolge> radio, List<Zustellung> post});

/// Alles, was die Übersicht braucht, aus denselben Dateien wie die einzelnen Seiten.
Future<_Alles> _laden() async => (g: await Geschichte.laden(), radio: await Radiofolge.laden(), post: await Zustellung.laden());

/// Die große Geschichte (Route `/geschichte`): alle Teile als Schattenrisse an einer Wand, durch
/// einen roten Faden verbunden. Der gewählte Teil liegt darunter als Blatt mit seinen Kapiteln,
/// der Folge des Nachtradios und den Zustellungen.
class GeschichteSeite extends StatefulWidget {
  const GeschichteSeite({super.key, this.teil});

  /// Welcher Teil aufgeschlagen ist; ohne Angabe der, in dem es weitergeht.
  final String? teil;

  @override
  State<GeschichteSeite> createState() => _GeschichteSeiteState();
}

class _GeschichteSeiteState extends State<GeschichteSeite> {
  late final Future<_Alles> _alles = _laden();
  late String? _teil = widget.teil;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final meta = context.watch<MetaStore>();
    return KapitelMusik(
      akte: null,
      szene: Kapitelszene.titel,
      child: Scaffold(
        backgroundColor: MFarben.von(context).grund,
        body: FutureBuilder(
          future: _alles,
          builder: (context, snap) {
            final zurueck = MKnopf(text: l.common_back, art: MKnopfArt.zweit, icon: Icons.arrow_back_rounded, onPressed: () => context.go(Routes.detektei));
            final alles = snap.data;
            if (alles == null) {
              return MRahmen(aktionen: [zurueck], child: Text(snap.hasError ? l.geschichte_fehler : l.abend_laedt, style: MSchrift.von(context).leise));
            }
            final g = alles.g;
            final weiter = g.naechstes(meta);
            // Aufgeschlagen: die eigene Wahl, sonst der Teil mit dem nächsten Kapitel, sonst der letzte offene.
            final teil = g.teile.where((t) => t.id == _teil).firstOrNull ??
                g.teile.where((t) => t.kapitel.any((k) => k.id == weiter?.id)).firstOrNull ??
                g.teile.lastWhere((t) => g.teilOffen(meta, t), orElse: () => g.teile.first);
            return MRahmen(
              weit: true,
              aktionen: [
                if (weiter != null)
                  MKnopf(
                    text: meta.ermittlungFertig(g.kapitel.first.id) == null ? l.geschichte_beginnen : l.geschichte_weiter,
                    icon: Icons.play_arrow_rounded,
                    onPressed: () => context.go(Routes.ermittlungVon(weiter.id)),
                  ),
                zurueck,
              ],
              linkeSpalte: _kopf(l, g, meta, weiter),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Wand(geschichte: g, meta: meta, gewaehlt: teil.id, onWahl: (t) => setState(() => _teil = t.id)),
                  const SizedBox(height: MMass.s24),
                  _TeilBlatt(alles: alles, teil: teil, meta: meta),
                  const SizedBox(height: MMass.s16),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _kopf(L l, Geschichte g, MetaStore meta, GeschichteKapitel? weiter) {
    final t = MSchrift.von(context);
    final alle = g.kapitel.length;
    final fertig = g.kapitel.where((k) => meta.ermittlungFertig(k.id) != null).length;
    return Padding(
      padding: const EdgeInsets.only(top: MMass.s8, bottom: MMass.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(g.untertitel, style: t.marke),
          const SizedBox(height: MMass.s4),
          Semantics(header: true, child: MGanzeWorte(g.titel, stil: t.titel, minimum: 22)),
          const SizedBox(height: MMass.s12),
          Text(g.text, style: t.text),
          if (alle > 0) ...[
            const SizedBox(height: MMass.s16),
            Semantics(
              label: l.geschichte_fortschritt(fertig, alle),
              excludeSemantics: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(value: fertig / alle, minHeight: 6, color: MFarben.von(context).signal, backgroundColor: MFarben.von(context).akzentSchwach),
                  ),
                  const SizedBox(height: MMass.s4),
                  Text(l.geschichte_fortschritt(fertig, alle), style: t.leise),
                ],
              ),
            ),
          ],
          if (weiter != null) ...[
            const SizedBox(height: MMass.s16),
            Text(l.geschichte_als_naechstes, style: t.marke),
            Text(weiter.titel, style: t.ueberschrift),
            Text(weiter.untertitel, style: t.leise),
          ],
        ],
      ),
    );
  }
}

/// Die Wand mit zehn Schattenrissen, verbunden mit einem roten Faden. Was noch nicht dran war, ist eine leere Karte.
class _Wand extends StatelessWidget {
  const _Wand({required this.geschichte, required this.meta, required this.gewaehlt, required this.onWahl});

  final Geschichte geschichte;
  final MetaStore meta;
  final String gewaehlt;
  final ValueChanged<GeschichteTeil> onWahl;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, b) {
          final spalten = b.maxWidth >= 640 ? 5 : (b.maxWidth >= 480 ? 4 : 3);
          final teile = geschichte.teile;
          final zeilen = (teile.length / spalten).ceil();
          final breite = ((b.maxWidth - 16) / spalten - 14).clamp(72.0, 128.0);
          final feld = breite * 1.32 + 64;
          final hoehe = zeilen * feld + 24;
          Offset lage(int i) {
            final zeile = i ~/ spalten, s = i % spalten;
            // Jede zweite Reihe läuft zurück: So bleibt der Faden kurz und kreuzt nichts.
            final spalte = zeile.isEven ? s : spalten - 1 - s;
            return Offset((spalte + 0.5) / spalten * b.maxWidth, 12 + zeile * feld + (i.isEven ? 0 : 8));
          }

          return SizedBox(
            height: hoehe,
            child: Stack(children: [
              Positioned.fill(
                child: ExcludeSemantics(
                  child: CustomPaint(
                    painter: _FadenMaler([
                      for (var i = 1; i < teile.length; i++)
                        if (geschichte.teilOffen(meta, teile[i])) (lage(i - 1) + Offset(0, breite * 0.6), lage(i) + Offset(0, breite * 0.6)),
                    ], MFarben.von(context).signal),
                  ),
                ),
              ),
              for (final (i, t) in teile.indexed) Positioned(left: lage(i).dx - breite / 2, top: lage(i).dy, width: breite, child: _karte(context, t, breite)),
            ]),
          );
        },
      );

  Widget _karte(BuildContext context, GeschichteTeil t, double breite) {
    final l = L.of(context);
    final offen = geschichte.teilOffen(meta, t);
    final fertig = t.fertig(meta);
    return Semantics(
      button: true,
      selected: gewaehlt == t.id,
      label: '${t.titel}, ${t.datum}. ${fertig ? l.geschichte_geloest : (offen ? l.geschichte_offen : l.geschichte_versiegelt)}',
      excludeSemantics: true,
      onTap: () => onWahl(t),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          key: ValueKey('teil-${t.id}'),
          onTap: () => onWahl(t),
          splashFactory: NoSplash.splashFactory,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(border: gewaehlt == t.id ? Border.all(color: MFarben.von(context).signal, width: 3) : null, borderRadius: BorderRadius.circular(4)),
                child: Schattenriss(wer: t.bild, breite: breite, offen: !offen, halb: offen && !fertig),
              ),
              Container(
                width: breite,
                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
                child: MGanzeWorte(t.titel, stil: MPapierSchrift.text.copyWith(fontSize: 17, height: 1.05), minimum: 11, textAlign: TextAlign.center),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Der aufgeschlagene Teil: worum es geht, seine Kapitel, danach Nachtradio und Zustellungen.
class _TeilBlatt extends StatelessWidget {
  const _TeilBlatt({required this.alles, required this.teil, required this.meta});

  final _Alles alles;
  final GeschichteTeil teil;
  final MetaStore meta;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final fertig = teil.fertig(meta);
    final folge = alles.radio.where((f) => f.nach == teil.id).firstOrNull;
    final post = alles.post.where((z) => z.nach == teil.id).toList();
    return MBlatt(
      key: ValueKey('blatt-${teil.id}'),
      kopfLinie: 7,
      stempel: fertig ? l.geschichte_geloest : null,
      padding: const EdgeInsets.fromLTRB(20, 30, 20, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(teil.datum, style: MPapierSchrift.marke),
          const SizedBox(height: MMass.s4),
          Semantics(header: true, child: MGanzeWorte(teil.titel, stil: MPapierSchrift.titel, minimum: 18)),
          Text(teil.untertitel, style: MPapierSchrift.maschine.copyWith(fontSize: 15, color: MRoh.papierLeise)),
          const SizedBox(height: MMass.s12),
          Text(teil.text, style: MPapierSchrift.text),
          const SizedBox(height: MMass.s12),
          if (teil.kapitel.isEmpty)
            Text(l.geschichte_kommt_noch, style: MPapierSchrift.hand.copyWith(fontSize: 20))
          else
            for (final (i, k) in teil.kapitel.indexed) _kapitel(context, l, i, k),
          if (folge != null && fertig)
            _zeile(
              context,
              schluessel: 'radio-${folge.nr}',
              zeichen: const EulenZeichen(groesse: 30),
              titel: '${l.geschichte_nachtradio}: ${folge.titel}',
              unten: meta.geschichteGetan(folge.luecke) ? l.geschichte_luecke_bemerkt : l.geschichte_radio_neu,
              onTap: () => context.go(Routes.geschichteRadio(folge.nr)),
            ),
          if (post.isNotEmpty && fertig) ...[
            const SizedBox(height: MMass.s16),
            Text(l.geschichte_zustellungen, style: MPapierSchrift.ueberschrift),
            Text(l.geschichte_zustellungen_text, style: MPapierSchrift.leise),
            for (final z in post)
              _zeile(
                context,
                schluessel: 'post-${z.id}',
                zeichen: Icon(meta.geschichteGetan(z.zugestellt) ? Icons.mark_email_read_rounded : Icons.content_cut_rounded, color: MRoh.papierLeise),
                titel: z.titel,
                unten: meta.geschichteGetan(z.zugestellt) ? l.geschichte_zugestellt : z.fundort,
                onTap: () => context.go(Routes.geschichtePost(z.id)),
              ),
          ],
        ],
      ),
    );
  }

  Widget _kapitel(BuildContext context, L l, int i, GeschichteKapitel k) {
    final stand = meta.ermittlungFertig(k.id);
    final offen = alles.g.offen(meta, k.id);
    return _zeile(
      context,
      schluessel: 'kapitel-${k.id}',
      zeichen: Icon(stand != null ? Icons.done_rounded : (offen ? Icons.play_arrow_rounded : Icons.lock_outline_rounded), color: offen ? MRoh.stempelRot : MRoh.papierLeise),
      titel: offen ? l.geschichte_kapitel(i + 1, k.titel) : l.geschichte_kapitel_zu(i + 1),
      unten: offen ? '${k.untertitel} ${l.geschichte_minuten(k.minuten)}' : l.geschichte_versiegelt,
      sterne: stand?.sterne,
      onTap: offen ? () => context.go(Routes.ermittlungVon(k.id)) : null,
    );
  }

  Widget _zeile(BuildContext context, {required String schluessel, required Widget zeichen, required String titel, required String unten, int? sterne, VoidCallback? onTap}) => Semantics(
        button: onTap != null,
        enabled: onTap != null,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            key: ValueKey(schluessel),
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: MMass.tippflaeche),
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(border: Border(top: BorderSide(color: MRoh.tinte.withValues(alpha: 0.15)))),
              child: Row(
                children: [
                  SizedBox(width: 38, child: Center(child: zeichen)),
                  const SizedBox(width: MMass.s8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(titel, style: MPapierSchrift.text.copyWith(fontWeight: FontWeight.w600)),
                        Text(unten, style: MPapierSchrift.leise),
                      ],
                    ),
                  ),
                  if (sterne != null)
                    for (var s = 1; s <= 3; s++) Icon(s <= sterne ? Icons.star_rounded : Icons.star_outline_rounded, size: 18, color: MRoh.stempelRot),
                ],
              ),
            ),
          ),
        ),
      );
}

/// Der große Eingang auf dem Schreibtisch: hier geht die Geschichte los oder weiter.
/// Solange kein Kapitel geschrieben ist, bleibt er weg.
class GeschichteEingang extends StatefulWidget {
  const GeschichteEingang({super.key});

  @override
  State<GeschichteEingang> createState() => _GeschichteEingangState();
}

class _GeschichteEingangState extends State<GeschichteEingang> {
  late final Future<Geschichte> _g = Geschichte.laden();

  @override
  Widget build(BuildContext context) => FutureBuilder(
        future: _g,
        builder: (context, snap) {
          final g = snap.data;
          if (g == null || g.kapitel.isEmpty) return const SizedBox.shrink();
          final l = L.of(context);
          final meta = context.watch<MetaStore>();
          final weiter = g.naechstes(meta);
          final teil = g.teile.where((t) => t.kapitel.any((k) => k.id == weiter?.id)).firstOrNull ?? g.teile.last;
          final neu = meta.ermittlungFertig(g.kapitel.first.id) == null;
          return Padding(
            padding: const EdgeInsets.only(bottom: MMass.s24),
            child: MBlatt(
              key: const ValueKey('geschichte-eingang'),
              art: PapierArt.akte,
              padding: const EdgeInsets.fromLTRB(16, 26, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Schattenriss(wer: teil.bild, breite: 84, halb: true, neigung: -0.03),
                      const SizedBox(width: MMass.s16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(g.untertitel, style: MPapierSchrift.marke),
                            MGanzeWorte(g.titel, stil: MPapierSchrift.titel, minimum: 18),
                            const SizedBox(height: MMass.s4),
                            Text(neu || weiter == null ? g.text : '${teil.titel}: ${weiter.titel}', style: MPapierSchrift.text),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: MMass.s12),
                  MKnopf(
                    text: neu ? l.geschichte_beginnen : l.geschichte_weiter,
                    icon: Icons.menu_book_rounded,
                    breit: true,
                    gross: true,
                    onPressed: () => context.go(Routes.geschichte),
                  ),
                ],
              ),
            ),
          );
        },
      );
}

/// Der rote Faden von einem Schattenriss zum nächsten.
class _FadenMaler extends CustomPainter {
  const _FadenMaler(this.strecken, this.farbe);

  final List<(Offset, Offset)> strecken;
  final Color farbe;

  @override
  void paint(Canvas canvas, Size size) {
    for (final (a, b) in strecken) {
      final mitte = Offset((a.dx + b.dx) / 2, (a.dy + b.dy) / 2 + 14);
      final faden = Path()
        ..moveTo(a.dx, a.dy)
        ..quadraticBezierTo(mitte.dx, mitte.dy, b.dx, b.dy);
      canvas.drawPath(
        faden,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..color = farbe,
      );
    }
  }

  @override
  bool shouldRepaint(_FadenMaler alt) => alt.farbe != farbe || alt.strecken.length != strecken.length || !alt.strecken.every(strecken.contains);
}
