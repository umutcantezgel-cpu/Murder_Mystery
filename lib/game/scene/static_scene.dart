import 'dart:math' as math;
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart';

import '../../stil/schonung.dart';
import '../iso_math.dart';
import 'becken.dart';
import 'delfinbecken.dart';
import 'figure_painter.dart';
import 'ding_oeffnung.dart';
import 'ding_painter.dart' show DingPainter, Freibad, Museum, Schule;
import 'floor_painter.dart';
import 'haeuser.dart';
import 'kulisse.dart';
import 'kulisse_altstadt.dart';
import 'kulisse_hafen.dart';
import 'lighting.dart' show FensterLicht, GlowLight, WandLicht;
import 'menge.dart';
import 'sitze.dart';
import 'palette.dart';
import 'party_props.dart';
import 'prop_painter.dart';
import 'schatten.dart';
import 'stadtmoebel.dart';
import 'standbild.dart';
import 'stempel.dart';
import 'verteiler.dart';
import 'vorrat.dart';
import 'wall_painter.dart';
import 'wasserlauf.dart';
import 'zug.dart';

enum StaticKind { wall, door, prop, haus, mensch }

/// Ein gecachtes, statisches Objekt der Szene (Wand, Tür, Prop).
class StaticDrawable {
  final StaticKind kind;
  final int x, y;
  final double depth;
  final Rect bounds;

  /// Höhe für Verdeckungstest.
  final double height;

  /// Wird halbtransparent, wenn es den eigenen Spieler verdeckt.
  final bool tall;
  final PropDef? prop;
  final bool east;
  final WallInfo? wall;
  final DoorInfo? door;
  Picture? picture;

  /// Gerastertes Bild von [picture] und [lowPicture] auf einem Bildbogen der
  /// Szene ([StaticScene.boegen]); `null` zeichnet das Picture selbst.
  BogenBild? bild, lowBild;

  /// Niedrige Variante (Cutaway), wenn die Wand den Raum des Spielers nach
  /// Süden/Osten begrenzt.
  Picture? lowPicture;

  /// Räume, deren Süd-/Ostgrenze dieses Objekt ist.
  Set<String> backRooms = const {};

  /// 0 = hoch, 1 = abgesenkt (weich überblendet).
  double cut = 0;

  /// Aktuelle Deckkraft (weich überblendet).
  double alpha = 1;

  StaticDrawable({
    required this.kind,
    required this.x,
    required this.y,
    required this.depth,
    required this.bounds,
    required this.height,
    required this.tall,
    this.prop,
    this.east = false,
    this.wall,
    this.door,
    this.picture,
    this.schluessel,
    Rect? feld,
  }) : feld = feld ?? bounds;

  /// Was gleich heißt, sieht gleich aus und teilt sich im Browser ein Bild.
  final String? schluessel;

  /// Bildfeld samt allem, was dazukommen kann: aufschwingende Türen, Deckel.
  final Rect feld;

  /// Streifen eines Hauses, um das man herumgeht: Es öffnet sich, sobald
  /// jemand dahinter steht ([Hausbild.verdeckt]).
  Hausbild? haus;

  /// Unterlage für das geöffnete Möbel, wenn auf dem geschlossenen etwas steht.
  Picture? offenPicture;

  /// Wer auf dieser Kachel steht, sitzt hier.
  Sitzplatz? sitz;

  /// Einer aus einer Menge ([StaticScene.setzeMenge]). Setzt man sich selbst auf seinen Stuhl, ist er [fort].
  Mensch? mensch;
  bool fort = false;

  /// Grober Silhouetten-Test gegen ein Bildschirm-Rechteck (Spielerfigur).
  ///
  /// Ein einzelnes Möbel zählt erst, wenn es bis zur Mitte von [r] reicht: Die Standuhr gleich neben dem
  /// Detektiv soll man sehen, eine Hecke dagegen besteht aus vielen Stücken und öffnet sich im Ganzen.
  bool occludes(Rect r, {bool nurWennMittig = false}) {
    if (!bounds.overlaps(r)) return false;
    final allein = nurWennMittig && prop != null && !prop!.type.contains('hecke');
    final cx = Iso.sx(x + 0.5, y + 0.5);
    final top = (x + y) * Iso.halfH - height * Iso.unitZ;
    final bottom = (x + y + 2) * Iso.halfH;
    for (final px in allein ? [r.center.dx - 3, r.center.dx + 3] : [r.left + 6, r.center.dx, r.right - 6]) {
      final dx = (px - cx).abs();
      if (dx >= Iso.halfW) continue;
      final t = top + dx * 0.5, b = bottom - dx * 0.5;
      if (b > r.top && t < r.bottom) return true;
    }
    return false;
  }
}

/// Ausschnitt [quelle] eines Bildbogens; im Bild liegt er auf den [StaticDrawable.bounds].
class BogenBild {
  final Image bogen;
  final Rect quelle;

  /// Wo es in der Welt liegt, wenn das nicht der ganze Rahmen des Objekts ist.
  final Rect? ziel;

  /// Der kleine Bogen, auf dem es liegt (nur im Browser).
  final Kleinbogen? seite;

  const BogenBild(this.bogen, this.quelle, {this.ziel, this.seite});
}

/// Ein kleiner Bogen, der erst entsteht, wenn jemand ihn braucht (nur im Browser). Lange unbenutzt, macht er Platz.
class Kleinbogen {
  Kleinbogen(this.bild);
  final Image bild;
  int benutzt = 0;
  int get punkte => bild.width * bild.height;
}

/// Bodenbild eines Raums, im Browser nur ein Quadrat davon.
class FloorTile {
  final Rect dst;
  final Image? _image;
  final Picture? picture;
  final RoomDef? room;

  /// Rastert den Boden erst, wenn er gebraucht wird (im Browser, siehe [Schonung]).
  final Ausschnitt? _spaeter;

  /// Was er kostet, siehe [Rohbild].
  int get kosten => _spaeter?.kosten ?? 0;
  Rohbild? get roh => _spaeter?.roh;
  Image? get image => _spaeter == null ? _image : _spaeter.bild;

  FloorTile(this.dst, this._image, this.picture, this.room) : _spaeter = null;

  FloorTile.spaet(Ausschnitt this._spaeter, this.room) : dst = _spaeter.dst, _image = null, picture = null;

  void zeichne(Canvas c, Paint p) {
    if (_spaeter case final a?) return a.zeichne(c, p);
    if (_image case final b?) {
      c.drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()), dst, p);
    } else if (picture case final bild?) {
      c.drawPicture(bild);
    }
  }

  void dispose() {
    _spaeter?.dispose();
    _image?.dispose();
    picture?.dispose();
  }
}

/// Alles Statische eines Szenarios: Böden (als Bild), Wände, Türen, Props (als Picture).
class StaticScene {
  /// Wechselt nur, wenn eine andere Seite denselben Ort weiterverwendet (`Ortslager`).
  ScenarioDef scenario;
  final ScenePalette pal;
  final WallPainter wallPainter;
  final PropPainter propPainter;
  final List<FloorTile> floors = [];
  final List<StaticDrawable> drawables = [];
  final List<StaticDrawable> doors = [];
  final List<PropDef> lightProps = [];
  final Map<Pt, StaticDrawable> propAt = {};

  /// Möbel, an denen sich von selbst etwas regt, und ob ihre Reihe hier anfängt oder endet.
  late final List<({StaticDrawable d, bool anfang, bool ende})> bewegte = [
    for (final d in propAt.values)
      if (DingPainter.bewegte.contains(d.prop?.gestalt))
        () {
          bool auch(int schritt) {
            final n = propAt[d.east ? Pt(d.x, d.y - schritt) : Pt(d.x + schritt, d.y)];
            return n?.prop?.gestalt == d.prop!.gestalt && n?.east == d.east;
          }

          return (d: d, anfang: !auch(-1), ende: !auch(1));
        }(),
  ];

  /// Wer gerade als Menge am Ort ist (siehe [setzeMenge]).
  List<Mensch> menge = const [];
  final List<StaticDrawable> leute = [];
  static final _maler = FigurePainter();

  /// Stellt [leute] an den Ort, statt derer, die vorher da waren. Zurück kommen die Felder, die sich dadurch ändern.
  List<Rect> setzeMenge(List<Mensch> neue) {
    final felder = <Rect>[];
    drawables.removeWhere((d) {
      if (d.kind != StaticKind.mensch) return false;
      felder.add(d.feld);
      _wuensche.removeWhere((w) => identical(w.$1, d));
      d.picture?.dispose();
      return true;
    });
    menge = neue;
    leute.clear();
    for (final m in neue) {
      final stuhl = sitzplatz(m.x, m.y), o = Iso.toScreen(m.x, m.y), feld = Menge.feld(m).shift(o);
      // Wer keinen Stuhl vorfindet, hat seinen eigenen dabei.
      final quer = math.cos(m.blick).abs() > 0.5, rueck = (quer ? math.cos(m.blick) : math.sin(m.blick)) < 0;
      final eigener = stuhl == null && m.lage == Lage.stuhl ? PropDef(type: 'chair', x: 0, y: 0, gestalt: 'klappstuhl') : null;
      final sitz = stuhl?.sitz ?? (eigener == null ? null : Sitzplatz.auf(eigener, east: quer, rueck: rueck));
      final rec = PictureRecorder(), c = Canvas(rec, feld);
      final fuss = o + (sitz?.versatz ?? Offset.zero);
      // Der Stuhl liegt schon an seinem Platz in der Welt.
      void anDerStelle(void Function() malen) {
        c
          ..save()
          ..translate(-fuss.dx, -fuss.dy);
        malen();
        c.restore();
      }

      void klappstuhl({bool nurLehne = false}) {
        final mitte = Iso.toScreen(0.5, 0.5);
        c
          ..save()
          ..translate(-mitte.dx, -mitte.dy);
        if (nurLehne) c.clipPath(sitz!.lehne(0, 0));
        propPainter.paint(c, eigener!, east: quer, rueck: rueck);
        c.restore();
      }

      c.translate(fuss.dx, fuss.dy);
      Menge.male(
        c, _maler, m,
        sitz: sitz?.hoehe,
        blick: sitz?.blick,
        stuhlDavor: sitz?.davor ?? false,
        stuhl: eigener != null ? (_) => klappstuhl() : stuhl?.picture == null ? null : (_) => anDerStelle(() => c.drawPicture(stuhl!.picture!)),
        lehne: eigener != null
            ? (_) => klappstuhl(nurLehne: true)
            : stuhl?.picture == null
            ? null
            : (_) => anDerStelle(() {
                c.clipPath(sitz!.lehne(stuhl!.x, stuhl.y));
                c.drawPicture(stuhl.picture!);
              }),
      );
      felder.add(feld);
      leute.add(
        StaticDrawable(kind: StaticKind.mensch, x: m.x.floor(), y: m.y.floor(), depth: stuhl == null ? m.x + m.y : stuhl.depth + 0.01, bounds: feld, height: 1, tall: false, picture: rec.endRecording(), schluessel: '${m.schluessel}:${stuhl?.prop?.gestalt}:${sitz?.blick}')
          ..mensch = m,
      );
    }
    drawables.addAll(leute);
    return felder;
  }

