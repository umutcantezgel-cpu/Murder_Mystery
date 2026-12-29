import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../ermittlung/bausteine.dart' show ZuKnopf;
import '../kabinett/verschicken.dart' show gibWeiter;
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../stil/stil.dart';
import 'eigenfilm.dart';
import 'kino_seite.dart' show Standbild;
import 'kulissen.dart' show filmtoene;
import 'noten.dart';
import 'programm.dart';
import 'vorstellung.dart' show spieleBlattAn;
import 'walze.dart' show Notenbild;

const _dunkel = Color(0xFF150C0C), _hell = Color(0xFFFFF3D6), _leise = Color(0xFFDCC9A6), _tinte = Color(0xFF2A1B12), _papier = Color(0xFFF1E5C8);

/// Der Klebetisch: Aus Szenen, die schon gelaufen sind, wird ein eigener Film mit eigenen Tafeln. Vorführen kann man ihn
/// selbst oder andere, die einen Link bekommen und raten, welche Musik gemeint war.
class KlebetischSeite extends StatefulWidget {
  const KlebetischSeite({super.key, required this.programm, required this.bis, required this.film, this.code, required this.onVorfuehren, required this.onZu});
  final Kinoprogramm programm;

  /// So viele Abende liegen in der Filmdose.
  final int bis;
  final Eigenfilm film;

  /// Unter welchem Code der Film schon im Regal steht.
  final String? code;
  final void Function(Eigenfilm film) onVorfuehren;
  final VoidCallback onZu;

  @override
  State<KlebetischSeite> createState() => _KlebetischSeiteState();
}

class _KlebetischSeiteState extends State<KlebetischSeite> {
  late Eigenfilm _f = widget.film.kopie();
  late String? _regal = widget.code;
  late final MetaStore _meta = context.read<MetaStore>();
  late final TextEditingController _titel = TextEditingController(text: _f.titel);

  /// Je Stück ein Textfeld. Es wandert mit, wenn das Stück den Platz wechselt.
  final Map<Klebstueck, TextEditingController> _karten = {};
  Timer? _spaeter;

  @override
  void initState() {
    super.initState();
    _meta;
  }

  @override
  void dispose() {
    if (_spaeter?.isActive ?? false) {
      _spaeter!.cancel();
      WidgetsBinding.instance.addPostFrameCallback((_) => _sichere());
    }
    _titel.dispose();
    for (final k in _karten.values) {
      k.dispose();
    }
    super.dispose();
  }

  TextEditingController _karte(Klebstueck s) => _karten[s] ??= TextEditingController(text: s.karte);

  void _sichere() {
    _spaeter?.cancel();
    if (!_f.fertig) return;
    final neu = _f.code;
    if (neu == _regal) return;
    _meta.kino.merkeEigenen(neu, statt: _regal);
    _regal = neu;
  }

  void _aendere(VoidCallback was, {String? ton}) {
    if (ton != null) Klang.instanz.spiele(ton);
    setState(was);
    _spaeter?.cancel();
    _spaeter = Timer(const Duration(milliseconds: 500), _sichere);
  }

  void _dazu(int abend, int szene) {
    if (_f.stuecke.length >= Eigenfilm.hoechstens) return;
    _aendere(() => _f.stuecke.add(Klebstueck(abend, szene, blatt: Eigenfilm.bestes(widget.programm, widget.programm.abende[abend].film[szene]))), ton: 'kino_klebt');
  }

  void _weg(int i) => _aendere(() => _karten.remove(_f.stuecke.removeAt(i)), ton: 'schere');

  void _schiebe(int i, int um) {
    final j = i + um;
    if (j < 0 || j >= _f.stuecke.length) return;
    _aendere(() => _f.stuecke.insert(j, _f.stuecke.removeAt(i)), ton: 'blatt');
  }

  Eigenfilm _gewuerfelt() => Eigenfilm.wuerfle(widget.programm, bis: widget.bis, samen: math.Random().nextInt(1 << 30));

  void _wuerfle() => _aendere(() {
        _f = _gewuerfelt();
        _titel.text = _f.titel;
      }, ton: 'kino_klebt');

