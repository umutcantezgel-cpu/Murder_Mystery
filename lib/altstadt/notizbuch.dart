import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../einsatz/bausteine.dart';
import '../einsatz/kopf.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../stil/stil.dart';
import '../ui/widgets/portrait.dart';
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
  const Notizbuch({super.key, required this.leben, required this.onZu, this.blatt = 0});
  final Stadtleben leben;
  final VoidCallback onZu;

  /// Womit es aufgeht (Bildwerkstatt).
  final int blatt;

  /// Das Blatt mit dem kleinen Fall.
  static const fallblatt = 4;

  @override
  State<Notizbuch> createState() => _NotizbuchState();
}

class _NotizbuchState extends State<Notizbuch> {
  late int _blatt = widget.blatt;
  Motiv? _gross;

  Stadtleben get b => widget.leben;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), t = MSchrift.von(context);
    final blaetter = [
      (Icons.volunteer_activism_rounded, l.altstadt_gefallen),
      (Icons.people_alt_rounded, l.altstadt_leute),
      (Icons.photo_library_rounded, l.altstadt_album),
      (Icons.shopping_bag_rounded, l.altstadt_tasche),
      (Icons.manage_search_rounded, l.altstadt_fall),
    ];
    return MFokusFang(
      onZurueck: _gross == null ? widget.onZu : () => setState(() => _gross = null),
      child: ColoredBox(
        color: f.grund,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(MMass.s16, MMass.s8, MMass.s8, 0),
                child: Row(
                  children: [
                    Expanded(child: Text(l.altstadt_notizbuch, style: t.titel, maxLines: 1, overflow: TextOverflow.ellipsis)),
                    Text(l.altstadt_tag_nr(b.stand.tag + 1), style: t.leise),
                    const SizedBox(width: MMass.s8),
                    IconButton(key: const ValueKey('notizbuch-zu'), icon: const Icon(Icons.close_rounded), tooltip: l.common_close, onPressed: widget.onZu),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(MMass.s8),
                child: Row(
                  children: [
                    for (final (i, (icon, name)) in blaetter.indexed)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: _Reiter(key: ValueKey('blatt-$i'), icon: icon, name: name, an: _blatt == i, onTap: () => setState(() {
                            _blatt = i;
                            _gross = null;
                          })),
                        ),
                      ),
                  ],
                ),
              ),
              Divider(height: 1, color: f.linie),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, m) => SingleChildScrollView(
                    key: ValueKey((_blatt, _gross?.id)),
                    padding: EdgeInsets.symmetric(horizontal: m.maxWidth > 1100 ? (m.maxWidth - 1060) / 2 : MMass.s16, vertical: MMass.s16),
                    child: switch (_blatt) { 0 => _gefallen(context), 1 => _leute(context), 2 => _album(context), 3 => _tasche(context), _ => ListenableBuilder(listenable: b, builder: (_, _) => Fallblatt(leben: b)) },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Gefallen -----------------------------------------------------------------------

  Widget _gefallen(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), t = MSchrift.von(context);
    final fertig = [for (final g in b.stadt.gefallen) if (b.stand.erledigt.contains(g.id)) g];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (b.offene.isEmpty) Text(l.altstadt_keine_gefallen, style: t.text.copyWith(fontSize: 18, height: 1.45)),
        for (final g in b.offene)
          Padding(
            padding: const EdgeInsets.only(bottom: MMass.s12),
            child: Material(
              color: f.flaeche,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(MMass.r20), side: BorderSide(color: b.verfolgt?.id == g.id ? f.akzent : f.linie, width: b.verfolgt?.id == g.id ? 2 : 1)),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                key: ValueKey('gefallen-${g.id}'),
                onTap: () => setState(() => b.verfolge(g.id)),
                child: Padding(
                  padding: const EdgeInsets.all(MMass.s12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (b.stadt.leute[g.von] case final m?) ...[ExcludeSemantics(child: Portrait(look: m.look, size: 64, circle: true)), const SizedBox(width: MMass.s12)],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(g.titel, style: t.zwischentitel.copyWith(color: f.akzentHell)),
                            Text(b.schrittVon(g)!.text, style: t.text.copyWith(fontSize: 17, height: 1.4)),
                            if (b.wannGeht(b.schrittVon(g)!) case final w? when w.tage > 0 || w.zeit != b.stand.zeit)
                              Text(l.altstadt_wieder(wannText(l, b, w)), style: t.leise.copyWith(color: f.akzentHell)),
                          ],
                        ),
                      ),
                      if (b.verfolgt?.id == g.id) Icon(Icons.push_pin_rounded, color: f.akzentHell, semanticLabel: l.altstadt_verfolgt),
                    ],
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(height: MMass.s12),
        Text(l.altstadt_erledigt(b.stadt.gefallen.length, fertig.length), style: t.zwischentitel),
        const SizedBox(height: MMass.s8),
        for (final g in fertig.reversed)
          Padding(
            padding: const EdgeInsets.only(bottom: MMass.s8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(padding: const EdgeInsets.only(top: 3, right: MMass.s8), child: Icon(Icons.check_rounded, size: 20, color: f.akzentHell)),
                Expanded(child: Text('${b.stadt.leute[g.von]?.name ?? ''}: ${g.titel}', style: t.text.copyWith(fontSize: 17))),
              ],
            ),
          ),
      ],
    );
  }

  // --- Leute ---------------------------------------------------------------------------

  Widget _leute(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), t = MSchrift.von(context);
    return Notizraster(
      ab: 330,
      kinder: [
        for (final m in b.stadt.leute.values)
          if (m.plaene.isNotEmpty)
            () {
              final kennt = b.kennt(m.id), gehoert = m.geschichten.where((p) => b.stand.gehoert.contains(p.id)).length, alle = m.geschichten.length;
              final wann = b.naechstesMal(m.id);
              return DecoratedBox(
                decoration: BoxDecoration(color: f.flaeche, borderRadius: BorderRadius.circular(MMass.r20), border: Border.all(color: gehoert == alle && kennt ? f.akzent : f.linie)),
                child: Padding(
                  padding: const EdgeInsets.all(MMass.s12),
                  child: Row(
                    children: [
                      ExcludeSemantics(
                        child: kennt
                            ? Portrait(look: m.look, size: 76, circle: true)
                            : ColorFiltered(colorFilter: ColorFilter.mode(f.linieStark, BlendMode.srcIn), child: Portrait(look: m.look, size: 76, circle: true, background: false)),
                      ),
                      const SizedBox(width: MMass.s12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(kennt ? m.name : l.altstadt_unbekannt, style: t.zwischentitel.copyWith(color: kennt ? f.akzentHell : f.papierLeise)),
                            Text(m.beruf, style: t.leise),
                            if (kennt) ...[
                              const SizedBox(height: MMass.s4),
                              Semantics(
                                label: l.altstadt_geschichten(alle, gehoert),
                                child: Wrap(children: [for (var i = 0; i < alle; i++) Icon(i < gehoert ? Icons.favorite_rounded : Icons.favorite_outline_rounded, size: 15, color: i < gehoert ? f.akzentHell : f.linieStark)]),
                              ),
                              if (wann != null) Text(wannText(l, b, wann), style: t.leise),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }(),
      ],
    );
  }

  // --- Album ---------------------------------------------------------------------------

  Widget _album(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), t = MSchrift.von(context), meta = context.watch<MetaStore>();
    if (_gross case final m?) {
      return Column(
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 640, maxHeight: MediaQuery.sizeOf(context).height * 0.55),
            child: _Stadtbild(meta.altstadtbildVon(m.id), rand: 14),
          ),
          const SizedBox(height: MMass.s16),
          Text(m.name, style: t.titel, textAlign: TextAlign.center),
          const SizedBox(height: MMass.s4),
          ConstrainedBox(constraints: const BoxConstraints(maxWidth: 640), child: Text(m.text, style: t.text.copyWith(fontSize: 18, height: 1.45), textAlign: TextAlign.center)),
          const SizedBox(height: MMass.s16),
          MKnopf(text: l.common_back, art: MKnopfArt.zweit, onPressed: () => setState(() => _gross = null)),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.altstadt_album_stand(b.stadt.motive.length, b.stand.motive.length), style: t.text.copyWith(fontSize: 18)),
        for (final MapEntry(key: gruppe, value: name) in b.stadt.gruppen.entries) ...[
          const SizedBox(height: MMass.s16),
          Text(name, style: t.zwischentitel),
          const SizedBox(height: MMass.s8),
          Notizraster(
            ab: 170,
            kinder: [
              for (final m in b.stadt.motive)
                if (m.gruppe == gruppe)
                  if (b.stand.motive.contains(m.id))
                    Semantics(
                      button: true,
                      label: m.name,
                      excludeSemantics: true,
                      child: InkWell(
                        key: ValueKey('motiv-${m.id}'),
                        onTap: () => setState(() => _gross = m),
                        child: _Stadtbild(meta.altstadtbildVon(m.id), unten: m.name),
                      ),
                    )
                  else
                    DecoratedBox(
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(4), border: Border.all(color: f.linieStark)),
                      child: AspectRatio(
                        aspectRatio: 1.06,
                        child: Padding(
                          padding: const EdgeInsets.all(MMass.s8),
                          child: Center(child: Text(m.hinweis, textAlign: TextAlign.center, style: t.leise.copyWith(fontSize: 15, height: 1.3), maxLines: 6, overflow: TextOverflow.ellipsis)),
                        ),
                      ),
                    ),
            ],
          ),
        ],
      ],
    );
  }

  // --- Tasche ----------------------------------------------------------------------------

  Widget _tasche(BuildContext context) {
    final l = L.of(context), t = MSchrift.von(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (b.stand.tasche.isEmpty) Text(l.altstadt_tasche_leer, style: t.text.copyWith(fontSize: 18, height: 1.45)),
        Notizraster(
          ab: 330,
          kinder: [
            for (final id in b.stand.tasche)
              if (b.fundsache(id) case final f?) _Sache(was: f.was, farbe: f.farbe, name: f.name, text: f.text) else if (b.stadt.sachen[id] case final s?) _Sache(was: s.was, farbe: s.farbe, name: s.name, text: ''),
          ],
        ),
        const SizedBox(height: MMass.s16),
        Text(l.altstadt_zurueckgebracht(b.stadt.fundsachen.length, b.stand.zurueck.where(b.stadt.fundsachen.containsKey).length), style: t.text.copyWith(fontSize: 17)),
        if (b.stand.kanal.gefunden.isNotEmpty) ...[const SizedBox(height: MMass.s20), Kanalsammlung(leben: b)],
        const SizedBox(height: MMass.s20),
        Text(l.altstadt_garderobe, style: t.zwischentitel),
        const SizedBox(height: MMass.s8),
        if (b.stand.kleider.isEmpty) Text(l.altstadt_garderobe_leer, style: t.leise) else ListenableBuilder(listenable: b, builder: (_, _) => Garderobe(leben: b)),
      ],
    );
  }
}

