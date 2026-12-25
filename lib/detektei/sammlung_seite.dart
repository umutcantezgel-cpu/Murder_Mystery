import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:mordakte_core/runden.dart';
import 'package:provider/provider.dart';

import '../abend/online/nacht_seite.dart';
import '../app/router.dart';
import '../karten/katalog_laden.dart';
import '../karten/widgets/karten_ansicht.dart';
import '../karten/widgets/karten_blatt.dart';
import '../karten/widgets/karten_schau.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import '../ui/icons.dart';
import '../ui/widgets/portrait.dart';
import 'akten.dart';
import 'filmplakat.dart' show MAktentitel;
import 'schreibtisch.dart';

/// Kennung der Detektivklassen im Katalog (`content/karten/mordakte.json`).
const klassenAkte = 'mordakte';

/// Geladene Daten der Sammlung.
class _Daten {
  _Daten(this.katalog, this.akten, this.figuren);

  final KartenKatalog katalog;
  final List<AkteInfo> akten;
  final Map<String, Map<String, KartenFigur>> figuren;

  /// Reiter: Akten der Kampagne mit Karten in Reihenfolge, weitere Akten
  /// alphabetisch, zuletzt die Detektivklassen.
  List<String> get reiter {
    final mitKarten = {for (final k in katalog.alle) k.akte};
    final r = <String>[
      for (final a in akten)
        if (mitKarten.contains(a.id) && a.id != klassenAkte) a.id,
    ];
    final rest = [for (final id in mitKarten) if (!r.contains(id) && id != klassenAkte) id]..sort();
    return [...r, ...rest, if (mitKarten.contains(klassenAkte)) klassenAkte];
  }

  String titel(L l, String akte) {
    if (akte == klassenAkte) return l.karten_tab_klassen;
    return akten.where((a) => a.id == akte).firstOrNull?.titel ?? akte;
  }
}

/// Sammlung (Route `/sammlung`): Reiter je Akte und für die Detektivklassen, darunter die Karten
/// gruppiert nach Figur. Besessene Karten liegen offen, von unbekannten ist nur der Schattenriss zu
/// sehen; auch die Figur selbst tritt erst mit ihrer ersten Karte ins Licht. Ein Tipp öffnet die große
/// Ansicht, in der man durch die ganze Akte wischt.
class SammlungSeite extends StatefulWidget {
  const SammlungSeite({super.key});

  @override
  State<SammlungSeite> createState() => _SammlungSeiteState();
}

class _SammlungSeiteState extends State<SammlungSeite> {
  late final MetaStore _meta = context.read<MetaStore>();
  late Future<_Daten> _laden = _ladeDaten();
  String? _reiter;

  /// Karte unter dem Zeiger oder der Tastenwahl; sie liegt auf der Doppelseite links groß.
  final _blick = ValueNotifier<String?>(null);

  @override
  void dispose() {
    _blick.dispose();
    super.dispose();
  }

  Future<_Daten> _ladeDaten() async {
    final katalog = await kartenBereit(_meta);
    List<AkteInfo> akten;
    try {
      akten = await AktenKatalog.laden();
    } catch (_) {
      akten = const [];
    }
    return _Daten(katalog, akten, await ladeAlleKartenFiguren(katalog));
  }

