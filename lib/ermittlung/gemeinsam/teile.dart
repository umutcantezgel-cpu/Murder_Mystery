import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef, detectiveCoats;
import 'package:mordakte_netz/mordakte_netz.dart' show GruppenMitglied;

import '../../app/theme.dart' show hexColor;
import '../../l10n/lookup.dart';
import '../../stil/stil.dart';
import '../../ui/widgets/portrait.dart' show PortraitStimmung;
import '../bausteine.dart';
import '../kapitel.dart';
import 'runde.dart';

/// Eine Seite, die [rundenId] zeigt und dabei der Runde dieses Geräts folgt. Wer allein ist, hat keine [runde].
mixin FolgtRunde<T extends StatefulWidget> on State<T> {
  String get rundenId;

  /// Die Runde, mit der diese Seite spielt, und ihr Anfang.
  Ermittlungsrunde? runde;
  String? lauf;
  Ermittlungsrunde? _hoert;

  @override
  void initState() {
    super.initState();
    Ermittlungsrunde.laufend.addListener(_wechsel);
    _wechsel();
  }

  @override
  void dispose() {
    Ermittlungsrunde.laufend.removeListener(_wechsel);
    _hoert?.removeListener(_pruefe);
    super.dispose();
  }

  void _wechsel() {
    _hoert?.removeListener(_pruefe);
    _hoert = Ermittlungsrunde.laufend.value?..addListener(_pruefe);
    _pruefe();
  }

  /// Fängt die Runde hier neu an, lädt die Seite neu. Schlägt sie etwas anderes auf, bleibt alles stehen,
  /// bis die Seite gewechselt hat.
  void _pruefe() {
    final r = Ermittlungsrunde.laufend.value;
    if (r != null && r.kapitel?.id != rundenId && runde == r) return;
    final mit = r?.kapitel?.id == rundenId ? r : null;
    if (mit == runde && mit?.kapitel?.lauf == lauf) return;
    runde = mit;
    lauf = mit?.kapitel?.lauf;
    if (mounted) setState(() {});
  }
}

/// Farbe einer Person in der Runde, dieselbe wie am Namensschild in der Spielwelt.
Color rundenFarbe(int nummer) {
  final h = HSLColor.fromColor(hexColor(detectiveCoats[nummer.abs() % detectiveCoats.length]));
  return h.withLightness(h.lightness.clamp(0.52, 0.74)).withSaturation(h.saturation.clamp(0.3, 1)).toColor();
}

/// „verhört Konrad“, „schreibt am Bericht“; `null`, wenn die Person nur herumläuft.
String? tutSatz(L l, String? tut, String Function(String person) name, {String Function(String verhoer)? personVon}) {
  if (tut == null) return null;
  final teile = tut.split(':');
  return switch (teile.first) {
    'verhoer' => l.gemeinsam_tut_verhoer(name(personVon?.call(teile.last) ?? teile.last)),
    'gespraech' => l.gemeinsam_tut_gespraech(name(teile.last)),
    'raetsel' => l.gemeinsam_tut_raetsel,
    'bericht' => l.gemeinsam_tut_bericht,
    'notizbuch' => l.gemeinsam_tut_notizbuch,
    'wahl' => l.gemeinsam_tut_wahl,
    'liest' => l.gemeinsam_tut_liest,
    'haende' => l.haende_tut,
    _ => null,
  };
}

IconData? tutZeichen(String? tut) => switch (tut?.split(':').first) {
      'verhoer' => Icons.gavel_rounded,
      'gespraech' => Icons.chat_bubble_rounded,
      'raetsel' => Icons.extension_rounded,
      'bericht' => Icons.edit_note_rounded,
      'notizbuch' => Icons.menu_book_rounded,
      'wahl' => Icons.call_split_rounded,
      'liest' => Icons.hearing_rounded,
      'haende' => Icons.back_hand_rounded,
      _ => null,
    };

String zurufText(L l, Zuruf z) => switch (z) {
      Zuruf.schau => l.gemeinsam_zuruf_schau,
      Zuruf.komm => l.gemeinsam_zuruf_komm,
      Zuruf.gefunden => l.gemeinsam_zuruf_gefunden,
      Zuruf.luegt => l.gemeinsam_zuruf_luegt,
      Zuruf.warte => l.gemeinsam_zuruf_warte,
      Zuruf.gut => l.gemeinsam_zuruf_gut,
    };

