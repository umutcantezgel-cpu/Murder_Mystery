import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../app/wartebild.dart';
import '../auf_sendung/bausteine.dart' show SendeSchalter;
import '../ermittlung/bausteine.dart' show ZuKnopf;
import '../klang/klang.dart';
import '../klang/spielmusik.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../ohrenzeuge/band.dart' show Satz;
import '../puppenhaus/knobel_seite.dart' show Sterne;
import '../puppenhaus/tage.dart';
import '../stil/stil.dart';
import 'abend.dart';
import 'abend_seite.dart';
import 'drehplan.dart';
import 'eigenfilm.dart';
import 'film_seite.dart';
import 'film.dart';
import 'filmbild.dart';
import 'geschickt.dart';
import 'klebetisch_seite.dart';
import 'kulissen.dart' show buehne;
import 'noten.dart';
import 'orte.dart';
import 'programm.dart';
import 'reste.dart';
import 'vorstellung.dart';

/// Kurbel und Klavier (Route `/stummfilm`): die Mondschein-Lichtspiele, Wien 1928.
class KinoSeite extends StatefulWidget {
  const KinoSeite({super.key, this.los = false, this.zuZweit = false, this.film, this.von, this.programm, required this.zurueck});

  /// Für Bilder und Proben.
  final Kinoprogramm? programm;

  /// Gleich an den Abend, der als nächster dran ist.
  final bool los;
  final String zurueck;

  /// Von der Abendkasse für zwei: Der Schalter steht dann schon richtig.
  final bool zuZweit;

  /// Ein geschickter Film ([Eigenfilm.code]) und wer ihn schickt.
  final String? film, von;

  @override
  State<KinoSeite> createState() => _KinoSeiteState();
}

class _KinoSeiteState extends State<KinoSeite> with Inhaltholer<KinoSeite> {
  Kinoprogramm? _p;

  /// Der Abend, der gerade läuft, und wo er anfängt.
  (int, int)? _offen;
  bool _dreht = false;

  /// Eine einzelne Szene aus dem Filmschrank oder ein ganzer [_reste].
  Vorstellung? _frei;

  /// Was gerade aus Resten läuft, und ob es der Film des Tages ist.
  (Restefilm, String?)? _reste;
  bool _gemerkt = false;

  /// Was auf dem Klebetisch liegt, und unter welchem Code es im Regal steht.
  ({Eigenfilm film, String? code})? _klebt;

  /// Ein selbst geklebter Film, der gerade läuft oder angesagt wird. [von] ist `null` beim eigenen.
  ({Eigenfilm film, String? von})? _eigen;

  @override
  void initState() {
    super.initState();
    _p = widget.programm;
    if (widget.zuZweit) {
      final k = context.read<MetaStore>().kino;
      WidgetsBinding.instance.addPostFrameCallback((_) => k.setze(zuZweit: true));
    }
    _p == null ? hole(_lade) : WidgetsBinding.instance.addPostFrameCallback((_) => _beginne(_p!));
  }

  @override
  void dispose() {
    _frei?.dispose();
    super.dispose();
  }

  Future<void> _lade() async {
    final p = await Kinoprogramm.laden();
    if (!mounted) return;
    setState(() => _p = p);
    _beginne(p);
  }

  /// Wer mit einem Film oder mitten ins Programm kommt.
  void _beginne(Kinoprogramm p) {
    if (widget.film case final code?) {
      final f = Eigenfilm.lies(code, p);
      if (f != null && f.fertig) {
        setState(() => _eigen = (film: f, von: Eigenfilm.name(widget.von)));
      } else {
        WidgetsBinding.instance.addPostFrameCallback((_) => _frageFilm(true));
      }
    }
    if (widget.los) _spieleWeiter();
  }

  Kinostandpunkt get _naechster {
    final k = context.read<MetaStore>().kino;
    if (k.mitten case (final nr, final teil)? when nr == k.fertig + 1) return (nr: nr, teil: teil);
    return (nr: math.min(k.fertig + 1, Kinoprogramm.anzahl), teil: 0);
  }

  void _spieleWeiter() {
    final n = _naechster;
    _oeffne(n.nr, n.teil);
  }

  void _oeffne(int nr, [int teil = 0, bool dreh = false]) {
    Klang.instanz.spiele('kino_an');
    setState(() {
      _offen = (nr, teil);
      _dreht = dreh;
    });
  }