  void _nochmal() => setState(() { _laden = _ladeDaten(); });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_Daten>(
      future: _laden,
      builder: (context, snap) {
        final daten = snap.data;
        final reiter = daten == null ? const <String>[] : daten.reiter;
        final aktiv = reiter.contains(_reiter) ? _reiter : (reiter.isEmpty ? null : reiter.first);
        final akte = aktiv == null || aktiv == klassenAkte ? '' : aktiv;
        return AkteThema(
          akte: akte,
          child: MKulisse(
            akte: akte,
            offen: 0.45,
            child: Builder(
              builder: (context) => Scaffold(
                backgroundColor: MFarben.von(context).grund,
                body: MRahmen.doppelseite(context) ? _breit(context, snap, daten, aktiv) : _hochkant(context, snap, daten, aktiv),
              ),
            ),
          ),
        );
      },
    );
  }

  List<Widget> _knoepfe(L l) => [
        MKnopf(text: l.common_back, art: MKnopfArt.zweit, icon: Icons.arrow_back_rounded, onPressed: () => context.go(Routes.start)),
        MKnopf(text: MRahmen.doppelseite(context) ? l.karten_deck_bearbeiten : l.karten_deck_titel, icon: Icons.style_rounded, onPressed: () => context.push(Routes.sammlungDeck)),
      ];

  Widget _breit(BuildContext context, AsyncSnapshot<_Daten> snap, _Daten? daten, String? aktiv) {
    final l = L.of(context);
    return MRahmen(
      weit: true,
      titel: l.karten_sammlung_titel,
      linkeSpalte: daten != null && aktiv != null ? _schau(daten, aktiv) : null,
      aktionen: _knoepfe(l),
      child: _inhalt(context, snap, daten, aktiv, kopf: true),
    );
  }

  /// Hochkant stehen drei Figuren der Akte groß über ihrem Titel.
  Widget _hochkant(BuildContext context, AsyncSnapshot<_Daten> snap, _Daten? daten, String? aktiv) {
    final l = L.of(context);
    final titel = daten == null || aktiv == null ? null : daten.titel(l, aktiv);
    return NachtSeite(
      marke: l.karten_sammlung_titel,
      titel: titel ?? l.karten_sammlung_titel,
      schriftzug: titel == null || aktiv == klassenAkte ? null : MAktentitel(akte: aktiv!, titel: titel, groesse: 54, fugen: false),
      figur: daten == null || aktiv == null ? null : _gruppe(daten, aktiv),
      hoehe: 0.36,
      aktionen: _knoepfe(l),
      child: _inhalt(context, snap, daten, aktiv),
    );
  }

  /// Drei Figuren der Akte, die mit den meisten Karten vorn; ohne Karte nur als Schattenriss.
  Widget? _gruppe(_Daten daten, String akte) {
    final meta = context.watch<MetaStore>();
    final zahl = <String, int>{};
    for (final k in daten.katalog.vonAkte(akte)) {
      zahl[k.figur] = (zahl[k.figur] ?? 0) + (meta.besitztKarte(k.id) ? 1 : 0);
    }
    final figuren = [for (final e in (daten.figuren[akte] ?? const <String, KartenFigur>{}).entries) if (e.value.look != null && zahl.containsKey(e.key)) e];
    if (figuren.isEmpty) return null;
    final rang = [for (var i = 0; i < figuren.length; i++) (i, zahl[figuren[i].key]!)]..sort((a, b) => a.$2 != b.$2 ? b.$2.compareTo(a.$2) : a.$1.compareTo(b.$1));
    final vorn = [for (final (i, _) in rang.take(3)) figuren[i]];
    return Buesten(
      [for (final e in vorn) e.value.look!],
      key: ValueKey(akte),
      tiefe: true,
      verdeckt: {for (final e in vorn) if (zahl[e.key] == 0) e.value.look!},
    );
  }

  /// Die angesehene Karte, sonst die neueste dieses Reiters, sonst die neueste überhaupt.
  Widget _schau(_Daten daten, String akte) => ValueListenableBuilder<String?>(
        valueListenable: _blick,
        builder: (context, blick, _) {
          final meta = context.watch<MetaStore>();
          final neueste = [for (final id in meta.besitz.keys) ?daten.katalog[id]].reversed;
          final def = (blick == null ? null : daten.katalog[blick]) ?? neueste.where((k) => k.akte == akte).firstOrNull ?? neueste.firstOrNull;
          if (def == null) return const SizedBox.shrink();
          final figur = kartenFigurVon(daten.figuren, def);
          return KartenSchau(def: def, figur: figur, figurName: kartenFigurName(L.of(context), def.figur, figur), anzahl: meta.kartenAnzahl(def.id));
        },
      );

  Widget _inhalt(BuildContext context, AsyncSnapshot<_Daten> snap, _Daten? daten, String? aktiv, {bool kopf = false}) {
    final l = L.of(context);
    final t = MSchrift.von(context);
    if (snap.hasError) {
      return MBlatt(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.karten_fehler, style: MPapierSchrift.text),
            const SizedBox(height: MMass.s12),
            Align(alignment: Alignment.centerLeft, child: MKnopf(text: l.abend_nochmal, art: MKnopfArt.zweit, onPressed: _nochmal)),
          ],
        ),
      );
    }
    if (daten == null) return Padding(padding: const EdgeInsets.symmetric(vertical: MMass.s32), child: Text(l.karten_laedt, textAlign: TextAlign.center, style: t.leise));
    final meta = context.watch<MetaStore>();
    if (aktiv == null) return Text(l.karten_sammlung_leer, style: t.leise);
    final reiter = daten.reiter;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MReiterleiste(
          key: const ValueKey('sammlung-reiter'),
          reiter: [for (final id in reiter) daten.titel(l, id)],
          gewaehlt: reiter.indexOf(aktiv),
          onWahl: (i) => setState(() => _reiter = reiter[i]),
        ),
        const SizedBox(height: MMass.s20),
        if (kopf) ...[
          if (aktiv == klassenAkte) Text(daten.titel(l, aktiv), style: t.titel) else MAktentitel(akte: aktiv, titel: daten.titel(l, aktiv), groesse: 72, fugen: false),
          const SizedBox(height: MMass.s12),
        ],
        NotificationListener<KartenBlickMeldung>(
          onNotification: (m) {
            _blick.value = m.nach(_blick.value);
            return true;
          },
          child: _Akte(daten: daten, akte: aktiv, meta: meta),
        ),
      ],
    );
  }
}

