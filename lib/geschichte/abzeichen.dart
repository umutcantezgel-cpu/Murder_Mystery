import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../app/router.dart';
import '../ermittlung/laden.dart';
import '../klang/geschichte.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../puppenhaus/tage.dart';
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import 'asservate.dart';
import 'geschichte.dart';
import 'nachtradio.dart';
import 'zustellung.dart';

/// Unter diesem Namen steht im Spielstand, dass [kapitel] mit heilem Siegel gelöst ist.
String siegelTat(String kapitel) => 'siegel_$kapitel';

/// Die Abzeichen der langen Geschichte, des Puppenhauses und der übrigen Spielteile. Fast alle ergeben sich aus dem, was gespielt ist; nur wie etwas
/// gelungen ist, merkt sich das Kapitel als Tat.
enum Abzeichen {
  schrank(Icons.lock_open_rounded),
  akte(Icons.folder_special_rounded),
  haelfte(Icons.contrast_rounded),
  ganz(Icons.circle_rounded),
  sterne(Icons.star_rounded),
  himmel(Icons.auto_awesome_rounded),
  verhoer(Icons.gavel_rounded),
  rand(Icons.travel_explore_rounded),
  hilfe(Icons.mark_email_unread_rounded),
  schleichen(Icons.do_not_step_rounded),
  zusammen(Icons.group_rounded),
  post(Icons.local_post_office_rounded),
  radio(Icons.radio_rounded),
  siegel(Icons.verified_rounded),
  siegelkranz(Icons.workspace_premium_rounded),
  kammer(Icons.inventory_2_rounded),
  ablage(Icons.all_inbox_rounded),
  kreuzung(Icons.alt_route_rounded),
  phantom(Icons.face_retouching_natural_rounded),
  gericht(Icons.balance_rounded),
  puppen(Icons.other_houses_rounded),
  zimmer(Icons.light_rounded),
  lichter(Icons.nightlight_round),
  reihum(Icons.theater_comedy_rounded),
  gaeste(Icons.menu_book_rounded),
  wunschlos(Icons.chair_rounded),
  stempler(Icons.approval_rounded),
  tablett(Icons.extension_rounded),
  ohren(Icons.hearing_rounded),
  goldohr(Icons.headphones_rounded),
  zettel(Icons.album_rounded),
  abonnent(Icons.newspaper_rounded),
  schnipsel(Icons.content_cut_rounded),
  kiebitz(Icons.person_search_rounded),
  donner(Icons.thunderstorm_rounded),
  mikrofon(Icons.mic_rounded),
  sendeschluss(Icons.radio_rounded),
  finger(Icons.back_hand_rounded),
  stammhoerer(Icons.today_rounded),
  weltreise(Icons.luggage_rounded),
  antenne(Icons.settings_input_antenna_rounded),
  genehmigung(Icons.verified_user_rounded),
  haeferl(Icons.coffee_rounded),
  nachtzulage(Icons.airport_shuttle_rounded),
  fuchsbau(Icons.radar_rounded),
  reineke(Icons.directions_run_rounded),
  klavier(Icons.piano_rounded),
  buchstaben(Icons.abc_rounded),
  lichtspiel(Icons.theaters_rounded),
  reste(Icons.local_movies_rounded);

  const Abzeichen(this.zeichen);

  final IconData zeichen;

  /// Unter diesem Namen steht die Tat im Spielstand.
  String get tat => 'tat_$name';