  void _zu() {
    setState(() {
      _offen = null;
      _frei?.dispose();
      _frei = null;
      _reste = null;
      _eigen = null;
    });
  }

  Vorstellung _vorstellung(List<Szene> szenen) {
    final k = context.read<MetaStore>().kino;
    return Vorstellung(szenen: szenen, blaetter: _p!.blaetter, stufe: Stufe.alle[k.stufe - 1], geduldig: k.geduldig, selbst: k.selbst, zuZweit: k.zuZweit, erstes: k.filme == 0);
  }

  /// Ein Film von jemandem: Link oder Code einfügen.
  Future<void> _frageFilm([bool falsch = false]) async {
    if (!mounted) return;
    final f = await showDialog<(Eigenfilm, String)>(context: context, builder: (_) => FilmcodeDialog(falsch: falsch, pruefe: (c) => Eigenfilm.lies(c, _p!)));
    if (f == null || !mounted) return;
    Klang.instanz.spiele('kino_an');
    setState(() => _eigen = (film: f.$1, von: f.$2));
  }

  void _klebe([String? code]) {
    final f = code == null ? null : Eigenfilm.lies(code, _p!);
    Klang.instanz.spiele('kino_klebt');
    setState(() => _klebt = (film: f ?? Eigenfilm.wuerfle(_p!, bis: context.read<MetaStore>().kino.fertig, samen: math.Random().nextInt(1 << 30)), code: f == null ? null : code));
  }

  void _spieleEigenen(Eigenfilm f, String? von) {
    Klang.instanz.spiele('kino_an');
    setState(() {
      _eigen = (film: f, von: von);
      _gemerkt = false;
      _frei = _vorstellung(f.szenen(_p!));
    });
  }

  void _spieleReste(Restefilm film, String? tag) {
    Klang.instanz.spiele('kino_an');
    setState(() {
      _reste = (film, tag);
      _gemerkt = false;
      _frei = _vorstellung(film.szenen);
    });
  }

