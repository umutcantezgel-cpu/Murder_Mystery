import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../l10n/lookup.dart';
import '../party/datei_knopf.dart';
import '../stil/stil.dart';
import 'bild/geheimzeichen.dart';
import 'bild/kleinteile.dart';
import 'handbuch.dart';
import 'haus.dart';
import 'im_buch/bilder.dart' show Mauseplan, uhrversatz;
import 'im_buch/regeln.dart' show ladensatz;
import 'schrank.dart';
import 'vorrat.dart';
import 'werk.dart';
import 'werke/glocke.dart';
import 'werke/kommode.dart';
import 'werke/mosaik.dart';
import 'werke/papagei.dart';
import 'werke/schnuere.dart';
import 'werke/wetterhaus.dart';

/// Bietet das Heft zu [auflage] zum Drucken oder Verschicken an. [papagei] ist die Sprache des Schranks, wenn es eine andere ist.
class Druckknopf extends StatelessWidget {
  const Druckknopf({super.key, required this.auflage, required this.vorrat, this.papagei});
  final int auflage;
  final Unruhvorrat vorrat;
  final String? papagei;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), breit = MRahmen.doppelseite(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.unruh_druck_oder, style: MSchrift.von(context).text.copyWith(fontSize: breit ? 20 : 17, height: 1.35)),
        const SizedBox(height: 10),
        DateiKnopf(
          key: ValueKey('unruh-druck-$auflage'),
          text: l.unruh_druck_knopf,
          datei: l.unruh_druck_name(auflage),
          icon: Icons.print_rounded,
          bauen: () async => (await Handbuchdruck.laden(buch: Handbuch(auflage), vorrat: vorrat, papagei: vorrat.papagei(papagei ?? vorrat.sprache), l: l)).datei(),
        ),
      ],
    );
  }
}

/// Das Handbuch auf Papier: ein Umschlag und je Mechanismus ein Blatt, damit mehrere Leute es unter sich aufteilen können.
/// Bildschirm und Papier lesen dieselben Regeln aus [Handbuch]; hier steht nur der Satz.
class Handbuchdruck {
  Handbuchdruck._(this.buch, this.vorrat, this.papagei, this.l, this._plakat, this._text, this._fett, this._hand);

  static Future<Handbuchdruck> laden({required Handbuch buch, required Unruhvorrat vorrat, required List<String> papagei, required L l, AssetBundle? bundle}) async {
    Future<pw.Font> schrift(String name) async => pw.Font.ttf(await (bundle ?? rootBundle).load('assets/fonts/$name.ttf'));
    final [plakat, text, fett, hand] = await [for (final n in const ['Plakat-Druck', 'AlegreyaSans-Medium', 'AlegreyaSans-ExtraBold', 'Caveat-Variabel']) schrift(n)].wait;
    return Handbuchdruck._(buch, vorrat, papagei, l, plakat, text, fett, hand);
  }

  final Handbuch buch;
  final Unruhvorrat vorrat;
  final List<String> papagei;
  final L l;
  final pw.Font _plakat, _text, _fett, _hand;

  static const _tinte = PdfColor.fromInt(0xFF2A211B), _leise = PdfColor.fromInt(0xFF6B5F55), _rot = PdfColor.fromInt(0xFFB3202A), _blau = PdfColor.fromInt(0xFF27457F);
  static const _linie = PdfColor.fromInt(0xFFB9AFA4), _hell = PdfColor.fromInt(0xFFF1EDE6);
  static const _format = PdfPageFormat.a4;
  static const _rand = pw.EdgeInsets.fromLTRB(48, 44, 48, 36);
  static double get breite => _format.width - _rand.horizontal;

  /// So hoch darf ein Blatt werden, darunter steht die Fußzeile. Was höher ist, wird kleiner gesetzt: Der Satz ließe es sonst weg.
  static double get hoehe => _format.height - _rand.vertical - 14;

