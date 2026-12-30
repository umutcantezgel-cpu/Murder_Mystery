import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../einsatz/bausteine.dart';
import '../einsatz/kopf.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../stil/stil.dart';
import 'buch.dart';
import 'fallblatt.dart';
import 'kanal.dart';
import 'leben.dart';
import 'stadt.dart';

String zeitname(L l, int zeit) => [l.altstadt_tag, l.altstadt_daemmerung, l.altstadt_abend][zeit];

IconData wetterbild(String wetter, String zeit) => switch (wetter) {
  'rain' => Icons.umbrella_rounded,
  'fog' => Icons.foggy,
  'snow' => Icons.ac_unit_rounded,
  _ => zeit == 'abend' ? Icons.nightlight_round : (zeit == 'daemmerung' ? Icons.wb_twilight_rounded : Icons.wb_sunny_rounded),
};

/// Etwa „jetzt unterwegs“, „morgen, Dämmerung“ oder „Mittwoch, Abend“.
String wannText(L l, Stadtleben b, ({int tage, int zeit}) w) {
  if (w.tage == 0 && w.zeit == b.stand.zeit) return l.altstadt_jetzt;
  final zeit = zeitname(l, w.zeit);
  return switch (w.tage) { 0 => l.altstadt_heute(zeit), 1 => l.altstadt_morgen(zeit), _ => l.altstadt_am(b.tagIn(w.tage).name, w.tage, zeit) };
}

/// Wochentag, Licht und Wetter, oben rechts.
class TagSchild extends StatelessWidget {
  const TagSchild(this.leben, {super.key});
  final Stadtleben leben;

  @override
  Widget build(BuildContext context) {
    final b = leben;
    return KopfSchild(icon: wetterbild(b.wetter, b.zeit), farbe: MFarben.von(context).akzentHell, text: '${b.heute.name}, ${zeitname(L.of(context), b.stand.zeit)}');
  }
}

/// Was der Detektiv sich merkt: Gefallen, Leute, das Stadtalbum und die Tasche.
class Notizbuch extends StatefulWidget {
  const Notizbuch({super.key, required this.leben, required this.onZu, this.onHin, this.blatt = 0});
  final Stadtleben leben;
  final VoidCallback onZu;

  /// Schickt den Detektiv zu einer Person, die gerade unterwegs ist.
  final void Function(String wer)? onHin;

  /// Womit es aufgeht (Bildwerkstatt).
  final int blatt;

  /// Das Blatt mit dem kleinen Fall.
  static const fallblatt = 4;

  @override
  State<Notizbuch> createState() => _NotizbuchState();
}

class _NotizbuchState extends State<Notizbuch> {
  late int _blatt = widget.blatt;

  /// Wer und welches Bild auf der rechten Seite groß zu sehen sind.
  Stadtmensch? _wer;
  Motiv? _bild;

  /// Die Geschichte, die gerade ausgeklappt ist.
  String? _liest;

  Stadtleben get b => widget.leben;

  void _schlagAuf(int blatt) {
    if (blatt == _blatt) return;
    blaettern();
    setState(() {
      _blatt = blatt;
      _wer = null;
      _bild = null;
      _liest = null;
    });
  }