  void _merke(Vorstellung v) {
    if (_gemerkt) return;
    _gemerkt = true;
    if (_reste case (_, final tag)?) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.read<MetaStore>().kino.merkeReste(tag, v.sterne);
      });
    }
  }

  void _spieleFrei(int abend, int szene) => setState(() {
        _gemerkt = false;
        _frei = _vorstellung([_p!.abende[abend].film[szene]]);
      });

  @override
  Widget build(BuildContext context) => SpielMusik(ort: '/stummfilm', child: AkteThema(akte: 'stummfilm', child: Builder(builder: _inhalt)));

  Widget _inhalt(BuildContext context) {
    final p = _p;
    if (p == null) return wartebild(() => context.go(widget.zurueck));
    if (_offen case (final nr, final teil)?) return AbendSeite(key: ValueKey('${_dreht ? 'dreh' : 'abend'}-$nr'), programm: p, nr: nr, abschnitt: teil, dreh: _dreht, onZu: _zu);
    if (_eigen case (film: final f, von: final von?)? when _frei == null) return Filmansage(film: f, von: von, onLos: () => _spieleEigenen(f, von), onZu: _zu);
    if (_frei case final v?) {
      if (_eigen case (film: final f, von: final von)?) {
        void nochmal() => _spieleEigenen(f, von);
        return FilmSeite(
          key: ObjectKey(v),
          v: v,
          worte: p.worte,
          titel: f.titel,
          schluss: Satz(lookupL(const Locale('de')).kino_eigen_ende, lookupL(const Locale('en')).kino_eigen_ende),
          frage: von == null ? null : L.of(context).kino_fremd_welches,
          onZu: _zu,
          ende: (context, v) {
            _merke(v);
            if (von == null) return Filmende(v: v, worte: p.worte, blaetter: p.blaetter, onNochmal: nochmal, onWeiter: _zu);
            final darf = context.read<MetaStore>().kino.fertig > 0;
            return Fremdende(
              v: v,
              film: f,
              gemeint: f.gemeint(p),
              blaetter: p.blaetter,
              onNochmal: nochmal,
              selbst: darf,
              onWeiter: () {
                _zu();
                if (darf) _klebe();
              },
            );
          },
        );
      }
      return FilmSeite(
        key: ObjectKey(v),
        v: v,
        worte: p.worte,
        titel: _reste?.$1.titel.text ?? '',
        schluss: _reste?.$1.ende,
        onZu: _zu,
        ende: (context, v) {
          _merke(v);
          return Filmende(
            v: v,
            worte: p.worte,
            blaetter: p.blaetter,
            onNochmal: () => setState(() {
              _gemerkt = false;
              _frei = _vorstellung(v.szenen);
            }),
            onWeiter: _zu,
          );
        },
      );
    }
    if (_klebt case (film: final f, code: final code)?) {
      return KlebetischSeite(
        key: ObjectKey(f),
        programm: p,
        bis: context.read<MetaStore>().kino.fertig,
        film: f,
        code: code,
        onVorfuehren: (film) {
          _klebt = (film: film, code: film.code);
          _spieleEigenen(film, null);
        },
        onZu: () => setState(() => _klebt = null),
      );
    }
    return _uebersicht(context, p);
  }

  Widget _uebersicht(BuildContext context, Kinoprogramm p) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), k = context.watch<MetaStore>().kino;
    final breit = MRahmen.doppelseite(context), rand = MediaQuery.paddingOf(context), n = _naechster, alles = k.fertig >= Kinoprogramm.anzahl;
    final titel = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(l.kino_ort, style: s.marke.copyWith(fontSize: breit ? 21 : 16, color: f.akzentHell)),
        Semantics(header: true, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(l.kino_titel, maxLines: 1, style: s.titel.copyWith(fontSize: breit ? 62 : 44, height: 1.05, color: const Color(0xFFFFF3D6))))),
      ],
    );
    final vorspann = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ConstrainedBox(constraints: const BoxConstraints(maxWidth: 760), child: Text(l.kino_vorwort, style: s.text.copyWith(fontSize: breit ? 21 : 17.5, height: 1.35))),
        const SizedBox(height: 16),
        // Nach dem zwölften Abend geht es mit dem Dreh weiter, nicht von vorn.
        if (alles && k.drehFertig < p.drehtage.length)
          Wrap(
            spacing: 14,
            runSpacing: 10,
            children: [
              MKnopf(
                key: const ValueKey('kino-beginnen'),
                text: l.kino_dreh_weiter(k.drehFertig + 1, p.drehtage[k.drehFertig].titel.text),
                icon: Icons.movie_creation_rounded,
                gross: breit,
                onPressed: () => _oeffne(k.drehFertig + 1, switch (k.drehMitten) { (final nr, final t) when nr == k.drehFertig + 1 => t, _ => 0 }, true),
              ),
              MKnopf(key: const ValueKey('kino-wieder'), text: l.kino_wieder, art: MKnopfArt.zweit, icon: Icons.replay_rounded, onPressed: () => _oeffne(1)),
            ],
          )
        else
          MKnopf(
            key: const ValueKey('kino-beginnen'),
            text: alles ? l.kino_wieder : (n.nr == 1 && n.teil == 0 ? l.kino_beginnen : l.kino_abend_weiter(p.abende[n.nr - 1].titel.text)),
            icon: Icons.piano_rounded,
            gross: breit,
            onPressed: () => alles ? _oeffne(1) : _spieleWeiter(),
          ),
      ],
    );
    final front = ClipRRect(
      borderRadius: BorderRadius.circular(MMass.r6),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const RepaintBoundary(child: CustomPaint(painter: Ortsbild(Ort.strasse))),
          Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, stops: const [0.4, 1], colors: [f.grund.withValues(alpha: 0), f.grund.withValues(alpha: 0.96)])))),
          Positioned(left: breit ? 26 : 16, right: 16, bottom: breit ? 20 : 12, child: titel),
        ],
      ),
    );
    final plakate = LayoutBuilder(
      builder: (context, box) {
        final spalten = breit ? 4 : (box.maxWidth > 620 ? 4 : 3), luecke = breit ? 18.0 : 10.0, b = (box.maxWidth - luecke * (spalten - 1)) / spalten;
        return Wrap(
          spacing: luecke,
          runSpacing: luecke,
          children: [
            for (final (i, a) in p.abende.indexed)
              SizedBox(
                width: b,
                child: _Plakat(
                  key: ValueKey('kino-abend-${i + 1}'),
                  abend: a,
                  sterne: k.sterne(i + 1),
                  zeichen: i < k.fertig ? a.zeichen : '',
                  dran: i == k.fertig,
                  onTap: i <= k.fertig ? () => i + 1 == n.nr ? _oeffne(n.nr, n.teil) : _oeffne(i + 1) : null,
                ),
              ),
          ],
        );
      },
    );
    final einstellungen = _Einstellungen(breit: breit);
    final reste = _Reste(programm: p, breit: breit, bis: k.fertig, onSpiel: _spieleReste);
    final kleben = _Eigene(programm: p, breit: breit, bis: k.fertig, onNeu: _klebe, onOeffnen: _klebe, onFremd: _frageFilm);
    final dreh = p.drehtage.isEmpty ? const SizedBox.shrink() : Drehplan(programm: p, breit: breit, onTag: (nr, teil) => _oeffne(nr, teil, true));
    final schrank = _Schrank(programm: p, breit: breit, bis: k.fertig, onSpiel: _spieleFrei);
    return Scaffold(
      backgroundColor: f.grund,
      body: MHintergrund(
        child: Stack(
          children: [
            RollFlaeche(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1480),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(breit ? 48 : 14, rand.top + (breit ? 26 : 8), breit ? 48 : 14, rand.bottom + 36),
                    child: breit
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(flex: 46, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [AspectRatio(aspectRatio: 1.42, child: front), const SizedBox(height: 18), vorspann])),
                                  const SizedBox(width: 34),
                                  Expanded(flex: 54, child: Padding(padding: const EdgeInsets.only(top: 52), child: plakate)),
                                ],
                              ),
                              const SizedBox(height: 30),
                              dreh,
                              const SizedBox(height: 24),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [reste, const SizedBox(height: 24), kleben, const SizedBox(height: 24), schrank])),
                                  const SizedBox(width: 24),
                                  Expanded(child: einstellungen),
                                ],
                              ),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [ConstrainedBox(constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.6), child: AspectRatio(aspectRatio: 1.3, child: front)), const SizedBox(height: 12), vorspann, const SizedBox(height: 20), plakate, const SizedBox(height: 20), dreh, const SizedBox(height: 20), reste, const SizedBox(height: 14), kleben, const SizedBox(height: 14), schrank, const SizedBox(height: 14), einstellungen],
                          ),
                  ),
                ),
              ),
            ),
            Positioned(top: rand.top + (breit ? 20 : 12), right: rand.right + (breit ? 40 : 18), child: ZuKnopf(onZu: () => context.go(widget.zurueck))),
          ],
        ),
      ),
    );
  }
}