  String titel(L l) => switch (this) {
        schrank => l.abzeichen_schrank,
        akte => l.abzeichen_akte,
        haelfte => l.abzeichen_haelfte,
        ganz => l.abzeichen_ganz,
        sterne => l.abzeichen_sterne,
        himmel => l.abzeichen_himmel,
        verhoer => l.abzeichen_verhoer,
        rand => l.abzeichen_rand,
        hilfe => l.abzeichen_hilfe,
        schleichen => l.abzeichen_schleichen,
        zusammen => l.abzeichen_zusammen,
        post => l.abzeichen_post,
        radio => l.abzeichen_radio,
        siegel => l.abzeichen_siegel,
        siegelkranz => l.abzeichen_siegelkranz,
        kammer => l.abzeichen_kammer,
        ablage => l.abzeichen_ablage,
        kreuzung => l.abzeichen_kreuzung,
        phantom => l.abzeichen_phantom,
        gericht => l.abzeichen_gericht,
        puppen => l.abzeichen_puppen,
        zimmer => l.abzeichen_zimmer,
        lichter => l.abzeichen_lichter,
        reihum => l.abzeichen_reihum,
        gaeste => l.abzeichen_gaeste,
        wunschlos => l.abzeichen_wunschlos,
        stempler => l.abzeichen_stempler,
        tablett => l.abzeichen_tablett,
        ohren => l.abzeichen_ohren,
        goldohr => l.abzeichen_goldohr,
        zettel => l.abzeichen_zettel,
        abonnent => l.abzeichen_abonnent,
        schnipsel => l.abzeichen_schnipsel,
        kiebitz => l.abzeichen_kiebitz,
        donner => l.abzeichen_donner,
        mikrofon => l.abzeichen_mikrofon,
        sendeschluss => l.abzeichen_sendeschluss,
        finger => l.abzeichen_finger,
        stammhoerer => l.abzeichen_stammhoerer,
        weltreise => l.abzeichen_weltreise,
        antenne => l.abzeichen_antenne,
        genehmigung => l.abzeichen_genehmigung,
        haeferl => l.abzeichen_haeferl,
        nachtzulage => l.abzeichen_nachtzulage,
        fuchsbau => l.abzeichen_fuchsbau,
        reineke => l.abzeichen_reineke,
        klavier => l.abzeichen_klavier,
        buchstaben => l.abzeichen_buchstaben,
        lichtspiel => l.abzeichen_lichtspiel,
        reste => l.abzeichen_reste,
      };

  String text(L l) => switch (this) {
        schrank => l.abzeichen_schrank_text,
        akte => l.abzeichen_akte_text,
        haelfte => l.abzeichen_haelfte_text,
        ganz => l.abzeichen_ganz_text,
        sterne => l.abzeichen_sterne_text,
        himmel => l.abzeichen_himmel_text,
        verhoer => l.abzeichen_verhoer_text,
        rand => l.abzeichen_rand_text,
        hilfe => l.abzeichen_hilfe_text,
        schleichen => l.abzeichen_schleichen_text,
        zusammen => l.abzeichen_zusammen_text,
        post => l.abzeichen_post_text,
        radio => l.abzeichen_radio_text,
        siegel => l.abzeichen_siegel_text,
        siegelkranz => l.abzeichen_siegelkranz_text,
        kammer => l.abzeichen_kammer_text,
        ablage => l.abzeichen_ablage_text,
        kreuzung => l.abzeichen_kreuzung_text,
        phantom => l.abzeichen_phantom_text,
        gericht => l.abzeichen_gericht_text,
        puppen => l.abzeichen_puppen_text,
        zimmer => l.abzeichen_zimmer_text,
        lichter => l.abzeichen_lichter_text,
        reihum => l.abzeichen_reihum_text,
        gaeste => l.abzeichen_gaeste_text,
        wunschlos => l.abzeichen_wunschlos_text,
        stempler => l.abzeichen_stempler_text,
        tablett => l.abzeichen_tablett_text,
        ohren => l.abzeichen_ohren_text,
        goldohr => l.abzeichen_goldohr_text,
        zettel => l.abzeichen_zettel_text,
        abonnent => l.abzeichen_abonnent_text,
        schnipsel => l.abzeichen_schnipsel_text,
        kiebitz => l.abzeichen_kiebitz_text,
        donner => l.abzeichen_donner_text,
        mikrofon => l.abzeichen_mikrofon_text,
        sendeschluss => l.abzeichen_sendeschluss_text,
        finger => l.abzeichen_finger_text,
        stammhoerer => l.abzeichen_stammhoerer_text,
        weltreise => l.abzeichen_weltreise_text,
        antenne => l.abzeichen_antenne_text,
        genehmigung => l.abzeichen_genehmigung_text,
        haeferl => l.abzeichen_haeferl_text,
        nachtzulage => l.abzeichen_nachtzulage_text,
        fuchsbau => l.abzeichen_fuchsbau_text,
        reineke => l.abzeichen_reineke_text,
        klavier => l.abzeichen_klavier_text,
        buchstaben => l.abzeichen_buchstaben_text,
        lichtspiel => l.abzeichen_lichtspiel_text,
        reste => l.abzeichen_reste_text,
      };
}