  pw.TextStyle _s(double g, {bool fett = false, PdfColor farbe = _tinte}) => pw.TextStyle(font: fett ? _fett : _text, fontSize: g, color: farbe, lineSpacing: 1.5);
  pw.TextStyle _titel(double g, {PdfColor farbe = _tinte}) => pw.TextStyle(font: _plakat, fontSize: g, color: farbe, letterSpacing: 0.4);

  /// Was in diesem Heft steht. Zu einer Auflage aus dem Haus nur, was ihre vier Schränke brauchen, sonst alles.
  /// Hebel und Rohrpost gehen nicht auf Papier: Dafür müssen zwei Geräte verbunden sein.
  List<Werk> get inhalt {
    final plaene = Bauplan.haus.where((p) => p.auflage == buch.auflage);
    if (plaene.isEmpty) return [for (final w in Werk.values) if (!w.zuZweit) w];
    final da = {for (final p in plaene) for (final f in Schrank(p, 0, verbunden: false).faecher) f.werk};
    return [for (final w in Werk.values) if (da.contains(w)) w];
  }

  String get titel => l.unruh_druck_name(buch.auflage);

  Future<FertigeDatei> datei() async {
    final doc = pw.Document(title: titel, author: 'Mordakte', theme: pw.ThemeData.withFont(base: _text, bold: _fett));
    final blaetter = [
      await umschlag(),
      for (final w in inhalt) pw.FittedBox(fit: pw.BoxFit.scaleDown, alignment: pw.Alignment.topLeft, child: pw.SizedBox(width: breite, child: await blatt(w))),
    ];
    for (final (seite, blatt) in blaetter.indexed) {
      doc.addPage(pw.Page(pageFormat: _format, margin: _rand, build: (_) => pw.Column(children: [pw.Expanded(child: blatt), _fuss(seite + 1)])));
    }
    return (name: '${l.unruh_handbuch.toLowerCase().replaceAll(' ', '-')}-${buch.auflage}.pdf', bytes: await doc.save());
  }

  pw.Widget _fuss(int seite) => pw.Row(
    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
    children: [pw.Text('${l.unruh_titel} · $titel', style: _s(9.5, farbe: _leise)), pw.Text(l.unruh_druck_seite(seite), style: _s(9.5, farbe: _leise))],
  );

  /// Zeichnet dasselbe Bild wie am Schirm, dreimal so fein und auf weißem Grund.
  Future<pw.Widget> _bild(double b, double h, void Function(Canvas c, Size s) male) async {
    const fein = 3.0;
    final aufnahme = ui.PictureRecorder(), groesse = Size(b, h);
    male(
      Canvas(aufnahme)
        ..scale(fein)
        ..drawRect(Offset.zero & groesse, Paint()..color = const Color(0xFFFFFFFF)),
      groesse,
    );
    final film = aufnahme.endRecording(), bild = await film.toImage((b * fein).ceil(), (h * fein).ceil());
    try {
      final daten = (await bild.toByteData())!;
      return pw.Image(pw.RawImage(bytes: daten.buffer.asUint8List(), width: bild.width, height: bild.height), width: b, height: h);
    } finally {
      bild.dispose();
      film.dispose();
    }
  }

  Future<List<pw.Widget>> _bilder(int n, double b, double h, void Function(Canvas c, Size s, int i) male) async => [for (var i = 0; i < n; i++) await _bild(b, h, (c, s) => male(c, s, i))];

  // ───────────────────────── Umschlag ─────────────────────────

