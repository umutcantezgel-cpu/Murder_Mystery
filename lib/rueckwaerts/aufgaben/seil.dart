import 'dart:math' as math;
import 'dart:ui';

import '../aufgabe.dart';
import '../farben.dart';
import 'telefon.dart' show nachtmuetze;

/// Hau ruck: Die Beute von einst muss am Seil hinauf. Gezogen wird abwechselnd, und beide sehen nur eine Seite des Hauses.
/// Geht dort ein Fenster auf, müssen alle stillhalten.
///
/// Züge: `zieh`.
class Seil extends Aufgabe {
  Seil(super.saat, super.stufe) {
    final z = wuerfel();
    var t = 5.0 + z.nextDouble() * 2;
    for (var i = 0; i < 24; i++) {
      final dauer = 2.4 + z.nextDouble() * 1.2;
      fenster.add((von: t, bis: t + dauer, seite: i < 2 ? i : z.nextInt(2)));
      t += dauer + 4.2 + z.nextDouble() * 3 - stufe * 0.5;
    }
  }

  late final int hoehe = 16 + stufe * 4;

  /// Wann auf welcher Seite jemand herausschaut.
  final List<({double von, double bis, int seite})> fenster = [];
  int stand = 0, dran = 0, verhakt = 0;

  /// Wer aus welcher Seite schaut. Vorher knarrt kurz der Laden.
  ({double von, double bis, int seite})? offenUm(double t, {double vorher = 0}) => fenster.where((f) => t >= f.von - vorher && t <= f.bis).firstOrNull;

  @override
  bool get fertig => stand >= hoehe;
  @override
  double get anteil => stand / hoehe;
  @override
  bool darf(int rolle, List<Object?> was) => !fertig && was.length == 1 && was.first == 'zieh';
  @override
  int tu(int rolle, List<Object?> was) {
    if (rolle == dran) {
      stand++;
      dran = 1 - dran;
      return 0;
    }
    // Zweimal hintereinander: Das Seil verhakt sich.
    stand = math.max(0, stand - 1);
    return ++verhakt % 3 == 0 ? 1 : 0;
  }
}

class SeilPosten extends Posten {
  SeilPosten(this.aufgabe, super.rolle, super.funk);
  @override
  final Seil aufgabe;
  double _hoch = 0, _zieht = 9, _drueben = 9, _schreck = 9, _hakt = 9;
  int _stand = 0, _verhakt = 0;
  bool _ruft = false;

  bool get dran => aufgabe.dran == rolle;

  @override
  List<String> get rufe => const ['halt', 'weiter', 'zug'];

  @override
  void tick(double dt) {
    _zieht += dt;
    _drueben += dt;
    _schreck += dt;
    _hakt += dt;
    if (aufgabe.stand != _stand) {
      if (aufgabe.stand > _stand && dran) _drueben = 0;
      funk.klang('seil', 0.5);
      _stand = aufgabe.stand;
    }
    if (aufgabe.verhakt != _verhakt) {
      _verhakt = aufgabe.verhakt;
      _hakt = 0;
      funk.klang('hakt', 0.7);
    }
    _hoch += (aufgabe.stand / aufgabe.hoehe - _hoch) * klemm(dt * 7);
    // Der Laden knarrt, bevor er aufgeht, aber nur auf der eigenen Seite.
    final bald = aufgabe.offenUm(t, vorher: 1.1), hier = bald != null && bald.seite == rolle;
    if (hier && !_ruft) funk.klang('laden', 0.6);
    _ruft = hier;
  }

  @override
  void druck(Offset? wo) => ziehe();

  void ziehe() {
    if (aufgabe.fertig || _zieht < 0.18) return;
    _zieht = 0;
    if (aufgabe.offenUm(t) != null) {
      _schreck = 0;
      funk.klang('huch', 0.8);
      funk.tu(const ['laut', 1]);
      return;
    }
    funk.tu(const ['zieh']);
  }

  @override
  Object get hintenVon => 0;
  @override
  void maleHinten(Canvas c, Rect ganz) {
    c.verlauf(ganz, const [Nacht.tief, Color(0xFF2A3873)]);
    for (var i = 0; i < 30; i++) {
      c.kreis(Offset(ganz.left + (i * 97) % ganz.width, ganz.top + (i * 61) % (ganz.height * 0.6)), 1.6, Nacht.blass.withValues(alpha: 0.6));
    }
    // Die Hauswand, je nach Seite links oder rechts vom Seil.
    final links = rolle == 0, wand = links ? Rect.fromLTRB(ganz.left, 46, 196, ganz.bottom) : Rect.fromLTRB(204, 46, ganz.right, ganz.bottom);
    c.kasten(wand, const Color(0xFF3A4784));
    for (var y = 60.0; y < ganz.bottom; y += 26) {
      for (var x = wand.left - ((y ~/ 26).isEven ? 0 : 24); x < wand.right; x += 48) {
        final r = Rect.fromLTRB(math.max(x + 2, wand.left), y, math.min(x + 45, wand.right), y + 23);
        if (r.width > 4) c.kasten(r, Color.lerp(const Color(0xFF3A4784), const Color(0xFF4A5BA3), ((x * 13 + y * 7).abs() % 40) / 60)!, 2);
      }
    }
    c.flaeche(Path()..addPolygon(links ? [Offset(ganz.left, 50), const Offset(212, 50), const Offset(150, -20), Offset(ganz.left, -20)] : [const Offset(188, 50), Offset(ganz.right, 50), Offset(ganz.right, -20), const Offset(250, -20)], true), Nacht.moebel);
    c.verlauf(Rect.fromLTRB(ganz.left, 380, ganz.right, ganz.bottom), const [Color(0xFF1D2A57), Nacht.tief]);
  }