  /// Eine neue Tafel aus der Restekiste, passend zum Platz im Film.
  void _wuerfleKarte(int i) {
    final r = widget.programm.kiste, s = _f.stuecke[i];
    final teil = i == 0 ? 'anfang' : (i == _f.stuecke.length - 1 ? 'finale' : 'mitte');
    final t = r.tafel(teil, widget.programm.abende[s.abend].film[s.szene], math.Random()).text;
    _aendere(() => _karte(s).text = s.karte = String.fromCharCodes(t.runes.take(Eigenfilm.karteLang)), ton: 'blatt');
  }

  Future<void> _blattwahl(Klebstueck s) async {
    final neu = await showDialog<String>(context: context, builder: (_) => _Blattwahl(programm: widget.programm, jetzt: s.blatt));
    if (neu != null && mounted) _aendere(() => s.blatt = neu, ton: 'blatt');
  }

  void _vor() {
    _sichere();
    widget.onVorfuehren(_f.kopie());
  }

  void _zu() {
    _sichere();
    widget.onZu();
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), breit = MRahmen.doppelseite(context), rand = MediaQuery.paddingOf(context);
    final voll = _f.stuecke.length >= Eigenfilm.hoechstens;
    final knoepfe = Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        MKnopf(key: const ValueKey('kleben-vor'), text: l.kino_kleben_vor, icon: Icons.play_arrow_rounded, onPressed: _f.fertig ? _vor : null),
        Builder(
          builder: (knopf) => MKnopf(
            key: const ValueKey('kleben-schicken'),
            text: l.kino_kleben_schicken,
            art: MKnopfArt.zweit,
            icon: Icons.send_rounded,
            onPressed: _f.fertig
                ? () {
                    _sichere();
                    unawaited(gibWeiter(knopf, '${l.kino_kleben_gruss(_f.titel.isEmpty ? l.kino_kleben_ohne : _f.titel)}\n${_f.adresse(von: _meta.name ?? '')}', betreff: l.kino_titel));
                  }
                : null,
          ),
        ),
        MKnopf(key: const ValueKey('kleben-wuerfeln'), text: l.kino_kleben_wuerfeln, art: MKnopfArt.leise, icon: Icons.casino_rounded, onPressed: _wuerfle),
      ],
    );
    final streifen = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Feld(key: const ValueKey('kleben-titel'), regler: _titel, hinweis: l.kino_kleben_titel, lang: Eigenfilm.titelLang, stil: s.titel.copyWith(fontSize: breit ? 38 : 28, height: 1.1, color: _hell), onChanged: (t) => _aendere(() => _f.titel = t)),
        const SizedBox(height: 14),
        for (final (i, st) in _f.stuecke.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _Stueck(
              key: ObjectKey(st),
              nr: i,
              von: _f.stuecke.length,
              stueck: st,
              programm: widget.programm,
              regler: _karte(st),
              breit: breit,
              onKarte: (t) => _aendere(() => st.karte = t),
              onWuerfeln: () => _wuerfleKarte(i),
              onBlatt: () => _blattwahl(st),
              onFarbe: () => _aendere(() => st.farbe = st.farbe + 1 >= Eigenfilm.farben.length ? -1 : st.farbe + 1, ton: 'blatt'),
              onGang: () => _aendere(() => st.gang = (st.gang + 1) % Eigenfilm.gaenge, ton: 'kino_an'),
              onHoch: () => _schiebe(i, -1),
              onRunter: () => _schiebe(i, 1),
              onWeg: () => _weg(i),
            ),
          ),
        if (!_f.fertig) Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(l.kino_kleben_leer, style: s.text.copyWith(fontSize: breit ? 20 : 17, height: 1.3, color: _leise))),
        knoepfe,
      ],
    );
    final dose = MTafelGrund(
      child: Padding(
        padding: EdgeInsets.all(breit ? 20 : 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(header: true, child: Text(l.kino_kleben_dose, style: s.ueberschrift.copyWith(fontSize: breit ? 28 : 22))),
            const SizedBox(height: 2),
            Text(voll ? l.kino_kleben_voll : l.kino_kleben_dose_text, style: s.leise.copyWith(fontSize: breit ? 18 : 16, height: 1.3)),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, box) {
                final n = (box.maxWidth / 150).floor().clamp(2, 6), b = (box.maxWidth - (n - 1) * 8) / n;
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var a = 0; a < widget.bis && a < widget.programm.abende.length; a++)
                      for (final (i, sz) in widget.programm.abende[a].film.indexed)
                        Semantics(
                          button: true,
                          label: sz.karte.text,
                          child: Material(
                            color: _dunkel,
                            clipBehavior: Clip.antiAlias,
                            borderRadius: BorderRadius.circular(5),
                            child: InkWell(
                              key: ValueKey('kleben-dose-$a-$i'),
                              onTap: voll ? null : () => _dazu(a, i),
                              child: SizedBox(width: b, child: Padding(padding: const EdgeInsets.all(5), child: Opacity(opacity: voll ? 0.4 : 1, child: IgnorePointer(child: AspectRatio(aspectRatio: 4 / 3, child: Standbild(abend: widget.programm.abende[a], szene: i)))))),
                            ),
                          ),
                        ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
    final kopf = Padding(
      padding: EdgeInsets.only(right: breit ? 90 : 60, bottom: breit ? 18 : 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.kino_titel, style: s.marke.copyWith(fontSize: breit ? 20 : 15, color: f.akzentHell)),
          Semantics(header: true, child: Text(l.kino_kleben, style: s.titel.copyWith(fontSize: breit ? 50 : 34, height: 1.05, color: _hell))),
          const SizedBox(height: 4),
          ConstrainedBox(constraints: const BoxConstraints(maxWidth: 800), child: Text(l.kino_kleben_text, style: s.text.copyWith(fontSize: breit ? 19.5 : 16.5, height: 1.32))),
        ],
      ),
    );
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (weg, _) {
        if (!weg) _zu();
      },
      child: Scaffold(
        backgroundColor: f.grund,
        body: MHintergrund(
          child: Stack(
            children: [
              RollFlaeche(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1480),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(breit ? 48 : 14, rand.top + (breit ? 26 : 12), breit ? 48 : 14, rand.bottom + 36),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          kopf,
                          if (breit)
                            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(flex: 56, child: streifen), const SizedBox(width: 30), Expanded(flex: 44, child: dose)])
                          else ...[streifen, const SizedBox(height: 20), dose],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(top: rand.top + (breit ? 20 : 12), right: rand.right + (breit ? 40 : 18), child: ZuKnopf(onZu: _zu)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ein Textfeld wie auf eine Zwischentafel geschrieben.
class _Feld extends StatelessWidget {
  const _Feld({super.key, required this.regler, required this.hinweis, required this.lang, required this.stil, this.zeilen = 1, required this.onChanged});
  final TextEditingController regler;
  final String hinweis;
  final int lang, zeilen;
  final TextStyle stil;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => TextField(
        controller: regler,
        maxLength: lang,
        minLines: 1,
        maxLines: zeilen,
        style: stil,
        textCapitalization: TextCapitalization.sentences,
        textInputAction: TextInputAction.done,
        cursorColor: const Color(0xFFDFAE4C),
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: hinweis,
          hintStyle: stil.copyWith(color: stil.color!.withValues(alpha: 0.5)),
          counterText: '',
          isDense: true,
          filled: true,
          fillColor: const Color(0xFF0D0606),
          contentPadding: const EdgeInsets.fromLTRB(12, 11, 12, 10),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: const BorderSide(color: Color(0x66DCC9A6))),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: const BorderSide(color: Color(0x66DCC9A6))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: const BorderSide(color: Color(0xFFDFAE4C), width: 2)),
        ),
      );
}

/// Ein Stück auf dem Klebetisch: das Bild zwischen den Löchern, daneben die Tafel und was dazu gehört.
class _Stueck extends StatelessWidget {
  const _Stueck({
    super.key,
    required this.nr,
    required this.von,
    required this.stueck,
    required this.programm,
    required this.regler,
    required this.breit,
    required this.onKarte,
    required this.onWuerfeln,
    required this.onBlatt,
    required this.onFarbe,
    required this.onGang,
    required this.onHoch,
    required this.onRunter,
    required this.onWeg,
  });
  final int nr, von;
  final Klebstueck stueck;
  final Kinoprogramm programm;
  final TextEditingController regler;
  final bool breit;
  final ValueChanged<String> onKarte;
  final VoidCallback onWuerfeln, onBlatt, onFarbe, onGang, onHoch, onRunter, onWeg;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), abend = programm.abende[stueck.abend], szene = abend.film[stueck.szene];
    final farbe = Eigenfilm.farbe(stueck, szene), ton = filmtoene[farbe]!;
    final bild = CustomPaint(
      painter: const _Loecher(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 4),
        child: AspectRatio(aspectRatio: 4 / 3, child: Semantics(image: true, label: szene.karte.text, child: Standbild(key: ValueKey(farbe), abend: abend, szene: stueck.szene, ton: farbe))),
      ),
    );
    IconButton knopf(IconData i, String name, VoidCallback? was, String id) => IconButton(key: ValueKey('kleben-$id-$nr'), onPressed: was, icon: Icon(i, size: 24), tooltip: name, style: IconButton.styleFrom(foregroundColor: _leise, disabledForegroundColor: _leise.withValues(alpha: 0.25), minimumSize: const Size.square(MMass.tippflaeche)));
    final ordnen = [
      knopf(Icons.keyboard_arrow_up_rounded, l.kino_kleben_hoch, nr > 0 ? onHoch : null, 'hoch'),
      knopf(Icons.keyboard_arrow_down_rounded, l.kino_kleben_runter, nr < von - 1 ? onRunter : null, 'runter'),
      knopf(Icons.close_rounded, l.kino_kleben_weg, onWeg, 'weg'),
    ];
    final feld = Row(
      children: [
        Expanded(child: _Feld(key: ValueKey('kleben-karte-$nr'), regler: regler, hinweis: l.kino_kleben_karte, lang: Eigenfilm.karteLang, zeilen: 3, stil: s.text.copyWith(fontSize: breit ? 19 : 17, height: 1.25, color: _hell), onChanged: onKarte)),
        knopf(Icons.casino_rounded, l.kino_kleben_tafel, onWuerfeln, 'tafel'),
      ],
    );
    final griffe = Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _Griff(key: ValueKey('kleben-blatt-$nr'), name: '${l.kino_kleben_musik}: ${programm.blaetter[stueck.blatt]!.titel.text}', text: programm.blaetter[stueck.blatt]!.titel.text, vorn: const Icon(Icons.music_note_rounded, size: 20, color: Color(0xFFDFAE4C)), onTap: onBlatt),
        _Griff(
          key: ValueKey('kleben-farbe-$nr'),
          name: l.kino_kleben_farbe,
          text: l.kino_kleben_farbe,
          vorn: Container(width: 20, height: 20, decoration: BoxDecoration(color: ton.hell, shape: BoxShape.circle, border: Border.all(color: ton.rand, width: 4))),
          onTap: onFarbe,
        ),
        _Griff(
          key: ValueKey('kleben-gang-$nr'),
          name: '${l.kino_kurbel}: ${_gang(l)}',
          text: _gang(l),
          vorn: Icon(switch (stueck.gang) { 0 => Icons.slow_motion_video_rounded, 2 => Icons.fast_forward_rounded, 3 => Icons.trending_up_rounded, _ => Icons.speed_rounded }, size: 20, color: const Color(0xFFDFAE4C)),
          onTap: onGang,
        ),
      ],
    );
    final zahl = Text('${nr + 1}', style: s.titel.copyWith(fontSize: breit ? 34 : 28, height: 1, color: const Color(0xFFC9923C)));
    return DecoratedBox(
      decoration: BoxDecoration(color: const Color(0xFF241513), borderRadius: BorderRadius.circular(6), border: Border.all(color: const Color(0xFF4A2D22))),
      child: Padding(
        padding: EdgeInsets.all(breit ? 12 : 9),
        child: breit
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 30, child: zahl),
                  SizedBox(width: 214, child: bild),
                  const SizedBox(width: 14),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [feld, const SizedBox(height: 10), griffe])),
                  Column(children: ordnen),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(children: [SizedBox(width: 26, child: zahl), SizedBox(width: 150, child: bild), const Spacer(), ...ordnen]),
                  const SizedBox(height: 8),
                  feld,
                  const SizedBox(height: 8),
                  griffe,
                ],
              ),
      ),
    );
  }

  String _gang(L l) => switch (stueck.gang) { 0 => l.kino_kleben_gang_0, 2 => l.kino_kleben_gang_2, 3 => l.kino_kleben_gang_3, _ => l.kino_kleben_gang_1 };
}

