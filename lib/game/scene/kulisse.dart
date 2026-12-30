import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart';

import '../../stil/schonung.dart';
import '../iso_math.dart';
import 'hafen_bauten.dart';
import 'iso_pen.dart';
import 'kulisse_alpen.dart';
import 'kulisse_altstadt.dart';
import 'kulisse_bergbahn.dart';
import 'kulisse_burg.dart';
import 'kulisse_fels.dart';
import 'kulisse_freibad.dart';
import 'kulisse_hoehe.dart';
import 'kulisse_kolonie.dart';
import 'kulisse_hafen.dart';
import 'kulisse_meer.dart';
import 'kulisse_moor.dart';
import 'kulisse_schloss.dart';
import 'kulisse_sendehoehe.dart';
import 'kulisse_tal.dart';
import 'laub.dart';
import 'lighting.dart';
import 'palette.dart';
import 'palme.dart';
import 'prop_painter.dart';
import 'stempel.dart';
import 'verteiler.dart';
import 'vorrat.dart';
import 'zug.dart';

/// Ein gebackenes Bildstück der Kulisse in Welt-Bildkoordinaten. Das Bild ist
/// rundum etwas größer als [dst] ([quelle] ist der Ausschnitt darin): So
/// mischt die Glättung an den Stößen Nachbarpixel statt Leere hinein.
class KulissenStueck {
  final Rect dst, quelle;
  final Image? _bild;
  final Picture? ersatz;

  /// Im Browser entsteht das Stück in kleinen Quadraten, wenn sie gebraucht werden (siehe [Schonung]). Sie bleiben einzeln:
  /// Wirft der Browser ein großes Bild aus dem Speicher, das aus ihnen gelegt ist, malt er sie danach alle auf einmal neu.
  final List<Ausschnitt> _teile;

  KulissenStueck(this.dst, this.quelle, this._bild, this.ersatz) : _teile = const [];

  KulissenStueck.spaet(this._teile) : dst = _teile.map((t) => t.dst).reduce((a, b) => a.expandToInclude(b)), quelle = Rect.zero, _bild = null, ersatz = null;

  /// Die Quadrate in [feld], die noch fehlen.
  Iterable<Ausschnitt> fehlende(Rect feld) => _teile.where((t) => t.wartet && t.dst.overlaps(feld));

  void zeichne(Canvas c, Rect cull, Paint p) {
    if (_bild case final b?) {
      c.drawImageRect(b, quelle, dst, p);
    } else if (_teile.isNotEmpty) {
      for (final t in _teile) {
        if (t.dst.overlaps(cull)) t.zeichne(c, p);
      }
    } else if (ersatz case final e?) {
      c.save();
      c.clipRect(dst);
      c.drawPicture(e);
      c.restore();
    }
  }

  void dispose() {
    for (final t in _teile) {
      t.dispose();
    }
    _bild?.dispose();
    ersatz?.dispose();
  }
}

/// Kulisse rund um die Karte (M4, nur Darstellung): Gelände, Bäume, Gleise
/// oder Straße je nach Akte (`theme.backdrop`).
///
/// - Sie liegt unter der Karte und wird einmal in Bildstücke gebacken.
/// - Zum Rand hin läuft sie weich in den Hintergrund aus.
/// - Hohe Dinge stehen nur hinter oder neben der Karte, nie davor. So verdecken
///   sie keine Figur und keinen Fundort.
/// - Alles hängt nur von der Karte ab, nie vom Spielstand oder vom Täterpfad.
class Kulisse {
  Kulisse._(this.stuecke, this.lichter, this.baeume, this.meer, this.moor, this.sender, this.bergbahn, this.schloss, this.hafen);

  final List<KulissenStueck> stuecke;

  /// Laternen der Kulisse: warme Lichtinseln in der Nacht.
  final List<GlowLight> lichter;

  /// Bäume rund um die Karte (Mitte in Kacheln), für die Schatten am Morgen.
  final List<({double x, double y, double groesse})> baeume;

  /// Meer mit bewegter Brandung (Kulisse `motel`).
  final Meer? meer;

  /// Moor mit Regenringen und Irrlichtern (Kulisse `moor`).
  final Moor? moor;

  /// Stadtlichter und Warnlichter am Mast (Kulisse `tannenhoehe`).
  final Sendehoehe? sender;

  /// Lichter hoch über dem Bahnhof (Kulisse `bergbahnhof`).
  final Bergbahn? bergbahn;

  /// Glitzerndes Wasser und Möwen (Kulisse `hafen`).
  final Hafen? hafen;

  /// Das Schloss hinter dem Parkplatz (Kulisse `schloss`, nur vor dem Tor).
  final Schloss? schloss;

  static Kulisse? baue(ScenarioDef s, ScenePalette pal, PropPainter props, {double aufloesung = 1.0}) {
    final art = s.theme.backdrop;
    if (art == 'none' || !ThemeDef.backdrops.contains(art)) return null;
    final plan = _Plan(s.map, art, pal, props, s.theme.weather, kutschen: s.theme.kutschen)..entwerfen();
    return plan.backen(aufloesung);
  }

  /// Fläche, auf der die Kulisse liegt (Welt-Bildkoordinaten).
  late final Rect grenzen = stuecke.map((s) => s.dst).fold(stuecke.isEmpty ? Rect.zero : stuecke.first.dst, (a, b) => a.expandToInclude(b));

  /// Zeichnet die Stücke im Sichtbereich [cull] (Welt-Bildkoordinaten); mit
  /// [nur] allein die, für die es zutrifft.
  void zeichne(Canvas c, Rect cull, [Paint? paint, bool Function(Rect)? nur]) {
    // Ohne Kantenglättung schließen die Stücke lückenlos aneinander.
    final p = (paint ?? (Paint()..filterQuality = FilterQuality.medium))..isAntiAlias = false;
    for (final s in stuecke) {
      if (!s.dst.overlaps(cull) || (nur != null && !nur(s.dst))) continue;
      s.zeichne(c, cull, p);
    }
  }

  void dispose() {
    schloss?.dispose();
    for (final s in stuecke) {
      s.dispose();
    }
  }
}

/// Ein Ding der Kulisse auf einer Kachel.
class _Ding {
  final String art;
  final int x, y;
  final double groesse;
  final double hoehe;
  final int samen;
  final String? farbe;

  _Ding(this.art, this.x, this.y, this.groesse, this.hoehe, this.samen, {this.farbe});

  Offset get fuss => Iso.toScreen(x + 0.5, y + 0.5);

  Rect get grenzen {
    final f = fuss;
    final breit = switch (art) { 'palme' => 52.0, 'auto' || 'neonpalme' => 66.0, 'kutsche' => 100.0, 'laster' => 110.0, 'felsgrab' => 230.0, 'laube' || 'unterfuehrung' => 120.0, 'damm' || 'sendemast' => 150.0, 'technikhaus' => 80.0, 'telegrafenmast' => 250.0, 'seile' => 720.0, 'gueterwagen' => 260.0, 'seilstuetze' => 70.0, 'moorbaum' => 60.0, 'duene' => 96.0, 'rundturm' => 82.0, 'stadthaus' => 260.0, 'kirchturm' || 'brunnen' => 100.0, 'marktstand' || 'bank' => 90.0, 'speicher' => 330.0, 'palazzo' => 250.0, 'campanile' => 90.0, 'kuppelkirche' => 190.0, 'gondel' => 130.0, 'pali' => 40.0, 'hafenkran' => 340.0, 'frachter' => 620.0, 'schute' => 230.0, 'jolle' => 130.0, 'seerosen' => 60.0, 'schlepper' => 190.0, 'poller' || 'raeder' => 60.0, 'kastanie' => 72.0, 'eiswagen' => 100.0, _ => 40.0 } * groesse;
    return Rect.fromLTRB(f.dx - breit, f.dy - (hoehe * Iso.unitZ + 30) * groesse, f.dx + breit, f.dy + (switch (art) { 'stadthaus' => 100, 'speicher' => 150, 'palazzo' => 150, 'campanile' => 60, 'kuppelkirche' => 90, 'gondel' => 110, 'pali' => 60, 'frachter' => 380, 'schute' || 'schlepper' => 130, 'hafenkran' => 90, 'dalben' || 'boje' || 'seerosen' || 'schwan' => 60, 'jolle' => 110, 'brunnen' || 'marktstand' || 'kirchturm' => 46, _ => 22 }) * groesse);
  }
}

class _Plan {
  _Plan(this.map, this.art, this.pal, this.props, this.wetter, {this.kutschen = false});

  final MapDef map;
  final String art;
  final ScenePalette pal;
  final PropPainter props;
  final String wetter;

  /// Kutschen statt Autos ([ThemeDef.kutschen]).
  final bool kutschen;

  late final int reichweite = switch (art) { 'hoehe' => 13, 'keller' => 12, 'kleingarten' || 'tannenhoehe' || 'altstadt' || 'bergbahnhof' || 'hafen' || 'see' || 'freibad' || 'lagune' => 16, 'motel' || 'moor' || 'gleis' || 'wueste' => 15, _ => 11 };

  /// Bis zu diesem Abstand ist die Kulisse voll deckend.
  late final double dicht = switch (art) { 'keller' => 4, 'hoehe' => 5, 'kleingarten' || 'tannenhoehe' || 'altstadt' || 'bergbahnhof' || 'hafen' || 'see' || 'freibad' || 'lagune' => 9, 'motel' || 'moor' || 'gleis' || 'wueste' => 6.5, _ => 3.5 };

  /// Blick vom Turm hinab (Kulisse `hoehe`).
  late final Hoehenblick? blick = art == 'hoehe' ? Hoehenblick(w, h, karte, pal) : null;

  /// Fels und Grundmauern um den Burgkeller.
  late final Burgfels? fels = art == 'keller' ? Burgfels(w, h, pal) : null;

  /// Felswände, Grab und Suchschnitt um das Lager in der Wüste.
  late final Wuestental? tal = art == 'wueste' ? Wuestental(w, h, pal) : null;

  /// Nachbargärten und Bahndamm um die Kleingartenanlage.
  late final Kolonie? kolonie = art == 'kleingarten' || art == 'freibad' ? Kolonie(w, h, pal, schnee: schnee) : null;

  /// Häuserzeilen und Marktplatz der Kulisse `altstadt`; auch am Freibad stehen solche Häuser.
  late final Altstadt? stadt = art == 'altstadt' || art == 'freibad' || art == 'lagune' ? Altstadt(w, h, pal, schnee: schnee) : null;

  /// Straße, Kastanienallee und Liegewiese um das Freibad.
  late final Freibad? bad = art == 'freibad' ? Freibad(w, h, pal) : null;

  /// Hang, Sendemast und Stadt um das Fernsehhaus.
  late final Sendehoehe? sender = art == 'tannenhoehe' ? Sendehoehe(w, h, pal, deckkraft) : null;

  /// Gleise, Wald und Seilbahn um den Bergbahnhof.
  late final Bergbahn? bergbahn = art == 'bergbahnhof' ? Bergbahn(w, h, pal) : null;

  /// Das Schloss hinter der Nordmauer des Parkplatzes. Die anderen Ebenen des
  /// langen Abends liegen selbst im Schloss und brauchen es nicht.
  late final Schloss? schloss = () {
    if (art != 'schloss') return null;
    final platz = map.rooms.where((r) => r.floor == 'asphalt').firstOrNull;
    return platz == null ? null : Schloss(platz.x - 14.0, platz.y - 6.0, pal);
  }();

  /// Hafenbecken, Fleet und Kaimauer, dazu alles, was dort steht.
  late final Hafen? hafen = Hafen.aus(map, art, pal, reichweite: reichweite, deckkraft: deckkraft, schnee: schnee);
  late final HafenBauten bauten = HafenBauten(pal);

  /// Strand und Meer um das Motel.
  late final Meer? meer = art == 'motel' ? Meer(w, h, reichweite, pal, deckkraft) : null;

  /// Berg und Tunnel hinter dem Nachtexpress.
  late final Alpen? alpen = art == 'gleis' ? Alpen(w, h, reichweite, pal, deckkraft, tunnel: [-6.0, 3.0, 11.0, h + 4.0]) : null;

  /// Hochwasser im Moor vor dem Herrenhaus.
  late final Moor? moor = art == 'moor' ? Moor(w, h, reichweite, pal, deckkraft, regen: wetter == 'rain') : null;

  late final bool schnee = wetter == 'snow' || art == 'burg' || art == 'tannenhoehe';

  final Map<Pt, int> abstand = {};
  final Map<Pt, String> boden = {};
  final List<_Ding> dinge = [];
  final List<void Function(Canvas)> zeichen = [];
  final List<GlowLight> lichter = [];
  final Set<Pt> belegt = {};
  final List<Offset> schlusslaternen = [];
  final Map<int, int> _minTiefe = {}, _maxTiefe = {};

  int get w => map.width;
  int get h => map.height;

  /// Der Zug (Kulisse `gleis`). Er steht erhöht: Die ganze Landschaft liegt
  /// um [kWagenHoch] tiefer als der Wagenboden.
  late final Zug? zug = Zug.aus(map, art);
  late final double tiefer = zug == null ? 0 : kWagenHoch;

  /// Um so viele Kacheln (in x und y) rutscht ein Punkt der tiefer liegenden
  /// Landschaft im Bild nach unten.
  late final double versatz = tiefer * Iso.unitZ / (2 * Iso.halfH);

  /// Kacheln der Karte; durch ein Geländer (Plattform, Kai) sieht man hindurch.
  bool karte(int x, int y) => map.charAt(x, y) != TileChar.void_ && (zug?.gelaender(x, y) ?? hafen?.gelaender(x, y) ?? 0) == 0;
  bool wand(int x, int y) {
    final c = map.charAt(x, y);
    return c == TileChar.wall || c == TileChar.window;
  }

  double deckkraft(num d) {
    if (d <= dicht) return 1;
    // Am Rand der Reichweite ganz durchsichtig: kein Umriss am Ende.
    final t = (1 - (d - dicht) / (reichweite - 0.5 - dicht)).clamp(0.0, 1.0);
    return t * t * (3 - 2 * t);
  }

  // ---------------------------------------------------------------------------
  // Entwurf

  void entwerfen() {
    _abstaende();
    for (final t in abstand.keys) {
      boden[t] = switch (art) {
        'keller' => 'fels',
        'burg' => 'schnee',
        'gleis' => 'schnee',
        'motel' => 'sand',
        'wueste' => 'wuestensand',
        'hoehe' => 'tiefe',
        'altstadt' when hafen?.nass(t.x, t.y) ?? false => 'becken',
        // Auf dem Markt bleibt der Schnee liegen, die Gassen sind geräumt.
        'altstadt' when schnee && math.min(t.x, t.y) >= Altstadt.gehweg && (t.x >= w || t.y >= h) => 'schnee',
        'altstadt' => 'kopfstein',
        'tannenhoehe' => sender!.hang(t.x + 0.5, t.y + 0.5) > 0.4 ? 'tiefe' : 'schnee',
        'kleingarten' when schnee => 'schnee',
        'bergbahnhof' => 'schnee',
        'hafen' when hafen!.nass(t.x, t.y) => 'becken',
        'hafen' => 'kopfstein',
        'see' || 'lagune' when hafen!.nass(t.x, t.y) => 'becken',
        'lagune' => 'platten',
        _ => 'rasen',
      };
    }
    switch (art) {
      case 'keller':
        _keller(Rng(0x6b656c));
      case 'burg' || 'burgsommer':
        _burg(Rng(0x627572));
      case 'garten' || 'moor':
        _garten(Rng(0x676172));
      case 'gleis':
        _gleis(Rng(0x676c65));
      case 'motel':
        _motel(Rng(0x6d6f74));
      case 'schloss':
        _schloss(Rng(0x736368));
      case 'hoehe':
        _hoehe(Rng(0x686f65));
      case 'wueste':
        _wueste(Rng(0x777565));
      case 'kleingarten':
        _kleingarten(Rng(0x6b6c67));
      case 'tannenhoehe':
        _tannenhoehe(Rng(0x74616e));
      case 'altstadt':
        _altstadt(Rng(0x616c74));
      case 'freibad':
        _freibad(Rng(0x667265));
      case 'bergbahnhof':
        _bergbahnhof(Rng(0x626572));
      case 'hafen':
        _hafen(Rng(0x686166));
      case 'see':
        _see(Rng(0x736565));
      case 'lagune':
        _lagune(Rng(0x6c6167));
    }
  }