  Future<pw.Widget> umschlag() async {
    final tiere = await _bilder(Wappentier.values.length, 74, 74, (c, s, i) => maleWappentier(c, Offset.zero & s, Wappentier.values[i], tinte: const Color(0xFF2A211B)));
    final nummern = [for (final (i, p) in Bauplan.haus.indexed) if (p.auflage == buch.auflage) i + 1];
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 14),
      child: pw.Container(
        padding: const pw.EdgeInsets.all(5),
        decoration: pw.BoxDecoration(border: pw.Border.all(color: _tinte, width: 3)),
        child: pw.Container(
          padding: const pw.EdgeInsets.fromLTRB(34, 30, 34, 26),
          decoration: pw.BoxDecoration(border: pw.Border.all(color: _tinte, width: 0.8)),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              pw.Text(l.unruh_titel, textAlign: pw.TextAlign.center, style: _titel(24, farbe: _rot)),
              pw.SizedBox(height: 4),
              pw.FittedBox(child: pw.Text(l.unruh_handbuch, style: _titel(82))),
              pw.Text(l.unruh_druck_von, textAlign: pw.TextAlign.center, style: pw.TextStyle(font: _hand, fontSize: 22, color: _blau)),
              pw.SizedBox(height: 18),
              pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly, children: tiere),
              pw.SizedBox(height: 18),
              pw.Center(
                child: pw.Container(
                  padding: const pw.EdgeInsets.fromLTRB(34, 8, 34, 10),
                  decoration: pw.BoxDecoration(border: pw.Border.all(color: _rot, width: 2.5), borderRadius: pw.BorderRadius.circular(8)),
                  child: pw.Column(
                    children: [
                      pw.Text(l.unruh_auflage, style: _titel(20)),
                      pw.Text('${buch.auflage}', style: _titel(66, farbe: _rot)),
                      if (nummern.isNotEmpty) pw.Text(l.unruh_druck_haus(nummern.first, nummern.last), style: _s(12.5)),
                    ],
                  ),
                ),
              ),
              pw.SizedBox(height: 20),
              for (final (i, t) in [l.unruh_druck_1, l.unruh_druck_2, l.unruh_druck_3].indexed) _regel(i + 1, null, t, 13.5),
              pw.Spacer(),
              pw.Container(height: 0.8, color: _linie),
              pw.SizedBox(height: 10),
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  for (var s = 0; s < 2; s++)
                    pw.Expanded(
                      child: pw.Padding(
                        padding: pw.EdgeInsets.only(left: s * 24),
                        child: pw.Column(
                          children: [
                            for (final (i, w) in inhalt.indexed)
                              if (i ~/ ((inhalt.length + 1) ~/ 2) == s)
                                pw.Padding(
                                  padding: const pw.EdgeInsets.symmetric(vertical: 2),
                                  child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [pw.Text(vorrat.buchtitel(w), style: _s(12.5)), pw.Text('${i + 2}', style: _titel(12.5, farbe: _rot))]),
                                ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ───────────────────────── Bausteine ─────────────────────────

  /// Ein Blatt mit Überschrift und dem Satz, den Wilhelmine an den Rand geschrieben hat.
  Future<pw.Widget> blatt(Werk w) async => pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.stretch,
    children: [
      pw.Text(vorrat.buchtitel(w), style: _titel(38)),
      pw.SizedBox(height: 2),
      pw.Text(vorrat.buchtext(w), style: pw.TextStyle(font: _hand, fontSize: 18, color: _blau, lineSpacing: 1)),
      pw.SizedBox(height: 8),
      pw.Container(height: 1.6, color: _tinte),
      pw.SizedBox(height: 14),
      ...await _inhalt(w),
    ],
  );

  pw.Widget _zwischen(String text) => pw.Padding(padding: const pw.EdgeInsets.only(top: 12, bottom: 5), child: pw.Text(text, style: _titel(17)));

  pw.Widget _regel(int nr, String? wenn, String dann, double g) => pw.Padding(
    padding: pw.EdgeInsets.symmetric(vertical: g * 0.27),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(width: g * 1.7, child: pw.Text('$nr', style: _titel(g * 1.2, farbe: _rot))),
        pw.Expanded(
          child: pw.RichText(
            text: pw.TextSpan(style: _s(g), children: [if (wenn != null) pw.TextSpan(text: '$wenn: ', style: _s(g, fett: true)), pw.TextSpan(text: dann)]),
          ),
        ),
      ],
    ),
  );

  pw.Widget _feld(pw.Widget kind, {pw.EdgeInsets innen = const pw.EdgeInsets.all(8), PdfColor? grund}) => pw.Container(
    padding: innen,
    alignment: pw.Alignment.center,
    decoration: pw.BoxDecoration(color: grund, border: pw.Border.all(color: _linie, width: 0.8), borderRadius: pw.BorderRadius.circular(5)),
    child: kind,
  );

  pw.Widget _gitter(int spalten, List<pw.Widget> kinder, {double abstand = 10}) => pw.Column(
    children: [
      for (var i = 0; i < kinder.length; i += spalten)
        pw.Padding(
          padding: pw.EdgeInsets.only(bottom: abstand),
          child: pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              for (var k = 0; k < spalten; k++) ...[
                if (k > 0) pw.SizedBox(width: abstand),
                pw.Expanded(child: i + k < kinder.length ? kinder[i + k] : pw.SizedBox()),
              ],
            ],
          ),
        ),
    ],
  );