class _Griff extends StatelessWidget {
  const _Griff({super.key, required this.name, required this.text, required this.vorn, required this.onTap});
  final String name, text;
  final Widget vorn;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: name,
        excludeSemantics: true,
        onTap: onTap,
        child: Material(
          color: const Color(0xFF35201A),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6), side: const BorderSide(color: Color(0xFF6A4632))),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: MMass.tippflaeche, minWidth: MMass.tippflaeche),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                child: Row(mainAxisSize: MainAxisSize.min, spacing: 8, children: [vorn, Flexible(child: Text(text, maxLines: 2, overflow: TextOverflow.ellipsis, style: MSchrift.von(context).text.copyWith(fontSize: 16.5, height: 1.1, color: _hell)))]),
              ),
            ),
          ),
        ),
      );
}

/// Die Löcher links und rechts am Filmstreifen.
class _Loecher extends CustomPainter {
  const _Loecher();

  @override
  void paint(Canvas c, Size g) {
    c.drawRRect(RRect.fromRectAndRadius(Offset.zero & g, const Radius.circular(3)), Paint()..color = const Color(0xFF080404));
    final p = Paint()..color = const Color(0xFFBFA77A);
    final n = (g.height / 17).floor(), je = g.height / n;
    for (var i = 0; i < n; i++) {
      for (final x in [7.5, g.width - 7.5]) {
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x, (i + 0.5) * je), width: 7, height: 9), const Radius.circular(2)), p);
      }
    }
  }

  @override
  bool shouldRepaint(_Loecher alt) => false;
}