/// Wie weit jedes Abzeichen ist. [kapitel] sind die Kennungen aller Kapitel in Spielfolge, [folgen] und
/// [post] die Merkmale der Radiofolgen und Zustellungen; am Ende eines Kapitels ändert sich an beiden nichts.
Map<Abzeichen, ({int da, int von})> abzeichenStand(MetaStore m, {required List<String> kapitel, List<String> folgen = const [], List<String> post = const []}) {
  final sterne = [for (final k in kapitel) ?m.ermittlungFertig(k)?.sterne];
  final akten = <String, List<String>>{};
  for (final k in kapitel) {
    final akte = k.substring(0, k.lastIndexOf('_'));
    if (akte != 'geschichte') (akten[akte] ??= []).add(k);
  }
  // Von der Akte, die am weitesten ist.
  var beste = (da: 0, von: 9);
  for (final ids in akten.values) {
    final da = ids.where((k) => m.ermittlungFertig(k) != null).length;
    if (da * beste.von > beste.da * ids.length) beste = (da: da, von: ids.length);
  }
  final gesiegelt = kapitel.where((k) => m.geschichteGetan(siegelTat(k))).length;
  final halb = (kapitel.length / 2).ceil();
  ({int da, int von}) tat(Abzeichen a) => (da: m.geschichteGetan(a.tat) ? 1 : 0, von: 1);
  ({int da, int von}) zahl(int da, int von) => (da: math.min(da, von), von: von);
  return {
    for (final a in Abzeichen.values)
      a: switch (a) {
        Abzeichen.schrank => zahl(sterne.length, 1),
        Abzeichen.akte => beste,
        Abzeichen.haelfte => zahl(sterne.length, halb),
        Abzeichen.ganz => zahl(sterne.length, kapitel.length),
        Abzeichen.sterne => zahl(sterne.where((s) => s == 3).length, 1),
        Abzeichen.himmel => zahl(sterne.fold(0, (x, s) => x + s), 100),
        Abzeichen.post => zahl(post.where(m.geschichteGetan).length, 10),
        Abzeichen.radio => zahl(folgen.where(m.geschichteGetan).length, math.max(1, folgen.length)),
        Abzeichen.siegel => zahl(gesiegelt, 1),
        Abzeichen.siegelkranz => zahl(gesiegelt, 20),
        Abzeichen.kammer => zahl(Asservate.gefunden(m), 300),
        Abzeichen.kreuzung => zahl(m.doppelteWege, 10),
        Abzeichen.puppen => zahl(m.naechte.length, 10),
        // Sechs Häuser zu sechzehn Nächten; die Nächte der Tage zählen hier nicht mit.
        Abzeichen.zimmer => zahl(m.naechte.keys.where((k) => !k.startsWith('tag.')).length, 96),
        Abzeichen.lichter => m.geschichteGetan(a.tat) ? (da: 7, von: 7) : zahl(Nachtkalender.serie(m.naechte), 7),
        Abzeichen.gaeste => zahl((m.buero['besucht'] as Map?)?.length ?? 0, 25),
        Abzeichen.wunschlos => zahl((m.buero['wuensche'] as List?)?.length ?? 0, 12),
        Abzeichen.stempler => zahl(m.kabinett.stempel.values.where((g) => g == 3).length, 50),
        Abzeichen.tablett => zahl(m.kabinett.tageFertig, 10),
        Abzeichen.ohren => zahl(m.baender.length, 10),
        Abzeichen.goldohr => zahl(m.baender.values.where((s) => s == 4).length, 10),
        // Acht Kisten zu sechs Bändern; die Bänder der Tage zählen hier nicht mit.
        Abzeichen.zettel => zahl(m.baender.keys.where((k) => !k.startsWith('tag.')).length, 48),
        Abzeichen.abonnent => zahl(m.zeitung.ganzGelesen, 10),
        Abzeichen.schnipsel => zahl(m.zeitung.schnipsel.length, 25),
        Abzeichen.kiebitz => zahl(m.zeitung.krimisRichtig, 5),
        Abzeichen.donner => zahl(m.sendungen.length, 1),
        Abzeichen.mikrofon => zahl(m.sendungen.values.where((s) => s == 4).length, 3),
        Abzeichen.sendeschluss => zahl(m.sendungen.length, 10),
        Abzeichen.weltreise => zahl(m.sendungen.length, 20),
        Abzeichen.antenne => zahl(m.peilungen.keys.where((k) => !k.startsWith('jagd.')).length, 1),
        Abzeichen.genehmigung => zahl(m.peilurteile.values.where((u) => u == 'genehmigt').length, 7),
        Abzeichen.haeferl => zahl(m.peilungen.containsKey('nacht.16') ? 1 : 0, 1),
        Abzeichen.nachtzulage => zahl(m.losePeilungen, 25),
        Abzeichen.fuchsbau => zahl(m.peilungen.keys.where((k) => k.startsWith('jagd.')).length, 10),
        Abzeichen.reineke => zahl(m.fluchten, 5),
        Abzeichen.klavier => zahl(m.kino.fertig, 1),
        Abzeichen.buchstaben => zahl(m.kino.fertig, 12),
        Abzeichen.lichtspiel => zahl([for (var i = 1; i <= 12; i++) if (m.kino.sterne(i) == 3) i].length, 12),
        Abzeichen.reste => zahl(m.kino.restefilme, 25),
        Abzeichen.finger => zahl(m.uebungRekord, 50),
        Abzeichen.stammhoerer => zahl(m.kurzkrimisGeloest, 20),
        _ => tat(a),
      },
  };
}