typedef Kinostandpunkt = ({int nr, int teil});

/// Das Plakat eines Abends: ein Standbild aus dem Film, der Titel und, wenn er gefunden ist, der Buchstabe.
class _Plakat extends StatelessWidget {
  const _Plakat({super.key, required this.abend, required this.sterne, required this.zeichen, required this.dran, required this.onTap});
  final Abend abend;
  final int? sterne;
  final String zeichen;
  final bool dran;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), zu = onTap == null;
    return Semantics(
      button: !zu,
      enabled: !zu,
      label: zu ? l.kino_abend_zu(abend.nr) : '${l.kino_abend(abend.nr)}. ${abend.titel.text}${sterne == null ? '' : '. ${l.kino_sterne(sterne!)}'}',
      excludeSemantics: true,
      child: Material(
        color: zu ? const Color(0xFF241614) : const Color(0xFFF1E5C8),
        borderRadius: BorderRadius.circular(4),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            foregroundDecoration: BoxDecoration(border: Border.all(color: dran ? f.akzent : const Color(0xFFC9923C).withValues(alpha: zu ? 0.3 : 0.9), width: dran ? 4 : 2), borderRadius: BorderRadius.circular(4)),
            padding: const EdgeInsets.all(6),
            child: Column(
              children: [
                AspectRatio(
                  aspectRatio: 4 / 3,
                  child: zu
                      ? Center(child: Text('${abend.nr}', style: s.titel.copyWith(fontSize: 44, height: 1, color: const Color(0xFF6A4A34))))
                      : Stack(
                          fit: StackFit.expand,
                          children: [
                            Standbild(abend: abend),
                            if (zeichen.isNotEmpty) Positioned(top: 0, right: 7, child: Text(zeichen, style: TextStyle(fontFamily: MSchriftFamilie.papierHand, fontSize: 40, height: 1, color: const Color(0xFFFFF6D8), shadows: const [Shadow(color: Color(0xFF120605), blurRadius: 4)]))),
                          ],
                        ),
                ),
                SizedBox(
                  height: 62,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(zu ? '' : abend.titel.text, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: s.ueberschrift.copyWith(fontSize: 16.5, height: 1.05, color: const Color(0xFF2A1B12))),
                      if (sterne case final n?) Row(mainAxisAlignment: MainAxisAlignment.center, children: [for (var i = 0; i < 3; i++) Icon(i < n ? Icons.star_rounded : Icons.star_outline_rounded, size: 19, color: i < n ? const Color(0xFFB4281C) : const Color(0xFFB9A67E))]),
                    ],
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

/// Ein stehendes Bild aus dem Film eines Abends. Wird erst gemalt, wenn die Seite schon steht, eines nach dem anderen.
class Standbild extends StatefulWidget {
  const Standbild({super.key, required this.abend, this.szene, this.schlag, this.ton, this.blatt});
  final Abend abend;
  final int? szene;
  final double? schlag;

  /// Eine andere Farbe als im Film. Beim Wechsel braucht es einen neuen Schlüssel.
  final String? ton;

  /// Bei einem Drehtag: welche Klappe zu sehen ist.
  final String? blatt;

  static final Map<(int, int, double, String?), ui.Image> _fertig = {};
  static Future<void> _reihe = Future.value();

  @override
  State<Standbild> createState() => _StandbildState();
}

class _StandbildState extends State<Standbild> {
  ui.Image? _bild;

  (int, int, double, String?) get _was {
    final a = widget.abend, sz = widget.szene ?? a.plakat.$1;
    return (widget.blatt == null ? a.nr : 100 + a.nr, sz, widget.schlag ?? (widget.szene == null ? a.plakat.$2 : a.film[sz].laenge * 0.5), widget.ton ?? widget.blatt);
  }

  @override
  void initState() {
    super.initState();
    _bild = Standbild._fertig[_was];
    if (_bild == null) {
      Standbild._reihe = Standbild._reihe.then((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 24));
        if (!mounted) return;
        final (_, sz, t, _) = _was;
        final ton = widget.ton, szene = widget.blatt == null ? widget.abend.film[sz] : widget.abend.film[sz].gedreht(widget.blatt!);
        final rec = ui.PictureRecorder(), c = Canvas(rec), film = Filmbild(ton == null ? szene : szene.umgeklebt(szene.karte, szene.pult, ton: ton), schaerfe: 1);
        c.clipRect(Offset.zero & buehne);
        film.male(c, t);
        final p = rec.endRecording(), b = p.toImageSync(buehne.width.round(), buehne.height.round());
        p.dispose();
        film.dispose();
        Standbild._fertig[_was] = b;
        setState(() => _bild = b);
      });
    }
  }

  @override
  Widget build(BuildContext context) => _bild == null ? const ColoredBox(color: Color(0xFF1A100E)) : RawImage(image: _bild, fit: BoxFit.cover);
}

/// Wie schwer es sein darf.
class _Einstellungen extends StatelessWidget {
  const _Einstellungen({required this.breit});
  final bool breit;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), k = context.watch<MetaStore>().kino;
    return MTafelGrund(
      child: Padding(
        padding: EdgeInsets.all(breit ? 24 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.kino_finger, style: s.ueberschrift.copyWith(fontSize: breit ? 28 : 22)),
            const SizedBox(height: 10),
            for (final (i, (titel, text)) in [(l.kino_stufe_1, l.kino_stufe_1_text), (l.kino_stufe_2, l.kino_stufe_2_text), (l.kino_stufe_3, l.kino_stufe_3_text)].indexed)
              Semantics(
                selected: k.stufe == i + 1,
                button: true,
                child: MTipp(
                  key: ValueKey('kino-stufe-${i + 1}'),
                  onTap: () {
                    Klang.instanz.taste(60 + i * 4, art: 'kino', laut: 0.6);
                    k.setze(stufe: i + 1);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    child: Row(
                      children: [
                        Icon(k.stufe == i + 1 ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded, color: k.stufe == i + 1 ? f.akzentHell : f.linieStark, size: 26),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [Text(titel, style: s.text.copyWith(fontSize: breit ? 20 : 17, height: 1.2, fontWeight: FontWeight.w700)), Text(text, style: s.leise.copyWith(fontSize: breit ? 17 : 15, height: 1.25))],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 8),
            SendeSchalter(key: const ValueKey('kino-zuzweit'), titel: l.kino_zuzweit, text: l.kino_zuzweit_text, breit: breit, wert: k.zuZweit, onChanged: (v) => k.setze(zuZweit: v)),
            SendeSchalter(key: const ValueKey('kino-geduld'), titel: l.kino_geduld, text: l.kino_geduld_text, breit: breit, wert: k.geduldig, onChanged: (v) => k.setze(geduldig: v)),
            SendeSchalter(key: const ValueKey('kino-walze'), titel: l.kino_walze, text: l.kino_walze_text, breit: breit, wert: k.selbst, onChanged: (v) => k.setze(selbst: v)),
          ],
        ),
      ),
    );
  }
}

/// Der Restefilm: jeden Tag drei Szenen, die nicht zusammengehören, und so viele mehr, wie man mag.
class _Reste extends StatelessWidget {
  const _Reste({required this.programm, required this.breit, required this.bis, required this.onSpiel});
  final Kinoprogramm programm;
  final bool breit;
  final int bis;
  final void Function(Restefilm film, String? tag) onSpiel;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), k = context.watch<MetaStore>().kino;
    final heute = Nachtkalender.heute, tag = Nachtkalender.kennung(heute);
    final film = bis == 0 ? null : programm.reste(bis: bis, samen: Restefilm.samenFuer(heute));
    return MTafelGrund(
      child: Padding(
        padding: EdgeInsets.all(breit ? 24 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.kino_reste, style: s.ueberschrift.copyWith(fontSize: breit ? 28 : 22)),
            const SizedBox(height: 4),
            Text(film == null ? l.kino_reste_zu : l.kino_reste_text, style: s.leise.copyWith(fontSize: breit ? 18 : 16, height: 1.3)),
            if (film != null) ...[
              const SizedBox(height: 14),
              ExcludeSemantics(
                child: Container(
                  color: const Color(0xFF120A0A),
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
                  child: Row(
                    children: [
                      for (final (a, i) in film.herkunft) Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: AspectRatio(aspectRatio: 4 / 3, child: Standbild(abend: programm.abende[a], szene: i)))),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(l.kino_reste_heute, style: s.marke.copyWith(fontSize: breit ? 17 : 15, color: f.akzentHell)),
              Text(film.titel.text, style: s.titel.copyWith(fontSize: breit ? 34 : 27, height: 1.08, color: const Color(0xFFFFF3D6))),
              if (k.tag(tag.substring(4)) case final n?) Padding(padding: const EdgeInsets.only(top: 6), child: Semantics(label: l.kino_sterne(n), child: Sterne(n, groesse: 26))),
              const SizedBox(height: 14),
              Wrap(
                spacing: 12,
                runSpacing: 10,
                children: [
                  MKnopf(key: const ValueKey('kino-reste'), text: l.kino_reste_los, icon: Icons.play_arrow_rounded, onPressed: () => onSpiel(film, tag)),
                  MKnopf(key: const ValueKey('kino-reste-neu'), text: l.kino_reste_noch, art: MKnopfArt.zweit, icon: Icons.casino_rounded, onPressed: () => onSpiel(programm.reste(bis: bis, samen: math.Random().nextInt(1 << 30)), null)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Das Regal mit den selbst geklebten Filmen.
class _Eigene extends StatelessWidget {
  const _Eigene({required this.programm, required this.breit, required this.bis, required this.onNeu, required this.onOeffnen, required this.onFremd});
  final Kinoprogramm programm;
  final bool breit;
  final int bis;
  final VoidCallback onNeu, onFremd;
  final void Function(String code) onOeffnen;

  Future<void> _wirfWeg(BuildContext context, String code, String titel) async {
    final l = L.of(context), k = context.read<MetaStore>();
    if (await frageKarteikarte(context, titel: l.kino_kleben_loeschen, text: l.kino_kleben_loeschen_frage(titel), ja: l.kino_kleben_loeschen, nein: l.common_back, gefaehrlich: true)) k.kino.vergissEigenen(code);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), k = context.watch<MetaStore>().kino;
    return MTafelGrund(
      child: Padding(
        padding: EdgeInsets.all(breit ? 24 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.kino_kleben, style: s.ueberschrift.copyWith(fontSize: breit ? 28 : 22)),
            const SizedBox(height: 4),
            Text(bis == 0 ? '${l.kino_kleben_karte_text} ${l.kino_kleben_zu}' : l.kino_kleben_karte_text, style: s.leise.copyWith(fontSize: breit ? 18 : 16, height: 1.3)),
            const SizedBox(height: 14),
            for (final code in k.eigene)
              if (Eigenfilm.lies(code, programm) case final f?) _Regalplatz(film: f, programm: programm, breit: breit, onTap: () => onOeffnen(code), onWeg: (titel) => _wirfWeg(context, code, titel)),
            Wrap(
              spacing: 12,
              runSpacing: 10,
              children: [
                if (bis > 0) MKnopf(key: const ValueKey('kino-kleben'), text: l.kino_kleben_neu, icon: Icons.content_cut_rounded, onPressed: onNeu),
                MKnopf(key: const ValueKey('kino-fremd'), text: l.kino_kleben_fremd, art: MKnopfArt.zweit, icon: Icons.mail_rounded, onPressed: onFremd),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Regalplatz extends StatelessWidget {
  const _Regalplatz({required this.film, required this.programm, required this.breit, required this.onTap, required this.onWeg});
  final Eigenfilm film;
  final Kinoprogramm programm;
  final bool breit;
  final VoidCallback onTap;
  final void Function(String titel) onWeg;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), titel = film.titel.isEmpty ? l.kino_kleben_ohne : film.titel;
    final erstes = film.stuecke.first, abend = programm.abende[erstes.abend];
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: const Color(0xFF241513),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6), side: const BorderSide(color: Color(0xFF4A2D22))),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Row(
            children: [
              Padding(padding: const EdgeInsets.all(6), child: SizedBox(width: 74, child: AspectRatio(aspectRatio: 4 / 3, child: Standbild(abend: abend, szene: erstes.szene, ton: Eigenfilm.farbe(erstes, abend.film[erstes.szene]))))),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(titel, style: s.text.copyWith(fontSize: breit ? 20 : 17.5, height: 1.15, fontWeight: FontWeight.w700, color: const Color(0xFFFFF3D6))),
                    Text(l.kino_kleben_stuecke(film.stuecke.length), style: s.leise.copyWith(fontSize: breit ? 17 : 15)),
                  ],
                ),
              ),
              IconButton(onPressed: () => onWeg(titel), tooltip: l.kino_kleben_loeschen, icon: const Icon(Icons.delete_outline_rounded, size: 24), style: IconButton.styleFrom(foregroundColor: const Color(0xFFDCC9A6), minimumSize: const Size.square(MMass.tippflaeche))),
            ],
          ),
        ),
      ),
    );
  }
}

/// Der Filmschrank: jede gespielte Szene noch einmal, mit jedem Blatt.
class _Schrank extends StatelessWidget {
  const _Schrank({required this.programm, required this.breit, required this.bis, required this.onSpiel});
  final Kinoprogramm programm;
  final bool breit;
  final int bis;
  final void Function(int abend, int szene) onSpiel;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context);
    return MTafelGrund(
      child: Padding(
        padding: EdgeInsets.all(breit ? 24 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.kino_schrank, style: s.ueberschrift.copyWith(fontSize: breit ? 28 : 22)),
            const SizedBox(height: 4),
            Text(bis == 0 ? l.kino_schrank_zu : l.kino_schrank_text, style: s.leise.copyWith(fontSize: breit ? 18 : 16, height: 1.3)),
            if (bis > 0) ...[
              const SizedBox(height: 12),
              SizedBox(
                height: 116,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (var a = 0; a < bis && a < programm.abende.length; a++)
                      for (var i = 0; i < programm.abende[a].film.length; i++)
                        Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: Semantics(
                            button: true,
                            label: programm.abende[a].film[i].karte.text,
                            child: Material(
                              color: const Color(0xFF120A0A),
                              clipBehavior: Clip.antiAlias,
                              borderRadius: BorderRadius.circular(5),
                              child: InkWell(key: ValueKey('kino-szene-${a + 1}-${i + 1}'), onTap: () => onSpiel(a, i), child: SizedBox(width: 148, child: Padding(padding: const EdgeInsets.all(5), child: IgnorePointer(child: Standbild(abend: programm.abende[a], szene: i))))),
                            ),
                          ),
                        ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