/// Fortschritt und Karten einer Akte, nach Figur gruppiert.
class _Akte extends StatelessWidget {
  const _Akte({required this.daten, required this.akte, required this.meta});

  final _Daten daten;
  final String akte;
  final MetaStore meta;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final t = MSchrift.von(context);
    final karten = daten.katalog.vonAkte(akte);
    final figuren = daten.figuren[akte] ?? const <String, KartenFigur>{};
    final gruppen = <String, List<KartenDef>>{};
    for (final k in karten) {
      (gruppen[k.figur] ??= []).add(k);
    }
    // Figuren in der Reihenfolge der Akte, unbekannte danach in Katalogreihenfolge.
    final reihenfolge = [
      for (final id in figuren.keys) if (gruppen.containsKey(id)) id,
      for (final id in gruppen.keys) if (!figuren.containsKey(id)) id,
    ];
    final gesamt = karten.length;
    final besessen = karten.where((k) => meta.besitztKarte(k.id)).length;
    final folge = [
      for (final id in reihenfolge)
        for (final k in gruppen[id]!) KartenEintrag(def: k, figur: figuren[id], figurName: kartenFigurName(l, id, figuren[id]), anzahl: meta.kartenAnzahl(k.id)),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Fortschritt(text: l.karten_sammlung_fortschritt(besessen, gesamt), zahl: besessen, wert: gesamt == 0 ? 0 : besessen / gesamt),
        const SizedBox(height: MMass.s24),
        if (karten.isEmpty) Text(l.karten_sammlung_leer, style: t.leise),
        LayoutBuilder(
          builder: (context, box) {
            // Jede Figur hat drei Karten: Sie liegen immer nebeneinander.
            final abstand = box.maxWidth < 420 ? MMass.s8 : MMass.s12;
            // Auf großen Monitoren liegen zwei Figuren nebeneinander, jede über ihren drei Karten.
            final paare = box.maxWidth >= MRahmen.mehrSpaltenAb;
            // Breit steht die Figur links neben ihren drei Karten.
            final quer = !paare && box.maxWidth >= 640;
            final spalte = paare ? ((box.maxWidth - MMass.s32) / 2).floorToDouble() : box.maxWidth;
            final platz = quer ? box.maxWidth - _Figur.kopfBreite - MMass.s20 : spalte;
            final breite = (platz - abstand * 2) / 3;
            final alle = [
              for (var i = 0; i < reihenfolge.length; i++)
                _Figur(
                  figurId: reihenfolge[i],
                  figur: figuren[reihenfolge[i]],
                  karten: gruppen[reihenfolge[i]]!,
                  meta: meta,
                  folge: folge,
                  kartenBreite: breite,
                  abstand: abstand,
                  quer: quer,
                ),
            ];
            if (paare) return Wrap(spacing: MMass.s32, children: [for (final f in alle) SizedBox(width: spalte, child: f)]);
            return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: alle);
          },
        ),
      ],
    );
  }
}