/// Was schon verliehen ist.
Set<Abzeichen> verlieheneAbzeichen(MetaStore m, List<String> kapitel) => {
      for (final MapEntry(:key, :value) in abzeichenStand(m, kapitel: kapitel).entries)
        if (value.da >= value.von) key,
    };

/// Was [tun] an Abzeichen bringt, die von keinem Kapitel abhängen.
Set<Abzeichen> neueAbzeichen(MetaStore m, VoidCallback tun) {
  final vorher = verlieheneAbzeichen(m, const []);
  tun();
  return verlieheneAbzeichen(m, const []).difference(vorher);
}

/// Eine Zeile je Abzeichen, das gerade dazugekommen ist.
class AbzeichenZeilen extends StatelessWidget {
  const AbzeichenZeilen(this.neu, {super.key});
  final Set<Abzeichen> neu;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), breit = MRahmen.doppelseite(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final a in neu)
          Padding(
            padding: const EdgeInsets.only(bottom: MMass.s16),
            child: Row(
              children: [
                Dienstmarke(a, da: true, groesse: breit ? 84 : 66),
                const SizedBox(width: MMass.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.abzeichen_neu, style: s.marke.copyWith(fontSize: breit ? 17 : 14)),
                      Text(a.titel(l), style: s.ueberschrift.copyWith(fontSize: breit ? 28 : 22, height: 1.1)),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Die Marke selbst: ein zehnzackiger Stern aus Messing, matt und dunkel, solange er fehlt.
class Dienstmarke extends StatelessWidget {
  const Dienstmarke(this.abzeichen, {super.key, required this.da, this.groesse = 96});

  final Abzeichen abzeichen;
  final bool da;
  final double groesse;

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: groesse,
        child: AlsBild(
          rand: groesse * 0.12,
          child: CustomPaint(
            painter: _Marke(da: da, signal: MFarben.von(context).signal),
            child: Icon(abzeichen.zeichen, size: groesse * 0.34, color: da ? const Color(0xFFFFF3D0) : const Color(0x66F1E9D6)),
          ),
        ),
      );
}

class _Marke extends CustomPainter {
  const _Marke({required this.da, required this.signal});

  final bool da;
  final Color signal;

  @override
  void paint(Canvas canvas, Size size) {
    final m = size.center(Offset.zero), r = size.shortestSide / 2;
    final stern = Path();
    const zacken = 10;
    for (var i = 0; i < zacken * 2; i++) {
      final w = -math.pi / 2 + i * math.pi / zacken, d = i.isEven ? r * 0.97 : r * 0.76;
      final p = m + Offset(math.cos(w), math.sin(w)) * d;
      i == 0 ? stern.moveTo(p.dx, p.dy) : stern.lineTo(p.dx, p.dy);
    }
    stern.close();
    final feld = Rect.fromCircle(center: m, radius: r);
    if (!da) {
      canvas
        ..drawPath(stern, Paint()..color = const Color(0x40000000))
        ..drawPath(stern, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.6..color = const Color(0x55F1E9D6))
        ..drawCircle(m, r * 0.52, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2..color = const Color(0x40F1E9D6));
      return;
    }
    canvas
      ..drawShadow(stern, Colors.black, r * 0.14, false)
      ..drawPath(stern, Paint()..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFFFE9A8), Color(0xFFD79A33), Color(0xFF8A5716), Color(0xFFE9BC5C)], stops: [0, 0.42, 0.72, 1]).createShader(feld))
      ..drawPath(stern, Paint()..style = PaintingStyle.stroke..strokeWidth = r * 0.03..color = const Color(0xFF5E3A0C));
    // Jeder Zacken fängt das Licht auf einer Seite.
    for (var i = 0; i < zacken; i++) {
      final w = -math.pi / 2 + i * 2 * math.pi / zacken;
      Offset an(double winkel, double d) => m + Offset(math.cos(winkel), math.sin(winkel)) * d;
      final schatten = Path()..addPolygon([m, an(w, r * 0.97), an(w + math.pi / zacken, r * 0.76)], true);
      canvas.drawPath(schatten, Paint()..color = const Color(0x2E3A1E00));
    }
    canvas
      ..drawCircle(m, r * 0.56, Paint()..color = const Color(0xFF6B430F))
      ..drawCircle(m, r * 0.52, Paint()..shader = RadialGradient(center: const Alignment(-0.3, -0.4), colors: [Color.lerp(signal, Colors.white, 0.18)!, signal, Color.lerp(signal, Colors.black, 0.45)!], stops: const [0, 0.5, 1]).createShader(Rect.fromCircle(center: m, radius: r * 0.52)))
      ..drawCircle(m, r * 0.52, Paint()..style = PaintingStyle.stroke..strokeWidth = r * 0.035..color = const Color(0xFFFFE9A8));
  }

  @override
  bool shouldRepaint(_Marke alt) => alt.da != da || alt.signal != signal;
}