  // Alles, was hier entsteht, steht auf Papier: Die Farben richten sich danach.
  @override
  Widget build(BuildContext context) => MFlaeche.papier(
    child: Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _taste,
      child: Builder(builder: _buch),
    ),
  );

  /// 1 bis 5 schlagen ein Register auf, N klappt das Buch zu, wie es aufging.
  KeyEventResult _taste(FocusNode _, KeyEvent e) {
    if (e is! KeyDownEvent) return KeyEventResult.ignored;
    final nr = (e.character?.codeUnitAt(0) ?? 0) - 0x31;
    if (e.logicalKey == LogicalKeyboardKey.keyN) {
      widget.onZu();
    } else if (nr >= 0 && nr <= Notizbuch.fallblatt) {
      _schlagAuf(nr);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  Widget _buch(BuildContext context) {
    final l = L.of(context), zwei = Buch.doppelt(MediaQuery.sizeOf(context));
    // Auf dem Handy nimmt sich, was man antippt, die ganze Seite.
    final gross = !zwei && (_wer != null || _bild != null);
    void zurueck() => setState(() => _wer = _bild = null);
    final (links, rechts) = switch (_blatt) {
      0 => (_gefallen(context), _erledigt(context)),
      1 => (gross ? const SizedBox.shrink() : _leute(context), _werIst(context, zwei)),
      2 => (gross ? const SizedBox.shrink() : _album(context), _foto(context, zwei)),
      3 => (_tasche(context), _garderobe(context)),
      _ => (ListenableBuilder(listenable: b, builder: (_, _) => Fallblatt(leben: b)), ListenableBuilder(listenable: b, builder: (_, _) => Fallblatt(leben: b, rechts: true))),
    };
    return MFokusFang(
      onZurueck: gross ? zurueck : widget.onZu,
      child: Buch(
        register: [
          (icon: Icons.volunteer_activism_rounded, name: l.altstadt_gefallen),
          (icon: Icons.people_alt_rounded, name: l.altstadt_leute),
          (icon: Icons.photo_library_rounded, name: l.altstadt_album),
          (icon: Icons.shopping_bag_rounded, name: l.altstadt_tasche),
          (icon: Icons.manage_search_rounded, name: l.altstadt_fall),
        ],
        offen: _blatt,
        onRegister: _schlagAuf,
        titel: l.altstadt_notizbuch,
        kopf: l.altstadt_tag_nr(b.stand.tag + 1),
        seite: (_blatt, gross ? _wer?.id ?? _bild?.id : null),
        onZu: widget.onZu,
        links: links,
        rechts: gross
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  rechts,
                  const SizedBox(height: MMass.s24),
                  MKnopf(text: l.common_back, art: MKnopfArt.zweit, onPressed: zurueck),
                ],
              )
            : rechts,
      ),
    );
  }

  /// Mit Füller geschrieben, für alles, was der Detektiv sich selbst notiert.
  TextStyle get _hand => MDruckSchrift.hand.copyWith(fontSize: MKlareSchrift.an ? 18 : 23, height: 1.28);

  // --- Gefallen -----------------------------------------------------------------------

  Widget _gefallen(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), t = MSchrift.von(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Buchtitel(l.altstadt_gefallen),
        if (b.offene.isEmpty) ...[Text(l.altstadt_keine_gefallen, style: _hand), const Leerbild(Icons.volunteer_activism_rounded)],
        for (final (i, g) in b.offene.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: MMass.s16),
            child: Zettel(
              key: ValueKey('gefallen-${g.id}'),
              betont: b.verfolgt?.id == g.id,
              onTap: () => setState(() => b.verfolge(g.id)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (b.stadt.leute[g.von] case final m?) ...[Passfoto(m.look, groesse: 62, schief: i.isEven ? -3 : 2.5), const SizedBox(width: MMass.s16)],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(g.titel, style: t.zwischentitel),
                        const SizedBox(height: 2),
                        Text(b.schrittVon(g)!.text, style: _hand),
                        if (b.wannGeht(b.schrittVon(g)!) case final w? when w.tage > 0 || w.zeit != b.stand.zeit) Text(l.altstadt_wieder(wannText(l, b, w)), style: t.leise.copyWith(color: f.akzentHell)),
                      ],
                    ),
                  ),
                  if (b.verfolgt?.id == g.id) Icon(Icons.push_pin_rounded, color: MDruck.rot, semanticLabel: l.altstadt_verfolgt),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _erledigt(BuildContext context) {
    final l = L.of(context), t = MSchrift.von(context);
    final fertig = [for (final g in b.stadt.gefallen) if (b.stand.erledigt.contains(g.id)) g];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Buchtitel(l.altstadt_erledigt(b.stadt.gefallen.length, fertig.length)),
        if (fertig.isEmpty) Text(l.altstadt_buch_nichts_erledigt, style: _hand.copyWith(color: MDruck.tinteBlau.withValues(alpha: 0.7))),
        for (final g in fertig.reversed)
          Padding(
            padding: const EdgeInsets.only(bottom: MMass.s8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(padding: EdgeInsets.only(top: 1, right: MMass.s8), child: Icon(Icons.check_rounded, size: 24, color: MDruck.rot)),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      text: g.titel,
                      children: [TextSpan(text: '  ${b.stadt.leute[g.von]?.name ?? ''}', style: t.leise)],
                    ),
                    style: _hand,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  // --- Leute ---------------------------------------------------------------------------

  Widget _leute(BuildContext context) {
    final l = L.of(context), t = MSchrift.von(context);
    final alle = [for (final m in b.stadt.leute.values) if (m.plaene.isNotEmpty) m];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Buchtitel(l.altstadt_leute, dazu: '${alle.where((m) => b.kennt(m.id)).length}/${alle.length}'),
        Notizraster(
          ab: Buch.doppelt(MediaQuery.sizeOf(context)) ? 128 : 100,
          kinder: [
            for (final (i, m) in alle.indexed)
              () {
                final kennt = b.kennt(m.id);
                return Semantics(
                  button: true,
                  selected: _wer == m,
                  child: InkWell(
                    key: ValueKey('wer-${m.id}'),
                    borderRadius: BorderRadius.circular(MMass.r10),
                    onTap: () => setState(() {
                      _wer = m;
                      _liest = null;
                    }),
                    child: DecoratedBox(
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(MMass.r10), border: Border.all(color: _wer == m ? MDruck.rot : Colors.transparent, width: 2.4)),
                      child: Padding(
                        padding: const EdgeInsets.all(MMass.s4),
                        child: Column(
                          children: [
                            LayoutBuilder(builder: (_, m2) => Passfoto(m.look, groesse: math.min(96.0, m2.maxWidth - 14), kennt: kennt, schief: const [-2.5, 1.5, -1.0, 3.0][i % 4])),
                            const SizedBox(height: 7),
                            Text(kennt ? m.name : '?', maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, semanticsLabel: kennt ? null : l.altstadt_unbekannt, style: _hand.copyWith(fontSize: MKlareSchrift.an ? 15 : 19, height: 1.1)),
                            if (kennt) _herzen(m, 11) else Text(m.beruf, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: t.leise.copyWith(fontSize: 13, height: 1.2)),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }(),
          ],
        ),
      ],
    );
  }

  /// Für jede Geschichte ein Herz, ausgemalt, sobald man sie gehört hat.
  Widget _herzen(Stadtmensch m, double groesse) {
    final gehoert = m.geschichten.where((p) => b.stand.gehoert.contains(p.id)).length, alle = m.geschichten.length;
    return Semantics(
      label: L.of(context).altstadt_geschichten(alle, gehoert),
      child: Wrap(children: [for (var i = 0; i < alle; i++) Icon(i < gehoert ? Icons.favorite_rounded : Icons.favorite_outline_rounded, size: groesse, color: i < gehoert ? MDruck.rot : MDruck.tinteLeise.withValues(alpha: 0.6))]),
    );
  }

  /// Rechts: alles, was man über jemanden weiß. Gehörte Geschichten lassen sich nachlesen.
  Widget _werIst(BuildContext context, bool zwei) {
    final l = L.of(context), t = MSchrift.von(context), m = _wer ?? (zwei ? b.stadt.leute.values.where((m) => m.plaene.isNotEmpty && b.kennt(m.id)).firstOrNull : null);
    if (m == null) return zwei ? _leereSeite(l.altstadt_buch_leute) : const SizedBox.shrink();
    final kennt = b.kennt(m.id), wann = b.naechstesMal(m.id), gehoert = [for (final p in m.geschichten) if (b.stand.gehoert.contains(p.id)) p];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(padding: const EdgeInsets.fromLTRB(6, 8, 0, 6), child: Passfoto(m.look, groesse: zwei ? 188 : 124, kennt: kennt, schief: -2.5)),
            SizedBox(width: zwei ? MMass.s24 : MMass.s16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: MMass.s12),
                  Text(kennt ? m.name : l.altstadt_unbekannt, style: MDruckSchrift.hand.copyWith(fontSize: MKlareSchrift.an ? 24 : (zwei ? 36 : 29), height: 1.05)),
                  const SizedBox(height: MMass.s4),
                  Text(m.beruf, style: t.text.copyWith(fontSize: 17, height: 1.35)),
                  if (kennt) ...[const SizedBox(height: MMass.s8), _herzen(m, 19)],
                  if (wann != null) ...[
                    const SizedBox(height: MMass.s8),
                    Row(
                      children: [
                        const Icon(Icons.schedule_rounded, size: 18, color: MDruck.tinteLeise),
                        const SizedBox(width: 6),
                        Expanded(child: Text(wannText(l, b, wann), style: t.leise)),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        if (kennt && wann != null && wann.tage == 0 && wann.zeit == b.stand.zeit)
          if (widget.onHin case final hin?) ...[
            const SizedBox(height: MMass.s16),
            MKnopf(key: const ValueKey('hingehen'), text: l.altstadt_hingehen, icon: Icons.directions_walk_rounded, art: MKnopfArt.zweit, onPressed: () => hin(m.id)),
          ],
        if (kennt && gehoert.isEmpty) ...[
          const SizedBox(height: MMass.s24),
          Text(l.altstadt_buch_noch_nichts, style: _hand.copyWith(color: MDruck.tinteBlau.withValues(alpha: 0.7))),
        ],
        if (gehoert.isNotEmpty) ...[
          const SizedBox(height: MMass.s20),
          Buchtitel(l.altstadt_buch_gehoert),
          for (final p in gehoert) Padding(padding: const EdgeInsets.only(bottom: MMass.s12), child: _geschichte(context, p, m)),
        ],
      ],
    );
  }

  Widget _geschichte(BuildContext context, Plausch p, Stadtmensch m) {
    final l = L.of(context), t = MSchrift.von(context), auf = _liest == p.id;
    return Semantics(
      expanded: auf,
      child: Zettel(
        key: ValueKey('geschichte-${p.id}'),
        rand: const EdgeInsets.symmetric(horizontal: MMass.s16, vertical: MMass.s12),
        onTap: () => setState(() => _liest = auf ? null : p.id),
        child: AnimatedSize(
          duration: MBewegung.schnell(context),
          alignment: Alignment.topCenter,
          child: auf
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final z in p.zeilen)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text.rich(
                          TextSpan(
                            children: [
                              if (z.wer.isNotEmpty) TextSpan(text: '${z.wer == 'ich' ? l.beschattung_du : b.stadt.leute[z.wer]?.name ?? m.name}: ', style: t.text.copyWith(fontSize: 17, fontWeight: FontWeight.w700, color: z.wer == 'ich' ? MDruck.tinteBlau : null)),
                              TextSpan(text: z.text),
                            ],
                          ),
                          style: t.text.copyWith(fontSize: 17, height: 1.4, fontStyle: z.wer.isEmpty ? MKlareSchrift.kursive : null),
                        ),
                      ),
                  ],
                )
              : Row(
                  children: [
                    Expanded(
                      child: Text((p.zeilen.where((z) => z.wer == m.id).firstOrNull ?? p.zeilen.first).text, maxLines: 1, overflow: TextOverflow.ellipsis, style: _hand),
                    ),
                    const Icon(Icons.expand_more_rounded, color: MDruck.tinteLeise),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _leereSeite(String satz) => Padding(
    padding: const EdgeInsets.fromLTRB(MMass.s16, 48, MMass.s16, 0),
    child: Column(
      children: [
        Leerbild(_blatt == 1 ? Icons.people_alt_outlined : Icons.photo_camera_outlined),
        const SizedBox(height: MMass.s20),
        Text(satz, textAlign: TextAlign.center, style: _hand.copyWith(color: MDruck.tinteBlau.withValues(alpha: 0.7))),
      ],
    ),
  );

  // --- Album ---------------------------------------------------------------------------

  Widget _album(BuildContext context) {
    final l = L.of(context), t = MSchrift.von(context), meta = context.watch<MetaStore>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Buchtitel(l.altstadt_album, dazu: l.altstadt_album_stand(b.stadt.motive.length, b.stand.motive.length)),
        for (final (i, MapEntry(key: gruppe, value: name)) in b.stadt.gruppen.entries.indexed) ...[
          if (i > 0) const SizedBox(height: MMass.s20),
          Text(name, style: t.zwischentitel),
          const SizedBox(height: MMass.s8),
          Notizraster(
            ab: 138,
            kinder: [
              for (final m in b.stadt.motive)
                if (m.gruppe == gruppe)
                  Semantics(
                    button: true,
                    selected: _bild == m,
                    label: b.stand.motive.contains(m.id) ? m.name : m.hinweis,
                    excludeSemantics: true,
                    child: InkWell(
                      key: ValueKey('motiv-${m.id}'),
                      onTap: () => setState(() => _bild = m),
                      child: b.stand.motive.contains(m.id)
                          ? _Stadtbild(meta.altstadtbildVon(m.id), unten: m.name)
                          : CustomPaint(
                              painter: _Fotoecken(gewaehlt: _bild == m),
                              child: AspectRatio(
                                aspectRatio: 1.06,
                                child: Padding(
                                  padding: const EdgeInsets.all(MMass.s12),
                                  child: Center(child: Text(m.hinweis, textAlign: TextAlign.center, style: _hand.copyWith(fontSize: MKlareSchrift.an ? 14 : 18, height: 1.15, color: MDruck.tinteBlau.withValues(alpha: 0.7)), maxLines: 5, overflow: TextOverflow.ellipsis)),
                                ),
                              ),
                            ),
                    ),
                  ),
            ],
          ),
        ],
      ],
    );
  }

  /// Rechts: das Bild groß, mit dem, was man sich dazu notiert hat.
  Widget _foto(BuildContext context, bool zwei) {
    final l = L.of(context), m = _bild ?? (zwei && b.stand.motive.isNotEmpty ? b.stadt.motive.where((m) => b.stand.motive.contains(m.id)).lastOrNull : null);
    if (m == null) return zwei ? _leereSeite(l.altstadt_buch_fotos) : const SizedBox.shrink();
    final da = b.stand.motive.contains(m.id);
    return Column(
      children: [
        const SizedBox(height: MMass.s12),
        if (da)
          Transform.rotate(angle: -0.02, child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: _Stadtbild(context.watch<MetaStore>().altstadtbildVon(m.id), rand: 14)))
        else
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: const CustomPaint(
              painter: _Fotoecken(gewaehlt: false),
              child: AspectRatio(aspectRatio: 4 / 3, child: Icon(Icons.photo_camera_rounded, size: 64, color: Color(0x40233F7A))),
            ),
          ),
        const SizedBox(height: MMass.s24),
        Text(da ? m.name : m.hinweis, style: MDruckSchrift.hand.copyWith(fontSize: MKlareSchrift.an ? 24 : 32, height: 1.1), textAlign: TextAlign.center),
        if (da) ...[
          const SizedBox(height: MMass.s8),
          Text(m.text, style: MSchrift.von(context).text.copyWith(fontSize: 18, height: 1.45), textAlign: TextAlign.center),
        ],
      ],
    );
  }

  // --- Tasche ----------------------------------------------------------------------------

  Widget _tasche(BuildContext context) {
    final l = L.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Buchtitel(l.altstadt_tasche),
        if (b.stand.tasche.isEmpty) ...[Text(l.altstadt_tasche_leer, style: _hand), const Leerbild(Icons.shopping_bag_outlined)],
        Notizraster(
          ab: 250,
          gleichHoch: true,
          kinder: [
            for (final id in b.stand.tasche)
              if (b.fundsache(id) case final f?) _Sache(was: f.was, farbe: f.farbe, name: f.name, text: f.text) else if (b.stadt.sachen[id] case final s?) _Sache(was: s.was, farbe: s.farbe, name: s.name, text: ''),
          ],
        ),
        const SizedBox(height: MMass.s16),
        Text(l.altstadt_zurueckgebracht(b.stadt.fundsachen.length, b.stand.zurueck.where(b.stadt.fundsachen.containsKey).length), style: _hand),
        if (b.stand.kanal.gefunden.isNotEmpty) ...[const SizedBox(height: MMass.s20), Kanalsammlung(leben: b)],
      ],
    );
  }

  Widget _garderobe(BuildContext context) {
    final l = L.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Buchtitel(l.altstadt_garderobe),
        if (b.stand.kleider.isEmpty) ...[Text(l.altstadt_garderobe_leer, style: _hand), const Leerbild(Icons.checkroom_rounded)] else ListenableBuilder(listenable: b, builder: (_, _) => Garderobe(leben: b)),
      ],
    );
  }
}