/// Wie viele Karten einer Akte da sind: die Zahl groß, darunter der Balken.
class _Fortschritt extends StatelessWidget {
  const _Fortschritt({required this.text, required this.zahl, required this.wert});

  final String text;
  final int zahl;
  final double wert;

  @override
  Widget build(BuildContext context) {
    final t = MSchrift.von(context);
    final f = MFarben.von(context);
    final vorn = '$zahl';
    // Die Zahl steht in jeder Sprache vorn; sonst bleibt der Satz, wie er ist.
    final gross = text.startsWith(vorn);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text.rich(
          TextSpan(
            children: [
              if (gross) TextSpan(text: vorn, style: t.titel.copyWith(fontSize: 52, height: 1, color: f.akzentHell)),
              TextSpan(text: gross ? text.substring(vorn.length) : text, style: t.ueberschrift),
            ],
          ),
        ),
        const SizedBox(height: MMass.s4),
        TintenBalken(wert: wert, hoehe: 10),
      ],
    );
  }
}

/// Eine Figur (oder Klasse) mit ihren drei Karten: ihr Kopf groß im Licht ihrer Farbe, Name und
/// Fortschritt, darunter oder daneben die Karten.
class _Figur extends StatelessWidget {
  const _Figur({
    required this.figurId,
    required this.figur,
    required this.karten,
    required this.meta,
    required this.folge,
    required this.kartenBreite,
    required this.abstand,
    this.quer = false,
  });

  /// Breite des Kopfes, wenn er neben den Karten steht.
  static const kopfBreite = 210.0;

  /// Kopf links, Karten rechts daneben (breiter Bildschirm).
  final bool quer;

  final String figurId;
  final KartenFigur? figur;
  final List<KartenDef> karten;
  final MetaStore meta;

  /// Alle Karten der Akte, durch die man in der großen Ansicht wischt.
  final List<KartenEintrag> folge;
  final double kartenBreite;
  final double abstand;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final t = MSchrift.von(context);
    final name = kartenFigurName(l, figurId, figur);
    final besessen = karten.where((k) => meta.besitztKarte(k.id)).length;
    final klasse = figurId.startsWith('klasse:') ? figurId.substring('klasse:'.length) : null;
    final bild = _Kopfbild(
      look: figur?.look,
      icon: klasse == null ? null : GameIcons.cls(klasse),
      farbe: kartenGrundfarbe(karten.first, figur),
      verdeckt: besessen == 0,
      breite: quer ? kopfBreite : 112,
      hoehe: quer ? 150 : 88,
    );
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        MGanzeWorte(name, stil: t.ueberschrift.copyWith(fontSize: 27, height: 1.05), minimum: 18),
        if ((figur?.titel ?? '').isNotEmpty) Text(figur!.titel, maxLines: 2, overflow: TextOverflow.ellipsis, style: t.leise.copyWith(fontSize: 15)),
        const SizedBox(height: 6),
        Semantics(label: l.karten_figur_fortschritt(besessen, karten.length), child: LadungsStriche(voll: besessen, gesamt: karten.length)),
      ],
    );
    final kopf = Semantics(
      header: true,
      child: quer
          ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [bild, const SizedBox(height: MMass.s12), text])
          : Row(children: [bild, const SizedBox(width: MMass.s16), Expanded(child: text)]),
    );
    final auslage = Wrap(
      spacing: abstand,
      runSpacing: abstand,
      children: [
        for (final k in karten)
          SizedBox(
            width: kartenBreite,
            child: KartenBlick(
              id: k.id,
              child: _Kachel(def: k, figur: figur, figurName: name, besitz: meta.besitz[k.id], meta: meta, folge: folge),
            ),
          ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: MMass.s32),
      child: quer
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [SizedBox(width: kopfBreite, child: kopf), const SizedBox(width: MMass.s20), Expanded(child: auslage)],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [kopf, const SizedBox(height: MMass.s12), auslage],
            ),
    );
  }
}

