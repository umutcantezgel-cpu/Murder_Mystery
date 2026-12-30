import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/butler/aufgabe.dart';
import 'package:mordakte/butler/aufgaben_a.dart';
import 'package:mordakte/butler/aufgaben_b.dart';
import 'package:mordakte/butler/aufgaben_c.dart';
import 'package:mordakte/butler/aufgaben_d.dart';
import 'package:mordakte/butler/aufgaben_e.dart';
import 'package:mordakte/butler/haupt.dart';
import 'package:mordakte/butler/spielwerk.dart';

/// Löst jede kleine Aufgabe so, wie es ein Mensch mit dem Finger täte. [tasten] nimmt nur Pfeile und den Knopf.
class Koenner {
  Koenner(this.a, this.h, {this.tasten = false}) {
    h.tasten = tasten;
  }
  final Aufgabe a;
  final Hand h;
  final bool tasten;
  double _warte = 0;

  void _druck([Offset? wo]) {
    h.unten = true;
    if (!tasten) h.zeiger = wo ?? const Offset(200, 200);
    a.druck(tasten ? null : wo ?? const Offset(200, 200));
  }

  void _los() {
    h.unten = false;
    a.los();
  }

  void _tipp([Offset? wo]) {
    _druck(wo);
    _los();
  }

  void _halte(bool an) {
    if (an && !h.unten) _druck();
    if (!an && h.unten) _los();
  }

  /// Nach links oder rechts zu [ziel], ohne zu zittern.
  void _hin(double ist, double ziel) {
    if (tasten) {
      h.x = (ziel - ist).abs() < 9 ? 0 : (ziel - ist).sign;
    } else {
      h.zeiger = Offset(ziel, 300);
      h.unten = true;
    }
  }

  void _drehe(double um) {
    if (tasten) {
      h.x = um.abs() < 0.03 ? 0 : um.sign;
    }
  }

  /// Hingehen und drücken: mit dem Finger sofort, mit Pfeilen Schritt für Schritt.
  void _waehle(Wahl w, int ziel) {
    if (!w.darf || _warte > 0) return;
    _warte = 0.16;
    if (!tasten) return _tipp(w.orte[ziel]);
    if (w.marke == ziel) return _tipp();
    final d = w.orte[ziel] - w.orte[w.marke], vorher = w.marke;
    w.wisch(d.dx.abs() > d.dy.abs() ? (d.dx > 0 ? Seite.rechts : Seite.links) : (d.dy > 0 ? Seite.runter : Seite.hoch));
    if (w.marke == vorher) w.wisch(d.dx.abs() > d.dy.abs() ? (d.dy > 0 ? Seite.runter : Seite.hoch) : (d.dx > 0 ? Seite.rechts : Seite.links));
  }

  /// Mit Pfeilen: jede Sechstelsekunde eine Taste, immer abwechselnd aus [folge].
  void _tasten(List<Seite> folge) {
    if (_warte > 0) return;
    _warte = 0.15;
    a.wisch(folge[_n++ % folge.length]);
  }

  /// Ziehen, absetzen, wieder ziehen: für alles, was mehrere Züge braucht.
  void _hub(Offset wohin, double dt) {
    if (_warte > 0) return;
    if (!h.unten) {
      _finger = const Offset(200, 200) - wohin * 90;
      _weg = 0;
    }
    _zieh(wohin * (1000 * dt));
    if ((_weg += 1000 * dt) > 200) {
      _los();
      _warte = 0.1;
    }
  }

  double _weg = 0;
  int _n = 0;
  Offset _finger = Offset.zero;

  /// Mit dem Finger ein Stück ziehen, höchstens so schnell wie eine echte Hand.
  void _zieh(Offset um) {
    if (!h.unten) _druck(_finger);
    _finger += um;
    h.zeiger = _finger;
    a.zug(_finger, um);
  }