  void _abstaende() {
    var rand = <Pt>[];
    final besucht = <Pt>{};
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        if (!karte(x, y)) continue;
        final p = Pt(x, y);
        rand.add(p);
        besucht.add(p);
        final c = x - y, d = x + y;
        _minTiefe[c] = math.min(_minTiefe[c] ?? d, d);
        _maxTiefe[c] = math.max(_maxTiefe[c] ?? d, d);
      }
    }
    for (var d = 1; d <= reichweite; d++) {
      final neu = <Pt>[];
      for (final p in rand) {
        for (var dy = -1; dy <= 1; dy++) {
          for (var dx = -1; dx <= 1; dx++) {
            final q = Pt(p.x + dx, p.y + dy);
            if (besucht.add(q)) {
              abstand[q] = d;
              neu.add(q);
            }
          }
        }
      }
      rand = neu;
    }
  }

  /// Steht ein hohes Ding hier hinter allem, was die Karte in seinen
  /// Bildspalten zeigt? Dann verdeckt es nichts.
  bool _hinten(int x, int y) {
    final c = x - y, d = x + y;
    for (var k = c - 2; k <= c + 2; k++) {
      final m = _minTiefe[k];
      if (m != null && m <= d) return false;
    }
    return true;
  }

  /// Darf ein niedriges Ding der Höhe [hoehe] hier stehen, ohne die Karte zu
  /// überdecken? Je Bildspalte: Liegt die Karte dort ganz davor, ist es
  /// verdeckt und richtig; liegt sie dahinter, braucht es genug Abstand.
  bool _niedrig(int x, int y, double hoehe) {
    final c = x - y, d = x + y;
    for (var k = c - 2; k <= c + 2; k++) {
      final n = _minTiefe[k];
      if (n == null || n > d) continue;
      if (_maxTiefe[k]! > d - 1.5 - hoehe * 2.5) return false;
    }
    return true;
  }

  bool _frei(int x, int y, int rand) {
    for (var dy = -rand; dy <= rand; dy++) {
      for (var dx = -rand; dx <= rand; dx++) {
        if (belegt.contains(Pt(x + dx, y + dy))) return false;
      }
    }
    return true;
  }

  static const _hoehen = {'baum': 2.1, 'tanne': 2.4, 'palme': 2.9, 'laterne': 2.8, 'neonpalme': 3.4, 'busch': 0.7, 'fels': 0.45, 'felsblock': 4.6, 'felswand': 6.5, 'felsgrab': 4.4, 'saeule': 1.3, 'laster': 1.35, 'laube': 1.75, 'hecke': 0.5, 'zaun': 0.48, 'beet': 0.5, 'sonnenblumen': 1.0, 'tonne': 0.65, 'damm': 4.2, 'unterfuehrung': 1.9, 'sendemast': 9.8, 'technikhaus': 1.35, 'stange': 0.95, 'absperrung': 0.7, 'auto': 0.95, 'mauer': 0.9, 'dornbusch': 0.6, 'duene': 1.2, 'wipfel': 0.4, 'haus': 0.4, 'sperre': 0.7, 'rettungsturm': 1.5, 'rundturm': 5.6, 'schilf': 0.95, 'bult': 0.5, 'moorbaum': 2.3, 'bruestung': 0.6, 'pfeiler': 1.7, 'kutsche': 1.25, 'telegrafenmast': 3.1, 'signal': 3.1, 'seile': 9.0, 'seilstuetze': 5.2, 'gueterwagen': 1.6, 'lichtsignal': 1.6, 'surfbretter': 1.1, 'sonnenschirm': 1.15, 'stadthaus': 6.6, 'kirchturm': 11.2, 'litfass': 1.8, 'kandelaber': 1.95, 'brunnen': 1.65, 'marktstand': 1.4, 'bank': 0.66, 'poller': 0.6, 'kuebel': 0.95, 'raeder': 0.78, 'telefonzelle': 1.72, 'speicher': 7.4, 'palazzo': 6.6, 'campanile': 13.2, 'kuppelkirche': 8.4, 'gondel': 0.7, 'pali': 1.7, 'hafenkran': 8.4, 'frachter': 9.0, 'schute': 0.3, 'schlepper': 0.9, 'dalben': 0.75, 'boje': 0.4, 'ladung': 0.9, 'hafenpoller': 0.45, 'seerosen': 0.2, 'schwan': 0.6, 'jolle': 1.0, 'kastanie': 2.9, 'handtuch': 0.05, 'schirm': 1.25, 'eiswagen': 2.1};

  static const _imMoor = {'schilf', 'bult', 'moorbaum', 'bruestung', 'pfeiler'};

  /// Höhere Dinge, die mit genug Abstand auch vor der Karte stehen dürfen.
  static const _schlank = {'rettungsturm', 'surfbretter', 'sonnenschirm', 'pfeiler', 'moorbaum', 'kutsche', 'saeule', 'laster', 'laube', 'sonnenblumen', 'litfass', 'brunnen', 'marktstand', 'telefonzelle', 'kandelaber', 'gueterwagen', 'lichtsignal', 'schlepper', 'schirm', 'pali'};

  /// Setzt ein Ding, wenn die Kachel zur Kulisse gehört, frei ist und es
  /// nichts von der Karte verdeckt.
  bool setze(String a, int x, int y, Rng rng, {double groesse = 1, String? farbe, int rand = 0}) {
    final t = Pt(x, y);
    final d = abstand[t];
    if (d == null || deckkraft(d) < (a == 'laterne' ? 0.7 : 0.2)) return false;
    final hoehe = (_hoehen[a] ?? 1) * groesse;
    if (alpen?.belegt(x + 0.5, y + 0.5) ?? false) return false;
    if (hafen is Stadtkanal && !_schwimmend.contains(a) && [for (var i = 0; i < (a == 'stadthaus' && farbe!.startsWith('o') ? int.parse(farbe[1]) : 1); i++) _imKanal(x, y + i)].contains(true)) return false;
    if (moor case final m? when !_imMoor.contains(a) && m.tiefe(x + 0.5, y + 0.5) > -0.5) return false;
    if (meer case final m? when a != 'sperre' && a != 'auto' && m.tiefe(x + 0.5, y + 0.5) > -0.7) return false;
    final erlaubt = hoehe > 1.0 && !_schlank.contains(a) ? _hinten(x, y) : _niedrig(x, y, hoehe);
    if (!erlaubt || !_frei(x, y, rand)) return false;
    belegt.add(t);
    dinge.add(_Ding(a, x, y, groesse, _hoehen[a] ?? 1, rng.nextUint32(), farbe: farbe));
    if (a == 'neonpalme') {
      lichter
        ..add(GlowLight(x + 0.5, y + 0.5, 2.3, 4.2, const Color(0xFF5FD8F2), 1.0))
        ..add(GlowLight(x + 0.5, y + 0.5, 2.0, 2.4, const Color(0xFFFF7CB8), 0.7));
    }
    if (a == 'kutsche') lichter.add(GlowLight(x + 0.9, y + 1.0, 0.9, 2.2, const Color(0xFFFFCB7E), 0.75));
    if (a == 'pfeiler') lichter.add(GlowLight(x + 0.5, y + 0.5, 1.32, 3.0, const Color(0xFFFFCB7E), 0.9));
    if (a == 'sperre' || a == 'absperrung') lichter.add(GlowLight(x + 0.5, y + 0.5, 0.72, 1.5, const Color(0xFFFFA63D), 0.9));
    if (a == 'rundturm') lichter.add(GlowLight(x + 0.9, y + 0.9, 1.7 * groesse, 2.6 * groesse, const Color(0xFFFFB661), 0.75));
    if (a == 'laterne') {
      lichter.add(GlowLight(x + 0.5 + versatz, y + 0.5 + versatz, 2.55, 2.9, mix(pal.light, const Color(0xFFFFE2A8), 0.3), 1.0));
    }
    return true;
  }

  bool _imKanal(int x, int y) => hafen is Stadtkanal && hafen!.nass(x, y);
  static const _schwimmend = {'schute', 'schwan', 'seerosen', 'jolle', 'dalben'};

  void _flaeche(String stil, int x0, int y0, int x1, int y1) {
    for (var y = y0; y <= y1; y++) {
      for (var x = x0; x <= x1; x++) {
        final t = Pt(x, y);
        if (abstand.containsKey(t) && !_imKanal(x, y)) boden[t] = stil;
      }
    }
  }

  List<Pt> get _ringGeordnet {
    final l = abstand.keys.toList()..sort((a, b) => a.y != b.y ? a.y.compareTo(b.y) : a.x.compareTo(b.x));
    return l;
  }

  // --- Akten ---------------------------------------------------------------

  void _keller(Rng rng) {
    zeichen.add(fels!.male);
    // Durch zwei Lichtschächte fällt Mondlicht auf den Fels hinter den Sälen.
    lichter
      ..add(GlowLight(w * 0.16, -2.6, 2.0, 7.5, const Color(0xFF7F9CD0), 0.42))
      ..add(GlowLight(w * 0.76, -2.6, 2.0, 7.5, const Color(0xFF7F9CD0), 0.42))
      ..add(GlowLight(fels!.zisterne.$1.dx, fels!.zisterne.$1.dy, 0.2, 3.4, const Color(0xFF6FB6C4), 0.7));
    for (final t in _ringGeordnet) {
      final d = abstand[t]!;
      final vorn = (t.y >= h && t.x > -4) || (t.x >= w && t.y > -4);
      if (fels!.belegt(t.x + 0.5, t.y + 0.5) || (!vorn && setze('felsblock', t.x, t.y, rng))) continue;
      if (d >= 2 && rng.chance(0.12)) setze('fels', t.x, t.y, rng, groesse: 0.7 + rng.nextDouble() * 0.9, rand: 1);
    }
  }

  void _burg(Rng rng) {
    final r = reichweite;
    // Felsiger Burgfels direkt an der Mauer, eine Straße im Westen.
    for (final t in abstand.keys) {
      if (abstand[t]! <= 1) boden[t] = 'fels';
    }
    _flaeche('kies', -4, -r, -3, h + r);
    // Vom Burgtor führt ein Weg hinüber zur Straße.
    for (var x = 0; x < w; x++) {
      final y = [for (var y = 0; y < h; y++) y].where((y) => map.charAt(x, y) != TileChar.void_).firstOrNull;
      if (y == null || !{TileChar.door, TileChar.lockedDoor}.contains(map.charAt(x, y))) continue;
      _flaeche('kies', x, -5, x + 1, y - 1);
      _flaeche('kies', -3, -5, x + 1, -4);
    }
    // Rundtürme an den Ecken, der dickste mit der Wendeltreppe in der Mitte.
    for (final (x, y, g) in _burgecken()) {
      setze('rundturm', x, y, rng, groesse: g, rand: 1);
    }
    for (var y = -r + 2; y < h + r; y += 7) {
      setze('laterne', -5, y, rng);
    }
    for (final t in _ringGeordnet) {
      final d = abstand[t]!;
      if (boden[t] == 'kies') continue;
      if (d >= 2 && rng.chance(d <= 3 ? 0.16 : 0.36)) {
        final baum = schnee || rng.chance(0.4) ? 'tanne' : 'baum';
        if (setze(baum, t.x, t.y, rng, groesse: 0.8 + rng.nextDouble() * 0.6 + (d >= 5 ? 0.2 : 0), rand: 1)) continue;
      }
      if (!schnee && d >= 2 && rng.chance(0.1)) setze('busch', t.x, t.y, rng, groesse: 0.8 + rng.nextDouble() * 0.4);
      if (d >= 2 && rng.chance(0.06)) setze('fels', t.x, t.y, rng, groesse: 0.7 + rng.nextDouble() * 0.7, rand: 1);
    }
  }

  /// Äußere Ecken der Burg, hinter denen ein Turm nichts verdeckt.
  List<(int, int, double)> _burgecken() {
    int? oben(int x) => [for (var y = 0; y < h; y++) y].where((y) => map.charAt(x, y) != TileChar.void_).firstOrNull;
    // Im Sommer liegt links der Zwinger im Grünen, ohne Mauer und ohne Turm.
    final liste = <(int, int, double)>[if (schnee) (-1, -1, 1.0), (w, -2, 0.92), if (schnee) (-2, h - 1, 0.92)];
    // Wo die Nordmauer zurückspringt und wieder vorkommt, steht der Treppenturm.
    for (var x = 1; x < w; x++) {
      final a = oben(x - 1), b = oben(x);
      if (a != null && b != null && a > b + 1) liste.add((x - 2, b - 1, 1.22));
    }
    return liste;
  }

  void _garten(Rng rng) {
    final r = reichweite;
    // Kiesauffahrt im Süden, Kiesweg im Westen, Hecke hinter dem Haus.
    final weg = moor?.wegOben ?? h + 2;
    _flaeche('kies', -r, weg, w + r, weg + 1);
    _flaeche('kies', -4, -r, -3, weg + 1);
    for (var x = 0; x < w; x++) {
      if (rng.chance(0.75)) setze('busch', x, -1, rng, groesse: 0.85 + rng.nextDouble() * 0.3);
    }
    for (var y = -r + 3; y < h; y += 6) {
      setze('laterne', -2, y, rng);
    }
    for (var x = 4; x < w; x += 9) {
      setze('laterne', x, -3, rng);
    }
    const lacke = ['#5A1E24', '#24384A', '#2E3B2A'];
    final wagen = moor == null ? 'auto' : 'kutsche';
    setze(wagen, (w * 0.28).round(), weg, rng, farbe: lacke[0]);
    setze(wagen, (w * 0.64).round(), weg, rng, farbe: lacke[1]);
    if (moor case final m?) _moor(m, rng);
    for (final t in _ringGeordnet) {
      final d = abstand[t]!;
      if (boden[t] != 'rasen') continue;
      if (d >= 3 && rng.chance(d <= 4 ? 0.2 : 0.4)) {
        final tanne = rng.chance(0.3);
        final gross = 0.9 + rng.nextDouble() * 0.45 + (d >= 5 ? 0.25 : 0);
        if (setze(tanne ? 'tanne' : 'baum', t.x, t.y, rng, groesse: gross, rand: 1)) continue;
      }
      if (d >= 3 && rng.chance(0.06)) setze('busch', t.x, t.y, rng, groesse: 0.8 + rng.nextDouble() * 0.4);
    }
  }

  /// Die Auffahrt endet an der überfluteten Brücke, ringsum steht Schilf.
  void _moor(Moor m, Rng rng) {
    _flaeche('rasen', m.brueckeX, m.wegOben, w + reichweite, m.wegUnten - 1);
    for (final y in [m.wegOben - 1, m.wegUnten]) {
      setze('pfeiler', m.brueckeX - 1, y, rng);
      for (var x = m.brueckeX; x < m.brueckeX + 6; x++) {
        setze('bruestung', x, y, rng);
      }
    }
    for (final t in _ringGeordnet) {
      final d = m.tiefe(t.x + 0.5, t.y + 0.5);
      final amWeg = t.y >= m.wegOben - 2 && t.y <= m.wegUnten + 1;
      if (!amWeg && d > -0.4 && d < 3.5 && abstand[t]! < 10 && rng.chance(0.16)) setze('moorbaum', t.x, t.y, rng, groesse: 0.8 + rng.nextDouble() * 0.4, rand: 3);
    }
    for (final t in _ringGeordnet) {
      final d = m.tiefe(t.x + 0.5, t.y + 0.5);
      if (t.y >= m.wegOben - 1 && t.y <= m.wegUnten && t.x > -reichweite && d < 9) continue;
      if (d > -0.5 && d < 0.75 && rng.chance(0.5)) {
        setze('schilf', t.x, t.y, rng, groesse: 0.8 + rng.nextDouble() * 0.45);
      } else if (d > 0.6 && rng.chance(0.13)) {
        setze('bult', t.x, t.y, rng, groesse: 0.8 + rng.nextDouble() * 0.6);
      }
    }
  }

  static const _mastAbstand = 7;

  void _gleis(Rng rng) {
    final r = reichweite;
    // Gleisbetten: unter beiden Wagenreihen, ein Nachbargleis im Norden und
    // eines im Süden; dazwischen ein Bahnsteig an der Nordseite.
    final gleise = <double>[3.0, 11.0, -6.0, h + 4.0];
    for (final yc in gleise) {
      _flaeche('schotter', -r, yc.floor() - 2, w + r, yc.floor() + 1);
    }
    _flaeche('schotter', -r, 6, w + r, 7);
    if (zug case final z?) {
      for (final room in map.rooms) {
        // Rote Schlusslaterne außen am Geländer der Plattform.
        if (!room.outdoor || z.gelaender(room.x - 1, room.y + 1) == 0) continue;
        schlusslaternen.add(Offset(room.x - 0.3, room.y + room.h - 0.5));
      }
    }
    // Aus den Wagen fällt warmes Licht auf den Schnee.
    for (final f in zug?.fronten ?? const <({double kante, double von, double bis, List<double> fugen, bool plattform})>[]) {
      if (f.plattform || f.kante < h) continue;
      final teile = [f.von, ...f.fugen, f.bis];
      for (var i = 0; i + 1 < teile.length; i++) {
        lichter.add(GlowLight((teile[i] + teile[i + 1]) / 2, f.kante + 0.7, 0, 3.6, mix(pal.light, const Color(0xFFFFC98A), 0.4), 0.55));
      }
    }
    for (final l in schlusslaternen) {
      lichter.add(GlowLight(l.dx, l.dy, 0.4, 1.7, const Color(0xFFFF5A3C), 0.8));
    }
    zeichen.add((c) {
      for (final yc in gleise) {
        _schienen(c, yc, -r.toDouble(), (w + r).toDouble());
      }
    });
    for (final (x, y, z) in alpen!.laternen) {
      lichter.add(GlowLight(x + versatz, y + versatz, z, 3.6, const Color(0xFFFFCF8A), 0.9));
    }
    if (setze('signal', w + 1, -2, rng)) lichter.add(GlowLight(w + 1.5 + versatz, -1.5 + versatz, 2.2, 2.2, const Color(0xFFFF5A46), 0.8));
    for (var x = -4; x < w + r; x += _mastAbstand) {
      setze('telegrafenmast', x, -3, rng);
    }
    for (var x = 2; x < w; x += 7) {
      setze('laterne', x, -2, rng);
    }
    for (final t in _ringGeordnet) {
      final d = abstand[t]!;
      if (boden[t] != 'schnee') continue;
      if (d >= 2 && rng.chance(0.32)) {
        if (setze('tanne', t.x, t.y, rng, groesse: 0.8 + rng.nextDouble() * 0.6, rand: 1)) continue;
      }
      if (d >= 2 && rng.chance(0.03)) setze('fels', t.x, t.y, rng, groesse: 0.7 + rng.nextDouble() * 0.5, rand: 1);
    }
  }

  void _schloss(Rng rng) {
    final r = reichweite;
    // Ebenen des langen Abends (M7a): Fels am Mauerfuß mit Mauerkronen auf
    // dem Ring dahinter, ein Kiesweg im Westen, dann Rasen mit Tannen und
    // alten Bäumen bis in die Nacht.
    for (final t in abstand.keys) {
      if (abstand[t]! <= 1) boden[t] = 'fels';
    }
    _flaeche('kies', -4, -r, -3, h + r);
    if (schloss != null) _schlosszufahrt();
    // Vor einem Tor nach Süden führt die Zufahrt weiter.
    for (final p in map.props) {
      if (p.type == 'party_tor' && !karte(p.x, p.y + 2)) _flaeche('kies', p.x, p.y + 1, p.x, h + r);
    }
    for (final t in _ringGeordnet) {
      if (abstand[t] == 1 && boden[t] != 'kies' && (t.x + t.y).isEven && !(schloss?.verdeckt(t.x, t.y) ?? false)) setze('mauer', t.x, t.y, rng);
    }
    for (var y = -r + 2; y < h + r; y += 8) {
      setze('laterne', -5, y, rng);
    }
    for (final t in _ringGeordnet) {
      final d = abstand[t]!;
      if (boden[t] != 'rasen' || (schloss?.verdeckt(t.x, t.y) ?? false)) continue;
      if (d >= 3 && rng.chance(d <= 4 ? 0.14 : 0.3)) {
        final tanne = rng.chance(0.4);
        final gross = 0.85 + rng.nextDouble() * 0.4 + (d >= 6 ? 0.2 : 0);
        if (setze(tanne ? 'tanne' : 'baum', t.x, t.y, rng, groesse: gross, rand: 1)) continue;
      }
      if (d >= 2 && rng.chance(0.05)) setze('busch', t.x, t.y, rng, groesse: 0.8 + rng.nextDouble() * 0.3);
    }
  }

  /// Kies zwischen Einfahrtstor und Schlossbogen und vor dem Seitenflügel.
  void _schlosszufahrt() {
    final platz = map.rooms.firstWhere((r) => r.floor == 'asphalt');
    for (var x = platz.x + 12; x < platz.x + platz.w + 2; x++) {
      for (var y = platz.y - 8; y < platz.y - 1; y++) {
        if (abstand.containsKey(Pt(x, y))) boden[Pt(x, y)] = 'kies';
      }
    }
    lichter
      ..add(GlowLight(platz.x + 17.0, platz.y - 6.4, 0.8, 3.4, const Color(0xFFFFC27A), 0.7))
      ..add(GlowLight(platz.x - 1.6, platz.y - 3.6, 1.6, 4.4, const Color(0xFFFFC27A), 0.5))
      ..add(GlowLight(platz.x + 9.0, platz.y - 7.0, 2.6, 4.6, const Color(0xFFFFC27A), 0.5));
  }

  /// Blick vom Turm: Wald, Straße und Häuser liegen tief unten.
  void _hoehe(Rng rng) {
    final b = blick!, r = reichweite;
    zeichen.add((c) => b.strasse(c, -r.toDouble(), (w + r).toDouble()));
    for (final p in b.haeuser) {
      setze('haus', p.x, p.y, rng, groesse: 0.8);
    }
    for (final t in _ringGeordnet) {
      if (!b.aufStrasse(t.x, t.y)) setze('wipfel', t.x, t.y, rng);
    }
  }

  void _motel(Rng rng) {
    final r = reichweite;
    // Gehweg, vierspurige Küstenstraße im Süden, Rasenstreifen hinter dem Haus.
    _flaeche('rasen', -r, -2, w, -1);
    _flaeche('beton', -r, h, w + r, h);
    _flaeche('asphalt', -r, h + 1, w + r, h + 4);
    _flaeche('beton', -r, h + 5, w + r, h + 5);
    zeichen.add((c) => _strasse(c, h + 1.0, h + 5.0, -r.toDouble(), (w + r).toDouble()));
    for (var x = 0; x < w; x++) {
      if (rng.chance(0.4)) setze('busch', x, -1, rng, groesse: 0.8 + rng.nextDouble() * 0.3);
    }
    for (var x = 3; x < w; x += 10) {
      setze('laterne', x, -3, rng);
    }
    // Die Brücke zum Festland ist gesperrt, am Strand hat alles zu.
    final auf = meer!.bruecke.left.ceil();
    for (final y in const [1, 2, 3, 4]) {
      setze('sperre', auf, h + y, rng);
    }
    if (setze('rettungsturm', w + 3, 12, rng, rand: 1)) lichter.add(GlowLight(w + 4.3, 13.4, 1.25, 3.6, const Color(0xFFFFD79A), 0.55));
    setze('surfbretter', w + 3, 6, rng, rand: 1);
    for (final y in const [1, 15, 17]) {
      setze('sonnenschirm', w + 3, y, rng);
    }
    for (final l in meer!.steglampen) {
      lichter.add(GlowLight(l.dx, l.dy, 0.9, 2.6, const Color(0xFFFFD79A), 0.75));
    }
    // Das Wahrzeichen des Motels leuchtet an der Einfahrt.
    setze('neonpalme', -2, h - 5, rng, rand: 1);
    const lacke = ['#E3D6B8', '#7A2E3A', '#2E5E6E'];
    // Nur auf der hinteren Spur: näher am Haus würde das Dach die Mauer schneiden.
    setze('auto', (w * 0.22).round(), h + 3, rng, farbe: lacke[0]);
    setze('auto', (w * 0.58).round(), h + 4, rng, farbe: lacke[1]);
    setze('auto', (w * 0.86).round(), h + 3, rng, farbe: lacke[2]);
    for (final t in _ringGeordnet) {
      final d = abstand[t]!;
      if (boden[t] != 'sand' && boden[t] != 'rasen') continue;
      if (d >= 2 && rng.chance(d <= 3 ? 0.2 : 0.16)) {
        if (setze('palme', t.x, t.y, rng, groesse: 0.85 + rng.nextDouble() * 0.4, rand: 1)) continue;
      }
      if (d >= 3 && rng.chance(0.05)) setze('busch', t.x, t.y, rng, groesse: 0.7 + rng.nextDouble() * 0.3);
    }
  }

  /// Wüste: Sand mit Windrippen, Felsbrocken, trockene Büsche, wenige Palmen;
  /// hinter dem Lager ein paar Dünen. Keine Straße, keine Hecke.
  void _kleingarten(Rng rng) {
    final k = kolonie!, r = reichweite;
    // Wege zwischen den Gärten; der mittlere führt zur Unterführung.
    _flaeche('kies', -4, Kolonie.dammY + 1, -3, h + r);
    _flaeche('kies', Kolonie.tunnelX, Kolonie.dammY + 1, Kolonie.tunnelX + 2, -2);
    _flaeche('kies', -4, -2, w + r, -2);
    _flaeche('kies', w + 2, -2, w + 3, h + 2);
    _flaeche('kies', -r, h + 2, w + r, h + 3);
    zeichen.add(k.male);
    for (var x = -r; x < w + r; x++) {
      setze('damm', x, Kolonie.dammY, rng);
    }
    const tx = Kolonie.tunnelX, ty = Kolonie.dammY + 1;
    setze('unterfuehrung', tx + 2, ty, rng);
    lichter.add(const GlowLight(tx + 1.5, ty + 1.6, 1.4, 4.2, Color(0xFFFFD79A), 0.9));
    setze('absperrung', tx, -4, rng);
    setze('absperrung', tx + 1, -4, rng);
    setze('absperrung', tx + 2, -4, rng);
    for (final (i, p) in k.parzellen.indexed) {
      final hecke = i % 3 != 1;
      final torX = p.x0 + 2 + rng.nextInt(2), torY = p.y0 + 2 + rng.nextInt(2);
      // Laube auf der Seite, die vom Tor am weitesten weg ist.
      final (lx, ly) = switch (p.tor) { 's' => (p.x0 + 2 + rng.nextInt(3), p.y0 + 2), 'n' => (p.x0 + 2 + rng.nextInt(3), p.y1 - 1), 'o' => (p.x0 + 2, p.y0 + 2 + rng.nextInt(3)), _ => (p.x1 - 1, p.y0 + 2 + rng.nextInt(3)) };
      final licht = rng.chance(0.55);
      if (setze('laube', lx, ly, rng, farbe: licht ? 'an' : null)) {
        belegt.addAll([Pt(lx - 1, ly), Pt(lx, ly - 1), Pt(lx - 1, ly - 1)]);
        if (licht) lichter.add(GlowLight(lx + 0.4, ly + 1.0, 0.5, 2.6, const Color(0xFFFFC777), 0.8));
      }
      for (var y = p.y0; y <= p.y1; y++) {
        for (var x = p.x0; x <= p.x1; x++) {
          final seiten = [if (y == p.y0) 'n', if (y == p.y1) 's', if (x == p.x0) 'w', if (x == p.x1) 'o'].join();
          if (seiten.isNotEmpty) {
            final tor = switch (p.tor) { 's' => y == p.y1 && x == torX, 'n' => y == p.y0 && x == torX, 'o' => x == p.x1 && y == torY, _ => x == p.x0 && y == torY };
            if (!tor) setze(hecke ? 'hecke' : 'zaun', x, y, rng, farbe: seiten);
            continue;
          }
          final wahl = rng.nextDouble();
          if (wahl < 0.42) {
            setze('beet', x, y, rng);
          } else if (wahl < 0.52) {
            if (!schnee) setze('sonnenblumen', x, y, rng);
          } else if (wahl < 0.6) {
            setze('tonne', x, y, rng);
          } else if (wahl < 0.72) {
            setze('baum', x, y, rng, groesse: 0.72 + rng.nextDouble() * 0.2, rand: 1);
          } else if (wahl < 0.8) {
            setze('busch', x, y, rng, groesse: 0.8);
          }
        }
      }
    }
    for (var y = -5; y < h; y += 7) {
      setze('laterne', -2, y, rng);
    }
    for (var x = 5; x < w; x += 9) {
      setze('laterne', x, -1, rng);
    }
  }

  /// Straße mit Rädern und Eiswagen, eine Kastanienallee und die Liegewiese ringsum.
  void _freibad(Rng rng) {
    final b = bad!, r = reichweite;
    _flaeche('platten', -r, Freibad.gehweg, w + r, -1);
    _flaeche('asphalt', -r, Freibad.bahnVon, w + r, Freibad.bahnBis);
    _flaeche('platten', -r, Freibad.drueben, w + r, Freibad.drueben);
    _flaeche('kies', Freibad.alleeVon, 0, Freibad.alleeBis, h + r);
    zeichen.add((c) => b.male(c, r.toDouble()));
    // Drüben kleine Häuser, dazwischen Gärten mit alten Kastanien.
    const breiten = [4, 5, 4, 3, 5, 4];
    var i = 0;
    for (var x = -9; x < w + 11; i++) {
      final breit = breiten[i % breiten.length];
      if (setze('stadthaus', x, Freibad.front, rng, farbe: 's${breit}e') && Altstadt.offen(dinge.last.samen)) {
        lichter.add(GlowLight(x + breit / 2, Freibad.front + 1.7, 0.6, 3.0, const Color(0xFFFFC777), 0.7 * deckkraft(abstand[Pt(x, Freibad.front)]!)));
      }
      setze('kastanie', x + breit + 1, Freibad.front - 1, rng, groesse: 0.95 + rng.nextDouble() * 0.2);
      x += breit + 3;
    }
    // Rings um den Zebrastreifen steht alles voller Räder.
    for (var x = -2; x < w; x++) {
      if (x > 4 && x < 8) continue;
      if (rng.chance(x < 18 ? 0.75 : 0.18)) setze('raeder', x, Freibad.drueben, rng);
      if (x < 22 && rng.chance(0.5)) setze('raeder', x, Freibad.gehweg, rng);
    }
    setze('eiswagen', 10, Freibad.bahnBis, rng);
    const lacke = ['#C9553B', '#E8DFC8', '#4F8A94', '#D9B14A', '#7B8A5A'];
    for (final (k, x) in const [16, 20, 26, 33, 39].indexed) {
      setze('auto', x, Freibad.bahnBis, rng, farbe: lacke[k]);
    }
    for (var x = 3; x < w + 6; x += 8) {
      setze('laterne', x, Freibad.drueben, rng);
    }
    // Die Allee: Kastanien zu beiden Seiten, Bänke im Schatten.
    for (var y = 1; y < h + r; y += 4) {
      setze('kastanie', Freibad.alleeBis + 1, y, rng, groesse: 1 + rng.nextDouble() * 0.25);
      setze('kastanie', Freibad.alleeVon - 2, y + 2, rng, groesse: 1 + rng.nextDouble() * 0.25);
      setze('bank', Freibad.alleeVon - 1, y, rng);
    }
    // Rechts und vorn liegt man im Gras, bis zur Hecke.
    const rand = Freibad.wiese;
    for (var x = Freibad.alleeBis + 2; x <= w + rand; x++) {
      setze('hecke', x, h + rand, rng, farbe: x == w + rand ? 'so' : 's');
    }
    for (var y = 0; y < h + rand; y++) {
      setze('hecke', w + rand, y, rng, farbe: y == 0 ? 'no' : 'o');
    }
    for (final t in _ringGeordnet) {
      final d = abstand[t]!;
      if (boden[t] != 'rasen' || d < 2) continue;
      final innen = t.y >= 0 && t.x > Freibad.alleeBis + 1 && t.x < w + rand && t.y < h + rand;
      if (!innen) {
        if (rng.chance(0.2)) setze(rng.chance(0.6) ? 'kastanie' : 'busch', t.x, t.y, rng, groesse: 0.9 + rng.nextDouble() * 0.3, rand: 1);
        continue;
      }
      final wahl = rng.nextDouble();
      if (wahl < 0.13) {
        setze('handtuch', t.x, t.y, rng);
      } else if (wahl < 0.17) {
        setze('schirm', t.x, t.y, rng, rand: 1);
      } else if (wahl < 0.185) {
        setze('baum', t.x, t.y, rng, groesse: 0.9 + rng.nextDouble() * 0.2, rand: 1);
      }
    }
  }

  /// Vor dem Kai liegen Boote im Wasser, am anderen Ufer stehen Laternen und Bänke.
  void _kanal(Stadtkanal k, Rng rng) {
    final r = reichweite, a = k.kaiSued, b = k.jenseits;
    _flaeche('platten', Altstadt.gehweg, k.kante, w + r, k.kante);
    _flaeche('platten', -r, b, w + r, b + 1);
    for (final x in k.lampen) {
      lichter.add(GlowLight(x + 0.9, a + 0.9, 0, 3.0, const Color(0xFFFFD08A), 0.8));
    }
    setze('schute', (w * 0.74).round(), a, rng);
    setze('jolle', (w * 0.46).round(), a + 5, rng, rand: 1);
    for (final (x, y) in [(7, a + 4), (8, a + 5), ((w * 0.62).round(), a + 3)]) {
      setze('schwan', x, y, rng);
    }
    for (final (x, y) in schnee ? const <(int, int)>[] : [(2, a + 2), (3, a + 3), (2, a + 4), (24, a + 3), (25, a + 2), (32, a + 5), (33, a + 5), (w - 4, a + 4), (w - 3, a + 3)]) {
      setze('seerosen', x, y, rng);
    }
    for (var x = 1; x < w + 8; x += 7) {
      if (setze('kandelaber', x, b + 1, rng)) lichter.add(GlowLight(x + 0.5, b + 1.5, 1.8, 3.6, const Color(0xFFFFDDA4), 1));
      setze(x % 2 == 0 ? 'bank' : 'kuebel', x + 3, b + 1, rng);
    }
  }

  /// Zwei Gassen mit Häuserzeilen gegenüber, davor der Marktplatz.
  void _altstadt(Rng rng) {
    final s = stadt!, r = reichweite;
    _flaeche('platten', Altstadt.gehweg, Altstadt.gehweg, w + r, -1);
    _flaeche('platten', Altstadt.gehweg, Altstadt.gehweg, -1, h + r);
    _flaeche('platten', Altstadt.bahnBis + 1, Altstadt.drueben, w + r, Altstadt.drueben);
    _flaeche('platten', Altstadt.drueben, Altstadt.bahnBis + 1, Altstadt.drueben, h + r);
    // Rings um das Haus läuft auch vorn ein schmaler Gehweg.
    _flaeche('platten', 0, h, w, h);
    _flaeche('platten', w, 0, w, h);
    if (hafen case final Stadtkanal k) _kanal(k, rng);
    final spiegel = <({double x, double y, double z, Color farbe})>[];
    void leuchte(double x, double y, double z, Color f) => spiegel.add((x: x, y: y, z: z, farbe: f));
    if (setze('kirchturm', -11, -11, rng)) lichter.add(const GlowLight(-9.3, -9.3, 5.2, 4.2, Color(0xFFFFC777), 0.7));
    for (final b in s.haeuser) {
      if (!setze('stadthaus', b.x, b.y, rng, farbe: b.kennung)) continue;
      if (!Altstadt.offen(dinge.last.samen)) continue;
      final m = b.breit / 2, d = deckkraft(abstand[Pt(b.x, b.y)]!);
      final (x, y) = b.ost ? (b.x + 1.7, b.y + m) : (b.x + m, b.y + 1.7);
      lichter.add(GlowLight(x, y, 0.6, 3.4, const Color(0xFFFFC777), 0.85 * d));
      if (d > 0.6) leuchte(x, y, 0.9, const Color(0xFFFFB964));
    }
    for (var x = 3; x < w + 6; x += 7) {
      if (setze('laterne', x, Altstadt.drueben, rng)) leuchte(x + 0.5, Altstadt.drueben + 0.5, 2.5, const Color(0xFFFFD79A));
      if (setze('laterne', x + 3, Altstadt.gehweg, rng)) leuchte(x + 3.5, Altstadt.gehweg + 0.5, 0.6, const Color(0xFFFFD79A));
    }
    for (var y = 3; y < h + 6; y += 7) {
      if (setze('laterne', Altstadt.drueben, y, rng)) leuchte(Altstadt.drueben + 0.5, y + 0.5, 2.5, const Color(0xFFFFD79A));
      if (setze('laterne', Altstadt.gehweg, y + 3, rng)) leuchte(Altstadt.gehweg + 0.5, y + 3.5, 0.6, const Color(0xFFFFD79A));
    }
    const lacke = ['#5A1E24', '#24384A', '#C9BC9A', '#2E3B2A'];
    final wagen = kutschen ? 'kutsche' : 'auto';
    setze(wagen, (w * 0.3).round(), Altstadt.bahnBis, rng, farbe: lacke[0]);
    setze(wagen, (w * 0.72).round(), Altstadt.bahnBis, rng, farbe: lacke[1]);
    // Der Marktplatz: Brunnen, Stände, Säule, Bänke, Poller am Rand.
    final mx = w + 5, my = (h * 0.7).round();
    if (setze('brunnen', mx, my, rng, rand: 1)) lichter.add(GlowLight(mx + 0.5, my + 0.5, 0.6, 2.8, const Color(0xFF8FD6E6), 0.8));
    for (final (x, y) in [(1, h + 3), (10, h + 4), (w - 6, h + 3), (w + 1, h + 2), (w + 3, my - 3), (w + 3, 2), (5, h + 8), (w - 10, h + 8), (w + 8, my + 2)]) {
      if (!setze('kandelaber', x, y, rng)) continue;
      lichter.add(GlowLight(x + 0.5, y + 0.5, 1.8, 3.6, const Color(0xFFFFDDA4), 1));
      leuchte(x + 0.5, y + 0.5, 0.9, const Color(0xFFFFD79A));
    }
    for (final (x, y) in [(3, h + 4), (7, h + 5), (12, h + 4)]) {
      if (setze('marktstand', x, y, rng, rand: 1)) belegt.addAll([Pt(x - 1, y), Pt(x - 1, y + 1)]);
    }
    setze('litfass', (w * 0.68).round(), h + 5, rng, rand: 1);
    setze('litfass', w + 5, 3, rng, rand: 1);
    if (!kutschen && setze('telefonzelle', w + 6, 6, rng, rand: 1)) lichter.add(GlowLight(w + 6.9, 6.9, 1.0, 2.6, const Color(0xFFFFE2A8), 0.8));
    for (final (x, y) in [(mx - 2, my + 3), (mx + 3, my - 2), (9, h + 8), (w - 3, h + 6)]) {
      setze('bank', x, y, rng, rand: 1);
    }
    setze(wagen, (w * 0.5).round(), Altstadt.bahnVon, rng, farbe: kutschen ? '#5A3A22' : lacke[2]);
    setze(wagen, -4, h - 3, rng, farbe: lacke[3]);
    for (var x = 1; x < w + 1; x++) {
      if (x % 9 < 6) setze('poller', x, h + 2, rng, farbe: x % 9 == 5 ? null : 's');
    }
    for (var y = 1; y < h; y++) {
      if (y % 8 < 5) setze('poller', w + 2, y, rng, farbe: y % 8 == 4 ? null : 'o');
    }
    if (wetter == 'laub') {
      // Zwei Baumreihen am Markt, im Oktober das Schönste daran.
      for (var x = 2; x < w + 6; x += 5) {
        setze('baum', x, h + 5 + (x ~/ 5) % 2 * 3, rng, groesse: 0.95 + rng.nextDouble() * 0.35, rand: 1);
      }
      for (var y = 3; y < h; y += 5) {
        setze('baum', w + 5, y, rng, groesse: 0.95 + rng.nextDouble() * 0.35, rand: 1);
      }
    }
    for (final t in _ringGeordnet) {
      final d = abstand[t]!;
      if (t.x < 0 || t.y < 0 || d < 3 || d > 10) continue;
      final wahl = rng.nextDouble();
      if (wahl < 0.022) {
        setze('kuebel', t.x, t.y, rng, rand: 1);
      } else if (wahl < 0.034) {
        setze('raeder', t.x, t.y, rng, rand: 1);
      } else if (wahl < (wetter == 'laub' ? 0.11 : 0.06) && d > (wetter == 'laub' ? 4 : 6)) {
        setze('baum', t.x, t.y, rng, groesse: 0.8 + rng.nextDouble() * 0.2, rand: 1);
      }
    }
    zeichen.add((c) => s.male(c, spiegel, reichweite.toDouble()));
    if (wetter == 'laub') zeichen.add(_laub);
  }

  /// Herbst auf dem Markt: Blätter auf dem Pflaster, dicht unter den Bäumen.
  void _laub(Canvas c) {
    final rng = Rng(0x6c617562);
    final baeume = [for (final d in dinge) if (d.art == 'baum') Offset(d.x + 0.5, d.y + 0.5)];
    for (final t in _ringGeordnet) {
      final d = deckkraft(abstand[t]!);
      if (d < 0.15) continue;
      final m = Offset(t.x + 0.5, t.y + 0.5);
      final nah = baeume.isEmpty ? 9.0 : baeume.map((b) => (b - m).distance).reduce(math.min);
      final n = nah < 1.2 ? 22 : nah < 2.4 ? 13 : nah < 3.6 ? 5 : rng.nextInt(3);
      Laub.streue(c, Rect.fromLTWH(t.x.toDouble(), t.y.toDouble(), 1, 1), n, rng);
    }
  }

  void _tannenhoehe(Rng rng) {
    final s = sender!, r = reichweite;
    _flaeche('asphalt', Sendehoehe.strasseX, -r, Sendehoehe.strasseX + 1, s.strasseY + 1);
    _flaeche('asphalt', Sendehoehe.strasseX, s.strasseY, w + 3, s.strasseY + 1);
    zeichen
      ..add(s.male)
      ..add(s.schein);
    if (setze('sendemast', s.mastX, Sendehoehe.mastY, rng)) {
      for (final z in Sendehoehe.warnlichter) {
        lichter.add(GlowLight(s.mastX + 0.5, Sendehoehe.mastY + 0.5, z, 2.2, const Color(0xFFFF4A38), 0.6));
      }
      for (var dy = -1; dy <= 2; dy++) {
        for (var dx = -1; dx <= 2; dx++) {
          belegt.add(Pt(s.mastX + dx, Sendehoehe.mastY + dy));
        }
      }
    }
    final hausX = s.mastX + 4, hausY = Sendehoehe.mastY + 2;
    if (setze('technikhaus', hausX, hausY, rng)) {
      belegt.addAll([Pt(hausX - 1, hausY), Pt(hausX, hausY - 1), Pt(hausX - 1, hausY - 1)]);
      lichter.add(GlowLight(hausX + 0.4, hausY + 1.0, 0.6, 2.8, const Color(0xFFFFC777), 0.8));
    }
    const lacke = ['#7D2E2A', '#3E5C74', '#C9BC9A', '#4C5A48'];
    for (final (i, x) in [w * 0.16, w * 0.42, w * 0.74].indexed) {
      setze('auto', x.round(), s.strasseY + (i.isEven ? 0 : 1), rng, farbe: lacke[i]);
    }
    setze('auto', Sendehoehe.strasseX + 1, (h * 0.45).round(), rng, farbe: lacke[3]);
    for (var y = -r + 2; y < h; y += 6) {
      setze('laterne', Sendehoehe.strasseX + 2, y, rng);
    }
    for (var x = 3; x < w; x += 8) {
      setze('laterne', x, -2, rng);
    }
    for (var x = -r; x <= w + 3; x += 2) {
      setze('stange', x, s.strasseY + 2, rng);
    }
    for (var y = -r; y < s.strasseY; y += 3) {
      setze('stange', Sendehoehe.strasseX - 1, y, rng);
    }
    for (final t in _ringGeordnet) {
      final d = abstand[t]!, tief = s.hang(t.x + 0.5, t.y + 0.5);
      if (boden[t] == 'asphalt') continue;
      if (tief > -0.6) {
        // Wipfel am Hang, darunter öffnet sich der Blick ins Tal.
        if (tief < 2.4 && rng.chance(0.62)) {
          setze('wipfel', t.x, t.y, rng);
        } else if (tief > 1.8 && rng.chance(0.26)) {
          setze('haus', t.x, t.y, rng, groesse: 0.5 + rng.nextDouble() * 0.12);
        }
        continue;
      }
      if (d >= 3 && rng.chance(d <= 4 ? 0.26 : 0.55)) {
        if (setze('tanne', t.x, t.y, rng, groesse: 0.85 + rng.nextDouble() * 0.5, rand: rng.chance(0.5) ? 1 : 0)) continue;
      }
      if (d >= 2 && rng.chance(0.05)) setze('fels', t.x, t.y, rng, groesse: 0.9 + rng.nextDouble() * 0.5);
    }
  }

  /// Zwei Gleise vor dem Bahnsteig, dahinter der Wald mit der Schneise.
  void _bergbahnhof(Rng rng) {
    final b = bergbahn!, r = reichweite;
    for (final yc in b.gleise) {
      _flaeche('schotter', -r, yc.floor() - 1, w + r, yc.floor() + 1);
    }
    zeichen
      ..add((c) {
        for (final yc in b.gleise) {
          _schienen(c, yc, -r.toDouble(), (w + r).toDouble());
        }
      })
      ..add(b.male);
    for (final (i, (y, _)) in Bergbahn.stuetzen.indexed) {
      setze('seilstuetze', b.trasse, y, rng, farbe: '$i');
    }
    setze('seile', b.trasse, -2, rng);
    setze('gueterwagen', 5, b.gleise.last.floor(), rng);
    for (var x = 5; x < 11; x++) {
      belegt.add(Pt(x, b.gleise.last.floor()));
    }
    for (final x in [-3, w + 3]) {
      if (setze('lichtsignal', x, b.gleise.first.floor() + 2, rng)) lichter.add(GlowLight(x + 0.5, b.gleise.first.floor() + 2.6, 1.4, 2.0, const Color(0xFFFF5A46), 0.8));
    }
    // Vorplatz im Westen: zwei Laternen, ein eingeschneiter Wagen.
    for (final y in [2, 10, 18]) {
      setze('laterne', -3, y, rng);
    }
    setze('auto', -5, 7, rng, farbe: '#C9D3DC');
    setze('auto', -5, 12, rng, farbe: '#3E5C74');
    for (final t in _ringGeordnet) {
      final d = abstand[t]!;
      if (boden[t] != 'schnee' || b.inSchneise(t.x, t.y) || (t.x < 0 && t.x > -9 && t.y > -2 && t.y < h)) continue;
      if (d >= 2 && rng.chance(t.y > h ? 0.3 : 0.62)) {
        if (setze('tanne', t.x, t.y, rng, groesse: 0.85 + rng.nextDouble() * 0.6, rand: rng.chance(0.4) ? 1 : 0)) continue;
      }
      if (d >= 2 && rng.chance(0.05)) setze('fels', t.x, t.y, rng, groesse: 0.9 + rng.nextDouble() * 0.5);
    }
  }

  /// Kai mit Kränen und Frachter hinter der Karte, Speicher im Norden und am
  /// Fleet; im Becken davor liegt nur, was niedrig ist.
  void _hafen(Rng rng) {
    if (hafen!.offen) return _strom(rng);
    final f = hafen!, r = reichweite, ost = f.kaiOst, sued = f.kaiSued;
    _flaeche('platten', Hafen.fleetOst, -2, ost - 1, -1);
    _flaeche('platten', Hafen.fleetOst, h, ost - 1, sued - 1);
    _flaeche('platten', ost - 6, -r, ost - 1, -1);
    // Gleise der Hafenbahn und der Kräne, ins Pflaster eingelassen.
    zeichen.add((c) {
      _rillen(c, Offset(-r.toDouble(), -4.6), Offset(ost - 6.5, -4.6), 0.5);
      _rillen(c, Offset(ost - 3.0, -r.toDouble()), Offset(ost - 3.0, -1.4), 1.5);
    });
    dinge.add(_Ding('frachter', f.schiffX.floor(), Hafen.schiffY.floor() + 1, 1, 9, rng.nextUint32()));
    for (final (x, y, last) in [(ost - 5, -7, 1), (ost - 5, -13, 0)]) {
      if (!setze('hafenkran', x, y, rng, farbe: '$last')) continue;
      belegt.addAll([for (var dy = -1; dy < 4; dy++) for (var dx = -1; dx < 5; dx++) Pt(x + dx, y + dy)]);
    }
    const breiten = [6, 5, 7, 5, 6, 7];
    final nord = <(int, int)>[];
    for (var x = -14, i = 0; x + breiten[i % 6] <= ost - 7; i++) {
      nord.add((x, breiten[i % 6]));
      x += breiten[i % 6];
    }
    for (final (i, (x, b)) in nord.indexed) {
      setze('speicher', x, -8, rng, farbe: 's$b${i == nord.length - 1 ? 'e' : ''}');
    }
    for (var y = Hafen.fleetNord, i = 2; y < f.zeileBis; i++) {
      final b = breiten[i % 6];
      setze('speicher', Hafen.fleetWest - 1, y, rng, farbe: 'w$b${y + b >= f.zeileBis ? 'e' : ''}');
      y += b;
    }
    for (var x = 2; x < ost - 7; x += 7) {
      setze('laterne', x, -2, rng);
    }
    for (var y = 3; y < sued - 1; y += 7) {
      setze('laterne', Hafen.fleetOst + 1, y, rng);
    }
    for (var x = 1; x < ost - 1 && f.streifenSued; x += 5) {
      setze('hafenpoller', x, sued - 1, rng);
    }
    for (var y = -9; y < (f.streifenOst ? sued - 1 : 0); y += 5) {
      setze('hafenpoller', ost - 1, y, rng, farbe: 'o');
    }
    // Im Becken: Kahn an der Mauer, Schlepper auf Fahrt, Dalben und Tonnen.
    if (!_schwimmtBei(3, sued, 8)) setze('schute', 3, sued, rng);
    setze('schlepper', (w * 0.45).round(), math.max(h, sued) + 6, rng, rand: 1);
    for (final (x, y) in [((w * 0.2).round(), math.max(h, sued) + 3), ((w * 0.72).round(), math.max(h, sued) + 3), (math.max(w, ost) + 3, (h * 0.5).round()), (math.max(w, ost) + 3, h - 1), (-2, sued + 4)]) {
      setze('dalben', x, y, rng, rand: 1);
    }
    for (final (x, y) in [((w * 0.9).round(), math.max(h, sued) + 6), (math.max(w, ost) + 6, (h * 0.75).round()), ((w * 0.1).round(), math.max(h, sued) + 7)]) {
      setze('boje', x, y, rng, rand: 1);
    }
    for (final t in _ringGeordnet) {
      if (boden[t] == 'becken' || t.y > -2 && t.x > -2 || t.y < -7 || t.y == -5 || t.x < Hafen.fleetOst && t.y > Hafen.fleetNord - 2) continue;
      if (rng.chance(0.07)) setze('ladung', t.x, t.y, rng, groesse: 0.9 + rng.nextDouble() * 0.2);
    }
  }

  /// Mitten auf dem Strom: hinten am anderen Ufer eine Zeile Speicher mit Licht, sonst nur Tonnen und ein Schlepper.
  void _strom(Rng rng) {
    final f = hafen!.flotte;
    final x0 = f.left.floor(), y0 = f.top.floor(), x1 = f.right.ceil(), y1 = f.bottom.ceil();
    const breiten = [6, 5, 7, 5, 6, 7];
    for (var x = x0 - 8, i = 0; x < x1 - 2; i++) {
      final b = breiten[i % 6];
      setze('speicher', x, y0 - 10, rng, farbe: 's$b');
      x += b;
    }
    for (final (x, y) in [(x0 - 4, y0 - 2), (x1 + 3, y0 + 3), (x1 + 6, y1 - 1), (x0 + 5, y1 + 6), (x0 - 7, y1 - 3)]) {
      setze('boje', x, y, rng, rand: 1);
    }
    for (final (x, y) in [(x0 + 1, y0 - 4), (x0 + 3, y0 - 4), (x1 + 3, y0 - 3)]) {
      setze('dalben', x, y, rng, rand: 1);
    }
    setze('schlepper', x0 + 9, y1 + 5, rng, rand: 1);
  }

  /// Bäume und Schilf am Ufer, auf dem Wasser Seerosen, Schwäne, Bojen und Jollen.
  void _see(Rng rng) {
    final s = hafen! as See;
    double weit(Pt t) => t.y + 0.5 - s.ufer(t.x + 0.5);
    for (final (x, y) in [(-9, h - 6), (w + 9, 4), (w + 4, h + 6), (-6, 6)]) {
      if (s.nass(x, y)) setze('jolle', x, y, rng, rand: 2);
    }
    for (final (x, y) in [((w * 0.62).round(), h + 1), ((w * 0.7).round(), h + 2), (-5, (h * 0.55).round()), (w + 11, (h * 0.6).round())]) {
      if (s.nass(x, y)) setze('schwan', x, y, rng, rand: 1);
    }
    for (final (x, y) in [((w * 0.85).round(), h + 5), (-4, h + 2), ((w * 0.4).round(), h + 7)]) {
      if (s.nass(x, y)) setze('boje', x, y, rng, rand: 1);
    }
    if (!s.hatUfer) return;
    for (final t in _ringGeordnet) {
      final d = weit(t), vorSteg = t.x > 10 && t.x < 20;
      if (d > 1.1 && d < 2.4 && !vorSteg && rng.chance(0.38)) {
        setze('schilf', t.x, t.y, rng, groesse: 0.8 + rng.nextDouble() * 0.4);
      } else if (d > 2.4 && d < 5 && !vorSteg && rng.chance(0.12)) {
        setze('seerosen', t.x, t.y, rng);
      } else if (d < -1.2 && abstand[t]! >= 2) {
        if (rng.chance(0.3) && setze(rng.chance(0.25) ? 'tanne' : 'baum', t.x, t.y, rng, groesse: 0.95 + rng.nextDouble() * 0.5, rand: 1)) continue;
        if (rng.chance(0.12)) setze('busch', t.x, t.y, rng, groesse: 0.8 + rng.nextDouble() * 0.4);
      }
    }
  }

  /// Häuserzeilen am anderen Ufer der schmalen Kanäle, Turm und Kuppel dahinter, Gondeln und bunte Pfähle im Wasser.
  void _lagune(Rng rng) {
    final f = hafen! as Lagune, r = reichweite;
    if (setze('kuppelkirche', (w * 0.62).round(), -11, rng)) lichter.add(GlowLight(w * 0.62 + 1.5, -9.4, 2.2, 5.0, const Color(0xFFFFC777), 0.6));
    if (setze('campanile', -11, -11, rng)) lichter.add(const GlowLight(-9.6, -9.6, 7.8, 4.4, Color(0xFFFFC777), 0.7));
    const breiten = [5, 4, 3, 5, 4, 5, 3, 4];
    void haus(int x, int y, int b, bool ost, {bool ecke = false}) {
      if (!setze('palazzo', x, y, rng, farbe: '${ost ? 'o' : 's'}$b${ecke ? 'e' : ''}')) return;
      final d = deckkraft(abstand[Pt(x, y)]!), m = b / 2;
      final (lx, ly) = ost ? (x + 1.4, y + m + 0.4) : (x + m + 0.4, y + 1.4);
      lichter
        ..add(GlowLight(lx, ly, 0.9, 2.9, const Color(0xFFFFD08A), 0.8 * d))
        ..add(GlowLight(lx, ly, 2.0, 3.0, const Color(0xFFFFC777), 0.42 * d));
    }

    haus(-10, Lagune.front, 5, false, ecke: true);
    var i = 0;
    for (var x = 0; x < w + 10; i++) {
      final b = breiten[i % 8];
      // Hin und wieder bleibt eine schmale Gasse frei.
      haus(x, Lagune.front, b, false, ecke: i % 4 == 3);
      x += b + (i % 4 == 3 ? 1 : 0);
    }
    i = 2;
    final gang = f.brueckeY.floor();
    for (var y = 0; y < h + 10; i++) {
      var b = breiten[i % 8];
      if (y <= gang && y + b > gang) {
        // Hinter der Brücke öffnet sich eine Gasse.
        if (gang - y >= 3) haus(Lagune.front, y, gang - y, true);
        y = gang + 2;
        continue;
      }
      haus(Lagune.front, y, b, true);
      y += b;
    }
    for (final (x, y) in [(Lagune.weg, gang - 1), (Lagune.weg, gang + 3), (6, Lagune.weg), (17, Lagune.weg), (28, Lagune.weg)]) {
      if (setze('kandelaber', x, y, rng)) lichter.add(GlowLight(x + 0.5, y + 0.5, 1.8, 3.4, const Color(0xFFFFDDA4), 1));
    }
    // Im Wasser: Gondeln, bunte Pfähle, weiter draußen Bündel aus Holz.
    final s = f.kaiSued, o = f.kaiOst;
    for (final (x, y, quer) in [(4, s + 1, true), (11, s + 1, true), (o + 1, 4, false), (o + 1, h - 9, false), (9, -2, true), (-2, 21, false), ((w * 0.86).round(), s + 3, true)]) {
      if (setze('gondel', x, y, rng, farbe: quer ? 'q' : null)) lichter.add(GlowLight(x + (quer ? 2.3 : 0.5), y + (quer ? 0.5 : 2.3), 0, 1.5, const Color(0xFFFFD79A), 0.7));
    }
    for (final (x, y, rot) in [(1, s, false), (7, s + 1, true), (14, s + 1, false), (28, s, true), (w - 4, s + 2, false), (o, 1, true), (o, 8, false), (o, h - 13, true), (o, h - 5, false)]) {
      setze('pali', x, y, rng, farbe: rot ? 'r' : null);
    }
    for (final (x, y) in [((w * 0.3).round(), s + 7), ((w * 0.68).round(), s + 9), (o + 7, (h * 0.45).round()), (-3, s + 6)]) {
      setze('dalben', x, y, rng, rand: 1);
    }
    for (final t in _ringGeordnet) {
      if (f.nass(t.x, t.y) || t.y > Lagune.weg && t.x > Lagune.weg || t.x < -r || !rng.chance(0.05)) continue;
      if (t.y == Lagune.weg && t.x > 0 || t.x == Lagune.weg && t.y > 0) setze('kuebel', t.x, t.y, rng, rand: 1);
    }
  }

  /// Liegt ab Kachel ([x], [y]) auf [breit] Kacheln schon ein Raum der Karte?
  bool _schwimmtBei(int x, int y, int breit) => [for (var i = -1; i <= breit; i++) for (var j = 0; j < 4; j++) map.charAt(x + i, y + j)].any((z) => z != TileChar.void_);

  /// Zwei Schienen, bündig im Pflaster, von [a] nach [b]; [spur] ist der halbe Abstand.
  void _rillen(Canvas c, Offset a, Offset b, double spur) {
    final quer = (b - a).dx.abs() > (b - a).dy.abs() ? Offset(0, spur) : Offset(spur, 0);
    for (final s in const [-1.0, 1.0]) {
      final o = quer * s;
      for (final (f, d) in const [(Color(0xCC1A1B1F), 0.17), (Color(0xFF6E757D), 0.075), (Color(0xCCD3DCE4), 0.024)]) {
        c.drawLine(a + o, b + o, Paint()
          ..color = f
          ..strokeWidth = d);
      }
    }
  }

  void _wueste(Rng rng) {
    final t0 = tal!;
    zeichen.add(t0.male);
    setze('felsgrab', t0.grabX, t0.grabY, rng);
    setze('laster', (w * 0.66).round(), h + 4, rng);
    lichter
      ..add(GlowLight(t0.grabX - 2.0, t0.grabY + 2.2, 1.2, 5.4, const Color(0xFFFFC27A), 0.85))
      ..add(GlowLight(t0.schnitt.center.dx, t0.schnitt.center.dy, 0.6, 3.6, const Color(0xFFFFC27A), 0.55));
    for (final (dx, dy) in const [(-2, 3), (1, 4), (3, 3)]) {
      setze('saeule', t0.grabX + dx - (dx < 0 ? Wuestental.breit : 0), t0.grabY + dy, rng);
    }
    setze('saeule', w + 3, (h * 0.55).round(), rng);
    setze('saeule', w + 4, (h * 0.55).round() + 3, rng);
    for (final t in _ringGeordnet) {
      if (t0.hoehe(t.x, t.y, abstand[t]!) > 0) setze('felswand', t.x, t.y, rng);
    }
    // Eine kleine Palmengruppe hinten, sonst stehen Palmen einzeln.
    final oase = Offset(w * 0.12, -3);
    for (final t in _ringGeordnet) {
      final d = abstand[t]!;
      final o = Offset(t.x + 0.5, t.y + 0.5);
      if (belegt.contains(t) || t0.schnitt.inflate(0.9).contains(o) || t0.vorplatz.contains(o)) continue;
      final nah = (o - oase).distance < 3.6;
      if (d >= 5 && rng.chance(0.05)) {
        if (setze('duene', t.x, t.y, rng, groesse: 0.8 + rng.nextDouble() * 0.7, rand: 2)) continue;
      }
      if (d >= 2 && rng.chance(nah ? 0.34 : 0.02)) {
        if (setze('palme', t.x, t.y, rng, groesse: 0.8 + rng.nextDouble() * 0.45, rand: nah ? 0 : 1)) continue;
      }
      if (d >= 2 && rng.chance(0.07)) {
        if (setze('fels', t.x, t.y, rng, groesse: 0.6 + rng.nextDouble() * rng.nextDouble() * 1.3, rand: 1)) continue;
      }
      if (d >= 2 && rng.chance(0.06)) setze('dornbusch', t.x, t.y, rng, groesse: 0.75 + rng.nextDouble() * 0.5, rand: 1);
    }
  }

  // ---------------------------------------------------------------------------
  // Backen

  late final Stempelkasten _stempel;

  Kulisse backen(double res) {
    _stempel = Stempelkasten(res * 2);
    final ring = _ringGeordnet.where((t) => deckkraft(abstand[t]!) > 0).toList();
    dinge.sort((a, b) {
      final d = (a.x + a.y).compareTo(b.x + b.y);
      return d != 0 ? d : a.x.compareTo(b.x);
    });
    const zelle = 512.0, rand = 4.0;
    final kacheln = <(int, int), List<Pt>>{};
    final dingeJe = <(int, int), List<_Ding>>{};
    void eintragen<T extends Object>(Map<(int, int), List<T>> ziel, Rect r, T? wert) {
      for (var j = ((r.top - rand) / zelle).floor(); j <= ((r.bottom + rand) / zelle).floor(); j++) {
        for (var i = ((r.left - rand) / zelle).floor(); i <= ((r.right + rand) / zelle).floor(); i++) {
          final liste = ziel[(i, j)] ??= [];
          if (wert != null) liste.add(wert);
        }
      }
    }

    // Vor dem Zug ragen Fahrwerk und Wagenkasten über die Bodenkacheln auf.
    for (final t in ring) {
      eintragen(kacheln, Iso.tileBounds(t.x, t.y, tiefer * 2, 36), t);
    }
    for (final d in dinge) {
      eintragen(dingeJe, d.grenzen, d);
    }
    // Der Berg ragt über seine Bodenkacheln hinaus.
    if (alpen case final a?) eintragen(dingeJe, a.feld, null);
    if (schloss case final s?) eintragen(dingeJe, s.feld, null);
    final maske = _maske();
    final stuecke = <KulissenStueck>[];
    final schluessel = {...kacheln.keys, ...dingeJe.keys}.toList()..sort((a, b) => a.$2 != b.$2 ? a.$2.compareTo(b.$2) : a.$1.compareTo(b.$1));
    for (final k in schluessel) {
      final rect = Rect.fromLTWH(k.$1 * zelle, k.$2 * zelle, zelle, zelle);
      final tiles = kacheln[k] ?? const <Pt>[];
      final ds = dingeJe[k] ?? const <_Ding>[];
      if (!tiles.any((t) => Iso.tileBounds(t.x, t.y, tiefer * 2).overlaps(rect)) && ds.isEmpty && !(alpen?.feld.overlaps(rect) ?? false) && !(schloss?.feld.overlaps(rect) ?? false)) continue;
      // In Weltkoordinaten aufnehmen, dann gerastert backen.
      if (Schonung.an) {
        final hoch = tiefer * Iso.unitZ;
        final v = Verteiler(rect.translate(0, hoch))..translate(0, hoch);
        _zeichneZelle(v, tiles, ds, maske);
        final teile = v.fertig().ausschnitte(res);
        if (teile.isNotEmpty) stuecke.add(KulissenStueck.spaet(teile));
        continue;
      }
      final rec = PictureRecorder();
      final c = Canvas(rec);
      final gross = rect.inflate(rand);
      c.clipRect(gross);
      c.saveLayer(gross, Paint());
      _zeichneZelle(c, tiles, ds, maske);
      c.restore();
      final welt = rec.endRecording();
      Image? backe() {
        try {
          final rec2 = PictureRecorder();
          final c2 = Canvas(rec2);
          c2.scale(res);
          c2.translate(-gross.left, -gross.top);
          c2.drawPicture(welt);
          final pic = rec2.endRecording();
          final bild = pic.toImageSync((gross.width * res).ceil(), (gross.height * res).ceil());
          pic.dispose();
          return bild;
        } catch (_) {
          return null;
        }
      }

      final quelle = Rect.fromLTWH(rand * res, rand * res, zelle * res, zelle * res);
      final ziel = rect.translate(0, tiefer * Iso.unitZ);
      final bild = backe();
      if (bild != null) {
        welt.dispose();
        stuecke.add(KulissenStueck(ziel, quelle, bild, null));
      } else {
        stuecke.add(KulissenStueck(ziel, quelle, null, tiefer == 0 ? welt : _versetzt(welt)));
      }
    }
    maske?.dispose();
    _stempel.dispose();
    alpen?.dispose();
    return Kulisse._(stuecke, lichter, [
      for (final d in dinge)
        if ((d.art == 'baum' || d.art == 'tanne') && deckkraft(abstand[Pt(d.x, d.y)]! + 2) > 0.95) (x: d.x + 0.5 + versatz, y: d.y + 0.5 + versatz, groesse: d.groesse),
    ], meer, moor, sender, bergbahn, schloss, hafen);
  }

  Picture _versetzt(Picture welt) {
    final rec = PictureRecorder();
    Canvas(rec)
      ..translate(0, tiefer * Iso.unitZ)
      ..drawPicture(welt);
    return rec.endRecording();
  }

  /// Ausblendmaske: ein Bildpunkt je Kachel (0 = Kulisse bleibt, 1 = weg),
  /// beim Zeichnen bilinear geglättet.
  Image? _maske() {
    final r = reichweite;
    final gw = w + 2 * r, gh = h + 2 * r;
    final rec = PictureRecorder();
    final c = Canvas(rec);
    final p = Paint()..isAntiAlias = false;
    for (var j = 0; j < gh; j++) {
      for (var i = 0; i < gw; i++) {
        final x = i - r, y = j - r;
        if (karte(x, y)) continue;
        final d = abstand[Pt(x, y)];
        final a = d == null ? 1.0 : 1 - deckkraft(d);
        if (a <= 0) continue;
        p.color = Color.fromRGBO(0, 0, 0, a);
        c.drawRect(Rect.fromLTWH(i.toDouble(), j.toDouble(), 1, 1), p);
      }
    }
    final pic = rec.endRecording();
    try {
      return pic.toImageSync(gw, gh);
    } catch (_) {
      return null;
    } finally {
      pic.dispose();
    }
  }

  void _zeichneZelle(Canvas c, List<Pt> tiles, List<_Ding> ds, Image? maske) {
    c.save();
    Iso.applyGround(c);
    _grund(c, tiles);
    for (final t in tiles) {
      _muster(c, t);
    }
    _stempel.setze(c);
    for (final t in tiles) {
      _uebergang(c, t);
    }
    if (blick == null && zug == null) _kontaktschatten(c, tiles);
    meer?.male(c, tiles);
    moor?.male(c, tiles);
    if (hafen is! Stadtkanal) hafen?.male(c, tiles);
    // Gleise und Straßen enden innerhalb der Ausblendmaske.
    c.clipRect(Rect.fromLTRB(-reichweite + 0.7, -reichweite + 0.7, w + reichweite - 0.7, h + reichweite - 0.7));
    for (final z in zeichen) {
      z(c);
    }
    // Der Kanal schneidet durch Gleise und Pfützen, die schon liegen.
    if (hafen case final Stadtkanal k) k.male(c, tiles);
    c.restore();
    _ausblenden(c, tiles, maske);
    alpen?.male(c);
    schloss?.male(c);
    if (zug case final z?) {
      final maler = ZugMaler(pal, schnee: schnee)..untenrum(c, z);
      for (final l in schlusslaternen) {
        // Die Laterne hängt am Geländer, also in Höhe des Wagenbodens.
        c.save();
        c.translate(0, -tiefer * Iso.unitZ);
        maler.schlusslaterne(c, l.dx, l.dy);
        c.restore();
      }
    }
    // Dinge blenden als Ganzes aus, nach dem Abstand ihres Fußes: So bleibt
    // keine Baumspitze über dem Dunkel hängen. Ferne Dinge werden Schattenriss.
    for (final d in ds) {
      // Beim Eckhaus zählt die Ecke, die der Karte am nächsten steht.
      final nah = (d.art == 'stadthaus' || d.art == 'speicher' || d.art == 'palazzo') && d.farbe!.endsWith('e') ? int.parse(d.farbe![1]) - 1 : 0;
      final fern = deckkraft(abstand[Pt(d.x + nah, d.y)]!);
      // Turm und Kuppel stehen über der Stadt, auch wenn ihr Fuß schon im Dunkeln liegt.
      final a = d.art == 'campanile' || d.art == 'kuppelkirche' ? math.max(fern, 0.8) : fern;
      if (d.art == 'frachter') {
        _schiff(c, d);
        continue;
      }
      if (a >= 0.995) {
        _ding(c, d);
        continue;
      }
      final g = d.grenzen;
      c.saveLayer(g, Paint()..color = Color.fromRGBO(0, 0, 0, a));
      _ding(c, d);
      c.drawRect(
        g,
        Paint()
          ..blendMode = BlendMode.srcATop
          ..color = withAlpha(mix(pal.background, _schwarz, 0.25), (1 - a) * 0.75),
      );
      c.restore();
    }
    if (blick case final b?) {
      b.lichter(c, (x, y) => deckkraft(abstand[Pt(x, y)] ?? 99) > 0.6);
      b.mauer(c);
      b.schleier(c, abstand.keys.toList(), (t) => deckkraft(abstand[t]! + 2));
    }
  }

  /// Der Frachter ist länger als die Kulisse breit: Er verblasst zum Heck hin.
  void _schiff(Canvas c, _Ding d) {
    final g = d.grenzen;
    c.saveLayer(g, Paint());
    _ding(c, d);
    final x = hafen!.schiffX;
    final a = Iso.toScreen(x, Hafen.schiffY + 9), b = Iso.toScreen(x, Hafen.schiffY + 0.5);
    double fern(double v) => deckkraft(-(Hafen.schiffY + v) + 0.5);
    c.drawRect(
      g,
      Paint()
        ..blendMode = BlendMode.dstIn
        ..shader = Gradient.linear(a, b, [for (final v in const [9.0, 6.0, 4.0, 2.0, 0.5]) Color.fromRGBO(0, 0, 0, fern(v))], const [0, 0.35, 0.59, 0.82, 1]),
    );
    c.restore();
  }

  /// Nimmt dem Boden zum Rand hin die Deckkraft.
  void _ausblenden(Canvas c, List<Pt> tiles, Image? maske) {
    final r = reichweite.toDouble();
    c.save();
    Iso.applyGround(c);
    if (maske != null) {
      c.drawImageRect(
        maske,
        Rect.fromLTWH(0, 0, maske.width.toDouble(), maske.height.toDouble()),
        Rect.fromLTWH(-r, -r, maske.width.toDouble(), maske.height.toDouble()),
        Paint()
          ..blendMode = BlendMode.dstOut
          ..filterQuality = FilterQuality.low,
      );
    } else {
      // Ohne Bild: stufig je Kachel ausblenden.
      final p = Paint()..blendMode = BlendMode.dstOut;
      for (final t in tiles) {
        final a = 1 - deckkraft(abstand[t]!);
        if (a <= 0) continue;
        p.color = Color.fromRGBO(0, 0, 0, a);
        c.drawRect(Rect.fromLTWH(t.x.toDouble(), t.y.toDouble(), 1, 1), p);
      }
    }
    c.restore();
  }

  // --- Boden ---------------------------------------------------------------

  (Color, Color) _farben(String stil) {
    final f = pal.fog;
    return switch (stil) {
      'rasen' => (mix(const Color(0xFF34502A), f, 0.18), mix(const Color(0xFF203619), f, 0.18)),
      'kies' => (mix(const Color(0xFF706A61), f, 0.2), mix(const Color(0xFF4E4943), f, 0.2)),
      'schotter' => (mix(const Color(0xFF59534D), f, 0.15), mix(const Color(0xFF3A3632), f, 0.15)),
      'schnee' => (mix(const Color(0xFFDCE4EE), f, 0.08), mix(const Color(0xFFA9B8CC), f, 0.08)),
      'kopfstein' => (mix(const Color(0xFF6A6B70), f, 0.12), mix(const Color(0xFF3F4047), f, 0.12)),
      'platten' => (mix(const Color(0xFF7F7B74), f, 0.14), mix(const Color(0xFF5F5C58), f, 0.14)),
      'asphalt' => (mix(const Color(0xFF303237), f, 0.08), mix(const Color(0xFF222428), f, 0.08)),
      'fels' => (mix(const Color(0xFF4B4641), f, 0.3), mix(const Color(0xFF2B2825), f, 0.3)),
      'becken' => (const Color(0xFF2C474D), const Color(0xFF1F3C44)),
      'beton' => (mix(const Color(0xFF85827A), f, 0.15), mix(const Color(0xFF65625C), f, 0.15)),
      'sand' => (mix(const Color(0xFFB59C70), f, 0.22), mix(const Color(0xFF8C7752), f, 0.22)),
      'tiefe' => (mix(const Color(0xFF22352B), f, 0.3), mix(const Color(0xFF131F1C), f, 0.3)),
      'wuestensand' => (mix(const Color(0xFFC9A46A), f, 0.16), mix(const Color(0xFF9C7644), f, 0.16)),
      _ => (pal.floor, pal.floorAlt),
    };
  }

  /// Weiches Wertrauschen (0..1), zwei Oktaven.
  double _rauschen(double x, double y) {
    double gitter(int i, int j) {
      var n = (i * 374761393 + j * 668265263) & 0x7fffffff;
      n = ((n ^ (n >> 13)) * 1274126177) & 0x7fffffff;
      return (n & 0xffff) / 0xffff;
    }

    double oktave(double x, double y) {
      final i = x.floor(), j = y.floor();
      final fx = x - i, fy = y - j;
      final sx = fx * fx * (3 - 2 * fx), sy = fy * fy * (3 - 2 * fy);
      final a = gitter(i, j), b = gitter(i + 1, j), c = gitter(i, j + 1), d = gitter(i + 1, j + 1);
      return (a + (b - a) * sx) + ((c + (d - c) * sx) - (a + (b - a) * sx)) * sy;
    }

    return oktave(x / 5, y / 5) * 0.7 + oktave(x / 1.7 + 11, y / 1.7 + 7) * 0.3;
  }

  /// Grundfarben als Netz mit Eckfarben: weicher Verlauf ohne Kachelraster.
  void _grund(Canvas c, List<Pt> alle) => Verteiler.inBloecken(c, alle, (tiles) {
    final pos = Float32List(tiles.length * 12);
    final farben = Int32List(tiles.length * 6);
    var k = 0, f = 0;
    for (final t in tiles) {
      final (a, b) = _farben(boden[t]!);
      int ecke(double x, double y) => mix(a, b, 0.1 + 0.6 * _rauschen(x, y)).toARGB32();
      final x0 = t.x - 0.02, y0 = t.y - 0.02, x1 = t.x + 1.02, y1 = t.y + 1.02;
      final c00 = ecke(t.x.toDouble(), t.y.toDouble()), c10 = ecke(t.x + 1.0, t.y.toDouble());
      final c01 = ecke(t.x.toDouble(), t.y + 1.0), c11 = ecke(t.x + 1.0, t.y + 1.0);
      for (final (x, y, col) in [(x0, y0, c00), (x1, y0, c10), (x1, y1, c11), (x0, y0, c00), (x1, y1, c11), (x0, y1, c01)]) {
        pos[k++] = x;
        pos[k++] = y;
        farben[f++] = col;
      }
    }
    final v = Vertices.raw(VertexMode.triangles, pos, colors: farben);
    c.drawVertices(v, BlendMode.dst, Paint());
    v.dispose();
  });

  static const _weiss = Color(0xFFFFFFFF);
  static const _schwarz = Color(0xFF000000);

  void _muster(Canvas c, Pt t) {
    final stil = boden[t]!;
    final rng = Rng((t.x * 73856093) ^ (t.y * 19349663) ^ stil.length * 83492791);
    final (a, b) = _farben(stil);
    final p = Paint();
    double rx() => t.x + rng.nextDouble();
    double ry() => t.y + rng.nextDouble();
    switch (stil) {
      case 'rasen':
        if (rng.chance(0.5)) {
          weicherFleck(c, Offset(rx(), ry()), 0.5 + rng.nextDouble() * 0.7, 0.4 + rng.nextDouble() * 0.4, rng.nextDouble(), rng.chance(0.5) ? shade(a, 0.2) : shade(b, -0.1), 0.42);
        }
        _stempel.streu(stil, t, rng, a, b, (c, rng) {
          final halm = Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.02
            ..strokeCap = StrokeCap.round;
          for (var i = 0; i < 16; i++) {
            final x = rng.nextDouble(), y = rng.nextDouble(), l = 0.05 + rng.nextDouble() * 0.07;
            halm.color = withAlpha(rng.chance(0.5) ? shade(a, 0.28) : shade(b, -0.2), 0.6);
            c.drawLine(Offset(x, y), Offset(x - l + rng.nextDouble() * 0.03, y - l), halm);
          }
        });
        if (rng.chance(0.06)) {
          p.color = rng.chance(0.5) ? const Color(0xCCE8E0C8) : const Color(0xCCD9B44A);
          c.drawCircle(Offset(rx(), ry()), 0.03, p);
        }
      case 'kies' || 'schotter':
        _stempel.streu(stil, t, rng, a, b, (c, rng) {
          final n = stil == 'kies' ? 16 : 22;
          for (var i = 0; i < n; i++) {
            final r = 0.02 + rng.nextDouble() * 0.035;
            p.color = withAlpha(rng.chance(0.5) ? shade(a, 0.25) : shade(b, -0.25), 0.75);
            c.drawOval(Rect.fromCenter(center: Offset(rng.nextDouble(), rng.nextDouble()), width: r * 2, height: r * 1.5), p);
          }
        });
        if (schnee && rng.chance(0.55)) weicherFleck(c, Offset(rx(), ry()), 0.5 + rng.nextDouble() * 0.6, 0.25 + rng.nextDouble() * 0.25, -0.5 + rng.nextDouble(), const Color(0xFFE6EDF6), 0.5);
      case 'schnee':
        // Verwehungen quer zum Wind: helle Rücken, dahinter ein blauer Schatten.
        if (rng.chance(0.42)) {
          final m = Offset(rx(), ry());
          final l = 0.7 + rng.nextDouble() * 1.1, b = 0.16 + rng.nextDouble() * 0.2;
          final wind = -0.62 + rng.nextDouble() * 0.3;
          weicherFleck(c, m + const Offset(0.13, 0.15), l, b, wind, const Color(0xFF7088AE), 0.34);
          weicherFleck(c, m, l * 0.94, b * 0.85, wind, _weiss, 0.6);
        }
        if (rng.chance(0.2)) weicherFleck(c, Offset(rx(), ry()), 0.9, 0.7, 0, const Color(0xFF8094B6), 0.2);
        _stempel.streu(stil, t, rng, a, b, (c, rng) {
          p.color = const Color(0xE6FFFFFF);
          for (var i = 0; i < 4; i++) {
            c.drawCircle(Offset(rng.nextDouble(), rng.nextDouble()), 0.008 + rng.nextDouble() * 0.008, p);
          }
        });
        // Halme und Stoppeln, die herausschauen.
        if (rng.chance(0.08)) {
          final o = Offset(rx(), ry());
          final halm = Paint()
            ..color = const Color(0xB04A4436)
            ..strokeWidth = 0.014
            ..strokeCap = StrokeCap.round;
          for (var i = 0; i < 4; i++) {
            c.drawLine(o + Offset(i * 0.03, i * 0.02), o + Offset(i * 0.03 - 0.12 + i * 0.02, i * 0.02 - 0.13), halm);
          }
        }
      case 'kopfstein':
        _stempel.kopfstein(t, rng, a, b);
      case 'platten':
        _stempel.platten(t, rng, a, b);
      case 'asphalt':
        _stempel.streu(stil, t, rng, a, b, (c, rng) {
          for (var i = 0; i < 10; i++) {
            p.color = withAlpha(rng.chance(0.5) ? _weiss : _schwarz, 0.08 + rng.nextDouble() * 0.08);
            c.drawCircle(Offset(rng.nextDouble(), rng.nextDouble()), 0.012 + rng.nextDouble() * 0.012, p);
          }
        });
        if (rng.chance(0.06)) _riss(c, t, rng, 0.3);
      case 'fels':
        for (var i = 0; i < 2; i++) {
          p.color = withAlpha(rng.chance(0.5) ? shade(a, 0.12) : shade(b, -0.3), 0.3);
          c.drawOval(Rect.fromCenter(center: Offset(rx(), ry()), width: 0.4 + rng.nextDouble() * 0.6, height: 0.3 + rng.nextDouble() * 0.5), p);
        }
        _stempel.streu(stil, t, rng, a, b, (c, rng) {
          for (var i = 0; i < 5; i++) {
            p.color = withAlpha(shade(a, 0.3), 0.5);
            c.drawCircle(Offset(rng.nextDouble(), rng.nextDouble()), 0.015 + rng.nextDouble() * 0.02, p);
          }
        });
        if (rng.chance(0.22)) _riss(c, t, rng, 0.4);
      case 'beton':
        c.drawRect(
          Rect.fromLTWH(t.x + 0.02, t.y + 0.02, 0.96, 0.96),
          Paint()
            ..color = withAlpha(_schwarz, 0.22)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.02,
        );
        for (var i = 0; i < 6; i++) {
          p.color = withAlpha(rng.chance(0.5) ? _weiss : _schwarz, 0.1);
          c.drawCircle(Offset(rx(), ry()), 0.012, p);
        }
        if (schnee && rng.chance(0.5)) weicherFleck(c, Offset(rx(), ry()), 0.6 + rng.nextDouble() * 0.4, 0.3, -0.4, const Color(0xFFE6EDF6), 0.5);
      case 'wuestensand':
        wuestenSand(c, t, rng, a, b, rippen: _rauschen(t.x * 1.7 + 40, t.y * 1.7) > 0.45, stempel: _stempel);
      case 'sand':
        _stempel.streu(stil, t, rng, a, b, (c, rng) {
          for (var i = 0; i < 14; i++) {
            p.color = withAlpha(rng.chance(0.5) ? shade(a, 0.2) : shade(b, -0.2), 0.22);
            c.drawCircle(Offset(rng.nextDouble(), rng.nextDouble()), 0.012 + rng.nextDouble() * 0.015, p);
          }
        });
        if (rng.chance(0.3)) {
          final welle = Paint()
            ..color = withAlpha(shade(b, -0.15), 0.25)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.018;
          final y = ry();
          c.drawPath(Path()
            ..moveTo(t.x.toDouble(), y)
            ..quadraticBezierTo(t.x + 0.5, y - 0.12, t.x + 1.0, y), welle);
        }
    }
  }

  static const _weich = {'schnee', 'rasen', 'sand', 'wuestensand'};

  /// Wo Schnee, Gras oder Sand an Fels und Wege stößt, greift das Weiche in
  /// unregelmäßigen Zungen über: keine Kante wie mit dem Lineal.
  void _uebergang(Canvas c, Pt t) {
    final hier = boden[t]!;
    if (_weich.contains(hier)) return;
    for (final (dx, dy) in const [(0, -1), (1, 0), (0, 1), (-1, 0)]) {
      final stil = boden[Pt(t.x + dx, t.y + dy)];
      if (stil == null || !_weich.contains(stil)) continue;
      final rng = Rng((t.x * 92821) ^ (t.y * 68917) ^ (dx * 3 + dy + 7) * 5179);
      final (a, b) = _farben(stil);
      for (var i = 0; i < 7; i++) {
        final s = (i + rng.nextDouble()) / 7, tief = 0.05 + rng.nextDouble() * rng.nextDouble() * 0.34;
        final quer = 0.1 + rng.nextDouble() * 0.14;
        final m = dx == 0 ? Offset(t.x + s, dy < 0 ? t.y.toDouble() : t.y + 1.0) : Offset(dx < 0 ? t.x.toDouble() : t.x + 1.0, t.y + s);
        final f = mix(a, b, 0.1 + 0.6 * _rauschen(m.dx, m.dy));
        final zunge = Rect.fromCenter(center: m, width: (dx == 0 ? quer : tief) * 2, height: (dx == 0 ? tief : quer) * 2);
        c.drawOval(zunge, Paint()..color = f);
        if (stil == 'rasen') {
          final halm = Paint()
            ..color = shade(f, 0.12)
            ..strokeWidth = 0.022
            ..strokeCap = StrokeCap.round;
          final o = m + Offset(-dx * tief * 0.8, -dy * tief * 0.8);
          for (var k = 0; k < 3; k++) {
            c.drawLine(o, o + Offset(-0.05 + k * 0.03 - 0.03, -0.09), halm);
          }
        }
      }
    }
  }

  void _riss(Canvas c, Pt t, Rng rng, double a) {
    final p = Paint()
      ..color = withAlpha(_schwarz, a)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.016;
    final path = Path()..moveTo(t.x + rng.nextDouble(), t.y.toDouble());
    for (var k = 1; k <= 3; k++) {
      path.lineTo(t.x + rng.nextDouble(), t.y + k / 3);
    }
    c.drawPath(path, p);
  }

  /// Weicher Schatten am Fuß der Außenmauern.
  void _kontaktschatten(Canvas c, List<Pt> tiles) {
    final p = Paint();
    for (final t in tiles) {
      if (abstand[t] != 1) continue;
      final x = t.x.toDouble(), y = t.y.toDouble();
      for (final (dx, dy, a) in [(0, -1, 0.42), (-1, 0, 0.42), (0, 1, 0.28), (1, 0, 0.28)]) {
        if (!wand(t.x + dx, t.y + dy)) continue;
        final (von, bis) = switch ((dx, dy)) {
          (0, -1) => (Offset(x, y), Offset(x, y + 0.55)),
          (-1, 0) => (Offset(x, y), Offset(x + 0.55, y)),
          (0, 1) => (Offset(x, y + 1), Offset(x, y + 0.45)),
          _ => (Offset(x + 1, y), Offset(x + 0.45, y)),
        };
        p.shader = Gradient.linear(von, bis, [withAlpha(_schwarz, a), withAlpha(_schwarz, 0)]);
        c.drawRect(Rect.fromLTWH(x, y, 1, 1), p);
      }
    }
  }

  // --- Zeichen auf dem Boden -------------------------------------------------

  void _schienen(Canvas c, double yc, double x0, double x1) {
    final schwelle = Paint()..color = mix(const Color(0xFF3D3026), pal.fog, 0.2);
    final kante = Paint()..color = withAlpha(_schwarz, 0.35);
    final rng = Rng((yc * 1000).round() & 0x7fffffff);
    for (var x = x0; x < x1; x += 0.72) {
      c.drawRect(Rect.fromLTWH(x + 0.03, yc - 1.32, 0.26, 2.64), kante);
      c.drawRect(Rect.fromLTWH(x, yc - 1.35, 0.26, 2.64), schwelle);
      if (schnee && rng.chance(0.6)) {
        final y = yc - 1.0 + rng.nextDouble() * 1.7;
        weicherFleck(c, Offset(x + 0.13, y), 0.42, 0.13, math.pi / 2, const Color(0xFFE6EDF6), 0.7);
      }
    }
    final stahl = Paint()
      ..color = const Color(0xFF7D8288)
      ..strokeWidth = 0.1;
    final glanz = Paint()
      ..color = const Color(0xFFD9DDE2)
      ..strokeWidth = 0.035;
    final schatten = Paint()
      ..color = withAlpha(_schwarz, 0.4)
      ..strokeWidth = 0.08;
    for (final dy in [-0.95, 0.95]) {
      c.drawLine(Offset(x0, yc + dy + 0.07), Offset(x1, yc + dy + 0.07), schatten);
      c.drawLine(Offset(x0, yc + dy), Offset(x1, yc + dy), stahl);
      c.drawLine(Offset(x0, yc + dy - 0.03), Offset(x1, yc + dy - 0.03), glanz);
    }
  }

  void _strasse(Canvas c, double y0, double y1, double x0, double x1) {
    final rand = Paint()
      ..color = withAlpha(const Color(0xFFE8E4D6), 0.55)
      ..strokeWidth = 0.07;
    c.drawLine(Offset(x0, y0 + 0.18), Offset(x1, y0 + 0.18), rand);
    c.drawLine(Offset(x0, y1 - 0.18), Offset(x1, y1 - 0.18), rand);
    final mitte = Paint()..color = withAlpha(const Color(0xFFE6C55A), 0.85);
    final ym = (y0 + y1) / 2;
    c.drawRect(Rect.fromLTRB(x0, ym - 0.1, x1, ym - 0.04), mitte);
    c.drawRect(Rect.fromLTRB(x0, ym + 0.04, x1, ym + 0.1), mitte);
    final strich = Paint()..color = withAlpha(const Color(0xFFE8E4D6), 0.5);
    for (var x = x0; x < x1; x += 2.2) {
      c.drawRect(Rect.fromLTWH(x, y0 + 0.97, 1.0, 0.07), strich);
      c.drawRect(Rect.fromLTWH(x + 1.1, y1 - 1.04, 1.0, 0.07), strich);
    }
  }

  // --- Dinge -----------------------------------------------------------------

  void _ding(Canvas c, _Ding d) {
    final f = d.fuss;
    final rng = Rng(d.samen & 0x7fffffff);
    c.save();
    if (d.groesse != 1) {
      c.translate(f.dx, f.dy);
      c.scale(d.groesse);
      c.translate(-f.dx, -f.dy);
    }
    final pen = IsoPen(c, d.x.toDouble(), d.y.toDouble());
    switch (d.art) {
      case 'baum':
        _schattenOval(pen, 0.5, 0.55, 0.5);
        props.paint(c, PropDef(type: 'tree', x: d.x, y: d.y));
      case 'busch':
        _schattenOval(pen, 0.5, 0.55, 0.38);
        props.paint(c, PropDef(type: 'bush', x: d.x, y: d.y));
      case 'auto':
        _schattenOval(pen, 0.5, 0.55, 0.62);
        props.paint(c, PropDef(type: 'car', x: d.x, y: d.y, color: d.farbe));
      case 'rundturm':
        weicherFleck(c, pen.p(0.9, 0.7, 0), 86, 40, 0, const Color(0xFF16233C), 0.5);
        maleRundturm(pen, pal, rng, schnee: schnee);
      case 'tanne':
        _tanne(pen, rng);
      case 'palme':
        _schattenOval(pen, 0.5, 0.55, 0.42);
        malePalme(pen, pal, rng);
      case 'fels':
        _fels(pen, rng);
      case 'laube':
        kolonie!.laube(pen, rng, licht: d.farbe != null);
      case 'hecke' || 'zaun':
        kolonie!.einfassung(pen, d.farbe!, rng, hecke: d.art == 'hecke');
      case 'beet':
        kolonie!.beet(pen, rng);
      case 'sonnenblumen':
        kolonie!.sonnenblumen(pen, rng);
      case 'tonne':
        kolonie!.tonne(pen);
      case 'damm':
        kolonie!.damm(pen, d.x, rng);
      case 'absperrung':
        kolonie!.absperrung(pen);
      case 'unterfuehrung':
        kolonie!.unterfuehrung(pen);
      case 'sendemast':
        sender!.mast(pen);
      case 'technikhaus':
        sender!.technikhaus(pen, rng);
      case 'stange':
        sender!.stange(pen);
      case 'seile':
        bergbahn!.seile(pen, d.y);
      case 'seilstuetze':
        bergbahn!.stuetze(pen, int.parse(d.farbe!));
      case 'gueterwagen':
        bergbahn!.gueterwagen(pen, rng);
      case 'lichtsignal':
        bergbahn!.signal(pen);
      case 'stadthaus':
        final f = d.farbe!, ost = f.startsWith('o');
        stadt!.stadthaus(ost ? IsoPen(c, d.x.toDouble(), d.y.toDouble(), east: true) : pen, rng, d.samen, breit: int.parse(f[1]), ecke: f.endsWith('e'));
      case 'kastanie':
        bad!.kastanie(pen, rng);
      case 'handtuch':
        bad!.handtuch(pen, rng);
      case 'schirm':
        bad!.schirm(pen, rng);
      case 'eiswagen':
        bad!.eiswagen(pen);
      case 'speicher':
        final k = d.farbe!, west = k.startsWith('w');
        bauten.speicher(west ? IsoPen(c, d.x.toDouble(), d.y.toDouble(), east: true) : pen, rng, d.samen, breit: int.parse(k[1]), ecke: k.endsWith('e'), amWasser: west);
      case 'palazzo':
        final k = d.farbe!, ost = k.startsWith('o');
        (hafen! as Lagune).palazzo(ost ? IsoPen(c, d.x.toDouble(), d.y.toDouble(), east: true) : pen, rng, d.samen, breit: int.parse(k[1]), ecke: k.endsWith('e'));
      case 'campanile':
        (hafen! as Lagune).campanile(pen, rng);
      case 'kuppelkirche':
        (hafen! as Lagune).kuppelkirche(pen, rng);
      case 'gondel' || 'pali':
        c.translate(0, Hafen.tief * Iso.unitZ);
        d.art == 'pali' ? Lagune.pali(pen, rng, rot: d.farbe == 'r') : Lagune.gondel(pen, rng, quer: d.farbe == 'q');
      case 'hafenkran':
        bauten.kran(pen, rng, last: d.farbe == '1');
      case 'hafenpoller':
        bauten.poller(pen, rng, ost: d.farbe == 'o');
      case 'ladung':
        bauten.ladung(pen, rng);
      case 'frachter' || 'schute' || 'schlepper' || 'dalben' || 'boje' || 'seerosen' || 'schwan' || 'jolle':
        // Was schwimmt, steht auf dem Wasserspiegel.
        c.translate(0, Hafen.tief * Iso.unitZ);
        switch (d.art) {
          case 'frachter':
            bauten.frachter(IsoPen(c, hafen!.schiffX, Hafen.schiffY), rng);
          case 'schute':
            bauten.schute(IsoPen(c, d.x.toDouble(), d.y + 0.3), rng);
          case 'schlepper':
            bauten.schlepper(pen, rng);
          case 'dalben':
            bauten.dalben(pen, rng);
          case 'seerosen':
            See.seerosen(pen, rng);
          case 'schwan':
            See.schwan(pen, rng);
          case 'jolle':
            See.jolle(pen, rng);
          default:
            bauten.boje(pen, rng);
        }
      case 'kirchturm':
        stadt!.kirchturm(pen, rng);
      case 'litfass':
        stadt!.litfass(pen, rng);
      case 'brunnen':
        stadt!.brunnen(pen);
      case 'kandelaber':
        stadt!.kandelaber(pen);
      case 'marktstand':
        stadt!.marktstand(pen, rng);
      case 'bank':
        stadt!.bank(pen);
      case 'poller':
        stadt!.poller(pen, nach: d.farbe);
      case 'kuebel':
        stadt!.kuebel(pen, rng);
      case 'raeder':
        stadt!.raeder(pen, rng);
      case 'telefonzelle':
        _schattenOval(pen, 0.5, 0.55, 0.5);
        props.paint(c, PropDef(type: 'cabinet', gestalt: 'telefonzelle', x: d.x, y: d.y, color: '#D9A92C'));
      case 'felswand':
        tal!.block(c, d.x, d.y, abstand[Pt(d.x, d.y)]!);
      case 'felsgrab':
        tal!.felsgrab(pen);
      case 'saeule':
        tal!.saeule(pen, rng);
      case 'laster':
        tal!.laster(pen);
      case 'felsblock':
        fels!.block(c, d.x, d.y, abstand[Pt(d.x, d.y)]!);
      case 'dornbusch':
        _dornbusch(pen, rng);
      case 'duene':
        _duene(pen, rng);
      case 'laterne':
        _laterne(pen);
      case 'neonpalme':
        _neonpalme(pen);
      case 'mauer':
        _mauerkrone(pen);
      case 'telegrafenmast':
        alpen!.telegrafenmast(pen, d.x + _mastAbstand < w + reichweite ? _mastAbstand.toDouble() : 0);
      case 'signal':
        alpen!.signal(pen);
      case 'schilf' when hafen is See:
        c.translate(0, Hafen.tief * Iso.unitZ * 0.6);
        See.schilf(pen, rng);
      case 'schilf':
        moor!.schilf(pen, rng);
      case 'bult':
        moor!.bult(pen, rng);
      case 'moorbaum':
        moor!.moorbaum(pen, rng);
      case 'bruestung':
        moor!.bruestung(pen, d.x, rng);
      case 'pfeiler':
        moor!.pfeiler(pen, rng);
      case 'kutsche':
        (moor ?? Moor(w, h, reichweite, pal, deckkraft, regen: false)).kutsche(pen, Color(int.parse(d.farbe!.substring(1), radix: 16) | 0xFF000000));
      case 'sperre':
        meer!.sperre(pen);
      case 'rettungsturm':
        meer!.rettungsturm(pen);
      case 'surfbretter':
        meer!.surfbretter(pen);
      case 'sonnenschirm':
        meer!.sonnenschirm(pen);
      case 'wipfel':
        (blick ?? sender!.tal).wipfel(pen, rng);
      case 'haus':
        (blick ?? sender!.tal).haus(pen, rng);
    }
    c.restore();
  }

  /// Mauerkrone hinter der Karte: Mauerstück mit Zinne (Kulisse schloss).
  void _mauerkrone(IsoPen pen) {
    final stein = mix(pal.wall, const Color(0xFF6B5E55), 0.5);
    pen.box(0.0, 0.0, 1.0, 1.0, 0, 0.55, stein, edge: withAlpha(_weiss, 0.08));
    pen.box(0.15, 0.15, 0.85, 0.85, 0.55, 0.9, shade(stein, 0.1), edge: withAlpha(_weiss, 0.08));
  }

  void _schattenOval(IsoPen pen, double u, double v, double r) =>
      weicherFleck(pen.c, pen.p(u, v, 0), r * IsoPen.rx * 1.25, r * IsoPen.ry * 1.25, 0, schnee ? const Color(0xFF16233C) : _schwarz, 0.5);

  void _tanne(IsoPen pen, Rng rng) {
    final c = pen.c;
    _schattenOval(pen, 0.54, 0.58, 0.5);
    pen.cylinder(0.5, 0.5, 0.07, 0, 0.5, const Color(0xFF3E2A1C), rTop: 0.05);
    final gruen = mix(const Color(0xFF21402F), pal.fog, 0.14);
    final fuss = pen.p(0.5, 0.5, 0.28), spitze = pen.p(0.5, 0.5, 2.42) + Offset((rng.nextDouble() - 0.5) * 3, 0);
    final breit = 15.0 + rng.nextDouble() * 4.5;
    const lagen = 7;
    final h = fuss.dy - spitze.dy;
    for (var i = 0; i < lagen; i++) {
      // Jede Lage: ein hängender Kranz aus Zweigen, unten breit, oben schmal.
      final t = i / (lagen - 1);
      final b = breit * (1 - t * 0.8) * (0.93 + rng.nextDouble() * 0.14);
      final m = Offset.lerp(fuss, spitze, i / (lagen + 0.4))!;
      final oben = Offset(m.dx, math.max(spitze.dy, m.dy - h * (0.36 - t * 0.12)));
      final n = 9 - (t * 4).round();
      final zweige = <Offset>[];
      final form = Path()..moveTo(oben.dx, oben.dy);
      for (var k = 0; k <= n; k++) {
        final q = k / n * 2 - 1;
        final e = Offset(m.dx + q * b * (0.95 + rng.nextDouble() * 0.1), m.dy + (1 - q * q) * b * 0.3 + rng.nextDouble() * 1.4);
        zweige.add(e);
        if (k == 0) {
          form.quadraticBezierTo(oben.dx - b * 0.34, m.dy - h * 0.09, e.dx, e.dy);
        } else {
          final v = zweige[k - 1];
          final kerbe = Offset((v.dx + e.dx) / 2, math.min(v.dy, e.dy) - 2.6 - (1 - q.abs()) * 1.4);
          form
            ..lineTo(kerbe.dx, kerbe.dy)
            ..lineTo(e.dx, e.dy);
        }
      }
      form
        ..quadraticBezierTo(oben.dx + b * 0.34, m.dy - h * 0.09, oben.dx, oben.dy)
        ..close();
      final f = shade(gruen, t * 0.12 + (rng.nextDouble() - 0.5) * 0.05);
      c.drawPath(form.shift(const Offset(0, 1.6)), Paint()..color = withAlpha(shade(gruen, -0.7), 0.6));
      c.drawPath(form, Paint()..shader = Gradient.linear(Offset(m.dx - b, 0), Offset(m.dx + b, 0), [shade(f, 0.24), shade(f, 0.02), shade(f, -0.5)], const [0.0, 0.42, 1.0]));
      // Nadelstriche entlang der Zweige, darauf Schnee.
      for (var k = 0; k < zweige.length; k++) {
        final e = zweige[k];
        final q = (e.dx - m.dx) / b;
        final innen = Offset.lerp(e, oben, 0.62)!;
        c.drawLine(innen, e, pen.stroke(withAlpha(shade(f, q < 0.1 ? 0.35 : -0.35), 0.4), 0.6));
        if (!schnee || rng.chance(0.34)) continue;
        final a = Offset.lerp(e, oben, 0.06)!, z = Offset.lerp(e, oben, 0.34 + rng.nextDouble() * 0.16)!;
        final w = 1.5 + (1 - t) * 1.1;
        final polster = Path()
          ..moveTo(a.dx - w * 0.5, a.dy)
          ..quadraticBezierTo((a.dx + z.dx) / 2 - w, (a.dy + z.dy) / 2 - w * 0.9, z.dx, z.dy)
          ..quadraticBezierTo((a.dx + z.dx) / 2 + w, (a.dy + z.dy) / 2 + w * 0.6, a.dx + w * 0.6, a.dy + 0.7)
          ..close();
        c.drawPath(polster, Paint()..color = q > 0.25 ? const Color(0xE0A9BBD4) : const Color(0xF2EEF4FA));
      }
    }
    if (schnee) {
      c.drawPath(
        Path()
          ..moveTo(spitze.dx, spitze.dy - 1)
          ..lineTo(spitze.dx - 2.4, spitze.dy + 6)
          ..quadraticBezierTo(spitze.dx, spitze.dy + 7.4, spitze.dx + 2.0, spitze.dy + 5.4)
          ..close(),
        Paint()..color = const Color(0xF2EEF4FA),
      );
    }
  }


  /// Kantiger Findling: Oberseite hell, linke Flanke im Licht, rechte dunkel.
  void _fels(IsoPen pen, Rng rng) {
    final c = pen.c;
    _schattenOval(pen, 0.52, 0.58, 0.42);
    final grau = art == 'wueste' ? mix(const Color(0xFFA07A50), pal.fog, 0.2) : mix(const Color(0xFF6B6862), pal.fog, 0.26);
    void stein(Offset o, double r) {
      double z() => 0.86 + rng.nextDouble() * 0.28;
      final l = o + Offset(-r * z(), -r * 0.18), lo = o + Offset(-r * 0.62 * z(), -r * 0.78 * z()), ro = o + Offset(r * 0.42 * z(), -r * 0.92 * z());
      final re = o + Offset(r * 0.98 * z(), -r * 0.3), ru = o + Offset(r * 0.66 * z(), r * 0.34), lu = o + Offset(-r * 0.6 * z(), r * 0.38);
      final kern = o + Offset(r * 0.1, -r * 0.34 * z());
      final f = shade(grau, (rng.nextDouble() - 0.5) * 0.12);
      pen.poly([l, lo, ro, re, ru, lu], pen.stroke(withAlpha(shade(f, -0.65), 0.8), 1.2));
      pen.poly([l, lo, kern, lu], pen.fill(shade(f, 0.08)));
      pen.poly([lo, ro, re, kern], pen.fill(shade(f, 0.3)));
      pen.poly([kern, re, ru], pen.fill(shade(f, -0.42)));
      pen.poly([lu, kern, ru], pen.fill(shade(f, -0.2)));
      c.drawLine(lo, kern, pen.stroke(withAlpha(shade(f, 0.6), 0.4), 0.6));
      c.drawLine(kern, ru, pen.stroke(withAlpha(shade(f, 0.4), 0.3), 0.5));
      if (schnee) {
        final kappe = Path()
          ..moveTo(l.dx + r * 0.1, l.dy - r * 0.2)
          ..lineTo(lo.dx, lo.dy - 1.2)
          ..quadraticBezierTo((lo.dx + ro.dx) / 2, lo.dy - r * 0.34, ro.dx, ro.dy - 1.0)
          ..lineTo(re.dx - r * 0.06, re.dy - r * 0.1)
          ..quadraticBezierTo(kern.dx + r * 0.3, kern.dy - r * 0.1, kern.dx, kern.dy - r * 0.02)
          ..quadraticBezierTo(kern.dx - r * 0.4, kern.dy + r * 0.1, l.dx + r * 0.1, l.dy - r * 0.2)
          ..close();
        c.drawPath(kappe, Paint()..shader = Gradient.linear(l, re, const [Color(0xFFF2F6FB), Color(0xFFB4C4DA)]));
      } else {
        // Moos und Flechten.
        for (var i = 0; i < 4; i++) {
          c.drawCircle(Offset.lerp(lo, ro, rng.nextDouble())!.translate(0, r * (0.14 + rng.nextDouble() * 0.2)), 0.8 + rng.nextDouble(), Paint()..color = withAlpha(shade(grau, i.isEven ? 0.45 : -0.35), 0.35));
        }
      }
    }

    final m = pen.p(0.5, 0.5, 0.05);
    stein(m.translate(9 + rng.nextDouble() * 2, -3.5), 5.6 + rng.nextDouble() * 2);
    stein(m, 11.5);
    stein(m.translate(-9.5, 3.4), 4.6 + rng.nextDouble() * 2);
  }

  /// Trockener Strauch: kahle, krumme Zweige mit wenigen grauen Blättern.
  void _dornbusch(IsoPen pen, Rng rng) {
    final c = pen.c;
    _schattenOval(pen, 0.5, 0.55, 0.32);
    final holz = mix(const Color(0xFF6E5638), pal.fog, 0.18), laub = mix(const Color(0xFF8C8A54), pal.fog, 0.18);
    final fuss = pen.p(0.5, 0.5, 0);
    void zweig(Offset von, double winkel, double laenge, double dicke, int tiefe) {
      final bis = von + Offset(math.cos(winkel) * laenge, math.sin(winkel) * laenge * 0.86);
      final knick = Offset.lerp(von, bis, 0.5)! + Offset((rng.nextDouble() - 0.5) * laenge * 0.3, 0);
      final weg = Path()
        ..moveTo(von.dx, von.dy)
        ..quadraticBezierTo(knick.dx, knick.dy, bis.dx, bis.dy);
      c.drawPath(weg, pen.stroke(shade(holz, -0.45), dicke + 0.8));
      c.drawPath(weg, pen.stroke(shade(holz, winkel < -math.pi / 2 ? 0.22 : -0.05), dicke));
      if (tiefe == 0) {
        for (var i = 0; i < 3; i++) {
          final o = bis + Offset((rng.nextDouble() - 0.5) * 6, (rng.nextDouble() - 0.5) * 5);
          c.drawOval(Rect.fromCenter(center: o, width: 2.8, height: 1.5), Paint()..color = withAlpha(shade(laub, (rng.nextDouble() - 0.4) * 0.6), 0.9));
        }
        return;
      }
      final n = 2 + rng.nextInt(2);
      for (var i = 0; i < n; i++) {
        zweig(Offset.lerp(von, bis, 0.6 + 0.4 * i / n)!, winkel + (rng.nextDouble() - 0.5) * 1.5, laenge * (0.55 + rng.nextDouble() * 0.2), dicke * 0.62, tiefe - 1);
      }
    }

    for (var i = 0; i < 6; i++) {
      zweig(fuss, -math.pi / 2 + (i - 2.5) * 0.42 + (rng.nextDouble() - 0.5) * 0.25, 9 + rng.nextDouble() * 4, 1.7, 2);
    }
  }

  /// Flache Düne: weicher Rücken im Licht, dahinter die Schattenseite. Der
  /// Fuß läuft ohne Kante in den Sand aus.
  void _duene(IsoPen pen, Rng rng) {
    final c = pen.c;
    final (a, b) = _farben('wuestensand');
    final sand = mix(a, b, 0.4);
    final m = pen.p(0.5, 0.5, 0);
    for (final (dx, dy, k) in [(rng.nextDouble() * 40 - 20, -9.0, 0.7), (0.0, 0.0, 1.0)]) {
      final o = m + Offset(dx, dy);
      final hoch = (15 + rng.nextDouble() * 7) * k, breit = (84 + rng.nextDouble() * 12) * k;
      final gipfel = o + Offset((rng.nextDouble() - 0.5) * 34, -hoch);
      final links = o + Offset(-breit, 4), rechts = o + Offset(breit, 1), fuss = o + Offset(gipfel.dx - o.dx + 26, 11);
      final ruecken = Path()
        ..moveTo(links.dx, links.dy)
        ..cubicTo(o.dx - breit * 0.55, o.dy + 1, gipfel.dx - breit * 0.3, gipfel.dy, gipfel.dx, gipfel.dy)
        ..cubicTo(gipfel.dx + 4, gipfel.dy + hoch * 0.5, fuss.dx - 22, fuss.dy - 9, fuss.dx, fuss.dy)
        ..quadraticBezierTo(o.dx - breit * 0.3, o.dy + 14, links.dx, links.dy)
        ..close();
      final schatten = Path()
        ..moveTo(gipfel.dx, gipfel.dy)
        ..cubicTo(gipfel.dx + breit * 0.22, gipfel.dy + 1, o.dx + breit * 0.6, o.dy - 1, rechts.dx, rechts.dy)
        ..quadraticBezierTo(o.dx + breit * 0.6, o.dy + 9, fuss.dx, fuss.dy)
        ..cubicTo(fuss.dx - 22, fuss.dy - 9, gipfel.dx + 4, gipfel.dy + hoch * 0.5, gipfel.dx, gipfel.dy)
        ..close();
      Shader verlauf(Color f) => Gradient.linear(gipfel, o + const Offset(0, 11), [f, withAlpha(f, 0.75), withAlpha(f, 0)], const [0, 0.5, 1]);
      c.drawPath(ruecken, Paint()..shader = verlauf(shade(sand, 0.12)));
      c.drawPath(schatten, Paint()..shader = verlauf(shade(sand, -0.3)));
    }
  }

  /// Leuchtreklame am Straßenrand: eine Palme vor untergehender Sonne aus
  /// Neonröhren, darunter ein Pfeil zur Einfahrt. Ohne Schrift.
  void _neonpalme(IsoPen pen) {
    final c = pen.c;
    const mast = Color(0xFF3A3547);
    _schattenOval(pen, 0.5, 0.55, 0.6);
    for (final u in const [-0.1, 1.1]) {
      pen.cylinder(u, 0.5, 0.055, 0, 1.62, mast);
      pen.cylinder(u, 0.5, 0.1, 0, 0.08, shade(mast, -0.2));
    }
    pen.box(-0.72, 0.42, 1.72, 0.58, 1.5, 3.3, const Color(0xFF1B1730), edge: const Color(0xFF6D5F92));
    pen.onFront(0.58, () {
      void roehre(Path p, Color f, double d) {
        Paint s(Color farbe, double breite) => Paint()
          ..color = farbe
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = breite;
        c.drawPath(p, s(withAlpha(f, 0.22), d * 4.2));
        c.drawPath(p, s(withAlpha(f, 0.5), d * 2.2));
        c.drawPath(p, s(f, d));
        c.drawPath(p, s(mix(f, _weiss, 0.75), d * 0.42));
      }

      const blau = Color(0xFF46E0F5), rosa = Color(0xFFFF5FA8), orange = Color(0xFFFFB04D), gruen = Color(0xFF52F2A8);
      roehre(Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-0.62, 1.6, 1.62, 3.2), const Radius.circular(0.14))), rosa, 0.035);
      // Sonne: Halbkreis über Wellenlinien.
      const m = Offset(0.72, 2.12);
      roehre(Path()..addArc(Rect.fromCircle(center: m, radius: 0.5), 0, math.pi), orange, 0.04);
      for (final (z, b) in const [(2.12, 0.62), (1.99, 0.48), (1.87, 0.32)]) {
        roehre(
          Path()
            ..moveTo(m.dx - b, z)
            ..quadraticBezierTo(m.dx - b / 2, z + 0.05, m.dx, z)
            ..quadraticBezierTo(m.dx + b / 2, z - 0.05, m.dx + b, z),
          blau,
          0.028,
        );
      }
      // Palme: geschwungener Stamm, sieben Wedel.
      const krone = Offset(0.34, 2.72);
      roehre(
        Path()
          ..moveTo(0.02, 1.76)
          ..quadraticBezierTo(0.04, 2.3, krone.dx, krone.dy),
        orange,
        0.05,
      );
      for (final (dx, dz, bx, bz) in const [
        (-0.62, -0.2, -0.34, 0.26), (-0.5, 0.12, -0.2, 0.32), (-0.14, 0.34, -0.02, 0.24), (0.3, 0.3, 0.18, 0.3), //
        (0.62, 0.04, 0.36, 0.34), (0.56, -0.3, 0.4, 0.14), (-0.42, -0.42, -0.34, 0.02),
      ]) {
        roehre(
          Path()
            ..moveTo(krone.dx, krone.dy)
            ..quadraticBezierTo(krone.dx + bx, krone.dy + bz, krone.dx + dx, krone.dy + dz),
          gruen,
          0.042,
        );
      }
    });
    pen.box(-0.3, 0.44, 1.3, 0.56, 1.02, 1.36, const Color(0xFF1B1730), edge: const Color(0xFF6D5F92));
    pen.onFront(0.56, () {
      for (var i = 0; i < 4; i++) {
        final u = -0.08 + i * 0.32;
        final p = Path()
          ..moveTo(u, 1.29)
          ..lineTo(u + 0.13, 1.19)
          ..lineTo(u, 1.09);
        c.drawPath(p, Paint()..color = const Color(0x66FF5FA8)..style = PaintingStyle.stroke..strokeWidth = 0.1);
        c.drawPath(p, Paint()..color = const Color(0xFFFFB3D6)..style = PaintingStyle.stroke..strokeWidth = 0.035);
      }
    });
  }

  void _laterne(IsoPen pen) {
    final c = pen.c;
    final eisen = mix(const Color(0xFF26282C), pal.fog, 0.15);
    _schattenOval(pen, 0.5, 0.55, 0.2);
    pen.cylinder(0.5, 0.5, 0.08, 0, 0.22, eisen, rTop: 0.06);
    c.drawLine(pen.p(0.5, 0.5, 0.2), pen.p(0.5, 0.5, 2.3), pen.stroke(eisen, 2.6));
    final glas = mix(pal.light, const Color(0xFFFFF0C8), 0.35);
    pen.box(0.4, 0.4, 0.6, 0.6, 2.28, 2.62, glas, top: eisen, south: glas, eastC: shade(glas, -0.15));
    final dach = [pen.p(0.36, 0.36, 2.62), pen.p(0.64, 0.36, 2.62), pen.p(0.64, 0.64, 2.62), pen.p(0.36, 0.64, 2.62)];
    final spitze = pen.p(0.5, 0.5, 2.8);
    pen.poly([dach[3], dach[2], spitze], pen.fill(eisen));
    pen.poly([dach[2], dach[1], spitze], pen.fill(shade(eisen, -0.3)));
    if (schnee) pen.poly([dach[3], spitze, dach[2]], pen.fill(const Color(0xCCEEF3F8)));
  }
}