  /// Das Möbel, auf dem jemand an dieser Stelle sitzt.
  StaticDrawable? sitzplatz(double x, double y) {
    final d = propAt[Pt(x.floor(), y.floor())];
    return d?.sitz == null || (x - x.floor() - 0.5).abs() > 0.3 || (y - y.floor() - 0.5).abs() > 0.3 ? null : d;
  }

  /// Fenster, die in einen Innenraum schauen (Licht von draußen).
  final List<FensterLicht> fensterLichter = [];

  /// Wandlampen und Lichterketten; sie brennen, solange Strom da ist.
  final List<FensterLicht> wandLichter = [];

  /// Wände mit einem Fenster zum Innenraum: Dahinter sieht man das Wetter.
  final List<StaticDrawable> wetterFenster = [];

  /// Bildbögen: Wände, Türen und Möbel einmal gerastert. Gleiche Wandkacheln
  /// teilen sich ein Bild. So kostet reiche Zeichnung im Spiel nichts.
  final List<Image> boegen = [];

  /// Bilder dieses Orts, die der Browser schon einmal wirklich gezeichnet hat. Erst dann sind sie fertig.
  final Set<Image> gezeichnet = Set.identity();

  /// Die fertigen Stücke der letzten Seite, solange der Ort im [Ortslager] liegt (nur im Browser).
  Standbild? standbild;
  Set<Pt> _openDoors = {};

  /// Wer sich den Ort geliehen hatte (`Ortslager.leihe`), hat vielleicht andere Türen offen gelassen.
  bool fremdeTueren = false;
  late final Rect worldBounds;

  /// Teppiche auf dem Boden, mit eigener Farbe oder `null` für die der Akte.
  List<(Rect, Color?)> teppiche = const [];
  bool aufTeppich(double x, double y) => teppiche.any((t) => t.$1.contains(Offset(x, y)));

  /// Schwimmbecken der Karte.
  late final List<Becken> becken = Becken.aus(map.props);

  /// Wassertiefe bei ([x], [y]); 0 auf trockenem Boden.
  double wassertiefe(double x, double y) {
    for (final b in becken) {
      final t = b.tiefe(x, y);
      if (t > 0) return t;
    }
    return 0;
  }

  /// Umgebung jenseits der Karte (nur Darstellung); `null` ohne Kulisse.
  Kulisse? kulisse;

  StaticScene._(this.scenario, this.pal, this.wallPainter, this.propPainter);

  /// Begehbares Dekor, flach im Boden gezeichnet. Der Ascheneimer gehört dazu:
  /// Er ist ein Suchort, aber kein Hindernis, und soll auch nicht so aussehen.
  static const decorTypes = {'rug', 'bloodstain', 'papers', 'puddle', 'becken', Delfinbecken.typZu, 'party_ascheneimer'};

  /// [resolution] gilt für die Böden, [bogenAufloesung] für Wände und Möbel
  /// (0 lässt sie als Pictures, etwa für den Druck).
  factory StaticScene.build(ScenarioDef s, {double resolution = 1.6, double bogenAufloesung = 2.0}) {
    final pal = ScenePalette.fromTheme(s.theme);
    final scene = StaticScene._(s, pal, WallPainter(pal, wetter: s.theme.weather, schnee: s.theme.verschneit, kulisse: s.theme.backdrop), PropPainter(pal, weather: s.theme.weather, schnee: s.theme.verschneit, kulisse: s.theme.backdrop));
    // Im Browser liegen die Böden im Raster der Stücke des Standbilds und nie feiner: Das spart Speicher und Glättung.
    scene._build(Schonung.an && bogenAufloesung > 0 ? math.min(resolution, bogenAufloesung) : resolution);
    scene._bogenRes = bogenAufloesung;
    if (bogenAufloesung > 0 && !Schonung.an) scene._backeBoegen(bogenAufloesung);
    return scene;
  }

  MapDef get map => scenario.map;

  bool _isWall(int x, int y) {
    final c = map.charAt(x, y);
    return c == TileChar.wall || c == TileChar.window;
  }

  bool _floorLike(int x, int y) {
    final c = map.charAt(x, y);
    return c == TileChar.floor || c == TileChar.door || c == TileChar.lockedDoor;
  }

  bool _isDoor(int x, int y) {
    final c = map.charAt(x, y);
    return c == TileChar.door || c == TileChar.lockedDoor;
  }

  /// Himmelsrichtungen, in denen die Wand bei ([x], [y]) weitergeht, siehe
  /// [WallInfo.nachbarn].
  int _mauerzug(int x, int y) {
    bool da(int a, int b) => _isWall(a, b) || _isDoor(a, b);
    return (da(x, y - 1) ? 1 : 0) + (da(x - 1, y) ? 2 : 0) + (da(x, y + 1) ? 4 : 0) + (da(x + 1, y) ? 8 : 0);
  }