  /// Kästchen zum Ankreuzen, damit man sich auf dem Blatt etwas merken kann.
  pw.Widget _merken(String text) => pw.Row(
    children: [
      pw.Text(text, style: _s(11, farbe: _leise)),
      for (var i = 1; i <= Kommodenbuch.laden; i++)
        pw.Container(
          width: 22,
          height: 22,
          margin: const pw.EdgeInsets.only(left: 6),
          alignment: pw.Alignment.center,
          decoration: pw.BoxDecoration(border: pw.Border.all(color: _linie), shape: pw.BoxShape.circle),
          child: pw.Text('$i', style: _s(12)),
        ),
    ],
  );

  // ───────────────────────── Die Blätter ─────────────────────────

  Future<List<pw.Widget>> _inhalt(Werk w) async => switch (w) {
    Werk.schnuere => _schnuere(),
    Werk.zeichen => await _zeichen(),
    Werk.papagei => _papagei(),
    Werk.glocke => await _glocke(),
    Werk.maus => [_gitter(2, [for (final b in await _bilder(buch.maus.gaenge.length, 190, 190, (c, s, i) => _eingerueckt(c, s, (s) => Mauseplan(buch.maus.gaenge[i]).paint(c, s)))) pw.Center(child: b)], abstand: 12)],
    Werk.ahnen => _ahnen(),
    Werk.kommode => _kommode(),
    Werk.mosaik => await _mosaik(),
    Werk.spieluhr => await _spieluhr(),
    Werk.wetterhaus => await _wetterhaus(),
    Werk.hebel || Werk.rohrpost => const [],
  };

  /// Die Außenwand ist so dick, dass sie sonst am Bildrand abgeschnitten wäre.
  static void _eingerueckt(Canvas c, Size s, void Function(Size s) male) {
    c.translate(3, 3);
    male(Size(s.width - 6, s.height - 6));
  }

  List<pw.Widget> _schnuere() => [
    for (var n = Schnurbuch.wenigste; n <= Schnurbuch.meiste; n++) ...[
      _zwischen(l.unruh_schnuere(n)),
      for (final (i, r) in buch.schnuere.regeln[n]!.indexed) _regel(i + 1, vorrat.frage(r.wenn), vorrat.zieh(r), 13),
    ],
  ];