/// Alle Abzeichen auf einen Blick (Route `/geschichte/abzeichen`).
class AbzeichenSeite extends StatefulWidget {
  const AbzeichenSeite({super.key, this.zurueck = Routes.geschichte});

  /// Wohin „Zurück“ führt: in die Geschichte oder ins Profil.
  final String zurueck;

  @override
  State<AbzeichenSeite> createState() => _AbzeichenSeiteState();
}

class _AbzeichenSeiteState extends State<AbzeichenSeite> {
  late final _laden = () async {
    return (
      titel: (await Geschichte.laden()).titel,
      kapitel: (await Ermittlungen.verzeichnis()).kapitel,
      folgen: [for (final f in await Radiofolge.laden()) f.gehoert],
      post: [for (final z in await Zustellung.laden()) z.zugestellt],
    );
  }();

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final meta = context.watch<MetaStore>();
    return KapitelMusik(
      akte: null,
      szene: Kapitelszene.titel,
      child: FutureBuilder(
        future: _laden,
        builder: (context, snap) {
          final stand = snap.data == null ? null : abzeichenStand(meta, kapitel: snap.data!.kapitel, folgen: snap.data!.folgen, post: snap.data!.post);
          final da = stand?.values.where((s) => s.da >= s.von).length ?? 0;
          return Scaffold(
            backgroundColor: MFarben.von(context).grund,
            body: MKulisse(
              akte: '',
              offen: 0.5,
              child: MRahmen(
                marke: snap.data?.titel,
                titel: l.abzeichen_seite,
                untertitel: stand == null ? null : l.abzeichen_zahl(da, stand.length),
                aktionen: [MKnopf(text: l.common_back, art: MKnopfArt.zweit, icon: Icons.arrow_back_rounded, onPressed: () => context.go(widget.zurueck))],
                child: stand == null
                    ? Text(snap.hasError ? l.geschichte_fehler : l.abend_laedt, style: MSchrift.von(context).leise)
                    : LayoutBuilder(
                        builder: (context, box) {
                          final gross = MediaQuery.textScalerOf(context).scale(10) > 15;
                          final spalten = gross ? 1 : (box.maxWidth / 168).floor().clamp(2, 4);
                          final breite = (box.maxWidth - (spalten - 1) * 14) / spalten - 0.01;
                          // Verliehene zuerst, damit die Seite mit dem Messing anfängt.
                          final reihe = [...stand.entries.where((e) => e.value.da >= e.value.von), ...stand.entries.where((e) => e.value.da < e.value.von)];
                          return Wrap(spacing: 14, runSpacing: MMass.s24, children: [for (final e in reihe) SizedBox(width: breite, child: _Eintrag(e.key, e.value))]);
                        },
                      ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Eintrag extends StatelessWidget {
  const _Eintrag(this.abzeichen, this.stand);

  final Abzeichen abzeichen;
  final ({int da, int von}) stand;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context), s = MSchrift.von(context);
    final da = stand.da >= stand.von;
    return Semantics(
      label: '${abzeichen.titel(l)}. ${abzeichen.text(l)} ${da ? l.abzeichen_verliehen : (stand.von > 1 ? '${stand.da} / ${stand.von}' : l.abzeichen_offen)}',
      excludeSemantics: true,
      child: Column(
        children: [
          Dienstmarke(abzeichen, da: da, groesse: 108),
          const SizedBox(height: MMass.s8),
          Text(abzeichen.titel(l), textAlign: TextAlign.center, style: s.ueberschrift.copyWith(fontSize: 20, height: 1.1, color: da ? f.akzentHell : f.papier)),
          const SizedBox(height: 4),
          Text(abzeichen.text(l), textAlign: TextAlign.center, style: s.leise.copyWith(fontSize: 15, height: 1.3)),
          if (!da && stand.von > 1) ...[
            const SizedBox(height: MMass.s8),
            SizedBox(
              width: 112,
              height: 5,
              child: DecoratedBox(
                decoration: BoxDecoration(color: f.papier.withValues(alpha: 0.16)),
                child: FractionallySizedBox(alignment: Alignment.centerLeft, widthFactor: stand.da / stand.von, child: ColoredBox(color: f.signal)),
              ),
            ),
            const SizedBox(height: 3),
            Text('${stand.da} / ${stand.von}', style: s.leise.copyWith(fontSize: 14)),
          ],
        ],
      ),
    );
  }
}