  void tick(double dt) {
    _warte -= dt;
    if (!a.offen || a.t < 0.3) return;
    switch (a) {
      case final Tee x:
        _halte(x.voll < x.ziel - x.band * 0.35);
      case final Verbeugung x:
        if ((x.gx - Verbeugung.hier).abs() < 20) _tipp();
      case final Lauschen x:
        _halte(x.klinke == 0 && !x.auf);
      case final Katze x:
        if (x.pfote > 0.7) _tipp();
      case final Foto x:
        if (x.t > x.jetzt + 0.2) _tipp();
      case final Aufzug x:
        if (x.lage.abs() < 0.08) _tipp();
      case final Zucker x:
        if (x.wuerfe.length < x.bestellt && _warte <= 0) {
          _tipp();
          _warte = 0.24;
        }
      case NichtLachen():
        break;
      case final Vasen x:
        final f = [for (final (i, f) in x.faelle.indexed) if (!x.gefangen.contains(i)) f];
        if (f.isNotEmpty) _hin(x.x, f.first.x);
      case final Gedraenge x:
        // Die nächste Welle, die noch nicht vorbei ist: dorthin, wo sie eine Lücke lässt.
        for (final w in x.wellen) {
          if ((x.t - w.wann) / x.reise > 0.98) continue;
          if (w.frei != x.bahn && _warte <= 0) {
            tasten ? x.wisch(w.frei > x.bahn ? Seite.rechts : Seite.links) : _tipp(Offset(Gedraenge.bahnen[w.frei], 300));
            _warte = 0.08;
          }
          break;
        }
      case final Balance x:
        final gegen = (x.neig * 3 + x.fahrt * 1.4).clamp(-1.0, 1.0);
        if (tasten) {
          h.x = gegen.abs() < 0.15 ? 0 : gegen.sign;
        } else {
          h.unten = true;
          h.zeiger = Offset(200 + gegen * 110, 300);
        }
      case final Schirm x:
        _hin(x.x, x.dx);
      case final FliegeRichten x:
        tasten ? _drehe(-x.schief) : x.zug(const Offset(200, 240), Offset((-x.schief * 60).clamp(-9, 9), 0));
      case final Kruemel x:
        final rest = [for (final (i, r) in x.reste.indexed) if (!x.weg.contains(i)) r]..sort((p, q) => (p - x.ort).distance.compareTo((q - x.ort).distance));
        if (rest.isEmpty) return;
        final d = rest.first - x.ort;
        if (tasten) {
          h.x = d.dx.abs() < 14 ? 0 : d.dx.sign;
          h.y = d.dy.abs() < 14 ? 0 : d.dy.sign;
        } else {
          h.zeiger = x.ort + d / math.max(1, d.distance) * math.min(d.distance, 900 * dt);
        }
      case final UhrStellen x:
        if (tasten) {
          _drehe(-x.fehlt);
        } else {
          final d = Offset.fromDirection(0.4, 60), n = Offset.fromDirection(0.4 - x.fehlt.clamp(-0.07, 0.07), 60);
          x.zug(UhrStellen.mitte + n, n - d);
        }
      case final Toupet x:
        if ((x.hx - x.kopf).abs() < 10) _tipp();
      case final Hauben x:
        _waehle(x, x.platz[x.wo]);
      case final Klingeln x:
        _waehle(x, x.folge[x.bisher]);
      case final Paare x:
        _waehle(x, x.richtig);
      case final Besteck x:
        _waehle(x, x.falsch);
      case final Schluessel x:
        _waehle(x, x.richtig);
      case final Ruestungen x:
        _waehle(x, x.wer);
      case final Schalter x:
        _waehle(x, x.ziel.indexOf(x.lampe));
      case final Ankuendigung x:
        _waehle(x, x.richtig);
      case final Reiben x:
        if (tasten) return _tasten(const [Seite.rechts, Seite.links]);
        final rest = [for (final (i, f) in x.flecken.indexed) if (!x.weg.contains(i)) f]..sort((p, q) => (p - _finger).distance.compareTo((q - _finger).distance));
        if (rest.isEmpty) return;
        final d = rest.first - _finger;
        _zieh(d / math.max(1, d.distance) * math.min(d.distance, 1100 * dt));
      case Teppich():
        tasten ? _tasten(const [Seite.rechts, Seite.links]) : _hub(const Offset(1, 0), dt);
      case final Kerzen x:
        final i = [for (var i = 0; i < x.orte.length; i++) if (!x.aus.containsKey(i)) i]..sort((p, q) => (x.orte[p] - x.orte[x.marke]).distance.compareTo((x.orte[q] - x.orte[x.marke]).distance));
        if (i.isNotEmpty) _waehle(x, i.first);
      case final Post x:
        if (_warte > 0 || x.flug.length >= x.briefe.length) return;
        _warte = 0.34;
        final links = x.briefe[x.flug.length];
        if (tasten) return x.wisch(links ? Seite.links : Seite.rechts);
        _druck();
        for (var i = 0; i < 5; i++) {
          x.zug(const Offset(200, 200), Offset(links ? -14 : 14, 0));
        }
        _los();
      case final Serviette x:
        if (_warte > 0) return;
        _warte = 0.4;
        final s = x.folge[x.bisher];
        if (tasten) return x.wisch(s);
        _druck();
        for (var i = 0; i < 5; i++) {
          x.zug(const Offset(200, 200), s.weg * 12);
        }
        _los();
      case Vorhang() || Fenster():
        tasten ? _tasten(const [Seite.runter]) : _hub(const Offset(0, 1), dt);
      case final Motte x:
        final d = x.motte - x.hand;
        if (tasten) {
          h.x = d.dx.abs() < 14 ? 0 : d.dx.sign;
          h.y = d.dy.abs() < 14 ? 0 : d.dy.sign;
        }
        if (_warte <= 0 && a.t > 0.8 && (!tasten || d.distance < x.weite - 8)) {
          _tipp(x.motte);
          _warte = 0.35;
        }
      case final Leuchter x:
        if (x.tief < x.ziel - 0.012 && !x.gelaufen) _druck();
        if (x.tief >= x.ziel - 0.012) _halte(false);
      case final Gong x:
        if (x.lage.abs() < 0.12) _tipp();
      case final Toast x:
        if (x.daneben < 0.3) _tipp();
      case final Hutwurf x:
        if ((x.zielX - x.haken).abs() < 10) _tipp();
      case final Finger x:
        final gleich = x.kommt.any((k) => x.t > k - 0.2 && x.t < k + 0.36);
        tasten ? h.y = gleich ? 1 : 0 : _halte(gleich);
      case Suppe():
        if (tasten) return _tasten(const [Seite.hoch, Seite.rechts, Seite.runter, Seite.links]);
        final w = _n++ * 7.5 * dt;
        _zieh(Suppe.mitte + Offset.fromDirection(w, 84) - _finger);
      case final Zehenspitzen x:
        final laeuft = !x.zuckt && !x.schaut;
        tasten ? h.x = laeuft ? 1 : 0 : _halte(laeuft);
      case final Noten x:
        if (x.lage > 0.93) _tipp();
      case final Tuer x:
        if (x.x > 134) _tipp();
      case final Torte x:
        if (_warte > 0 || (x.lage - x.lagen.last.x).abs() > 9) return;
        _tipp();
        _warte = 0.4;
      case final Flur x:
        final k = x.hindernis.where((k) => (k.wann - x.t) * x.zieht > -46).firstOrNull, d = k == null ? 9.0 : k.wann - x.t;
        final duck = k != null && k.ducken && d < 0.24;
        if (tasten) {
          h.y = duck ? 1 : 0;
          if (k != null && !k.ducken && d < 0.24 && d > 0 && x.hoehe == 0) x.wisch(Seite.hoch);
        } else {
          duck ? (h.unten ? null : _druck(const Offset(80, 300))) : (h.unten ? _los() : null);
          if (k != null && !k.ducken && d < 0.24 && d > 0 && x.hoehe == 0) _tipp(const Offset(320, 300));
        }
      case final Polonaise x:
        for (final (i, n) in x.noten.indexed) {
          if (x.erledigt.containsKey(i) || (n.wann - x.t).abs() > 0.03) continue;
          tasten ? x.wisch(n.seite) : _tipp(Offset(Polonaise.spur[n.seite]!, 330));
          break;
        }
      case final Menue x:
        if (x.zeigt || _warte > 0) return;
        _waehle(x, x.folge[x.serviert]);
      case _:
        throw StateError('Der Könner kennt ${a.runtimeType} noch nicht');
    }
  }
}