/// Eine Person aus der Runde: schräges Bild mit ihrer Farbe an der Unterkante.
class RundenBild extends StatelessWidget {
  const RundenBild({super.key, required this.look, required this.farbe, this.groesse = 48, this.da = true, this.zeichen});
  final LookDef look;
  final int farbe;
  final double groesse;

  /// Gerade nicht verbunden: tritt zurück.
  final bool da;
  final IconData? zeichen;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final ton = rundenFarbe(farbe);
    return Opacity(
      opacity: da ? 1 : 0.42,
      child: SizedBox.square(
        dimension: groesse,
        child: Stack(
          clipBehavior: Clip.none,
          fit: StackFit.expand,
          children: [
            ClipPath(
              clipper: ShapeBorderClipper(shape: MSchraege(schraege: groesse * 0.14)),
              child: DecoratedBox(
                decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color.lerp(f.grund, ton, 0.28)!, Color.lerp(f.grund, ton, 0.6)!])),
                child: Align(alignment: Alignment.bottomCenter, child: MPortrait(look: look, groesse: groesse, rahmen: false, akzent: ton, stimmung: da ? PortraitStimmung.freundlich : PortraitStimmung.ruhig)),
              ),
            ),
            Align(
              alignment: Alignment.bottomLeft,
              child: Padding(
                padding: EdgeInsets.only(right: groesse * 0.14),
                child: ColoredBox(color: ton, child: SizedBox(width: double.infinity, height: groesse * 0.075)),
              ),
            ),
            if (zeichen case final z?)
              Positioned(
                right: -5,
                top: -5,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: ton, shape: BoxShape.circle, border: Border.all(color: f.grund, width: 2)),
                  child: Padding(padding: const EdgeInsets.all(3), child: Icon(z, size: groesse * 0.28, color: f.grund)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Wer mitspielt und was die anderen gerade tun; antippen öffnet [RundenFenster].
class RundenLeiste extends StatelessWidget {
  const RundenLeiste({super.key, required this.runde, required this.satz, required this.onTap, this.verpasst = 0});
  final Ermittlungsrunde runde;

  /// Was jemand tut, als kurzer Satz.
  final String? Function(Mitspieler m) satz;
  final VoidCallback? onTap;

  /// Szenen, die man noch nachlesen kann.
  final int verpasst;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context);
    final s = MSchrift.von(context);
    final breit = MRahmen.doppelseite(context);
    final leute = runde.mitspieler;
    return Semantics(
      button: true,
      label: [l.gemeinsam_runde, for (final m in leute) '${m.name}, ${m.da ? satz(m) ?? m.raum ?? '' : l.gemeinsam_weg}'].join('. '),
      excludeSemantics: true,
      child: Material(
        color: f.grund.withValues(alpha: 0.72),
        shape: const MSchraege(schraege: 12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 20, 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (leute.isEmpty) ...[
                  Icon(Icons.group_add_outlined, size: 26, color: f.akzentHell),
                  const SizedBox(width: MMass.s8),
                  Text(l.gemeinsam_runde, style: s.text.copyWith(fontSize: 16)),
                ],
                for (final (i, m) in leute.indexed) ...[
                  if (i > 0) const SizedBox(width: MMass.s12),
                  RundenBild(look: m.look, farbe: m.farbe, da: m.da, groesse: breit ? 46 : 42, zeichen: m.da ? tutZeichen(m.tut) : Icons.cloud_off_rounded),
                  if (breit) ...[
                    const SizedBox(width: MMass.s8),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 190),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(m.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: s.marke.copyWith(color: rundenFarbe(m.farbe), fontSize: 17, letterSpacing: 0.4)),
                          Text(m.da ? satz(m) ?? '' : l.gemeinsam_weg, maxLines: 1, overflow: TextOverflow.ellipsis, style: s.leise.copyWith(fontSize: 15, height: 1.15)),
                        ],
                      ),
                    ),
                  ],
                ],
                if (verpasst > 0) ...[
                  const SizedBox(width: MMass.s12),
                  Badge(label: Text('$verpasst'), backgroundColor: f.akzent, textColor: f.akzentAuf, child: Icon(Icons.auto_stories_rounded, size: 24, color: f.papier)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Eine kurze Nachricht aus der Runde, oben im Bild. Verschwindet von selbst.
class RundenZettel extends StatelessWidget {
  const RundenZettel({super.key, required this.text, this.look, this.farbe = 0, this.icon, this.knoepfe = const []});
  final String text;
  final LookDef? look;
  final int farbe;
  final IconData? icon;
  final List<Widget> knoepfe;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final s = MSchrift.von(context);
    final ton = look == null ? f.akzent : rundenFarbe(farbe);
    return Semantics(
      liveRegion: true,
      container: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: MBewegung.ruhig(context) ? 1 : 0, end: 1),
        duration: MBewegung.normal(context),
        curve: Curves.easeOutCubic,
        builder: (context, t, kind) => Opacity(opacity: t, child: Transform.translate(offset: Offset(-24 * (1 - t), 0), child: kind)),
        child: DecoratedBox(
          decoration: ShapeDecoration(color: Color.lerp(f.grund, ton, 0.16)!.withValues(alpha: 0.95), shape: const MSchraege(schraege: 14)),
          child: IntrinsicHeight(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ColoredBox(color: ton, child: const SizedBox(width: 5)),
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 8, 24, 8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (look case final p?) RundenBild(look: p, farbe: farbe, groesse: 40) else Icon(icon ?? Icons.info_outline_rounded, color: ton, size: 24),
                            const SizedBox(width: 10),
                            Flexible(child: Text(text, maxLines: 4, overflow: TextOverflow.ellipsis, style: s.text.copyWith(fontSize: 17, height: 1.25))),
                          ],
                        ),
                        if (knoepfe.isNotEmpty) Padding(padding: const EdgeInsets.only(top: MMass.s8), child: Wrap(spacing: MMass.s8, runSpacing: MMass.s8, children: knoepfe)),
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

/// Jemand klopft an; der Gastgeber entscheidet einmal je Person.
class KlopfZettel extends StatelessWidget {
  const KlopfZettel({super.key, required this.runde, required this.gast});
  final Ermittlungsrunde runde;
  final GruppenMitglied gast;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final (name, look) = Mitspieler.profil(gast.profil);
    return RundenZettel(
      key: ValueKey('klopft-${gast.id}'),
      text: l.gemeinsam_moechte_rein(name),
      look: look,
      farbe: runde.mitspieler.length + 1,
      knoepfe: [
        MKnopf(text: l.gemeinsam_reinlassen, icon: Icons.check_rounded, onPressed: () => runde.gruppe.aufnehmen(gast.id)),
        MKnopf(text: l.gemeinsam_abweisen, art: MKnopfArt.leise, onPressed: () => runde.gruppe.ablehnen(gast.id)),
      ],
    );
  }
}

/// Unter einer Entscheidung: wer dafür ist, und wie die Würfel gefallen sind.
class StimmenBilder extends StatelessWidget {
  const StimmenBilder({super.key, required this.runde, required this.ereignis, required this.option});
  final Ermittlungsrunde runde;
  final Ereignis ereignis;
  final WahlOption option;

  @override
  Widget build(BuildContext context) {
    final wurf = runde.wurf?.ereignis == ereignis.id ? runde.wurf : null;
    final wer = [for (final e in runde.stimmen(ereignis).entries) if (e.value == option.id) e.key]..sort();
    final breit = MRahmen.doppelseite(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final id in wer)
          Padding(
            padding: const EdgeInsets.only(left: 6),
            child: Semantics(
              label: id == runde.ich ? L.of(context).gemeinsam_du : runde.nameVon(id),
              // Der Würfel liegt vor dem Bild, sonst bliebe am Handy kein Platz für die Antwort.
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.bottomRight,
                children: [
                  Padding(
                    padding: EdgeInsets.only(right: wurf == null ? 0 : (breit ? 40 : 6), bottom: wurf == null || breit ? 0 : 14),
                    child: RundenBild(look: id == runde.ich ? runde.ichLook : runde.wer(id)?.look ?? const LookDef(), farbe: id == runde.ich ? runde.farbe : runde.wer(id)?.farbe ?? 0, groesse: 38),
                  ),
                  if (wurf?.augen[id] case final augen?) _Wurf(augen, key: ValueKey('wurf-$id-$augen'), drall: 0.3 + id.hashCode % 7 * 0.12, groesse: breit ? 30 : 23),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Ein Würfel, der kurz rollt und dann liegen bleibt.
class _Wurf extends StatelessWidget {
  const _Wurf(this.augen, {super.key, required this.drall, required this.groesse});
  final int augen;
  final double drall, groesse;

  @override
  Widget build(BuildContext context) => Semantics(
        label: '$augen',
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: MBewegung.ruhig(context) ? 1 : 0, end: 1),
          duration: const Duration(milliseconds: 1300),
          curve: Curves.easeOutCubic,
          builder: (context, t, _) => MWuerfel(
            groesse: groesse,
            hoehe: (1 - t) * 0.9,
            lage: WuerfelLage.um(x: (1 - t) * 11, y: (1 - t) * 8) * WuerfelLage.liegt(augen, drall: drall),
          ),
        ),
      );
}

/// Eine Szene zum Nachlesen: wer sie erlebt hat, mit wem und worum es ging.
typedef Nachlese = ({String kennung, String titel, String unter, IconData icon});

/// Die Runde: wer wo ist, hingehen, zurufen und nachlesen, was man verpasst hat.
class RundenFenster extends StatelessWidget {
  const RundenFenster({
    super.key,
    required this.runde,
    required this.satz,
    required this.raum,
    required this.onHin,
    required this.dazu,
    required this.onDazu,
    required this.nachlesen,
    required this.onLies,
    required this.onAlles,
    required this.onVerlassen,
    required this.onZu,
  });

  final Ermittlungsrunde runde;
  final String? Function(Mitspieler m) satz;

  /// Name des Raums, in dem jemand ist.
  final String? Function(Mitspieler m) raum;
  final void Function(Mitspieler m) onHin, onDazu;

  /// Kann man bei dem, was jemand tut, mitmachen?
  final bool Function(Mitspieler m) dazu;
  final List<Nachlese> nachlesen;
  final void Function(String kennung) onLies;
  final VoidCallback onAlles, onVerlassen, onZu;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final s = MSchrift.von(context);
    return ErmittlungsFenster(
      titel: l.gemeinsam_runde,
      breite: 720,
      onZu: onZu,
      kinder: [
        for (final m in runde.mitspieler)
          Padding(
            padding: const EdgeInsets.only(bottom: MMass.s16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RundenBild(look: m.look, farbe: m.farbe, da: m.da, groesse: 72, zeichen: m.da ? tutZeichen(m.tut) : null),
                const SizedBox(width: MMass.s16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(m.name, style: s.titel.copyWith(fontSize: 26, height: 1.05, color: rundenFarbe(m.farbe))),
                      Text(!m.da ? l.gemeinsam_weg : [?raum(m), ?satz(m)].join(', '), style: s.text.copyWith(fontSize: 17)),
                      if (m.da && m.wo != null)
                        Wrap(
                          spacing: MMass.s8,
                          runSpacing: MMass.s8,
                          children: [
                            if (!dazu(m) || MRahmen.doppelseite(context)) MKnopf(text: l.gemeinsam_hingehen, art: MKnopfArt.zweit, icon: Icons.directions_walk_rounded, onPressed: () => onHin(m)),
                            if (dazu(m)) MKnopf(text: l.gemeinsam_dazukommen, icon: Icons.group_add_rounded, onPressed: () => onDazu(m)),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        if (runde.mitspieler.isEmpty) Padding(padding: const EdgeInsets.only(bottom: MMass.s16), child: Text(l.gemeinsam_allein, style: s.text)),
        if (runde.gastgeber) ...[
          Text(l.gemeinsam_code, style: s.marke),
          Text(runde.codeSchoen, style: s.titel.copyWith(fontSize: 40, letterSpacing: 3)),
          const SizedBox(height: MMass.s16),
        ],
        Text(l.gemeinsam_rufen, style: s.marke),
        const SizedBox(height: MMass.s8),
        Wrap(
          spacing: MMass.s8,
          runSpacing: MMass.s8,
          children: [
            for (final z in Zuruf.values)
              Wortkarte(zurufText(l, z), onTap: () {
                runde.rufe(z);
                onZu();
              }),
          ],
        ),
        Padding(padding: const EdgeInsets.only(top: MMass.s8, bottom: MMass.s20), child: Text(l.gemeinsam_zeigen_hinweis, style: s.leise.copyWith(fontSize: 16))),
        Text(l.gemeinsam_mitlesen_titel, style: s.marke),
        const SizedBox(height: MMass.s8),
        if (nachlesen.isEmpty)
          Text(l.gemeinsam_mitlesen_leer, style: s.text.copyWith(fontSize: 17))
        else ...[
          if (nachlesen.length > 1) WahlZeile(l.gemeinsam_mitlesen_alles, icon: Icons.playlist_play_rounded, gewaehlt: true, onTap: onAlles),
          for (final n in nachlesen) WahlZeile(n.titel, icon: n.icon, unter: n.unter.isEmpty ? null : n.unter, onTap: () => onLies(n.kennung)),
        ],
        const SizedBox(height: MMass.s20),
        Align(alignment: Alignment.centerLeft, child: MKnopf(text: l.gemeinsam_verlassen, art: MKnopfArt.leise, icon: Icons.logout_rounded, onPressed: onVerlassen)),
      ],
    );
  }
}
