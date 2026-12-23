import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../einsatz/bausteine.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/widgets/portrait.dart';
import 'faelle.dart';
import 'leben.dart';
import 'notizbuch.dart';

/// Der kleine Fall im Notizbuch: Hinweise, Verdächtige zum Streichen, die Bilanz.
class Fallblatt extends StatelessWidget {
  const Fallblatt({super.key, required this.leben});
  final Stadtleben leben;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), t = MSchrift.von(context), b = leben.faelle;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (b.fall case final f?)
          ..._offen(context, f)
        else
          Text(leben.stand.erledigt.length < Fallbuch.abGefallen ? l.altstadt_fall_erst : (b.wartetJemand ? l.altstadt_fall_wartet : l.altstadt_fall_keiner), style: t.text.copyWith(fontSize: 18, height: 1.45)),
        const SizedBox(height: MMass.s24),
        ..._bilanz(context),
      ],
    );
  }

  List<Widget> _offen(BuildContext context, KleinerFall fall) {
    final l = L.of(context), f = MFarben.von(context), t = MSchrift.von(context), b = leben.faelle;
    return [
      Text(b.vorfall.titel, style: t.titel.copyWith(color: f.akzentHell)),
      Row(
        children: [
          Flexible(child: Text(leben.stadt.leute[fall.klient]!.name, style: t.leise)),
          const SizedBox(width: MMass.s12),
          Fallsterne(fall.sterne),
        ],
      ),
      const SizedBox(height: MMass.s16),
      Text(l.altstadt_fall_hinweise(fall.gehoert.length, fall.hinweise.length), style: t.zwischentitel),
      if (fall.einerIrrt) ...[
        const SizedBox(height: MMass.s4),
        Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: f.akzentHell, size: 20),
            const SizedBox(width: MMass.s8),
            Expanded(child: Text(l.altstadt_fall_irrt, style: t.text.copyWith(fontSize: 17, color: f.akzentHell))),
          ],
        ),
      ],
      const SizedBox(height: MMass.s8),
      Notizraster(ab: 330, gleichHoch: true, kinder: [for (final (i, h) in fall.hinweise.indexed) _Hinweiskarte(leben, h, bekannt: fall.gehoert.contains(i))]),
      const SizedBox(height: MMass.s20),
      Text(l.altstadt_fall_verdaechtige, style: t.zwischentitel),
      Text(l.altstadt_fall_streichen, style: t.leise),
      const SizedBox(height: MMass.s8),
      Notizraster(ab: 330, gleichHoch: true, kinder: [for (final w in fall.verdaechtige) _Verdaechtig(leben, w)]),
      const SizedBox(height: MMass.s16),
      if (b.kannHelfen) MKnopf(key: const ValueKey('fall-hilfe'), text: l.altstadt_fall_hilfe, icon: Icons.support_agent_rounded, art: MKnopfArt.zweit, ganzeWorte: true, onPressed: b.hilf),
    ];
  }

  List<Widget> _bilanz(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), t = MSchrift.von(context), b = leben.faelle;
    final (:name, :naechster, kleid: _) = b.texte.ruf(b.geloest);
    return [
      Text(l.altstadt_fall_ruf, style: t.zwischentitel),
      const SizedBox(height: MMass.s8),
      Row(
        children: [
          Icon(Icons.military_tech_rounded, color: f.akzentHell, size: 34),
          const SizedBox(width: MMass.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: t.text.copyWith(fontSize: 19, fontWeight: FontWeight.w700)),
                Text(l.altstadt_fall_stand(b.geloest, b.sterne), style: t.leise),
                if (naechster != null) Text(l.altstadt_fall_naechster(naechster), style: t.leise),
              ],
            ),
          ),
        ],
      ),
      if (b.geloest > 0) ...[
        const SizedBox(height: MMass.s20),
        Text(l.altstadt_fall_akten, style: t.zwischentitel),
        const SizedBox(height: MMass.s8),
        // Die jüngsten zuerst; ältere stehen nur noch in der Bilanz.
        for (final g in leben.stand.geloest.reversed.take(30))
          if (leben.stadt.vorfaelle[g.vorfall] case final v?)
            Padding(
              padding: const EdgeInsets.only(bottom: MMass.s8),
              child: Row(
                children: [
                  if (leben.stadt.leute[g.taeter] case final m?) ExcludeSemantics(child: Portrait(look: m.look, size: 40, circle: true)),
                  const SizedBox(width: MMass.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(v.titel, style: t.text.copyWith(fontSize: 17)),
                        Text(leben.stadt.leute[g.taeter]?.name ?? '', style: t.leise),
                      ],
                    ),
                  ),
                  Fallsterne(g.sterne),
                ],
              ),
            ),
      ],
    ];
  }
}