/// Alle Notenblätter zum Aussuchen, jedes lässt sich anspielen.
class _Blattwahl extends StatelessWidget {
  const _Blattwahl({required this.programm, required this.jetzt});
  final Kinoprogramm programm;
  final String jetzt;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context);
    Widget zeile(Blatt b) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Material(
            color: b.id == jetzt ? const Color(0xFFFFE9B0) : _papier,
            borderRadius: BorderRadius.circular(5),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: ValueKey('blatt-${b.id}'),
              autofocus: b.id == jetzt,
              onTap: () => Navigator.of(context).pop(b.id),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 7, 2, 7),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(b.titel.text, style: s.ueberschrift.copyWith(fontSize: 19, height: 1.1, color: _tinte)),
                          Text(b.passt.map(programm.worte.stimmung).join(', '), style: s.text.copyWith(fontSize: 15.5, height: 1.2, color: const Color(0xFF6A5238))),
                        ],
                      ),
                    ),
                    ExcludeSemantics(child: CustomPaint(size: const Size(92, 32), painter: Notenbild(b, _tinte))),
                    IconButton(onPressed: () => spieleBlattAn(b), tooltip: l.kino_anspielen, icon: const Icon(Icons.music_note_rounded, size: 26), style: IconButton.styleFrom(foregroundColor: const Color(0xFFB4281C), minimumSize: const Size.square(MMass.tippflaeche))),
                  ],
                ),
              ),
            ),
          ),
        );
    return MKarteikartenDialog(
      titel: l.kino_kleben_musik,
      text: l.kino_kleben_musik_text,
      hoechstBreite: 620,
      inhalt: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [for (final b in programm.blaetter.values) zeile(b)]),
      aktionen: [MKnopf(text: l.common_back, art: MKnopfArt.leise, onPressed: () => Navigator.of(context).pop())],
    );
  }
}