  Future<List<pw.Widget>> _zeichen() async {
    const g = 62.0;
    final da = {for (final r in buch.zeichen.reihen) ...r}.toList(), bilder = {for (final z in da) z: await _bild(g, g, (c, s) => maleZeichen(c, (Offset.zero & s).deflate(5), z, const Color(0xFF2A211B)))};
    return [
      pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          for (final reihe in buch.zeichen.reihen)
            pw.Container(
              padding: const pw.EdgeInsets.all(6),
              decoration: pw.BoxDecoration(border: pw.Border.all(color: _tinte, width: 1.2), borderRadius: pw.BorderRadius.circular(8)),
              child: pw.Column(children: [for (final z in reihe) pw.Padding(padding: const pw.EdgeInsets.symmetric(vertical: 7), child: bilder[z])]),
            ),
        ],
      ),
    ];
  }

  List<pw.Widget> _papagei() {
    final b = buch.papagei;
    pw.Widget platz(int wo) => pw.Column(
      mainAxisSize: pw.MainAxisSize.min,
      children: [
        for (var z = 0; z < 3; z++)
          pw.Row(
            mainAxisSize: pw.MainAxisSize.min,
            children: [
              for (var s = 0; s < 2; s++)
                pw.Container(width: 8, height: 5.5, decoration: pw.BoxDecoration(color: z * 2 + s == wo ? _rot : null, border: pw.Border.all(color: z * 2 + s == wo ? _rot : _leise, width: 0.6))),
            ],
          ),
      ],
    );
    return [
      pw.Text(l.unruh_papagei_erst, style: _titel(16)),
      pw.Text(l.unruh_druck_platz, style: _s(10.5, farbe: _leise)),
      pw.SizedBox(height: 5),
      for (var z = 0; z < Papageienbuch.woerter; z += 7)
        pw.Row(
          children: [
            for (var i = z; i < z + 7; i++)
              pw.SizedBox(width: breite / 7, height: 22, child: pw.Row(children: [platz(b.platz[i]), pw.SizedBox(width: 5), pw.Text(papagei[i], style: _s(papagei[i].length > 8 ? 9.5 : 11.5, fett: true))])),
          ],
        ),
      pw.SizedBox(height: 5),
      pw.Text(l.unruh_papagei_dann, style: _titel(16)),
      pw.Text(l.unruh_druck_reihe, style: _s(10.5, farbe: _leise)),
      pw.SizedBox(height: 4),
      for (var i = 0; i < Papageienbuch.woerter; i++)
        pw.Container(
          height: 15.3,
          color: i.isEven ? _hell : null,
          padding: const pw.EdgeInsets.symmetric(horizontal: 5),
          child: pw.Row(
            children: [
              pw.SizedBox(width: 58, child: pw.Text(papagei[i], style: _s(11, fett: true, farbe: _rot))),
              pw.Text(b.reihen[i].map((w) => papagei[w]).join('  ·  '), style: _s(10.5)),
            ],
          ),
        ),
    ];
  }

  Future<List<pw.Widget>> _glocke() async {
    final bilder = await _bilder(Glockenbuch.bilder, 64, 64, (c, s, i) => maleFensterbild(c, Offset.zero & s, i, const Color(0xFF27457F)));
    return [
      for (final (i, r) in buch.glocke.regeln.indexed) _regel(i + 1, vorrat.frage(r.wenn), vorrat.glocke(halten: r.halten), 15),
      pw.SizedBox(height: 14),
      _zwischen(l.unruh_fenster),
      pw.SizedBox(height: 4),
      _gitter(4, [
        for (final (i, b) in bilder.indexed) _feld(pw.Column(children: [b, pw.SizedBox(height: 6), pw.Text('${buch.glocke.ziffern[i]}', style: _titel(44, farbe: _rot)), pw.Text(vorrat.wort('fensterbild', i), style: _s(11, farbe: _leise))])),
      ]),
    ];
  }

  List<pw.Widget> _ahnen() => [
    for (final (i, a) in buch.ahnen.leute.indexed)
      pw.Container(
        padding: const pw.EdgeInsets.symmetric(vertical: 9),
        decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: _linie, width: 0.8))),
        child: pw.Row(
          children: [
            pw.SizedBox(width: 40, child: pw.Text('${i + 1}', style: _titel(32, farbe: _rot))),
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(vorrat.name(a), style: _titel(17)),
                  pw.SizedBox(height: 2),
                  pw.Text([for (final (was, teil) in vorrat.merkmale(a)) '$was: $teil'].join('     '), style: _s(13.5)),
                ],
              ),
            ),
          ],
        ),
      ),
  ];

  List<pw.Widget> _kommode() => [
    for (var zug = 0; zug < Kommodenbuch.zuege; zug++) ...[
      _zwischen(l.unruh_zug(zug + 1)),
      for (final (i, r) in buch.kommode.regeln[zug].indexed) _regel(i + 1, l.unruh_zeigt(i + 1), ladensatz(l, r), 12.5),
      if (zug < Kommodenbuch.zuege - 1)
        pw.Padding(
          padding: const pw.EdgeInsets.only(top: 3),
          child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [_merken(l.unruh_merk_platz), _merken(l.unruh_merk_nummer)]),
        ),
    ],
  ];

  Future<List<pw.Widget>> _mosaik() async {
    const g = 150.0;
    final b = buch.mosaik;
    final bilder = await _bilder(Musterbuch.anzahl, g, g, (c, s, i) {
      const k = g / 3;
      for (var n = 0; n < Musterbuch.kacheln; n++) {
        maleKachel(c, Rect.fromLTWH(n % 3 * k, n ~/ 3 * k, k, k).deflate(k * 0.03), b.bilder[i].arten[n], b.bilder[i].drehung[n].toDouble());
      }
    });
    return [
      _gitter(2, [for (final (i, bild) in bilder.indexed) _feld(pw.Column(children: [pw.Text(vorrat.wort('muster', b.name[i]), style: _titel(17)), pw.SizedBox(height: 6), bild]))]),
    ];
  }

  Future<List<pw.Widget>> _spieluhr() async {
    final b = buch.lieder;
    final bilder = await _bilder(b.lieder.length, 200, 84, (c, s, i) => maleLied(c, Offset.zero & s, b.lieder[i], linie: const Color(0xFFB9AFA4), punkt: const Color(0xFF2A211B)));
    return [
      _gitter(2, [for (final (i, bild) in bilder.indexed) _feld(pw.Column(children: [bild, pw.SizedBox(height: 6), pw.Text(vorrat.wort('tier', b.tiere[i]), style: _titel(20, farbe: _rot))]))]),
    ];
  }

  Future<List<pw.Widget>> _wetterhaus() async {
    final b = buch.wetter;
    final figuren = await _bilder(Wetterbuch.figuren, 56, 76, (c, s, i) => maleWetterfigur(c, Offset.zero & s, i));
    final monde = await _bilder(Wetterbuch.monde, 46, 46, (c, s, i) {
      c.drawCircle(s.center(Offset.zero), s.width / 2, Paint()..color = const Color(0xFF14233F));
      maleMond(c, (Offset.zero & s).deflate(8), i, const Color(0xFFFFE9AE));
    });
    pw.Widget zelle(pw.Widget kind) => pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Center(child: kind));
    return [
      pw.Table(
        border: const pw.TableBorder(horizontalInside: pw.BorderSide(color: _linie, width: 0.8), verticalInside: pw.BorderSide(color: _linie, width: 0.8)),
        defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
        children: [
          pw.TableRow(children: [pw.SizedBox(), for (final (i, f) in figuren.indexed) zelle(pw.Column(children: [f, pw.SizedBox(height: 4), pw.Text(vorrat.wort('figur', i), textAlign: pw.TextAlign.center, style: _s(11, farbe: _leise))]))]),
          for (final (m, mond) in monde.indexed)
            pw.TableRow(
              children: [
                zelle(pw.Column(children: [mond, pw.SizedBox(height: 3), pw.Text(vorrat.wort('mond', m), textAlign: pw.TextAlign.center, style: _s(11, farbe: _leise))])),
                for (var f = 0; f < Wetterbuch.figuren; f++) zelle(pw.Text('${b.tafel[m][f]}', style: _titel(32))),
              ],
            ),
        ],
      ),
      pw.SizedBox(height: 8),
      _zwischen(l.unruh_tage),
      _gitter(4, [
        for (var t = 0; t < 7; t++)
          pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [pw.Text(vorrat.wort('wochentag', t), style: _titel(15)), pw.Text(uhrversatz(l, b.versatz[t]), style: _s(12, farbe: b.versatz[t] == 0 ? _leise : _rot))]),
      ]),
    ];
  }

  /// Wie hoch [w] auf dem Blatt wird, zum Prüfen.
  double gemessen(pw.Widget w) {
    final doc = pw.Document(theme: pw.ThemeData.withFont(base: _text, bold: _fett));
    w.layout(pw.Context(document: doc.document).inheritFromAll([doc.theme!]), pw.BoxConstraints(maxWidth: breite), parentUsesSize: true);
    return w.box!.height;
  }
}