/// Der Kopf einer Figur in schrägem Ausschnitt vor dem Licht ihrer Farbe; bei einer Detektivklasse ihr Zeichen.
class _Kopfbild extends StatelessWidget {
  const _Kopfbild({required this.look, required this.icon, required this.farbe, required this.verdeckt, required this.breite, required this.hoehe});

  final LookDef? look;
  final IconData? icon;
  final Color farbe;
  final bool verdeckt;
  final double breite;
  final double hoehe;

  @override
  Widget build(BuildContext context) {
    final licht = verdeckt ? Color.lerp(farbe, const Color(0xFF2A1A16), 0.55)! : farbe;
    final person = switch (look) {
      final l? => Portrait(look: l, size: hoehe * 1.5, background: false),
      null => Icon(icon ?? Icons.person_rounded, size: hoehe * 0.62, color: verdeckt ? Colors.black : MFarben.von(context).papier),
    };
    return ExcludeSemantics(
      child: SizedBox(
        width: breite,
        height: hoehe,
        child: AlsBild(
          child: ClipPath(
            clipper: ShapeBorderClipper(shape: MSchraege(schraege: hoehe * 0.24, links: true)),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(center: const Alignment(0.1, -0.2), radius: 0.95, colors: [Color.lerp(licht, Colors.white, 0.12)!, Color.lerp(licht, Colors.black, 0.72)!]),
              ),
              child: OverflowBox(
                maxWidth: hoehe * 1.5,
                maxHeight: hoehe * 1.5,
                alignment: look == null ? Alignment.center : const Alignment(0, -0.55),
                child: verdeckt ? ColorFiltered(colorFilter: Buesten.schatten, child: person) : person,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Eine Karte der Sammlung: offen (besessen) oder als Schattenriss.
class _Kachel extends StatelessWidget {
  const _Kachel({required this.def, required this.figur, required this.figurName, required this.besitz, required this.meta, required this.folge});

  final KartenDef def;
  final KartenFigur? figur;
  final String figurName;
  final KartenBesitz? besitz;
  final MetaStore meta;
  final List<KartenEintrag> folge;

  Future<void> _oeffnen(BuildContext context) async {
    final gesehen = <String>{};
    await zeigeKartenBlatt(context, def: def, figur: figur, figurName: figurName, anzahl: besitz?.n ?? 0, folge: folge, onAngesehen: (d) => gesehen.add(d.id));
    meta.markiereGesehen(gesehen);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final b = besitz;
    final semantik = b == null
        ? l.karten_unbekannt_semantik(figurName)
        : [def.titel, KartenTexte.seltenheit(def.seltenheit), if (b.n > 1) l.karten_anzahl(b.n), if (b.neu) l.karten_neu].join(', ');
    return Semantics(
      button: true,
      label: semantik,
      onTap: () => _oeffnen(context),
      excludeSemantics: true,
      child: MTipp(
        key: ValueKey('karte-${def.id}'),
        onTap: () => _oeffnen(context),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            b == null ? UnbekannteKarte(def: def, figur: figur) : KartenKarte(def: def, figur: figur),
            if (b != null && b.neu) const Positioned(top: -6, left: -4, child: NeuMarke()),
            if (b != null && b.n > 1) Positioned(right: 0, bottom: 0, child: KartenAnzahl(b.n)),
          ],
        ),
      ),
    );
  }
}