/// Vier Fotoecken auf dem Papier: Hier fehlt noch ein Bild.
class _Fotoecken extends CustomPainter {
  const _Fotoecken({required this.gewaehlt});
  final bool gewaehlt;

  @override
  void paint(Canvas canvas, Size s) {
    canvas.drawRect(
      Offset.zero & s,
      Paint()..color = const Color(0x14513A22),
    );
    final ecke = Paint()..color = gewaehlt ? MDruck.rot : const Color(0xFF8A7558), g = math.min(20.0, s.width * 0.13);
    for (final (x, y) in const [(0, 0), (1, 0), (0, 1), (1, 1)]) {
      final o = Offset(x * s.width, y * s.height), dx = x == 0 ? g : -g, dy = y == 0 ? g : -g;
      canvas.drawPath(Path()..moveTo(o.dx, o.dy)..lineTo(o.dx + dx, o.dy)..lineTo(o.dx, o.dy + dy)..close(), ecke);
    }
  }

  @override
  bool shouldRepaint(_Fotoecken alt) => alt.gewaehlt != gewaehlt;
}

/// Gleich breite Spalten, jede mindestens [ab] breit.
class Notizraster extends StatelessWidget {
  const Notizraster({super.key, required this.ab, required this.kinder, this.gleichHoch = false});
  final double ab;
  final List<Widget> kinder;