  static Offset _fensterort(int seite, int nr) => Offset(seite == 0 ? 92 : 308, 130 + (nr % 2) * 130);

  @override
  void male(Canvas c, Rect ganz) {
    final a = aufgabe, x = rolle == 0 ? 268.0 : 132.0, offen = a.offenUm(t, vorher: 1.1), nr = offen == null ? -1 : a.fenster.indexOf(offen);
    for (var i = 0; i < 2; i++) {
      final m = _fensterort(rolle, i), hier = offen != null && offen.seite == rolle && nr % 2 == i, auf = hier ? klemm((t - offen.von + 1.1) / 1.1) * klemm((offen.bis - t) / 0.3) : 0.0;
      final r = Rect.fromCenter(center: m, width: 74, height: 88);
      nachtfenster(c, r, hell: auf);
      if (auf > 0.55) {
        c.save();
        c.clipRect(r);
        gast(c, funk.wirt, m + Offset(math.sin(t * 2) * 8, 26), gross: 0.5, miene: Miene.streng, blick: math.sin(t * 2), hut: false);
        nachtmuetze(c, m + Offset(math.sin(t * 2) * 8, 26), 0.5);
        c.restore();
      }
      // Die Läden klappen zur Seite.
      for (final s in const [-1.0, 1.0]) {
        final b = 37 * (1 - auf * 0.86);
        c.kasten(Rect.fromLTRB(s < 0 ? r.left - (37 - b) * 0.9 : r.right + (37 - b) * 0.9 - b, r.top, s < 0 ? r.left - (37 - b) * 0.9 + b : r.right + (37 - b) * 0.9, r.bottom), const Color(0xFF5B8A5E), 2);
      }
    }
    // Seil, Rolle und was daran hängt.
    c.strich(Offset(x, 4), Offset(rolle == 0 ? 176 : 224, 4), 9, const Color(0xFF6E4326));
    c.ball(Offset(x, 10), 15, const Color(0xFFB9C6DA));
    final y = 330 - _hoch * 226, wank = math.sin(t * 1.7) * (4 + 12 * klemm(1 - _zieht * 2)), haken = _hakt < 0.5 ? math.sin(_hakt * 50) * 6 : 0.0;
    c.strich(Offset(x, 12), Offset(x + wank + haken, y - 46), 5, const Color(0xFFE2C48A));
    c.um(Offset(x + wank + haken, y - 46), wank / 90, () {
      c.zug(Path()..addPolygon(const [Offset(-34, 40), Offset(0, 0), Offset(34, 40)], false), 4, const Color(0xFFE2C48A));
      // Ein Paket, gut verschnürt. Was darin ist, weiß man ja.
      c.block(const Rect.fromLTRB(-42, 36, 42, 92), const Color(0xFFB98F5E), rund: 5);
      c.kasten(const Rect.fromLTRB(-5, 36, 5, 92), Nacht.rot);
      c.kasten(const Rect.fromLTRB(-42, 58, 42, 67), Nacht.rot);
      schleife(c, const Offset(0, 38), 0, 0.8, Nacht.rot);
    });
    // Zwei Paar Hände am Seil, unten im Bild. Wer dran ist, leuchtet.
    final gx = rolle == 0 ? 320.0 : 80.0;
    c.strich(Offset(x, 10), Offset(gx, 262), 5, const Color(0xFFE2C48A));
    c.strich(Offset(gx, 262), Offset(gx, ganz.bottom), 5, const Color(0xFFE2C48A));
    if (dran && offenZu) c.schein(Offset(gx, 334), 92 + math.sin(t * 6) * 8, const Color(0x99FFD873));
    double ruck(double seit) => seit < 0.3 ? math.sin(seit / 0.3 * math.pi) * 34 : 0.0;
    handschuh(c, Offset(gx, 296 + ruck(_drueben)), Haltung.faust, gross: 0.5, links: true, arm: 0);
    handschuh(c, Offset(gx + 2, 372 + ruck(_zieht)), Haltung.faust, gross: 0.78, arm: 420);
    if (_schreck < 0.8) c.drawRect(ganz.deflate(8), stift(Nacht.rot.withValues(alpha: 1 - _schreck / 0.8), 16));
  }

  bool get offenZu => aufgabe.offenUm(t) == null;
}

class SeilKopf extends Kopf {
  SeilKopf(this.p, super.saat);
  @override
  final SeilPosten p;
  double _zieht = -1, _still = -1, _gesagt = -9;
  bool _halt = false;

  @override
  void gerufen(String ruf) {
    if (ruf == 'halt') _still = t + 6;
    if (ruf == 'weiter') _still = -1;
  }

  @override
  void denke(double dt) {
    final a = p.aufgabe;
    if (a.fertig) return;
    final f = a.offenUm(p.t, vorher: 0.75), hier = f != null && f.seite == p.rolle;
    if (hier && !_halt) {
      _halt = true;
      p.funk.rufe('halt');
      if (t - _gesagt > 12) {
        _gesagt = t;
        sag('seil_halt');
      }
    }
    if (!hier && _halt) {
      _halt = false;
      p.funk.rufe('weiter');
    }
    if (hier || t < _still || !p.dran) {
      _zieht = -1;
      return;
    }
    if (_zieht < 0) {
      _zieht = t + 0.3 + z.nextDouble() * 0.25;
    } else if (t > _zieht) {
      _zieht = -1;
      p.ziehe();
      if (a.stand > 0 && z.nextInt(6) == 0) sagBald('seil_ruck', 7);
    }
  }
}