class _Reiter extends StatelessWidget {
  const _Reiter({super.key, required this.icon, required this.name, required this.an, required this.onTap});
  final IconData icon;
  final String name;
  final bool an;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return Semantics(
      selected: an,
      child: Material(
        color: an ? f.akzent : f.flaeche,
        borderRadius: BorderRadius.circular(MMass.r10),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: MMass.s8, horizontal: 2),
            child: Column(
              children: [
                Icon(icon, size: 24, color: an ? f.akzentAuf : f.papier),
                Text(name, maxLines: 1, overflow: TextOverflow.fade, softWrap: false, style: MSchrift.von(context).text.copyWith(fontSize: 14, color: an ? f.akzentAuf : f.papier)),
              ],
            ),
          ),
        ),
      ),
    );
  }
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
    final f = MFarben.von(context), t = MSchrift.von(context);
    return DecoratedBox(
      decoration: BoxDecoration(color: f.flaeche, borderRadius: BorderRadius.circular(MMass.r20), border: Border.all(color: f.linie)),
      child: Padding(
        padding: const EdgeInsets.all(MMass.s12),
        child: Row(
          children: [
            ImLicht(was, farbe: farbe, hoehe: 70),
            const SizedBox(width: MMass.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: t.zwischentitel.copyWith(color: f.akzentHell)),
                  if (text.isNotEmpty) Text(text, style: t.text.copyWith(fontSize: 16, height: 1.35)),
                ],
              ),
            ),
          ],
        ),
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
    final l = L.of(context), f = MFarben.von(context), t = MSchrift.von(context), b = widget.leben;
    return Column(
      children: [
        for (final k in [null, for (final k in b.stadt.kleider.values) if (b.stand.kleider.contains(k.id)) k])
          Padding(
            padding: const EdgeInsets.only(bottom: MMass.s8),
            child: Material(
              color: f.flaecheHoch,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(MMass.r10), side: BorderSide(color: b.stand.kleid == k?.id ? f.akzent : f.linie, width: b.stand.kleid == k?.id ? 2 : 1)),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                key: ValueKey('kleid-${k?.id}'),
                onTap: () => setState(() => b.zieheAn(k?.id)),
                child: Padding(
                  padding: const EdgeInsets.all(MMass.s8),
                  child: Row(
                    children: [
                      if (k == null) const SizedBox.square(dimension: 56, child: Icon(Icons.person_rounded, size: 34)) else ExcludeSemantics(child: Portrait(look: k.look, size: 56, circle: true)),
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
                      if (b.stand.kleid == k?.id) Icon(Icons.check_rounded, color: f.akzentHell),
                    ],
                  ),
                ),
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
        Text(l.kanal_sammlung, style: t.zwischentitel),
        const SizedBox(height: MMass.s4),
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