  /// Karten einer Zeile bekommen dieselbe Höhe.
  final bool gleichHoch;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, m) {
      final spalten = (m.maxWidth / ab).floor().clamp(ab < 200 ? 2 : 1, 6), breite = (m.maxWidth - MMass.s12 * (spalten - 1)) / spalten;
      if (gleichHoch) {
        return Column(
          spacing: MMass.s12,
          children: [
            for (var i = 0; i < kinder.length; i += spalten)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: MMass.s12,
                  children: [for (final k in kinder.skip(i).take(spalten)) SizedBox(width: breite, child: k)],
                ),
              ),
          ],
        );
      }
      return Wrap(spacing: MMass.s12, runSpacing: MMass.s12, children: [for (final k in kinder) SizedBox(width: breite, child: k)]);
    },
  );
}

class _Stadtbild extends StatefulWidget {
  const _Stadtbild(this.daten, {this.unten, this.rand = 7});
  final String? daten, unten;
  final double rand;

  @override
  State<_Stadtbild> createState() => _StadtbildState();
}

class _StadtbildState extends State<_Stadtbild> {
  late final Uint8List? _bytes = widget.daten == null ? null : base64Decode(widget.daten!);

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.fromLTRB(widget.rand, widget.rand, widget.rand, widget.rand),
    decoration: const BoxDecoration(color: Color(0xFFF4EFE4), boxShadow: [BoxShadow(color: Color(0x80000000), blurRadius: 8, offset: Offset(0, 3))]),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: AspectRatio(
            aspectRatio: 4 / 3,
            child: _bytes == null
                ? const ColoredBox(color: Color(0xFF3A4046), child: Icon(Icons.photo_rounded, color: Color(0xFF8A9096)))
                : Image.memory(_bytes, fit: BoxFit.cover, gaplessPlayback: true, isAntiAlias: true, filterQuality: FilterQuality.medium, errorBuilder: (_, _, _) => const ColoredBox(color: Color(0xFF3A4046))),
          ),
        ),
        if (widget.unten case final u?)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(u, maxLines: 1, overflow: TextOverflow.ellipsis, style: MSchrift.von(context).text.copyWith(fontSize: 14, color: const Color(0xFF2A2420), height: 1.2)),
          ),
      ],
    ),
  );
}

