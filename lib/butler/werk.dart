import 'aufgabe.dart';
import 'aufgaben_a.dart';
import 'aufgaben_b.dart';
import 'aufgaben_c.dart';
import 'aufgaben_d.dart';
import 'aufgaben_e.dart';
import 'haupt.dart';

/// Alle kleinen Aufgaben unter ihrer Kennung. Befehl und Anleitung dazu stehen in `content/butler/vorrat.json`.
final aufgaben = <String, Aufgabe Function(Los)>{
  'tee': Tee.new,
  'verbeugung': Verbeugung.new,
  'lauschen': Lauschen.new,
  'katze': Katze.new,
  'foto': Foto.new,
  'aufzug': Aufzug.new,
  'zucker': Zucker.new,
  'lachen': NichtLachen.new,
  'vasen': Vasen.new,
  'gedraenge': Gedraenge.new,
  'balance': Balance.new,
  'schirm': Schirm.new,
  'fliege': FliegeRichten.new,
  'kruemel': Kruemel.new,
  'uhr': UhrStellen.new,
  'toupet': Toupet.new,
  'hauben': Hauben.new,
  'klingeln': Klingeln.new,
  'paare': Paare.new,
  'besteck': Besteck.new,
  'schluessel': Schluessel.new,
  'ruestung': Ruestungen.new,
  'schalter': Schalter.new,
  'ankuendigung': Ankuendigung.new,
  'staub': Staub.new,
  'spiegel': Spiegel.new,
  'teppich': Teppich.new,
  'kerzen': Kerzen.new,
  'post': Post.new,
  'serviette': Serviette.new,
  'vorhang': Vorhang.new,
  'motte': Motte.new,
  'leuchter': Leuchter.new,
  'gong': Gong.new,
  'fenster': Fenster.new,
  'toast': Toast.new,
  'hut': Hutwurf.new,
  'finger': Finger.new,
  'suppe': Suppe.new,
  'zehen': Zehenspitzen.new,
  'tuer': Tuer.new,
  'noten': Noten.new,
};

/// Ihre Kennungen in fester Reihenfolge.
final kleine = aufgaben.keys.toList();

/// Womit ein Abend endet.
const hauptgaenge = <String, Aufgabe Function(Los)>{'torte': Torte.new, 'flur': Flur.new, 'polonaise': Polonaise.new, 'menue': Menue.new};

Aufgabe baue(String id, Los los) => (aufgaben[id] ?? hauptgaenge[id]!)(los);