/// Bis zu drei Sterne für einen kleinen Fall.
class Fallsterne extends StatelessWidget {
  const Fallsterne(this.sterne, {super.key});
  final int sterne;

  @override
  Widget build(BuildContext context) => Semantics(
    label: L.of(context).altstadt_fall_sterne(sterne),
    child: ExcludeSemantics(child: Sternreihe([for (var i = 0; i < 3; i++) i < sterne], breite: 20)),
  );
}

/// Ein Hinweis: was man weiß, oder wo man ihn bekommt.
class _Hinweiskarte extends StatelessWidget {
  const _Hinweiskarte(this.leben, this.h, {required this.bekannt});
  final Stadtleben leben;
  final Hinweis h;
  final bool bekannt;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), t = MSchrift.von(context), b = leben.faelle;
    final wer = h.von == null ? null : leben.stadt.leute[h.von!]!;
    final bild = switch (h.quelle) {
      Quelle.schatten when bekannt => Schattenriss(h.wert, groesse: 76, leben: leben),
      Quelle.spur when bekannt => ImLicht(b.texte.spur(h.wert)['was'] as String, farbe: b.texte.spur(h.wert)['farbe'] as String?, hoehe: 66),
      _ when wer != null => ExcludeSemantics(child: Portrait(look: wer.look, size: 60, circle: true)),
      _ => Icon(Icons.search_rounded, size: 40, color: f.akzentHell),
    };
    final String kopf, unten;
    if (bekannt) {
      kopf = h.quelle == Quelle.schatten ? l.altstadt_fall_schatten_kurz : b.notiz(h);
      unten = wer == null ? l.altstadt_fall_vor_ort : l.altstadt_fall_von(wer.name);
    } else {
      kopf = wer == null ? l.altstadt_fall_suche(b.vorfall.ortsname) : l.altstadt_fall_frag(Fallbuch.gebeugt(wer.name));
      final wann = wer == null ? null : leben.naechstesMal(wer.id);
      unten = wann == null ? '' : wannText(l, leben, wann);
    }
    return DecoratedBox(
      decoration: BoxDecoration(color: bekannt ? f.flaecheHoch : f.flaeche, borderRadius: BorderRadius.circular(MMass.r20), border: Border.all(color: bekannt ? f.akzent : f.linie)),
      child: Padding(
        padding: const EdgeInsets.all(MMass.s12),
        child: Row(
          children: [
            SizedBox(width: 76, child: Center(child: bild)),
            const SizedBox(width: MMass.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(kopf, style: t.text.copyWith(fontSize: 18, height: 1.3, fontWeight: bekannt ? FontWeight.w700 : FontWeight.w400)),
                  if (unten.isNotEmpty) Text(unten, style: t.leise),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Eine verdächtige Person; Antippen streicht sie und holt sie wieder zurück.
class _Verdaechtig extends StatelessWidget {
  const _Verdaechtig(this.leben, this.wer);
  final Stadtleben leben;
  final String wer;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), t = MSchrift.von(context), b = leben.faelle, fall = b.fall!;
    final m = leben.stadt.leute[wer]!, weg = fall.gestrichen.contains(wer), alibi = b.alibiKurz(wer), wann = leben.naechstesMal(wer);
    return Semantics(
      button: true,
      selected: weg,
      label: weg ? l.altstadt_fall_gestrichen(m.name) : null,
      child: Material(
        color: f.flaeche,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(MMass.r20), side: BorderSide(color: weg ? f.linie : f.linieStark)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: ValueKey('verdacht-$wer'),
          onTap: () => b.streiche(wer),
          child: Padding(
            padding: const EdgeInsets.all(MMass.s12),
            child: Row(
              children: [
                // Groß genug, um Hut, Brille und Schal zu erkennen.
                SizedBox.square(
                  dimension: 104,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Opacity(
                        opacity: weg ? 0.3 : 1,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(MMass.r10),
                          child: ColoredBox(color: f.flaecheHoch, child: ExcludeSemantics(child: Portrait(look: m.look, size: 104, background: false))),
                        ),
                      ),
                      if (weg) CustomPaint(painter: _Strich(f.akzent)),
                    ],
                  ),
                ),
                const SizedBox(width: MMass.s12),
                Expanded(
                  child: Opacity(
                    opacity: weg ? 0.6 : 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(m.name, style: t.zwischentitel.copyWith(color: weg ? f.papierLeise : f.akzentHell, decoration: weg ? TextDecoration.lineThrough : null)),
                        Text(m.beruf, style: t.text.copyWith(fontSize: 16, height: 1.3)),
                        const SizedBox(height: MMass.s4),
                        Text(alibi == null ? l.altstadt_fall_alibi_offen : l.altstadt_fall_alibi(alibi), style: t.leise.copyWith(color: alibi == null ? null : f.akzentHell)),
                        if (wann != null) Text(wannText(l, leben, wann), style: t.leise),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Mit dem Rotstift durchgestrichen.
class _Strich extends CustomPainter {
  const _Strich(this.farbe);
  final Color farbe;

  @override
  void paint(Canvas canvas, Size s) {
    final stift = Paint()
      ..color = farbe
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;
    final w = s.width, h = s.height;
    canvas
      ..drawPath(Path()..moveTo(w * 0.16, h * 0.2)..quadraticBezierTo(w * 0.52, h * 0.44, w * 0.86, h * 0.84), stift)
      ..drawPath(Path()..moveTo(w * 0.84, h * 0.16)..quadraticBezierTo(w * 0.5, h * 0.56, w * 0.14, h * 0.8), stift);
  }

  @override
  bool shouldRepaint(_Strich alt) => alt.farbe != farbe;
}

/// Ein Umriss hinter einem hellen Vorhang: Mehr als den Kopf erkennt man nicht.
class Schattenriss extends StatelessWidget {
  const Schattenriss(this.kopf, {super.key, required this.groesse, required this.leben});

  /// `hut`, `muetze`, `baske`, `tuch` oder `barhaupt`.
  final String kopf;
  final double groesse;
  final Stadtleben leben;

  static const huete = {'hut': 'fedora', 'muetze': 'cap', 'baske': 'beret', 'tuch': 'kopftuch', 'barhaupt': 'none'};

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: L.of(context).altstadt_fall_schatten(leben.faelle.texte.notiz(kopf)),
    excludeSemantics: true,
    child: SizedBox.square(
      dimension: groesse,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(MMass.r10),
        child: CustomPaint(
          painter: const _Vorhang(),
          child: Transform.translate(
            offset: Offset(0, groesse * 0.04),
            child: ColorFiltered(
              colorFilter: const ColorFilter.mode(Color(0xD91B130C), BlendMode.srcIn),
              child: Portrait(look: LookDef.fromJson({'coat': '#222222', 'skin': '#222222', 'hair': '#222222', 'hat': huete[kopf], 'build': 'normal', 'outfit': 'suit', 'gender': 'm', 'headColor': '#222222'}), size: groesse, background: false),
            ),
          ),
        ),
      ),
    ),
  );
}

class _Vorhang extends CustomPainter {
  const _Vorhang();

  @override
  void paint(Canvas canvas, Size s) {
    final flaeche = Offset.zero & s;
    canvas.drawRect(flaeche, Paint()..shader = const RadialGradient(radius: 0.8, colors: [Color(0xFFFFE9B8), Color(0xFFE0A95A), Color(0xFF9A6630)]).createShader(flaeche));
    final falten = Paint()..color = const Color(0x1F5A3410);
    for (var i = 0; i < 7; i++) {
      final x = s.width * (i + 0.35) / 7;
      canvas.drawRect(Rect.fromLTWH(x, 0, s.width * 0.05, s.height), falten);
    }
  }

  @override
  bool shouldRepaint(_Vorhang alt) => false;
}