/// Lässt den Könner in einem Spielwerk spielen, bis nichts mehr klingelt.
void spiele(Spielwerk w, {List<bool Function(int nr)>? patzt, int hoechstens = 200000}) {
  final k = <int, Koenner>{};
  Aufgabe? war;
  var nr = -1;
  for (var i = 0; i < hoechstens && w.akt != Akt.ende; i++) {
    if (w.akt == Akt.brett && w.brett!.wartet && w.t > 0.6) w.druck(0, null);
    if (w.akt == Akt.spiel) {
      if (!identical(war, w.plaetze.first.a)) {
        war = w.plaetze.first.a;
        nr++;
        for (final (p, platz) in w.plaetze.indexed) {
          k[p] = Koenner(platz.a!, platz.h);
        }
      }
      for (final (p, platz) in w.plaetze.indexed) {
        if (platz.a!.offen && !(patzt?[p](nr) ?? false)) k[p]!.tick(1 / 60 * w.tempo);
      }
    }
    w.tick(1 / 60);
  }
}

/// Dasselbe auf einer Bühne, deren Uhr der Test weiterdreht.
Future<void> dieneMit(WidgetTester t, Spielwerk w, {bool Function(int nr)? patzt, Future<void> Function(int nr, String wann)? beimWechsel}) async {
  Koenner? k;
  Aufgabe? war;
  Akt? zuletzt;
  var nr = -1;
  for (var i = 0; i < 9000 && w.akt != Akt.ende; i++) {
    if (w.akt == Akt.brett && w.brett!.wartet && w.t > 0.6) w.druck(0, null);
    if (w.akt == Akt.spiel) {
      if (!identical(war, w.plaetze.first.a)) {
        war = w.plaetze.first.a;
        nr++;
        k = Koenner(war!, w.plaetze.first.h);
      }
      if (war!.offen && !(patzt?.call(nr) ?? false)) k!.tick(1 / 60 * w.tempo);
    }
    await t.pump(const Duration(microseconds: 16667));
    if (beimWechsel != null && (w.akt != zuletzt ? w.akt == Akt.danach : w.akt == Akt.brett && w.t > 0.5 && w.t < 0.52)) await beimWechsel(nr, w.akt.name);
    zuletzt = w.akt;
  }
  await t.pump();
  await t.pump();
}