class _Sache extends StatelessWidget {
  const _Sache({required this.was, required this.farbe, required this.name, required this.text});
  final String was, name, text;
  final String? farbe;

  @override
  Widget build(BuildContext context) {
    final t = MSchrift.von(context);
    return Zettel(
      child: Row(
        children: [
          ImLicht(was, farbe: farbe, hoehe: 70),
          const SizedBox(width: MMass.s12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: t.zwischentitel),
                if (text.isNotEmpty) Text(text, style: t.text.copyWith(fontSize: 16, height: 1.35)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Was man anziehen kann. Mäntel und Hüte bekommt man für Gefallen geschenkt.
class Garderobe extends StatefulWidget {
  const Garderobe({super.key, required this.leben});
  final Stadtleben leben;

  @override
  State<Garderobe> createState() => _GarderobeState();
}

class _GarderobeState extends State<Garderobe> {
  @override
  Widget build(BuildContext context) {
    final l = L.of(context), t = MSchrift.von(context), b = widget.leben;
    return Column(
      children: [
        for (final k in [null, for (final k in b.stadt.kleider.values) if (b.stand.kleider.contains(k.id)) k])
          Padding(
            padding: const EdgeInsets.only(bottom: MMass.s8),
            child: Zettel(
              key: ValueKey('kleid-${k?.id}'),
              betont: b.stand.kleid == k?.id,
              rand: const EdgeInsets.all(MMass.s8),
              onTap: () => setState(() => b.zieheAn(k?.id)),
              child: Row(
                children: [
                  if (k == null) const SizedBox.square(dimension: 64, child: Icon(Icons.person_rounded, size: 38, color: MDruck.tinteLeise)) else Passfoto(k.look, groesse: 58),
                  const SizedBox(width: MMass.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(k?.name ?? l.altstadt_eigener_mantel, style: t.text.copyWith(fontWeight: FontWeight.w700)),
                        if (k != null) Text(k.text, style: t.leise),
                      ],
                    ),
                  ),
                  if (b.stand.kleid == k?.id) const Icon(Icons.check_rounded, color: MDruck.rot, size: 28),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Alles, was der Magnet je heraufgeholt hat, in Kästchen; was noch unten liegt, bleibt leer.
class Kanalsammlung extends StatefulWidget {
  const Kanalsammlung({super.key, required this.leben});
  final Stadtleben leben;

  @override
  State<Kanalsammlung> createState() => _KanalsammlungState();
}

class _KanalsammlungState extends State<Kanalsammlung> {
  Kanalfund? _wahl;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), t = MSchrift.von(context), b = widget.leben, k = b.kanal!, da = b.stand.kanal.gefunden;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Buchtitel(l.kanal_sammlung),
        Text(l.kanal_tipp, style: t.leise),
        const SizedBox(height: MMass.s12),
        for (final s in k.sammlungen) ...[
          Text('${s.name}, ${s.funde.where((x) => da.contains(x.id)).length}/${s.funde.length}', style: t.text.copyWith(fontSize: 17, color: f.akzentHell)),
          const SizedBox(height: MMass.s8),
          Wrap(
            spacing: MMass.s8,
            runSpacing: MMass.s8,
            children: [
              for (final x in s.funde)
                Semantics(
                  button: true,
                  selected: _wahl == x,
                  label: da.contains(x.id) ? x.name : l.kanal_noch_unten,
                  child: Material(
                    color: _wahl == x ? f.akzent.withValues(alpha: 0.3) : f.flaeche,
                    borderRadius: BorderRadius.circular(MMass.r10),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      key: ValueKey('kanal-${x.id}'),
                      onTap: () => setState(() => _wahl = _wahl == x ? null : x),
                      child: SizedBox.square(
                        dimension: 62,
                        child: Center(
                          child: ExcludeSemantics(child: da.contains(x.id) ? ImLicht(x.was, farbe: x.sache?.farbe, hoehe: 50) : Icon(Icons.water_rounded, size: 22, color: f.papierLeise.withValues(alpha: 0.4))),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (_wahl case final x? when s.funde.contains(x))
            Padding(
              padding: const EdgeInsets.only(top: MMass.s8),
              child: Text(
                !da.contains(x.id)
                    ? l.kanal_noch_unten
                    : '${x.name}. ${x.text}${b.stand.zurueck.contains(x.id) ? '\n${l.kanal_zurueckgegeben(b.stadt.leute[x.sache!.besitzer]!.name)}' : ''}',
                style: t.text.copyWith(fontSize: 17, height: 1.4),
              ),
            ),
          const SizedBox(height: MMass.s16),
        ],
      ],
    );
  }
}

/// Ein Brief auf dem Papier des Angelvereins.
class Vereinspost extends StatelessWidget {
  const Vereinspost({super.key, required this.titel, required this.text});
  final String titel, text;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: -0.012,
    child: Container(
      padding: const EdgeInsets.all(MMass.s16),
      decoration: const BoxDecoration(color: Color(0xFFF1EAD8), boxShadow: [BoxShadow(color: Color(0x80000000), blurRadius: 10, offset: Offset(0, 4))]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.phishing_rounded, size: 20, color: Color(0xFF3B5A62)),
              const SizedBox(width: MMass.s8),
              Expanded(child: Text(titel, style: MSchrift.von(context).zwischentitel.copyWith(color: const Color(0xFF3B5A62)))),
            ],
          ),
          const SizedBox(height: MMass.s8),
          Text(text, style: MRohSchrift.erzaehler.copyWith(fontSize: 18, height: 1.4, color: const Color(0xFF2A2420))),
        ],
      ),
    ),
  );
}