  void _build(double resolution) {
    final w = map.width, h = map.height;
    worldBounds = Rect.fromLTRB(
      -h * Iso.halfW - 64,
      -kWallTall * Iso.unitZ - 64,
      w * Iso.halfW + 64,
      (w + h) * Iso.halfH + 64,
    );
    kulisse = Kulisse.baue(scenario, pal, propPainter);
    final imHaus = {
      for (final b in map.bauten)
        for (var y = b.y; y < b.y + b.l; y++)
          for (var x = b.x; x < b.x + b.b; x++) Pt(x, y),
    };
    // Wände. Hohe Wände, die einen Raum zusätzlich nach Süden/Osten begrenzen,
    // bekommen eine niedrige Variante (Cutaway, solange der Spieler dort ist).
    // Das Geländer einer offenen Plattform oder am Kai ist nie hoch.
    int gelaenderAt(int x, int y) => _zug?.gelaender(x, y) ?? _hafen?.gelaender(x, y) ?? 0;
    bool tallAt(int x, int y) => _isWall(x, y) && gelaenderAt(x, y) == 0 && (_floorLike(x, y + 1) || _floorLike(x + 1, y) || _floorLike(x + 1, y + 1));
    bool cuttable(int x, int y) => tallAt(x, y) && _backRooms(x, y).isNotEmpty;
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        if (imHaus.contains(Pt(x, y))) continue;
        if (_isWall(x, y)) {
          final tall = tallAt(x, y);
          final info = WallInfo(
            x: x,
            y: y,
            tall: tall,
            window: map.charAt(x, y) == TileChar.window || _schmuckfenster(x, y, sued: true) || _schmuckfenster(x, y, sued: false),
            // Seiten zu absenkbaren Nachbarn mitzeichnen (sonst Loch im Cutaway).
            // Am Ende des Hauses steht die hohe Wand neben einer niedrigen:
            // auch dort sieht man ihre Seite.
            south: !_isWall(x, y + 1) || (tall && (cuttable(x, y + 1) || !tallAt(x, y + 1))),
            east: !_isWall(x + 1, y) || (tall && (cuttable(x + 1, y) || !tallAt(x + 1, y))),
            southFloor: _floorLike(x, y + 1),
            eastFloor: _floorLike(x + 1, y),
            southKante: !_isWall(x, y + 1),
            eastKante: !_isWall(x + 1, y),
            southStil: _wandStil(x, y, 0, 1),
            eastStil: _wandStil(x, y, 1, 0),
            southDekor: tall ? _dekor(x, y, sued: true) : WandDekor.keins,
            eastDekor: tall ? _dekor(x, y, sued: false) : WandDekor.keins,
            schnee: tall && _amHof(x, y),
            fuge: _zug?.fuge(x, y) ?? false,
            gelaender: gelaenderAt(x, y),
            hofmauer: _hofmauer(x, y),
            girlande: tall && _festlich(x, y),
            zinnen: _zinnen(x, y, tall: tall),
            nachbarn: _mauerzug(x, y),
          );
          final d = StaticDrawable(
            kind: StaticKind.wall,
            x: x,
            y: y,
            depth: x + y + 1.0,
            bounds: Iso.tileBounds(x, y, info.height + (info.zinnen == 0 ? 0 : 0.5), 2),
            height: info.height,
            tall: tall,
            wall: info,
          );
          d.picture = _record(d.bounds, (c) => wallPainter.paintWall(c, info));
          if (tall) {
            final back = _backRooms(x, y);
            if (back.isNotEmpty) {
              final low = info.niedrig();
              d.backRooms = back;
              d.lowPicture = _record(d.bounds, (c) => wallPainter.paintWall(c, low));
            }
          }
          drawables.add(d);
          for (final sued in [if (info.south && info.southFloor) true, if (info.east && info.eastFloor) false]) {
            if (!tall || info.hasWindowFace) continue;
            final lx = sued ? x + 0.5 : x + 1.0, ly = sued ? y + 1.0 : y + 0.5;
            if (const {WandDekor.wandlampe, WandDekor.leuchter}.contains(sued ? info.southDekor : info.eastDekor)) {
              wandLichter.add(FensterLicht(lx, ly, sued: sued, farbe: _lampenlicht, art: WandLicht.lampe));
            }
            if (info.girlande && (sued ? x : y).isEven) wandLichter.add(FensterLicht(lx, ly, sued: sued, farbe: _lampenlicht, art: WandLicht.kette));
          }
          if (info.fensterInnen) wetterFenster.add(d);
          if (info.hasWindowFace) {
            // Zum Innenraum fällt Licht von draußen, nach draußen Lampenlicht.
            for (final sued in [if (info.southFloor) true, if (info.eastFloor) false]) {
              final raum = map.roomAt(sued ? x : x + 1, sued ? y + 1 : y);
              if (raum == null) continue;
              fensterLichter.add(FensterLicht(sued ? x + 0.5 : x + 1.0, sued ? y + 1.0 : y + 0.5, sued: sued, farbe: raum.outdoor ? _ausDemHaus : null));
            }
          }
        } else if (_isDoor(x, y)) {
          final alongX = _isWall(x - 1, y) || _isWall(x + 1, y) || !(_isWall(x, y - 1) || _isWall(x, y + 1));
          bool tallAt(int ax, int ay) => _isWall(ax, ay) && (_floorLike(ax, ay + 1) || _floorLike(ax + 1, ay) || _floorLike(ax + 1, ay + 1));
          final pforte = _hafen?.pforte(x, y, alongX: alongX) ?? false;
          final tall = !pforte && (alongX ? (tallAt(x - 1, y) || tallAt(x + 1, y)) : (tallAt(x, y - 1) || tallAt(x, y + 1)));
          final info = DoorInfo(x: x, y: y, alongX: alongX, tall: tall, locked: map.charAt(x, y) == TileChar.lockedDoor, stil: alongX ? _wandStil(x, y, 0, 1) : _wandStil(x, y, 1, 0), schnee: _amHof(x, y), fuge: _zug?.fuge(x, y) ?? false, girlande: _festlich(x, y), zinnen: _zinnen(x, y, tall: tall), pforte: pforte);
          final d = StaticDrawable(
            kind: StaticKind.door,
            x: x,
            y: y,
            depth: x + y + 1.0,
            bounds: Iso.tileBounds(x, y, (tall ? kWallTall : 0.7) + (info.zinnen == 0 ? 0 : 0.5), 4),
            height: tall ? kWallTall : 0.6,
            tall: tall,
            door: info,
          );
          d.picture = _record(d.bounds, (c) => wallPainter.paintDoor(c, info, open: false));
          if (tall) {
            final back = _backRooms(x, y, door: true);
            if (back.isNotEmpty) {
              d.backRooms = back;
              d.lowPicture = _record(d.bounds, (c) => wallPainter.paintDoor(c, _lowDoor(info), open: false));
            }
          }
          drawables.add(d);
          doors.add(d);
        }
      }
    }
    if (map.bauten.isNotEmpty) _baueHaeuser(resolution);
    // Erst jetzt die Böden: In nassen Plätzen spiegeln sich die Wände.
    _buildFloors(resolution);
    // Props
    for (final p in map.props) {
      if (decorTypes.contains(p.type)) {
        if (p.type == 'becken' && propPainter.light(p) != null) lightProps.add(p);
        continue;
      }
      final spec = p.spec;
      if ((!spec.blocks && spec.height <= 0) || p.gestalt == 'stadt_leer') continue;
      final blick = _sitzBlick(p);
      final reihe = p.type == 'party_tafel' || p.type == 'party_buffet' || p.type == 'party_tor' ? _anschluss(p) : Anschluss.allein;
      final east = reihe.breite + reihe.tiefe > 2
          ? p.type == 'party_tor' && reihe.tiefe > 1
          : blick != null ? blick.dx != 0 : _isWall(p.x - 1, p.y) && !_isWall(p.x, p.y - 1);
      final rueck = blick != null && (blick.dx < 0 || blick.dy < 0);
      final hgt = math.max(0.3, p.hoehe);
      final extra = switch (p.type) {
        _ when p.gestalt == 'ofen' || p.gestalt == 'palme' => 0.65,
        _ when p.gestalt == 'uebertragungswagen' || p.gestalt == 'funkgeraet' => 0.5,
        _ when p.gestalt == 'sicherungskasten' => 0.35,
        'tree' => 0.4,
        'car' => 0.2,
        'clock' => 0.2,
        _ => 0.15,
      };
      final g = p.gestalt ?? '';
      final eigen = g.startsWith('stadt_')
          ? Stadtmoebel.ueberstand(g)
          : g.startsWith('bad_')
              ? Freibad.ueberstand(g)
              : g.startsWith('schul_')
                  ? Schule.ueberstand(g)
                  : g.startsWith('mus_') ? Museum.ueberstand(g) : null;
      final d = StaticDrawable(
        kind: StaticKind.prop,
        x: p.x,
        y: p.y,
        depth: p.x + p.y + 1.0 + Museum.tiefe(p.gestalt),
        bounds: Iso.tileBounds(p.x, p.y, hgt + extra + (eigen?.$2 ?? 0), eigen != null ? eigen.$1 : p.gestalt == 'palme' || p.gestalt == 'pal_pfau' ? 34 : (p.type == 'car' || p.type == 'tree' ? 22 : 8)),
        height: hgt,
        tall: spec.tall,
        prop: p,
        east: east,
        feld: DingOeffnung.kann(p) ? DingOeffnung.feld(p) : null,
      );
      // Polstersitze im Freien werden zur Gartenbank.
      final garten = (p.gestalt == null || p.gestalt == 'schemel') && (p.type == 'seat' || p.type == 'armchair') && (map.roomAt(p.x, p.y)?.outdoor ?? false);
      // Auf der offenen Plattform steht keine Stehlampe, sondern eine Laterne.
      final laterne = p.type == 'lamp' && p.gestalt == null && _zug != null && (map.roomAt(p.x, p.y)?.outdoor ?? false);
      final bild = garten
          ? PropDef(type: 'party_bank', x: p.x, y: p.y)
          : laterne
              ? PropDef(type: 'lamp', gestalt: 'bahnlaterne', x: p.x, y: p.y)
              : p;
      d.picture = _record(d.bounds, (c) => propPainter.paint(c, bild, east: east, rueck: rueck && !garten, reihe: reihe));
      d.sitz = Sitzplatz.auf(bild, east: east, rueck: rueck && !garten);
      if (const {'geraetekiste', 'gemaelde', 'piano'}.contains(p.gestalt ?? p.type)) {
        d.offenPicture = _record(d.bounds, (c) => propPainter.paint(c, bild, east: east, reihe: reihe, offen: true));
      }
      drawables.add(d);
      propAt[Pt(p.x, p.y)] = d;
      if (spec.light) lightProps.add(p);
    }
    for (final b in becken) {
      if (b.delfin != null) continue;
      final x = b.feld.right.round(), y = b.feld.center.dy.floor();
      final d = StaticDrawable(
        kind: StaticKind.prop,
        x: x,
        y: y,
        depth: x + y + 0.4,
        bounds: Iso.tileBounds(x - 1, y, 0.5, 8).expandToInclude(Iso.tileBounds(x, y, 0.5, 8)),
        height: 0.36,
        tall: false,
      );
      d.picture = _record(d.bounds, b.leiter);
      drawables.add(d);
    }
  }

  /// Häuser der Stadtkarte, jedes als ein Bild in senkrechten Streifen.
  void _baueHaeuser(double res) {
    final stadt = Altstadt(map.width, map.height, pal, schnee: scenario.theme.verschneit);
    for (final b in map.bauten) {
      final h = Hausbild(b, stadt, pal);
      // Abends fällt aus offenen Läden Licht auf die Straße, aus den Stuben etwas auf die Wand.
      final (vx, vy) = b.ost ? (b.x + b.b + 0.7, b.y + b.l / 2) : (b.x + b.b / 2, b.y + b.l + 0.7);
      if (Altstadt.offen(b.samen)) kulisse?.lichter.add(GlowLight(vx, vy, 0.5, 3.4, const Color(0xFFFFC777), 1));
      kulisse?.lichter.add(GlowLight(vx, vy, 1.9, 2.8, const Color(0xFFFFD79A), b.samen.isEven ? 0.6 : 0.4));
      BogenBild? bogen(void Function(Canvas) male) {
        if (Schonung.an) return null;
        final rec = PictureRecorder();
        final c = Canvas(rec)
          ..scale(res)
          ..translate(-h.rahmen.left, -h.rahmen.top);
        male(c);
        final pic = rec.endRecording();
        try {
          final bild = pic.toImageSync((h.rahmen.width * res).ceil(), (h.rahmen.height * res).ceil());
          boegen.add(bild);
          return BogenBild(bild, Offset.zero & Size(h.rahmen.width * res, h.rahmen.height * res));
        } catch (_) {
          return null;
        } finally {
          pic.dispose();
        }
      }

      final ganz = bogen(h.male), tief = bogen(h.maleGrundriss);
      // Ohne Bild teilen sich die Streifen eine Aufnahme des ganzen Hauses.
      final hoch = ganz == null ? _record(h.rahmen, h.male) : null, flach = tief == null ? _record(h.rahmen, h.maleGrundriss) : null;
      for (final s in h.streifen) {
        BogenBild? teil(BogenBild? b) => b == null
            ? null
            : BogenBild(b.bogen, Rect.fromLTRB((s.feld.left - h.rahmen.left) * res, 0, (s.feld.right - h.rahmen.left) * res, h.rahmen.height * res));
        Picture bild(BogenBild? b, Picture? aufnahme) => _record(s.feld, (c) {
              c.clipRect(s.feld);
              b == null ? c.drawPicture(aufnahme!) : c.drawImageRect(b.bogen, b.quelle, s.feld, Paint()..filterQuality = FilterQuality.medium);
            });
        final g = teil(ganz), t = teil(tief);
        drawables.add(StaticDrawable(
          kind: StaticKind.haus,
          x: b.x,
          y: b.y,
          depth: s.tiefe,
          bounds: s.feld,
          height: h.hoehe,
          tall: false,
        )
          ..haus = h
          ..bild = g
          ..lowBild = t
          ..picture = bild(g, hoch)
          ..lowPicture = bild(t, flach));
      }
      hoch?.dispose();
      flach?.dispose();
    }
  }

  /// Reihe gleicher Tische, in der [p] steht.
  Anschluss _anschluss(PropDef p) {
    int lauf(int dx, int dy) {
      var n = 0;
      while (_dinge[Pt(p.x + dx * (n + 1), p.y + dy * (n + 1))]?.type == p.type) {
        n++;
      }
      return n;
    }

    final n = lauf(0, -1), o = lauf(1, 0), s = lauf(0, 1), w = lauf(-1, 0);
    return Anschluss(nord: n > 0, ost: o > 0, sued: s > 0, west: w > 0, breite: o + w + 1, tiefe: n + s + 1);
  }

  static const _tische = {'table', 'desk', 'counter', 'pool_table', 'piano', 'party_tafel', 'party_buffet', 'party_theke'};
  static const _sitze = {'chair', 'armchair', 'sofa', 'seat', 'bar_stool'};

  /// Wohin ein Sitzmöbel zeigt: zum Tisch daneben, sonst zu Kamin, Fernseher,
  /// Tisch oder Teppich in der Nähe. `null` = wie die Wand es vorgibt.
  Offset? _sitzBlick(PropDef p) {
    if (!_sitze.contains(p.type)) return null;
    // Vor dem großen Bild oder dem Rednerpult sitzt das Publikum: Alle Stühle im Saal schauen dorthin.
    if (p.gestalt == 'klappstuhl') {
      final saal = map.roomAt(p.x, p.y)?.id;
      if (map.props.any((d) => const {'mus_hochzeitsbild', 'lesepult', 'mikrofonpult'}.contains(d.gestalt) && d.y < p.y && map.roomAt(d.x, d.y)?.id == saal)) return const Offset(0, -1);
    }
    const richtungen = [Offset(0, 1), Offset(1, 0), Offset(0, -1), Offset(-1, 0)];
    String? art(Offset r, int n) => _dinge[Pt(p.x + r.dx.toInt() * n, p.y + r.dy.toInt() * n)]?.type;
    // Sofas in einer Reihe zeigen alle zur selben Seite, quer zur Reihe.
    final reihe = p.type == 'sofa' && (art(const Offset(1, 0), 1) == 'sofa' || art(const Offset(-1, 0), 1) == 'sofa');
    final spalte = p.type == 'sofa' && (art(const Offset(0, 1), 1) == 'sofa' || art(const Offset(0, -1), 1) == 'sofa');
    final frei = [
      for (final r in richtungen)
        if (!(reihe && r.dx != 0) && !(spalte && r.dy != 0)) r,
    ];
    if (!reihe && !spalte) {
      for (final r in frei) {
        if (_tische.contains(art(r, 1))) return r;
      }
      // Auf einem Hocker dreht man sich zu dem, woran man gerade arbeitet.
      if (Sitzplatz.hocker.contains(p.gestalt ?? p.type)) {
        for (final r in frei) {
          final d = _dinge[Pt(p.x + r.dx.toInt(), p.y + r.dy.toInt())];
          if (d != null && d.spec.blocks && !_sitze.contains(d.type)) return r;
        }
      }
    }
    // Reihen entscheiden gemeinsam: das nächste Ziel vor irgendeinem Teil.
    final teile = <Pt>[Pt(p.x, p.y)];
    if (reihe || spalte) {
      final l = reihe ? const Pt(1, 0) : const Pt(0, 1);
      for (final s in const [1, -1]) {
        for (var n = 1; _dinge[Pt(p.x + l.x * n * s, p.y + l.y * n * s)]?.type == 'sofa'; n++) {
          teile.add(Pt(p.x + l.x * n * s, p.y + l.y * n * s));
        }
      }
    }
    for (var n = 1; n <= 3; n++) {
      for (final r in frei) {
        for (final t in teile) {
          final x = t.x + r.dx.toInt() * n, y = t.y + r.dy.toInt() * n;
          if ([for (var k = 1; k <= n; k++) k].any((k) => _isWall(t.x + r.dx.toInt() * k, t.y + r.dy.toInt() * k))) continue;
          final d = _dinge[Pt(x, y)]?.type;
          if (d == 'fireplace' || d == 'tv' || d == 'rug' || d == 'party_kamin' || _tische.contains(d)) return r;
        }
      }
    }
    return null;
  }

  DoorInfo _lowDoor(DoorInfo d) => DoorInfo(x: d.x, y: d.y, alongX: d.alongX, tall: false, locked: d.locked, stil: d.stil);

  WandStil _stil(int x, int y) {
    final r = map.roomAt(x, y);
    return (_zug?.balg(r) ?? false) ? WandStil.balg : wandStil(r, scenario.theme.backdrop);
  }

  /// Leere Wohnräume mit Holzboden bekommen einen Teppich in die Mitte. Er ist
  /// nur gezeichnet: Gehen kann man dort wie zuvor.
  Iterable<Rect> _stubenteppiche(Iterable<FloorGroup> raeume) sync* {
    for (final g in raeume) {
      if (g.outdoor || g.room == null || (g.style != 'planks' && g.style != 'parquet')) continue;
      final felder = g.tiles.where((t) => map.charAt(t.x, t.y) == TileChar.floor).toSet();
      if (felder.length < 15 || felder.any(_dinge.containsKey)) continue;
      final l = felder.map((t) => t.x).reduce(math.min), r = felder.map((t) => t.x).reduce(math.max);
      final o = felder.map((t) => t.y).reduce(math.min), u = felder.map((t) => t.y).reduce(math.max);
      if (r - l < 3 || u - o < 2) continue;
      yield Rect.fromLTRB(l + 1.0, o + 1.0, r.toDouble(), u.toDouble());
    }
  }

  /// Unter den gedeckten Tafeln eines Festsaals liegt ein großer Teppich, je
  /// Saal in einer anderen Farbe. Vor Türen bleibt der Steinboden frei.
  Iterable<(Rect, Color)> _festteppiche() sync* {
    const farben = [Color(0xFF6E2430), Color(0xFF22405F), Color(0xFF264D3E)];
    for (final (i, id) in _festsaele.indexed) {
      final tische = [for (final p in map.props) if (map.roomAt(p.x, p.y)?.id == id) p];
      var tafeln = Becken.felder(tische, 'party_tafel');
      if (tafeln.isEmpty) tafeln = Becken.felder(tische, 'party_buffet');
      for (final t in tafeln) {
        if (t.width * t.height < 2) continue;
        var l = t.left, o = t.top, r = t.right, u = t.bottom;
        bool frei(Iterable<Pt> reihe) => reihe.every((p) => map.charAt(p.x, p.y) == TileChar.floor && map.roomAt(p.x, p.y)?.id == id && !_naheTuer(p) && !tafeln.any((a) => a != t && a.inflate(0.4).contains(Offset(p.x + 0.5, p.y + 0.5))));
        Iterable<Pt> spalte(double x) => [for (var y = o; y < u; y++) Pt(x.toInt(), y.toInt())];
        Iterable<Pt> zeile(double y) => [for (var x = l; x < r; x++) Pt(x.toInt(), y.toInt())];
        if (frei(spalte(l - 1))) l--;
        if (frei(spalte(r))) r++;
        if (frei(zeile(o - 1))) o--;
        if (frei(zeile(u))) u++;
        yield (Rect.fromLTRB(l, o, r, u).deflate(0.15), farben[i % farben.length]);
      }
    }
  }

  /// Steht man auf der Kachel [p] unmittelbar vor einer Tür?
  bool _naheTuer(Pt p) => const [(0, -1), (1, 0), (0, 1), (-1, 0)].any((r) => _isDoor(p.x + r.$1, p.y + r.$2));

  /// Trittsteine über den Rasen: von Tür zu Tür und zu Bänken und Statuen, auf
  /// dem kürzesten freien Weg und möglichst mit Abstand zur Mauer. Sie sind nur
  /// gezeichnet und liegen allein dort, wo man ohnehin gehen kann.
  Iterable<List<Offset>> _gartenwege(FloorGroup g) sync* {
    if (!g.outdoor || g.style != 'grass') return;
    const richtungen = [(0, -1), (1, 0), (0, 1), (-1, 0)];
    final frei = g.tiles.where((t) => map.charAt(t.x, t.y) == TileChar.floor && (_dinge[t] == null || _dinge[t]!.type == 'rug')).toSet();
    final alle = g.tiles.toSet();
    final tueren = <Pt>[], ziele = <Pt>[];
    for (final t in g.tiles) {
      final ding = _dinge[t];
      if (ding != null && (ding.type == 'statue' || ding.type == 'seat' || ding.type == 'fountain')) {
        for (final (dx, dy) in const [(0, 1), (1, 0), (-1, 0), (0, -1)]) {
          final n = Pt(t.x + dx, t.y + dy);
          if (!frei.contains(n)) continue;
          ziele.add(n);
          break;
        }
      }
      if (frei.contains(t) && richtungen.any((r) => _isDoor(t.x + r.$1, t.y + r.$2))) tueren.add(t);
    }
    if (tueren.isEmpty) return;
    double kosten(Pt p) => richtungen.any((r) => !alle.contains(Pt(p.x + r.$1, p.y + r.$2))) ? 2.2 : 1;
    Offset mitte(Pt p) => Offset(p.x + 0.5, p.y + 0.5);
    final belegt = <Pt>{tueren.first};
    for (final ziel in [...tueren.skip(1), ...ziele]) {
      if (belegt.contains(ziel)) continue;
      final weit = <Pt, double>{ziel: 0}, von = <Pt, Pt>{};
      final offen = <Pt>[ziel];
      Pt? treffer;
      while (offen.isNotEmpty) {
        offen.sort((a, b) => weit[b]!.compareTo(weit[a]!));
        final p = offen.removeLast();
        if (belegt.contains(p)) {
          treffer = p;
          break;
        }
        for (final (dx, dy) in richtungen) {
          final n = Pt(p.x + dx, p.y + dy);
          if (!frei.contains(n)) continue;
          final k = weit[p]! + kosten(n);
          if (k >= (weit[n] ?? double.infinity)) continue;
          weit[n] = k;
          von[n] = p;
          if (!offen.contains(n)) offen.add(n);
        }
      }
      if (treffer == null) continue;
      final weg = <Pt>[treffer];
      while (von[weg.last] != null && weg.last != ziel) {
        weg.add(von[weg.last]!);
      }
      belegt.addAll(weg);
      yield [for (final p in weg) mitte(p)];
    }
    // Das letzte Stück bis auf die Schwelle.
    for (final t in tueren) {
      for (final (dx, dy) in richtungen) {
        if (_isDoor(t.x + dx, t.y + dy)) yield [mitte(t), mitte(t) + Offset(dx * 0.4, dy * 0.4)];
      }
    }
  }

  /// Mauer an einer verschneiten Außenfläche: Auf ihr liegt Schnee.
  bool _amHof(int x, int y) {
    if (!scenario.theme.verschneit) return false;
    for (final (dx, dy) in const [(0, 1), (1, 0), (1, 1)]) {
      if (map.roomAt(x + dx, y + dy)?.outdoor ?? false) return true;
    }
    return false;
  }

  late final Color _lampenlicht = mix(pal.light, const Color(0xFFFFB870), 0.55);

  /// Festsäle im Keller und in der Burg: Räume mit gedeckten Tafeln.
  late final Set<String> _festsaele = {
    if (const {'keller', 'burg', 'burgsommer'}.contains(scenario.theme.backdrop))
      for (final r in map.rooms)
        if (!r.outdoor && map.props.where((p) => (p.type == 'party_tafel' || p.type == 'party_buffet') && map.roomAt(p.x, p.y)?.id == r.id).length >= 3) r.id,
  };

  /// Schaut die Wand bei ([x], [y]) in einen Festsaal? Dort hängen Wimpel und
  /// eine Lichterkette.
  bool _festlich(int x, int y) => _festsaele.isNotEmpty && [map.roomAt(x, y + 1), map.roomAt(x + 1, y)].any((r) => r != null && _festsaele.contains(r.id));

  /// Wandkachel, die nur an Höfe und Plätze grenzt, nicht an ein Zimmer.
  /// Zinnen auf den Außenmauern der Burg: hinten auf jeder hohen Mauer, vorn
  /// nur auf der niedrigen Brüstung unter freiem Himmel. Zum Raum hin
  /// aufgeschnittene Wände bleiben flach.
  int _zinnen(int x, int y, {required bool tall}) {
    if (!scenario.theme.backdrop.startsWith('burg')) return 0;
    bool leer(int dx, int dy) => map.charAt(x + dx, y + dy) == TileChar.void_;
    if (tall) return (leer(0, -1) ? WallInfo.zinneNord : 0) | (leer(-1, 0) ? WallInfo.zinneWest : 0);
    if (!_hofmauer(x, y)) return 0;
    return (leer(0, 1) ? WallInfo.zinneSued : 0) | (leer(1, 0) ? WallInfo.zinneOst : 0);
  }

  bool _hofmauer(int x, int y) {
    var hof = false;
    for (var dy = -1; dy <= 1; dy++) {
      for (var dx = -1; dx <= 1; dx++) {
        final r = map.roomAt(x + dx, y + dy);
        if (r == null) continue;
        if (!r.outdoor) return false;
        hof = true;
      }
    }
    return hof;
  }

  /// Bauweise der Seite, mit der die Wandkachel ([x], [y]) nach ([dx], [dy])
  /// schaut. Zwischen zwei Gartenflächen steht eine Hecke, und das Gewächshaus
  /// ist auch von außen aus Glas.
  WandStil _wandStil(int x, int y, int dx, int dy) {
    if (_istHecke(x, y)) return WandStil.hecke;
    // Der Übergang zwischen zwei Wagen ist auch von außen ein Faltenbalg.
    if (_zug case final z? when map.roomAt(x + dx, y + dy) == null && z.balg(map.roomAt(x - dx, y - dy))) return WandStil.balg;
    final s = _stil(x + dx, y + dy);
    // Auch zum Wasser hin ist die Wand eines Schiffs aus Brettern.
    if (scenario.theme.backdrop == 'see' && s == WandStil.mauer && _amSchiff(x, y)) return WandStil.bord;
    final frei = s == WandStil.mauer || map.roomAt(x + dx, y + dy) == null;
    bool haus(int ax, int ay) => map.roomAt(ax, ay) != null && _stil(ax, ay) == WandStil.glas;
    return frei && (haus(x - 1, y) || haus(x + 1, y) || haus(x, y - 1) || haus(x, y + 1)) ? WandStil.glas : s;
  }

  /// Grenzt die Wandkachel an einen Raum an Bord?
  bool _amSchiff(int x, int y) {
    for (var dy = -1; dy <= 1; dy++) {
      for (var dx = -1; dx <= 1; dx++) {
        if (map.roomAt(x + dx, y + dy)?.id.startsWith('schiff') ?? false) return true;
      }
    }
    return false;
  }

  bool _istHecke(int x, int y) {
    if (!scenario.theme.hausMitGarten || const {'altstadt', 'bergbahnhof', 'hafen', 'see', 'lagune'}.contains(scenario.theme.backdrop)) return false;
    var garten = false;
    for (var dy = -1; dy <= 1; dy++) {
      for (var dx = -1; dx <= 1; dx++) {
        final r = map.roomAt(x + dx, y + dy);
        if (r == null) continue;
        if (!r.outdoor || (r.floor != 'grass' && r.floor != 'gravel')) return false;
        garten = true;
      }
    }
    return garten;
  }

  late final Color _ausDemHaus = shade(mix(pal.light, const Color(0xFFFFC98A), 0.5), -0.15);

  /// Räume, in denen es kein Fenster geben kann oder darf.
  static final _fensterlos = RegExp('keller|cellar|gruft|crypt|gew(oe|ö)lbe|kammer|vorrat|pantry|archiv|fundus|studio|regie|kabine|magazin|lager|schuppen|turm|windfang|durchgang');

  /// Fenster in der Außenwand eines Zimmers, gleichmäßig über die Wand
  /// verteilt: von innen zum Hof oder ins Freie, von außen erleuchtet. Nur
  /// Darstellung nach dem Raumplan, nie ein Hinweis.
  bool _schmuckfenster(int x, int y, {required bool sued}) {
    Pt lage(int l, int v) => sued ? Pt(x + l, y + v) : Pt(x + v, y + l);
    bool frei(int l) {
      final w = lage(l, 0), f = lage(l, 1);
      return map.charAt(w.x, w.y) == TileChar.wall && _floorLike(f.x, f.y);
    }

    if (!frei(0) || !frei(-1) || !frei(1)) return false;
    final davor = lage(0, 1), dahinter = lage(0, -1);
    final vorn = map.roomAt(davor.x, davor.y), hinten = map.roomAt(dahinter.x, dahinter.y);
    if (vorn == null) return false;
    final RoomDef zimmer;
    if (vorn.outdoor) {
      if (hinten == null || hinten.outdoor) return false;
      zimmer = hinten;
    } else {
      if (hinten == null ? map.charAt(dahinter.x, dahinter.y) != TileChar.void_ : !hinten.outdoor) return false;
      zimmer = vorn;
    }
    if (_fensterlos.hasMatch(zimmer.id)) return false;
    final stil = _stil(zimmer.x, zimmer.y);
    final bewohnt = stil == WandStil.stein && zimmer.floor != 'stone';
    if (!bewohnt && stil != WandStil.tapete && stil != WandStil.wagen && stil != WandStil.neon && stil != WandStil.kacheln) return false;
    final ding = _dinge[davor];
    if (ding != null && (ding.hoehe > 0.62 || ding.type == 'sink')) return false;
    final lang = sued ? zimmer.w : zimmer.h, ort = sued ? x - zimmer.x : y - zimmer.y;
    final n = lang ~/ 3;
    return [for (var i = 0; i < n; i++) ((i + 0.5) * lang / n - 0.5).round()].contains(ort);
  }

  late final Map<Pt, PropDef> _dinge = {for (final p in map.props) Pt(p.x, p.y): p};

  /// Schmuck für die Süd- ([sued]) oder Ostseite einer hohen Wand: nur auf
  /// freien Wandstücken im Innenraum, mit Abstand zueinander. Hängt allein von
  /// der Karte ab, nie vom Spielstand oder Täterpfad.
  WandDekor _dekor(int x, int y, {required bool sued}) {
    // Entlang der Wand (l) und davor (v).
    Pt lage(int l, int v) => sued ? Pt(x + l, y + v) : Pt(x + v, y + l);
    bool freieWand(int l) {
      final w = lage(l, 0), f = lage(l, 1);
      return map.charAt(w.x, w.y) == TileChar.wall && map.charAt(f.x, f.y) == TileChar.floor;
    }

    final davor = lage(0, 1);
    final raum = map.roomAt(davor.x, davor.y);
    if (raum == null || !freieWand(0) || !freieWand(-1) || !freieWand(1)) return WandDekor.keins;
    if (raum.outdoor) {
      // Am Haus mit Garten klettert Efeu, wo kein Fenster ist.
      final haus = map.roomAt(lage(0, -1).x, lage(0, -1).y);
      final k = sued ? x : y;
      return scenario.theme.hausMitGarten && haus != null && !haus.outdoor && _stil(davor.x, davor.y) == WandStil.mauer && (k * 5 + (sued ? y : x)) % 4 < 1
          ? WandDekor.efeu
          : WandDekor.keins;
    }
    final ding = _dinge[davor];
    // Über dem Waschbecken hängt schon ein Spiegel.
    if (ding != null && (ding.hoehe > 0.62 || ding.type == 'sink')) return WandDekor.keins;
    // Jede dritte Kachel der Wand kommt in Frage, Lampen und Bilder im Wechsel.
    final l = sued ? x : y;
    final quer = sued ? y : x;
    final stil = _stil(davor.x, davor.y);
    if (stil == WandStil.stein && raum.floor != 'stone') {
      // Bewohnte Räume in der Burg sind dichter behängt.
      return const [WandDekor.leuchter, WandDekor.regal, WandDekor.keins, WandDekor.bild, WandDekor.keins, WandDekor.geweih][(l + quer) % 6];
    }
    if (_festsaele.contains(raum.id) && (l + quer * 2) % 6 == 1) return WandDekor.ballons;
    if ((l + quer * 2) % 3 != 0) return WandDekor.keins;
    final wahl = ((l + quer * 2) ~/ 3 + quer) % 4;
    return switch (stil) {
      WandStil.tapete => const [WandDekor.bild, WandDekor.wandlampe, WandDekor.bild, WandDekor.wandlampe][wahl],
      WandStil.stein when scenario.theme.backdrop == 'wueste' => const [WandDekor.relief, WandDekor.relief, WandDekor.nische, WandDekor.relief][wahl],
      WandStil.stein when scenario.theme.hausMitGarten => const [WandDekor.leuchter, WandDekor.nische, WandDekor.leuchter, WandDekor.schlitz][wahl],
      WandStil.stein => const [WandDekor.wandteppich, WandDekor.leuchter, WandDekor.nische, WandDekor.leuchter, WandDekor.wandteppich, WandDekor.leuchter, WandDekor.schild, WandDekor.leuchter][((l + quer * 2) ~/ 3 + quer) % 8],
      WandStil.kacheln => const [WandDekor.regal, WandDekor.keins, WandDekor.regal, WandDekor.uhr][wahl],
      WandStil.wagen => const [WandDekor.wandlampe, WandDekor.netz, WandDekor.wandlampe, WandDekor.plakat][wahl],
      WandStil.neon => const [WandDekor.plakat, WandDekor.keins, WandDekor.plakat, WandDekor.uhr][wahl],
      WandStil.zelt => const [WandDekor.wandlampe, WandDekor.keins, WandDekor.keins, WandDekor.netz][wahl],
      WandStil.bord => const [WandDekor.wandlampe, WandDekor.netz, WandDekor.wandlampe, WandDekor.keins][wahl],
      WandStil.metall || WandStil.mauer || WandStil.zeltAussen || WandStil.hecke || WandStil.glas || WandStil.waggon || WandStil.balg || WandStil.putz => WandDekor.keins,
    };
  }

  // Im Browser entsteht kein Bogen der ganzen Karte: Das hielt den Rechner beim Betreten eines
  // Ortes viele Sekunden an und füllte die Grafikkarte. Stattdessen wünscht sich, was ins Bild
  // kommt, ein Bild auf einem kleinen Bogen. Gleiche Wände teilen sich eines.
  double _bogenRes = 2;
  double get bogenAufloesung => _bogenRes;
  final Set<(StaticDrawable, bool)> _wuensche = {};
  final Map<String, BogenBild> _jeSchluessel = {};

  static String? _bildSchluessel(StaticDrawable d, bool tief) => switch (d.wall) {
    null => d.schluessel,
    final w => tief ? 'tief:${w.niedrig().bildSchluessel}' : w.bildSchluessel,
  };

  /// Mehr als 128 MB sollen auf kleinen Bögen nicht liegen: Ist der Speicher der Grafikkarte voll, wirft der Browser
  /// Fertiges weg und malt es beim nächsten Blick auf einmal neu.
  static const _bogenGrenze = 32000000;
  final List<Kleinbogen> _kleine = [];

  /// Zählt die Bilder des Spiels, damit Unbenutztes zu erkennen ist.
  int runde = 0;

  /// [d] wird gerade gemalt und wäre als Bild schneller. `false`, wenn es keins braucht oder
  /// gleich eins bekommt.
  bool wuensche(StaticDrawable d, {required bool tief}) {
    if ((tief ? d.lowPicture : d.picture) == null) return false;
    if ((d.haus?.rahmen ?? d.bounds).longestSide * _bogenRes > (d.haus == null ? 1000 : 2000)) return false;
    if (_jeSchluessel[_bildSchluessel(d, tief)] case final b?) {
      tief ? d.lowBild = b : d.bild = b;
      return false;
    }
    _wuensche.add((d, tief));
    return true;
  }

  /// Rastert das nächste Stück Umgebung oder Boden, das in [feld] noch fehlt.
  Rohbild? naechsterGrund(Rect feld) {
    for (final s in kulisse?.stuecke ?? const <KulissenStueck>[]) {
      if (!s.dst.overlaps(feld)) continue;
      for (final t in s.fehlende(feld)) {
        if (t.roh case final roh?) return roh;
      }
    }
    for (final f in floors) {
      if (!f.dst.overlaps(feld)) continue;
      if (f.roh case final roh?) return roh;
    }
    return null;
  }

  /// Hat [d] sein Bild schon? Sonst wünscht es sich eines. Mit [anders] geht es um das Bild, das es als Nächstes braucht,
  /// wenn es sich absenkt oder wieder aufrichtet.
  bool bebildert(StaticDrawable d, {bool anders = false}) {
    final tief = (d.lowPicture != null && d.cut > 0.01) != anders;
    final b = tief ? d.lowBild : d.bild;
    if (b == null) return !wuensche(d, tief: tief);
    b.seite?.benutzt = runde;
    return true;
  }

  /// Erfüllt die ältesten Wünsche, höchstens einen [Vorrat.happen] auf einmal, und gibt das neue Bild zurück.
  Rohbild? erfuelleWuensche() {
    while (_wuensche.isNotEmpty) {
      final (d, tief) = _wuensche.first;
      final Rohbild? roh;
      if (d.haus case final haus?) {
        roh = _backeHaus(haus, tief);
        _wuensche.removeWhere((w) => w.$1.haus == haus && w.$2 == tief);
      } else {
        roh = _backeWuensche();
      }
      if (roh == null) continue;
      _raeumeBoegen();
      return roh;
    }
    return null;
  }

  Kleinbogen _merkeBogen(Image bild) {
    boegen.add(bild);
    final k = Kleinbogen(bild)..benutzt = runde;
    _kleine.add(k);
    return k;
  }

  /// Wirft weg, was am längsten niemand gebraucht hat.
  void _raeumeBoegen() {
    var punkte = _kleine.fold(0, (s, k) => s + k.punkte);
    if (punkte <= _bogenGrenze) return;
    for (final k in [..._kleine]..sort((a, b) => a.benutzt.compareTo(b.benutzt))) {
      if (punkte <= _bogenGrenze * 0.9 || runde - k.benutzt < 120) return;
      punkte -= k.punkte;
      _kleine.remove(k);
      boegen.remove(k.bild);
      gezeichnet.remove(k.bild);
      _jeSchluessel.removeWhere((_, b) => b.seite == k);
      for (final d in drawables) {
        if (d.bild?.seite == k) d.bild = null;
        if (d.lowBild?.seite == k) d.lowBild = null;
      }
      k.bild.dispose();
    }
  }

  /// Ein ganzes Haus wird ein Bild, seine Streifen sind Ausschnitte davon.
  Rohbild? _backeHaus(Hausbild haus, bool tief) {
    // Im selben Raster wie die Stücke des Standbilds: So kommt das Bild dort unverwischt an.
    final res = _bogenRes, r = tief ? haus.rahmenTief : haus.rahmen;
    final x = (r.left * res).floorToDouble() - 1, y = (r.top * res).floorToDouble() - 1;
    var kosten = 0;
    final bild = _rastere((r.right * res - x).ceil() + 1, (r.bottom * res - y).ceil() + 1, (c) {
      c
        ..translate(-x, -y)
        ..scale(res);
      tief ? haus.maleGrundriss(c) : haus.male(c);
    }, (bytes) => kosten = bytes);
    if (bild == null) return null;
    final seite = _merkeBogen(bild);
    for (final d in drawables) {
      if (d.haus != haus) continue;
      final z = d.bounds.intersect(r);
      final b = BogenBild(bild, Rect.fromLTRB(z.left * res - x, z.top * res - y, z.right * res - x, z.bottom * res - y), ziel: z, seite: seite);
      tief ? d.lowBild = b : d.bild = b;
    }
    return (bild: bild, kosten: kosten);
  }

  Rohbild? _backeWuensche() {
    const luft = 2;
    final res = _bogenRes, dran = <({StaticDrawable d, bool tief, String? schluessel, int w, int h})>[];
    final dabei = <String>{};
    var kosten = 0;
    for (final (d, tief) in _wuensche) {
      if (d.haus != null) continue;
      final schluessel = _bildSchluessel(d, tief);
      if (schluessel != null && dabei.contains(schluessel)) continue;
      final teuer = (tief ? d.lowPicture : d.picture)!.approximateBytesUsed;
      if (dran.isNotEmpty && kosten + teuer > Vorrat.happen) continue;
      kosten += teuer;
      if (schluessel != null) dabei.add(schluessel);
      dran.add((d: d, tief: tief, schluessel: schluessel, w: (d.bounds.width * res).ceil() + 1, h: (d.bounds.height * res).ceil() + 1));
      if (dran.length == 24) break;
    }
    dran.sort((a, b) => b.h.compareTo(a.h));
    // Wenige feste Breiten: Eine neue legt je nach Browser die ganze Zeichenfläche neu an.
    List<Offset>? orte;
    var seite = 64;
    while (orte == null && seite < 1024) {
      seite *= 2;
      while (true) {
        orte = _packe([for (final a in dran) (a.w + luft, a.h + luft)], seite - luft, luft.toDouble());
        if (orte != null || seite < 1024 || dran.length == 1) break;
        dran.removeLast();
      }
    }
    var hoch = 0;
    for (final (i, a) in dran.indexed) {
      if (orte != null) hoch = math.max(hoch, (orte[i].dy + a.h + luft).ceil());
    }
    hoch = (hoch / 64).ceil() * 64;
    // Im selben Raster wie die Stücke des Standbilds, siehe oben.
    final ziele = [
      if (orte != null)
        for (final (i, a) in dran.indexed)
          Rect.fromLTWH(orte[i].dx + a.d.bounds.left * res % 1, orte[i].dy + a.d.bounds.top * res % 1, a.d.bounds.width * res, a.d.bounds.height * res),
    ];
    final bild = orte == null
        ? null
        : _rastere(seite, hoch, (c) {
            for (final (i, a) in dran.indexed) {
              c
                ..save()
                ..clipRect(ziele[i])
                ..translate(ziele[i].left, ziele[i].top)
                ..scale(res)
                ..translate(-a.d.bounds.left, -a.d.bounds.top)
                ..drawPicture((a.tief ? a.d.lowPicture : a.d.picture)!)
                ..restore();
            }
          });
    final bogen = bild == null ? null : _merkeBogen(bild);
    for (final (i, a) in dran.indexed) {
      _wuensche.remove((a.d, a.tief));
      if (bild == null) continue;
      final b = BogenBild(bild, ziele[i], seite: bogen);
      a.tief ? a.d.lowBild = b : a.d.bild = b;
      if (a.schluessel case final s?) {
        _jeSchluessel[s] = b;
        _wuensche.removeWhere((w) {
          final (d, tief) = w;
          if (d.haus != null || _bildSchluessel(d, tief) != s) return false;
          tief ? d.lowBild = b : d.bild = b;
          return true;
        });
      }
    }
    return bild == null ? null : (bild: bild, kosten: kosten);
  }

  /// Regalpackung: linke obere Ecken in der gegebenen Reihenfolge oder `null`, wenn es nicht passt.
  static List<Offset>? _packe(List<(int, int)> teile, int seite, double luft) {
    var x = 0, y = 0, zeile = 0;
    final orte = <Offset>[];
    for (final (w, h) in teile) {
      if (x + w > seite) {
        x = 0;
        y += zeile;
        zeile = 0;
      }
      if (w > seite || y + h > seite) return null;
      orte.add(Offset(x + luft, y + luft));
      x += w;
      zeile = math.max(zeile, h);
    }
    return orte;
  }

  Image? _rastere(int breite, int hoehe, void Function(Canvas c) male, [void Function(int bytes)? groesse]) {
    final rec = PictureRecorder();
    male(Canvas(rec));
    final pic = rec.endRecording();
    groesse?.call(pic.approximateBytesUsed);
    try {
      return pic.toImageSync(breite, hoehe);
    } catch (_) {
      return null; // Ohne Bild zeichnet die Szene die Pictures direkt.
    } finally {
      pic.dispose();
    }
  }

  /// Rastert alle Pictures auf gemeinsame Bildbögen (Regalpackung).
  void _backeBoegen(double res) {
    const luft = 2, seite = 2048;
    final auftraege = <({Picture bild, Rect rahmen, int w, int h, List<void Function(BogenBild)> ziele})>[];
    final jeSchluessel = <String, List<void Function(BogenBild)>>{};
    void vormerken(Picture? p, Rect rahmen, void Function(BogenBild) ziel, [String? schluessel]) {
      if (p == null) return;
      final da = schluessel == null ? null : jeSchluessel[schluessel];
      if (da != null) {
        da.add(ziel);
        return;
      }
      final ziele = [ziel];
      if (schluessel != null) jeSchluessel[schluessel] = ziele;
      auftraege.add((bild: p, rahmen: rahmen, w: (rahmen.width * res).ceil() + 1, h: (rahmen.height * res).ceil() + 1, ziele: ziele));
    }

    for (final d in drawables) {
      // Verschlossene Türen zeichnen sich beim Öffnen neu und bleiben Pictures.
      if ((d.door?.locked ?? false) || d.haus != null) continue;
      vormerken(d.picture, d.bounds, (b) => d.bild = b, _bildSchluessel(d, false));
      // Niedrige Fassung im selben (hohen) Rahmen: eigener Schlüssel.
      if (d.lowPicture != null) vormerken(d.lowPicture, d.bounds, (b) => d.lowBild = b, _bildSchluessel(d, true));
    }
    auftraege.sort((a, b) => b.h.compareTo(a.h));

    var i = 0;
    while (i < auftraege.length) {
      final rec = PictureRecorder();
      final c = Canvas(rec);
      final fertig = <(List<void Function(BogenBild)>, Rect)>[];
      var x = luft, y = luft, zeile = 0, hoehe = 0;
      for (; i < auftraege.length; i++) {
        final a = auftraege[i];
        if (x + a.w + luft > seite) {
          x = luft;
          y += zeile + luft;
          zeile = 0;
        }
        if (y + a.h + luft > seite && fertig.isNotEmpty) break;
        final ziel = Rect.fromLTWH(x.toDouble(), y.toDouble(), a.rahmen.width * res, a.rahmen.height * res);
        c.save();
        c.clipRect(ziel);
        c.translate(ziel.left, ziel.top);
        c.scale(res);
        c.translate(-a.rahmen.left, -a.rahmen.top);
        c.drawPicture(a.bild);
        c.restore();
        fertig.add((a.ziele, ziel));
        x += a.w + luft;
        zeile = math.max(zeile, a.h);
        hoehe = math.max(hoehe, y + a.h + luft);
      }
      final pic = rec.endRecording();
      try {
        final bogen = pic.toImageSync(seite, math.max(1, hoehe));
        boegen.add(bogen);
        for (final (ziele, quelle) in fertig) {
          final b = BogenBild(bogen, quelle);
          for (final z in ziele) {
            z(b);
          }
        }
      } catch (_) {
        // Ohne Bildbogen zeichnet die Szene die Pictures direkt.
      } finally {
        pic.dispose();
      }
    }
  }

  /// Räume nördlich/westlich (bzw. bei Türen: auf der Rückseite) dieser Kachel.
  /// Aufbau des Zugs (Kulisse `gleis`), sonst `null`.
  late final Zug? _zug = Zug.aus(map, scenario.theme.backdrop);
  late final Hafen? _hafen = Hafen.aus(map, scenario.theme.backdrop, pal);

  Set<String> _backRooms(int x, int y, {bool door = false}) {
    final out = <String>{};
    final cand = door
        ? (_isWall(x - 1, y) || _isWall(x + 1, y) ? [(0, -1)] : [(-1, 0)])
        : [(0, -1), (-1, 0), (-1, -1)];
    for (final (dx, dy) in cand) {
      final nx = x + dx, ny = y + dy;
      if (!_floorLike(nx, ny) || _isDoor(nx, ny)) continue;
      final r = map.roomAt(nx, ny);
      if (r != null) out.add(r.id);
    }
    return out;
  }

  Picture _record(Rect bounds, void Function(Canvas) draw) {
    final rec = PictureRecorder();
    final c = Canvas(rec, bounds);
    draw(c);
    return rec.endRecording();
  }

  void _buildFloors(double resolution) {
    final groups = <String, FloorGroup>{};
    final w = map.width, h = map.height;
    RoomDef? neighbourRoom(int x, int y) {
      for (final (dx, dy) in [(0, -1), (-1, 0), (0, 1), (1, 0)]) {
        final nx = x + dx, ny = y + dy;
        if (!_floorLike(nx, ny) || _isDoor(nx, ny)) continue;
        final r = map.roomAt(nx, ny);
        if (r != null) return r;
      }
      return null;
    }

    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        if (!_floorLike(x, y)) continue;
        var room = _isDoor(x, y) ? null : map.roomAt(x, y);
        room ??= neighbourRoom(x, y) ?? map.roomAt(x, y);
        final key = room?.id ?? '_misc';
        final g = groups.putIfAbsent(
          key,
          () => FloorGroup(
            key: key,
            style: floorStyles.contains(room?.floor) ? room!.floor : 'planks',
            room: room,
            tiles: [],
            outdoor: room?.outdoor ?? false,
          ),
        );
        g.tiles.add(Pt(x, y));
      }
    }
    final painter = FloorPainter(pal, kulisse: scenario.theme.backdrop, wetter: scenario.theme.weather, schnee: scenario.theme.verschneit, stempel: Stempelkasten(resolution * 2));
    final propMap = {for (final p in map.props) Pt(p.x, p.y): p};
    teppiche = [
      // Nur Stücke derselben Farbe werden ein großer Teppich.
      for (final farbe in {for (final p in map.props) if (p.type == 'rug') p.color})
        for (final f in Becken.felder(map.props.where((p) => p.color == farbe), 'rug')) (f, parseHex(farbe)),
      for (final f in _stubenteppiche(groups.values)) (f, null),
      ..._festteppiche(),
    ];
    for (final p in map.props) {
      final licht = propPainter.light(p);
      final g = groups[map.roomAt(p.x, p.y)?.id];
      if (licht != null && g != null) g.lampen.add(Lampe(p.x + 0.5, p.y + 0.5, licht.radius));
    }
    for (final g in groups.values) {
      var l = double.infinity, t = double.infinity, r = -double.infinity, b = -double.infinity;
      final tileSet = g.tiles.toSet();
      for (final p in g.tiles) {
        l = math.min(l, (p.x - p.y - 1) * Iso.halfW);
        r = math.max(r, (p.x - p.y + 1) * Iso.halfW);
        t = math.min(t, (p.x + p.y) * Iso.halfH);
        b = math.max(b, (p.x + p.y + 2) * Iso.halfH);
      }
      final bounds = Rect.fromLTRB(l, t, r, b).inflate(28);
      final rec = PictureRecorder();
      // Im Browser viele kleine Bilder, und nur dort, wo wirklich Boden liegt.
      final v = Schonung.an ? Verteiler(Rect.fromLTRB((l / 256).floor() * 256 - 256, (t / 256).floor() * 256 - 256, r + 28, b + 28)) : null;
      final c = v ?? Canvas(rec);
      var res = resolution;
      final maxDim = math.max(bounds.width, bounds.height) * res;
      if (maxDim > 4096) res *= 4096 / maxDim;
      if (v == null) {
        c.scale(res);
        c.translate(-bounds.left, -bounds.top);
      }
      c.save();
      Iso.applyGround(c);
      painter.paintGroup(c, g, props: propMap, isWall: _isWall);
      painter.trittsteine(c, _gartenwege(g));
      for (final (f, farbe) in teppiche) {
        if (tileSet.contains(Pt(f.left.floor(), f.top.floor()))) painter.teppich(c, f, farbe);
      }
      for (final t in g.tiles) {
        if (g.outdoor || g.style == 'carpet' || _isDoor(t.x, t.y) || _dinge.containsKey(t)) continue;
        for (final (dx, dy) in const [(0, -1), (1, 0), (0, 1), (-1, 0)]) {
          if (_isDoor(t.x + dx, t.y + dy) && (map.roomAt(t.x + dx * 2, t.y + dy * 2)?.outdoor ?? false)) painter.fussmatte(c, t, dx, dy);
        }
      }
      if (_festsaele.contains(g.key)) painter.konfetti(c, [for (final t in g.tiles) if (!_isDoor(t.x, t.y) && !_naheTuer(t)) t], Rng(g.key.length * 97 + 11));
      final bach = Wasserlauf.aus(map.props, tileSet)?..boden(c, pal, Rng(g.tiles.first.x * 31 + g.tiles.first.y));
      for (final b in becken) {
        if (tileSet.contains(Pt(b.feld.left.floor(), b.feld.top.floor()))) b.boden(c, pal);
      }
      for (final p in map.props) {
        if (p.type != 'rug' && decorTypes.contains(p.type) && tileSet.contains(Pt(p.x, p.y)) && !(bach?.enthaelt(p.x, p.y) ?? false)) {
          painter.paintDecor(c, p, Rng(p.x * 31 + p.y * 977 + 5));
        }
      }
      c.restore();
      _spiegelungen(c, g, tileSet);
      if (v != null) {
        floors.addAll([for (final a in v.fertig().ausschnitte(res, hoechstens: 256)) FloorTile.spaet(a, g.room)]);
        continue;
      }
      final pic = rec.endRecording();
      Image? backe() {
        try {
          return pic.toImageSync((bounds.width * res).ceil(), (bounds.height * res).ceil());
        } catch (_) {
          return null;
        }
      }

      final img = backe();
      if (img != null) {
        pic.dispose();
        floors.add(FloorTile(bounds, img, null, g.room));
      } else {
        // Fallback: Picture direkt (mit Auflösungs-Skalierung rückgängig).
        final rec2 = PictureRecorder();
        final c2 = Canvas(rec2);
        c2.scale(1 / res);
        c2.translate(bounds.left * res, bounds.top * res);
        c2.drawPicture(pic);
        pic.dispose();
        floors.add(FloorTile(bounds, null, rec2.endRecording(), g.room));
      }
    }
    painter.stempel.dispose();
  }

  /// Nasser Boden im Regen und fest gewordene Schokolade: Hauswände, Fenster und Leuchtendes spiegeln sich.
  /// Alles liegt im gebackenen Bodenbild und kostet im Spiel nichts.
  void _spiegelungen(Canvas c, FloorGroup g, Set<Pt> kacheln) {
    final wetter = scenario.theme.weather;
    final nass = g.outdoor && (wetter == 'rain' || wetter == 'neon') && const {'asphalt', 'stone', 'tiles', 'gasse'}.contains(g.style);
    if (!nass && g.style != 'schokolade') return;
    final flaeche = Path();
    for (final t in kacheln) {
      if (becken.any((b) => b.feld.contains(Offset(t.x + 0.5, t.y + 0.5)))) continue;
      final x = t.x.toDouble(), y = t.y.toDouble();
      flaeche.addPolygon([Iso.toScreen(x, y), Iso.toScreen(x + 1, y), Iso.toScreen(x + 1, y + 1), Iso.toScreen(x, y + 1)], true);
    }
    c.save();
    c.clipPath(flaeche);
    for (final d in drawables) {
      final tuer = d.door;
      if (tuer != null && tuer.tall && kacheln.contains(tuer.alongX ? Pt(d.x, d.y + 1) : Pt(d.x + 1, d.y))) wallPainter.spiegelbildTuer(c, tuer);
      final wand = d.wall;
      if (wand == null || !wand.tall) continue;
      if (wand.south && kacheln.contains(Pt(d.x, d.y + 1))) wallPainter.spiegelbild(c, wand, sued: true);
      if (wand.east && kacheln.contains(Pt(d.x + 1, d.y))) wallPainter.spiegelbild(c, wand, sued: false);
    }
    // Lampen und Schilder ziehen einen langen Schimmer unter ihrem Fuß.
    final rng = Rng(g.key.hashCode & 0x7fffffff);
    final p = Paint()..blendMode = BlendMode.plus;
    for (final ding in map.props) {
      final licht = kacheln.contains(Pt(ding.x, ding.y)) ? propPainter.light(ding) : null;
      if (licht == null || licht.z < 0.3) continue;
      final m = Iso.toScreen(ding.x + 0.5, ding.y + 0.5, -licht.z * 1.15);
      for (final (breit, kraft) in const [(30.0, 0.32), (12.0, 0.5)]) {
        c.save();
        c.translate(m.dx, m.dy);
        c.scale(1, 40 * licht.z.clamp(0.6, 1.6) * 1.5 / breit);
        p.shader = Gradient.radial(Offset.zero, breit, [withAlpha(licht.color, kraft), withAlpha(licht.color, kraft * 0.35), withAlpha(licht.color, 0)], const [0, 0.45, 1]);
        c.drawCircle(Offset.zero, breit, p);
        c.restore();
      }
    }
    // Rauer Belag zerreißt das Spiegelbild in kurze, waagerechte Stücke.
    final bruch = Paint();
    for (final t in kacheln) {
      for (var i = 0; i < 9; i++) {
        final o = Iso.toScreen(t.x + rng.nextDouble(), t.y + rng.nextDouble());
        bruch.color = withAlpha(i.isEven ? shade(pal.background, 0.05) : const Color(0xFFB9C6E8), i.isEven ? 0.2 : 0.07);
        c.drawOval(Rect.fromCenter(center: o, width: 7 + rng.nextDouble() * 16, height: 0.8 + rng.nextDouble() * 0.9), bruch);
      }
    }
    c.restore();
  }

  /// Verschlossene Türen öffnen/schließen (Pictures neu aufnehmen).
  void setOpenDoors(Set<Pt> open) {
    if (open.length == _openDoors.length && open.containsAll(_openDoors)) return;
    _openDoors = Set.of(open);
    for (final d in doors) {
      final info = d.door!;
      if (!info.locked) continue;
      final isOpen = _openDoors.contains(Pt(d.x, d.y));
      d.bild = d.lowBild = null;
      d.picture?.dispose();
      d.picture = _record(d.bounds, (c) => wallPainter.paintDoor(c, info, open: isOpen));
      if (d.lowPicture != null) {
        d.lowPicture!.dispose();
        d.lowPicture = _record(d.bounds, (c) => wallPainter.paintDoor(c, _lowDoor(info), open: isOpen));
      }
    }
  }

  void dispose() {
    gezeichnet.clear();
    standbild?.dispose();
    standbild = null;
    kulisse?.dispose();
    for (final f in floors) {
      f.dispose();
    }
    for (final b in boegen) {
      b.dispose();
    }
    for (final d in drawables) {
      d.picture?.dispose();
      d.lowPicture?.dispose();
      d.offenPicture?.dispose();
    }
  }
}
