import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of L
/// returned by `L.of(context)`.
///
/// Applications need to include `L.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: L.localizationsDelegates,
///   supportedLocales: L.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the L.supportedLocales
/// property.
abstract class L {
  L(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static L of(BuildContext context) {
    return Localizations.of<L>(context, L)!;
  }

  static const LocalizationsDelegate<L> delegate = _LDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In de, this message translates to:
  /// **'Mordakte'**
  String get appTitle;

  /// No description provided for @appSubtitle.
  ///
  /// In de, this message translates to:
  /// **'Ein kooperativer Krimi'**
  String get appSubtitle;

  /// No description provided for @appLoading.
  ///
  /// In de, this message translates to:
  /// **'Akten werden geladen …'**
  String get appLoading;

  /// No description provided for @common_back.
  ///
  /// In de, this message translates to:
  /// **'Zurück'**
  String get common_back;

  /// No description provided for @common_cancel.
  ///
  /// In de, this message translates to:
  /// **'Abbrechen'**
  String get common_cancel;

  /// No description provided for @common_ok.
  ///
  /// In de, this message translates to:
  /// **'OK'**
  String get common_ok;

  /// No description provided for @common_save.
  ///
  /// In de, this message translates to:
  /// **'Speichern'**
  String get common_save;

  /// No description provided for @common_close.
  ///
  /// In de, this message translates to:
  /// **'Schließen'**
  String get common_close;

  /// No description provided for @common_locked.
  ///
  /// In de, this message translates to:
  /// **'Gesperrt'**
  String get common_locked;

  /// No description provided for @common_you.
  ///
  /// In de, this message translates to:
  /// **'Du'**
  String get common_you;

  /// No description provided for @common_unlock_at.
  ///
  /// In de, this message translates to:
  /// **'ab {rank}'**
  String common_unlock_at(String rank);

  /// No description provided for @common_minutes.
  ///
  /// In de, this message translates to:
  /// **'{n} Min.'**
  String common_minutes(int n);

  /// No description provided for @common_xp.
  ///
  /// In de, this message translates to:
  /// **'{xp} XP'**
  String common_xp(int xp);

  /// No description provided for @common_xp_gain.
  ///
  /// In de, this message translates to:
  /// **'+{xp} XP'**
  String common_xp_gain(int xp);

  /// No description provided for @hub_welcome.
  ///
  /// In de, this message translates to:
  /// **'Willkommen zurück, {name}.'**
  String hub_welcome(String name);

  /// No description provided for @hub_cases.
  ///
  /// In de, this message translates to:
  /// **'Fallakten'**
  String get hub_cases;

  /// No description provided for @hub_cases_sub.
  ///
  /// In de, this message translates to:
  /// **'Solo mit KI-Partnern'**
  String get hub_cases_sub;

  /// No description provided for @hub_online.
  ///
  /// In de, this message translates to:
  /// **'Online spielen'**
  String get hub_online;

  /// No description provided for @hub_online_sub.
  ///
  /// In de, this message translates to:
  /// **'Mit bis zu fünf Freunden'**
  String get hub_online_sub;

  /// No description provided for @hub_party.
  ///
  /// In de, this message translates to:
  /// **'Partyabend: Spuk im Schlosskeller'**
  String get hub_party;

  /// No description provided for @hub_party_sub.
  ///
  /// In de, this message translates to:
  /// **'Ein Krimi für 4 bis 20 Gäste, einen Detektiv und auf Wunsch einen Erzähler'**
  String get hub_party_sub;

  /// No description provided for @hub_section_party.
  ///
  /// In de, this message translates to:
  /// **'Partyabende'**
  String get hub_section_party;

  /// No description provided for @party_menu.
  ///
  /// In de, this message translates to:
  /// **'Andere Abende & Fälle'**
  String get party_menu;

  /// No description provided for @party_solo_spielweise.
  ///
  /// In de, this message translates to:
  /// **'Wie möchtest du spielen?'**
  String get party_solo_spielweise;

  /// No description provided for @party_solo_party.
  ///
  /// In de, this message translates to:
  /// **'Party am Gerät'**
  String get party_solo_party;

  /// No description provided for @party_solo_solo.
  ///
  /// In de, this message translates to:
  /// **'Solo mit Bots'**
  String get party_solo_solo;

  /// No description provided for @party_solo_einrichtung.
  ///
  /// In de, this message translates to:
  /// **'Du ermittelst allein. Die Gäste sprechen und wählen als Bots; ihre geheimen Rollenkarten bleiben zu.'**
  String get party_solo_einrichtung;

  /// No description provided for @party_solo_rollen.
  ///
  /// In de, this message translates to:
  /// **'Gäste mit Stimmrecht'**
  String get party_solo_rollen;

  /// No description provided for @party_solo_rollen_anzahl.
  ///
  /// In de, this message translates to:
  /// **'{anzahl} Bot-Rollen'**
  String party_solo_rollen_anzahl(Object anzahl);

  /// No description provided for @party_solo_rollen_hinweis.
  ///
  /// In de, this message translates to:
  /// **'Diese Gäste übernehmen die Rollen und wählen verdeckt. Weitere Gäste melden sich mit ihrem öffentlichen Wissen, wenn es gebraucht wird.'**
  String get party_solo_rollen_hinweis;

  /// No description provided for @party_solo_name.
  ///
  /// In de, this message translates to:
  /// **'Dein Name als Detektiv'**
  String get party_solo_name;

  /// No description provided for @party_solo_name_feld.
  ///
  /// In de, this message translates to:
  /// **'Name (freiwillig)'**
  String get party_solo_name_feld;

  /// No description provided for @party_solo_rollen_start.
  ///
  /// In de, this message translates to:
  /// **'Du ermittelst, und das Spiel übernimmt die Gäste. Ihre Dossiers bleiben zu. Was du wissen musst, hörst du in den Runden.'**
  String get party_solo_rollen_start;

  /// No description provided for @party_solo_rollen_marke.
  ///
  /// In de, this message translates to:
  /// **'Heute Abend dabei'**
  String get party_solo_rollen_marke;

  /// No description provided for @party_solo_rollen_titel.
  ///
  /// In de, this message translates to:
  /// **'Deine Gäste'**
  String get party_solo_rollen_titel;

  /// No description provided for @party_solo_rollen_weiter.
  ///
  /// In de, this message translates to:
  /// **'Zum Auftakt'**
  String get party_solo_rollen_weiter;

  /// No description provided for @party_solo_gespraeche.
  ///
  /// In de, this message translates to:
  /// **'Gespräche mit den Gästen'**
  String get party_solo_gespraeche;

  /// No description provided for @party_solo_gespraeche_hinweis.
  ///
  /// In de, this message translates to:
  /// **'Höre die öffentlichen Aussagen an, bevor du ermittelst. Behauptungen können falsch sein. Die Sprechblasen bleiben danach im Notizbuch.'**
  String get party_solo_gespraeche_hinweis;

  /// No description provided for @party_solo_fortschritt.
  ///
  /// In de, this message translates to:
  /// **'Gespräch {nr} von {gesamt}'**
  String party_solo_fortschritt(Object gesamt, Object nr);

  /// No description provided for @party_solo_gehoert.
  ///
  /// In de, this message translates to:
  /// **'Zum nächsten Gespräch'**
  String get party_solo_gehoert;

  /// No description provided for @party_solo_vorheriges.
  ///
  /// In de, this message translates to:
  /// **'Vorheriges Gespräch'**
  String get party_solo_vorheriges;

  /// No description provided for @party_solo_fortschritt_mehrere.
  ///
  /// In de, this message translates to:
  /// **'Gespräche {von} bis {bis} von {gesamt}'**
  String party_solo_fortschritt_mehrere(Object bis, Object gesamt, Object von);

  /// No description provided for @party_solo_gehoert_mehrere.
  ///
  /// In de, this message translates to:
  /// **'Zu den nächsten Gesprächen'**
  String get party_solo_gehoert_mehrere;

  /// No description provided for @party_solo_vorherige.
  ///
  /// In de, this message translates to:
  /// **'Vorherige Gespräche'**
  String get party_solo_vorherige;

  /// No description provided for @party_solo_fertig.
  ///
  /// In de, this message translates to:
  /// **'Alle Aussagen gehört. Jetzt entscheidest du auf der Karte.'**
  String get party_solo_fertig;

  /// No description provided for @party_solo_gruppenwahl.
  ///
  /// In de, this message translates to:
  /// **'Die Gäste haben heimlich entschieden, ob sie dir helfen. Nur wer es war, kann dir dabei schaden. Wer was gewählt hat, erfährst du nicht.'**
  String get party_solo_gruppenwahl;

  /// No description provided for @party_solo_notizen.
  ///
  /// In de, this message translates to:
  /// **'Gehörte Gespräche'**
  String get party_solo_notizen;

  /// No description provided for @hub_section_classic.
  ///
  /// In de, this message translates to:
  /// **'Klassische Fälle'**
  String get hub_section_classic;

  /// No description provided for @hub_section_meta.
  ///
  /// In de, this message translates to:
  /// **'Sammlung und Profil'**
  String get hub_section_meta;

  /// No description provided for @hub_party_keller.
  ///
  /// In de, this message translates to:
  /// **'Spuk im Schlosskeller'**
  String get hub_party_keller;

  /// No description provided for @hub_party_keller_sub.
  ///
  /// In de, this message translates to:
  /// **'Party am Gerät oder Solo mit Bots'**
  String get hub_party_keller_sub;

  /// No description provided for @hub_party_gewoelbe.
  ///
  /// In de, this message translates to:
  /// **'Spuk im Gewölbe'**
  String get hub_party_gewoelbe;

  /// No description provided for @hub_party_gewoelbe_sub.
  ///
  /// In de, this message translates to:
  /// **'Krimidinner auf Burg Schartenfels · Besetzung, Steckbriefe, Mappen'**
  String get hub_party_gewoelbe_sub;

  /// No description provided for @hub_online_rejoin.
  ///
  /// In de, this message translates to:
  /// **'Zurück zu Raum {code}'**
  String hub_online_rejoin(String code);

  /// No description provided for @hud_room.
  ///
  /// In de, this message translates to:
  /// **'RAUM {code}'**
  String hud_room(String code);

  /// No description provided for @toast_combo_known.
  ///
  /// In de, this message translates to:
  /// **'„{combo}“ habt ihr schon kombiniert.'**
  String toast_combo_known(String combo);

  /// No description provided for @hub_collection.
  ///
  /// In de, this message translates to:
  /// **'Sammlung'**
  String get hub_collection;

  /// No description provided for @hub_profile.
  ///
  /// In de, this message translates to:
  /// **'Profil'**
  String get hub_profile;

  /// No description provided for @hub_streak.
  ///
  /// In de, this message translates to:
  /// **'{days, plural, =0{Keine Serie} =1{1 Tag in Folge} other{{days} Tage in Folge}}'**
  String hub_streak(int days);

  /// No description provided for @hub_daily_title.
  ///
  /// In de, this message translates to:
  /// **'Fall des Tages'**
  String get hub_daily_title;

  /// No description provided for @hub_daily_play.
  ///
  /// In de, this message translates to:
  /// **'Ermitteln'**
  String get hub_daily_play;

  /// No description provided for @hub_daily_done.
  ///
  /// In de, this message translates to:
  /// **'Heute gelöst'**
  String get hub_daily_done;

  /// No description provided for @hub_daily_bonus.
  ///
  /// In de, this message translates to:
  /// **'+{xp} XP Bonus'**
  String hub_daily_bonus(int xp);

  /// No description provided for @hub_rank_progress.
  ///
  /// In de, this message translates to:
  /// **'{xp} / {next} XP'**
  String hub_rank_progress(int xp, int next);

  /// No description provided for @hub_rank_max.
  ///
  /// In de, this message translates to:
  /// **'Höchster Rang erreicht'**
  String get hub_rank_max;

  /// No description provided for @hub_motto.
  ///
  /// In de, this message translates to:
  /// **'Niemand verlässt das Haus, bevor der Fall gelöst ist.'**
  String get hub_motto;

  /// No description provided for @name_prompt_title.
  ///
  /// In de, this message translates to:
  /// **'Wie lautet Ihr Name, Detektiv?'**
  String get name_prompt_title;

  /// No description provided for @name_prompt_text.
  ///
  /// In de, this message translates to:
  /// **'Er steht ab sofort auf Ihrer Dienstmarke.'**
  String get name_prompt_text;

  /// No description provided for @name_prompt_hint.
  ///
  /// In de, this message translates to:
  /// **'Dein Name'**
  String get name_prompt_hint;

  /// No description provided for @name_prompt_title_du.
  ///
  /// In de, this message translates to:
  /// **'Wer ermittelt?'**
  String get name_prompt_title_du;

  /// No description provided for @name_prompt_text_du.
  ///
  /// In de, this message translates to:
  /// **'Such dir ein Gesicht aus. Hut, Mantel und alles andere änderst du später im Profil.'**
  String get name_prompt_text_du;

  /// No description provided for @name_prompt_confirm.
  ///
  /// In de, this message translates to:
  /// **'Los geht’s'**
  String get name_prompt_confirm;

  /// No description provided for @name_prompt_marke.
  ///
  /// In de, this message translates to:
  /// **'Deine erste Nacht'**
  String get name_prompt_marke;

  /// No description provided for @name_prompt_gesicht.
  ///
  /// In de, this message translates to:
  /// **'Gesicht {nummer}'**
  String name_prompt_gesicht(int nummer);

  /// No description provided for @name_edit.
  ///
  /// In de, this message translates to:
  /// **'Name ändern'**
  String get name_edit;

  /// No description provided for @name_default.
  ///
  /// In de, this message translates to:
  /// **'Detektiv'**
  String get name_default;

  /// No description provided for @cases_title.
  ///
  /// In de, this message translates to:
  /// **'Fallakten'**
  String get cases_title;

  /// No description provided for @cases_subtitle.
  ///
  /// In de, this message translates to:
  /// **'Wähle eine Akte. Deine KI-Partner warten schon.'**
  String get cases_subtitle;

  /// No description provided for @case_file_no.
  ///
  /// In de, this message translates to:
  /// **'Akte Nr. {n}'**
  String case_file_no(String n);

  /// No description provided for @case_difficulty.
  ///
  /// In de, this message translates to:
  /// **'Schwierigkeit'**
  String get case_difficulty;

  /// No description provided for @case_endings.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =0{Noch kein Ende entdeckt} =1{1 Ende entdeckt} other{{count} Enden entdeckt}}'**
  String case_endings(int count);

  /// No description provided for @case_story_solved.
  ///
  /// In de, this message translates to:
  /// **'Story gelöst'**
  String get case_story_solved;

  /// No description provided for @case_daily_badge.
  ///
  /// In de, this message translates to:
  /// **'Heute'**
  String get case_daily_badge;

  /// No description provided for @case_start.
  ///
  /// In de, this message translates to:
  /// **'Akte öffnen'**
  String get case_start;

  /// No description provided for @case_starting.
  ///
  /// In de, this message translates to:
  /// **'Akte wird geöffnet …'**
  String get case_starting;

  /// No description provided for @mode_story.
  ///
  /// In de, this message translates to:
  /// **'Story'**
  String get mode_story;

  /// No description provided for @mode_story_desc.
  ///
  /// In de, this message translates to:
  /// **'Der Originalfall, ideal für den ersten Durchlauf.'**
  String get mode_story_desc;

  /// No description provided for @mode_random.
  ///
  /// In de, this message translates to:
  /// **'Zufallsfall'**
  String get mode_random;

  /// No description provided for @mode_random_desc.
  ///
  /// In de, this message translates to:
  /// **'Neuer Täter, neues Motiv, neue Waffe.'**
  String get mode_random_desc;

  /// No description provided for @mode_daily.
  ///
  /// In de, this message translates to:
  /// **'Fall des Tages'**
  String get mode_daily;

  /// No description provided for @mode_daily_desc.
  ///
  /// In de, this message translates to:
  /// **'Für alle gleich. Heute mit Bonus-XP.'**
  String get mode_daily_desc;

  /// No description provided for @mode_daily_other.
  ///
  /// In de, this message translates to:
  /// **'Heute ist eine andere Akte dran.'**
  String get mode_daily_other;

  /// No description provided for @online_title.
  ///
  /// In de, this message translates to:
  /// **'Online spielen'**
  String get online_title;

  /// No description provided for @online_create.
  ///
  /// In de, this message translates to:
  /// **'Raum erstellen'**
  String get online_create;

  /// No description provided for @online_create_sub.
  ///
  /// In de, this message translates to:
  /// **'Du bist Gastgeber und wählst den Fall.'**
  String get online_create_sub;

  /// No description provided for @online_join.
  ///
  /// In de, this message translates to:
  /// **'Raum beitreten'**
  String get online_join;

  /// No description provided for @online_join_sub.
  ///
  /// In de, this message translates to:
  /// **'Gib den vierstelligen Code deines Gastgebers ein.'**
  String get online_join_sub;

  /// No description provided for @online_join_button.
  ///
  /// In de, this message translates to:
  /// **'Beitreten'**
  String get online_join_button;

  /// No description provided for @online_advanced.
  ///
  /// In de, this message translates to:
  /// **'Erweitert'**
  String get online_advanced;

  /// No description provided for @online_server.
  ///
  /// In de, this message translates to:
  /// **'Server-Adresse'**
  String get online_server;

  /// No description provided for @online_server_reset.
  ///
  /// In de, this message translates to:
  /// **'Standard'**
  String get online_server_reset;

  /// No description provided for @online_connecting.
  ///
  /// In de, this message translates to:
  /// **'Verbinde …'**
  String get online_connecting;

  /// No description provided for @online_playing_as.
  ///
  /// In de, this message translates to:
  /// **'Du spielst als {name}'**
  String online_playing_as(String name);

  /// No description provided for @error_room_not_found.
  ///
  /// In de, this message translates to:
  /// **'Diesen Raum gibt es nicht. Prüfe den Code.'**
  String get error_room_not_found;

  /// No description provided for @error_room_full.
  ///
  /// In de, this message translates to:
  /// **'Der Raum ist voll.'**
  String get error_room_full;

  /// No description provided for @error_game_running.
  ///
  /// In de, this message translates to:
  /// **'In diesem Raum läuft bereits ein Fall.'**
  String get error_game_running;

  /// No description provided for @error_not_host.
  ///
  /// In de, this message translates to:
  /// **'Das darf nur der Gastgeber.'**
  String get error_not_host;

  /// No description provided for @error_too_far.
  ///
  /// In de, this message translates to:
  /// **'Zu weit entfernt.'**
  String get error_too_far;

  /// No description provided for @error_inventory_full.
  ///
  /// In de, this message translates to:
  /// **'Deine Taschen sind voll.'**
  String get error_inventory_full;

  /// No description provided for @error_cooldown.
  ///
  /// In de, this message translates to:
  /// **'Noch nicht wieder bereit.'**
  String get error_cooldown;

  /// No description provided for @error_not_in_phase.
  ///
  /// In de, this message translates to:
  /// **'Das geht gerade nicht.'**
  String get error_not_in_phase;

  /// No description provided for @error_no_charges.
  ///
  /// In de, this message translates to:
  /// **'Keine Ladungen mehr in dieser Nacht.'**
  String get error_no_charges;

  /// No description provided for @error_invalid.
  ///
  /// In de, this message translates to:
  /// **'Ungültige Eingabe.'**
  String get error_invalid;

  /// No description provided for @error_connection.
  ///
  /// In de, this message translates to:
  /// **'Keine Verbindung zum Server.'**
  String get error_connection;

  /// No description provided for @error_server_missing.
  ///
  /// In de, this message translates to:
  /// **'Der öffentliche Spielserver ist noch nicht eingerichtet. Trage unter Erweitert die freigegebene Server-Adresse ein. Offline kannst du sofort spielen.'**
  String get error_server_missing;

  /// No description provided for @error_server_invalid.
  ///
  /// In de, this message translates to:
  /// **'Bitte eine öffentliche wss-Adresse mit dem Pfad /ws eingeben. Lokale Adressen und Zugangsdaten in der URL sind nicht erlaubt.'**
  String get error_server_invalid;

  /// No description provided for @error_unavailable.
  ///
  /// In de, this message translates to:
  /// **'Der Online-Modus ist noch nicht verfügbar.'**
  String get error_unavailable;

  /// No description provided for @error_unknown.
  ///
  /// In de, this message translates to:
  /// **'Etwas ist schiefgelaufen.'**
  String get error_unknown;

  /// No description provided for @lobby_title.
  ///
  /// In de, this message translates to:
  /// **'Lagebesprechung'**
  String get lobby_title;

  /// No description provided for @lobby_room_code.
  ///
  /// In de, this message translates to:
  /// **'Raumcode'**
  String get lobby_room_code;

  /// No description provided for @lobby_copied.
  ///
  /// In de, this message translates to:
  /// **'Code kopiert'**
  String get lobby_copied;

  /// No description provided for @lobby_players.
  ///
  /// In de, this message translates to:
  /// **'Ermittler ({count}/6)'**
  String lobby_players(int count);

  /// No description provided for @lobby_bot.
  ///
  /// In de, this message translates to:
  /// **'KI'**
  String get lobby_bot;

  /// No description provided for @lobby_host.
  ///
  /// In de, this message translates to:
  /// **'Gastgeber'**
  String get lobby_host;

  /// No description provided for @lobby_ready.
  ///
  /// In de, this message translates to:
  /// **'Bereit'**
  String get lobby_ready;

  /// No description provided for @lobby_waiting.
  ///
  /// In de, this message translates to:
  /// **'Wartet'**
  String get lobby_waiting;

  /// No description provided for @lobby_offline.
  ///
  /// In de, this message translates to:
  /// **'Getrennt'**
  String get lobby_offline;

  /// No description provided for @lobby_loadout.
  ///
  /// In de, this message translates to:
  /// **'Deine Ausrüstung'**
  String get lobby_loadout;

  /// No description provided for @lobby_class.
  ///
  /// In de, this message translates to:
  /// **'Klasse'**
  String get lobby_class;

  /// No description provided for @lobby_coat.
  ///
  /// In de, this message translates to:
  /// **'Mantel'**
  String get lobby_coat;

  /// No description provided for @lobby_hat.
  ///
  /// In de, this message translates to:
  /// **'Hut'**
  String get lobby_hat;

  /// No description provided for @lobby_ability.
  ///
  /// In de, this message translates to:
  /// **'Fähigkeit'**
  String get lobby_ability;

  /// No description provided for @lobby_passive.
  ///
  /// In de, this message translates to:
  /// **'Passiv'**
  String get lobby_passive;

  /// No description provided for @lobby_case.
  ///
  /// In de, this message translates to:
  /// **'Der Fall'**
  String get lobby_case;

  /// No description provided for @lobby_scenario.
  ///
  /// In de, this message translates to:
  /// **'Akte'**
  String get lobby_scenario;

  /// No description provided for @lobby_mode.
  ///
  /// In de, this message translates to:
  /// **'Modus'**
  String get lobby_mode;

  /// No description provided for @lobby_bots.
  ///
  /// In de, this message translates to:
  /// **'KI-Partner'**
  String get lobby_bots;

  /// No description provided for @lobby_start.
  ///
  /// In de, this message translates to:
  /// **'Ermittlung beginnen'**
  String get lobby_start;

  /// No description provided for @lobby_set_ready.
  ///
  /// In de, this message translates to:
  /// **'Ich bin bereit'**
  String get lobby_set_ready;

  /// No description provided for @lobby_unready.
  ///
  /// In de, this message translates to:
  /// **'Doch nicht bereit'**
  String get lobby_unready;

  /// No description provided for @lobby_wait_host.
  ///
  /// In de, this message translates to:
  /// **'Warte auf den Gastgeber …'**
  String get lobby_wait_host;

  /// No description provided for @lobby_pick_case.
  ///
  /// In de, this message translates to:
  /// **'Akte wählen …'**
  String get lobby_pick_case;

  /// No description provided for @lobby_need_case.
  ///
  /// In de, this message translates to:
  /// **'Wähle zuerst eine Akte, dann kann die Ermittlung beginnen.'**
  String get lobby_need_case;

  /// No description provided for @lobby_leave.
  ///
  /// In de, this message translates to:
  /// **'Lobby verlassen'**
  String get lobby_leave;

  /// No description provided for @lobby_empty_slot.
  ///
  /// In de, this message translates to:
  /// **'Freier Platz'**
  String get lobby_empty_slot;

  /// No description provided for @class_forensic_name.
  ///
  /// In de, this message translates to:
  /// **'Forensikerin'**
  String get class_forensic_name;

  /// No description provided for @class_forensic_ability.
  ///
  /// In de, this message translates to:
  /// **'Adlerauge: 15 s lang verborgene Spuren sehen und schneller suchen.'**
  String get class_forensic_ability;

  /// No description provided for @class_forensic_passive.
  ///
  /// In de, this message translates to:
  /// **'Laboranalysen gehen doppelt so schnell.'**
  String get class_forensic_passive;

  /// No description provided for @class_profiler_name.
  ///
  /// In de, this message translates to:
  /// **'Profiler'**
  String get class_profiler_name;

  /// No description provided for @class_profiler_ability.
  ///
  /// In de, this message translates to:
  /// **'Ruhe bewahren: Fokus für alle in der Nähe, heilt Panik.'**
  String get class_profiler_ability;

  /// No description provided for @class_profiler_passive.
  ///
  /// In de, this message translates to:
  /// **'Erkennt Lügen im Verhör.'**
  String get class_profiler_passive;

  /// No description provided for @class_excop_name.
  ///
  /// In de, this message translates to:
  /// **'Ex-Polizist'**
  String get class_excop_name;

  /// No description provided for @class_excop_ability.
  ///
  /// In de, this message translates to:
  /// **'Verscheuchen: Der Schatten in deiner Nähe flieht. 1× pro Nacht.'**
  String get class_excop_ability;

  /// No description provided for @class_excop_passive.
  ///
  /// In de, this message translates to:
  /// **'Vier statt drei Herzen.'**
  String get class_excop_passive;

  /// No description provided for @class_journalist_name.
  ///
  /// In de, this message translates to:
  /// **'Journalistin'**
  String get class_journalist_name;

  /// No description provided for @class_journalist_ability.
  ///
  /// In de, this message translates to:
  /// **'Quellen: Markiert den Ort eines ungefundenen Hinweises.'**
  String get class_journalist_ability;

  /// No description provided for @class_journalist_passive.
  ///
  /// In de, this message translates to:
  /// **'Kann Verdächtige nach Gerüchten fragen.'**
  String get class_journalist_passive;

  /// No description provided for @class_medic_name.
  ///
  /// In de, this message translates to:
  /// **'Sanitäter'**
  String get class_medic_name;

  /// No description provided for @class_medic_ability.
  ///
  /// In de, this message translates to:
  /// **'Erste Hilfe: +1 Herz, heilt Verletzung und Gift beim nächsten Detektiv.'**
  String get class_medic_ability;

  /// No description provided for @class_medic_passive.
  ///
  /// In de, this message translates to:
  /// **'Wiederbelebt doppelt so schnell.'**
  String get class_medic_passive;

  /// No description provided for @ability_scan.
  ///
  /// In de, this message translates to:
  /// **'Adlerauge'**
  String get ability_scan;

  /// No description provided for @ability_calm.
  ///
  /// In de, this message translates to:
  /// **'Ruhe bewahren'**
  String get ability_calm;

  /// No description provided for @ability_scare.
  ///
  /// In de, this message translates to:
  /// **'Verscheuchen'**
  String get ability_scare;

  /// No description provided for @ability_sources.
  ///
  /// In de, this message translates to:
  /// **'Quellen'**
  String get ability_sources;

  /// No description provided for @ability_firstaid.
  ///
  /// In de, this message translates to:
  /// **'Erste Hilfe'**
  String get ability_firstaid;

  /// No description provided for @hat_fedora.
  ///
  /// In de, this message translates to:
  /// **'Fedora'**
  String get hat_fedora;

  /// No description provided for @hat_bowler.
  ///
  /// In de, this message translates to:
  /// **'Melone'**
  String get hat_bowler;

  /// No description provided for @hat_cap.
  ///
  /// In de, this message translates to:
  /// **'Schiebermütze'**
  String get hat_cap;

  /// No description provided for @hat_beret.
  ///
  /// In de, this message translates to:
  /// **'Baskenmütze'**
  String get hat_beret;

  /// No description provided for @hat_cloche.
  ///
  /// In de, this message translates to:
  /// **'Glockenhut'**
  String get hat_cloche;

  /// No description provided for @hat_top.
  ///
  /// In de, this message translates to:
  /// **'Zylinder'**
  String get hat_top;

  /// No description provided for @hat_none.
  ///
  /// In de, this message translates to:
  /// **'Ohne Hut'**
  String get hat_none;

  /// No description provided for @coat_name.
  ///
  /// In de, this message translates to:
  /// **'Mantel {n}'**
  String coat_name(int n);

  /// No description provided for @effect_caffeine.
  ///
  /// In de, this message translates to:
  /// **'Koffein'**
  String get effect_caffeine;

  /// No description provided for @effect_caffeine_desc.
  ///
  /// In de, this message translates to:
  /// **'Du läufst und suchst schneller.'**
  String get effect_caffeine_desc;

  /// No description provided for @effect_teamgeist.
  ///
  /// In de, this message translates to:
  /// **'Teamgeist'**
  String get effect_teamgeist;

  /// No description provided for @effect_teamgeist_desc.
  ///
  /// In de, this message translates to:
  /// **'In der Gruppe: schneller suchen, ruhige Nerven, Schutz vor dem Schatten.'**
  String get effect_teamgeist_desc;

  /// No description provided for @effect_adrenaline.
  ///
  /// In de, this message translates to:
  /// **'Adrenalin'**
  String get effect_adrenaline;

  /// No description provided for @effect_adrenaline_desc.
  ///
  /// In de, this message translates to:
  /// **'Ein kurzer Sprint, nichts wie weg!'**
  String get effect_adrenaline_desc;

  /// No description provided for @effect_eagle_eye.
  ///
  /// In de, this message translates to:
  /// **'Adlerauge'**
  String get effect_eagle_eye;

  /// No description provided for @effect_eagle_eye_desc.
  ///
  /// In de, this message translates to:
  /// **'Du siehst verborgene Spuren und suchst schneller.'**
  String get effect_eagle_eye_desc;

  /// No description provided for @effect_focused.
  ///
  /// In de, this message translates to:
  /// **'Fokussiert'**
  String get effect_focused;

  /// No description provided for @effect_focused_desc.
  ///
  /// In de, this message translates to:
  /// **'Deine Nerven erholen sich rasch, du suchst schneller.'**
  String get effect_focused_desc;

  /// No description provided for @effect_bright.
  ///
  /// In de, this message translates to:
  /// **'Helle Lampe'**
  String get effect_bright;

  /// No description provided for @effect_bright_desc.
  ///
  /// In de, this message translates to:
  /// **'Deine Lampe leuchtet weiter.'**
  String get effect_bright_desc;

  /// No description provided for @effect_hidden.
  ///
  /// In de, this message translates to:
  /// **'Versteckt'**
  String get effect_hidden;

  /// No description provided for @effect_hidden_desc.
  ///
  /// In de, this message translates to:
  /// **'Unsichtbar für den Schatten, aber du kannst dich nicht bewegen.'**
  String get effect_hidden_desc;

  /// No description provided for @effect_injured.
  ///
  /// In de, this message translates to:
  /// **'Verletzt'**
  String get effect_injured;

  /// No description provided for @effect_injured_desc.
  ///
  /// In de, this message translates to:
  /// **'Du bist langsamer.'**
  String get effect_injured_desc;

  /// No description provided for @effect_panic.
  ///
  /// In de, this message translates to:
  /// **'Panik'**
  String get effect_panic;

  /// No description provided for @effect_panic_desc.
  ///
  /// In de, this message translates to:
  /// **'Weniger Licht, langsameres Suchen. Bleib bei den anderen!'**
  String get effect_panic_desc;

  /// No description provided for @effect_poisoned.
  ///
  /// In de, this message translates to:
  /// **'Vergiftet'**
  String get effect_poisoned;

  /// No description provided for @effect_poisoned_desc.
  ///
  /// In de, this message translates to:
  /// **'Du verlierst jede Minute ein Herz. Ein Gegengift hilft.'**
  String get effect_poisoned_desc;

  /// No description provided for @effect_blinded.
  ///
  /// In de, this message translates to:
  /// **'Geblendet'**
  String get effect_blinded;

  /// No description provided for @effect_blinded_desc.
  ///
  /// In de, this message translates to:
  /// **'Du siehst kaum etwas.'**
  String get effect_blinded_desc;

  /// No description provided for @effect_suspicious.
  ///
  /// In de, this message translates to:
  /// **'Verdächtig'**
  String get effect_suspicious;

  /// No description provided for @effect_suspicious_desc.
  ///
  /// In de, this message translates to:
  /// **'Verdächtige verweigern das Gespräch mit dir.'**
  String get effect_suspicious_desc;

  /// No description provided for @effect_buff.
  ///
  /// In de, this message translates to:
  /// **'Vorteil'**
  String get effect_buff;

  /// No description provided for @effect_debuff.
  ///
  /// In de, this message translates to:
  /// **'Nachteil'**
  String get effect_debuff;

  /// No description provided for @item_coffee.
  ///
  /// In de, this message translates to:
  /// **'Kaffee'**
  String get item_coffee;

  /// No description provided for @item_coffee_desc.
  ///
  /// In de, this message translates to:
  /// **'Koffein: schneller laufen und suchen.'**
  String get item_coffee_desc;

  /// No description provided for @item_battery.
  ///
  /// In de, this message translates to:
  /// **'Batterie'**
  String get item_battery;

  /// No description provided for @item_battery_desc.
  ///
  /// In de, this message translates to:
  /// **'Deine Lampe leuchtet weiter.'**
  String get item_battery_desc;

  /// No description provided for @item_salts.
  ///
  /// In de, this message translates to:
  /// **'Riechsalz'**
  String get item_salts;

  /// No description provided for @item_salts_desc.
  ///
  /// In de, this message translates to:
  /// **'Fokus: Nerven beruhigen, Panik vertreiben.'**
  String get item_salts_desc;

  /// No description provided for @item_antidote.
  ///
  /// In de, this message translates to:
  /// **'Gegengift'**
  String get item_antidote;

  /// No description provided for @item_antidote_desc.
  ///
  /// In de, this message translates to:
  /// **'Heilt Vergiftung.'**
  String get item_antidote_desc;

  /// No description provided for @item_medkit.
  ///
  /// In de, this message translates to:
  /// **'Verbandskasten'**
  String get item_medkit;

  /// No description provided for @item_medkit_desc.
  ///
  /// In de, this message translates to:
  /// **'+1 Herz, heilt Verletzungen.'**
  String get item_medkit_desc;

  /// No description provided for @item_flare.
  ///
  /// In de, this message translates to:
  /// **'Leuchtfackel'**
  String get item_flare;

  /// No description provided for @item_flare_desc.
  ///
  /// In de, this message translates to:
  /// **'Vertreibt den Schatten in deiner Nähe.'**
  String get item_flare_desc;

  /// No description provided for @quick_come_here.
  ///
  /// In de, this message translates to:
  /// **'Komm her!'**
  String get quick_come_here;

  /// No description provided for @quick_found_clue.
  ///
  /// In de, this message translates to:
  /// **'Ich habe was gefunden!'**
  String get quick_found_clue;

  /// No description provided for @quick_help.
  ///
  /// In de, this message translates to:
  /// **'Hilfe!'**
  String get quick_help;

  /// No description provided for @quick_stay_together.
  ///
  /// In de, this message translates to:
  /// **'Bleibt zusammen!'**
  String get quick_stay_together;

  /// No description provided for @quick_split_up.
  ///
  /// In de, this message translates to:
  /// **'Wir teilen uns auf.'**
  String get quick_split_up;

  /// No description provided for @quick_suspect.
  ///
  /// In de, this message translates to:
  /// **'Ich habe einen Verdacht.'**
  String get quick_suspect;

  /// No description provided for @quick_danger.
  ///
  /// In de, this message translates to:
  /// **'Vorsicht, Gefahr!'**
  String get quick_danger;

  /// No description provided for @quick_thanks.
  ///
  /// In de, this message translates to:
  /// **'Danke!'**
  String get quick_thanks;

  /// No description provided for @emote_wave.
  ///
  /// In de, this message translates to:
  /// **'Winken'**
  String get emote_wave;

  /// No description provided for @emote_shock.
  ///
  /// In de, this message translates to:
  /// **'Schock'**
  String get emote_shock;

  /// No description provided for @emote_think.
  ///
  /// In de, this message translates to:
  /// **'Grübeln'**
  String get emote_think;

  /// No description provided for @emote_laugh.
  ///
  /// In de, this message translates to:
  /// **'Lachen'**
  String get emote_laugh;

  /// No description provided for @emote_scared.
  ///
  /// In de, this message translates to:
  /// **'Angst'**
  String get emote_scared;

  /// No description provided for @emote_thumbs.
  ///
  /// In de, this message translates to:
  /// **'Daumen hoch'**
  String get emote_thumbs;

  /// No description provided for @award_spurensucher.
  ///
  /// In de, this message translates to:
  /// **'Spurensucher'**
  String get award_spurensucher;

  /// No description provided for @award_spurensucher_desc.
  ///
  /// In de, this message translates to:
  /// **'Die meisten Hinweise gefunden.'**
  String get award_spurensucher_desc;

  /// No description provided for @award_lebensretter.
  ///
  /// In de, this message translates to:
  /// **'Lebensretter'**
  String get award_lebensretter;

  /// No description provided for @award_lebensretter_desc.
  ///
  /// In de, this message translates to:
  /// **'Die meisten Kollegen wiederbelebt.'**
  String get award_lebensretter_desc;

  /// No description provided for @award_kombinierer.
  ///
  /// In de, this message translates to:
  /// **'Kombinierer'**
  String get award_kombinierer;

  /// No description provided for @award_kombinierer_desc.
  ///
  /// In de, this message translates to:
  /// **'Die meisten Schlussfolgerungen gezogen.'**
  String get award_kombinierer_desc;

  /// No description provided for @award_ueberlebender.
  ///
  /// In de, this message translates to:
  /// **'Überlebender'**
  String get award_ueberlebender;

  /// No description provided for @award_ueberlebender_desc.
  ///
  /// In de, this message translates to:
  /// **'Nie zu Boden gegangen.'**
  String get award_ueberlebender_desc;

  /// No description provided for @award_geist.
  ///
  /// In de, this message translates to:
  /// **'Rastloser Geist'**
  String get award_geist;

  /// No description provided for @award_geist_desc.
  ///
  /// In de, this message translates to:
  /// **'Auch als Geist weiterermittelt.'**
  String get award_geist_desc;

  /// No description provided for @award_teamplayer.
  ///
  /// In de, this message translates to:
  /// **'Teamplayer'**
  String get award_teamplayer;

  /// No description provided for @award_teamplayer_desc.
  ///
  /// In de, this message translates to:
  /// **'Die meisten Hinweise geteilt.'**
  String get award_teamplayer_desc;

  /// No description provided for @rank_0.
  ///
  /// In de, this message translates to:
  /// **'Anwärter'**
  String get rank_0;

  /// No description provided for @rank_1.
  ///
  /// In de, this message translates to:
  /// **'Ermittler'**
  String get rank_1;

  /// No description provided for @rank_2.
  ///
  /// In de, this message translates to:
  /// **'Inspektor'**
  String get rank_2;

  /// No description provided for @rank_3.
  ///
  /// In de, this message translates to:
  /// **'Kommissar'**
  String get rank_3;

  /// No description provided for @rank_4.
  ///
  /// In de, this message translates to:
  /// **'Hauptkommissar'**
  String get rank_4;

  /// No description provided for @rank_5.
  ///
  /// In de, this message translates to:
  /// **'Legende'**
  String get rank_5;

  /// No description provided for @phase_lobby.
  ///
  /// In de, this message translates to:
  /// **'Lobby'**
  String get phase_lobby;

  /// No description provided for @phase_intro.
  ///
  /// In de, this message translates to:
  /// **'Einleitung'**
  String get phase_intro;

  /// No description provided for @phase_investigation.
  ///
  /// In de, this message translates to:
  /// **'Ermittlung'**
  String get phase_investigation;

  /// No description provided for @phase_council.
  ///
  /// In de, this message translates to:
  /// **'Beratung'**
  String get phase_council;

  /// No description provided for @phase_night.
  ///
  /// In de, this message translates to:
  /// **'Nacht'**
  String get phase_night;

  /// No description provided for @phase_accusation.
  ///
  /// In de, this message translates to:
  /// **'Anklage'**
  String get phase_accusation;

  /// No description provided for @phase_ending.
  ///
  /// In de, this message translates to:
  /// **'Abschluss'**
  String get phase_ending;

  /// No description provided for @hud_chapter.
  ///
  /// In de, this message translates to:
  /// **'Kapitel {n}/3'**
  String hud_chapter(int n);

  /// No description provided for @hud_notebook.
  ///
  /// In de, this message translates to:
  /// **'Notizbuch'**
  String get hud_notebook;

  /// No description provided for @hud_signals.
  ///
  /// In de, this message translates to:
  /// **'Signale'**
  String get hud_signals;

  /// No description provided for @hud_map.
  ///
  /// In de, this message translates to:
  /// **'Karte'**
  String get hud_map;

  /// No description provided for @hud_map_ping.
  ///
  /// In de, this message translates to:
  /// **'Tippe auf die Karte, um einen Ort zu markieren ({left} übrig).'**
  String hud_map_ping(int left);

  /// No description provided for @hud_map_no_ping.
  ///
  /// In de, this message translates to:
  /// **'Keine Markierung mehr in diesem Kapitel.'**
  String get hud_map_no_ping;

  /// No description provided for @hud_emotes.
  ///
  /// In de, this message translates to:
  /// **'Gesten'**
  String get hud_emotes;

  /// No description provided for @hud_quick_chat.
  ///
  /// In de, this message translates to:
  /// **'Schnellchat'**
  String get hud_quick_chat;

  /// No description provided for @hud_nerves.
  ///
  /// In de, this message translates to:
  /// **'Nerven'**
  String get hud_nerves;

  /// No description provided for @hud_ability_ready.
  ///
  /// In de, this message translates to:
  /// **'Bereit'**
  String get hud_ability_ready;

  /// No description provided for @hud_menu.
  ///
  /// In de, this message translates to:
  /// **'Menü'**
  String get hud_menu;

  /// No description provided for @hud_leave_title.
  ///
  /// In de, this message translates to:
  /// **'Fall verlassen?'**
  String get hud_leave_title;

  /// No description provided for @hud_leave_text.
  ///
  /// In de, this message translates to:
  /// **'Dein Fortschritt in diesem Fall geht verloren.'**
  String get hud_leave_text;

  /// No description provided for @hud_leave_confirm.
  ///
  /// In de, this message translates to:
  /// **'Verlassen'**
  String get hud_leave_confirm;

  /// No description provided for @hud_disconnected.
  ///
  /// In de, this message translates to:
  /// **'Verbindung unterbrochen, verbinde neu …'**
  String get hud_disconnected;

  /// No description provided for @hud_inventory_empty.
  ///
  /// In de, this message translates to:
  /// **'Leerer Slot'**
  String get hud_inventory_empty;

  /// No description provided for @toast_clue_found.
  ///
  /// In de, this message translates to:
  /// **'Hinweis gefunden: {clue}'**
  String toast_clue_found(String clue);

  /// No description provided for @toast_hotspot_empty.
  ///
  /// In de, this message translates to:
  /// **'{player} war schneller, hier ist nichts mehr.'**
  String toast_hotspot_empty(String player);

  /// No description provided for @toast_nothing_found.
  ///
  /// In de, this message translates to:
  /// **'Nichts gefunden: {place}'**
  String toast_nothing_found(String place);

  /// No description provided for @toast_clue_shared_me.
  ///
  /// In de, this message translates to:
  /// **'An die Beweiswand gepinnt: {clue}'**
  String toast_clue_shared_me(String clue);

  /// No description provided for @toast_clue_shared.
  ///
  /// In de, this message translates to:
  /// **'{player} hat einen Hinweis geteilt: {clue}'**
  String toast_clue_shared(String player, String clue);

  /// No description provided for @toast_clue_evolved.
  ///
  /// In de, this message translates to:
  /// **'Neue Erkenntnis: {clue}'**
  String toast_clue_evolved(String clue);

  /// No description provided for @toast_clue_lost.
  ///
  /// In de, this message translates to:
  /// **'Der Schatten hat Notizen zerstört: {clue}'**
  String toast_clue_lost(String clue);

  /// No description provided for @toast_clue_lost_damaged.
  ///
  /// In de, this message translates to:
  /// **'Der Schatten hat {clue} beschädigt. Bring es noch einmal ins Labor.'**
  String toast_clue_lost_damaged(String clue);

  /// No description provided for @toast_clue_lost_stolen.
  ///
  /// In de, this message translates to:
  /// **'Der Schatten hat {clue} gestohlen. Die Spur ist noch an ihrer Quelle.'**
  String toast_clue_lost_stolen(String clue);

  /// No description provided for @toast_clues_faded.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{Eine Spur ist verblasst.} other{{count} Spuren sind verblasst.}}'**
  String toast_clues_faded(int count);

  /// No description provided for @toast_combo.
  ///
  /// In de, this message translates to:
  /// **'Schlussfolgerung: {combo}'**
  String toast_combo(String combo);

  /// No description provided for @toast_combo_fail.
  ///
  /// In de, this message translates to:
  /// **'Das passt nicht zusammen.'**
  String get toast_combo_fail;

  /// No description provided for @toast_refused_silenced.
  ///
  /// In de, this message translates to:
  /// **'{npc} will nicht mit dir reden.'**
  String toast_refused_silenced(String npc);

  /// No description provided for @toast_refused_dead.
  ///
  /// In de, this message translates to:
  /// **'{npc} wird nie wieder sprechen.'**
  String toast_refused_dead(String npc);

  /// No description provided for @toast_refused_busy.
  ///
  /// In de, this message translates to:
  /// **'{npc} spricht gerade mit jemand anderem.'**
  String toast_refused_busy(String npc);

  /// No description provided for @accuse_contradicted.
  ///
  /// In de, this message translates to:
  /// **'Widerspruch aufgedeckt'**
  String get accuse_contradicted;

  /// No description provided for @toast_contradiction.
  ///
  /// In de, this message translates to:
  /// **'Widerspruch! {npc} hat gelogen. Beweisstärke +1'**
  String toast_contradiction(String npc);

  /// No description provided for @toast_effect_on.
  ///
  /// In de, this message translates to:
  /// **'{effect}: {desc}'**
  String toast_effect_on(String effect, String desc);

  /// No description provided for @toast_effect_off.
  ///
  /// In de, this message translates to:
  /// **'{effect} lässt nach.'**
  String toast_effect_off(String effect);

  /// No description provided for @toast_attacked_me.
  ///
  /// In de, this message translates to:
  /// **'Du wurdest angegriffen!'**
  String get toast_attacked_me;

  /// No description provided for @toast_attacked.
  ///
  /// In de, this message translates to:
  /// **'{player} wurde angegriffen!'**
  String toast_attacked(String player);

  /// No description provided for @toast_downed_me.
  ///
  /// In de, this message translates to:
  /// **'Du bist niedergeschlagen!'**
  String get toast_downed_me;

  /// No description provided for @toast_downed.
  ///
  /// In de, this message translates to:
  /// **'{player} liegt am Boden, hilf!'**
  String toast_downed(String player);

  /// No description provided for @toast_revived.
  ///
  /// In de, this message translates to:
  /// **'{by} hat {player} wiederbelebt.'**
  String toast_revived(String by, String player);

  /// No description provided for @toast_revived_me.
  ///
  /// In de, this message translates to:
  /// **'{by} hat dich gerettet!'**
  String toast_revived_me(String by);

  /// No description provided for @toast_died.
  ///
  /// In de, this message translates to:
  /// **'Der Schatten hat {player} getötet.'**
  String toast_died(String player);

  /// No description provided for @toast_died_me.
  ///
  /// In de, this message translates to:
  /// **'Du bist gestorben … aber noch nicht fort.'**
  String get toast_died_me;

  /// No description provided for @toast_npc_killed.
  ///
  /// In de, this message translates to:
  /// **'Der Schatten hat {npc} getötet.'**
  String toast_npc_killed(String npc);

  /// No description provided for @toast_repelled_group.
  ///
  /// In de, this message translates to:
  /// **'Gemeinsam habt ihr den Schatten vertrieben!'**
  String get toast_repelled_group;

  /// No description provided for @toast_repelled_scare.
  ///
  /// In de, this message translates to:
  /// **'{player} hat den Schatten verscheucht!'**
  String toast_repelled_scare(String player);

  /// No description provided for @toast_repelled_flare.
  ///
  /// In de, this message translates to:
  /// **'Leuchtfackel! Der Schatten flieht.'**
  String get toast_repelled_flare;

  /// No description provided for @toast_shadow_near.
  ///
  /// In de, this message translates to:
  /// **'Etwas ist ganz nah …'**
  String get toast_shadow_near;

  /// No description provided for @toast_lead_chosen.
  ///
  /// In de, this message translates to:
  /// **'Spur gewählt: {lead}'**
  String toast_lead_chosen(String lead);

  /// No description provided for @toast_ping.
  ///
  /// In de, this message translates to:
  /// **'{player} hat einen Ort markiert.'**
  String toast_ping(String player);

  /// No description provided for @toast_signal.
  ///
  /// In de, this message translates to:
  /// **'{player}: {text}'**
  String toast_signal(String player, String text);

  /// No description provided for @toast_item_picked.
  ///
  /// In de, this message translates to:
  /// **'Eingesteckt: {item}'**
  String toast_item_picked(String item);

  /// No description provided for @toast_item_used_me.
  ///
  /// In de, this message translates to:
  /// **'{item} benutzt.'**
  String toast_item_used_me(String item);

  /// No description provided for @toast_item_used.
  ///
  /// In de, this message translates to:
  /// **'{player} benutzt: {item}'**
  String toast_item_used(String player, String item);

  /// No description provided for @toast_ability_me.
  ///
  /// In de, this message translates to:
  /// **'{ability} aktiviert.'**
  String toast_ability_me(String ability);

  /// No description provided for @toast_ability.
  ///
  /// In de, this message translates to:
  /// **'{player} nutzt {ability}.'**
  String toast_ability(String player, String ability);

  /// No description provided for @toast_sources.
  ///
  /// In de, this message translates to:
  /// **'Quelle markiert: {place}'**
  String toast_sources(String place);

  /// No description provided for @toast_lab_done.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =0{Labor: nichts zu analysieren.} =1{Labor: ein Hinweis analysiert.} other{Labor: {count} Hinweise analysiert.}}'**
  String toast_lab_done(int count);

  /// No description provided for @toast_hidden.
  ///
  /// In de, this message translates to:
  /// **'Du versteckst dich.'**
  String get toast_hidden;

  /// No description provided for @toast_unhidden.
  ///
  /// In de, this message translates to:
  /// **'Du verlässt das Versteck.'**
  String get toast_unhidden;

  /// No description provided for @toast_phase.
  ///
  /// In de, this message translates to:
  /// **'{phase} · Kapitel {chapter}'**
  String toast_phase(String phase, int chapter);

  /// No description provided for @intro_ready.
  ///
  /// In de, this message translates to:
  /// **'Bereit'**
  String get intro_ready;

  /// No description provided for @intro_waiting.
  ///
  /// In de, this message translates to:
  /// **'Warte auf die anderen …'**
  String get intro_waiting;

  /// No description provided for @intro_victim.
  ///
  /// In de, this message translates to:
  /// **'Das Opfer'**
  String get intro_victim;

  /// No description provided for @intro_tap_to_skip.
  ///
  /// In de, this message translates to:
  /// **'Tippen, um den Text sofort zu zeigen'**
  String get intro_tap_to_skip;

  /// No description provided for @notebook_title.
  ///
  /// In de, this message translates to:
  /// **'Notizbuch'**
  String get notebook_title;

  /// No description provided for @notebook_mine.
  ///
  /// In de, this message translates to:
  /// **'Meine Hinweise'**
  String get notebook_mine;

  /// No description provided for @notebook_board.
  ///
  /// In de, this message translates to:
  /// **'Beweiswand'**
  String get notebook_board;

  /// No description provided for @notebook_empty_mine.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Hinweise. Durchsuche Orte und befrage Verdächtige.'**
  String get notebook_empty_mine;

  /// No description provided for @notebook_empty_board.
  ///
  /// In de, this message translates to:
  /// **'Die Wand ist leer. Teile Hinweise, damit das ganze Team sie sieht.'**
  String get notebook_empty_board;

  /// No description provided for @notebook_share.
  ///
  /// In de, this message translates to:
  /// **'Teilen'**
  String get notebook_share;

  /// No description provided for @notebook_share_hint.
  ///
  /// In de, this message translates to:
  /// **'Ungeteilte Notizen sind nachts in Gefahr.'**
  String get notebook_share_hint;

  /// No description provided for @notebook_combine.
  ///
  /// In de, this message translates to:
  /// **'Kombinieren'**
  String get notebook_combine;

  /// No description provided for @notebook_combine_hint.
  ///
  /// In de, this message translates to:
  /// **'Wähle zwei Hinweise, die zusammenpassen.'**
  String get notebook_combine_hint;

  /// No description provided for @notebook_combine_hint_second.
  ///
  /// In de, this message translates to:
  /// **'Und jetzt den zweiten Hinweis.'**
  String get notebook_combine_hint_second;

  /// No description provided for @notebook_deductions.
  ///
  /// In de, this message translates to:
  /// **'Schlussfolgerungen'**
  String get notebook_deductions;

  /// No description provided for @notebook_strength.
  ///
  /// In de, this message translates to:
  /// **'Beweisstärke'**
  String get notebook_strength;

  /// No description provided for @notebook_strength_hint.
  ///
  /// In de, this message translates to:
  /// **'Überführt ab {solid}, lückenlos ab {perfect}.'**
  String notebook_strength_hint(int solid, int perfect);

  /// No description provided for @notebook_contradictions.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =0{Keine Widersprüche} =1{1 Widerspruch} other{{count} Widersprüche}}'**
  String notebook_contradictions(int count);

  /// No description provided for @clue_kind_trait.
  ///
  /// In de, this message translates to:
  /// **'Merkmal'**
  String get clue_kind_trait;

  /// No description provided for @clue_kind_motive.
  ///
  /// In de, this message translates to:
  /// **'Motiv'**
  String get clue_kind_motive;

  /// No description provided for @clue_kind_weapon.
  ///
  /// In de, this message translates to:
  /// **'Tatwaffe'**
  String get clue_kind_weapon;

  /// No description provided for @clue_kind_alibi.
  ///
  /// In de, this message translates to:
  /// **'Alibi'**
  String get clue_kind_alibi;

  /// No description provided for @clue_kind_story.
  ///
  /// In de, this message translates to:
  /// **'Notiz'**
  String get clue_kind_story;

  /// No description provided for @clue_kind_sighting.
  ///
  /// In de, this message translates to:
  /// **'Sichtung'**
  String get clue_kind_sighting;

  /// No description provided for @clue_kind_other.
  ///
  /// In de, this message translates to:
  /// **'Hinweis'**
  String get clue_kind_other;

  /// No description provided for @clue_pending_lab.
  ///
  /// In de, this message translates to:
  /// **'Im Labor analysieren'**
  String get clue_pending_lab;

  /// No description provided for @clue_pending_time.
  ///
  /// In de, this message translates to:
  /// **'Ergebnis in Kapitel {chapter}'**
  String clue_pending_time(int chapter);

  /// No description provided for @clue_sighting_title.
  ///
  /// In de, this message translates to:
  /// **'Sichtung'**
  String get clue_sighting_title;

  /// No description provided for @clue_sighting.
  ///
  /// In de, this message translates to:
  /// **'Sichtung: {trait}, {value}'**
  String clue_sighting(String trait, String value);

  /// No description provided for @clue_found_by.
  ///
  /// In de, this message translates to:
  /// **'gefunden von {player}'**
  String clue_found_by(String player);

  /// No description provided for @clue_shared_by.
  ///
  /// In de, this message translates to:
  /// **'geteilt von {player}'**
  String clue_shared_by(String player);

  /// No description provided for @clue_unknown.
  ///
  /// In de, this message translates to:
  /// **'Ein unleserlicher Zettel.'**
  String get clue_unknown;

  /// No description provided for @dialogue_topics.
  ///
  /// In de, this message translates to:
  /// **'Befragen'**
  String get dialogue_topics;

  /// No description provided for @ziel_durchsuchen.
  ///
  /// In de, this message translates to:
  /// **'Durchsuchen'**
  String get ziel_durchsuchen;

  /// No description provided for @ziel_analysieren.
  ///
  /// In de, this message translates to:
  /// **'Analysieren'**
  String get ziel_analysieren;

  /// No description provided for @ziel_verstecken.
  ///
  /// In de, this message translates to:
  /// **'Verstecken'**
  String get ziel_verstecken;

  /// No description provided for @ziel_rauskommen.
  ///
  /// In de, this message translates to:
  /// **'Rauskommen'**
  String get ziel_rauskommen;

  /// No description provided for @ziel_untersuchen.
  ///
  /// In de, this message translates to:
  /// **'Untersuchen'**
  String get ziel_untersuchen;

  /// No description provided for @ziel_spur.
  ///
  /// In de, this message translates to:
  /// **'Spur untersuchen'**
  String get ziel_spur;

  /// No description provided for @ziel_aufheben.
  ///
  /// In de, this message translates to:
  /// **'Aufheben'**
  String get ziel_aufheben;

  /// Knopf in der Spielwelt am Spieleabend, wenn nichts in Reichweite ist und mehrere Spuren zur Wahl stehen: Die Figur geht von selbst zur nächsten. Kurz halten
  ///
  /// In de, this message translates to:
  /// **'Zur nächsten Spur'**
  String get ziel_naechste_spur;

  /// Knopf in der Spielwelt, wenn nichts in Reichweite ist: Die Figur geht von selbst zum goldenen Zeichen. Kurz halten
  ///
  /// In de, this message translates to:
  /// **'Zum Ziel'**
  String get ziel_zum_ziel;

  /// No description provided for @ziel_wiederbeleben.
  ///
  /// In de, this message translates to:
  /// **'Wiederbeleben'**
  String get ziel_wiederbeleben;

  /// No description provided for @topic_alibi.
  ///
  /// In de, this message translates to:
  /// **'Wo waren Sie zur Tatzeit?'**
  String get topic_alibi;

  /// No description provided for @topic_victim.
  ///
  /// In de, this message translates to:
  /// **'Was wissen Sie über das Opfer?'**
  String get topic_victim;

  /// No description provided for @topic_observation.
  ///
  /// In de, this message translates to:
  /// **'Ist Ihnen etwas aufgefallen?'**
  String get topic_observation;

  /// No description provided for @topic_rumor.
  ///
  /// In de, this message translates to:
  /// **'Was erzählt man sich?'**
  String get topic_rumor;

  /// No description provided for @topic_alibi_short.
  ///
  /// In de, this message translates to:
  /// **'Alibi'**
  String get topic_alibi_short;

  /// No description provided for @topic_victim_short.
  ///
  /// In de, this message translates to:
  /// **'Opfer'**
  String get topic_victim_short;

  /// No description provided for @topic_observation_short.
  ///
  /// In de, this message translates to:
  /// **'Beobachtung'**
  String get topic_observation_short;

  /// No description provided for @topic_rumor_short.
  ///
  /// In de, this message translates to:
  /// **'Gerüchte'**
  String get topic_rumor_short;

  /// No description provided for @dialogue_lie.
  ///
  /// In de, this message translates to:
  /// **'Lüge erkannt'**
  String get dialogue_lie;

  /// No description provided for @dialogue_present.
  ///
  /// In de, this message translates to:
  /// **'Beweis vorlegen'**
  String get dialogue_present;

  /// No description provided for @dialogue_present_title.
  ///
  /// In de, this message translates to:
  /// **'Welchen Beweis legst du vor?'**
  String get dialogue_present_title;

  /// No description provided for @dialogue_present_empty.
  ///
  /// In de, this message translates to:
  /// **'Du hast noch nichts in der Hand.'**
  String get dialogue_present_empty;

  /// No description provided for @dialogue_reaction_nervous.
  ///
  /// In de, this message translates to:
  /// **'wirkt nervös'**
  String get dialogue_reaction_nervous;

  /// No description provided for @dialogue_reaction_annoyed.
  ///
  /// In de, this message translates to:
  /// **'reagiert gereizt'**
  String get dialogue_reaction_annoyed;

  /// No description provided for @dialogue_reaction_neutral.
  ///
  /// In de, this message translates to:
  /// **'zeigt keine Regung.'**
  String get dialogue_reaction_neutral;

  /// No description provided for @dialogue_heard.
  ///
  /// In de, this message translates to:
  /// **'schon gehört'**
  String get dialogue_heard;

  /// No description provided for @dialogue_heard_team.
  ///
  /// In de, this message translates to:
  /// **'Team hat gefragt'**
  String get dialogue_heard_team;

  /// No description provided for @dialogue_team_note.
  ///
  /// In de, this message translates to:
  /// **'Dein Team hat {name} schon befragt ({topics}). Frag selbst nach, um die Antworten zu hören.'**
  String dialogue_team_note(String name, String topics);

  /// No description provided for @dialogue_new_clue.
  ///
  /// In de, this message translates to:
  /// **'Neuer Hinweis: {clue}'**
  String dialogue_new_clue(String clue);

  /// No description provided for @dialogue_profile.
  ///
  /// In de, this message translates to:
  /// **'Steckbrief'**
  String get dialogue_profile;

  /// No description provided for @dialogue_presented.
  ///
  /// In de, this message translates to:
  /// **'Du legst vor: {clue}'**
  String dialogue_presented(String clue);

  /// No description provided for @council_title.
  ///
  /// In de, this message translates to:
  /// **'Beratung'**
  String get council_title;

  /// No description provided for @council_subtitle.
  ///
  /// In de, this message translates to:
  /// **'Welcher Spur folgt ihr als Nächstes?'**
  String get council_subtitle;

  /// No description provided for @council_vote.
  ///
  /// In de, this message translates to:
  /// **'Dafür stimmen'**
  String get council_vote;

  /// No description provided for @council_your_vote.
  ///
  /// In de, this message translates to:
  /// **'Deine Stimme'**
  String get council_your_vote;

  /// No description provided for @council_no_leads.
  ///
  /// In de, this message translates to:
  /// **'Keine offenen Spuren. Die Nacht kommt trotzdem.'**
  String get council_no_leads;

  /// No description provided for @council_chosen.
  ///
  /// In de, this message translates to:
  /// **'Bisher verfolgt'**
  String get council_chosen;

  /// No description provided for @council_from_combo.
  ///
  /// In de, this message translates to:
  /// **'Aus einer Schlussfolgerung'**
  String get council_from_combo;

  /// No description provided for @night_title.
  ///
  /// In de, this message translates to:
  /// **'Die Nacht bricht herein'**
  String get night_title;

  /// No description provided for @night_hint.
  ///
  /// In de, this message translates to:
  /// **'Bleibt zusammen. Licht schützt.'**
  String get night_hint;

  /// No description provided for @downed_title.
  ///
  /// In de, this message translates to:
  /// **'Niedergeschlagen'**
  String get downed_title;

  /// No description provided for @downed_text.
  ///
  /// In de, this message translates to:
  /// **'Ein Teammitglied muss dich wiederbeleben, bevor die Zeit abläuft.'**
  String get downed_text;

  /// No description provided for @downed_help.
  ///
  /// In de, this message translates to:
  /// **'Hilfe rufen'**
  String get downed_help;

  /// No description provided for @downed_seconds.
  ///
  /// In de, this message translates to:
  /// **'{s} s'**
  String downed_seconds(int s);

  /// No description provided for @ghost_title.
  ///
  /// In de, this message translates to:
  /// **'Du bist ein Geist'**
  String get ghost_title;

  /// No description provided for @ghost_text.
  ///
  /// In de, this message translates to:
  /// **'Finde Echo-Spuren, nur du kannst sie sehen. Du hast einen Spuk-Ping.'**
  String get ghost_text;

  /// No description provided for @accuse_title.
  ///
  /// In de, this message translates to:
  /// **'Die Anklage'**
  String get accuse_title;

  /// No description provided for @accuse_subtitle.
  ///
  /// In de, this message translates to:
  /// **'Wer war es, warum und womit?'**
  String get accuse_subtitle;

  /// No description provided for @accuse_who.
  ///
  /// In de, this message translates to:
  /// **'Täter'**
  String get accuse_who;

  /// No description provided for @accuse_why.
  ///
  /// In de, this message translates to:
  /// **'Motiv'**
  String get accuse_why;

  /// No description provided for @accuse_how.
  ///
  /// In de, this message translates to:
  /// **'Tatwaffe'**
  String get accuse_how;

  /// No description provided for @accuse_optional.
  ///
  /// In de, this message translates to:
  /// **'freiwillig, stärkt das Urteil'**
  String get accuse_optional;

  /// No description provided for @accuse_submit.
  ///
  /// In de, this message translates to:
  /// **'Anklage erheben'**
  String get accuse_submit;

  /// No description provided for @accuse_update.
  ///
  /// In de, this message translates to:
  /// **'Anklage ändern'**
  String get accuse_update;

  /// No description provided for @accuse_submitted.
  ///
  /// In de, this message translates to:
  /// **'Deine Anklage liegt vor. Ihr könnt sie bis zum Ende ändern.'**
  String get accuse_submitted;

  /// No description provided for @accuse_pick_culprit.
  ///
  /// In de, this message translates to:
  /// **'Wähle zuerst einen Täter.'**
  String get accuse_pick_culprit;

  /// No description provided for @accuse_open_notebook.
  ///
  /// In de, this message translates to:
  /// **'Beweise ansehen'**
  String get accuse_open_notebook;

  /// No description provided for @accuse_dead.
  ///
  /// In de, this message translates to:
  /// **'tot'**
  String get accuse_dead;

  /// No description provided for @ending_case_closed.
  ///
  /// In de, this message translates to:
  /// **'Akte geschlossen'**
  String get ending_case_closed;

  /// No description provided for @ending_truth.
  ///
  /// In de, this message translates to:
  /// **'Die Wahrheit'**
  String get ending_truth;

  /// No description provided for @ending_accusation.
  ///
  /// In de, this message translates to:
  /// **'Eure Anklage'**
  String get ending_accusation;

  /// No description provided for @ending_resolution.
  ///
  /// In de, this message translates to:
  /// **'Auflösung'**
  String get ending_resolution;

  /// No description provided for @ending_culprit.
  ///
  /// In de, this message translates to:
  /// **'Täter'**
  String get ending_culprit;

  /// No description provided for @ending_motive.
  ///
  /// In de, this message translates to:
  /// **'Motiv'**
  String get ending_motive;

  /// No description provided for @ending_weapon.
  ///
  /// In de, this message translates to:
  /// **'Waffe'**
  String get ending_weapon;

  /// No description provided for @ending_none.
  ///
  /// In de, this message translates to:
  /// **'—'**
  String get ending_none;

  /// No description provided for @ending_strength.
  ///
  /// In de, this message translates to:
  /// **'Beweisstärke'**
  String get ending_strength;

  /// No description provided for @ending_team.
  ///
  /// In de, this message translates to:
  /// **'Das Team'**
  String get ending_team;

  /// No description provided for @ending_epilogue.
  ///
  /// In de, this message translates to:
  /// **'Epilog'**
  String get ending_epilogue;

  /// No description provided for @ending_secret.
  ///
  /// In de, this message translates to:
  /// **'Geheimes Ende'**
  String get ending_secret;

  /// No description provided for @ending_awards.
  ///
  /// In de, this message translates to:
  /// **'Auszeichnungen'**
  String get ending_awards;

  /// No description provided for @ending_no_awards.
  ///
  /// In de, this message translates to:
  /// **'Diesmal keine Auszeichnungen.'**
  String get ending_no_awards;

  /// No description provided for @ending_xp.
  ///
  /// In de, this message translates to:
  /// **'Erfahrung'**
  String get ending_xp;

  /// No description provided for @ending_rank_up.
  ///
  /// In de, this message translates to:
  /// **'Beförderung: {rank}!'**
  String ending_rank_up(String rank);

  /// No description provided for @ending_unlocked.
  ///
  /// In de, this message translates to:
  /// **'Freigeschaltet'**
  String get ending_unlocked;

  /// No description provided for @ending_achievement.
  ///
  /// In de, this message translates to:
  /// **'Erfolg errungen'**
  String get ending_achievement;

  /// No description provided for @ending_new_ending.
  ///
  /// In de, this message translates to:
  /// **'Neues Ende entdeckt!'**
  String get ending_new_ending;

  /// No description provided for @ending_known_ending.
  ///
  /// In de, this message translates to:
  /// **'Dieses Ende kennst du bereits.'**
  String get ending_known_ending;

  /// No description provided for @ending_collection_count.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Ende in deiner Sammlung} other{{count} Enden in deiner Sammlung}}'**
  String ending_collection_count(int count);

  /// No description provided for @ending_new_case.
  ///
  /// In de, this message translates to:
  /// **'Neuer Fall'**
  String get ending_new_case;

  /// No description provided for @ending_hub.
  ///
  /// In de, this message translates to:
  /// **'Zum Hub'**
  String get ending_hub;

  /// No description provided for @ending_rematch.
  ///
  /// In de, this message translates to:
  /// **'Neuer Fall in diesem Raum'**
  String get ending_rematch;

  /// No description provided for @ending_rematch_title.
  ///
  /// In de, this message translates to:
  /// **'Welcher Fall als Nächstes?'**
  String get ending_rematch_title;

  /// No description provided for @ending_rematch_text.
  ///
  /// In de, this message translates to:
  /// **'Alle im Raum ermitteln gemeinsam weiter.'**
  String get ending_rematch_text;

  /// No description provided for @ending_wait_host.
  ///
  /// In de, this message translates to:
  /// **'Der Gastgeber kann einen neuen Fall in diesem Raum starten.'**
  String get ending_wait_host;

  /// No description provided for @ending_survivors.
  ///
  /// In de, this message translates to:
  /// **'Überlebende: {names}'**
  String ending_survivors(String names);

  /// No description provided for @ending_daily_bonus.
  ///
  /// In de, this message translates to:
  /// **'Fall des Tages'**
  String get ending_daily_bonus;

  /// No description provided for @ending_streak.
  ///
  /// In de, this message translates to:
  /// **'Serie'**
  String get ending_streak;

  /// No description provided for @verdict_stamp_perfect.
  ///
  /// In de, this message translates to:
  /// **'Lückenlos'**
  String get verdict_stamp_perfect;

  /// No description provided for @verdict_stamp_solid.
  ///
  /// In de, this message translates to:
  /// **'Gelöst'**
  String get verdict_stamp_solid;

  /// No description provided for @verdict_stamp_partial.
  ///
  /// In de, this message translates to:
  /// **'Knapp'**
  String get verdict_stamp_partial;

  /// No description provided for @verdict_stamp_wrong.
  ///
  /// In de, this message translates to:
  /// **'Fehlurteil'**
  String get verdict_stamp_wrong;

  /// No description provided for @verdict_stamp_unsolved.
  ///
  /// In de, this message translates to:
  /// **'Ungelöst'**
  String get verdict_stamp_unsolved;

  /// No description provided for @team_all.
  ///
  /// In de, this message translates to:
  /// **'Alle überlebt'**
  String get team_all;

  /// No description provided for @team_some.
  ///
  /// In de, this message translates to:
  /// **'Mit Verlusten'**
  String get team_some;

  /// No description provided for @team_lone.
  ///
  /// In de, this message translates to:
  /// **'Einer blieb'**
  String get team_lone;

  /// No description provided for @team_none.
  ///
  /// In de, this message translates to:
  /// **'Keiner überlebte'**
  String get team_none;

  /// No description provided for @collection_title.
  ///
  /// In de, this message translates to:
  /// **'Sammlung'**
  String get collection_title;

  /// No description provided for @collection_endings.
  ///
  /// In de, this message translates to:
  /// **'Enden'**
  String get collection_endings;

  /// No description provided for @collection_achievements.
  ///
  /// In de, this message translates to:
  /// **'Erfolge'**
  String get collection_achievements;

  /// No description provided for @collection_discovered.
  ///
  /// In de, this message translates to:
  /// **'{count} entdeckt'**
  String collection_discovered(int count);

  /// No description provided for @collection_no_endings.
  ///
  /// In de, this message translates to:
  /// **'Noch kein Ende entdeckt. Löse diese Akte!'**
  String get collection_no_endings;

  /// No description provided for @collection_grid.
  ///
  /// In de, this message translates to:
  /// **'Urteil × Team'**
  String get collection_grid;

  /// No description provided for @collection_secret.
  ///
  /// In de, this message translates to:
  /// **'Geheimnis'**
  String get collection_secret;

  /// No description provided for @collection_achievements_count.
  ///
  /// In de, this message translates to:
  /// **'{done} von {total} errungen'**
  String collection_achievements_count(int done, int total);

  /// No description provided for @profile_title.
  ///
  /// In de, this message translates to:
  /// **'Profil'**
  String get profile_title;

  /// No description provided for @profile_record.
  ///
  /// In de, this message translates to:
  /// **'Dienstakte'**
  String get profile_record;

  /// No description provided for @profile_classes.
  ///
  /// In de, this message translates to:
  /// **'Klassen'**
  String get profile_classes;

  /// No description provided for @profile_hats.
  ///
  /// In de, this message translates to:
  /// **'Hüte'**
  String get profile_hats;

  /// No description provided for @profile_coats.
  ///
  /// In de, this message translates to:
  /// **'Mäntel'**
  String get profile_coats;

  /// No description provided for @profile_next_rank.
  ///
  /// In de, this message translates to:
  /// **'Nächster Rang: {rank}'**
  String profile_next_rank(String rank);

  /// No description provided for @stat_cases.
  ///
  /// In de, this message translates to:
  /// **'Fälle'**
  String get stat_cases;

  /// No description provided for @stat_solved.
  ///
  /// In de, this message translates to:
  /// **'Gelöst'**
  String get stat_solved;

  /// No description provided for @stat_perfect.
  ///
  /// In de, this message translates to:
  /// **'Lückenlos'**
  String get stat_perfect;

  /// No description provided for @stat_revives.
  ///
  /// In de, this message translates to:
  /// **'Rettungen'**
  String get stat_revives;

  /// No description provided for @stat_combos.
  ///
  /// In de, this message translates to:
  /// **'Kombinationen'**
  String get stat_combos;

  /// No description provided for @stat_best_streak.
  ///
  /// In de, this message translates to:
  /// **'Beste Serie'**
  String get stat_best_streak;

  /// No description provided for @stat_abende.
  ///
  /// In de, this message translates to:
  /// **'Abende'**
  String get stat_abende;

  /// No description provided for @stat_akten.
  ///
  /// In de, this message translates to:
  /// **'Akten'**
  String get stat_akten;

  /// No description provided for @stat_enden.
  ///
  /// In de, this message translates to:
  /// **'Enden'**
  String get stat_enden;

  /// No description provided for @stat_karten.
  ///
  /// In de, this message translates to:
  /// **'Karten'**
  String get stat_karten;

  /// No description provided for @ach_geloest3.
  ///
  /// In de, this message translates to:
  /// **'Drei Treffer'**
  String get ach_geloest3;

  /// No description provided for @ach_geloest3_desc.
  ///
  /// In de, this message translates to:
  /// **'Überführe an drei Abenden die richtige Person.'**
  String get ach_geloest3_desc;

  /// No description provided for @ach_justizirrtum.
  ///
  /// In de, this message translates to:
  /// **'Auch Kommissare irren'**
  String get ach_justizirrtum;

  /// No description provided for @ach_justizirrtum_desc.
  ///
  /// In de, this message translates to:
  /// **'Klage die falsche Person an.'**
  String get ach_justizirrtum_desc;

  /// No description provided for @ach_abstecher.
  ///
  /// In de, this message translates to:
  /// **'Umwege lohnen sich'**
  String get ach_abstecher;

  /// No description provided for @ach_abstecher_desc.
  ///
  /// In de, this message translates to:
  /// **'Bring von einem Abstecher etwas mit.'**
  String get ach_abstecher_desc;

  /// No description provided for @ach_solo.
  ///
  /// In de, this message translates to:
  /// **'Einzelgänger'**
  String get ach_solo;

  /// No description provided for @ach_solo_desc.
  ///
  /// In de, this message translates to:
  /// **'Schließe einen Abend ganz allein ab.'**
  String get ach_solo_desc;

  /// No description provided for @ach_lang.
  ///
  /// In de, this message translates to:
  /// **'Lange Nacht'**
  String get ach_lang;

  /// No description provided for @ach_lang_desc.
  ///
  /// In de, this message translates to:
  /// **'Spiele einen langen Abend bis zum Schluss.'**
  String get ach_lang_desc;

  /// No description provided for @ach_alle_enden.
  ///
  /// In de, this message translates to:
  /// **'Jedes Ende einmal'**
  String get ach_alle_enden;

  /// No description provided for @ach_alle_enden_desc.
  ///
  /// In de, this message translates to:
  /// **'Erreiche in einer Akte alle vier Enden.'**
  String get ach_alle_enden_desc;

  /// No description provided for @ach_karten25.
  ///
  /// In de, this message translates to:
  /// **'Dickes Sammelalbum'**
  String get ach_karten25;

  /// No description provided for @ach_karten25_desc.
  ///
  /// In de, this message translates to:
  /// **'Sammle 25 verschiedene Karten.'**
  String get ach_karten25_desc;

  /// No description provided for @ach_abende10.
  ///
  /// In de, this message translates to:
  /// **'Stammkundschaft'**
  String get ach_abende10;

  /// No description provided for @ach_abende10_desc.
  ///
  /// In de, this message translates to:
  /// **'Schließe zehn Abende ab.'**
  String get ach_abende10_desc;

  /// No description provided for @ach_first_case.
  ///
  /// In de, this message translates to:
  /// **'Erste Akte'**
  String get ach_first_case;

  /// No description provided for @ach_first_case_desc.
  ///
  /// In de, this message translates to:
  /// **'Schließe deinen ersten Fall ab.'**
  String get ach_first_case_desc;

  /// No description provided for @ach_perfect.
  ///
  /// In de, this message translates to:
  /// **'Lückenlos'**
  String get ach_perfect;

  /// No description provided for @ach_perfect_desc.
  ///
  /// In de, this message translates to:
  /// **'Erreiche ein perfektes Urteil.'**
  String get ach_perfect_desc;

  /// No description provided for @ach_all_survived.
  ///
  /// In de, this message translates to:
  /// **'Keiner bleibt zurück'**
  String get ach_all_survived;

  /// No description provided for @ach_all_survived_desc.
  ///
  /// In de, this message translates to:
  /// **'Alle Ermittler überleben einen Fall.'**
  String get ach_all_survived_desc;

  /// No description provided for @ach_revive3.
  ///
  /// In de, this message translates to:
  /// **'Schutzengel'**
  String get ach_revive3;

  /// No description provided for @ach_revive3_desc.
  ///
  /// In de, this message translates to:
  /// **'Belebe insgesamt drei Kollegen wieder.'**
  String get ach_revive3_desc;

  /// No description provided for @ach_secret.
  ///
  /// In de, this message translates to:
  /// **'Das Geheimnis'**
  String get ach_secret;

  /// No description provided for @ach_secret_desc.
  ///
  /// In de, this message translates to:
  /// **'Entdecke ein geheimes Ende.'**
  String get ach_secret_desc;

  /// No description provided for @ach_all_scenarios.
  ///
  /// In de, this message translates to:
  /// **'Alle Akten geschlossen'**
  String get ach_all_scenarios;

  /// No description provided for @ach_all_scenarios_desc.
  ///
  /// In de, this message translates to:
  /// **'Löse jede Akte mindestens einmal.'**
  String get ach_all_scenarios_desc;

  /// No description provided for @ach_streak5.
  ///
  /// In de, this message translates to:
  /// **'Stammgast im Präsidium'**
  String get ach_streak5;

  /// No description provided for @ach_streak5_desc.
  ///
  /// In de, this message translates to:
  /// **'Ermittle fünf Tage in Folge.'**
  String get ach_streak5_desc;

  /// No description provided for @ach_ghost_helper.
  ///
  /// In de, this message translates to:
  /// **'Stimme aus dem Jenseits'**
  String get ach_ghost_helper;

  /// No description provided for @ach_ghost_helper_desc.
  ///
  /// In de, this message translates to:
  /// **'Hilf deinem Team als Geist.'**
  String get ach_ghost_helper_desc;

  /// No description provided for @ach_online.
  ///
  /// In de, this message translates to:
  /// **'Im Team'**
  String get ach_online;

  /// No description provided for @ach_online_desc.
  ///
  /// In de, this message translates to:
  /// **'Spiele einen Fall online.'**
  String get ach_online_desc;

  /// No description provided for @ach_combos10.
  ///
  /// In de, this message translates to:
  /// **'Meisterkombinierer'**
  String get ach_combos10;

  /// No description provided for @ach_combos10_desc.
  ///
  /// In de, this message translates to:
  /// **'Ziehe insgesamt zehn Schlussfolgerungen.'**
  String get ach_combos10_desc;

  /// No description provided for @error_unknown_scenario.
  ///
  /// In de, this message translates to:
  /// **'Diese Akte ist unbekannt.'**
  String get error_unknown_scenario;

  /// No description provided for @error_nothing_to_analyze.
  ///
  /// In de, this message translates to:
  /// **'Nichts zu analysieren. Bring ungeklärte Hinweise mit.'**
  String get error_nothing_to_analyze;

  /// No description provided for @error_nothing_to_scare.
  ///
  /// In de, this message translates to:
  /// **'Hier ist nichts, das man verscheuchen könnte.'**
  String get error_nothing_to_scare;

  /// No description provided for @error_nothing_left.
  ///
  /// In de, this message translates to:
  /// **'Hier ist nichts mehr zu holen.'**
  String get error_nothing_left;

  /// No description provided for @error_nothing_to_heal.
  ///
  /// In de, this message translates to:
  /// **'Niemand in der Nähe braucht Hilfe.'**
  String get error_nothing_to_heal;

  /// No description provided for @error_not_needed.
  ///
  /// In de, this message translates to:
  /// **'Das brauchst du gerade nicht.'**
  String get error_not_needed;

  /// No description provided for @error_no_pings.
  ///
  /// In de, this message translates to:
  /// **'Keine Markierung mehr in diesem Kapitel.'**
  String get error_no_pings;

  /// No description provided for @error_not_on_board.
  ///
  /// In de, this message translates to:
  /// **'Dieser Hinweis hängt nicht an der Beweiswand.'**
  String get error_not_on_board;

  /// No description provided for @item_trace.
  ///
  /// In de, this message translates to:
  /// **'Schattenspur'**
  String get item_trace;

  /// No description provided for @item_trace_desc.
  ///
  /// In de, this message translates to:
  /// **'Hier war der Schatten. Vielleicht hat er etwas verloren.'**
  String get item_trace_desc;

  /// No description provided for @toast_trace_search.
  ///
  /// In de, this message translates to:
  /// **'Du untersuchst die Spur des Schattens …'**
  String get toast_trace_search;

  /// No description provided for @toast_trace_nothing.
  ///
  /// In de, this message translates to:
  /// **'Nur Schlamm und Asche.'**
  String get toast_trace_nothing;

  /// No description provided for @toast_revived_dawn_me.
  ///
  /// In de, this message translates to:
  /// **'Im Morgengrauen findet man dich.'**
  String get toast_revived_dawn_me;

  /// No description provided for @toast_revived_dawn.
  ///
  /// In de, this message translates to:
  /// **'Im Morgengrauen wird {player} gefunden.'**
  String toast_revived_dawn(String player);

  /// No description provided for @dialogue_not_questioned.
  ///
  /// In de, this message translates to:
  /// **'Noch nicht befragt'**
  String get dialogue_not_questioned;

  /// No description provided for @dialogue_traits_hint.
  ///
  /// In de, this message translates to:
  /// **'Merkmale: Vergleiche sie mit deinen Hinweisen.'**
  String get dialogue_traits_hint;

  /// No description provided for @error_server_error.
  ///
  /// In de, this message translates to:
  /// **'Der Server hat ein Problem. Versuch es gleich noch einmal.'**
  String get error_server_error;

  /// No description provided for @error_server_full.
  ///
  /// In de, this message translates to:
  /// **'Der Server ist gerade voll. Versuch es später erneut.'**
  String get error_server_full;

  /// No description provided for @error_timeout.
  ///
  /// In de, this message translates to:
  /// **'Der Server antwortet nicht.'**
  String get error_timeout;

  /// No description provided for @error_unreachable.
  ///
  /// In de, this message translates to:
  /// **'Der Server ist nicht erreichbar. Prüfe deine Verbindung.'**
  String get error_unreachable;

  /// No description provided for @error_replaced.
  ///
  /// In de, this message translates to:
  /// **'Du hast diesen Raum auf einem anderen Gerät betreten.'**
  String get error_replaced;

  /// No description provided for @error_bad_message.
  ///
  /// In de, this message translates to:
  /// **'Verbindungsfehler (ungültige Nachricht).'**
  String get error_bad_message;

  /// No description provided for @error_not_in_room.
  ///
  /// In de, this message translates to:
  /// **'Du bist nicht mehr in diesem Raum.'**
  String get error_not_in_room;

  /// No description provided for @error_protocol.
  ///
  /// In de, this message translates to:
  /// **'Diese App-Version passt nicht zum Server.'**
  String get error_protocol;

  /// No description provided for @error_room_lost.
  ///
  /// In de, this message translates to:
  /// **'Der Raum ist verloren gegangen.'**
  String get error_room_lost;

  /// No description provided for @party_zug_auftakt.
  ///
  /// In de, this message translates to:
  /// **'Die Lupe bereitlegen'**
  String get party_zug_auftakt;

  /// No description provided for @party_zug_auftakt_hinweis.
  ///
  /// In de, this message translates to:
  /// **'Eine kleine Probe, bevor die Ermittlung beginnt. Kein Hinweis, keine Wertung, keine Nachtminuten.'**
  String get party_zug_auftakt_hinweis;

  /// No description provided for @party_zug_auftakt_fertig.
  ///
  /// In de, this message translates to:
  /// **'Bereit für die Ermittlung'**
  String get party_zug_auftakt_fertig;

  /// No description provided for @party_zug_auftakt_weiter.
  ///
  /// In de, this message translates to:
  /// **'Zur ersten Entscheidung'**
  String get party_zug_auftakt_weiter;

  /// No description provided for @party_zug_weg.
  ///
  /// In de, this message translates to:
  /// **'Unterwegs zum gewählten Ziel'**
  String get party_zug_weg;

  /// No description provided for @party_zug_suchen.
  ///
  /// In de, this message translates to:
  /// **'Die gewählte Stelle untersuchen'**
  String get party_zug_suchen;

  /// No description provided for @party_zug_befragen.
  ///
  /// In de, this message translates to:
  /// **'Das Gespräch führen'**
  String get party_zug_befragen;

  /// No description provided for @party_zug_umweg.
  ///
  /// In de, this message translates to:
  /// **'Ein anderer Zugang zur selben Quelle'**
  String get party_zug_umweg;

  /// No description provided for @party_zug_kurz.
  ///
  /// In de, this message translates to:
  /// **'Szene abkürzen'**
  String get party_zug_kurz;

  /// No description provided for @party_zug_blockiert.
  ///
  /// In de, this message translates to:
  /// **'Der Weg ist nicht erreichbar. Die Untersuchung bleibt offen.'**
  String get party_zug_blockiert;

  /// No description provided for @party_zug_nachtzeit.
  ///
  /// In de, this message translates to:
  /// **'{min} Nachtminuten übrig'**
  String party_zug_nachtzeit(String min);

  /// No description provided for @party_zug_marken.
  ///
  /// In de, this message translates to:
  /// **'Marken: {zahl}'**
  String party_zug_marken(String zahl);

  /// No description provided for @party_zug_gruendlich.
  ///
  /// In de, this message translates to:
  /// **'Gründlich suchen · +2 auf den Wurf · 2 Nachtminuten mehr'**
  String get party_zug_gruendlich;

  /// No description provided for @party_zug_gruendlich_selbst.
  ///
  /// In de, this message translates to:
  /// **'Gründlich suchen · ein Tipp frei oder +2 auf den Wurf · 2 Nachtminuten mehr'**
  String get party_zug_gruendlich_selbst;

  /// No description provided for @party_zug_wuerfel.
  ///
  /// In de, this message translates to:
  /// **'Der Würfel'**
  String get party_zug_wuerfel;

  /// No description provided for @party_zug_pate.
  ///
  /// In de, this message translates to:
  /// **'Gib das Gerät an {name}, jetzt wird gewürfelt!'**
  String party_zug_pate(String name);

  /// No description provided for @party_zug_werfen.
  ///
  /// In de, this message translates to:
  /// **'Würfeln'**
  String get party_zug_werfen;

  /// No description provided for @party_zug_marke_einsetzen.
  ///
  /// In de, this message translates to:
  /// **'Eine Marke einsetzen · +1'**
  String get party_zug_marke_einsetzen;

  /// No description provided for @party_zug_marke_deckel.
  ///
  /// In de, this message translates to:
  /// **'Der Bonus liegt bereits bei +2. Keine Marke wird verbraucht.'**
  String get party_zug_marke_deckel;

  /// No description provided for @party_zug_chancen.
  ///
  /// In de, this message translates to:
  /// **'Vor dem Wurf · Bonus {mod}'**
  String party_zug_chancen(String mod);

  /// No description provided for @party_zug_garantie.
  ///
  /// In de, this message translates to:
  /// **'Pech-Garantie: Dieser Anlauf gelingt mindestens teilweise.'**
  String get party_zug_garantie;

  /// No description provided for @party_zug_garantie_kurz.
  ///
  /// In de, this message translates to:
  /// **'Garantie'**
  String get party_zug_garantie_kurz;

  /// No description provided for @party_zug_erfolg.
  ///
  /// In de, this message translates to:
  /// **'Erfolg'**
  String get party_zug_erfolg;

  /// No description provided for @party_zug_teilerfolg.
  ///
  /// In de, this message translates to:
  /// **'Teilerfolg'**
  String get party_zug_teilerfolg;

  /// No description provided for @party_zug_pech.
  ///
  /// In de, this message translates to:
  /// **'Pech'**
  String get party_zug_pech;

  /// No description provided for @party_zug_erfolg_folge.
  ///
  /// In de, this message translates to:
  /// **'Du bekommst den Fund und gewinnst 7 Nachtminuten.'**
  String get party_zug_erfolg_folge;

  /// No description provided for @party_zug_teilerfolg_folge.
  ///
  /// In de, this message translates to:
  /// **'Du bekommst den Fund. Zeit gewinnst du dabei nicht.'**
  String get party_zug_teilerfolg_folge;

  /// No description provided for @party_zug_pech_folge.
  ///
  /// In de, this message translates to:
  /// **'Bei Pech gibt es noch keinen Fund, aber eine Marke. Dann versuchst du es noch einmal oder nimmst einen Umweg.'**
  String get party_zug_pech_folge;

  /// No description provided for @party_zug_auftakt_folge.
  ///
  /// In de, this message translates to:
  /// **'Das ist nur ein Probewurf: Er bringt keinen Fund und kostet keine Zeit. Bei Pech bekommst du eine Marke.'**
  String get party_zug_auftakt_folge;

  /// No description provided for @party_zug_rechnung.
  ///
  /// In de, this message translates to:
  /// **'Gewürfelt: {a} und {b}, Bonus {mod}, zusammen {summe} · Anlauf {anlauf}'**
  String party_zug_rechnung(
    String a,
    String b,
    String mod,
    String summe,
    String anlauf,
  );

  /// No description provided for @party_zug_tischruf.
  ///
  /// In de, this message translates to:
  /// **'Tischruf: Wie geht es weiter?'**
  String get party_zug_tischruf;

  /// No description provided for @party_zug_pech_szene.
  ///
  /// In de, this message translates to:
  /// **'Dieser Versuch geht schief. Die Spur bleibt aber da, und zum Trost gibt es eine Marke.'**
  String get party_zug_pech_szene;

  /// No description provided for @party_zug_nochmal.
  ///
  /// In de, this message translates to:
  /// **'Nochmal · 3 Nachtminuten'**
  String get party_zug_nochmal;

  /// No description provided for @party_zug_umweg_knopf.
  ///
  /// In de, this message translates to:
  /// **'Umweg · 3 Nachtminuten'**
  String get party_zug_umweg_knopf;

  /// No description provided for @party_zug_fund_zeigen.
  ///
  /// In de, this message translates to:
  /// **'Fund ansehen'**
  String get party_zug_fund_zeigen;

  /// No description provided for @party_zug_protokoll.
  ///
  /// In de, this message translates to:
  /// **'Würfelprotokoll'**
  String get party_zug_protokoll;

  /// No description provided for @party_zug_kein_wurf.
  ///
  /// In de, this message translates to:
  /// **'Noch kein Wurf. Befragungen bleiben würfelfrei.'**
  String get party_zug_kein_wurf;

  /// No description provided for @party_zug_wahl_bindung.
  ///
  /// In de, this message translates to:
  /// **'Geht der Wurf schief, versuchst du es hier noch einmal.'**
  String get party_zug_wahl_bindung;

  /// No description provided for @party_zug_wahl_selbst.
  ///
  /// In de, this message translates to:
  /// **'Gleich versuchst du es selbst oder lässt die Würfel entscheiden.'**
  String get party_zug_wahl_selbst;

  /// No description provided for @logo_stamp.
  ///
  /// In de, this message translates to:
  /// **'Ungelöst'**
  String get logo_stamp;

  /// No description provided for @lobby_bot_slot.
  ///
  /// In de, this message translates to:
  /// **'KI-Partner {n}'**
  String lobby_bot_slot(int n);

  /// No description provided for @hub_streak_label.
  ///
  /// In de, this message translates to:
  /// **'{days, plural, =0{Keine Serie} =1{Tag in Folge} other{Tage in Folge}}'**
  String hub_streak_label(int days);

  /// No description provided for @detektei_neuer_abend.
  ///
  /// In de, this message translates to:
  /// **'Neuer Abend'**
  String get detektei_neuer_abend;

  /// No description provided for @detektei_beitreten.
  ///
  /// In de, this message translates to:
  /// **'Beitreten'**
  String get detektei_beitreten;

  /// Titel der Seite mit Datenschutz, Impressum und Lizenzen; auch der Knopf dorthin im Profil
  ///
  /// In de, this message translates to:
  /// **'Datenschutz und Impressum'**
  String get recht_titel;

  /// Knopf zur Übersicht der Lizenzen von Schriften und Programmteilen
  ///
  /// In de, this message translates to:
  /// **'Lizenzen'**
  String get recht_lizenzen;

  /// Beitreten im Browser am Handy: Knopf, der denselben Raum in der installierten App öffnet
  ///
  /// In de, this message translates to:
  /// **'In der App öffnen'**
  String get app_oeffnen;

  /// Beitreten im Browser am Handy: Frage über dem Knopf „In der App öffnen“
  ///
  /// In de, this message translates to:
  /// **'Mordakte ist schon auf diesem Gerät?'**
  String get app_oeffnen_frage;

  /// Menü am App-Symbol: einem Online-Abend beitreten, höchstens 12 Zeichen
  ///
  /// In de, this message translates to:
  /// **'Mitspielen'**
  String get sprung_mitspielen;

  /// Menü am App-Symbol: Zeile unter „Mitspielen“
  ///
  /// In de, this message translates to:
  /// **'Mit Raumcode beitreten'**
  String get sprung_mitspielen_dazu;

  /// Seite im Profil: Spielstand auf ein anderes Gerät bringen; auch der Knopf dorthin
  ///
  /// In de, this message translates to:
  /// **'Spielstand übertragen'**
  String get umzug_titel;

  /// No description provided for @umzug_senden_titel.
  ///
  /// In de, this message translates to:
  /// **'Von diesem Gerät mitnehmen'**
  String get umzug_senden_titel;

  /// No description provided for @umzug_senden_hinweis.
  ///
  /// In de, this message translates to:
  /// **'Profil, Karten, Akten und ein laufender Abend ziehen auf ein anderes Handy, Tablet oder einen PC um. Hier bleibt alles, wie es ist.'**
  String get umzug_senden_hinweis;

  /// No description provided for @umzug_senden_knopf.
  ///
  /// In de, this message translates to:
  /// **'Code zeigen'**
  String get umzug_senden_knopf;

  /// No description provided for @umzug_holen_titel.
  ///
  /// In de, this message translates to:
  /// **'Auf dieses Gerät holen'**
  String get umzug_holen_titel;

  /// No description provided for @umzug_holen_hinweis.
  ///
  /// In de, this message translates to:
  /// **'Das andere Gerät zeigt einen Code. Tippe ihn hier ein.'**
  String get umzug_holen_hinweis;

  /// No description provided for @umzug_holen_knopf.
  ///
  /// In de, this message translates to:
  /// **'Code eingeben'**
  String get umzug_holen_knopf;

  /// No description provided for @umzug_vorher_titel.
  ///
  /// In de, this message translates to:
  /// **'Vorheriger Spielstand'**
  String get umzug_vorher_titel;

  /// No description provided for @umzug_vorher_knopf.
  ///
  /// In de, this message translates to:
  /// **'Zurückholen'**
  String get umzug_vorher_knopf;

  /// Kurzfassung eines Spielstands
  ///
  /// In de, this message translates to:
  /// **'{name}, {rang}, {abende, plural, =0{noch kein Abend} =1{1 Abend} other{{abende} Abende}}'**
  String umzug_info(String name, String rang, int abende);

  /// No description provided for @umzug_ohne_name.
  ///
  /// In de, this message translates to:
  /// **'Ohne Namen'**
  String get umzug_ohne_name;

  /// No description provided for @umzug_verbinde.
  ///
  /// In de, this message translates to:
  /// **'Verbindung wird aufgebaut'**
  String get umzug_verbinde;

  /// No description provided for @umzug_code_zeigen.
  ///
  /// In de, this message translates to:
  /// **'Öffne Mordakte auf dem anderen Gerät. Tippe dort im Profil auf „Spielstand übertragen“ und dann auf „Code eingeben“.'**
  String get umzug_code_zeigen;

  /// No description provided for @umzug_code_wartet.
  ///
  /// In de, this message translates to:
  /// **'Diese Seite wartet, bis sich das andere Gerät meldet.'**
  String get umzug_code_wartet;

  /// No description provided for @umzug_zahl_frage.
  ///
  /// In de, this message translates to:
  /// **'Zeigt das andere Gerät dieselbe Zahl?'**
  String get umzug_zahl_frage;

  /// No description provided for @umzug_zahl_hinweis.
  ///
  /// In de, this message translates to:
  /// **'Eine andere Zahl heißt: Das ist ein fremdes Gerät. Sende dann nichts.'**
  String get umzug_zahl_hinweis;

  /// No description provided for @umzug_zahl_stimmt.
  ///
  /// In de, this message translates to:
  /// **'Ja, senden'**
  String get umzug_zahl_stimmt;

  /// No description provided for @umzug_zahl_falsch.
  ///
  /// In de, this message translates to:
  /// **'Andere Zahl'**
  String get umzug_zahl_falsch;

  /// No description provided for @umzug_sendet.
  ///
  /// In de, this message translates to:
  /// **'Der Spielstand wird gesendet'**
  String get umzug_sendet;

  /// No description provided for @umzug_gesendet_titel.
  ///
  /// In de, this message translates to:
  /// **'Angekommen'**
  String get umzug_gesendet_titel;

  /// No description provided for @umzug_gesendet.
  ///
  /// In de, this message translates to:
  /// **'Der Spielstand liegt jetzt auf beiden Geräten. Tippe auf dem anderen auf „Übernehmen“. Danach zählt jedes Gerät für sich weiter.'**
  String get umzug_gesendet;

  /// No description provided for @umzug_code_eingeben.
  ///
  /// In de, this message translates to:
  /// **'Welchen Code zeigt das andere Gerät?'**
  String get umzug_code_eingeben;

  /// No description provided for @umzug_code_los.
  ///
  /// In de, this message translates to:
  /// **'Verbinden'**
  String get umzug_code_los;

  /// No description provided for @umzug_zahl_zeigen.
  ///
  /// In de, this message translates to:
  /// **'Vergleiche diese Zahl mit dem anderen Gerät und tippe dort auf „Ja, senden“.'**
  String get umzug_zahl_zeigen;

  /// No description provided for @umzug_holt.
  ///
  /// In de, this message translates to:
  /// **'Der Spielstand kommt an'**
  String get umzug_holt;

  /// No description provided for @umzug_angekommen.
  ///
  /// In de, this message translates to:
  /// **'Dieser Spielstand ist da'**
  String get umzug_angekommen;

  /// Warnung vor dem Übernehmen; stand ist umzug_info
  ///
  /// In de, this message translates to:
  /// **'Er ersetzt den Spielstand auf diesem Gerät: {stand}. Du kannst ihn auf dieser Seite wieder zurückholen.'**
  String umzug_ersetzt(String stand);

  /// No description provided for @umzug_uebernehmen.
  ///
  /// In de, this message translates to:
  /// **'Übernehmen'**
  String get umzug_uebernehmen;

  /// No description provided for @umzug_uebernommen_titel.
  ///
  /// In de, this message translates to:
  /// **'Übernommen'**
  String get umzug_uebernommen_titel;

  /// No description provided for @umzug_uebernommen.
  ///
  /// In de, this message translates to:
  /// **'Dieses Gerät spielt jetzt mit dem übertragenen Stand weiter.'**
  String get umzug_uebernommen;

  /// No description provided for @umzug_fertig.
  ///
  /// In de, this message translates to:
  /// **'Fertig'**
  String get umzug_fertig;

  /// No description provided for @umzug_kein_netz.
  ///
  /// In de, this message translates to:
  /// **'Keine Verbindung. Prüfe das Internet und versuche es noch einmal.'**
  String get umzug_kein_netz;

  /// No description provided for @umzug_niemand.
  ///
  /// In de, this message translates to:
  /// **'Unter diesem Code wartet kein Gerät. Prüfe den Code und lass die Seite auf dem anderen Gerät offen.'**
  String get umzug_niemand;

  /// No description provided for @umzug_code_falsch.
  ///
  /// In de, this message translates to:
  /// **'Diesen Code gibt es nicht. Er hat sechs Zeichen.'**
  String get umzug_code_falsch;

  /// No description provided for @umzug_abgebrochen.
  ///
  /// In de, this message translates to:
  /// **'Das andere Gerät antwortet nicht mehr. Versuche es mit einem neuen Code noch einmal.'**
  String get umzug_abgebrochen;

  /// No description provided for @umzug_unlesbar.
  ///
  /// In de, this message translates to:
  /// **'Dieser Spielstand kommt aus einer neueren Fassung. Aktualisiere die App auf diesem Gerät.'**
  String get umzug_unlesbar;

  /// Karte im Profil auf Handys: Stimmen, die erst beim Spielen geladen werden
  ///
  /// In de, this message translates to:
  /// **'Stimmen der Geschichte'**
  String get stimmen_titel;

  /// No description provided for @stimmen_hinweis.
  ///
  /// In de, this message translates to:
  /// **'Beim Öffnen einer Akte oder eines Kapitels lädt die App die Stimmen dazu. Fehlt eine, liest die Stimme deines Geräts.'**
  String get stimmen_hinweis;

  /// Schalter in der Karte „Stimmen der Geschichte“
  ///
  /// In de, this message translates to:
  /// **'Stimmen von selbst laden'**
  String get stimmen_von_selbst;

  /// Wie viel von den Stimmen auf dem Gerät liegt
  ///
  /// In de, this message translates to:
  /// **'{da} von {gesamt} MB geladen'**
  String stimmen_stand(double da, double gesamt);

  /// Zeile beim Öffnen eines Kapitels, solange seine Stimmen laden
  ///
  /// In de, this message translates to:
  /// **'Stimmen werden geladen: {da} von {gesamt} MB'**
  String stimmen_laeuft(double da, double gesamt);

  /// No description provided for @stimmen_fehlen.
  ///
  /// In de, this message translates to:
  /// **'Die Stimmen dazu sind noch nicht auf dem Gerät.'**
  String get stimmen_fehlen;

  /// No description provided for @stimmen_kein_netz.
  ///
  /// In de, this message translates to:
  /// **'Gerade kein Netz. Die App versucht es gleich wieder.'**
  String get stimmen_kein_netz;

  /// No description provided for @stimmen_kein_platz.
  ///
  /// In de, this message translates to:
  /// **'Auf dem Gerät ist kein Platz mehr für die Stimmen.'**
  String get stimmen_kein_platz;

  /// No description provided for @stimmen_laden.
  ///
  /// In de, this message translates to:
  /// **'Laden'**
  String get stimmen_laden;

  /// No description provided for @stimmen_alle_laden.
  ///
  /// In de, this message translates to:
  /// **'Alle laden'**
  String get stimmen_alle_laden;

  /// No description provided for @stimmen_anhalten.
  ///
  /// In de, this message translates to:
  /// **'Anhalten'**
  String get stimmen_anhalten;

  /// No description provided for @stimmen_loeschen.
  ///
  /// In de, this message translates to:
  /// **'Vom Gerät löschen'**
  String get stimmen_loeschen;

  /// No description provided for @detektei_beitreten_hinweis.
  ///
  /// In de, this message translates to:
  /// **'Mit Raumcode oder QR-Code einem Abend beitreten.'**
  String get detektei_beitreten_hinweis;

  /// No description provided for @detektei_bald.
  ///
  /// In de, this message translates to:
  /// **'bald'**
  String get detektei_bald;

  /// No description provided for @detektei_kampagne.
  ///
  /// In de, this message translates to:
  /// **'Kampagne'**
  String get detektei_kampagne;

  /// No description provided for @detektei_kampagne_hinweis.
  ///
  /// In de, this message translates to:
  /// **'Die Akten der Reihe nach'**
  String get detektei_kampagne_hinweis;

  /// No description provided for @detektei_personen.
  ///
  /// In de, this message translates to:
  /// **'{min} bis {max} Personen'**
  String detektei_personen(int min, int max);

  /// No description provided for @detektei_ton_spuk.
  ///
  /// In de, this message translates to:
  /// **'Spuk'**
  String get detektei_ton_spuk;

  /// No description provided for @detektei_ton_noir.
  ///
  /// In de, this message translates to:
  /// **'Noir'**
  String get detektei_ton_noir;

  /// No description provided for @detektei_ton_humor.
  ///
  /// In de, this message translates to:
  /// **'Humor'**
  String get detektei_ton_humor;

  /// No description provided for @detektei_ton_abenteuer.
  ///
  /// In de, this message translates to:
  /// **'Abenteuer'**
  String get detektei_ton_abenteuer;

  /// No description provided for @detektei_reihe_geschichte.
  ///
  /// In de, this message translates to:
  /// **'Die Geschichte'**
  String get detektei_reihe_geschichte;

  /// No description provided for @detektei_reihe_zwischendurch.
  ///
  /// In de, this message translates to:
  /// **'Für zwischendurch'**
  String get detektei_reihe_zwischendurch;

  /// No description provided for @detektei_reihe_abende.
  ///
  /// In de, this message translates to:
  /// **'Krimiabende'**
  String get detektei_reihe_abende;

  /// No description provided for @detektei_reihe_party.
  ///
  /// In de, this message translates to:
  /// **'Partyspiele'**
  String get detektei_reihe_party;

  /// No description provided for @detektei_sammlung.
  ///
  /// In de, this message translates to:
  /// **'Sammlung'**
  String get detektei_sammlung;

  /// No description provided for @detektei_sammlung_hinweis.
  ///
  /// In de, this message translates to:
  /// **'Die Karten der Figuren'**
  String get detektei_sammlung_hinweis;

  /// No description provided for @detektei_profil.
  ///
  /// In de, this message translates to:
  /// **'Profil'**
  String get detektei_profil;

  /// No description provided for @detektei_profil_hinweis.
  ///
  /// In de, this message translates to:
  /// **'Rang, Name und Ausrüstung'**
  String get detektei_profil_hinweis;

  /// No description provided for @detektei_akten_fehler.
  ///
  /// In de, this message translates to:
  /// **'Die Akten konnten nicht geladen werden.'**
  String get detektei_akten_fehler;

  /// No description provided for @detektei_nochmal.
  ///
  /// In de, this message translates to:
  /// **'Nochmal versuchen'**
  String get detektei_nochmal;

  /// No description provided for @detektei_akte_spielen.
  ///
  /// In de, this message translates to:
  /// **'Diese Akte spielen'**
  String get detektei_akte_spielen;

  /// No description provided for @detektei_akte_druckmappe.
  ///
  /// In de, this message translates to:
  /// **'Druckmappe'**
  String get detektei_akte_druckmappe;

  /// No description provided for @detektei_akte_unbekannt.
  ///
  /// In de, this message translates to:
  /// **'Diese Akte gibt es nicht.'**
  String get detektei_akte_unbekannt;

  /// No description provided for @detektei_druck_titel.
  ///
  /// In de, this message translates to:
  /// **'Druckmappe'**
  String get detektei_druck_titel;

  /// Druckmappe, Deckel: die Schritte zum Kammerspiel als PDF (B1), mit Zeilenumbrüchen. Der Fall ist fest, darum gibt es nur Personen und Detektiv oder Detektivin einzustellen. Stimmt auf allen Geräten: Am iPhone öffnet der Tipp auf die Datei direkt das Teilen-Menü (dort sichern oder drucken), sonst folgen Knöpfe zum Herunterladen und Teilen. Die Druckmappe bietet keine Erzählerakte an (E16)
  ///
  /// In de, this message translates to:
  /// **'So geht’s:\n1. Personen und Detektiv oder Detektivin einstellen.\n2. Unten auf „Druckmappe vorbereiten“ tippen.\n3. Datei antippen, kurz warten, dann speichern oder teilen.'**
  String get detektei_druck_hinweis;

  /// No description provided for @detektei_druck_vorbereiten.
  ///
  /// In de, this message translates to:
  /// **'Druckmappe vorbereiten'**
  String get detektei_druck_vorbereiten;

  /// Akte und Startseite (ganz oben und unter der Mappe): Knopf zur Druckmappe einer Akte mit Druckfassung
  ///
  /// In de, this message translates to:
  /// **'PDFs zum Ausdrucken'**
  String get detektei_druck_pdfs;

  /// Druckmappe (Kammerspiel), Einstellungen: Überschrift der Personenzahl
  ///
  /// In de, this message translates to:
  /// **'Personen am Tisch'**
  String get detektei_druck_personen;

  /// Druckmappe (Kammerspiel), Einstellungen: gewählte Personenzahl (6 bis 20), groß über dem Regler
  ///
  /// In de, this message translates to:
  /// **'{anzahl} Personen'**
  String detektei_druck_personen_anzahl(String anzahl);

  /// Druckmappe (Kammerspiel), Einstellungen: was die Personenzahl bedeutet (Personen = Rollen + Detektiv + Erzähler, E6); rollen aus der Besetzung
  ///
  /// In de, this message translates to:
  /// **'{rollen} Rollen, Detektiv und Erzähler'**
  String detektei_druck_personen_rollen(String rollen);

  /// Druckmappe (Kammerspiel), Einstellungen: Knopf neben dem Regler (Tooltip und Bildschirmleser)
  ///
  /// In de, this message translates to:
  /// **'Eine Person weniger'**
  String get detektei_druck_personen_weniger;

  /// Druckmappe (Kammerspiel), Einstellungen: Knopf neben dem Regler (Tooltip und Bildschirmleser)
  ///
  /// In de, this message translates to:
  /// **'Eine Person mehr'**
  String get detektei_druck_personen_mehr;

  /// Druckmappe (Kammerspiel), Einstellungen: Überschrift der Wahl Detektiv oder Detektivin
  ///
  /// In de, this message translates to:
  /// **'Wer ermittelt?'**
  String get detektei_druck_detektiv;

  /// Druckmappe (Kammerspiel), Einstellungen: Ankreuzfeld
  ///
  /// In de, this message translates to:
  /// **'Detektiv'**
  String get detektei_druck_detektiv_m;

  /// Druckmappe (Kammerspiel), Einstellungen: Ankreuzfeld
  ///
  /// In de, this message translates to:
  /// **'Detektivin'**
  String get detektei_druck_detektiv_w;

  /// Überschrift über den kleinen Blättern, die am PC zeigen, was gedruckt wird
  ///
  /// In de, this message translates to:
  /// **'Das liegt in der Mappe'**
  String get detektei_druck_inhalt;

  /// Zahl der Rollenhefte oder Zusatzhefte auf dem kleinen Blatt
  ///
  /// In de, this message translates to:
  /// **'{anzahl, plural, one{1 Heft} other{{anzahl} Hefte}}'**
  String detektei_druck_hefte(int anzahl);

  /// No description provided for @abend_schritt.
  ///
  /// In de, this message translates to:
  /// **'Schritt {n} von {gesamt}'**
  String abend_schritt(int n, int gesamt);

  /// No description provided for @abend_schritt_akte.
  ///
  /// In de, this message translates to:
  /// **'Akte'**
  String get abend_schritt_akte;

  /// No description provided for @abend_schritt_spielweise.
  ///
  /// In de, this message translates to:
  /// **'Spielweise'**
  String get abend_schritt_spielweise;

  /// No description provided for @abend_schritt_einstellungen.
  ///
  /// In de, this message translates to:
  /// **'Einstellungen'**
  String get abend_schritt_einstellungen;

  /// No description provided for @abend_schritt_start.
  ///
  /// In de, this message translates to:
  /// **'Start'**
  String get abend_schritt_start;

  /// No description provided for @abend_akte_titel.
  ///
  /// In de, this message translates to:
  /// **'Welche Akte spielt ihr?'**
  String get abend_akte_titel;

  /// No description provided for @abend_akte_hinweis.
  ///
  /// In de, this message translates to:
  /// **'Jede Akte ist ein eigener Fall mit eigenen Figuren.'**
  String get abend_akte_hinweis;

  /// No description provided for @abend_spielweise_titel.
  ///
  /// In de, this message translates to:
  /// **'Wie spielt ihr?'**
  String get abend_spielweise_titel;

  /// No description provided for @abend_spielweise_hinweis.
  ///
  /// In de, this message translates to:
  /// **'Wähle zuerst die Spielweise. Sie bestimmt, wie der Abend abläuft.'**
  String get abend_spielweise_hinweis;

  /// No description provided for @abend_spielweise_solo.
  ///
  /// In de, this message translates to:
  /// **'Solo mit Bots'**
  String get abend_spielweise_solo;

  /// No description provided for @abend_spielweise_solo_text.
  ///
  /// In de, this message translates to:
  /// **'Du ermittelst allein. Bots übernehmen die Gäste.'**
  String get abend_spielweise_solo_text;

  /// No description provided for @abend_spielweise_reihum.
  ///
  /// In de, this message translates to:
  /// **'Ein Gerät reihum'**
  String get abend_spielweise_reihum;

  /// No description provided for @abend_spielweise_reihum_text.
  ///
  /// In de, this message translates to:
  /// **'Ein Gerät geht am Tisch von Hand zu Hand. Jede Person liest ihre Rolle verdeckt.'**
  String get abend_spielweise_reihum_text;

  /// No description provided for @abend_spielweise_eigene.
  ///
  /// In de, this message translates to:
  /// **'Jeder am eigenen Gerät'**
  String get abend_spielweise_eigene;

  /// No description provided for @abend_spielweise_eigene_text.
  ///
  /// In de, this message translates to:
  /// **'Jede Person spielt an ihrem eigenen Gerät. Ihr verbindet euch über einen Raumcode.'**
  String get abend_spielweise_eigene_text;

  /// No description provided for @abend_spielweise_eigene_bald.
  ///
  /// In de, this message translates to:
  /// **'Kommt bald: Online-Abende mit Raumcode.'**
  String get abend_spielweise_eigene_bald;

  /// No description provided for @abend_einstellungen_titel.
  ///
  /// In de, this message translates to:
  /// **'Einstellungen für den Abend'**
  String get abend_einstellungen_titel;

  /// No description provided for @abend_laedt.
  ///
  /// In de, this message translates to:
  /// **'Die Akte wird vorbereitet …'**
  String get abend_laedt;

  /// No description provided for @abend_fehler.
  ///
  /// In de, this message translates to:
  /// **'Die Akte konnte nicht geladen werden.'**
  String get abend_fehler;

  /// No description provided for @abend_nochmal.
  ///
  /// In de, this message translates to:
  /// **'Nochmal versuchen'**
  String get abend_nochmal;

  /// No description provided for @abend_weiter.
  ///
  /// In de, this message translates to:
  /// **'Weiter'**
  String get abend_weiter;

  /// No description provided for @abend_start_titel.
  ///
  /// In de, this message translates to:
  /// **'Bereit?'**
  String get abend_start_titel;

  /// No description provided for @abend_start_hinweis.
  ///
  /// In de, this message translates to:
  /// **'Mit dem Start beginnt die Rollenverteilung.'**
  String get abend_start_hinweis;

  /// No description provided for @abend_start_akte.
  ///
  /// In de, this message translates to:
  /// **'Akte'**
  String get abend_start_akte;

  /// No description provided for @abend_start_spielweise.
  ///
  /// In de, this message translates to:
  /// **'Spielweise'**
  String get abend_start_spielweise;

  /// No description provided for @abend_start_personen.
  ///
  /// In de, this message translates to:
  /// **'Personen'**
  String get abend_start_personen;

  /// No description provided for @abend_start_dauer.
  ///
  /// In de, this message translates to:
  /// **'Rundendauer'**
  String get abend_start_dauer;

  /// No description provided for @abend_start.
  ///
  /// In de, this message translates to:
  /// **'Abend beginnen'**
  String get abend_start;

  /// Knopf in der Leiste über dem Abend und Titel der Pausenkarte
  ///
  /// In de, this message translates to:
  /// **'Pause'**
  String get abend_pause;

  /// Pausenkarte, reihum an einem Gerät
  ///
  /// In de, this message translates to:
  /// **'Der Abend ist gespeichert. Ihr könnt jederzeit aufhören und später genau hier weiterspielen.'**
  String get abend_pause_text;

  /// Pausenkarte, Solo-Abend
  ///
  /// In de, this message translates to:
  /// **'Der Abend ist gespeichert. Du kannst jederzeit aufhören und später genau hier weiterspielen.'**
  String get abend_pause_text_solo;

  /// Knopf der Pausenkarte: zurück zur Detektei, der Abend bleibt gespeichert
  ///
  /// In de, this message translates to:
  /// **'Später weiterspielen'**
  String get abend_pause_verlassen;

  /// No description provided for @abend_abbrechen.
  ///
  /// In de, this message translates to:
  /// **'Abend abbrechen'**
  String get abend_abbrechen;

  /// No description provided for @abend_abbrechen_titel.
  ///
  /// In de, this message translates to:
  /// **'Abend abbrechen?'**
  String get abend_abbrechen_titel;

  /// No description provided for @abend_abbrechen_text.
  ///
  /// In de, this message translates to:
  /// **'Der Abend endet hier, es gibt keine Belohnung. Er lässt sich danach nicht fortsetzen.'**
  String get abend_abbrechen_text;

  /// No description provided for @abend_abbrechen_ja.
  ///
  /// In de, this message translates to:
  /// **'Abend abbrechen'**
  String get abend_abbrechen_ja;

  /// No description provided for @abend_abbrechen_nein.
  ///
  /// In de, this message translates to:
  /// **'Weiterspielen'**
  String get abend_abbrechen_nein;

  /// No description provided for @abend_klasse_titel.
  ///
  /// In de, this message translates to:
  /// **'Deine Ermittlerklasse'**
  String get abend_klasse_titel;

  /// No description provided for @abend_klasse_hinweis.
  ///
  /// In de, this message translates to:
  /// **'Dein Abend bringt dir immer eine Sammelkarte deiner Klasse.'**
  String get abend_klasse_hinweis;

  /// No description provided for @abend_klasse_gesperrt.
  ///
  /// In de, this message translates to:
  /// **'{klasse}, gesperrt, {rang}'**
  String abend_klasse_gesperrt(String klasse, String rang);

  /// No description provided for @abend_klasse_forensic_faehigkeit_name.
  ///
  /// In de, this message translates to:
  /// **'Spurenblick'**
  String get abend_klasse_forensic_faehigkeit_name;

  /// No description provided for @abend_klasse_forensic_faehigkeit.
  ///
  /// In de, this message translates to:
  /// **'Suchstellen und Erkundungsorte leuchten schon von weitem.'**
  String get abend_klasse_forensic_faehigkeit;

  /// No description provided for @abend_klasse_profiler_faehigkeit_name.
  ///
  /// In de, this message translates to:
  /// **'Menschenkenner'**
  String get abend_klasse_profiler_faehigkeit_name;

  /// No description provided for @abend_klasse_profiler_faehigkeit.
  ///
  /// In de, this message translates to:
  /// **'Du siehst Gesprächspartner und ihre Stimmung sofort.'**
  String get abend_klasse_profiler_faehigkeit;

  /// No description provided for @abend_klasse_excop_faehigkeit_name.
  ///
  /// In de, this message translates to:
  /// **'Ortskundig'**
  String get abend_klasse_excop_faehigkeit_name;

  /// No description provided for @abend_klasse_excop_faehigkeit.
  ///
  /// In de, this message translates to:
  /// **'Türen, verschlossene Türen und Treppen sind umrandet.'**
  String get abend_klasse_excop_faehigkeit;

  /// No description provided for @abend_klasse_journalist_faehigkeit_name.
  ///
  /// In de, this message translates to:
  /// **'Gerüchte'**
  String get abend_klasse_journalist_faehigkeit_name;

  /// No description provided for @abend_klasse_journalist_faehigkeit.
  ///
  /// In de, this message translates to:
  /// **'Im Vorbeigehen schnappst du Gerüchte auf.'**
  String get abend_klasse_journalist_faehigkeit;

  /// No description provided for @abend_klasse_medic_faehigkeit_name.
  ///
  /// In de, this message translates to:
  /// **'Laufschritt'**
  String get abend_klasse_medic_faehigkeit_name;

  /// No description provided for @abend_klasse_medic_faehigkeit.
  ///
  /// In de, this message translates to:
  /// **'Du läufst auf der Karte schneller.'**
  String get abend_klasse_medic_faehigkeit;

  /// No description provided for @abend_klasse_fair.
  ///
  /// In de, this message translates to:
  /// **'Diese Fähigkeit ändert nie Fakten, Punkte oder Würfel.'**
  String get abend_klasse_fair;

  /// No description provided for @abend_klasse_karte_titel.
  ///
  /// In de, this message translates to:
  /// **'Auf der Karte'**
  String get abend_klasse_karte_titel;

  /// No description provided for @abend_klasse_karten_titel.
  ///
  /// In de, this message translates to:
  /// **'Sammelkarten dieser Klasse'**
  String get abend_klasse_karten_titel;

  /// No description provided for @abend_klasse_karte_besessen.
  ///
  /// In de, this message translates to:
  /// **'in deiner Sammlung'**
  String get abend_klasse_karte_besessen;

  /// No description provided for @detektiv_karte_titel.
  ///
  /// In de, this message translates to:
  /// **'Deine Detektivkarte'**
  String get detektiv_karte_titel;

  /// No description provided for @detektiv_karte_oeffnen.
  ///
  /// In de, this message translates to:
  /// **'Detektivkarte'**
  String get detektiv_karte_oeffnen;

  /// No description provided for @detektiv_karte_hinweis.
  ///
  /// In de, this message translates to:
  /// **'Wer ermittelt, liest hier Auftrag und Regeln.'**
  String get detektiv_karte_hinweis;

  /// No description provided for @detektiv_karte_auftrag.
  ///
  /// In de, this message translates to:
  /// **'Dein Auftrag'**
  String get detektiv_karte_auftrag;

  /// No description provided for @detektiv_karte_auftrag_1.
  ///
  /// In de, this message translates to:
  /// **'Finde heraus, wer es war.'**
  String get detektiv_karte_auftrag_1;

  /// No description provided for @detektiv_karte_auftrag_2.
  ///
  /// In de, this message translates to:
  /// **'{runden} Runden, {entscheidungen} Entscheidungen, dann die Anklage.'**
  String detektiv_karte_auftrag_2(int runden, int entscheidungen);

  /// No description provided for @detektiv_karte_auftrag_3.
  ///
  /// In de, this message translates to:
  /// **'Anklage und Punkte bestimmen zusammen das Ende.'**
  String get detektiv_karte_auftrag_3;

  /// No description provided for @detektiv_karte_regeln.
  ///
  /// In de, this message translates to:
  /// **'Deine Regeln'**
  String get detektiv_karte_regeln;

  /// No description provided for @detektiv_karte_regel_1.
  ///
  /// In de, this message translates to:
  /// **'Je Entscheidung wählst du genau eine Möglichkeit.'**
  String get detektiv_karte_regel_1;

  /// No description provided for @detektiv_karte_regel_2.
  ///
  /// In de, this message translates to:
  /// **'Gute Entscheidungen geben Punkte, sichtbar erst am Ende.'**
  String get detektiv_karte_regel_2;

  /// No description provided for @detektiv_karte_regel_3.
  ///
  /// In de, this message translates to:
  /// **'Was dir zugeflüstert wird, prüfst du selbst.'**
  String get detektiv_karte_regel_3;

  /// No description provided for @detektiv_karte_klasse.
  ///
  /// In de, this message translates to:
  /// **'Deine Klasse'**
  String get detektiv_karte_klasse;

  /// No description provided for @detektiv_karte_belohnung.
  ///
  /// In de, this message translates to:
  /// **'Jeder Abend bringt eine Sammelkarte deiner Klasse.'**
  String get detektiv_karte_belohnung;

  /// No description provided for @detektiv_karte_befragungen.
  ///
  /// In de, this message translates to:
  /// **'So laufen Befragungen'**
  String get detektiv_karte_befragungen;

  /// No description provided for @detektiv_karte_befragung_1.
  ///
  /// In de, this message translates to:
  /// **'Frag gezielt: Wer war wann wo?'**
  String get detektiv_karte_befragung_1;

  /// No description provided for @detektiv_karte_befragung_2.
  ///
  /// In de, this message translates to:
  /// **'Du fragst nach und hörst genau zu.'**
  String get detektiv_karte_befragung_2;

  /// No description provided for @detektiv_karte_befragung_3.
  ///
  /// In de, this message translates to:
  /// **'Schreib auf, was nicht zusammenpasst.'**
  String get detektiv_karte_befragung_3;

  /// No description provided for @abend_feste_loesung_titel.
  ///
  /// In de, this message translates to:
  /// **'Feste Lösung'**
  String get abend_feste_loesung_titel;

  /// No description provided for @abend_feste_loesung_hinweis.
  ///
  /// In de, this message translates to:
  /// **'Diese Akte hat eine feste Lösung. Wer sie schon kennt, spielt am besten eine Rolle statt der Ermittlung.'**
  String get abend_feste_loesung_hinweis;

  /// No description provided for @abend_feste_loesung_solo.
  ///
  /// In de, this message translates to:
  /// **'Diese Akte hat eine feste Lösung. Wer sie schon kennt, wählt besser eine andere Akte.'**
  String get abend_feste_loesung_solo;

  /// No description provided for @abend_feste_loesung_online.
  ///
  /// In de, this message translates to:
  /// **'Diese Akte hat eine feste Lösung. Wer sie schon kennt, spielt am besten eine Rolle statt der Ermittlung. Dann öffnet besser jemand anderes den Raum.'**
  String get abend_feste_loesung_online;

  /// Alter Einrichtungsbildschirm (/party), Spielart „Zum Drucken“: Hinweis auf die Druckmappe der Akte (nur Text, kein Sprung). Im Assistenten führt „Zum Drucken“ zur Druckmappe (E17), dort steht abend_druck_mappe_hinweis
  ///
  /// In de, this message translates to:
  /// **'Nur die PDFs, ohne Abend? Die gibt es bei der Akte unter „PDFs zum Ausdrucken“.'**
  String get abend_druck_nur_pdfs;

  /// Assistent, Einstellungen, Spielart „Zum Drucken“ gewählt (E17): unter der Wahl. Es beginnt kein Abend in der App; der Startknopf führt zur Druckmappe der Akte (Kammerspiel, B1)
  ///
  /// In de, this message translates to:
  /// **'Das Kammerspiel spielt ihr ganz auf Papier, die App begleitet den Abend nicht. Personen und Detektiv stellst du in der Druckmappe ein, dort entstehen die PDFs.'**
  String get abend_druck_mappe_hinweis;

  /// Assistent, Untertitel der Einstellungen, solange „Zum Drucken“ gewählt ist (E17): Die übrigen Abschnitte entfallen, die Druckmappe stellt Personen und Detektiv ein
  ///
  /// In de, this message translates to:
  /// **'Zum Drucken gibt es hier nichts weiter einzustellen.'**
  String get abend_einstellungen_druck_hinweis;

  /// Assistent, Untertitel des Starts bei „Zum Drucken“ (E17), statt abend_start_hinweis: Es beginnt keine Rollenverteilung
  ///
  /// In de, this message translates to:
  /// **'Weiter geht es in der Druckmappe der Akte.'**
  String get abend_start_druck_hinweis;

  /// Assistent, Startknopf bei „Zum Drucken“ (E17), statt abend_start: öffnet die Druckmappe der Akte (Route /akte/:id/druck); es beginnt kein Abend
  ///
  /// In de, this message translates to:
  /// **'Zur Druckmappe'**
  String get abend_zur_druckmappe;

  /// No description provided for @profil_klasse_hinweis.
  ///
  /// In de, this message translates to:
  /// **'Tippe auf eine Klasse, um sie zu wählen. Dein Abend bringt dir eine Sammelkarte dieser Klasse.'**
  String get profil_klasse_hinweis;

  /// No description provided for @profil_klasse_akten.
  ///
  /// In de, this message translates to:
  /// **'Wirkt nur in diesen Akten: {akten}.'**
  String profil_klasse_akten(String akten);

  /// No description provided for @profil_klasse_akten_allgemein.
  ///
  /// In de, this message translates to:
  /// **'Die Fähigkeiten wirken nicht in jeder Akte.'**
  String get profil_klasse_akten_allgemein;

  /// No description provided for @profil_klasse_gewaehlt.
  ///
  /// In de, this message translates to:
  /// **'Gewählt'**
  String get profil_klasse_gewaehlt;

  /// No description provided for @karten_sammlung_titel.
  ///
  /// In de, this message translates to:
  /// **'Sammlung'**
  String get karten_sammlung_titel;

  /// No description provided for @karten_sammlung_text.
  ///
  /// In de, this message translates to:
  /// **'Die Karten der Figuren und Detektivklassen. Tippe eine Karte an, um sie groß zu sehen.'**
  String get karten_sammlung_text;

  /// No description provided for @karten_seltenheit_zinn.
  ///
  /// In de, this message translates to:
  /// **'Zinn'**
  String get karten_seltenheit_zinn;

  /// No description provided for @karten_seltenheit_messing.
  ///
  /// In de, this message translates to:
  /// **'Messing'**
  String get karten_seltenheit_messing;

  /// No description provided for @karten_seltenheit_blutgold.
  ///
  /// In de, this message translates to:
  /// **'Blutgold'**
  String get karten_seltenheit_blutgold;

  /// No description provided for @karten_rueckseite.
  ///
  /// In de, this message translates to:
  /// **'Kartenrückseite'**
  String get karten_rueckseite;

  /// No description provided for @profil_chip_semantik.
  ///
  /// In de, this message translates to:
  /// **'Profil von {name}, {rang}, {xp} Erfahrungspunkte'**
  String profil_chip_semantik(String name, String rang, int xp);

  /// No description provided for @karten_sammlung_fortschritt.
  ///
  /// In de, this message translates to:
  /// **'{x} von {y} Karten'**
  String karten_sammlung_fortschritt(int x, int y);

  /// No description provided for @karten_figur_fortschritt.
  ///
  /// In de, this message translates to:
  /// **'{x} von {y}'**
  String karten_figur_fortschritt(int x, int y);

  /// No description provided for @karten_tab_klassen.
  ///
  /// In de, this message translates to:
  /// **'Detektivklassen'**
  String get karten_tab_klassen;

  /// No description provided for @karten_sammlung_leer.
  ///
  /// In de, this message translates to:
  /// **'Für diese Akte gibt es noch keine Karten.'**
  String get karten_sammlung_leer;

  /// No description provided for @karten_laedt.
  ///
  /// In de, this message translates to:
  /// **'Die Karten werden geladen …'**
  String get karten_laedt;

  /// No description provided for @karten_fehler.
  ///
  /// In de, this message translates to:
  /// **'Die Karten konnten nicht geladen werden.'**
  String get karten_fehler;

  /// No description provided for @karten_unbekannt.
  ///
  /// In de, this message translates to:
  /// **'Unbekannte Karte'**
  String get karten_unbekannt;

  /// No description provided for @karten_unbekannt_semantik.
  ///
  /// In de, this message translates to:
  /// **'{figur}: noch nicht gefunden'**
  String karten_unbekannt_semantik(String figur);

  /// No description provided for @karten_noch_nicht.
  ///
  /// In de, this message translates to:
  /// **'Noch nicht gefunden'**
  String get karten_noch_nicht;

  /// No description provided for @karten_neu.
  ///
  /// In de, this message translates to:
  /// **'NEU'**
  String get karten_neu;

  /// No description provided for @karten_anzahl.
  ///
  /// In de, this message translates to:
  /// **'{n}×'**
  String karten_anzahl(int n);

  /// No description provided for @karten_besitz.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{Du besitzt 1 Exemplar.} other{Du besitzt {n} Exemplare.}}'**
  String karten_besitz(int n);

  /// No description provided for @karten_ladungen.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{1 Ladung} other{{n} Ladungen}}'**
  String karten_ladungen(int n);

  /// No description provided for @karten_seltenheit_gewoehnlich.
  ///
  /// In de, this message translates to:
  /// **'Gewöhnlich'**
  String get karten_seltenheit_gewoehnlich;

  /// No description provided for @karten_seltenheit_selten.
  ///
  /// In de, this message translates to:
  /// **'Selten'**
  String get karten_seltenheit_selten;

  /// No description provided for @karten_seltenheit_legendaer.
  ///
  /// In de, this message translates to:
  /// **'Legendär'**
  String get karten_seltenheit_legendaer;

  /// No description provided for @karten_art_werkzeug.
  ///
  /// In de, this message translates to:
  /// **'Werkzeug'**
  String get karten_art_werkzeug;

  /// No description provided for @karten_art_marke.
  ///
  /// In de, this message translates to:
  /// **'Marke'**
  String get karten_art_marke;

  /// No description provided for @karten_art_zeit.
  ///
  /// In de, this message translates to:
  /// **'Zeit'**
  String get karten_art_zeit;

  /// No description provided for @karten_art_gruendlich.
  ///
  /// In de, this message translates to:
  /// **'Gründlich'**
  String get karten_art_gruendlich;

  /// No description provided for @karten_art_nochmal.
  ///
  /// In de, this message translates to:
  /// **'Nochmal'**
  String get karten_art_nochmal;

  /// No description provided for @karten_art_umweg.
  ///
  /// In de, this message translates to:
  /// **'Umweg'**
  String get karten_art_umweg;

  /// No description provided for @karten_art_abstecher.
  ///
  /// In de, this message translates to:
  /// **'Abstecher'**
  String get karten_art_abstecher;

  /// No description provided for @karten_art_erinnerung.
  ///
  /// In de, this message translates to:
  /// **'Erinnerung'**
  String get karten_art_erinnerung;

  /// No description provided for @karten_art_kosmetik.
  ///
  /// In de, this message translates to:
  /// **'Aussehen'**
  String get karten_art_kosmetik;

  /// No description provided for @karten_quelle_titel.
  ///
  /// In de, this message translates to:
  /// **'So bekommst du sie'**
  String get karten_quelle_titel;

  /// No description provided for @karten_quelle_rolle.
  ///
  /// In de, this message translates to:
  /// **'Spiele diese Rolle oder Klasse zu Ende, oder habe die Figur an deinem Tisch.'**
  String get karten_quelle_rolle;

  /// No description provided for @karten_quelle_taeter.
  ///
  /// In de, this message translates to:
  /// **'Überführe diese Figur mit einer richtigen Anklage.'**
  String get karten_quelle_taeter;

  /// No description provided for @karten_quelle_meister.
  ///
  /// In de, this message translates to:
  /// **'Erreiche das Meister-Ende der Akte.'**
  String get karten_quelle_meister;

  /// No description provided for @karten_quelle_abstecher.
  ///
  /// In de, this message translates to:
  /// **'Erkunde einen Ort der Akte erfolgreich.'**
  String get karten_quelle_abstecher;

  /// No description provided for @karten_quelle_start.
  ///
  /// In de, this message translates to:
  /// **'Gehört zum Startset.'**
  String get karten_quelle_start;

  /// No description provided for @karten_deck_bearbeiten.
  ///
  /// In de, this message translates to:
  /// **'Deck bearbeiten'**
  String get karten_deck_bearbeiten;

  /// No description provided for @karten_deck_titel.
  ///
  /// In de, this message translates to:
  /// **'Dein Deck'**
  String get karten_deck_titel;

  /// No description provided for @karten_deck_text.
  ///
  /// In de, this message translates to:
  /// **'Höchstens drei Karten, je Art eine. Am Abend liegen sie als gemeinsame Hilfe auf dem Tisch. Eine Karte gleicher Art ersetzt die bisherige.'**
  String get karten_deck_text;

  /// No description provided for @karten_deck_platz.
  ///
  /// In de, this message translates to:
  /// **'Platz {n}'**
  String karten_deck_platz(int n);

  /// No description provided for @karten_deck_leer.
  ///
  /// In de, this message translates to:
  /// **'Leer'**
  String get karten_deck_leer;

  /// No description provided for @karten_deck_ladungen.
  ///
  /// In de, this message translates to:
  /// **'Ladungen {x} von {y}'**
  String karten_deck_ladungen(int x, int y);

  /// No description provided for @karten_deck_voll.
  ///
  /// In de, this message translates to:
  /// **'Das Deck ist voll. Nimm zuerst eine Karte heraus.'**
  String get karten_deck_voll;

  /// No description provided for @karten_deck_zuviel.
  ///
  /// In de, this message translates to:
  /// **'Zu viele Ladungen für das Deck.'**
  String get karten_deck_zuviel;

  /// No description provided for @karten_deck_deine.
  ///
  /// In de, this message translates to:
  /// **'Deine spielbaren Karten'**
  String get karten_deck_deine;

  /// No description provided for @karten_deck_keine.
  ///
  /// In de, this message translates to:
  /// **'Du hast noch keine spielbare Karte. Spiele Abende, um Karten zu finden.'**
  String get karten_deck_keine;

  /// No description provided for @karten_deck_einsetzen.
  ///
  /// In de, this message translates to:
  /// **'{titel} ins Deck legen'**
  String karten_deck_einsetzen(String titel);

  /// No description provided for @karten_deck_entfernen.
  ///
  /// In de, this message translates to:
  /// **'{titel} aus dem Deck nehmen'**
  String karten_deck_entfernen(String titel);

  /// No description provided for @karten_deck_drin.
  ///
  /// In de, this message translates to:
  /// **'Im Deck'**
  String get karten_deck_drin;

  /// No description provided for @karten_deck_fertig.
  ///
  /// In de, this message translates to:
  /// **'Fertig'**
  String get karten_deck_fertig;

  /// No description provided for @karten_deck_abend_titel.
  ///
  /// In de, this message translates to:
  /// **'Deck für diesen Abend'**
  String get karten_deck_abend_titel;

  /// No description provided for @karten_deck_abend_leer.
  ///
  /// In de, this message translates to:
  /// **'Kein Deck gelegt. Der Abend läuft auch ohne Karten.'**
  String get karten_deck_abend_leer;

  /// No description provided for @karten_deck_aendern.
  ///
  /// In de, this message translates to:
  /// **'Deck ändern'**
  String get karten_deck_aendern;

  /// No description provided for @karten_detektei_neueste.
  ///
  /// In de, this message translates to:
  /// **'Neueste Karte: {titel}'**
  String karten_detektei_neueste(String titel);

  /// No description provided for @karten_hand_titel.
  ///
  /// In de, this message translates to:
  /// **'Deine Karten'**
  String get karten_hand_titel;

  /// No description provided for @karten_hand_karte.
  ///
  /// In de, this message translates to:
  /// **'{titel}, noch {rest} von {max} Ladungen'**
  String karten_hand_karte(String titel, int rest, int max);

  /// No description provided for @karten_hand_spielbar.
  ///
  /// In de, this message translates to:
  /// **'Jetzt spielbar'**
  String get karten_hand_spielbar;

  /// No description provided for @karten_hand_gesperrt.
  ///
  /// In de, this message translates to:
  /// **'Jetzt nicht spielbar'**
  String get karten_hand_gesperrt;

  /// No description provided for @karten_hand_gewaehlt.
  ///
  /// In de, this message translates to:
  /// **'Eingesetzt'**
  String get karten_hand_gewaehlt;

  /// No description provided for @karten_hand_leer.
  ///
  /// In de, this message translates to:
  /// **'Aufgebraucht'**
  String get karten_hand_leer;

  /// No description provided for @karten_hand_spielen.
  ///
  /// In de, this message translates to:
  /// **'Spielen'**
  String get karten_hand_spielen;

  /// No description provided for @karten_hand_schliessen.
  ///
  /// In de, this message translates to:
  /// **'Schließen'**
  String get karten_hand_schliessen;

  /// No description provided for @karten_hand_wuerfel.
  ///
  /// In de, this message translates to:
  /// **'Tippe die Werkzeug-Karte: +1 auf diesen Wurf.'**
  String get karten_hand_wuerfel;

  /// No description provided for @karten_hand_tischruf.
  ///
  /// In de, this message translates to:
  /// **'Tippe die passende Karte: Nochmal oder Umweg ohne Nachtminuten.'**
  String get karten_hand_tischruf;

  /// No description provided for @karten_hand_gruendlich.
  ///
  /// In de, this message translates to:
  /// **'Tippe die Gründlich-Karte: gründlich ohne Nachtminuten.'**
  String get karten_hand_gruendlich;

  /// No description provided for @karten_hand_karte_hinweis.
  ///
  /// In de, this message translates to:
  /// **'Zeit-, Marken- und Erinnerungskarten spielst du zwischen den Zügen.'**
  String get karten_hand_karte_hinweis;

  /// No description provided for @karten_hand_im_zug.
  ///
  /// In de, this message translates to:
  /// **'Diese Karte wirkt im passenden Moment eines Zuges: beim Würfeln, nach Pech oder bei der Wahl.'**
  String get karten_hand_im_zug;

  /// No description provided for @karten_erkunden.
  ///
  /// In de, this message translates to:
  /// **'Erkunden: {name}'**
  String karten_erkunden(String name);

  /// No description provided for @karten_erkunden_marke.
  ///
  /// In de, this message translates to:
  /// **'Abstecher'**
  String get karten_erkunden_marke;

  /// No description provided for @karten_erkunden_text.
  ///
  /// In de, this message translates to:
  /// **'Freiwillig: ein kurzer Blick in eine Ecke. Das bringt Stimmung und vielleicht eine Karte, aber nie einen Hinweis zum Fall.'**
  String get karten_erkunden_text;

  /// No description provided for @karten_erkunden_kosten.
  ///
  /// In de, this message translates to:
  /// **'Kostet {min} Nachtminuten. Bei Pech kommen {pech} dazu.'**
  String karten_erkunden_kosten(int min, int pech);

  /// No description provided for @karten_erkunden_los.
  ///
  /// In de, this message translates to:
  /// **'Erkunden'**
  String get karten_erkunden_los;

  /// No description provided for @karten_erkunden_nein.
  ///
  /// In de, this message translates to:
  /// **'Nicht jetzt'**
  String get karten_erkunden_nein;

  /// No description provided for @karten_erkunden_karte.
  ///
  /// In de, this message translates to:
  /// **'Abstecher-Karte einsetzen: {titel} (ohne Nachtminuten)'**
  String karten_erkunden_karte(String titel);

  /// No description provided for @karten_erkunden_wuerfel.
  ///
  /// In de, this message translates to:
  /// **'Pech zeigt hier nur ein Missgeschick. Einen Tischruf gibt es nicht.'**
  String get karten_erkunden_wuerfel;

  /// No description provided for @karten_erkunden_fund.
  ///
  /// In de, this message translates to:
  /// **'Nebenfund'**
  String get karten_erkunden_fund;

  /// No description provided for @karten_erkunden_liste.
  ///
  /// In de, this message translates to:
  /// **'Freiwillig erkunden'**
  String get karten_erkunden_liste;

  /// No description provided for @karten_gruendlich_karte.
  ///
  /// In de, this message translates to:
  /// **'Gründlich-Karte einsetzen: {titel} (ohne Nachtminuten)'**
  String karten_gruendlich_karte(String titel);

  /// No description provided for @abend_belohnung_marke.
  ///
  /// In de, this message translates to:
  /// **'Belohnung'**
  String get abend_belohnung_marke;

  /// No description provided for @abend_belohnung_titel.
  ///
  /// In de, this message translates to:
  /// **'Abend abgeschlossen'**
  String get abend_belohnung_titel;

  /// No description provided for @abend_belohnung_karten.
  ///
  /// In de, this message translates to:
  /// **'Neue Karten'**
  String get abend_belohnung_karten;

  /// No description provided for @abend_belohnung_tipp.
  ///
  /// In de, this message translates to:
  /// **'Tippe eine Karte, um sie umzudrehen.'**
  String get abend_belohnung_tipp;

  /// No description provided for @abend_belohnung_alle.
  ///
  /// In de, this message translates to:
  /// **'Alle umdrehen'**
  String get abend_belohnung_alle;

  /// No description provided for @abend_belohnung_keine.
  ///
  /// In de, this message translates to:
  /// **'Diesmal gibt es keine Karte.'**
  String get abend_belohnung_keine;

  /// No description provided for @abend_belohnung_doppelt.
  ///
  /// In de, this message translates to:
  /// **'Doppelt'**
  String get abend_belohnung_doppelt;

  /// No description provided for @abend_belohnung_verdeckt.
  ///
  /// In de, this message translates to:
  /// **'Karte {nr} von {gesamt}, verdeckt. Tippen zum Umdrehen.'**
  String abend_belohnung_verdeckt(int nr, int gesamt);

  /// No description provided for @abend_belohnung_xp.
  ///
  /// In de, this message translates to:
  /// **'+{xp} Erfahrungspunkte'**
  String abend_belohnung_xp(int xp);

  /// No description provided for @abend_belohnung_xp_titel.
  ///
  /// In de, this message translates to:
  /// **'Erfahrung'**
  String get abend_belohnung_xp_titel;

  /// No description provided for @abend_belohnung_rang_stempel.
  ///
  /// In de, this message translates to:
  /// **'BEFÖRDERT: {rang}'**
  String abend_belohnung_rang_stempel(String rang);

  /// No description provided for @abend_belohnung_rang_semantik.
  ///
  /// In de, this message translates to:
  /// **'Neuer Rang: {rang}'**
  String abend_belohnung_rang_semantik(String rang);

  /// No description provided for @abend_belohnung_erfolge.
  ///
  /// In de, this message translates to:
  /// **'Neue Erfolge'**
  String get abend_belohnung_erfolge;

  /// No description provided for @abend_belohnung_garderobe.
  ///
  /// In de, this message translates to:
  /// **'Neu im Profil: {sachen}'**
  String abend_belohnung_garderobe(String sachen);

  /// No description provided for @abend_belohnung_bereits.
  ///
  /// In de, this message translates to:
  /// **'Dieser Abend ist schon verbucht.'**
  String get abend_belohnung_bereits;

  /// No description provided for @abend_belohnung_laedt.
  ///
  /// In de, this message translates to:
  /// **'Die Belohnung wird gezählt …'**
  String get abend_belohnung_laedt;

  /// No description provided for @abend_belohnung_fehler.
  ///
  /// In de, this message translates to:
  /// **'Die Belohnung konnte nicht verbucht werden.'**
  String get abend_belohnung_fehler;

  /// No description provided for @abend_belohnung_detektei.
  ///
  /// In de, this message translates to:
  /// **'Zur Detektei'**
  String get abend_belohnung_detektei;

  /// No description provided for @karten_erkunden_erfolg_folge.
  ///
  /// In de, this message translates to:
  /// **'Ein Fund für die Sammlung. Du gewinnst {min} Nachtminuten.'**
  String karten_erkunden_erfolg_folge(int min);

  /// No description provided for @karten_erkunden_teilerfolg_folge.
  ///
  /// In de, this message translates to:
  /// **'Ein kleiner Fund für die Sammlung. Die Nachtzeit bleibt, wie sie ist.'**
  String get karten_erkunden_teilerfolg_folge;

  /// No description provided for @karten_erkunden_pech_folge.
  ///
  /// In de, this message translates to:
  /// **'Nur ein Missgeschick. Das kostet {min} Nachtminuten, dafür gibt es eine Marke.'**
  String karten_erkunden_pech_folge(int min);

  /// No description provided for @abend_belohnung_ansehen.
  ///
  /// In de, this message translates to:
  /// **'Belohnung ansehen'**
  String get abend_belohnung_ansehen;

  /// No description provided for @online_einstellungen_hinweis.
  ///
  /// In de, this message translates to:
  /// **'Wie viele Rollen es gibt, legst du gleich in der Lobby fest. Freie Rollen übernehmen Bots.'**
  String get online_einstellungen_hinweis;

  /// No description provided for @online_raum_oeffnen.
  ///
  /// In de, this message translates to:
  /// **'Raum öffnen'**
  String get online_raum_oeffnen;

  /// No description provided for @online_start_hinweis.
  ///
  /// In de, this message translates to:
  /// **'Beim Öffnen verbindet sich dein Gerät mit dem Spielserver. Danach treten die anderen mit dem Raumcode bei.'**
  String get online_start_hinweis;

  /// No description provided for @online_oeffnen_fehler.
  ///
  /// In de, this message translates to:
  /// **'Der Raum konnte nicht angelegt werden.'**
  String get online_oeffnen_fehler;

  /// No description provided for @online_lobby_marke.
  ///
  /// In de, this message translates to:
  /// **'Jeder am eigenen Gerät'**
  String get online_lobby_marke;

  /// No description provided for @online_lobby_titel.
  ///
  /// In de, this message translates to:
  /// **'Lobby'**
  String get online_lobby_titel;

  /// No description provided for @online_lobby_untertitel.
  ///
  /// In de, this message translates to:
  /// **'Die anderen treten mit dem Raumcode bei. Sind alle bereit, startest du den Abend.'**
  String get online_lobby_untertitel;

  /// No description provided for @online_lobby_verbinde.
  ///
  /// In de, this message translates to:
  /// **'Raum wird geöffnet …'**
  String get online_lobby_verbinde;

  /// No description provided for @online_lobby_fehler.
  ///
  /// In de, this message translates to:
  /// **'Der Spielserver ist gerade nicht erreichbar. Prüfe die Internetverbindung und versuche es noch einmal.'**
  String get online_lobby_fehler;

  /// No description provided for @online_abend_starten.
  ///
  /// In de, this message translates to:
  /// **'Abend starten'**
  String get online_abend_starten;

  /// No description provided for @online_code_titel.
  ///
  /// In de, this message translates to:
  /// **'Raumcode'**
  String get online_code_titel;

  /// No description provided for @online_code_semantik.
  ///
  /// In de, this message translates to:
  /// **'Raumcode {code}'**
  String online_code_semantik(String code);

  /// No description provided for @online_code_kopieren.
  ///
  /// In de, this message translates to:
  /// **'Code kopieren'**
  String get online_code_kopieren;

  /// No description provided for @online_link_kopieren.
  ///
  /// In de, this message translates to:
  /// **'Link kopieren'**
  String get online_link_kopieren;

  /// Knopf neben dem Raumcode am Handy: öffnet das Teilen des Systems
  ///
  /// In de, this message translates to:
  /// **'Einladung teilen'**
  String get online_einladung_teilen;

  /// No description provided for @online_einladung_betreff.
  ///
  /// In de, this message translates to:
  /// **'Einladung zum Krimi-Abend'**
  String get online_einladung_betreff;

  /// Nachricht, die der Gastgeber verschickt
  ///
  /// In de, this message translates to:
  /// **'Komm zu unserem Krimi-Abend! Öffne den Link, dann bist du dabei. Du musst nichts installieren.\n{link}\nRaumcode: {code}'**
  String online_einladung_text(String link, String code);

  /// No description provided for @online_kopiert.
  ///
  /// In de, this message translates to:
  /// **'Kopiert'**
  String get online_kopiert;

  /// No description provided for @online_qr_semantik.
  ///
  /// In de, this message translates to:
  /// **'QR-Code zum Beitreten'**
  String get online_qr_semantik;

  /// No description provided for @online_qr_hinweis.
  ///
  /// In de, this message translates to:
  /// **'Scannen oder in der Detektei auf „Beitreten“ tippen und den Code eingeben.'**
  String get online_qr_hinweis;

  /// No description provided for @online_qr_hinweis_web.
  ///
  /// In de, this message translates to:
  /// **'Mit der Handykamera scannen. Mitspielen geht direkt im Browser, ohne Installation.'**
  String get online_qr_hinweis_web;

  /// No description provided for @online_tisch_titel.
  ///
  /// In de, this message translates to:
  /// **'Am Tisch'**
  String get online_tisch_titel;

  /// No description provided for @online_tisch_leer.
  ///
  /// In de, this message translates to:
  /// **'Noch ist niemand beigetreten.'**
  String get online_tisch_leer;

  /// No description provided for @online_spielleitung.
  ///
  /// In de, this message translates to:
  /// **'Gastgeber'**
  String get online_spielleitung;

  /// No description provided for @online_bereit.
  ///
  /// In de, this message translates to:
  /// **'Bereit'**
  String get online_bereit;

  /// Lobby: wie viele Gäste „Bereit“ getippt haben.
  ///
  /// In de, this message translates to:
  /// **'{bereit} von {alle} bereit'**
  String online_bereit_stand(int bereit, int alle);

  /// No description provided for @online_nicht_bereit.
  ///
  /// In de, this message translates to:
  /// **'Nicht bereit'**
  String get online_nicht_bereit;

  /// No description provided for @online_getrennt.
  ///
  /// In de, this message translates to:
  /// **'Getrennt'**
  String get online_getrennt;

  /// No description provided for @online_verbunden.
  ///
  /// In de, this message translates to:
  /// **'Verbunden'**
  String get online_verbunden;

  /// No description provided for @online_assistenz.
  ///
  /// In de, this message translates to:
  /// **'Assistenz'**
  String get online_assistenz;

  /// No description provided for @online_alle_bereit.
  ///
  /// In de, this message translates to:
  /// **'Alle sind bereit.'**
  String get online_alle_bereit;

  /// No description provided for @online_warten_bereit.
  ///
  /// In de, this message translates to:
  /// **'Warten, bis alle bereit sind.'**
  String get online_warten_bereit;

  /// No description provided for @online_rollen_titel.
  ///
  /// In de, this message translates to:
  /// **'Rollen'**
  String get online_rollen_titel;

  /// No description provided for @online_rollen_anzahl.
  ///
  /// In de, this message translates to:
  /// **'{n} Rollen'**
  String online_rollen_anzahl(int n);

  /// No description provided for @online_rollen_weniger.
  ///
  /// In de, this message translates to:
  /// **'Weniger Rollen'**
  String get online_rollen_weniger;

  /// No description provided for @online_rollen_mehr.
  ///
  /// In de, this message translates to:
  /// **'Mehr Rollen'**
  String get online_rollen_mehr;

  /// No description provided for @online_rollen_bots.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =0{Alle Rollen sind mit Gästen besetzt.} =1{Ein Bot übernimmt die freie Rolle.} other{{n} Bots übernehmen die freien Rollen.}}'**
  String online_rollen_bots(int n);

  /// No description provided for @online_rollen_hinweis.
  ///
  /// In de, this message translates to:
  /// **'Mindestens so viele Rollen wie Gäste, höchstens so viele, wie die Akte kennt.'**
  String get online_rollen_hinweis;

  /// No description provided for @online_schliessen_titel.
  ///
  /// In de, this message translates to:
  /// **'Raum schließen?'**
  String get online_schliessen_titel;

  /// No description provided for @online_schliessen_text.
  ///
  /// In de, this message translates to:
  /// **'Alle, die schon beigetreten sind, werden getrennt.'**
  String get online_schliessen_text;

  /// No description provided for @online_schliessen_ja.
  ///
  /// In de, this message translates to:
  /// **'Raum schließen'**
  String get online_schliessen_ja;

  /// No description provided for @online_schliessen_nein.
  ///
  /// In de, this message translates to:
  /// **'Weiter warten'**
  String get online_schliessen_nein;

  /// No description provided for @online_leiste_raum.
  ///
  /// In de, this message translates to:
  /// **'Raum {code}'**
  String online_leiste_raum(String code);

  /// No description provided for @online_leiste_online.
  ///
  /// In de, this message translates to:
  /// **'{n} von {gesamt} Gästen online'**
  String online_leiste_online(int n, int gesamt);

  /// No description provided for @online_menue.
  ///
  /// In de, this message translates to:
  /// **'Raum und Gäste'**
  String get online_menue;

  /// No description provided for @online_beenden.
  ///
  /// In de, this message translates to:
  /// **'Abend beenden'**
  String get online_beenden;

  /// No description provided for @online_beenden_titel.
  ///
  /// In de, this message translates to:
  /// **'Abend für alle beenden?'**
  String get online_beenden_titel;

  /// No description provided for @online_beenden_text.
  ///
  /// In de, this message translates to:
  /// **'Alle Gäste werden getrennt. Der Abend lässt sich danach nicht fortsetzen.'**
  String get online_beenden_text;

  /// No description provided for @online_beenden_ja.
  ///
  /// In de, this message translates to:
  /// **'Abend beenden'**
  String get online_beenden_ja;

  /// No description provided for @online_beenden_nein.
  ///
  /// In de, this message translates to:
  /// **'Weiterspielen'**
  String get online_beenden_nein;

  /// No description provided for @online_rollen_erklaerung.
  ///
  /// In de, this message translates to:
  /// **'Jede Person liest ihre Rolle auf dem eigenen Gerät. Du hast keine Rolle zu lesen.'**
  String get online_rollen_erklaerung;

  /// No description provided for @online_rollen_warten.
  ///
  /// In de, this message translates to:
  /// **'Warten auf die Gäste: {x} von {y} haben ihre Rolle gelesen'**
  String online_rollen_warten(int x, int y);

  /// No description provided for @online_rollen_alle.
  ///
  /// In de, this message translates to:
  /// **'Alle Gäste haben ihre Rolle gelesen.'**
  String get online_rollen_alle;

  /// No description provided for @online_rollen_ohne_gaeste.
  ///
  /// In de, this message translates to:
  /// **'Alle Rollen spielen Bots. Es kann weitergehen.'**
  String get online_rollen_ohne_gaeste;

  /// No description provided for @online_rollen_gelesen.
  ///
  /// In de, this message translates to:
  /// **'Gelesen'**
  String get online_rollen_gelesen;

  /// No description provided for @online_rollen_liest.
  ///
  /// In de, this message translates to:
  /// **'Liest noch'**
  String get online_rollen_liest;

  /// No description provided for @online_wahl_hinweis.
  ///
  /// In de, this message translates to:
  /// **'Die Gäste wählen auf ihren Geräten. Die Bots stimmen von selbst ab.'**
  String get online_wahl_hinweis;

  /// No description provided for @online_wahl_fortschritt.
  ///
  /// In de, this message translates to:
  /// **'{x} von {y} Gästen haben abgestimmt'**
  String online_wahl_fortschritt(int x, int y);

  /// No description provided for @online_wahl_nur_bots.
  ///
  /// In de, this message translates to:
  /// **'Alle Rollen spielen Bots, sie haben von selbst abgestimmt.'**
  String get online_wahl_nur_bots;

  /// No description provided for @online_wahl_abgegeben_kurz.
  ///
  /// In de, this message translates to:
  /// **'Abgestimmt'**
  String get online_wahl_abgegeben_kurz;

  /// No description provided for @online_wahl_waehlt.
  ///
  /// In de, this message translates to:
  /// **'Wählt noch'**
  String get online_wahl_waehlt;

  /// No description provided for @online_wuerfelt.
  ///
  /// In de, this message translates to:
  /// **'{name} würfelt …'**
  String online_wuerfelt(String name);

  /// No description provided for @online_fehler_nicht_bereit.
  ///
  /// In de, this message translates to:
  /// **'Noch nicht alle sind bereit.'**
  String get online_fehler_nicht_bereit;

  /// No description provided for @online_fehler_nicht_dran.
  ///
  /// In de, this message translates to:
  /// **'Du bist gerade nicht mit Würfeln dran.'**
  String get online_fehler_nicht_dran;

  /// No description provided for @online_fehler_phase.
  ///
  /// In de, this message translates to:
  /// **'Das geht in diesem Abschnitt gerade nicht.'**
  String get online_fehler_phase;

  /// No description provided for @online_fehler_schon_gewaehlt.
  ///
  /// In de, this message translates to:
  /// **'Du hast schon gewählt.'**
  String get online_fehler_schon_gewaehlt;

  /// No description provided for @online_fehler_keine_antwort.
  ///
  /// In de, this message translates to:
  /// **'Keine Antwort vom Gastgeber. Versuche es noch einmal.'**
  String get online_fehler_keine_antwort;

  /// No description provided for @online_fehler_allgemein.
  ///
  /// In de, this message translates to:
  /// **'Das hat nicht geklappt. Versuche es noch einmal.'**
  String get online_fehler_allgemein;

  /// No description provided for @online_fehler_code.
  ///
  /// In de, this message translates to:
  /// **'Diesen Raumcode gibt es nicht. Er hat sechs Zeichen, nie ein B, G, I, O, Q, S oder Z und nur die Ziffern 3, 4, 7 und 9.'**
  String get online_fehler_code;

  /// No description provided for @online_fehler_relay.
  ///
  /// In de, this message translates to:
  /// **'Der Spielserver ist gerade nicht erreichbar. Prüfe deine Internetverbindung und versuche es noch einmal.'**
  String get online_fehler_relay;

  /// No description provided for @online_fehler_kein_raum.
  ///
  /// In de, this message translates to:
  /// **'Es gibt keinen Raum mit diesem Code, oder der Gastgeber ist nicht online.'**
  String get online_fehler_kein_raum;

  /// No description provided for @online_fehler_zeit.
  ///
  /// In de, this message translates to:
  /// **'Keine Antwort in der Zeit. Versuche es noch einmal.'**
  String get online_fehler_zeit;

  /// No description provided for @online_fehler_voll.
  ///
  /// In de, this message translates to:
  /// **'Der Raum ist voll.'**
  String get online_fehler_voll;

  /// No description provided for @online_fehler_gestartet.
  ///
  /// In de, this message translates to:
  /// **'Der Abend hat schon begonnen.'**
  String get online_fehler_gestartet;

  /// No description provided for @online_fehler_proto.
  ///
  /// In de, this message translates to:
  /// **'Diese App-Version passt nicht zum Raum. Aktualisiere die App.'**
  String get online_fehler_proto;

  /// No description provided for @online_fehler_inhalt.
  ///
  /// In de, this message translates to:
  /// **'Die Fassungen der Akten passen nicht zusammen. Aktualisiere die App auf beiden Geräten.'**
  String get online_fehler_inhalt;

  /// No description provided for @online_fehler_name.
  ///
  /// In de, this message translates to:
  /// **'Bitte gib einen Namen ein.'**
  String get online_fehler_name;

  /// No description provided for @online_beitreten_marke.
  ///
  /// In de, this message translates to:
  /// **'Online-Abend'**
  String get online_beitreten_marke;

  /// No description provided for @online_beitreten_titel.
  ///
  /// In de, this message translates to:
  /// **'Einem Abend beitreten'**
  String get online_beitreten_titel;

  /// No description provided for @online_beitreten_untertitel.
  ///
  /// In de, this message translates to:
  /// **'Gib den Raumcode ein, den der Gastgeber zeigt.'**
  String get online_beitreten_untertitel;

  /// No description provided for @online_code_feld.
  ///
  /// In de, this message translates to:
  /// **'Raumcode'**
  String get online_code_feld;

  /// No description provided for @online_code_platzhalter.
  ///
  /// In de, this message translates to:
  /// **'ABC-DEF'**
  String get online_code_platzhalter;

  /// No description provided for @online_name_feld.
  ///
  /// In de, this message translates to:
  /// **'Dein Name'**
  String get online_name_feld;

  /// No description provided for @online_name_platzhalter.
  ///
  /// In de, this message translates to:
  /// **'So heißt du am Tisch'**
  String get online_name_platzhalter;

  /// No description provided for @online_beitreten_los.
  ///
  /// In de, this message translates to:
  /// **'Beitreten'**
  String get online_beitreten_los;

  /// No description provided for @online_beitreten_laeuft.
  ///
  /// In de, this message translates to:
  /// **'Verbinde …'**
  String get online_beitreten_laeuft;

  /// No description provided for @online_zurueck_in_raum.
  ///
  /// In de, this message translates to:
  /// **'Zurück in Raum {code}'**
  String online_zurueck_in_raum(String code);

  /// No description provided for @online_zurueck_hinweis.
  ///
  /// In de, this message translates to:
  /// **'Du hast noch einen Platz in diesem Abend.'**
  String get online_zurueck_hinweis;

  /// No description provided for @online_vergessen.
  ///
  /// In de, this message translates to:
  /// **'Vergessen'**
  String get online_vergessen;

  /// No description provided for @online_zurueck_zum_abend.
  ///
  /// In de, this message translates to:
  /// **'Zurück zum Abend {code}'**
  String online_zurueck_zum_abend(String code);

  /// No description provided for @online_zurueck_gastgeber_hinweis.
  ///
  /// In de, this message translates to:
  /// **'Du führst diesen Abend. Er ist auf diesem Gerät gespeichert.'**
  String get online_zurueck_gastgeber_hinweis;

  /// No description provided for @online_verwerfen.
  ///
  /// In de, this message translates to:
  /// **'Verwerfen'**
  String get online_verwerfen;

  /// No description provided for @online_rueckkehr_fehler.
  ///
  /// In de, this message translates to:
  /// **'Die Rückkehr hat nicht geklappt.'**
  String get online_rueckkehr_fehler;

  /// No description provided for @online_status_verbinde.
  ///
  /// In de, this message translates to:
  /// **'Verbinde …'**
  String get online_status_verbinde;

  /// No description provided for @online_status_pausiert.
  ///
  /// In de, this message translates to:
  /// **'Gastgeber getrennt, Abend pausiert'**
  String get online_status_pausiert;

  /// No description provided for @online_status_geschlossen.
  ///
  /// In de, this message translates to:
  /// **'Der Abend wurde beendet.'**
  String get online_status_geschlossen;

  /// No description provided for @online_status_getrennt.
  ///
  /// In de, this message translates to:
  /// **'Keine Verbindung. Prüfe dein Internet. Dein Platz bleibt reserviert.'**
  String get online_status_getrennt;

  /// No description provided for @online_lobby_getrennt.
  ///
  /// In de, this message translates to:
  /// **'Die Verbindung zum Spielserver ist weg. Gäste können gerade nicht beitreten, und der Abend lässt sich nicht starten. Dein Gerät verbindet sich von selbst neu.'**
  String get online_lobby_getrennt;

  /// No description provided for @online_leiste_getrennt.
  ///
  /// In de, this message translates to:
  /// **'Verbindung weg: Gäste erfahren gerade nichts'**
  String get online_leiste_getrennt;

  /// No description provided for @online_zur_detektei.
  ///
  /// In de, this message translates to:
  /// **'Zur Detektei'**
  String get online_zur_detektei;

  /// No description provided for @online_gast_marke.
  ///
  /// In de, this message translates to:
  /// **'Raum {code}'**
  String online_gast_marke(String code);

  /// No description provided for @online_gast_lobby_titel.
  ///
  /// In de, this message translates to:
  /// **'Warten auf den Start'**
  String get online_gast_lobby_titel;

  /// No description provided for @online_gast_lobby_hinweis.
  ///
  /// In de, this message translates to:
  /// **'Tippe auf „Bereit“. Sind alle bereit, startet der Gastgeber den Abend.'**
  String get online_gast_lobby_hinweis;

  /// No description provided for @online_bereit_knopf.
  ///
  /// In de, this message translates to:
  /// **'Bereit'**
  String get online_bereit_knopf;

  /// No description provided for @online_bereit_zurueck.
  ///
  /// In de, this message translates to:
  /// **'Doch nicht bereit'**
  String get online_bereit_zurueck;

  /// No description provided for @online_rolle_marke.
  ///
  /// In de, this message translates to:
  /// **'Deine Rolle'**
  String get online_rolle_marke;

  /// No description provided for @online_dossier_wer.
  ///
  /// In de, this message translates to:
  /// **'Wer ich bin'**
  String get online_dossier_wer;

  /// No description provided for @online_dossier_ziel.
  ///
  /// In de, this message translates to:
  /// **'Mein Ziel'**
  String get online_dossier_ziel;

  /// No description provided for @online_dossier_weiss.
  ///
  /// In de, this message translates to:
  /// **'Was ich weiß'**
  String get online_dossier_weiss;

  /// No description provided for @online_dossier_verbirgt.
  ///
  /// In de, this message translates to:
  /// **'Was ich verberge'**
  String get online_dossier_verbirgt;

  /// No description provided for @online_dossier_tarnung.
  ///
  /// In de, this message translates to:
  /// **'Meine Tarngeschichte'**
  String get online_dossier_tarnung;

  /// No description provided for @online_dossier_tatwissen.
  ///
  /// In de, this message translates to:
  /// **'Was wirklich geschah'**
  String get online_dossier_tatwissen;

  /// No description provided for @online_dossier_besetzung.
  ///
  /// In de, this message translates to:
  /// **'Besetzung'**
  String get online_dossier_besetzung;

  /// No description provided for @online_dossier_aufdecken.
  ///
  /// In de, this message translates to:
  /// **'Aufdecken'**
  String get online_dossier_aufdecken;

  /// No description provided for @online_dossier_zudecken.
  ///
  /// In de, this message translates to:
  /// **'Wieder zudecken'**
  String get online_dossier_zudecken;

  /// No description provided for @online_dossier_stempel.
  ///
  /// In de, this message translates to:
  /// **'Geheim'**
  String get online_dossier_stempel;

  /// No description provided for @online_gelesen_knopf.
  ///
  /// In de, this message translates to:
  /// **'Gelesen'**
  String get online_gelesen_knopf;

  /// No description provided for @online_gelesen_warten.
  ///
  /// In de, this message translates to:
  /// **'Du hast deine Rolle gelesen. Es geht weiter, sobald alle gelesen haben.'**
  String get online_gelesen_warten;

  /// No description provided for @online_assistenz_text.
  ///
  /// In de, this message translates to:
  /// **'Du hast keine eigene Rolle und verfolgst den öffentlichen Verlauf des Abends mit.'**
  String get online_assistenz_text;

  /// No description provided for @online_meine_rolle.
  ///
  /// In de, this message translates to:
  /// **'Meine Rolle: {name}'**
  String online_meine_rolle(String name);

  /// No description provided for @online_warten_spielleitung.
  ///
  /// In de, this message translates to:
  /// **'Gleich geht es weiter …'**
  String get online_warten_spielleitung;

  /// No description provided for @online_runde.
  ///
  /// In de, this message translates to:
  /// **'Runde {n}'**
  String online_runde(int n);

  /// No description provided for @online_erzaehler_titel.
  ///
  /// In de, this message translates to:
  /// **'Erzähler'**
  String get online_erzaehler_titel;

  /// No description provided for @online_phase_rollen.
  ///
  /// In de, this message translates to:
  /// **'Die Rollen werden gelesen'**
  String get online_phase_rollen;

  /// No description provided for @online_phase_intro.
  ///
  /// In de, this message translates to:
  /// **'Die Nacht beginnt'**
  String get online_phase_intro;

  /// No description provided for @online_phase_gespraeche.
  ///
  /// In de, this message translates to:
  /// **'Gespräche'**
  String get online_phase_gespraeche;

  /// No description provided for @online_phase_entscheidungen.
  ///
  /// In de, this message translates to:
  /// **'Ermittlung'**
  String get online_phase_entscheidungen;

  /// No description provided for @online_phase_gruppenwahl.
  ///
  /// In de, this message translates to:
  /// **'Gruppenwahl'**
  String get online_phase_gruppenwahl;

  /// No description provided for @online_phase_bonus.
  ///
  /// In de, this message translates to:
  /// **'Ein Hinweis'**
  String get online_phase_bonus;

  /// No description provided for @online_phase_resuemee.
  ///
  /// In de, this message translates to:
  /// **'Zwischenresümee'**
  String get online_phase_resuemee;

  /// No description provided for @online_phase_anklage.
  ///
  /// In de, this message translates to:
  /// **'Anklage'**
  String get online_phase_anklage;

  /// No description provided for @online_phase_finale.
  ///
  /// In de, this message translates to:
  /// **'Finale'**
  String get online_phase_finale;

  /// No description provided for @online_phase_aufloesung.
  ///
  /// In de, this message translates to:
  /// **'Auflösung'**
  String get online_phase_aufloesung;

  /// No description provided for @online_phase_ende.
  ///
  /// In de, this message translates to:
  /// **'Ende des Abends'**
  String get online_phase_ende;

  /// No description provided for @online_phase_unbekannt.
  ///
  /// In de, this message translates to:
  /// **'Der Abend läuft'**
  String get online_phase_unbekannt;

  /// No description provided for @online_gespraeche_titel.
  ///
  /// In de, this message translates to:
  /// **'Deine Gespräche in dieser Runde'**
  String get online_gespraeche_titel;

  /// No description provided for @online_gespraeche_keine.
  ///
  /// In de, this message translates to:
  /// **'In dieser Runde hast du kein Pflichtgespräch.'**
  String get online_gespraeche_keine;

  /// No description provided for @online_gespraech_mit.
  ///
  /// In de, this message translates to:
  /// **'Gespräch mit {name}'**
  String online_gespraech_mit(String name);

  /// No description provided for @online_gespraech_thema.
  ///
  /// In de, this message translates to:
  /// **'Thema'**
  String get online_gespraech_thema;

  /// No description provided for @online_gespraech_ziel.
  ///
  /// In de, this message translates to:
  /// **'Dein Ziel'**
  String get online_gespraech_ziel;

  /// No description provided for @online_gespraech_eroeffnung.
  ///
  /// In de, this message translates to:
  /// **'Eröffnung'**
  String get online_gespraech_eroeffnung;

  /// No description provided for @online_bots_titel.
  ///
  /// In de, this message translates to:
  /// **'Was am Tisch zu hören ist'**
  String get online_bots_titel;

  /// No description provided for @online_bot_spricht.
  ///
  /// In de, this message translates to:
  /// **'{sprecher} spricht mit {partner}'**
  String online_bot_spricht(String sprecher, String partner);

  /// No description provided for @online_preisgabe.
  ///
  /// In de, this message translates to:
  /// **'Verrät'**
  String get online_preisgabe;

  /// No description provided for @online_frage_titel.
  ///
  /// In de, this message translates to:
  /// **'Die Frage'**
  String get online_frage_titel;

  /// No description provided for @online_gewaehlt_titel.
  ///
  /// In de, this message translates to:
  /// **'Gewählt'**
  String get online_gewaehlt_titel;

  /// No description provided for @online_optionen_titel.
  ///
  /// In de, this message translates to:
  /// **'Zur Wahl stehen'**
  String get online_optionen_titel;

  /// No description provided for @online_ermittlung_wartet.
  ///
  /// In de, this message translates to:
  /// **'Der Detektiv wählt gerade …'**
  String get online_ermittlung_wartet;

  /// No description provided for @online_ermittlung_fertig.
  ///
  /// In de, this message translates to:
  /// **'Die Ermittlung dieser Runde ist abgeschlossen. Gleich geht es zur Gruppenwahl.'**
  String get online_ermittlung_fertig;

  /// Dein Moment (Finale §3.1): Nach der Ermittlung kommt das Flüstern statt der Gruppenwahl
  ///
  /// In de, this message translates to:
  /// **'Die Ermittlung dieser Runde ist abgeschlossen. Gleich zeigt sich, ob die Runde dem Detektiv etwas zuflüstert.'**
  String get online_ermittlung_fertig_moment;

  /// No description provided for @online_nachtzeit.
  ///
  /// In de, this message translates to:
  /// **'Nachtzeit: {min} Min.'**
  String online_nachtzeit(int min);

  /// No description provided for @online_marken.
  ///
  /// In de, this message translates to:
  /// **'Marken: {n}'**
  String online_marken(int n);

  /// No description provided for @online_auftakt.
  ///
  /// In de, this message translates to:
  /// **'Der erste Wurf: Die Gruppe sucht nach Spuren.'**
  String get online_auftakt;

  /// No description provided for @online_abstecher.
  ///
  /// In de, this message translates to:
  /// **'Der Detektiv erkundet einen Ort.'**
  String get online_abstecher;

  /// No description provided for @online_zug_aktion.
  ///
  /// In de, this message translates to:
  /// **'Der Detektiv ist unterwegs …'**
  String get online_zug_aktion;

  /// No description provided for @online_wuerfel_titel.
  ///
  /// In de, this message translates to:
  /// **'Würfel'**
  String get online_wuerfel_titel;

  /// No description provided for @online_wuerfel_du.
  ///
  /// In de, this message translates to:
  /// **'Du würfelst für die Gruppe.'**
  String get online_wuerfel_du;

  /// No description provided for @online_chancen.
  ///
  /// In de, this message translates to:
  /// **'Chancen (Modifikator {mod})'**
  String online_chancen(int mod);

  /// No description provided for @online_stufe_erfolg.
  ///
  /// In de, this message translates to:
  /// **'Erfolg'**
  String get online_stufe_erfolg;

  /// No description provided for @online_stufe_teilerfolg.
  ///
  /// In de, this message translates to:
  /// **'Teilerfolg'**
  String get online_stufe_teilerfolg;

  /// No description provided for @online_stufe_pech.
  ///
  /// In de, this message translates to:
  /// **'Pech'**
  String get online_stufe_pech;

  /// No description provided for @online_marke_einsetzen.
  ///
  /// In de, this message translates to:
  /// **'Marke einsetzen'**
  String get online_marke_einsetzen;

  /// No description provided for @online_werkzeug_einsetzen.
  ///
  /// In de, this message translates to:
  /// **'Werkzeug-Karte einsetzen: {titel} (+1)'**
  String online_werkzeug_einsetzen(String titel);

  /// No description provided for @online_wuerfeln_knopf.
  ///
  /// In de, this message translates to:
  /// **'Würfeln'**
  String get online_wuerfeln_knopf;

  /// No description provided for @online_wurf_titel.
  ///
  /// In de, this message translates to:
  /// **'Wurf'**
  String get online_wurf_titel;

  /// No description provided for @online_wurf_rechnung.
  ///
  /// In de, this message translates to:
  /// **'{a} + {b} + {mod} = {summe}'**
  String online_wurf_rechnung(int a, int b, int mod, int summe);

  /// No description provided for @online_wurf_garantie.
  ///
  /// In de, this message translates to:
  /// **'Pech-Garantie: Pech zählt als Teilerfolg.'**
  String get online_wurf_garantie;

  /// No description provided for @online_wurf_zeile.
  ///
  /// In de, this message translates to:
  /// **'{stufe}: {a} + {b} + {mod} = {summe}'**
  String online_wurf_zeile(String stufe, int a, int b, int mod, int summe);

  /// No description provided for @online_wuerfe_titel.
  ///
  /// In de, this message translates to:
  /// **'Würfelprotokoll'**
  String get online_wuerfe_titel;

  /// No description provided for @online_tischruf_wartet.
  ///
  /// In de, this message translates to:
  /// **'Pech. Der Detektiv entscheidet, wie es weitergeht.'**
  String get online_tischruf_wartet;

  /// No description provided for @online_fund_titel.
  ///
  /// In de, this message translates to:
  /// **'Fund'**
  String get online_fund_titel;

  /// No description provided for @online_fund_wartet.
  ///
  /// In de, this message translates to:
  /// **'Der Detektiv liest den Fund.'**
  String get online_fund_wartet;

  /// No description provided for @online_notizbuch_titel.
  ///
  /// In de, this message translates to:
  /// **'Notizbuch'**
  String get online_notizbuch_titel;

  /// No description provided for @online_wahl_titel.
  ///
  /// In de, this message translates to:
  /// **'Deine Wahl in dieser Runde'**
  String get online_wahl_titel;

  /// No description provided for @online_wahl_geheim.
  ///
  /// In de, this message translates to:
  /// **'Niemand sieht, was du wählst. Tippe eine Karte an und gib deine Wahl ab.'**
  String get online_wahl_geheim;

  /// No description provided for @online_wahl_abgeben.
  ///
  /// In de, this message translates to:
  /// **'Wahl abgeben'**
  String get online_wahl_abgeben;

  /// No description provided for @online_wahl_abgegeben.
  ///
  /// In de, this message translates to:
  /// **'Deine Stimme ist abgegeben. Warten auf die anderen …'**
  String get online_wahl_abgegeben;

  /// No description provided for @online_wahl_assistenz.
  ///
  /// In de, this message translates to:
  /// **'Die Gruppenwahl läuft. Du hast keine Stimme, weil du keine Rolle hast.'**
  String get online_wahl_assistenz;

  /// No description provided for @online_verdaechtige_titel.
  ///
  /// In de, this message translates to:
  /// **'Verdächtige'**
  String get online_verdaechtige_titel;

  /// No description provided for @online_anklage_wartet.
  ///
  /// In de, this message translates to:
  /// **'Der Detektiv erhebt die Anklage gegen eine dieser Personen.'**
  String get online_anklage_wartet;

  /// No description provided for @online_aufloesung_titel.
  ///
  /// In de, this message translates to:
  /// **'Die Auflösung'**
  String get online_aufloesung_titel;

  /// No description provided for @online_aufloesung_taeter.
  ///
  /// In de, this message translates to:
  /// **'Täter oder Täterin'**
  String get online_aufloesung_taeter;

  /// No description provided for @online_aufloesung_punkte.
  ///
  /// In de, this message translates to:
  /// **'Richtige Entscheidungen'**
  String get online_aufloesung_punkte;

  /// No description provided for @online_aufloesung_ende.
  ///
  /// In de, this message translates to:
  /// **'Ende'**
  String get online_aufloesung_ende;

  /// No description provided for @online_aufloesung_code.
  ///
  /// In de, this message translates to:
  /// **'Fall-Code'**
  String get online_aufloesung_code;

  /// Gast im Online-Abend: Knopf, der die Musik des Abends auch auf dem eigenen Gerät spielt
  ///
  /// In de, this message translates to:
  /// **'Musik hier abspielen'**
  String get online_musik_an;

  /// Gast im Online-Abend: Knopf, der die Musik auf dem eigenen Gerät wieder ausschaltet
  ///
  /// In de, this message translates to:
  /// **'Musik hier ausschalten'**
  String get online_musik_aus;

  /// Gast im Online-Abend: Meldung nach dem Einschalten der Musik auf dem eigenen Gerät
  ///
  /// In de, this message translates to:
  /// **'Die Musik läuft jetzt auch hier. Sitzt ihr am selben Tisch, schaltet sie besser wieder aus.'**
  String get online_musik_hinweis;

  /// No description provided for @online_verlassen.
  ///
  /// In de, this message translates to:
  /// **'Abend verlassen'**
  String get online_verlassen;

  /// No description provided for @online_verlassen_titel.
  ///
  /// In de, this message translates to:
  /// **'Abend verlassen?'**
  String get online_verlassen_titel;

  /// No description provided for @online_verlassen_text.
  ///
  /// In de, this message translates to:
  /// **'Du verlierst deinen Platz und deine Rolle in diesem Abend.'**
  String get online_verlassen_text;

  /// No description provided for @online_verlassen_ja.
  ///
  /// In de, this message translates to:
  /// **'Verlassen'**
  String get online_verlassen_ja;

  /// No description provided for @online_verlassen_nein.
  ///
  /// In de, this message translates to:
  /// **'Bleiben'**
  String get online_verlassen_nein;

  /// No description provided for @abend2_auftrag.
  ///
  /// In de, this message translates to:
  /// **'Ermittlungsauftrag'**
  String get abend2_auftrag;

  /// No description provided for @abend2_beweisstueck.
  ///
  /// In de, this message translates to:
  /// **'Beweisstück Nr. {nr}'**
  String abend2_beweisstueck(String nr);

  /// No description provided for @abend2_angeklagt.
  ///
  /// In de, this message translates to:
  /// **'Angeklagt'**
  String get abend2_angeklagt;

  /// No description provided for @online_bot_stempel.
  ///
  /// In de, this message translates to:
  /// **'Bot'**
  String get online_bot_stempel;

  /// No description provided for @detektei_dienstausweis.
  ///
  /// In de, this message translates to:
  /// **'Dienstausweis'**
  String get detektei_dienstausweis;

  /// No description provided for @detektei_dienstgrad.
  ///
  /// In de, this message translates to:
  /// **'Dienstgrad'**
  String get detektei_dienstgrad;

  /// No description provided for @detektei_akte_lage.
  ///
  /// In de, this message translates to:
  /// **'Die Lage'**
  String get detektei_akte_lage;

  /// No description provided for @detektei_akte_schauplatz.
  ///
  /// In de, this message translates to:
  /// **'Schauplatz'**
  String get detektei_akte_schauplatz;

  /// No description provided for @detektei_akte_anlass.
  ///
  /// In de, this message translates to:
  /// **'Anlass'**
  String get detektei_akte_anlass;

  /// No description provided for @detektei_akte_zeitpunkt.
  ///
  /// In de, this message translates to:
  /// **'Zeitpunkt'**
  String get detektei_akte_zeitpunkt;

  /// Tonschalter: Zustand an (Bildschirmleser, Tooltip)
  ///
  /// In de, this message translates to:
  /// **'Ton an'**
  String get ton_an;

  /// Tonschalter: Zustand aus (Bildschirmleser, Tooltip)
  ///
  /// In de, this message translates to:
  /// **'Ton aus'**
  String get ton_aus;

  /// Karte: Aktion an einem Zeugen für ein Randgespräch
  ///
  /// In de, this message translates to:
  /// **'Ansprechen'**
  String get gespraech_ansprechen;

  /// Kopf des Gesprächsprotokolls
  ///
  /// In de, this message translates to:
  /// **'Vernehmung am Rande'**
  String get gespraech_marke;

  /// Knopf am Ende eines Randgesprächs
  ///
  /// In de, this message translates to:
  /// **'Gespräch beenden'**
  String get gespraech_beenden;

  /// Kennzeichnung der eigenen Sätze im Protokoll (passt zu du und Sie)
  ///
  /// In de, this message translates to:
  /// **'Ich'**
  String get gespraech_ich;

  /// Gesprächshaltung
  ///
  /// In de, this message translates to:
  /// **'Freundlich'**
  String get gespraech_haltung_freundlich;

  /// Gesprächshaltung
  ///
  /// In de, this message translates to:
  /// **'Drängen'**
  String get gespraech_haltung_draengen;

  /// Gesprächshaltung
  ///
  /// In de, this message translates to:
  /// **'Bluffen'**
  String get gespraech_haltung_bluffen;

  /// Gesprächshaltung: einen Fund vorlegen
  ///
  /// In de, this message translates to:
  /// **'Vorlegen'**
  String get gespraech_haltung_vorlegen;

  /// Überschrift der Epiloge nach der Auflösung
  ///
  /// In de, this message translates to:
  /// **'Nachspiel'**
  String get nachspiel_titel;

  /// Unterzeile des Nachspiels
  ///
  /// In de, this message translates to:
  /// **'Was aus den Zeugen wurde'**
  String get nachspiel_hinweis;

  /// Detektei: Formularkopf der Schnellstart-Akte für neue Spielende
  ///
  /// In de, this message translates to:
  /// **'Dein erster Fall'**
  String get erster_fall_marke;

  /// Detektei: Text der Schnellstart-Akte
  ///
  /// In de, this message translates to:
  /// **'Ein Fest im Schlosskeller, ein Knall, dann ist es dunkel. Du ermittelst allein, Bots spielen die Gäste.'**
  String get erster_fall_text;

  /// Detektei: Knopf der Schnellstart-Akte
  ///
  /// In de, this message translates to:
  /// **'Sofort ermitteln'**
  String get erster_fall_los;

  /// Detektei: Hinweis unter dem Schnellstart
  ///
  /// In de, this message translates to:
  /// **'Alles Weitere zeigt dir der Abend unterwegs.'**
  String get erster_fall_hinweis;

  /// Detektei: Knopf für den abgelegten Abend
  ///
  /// In de, this message translates to:
  /// **'Abend fortsetzen'**
  String get abend_fortsetzen;

  /// Detektei: Hinweis unter „Abend fortsetzen“ vor der ersten Runde
  ///
  /// In de, this message translates to:
  /// **'{akte}. Es geht genau dort weiter, wo der Abend stand.'**
  String abend_fortsetzen_hinweis(String akte);

  /// Detektei: Hinweis unter „Abend fortsetzen“ mit Runde
  ///
  /// In de, this message translates to:
  /// **'{akte}, Runde {runde}. Es geht genau dort weiter, wo der Abend stand.'**
  String abend_fortsetzen_runde(String akte, int runde);

  /// Detektei: den abgelegten Abend löschen
  ///
  /// In de, this message translates to:
  /// **'Abend verwerfen'**
  String get abend_fortsetzen_verwerfen;

  /// Detektei: Laden des abgelegten Abends gescheitert; der Stand bleibt
  ///
  /// In de, this message translates to:
  /// **'Der Abend lässt sich gerade nicht öffnen. Versuch es gleich noch einmal.'**
  String get abend_fortsetzen_fehler;

  /// Assistent: Rückfrage, wenn ein abgelegter Abend durch einen neuen ersetzt würde
  ///
  /// In de, this message translates to:
  /// **'Abend ersetzen?'**
  String get abend_ersetzen_titel;

  /// Assistent: Text der Rückfrage
  ///
  /// In de, this message translates to:
  /// **'Ein unterbrochener Abend wartet noch in der Detektei. Ein neuer Abend ersetzt ihn.'**
  String get abend_ersetzen_text;

  /// Assistent: den abgelegten Abend ersetzen
  ///
  /// In de, this message translates to:
  /// **'Neuen Abend beginnen'**
  String get abend_ersetzen_ja;

  /// Assistent: nicht ersetzen
  ///
  /// In de, this message translates to:
  /// **'Zurück'**
  String get abend_ersetzen_nein;

  /// Ende des Abends: Knopf zum Teilen der Teilkarte
  ///
  /// In de, this message translates to:
  /// **'Teilen'**
  String get teilen_knopf;

  /// Teilkarte: Formularkopf
  ///
  /// In de, this message translates to:
  /// **'Abschlussbericht'**
  String get teilen_marke;

  /// Teilkarte: Handschrift unten, wenn es keinen Fall-Code gibt
  ///
  /// In de, this message translates to:
  /// **'Schafft ihr es auch?'**
  String get teilen_aufruf;

  /// Teilkarte: Handschrift über dem Fall-Code
  ///
  /// In de, this message translates to:
  /// **'Spielt denselben Fall:'**
  String get teilen_code_aufruf;

  /// Teilkarte: Fußzeile
  ///
  /// In de, this message translates to:
  /// **'Kostenlos, ohne Werbung, ohne Anmeldung'**
  String get teilen_fuss;

  /// Betreff beim Teilen (E-Mail)
  ///
  /// In de, this message translates to:
  /// **'Mordakte: {akte}'**
  String teilen_betreff(String akte);

  /// Text beim Teilen ohne Fall-Code; nennt nie den Täter
  ///
  /// In de, this message translates to:
  /// **'Fall geschlossen: „{akte}“. {ende}, {punkte} Punkten. Schafft ihr es auch? Mordakte, kostenlos und ohne Werbung.'**
  String teilen_text(String akte, String ende, String punkte);

  /// Text beim Teilen mit Fall-Code; nennt nie den Täter
  ///
  /// In de, this message translates to:
  /// **'Fall geschlossen: „{akte}“. {ende}, {punkte} Punkten. Spielt denselben Fall mit dem Code {code}. Schafft ihr es auch? Mordakte, kostenlos und ohne Werbung.'**
  String teilen_text_code(String akte, String ende, String punkte, String code);

  /// Profil: Abschnitt mit Tonschalter und Lautstärkereglern
  ///
  /// In de, this message translates to:
  /// **'Ton'**
  String get ton_titel;

  /// Profil: Regler für die Musik
  ///
  /// In de, this message translates to:
  /// **'Musik'**
  String get ton_musik;

  /// Regler im Profil: Lautstärke der Erzählerstimme
  ///
  /// In de, this message translates to:
  /// **'Erzähler'**
  String get ton_stimme;

  /// Profil: Überschrift der Schallplatten mit der Musik der gespielten Akten
  ///
  /// In de, this message translates to:
  /// **'Plattenkiste'**
  String get platten_titel;

  /// Profil: Hinweis unter der Überschrift Plattenkiste
  ///
  /// In de, this message translates to:
  /// **'Jede gespielte Akte bringt ihre Musik mit. Tippt eine Platte an, dann läuft sie in der Detektei. Noch ein Tipp dreht sie um.'**
  String get platten_hinweis;

  /// Profil: leere Plattenhülle, deren Akte noch niemand gespielt hat
  ///
  /// In de, this message translates to:
  /// **'Noch verschlossen'**
  String get platten_leer;

  /// Profil: Zusatz für Vorleseprogramme bei der laufenden Platte
  ///
  /// In de, this message translates to:
  /// **'liegt auf'**
  String get platten_laeuft;

  /// Profil: Regler für Klänge (Knöpfe, Stempel, Würfel, Schritte)
  ///
  /// In de, this message translates to:
  /// **'Geräusche'**
  String get ton_effekte;

  /// Profil: Regler für Regen, Wind und Zug im Hintergrund
  ///
  /// In de, this message translates to:
  /// **'Atmosphäre'**
  String get ton_atmosphaere;

  /// Profil: Schalter, der Geräusche wie Donner oder Turmuhr als Zeile einblendet, für alle, die nicht hören oder ohne Ton spielen
  ///
  /// In de, this message translates to:
  /// **'Geräusche als Text zeigen'**
  String get ton_als_text;

  /// Untertitel für Geräusche, kurz, ohne Punkt
  ///
  /// In de, this message translates to:
  /// **'{name, select, donner{Donner grollt} klopfen{Es klopft} telefon{Das Telefon klingelt} turmglocke{Die Turmuhr schlägt} streichholz{Ein Streichholz zischt} wecker{Der Wecker klingelt} fern_kauz{Ein Käuzchen ruft} fern_hund{In der Ferne bellt ein Hund} fern_knarz{Holz knarrt} fern_schritte{Schritte im Stock darüber} fern_tuer{Irgendwo fällt eine Tür ins Schloss} fern_kette{Eine Kette rasselt} fern_laden{Ein Fensterladen klappert} fern_heizung{Die Heizung klopft} fern_auto{Draußen fährt ein Wagen vorbei} fern_bahn{Die Straßenbahn klingelt} fern_pfiff{Die Lokomotive pfeift} fern_weiche{Der Zug poltert über eine Weiche} fern_windspiel{Ein Windspiel klingt} fern_kamel{Ein Kamel beschwert sich} fern_gueterzug{Auf dem Bahndamm fährt ein Güterzug vorbei} fern_brandung{Eine Welle bricht am Strand} fern_palme{Eine Bö fährt in die Palmen} fern_seil{Die Seile am Sendemast singen} fern_eis{Eis fällt vom Sendemast} regung_stuhl{Ein Stuhl knarrt} regung_stoff{Ein Ärmel wird glatt gestrichen} regung_finger{Finger trommeln auf den Tisch} regung_ring{Ein Ring schlägt an die Tischkante} regung_fuss{Ein Schuh scharrt unter dem Tisch} regung_uhr{Eine Taschenuhr tickt} regung_geschirr{Geschirr klappert} regung_seide{Seide raschelt} regung_taste{Eine Schreibmaschine klackt} regung_schere{Eine kleine Schere klappt zu} regung_glas{Ein Glas wird verschoben} regung_gans{Im Kasten schnattert es} regung_summen{Zwei Töne lang wird gesummt} regung_stoppuhr{Eine Stoppuhr klickt} fern_turm{Vom Kirchturm schlägt es} quelle_geige{Irgendwo spielt jemand Geige} quelle_fegen{Jemand fegt und pfeift dazu} quelle_kasper{Eine Klatsche knallt, Kinder rufen} quelle_walzerschritte{Jemand zählt leise bis drei} quelle_kinder{Kinder hüpfen über Kreidestriche} quelle_tippen{Weiter hinten tippt jemand} quelle_gans{Aus einem Kasten schnattert es} quelle_klavier{Nebenan spielt jemand Klavier} quelle_klaviertief{Nebenan spielt jemand sehr leise Klavier} quelle_schnarchen{Jemand schnarcht} quelle_bleche{Ein Blech klappert, und jemand zählt leise} quelle_viertakt{Vier Takte Klavier, dann eine Pause} quelle_schluesselbein{Jemand erklärt etwas sehr höflich und bekommt keine Antwort} quelle_radiokind{Ein Radio redet, und jemand sagt „ja“} quelle_brummer{Jemand brummt und zählt dann Werkzeuge auf} quelle_summen{Jemand summt beim Rühren} quelle_hauskonzert{Drei Hände, ein Akkordeon, und alle singen} quelle_fahrstuhl{Der Fahrstuhl fährt. „Ping.“} quelle_foyer{Im Foyer reden alle über denselben halben Satz} quelle_huestuhr{Eine Standuhr holt aus und hustet} quelle_naehmaschine{Eine Nähmaschine rattert los und bleibt stehen} quelle_rohrklopfen{Unten klopft es an ein Rohr: drei Mal, Pause, drei Mal} quelle_hoererpendelt{Irgendwo tutet ein Hörer, der noch schwingt} quelle_einzeltoene{Jemand schlägt einzelne Töne an, einer ist verstimmt} quelle_marcyszimmer{Ein Radio flüstert in einem leeren Zimmer} quelle_rohrwand{In den Rohren atmet das ganze Haus} quelle_vermittlung{Eine Vermittlung summt, und an jeder Leitung wartet jemand} quelle_notstrom{Ein Aggregat hustet und brummt weiter} quelle_schlafradio{Ein kleines Radio sendet, wie hundert Leute schlafen} quelle_rositippt{Eine Schreibmaschine: fünf Anschläge, Pause, zwei Anschläge, ein Punkt} other{}}'**
  String klangtext(String name);

  /// Einrichtung: Abschnitt Erzähltiefe
  ///
  /// In de, this message translates to:
  /// **'Gespräche mit Zeugen'**
  String get erzaehltiefe_titel;

  /// Erzähltiefe: keine Randgespräche
  ///
  /// In de, this message translates to:
  /// **'Keine'**
  String get erzaehltiefe_aus;

  /// Erzähltiefe: eine Wahl je Gespräch
  ///
  /// In de, this message translates to:
  /// **'Kurz'**
  String get erzaehltiefe_kurz;

  /// Erzähltiefe: ganze Gespräche und Folgen
  ///
  /// In de, this message translates to:
  /// **'Ausführlich'**
  String get erzaehltiefe_voll;

  /// Einrichtung: Hinweis unter der Erzähltiefe
  ///
  /// In de, this message translates to:
  /// **'Zeugen auf der Karte ansprechen. Kostet keine Zeit und zählt nicht in die Wertung.'**
  String get erzaehltiefe_hinweis;

  /// Befragungen des Detektivs: Überschrift (Solo und am Tisch)
  ///
  /// In de, this message translates to:
  /// **'Deine Befragungen'**
  String get party_befragung_titel;

  /// Solo: Hinweis unter der Überschrift der Befragungen
  ///
  /// In de, this message translates to:
  /// **'Tippe eine Frage an, dann hörst du die Antwort. Behauptungen können falsch sein.'**
  String get party_befragung_hinweis;

  /// Am Tisch: Hinweis über den Befragungskarten des Detektivs
  ///
  /// In de, this message translates to:
  /// **'Tippe die Frage an, die du am Tisch stellst. Die Antwort kennt nur die befragte Person.'**
  String get party_befragung_hinweis_tisch;

  /// Druckspiel: Hinweis über den Befragungskarten des Detektivs (nur zum Lesen)
  ///
  /// In de, this message translates to:
  /// **'Deine Befragungen stehen auch auf deinem Bogen. Stelle am Tisch eine der Fragen.'**
  String get party_befragung_hinweis_druck;

  /// Marke einer festen Befragung
  ///
  /// In de, this message translates to:
  /// **'Pflicht'**
  String get party_befragung_pflicht;

  /// Überschrift der frei wählbaren Befragungen
  ///
  /// In de, this message translates to:
  /// **'Frei wählbar'**
  String get party_befragung_frei_titel;

  /// Freie Wahl: eine offen
  ///
  /// In de, this message translates to:
  /// **'Wähle noch eine Befragung frei.'**
  String get party_befragung_frei_eine;

  /// Freie Wahl: zwei offen
  ///
  /// In de, this message translates to:
  /// **'Wähle noch zwei Befragungen frei.'**
  String get party_befragung_frei_zwei;

  /// Freie Wahl: alle getroffen
  ///
  /// In de, this message translates to:
  /// **'Deine freien Wahlen sind getroffen.'**
  String get party_befragung_frei_fertig;

  /// Gesperrte freie Befragung
  ///
  /// In de, this message translates to:
  /// **'Keine freie Wahl mehr'**
  String get party_befragung_vergeben;

  /// Feld Thema einer Befragung
  ///
  /// In de, this message translates to:
  /// **'Thema'**
  String get party_befragung_thema;

  /// Feld Fragen einer Befragung
  ///
  /// In de, this message translates to:
  /// **'Deine Fragen'**
  String get party_befragung_fragen;

  /// Feld Antwort einer Befragung (nur App-Rollen)
  ///
  /// In de, this message translates to:
  /// **'Antwort'**
  String get party_befragung_antwort;

  /// Antwort ohne Preisgabe
  ///
  /// In de, this message translates to:
  /// **'Nichts Neues. Mehr weiß diese Person nicht.'**
  String get party_befragung_nichts;

  /// Stempel einer erledigten Befragung
  ///
  /// In de, this message translates to:
  /// **'Erledigt'**
  String get party_befragung_erledigt;

  /// Knopf: Die Person hat am Tisch geantwortet
  ///
  /// In de, this message translates to:
  /// **'Beantwortet'**
  String get party_befragung_beantwortet;

  /// Knopf: Gerät an die befragte Person geben
  ///
  /// In de, this message translates to:
  /// **'Antwort zeigen'**
  String get party_befragung_antwort_zeigen;

  /// Verdeckter Hinweis bei einer Befragung am Tisch
  ///
  /// In de, this message translates to:
  /// **'Gib das Gerät kurz an {name}.'**
  String party_befragung_geraet(String name);

  /// Solo: höchstens drei Paarungen ohne Antwort
  ///
  /// In de, this message translates to:
  /// **'Am Tisch aufgeschnappt'**
  String get party_befragung_aufgeschnappt;

  /// Am Tisch: Paarungen der Tischgespräche
  ///
  /// In de, this message translates to:
  /// **'Am Tisch in dieser Runde'**
  String get party_befragung_tisch_titel;

  /// Am Tisch: Hinweis zu den Paarungen
  ///
  /// In de, this message translates to:
  /// **'Jede Person führt ein Gespräch. Was sie sagt, steht auf ihrem Spickzettel.'**
  String get party_befragung_tisch_hinweis;

  /// Solo: alle Befragungen erledigt
  ///
  /// In de, this message translates to:
  /// **'Alle Befragungen geführt. Jetzt ermittelst du auf der Karte.'**
  String get party_befragung_fertig;

  /// Weiter ist gesperrt, bis die Befragungen erledigt sind
  ///
  /// In de, this message translates to:
  /// **'Erst die Befragungen, dann geht es weiter.'**
  String get party_befragung_offen;

  /// Notizbuch: Antworten der Befragungen
  ///
  /// In de, this message translates to:
  /// **'Antworten aus deinen Befragungen'**
  String get party_befragung_notizen;

  /// Notizbuch: Wissen unbesetzter Gäste, das der Erzähler zum Rundenstart sprach (E-044)
  ///
  /// In de, this message translates to:
  /// **'Vom Erzähler gehört'**
  String get party_befragung_erzaehler_notizen;

  /// Verdeckter Zettel je Person für die laufende Runde
  ///
  /// In de, this message translates to:
  /// **'Mein Spickzettel'**
  String get party_befragung_spickzettel;

  /// Am Tisch: Hinweis zu den Spickzetteln
  ///
  /// In de, this message translates to:
  /// **'Tippe deinen Namen an. Nur du siehst deinen Zettel für diese Runde.'**
  String get party_befragung_spickzettel_hinweis;

  /// Spickzettel: eigenes Tischgespräch
  ///
  /// In de, this message translates to:
  /// **'Dein Tischgespräch'**
  String get party_befragung_tisch_eigen;

  /// Spickzettel: Stichpunkte des Tischgesprächs
  ///
  /// In de, this message translates to:
  /// **'Stichpunkte'**
  String get party_befragung_stichpunkte;

  /// Spickzettel: wer die Rolle anspricht
  ///
  /// In de, this message translates to:
  /// **'Wer dich anspricht'**
  String get party_befragung_anspricht;

  /// Spickzettel: niemand spricht die Rolle an
  ///
  /// In de, this message translates to:
  /// **'In dieser Runde spricht dich niemand an.'**
  String get party_befragung_niemand;

  /// Spickzettel: eigene Befragung
  ///
  /// In de, this message translates to:
  /// **'Wenn der Detektiv dich befragt'**
  String get party_befragung_dich;

  /// Spickzettel: Antwort-Stichpunkte
  ///
  /// In de, this message translates to:
  /// **'Das sagst du'**
  String get party_befragung_sagen;

  /// Spickzettel: Behauptung einer Lüge
  ///
  /// In de, this message translates to:
  /// **'Behaupte: {text}'**
  String party_befragung_behaupte(String text);

  /// Spickzettel: feste Befragung
  ///
  /// In de, this message translates to:
  /// **'Der Detektiv befragt dich in dieser Runde.'**
  String get party_befragung_sicher;

  /// Spickzettel: freie Befragung
  ///
  /// In de, this message translates to:
  /// **'Der Detektiv kann dich in dieser Runde frei wählen.'**
  String get party_befragung_vielleicht;

  /// Spickzettel: freie Wahl ist vergeben
  ///
  /// In de, this message translates to:
  /// **'In dieser Runde befragt dich der Detektiv nicht.'**
  String get party_befragung_entfaellt;

  /// Spickzettel: die gestellte Frage
  ///
  /// In de, this message translates to:
  /// **'Der Detektiv fragt dich: {frage}'**
  String party_befragung_fragt(String frage);

  /// Rollenübergabe: nur die Notizen der ersten Runde
  ///
  /// In de, this message translates to:
  /// **'Das ist dein Zettel für die erste Runde. Die nächsten Zettel siehst du in der Runde selbst.'**
  String get party_befragung_runde_eins;

  /// Online: öffentliche Liste der Befragungen
  ///
  /// In de, this message translates to:
  /// **'Wen der Detektiv befragt'**
  String get party_befragung_oeffentlich;

  /// Detektei: alter Abendstand wurde verworfen
  ///
  /// In de, this message translates to:
  /// **'Dieser Abend stammt aus einer älteren Fassung der Akte. Er lässt sich nicht fortsetzen.'**
  String get abend_fortsetzen_veraltet;

  /// Einrichtung: Abschnitt mit Erzähler (reihum) bzw. eigenem Platz (online)
  ///
  /// In de, this message translates to:
  /// **'Rollen am Tisch'**
  String get abend_rollen_titel;

  /// Einrichtung reihum: Feld für den Erzähler
  ///
  /// In de, this message translates to:
  /// **'Name des Erzählers (optional)'**
  String get abend_erzaehler_feld;

  /// Einrichtung reihum: was der Erzähler tut
  ///
  /// In de, this message translates to:
  /// **'Der Erzähler liest vor und führt weiter. Er ermittelt nicht.'**
  String get abend_erzaehler_hinweis;

  /// Einrichtung reihum: ohne Erzähler
  ///
  /// In de, this message translates to:
  /// **'Ohne Namen liest, wer gerade das Gerät hält.'**
  String get abend_erzaehler_leer;

  /// Einrichtung online: Sitz des Gastgebers
  ///
  /// In de, this message translates to:
  /// **'Dein Platz'**
  String get abend_platz_titel;

  /// Sitz: Detektiv
  ///
  /// In de, this message translates to:
  /// **'Detektiv'**
  String get abend_platz_detektiv;

  /// Sitz: Erzähler
  ///
  /// In de, this message translates to:
  /// **'Erzähler'**
  String get abend_platz_erzaehler;

  /// Einrichtung online: Gastgeber ermittelt
  ///
  /// In de, this message translates to:
  /// **'Du ermittelst. Ein Gast kann vorlesen.'**
  String get abend_platz_hinweis_detektiv;

  /// Einrichtung online: Gastgeber liest vor
  ///
  /// In de, this message translates to:
  /// **'Du liest vor und führst weiter. Ein Gast ermittelt.'**
  String get abend_platz_hinweis_erzaehler;

  /// Startübersicht: Name des Erzählers
  ///
  /// In de, this message translates to:
  /// **'Erzähler'**
  String get abend_start_erzaehler;

  /// Startübersicht online: Sitz des Gastgebers
  ///
  /// In de, this message translates to:
  /// **'Dein Platz'**
  String get abend_start_platz;

  /// Startübersicht: kein Erzähler
  ///
  /// In de, this message translates to:
  /// **'keiner'**
  String get abend_start_ohne;

  /// Reihum: verdeckte Erzähltexte
  ///
  /// In de, this message translates to:
  /// **'Erzählerpult'**
  String get erzaehlerpult_titel;

  /// Reihum: Übergabe an den Erzähler
  ///
  /// In de, this message translates to:
  /// **'Gib das Gerät an {name}.'**
  String erzaehlerpult_geben(String name);

  /// Reihum: nur der Erzähler sieht die Texte
  ///
  /// In de, this message translates to:
  /// **'Nur {name} schaut hin und liest vor.'**
  String erzaehlerpult_nur(String name);

  /// Reihum: wie viele Texte warten
  ///
  /// In de, this message translates to:
  /// **'Texte in diesem Abschnitt: {anzahl}'**
  String erzaehlerpult_texte(int anzahl);

  /// Reihum: Pult öffnen
  ///
  /// In de, this message translates to:
  /// **'Ich bin {name}, zeig her'**
  String erzaehlerpult_zeigen(String name);

  /// Reihum: Pult schließen
  ///
  /// In de, this message translates to:
  /// **'Gelesen, zudecken'**
  String get erzaehlerpult_zudecken;

  /// Knopf am Vernehmungsprotokoll (Solo): Die Figur spricht ihre Aussage
  ///
  /// In de, this message translates to:
  /// **'Aussage anhören'**
  String get aussage_hoeren;

  /// Knopf am Vernehmungsprotokoll, während die Figur spricht
  ///
  /// In de, this message translates to:
  /// **'Anhalten'**
  String get aussage_halt;

  /// Karte: ein anderes Gerät liest vor
  ///
  /// In de, this message translates to:
  /// **'Vorlesen'**
  String get vorleser_titel;

  /// Karte: wer vorliest
  ///
  /// In de, this message translates to:
  /// **'{name} liest vor.'**
  String vorleser_liest(String name);

  /// Karte: zuhören
  ///
  /// In de, this message translates to:
  /// **'Hört zu. Der Text steht nur dort.'**
  String get vorleser_zuhoeren;

  /// Name, wenn der Erzähler keinen Namen hat
  ///
  /// In de, this message translates to:
  /// **'Der Erzähler'**
  String get vorleser_erzaehler;

  /// Gastgeber: der Erzähler ist weg, die Übernahme kommt
  ///
  /// In de, this message translates to:
  /// **'{name} ist getrennt. Gleich liest du.'**
  String vorleser_frist(String name);

  /// Gastgeber: der Erzähler drückt Weiter
  ///
  /// In de, this message translates to:
  /// **'{name} führt weiter.'**
  String vorleser_fuehrt(String name);

  /// Einrichtung reihum: Namen per Porträt tauschen
  ///
  /// In de, this message translates to:
  /// **'Zwei Porträts antippen tauscht die Namen.'**
  String get abend_tausch_hinweis;

  /// Einrichtung reihum: Bildschirmleser-Beschriftung des Porträts
  ///
  /// In de, this message translates to:
  /// **'Porträt {figur}: Namen tauschen'**
  String abend_tausch_portraet(String figur);

  /// Einrichtung online: Akte ohne Erzähler-Sitz
  ///
  /// In de, this message translates to:
  /// **'Du führst den Abend als Detektiv.'**
  String get abend_platz_hinweis_allein;

  /// Lobby: Sitz eines Geräts
  ///
  /// In de, this message translates to:
  /// **'Platz'**
  String get online_lobby_platz;

  /// Lobby: Figur eines Geräts
  ///
  /// In de, this message translates to:
  /// **'Figur'**
  String get online_lobby_figur;

  /// Lobby: Gerät ohne Sitz
  ///
  /// In de, this message translates to:
  /// **'Figur spielen'**
  String get online_lobby_figur_spielen;

  /// Lobby: Figur lost der Start
  ///
  /// In de, this message translates to:
  /// **'Zufall'**
  String get online_lobby_zufall;

  /// Lobby: gewünschte Figur bzw. wer sie sich wünscht
  ///
  /// In de, this message translates to:
  /// **'Wunsch: {name}'**
  String online_lobby_wunsch(String name);

  /// Lobby: Figur ist schon zugeteilt
  ///
  /// In de, this message translates to:
  /// **'hat {name}'**
  String online_lobby_vergeben(String name);

  /// Lobby: Gerät, das den Raum hält
  ///
  /// In de, this message translates to:
  /// **'Gastgeber'**
  String get online_lobby_gastgeber;

  /// Lobby: Karte zum Zuteilen
  ///
  /// In de, this message translates to:
  /// **'Platz und Figur: {name}'**
  String online_lobby_wahl_titel(String name);

  /// Lobby: Bildschirmleser-Hinweis eines Platzes
  ///
  /// In de, this message translates to:
  /// **'Platz und Figur wählen'**
  String get online_lobby_wahl_hinweis;

  /// Lobby: ohne Detektiv startet der Abend nicht
  ///
  /// In de, this message translates to:
  /// **'Wähle zuerst, wer ermittelt. Tippe dazu auf einen Platz.'**
  String get online_lobby_detektiv_fehlt;

  /// Lobby: Zuteilung aus der Gästeliste übernehmen
  ///
  /// In de, this message translates to:
  /// **'Figuren aus der Gästeliste'**
  String get online_lobby_gaesteliste;

  /// Gast-Lobby: eigener Sitz
  ///
  /// In de, this message translates to:
  /// **'Dein Platz'**
  String get online_gast_platz_titel;

  /// Gast-Lobby: zugeteilte Figur
  ///
  /// In de, this message translates to:
  /// **'Deine Figur'**
  String get online_gast_figur_titel;

  /// Gast-Lobby: Detektiv-Sitz
  ///
  /// In de, this message translates to:
  /// **'Du ermittelst heute und spielst keine Figur.'**
  String get online_gast_detektiv_text;

  /// Gast-Lobby: Erzähler-Sitz
  ///
  /// In de, this message translates to:
  /// **'Du liest vor und führst durch den Abend.'**
  String get online_gast_erzaehler_text;

  /// Gast-Lobby: noch keine Figur zugeteilt
  ///
  /// In de, this message translates to:
  /// **'Deine Figur lost der Start.'**
  String get online_gast_zufall_text;

  /// Gast-Lobby: Wunschfigur
  ///
  /// In de, this message translates to:
  /// **'Dein Wunsch'**
  String get online_gast_wunsch_titel;

  /// Gast-Lobby: der Wunsch ist nur ein Hinweis
  ///
  /// In de, this message translates to:
  /// **'Wer zuteilt, sieht deinen Wunsch.'**
  String get online_gast_wunsch_hinweis;

  /// Gast-Lobby: kein Wunsch
  ///
  /// In de, this message translates to:
  /// **'Egal'**
  String get online_gast_kein_wunsch;

  /// Gast-Lobby: Detektiv oder Erzähler teilt zu
  ///
  /// In de, this message translates to:
  /// **'Figuren verteilen'**
  String get online_gast_verteilen_titel;

  /// Raum lehnt den Start ab: Sitze unvollständig
  ///
  /// In de, this message translates to:
  /// **'Es fehlt noch der Detektiv.'**
  String get online_fehler_sitze;

  /// Raum lehnt ab: nur der Detektiv-Sitz
  ///
  /// In de, this message translates to:
  /// **'Das darf nur der Detektiv.'**
  String get online_fehler_nur_detektiv;

  /// Raum lehnt ab: nur wer leitet
  ///
  /// In de, this message translates to:
  /// **'Das darf nur, wer den Abend leitet.'**
  String get online_fehler_nicht_leitung;

  /// Gast: wer leitet, führt weiter
  ///
  /// In de, this message translates to:
  /// **'Weiter'**
  String get online_weiter;

  /// Gast auf dem Erzähler-Sitz: Untertitel
  ///
  /// In de, this message translates to:
  /// **'Du liest vor und drückst „Weiter“.'**
  String get online_erzaehler_hinweis;

  /// Rollenphase für Detektiv und Erzähler
  ///
  /// In de, this message translates to:
  /// **'Alle lesen ihre Rolle. Danach geht es weiter.'**
  String get online_sitz_rollen;

  /// Gruppenwahl für Detektiv und Erzähler
  ///
  /// In de, this message translates to:
  /// **'Die Gäste wählen geheim. Du wählst nicht mit.'**
  String get online_wahl_sitz;

  /// Erzähler: was er zur Runde wissen darf
  ///
  /// In de, this message translates to:
  /// **'Dein Erzählerpaket'**
  String get erzaehler_paket_titel;

  /// Erzählerpaket: Tischgespräche
  ///
  /// In de, this message translates to:
  /// **'Am Tisch'**
  String get erzaehler_paket_tisch;

  /// Erzählerpaket: Befragungen des Detektivs
  ///
  /// In de, this message translates to:
  /// **'Befragungen'**
  String get erzaehler_paket_befragungen;

  /// Erzählerpaket: Wissen der Figuren ohne Spieler
  ///
  /// In de, this message translates to:
  /// **'Ungespielte Gäste'**
  String get erzaehler_paket_npc;

  /// Erzählerpaket: wer mit wem spricht
  ///
  /// In de, this message translates to:
  /// **'{sprecher} mit {partner}'**
  String erzaehler_paket_mit(String sprecher, String partner);

  /// Erzählerpaket: feste Befragung
  ///
  /// In de, this message translates to:
  /// **'fest'**
  String get erzaehler_paket_pflicht;

  /// Erzählerpaket: Zahl der freien Befragungen
  ///
  /// In de, this message translates to:
  /// **'Freie Wahlen in dieser Runde: {n}'**
  String erzaehler_paket_frei(int n);

  /// Erzählerpaket: Fragen einer Befragung
  ///
  /// In de, this message translates to:
  /// **'Fragen'**
  String get erzaehler_paket_fragen;

  /// Erzählerpaket: Antwort in Stichpunkten
  ///
  /// In de, this message translates to:
  /// **'Antwort'**
  String get erzaehler_paket_antwort;

  /// Gastgeber als Erzähler: Marke des Pults
  ///
  /// In de, this message translates to:
  /// **'Erzählerpult'**
  String get erzaehler_pult_marke;

  /// Gastgeber als Erzähler: Zuschauerkarte
  ///
  /// In de, this message translates to:
  /// **'Was der Detektiv tut'**
  String get erzaehler_zuschauer_titel;

  /// Erzähler: der Detektiv entscheidet
  ///
  /// In de, this message translates to:
  /// **'Der Detektiv wählt gerade.'**
  String get erzaehler_detektiv_waehlt;

  /// Erzähler: alle Entscheidungen getroffen
  ///
  /// In de, this message translates to:
  /// **'Die Runde ist ermittelt. Du führst weiter.'**
  String get erzaehler_detektiv_fertig;

  /// Erzähler: Gespräche laufen
  ///
  /// In de, this message translates to:
  /// **'Der Detektiv befragt den Tisch.'**
  String get erzaehler_befragt;

  /// Erzähler: Anklage steht aus
  ///
  /// In de, this message translates to:
  /// **'Der Detektiv erhebt gleich die Anklage.'**
  String get erzaehler_anklage_wartet;

  /// Erzähler: wen der Detektiv angeklagt hat
  ///
  /// In de, this message translates to:
  /// **'Angeklagt: {name}'**
  String erzaehler_angeklagt(String name);

  /// Gast-Detektiv: Optionen der Entscheidung
  ///
  /// In de, this message translates to:
  /// **'Wähle eine Spur. Die Karte zeigt das Ziel.'**
  String get detektiv_gast_optionen;

  /// Gast-Detektiv: Sofortkarte ausspielen
  ///
  /// In de, this message translates to:
  /// **'Spielen: {titel}'**
  String detektiv_gast_karte_spielen(String titel);

  /// Gast-Detektiv: Karte für gründlich
  ///
  /// In de, this message translates to:
  /// **'Gründlich mit Karte: {titel}'**
  String detektiv_gast_karte_gruendlich(String titel);

  /// Gast-Detektiv: Karte beim Tischruf
  ///
  /// In de, this message translates to:
  /// **'Mit Karte: {titel}'**
  String detektiv_gast_karte_ruf(String titel);

  /// Gast-Detektiv: der sichtbare Weg läuft
  ///
  /// In de, this message translates to:
  /// **'Du bist unterwegs.'**
  String get detektiv_gast_unterwegs;

  /// Gast-Detektiv: Anklage wählen
  ///
  /// In de, this message translates to:
  /// **'Wen klagst du an?'**
  String get detektiv_gast_anklage;

  /// Gast-Detektiv: Funde und Antworten
  ///
  /// In de, this message translates to:
  /// **'Dein Notizbuch'**
  String get detektiv_gast_notizen;

  /// Übersicht der Sitze und ihrer Aufgaben je Abschnitt
  ///
  /// In de, this message translates to:
  /// **'Wer macht was'**
  String get rollen_uebersicht_titel;

  /// Knopf zur Übersicht der Sitze
  ///
  /// In de, this message translates to:
  /// **'Wer macht was?'**
  String get rollen_uebersicht_oeffnen;

  /// Übersicht: Untertitel
  ///
  /// In de, this message translates to:
  /// **'Je Abschnitt eine Aufgabe für jeden Platz.'**
  String get rollen_uebersicht_hinweis;

  /// Übersicht: Spielweise Solo
  ///
  /// In de, this message translates to:
  /// **'Allein'**
  String get uebersicht_weise_solo;

  /// Übersicht: Spielweise reihum
  ///
  /// In de, this message translates to:
  /// **'Ein Gerät'**
  String get uebersicht_weise_reihum;

  /// Übersicht: Spielweise online
  ///
  /// In de, this message translates to:
  /// **'Eigene Geräte'**
  String get uebersicht_weise_online;

  /// Übersicht: Sitz
  ///
  /// In de, this message translates to:
  /// **'Detektiv'**
  String get uebersicht_sitz_detektiv;

  /// Übersicht: Sitz
  ///
  /// In de, this message translates to:
  /// **'Erzähler'**
  String get uebersicht_sitz_erzaehler;

  /// Übersicht: Sitz
  ///
  /// In de, this message translates to:
  /// **'Rolle'**
  String get uebersicht_sitz_rolle;

  /// Übersicht: Sitz
  ///
  /// In de, this message translates to:
  /// **'Assistenz'**
  String get uebersicht_sitz_assistenz;

  /// Übersicht: was der Detektiv tut
  ///
  /// In de, this message translates to:
  /// **'Ermittelt und klagt an.'**
  String get uebersicht_sitz_detektiv_kurz;

  /// Übersicht: was der Erzähler tut
  ///
  /// In de, this message translates to:
  /// **'Liest vor und führt weiter.'**
  String get uebersicht_sitz_erzaehler_kurz;

  /// Übersicht: was eine Rolle tut
  ///
  /// In de, this message translates to:
  /// **'Spielt eine Figur mit Geheimnis.'**
  String get uebersicht_sitz_rolle_kurz;

  /// Übersicht: was die Assistenz tut
  ///
  /// In de, this message translates to:
  /// **'Verfolgt den Abend und würfelt mit.'**
  String get uebersicht_sitz_assistenz_kurz;

  /// Übersicht: Abschnitt
  ///
  /// In de, this message translates to:
  /// **'Rollen'**
  String get uebersicht_phase_rollen;

  /// Übersicht: Abschnitt
  ///
  /// In de, this message translates to:
  /// **'Auftakt'**
  String get uebersicht_phase_intro;

  /// Übersicht: Abschnitt
  ///
  /// In de, this message translates to:
  /// **'Gespräche'**
  String get uebersicht_phase_gespraeche;

  /// Übersicht: Abschnitt
  ///
  /// In de, this message translates to:
  /// **'Ermittlung'**
  String get uebersicht_phase_entscheidungen;

  /// Übersicht: Abschnitt
  ///
  /// In de, this message translates to:
  /// **'Gruppenwahl'**
  String get uebersicht_phase_gruppenwahl;

  /// Übersicht: Abschnitt
  ///
  /// In de, this message translates to:
  /// **'Hinweis und Resümee'**
  String get uebersicht_phase_resuemee;

  /// Übersicht: Abschnitt
  ///
  /// In de, this message translates to:
  /// **'Anklage'**
  String get uebersicht_phase_anklage;

  /// Übersicht: Abschnitt
  ///
  /// In de, this message translates to:
  /// **'Finale und Auflösung'**
  String get uebersicht_phase_finale;

  /// Aufgabe
  ///
  /// In de, this message translates to:
  /// **'Detektivkarte lesen'**
  String get aufgabe_detektiv_rollen;

  /// Aufgabe
  ///
  /// In de, this message translates to:
  /// **'Zuhören, erste Notizen machen'**
  String get aufgabe_detektiv_intro;

  /// Aufgabe
  ///
  /// In de, this message translates to:
  /// **'Drei bis fünf Personen befragen'**
  String get aufgabe_detektiv_gespraeche;

  /// Aufgabe
  ///
  /// In de, this message translates to:
  /// **'Spuren auf der Karte wählen'**
  String get aufgabe_detektiv_entscheidungen;

  /// Aufgabe
  ///
  /// In de, this message translates to:
  /// **'Notizen ordnen, die Gruppe wählt'**
  String get aufgabe_detektiv_gruppenwahl;

  /// Aufgabe
  ///
  /// In de, this message translates to:
  /// **'Hinweis prüfen, Verdacht schärfen'**
  String get aufgabe_detektiv_resuemee;

  /// Aufgabe
  ///
  /// In de, this message translates to:
  /// **'Eine Person anklagen'**
  String get aufgabe_detektiv_anklage;

  /// Aufgabe
  ///
  /// In de, this message translates to:
  /// **'Auflösung lesen, Belohnung holen'**
  String get aufgabe_detektiv_finale;

  /// Aufgabe Solo
  ///
  /// In de, this message translates to:
  /// **'Auftakt lesen'**
  String get aufgabe_detektiv_solo_intro;

  /// Aufgabe Solo
  ///
  /// In de, this message translates to:
  /// **'Bots befragen, Antworten notieren'**
  String get aufgabe_detektiv_solo_gespraeche;

  /// Aufgabe Solo
  ///
  /// In de, this message translates to:
  /// **'Hinweis und Resümee lesen'**
  String get aufgabe_detektiv_solo_resuemee;

  /// Aufgabe
  ///
  /// In de, this message translates to:
  /// **'Warten, bis alle gelesen haben'**
  String get aufgabe_erzaehler_rollen;

  /// Aufgabe
  ///
  /// In de, this message translates to:
  /// **'Den Auftakt vorlesen'**
  String get aufgabe_erzaehler_intro;

  /// Aufgabe
  ///
  /// In de, this message translates to:
  /// **'Rundenstart vorlesen, Gespräche anleiten'**
  String get aufgabe_erzaehler_gespraeche;

  /// Aufgabe
  ///
  /// In de, this message translates to:
  /// **'Den Weg des Detektivs begleiten'**
  String get aufgabe_erzaehler_entscheidungen;

  /// Aufgabe
  ///
  /// In de, this message translates to:
  /// **'Zur geheimen Wahl aufrufen'**
  String get aufgabe_erzaehler_gruppenwahl;

  /// Aufgabe
  ///
  /// In de, this message translates to:
  /// **'Hinweis und Resümee vorlesen'**
  String get aufgabe_erzaehler_resuemee;

  /// Aufgabe
  ///
  /// In de, this message translates to:
  /// **'Zur Anklage aufrufen'**
  String get aufgabe_erzaehler_anklage;

  /// Aufgabe
  ///
  /// In de, this message translates to:
  /// **'Finale und Auflösung vorlesen'**
  String get aufgabe_erzaehler_finale;

  /// Aufgabe reihum (Lesen am Pult)
  ///
  /// In de, this message translates to:
  /// **'Pult öffnen, vorlesen, zudecken'**
  String get aufgabe_erzaehler_reihum;

  /// Aufgabe
  ///
  /// In de, this message translates to:
  /// **'Eigene Rolle verdeckt lesen'**
  String get aufgabe_rolle_rollen;

  /// Aufgabe
  ///
  /// In de, this message translates to:
  /// **'Zuhören, in die Figur finden'**
  String get aufgabe_rolle_intro;

  /// Aufgabe
  ///
  /// In de, this message translates to:
  /// **'Tischgespräch führen, Befragung beantworten'**
  String get aufgabe_rolle_gespraeche;

  /// Aufgabe
  ///
  /// In de, this message translates to:
  /// **'Mitraten, würfeln, wenn du dran bist'**
  String get aufgabe_rolle_entscheidungen;

  /// Aufgabe
  ///
  /// In de, this message translates to:
  /// **'Geheim A oder B wählen'**
  String get aufgabe_rolle_gruppenwahl;

  /// Aufgabe
  ///
  /// In de, this message translates to:
  /// **'Zuhören, eigene Spur schützen'**
  String get aufgabe_rolle_resuemee;

  /// Aufgabe
  ///
  /// In de, this message translates to:
  /// **'Verteidigen oder verdächtigen'**
  String get aufgabe_rolle_anklage;

  /// Aufgabe
  ///
  /// In de, this message translates to:
  /// **'Auflösung hören, Belohnung holen'**
  String get aufgabe_rolle_finale;

  /// Aufgabe
  ///
  /// In de, this message translates to:
  /// **'Den Tisch kennenlernen'**
  String get aufgabe_assistenz_rollen;

  /// Aufgabe
  ///
  /// In de, this message translates to:
  /// **'Zuhören und mitfiebern'**
  String get aufgabe_assistenz_intro;

  /// Aufgabe
  ///
  /// In de, this message translates to:
  /// **'Verfolgen, wer mit wem spricht'**
  String get aufgabe_assistenz_gespraeche;

  /// Aufgabe
  ///
  /// In de, this message translates to:
  /// **'Würfeln, wenn du dran bist'**
  String get aufgabe_assistenz_entscheidungen;

  /// Aufgabe
  ///
  /// In de, this message translates to:
  /// **'Den Stand der Wahl verfolgen'**
  String get aufgabe_assistenz_gruppenwahl;

  /// Aufgabe
  ///
  /// In de, this message translates to:
  /// **'Zuhören, mitraten'**
  String get aufgabe_assistenz_resuemee;

  /// Aufgabe
  ///
  /// In de, this message translates to:
  /// **'Mitraten, wer es war'**
  String get aufgabe_assistenz_anklage;

  /// Aufgabe
  ///
  /// In de, this message translates to:
  /// **'Auflösung lesen, Belohnung holen'**
  String get aufgabe_assistenz_finale;

  /// Erzählerpult: Erzähler-Begleiter öffnen
  ///
  /// In de, this message translates to:
  /// **'Am eigenen Handy lesen'**
  String get erzaehlerpult_handy;

  /// Erzähler-Begleiter: Titel der Karte
  ///
  /// In de, this message translates to:
  /// **'Erzähler am eigenen Handy'**
  String get begleiter_titel;

  /// Erzähler-Begleiter: wie der Erzähler beitritt
  ///
  /// In de, this message translates to:
  /// **'{name} öffnet Mordakte, tippt in der Detektei auf „Beitreten“ und gibt diesen Code ein.'**
  String begleiter_anleitung(String name);

  /// Erzähler-Begleiter: was sich am Tisch-Gerät ändert
  ///
  /// In de, this message translates to:
  /// **'Danach stehen die Texte nur auf dem Handy. Dieses Gerät zeigt, wer vorliest.'**
  String get begleiter_hinweis;

  /// Erzähler-Begleiter: verbunden
  ///
  /// In de, this message translates to:
  /// **'{name} liest jetzt am eigenen Handy.'**
  String begleiter_liest(String name);

  /// Erzähler-Begleiter: Raum ließ sich nicht öffnen
  ///
  /// In de, this message translates to:
  /// **'Dieses Gerät erreicht den Spielserver nicht. Lest am Pult weiter oder versucht es noch einmal.'**
  String get begleiter_fehler;

  /// Erzähler-Begleiter: erneut öffnen
  ///
  /// In de, this message translates to:
  /// **'Noch einmal versuchen'**
  String get begleiter_nochmal;

  /// Erzähler-Begleiter: Karte schließen, Raum bleibt offen
  ///
  /// In de, this message translates to:
  /// **'Zurück zum Abend'**
  String get begleiter_zurueck;

  /// Erzähler-Begleiter: Raum schließen
  ///
  /// In de, this message translates to:
  /// **'Wieder am Pult lesen'**
  String get begleiter_beenden;

  /// Vorleser-Karte am Tisch-Gerät, während der Erzähler am Handy liest
  ///
  /// In de, this message translates to:
  /// **'Der Text steht auf dem Handy von {name}.'**
  String begleiter_handy_hinweis(String name);

  /// Lobby: Der Detektiv steht, aber der Gastgeber hat keinen Sitz (Detektiv oder Erzähler)
  ///
  /// In de, this message translates to:
  /// **'Du brauchst selbst einen Platz. Tippe dazu auf deine Karte.'**
  String get online_lobby_gastgeber_platz;

  /// Druck: Die Datei entsteht beim ersten Tipp
  ///
  /// In de, this message translates to:
  /// **'Die Datei wird erstellt …'**
  String get druck_datei_laedt;

  /// Druck im Browser und in der Android-App: Der zweite Tipp teilt die fertige Datei
  ///
  /// In de, this message translates to:
  /// **'Teilen: {datei}'**
  String druck_datei_teilen(String datei);

  /// Druck im Browser und in der Android-App: Der zweite Tipp lädt die fertige Datei herunter (Android: Speichern-Dialog des Systems)
  ///
  /// In de, this message translates to:
  /// **'Herunterladen: {datei}'**
  String druck_datei_laden(String datei);

  /// Druck im Browser und in der Android-App, enger Fuß (Erzählerakte): Der zweite Tipp teilt die fertige Datei; der Bildschirmleser hört druck_datei_teilen
  ///
  /// In de, this message translates to:
  /// **'Teilen'**
  String get druck_datei_teilen_kurz;

  /// Druck im Browser und in der Android-App, enger Fuß (Erzählerakte): Der zweite Tipp lädt die fertige Datei herunter; der Bildschirmleser hört druck_datei_laden
  ///
  /// In de, this message translates to:
  /// **'Herunterladen'**
  String get druck_datei_laden_kurz;

  /// Druck in der Android-App: kurze Meldung des Systems, nachdem „Herunterladen“ die Datei über den Speichern-Dialog abgelegt hat
  ///
  /// In de, this message translates to:
  /// **'Gespeichert: {datei}'**
  String druck_datei_gespeichert(String datei);

  /// Druck: Erstellen oder Teilen der Datei ist gescheitert
  ///
  /// In de, this message translates to:
  /// **'Das hat nicht geklappt. Versuch es bitte noch einmal.'**
  String get druck_datei_fehler;

  /// Druckfassung und Tafel des Kammerspiels in der Druckmappe: Überschrift der Rollenhefte je Person
  ///
  /// In de, this message translates to:
  /// **'Rollenhefte einzeln senden'**
  String get druck_je_person;

  /// Druckfassung: Hinweis zu den Rollenheften je Person
  ///
  /// In de, this message translates to:
  /// **'Jede Person bekommt nur ihr eigenes Heft. Die Hefte gelten nur mit diesem Fall-Code.'**
  String get druck_je_person_hinweis;

  /// Druckfassung und Tafel des Kammerspiels in der Druckmappe: das Heft einer Person teilen (Spielername aus der Gästeliste, sonst der Name der Rolle)
  ///
  /// In de, this message translates to:
  /// **'Senden an {name}'**
  String druck_senden_an(String name);

  /// Druckfassung und Tafel des Kammerspiels (Rollen 1 bis 10), Knöpfe der fertigen Datei: das Rollenheft einer Person („Herunterladen: Rollenheft Ayla“), statt „Senden an …“
  ///
  /// In de, this message translates to:
  /// **'Rollenheft {name}'**
  String druck_rollenheft_von(String name);

  /// Rollenvergabe reihum: Erzählerheft ohne Druckspiel
  ///
  /// In de, this message translates to:
  /// **'Für den Erzähler: alle Texte zum Vorlesen, der Tisch und die Antworten der Befragungen. Der Detektiv liest es nicht.'**
  String get druck_erzaehlerheft_hinweis;

  /// DruckTafel mit dem Schalter erzaehlerakte: Hinweis zur Erzählerakte (A-063), nur für die Person, die erzählt. Die Druckmappe setzt diese Tafel seit dem Kammerspiel nicht mehr ein (E16)
  ///
  /// In de, this message translates to:
  /// **'Für die Person, die erzählt: Hintergründe und Netz aller Figuren. Die Akte nennt nie den Täter. Gib sie nur dieser Person.'**
  String get druck_erzaehlerakte_hinweis;

  /// Druckmappe, Tafel des Kammerspiels (KammerTafel): Hinweis über den Dateien
  ///
  /// In de, this message translates to:
  /// **'Für {personen} Personen: {rollen} Rollen, Detektiv und Erzähler. Druck alles einseitig aus, ohne es durchzulesen. Was an wen geht und was geschnitten, gefaltet und versiegelt wird, steht vorn im Erzählerheft.'**
  String druck_kammer_hinweis(String personen, String rollen);

  /// Druckmappe, Tafel des Kammerspiels: Hinweis unter „Rollenhefte einzeln senden“ (MECH 10.3)
  ///
  /// In de, this message translates to:
  /// **'Jede Rolle bekommt vorab nur ihr eigenes Heft mit ihrer Aktionskarte. Der Detektiv bekommt den Detektivbogen, der Erzähler das Erzählerheft. Das Auflösungsheft bleibt versiegelt.'**
  String get druck_kammer_je_person_hinweis;

  /// Druckmappe, Tafel des Kammerspiels, Knöpfe der fertigen Datei: das Zusatzheft einer Person (Rollen 11 bis 18), statt „Senden an …“
  ///
  /// In de, this message translates to:
  /// **'Zusatzheft {name}'**
  String druck_zusatzheft_von(String name);

  /// Kopf des Streifens mit Steckbriefen und PDFs auf der Fallakte, nur auf breiten Bildschirmen
  ///
  /// In de, this message translates to:
  /// **'Vor dem Abend'**
  String get detektei_akte_vorher;

  /// Akte: Knopf zu Steckbriefen und Charakterübersicht
  ///
  /// In de, this message translates to:
  /// **'Steckbriefe & Übersicht'**
  String get detektei_akte_steckbriefe;

  /// Steckbrief-Seite: Titel
  ///
  /// In de, this message translates to:
  /// **'Steckbriefe & Übersicht'**
  String get steckbrief_titel;

  /// Steckbrief-Seite: Hinweis unter dem Titel
  ///
  /// In de, this message translates to:
  /// **'Für die Wochen vor dem Abend: ohne Geheimnisse und ohne Fall-Code. Ihr dürft alles verschicken.'**
  String get steckbrief_hinweis;

  /// Steckbrief-Seite: Personenzahl
  ///
  /// In de, this message translates to:
  /// **'Wie viele seid ihr?'**
  String get steckbrief_personen;

  /// Steckbrief-Seite: Personenzahl noch offen
  ///
  /// In de, this message translates to:
  /// **'Wissen wir noch nicht'**
  String get steckbrief_personen_offen;

  /// Steckbrief-Seite: Personenzahl steht fest
  ///
  /// In de, this message translates to:
  /// **'Steht fest'**
  String get steckbrief_personen_fest;

  /// Steckbrief-Seite: gewählte Personenzahl
  ///
  /// In de, this message translates to:
  /// **'{anzahl} Personen am Tisch, dazu der Detektiv'**
  String steckbrief_personen_wert(String anzahl);

  /// Steckbrief-Seite: Dateien
  ///
  /// In de, this message translates to:
  /// **'Zum Verschicken'**
  String get steckbrief_dateien;

  /// Steckbrief-Seite: Gästeliste
  ///
  /// In de, this message translates to:
  /// **'Gästeliste'**
  String get steckbrief_gaeste;

  /// Steckbrief-Seite: Hinweis zur Gästeliste
  ///
  /// In de, this message translates to:
  /// **'Tragt ein, wer welche Figur spielt. Am Abend stehen die Namen schon in der Einrichtung.'**
  String get steckbrief_gaeste_hinweis;

  /// Steckbrief-Seite: neuer Gast
  ///
  /// In de, this message translates to:
  /// **'Gast eintragen'**
  String get steckbrief_gast_neu;

  /// Steckbrief-Seite: Name eines Gastes
  ///
  /// In de, this message translates to:
  /// **'Name'**
  String get steckbrief_gast_name;

  /// Steckbrief-Seite: Gast ohne Figur
  ///
  /// In de, this message translates to:
  /// **'Noch keine Figur'**
  String get steckbrief_gast_ohne;

  /// Steckbrief-Seite: gewählte Figur fällt bei dieser Personenzahl weg
  ///
  /// In de, this message translates to:
  /// **'Bei {anzahl} Personen nicht dabei'**
  String steckbrief_gast_nicht_dabei(String anzahl);

  /// Steckbrief-Seite: Gast löschen
  ///
  /// In de, this message translates to:
  /// **'Gast entfernen'**
  String get steckbrief_gast_entfernen;

  /// Steckbrief-Seite: Steckbrief eines Gastes teilen
  ///
  /// In de, this message translates to:
  /// **'Steckbrief senden'**
  String get steckbrief_senden;

  /// Steckbrief-Seite, Knöpfe der fertigen Datei: der Steckbrief der Figur eines Gastes („Herunterladen: Steckbrief Fatma“), statt „Steckbrief senden“
  ///
  /// In de, this message translates to:
  /// **'Steckbrief {figur}'**
  String steckbrief_von(String figur);

  /// Lobby des Gastgebers: Figuren der Gästeliste, die bei dieser Rollenzahl wegfallen (Figur und Gast)
  ///
  /// In de, this message translates to:
  /// **'Bei {anzahl} Rollen nicht dabei: {figuren}.'**
  String online_lobby_gaesteliste_weg(int anzahl, String figuren);

  /// Gast, Akte ohne Erzähler-Sitz (Altakte): Der Gastgeber wählt eine Option (Wortlaut wie vor M3)
  ///
  /// In de, this message translates to:
  /// **'Die Spielleitung wählt gerade …'**
  String get online_ermittlung_wartet_leitung;

  /// Gast, Altakte: Abstecher läuft (Wortlaut wie vor M3)
  ///
  /// In de, this message translates to:
  /// **'Die Spielleitung erkundet einen Ort.'**
  String get online_abstecher_leitung;

  /// Gast, Altakte: Weg auf der Karte läuft (Wortlaut wie vor M3)
  ///
  /// In de, this message translates to:
  /// **'Die Spielleitung ist unterwegs …'**
  String get online_zug_aktion_leitung;

  /// Gast, Altakte: Tischruf nach Pech (Wortlaut wie vor M3)
  ///
  /// In de, this message translates to:
  /// **'Pech. Die Spielleitung entscheidet, wie es weitergeht.'**
  String get online_tischruf_wartet_leitung;

  /// Gast, Altakte: Fund wird gelesen (Wortlaut wie vor M3)
  ///
  /// In de, this message translates to:
  /// **'Die Spielleitung liest den Fund.'**
  String get online_fund_wartet_leitung;

  /// Gast, Altakte: Anklage (Wortlaut wie vor M3)
  ///
  /// In de, this message translates to:
  /// **'Die Spielleitung erhebt die Anklage gegen eine dieser Personen.'**
  String get online_anklage_wartet_leitung;

  /// Mitten im Abend wechselt der Platz dieses Geräts: jetzt Detektiv-Sitz
  ///
  /// In de, this message translates to:
  /// **'Du ermittelst jetzt.'**
  String get online_platz_neu_detektiv;

  /// Mitten im Abend wechselt der Platz dieses Geräts: jetzt Erzähler-Sitz
  ///
  /// In de, this message translates to:
  /// **'Du liest jetzt vor.'**
  String get online_platz_neu_erzaehler;

  /// Mitten im Abend wechselt der Platz dieses Geräts: jetzt eine Figur
  ///
  /// In de, this message translates to:
  /// **'Du spielst jetzt {figur}.'**
  String online_platz_neu_rolle(String figur);

  /// Mitten im Abend wechselt der Platz dieses Geräts: jetzt ohne Figur
  ///
  /// In de, this message translates to:
  /// **'Du schaust jetzt zu.'**
  String get online_platz_neu_assistenz;

  /// Gastgeber: Der Gast auf dem Detektiv-Sitz ist getrennt
  ///
  /// In de, this message translates to:
  /// **'{name} ermittelt und ist getrennt. Kommt {name} nicht zurück, gib den Detektiv-Sitz weiter.'**
  String online_detektiv_weg(String name);

  /// Gastgeber: Knopf, der den Detektiv-Sitz neu vergibt
  ///
  /// In de, this message translates to:
  /// **'Detektiv-Sitz weitergeben'**
  String get online_detektiv_weitergeben;

  /// Gastgeber: Karteikarte zur Wahl des neuen Detektivs
  ///
  /// In de, this message translates to:
  /// **'Wer ermittelt weiter?'**
  String get online_detektiv_wer;

  /// Gastgeber: Wer den Sitz übernimmt, bekommt dessen Platz nicht mehr
  ///
  /// In de, this message translates to:
  /// **'Wer übernimmt, tauscht den Platz mit {name}.'**
  String online_detektiv_wer_hinweis(String name);

  /// Gastgeber: übernimmt den Detektiv-Sitz selbst
  ///
  /// In de, this message translates to:
  /// **'Ich ermittle selbst'**
  String get online_detektiv_ich;

  /// Gastgeber: Meldung nach dem Wechsel des Detektiv-Sitzes
  ///
  /// In de, this message translates to:
  /// **'{name} ermittelt jetzt.'**
  String online_detektiv_neu(String name);

  /// Rundenuhr: Knopf, gibt fünf Minuten dazu
  ///
  /// In de, this message translates to:
  /// **'Fünf Minuten dazu'**
  String get party_runde_plus;

  /// Rundenuhr: Knopf nach einer Pause
  ///
  /// In de, this message translates to:
  /// **'Uhr weiterlaufen lassen'**
  String get party_runde_weiterlaufen;

  /// Rundenuhr: Marke, wenn die Uhr steht
  ///
  /// In de, this message translates to:
  /// **'Angehalten'**
  String get party_runde_angehalten;

  /// Rundenuhr: wer sie stellt, auf Geräten ohne Knöpfe
  ///
  /// In de, this message translates to:
  /// **'Die Uhr stellt {name}.'**
  String party_runde_stellt(String name);

  /// Diashow der Einleitung: zum nächsten Bild
  ///
  /// In de, this message translates to:
  /// **'Nächstes Bild'**
  String get party_intro_naechstes;

  /// No description provided for @fallwand.
  ///
  /// In de, this message translates to:
  /// **'Fallwand'**
  String get fallwand;

  /// No description provided for @fallwand_titel.
  ///
  /// In de, this message translates to:
  /// **'Die Fallwand'**
  String get fallwand_titel;

  /// No description provided for @fallwand_tipp.
  ///
  /// In de, this message translates to:
  /// **'Tipp auf eine Person, dann stehen nur die Funde über sie im Licht.'**
  String get fallwand_tipp;

  /// No description provided for @anklage_vortreten.
  ///
  /// In de, this message translates to:
  /// **'Die Verdächtigen ansehen'**
  String get anklage_vortreten;

  /// No description provided for @aufloesung_alle.
  ///
  /// In de, this message translates to:
  /// **'Alle auf einen Blick'**
  String get aufloesung_alle;

  /// No description provided for @wand_zurueck.
  ///
  /// In de, this message translates to:
  /// **'Zurück'**
  String get wand_zurueck;

  /// No description provided for @runde_an_den_tisch.
  ///
  /// In de, this message translates to:
  /// **'An den Tisch'**
  String get runde_an_den_tisch;

  /// No description provided for @runde_erzaehler_nochmal.
  ///
  /// In de, this message translates to:
  /// **'Erzähler nochmal'**
  String get runde_erzaehler_nochmal;

  /// Pinnwand mit den Funden (PC): Hinweis zu den roten Fäden zwischen Zetteln und Verdächtigen
  ///
  /// In de, this message translates to:
  /// **'Ein Faden führt zu allen, die auf dem Zettel stehen. Er ist kein Urteil.'**
  String get pinnwand_hinweis;

  /// Auflösung: Stempel auf dem Blatt einer verdächtigen Person, die es nicht war
  ///
  /// In de, this message translates to:
  /// **'Entlastet'**
  String get aufloesung_entlastet;

  /// Auflösung: Stempel auf dem Blatt der schuldigen Person nach richtiger Anklage
  ///
  /// In de, this message translates to:
  /// **'Überführt'**
  String get aufloesung_ueberfuehrt;

  /// Auflösung: Stempel auf dem Blatt der schuldigen Person nach falscher Anklage
  ///
  /// In de, this message translates to:
  /// **'Übersehen'**
  String get aufloesung_uebersehen;

  /// Diashow der Einleitung: Zähler und Beschriftung für den Bildschirmleser
  ///
  /// In de, this message translates to:
  /// **'Bild {nr} von {anzahl}'**
  String party_intro_bild(String nr, String anzahl);

  /// Langer Abend (M7b): Marke des Rundgangs vor dem Abend (Unterzustand der Einleitung)
  ///
  /// In de, this message translates to:
  /// **'Vorspiel'**
  String get rundgang_vorspiel;

  /// Langer Abend (M7b): Marke des Rundgangs nach der Auflösung (Unterzustand des Endes)
  ///
  /// In de, this message translates to:
  /// **'Der Morgen'**
  String get rundgang_morgen;

  /// Langer Abend (M7b): Marke über der Station, Rundgang und Uhrzeit der Station
  ///
  /// In de, this message translates to:
  /// **'{teil} · {uhrzeit}'**
  String rundgang_marke(String teil, String uhrzeit);

  /// Langer Abend (M7b): Zähler der Stationen eines Rundgangs
  ///
  /// In de, this message translates to:
  /// **'Station {nr} von {anzahl}'**
  String rundgang_station(String nr, String anzahl);

  /// Langer Abend (M7b): zur nächsten Station des Rundgangs
  ///
  /// In de, this message translates to:
  /// **'Nächste Station'**
  String get rundgang_weiter;

  /// Langer Abend (M7b): letzte Station des Vorspiels, danach Diashow und Einleitung
  ///
  /// In de, this message translates to:
  /// **'Weiter zur Einleitung'**
  String get rundgang_zur_einleitung;

  /// Langer Abend (M7b): letzte Station des Morgens, danach die geschlossene Akte
  ///
  /// In de, this message translates to:
  /// **'Weiter zum Schluss'**
  String get rundgang_zum_schluss;

  /// Langer Abend (M7b): den Rest von Vorspiel oder Morgen überspringen
  ///
  /// In de, this message translates to:
  /// **'Rundgang überspringen'**
  String get rundgang_ueberspringen;

  /// Langer Abend (M7b): Fuß des Rundgangs auf Geräten, die nicht weiterschalten
  ///
  /// In de, this message translates to:
  /// **'{name} führt durch den Rundgang.'**
  String rundgang_fuehrt(String name);

  /// Langer Abend (M7b): Gast sieht, dass der Rundgang vor dem Abend läuft
  ///
  /// In de, this message translates to:
  /// **'Das Vorspiel läuft.'**
  String get rundgang_laeuft_vorspiel;

  /// Langer Abend (M7b): Gast sieht, dass der Rundgang am Morgen läuft
  ///
  /// In de, this message translates to:
  /// **'Der Morgen läuft.'**
  String get rundgang_laeuft_morgen;

  /// Langer Abend (M7b): Beschriftung der Karte für den Bildschirmleser
  ///
  /// In de, this message translates to:
  /// **'Karte des Rundgangs. Der Detektiv geht zur Station.'**
  String get rundgang_karte_semantik;

  /// Einstimmung (A-063): Name des ersten Teils im Kapitelzähler
  ///
  /// In de, this message translates to:
  /// **'Vorgeschichte'**
  String get einstimmung_vorgeschichte;

  /// Einstimmung (A-063): Name des zweiten Teils im Kapitelzähler
  ///
  /// In de, this message translates to:
  /// **'Vorstellung'**
  String get einstimmung_vorstellung;

  /// Einstimmung (A-063): Kapitelzähler über dem Titel, etwa „Vorgeschichte · 3 von 7“
  ///
  /// In de, this message translates to:
  /// **'{teil} · {nr} von {von}'**
  String einstimmung_zaehler(String teil, String nr, String von);

  /// Einstimmung (A-063): zum nächsten Schritt
  ///
  /// In de, this message translates to:
  /// **'Weiter'**
  String get einstimmung_weiter;

  /// Einstimmung (A-063): letzter Schritt im langen Abend, danach das Vorspiel
  ///
  /// In de, this message translates to:
  /// **'Weiter zum Vorspiel'**
  String get einstimmung_zum_vorspiel;

  /// Einstimmung (A-063): den Rest der Vorgeschichte überspringen
  ///
  /// In de, this message translates to:
  /// **'Vorgeschichte überspringen'**
  String get einstimmung_ueberspringen_vorgeschichte;

  /// Einstimmung (A-063): den Rest der Vorstellung überspringen
  ///
  /// In de, this message translates to:
  /// **'Vorstellung überspringen'**
  String get einstimmung_ueberspringen_vorstellung;

  /// Einstimmung (A-063): unter der Vorstellungskarte, wer die Figur am Tisch spielt (nie im Vorlesetext)
  ///
  /// In de, this message translates to:
  /// **'gespielt von {name}'**
  String einstimmung_gespielt_von(String name);

  /// Einstimmung (A-063): unter der Vorstellungskarte im Solo oder bei einer Rolle ohne Gerät
  ///
  /// In de, this message translates to:
  /// **'Die App spielt {name}'**
  String einstimmung_app_spielt(String name);

  /// Einstimmung (A-063): Gast, dessen Figur gerade vorgestellt wird
  ///
  /// In de, this message translates to:
  /// **'Du bist dran'**
  String get einstimmung_du_bist_dran;

  /// Einstimmung (A-063): Fuß auf Geräten, die nicht weiterschalten
  ///
  /// In de, this message translates to:
  /// **'{name} führt durch die Einstimmung.'**
  String einstimmung_fuehrt(String name);

  /// Einstimmung (A-063): Gast sieht, dass Vorgeschichte oder Vorstellung läuft
  ///
  /// In de, this message translates to:
  /// **'Die Einstimmung läuft.'**
  String get einstimmung_laeuft;

  /// Assistent (A-063): Überschrift des Schalters für Vorgeschichte und Vorstellung
  ///
  /// In de, this message translates to:
  /// **'Einstimmung'**
  String get abend_einstimmung_titel;

  /// Assistent (A-063): Schalter für die Einstimmung vor dem Auftakt
  ///
  /// In de, this message translates to:
  /// **'Vorgeschichte und Vorstellung'**
  String get abend_einstimmung_schalter;

  /// Assistent (A-063): Erklärung unter dem Schalter
  ///
  /// In de, this message translates to:
  /// **'Vor dem Auftakt: erst die Vorgeschichte, dann wird jede Figur vorgestellt.'**
  String get abend_einstimmung_hinweis;

  /// Assistent (A-063): Dauer der Einstimmung bei der gewählten Personenzahl
  ///
  /// In de, this message translates to:
  /// **'Dauert etwa {minuten} Minuten.'**
  String abend_einstimmung_dauer(int minuten);

  /// Assistent (A-063): Zeile der Startübersicht
  ///
  /// In de, this message translates to:
  /// **'Einstimmung'**
  String get abend_start_einstimmung;

  /// Assistent (A-063): Startübersicht, Einstimmung eingeschaltet
  ///
  /// In de, this message translates to:
  /// **'Vorgeschichte und Vorstellung'**
  String get abend_einstimmung_an;

  /// Assistent (A-063): Startübersicht, ohne Einstimmung
  ///
  /// In de, this message translates to:
  /// **'Direkt zum Auftakt'**
  String get abend_einstimmung_aus;

  /// Wer macht was (A-063): Abschnitt Vorgeschichte und Vorstellung
  ///
  /// In de, this message translates to:
  /// **'Einstimmung'**
  String get uebersicht_phase_einstimmung;

  /// Wer macht was (A-063): Detektiv in der Einstimmung
  ///
  /// In de, this message translates to:
  /// **'Zuhören, die Gäste kennenlernen'**
  String get aufgabe_detektiv_einstimmung;

  /// Wer macht was (A-063): Erzähler in der Einstimmung
  ///
  /// In de, this message translates to:
  /// **'Vorgeschichte lesen, Figuren vorstellen'**
  String get aufgabe_erzaehler_einstimmung;

  /// Wer macht was (A-063): Rolle in der Einstimmung
  ///
  /// In de, this message translates to:
  /// **'Zuhören, die anderen Figuren kennenlernen'**
  String get aufgabe_rolle_einstimmung;

  /// Wer macht was (A-063): Assistenz in der Einstimmung
  ///
  /// In de, this message translates to:
  /// **'Zuhören und die Runde kennenlernen'**
  String get aufgabe_assistenz_einstimmung;

  /// Erzählerakte (A-063): Knopf und Titel, nur auf dem Erzähler-Platz
  ///
  /// In de, this message translates to:
  /// **'Erzählerakte'**
  String get erzaehlerakte_titel;

  /// Erzählerakte (A-063): Zeile unter dem Eintrag in der Rollenphase
  ///
  /// In de, this message translates to:
  /// **'Hintergründe und Netz aller Figuren'**
  String get erzaehlerakte_eintrag;

  /// Erzählerakte (A-063): Eintrag in der Rollenphase, für wen sie ist
  ///
  /// In de, this message translates to:
  /// **'Für {name}'**
  String erzaehlerakte_fuer(String name);

  /// Erzählerakte (A-063): Reiter mit allen Figuren
  ///
  /// In de, this message translates to:
  /// **'Figuren'**
  String get erzaehlerakte_reiter_figuren;

  /// Erzählerakte (A-063): Reiter mit dem Beziehungsnetz
  ///
  /// In de, this message translates to:
  /// **'Netz'**
  String get erzaehlerakte_reiter_netz;

  /// Erzählerakte (A-063): Hinweis unter dem Netz
  ///
  /// In de, this message translates to:
  /// **'Tipp auf eine Figur zeigt ihre Bindungen.'**
  String get erzaehlerakte_netz_tipp;

  /// Erzählerakte (A-063): Auswahl im Netz aufheben
  ///
  /// In de, this message translates to:
  /// **'Alle Bindungen'**
  String get erzaehlerakte_netz_alle;

  /// Erzählerakte (A-063): die Akte des Abends als PDF, nur auf dem Erzähler-Platz
  ///
  /// In de, this message translates to:
  /// **'Als PDF'**
  String get erzaehlerakte_pdf;

  /// Erzählerakte (A-063): Bildschirmleser für eine Figur im Netz
  ///
  /// In de, this message translates to:
  /// **'{name}, {anzahl} Bindungen'**
  String erzaehlerakte_figur_semantik(String name, int anzahl);

  /// Gast: Überschrift der gemeinsamen Rundenuhr
  ///
  /// In de, this message translates to:
  /// **'Zeit für diese Runde'**
  String get online_uhr_titel;

  /// Gast, der leitet: Knopf der Rundenuhr
  ///
  /// In de, this message translates to:
  /// **'Uhr starten'**
  String get online_uhr_start;

  /// Gast, der leitet: Knopf der Rundenuhr
  ///
  /// In de, this message translates to:
  /// **'Uhr anhalten'**
  String get online_uhr_pause;

  /// Gast: Stempel, wenn die Rundenzeit um ist
  ///
  /// In de, this message translates to:
  /// **'Die Zeit ist um.'**
  String get online_uhr_um;

  /// Gastgeber: Den Detektiv-Sitz übernimmt nur der Gastgeber oder ein Gerät ohne Figur (A-062)
  ///
  /// In de, this message translates to:
  /// **'Wer eine Figur spielt, behält sie. Übernehmen kannst du selbst oder ein Platz ohne Figur.'**
  String get online_detektiv_wer_figuren;

  /// Einrichtung (M7b): Überschrift der Wahl kurzer oder langer Abend, nur Akten mit Langfassung
  ///
  /// In de, this message translates to:
  /// **'Länge des Abends'**
  String get abend_fassung_titel;

  /// Einrichtung und Startübersicht (M7b): der kurze Abend
  ///
  /// In de, this message translates to:
  /// **'Kurzer Abend'**
  String get abend_fassung_kurz;

  /// Einrichtung und Startübersicht (M7b): der lange Abend mit Streifzug
  ///
  /// In de, this message translates to:
  /// **'Langer Abend'**
  String get abend_fassung_lang;

  /// Einrichtung (M7b): Wahl der Fassung mit geschätzter Abendlänge bei der Vorgabe ihrer Rundendauer
  ///
  /// In de, this message translates to:
  /// **'{fassung} · ca. {minuten} Min.'**
  String abend_fassung_mit_dauer(String fassung, int minuten);

  /// Einrichtung (M7b): Hinweis unter der Wahl, kurzer Abend gewählt
  ///
  /// In de, this message translates to:
  /// **'Der gewohnte Abend am Tisch.'**
  String get abend_fassung_hinweis_kurz;

  /// Einrichtung (M7b): Hinweis unter der Wahl, langer Abend gewählt
  ///
  /// In de, this message translates to:
  /// **'Streifzug durch Schloss, Hof und Garten.'**
  String get abend_fassung_hinweis_lang;

  /// Einrichtung (M7b): geschätzte Länge des ganzen Abends unter der Rundendauer (K-18)
  ///
  /// In de, this message translates to:
  /// **'Ganzer Abend: ca. {minuten} Min.'**
  String abend_dauer_ca(int minuten);

  /// Einrichtung (M7b): Im langen Abend deckt die Rundenuhr Gespräche und Entscheidungen ab
  ///
  /// In de, this message translates to:
  /// **'Die Uhr läuft über den ganzen Streifzug.'**
  String get abend_dauer_lang_hinweis;

  /// Startübersicht (M7b): geschätzte Länge des Abends
  ///
  /// In de, this message translates to:
  /// **'ca. {minuten} Min.'**
  String abend_ca_minuten(int minuten);

  /// Startübersicht (M7b): kurzer oder langer Abend
  ///
  /// In de, this message translates to:
  /// **'Abend'**
  String get abend_start_fassung;

  /// Dein Moment (Finale §3): Assistent: Überschrift des Schalters
  ///
  /// In de, this message translates to:
  /// **'Dein Moment'**
  String get abend_moment_titel;

  /// Dein Moment (Finale §3): Assistent: Beschriftung des Schalters
  ///
  /// In de, this message translates to:
  /// **'Heimliche Züge in jeder Runde'**
  String get abend_moment_schalter;

  /// Dein Moment (Finale §3): Assistent: Hinweis unter dem Schalter
  ///
  /// In de, this message translates to:
  /// **'Jede Rolle zieht geheim und formt Würfel, Zeit und Gerüchte. Aus: Gruppenwahl wie bisher.'**
  String get abend_moment_hinweis;

  /// Dein Moment (Finale §3): Startübersicht: Feldname
  ///
  /// In de, this message translates to:
  /// **'Dein Moment'**
  String get abend_start_moment;

  /// Dein Moment (Finale §3): Startübersicht: Wert an
  ///
  /// In de, this message translates to:
  /// **'an'**
  String get abend_moment_an;

  /// Dein Moment (Finale §3): Startübersicht: Wert aus
  ///
  /// In de, this message translates to:
  /// **'aus'**
  String get abend_moment_aus;

  /// Dein Moment (Finale §3): Wer macht was: Rolle in den Gesprächen mit Schicht (höchstens acht Wörter)
  ///
  /// In de, this message translates to:
  /// **'Gespräch führen, geheim deinen Moment ziehen'**
  String get aufgabe_rolle_moment;

  /// Dein Moment (Finale §3): Wer macht was: Detektiv in der Ermittlung mit Schicht
  ///
  /// In de, this message translates to:
  /// **'Tischwerte lesen, nach Pech gemeinsam rufen'**
  String get aufgabe_detektiv_tischwerte;

  /// Dein Moment (Finale §3): Wer macht was: Erzähler in der Ermittlung mit Schicht
  ///
  /// In de, this message translates to:
  /// **'Zu Beginn der Ermittlung die Folgen vorlesen'**
  String get aufgabe_erzaehler_folgen;

  /// Dein Moment (Finale §3): Überschrift der Liste und der verdeckten Ansicht
  ///
  /// In de, this message translates to:
  /// **'Dein Moment'**
  String get moment_titel;

  /// Dein Moment (Finale §3): Hinweis über der Liste am Tisch
  ///
  /// In de, this message translates to:
  /// **'Reihum zieht jede Person geheim einen Zug. Erst dann geht es weiter.'**
  String get moment_hinweis;

  /// Dein Moment (Finale §3): Zeile je Person in der Liste
  ///
  /// In de, this message translates to:
  /// **'Dein Moment: {zustand}'**
  String moment_zeile(String zustand);

  /// Dein Moment (Finale §3): Zustand: noch nicht gezogen
  ///
  /// In de, this message translates to:
  /// **'offen'**
  String get moment_offen;

  /// Dein Moment (Finale §3): Zustand: gezogen
  ///
  /// In de, this message translates to:
  /// **'fertig'**
  String get moment_fertig;

  /// Dein Moment (Finale §3): Liste: alle fertig
  ///
  /// In de, this message translates to:
  /// **'Alle haben ihren Moment gezogen.'**
  String get moment_alle;

  /// Dein Moment (Finale §3): Solo: Hinweis statt Liste
  ///
  /// In de, this message translates to:
  /// **'Die Rollen der App ziehen ihren Moment selbst.'**
  String get moment_solo;

  /// Dein Moment (Finale §3): Zwischenstufe: Gerät weitergeben
  ///
  /// In de, this message translates to:
  /// **'Gib das Gerät an {name}.'**
  String moment_weitergeben(String name);

  /// Dein Moment (Finale §3): Zwischenstufe: Knopf
  ///
  /// In de, this message translates to:
  /// **'Ich bin {name}, zeig her'**
  String moment_zeig_her(String name);

  /// Dein Moment (Finale §3): Zwischenstufe: Abbruch
  ///
  /// In de, this message translates to:
  /// **'Zurück'**
  String get moment_zurueck;

  /// Dein Moment (Finale §3): Abschnitt mit den privaten Nachrichten der Vorrunde
  ///
  /// In de, this message translates to:
  /// **'Was du erfahren hast'**
  String get moment_erfahren;

  /// Dein Moment (Finale §3): Keine privaten Nachrichten
  ///
  /// In de, this message translates to:
  /// **'Diesmal hast du nichts erfahren.'**
  String get moment_nichts;

  /// Dein Moment (Finale §3): Abschnitt mit den zwei Sternen
  ///
  /// In de, this message translates to:
  /// **'Deine Ziele'**
  String get moment_ziele;

  /// Dein Moment (Finale §3): Kopf einer Sternkarte
  ///
  /// In de, this message translates to:
  /// **'Stern {nr}'**
  String moment_stern(int nr);

  /// Dein Moment (Finale §3): Stand eines Sterns
  ///
  /// In de, this message translates to:
  /// **'offen'**
  String get moment_stand_offen;

  /// Dein Moment (Finale §3): Stand eines Sterns
  ///
  /// In de, this message translates to:
  /// **'erreicht'**
  String get moment_stand_erreicht;

  /// Dein Moment (Finale §3): Stand eines Sterns
  ///
  /// In de, this message translates to:
  /// **'verloren'**
  String get moment_stand_verloren;

  /// Dein Moment (Finale §3): Abschnitt mit dem Raster der Züge
  ///
  /// In de, this message translates to:
  /// **'Dein Zug'**
  String get moment_zug_waehlen;

  /// Dein Moment (Finale §3): Ausgegraute Kachel eines Einmal-Zugs
  ///
  /// In de, this message translates to:
  /// **'Schon gespielt'**
  String get moment_einmal;

  /// Dein Moment (Finale §3): Ausgegraute Kachel ohne erlaubtes Ziel
  ///
  /// In de, this message translates to:
  /// **'Gerade nicht möglich'**
  String get moment_gesperrt;

  /// Dein Moment (Finale §3): Zielwahl beim Decken: sich selbst
  ///
  /// In de, this message translates to:
  /// **'Ich selbst'**
  String get moment_ich_selbst;

  /// Dein Moment (Finale §3): Tipp: niemand
  ///
  /// In de, this message translates to:
  /// **'Keine Ahnung'**
  String get moment_keine_ahnung;

  /// Dein Moment (Finale §3): Knopf: Zug bestätigen und zudecken
  ///
  /// In de, this message translates to:
  /// **'Das ist mein Zug'**
  String get moment_bestaetigen;

  /// Dein Moment (Finale §3): Kachel: denselben Zug wie in der Runde davor
  ///
  /// In de, this message translates to:
  /// **'Wie letzte Runde'**
  String get moment_wie_letzte;

  /// Dein Moment (Finale §3): Kurzform eines Zugs mit Ziel
  ///
  /// In de, this message translates to:
  /// **'{zug} auf {name}'**
  String moment_zug_auf(String zug, String name);

  /// Dein Moment (Finale §3): Zug steht schon, lässt sich bis zu den Folgen ändern
  ///
  /// In de, this message translates to:
  /// **'Gezogen: {zug}'**
  String moment_dein_zug(String zug);

  /// Dein Moment (Finale §3): Protokoll: kein Zug
  ///
  /// In de, this message translates to:
  /// **'abgewartet'**
  String get moment_abgewartet;

  /// Dein Moment (Finale §3): Dossier: erster Stichpunkt (R17)
  ///
  /// In de, this message translates to:
  /// **'Jede Runde ziehst du geheim einen Zug'**
  String get moment_erklaerung_1;

  /// Dein Moment (Finale §3): Dossier: zweiter Stichpunkt (R17)
  ///
  /// In de, this message translates to:
  /// **'Er formt Würfel, Zeit und Gerüchte'**
  String get moment_erklaerung_2;

  /// Dein Moment (Finale §3): Dossier: dritter Stichpunkt (R17)
  ///
  /// In de, this message translates to:
  /// **'Zwei Sterne sind deine geheimen Ziele'**
  String get moment_erklaerung_3;

  /// Dein Moment (Finale §3): Gast: nach dem Senden
  ///
  /// In de, this message translates to:
  /// **'Dein Zug steht. Bis zu den Folgen kannst du ihn ändern.'**
  String get moment_gezogen_online;

  /// Dein Moment (Finale §3): Wer leitet: Knopf, wenn noch nicht alle gezogen haben
  ///
  /// In de, this message translates to:
  /// **'Letzter Aufruf'**
  String get moment_aufruf_knopf;

  /// Dein Moment (Finale §3): Wer leitet: Hinweis über dem Knopf
  ///
  /// In de, this message translates to:
  /// **'Noch nicht alle haben ihren Moment gezogen.'**
  String get moment_aufruf_hinweis;

  /// Dein Moment (Finale §3): Countdown nach dem letzten Aufruf
  ///
  /// In de, this message translates to:
  /// **'Letzter Aufruf: noch {sekunden} Sekunden'**
  String moment_aufruf_laeuft(int sekunden);

  /// Dein Moment (Finale §3): Nach dem Countdown
  ///
  /// In de, this message translates to:
  /// **'Wer jetzt nicht gezogen hat, wartet diese Runde ab.'**
  String get moment_aufruf_vorbei;

  /// Dein Moment (Finale §3): Hinweis für Sitze ohne Figur
  ///
  /// In de, this message translates to:
  /// **'Alle ziehen gerade ihren Moment.'**
  String get moment_warten;

  /// Dein Moment (Finale §3): Zu Beginn der Ermittlung
  ///
  /// In de, this message translates to:
  /// **'Die Folgen eures Moments'**
  String get einfluss_folgen_titel;

  /// Dein Moment (Finale §3): Knopf nach den Folgen
  ///
  /// In de, this message translates to:
  /// **'Zur Ermittlung'**
  String get einfluss_folgen_weiter;

  /// Dein Moment (Finale §3): Solo: Reaktionen der Rollen der App
  ///
  /// In de, this message translates to:
  /// **'Am Tisch geraunt'**
  String get einfluss_blasen_titel;

  /// Dein Moment (Finale §3): Chancenvorschau: Zeile Tischwert
  ///
  /// In de, this message translates to:
  /// **'Tisch'**
  String get einfluss_tisch;

  /// Dein Moment (Finale §3): Chancenvorschau: Bonus nach einem Umweg
  ///
  /// In de, this message translates to:
  /// **'Umweg'**
  String get einfluss_umweg;

  /// Dein Moment (Finale §3): Fundkarte und Notizbuch: Kopf einer Randnotiz
  ///
  /// In de, this message translates to:
  /// **'Randnotiz'**
  String get einfluss_randnotiz;

  /// Dein Moment (Finale §3.6): Notizbuch: Kopf eines ausgepackten Fakts, mit dem Namen am Tisch
  ///
  /// In de, this message translates to:
  /// **'Ausgepackt: {name}'**
  String einfluss_ausgepackt(String name);

  /// Dein Moment (Finale §3): Leisten Zusammenhalt und Spuk
  ///
  /// In de, this message translates to:
  /// **'Stimmung am Tisch'**
  String get einfluss_leisten_titel;

  /// Dein Moment (Finale §3): Name der Leiste
  ///
  /// In de, this message translates to:
  /// **'Zusammenhalt'**
  String get einfluss_zusammenhalt;

  /// Dein Moment (Finale §3): Name der Leiste
  ///
  /// In de, this message translates to:
  /// **'Spuk'**
  String get einfluss_spuk;

  /// Dein Moment (Finale §3): Stand einer Leiste
  ///
  /// In de, this message translates to:
  /// **'{wert} von {max}'**
  String einfluss_leiste_stand(int wert, int max);

  /// Dein Moment (Finale §3): Resümee: Ereignisse
  ///
  /// In de, this message translates to:
  /// **'Was in dieser Runde geschah'**
  String get einfluss_ereignisse_titel;

  /// Dein Moment (Finale §3): Resümee: Funde, die bis jetzt warteten
  ///
  /// In de, this message translates to:
  /// **'Jetzt sichtbar'**
  String get einfluss_nachgereicht_titel;

  /// Dein Moment (Finale §3): Anklage: Zahl der Nachfragen
  ///
  /// In de, this message translates to:
  /// **'Offene Nachfragen: {n}'**
  String einfluss_nachfrage_offen(int n);

  /// Dein Moment (Finale §3): Anklage: Auswahl der Option
  ///
  /// In de, this message translates to:
  /// **'Zu welcher Wahl fragst du nach?'**
  String get einfluss_nachfrage_waehlen;

  /// Dein Moment (Finale §3): Anklage: Knopf
  ///
  /// In de, this message translates to:
  /// **'Nachfragen'**
  String get einfluss_nachfrage_knopf;

  /// Dein Moment (Finale §3): Auflösung: alle Züge
  ///
  /// In de, this message translates to:
  /// **'Protokoll der Nacht'**
  String get einfluss_protokoll_titel;

  /// Dein Moment (Finale §3): Auflösung: Kopf einer Runde
  ///
  /// In de, this message translates to:
  /// **'Runde {nr}'**
  String einfluss_runde(int nr);

  /// Dein Moment (Finale §3): Auflösung: Zug der App für eine Rolle ohne Mensch
  ///
  /// In de, this message translates to:
  /// **'App'**
  String get einfluss_bot;

  /// Dein Moment (Finale §3): Auflösung: Sterne je Figur
  ///
  /// In de, this message translates to:
  /// **'Sterne der Nacht'**
  String get einfluss_sterne_titel;

  /// Dein Moment (Finale §3): Auflösung: Tipps aus Runde drei
  ///
  /// In de, this message translates to:
  /// **'Geheime Tipps'**
  String get einfluss_tipps_titel;

  /// Dein Moment (Finale §3): Auflösung: Feldname
  ///
  /// In de, this message translates to:
  /// **'Punkte'**
  String get einfluss_punkte;

  /// Dein Moment (Finale §3): Auflösung: Feldname
  ///
  /// In de, this message translates to:
  /// **'Tischbonus'**
  String get einfluss_tischbonus;

  /// Dein Moment (Finale §3): Auflösung: Feldname
  ///
  /// In de, this message translates to:
  /// **'Endwert'**
  String get einfluss_endwert;

  /// Dein Moment (Finale §3): Erzähler: Zug-Tafel
  ///
  /// In de, this message translates to:
  /// **'Züge dieser Runde'**
  String get einfluss_tafel_titel;

  /// Dein Moment (Finale §3): Erzähler: Hinweis zur Zug-Tafel
  ///
  /// In de, this message translates to:
  /// **'Nur für dich. Nie vorlesen.'**
  String get einfluss_tafel_hinweis;

  /// Dein Moment (Finale §3): Erzähler: Zug-Tafel ohne Züge
  ///
  /// In de, this message translates to:
  /// **'Noch hat niemand gezogen.'**
  String get einfluss_tafel_leer;

  /// Dein Moment (Finale §3): Fundkarte nach einem Umweg, die Fakten warten
  ///
  /// In de, this message translates to:
  /// **'Die Fakten kommen im Zwischenresümee.'**
  String get einfluss_verzoegert;

  /// Startübersicht (M7b): geschätzte Länge des Abends
  ///
  /// In de, this message translates to:
  /// **'Länge'**
  String get abend_start_laenge;

  /// Streifzug (M7b): Überschrift des Streifzugs durchs Schloss im langen Abend
  ///
  /// In de, this message translates to:
  /// **'Streifzug'**
  String get streifzug_titel;

  /// Streifzug (M7b): Handlung an einer Figur am Treffpunkt
  ///
  /// In de, this message translates to:
  /// **'Ansprechen'**
  String get streifzug_ansprechen;

  /// Streifzug (M7b): Restzeit der Rundenuhr in der Kopfzeile
  ///
  /// In de, this message translates to:
  /// **'Noch {zeit}'**
  String streifzug_uhr_rest(String zeit);

  /// Streifzug (M7b): Weg zurück in den Keller sofort beenden
  ///
  /// In de, this message translates to:
  /// **'Abkürzen'**
  String get streifzug_abkuerzen;

  /// Streifzug (M7b): Knopf: zurück in den Keller, dann die nächste Entscheidung
  ///
  /// In de, this message translates to:
  /// **'Zur Entscheidung'**
  String get streifzug_zur_entscheidung;

  /// Streifzug (M7b): Rundenstart schließen und losgehen
  ///
  /// In de, this message translates to:
  /// **'Los geht’s'**
  String get streifzug_los;

  /// Streifzug (M7b): Offene Karte schließen
  ///
  /// In de, this message translates to:
  /// **'Zurück zur Karte'**
  String get streifzug_zur_karte;

  /// Streifzug (M7b): Erkundungskarte schließen
  ///
  /// In de, this message translates to:
  /// **'Weiter erkunden'**
  String get streifzug_weiter_erkunden;

  /// Streifzug (M7b): Hinweis: der Detektiv geht vor der Entscheidung zurück
  ///
  /// In de, this message translates to:
  /// **'Zurück in den Keller …'**
  String get streifzug_rueckweg;

  /// Streifzug (M7b): Hinweis: der Detektiv geht gerade zu einem Ziel
  ///
  /// In de, this message translates to:
  /// **'Unterwegs …'**
  String get streifzug_unterwegs;

  /// Streifzug (M7b): Hinweis, wenn kein Treffpunkt mehr offen ist
  ///
  /// In de, this message translates to:
  /// **'Alle Befragungen dieser Runde sind geführt.'**
  String get streifzug_befragungen_fertig;

  /// Streifzug (M7b): Hinweis, wenn die Runde nur noch auf „Dein Moment“ einzelner Personen wartet
  ///
  /// In de, this message translates to:
  /// **'Alle Befragungen sind geführt. Jetzt fehlen noch geheime Züge.'**
  String get streifzug_moment_fehlt;

  /// Streifzug (M7b): Zeile unter „Dein Moment“ mit den Namen derer, die noch keinen geheimen Zug gemacht haben
  ///
  /// In de, this message translates to:
  /// **'Noch offen: {namen}'**
  String streifzug_moment_offen(String namen);

  /// Streifzug (M7b): Knopf im Fuß, solange die Runde nur noch auf „Dein Moment“ wartet
  ///
  /// In de, this message translates to:
  /// **'Zu den geheimen Zügen'**
  String get streifzug_zu_momenten;

  /// Streifzug (M7b): Karte eines Treffpunkts, etwa „Triff Ahmet am Brunnen“
  ///
  /// In de, this message translates to:
  /// **'Triff {name} {ort}'**
  String streifzug_triff(String name, String ort);

  /// Streifzug (M7b): Befragung gestellt, am Tisch noch nicht beantwortet
  ///
  /// In de, this message translates to:
  /// **'Antwort steht noch aus'**
  String get streifzug_antwort_offen;

  /// Streifzug (M7b): Befragung, die der Detektiv frei wählen kann
  ///
  /// In de, this message translates to:
  /// **'Freie Wahl'**
  String get streifzug_frei;

  /// Streifzug (M7b): Hinweis in den Entscheidungen
  ///
  /// In de, this message translates to:
  /// **'Die nächste Entscheidung wartet im Keller.'**
  String get streifzug_entscheidung_wartet;

  /// Streifzug (M7b): Reihum nach dem Deckel der freien Erkundung: Überschrift
  ///
  /// In de, this message translates to:
  /// **'Zeit für den Tisch'**
  String get streifzug_deckel_titel;

  /// Streifzug (M7b): Reihum nach dem Deckel: Stichpunkt eins
  ///
  /// In de, this message translates to:
  /// **'Genug erkundet in dieser Runde.'**
  String get streifzug_deckel_1;

  /// Streifzug (M7b): Reihum nach dem Deckel: Stichpunkt zwei
  ///
  /// In de, this message translates to:
  /// **'Jetzt zählen Gruppe und Tisch.'**
  String get streifzug_deckel_2;

  /// Streifzug (M7b): Reihum nach dem Deckel: Stichpunkt drei
  ///
  /// In de, this message translates to:
  /// **'Befragungen gehen weiter.'**
  String get streifzug_deckel_3;

  /// Streifzug (M7b): Karte eines Erkundungsorts
  ///
  /// In de, this message translates to:
  /// **'Erkunde: {ort}'**
  String streifzug_erkunde(String ort);

  /// Streifzug (M7b): Reihum: Tischgespräche und Spickzettel
  ///
  /// In de, this message translates to:
  /// **'Am Tisch'**
  String get streifzug_tisch;

  /// Streifzug (M7b): Reihum: Zeile unter „Am Tisch“
  ///
  /// In de, this message translates to:
  /// **'Gespräche und Spickzettel'**
  String get streifzug_tisch_unter;

  /// Streifzug (M7b): Karte mit Erzähltext und Uhr der Runde
  ///
  /// In de, this message translates to:
  /// **'Rundenstart'**
  String get streifzug_rundenstart;

  /// Streifzug (M7b): Zeile unter „Rundenstart“
  ///
  /// In de, this message translates to:
  /// **'Erzähler und Uhr'**
  String get streifzug_rundenstart_unter;

  /// Überschrift über den Treffen der Runde im Streifzug.
  ///
  /// In de, this message translates to:
  /// **'Wen triffst du?'**
  String get streifzug_abschnitt_treffen;

  /// Überschrift über den Orten zum Erkunden im Streifzug.
  ///
  /// In de, this message translates to:
  /// **'Was siehst du dir an?'**
  String get streifzug_abschnitt_orte;

  /// Vorlesetext des Knopfs, der die Rundenuhr im Streifzug startet.
  ///
  /// In de, this message translates to:
  /// **'Rundenuhr starten'**
  String get streifzug_uhr_start;

  /// Titel der Seite mit der großen Rundenuhr im Streifzug.
  ///
  /// In de, this message translates to:
  /// **'Rundenuhr'**
  String get streifzug_uhr_titel;

  /// Streifzug (M7b): Impulskarte bei einer Befragung: worüber die Figur am Tisch spricht
  ///
  /// In de, this message translates to:
  /// **'Am Tisch jetzt'**
  String get streifzug_impuls_titel;

  /// Streifzug (M7b): Impulskarte ohne Tischgespräch der Figur
  ///
  /// In de, this message translates to:
  /// **'Gerade spricht niemand mit ihr am Tisch.'**
  String get streifzug_impuls_leer;

  /// Streifzug (M7b): Statuskarte der übrigen Gäste
  ///
  /// In de, this message translates to:
  /// **'Streifzug läuft'**
  String get streifzug_laeuft_titel;

  /// Streifzug (M7b): Statuskarte der übrigen Gäste: Stichpunkt
  ///
  /// In de, this message translates to:
  /// **'Der Detektiv streift durchs Schloss.'**
  String get streifzug_laeuft_text;

  /// Streifzug (M7b): Gast, der gerade befragt wird: wo der Detektiv ihn trifft
  ///
  /// In de, this message translates to:
  /// **'Der Detektiv trifft dich {ort}.'**
  String streifzug_trifft_dich(String ort);

  /// Streifzug (M7b): Erzähler und Gäste: wen der Detektiv gerade trifft
  ///
  /// In de, this message translates to:
  /// **'Trifft {name} {ort}.'**
  String streifzug_trifft(String name, String ort);

  /// Streifzug (M7b): Erzähler und Gäste: wo der Detektiv gerade ist
  ///
  /// In de, this message translates to:
  /// **'Gerade: {ort}'**
  String streifzug_ist(String ort);

  /// Streifzug (M7b): Erzähler und Gäste: der Detektiv ist im Keller
  ///
  /// In de, this message translates to:
  /// **'Im Keller'**
  String get streifzug_im_keller;

  /// Streifzug (M7b): Erzähler: Überschrift der Zuschauerkarte im langen Abend
  ///
  /// In de, this message translates to:
  /// **'Streifzug des Detektivs'**
  String get streifzug_zuschauer_titel;

  /// Laufende Nummer auf Karten und Ausweisen
  ///
  /// In de, this message translates to:
  /// **'Nr. {nr}'**
  String common_nummer(String nr);

  /// Wörtliche Rede in den Anführungszeichen der Sprache
  ///
  /// In de, this message translates to:
  /// **'„{text}“'**
  String common_zitat(String text);

  /// Profil am Rechner: Abschnitt mit Vollbild und Größe
  ///
  /// In de, this message translates to:
  /// **'Bildschirm'**
  String get rechner_titel;

  /// Schalter für das Vollbild (F11)
  ///
  /// In de, this message translates to:
  /// **'Vollbild'**
  String get rechner_vollbild;

  /// Schalter Vollbild, Bildschirmleser
  ///
  /// In de, this message translates to:
  /// **'Vollbild ist an'**
  String get rechner_vollbild_an;

  /// Schalter Vollbild, Bildschirmleser
  ///
  /// In de, this message translates to:
  /// **'Vollbild ist aus'**
  String get rechner_vollbild_aus;

  /// Knopf im Browser, solange das Spiel im Vollbild läuft
  ///
  /// In de, this message translates to:
  /// **'Vollbild verlassen'**
  String get rechner_vollbild_verlassen;

  /// Schalter: kurze Blenden, kein Flackern, keine Kamerafahrten
  ///
  /// In de, this message translates to:
  /// **'Weniger Bewegung'**
  String get rechner_ruhig;

  /// Bildschirmleser, Schalter „Weniger Bewegung“ an
  ///
  /// In de, this message translates to:
  /// **'Weniger Bewegung ist an'**
  String get rechner_ruhig_an;

  /// Bildschirmleser, Schalter „Weniger Bewegung“ aus
  ///
  /// In de, this message translates to:
  /// **'Weniger Bewegung ist aus'**
  String get rechner_ruhig_aus;

  /// Regler für die Größe der Oberfläche
  ///
  /// In de, this message translates to:
  /// **'Größe der Schrift und Karten'**
  String get rechner_groesse;

  /// Knopf am Rechner: das Programm schließen
  ///
  /// In de, this message translates to:
  /// **'Spiel beenden'**
  String get rechner_beenden;

  /// Rückfrage vor dem Beenden, Titel
  ///
  /// In de, this message translates to:
  /// **'Feierabend?'**
  String get rechner_beenden_titel;

  /// Rückfrage vor dem Beenden, Text
  ///
  /// In de, this message translates to:
  /// **'Dein Fortschritt ist gespeichert.'**
  String get rechner_beenden_text;

  /// Rückfrage vor dem Beenden, bleiben
  ///
  /// In de, this message translates to:
  /// **'Weiterspielen'**
  String get rechner_beenden_nein;

  /// Profil am Rechner: Überschrift der Tastenliste
  ///
  /// In de, this message translates to:
  /// **'Tasten'**
  String get rechner_tasten;

  /// Tastenliste
  ///
  /// In de, this message translates to:
  /// **'auswählen'**
  String get rechner_taste_waehlen;

  /// Tastenliste
  ///
  /// In de, this message translates to:
  /// **'drücken'**
  String get rechner_taste_druecken;

  /// Tastenliste
  ///
  /// In de, this message translates to:
  /// **'zurück'**
  String get rechner_taste_zurueck;

  /// Wirkung der Pause-Taste und von Start am Controller
  ///
  /// In de, this message translates to:
  /// **'Pause im Abend'**
  String get rechner_taste_pause;

  /// Tastenliste
  ///
  /// In de, this message translates to:
  /// **'laufen'**
  String get rechner_taste_laufen;

  /// Tastenliste
  ///
  /// In de, this message translates to:
  /// **'ansprechen, durchsuchen'**
  String get rechner_taste_ansprechen;

  /// Tastenliste: Beschriftung der Taste
  ///
  /// In de, this message translates to:
  /// **'Pfeile'**
  String get rechner_taste_pfeile;

  /// Tastenliste: Beschriftung der Taste
  ///
  /// In de, this message translates to:
  /// **'Eingabe'**
  String get rechner_taste_eingabe;

  /// Tastenliste mit Controller: Steuerkreuz
  ///
  /// In de, this message translates to:
  /// **'Kreuz'**
  String get rechner_taste_kreuz;

  /// Tastenliste mit Controller: linker Stick
  ///
  /// In de, this message translates to:
  /// **'Stick'**
  String get rechner_taste_stick;

  /// Tastenliste
  ///
  /// In de, this message translates to:
  /// **'Möglichkeiten auf der Karte'**
  String get rechner_taste_liste;

  /// Tastenliste
  ///
  /// In de, this message translates to:
  /// **'Notizbuch auf der Karte'**
  String get rechner_taste_notizbuch;

  /// Karte am Rechner: Hinweis zur Steuerung, ersetzt den Hinweis zum Tippen
  ///
  /// In de, this message translates to:
  /// **'Klick auf ein leuchtendes Ziel oder lauf mit W A S D hin und drück E. Das Mausrad holt die Szene näher.'**
  String get rechner_karte_hinweis;

  /// Linke Spalte am breiten Bildschirm: Verlauf des Abends
  ///
  /// In de, this message translates to:
  /// **'Der Abend'**
  String get verlauf_titel;

  /// Verlauf des Abends, Station
  ///
  /// In de, this message translates to:
  /// **'Rollen'**
  String get verlauf_rollen;

  /// Verlauf des Abends, Station
  ///
  /// In de, this message translates to:
  /// **'Auftakt'**
  String get verlauf_auftakt;

  /// Verlauf des Abends, Station
  ///
  /// In de, this message translates to:
  /// **'Anklage'**
  String get verlauf_anklage;

  /// Verlauf des Abends, Station
  ///
  /// In de, this message translates to:
  /// **'Auflösung'**
  String get verlauf_aufloesung;

  /// Verlauf des Abends, Station
  ///
  /// In de, this message translates to:
  /// **'Runde {nr}'**
  String verlauf_runde(int nr);

  /// Profil: Abschnitt mit der Sprache des Spiels
  ///
  /// In de, this message translates to:
  /// **'Sprache'**
  String get sprache_titel;

  /// Profil: Akten, die es in der gewählten Sprache noch nicht gibt
  ///
  /// In de, this message translates to:
  /// **'Noch auf Deutsch: {akten}'**
  String sprache_fehlt(String akten);

  /// No description provided for @schreibmaschine_tippen.
  ///
  /// In de, this message translates to:
  /// **'Tippen'**
  String get schreibmaschine_tippen;

  /// No description provided for @schreibmaschine_leer.
  ///
  /// In de, this message translates to:
  /// **'Leerzeichen'**
  String get schreibmaschine_leer;

  /// No description provided for @schreibmaschine_loeschen.
  ///
  /// In de, this message translates to:
  /// **'Löschen'**
  String get schreibmaschine_loeschen;

  /// No description provided for @schreibmaschine_umschalten.
  ///
  /// In de, this message translates to:
  /// **'Umschalten'**
  String get schreibmaschine_umschalten;

  /// No description provided for @schreibmaschine_fertig.
  ///
  /// In de, this message translates to:
  /// **'Fertig'**
  String get schreibmaschine_fertig;

  /// Seite einer Akte: Kopf über den Umschlägen, einer je möglichem Täter
  ///
  /// In de, this message translates to:
  /// **'{n, select, 4{Vier Wahrheiten} other{{n} Wahrheiten}}'**
  String wahrheit_titel(String n);

  /// Seite einer Akte mit nur einem Täter: Kopf über dem Umschlag
  ///
  /// In de, this message translates to:
  /// **'Wie es weiterging'**
  String get wahrheit_titel_eine;

  /// Noch keine Wahrheit gelöst
  ///
  /// In de, this message translates to:
  /// **'In dieser Akte könnten es {n, select, 4{vier Leute} other{{n} Leute}} gewesen sein. Wer es war, wechselt von Abend zu Abend. Für jeden gibt es hier ein eigenes Nachspiel. Es öffnet sich, sobald die Anklage stimmt.'**
  String wahrheit_hinweis_start(String n);

  /// Einige, aber nicht alle Wahrheiten gelöst
  ///
  /// In de, this message translates to:
  /// **'Am nächsten Abend ist es meistens jemand anderes. Sicher ist das nie.'**
  String get wahrheit_hinweis_weiter;

  /// Alle Wahrheiten gelöst
  ///
  /// In de, this message translates to:
  /// **'Alle Nachspiele sind offen. Mehr weiß niemand über diese Akte.'**
  String get wahrheit_hinweis_alle;

  /// Akte mit nur einem Täter, noch nicht gelöst
  ///
  /// In de, this message translates to:
  /// **'Hier steht, wie es danach weiterging. Das Nachspiel öffnet sich, sobald die Anklage stimmt.'**
  String get wahrheit_hinweis_eine;

  /// Akte mit nur einem Täter, gelöst
  ///
  /// In de, this message translates to:
  /// **'Das Nachspiel ist offen. Tippe auf das Bild, um es zu lesen.'**
  String get wahrheit_hinweis_eine_offen;

  /// Gelöste Wahrheiten einer Akte
  ///
  /// In de, this message translates to:
  /// **'{geloest} von {n} gelöst'**
  String wahrheit_stand(int geloest, int n);

  /// Umschlag, der noch zu ist
  ///
  /// In de, this message translates to:
  /// **'Versiegelt'**
  String get wahrheit_versiegelt;

  /// Umschlag eines Täters, der schon einmal dran war, aber nicht richtig angeklagt wurde
  ///
  /// In de, this message translates to:
  /// **'Entwischt'**
  String get wahrheit_entwischt;

  /// Unter einem offenen Umschlag: Nachspiel lesen
  ///
  /// In de, this message translates to:
  /// **'Lesen'**
  String get wahrheit_lesen;

  /// Unter einem offenen Umschlag, dessen Nachspiel gerade daliegt
  ///
  /// In de, this message translates to:
  /// **'Schließen'**
  String get wahrheit_weglegen;

  /// Für Bildschirmleser
  ///
  /// In de, this message translates to:
  /// **'Nachspiel: {name}'**
  String wahrheit_umschlag_offen(String name);

  /// Belohnungsseite: Kopf über dem Nachspiel
  ///
  /// In de, this message translates to:
  /// **'Nachspiel'**
  String get nachspiel_marke;

  /// Belohnungsseite nach einer falschen Anklage: Aufschrift auf dem Umschlag
  ///
  /// In de, this message translates to:
  /// **'Bleibt zu, bis die Anklage stimmt'**
  String get nachspiel_zu;

  /// No description provided for @tipp_verstanden.
  ///
  /// In de, this message translates to:
  /// **'Verstanden'**
  String get tipp_verstanden;

  /// No description provided for @tipp_zuhoeren_titel.
  ///
  /// In de, this message translates to:
  /// **'Erst einmal zuhören'**
  String get tipp_zuhoeren_titel;

  /// No description provided for @tipp_zuhoeren.
  ///
  /// In de, this message translates to:
  /// **'Hier erzählt jeder seine Fassung der Nacht. Nicht alles davon stimmt. Klingt etwas faul, sag: Das glaube ich nicht. Am Ende zeigt sich, ob du recht hattest.'**
  String get tipp_zuhoeren;

  /// No description provided for @tipp_fragen_titel.
  ///
  /// In de, this message translates to:
  /// **'Du stellst die Fragen'**
  String get tipp_fragen_titel;

  /// No description provided for @tipp_fragen.
  ///
  /// In de, this message translates to:
  /// **'Tippe eine Frage an, dann steht die Antwort darunter. Nicht alles davon stimmt. Später liest du jede Antwort im Notizbuch nach.'**
  String get tipp_fragen;

  /// No description provided for @tipp_gespraech_titel.
  ///
  /// In de, this message translates to:
  /// **'Jetzt redet ihr'**
  String get tipp_gespraech_titel;

  /// No description provided for @tipp_gespraech.
  ///
  /// In de, this message translates to:
  /// **'Die Gespräche führt ihr selbst, am Tisch oder im Videochat. Wer mit wem spricht, steht weiter unten. Die Uhr ist nur eine Hilfe: Weiter geht es, wenn ihr so weit seid.'**
  String get tipp_gespraech;

  /// No description provided for @tipp_karte_titel.
  ///
  /// In de, this message translates to:
  /// **'Mehrere Spuren, eine Wahl'**
  String get tipp_karte_titel;

  /// No description provided for @tipp_karte.
  ///
  /// In de, this message translates to:
  /// **'{solo, select, ja{Zu jeder Frage leuchten auf der Karte mehrere Spuren. Du kannst nur einer davon folgen, und der Fall bleibt trotzdem lösbar. Nachtminuten sind Spielzeit. Sie laufen nur, wenn du etwas tust.} other{Zu jeder Frage leuchten auf der Karte mehrere Spuren. Ihr könnt nur einer davon folgen, und der Fall bleibt trotzdem lösbar. Nachtminuten sind Spielzeit. Sie laufen nur, wenn ihr etwas tut.}}'**
  String tipp_karte(String solo);

  /// No description provided for @tipp_wuerfel_titel.
  ///
  /// In de, this message translates to:
  /// **'Keine Angst vor Pech'**
  String get tipp_wuerfel_titel;

  /// No description provided for @tipp_wuerfel.
  ///
  /// In de, this message translates to:
  /// **'{solo, select, ja{Der Würfel entscheidet nur, wie viel Zeit ein Fund kostet. Nach Pech versuchst du es noch einmal, spätestens der dritte Anlauf gelingt. Dazu gibt es eine Marke. Sie macht einen späteren Wurf besser.} other{Der Würfel entscheidet nur, wie viel Zeit ein Fund kostet. Nach Pech versucht ihr es noch einmal, spätestens der dritte Anlauf gelingt. Dazu gibt es eine Marke. Sie macht einen späteren Wurf besser.}}'**
  String tipp_wuerfel(String solo);

  /// No description provided for @tipp_wahl_titel.
  ///
  /// In de, this message translates to:
  /// **'Helfen oder nicht?'**
  String get tipp_wahl_titel;

  /// No description provided for @tipp_wahl.
  ///
  /// In de, this message translates to:
  /// **'{solo, select, ja{Jede Person am Tisch wählt geheim, ob sie dir hilft. Helfen genug, stimmt der nächste Hinweis. Sonst führt er dich vielleicht in die Irre.} other{Jede Person wählt geheim, ob sie bei der Suche hilft. Helfen genug, stimmt der nächste Hinweis. Sonst führt er euch vielleicht in die Irre.}}'**
  String tipp_wahl(String solo);

  /// No description provided for @tipp_resuemee_titel.
  ///
  /// In de, this message translates to:
  /// **'Eine Runde ist geschafft'**
  String get tipp_resuemee_titel;

  /// No description provided for @tipp_resuemee.
  ///
  /// In de, this message translates to:
  /// **'{solo, select, ja{Hier steht, wer nach deinen Funden noch verdächtig ist. Was jemand nur behauptet hat, zählt dabei nicht.} other{Hier steht, wer nach euren Funden noch verdächtig ist. Was jemand nur behauptet hat, zählt dabei nicht.}}'**
  String tipp_resuemee(String solo);

  /// No description provided for @tipp_anklage_titel.
  ///
  /// In de, this message translates to:
  /// **'Kein Grund zur Eile'**
  String get tipp_anklage_titel;

  /// No description provided for @tipp_anklage.
  ///
  /// In de, this message translates to:
  /// **'{solo, select, ja{Eine dieser vier Personen war es. Schlag im Notizbuch nach, was du gefunden hast. Liegst du daneben, erfährst du am Ende trotzdem die ganze Wahrheit.} other{Eine dieser vier Personen war es. Schlagt im Notizbuch nach, was ihr gefunden habt. Liegt ihr daneben, erfahrt ihr am Ende trotzdem die ganze Wahrheit.}}'**
  String tipp_anklage(String solo);

  /// No description provided for @tipp_schalter_titel.
  ///
  /// In de, this message translates to:
  /// **'Zum ersten Mal dabei?'**
  String get tipp_schalter_titel;

  /// No description provided for @tipp_schalter.
  ///
  /// In de, this message translates to:
  /// **'Hinweise für Neulinge'**
  String get tipp_schalter;

  /// No description provided for @tipp_schalter_hinweis.
  ///
  /// In de, this message translates to:
  /// **'Kleine Zettel erklären, was zum ersten Mal vorkommt.'**
  String get tipp_schalter_hinweis;

  /// Knopf auf der Seite einer Akte: kurzes Hörspiel aus dem Anfang des Abends
  ///
  /// In de, this message translates to:
  /// **'Kostprobe anhören'**
  String get kostprobe_hoeren;

  /// Online-Gast, Rolle lesen: Titel des Hinweiszettels
  ///
  /// In de, this message translates to:
  /// **'Das liest nur du'**
  String get tipp_gast_rolle_titel;

  /// Online-Gast, Rolle lesen. Für alle Rollen gleich, damit ein Blick über die Schulter nichts verrät
  ///
  /// In de, this message translates to:
  /// **'Das ist deine Figur für heute Abend. Auswendig lernen musst du nichts. Was du verbirgst, behältst du für dich. Unter „Meine Rolle“ schlägst du später alles wieder nach.'**
  String get tipp_gast_rolle;

  /// Online-Gast, der den Abend führt: Titel des Hinweiszettels
  ///
  /// In de, this message translates to:
  /// **'Du liest vor'**
  String get tipp_gast_vorlesen_titel;

  /// Online-Gast, der den Abend führt
  ///
  /// In de, this message translates to:
  /// **'Lies den Text laut und in Ruhe vor. Geht es weiter, tippst du unten auf den Knopf. Alle anderen Geräte blättern dann mit.'**
  String get tipp_gast_vorlesen;

  /// Online-Gast mit Rolle, Gespräche: Titel des Hinweiszettels
  ///
  /// In de, this message translates to:
  /// **'Jetzt redet ihr'**
  String get tipp_gast_gespraech_titel;

  /// Online-Gast mit Rolle, Gespräche
  ///
  /// In de, this message translates to:
  /// **'Sprich die Leute auf deinen Karten an, am Tisch oder im Videochat. Sag in eigenen Worten, was auf der Karte steht. Niemand erwartet ein Theaterstück.'**
  String get tipp_gast_gespraech;

  /// Online-Gast, der ermittelt, Gespräche: Titel des Hinweiszettels
  ///
  /// In de, this message translates to:
  /// **'Du stellst die Fragen'**
  String get tipp_gast_fragen_titel;

  /// Online-Gast, der ermittelt, Gespräche
  ///
  /// In de, this message translates to:
  /// **'Tippe eine Frage an und stell sie laut, am Tisch oder im Videochat. Spielt die App eine Person, steht ihre Antwort gleich darunter. Nicht alles davon stimmt.'**
  String get tipp_gast_fragen;

  /// Online-Gast, der nicht ermittelt, Spurensuche: Titel des Hinweiszettels
  ///
  /// In de, this message translates to:
  /// **'Rede ruhig mit'**
  String get tipp_gast_ermittlung_titel;

  /// Online-Gast, der nicht ermittelt, Spurensuche
  ///
  /// In de, this message translates to:
  /// **'Eine Person sucht die Spuren, und du siehst hier jeden Schritt. Sag laut, was du davon hältst. Manchmal würfelst du. Dann erscheint hier ein Knopf.'**
  String get tipp_gast_ermittlung;

  /// Online-Gast, der ermittelt, Spurensuche: Titel des Hinweiszettels
  ///
  /// In de, this message translates to:
  /// **'Mehrere Spuren, eine Wahl'**
  String get tipp_gast_karte_titel;

  /// Online-Gast, der ermittelt, Spurensuche
  ///
  /// In de, this message translates to:
  /// **'Zu jeder Frage gibt es mehrere Spuren. Du kannst nur einer davon folgen, und der Fall bleibt trotzdem lösbar. Frag ruhig die anderen, was sie meinen. Nachtminuten sind Spielzeit. Sie laufen nur, wenn du etwas tust.'**
  String get tipp_gast_karte;

  /// Online-Gast mit Rolle, Gruppenwahl: Titel des Hinweiszettels
  ///
  /// In de, this message translates to:
  /// **'Helfen oder nicht?'**
  String get tipp_gast_wahl_titel;

  /// Online-Gast mit Rolle, Gruppenwahl
  ///
  /// In de, this message translates to:
  /// **'Nur du siehst, was du wählst. Helfen genug, stimmt der nächste Hinweis. Sonst führt er die anderen vielleicht in die Irre. Entscheide so, wie es zu deiner Figur passt.'**
  String get tipp_gast_wahl;

  /// Online-Gast mit Rolle, Anklage: Titel des Hinweiszettels
  ///
  /// In de, this message translates to:
  /// **'Sag, wen du verdächtigst'**
  String get tipp_gast_anklage_titel;

  /// Online-Gast mit Rolle, Anklage. Für alle Rollen gleich
  ///
  /// In de, this message translates to:
  /// **'Gleich fällt die Anklage. Sag laut, wer es deiner Meinung nach war. Hast du etwas zu verbergen, lenk ruhig von dir ab. Danach erfahrt ihr die ganze Wahrheit.'**
  String get tipp_gast_anklage;

  /// Überschrift der Seite mit Musik und Geräuschen zum Druckspiel
  ///
  /// In de, this message translates to:
  /// **'Klangpult'**
  String get pult_titel;

  /// Knopf auf der Druckmappe: öffnet die Seite mit Musik, Erzähler und Geräuschen
  ///
  /// In de, this message translates to:
  /// **'Klangpult öffnen'**
  String get pult_oeffnen;

  /// Satz über dem Knopf auf der Druckmappe
  ///
  /// In de, this message translates to:
  /// **'Musik, Geräusche und auf Wunsch eine Erzählerstimme zu eurem Abend auf Papier.'**
  String get pult_werbung;

  /// Anleitung oben auf dem Klangpult
  ///
  /// In de, this message translates to:
  /// **'Stellt das Gerät laut gedreht auf den Tisch und tippt an, wo ihr gerade seid. Die Musik folgt. Was der Erzähler vorlesen soll, liest auf Wunsch die App.'**
  String get pult_hinweis;

  /// Schritt des Abends auf Papier
  ///
  /// In de, this message translates to:
  /// **'Ankommen und Aufbau'**
  String get pult_ankommen;

  /// Schritt des Abends auf Papier
  ///
  /// In de, this message translates to:
  /// **'So läuft der Abend'**
  String get pult_ablauf;

  /// Schritt des Abends auf Papier
  ///
  /// In de, this message translates to:
  /// **'Vorgeschichte'**
  String get pult_vorgeschichte;

  /// Schritt des Abends auf Papier
  ///
  /// In de, this message translates to:
  /// **'Vorstellungsrunde'**
  String get pult_vorstellung;

  /// Schritt des Abends auf Papier: das Licht geht aus
  ///
  /// In de, this message translates to:
  /// **'Der Tat-Moment'**
  String get pult_tat;

  /// Hinweis unter dem Schritt Tat-Moment
  ///
  /// In de, this message translates to:
  /// **'Macht das Licht aus, bevor ihr das Hörspiel startet.'**
  String get pult_tat_hinweis;

  /// Schritt des Abends auf Papier
  ///
  /// In de, this message translates to:
  /// **'Auftrag und Lageplan'**
  String get pult_auftrag;

  /// Schritt des Abends auf Papier
  ///
  /// In de, this message translates to:
  /// **'Pause'**
  String get pult_pause;

  /// Schritt des Abends auf Papier
  ///
  /// In de, this message translates to:
  /// **'Tipp-Runde'**
  String get pult_tipp;

  /// Schritt des Abends auf Papier
  ///
  /// In de, this message translates to:
  /// **'Anklage'**
  String get pult_anklage;

  /// Schritt des Abends auf Papier
  ///
  /// In de, this message translates to:
  /// **'Auflösung'**
  String get pult_aufloesung;

  /// Schritt des Abends auf Papier: ruhige Musik nach der Auflösung
  ///
  /// In de, this message translates to:
  /// **'Ausklang'**
  String get pult_ausklang;

  /// Knopf: Erzähler liest den Anfang des Schritts
  ///
  /// In de, this message translates to:
  /// **'Beginn vorlesen'**
  String get pult_lesen_beginn;

  /// Knopf: Erzähler liest das Ende des Schritts
  ///
  /// In de, this message translates to:
  /// **'Schluss vorlesen'**
  String get pult_lesen_schluss;

  /// Knopf: spielt den Tat-Moment mit Stimmen und Geräuschen
  ///
  /// In de, this message translates to:
  /// **'Hörspiel starten'**
  String get pult_lesen_hoerspiel;

  /// Knopf: Erzähler erklärt den Lageplan
  ///
  /// In de, this message translates to:
  /// **'Lageplan erklären'**
  String get pult_lesen_lageplan;

  /// Knopf: Erzähler lässt alle ihre Marker setzen
  ///
  /// In de, this message translates to:
  /// **'Marker setzen lassen'**
  String get pult_lesen_marker;

  /// Knopf: Erzähler erklärt die Zeugenstreifen
  ///
  /// In de, this message translates to:
  /// **'Zeugenstreifen erklären'**
  String get pult_lesen_streifen;

  /// Überschrift über den Geräuschknöpfen
  ///
  /// In de, this message translates to:
  /// **'Geräusche'**
  String get pult_geraeusche;

  /// Geräuschknopf
  ///
  /// In de, this message translates to:
  /// **'Donner'**
  String get pult_g_donner;

  /// Geräuschknopf
  ///
  /// In de, this message translates to:
  /// **'Klopfen'**
  String get pult_g_klopfen;

  /// Geräuschknopf
  ///
  /// In de, this message translates to:
  /// **'Tür knarrt'**
  String get pult_g_tuer;

  /// Geräuschknopf
  ///
  /// In de, this message translates to:
  /// **'Schritte oben'**
  String get pult_g_schritte;

  /// Geräuschknopf
  ///
  /// In de, this message translates to:
  /// **'Kette'**
  String get pult_g_kette;

  /// Geräuschknopf
  ///
  /// In de, this message translates to:
  /// **'Käuzchen'**
  String get pult_g_kauz;

  /// Geräuschknopf
  ///
  /// In de, this message translates to:
  /// **'Knall'**
  String get pult_g_knall;

  /// Geräuschknopf
  ///
  /// In de, this message translates to:
  /// **'Scheppern'**
  String get pult_g_scheppern;

  /// Geräuschknopf
  ///
  /// In de, this message translates to:
  /// **'Turmuhr'**
  String get pult_g_uhr;

  /// Geräuschknopf
  ///
  /// In de, this message translates to:
  /// **'Telefon'**
  String get pult_g_telefon;

  /// Geräuschknopf
  ///
  /// In de, this message translates to:
  /// **'Streichholz'**
  String get pult_g_streichholz;

  /// Geräuschknopf: kurzer musikalischer Einsatz bei einem Fund
  ///
  /// In de, this message translates to:
  /// **'Beweis!'**
  String get pult_g_fund;

  /// Schritt des Abends auf Papier: Runde 1 bis 3
  ///
  /// In de, this message translates to:
  /// **'Runde {nr}'**
  String pult_runde(String nr);

  /// Seite einer Akte: Knopf, der den Zettel mit der gesprochenen Einladung aufklappt
  ///
  /// In de, this message translates to:
  /// **'Gäste einladen'**
  String get einladung_titel;

  /// Erklärung unter „Gäste einladen“
  ///
  /// In de, this message translates to:
  /// **'Eine Hörnachricht für deine Gäste, eine halbe Minute lang. Wann und wo ihr euch trefft, schreibst du dazu.'**
  String get einladung_text;

  /// Knopf: die gesprochene Einladung in der App anhören
  ///
  /// In de, this message translates to:
  /// **'Einladung anhören'**
  String get einladung_hoeren;

  /// Knopf: die gesprochene Einladung als Datei teilen
  ///
  /// In de, this message translates to:
  /// **'Einladung verschicken'**
  String get einladung_senden;

  /// Name der Datei auf den Knöpfen „Herunterladen: …“ und „Teilen: …“
  ///
  /// In de, this message translates to:
  /// **'Einladung'**
  String get einladung_name;

  /// Dateiname der gesprochenen Einladung, ohne Endung
  ///
  /// In de, this message translates to:
  /// **'Einladung {titel}'**
  String einladung_datei(String titel);

  /// Knopf beim Einrichten eines Abends: der Erzähler spricht zwei Sätze, damit die Lautstärke passt
  ///
  /// In de, this message translates to:
  /// **'Stimme probieren'**
  String get tonprobe_hoeren;

  /// Schalter unter der Rundenuhr: Der Erzähler sagt die letzten fünf Minuten, die letzte Minute und das Ende an
  ///
  /// In de, this message translates to:
  /// **'Restzeit ansagen'**
  String get pult_zeitansage;

  /// Schalter: schlichte, gut lesbare Schrift statt Schreibmaschine und Handschrift.
  ///
  /// In de, this message translates to:
  /// **'Klare Schrift'**
  String get klare_schrift;

  /// No description provided for @klare_schrift_an.
  ///
  /// In de, this message translates to:
  /// **'Klare Schrift ist an'**
  String get klare_schrift_an;

  /// No description provided for @klare_schrift_aus.
  ///
  /// In de, this message translates to:
  /// **'Klare Schrift ist aus'**
  String get klare_schrift_aus;

  /// Nur in Sprachen mit einem Wort für beide, etwa „Inspector (he)“.
  ///
  /// In de, this message translates to:
  /// **'{titel} (er)'**
  String ermittler_er(String titel);

  /// Gegenstück zu ermittler_er.
  ///
  /// In de, this message translates to:
  /// **'{titel} (sie)'**
  String ermittler_sie(String titel);

  /// Anleitung auf dem Deckel der Druckmappe einer Akte mit freiem Fall. „Alles in einer Datei“ ist der Knopf darunter.
  ///
  /// In de, this message translates to:
  /// **'So geht’s:\n1. Personen und Ermittler einstellen.\n2. „Alles in einer Datei“ antippen.\n3. Einseitig ausdrucken, ohne mitzulesen.\nDas Spielleitungsheft führt durch den Abend.'**
  String get druckspiel_hinweis;

  /// Unter der Personenzahl. detektiv: wie die Akte die Person nennt, die ermittelt, etwa Kommissar.
  ///
  /// In de, this message translates to:
  /// **'{rollen} Rollen, {detektiv} und Spielleitung'**
  String druckspiel_personen(String rollen, String detektiv);

  /// Überschrift über Fall-Code und „Neuen Fall ziehen“.
  ///
  /// In de, this message translates to:
  /// **'Der Fall'**
  String get druckspiel_fall;

  /// No description provided for @druckspiel_fall_hinweis.
  ///
  /// In de, this message translates to:
  /// **'Fall-Code {code}. Er bestimmt, wer es war, und bleibt gemerkt. So passt ein nachgedrucktes Heft zu den anderen.'**
  String druckspiel_fall_hinweis(String code);

  /// Knopf: andere Lösung für den nächsten Abend, alle Hefte müssen dann neu gedruckt werden.
  ///
  /// In de, this message translates to:
  /// **'Neuen Fall ziehen'**
  String get druckspiel_fall_neu;

  /// Wie abend_druck_mappe_hinweis, für Akten ohne Kammerspiel
  ///
  /// In de, this message translates to:
  /// **'Diesen Abend spielt ihr ganz auf Papier, die App begleitet ihn nicht. Personen und Detektiv stellst du in der Druckmappe ein, dort entstehen die PDFs.'**
  String get abend_druck_papier_hinweis;

  /// Hinweis über dem Spielleitungsheft eines Abends am Bildschirm, in Akten ohne Befragungen.
  ///
  /// In de, this message translates to:
  /// **'Für die Person, die vorliest: alle Texte zum Vorlesen und der Ablauf am Tisch. Die Lösung steht nicht darin.'**
  String get druck_spielleitungsheft_hinweis;

  /// No description provided for @teilen_rechner_titel.
  ///
  /// In de, this message translates to:
  /// **'Euer Abschlussbericht'**
  String get teilen_rechner_titel;

  /// No description provided for @teilen_rechner_bild.
  ///
  /// In de, this message translates to:
  /// **'Das Bild liegt im Ordner „{ordner}“.'**
  String teilen_rechner_bild(String ordner);

  /// No description provided for @teilen_rechner_text.
  ///
  /// In de, this message translates to:
  /// **'Der Text dazu ist kopiert. Füge ihn einfach in eure Gruppe ein.'**
  String get teilen_rechner_text;

  /// No description provided for @teilen_rechner_oeffnen.
  ///
  /// In de, this message translates to:
  /// **'Bild öffnen'**
  String get teilen_rechner_oeffnen;

  /// No description provided for @teilen_bild_speichern.
  ///
  /// In de, this message translates to:
  /// **'Bild speichern'**
  String get teilen_bild_speichern;

  /// No description provided for @kopieren_selbst_titel.
  ///
  /// In de, this message translates to:
  /// **'Zum Kopieren'**
  String get kopieren_selbst_titel;

  /// No description provided for @kopieren_selbst.
  ///
  /// In de, this message translates to:
  /// **'Das Kopieren hat hier nicht geklappt. Markiere den Text und kopiere ihn selbst.'**
  String get kopieren_selbst;

  /// No description provided for @fehler_blatt.
  ///
  /// In de, this message translates to:
  /// **'Hier ist etwas schiefgegangen. Geh zurück oder starte das Spiel neu. Ein laufender Abend bleibt gespeichert.'**
  String get fehler_blatt;

  /// No description provided for @protokoll_text.
  ///
  /// In de, this message translates to:
  /// **'Klappt etwas nicht? Das Fehlerprotokoll hilft bei der Suche. Es bleibt auf diesem Rechner, bis du es jemandem schickst.'**
  String get protokoll_text;

  /// No description provided for @protokoll_zeigen.
  ///
  /// In de, this message translates to:
  /// **'Protokoll zeigen'**
  String get protokoll_zeigen;

  /// No description provided for @kombinieren_titel.
  ///
  /// In de, this message translates to:
  /// **'Wer zieht die Schlüsse?'**
  String get kombinieren_titel;

  /// No description provided for @kombinieren_hilfe.
  ///
  /// In de, this message translates to:
  /// **'Das Resümee hilft'**
  String get kombinieren_hilfe;

  /// No description provided for @kombinieren_hilfe_hinweis.
  ///
  /// In de, this message translates to:
  /// **'Nach jeder Runde steht im Resümee, wer noch verdächtig ist.'**
  String get kombinieren_hilfe_hinweis;

  /// Einrichtung: zweite Wahl unter „Wer zieht die Schlüsse?“
  ///
  /// In de, this message translates to:
  /// **'{solo, select, ja{Ich kombiniere selbst} other{Wir kombinieren selbst}}'**
  String kombinieren_selbst(String solo);

  /// Unter der Wahl, wenn „kombinieren selbst“ angekreuzt ist
  ///
  /// In de, this message translates to:
  /// **'{solo, select, ja{Für Leute, die gern knobeln. Das Resümee nennt keine Verdächtigen, und den Ermittlungsbogen füllst du selbst aus.} other{Für Leute, die gern knobeln. Das Resümee nennt keine Verdächtigen, und den Ermittlungsbogen füllt ihr selbst aus.}}'**
  String kombinieren_selbst_hinweis(String solo);

  /// Resümee, wenn der Tisch selbst kombiniert, an der Stelle der Restverdächtigen
  ///
  /// In de, this message translates to:
  /// **'{solo, select, ja{Wer noch verdächtig ist, sagt dir diesmal niemand. Lies im Notizbuch nach und füll den Ermittlungsbogen aus.} other{Wer noch verdächtig ist, sagt euch diesmal niemand. Lest im Notizbuch nach und füllt den Ermittlungsbogen aus.}}'**
  String resuemee_selbst(String solo);

  /// Ermittlungsbogen, Kreuze setzt die App
  ///
  /// In de, this message translates to:
  /// **'{solo, select, ja{Die Kreuze kommen aus deinen Funden. Tippe auf einen Namen, um ihn durchzustreichen.} other{Die Kreuze kommen aus euren Funden. Tippt auf einen Namen, um ihn durchzustreichen.}}'**
  String bogen_hinweis(String solo);

  /// Ermittlungsbogen, Kreuze setzt der Tisch
  ///
  /// In de, this message translates to:
  /// **'{solo, select, ja{Passt ein Fund zu einer Person, kreuzt du hier das Kästchen an. Tippe auf einen Namen, um ihn durchzustreichen.} other{Passt ein Fund zu einer Person, kreuzt ihr hier das Kästchen an. Tippt auf einen Namen, um ihn durchzustreichen.}}'**
  String bogen_hinweis_selbst(String solo);

  /// Bildschirmleser: ein Kästchen des Bogens, etwa „Idris, Alibi“
  ///
  /// In de, this message translates to:
  /// **'{name}, {art}'**
  String bogen_feld(String name, String art);

  /// Bildschirmleser: Kopf einer Spalte
  ///
  /// In de, this message translates to:
  /// **'{name} durchstreichen'**
  String bogen_streichen(String name);

  /// Bildschirmleser: Kopf einer durchgestrichenen Spalte
  ///
  /// In de, this message translates to:
  /// **'{name}, durchgestrichen'**
  String bogen_gestrichen(String name);

  /// Seite und Zettel einer Akte: Überschrift der Ideen für Gastgebende
  ///
  /// In de, this message translates to:
  /// **'Ideen für euren Abend'**
  String get gastgeber_titel;

  /// Zettel auf der Seite der Akte
  ///
  /// In de, this message translates to:
  /// **'Essen, Deko, Kleidung und Musik passend zu dieser Akte, dazu ein Zeitplan zum Abhaken.'**
  String get gastgeber_zettel;

  /// Knopf auf dem Zettel
  ///
  /// In de, this message translates to:
  /// **'Ideen ansehen'**
  String get gastgeber_ansehen;

  /// Abschnitt der Ideen
  ///
  /// In de, this message translates to:
  /// **'Essen und Trinken'**
  String get gastgeber_essen;

  /// Abschnitt der Ideen
  ///
  /// In de, this message translates to:
  /// **'Deko'**
  String get gastgeber_deko;

  /// Abschnitt der Ideen
  ///
  /// In de, this message translates to:
  /// **'Kleidung'**
  String get gastgeber_kleidung;

  /// Abschnitt der Ideen
  ///
  /// In de, this message translates to:
  /// **'Licht und Klang'**
  String get gastgeber_klang;

  /// Abschnitt der Ideen: die einfachste Fassung
  ///
  /// In de, this message translates to:
  /// **'Wenn es schnell gehen soll'**
  String get gastgeber_einfach;

  /// Abschnitt mit den Schritten vor dem Abend
  ///
  /// In de, this message translates to:
  /// **'Zeitplan'**
  String get gastgeber_plan;

  /// Hinweis über dem Zeitplan
  ///
  /// In de, this message translates to:
  /// **'Tippt an, was erledigt ist. Dieses Gerät merkt es sich.'**
  String get gastgeber_plan_hinweis;

  /// Zeitplan
  ///
  /// In de, this message translates to:
  /// **'Zwei Wochen vorher'**
  String get gastgeber_plan_wochen;

  /// Zeitplan
  ///
  /// In de, this message translates to:
  /// **'Am Tag davor'**
  String get gastgeber_plan_tag;

  /// Zeitplan
  ///
  /// In de, this message translates to:
  /// **'Eine Stunde vorher'**
  String get gastgeber_plan_stunde;

  /// Zeitplan
  ///
  /// In de, this message translates to:
  /// **'Wenn alle da sind'**
  String get gastgeber_plan_start;

  /// Zeitplan: Schritt
  ///
  /// In de, this message translates to:
  /// **'Gäste einladen und sagen, wann der Abend beginnt.'**
  String get gastgeber_schritt_einladen;

  /// Zeitplan: Schritt
  ///
  /// In de, this message translates to:
  /// **'Steckbriefe verschicken, damit alle Zeit für ihr Kostüm haben.'**
  String get gastgeber_schritt_steckbriefe;

  /// Zeitplan: Schritt
  ///
  /// In de, this message translates to:
  /// **'Nach Allergien und Essenswünschen fragen.'**
  String get gastgeber_schritt_fragen;

  /// Zeitplan: Schritt
  ///
  /// In de, this message translates to:
  /// **'Einkaufen und kochen, was über Nacht stehen darf.'**
  String get gastgeber_schritt_einkaufen;

  /// Zeitplan: Schritt
  ///
  /// In de, this message translates to:
  /// **'Handys und Tablets laden. Wer auf Papier spielt, druckt jetzt die Mappe aus.'**
  String get gastgeber_schritt_geraete;

  /// Zeitplan: Schritt
  ///
  /// In de, this message translates to:
  /// **'Stühle so stellen, dass sich alle sehen.'**
  String get gastgeber_schritt_tisch;

  /// Zeitplan: Schritt
  ///
  /// In de, this message translates to:
  /// **'Licht dimmen, aber zum Lesen hell genug lassen.'**
  String get gastgeber_schritt_licht;

  /// Zeitplan: Schritt
  ///
  /// In de, this message translates to:
  /// **'Ladekabel, Stifte und Papier auf den Tisch legen.'**
  String get gastgeber_schritt_strom;

  /// Zeitplan: Schritt
  ///
  /// In de, this message translates to:
  /// **'Erst essen, dann ermitteln. Mit vollen Händen liest niemand seine Rolle.'**
  String get gastgeber_schritt_essen;

  /// Zeitplan: Schritt
  ///
  /// In de, this message translates to:
  /// **'Sagt gleich am Anfang, dass jeder um eine Pause bitten darf.'**
  String get gastgeber_schritt_pause;

  /// Knopf: Ideen und Zeitplan als PDF
  ///
  /// In de, this message translates to:
  /// **'Alles als Blatt zum Ausdrucken'**
  String get gastgeber_drucken;

  /// Seite einer Akte: Überschrift und Dateiname der Einladungskarte
  ///
  /// In de, this message translates to:
  /// **'Einladungskarte'**
  String get gastkarte_titel;

  /// Einladungskarte: Erklärung über den Feldern
  ///
  /// In de, this message translates to:
  /// **'Trag ein, wann und wo ihr euch trefft. Die Karte füllt sich gleich mit und verrät nichts über den Fall.'**
  String get gastkarte_hinweis;

  /// Einladungskarte: Feld und Zeile für Tag und Uhrzeit
  ///
  /// In de, this message translates to:
  /// **'Wann'**
  String get gastkarte_wann;

  /// Einladungskarte: Beispiel im leeren Feld „Wann“
  ///
  /// In de, this message translates to:
  /// **'Samstag, 19 Uhr'**
  String get gastkarte_wann_beispiel;

  /// Einladungskarte: Feld und Zeile für den Ort
  ///
  /// In de, this message translates to:
  /// **'Wo'**
  String get gastkarte_wo;

  /// Einladungskarte: Beispiel im leeren Feld „Wo“
  ///
  /// In de, this message translates to:
  /// **'Bei mir im Wohnzimmer'**
  String get gastkarte_wo_beispiel;

  /// Einladungskarte: Feld und Zeile für die Kleidung
  ///
  /// In de, this message translates to:
  /// **'Kleidung'**
  String get gastkarte_kleidung;

  /// Einladungskarte: Beispiel im leeren Feld „Kleidung“
  ///
  /// In de, this message translates to:
  /// **'Komm, wie du magst'**
  String get gastkarte_kleidung_beispiel;

  /// Einladungskarte: freies Feld für einen eigenen Satz
  ///
  /// In de, this message translates to:
  /// **'Noch etwas'**
  String get gastkarte_dazu;

  /// Einladungskarte: Beispiel im leeren Feld „Noch etwas“
  ///
  /// In de, this message translates to:
  /// **'Bring Hunger mit!'**
  String get gastkarte_dazu_beispiel;

  /// Einladungskarte: Fußzeile und Schluss der Nachricht, erklärt den Gästen den Abend
  ///
  /// In de, this message translates to:
  /// **'Ein Krimi-Abend mit Mordakte: Wir lösen zusammen einen Fall. Jeder spielt eine Rolle, Vorwissen brauchst du nicht.'**
  String get gastkarte_worum;

  /// Einladungskarte: Knopf, der die Karte als Bild erzeugt
  ///
  /// In de, this message translates to:
  /// **'Karte als Bild'**
  String get gastkarte_bild;

  /// Einladungskarte: Knopf, der die Einladung als Text über das Teilen des Systems verschickt
  ///
  /// In de, this message translates to:
  /// **'Als Nachricht teilen'**
  String get gastkarte_nachricht;

  /// Einladungskarte am Rechner: Knopf, der die Einladung in die Zwischenablage legt
  ///
  /// In de, this message translates to:
  /// **'Als Text kopieren'**
  String get gastkarte_kopieren;

  /// Meldung nach „Als Text kopieren“
  ///
  /// In de, this message translates to:
  /// **'Die Einladung liegt in der Zwischenablage.'**
  String get gastkarte_kopiert;

  /// Bildschirmleser: Name der Vorschau, danach folgt der Text der Karte
  ///
  /// In de, this message translates to:
  /// **'Vorschau der Einladungskarte'**
  String get gastkarte_vorschau;

  /// Knopf auf der Akte-Seite und im Zeitplan, führt zur Einladungskarte
  ///
  /// In de, this message translates to:
  /// **'Einladung schreiben'**
  String get gastkarte_schreiben;

  /// Betreff der geteilten Einladung
  ///
  /// In de, this message translates to:
  /// **'Einladung: {titel}'**
  String gastkarte_betreff(String titel);

  /// Überschrift: ein kurzer Fall für jeden Tag
  ///
  /// In de, this message translates to:
  /// **'Fall des Tages'**
  String get tagesfall_titel;

  /// Zettel auf dem Schreibtisch: was der Fall des Tages ist
  ///
  /// In de, this message translates to:
  /// **'Zwei Minuten, drei Aussagen, eine Lüge.'**
  String get tagesfall_zettel;

  /// Knopf auf dem Schreibtisch, führt zum heutigen Fall
  ///
  /// In de, this message translates to:
  /// **'Fall lösen'**
  String get tagesfall_loesen;

  /// Knopf auf dem Schreibtisch, wenn der heutige Fall schon gespielt ist
  ///
  /// In de, this message translates to:
  /// **'Noch einmal ansehen'**
  String get tagesfall_ansehen;

  /// Fall des Tages: Erklärung unter der Frage
  ///
  /// In de, this message translates to:
  /// **'Lies genau und tippe auf eine Person. Du hast zwei Versuche.'**
  String get tagesfall_anleitung;

  /// Fall des Tages: ausgegrauter Knopf, solange niemand gewählt ist
  ///
  /// In de, this message translates to:
  /// **'Wähle eine Person'**
  String get tagesfall_waehlen;

  /// Stempel auf der Person, die man zu Unrecht beschuldigt hat
  ///
  /// In de, this message translates to:
  /// **'Ehrlich'**
  String get tagesfall_ehrlich;

  /// Stempel auf der gesuchten Person nach der Auflösung
  ///
  /// In de, this message translates to:
  /// **'Überführt'**
  String get tagesfall_ueberfuehrt;

  /// Ergebnis: im ersten Versuch gelöst
  ///
  /// In de, this message translates to:
  /// **'Sofort durchschaut!'**
  String get tagesfall_sofort;

  /// Ergebnis: im zweiten Versuch gelöst
  ///
  /// In de, this message translates to:
  /// **'Mit Hinweis gelöst.'**
  String get tagesfall_mit_hinweis;

  /// Ergebnis: zwei Mal falsch
  ///
  /// In de, this message translates to:
  /// **'Diesmal entwischt.'**
  String get tagesfall_entwischt;

  /// Fall des Tages: nach der Auflösung
  ///
  /// In de, this message translates to:
  /// **'Um Mitternacht kommt der nächste Fall.'**
  String get tagesfall_morgen;

  /// Überschrift über den Fällen der letzten Tage
  ///
  /// In de, this message translates to:
  /// **'Die letzten Tage'**
  String get tagesfall_rueckblick;

  /// Fall eines früheren Tages, der noch nicht gespielt ist
  ///
  /// In de, this message translates to:
  /// **'noch offen'**
  String get tagesfall_offen;

  /// Knopf: den Fall ohne Lösung als Nachricht teilen
  ///
  /// In de, this message translates to:
  /// **'Fall weitergeben'**
  String get tagesfall_teilen;

  /// Knopf am Rechner: den Fall ohne Lösung in die Zwischenablage legen
  ///
  /// In de, this message translates to:
  /// **'Fall als Text kopieren'**
  String get tagesfall_kopieren;

  /// Meldung nach dem Kopieren
  ///
  /// In de, this message translates to:
  /// **'Der Fall liegt in der Zwischenablage, ohne die Lösung.'**
  String get tagesfall_kopiert;

  /// Schluss der geteilten Nachricht
  ///
  /// In de, this message translates to:
  /// **'Ich habe es sofort durchschaut. Und du?'**
  String get tagesfall_teilen_sofort;

  /// Schluss der geteilten Nachricht
  ///
  /// In de, this message translates to:
  /// **'Ich habe einen Hinweis gebraucht. Und du?'**
  String get tagesfall_teilen_hinweis;

  /// Schluss der geteilten Nachricht
  ///
  /// In de, this message translates to:
  /// **'Mir ist die Person entwischt. Kommst du drauf?'**
  String get tagesfall_teilen_entwischt;

  /// Fall des Tages: Fehler beim Laden
  ///
  /// In de, this message translates to:
  /// **'Der Fall lässt sich gerade nicht öffnen.'**
  String get tagesfall_fehler;

  /// Aussage einer befragten Person in Anführungszeichen
  ///
  /// In de, this message translates to:
  /// **'„{text}“'**
  String tagesfall_zitat(String text);

  /// Fall des Tages: nach dem ersten falschen Verdacht, danach folgt der Hinweis
  ///
  /// In de, this message translates to:
  /// **'{name} sagt die Wahrheit.'**
  String tagesfall_irrtum(String name);

  /// Fall des Tages: Knopf mit dem Namen der gewählten Person
  ///
  /// In de, this message translates to:
  /// **'{name} beschuldigen'**
  String tagesfall_anklagen(String name);

  /// Fall des Tages: Serie gelöster Tage
  ///
  /// In de, this message translates to:
  /// **'{tage, plural, one{1 Tag} other{{tage} Tage}} in Folge gelöst'**
  String tagesfall_serie(int tage);

  /// Titelbild am PC: jede Taste, jeder Controllerknopf und jeder Klick geht weiter
  ///
  /// In de, this message translates to:
  /// **'Drück eine Taste'**
  String get titel_taste;

  /// Kampagnenliste, handschriftlich auf der Mappe einer schon gespielten Akte
  ///
  /// In de, this message translates to:
  /// **'{abende, plural, one{{punkte} von 9 Punkten} other{am besten {punkte} von 9}}'**
  String detektei_akte_stand(int abende, int punkte);

  /// No description provided for @solo_genug_gehoert.
  ///
  /// In de, this message translates to:
  /// **'Das Wichtigste ist gesagt. Jetzt entscheidest du auf der Karte.'**
  String get solo_genug_gehoert;

  /// No description provided for @solo_am_rande.
  ///
  /// In de, this message translates to:
  /// **'Am Rande gehört'**
  String get solo_am_rande;

  /// No description provided for @solo_am_rande_hinweis.
  ///
  /// In de, this message translates to:
  /// **'{anzahl, plural, one{Ein Gespräch, in dem niemand etwas zur Nacht sagt.} other{{anzahl} Gespräche, in denen niemand etwas zur Nacht sagt.}} Hör hinein, wenn du die Leute besser kennenlernen möchtest.'**
  String solo_am_rande_hinweis(int anzahl);

  /// No description provided for @solo_am_rande_wer.
  ///
  /// In de, this message translates to:
  /// **'{name} mit {partner}'**
  String solo_am_rande_wer(String name, String partner);

  /// No description provided for @karte_hinweis_auf.
  ///
  /// In de, this message translates to:
  /// **'Anleitung einblenden'**
  String get karte_hinweis_auf;

  /// No description provided for @karte_hinweis_zu.
  ///
  /// In de, this message translates to:
  /// **'Anleitung ausblenden'**
  String get karte_hinweis_zu;

  /// No description provided for @solo_notiert.
  ///
  /// In de, this message translates to:
  /// **'Fürs Notizbuch'**
  String get solo_notiert;

  /// Allein: Knopf unter einer Aussage und Schalter im Notizbuch, zweifelt sie an
  ///
  /// In de, this message translates to:
  /// **'Das glaube ich nicht'**
  String get solo_zweifeln;

  /// Allein: nimmt den Zweifel an einer Aussage zurück
  ///
  /// In de, this message translates to:
  /// **'Doch, das glaube ich'**
  String get solo_glauben;

  /// Allein: Stempel über der Person, der man nicht glaubt
  ///
  /// In de, this message translates to:
  /// **'Geflunkert?'**
  String get solo_zweifel_stempel;

  /// Auflösung: Überschrift über den Flunkereien des Abends
  ///
  /// In de, this message translates to:
  /// **'Wer hat geflunkert?'**
  String get flunkern_titel;

  /// Auflösung: wie viele Flunkereien der Detektiv angezweifelt hat
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =0{Du hast keine der {alle} Flunkereien angezweifelt.} other{Du hast {n} von {alle} Flunkereien durchschaut.}}'**
  String flunkern_zahl(int n, int alle);

  /// Auflösung: Warum bei manchen nicht steht, was wirklich war
  ///
  /// In de, this message translates to:
  /// **'Wer damit durchkam, behält sein Geheimnis. Beim nächsten Mal sagst du: Das glaube ich nicht.'**
  String get flunkern_geheimnis;

  /// Auflösung, nach dem Namen („Clara: durchschaut“)
  ///
  /// In de, this message translates to:
  /// **'durchschaut'**
  String get flunkern_durchschaut;

  /// Auflösung, nach dem Namen („Clara: kam damit durch“)
  ///
  /// In de, this message translates to:
  /// **'kam damit durch'**
  String get flunkern_davongekommen;

  /// Auflösung, nach dem Namen: Die Aussage wurde zu Unrecht angezweifelt
  ///
  /// In de, this message translates to:
  /// **'Das hat gestimmt'**
  String get flunkern_gestimmt;

  /// No description provided for @start_spielen.
  ///
  /// In de, this message translates to:
  /// **'Spielen'**
  String get start_spielen;

  /// No description provided for @start_ansehen.
  ///
  /// In de, this message translates to:
  /// **'Akte ansehen'**
  String get start_ansehen;

  /// No description provided for @start_akte_nummer.
  ///
  /// In de, this message translates to:
  /// **'Akte {n}'**
  String start_akte_nummer(String n);

  /// No description provided for @start_eigener_abend.
  ///
  /// In de, this message translates to:
  /// **'Eigenen Abend planen'**
  String get start_eigener_abend;

  /// Nahaufnahme: Werkzeug, mit dem man Dinge wegschiebt und aufhebt
  ///
  /// In de, this message translates to:
  /// **'Hand'**
  String get handgriff_hand;

  /// Nahaufnahme: Werkzeug
  ///
  /// In de, this message translates to:
  /// **'Lupe'**
  String get handgriff_lupe;

  /// Nahaufnahme: Werkzeug, eine Taschenlampe
  ///
  /// In de, this message translates to:
  /// **'Lampe'**
  String get handgriff_lampe;

  /// Nahaufnahme: Werkzeug, eine Lampe mit unsichtbarem Licht
  ///
  /// In de, this message translates to:
  /// **'UV-Licht'**
  String get handgriff_uv;

  /// Nahaufnahme: Werkzeug, mit dem man Staub, Sand oder Schnee wegwischt
  ///
  /// In de, this message translates to:
  /// **'Pinsel'**
  String get handgriff_pinsel;

  /// Handgriff: Knopf für eine kleine Hilfe
  ///
  /// In de, this message translates to:
  /// **'Tipp'**
  String get handgriff_tipp;

  /// Handgriff: nach vielen Tipps die Aufgabe abgeben
  ///
  /// In de, this message translates to:
  /// **'Soll jemand anders ran?'**
  String get handgriff_abgeben_titel;

  /// Handgriff: nach vielen Tipps die Aufgabe abgeben
  ///
  /// In de, this message translates to:
  /// **'Niemand muss alles selbst können. Jemand mit ruhiger Hand erledigt das, und die Geschichte geht weiter.'**
  String get handgriff_abgeben_text;

  /// Handgriff: nach drei misslungenen Versuchen beim Schleichen
  ///
  /// In de, this message translates to:
  /// **'Niemand muss alles selbst können. Jemand mit leiseren Schuhen geht für dich, und du erfährst jedes Wort.'**
  String get handgriff_abgeben_leise;

  /// Handgriff: nach vielen Tipps die Aufgabe abgeben
  ///
  /// In de, this message translates to:
  /// **'Ja, bitte'**
  String get handgriff_abgeben_ja;

  /// Handgriff: nach vielen Tipps die Aufgabe abgeben
  ///
  /// In de, this message translates to:
  /// **'Ich mache weiter'**
  String get handgriff_abgeben_nein;

  /// Handgriff: Szene verlassen, ohne sie zu lösen
  ///
  /// In de, this message translates to:
  /// **'Zurück'**
  String get handgriff_zurueck;

  /// Handgriff: gefundene Spur einpacken
  ///
  /// In de, this message translates to:
  /// **'Sichern'**
  String get handgriff_sichern;

  /// Handgriff: Szene ist geschafft
  ///
  /// In de, this message translates to:
  /// **'Weiter'**
  String get handgriff_weiter;

  /// Nahaufnahme: Das Wichtige ist gefunden, man darf aufhören oder weitersuchen
  ///
  /// In de, this message translates to:
  /// **'Fertig'**
  String get handgriff_genug;

  /// Nahaufnahme: Überschrift, wenn alle Spuren gefunden sind
  ///
  /// In de, this message translates to:
  /// **'Alles gesichert'**
  String get handgriff_alles;

  /// Handgriff: Überschrift am Ende
  ///
  /// In de, this message translates to:
  /// **'Geschafft'**
  String get handgriff_geschafft;

  /// Tipp der Nahaufnahme: Die Spur liegt offen da
  ///
  /// In de, this message translates to:
  /// **'Sieh hier genauer hin.'**
  String get handgriff_tipp_offen;

  /// Tipp der Nahaufnahme: Etwas verdeckt die Spur
  ///
  /// In de, this message translates to:
  /// **'Hier liegt etwas darunter.'**
  String get handgriff_tipp_unter;

  /// Tipp der Nahaufnahme
  ///
  /// In de, this message translates to:
  /// **'Das ist winzig. Nimm die Lupe.'**
  String get handgriff_tipp_lupe;

  /// Tipp der Nahaufnahme: Vertiefungen sieht man nur im seitlichen Licht
  ///
  /// In de, this message translates to:
  /// **'Halte die Lampe schräg daneben.'**
  String get handgriff_tipp_lampe;

  /// Tipp der Nahaufnahme
  ///
  /// In de, this message translates to:
  /// **'Mit bloßem Auge siehst du hier nichts. Nimm das UV-Licht.'**
  String get handgriff_tipp_uv;

  /// Tipp der Nahaufnahme
  ///
  /// In de, this message translates to:
  /// **'Wisch hier vorsichtig frei.'**
  String get handgriff_tipp_pinsel;

  /// Hilfe beim zerrissenen Brief, am Anfang
  ///
  /// In de, this message translates to:
  /// **'Zieh die Stücke zusammen. Antippen dreht sie.'**
  String get handgriff_brief_hilfe;

  /// Auftrag, sobald der Brief zusammengelegt ist und Stellen gesucht werden
  ///
  /// In de, this message translates to:
  /// **'Welche Stelle verrät etwas? Tippe sie an.'**
  String get handgriff_brief_lesen;

  /// Antwort auf eine falsche Stelle im Brief
  ///
  /// In de, this message translates to:
  /// **'Daran ist nichts Auffälliges.'**
  String get handgriff_brief_nichts;

  /// Tipp beim zerrissenen Brief: ein Stück wird angelegt
  ///
  /// In de, this message translates to:
  /// **'Dieses Stück gehört hierher.'**
  String get handgriff_tipp_lege;

  /// Tipp beim Lesen des Briefs
  ///
  /// In de, this message translates to:
  /// **'Lies diese Stelle noch einmal.'**
  String get handgriff_tipp_lies;

  /// Hilfe beim Fingerabdruck, am Anfang
  ///
  /// In de, this message translates to:
  /// **'Stäube mit dem Pinsel. Tippe einen klaren Abdruck an, um ihn abzuziehen.'**
  String get handgriff_abdruck_hilfe;

  /// Antippen eines unbrauchbaren Fingerabdrucks
  ///
  /// In de, this message translates to:
  /// **'Verwischt. Damit lässt sich nichts anfangen.'**
  String get handgriff_abdruck_verwischt;

  /// Auftrag beim Vergleich mit der Kartei
  ///
  /// In de, this message translates to:
  /// **'Wem gehört er? Beide Lupen zeigen dieselbe Stelle.'**
  String get handgriff_abdruck_vergleichen;

  /// Falsche Karte gewählt
  ///
  /// In de, this message translates to:
  /// **'Die Rillen laufen anders. Das ist ein anderer Finger.'**
  String get handgriff_abdruck_falsch;

  /// Zu früh gesagt, dass keine Karte passt
  ///
  /// In de, this message translates to:
  /// **'Sieh genauer hin. Eine Karte passt.'**
  String get handgriff_abdruck_doch;

  /// Knopf: diese Karteikarte passt zum Abdruck
  ///
  /// In de, this message translates to:
  /// **'Passt'**
  String get handgriff_abdruck_passt;

  /// Knopf: keine Karteikarte passt zum Abdruck
  ///
  /// In de, this message translates to:
  /// **'Keine passt'**
  String get handgriff_abdruck_keiner;

  /// Überschrift, wenn der Abdruck zu niemandem in der Kartei gehört
  ///
  /// In de, this message translates to:
  /// **'Nicht in der Kartei'**
  String get handgriff_abdruck_fremd;

  /// Beschriftung der Karte mit dem gefundenen Abdruck
  ///
  /// In de, this message translates to:
  /// **'Vom Tatort'**
  String get handgriff_abdruck_tatort;

  /// Knopf: vorige Karte
  ///
  /// In de, this message translates to:
  /// **'Vorige'**
  String get handgriff_vorige;

  /// Knopf: nächste Karte
  ///
  /// In de, this message translates to:
  /// **'Nächste'**
  String get handgriff_naechste;

  /// Tipp beim Fingerabdruck: hier ist einer
  ///
  /// In de, this message translates to:
  /// **'Stäube hier.'**
  String get handgriff_tipp_staub;

  /// Tipp beim Fingerabdruck: diesen abziehen
  ///
  /// In de, this message translates to:
  /// **'Dieser ist klar genug. Tippe ihn an.'**
  String get handgriff_tipp_abziehen;

  /// Tipp beim Vergleich: eine falsche Karte wird durchgestrichen
  ///
  /// In de, this message translates to:
  /// **'Diese Karte scheidet aus.'**
  String get handgriff_tipp_karte;

  /// Hilfe beim Tathergang, am Anfang
  ///
  /// In de, this message translates to:
  /// **'Zieh jede Figur an ihren Platz, Uhrzeit für Uhrzeit.'**
  String get handgriff_tat_hilfe;

  /// Knopf und Überschrift: was die Zeugen gesagt haben
  ///
  /// In de, this message translates to:
  /// **'Aussagen'**
  String get handgriff_tat_aussagen;

  /// Knopf: den Tathergang ablaufen lassen
  ///
  /// In de, this message translates to:
  /// **'Abspielen'**
  String get handgriff_tat_los;

  /// Einwand beim Abspielen, die Figur steht falsch
  ///
  /// In de, this message translates to:
  /// **'{zeit}: {name} war woanders.'**
  String handgriff_tat_woanders(String zeit, String name);

  /// Einwand beim Abspielen, die Figur ist nicht aufgestellt
  ///
  /// In de, this message translates to:
  /// **'{zeit}: {name} fehlt noch.'**
  String handgriff_tat_fehlt(String zeit, String name);

  /// Einwand beim Abspielen, die Figur gehört nicht in den Raum
  ///
  /// In de, this message translates to:
  /// **'{zeit}: {name} war gar nicht hier.'**
  String handgriff_tat_nichthier(String zeit, String name);

  /// Überschrift, wenn der Tathergang stimmt
  ///
  /// In de, this message translates to:
  /// **'So war es'**
  String get handgriff_tat_stimmt;

  /// Tipp beim Tathergang: eine Figur wird richtig hingestellt
  ///
  /// In de, this message translates to:
  /// **'{name} gehört um diese Zeit hierher.'**
  String handgriff_tipp_figur(String name);

  /// Tipp beim Tathergang: eine Figur wird weggenommen
  ///
  /// In de, this message translates to:
  /// **'{name} war um diese Zeit nicht hier.'**
  String handgriff_tipp_weg(String name);

  /// Handgriff: so viele Spuren sind gefunden
  ///
  /// In de, this message translates to:
  /// **'{n} von {m}'**
  String handgriff_stand(int n, int m);

  /// Fenster für heimliche Zettel und Zwischenrufe im Online-Abend.
  ///
  /// In de, this message translates to:
  /// **'Unter dem Tisch'**
  String get zettel_titel;

  /// Beschriftung des Knopfes, der die Zettel öffnet.
  ///
  /// In de, this message translates to:
  /// **'Zettel und Zwischenrufe'**
  String get zettel_knopf;

  /// Papierecke am Bildrand, wenn ungelesene Zettel da sind.
  ///
  /// In de, this message translates to:
  /// **'{zahl, plural, =1{Ein Zettel für dich} other{{zahl} Zettel für dich}}'**
  String zettel_fuer_dich(int zahl);

  /// Kurze Meldung für alle, wenn jemand jemandem heimlich etwas zusteckt.
  ///
  /// In de, this message translates to:
  /// **'Unter dem Tisch wandert ein Zettel.'**
  String get zettel_unterwegs;

  /// Papierecke in der Auflösung: Jetzt sehen alle jeden Zettel.
  ///
  /// In de, this message translates to:
  /// **'Alle Zettel liegen offen'**
  String get zettel_alle_offen;

  /// Titel des Fensters in der Auflösung.
  ///
  /// In de, this message translates to:
  /// **'Die Zettel des Abends'**
  String get zettel_alle_titel;

  /// In der Auflösung, wenn niemand einen Zettel geschrieben hat.
  ///
  /// In de, this message translates to:
  /// **'Heute Abend blieb alles über dem Tisch.'**
  String get zettel_alle_keine;

  /// Überschrift über den erhaltenen Zetteln.
  ///
  /// In de, this message translates to:
  /// **'Für dich'**
  String get zettel_post;

  /// Ansage für Vorleseprogramme auf einem zugefalteten Zettel.
  ///
  /// In de, this message translates to:
  /// **'Zettel auffalten'**
  String get zettel_auffalten;

  /// Überschrift über dem Schreiben eines Zettels.
  ///
  /// In de, this message translates to:
  /// **'Zettel zustecken'**
  String get zettel_schreiben;

  /// Regel unter der Überschrift.
  ///
  /// In de, this message translates to:
  /// **'Der Tisch sieht nur, dass ein Zettel unterwegs ist. Zettel dürfen lügen.'**
  String get zettel_hinweis;

  /// Wie viele Zettel dieser Platz noch schreiben darf.
  ///
  /// In de, this message translates to:
  /// **'{zahl, plural, =0{Kein Zettel mehr in dieser Runde} =1{Noch ein Zettel in dieser Runde} other{Noch {zahl} Zettel in dieser Runde}}'**
  String zettel_rest(int zahl);

  /// Auswahl des Empfängers.
  ///
  /// In de, this message translates to:
  /// **'An wen?'**
  String get zettel_an;

  /// Auswahl des Satzes.
  ///
  /// In de, this message translates to:
  /// **'Was steht darauf?'**
  String get zettel_was;

  /// Auswahl der Figur im Satz.
  ///
  /// In de, this message translates to:
  /// **'Wen meinst du?'**
  String get zettel_wer;

  /// Auswahl des Raums im Satz.
  ///
  /// In de, this message translates to:
  /// **'Welcher Ort?'**
  String get zettel_wo;

  /// Schalter: Der Empfänger erfährt, von wem der Zettel ist.
  ///
  /// In de, this message translates to:
  /// **'Mit deinem Namen unterschreiben'**
  String get zettel_unterschreiben;

  /// Knopf, der den Zettel abschickt.
  ///
  /// In de, this message translates to:
  /// **'Zustecken'**
  String get zettel_zustecken;

  /// Kurze Meldung nach dem Abschicken.
  ///
  /// In de, this message translates to:
  /// **'Zugesteckt.'**
  String get zettel_zugesteckt;

  /// Unter einem Zettel, dessen Absender geheim ist.
  ///
  /// In de, this message translates to:
  /// **'Ohne Unterschrift'**
  String get zettel_ohne_namen;

  /// Wann ein Zettel zugesteckt wurde.
  ///
  /// In de, this message translates to:
  /// **'Runde {runde}'**
  String zettel_runde(int runde);

  /// Absender und Empfänger in der Auflösung.
  ///
  /// In de, this message translates to:
  /// **'{von} an {an}'**
  String zettel_von_an(String von, String an);

  /// Unter den eigenen Zetteln.
  ///
  /// In de, this message translates to:
  /// **'{name} hat deinen Zettel gelesen'**
  String zettel_an_gelesen(String name);

  /// Unter den eigenen Zetteln.
  ///
  /// In de, this message translates to:
  /// **'{name} hat deinen Zettel noch nicht gelesen'**
  String zettel_an_ungelesen(String name);

  /// Satz auf einem Zettel.
  ///
  /// In de, this message translates to:
  /// **'Ich weiß, was du getan hast.'**
  String get zettel_satz_weissWas;

  /// Satz auf einem Zettel.
  ///
  /// In de, this message translates to:
  /// **'Du lügst.'**
  String get zettel_satz_luegst;

  /// Satz auf einem Zettel.
  ///
  /// In de, this message translates to:
  /// **'Ich sage nichts. Noch nicht.'**
  String get zettel_satz_schweige;

  /// Satz auf einem Zettel.
  ///
  /// In de, this message translates to:
  /// **'Ich habe einen Vorschlag für dich.'**
  String get zettel_satz_angebot;

  /// Satz auf einem Zettel.
  ///
  /// In de, this message translates to:
  /// **'Hilf mir, dann helfe ich dir.'**
  String get zettel_satz_hilfe;

  /// Satz auf einem Zettel.
  ///
  /// In de, this message translates to:
  /// **'Lass uns zusammenhalten.'**
  String get zettel_satz_zusammen;

  /// Satz auf einem Zettel.
  ///
  /// In de, this message translates to:
  /// **'Du wirst beobachtet.'**
  String get zettel_satz_beobachtet;

  /// Satz auf einem Zettel.
  ///
  /// In de, this message translates to:
  /// **'Lenk die anderen ab.'**
  String get zettel_satz_ablenken;

  /// Satz auf einem Zettel.
  ///
  /// In de, this message translates to:
  /// **'Es tut mir leid.'**
  String get zettel_satz_verzeih;

  /// Satz auf einem Zettel.
  ///
  /// In de, this message translates to:
  /// **'Danke. Das vergesse ich dir nicht.'**
  String get zettel_satz_danke;

  /// Satz auf einem Zettel.
  ///
  /// In de, this message translates to:
  /// **'Ja.'**
  String get zettel_satz_ja;

  /// Satz auf einem Zettel.
  ///
  /// In de, this message translates to:
  /// **'Nein.'**
  String get zettel_satz_nein;

  /// Satz auf einem Zettel.
  ///
  /// In de, this message translates to:
  /// **'Trau {figur} nicht.'**
  String zettel_satz_traueNicht(String figur);

  /// Satz auf einem Zettel.
  ///
  /// In de, this message translates to:
  /// **'{figur} lügt.'**
  String zettel_satz_luegt(String figur);

  /// Satz auf einem Zettel.
  ///
  /// In de, this message translates to:
  /// **'Ich habe {figur} gesehen.'**
  String zettel_satz_gesehen(String figur);

  /// Satz auf einem Zettel.
  ///
  /// In de, this message translates to:
  /// **'Frag {figur} noch einmal.'**
  String zettel_satz_fragNoch(String figur);

  /// Satz auf einem Zettel.
  ///
  /// In de, this message translates to:
  /// **'Treffpunkt: {ort}.'**
  String zettel_satz_treffen(String ort);

  /// Satz auf einem Zettel.
  ///
  /// In de, this message translates to:
  /// **'Schau noch einmal nach. Ort: {ort}.'**
  String zettel_satz_schauNach(String ort);

  /// Satz auf einem Zettel.
  ///
  /// In de, this message translates to:
  /// **'{figur} war dort. Ort: {ort}.'**
  String zettel_satz_warDort(String figur, String ort);

  /// Überschrift über den Zwischenrufen.
  ///
  /// In de, this message translates to:
  /// **'Dazwischenrufen'**
  String get ruf_titel;

  /// Zwischenruf.
  ///
  /// In de, this message translates to:
  /// **'Oho!'**
  String get ruf_oh;

  /// Zwischenruf.
  ///
  /// In de, this message translates to:
  /// **'Verdächtig!'**
  String get ruf_verdacht;

  /// Zwischenruf.
  ///
  /// In de, this message translates to:
  /// **'Unsinn!'**
  String get ruf_unsinn;

  /// Zwischenruf.
  ///
  /// In de, this message translates to:
  /// **'Bravo!'**
  String get ruf_bravo;

  /// Zwischenruf.
  ///
  /// In de, this message translates to:
  /// **'Ruhe!'**
  String get ruf_ruhe;

  /// Meldung, wenn die Zettel der Runde verbraucht sind.
  ///
  /// In de, this message translates to:
  /// **'In dieser Runde hast du keinen Zettel mehr.'**
  String get online_fehler_zettel_leer;

  /// Meldung bei zu schnellen Zwischenrufen.
  ///
  /// In de, this message translates to:
  /// **'Einen Moment, gleich darfst du wieder rufen.'**
  String get online_fehler_zu_schnell;

  /// Reiter im Profil: Kleidung und Klasse.
  ///
  /// In de, this message translates to:
  /// **'Detektiv'**
  String get profil_reiter_detektiv;

  /// Reiter im Profil: die Plattenkiste.
  ///
  /// In de, this message translates to:
  /// **'Musik'**
  String get profil_reiter_musik;

  /// Reiter im Profil: Sprache, Ton, Bildschirm, Spielstand.
  ///
  /// In de, this message translates to:
  /// **'Einstellungen'**
  String get profil_reiter_einstellungen;

  /// Zeile unter den Medaillen im Profil, führt zu den Abzeichen von „Die andere Hälfte“.
  ///
  /// In de, this message translates to:
  /// **'Abzeichen der langen Geschichte'**
  String get profil_geschichte_abzeichen;

  /// Überschrift über den Erfolgen im Profil.
  ///
  /// In de, this message translates to:
  /// **'Medaillen'**
  String get profil_medaillen;

  /// Profil, Aussehen des eigenen Detektivs.
  ///
  /// In de, this message translates to:
  /// **'Kleidung'**
  String get profil_fach_kleidung;

  /// Profil, Aussehen des eigenen Detektivs.
  ///
  /// In de, this message translates to:
  /// **'Gesicht'**
  String get profil_fach_gesicht;

  /// Profil, Aussehen des eigenen Detektivs.
  ///
  /// In de, this message translates to:
  /// **'Haare'**
  String get profil_fach_haare;

  /// Profil, Aussehen des eigenen Detektivs.
  ///
  /// In de, this message translates to:
  /// **'Aussehen auswürfeln'**
  String get profil_wuerfeln;

  /// Profil, Aussehen des eigenen Detektivs.
  ///
  /// In de, this message translates to:
  /// **'Schal'**
  String get profil_schal;

  /// Profil, Aussehen des eigenen Detektivs.
  ///
  /// In de, this message translates to:
  /// **'Züge'**
  String get profil_zuege;

  /// Profil, Aussehen des eigenen Detektivs.
  ///
  /// In de, this message translates to:
  /// **'Markant'**
  String get profil_zuege_markant;

  /// Profil, Aussehen des eigenen Detektivs.
  ///
  /// In de, this message translates to:
  /// **'Weich'**
  String get profil_zuege_weich;

  /// Profil, Aussehen des eigenen Detektivs.
  ///
  /// In de, this message translates to:
  /// **'Hautton'**
  String get profil_haut;

  /// Profil, Aussehen des eigenen Detektivs.
  ///
  /// In de, this message translates to:
  /// **'Bart'**
  String get profil_bart;

  /// Profil, Aussehen des eigenen Detektivs.
  ///
  /// In de, this message translates to:
  /// **'Ohne'**
  String get profil_bart_ohne;

  /// Profil, Aussehen des eigenen Detektivs.
  ///
  /// In de, this message translates to:
  /// **'Schnurrbart'**
  String get profil_bart_schnurrbart;

  /// Profil, Aussehen des eigenen Detektivs.
  ///
  /// In de, this message translates to:
  /// **'Vollbart'**
  String get profil_bart_vollbart;

  /// Profil, Aussehen des eigenen Detektivs.
  ///
  /// In de, this message translates to:
  /// **'Brille'**
  String get profil_brille;

  /// Profil, Aussehen des eigenen Detektivs.
  ///
  /// In de, this message translates to:
  /// **'Frisur'**
  String get profil_frisur;

  /// Profil, Aussehen des eigenen Detektivs.
  ///
  /// In de, this message translates to:
  /// **'Haarfarbe'**
  String get profil_haarfarbe;

  /// Profil, Aussehen des eigenen Detektivs.
  ///
  /// In de, this message translates to:
  /// **'Kurz'**
  String get profil_frisur_kurz;

  /// Profil, Aussehen des eigenen Detektivs.
  ///
  /// In de, this message translates to:
  /// **'Scheitel'**
  String get profil_frisur_seitenscheitel;

  /// Profil, Aussehen des eigenen Detektivs.
  ///
  /// In de, this message translates to:
  /// **'Gekämmt'**
  String get profil_frisur_zurueck;

  /// Profil, Aussehen des eigenen Detektivs.
  ///
  /// In de, this message translates to:
  /// **'Locken'**
  String get profil_frisur_locken;

  /// Profil, Aussehen des eigenen Detektivs.
  ///
  /// In de, this message translates to:
  /// **'Lang'**
  String get profil_frisur_lang;

  /// Profil, Aussehen des eigenen Detektivs.
  ///
  /// In de, this message translates to:
  /// **'Zopf'**
  String get profil_frisur_zopf;

  /// Profil, Aussehen des eigenen Detektivs.
  ///
  /// In de, this message translates to:
  /// **'Glatze'**
  String get profil_frisur_glatze;

  /// Farbfeld für Haut oder Haar, nur für Vorleseprogramme.
  ///
  /// In de, this message translates to:
  /// **'Ton {n}'**
  String profil_ton(int n);

  /// No description provided for @karten_blatt_vorige.
  ///
  /// In de, this message translates to:
  /// **'Vorige Karte'**
  String get karten_blatt_vorige;

  /// No description provided for @karten_blatt_naechste.
  ///
  /// In de, this message translates to:
  /// **'Nächste Karte'**
  String get karten_blatt_naechste;

  /// Hilfe beim Schlossknacken, am Anfang
  ///
  /// In de, this message translates to:
  /// **'Halte einen Stift gedrückt und schieb ihn langsam hoch.'**
  String get handgriff_dietrich_hilfe;

  /// Schlossknacken: dieser Stift ist noch nicht dran
  ///
  /// In de, this message translates to:
  /// **'Der ist noch locker. Ein anderer Stift klemmt.'**
  String get handgriff_dietrich_locker;

  /// Schlossknacken: dieser Stift ist dran
  ///
  /// In de, this message translates to:
  /// **'Dieser klemmt. Schieb ihn weiter, bis es klickt.'**
  String get handgriff_dietrich_klemmt;

  /// Schlossknacken: der Stift ist hoch genug
  ///
  /// In de, this message translates to:
  /// **'Klick. Jetzt loslassen.'**
  String get handgriff_dietrich_klick;

  /// Schlossknacken: der Stift wurde zu hoch gedrückt
  ///
  /// In de, this message translates to:
  /// **'Zu weit. Ein Stift ist wieder gefallen.'**
  String get handgriff_dietrich_zuweit;

  /// Tipp beim Schlossknacken
  ///
  /// In de, this message translates to:
  /// **'Dieser Stift klemmt. Schieb ihn bis zur Linie.'**
  String get handgriff_tipp_stift;

  /// Hilfe am Tresor beim Lauschen
  ///
  /// In de, this message translates to:
  /// **'Dreh langsam und achte auf den lauten Klick.'**
  String get handgriff_tresor_hilfe;

  /// Hilfe am Tresor, wenn man die Zahlen kennt
  ///
  /// In de, this message translates to:
  /// **'Stell die Zahlen nacheinander ein.'**
  String get handgriff_tresor_code;

  /// Drehrichtung am Tresorrad
  ///
  /// In de, this message translates to:
  /// **'Nach rechts drehen'**
  String get handgriff_tresor_rechts;

  /// Drehrichtung am Tresorrad
  ///
  /// In de, this message translates to:
  /// **'Nach links drehen'**
  String get handgriff_tresor_links;

  /// Knopf am Tresor: diese Zahl gilt
  ///
  /// In de, this message translates to:
  /// **'Hier'**
  String get handgriff_tresor_nehmen;

  /// Tresor: eine Zahl ist gefunden
  ///
  /// In de, this message translates to:
  /// **'Die Zahl sitzt. Jetzt andersherum.'**
  String get handgriff_tresor_sitzt;

  /// Tresor: das war nicht die richtige Stelle
  ///
  /// In de, this message translates to:
  /// **'Hier klickt nichts. Such weiter.'**
  String get handgriff_tresor_nichts;

  /// Tresor: die Zahlenfolge stimmt nicht
  ///
  /// In de, this message translates to:
  /// **'Der Griff sitzt fest. Noch einmal von vorn.'**
  String get handgriff_tresor_falsch;

  /// Tresor: das Rad wird zu schnell gedreht
  ///
  /// In de, this message translates to:
  /// **'Zu schnell. So hörst du nichts.'**
  String get handgriff_tresor_schnell;

  /// Knopf und Überschrift: was man schon weiß
  ///
  /// In de, this message translates to:
  /// **'Notizen'**
  String get handgriff_notizen;

  /// Tipp am Tresor beim Lauschen
  ///
  /// In de, this message translates to:
  /// **'Lausch zwischen {von} und {bis}.'**
  String handgriff_tipp_zahl(String von, String bis);

  /// Tipp am Tresor, wenn man die Zahlen kennen kann
  ///
  /// In de, this message translates to:
  /// **'Die {nr}. Zahl ist {zahl}.'**
  String handgriff_tipp_code(String nr, String zahl);

  /// Belauschen: noch zu weit weg, man versteht nichts
  ///
  /// In de, this message translates to:
  /// **'Geh näher heran, aber bleib aus den gelben Blickfeldern.'**
  String get schleichen_lauschen_naeher;

  /// Belauschen: nah genug, bevor das erste Wort fällt
  ///
  /// In de, this message translates to:
  /// **'Du verstehst jedes Wort. Bleib, wo du bist.'**
  String get schleichen_lauschen_weiter;

  /// Belauschen und Folgen: Warnung kurz vor einem Blick
  ///
  /// In de, this message translates to:
  /// **'Gleich dreht sich jemand um!'**
  String get schleichen_gleich;

  /// Belauschen und Folgen: Der Detektiv wird gerade gesehen
  ///
  /// In de, this message translates to:
  /// **'Weg aus dem Blickfeld, schnell!'**
  String get schleichen_gesehen;

  /// Folgen: alles in Ordnung
  ///
  /// In de, this message translates to:
  /// **'Bleib dran, aber nicht zu dicht.'**
  String get schleichen_folgen_weiter;

  /// Folgen: Die Person ist weit voraus
  ///
  /// In de, this message translates to:
  /// **'Beeil dich, sonst ist {name} weg.'**
  String schleichen_folgen_naeher(String name);

  /// Folgen: Die Person ist fast außer Reichweite
  ///
  /// In de, this message translates to:
  /// **'Du verlierst {name}. Folge den Fußspuren!'**
  String schleichen_folgen_kalt(String name);

  /// Belauschen: Ende, gelungen
  ///
  /// In de, this message translates to:
  /// **'Du hast alles gehört.'**
  String get schleichen_belauscht;

  /// Folgen: Ende, gelungen
  ///
  /// In de, this message translates to:
  /// **'Du weißt jetzt, wohin {name} wollte.'**
  String schleichen_gefolgt(String name);

  /// Belauschen und Folgen: Ende, entdeckt
  ///
  /// In de, this message translates to:
  /// **'Man hat dich bemerkt.'**
  String get schleichen_entdeckt;

  /// Folgen: Ende, Spur verloren
  ///
  /// In de, this message translates to:
  /// **'{name} ist verschwunden.'**
  String schleichen_verloren(String name);

  /// Würfeltafel: Statt zu würfeln sucht man die gewählte Stelle selbst ab
  ///
  /// In de, this message translates to:
  /// **'Selbst nachsehen'**
  String get selbst_knopf;

  /// Würfeltafel: unter dem Knopf „Selbst nachsehen“
  ///
  /// In de, this message translates to:
  /// **'Ohne Tipp wird es ein Erfolg, mit Tipp ein Teilerfolg.'**
  String get selbst_folge;

  /// Würfeltafel: unter dem Knopf „Selbst nachsehen“, wenn gründlich gesucht wird
  ///
  /// In de, this message translates to:
  /// **'Du suchst gründlich: Ein Tipp ist frei.'**
  String get selbst_folge_gruendlich;

  /// Ergebnis nach dem Selbstsuchen: Erfolg
  ///
  /// In de, this message translates to:
  /// **'Selbst gefunden, ganz ohne Hilfe'**
  String get selbst_gefunden;

  /// Ergebnis nach dem Selbstsuchen: Teilerfolg
  ///
  /// In de, this message translates to:
  /// **'Selbst gefunden, mit etwas Hilfe'**
  String get selbst_mit_hilfe;

  /// Protokoll der Würfe: Diese Stelle wurde selbst abgesucht (klein, nach einem Punkt)
  ///
  /// In de, this message translates to:
  /// **'selbst nachgesehen'**
  String get selbst_protokoll;

  /// Handgriff Tonband: erste Anleitung
  ///
  /// In de, this message translates to:
  /// **'Im Hintergrund tickt eine Uhr. Wo sie stolpert, fehlt ein Stück Band.'**
  String get handgriff_band_hilfe;

  /// Handgriff Tonband: goldener Knopf, hier wurde geschnitten
  ///
  /// In de, this message translates to:
  /// **'Schnitt'**
  String get handgriff_band_schnitt;

  /// Handgriff Tonband: an dieser Stelle ist kein Schnitt
  ///
  /// In de, this message translates to:
  /// **'Hier läuft die Uhr gleichmäßig. Such weiter.'**
  String get handgriff_band_nichts;

  /// Handgriff Tonband: Schnitt gefunden
  ///
  /// In de, this message translates to:
  /// **'Ja. Hier hat jemand geschnitten.'**
  String get handgriff_band_gefunden;

  /// Handgriff Tonband: zweite Aufgabe
  ///
  /// In de, this message translates to:
  /// **'Welcher Schnipsel passt? Hör auf die Uhr.'**
  String get handgriff_band_schnipsel;

  /// Handgriff Tonband: goldener Knopf, Schnipsel festkleben
  ///
  /// In de, this message translates to:
  /// **'Einkleben'**
  String get handgriff_band_kleben;

  /// Handgriff Tonband: falscher Schnipsel
  ///
  /// In de, this message translates to:
  /// **'Die Uhr stolpert noch immer. Es ist ein anderer.'**
  String get handgriff_band_falsch;

  /// Handgriff Tonband: halbes Tempo
  ///
  /// In de, this message translates to:
  /// **'Langsam'**
  String get handgriff_band_langsam;

  /// Handgriff Tonband: Tipp zur Schnittstelle
  ///
  /// In de, this message translates to:
  /// **'Irgendwo in diesem hellen Stück.'**
  String get handgriff_band_tipp;

  /// Handgriff Tonband: Tipp zum richtigen Schnipsel
  ///
  /// In de, this message translates to:
  /// **'Hör dir diesen noch einmal an.'**
  String get handgriff_band_tipp_teil;

  /// Handgriff Tonband: das vollständige Band läuft
  ///
  /// In de, this message translates to:
  /// **'Und jetzt alles, ohne Lücke.'**
  String get handgriff_band_ganz;

  /// Handgriff Klavier: erste Anleitung
  ///
  /// In de, this message translates to:
  /// **'Hör zu und spiel nach. Es wird jedes Mal ein Stück länger.'**
  String get handgriff_klavier_hilfe;

  /// Handgriff Klavier: goldener Knopf, Melodie vorspielen
  ///
  /// In de, this message translates to:
  /// **'Anhören'**
  String get handgriff_klavier_hoeren;

  /// Handgriff Klavier: goldener Knopf, Melodie wieder vorspielen
  ///
  /// In de, this message translates to:
  /// **'Noch einmal'**
  String get handgriff_klavier_nochmal;

  /// Handgriff Klavier: man ist an der Reihe
  ///
  /// In de, this message translates to:
  /// **'Jetzt du.'**
  String get handgriff_klavier_du;

  /// Handgriff Klavier: falscher Ton
  ///
  /// In de, this message translates to:
  /// **'Knapp daneben. Hör noch einmal hin.'**
  String get handgriff_klavier_falsch;

  /// Handgriff Klavier: Runde geschafft
  ///
  /// In de, this message translates to:
  /// **'Gut. Und weiter.'**
  String get handgriff_klavier_weiter;

  /// Handgriff Klavier: Tipp
  ///
  /// In de, this message translates to:
  /// **'Diese Taste kommt als Nächste.'**
  String get handgriff_klavier_tipp;

  /// Handgriff Tonband: erste Anleitung
  ///
  /// In de, this message translates to:
  /// **'Dreh, bis alle Lampen grün sind. Beim Tempo müssen beide Wellen aufeinanderliegen.'**
  String get handgriff_stimme_hilfe;

  /// Handgriff Tonband: erste Anleitung
  ///
  /// In de, this message translates to:
  /// **'Tempo'**
  String get handgriff_stimme_tempo;

  /// Handgriff Tonband: erste Anleitung
  ///
  /// In de, this message translates to:
  /// **'Rauschen'**
  String get handgriff_stimme_rauschen;

  /// Handgriff Tonband: erste Anleitung
  ///
  /// In de, this message translates to:
  /// **'Brummen'**
  String get handgriff_stimme_brummen;

  /// Handgriff Tonband: erste Anleitung
  ///
  /// In de, this message translates to:
  /// **'Jetzt ist die Stimme klar.'**
  String get handgriff_stimme_klar;

  /// Handgriff Tonband: erste Anleitung
  ///
  /// In de, this message translates to:
  /// **'Vergleichen'**
  String get handgriff_stimme_weiter;

  /// Handgriff Tonband: erste Anleitung
  ///
  /// In de, this message translates to:
  /// **'Wer ist das am Telefon?'**
  String get handgriff_stimme_frage;

  /// Handgriff Tonband: erste Anleitung
  ///
  /// In de, this message translates to:
  /// **'Wähl eine Stimme. Laufen die Linien über die Naht weiter, ist es dieselbe Person.'**
  String get handgriff_stimme_vergleich;

  /// Handgriff Tonband: erste Anleitung
  ///
  /// In de, this message translates to:
  /// **'Anruf'**
  String get handgriff_stimme_anruf;

  /// Handgriff Tonband: erste Anleitung
  ///
  /// In de, this message translates to:
  /// **'Keine davon'**
  String get handgriff_stimme_keine;

  /// Handgriff Tonband: erste Anleitung
  ///
  /// In de, this message translates to:
  /// **'Das ist die Stimme'**
  String get handgriff_stimme_wahl;

  /// Handgriff Tonband: erste Anleitung
  ///
  /// In de, this message translates to:
  /// **'Nein. An der Naht passt nichts zusammen.'**
  String get handgriff_stimme_falsch;

  /// Handgriff Tonband: erste Anleitung
  ///
  /// In de, this message translates to:
  /// **'Dreh am Tempo bis zu dem goldenen Punkt.'**
  String get handgriff_stimme_tipp_tempo;

  /// Handgriff Tonband: erste Anleitung
  ///
  /// In de, this message translates to:
  /// **'Dreh diesen Knopf bis zu dem goldenen Punkt.'**
  String get handgriff_stimme_tipp_regler;

  /// Handgriff Tonband: erste Anleitung
  ///
  /// In de, this message translates to:
  /// **'Eine Stimme kannst du streichen.'**
  String get handgriff_stimme_tipp_weg;

  /// Klangpult: Reiter mit den Schritten des Abends
  ///
  /// In de, this message translates to:
  /// **'Ablauf'**
  String get pult_reiter_ablauf;

  /// Klangpult: Knopf, der zum nächsten Schritt des Abends springt
  ///
  /// In de, this message translates to:
  /// **'Nächster Schritt'**
  String get pult_naechster;

  /// Notizbuch: Filter über alle Personen
  ///
  /// In de, this message translates to:
  /// **'Alle'**
  String get notizbuch_alle;

  /// Notizbuch: Reiter mit den Antworten und Aussagen
  ///
  /// In de, this message translates to:
  /// **'Aussagen'**
  String get notizbuch_aussagen;

  /// Notizbuch: Reiter mit den Funden
  ///
  /// In de, this message translates to:
  /// **'Funde'**
  String get notizbuch_funde;

  /// Notizbuch: Reiter mit dem Würfelprotokoll
  ///
  /// In de, this message translates to:
  /// **'Würfe'**
  String get notizbuch_wuerfe;

  /// Notizbuch: Hinweis über den Gesichtern zum Filtern
  ///
  /// In de, this message translates to:
  /// **'Tippe auf ein Gesicht, um nur zu lesen, was diese Person sagt oder was sie betrifft.'**
  String get notizbuch_filter;

  /// Notizbuch: Mit gewählter Person gibt es in diesem Teil keinen Eintrag
  ///
  /// In de, this message translates to:
  /// **'Zu {name} steht hier noch nichts.'**
  String notizbuch_nichts(String name);

  /// Fall des Tages, unter dem Absatz: Sätze lassen sich mit dem Textmarker anstreichen.
  ///
  /// In de, this message translates to:
  /// **'Tippe auf einen Satz, um ihn anzustreichen.'**
  String get tagesfall_markieren;

  /// Reihe legen: Auftrag
  ///
  /// In de, this message translates to:
  /// **'Zieh die Zettel in die richtige Reihenfolge.'**
  String get handgriff_reihe_hilfe;

  /// Fäden spannen: Auftrag
  ///
  /// In de, this message translates to:
  /// **'Verbinde mit Fäden, was zusammengehört.'**
  String get handgriff_faeden_hilfe;

  /// Stempeln: Auftrag
  ///
  /// In de, this message translates to:
  /// **'{anzahl, plural, =1{Stemple die eine Antwort, die passt.} =2{Stemple die zwei Antworten, die passen.} other{Stemple die {anzahl} Antworten, die passen.}}'**
  String handgriff_stempel_hilfe(int anzahl);

  /// Stempeln: Es sind schon alle Abdrücke vergeben
  ///
  /// In de, this message translates to:
  /// **'Nimm erst einen Abdruck weg. Tippe ihn dazu an.'**
  String get handgriff_stempel_voll;

  /// Stempeln: Vorlesetext für einen Zettel mit Abdruck
  ///
  /// In de, this message translates to:
  /// **'{text}, gestempelt'**
  String handgriff_stempel_an(String text);

  /// Fäden spannen: Vorlesetext für eine verbundene Karte
  ///
  /// In de, this message translates to:
  /// **'{karte}, verbunden mit: {andere}'**
  String handgriff_faden_an(String karte, String andere);

  /// Pinnwand: Knopf, wenn alles hängt
  ///
  /// In de, this message translates to:
  /// **'Prüfen'**
  String get handgriff_wand_pruefen;

  /// Pinnwand: Die Lösung stimmt noch nicht
  ///
  /// In de, this message translates to:
  /// **'Da passt noch etwas nicht.'**
  String get handgriff_wand_nicht;

  /// Reihe legen: Tipp
  ///
  /// In de, this message translates to:
  /// **'Alles mit goldener Nadel stimmt.'**
  String get handgriff_tipp_reihe;

  /// Fäden spannen: Tipp
  ///
  /// In de, this message translates to:
  /// **'Der Faden mit den goldenen Nadeln stimmt.'**
  String get handgriff_tipp_faden;

  /// Stempeln: Tipp
  ///
  /// In de, this message translates to:
  /// **'Ein falscher Zettel ist abgefallen.'**
  String get handgriff_tipp_faellt;

  /// Zahlenschloss: Auftrag
  ///
  /// In de, this message translates to:
  /// **'Dreh die Rädchen und drück dann auf den Bügel.'**
  String get handgriff_raedchen_hilfe;

  /// Zahlenschloss: Vorlesetext für ein Rädchen
  ///
  /// In de, this message translates to:
  /// **'Rädchen {n}'**
  String handgriff_raedchen(int n);

  /// Zahlenschloss: Knopf
  ///
  /// In de, this message translates to:
  /// **'Öffnen'**
  String get handgriff_oeffnen;

  /// Zahlenschloss: Tipp
  ///
  /// In de, this message translates to:
  /// **'Das Rädchen mit dem goldenen Rand stimmt.'**
  String get handgriff_tipp_raedchen;

  /// Geheimscheibe: Auftrag
  ///
  /// In de, this message translates to:
  /// **'Dreh die innere Scheibe, bis man den Text lesen kann.'**
  String get handgriff_scheibe_hilfe;

  /// Geheimscheibe: Vorlesetext, der Wert ist der entzifferte Text
  ///
  /// In de, this message translates to:
  /// **'Geheimscheibe'**
  String get handgriff_scheibe;

  /// Geheimscheibe: erster Tipp
  ///
  /// In de, this message translates to:
  /// **'Das erste Wort beginnt mit {buchstabe}.'**
  String handgriff_tipp_scheibe(String buchstabe);

  /// Geheimscheibe: zweiter Tipp, die Scheibe steht richtig
  ///
  /// In de, this message translates to:
  /// **'So lässt es sich lesen.'**
  String get handgriff_tipp_scheibe_da;

  /// Der eine Satz unter dem Titel der Nachteinsätze auf ihrem Plakat.
  ///
  /// In de, this message translates to:
  /// **'Alle schlafen. Fast alle.'**
  String get einsatz_plakat;

  /// Über dem Titel der Nachteinsätze auf der Startseite: wie viele Nächte es gibt.
  ///
  /// In de, this message translates to:
  /// **'{anzahl, plural, =1{Eine Nacht} other{{anzahl} Nächte}} zum Schleichen, allein'**
  String einsatz_umfang(int anzahl);

  /// Titel der Seite mit allen Nachteinsätzen: allein nachts in ein fremdes Haus schleichen.
  ///
  /// In de, this message translates to:
  /// **'Nachteinsätze'**
  String get einsatz_titel;

  /// Zwei Sätze unter dem Titel der Nachteinsätze.
  ///
  /// In de, this message translates to:
  /// **'Manches findet man nur heraus, wenn alle schlafen. Allein hinein, ungesehen wieder hinaus.'**
  String get einsatz_einleitung;

  /// Der wievielte Einsatz in diesem Haus.
  ///
  /// In de, this message translates to:
  /// **'{nummer}. Nacht'**
  String einsatz_nacht(int nummer);

  /// Hauptknopf vor einem Nachteinsatz.
  ///
  /// In de, this message translates to:
  /// **'Hineinschleichen'**
  String get einsatz_beginnen;

  /// Knopf: Einsatz wiederholen.
  ///
  /// In de, this message translates to:
  /// **'Noch einmal'**
  String get einsatz_nochmal;

  /// Knopf, der eine kurze Meldung im Einsatz schließt.
  ///
  /// In de, this message translates to:
  /// **'Weiter'**
  String get einsatz_weiter;

  /// Knopf zum nächsten Einsatz im selben Haus.
  ///
  /// In de, this message translates to:
  /// **'Nächste Nacht'**
  String get einsatz_naechste;

  /// Knopf zurück zur Auswahl.
  ///
  /// In de, this message translates to:
  /// **'Alle Einsätze'**
  String get einsatz_alle;

  /// Knopf: laufenden Einsatz verlassen.
  ///
  /// In de, this message translates to:
  /// **'Abbrechen'**
  String get einsatz_abbrechen;

  /// Rückfrage beim Verlassen eines laufenden Einsatzes.
  ///
  /// In de, this message translates to:
  /// **'Den Einsatz abbrechen? Was du bis hierher getan hast, geht verloren.'**
  String get einsatz_abbruch_frage;

  /// Knopf: doch im Einsatz bleiben.
  ///
  /// In de, this message translates to:
  /// **'Weiterschleichen'**
  String get einsatz_dableiben;

  /// Name des Ausgangs auf der Karte.
  ///
  /// In de, this message translates to:
  /// **'Der Weg hinaus'**
  String get einsatz_ausgang;

  /// Handlung am Ausgang, wenn alles erledigt ist.
  ///
  /// In de, this message translates to:
  /// **'Hinausschleichen'**
  String get einsatz_hinaus;

  /// Ziel, wenn alle Aufgaben erledigt sind.
  ///
  /// In de, this message translates to:
  /// **'Alles erledigt. Jetzt ungesehen hinaus.'**
  String get einsatz_jetzt_hinaus;

  /// Knopf: geduckt und leise gehen.
  ///
  /// In de, this message translates to:
  /// **'Ducken'**
  String get einsatz_ducken;

  /// Knopf: wieder aufrecht und schnell gehen.
  ///
  /// In de, this message translates to:
  /// **'Aufrecht'**
  String get einsatz_aufrecht;

  /// Knopf: eine Münze werfen, um einen Wächter wegzulocken.
  ///
  /// In de, this message translates to:
  /// **'Münze werfen'**
  String get einsatz_muenze;

  /// Wie viele Münzen man noch hat.
  ///
  /// In de, this message translates to:
  /// **'{anzahl, plural, =0{Keine Münzen mehr} =1{Eine Münze} other{{anzahl} Münzen}}'**
  String einsatz_muenzen(int anzahl);

  /// Hinweis zum Zielen mit der Münze.
  ///
  /// In de, this message translates to:
  /// **'Lange auf den Boden drücken, um genau dorthin zu werfen.'**
  String get einsatz_muenze_hilfe;

  /// Handlung: Radio als Ablenkung.
  ///
  /// In de, this message translates to:
  /// **'Radio anschalten'**
  String get einsatz_radio;

  /// Handlung: Fernseher als Ablenkung.
  ///
  /// In de, this message translates to:
  /// **'Fernseher anschalten'**
  String get einsatz_fernseher;

  /// Handlung am Klavier als Ablenkung.
  ///
  /// In de, this message translates to:
  /// **'Eine Taste drücken'**
  String get einsatz_klavier;

  /// Handlung an der Standuhr: Sie schlägt nach ein paar Sekunden.
  ///
  /// In de, this message translates to:
  /// **'Den Schlag stellen'**
  String get einsatz_uhr;

  /// Handlung: ein lautes Gerät abstellen.
  ///
  /// In de, this message translates to:
  /// **'Abstellen'**
  String get einsatz_abstellen;

  /// Handlung: mit dem Schlüssel öffnen.
  ///
  /// In de, this message translates to:
  /// **'Aufschließen'**
  String get einsatz_aufschliessen;

  /// Handlung: ein Schloss von Hand öffnen.
  ///
  /// In de, this message translates to:
  /// **'Schloss öffnen'**
  String get einsatz_schloss;

  /// Handlung an einer verschlossenen Tür ohne Schlüssel.
  ///
  /// In de, this message translates to:
  /// **'Rütteln'**
  String get einsatz_ruetteln;

  /// Meldung an einer verschlossenen Tür.
  ///
  /// In de, this message translates to:
  /// **'Verschlossen. Dafür braucht es einen Schlüssel.'**
  String get einsatz_verschlossen;

  /// Handlung an einer Lampe.
  ///
  /// In de, this message translates to:
  /// **'Licht an'**
  String get einsatz_licht_an;

  /// Handlung an einer Lampe.
  ///
  /// In de, this message translates to:
  /// **'Licht aus'**
  String get einsatz_licht_aus;

  /// Handlung an einem Möbel.
  ///
  /// In de, this message translates to:
  /// **'Öffnen'**
  String get einsatz_oeffnen;

  /// Handlung an einem Möbel.
  ///
  /// In de, this message translates to:
  /// **'Schließen'**
  String get einsatz_schliessen;

  /// Handlung an einem Möbel ohne Tür.
  ///
  /// In de, this message translates to:
  /// **'Nachsehen'**
  String get einsatz_nachsehen;

  /// Handlung: etwas an sich nehmen.
  ///
  /// In de, this message translates to:
  /// **'Mitnehmen'**
  String get einsatz_nehmen;

  /// Handlung: etwas ablegen.
  ///
  /// In de, this message translates to:
  /// **'Hinlegen'**
  String get einsatz_legen;

  /// Handlung: etwas ansehen.
  ///
  /// In de, this message translates to:
  /// **'Ansehen'**
  String get einsatz_ansehen;

  /// Aktuelles Ziel und der Raum, in dem es liegt.
  ///
  /// In de, this message translates to:
  /// **'{ziel}  ·  {raum}'**
  String einsatz_im_raum(String raum, String ziel);

  /// Große Überschrift, wenn man gefasst wurde.
  ///
  /// In de, this message translates to:
  /// **'Erwischt'**
  String get einsatz_erwischt;

  /// Text nach dem Erwischtwerden.
  ///
  /// In de, this message translates to:
  /// **'Man setzt dich vor die Tür. Was du in den Taschen hast, hat zum Glück niemand gesehen.'**
  String get einsatz_erwischt_text;

  /// Nach dem Erwischtwerden: Beim nächsten Versuch ist es leichter.
  ///
  /// In de, this message translates to:
  /// **'Nach der Aufregung sind die Wachen müde. Sie sehen jetzt nicht mehr so weit und merken langsamer etwas.'**
  String get einsatz_erwischt_muede;

  /// Große Überschrift nach einem gelungenen Einsatz.
  ///
  /// In de, this message translates to:
  /// **'Geschafft'**
  String get einsatz_geschafft;

  /// Erster Stern.
  ///
  /// In de, this message translates to:
  /// **'Niemand hat dich erkannt'**
  String get einsatz_stern_ungesehen;

  /// Zweiter Stern: unter der Zielzeit, etwa 4:30.
  ///
  /// In de, this message translates to:
  /// **'Unter {zeit}'**
  String einsatz_stern_zeit(String zeit);

  /// Dritter Stern.
  ///
  /// In de, this message translates to:
  /// **'Alle Kleinigkeiten gefunden'**
  String get einsatz_stern_funde;

  /// Wie lange man gebraucht hat.
  ///
  /// In de, this message translates to:
  /// **'Deine Zeit: {zeit}'**
  String einsatz_deine_zeit(String zeit);

  /// Beste eigene Zeit.
  ///
  /// In de, this message translates to:
  /// **'Bestzeit {zeit}'**
  String einsatz_bestzeit(String zeit);

  /// Steht da, wenn man schneller war als je zuvor.
  ///
  /// In de, this message translates to:
  /// **'Neue Bestzeit'**
  String get einsatz_neue_bestzeit;

  /// Über einem kleinen Fund.
  ///
  /// In de, this message translates to:
  /// **'Kleinigkeit {nummer} von {alle}'**
  String einsatz_kleinigkeit(int alle, int nummer);

  /// Stand der kleinen Funde.
  ///
  /// In de, this message translates to:
  /// **'Kleinigkeiten {nummer} von {alle}'**
  String einsatz_kleinigkeiten(int alle, int nummer);

  /// Vor dem Einsatz, wenn man im vorigen erkannt wurde.
  ///
  /// In de, this message translates to:
  /// **'In der letzten Nacht hat dich jemand gesehen. Das Haus passt heute besser auf.'**
  String get einsatz_gewarnt;

  /// Steht auf einem Einsatz, der noch nicht frei ist.
  ///
  /// In de, this message translates to:
  /// **'Erst die {nummer}. Nacht'**
  String einsatz_verschlossen_bis(int nummer);

  /// Gesammelte Sterne.
  ///
  /// In de, this message translates to:
  /// **'{anzahl} von {alle} Sternen'**
  String einsatz_sterne(int alle, int anzahl);

  /// Überschrift der kurzen Anleitung.
  ///
  /// In de, this message translates to:
  /// **'So bleibst du unsichtbar'**
  String get einsatz_hilfe_titel;

  /// Anleitung.
  ///
  /// In de, this message translates to:
  /// **'Geduckt hört dich niemand. Aufrecht bist du schnell, aber auf Holz und Kies laut.'**
  String get einsatz_hilfe_ducken;

  /// Anleitung.
  ///
  /// In de, this message translates to:
  /// **'Im Dunkeln sehen Wachen nur halb so weit. Lampen lassen sich löschen.'**
  String get einsatz_hilfe_licht;

  /// Anleitung.
  ///
  /// In de, this message translates to:
  /// **'Radio, Uhr oder eine geworfene Münze locken eine Wache fort.'**
  String get einsatz_hilfe_laerm;

  /// Anleitung.
  ///
  /// In de, this message translates to:
  /// **'Erkannt? Lauf um die Ecke und versteck dich. Erst wer eingeholt wird, ist erwischt.'**
  String get einsatz_hilfe_flucht;

  /// Während der Einsatz lädt.
  ///
  /// In de, this message translates to:
  /// **'Das Haus wird dunkel …'**
  String get einsatz_laedt;

  /// Wenn das Laden scheitert.
  ///
  /// In de, this message translates to:
  /// **'Dieser Einsatz lässt sich gerade nicht öffnen.'**
  String get einsatz_fehler;

  /// Zustand der Wachen, für Bildschirmleser und Anzeige.
  ///
  /// In de, this message translates to:
  /// **'Niemand ahnt etwas'**
  String get einsatz_status_ruhig;

  /// Zustand der Wachen.
  ///
  /// In de, this message translates to:
  /// **'Jemand sieht nach'**
  String get einsatz_status_sucht;

  /// Zustand der Wachen.
  ///
  /// In de, this message translates to:
  /// **'Man ist dir auf den Fersen'**
  String get einsatz_status_jagt;

  /// Zustand: in einem Versteck.
  ///
  /// In de, this message translates to:
  /// **'Im Versteck'**
  String get einsatz_status_versteckt;

  /// No description provided for @ermittlung_weiter.
  ///
  /// In de, this message translates to:
  /// **'Weiter'**
  String get ermittlung_weiter;

  /// No description provided for @ermittlung_schliessen.
  ///
  /// In de, this message translates to:
  /// **'Schließen'**
  String get ermittlung_schliessen;

  /// No description provided for @ermittlung_neu_notiert.
  ///
  /// In de, this message translates to:
  /// **'Neu im Notizbuch'**
  String get ermittlung_neu_notiert;

  /// Knopf im Gespräch und an einer Fundstelle, sobald alles gefragt oder angesehen ist: zurück in die Spielwelt
  ///
  /// In de, this message translates to:
  /// **'Weitergehen'**
  String get ermittlung_weitergehen;

  /// No description provided for @ermittlung_zeigen.
  ///
  /// In de, this message translates to:
  /// **'Etwas zeigen'**
  String get ermittlung_zeigen;

  /// No description provided for @ermittlung_sprechen.
  ///
  /// In de, this message translates to:
  /// **'Ansprechen'**
  String get ermittlung_sprechen;

  /// No description provided for @ermittlung_ding_oeffnen.
  ///
  /// In de, this message translates to:
  /// **'Öffnen'**
  String get ermittlung_ding_oeffnen;

  /// No description provided for @ermittlung_ding_schliessen.
  ///
  /// In de, this message translates to:
  /// **'Schließen'**
  String get ermittlung_ding_schliessen;

  /// No description provided for @ermittlung_ding_nachsehen.
  ///
  /// In de, this message translates to:
  /// **'Nachsehen'**
  String get ermittlung_ding_nachsehen;

  /// No description provided for @ermittlung_ding_aufraeumen.
  ///
  /// In de, this message translates to:
  /// **'Aufräumen'**
  String get ermittlung_ding_aufraeumen;

  /// No description provided for @ermittlung_ding_licht_aus.
  ///
  /// In de, this message translates to:
  /// **'Licht aus'**
  String get ermittlung_ding_licht_aus;

  /// No description provided for @ermittlung_ding_licht_an.
  ///
  /// In de, this message translates to:
  /// **'Licht an'**
  String get ermittlung_ding_licht_an;

  /// No description provided for @ermittlung_ding_probieren.
  ///
  /// In de, this message translates to:
  /// **'Rütteln'**
  String get ermittlung_ding_probieren;

  /// No description provided for @ermittlung_verhoer.
  ///
  /// In de, this message translates to:
  /// **'Zur Rede stellen'**
  String get ermittlung_verhoer;

  /// No description provided for @ermittlung_runde.
  ///
  /// In de, this message translates to:
  /// **'Runde {runde} von {gesamt}'**
  String ermittlung_runde(int runde, int gesamt);

  /// No description provided for @ermittlung_geduld.
  ///
  /// In de, this message translates to:
  /// **'Geduld: {rest} von {gesamt}'**
  String ermittlung_geduld(int rest, int gesamt);

  /// No description provided for @ermittlung_verhoer_anleitung.
  ///
  /// In de, this message translates to:
  /// **'Ein Satz stimmt nicht. Tippe die Sätze an, hör zu und sieh ins Gesicht.'**
  String get ermittlung_verhoer_anleitung;

  /// No description provided for @ermittlung_hilfe.
  ///
  /// In de, this message translates to:
  /// **'Hilfe'**
  String get ermittlung_hilfe;

  /// No description provided for @ermittlung_mehr_hilfe.
  ///
  /// In de, this message translates to:
  /// **'Noch eine Hilfe'**
  String get ermittlung_mehr_hilfe;

  /// Umschlag unter dem Zettel mit dem Ziel, wenn man lange nichts Neues gefunden hat. Ein Druck öffnet die Ziele mit den Hilfen
  ///
  /// In de, this message translates to:
  /// **'Steckst du fest? Hier liegt eine Hilfe.'**
  String get ermittlung_stockt;

  /// No description provided for @ermittlung_nachhaken.
  ///
  /// In de, this message translates to:
  /// **'Nachhaken'**
  String get ermittlung_nachhaken;

  /// No description provided for @ermittlung_widersprechen.
  ///
  /// In de, this message translates to:
  /// **'Widersprechen'**
  String get ermittlung_widersprechen;

  /// No description provided for @ermittlung_passt_nicht.
  ///
  /// In de, this message translates to:
  /// **'Daraus ergibt sich nichts. Etwas anderes gehört zusammen.'**
  String get ermittlung_passt_nicht;

  /// No description provided for @ermittlung_notizbuch.
  ///
  /// In de, this message translates to:
  /// **'Notizbuch'**
  String get ermittlung_notizbuch;

  /// No description provided for @ermittlung_verbinden_anleitung.
  ///
  /// In de, this message translates to:
  /// **'Welche Notizen ergeben zusammen etwas Neues?'**
  String get ermittlung_verbinden_anleitung;

  /// No description provided for @ermittlung_womit.
  ///
  /// In de, this message translates to:
  /// **'Was legst du vor?'**
  String get ermittlung_womit;

  /// Knopf: legt der Person die vorderste Karte aus der Hand vor. Dasselbe geschieht, wenn man die Karte nach oben zieht.
  ///
  /// In de, this message translates to:
  /// **'Vorlegen'**
  String get ermittlung_hand_zeigen;

  /// Steht auf dem Tisch, solange man eine Karte über die Person hält: Finger loslassen, dann ist sie vorgelegt.
  ///
  /// In de, this message translates to:
  /// **'Loslassen'**
  String get ermittlung_hand_los;

  /// Über einer Karte, die diese Person schon gesehen hat.
  ///
  /// In de, this message translates to:
  /// **'Schon gezeigt'**
  String get ermittlung_hand_gezeigt;

  /// No description provided for @ermittlung_alles.
  ///
  /// In de, this message translates to:
  /// **'Alles'**
  String get ermittlung_alles;

  /// No description provided for @ermittlung_dinge.
  ///
  /// In de, this message translates to:
  /// **'Funde'**
  String get ermittlung_dinge;

  /// No description provided for @ermittlung_aussagen.
  ///
  /// In de, this message translates to:
  /// **'Aussagen'**
  String get ermittlung_aussagen;

  /// No description provided for @ermittlung_schriften.
  ///
  /// In de, this message translates to:
  /// **'Schriftstücke'**
  String get ermittlung_schriften;

  /// No description provided for @ermittlung_gedanken.
  ///
  /// In de, this message translates to:
  /// **'Gedanken'**
  String get ermittlung_gedanken;

  /// No description provided for @ermittlung_notizbuch_leer.
  ///
  /// In de, this message translates to:
  /// **'Noch leer. Sieh dich um und sprich mit den Leuten.'**
  String get ermittlung_notizbuch_leer;

  /// No description provided for @ermittlung_verbinden.
  ///
  /// In de, this message translates to:
  /// **'Verbinden'**
  String get ermittlung_verbinden;

  /// No description provided for @ermittlung_abbrechen.
  ///
  /// In de, this message translates to:
  /// **'Abbrechen'**
  String get ermittlung_abbrechen;

  /// No description provided for @ermittlung_passt_zusammen.
  ///
  /// In de, this message translates to:
  /// **'Das gehört zusammen'**
  String get ermittlung_passt_zusammen;

  /// No description provided for @ermittlung_anstreichen.
  ///
  /// In de, this message translates to:
  /// **'Diese Stelle'**
  String get ermittlung_anstreichen;

  /// No description provided for @ermittlung_nicht_die_stelle.
  ///
  /// In de, this message translates to:
  /// **'Das ist nicht die Stelle. Lies noch einmal genau.'**
  String get ermittlung_nicht_die_stelle;

  /// No description provided for @ermittlung_ziele.
  ///
  /// In de, this message translates to:
  /// **'Was gerade zu tun ist'**
  String get ermittlung_ziele;

  /// No description provided for @ermittlung_offene_schluesse.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, one{In deinem Notizbuch passen zwei Dinge zusammen, die du noch nicht verbunden hast.} other{In deinem Notizbuch gibt es {n} Verbindungen, die du noch nicht gezogen hast.}}'**
  String ermittlung_offene_schluesse(int n);

  /// No description provided for @ermittlung_schritt.
  ///
  /// In de, this message translates to:
  /// **'Zeig mir den nächsten Schritt'**
  String get ermittlung_schritt;

  /// No description provided for @ermittlung_weiter_verbinden.
  ///
  /// In de, this message translates to:
  /// **'Im Notizbuch gehört etwas zusammen'**
  String get ermittlung_weiter_verbinden;

  /// No description provided for @ermittlung_weiter_pruefen.
  ///
  /// In de, this message translates to:
  /// **'Genau lesen: {was}'**
  String ermittlung_weiter_pruefen(String was);

  /// No description provided for @ermittlung_weiter_fragen.
  ///
  /// In de, this message translates to:
  /// **'Noch zu fragen: {wer}'**
  String ermittlung_weiter_fragen(String wer);

  /// No description provided for @ermittlung_weiter_verhoeren.
  ///
  /// In de, this message translates to:
  /// **'Zur Rede stellen: {wer}'**
  String ermittlung_weiter_verhoeren(String wer);

  /// No description provided for @ermittlung_weiter_zeigen.
  ///
  /// In de, this message translates to:
  /// **'{wer} noch etwas zeigen: {was}'**
  String ermittlung_weiter_zeigen(String wer, String was);

  /// No description provided for @ermittlung_weiter_ansehen.
  ///
  /// In de, this message translates to:
  /// **'Noch anzusehen: {was}'**
  String ermittlung_weiter_ansehen(String was);

  /// No description provided for @ermittlung_weiter_ausprobieren.
  ///
  /// In de, this message translates to:
  /// **'Noch auszuprobieren: {was}'**
  String ermittlung_weiter_ausprobieren(String was);

  /// No description provided for @ermittlung_weiter_umsehen.
  ///
  /// In de, this message translates to:
  /// **'Sieh dich noch einmal um'**
  String get ermittlung_weiter_umsehen;

  /// No description provided for @ermittlung_am_rand.
  ///
  /// In de, this message translates to:
  /// **'Am Rand gefunden: {da} von {alle}'**
  String ermittlung_am_rand(int da, int alle);

  /// No description provided for @ermittlung_plan.
  ///
  /// In de, this message translates to:
  /// **'Grundriss'**
  String get ermittlung_plan;

  /// No description provided for @ermittlung_plan_hier.
  ///
  /// In de, this message translates to:
  /// **'Du bist hier'**
  String get ermittlung_plan_hier;

  /// No description provided for @ermittlung_plan_geh.
  ///
  /// In de, this message translates to:
  /// **'Hingehen'**
  String get ermittlung_plan_geh;

  /// No description provided for @ermittlung_rueck.
  ///
  /// In de, this message translates to:
  /// **'Was bisher geschah'**
  String get ermittlung_rueck;

  /// No description provided for @ermittlung_rueck_jetzt.
  ///
  /// In de, this message translates to:
  /// **'Und jetzt'**
  String get ermittlung_rueck_jetzt;

  /// No description provided for @ermittlung_rueck_weiter.
  ///
  /// In de, this message translates to:
  /// **'Weiter ermitteln'**
  String get ermittlung_rueck_weiter;

  /// No description provided for @ermittlung_rueck_ueberspringen.
  ///
  /// In de, this message translates to:
  /// **'Überspringen'**
  String get ermittlung_rueck_ueberspringen;

  /// No description provided for @ermittlung_verhoer_hand.
  ///
  /// In de, this message translates to:
  /// **'Ein Satz stimmt nicht. Hör zu, sieh ins Gesicht und zieh den Beweis auf den falschen Satz.'**
  String get ermittlung_verhoer_hand;

  /// Überschrift und Knopf zu den Abzeichen der langen Geschichte
  ///
  /// In de, this message translates to:
  /// **'Abzeichen'**
  String get abzeichen_seite;

  /// Am Ende eines Kapitels
  ///
  /// In de, this message translates to:
  /// **'Neues Abzeichen'**
  String get abzeichen_neu;

  /// Für Bildschirmleser
  ///
  /// In de, this message translates to:
  /// **'Verliehen.'**
  String get abzeichen_verliehen;

  /// Für Bildschirmleser
  ///
  /// In de, this message translates to:
  /// **'Noch offen.'**
  String get abzeichen_offen;

  /// Abzeichen der langen Geschichte
  ///
  /// In de, this message translates to:
  /// **'Der Schrank ist offen'**
  String get abzeichen_schrank;

  /// Abzeichen der langen Geschichte
  ///
  /// In de, this message translates to:
  /// **'Löse das erste Kapitel.'**
  String get abzeichen_schrank_text;

  /// Abzeichen der langen Geschichte
  ///
  /// In de, this message translates to:
  /// **'Akte geschlossen'**
  String get abzeichen_akte;

  /// Abzeichen der langen Geschichte
  ///
  /// In de, this message translates to:
  /// **'Löse alle Kapitel einer Akte.'**
  String get abzeichen_akte_text;

  /// Abzeichen der langen Geschichte
  ///
  /// In de, this message translates to:
  /// **'Die erste Hälfte'**
  String get abzeichen_haelfte;

  /// Abzeichen der langen Geschichte
  ///
  /// In de, this message translates to:
  /// **'Löse die Hälfte aller Kapitel.'**
  String get abzeichen_haelfte_text;

  /// Abzeichen der langen Geschichte
  ///
  /// In de, this message translates to:
  /// **'Die andere Hälfte'**
  String get abzeichen_ganz;

  /// Abzeichen der langen Geschichte
  ///
  /// In de, this message translates to:
  /// **'Löse alle Kapitel.'**
  String get abzeichen_ganz_text;

  /// Abzeichen der langen Geschichte
  ///
  /// In de, this message translates to:
  /// **'Sauberer Bericht'**
  String get abzeichen_sterne;

  /// Abzeichen der langen Geschichte
  ///
  /// In de, this message translates to:
  /// **'Schließe ein Kapitel mit drei Sternen ab.'**
  String get abzeichen_sterne_text;

  /// Abzeichen der langen Geschichte
  ///
  /// In de, this message translates to:
  /// **'Sternenhimmel'**
  String get abzeichen_himmel;

  /// Abzeichen der langen Geschichte
  ///
  /// In de, this message translates to:
  /// **'Sammle hundert Sterne.'**
  String get abzeichen_himmel_text;

  /// Abzeichen der langen Geschichte
  ///
  /// In de, this message translates to:
  /// **'Keine Karte zu viel'**
  String get abzeichen_verhoer;

  /// Abzeichen der langen Geschichte
  ///
  /// In de, this message translates to:
  /// **'Führe ein Verhör ohne einen falschen Beweis.'**
  String get abzeichen_verhoer_text;

  /// Abzeichen der langen Geschichte
  ///
  /// In de, this message translates to:
  /// **'Auch am Rand gesucht'**
  String get abzeichen_rand;

  /// Abzeichen der langen Geschichte
  ///
  /// In de, this message translates to:
  /// **'Finde in einem Kapitel alles, was am Rand liegt.'**
  String get abzeichen_rand_text;

  /// Abzeichen der langen Geschichte
  ///
  /// In de, this message translates to:
  /// **'Umschläge zu'**
  String get abzeichen_hilfe;

  /// Abzeichen der langen Geschichte
  ///
  /// In de, this message translates to:
  /// **'Löse ein Kapitel ganz ohne Hilfen.'**
  String get abzeichen_hilfe_text;

  /// Abzeichen der langen Geschichte
  ///
  /// In de, this message translates to:
  /// **'Auf Socken'**
  String get abzeichen_schleichen;

  /// Abzeichen der langen Geschichte
  ///
  /// In de, this message translates to:
  /// **'Schleich dich in einem Kapitel beim ersten Versuch durch.'**
  String get abzeichen_schleichen_text;

  /// Abzeichen der langen Geschichte
  ///
  /// In de, this message translates to:
  /// **'Vier Augen'**
  String get abzeichen_zusammen;

  /// Abzeichen der langen Geschichte
  ///
  /// In de, this message translates to:
  /// **'Löse ein Kapitel gemeinsam mit anderen.'**
  String get abzeichen_zusammen_text;

  /// Abzeichen der langen Geschichte
  ///
  /// In de, this message translates to:
  /// **'Walters rechte Hand'**
  String get abzeichen_post;

  /// Abzeichen der langen Geschichte
  ///
  /// In de, this message translates to:
  /// **'Stelle zehn halbe Blätter zu.'**
  String get abzeichen_post_text;

  /// Abzeichen der langen Geschichte
  ///
  /// In de, this message translates to:
  /// **'Nachteule'**
  String get abzeichen_radio;

  /// Abzeichen der langen Geschichte
  ///
  /// In de, this message translates to:
  /// **'Höre alle Folgen des Nachtradios.'**
  String get abzeichen_radio_text;

  /// Auswahl auf der Titelseite eines Kapitels: freiwillig schwerer
  ///
  /// In de, this message translates to:
  /// **'Unter goldenem Siegel lösen'**
  String get siegel_wahl;

  /// Die Auswahl ist getroffen
  ///
  /// In de, this message translates to:
  /// **'Unter goldenem Siegel'**
  String get siegel_an;

  /// Regel des goldenen Siegels
  ///
  /// In de, this message translates to:
  /// **'Keine Hilfe, beim {n}. Fehler bricht es. Hält es, klebt es für immer auf dem Foto.'**
  String siegel_regel(int n);

  /// Knopf und Umschlag, solange das goldene Siegel hält
  ///
  /// In de, this message translates to:
  /// **'Hilfe (bricht das Siegel)'**
  String get siegel_hilfe;

  /// Zustand des goldenen Siegels
  ///
  /// In de, this message translates to:
  /// **'Das Siegel hält noch {n, plural, =1{einen Fehler} other{{n} Fehler}} aus.'**
  String siegel_haelt(int n);

  /// Zustand des goldenen Siegels
  ///
  /// In de, this message translates to:
  /// **'Noch ein Fehler, dann bricht das Siegel.'**
  String get siegel_letzter;

  /// Zustand des goldenen Siegels
  ///
  /// In de, this message translates to:
  /// **'Das Siegel ist gebrochen. Der Fall geht trotzdem weiter.'**
  String get siegel_gebrochen;

  /// Abspann eines Kapitels
  ///
  /// In de, this message translates to:
  /// **'Das goldene Siegel hat gehalten'**
  String get siegel_geschafft;

  /// Abzeichen der langen Geschichte
  ///
  /// In de, this message translates to:
  /// **'Ohne Netz'**
  String get abzeichen_siegel;

  /// Abzeichen der langen Geschichte
  ///
  /// In de, this message translates to:
  /// **'Löse ein Kapitel unter goldenem Siegel.'**
  String get abzeichen_siegel_text;

  /// Abzeichen der langen Geschichte
  ///
  /// In de, this message translates to:
  /// **'Siegelbewahrer'**
  String get abzeichen_siegelkranz;

  /// Abzeichen der langen Geschichte
  ///
  /// In de, this message translates to:
  /// **'Löse zwanzig Kapitel unter goldenem Siegel.'**
  String get abzeichen_siegelkranz_text;

  /// Sammlung aller Fundstücke der langen Geschichte
  ///
  /// In de, this message translates to:
  /// **'Asservatenkammer'**
  String get asservate_titel;

  /// Fortschritt der Sammlung
  ///
  /// In de, this message translates to:
  /// **'{n} von {alle} Stücken gefunden'**
  String asservate_zahl(int n, int alle);

  /// Leere Sammlung
  ///
  /// In de, this message translates to:
  /// **'Noch steht hier nichts. Was du aus einem Kapitel mitbringst, landet in diesem Regal.'**
  String get asservate_leer;

  /// Schild eines leeren Kastens
  ///
  /// In de, this message translates to:
  /// **'Noch leer'**
  String get asservate_unbekannt;

  /// Herkunft eines Fundstücks
  ///
  /// In de, this message translates to:
  /// **'Kapitel {nr}: {titel}'**
  String asservate_kapitel(int nr, String titel);

  /// Platzhalter für ein nicht gefundenes Stück
  ///
  /// In de, this message translates to:
  /// **'Hier fehlt noch etwas'**
  String get asservate_fehlt;

  /// Fundort
  ///
  /// In de, this message translates to:
  /// **'Gefunden: {wo}'**
  String asservate_ort(String wo);

  /// Wer es gesagt hat
  ///
  /// In de, this message translates to:
  /// **'Von {wer}'**
  String asservate_person(String wer);

  /// Sortierspiel mit Fundstücken
  ///
  /// In de, this message translates to:
  /// **'Die Ablage'**
  String get ablage_titel;

  /// Aufforderung im Sortierspiel
  ///
  /// In de, this message translates to:
  /// **'Alles durcheinander. Wohin gehört das?'**
  String get ablage_text;

  /// Knopf in der Asservatenkammer
  ///
  /// In de, this message translates to:
  /// **'Nach Akten sortieren'**
  String get ablage_akten;

  /// Knopf in der Asservatenkammer
  ///
  /// In de, this message translates to:
  /// **'Nach Kapiteln sortieren'**
  String get ablage_kapitel;

  /// Nach einem falschen Wurf
  ///
  /// In de, this message translates to:
  /// **'Das gehört zu: {kasten}'**
  String ablage_gehoert(String kasten);

  /// Richtige hintereinander
  ///
  /// In de, this message translates to:
  /// **'{n} in Folge'**
  String ablage_serie(int n);

  /// Zu wenig zu sortieren
  ///
  /// In de, this message translates to:
  /// **'Dafür brauchst du mehr Fundstücke.'**
  String get ablage_leer;

  /// Ergebnis einer Runde
  ///
  /// In de, this message translates to:
  /// **'{n} von {alle} richtig'**
  String ablage_ergebnis(int n, int alle);

  /// Ergebnis ohne Fehler
  ///
  /// In de, this message translates to:
  /// **'Jedes Stück liegt, wo es hingehört.'**
  String get ablage_gut;

  /// Ergebnis mit wenigen Fehlern
  ///
  /// In de, this message translates to:
  /// **'Fast. Der Rest findet sich wieder.'**
  String get ablage_mittel;

  /// Ergebnis mit vielen Fehlern
  ///
  /// In de, this message translates to:
  /// **'Es ist lange her. Schau ruhig noch einmal in die Kästen.'**
  String get ablage_schlecht;

  /// Bestwert
  ///
  /// In de, this message translates to:
  /// **'Längste Serie: {n}.'**
  String ablage_beste(int n);

  /// Überschrift über den Fehlern
  ///
  /// In de, this message translates to:
  /// **'Im falschen Kasten gelandet'**
  String get ablage_daneben;

  /// Noch eine Runde
  ///
  /// In de, this message translates to:
  /// **'Neu mischen'**
  String get ablage_nochmal;

  /// Ablage verlassen
  ///
  /// In de, this message translates to:
  /// **'Zurück ans Regal'**
  String get ablage_regal;

  /// Abzeichen der langen Geschichte
  ///
  /// In de, this message translates to:
  /// **'Volle Regale'**
  String get abzeichen_kammer;

  /// Abzeichen der langen Geschichte
  ///
  /// In de, this message translates to:
  /// **'Bringe dreihundert Stücke in die Asservatenkammer.'**
  String get abzeichen_kammer_text;

  /// Abzeichen der langen Geschichte
  ///
  /// In de, this message translates to:
  /// **'Ordnung im Kopf'**
  String get abzeichen_ablage;

  /// Abzeichen der langen Geschichte
  ///
  /// In de, this message translates to:
  /// **'Sortiere zwölf Fundstücke ohne Fehler ein.'**
  String get abzeichen_ablage_text;

  /// Gelöstes Kapitel als Bild verschicken
  ///
  /// In de, this message translates to:
  /// **'Als Bild teilen'**
  String get postkarte_teilen;

  /// Aufschrift auf dem Bild
  ///
  /// In de, this message translates to:
  /// **'Kapitel {nr} gelöst'**
  String postkarte_geloest(int nr);

  /// Seite mit allen Entscheidungen der Geschichte
  ///
  /// In de, this message translates to:
  /// **'Weggabelungen'**
  String get wege_titel;

  /// No description provided for @wege_leer.
  ///
  /// In de, this message translates to:
  /// **'Sobald du ein Kapitel gelöst hast, siehst du hier, wie du dich entschieden hast.'**
  String get wege_leer;

  /// No description provided for @wege_zahl.
  ///
  /// In de, this message translates to:
  /// **'{da} von {alle} Wegen gegangen'**
  String wege_zahl(int da, int alle);

  /// Steht an der Antwort, die gilt
  ///
  /// In de, this message translates to:
  /// **'Dein Weg'**
  String get wege_deiner;

  /// Steht an einer Antwort aus einem früheren Durchgang
  ///
  /// In de, this message translates to:
  /// **'Auch schon gegangen'**
  String get wege_frueher;

  /// No description provided for @wege_nie.
  ///
  /// In de, this message translates to:
  /// **'Nicht gegangen'**
  String get wege_nie;

  /// Knopf: das Kapitel ab dieser Entscheidung neu spielen
  ///
  /// In de, this message translates to:
  /// **'Diesen Weg gehen'**
  String get wege_abbiegen;

  /// No description provided for @wege_nachlesen.
  ///
  /// In de, this message translates to:
  /// **'Nachlesen, was dann geschah'**
  String get wege_nachlesen;

  /// Die Entscheidung kommt in einem späteren Kapitel wieder vor
  ///
  /// In de, this message translates to:
  /// **'Das wirkt noch nach.'**
  String get wege_wirkt;

  /// Eine oder mehrere Nummern
  ///
  /// In de, this message translates to:
  /// **'Wieder aufgetaucht in Kapitel {kapitel}.'**
  String wege_kam_wieder(String kapitel);

  /// No description provided for @wege_dunkel.
  ///
  /// In de, this message translates to:
  /// **'Hier liegt noch eine Weggabelung. Auf deinem Weg bist du nicht an ihr vorbeigekommen.'**
  String get wege_dunkel;

  /// Name vor einer eigenen Zeile
  ///
  /// In de, this message translates to:
  /// **'Du'**
  String get wege_du;

  /// No description provided for @wege_frage.
  ///
  /// In de, this message translates to:
  /// **'Hier noch einmal abbiegen?'**
  String get wege_frage;

  /// No description provided for @wege_frage_text.
  ///
  /// In de, this message translates to:
  /// **'Das Kapitel geht ab dieser Entscheidung weiter. Sterne, Siegel und Fundstücke behältst du. Für die weitere Geschichte zählt, wie du dich jetzt entscheidest.'**
  String get wege_frage_text;

  /// No description provided for @wege_frage_angefangen.
  ///
  /// In de, this message translates to:
  /// **'Du hast dieses Kapitel gerade noch einmal angefangen. Dieser Durchgang geht dabei verloren.'**
  String get wege_frage_angefangen;

  /// No description provided for @wege_ja.
  ///
  /// In de, this message translates to:
  /// **'Abbiegen'**
  String get wege_ja;

  /// Knopf unter dem Foto eines gelösten Kapitels
  ///
  /// In de, this message translates to:
  /// **'Deine Wege'**
  String get wege_knopf;

  /// No description provided for @abzeichen_kreuzung.
  ///
  /// In de, this message translates to:
  /// **'Beide Wege'**
  String get abzeichen_kreuzung;

  /// No description provided for @abzeichen_kreuzung_text.
  ///
  /// In de, this message translates to:
  /// **'Geh an zehn Weggabelungen mehr als einen Weg.'**
  String get abzeichen_kreuzung_text;

  /// Spiel: ein Gesicht aus vier Papierstreifen zusammensetzen
  ///
  /// In de, this message translates to:
  /// **'Phantombild'**
  String get phantom_titel;

  /// No description provided for @phantom_frage.
  ///
  /// In de, this message translates to:
  /// **'Wie sah {name} aus?'**
  String phantom_frage(String name);

  /// No description provided for @phantom_text.
  ///
  /// In de, this message translates to:
  /// **'Schieb die Streifen, bis das Gesicht stimmt.'**
  String get phantom_text;

  /// Knopf: das zusammengesetzte Gesicht prüfen
  ///
  /// In de, this message translates to:
  /// **'So war das Gesicht'**
  String get phantom_pruefen;

  /// Knopf: zeigt das Gesicht einen Augenblick, kostet einen Punkt
  ///
  /// In de, this message translates to:
  /// **'Spicken kostet einen Streifen'**
  String get phantom_blick;

  /// No description provided for @phantom_geblickt.
  ///
  /// In de, this message translates to:
  /// **'Schon gespickt'**
  String get phantom_geblickt;

  /// No description provided for @phantom_treffer.
  ///
  /// In de, this message translates to:
  /// **'{n} von 4 Streifen richtig'**
  String phantom_treffer(int n);

  /// No description provided for @phantom_weiter.
  ///
  /// In de, this message translates to:
  /// **'Nächstes Gesicht'**
  String get phantom_weiter;

  /// No description provided for @phantom_auswerten.
  ///
  /// In de, this message translates to:
  /// **'Zur Auswertung'**
  String get phantom_auswerten;

  /// No description provided for @phantom_ergebnis.
  ///
  /// In de, this message translates to:
  /// **'{n} von {von} Streifen'**
  String phantom_ergebnis(int n, int von);

  /// No description provided for @phantom_gut.
  ///
  /// In de, this message translates to:
  /// **'Kein Streifen lag daneben. Dieses Auge entgeht man nicht.'**
  String get phantom_gut;

  /// No description provided for @phantom_mittel.
  ///
  /// In de, this message translates to:
  /// **'Die meisten hättest du auf der Straße wiedererkannt.'**
  String get phantom_mittel;

  /// No description provided for @phantom_schlecht.
  ///
  /// In de, this message translates to:
  /// **'Mit diesen Bildern sucht die halbe Stadt nach Leuten, die es nicht gibt.'**
  String get phantom_schlecht;

  /// No description provided for @phantom_beste.
  ///
  /// In de, this message translates to:
  /// **'Deine beste Runde: {n}.'**
  String phantom_beste(int n);

  /// No description provided for @phantom_dein.
  ///
  /// In de, this message translates to:
  /// **'Dein Bild'**
  String get phantom_dein;

  /// No description provided for @phantom_echt.
  ///
  /// In de, this message translates to:
  /// **'Das Gesicht'**
  String get phantom_echt;

  /// No description provided for @phantom_nochmal.
  ///
  /// In de, this message translates to:
  /// **'Noch fünf Gesichter'**
  String get phantom_nochmal;

  /// No description provided for @phantom_kartei.
  ///
  /// In de, this message translates to:
  /// **'Zurück zur Kartei'**
  String get phantom_kartei;

  /// No description provided for @phantom_wenig.
  ///
  /// In de, this message translates to:
  /// **'Dafür musst du erst mehr Leute kennenlernen.'**
  String get phantom_wenig;

  /// Für Bildschirmleser
  ///
  /// In de, this message translates to:
  /// **'Streifen {i} von 4, Bild {n} von {von}'**
  String phantom_streifen(int i, int n, int von);

  /// Für Bildschirmleser: Streifen weiterschieben
  ///
  /// In de, this message translates to:
  /// **'Nächstes Bild'**
  String get phantom_vor;

  /// Für Bildschirmleser: Streifen zurückschieben
  ///
  /// In de, this message translates to:
  /// **'Voriges Bild'**
  String get phantom_rueck;

  /// No description provided for @abzeichen_phantom.
  ///
  /// In de, this message translates to:
  /// **'Gutes Auge'**
  String get abzeichen_phantom;

  /// No description provided for @abzeichen_phantom_text.
  ///
  /// In de, this message translates to:
  /// **'Setze in einer Runde alle fünf Gesichter richtig zusammen.'**
  String get abzeichen_phantom_text;

  /// Zeile im Profil, nur auf Android
  ///
  /// In de, this message translates to:
  /// **'Mordakte im Play Store bewerten'**
  String get bewertung_weg;

  /// Verhandlung nach einer gelösten Akte
  ///
  /// In de, this message translates to:
  /// **'Vor Gericht'**
  String get gericht_titel;

  /// Verhandlung nach einer gelösten Akte
  ///
  /// In de, this message translates to:
  /// **'{n}. Satz von {von}'**
  String gericht_punkt(int n, int von);

  /// Verhandlung nach einer gelösten Akte
  ///
  /// In de, this message translates to:
  /// **'Hier wurde abgeschnitten.'**
  String get gericht_schnitt;

  /// Verhandlung nach einer gelösten Akte
  ///
  /// In de, this message translates to:
  /// **'Welcher Beweis bringt die andere Hälfte zurück?'**
  String get gericht_aufgabe;

  /// Verhandlung nach einer gelösten Akte
  ///
  /// In de, this message translates to:
  /// **'Vorlegen'**
  String get gericht_vorlegen;

  /// Verhandlung nach einer gelösten Akte
  ///
  /// In de, this message translates to:
  /// **'Das Gericht geht zum nächsten Punkt über.'**
  String get gericht_weitergeht;

  /// Verhandlung nach einer gelösten Akte
  ///
  /// In de, this message translates to:
  /// **'Glaubt, was man anfassen kann.'**
  String get gericht_traut_ding;

  /// Verhandlung nach einer gelösten Akte
  ///
  /// In de, this message translates to:
  /// **'Glaubt, was Menschen sagen.'**
  String get gericht_traut_aussage;

  /// Verhandlung nach einer gelösten Akte
  ///
  /// In de, this message translates to:
  /// **'Glaubt, was geschrieben steht.'**
  String get gericht_traut_schrift;

  /// Verhandlung nach einer gelösten Akte
  ///
  /// In de, this message translates to:
  /// **'Glaubt, was zusammenpasst.'**
  String get gericht_traut_gedanke;

  /// Verhandlung nach einer gelösten Akte
  ///
  /// In de, this message translates to:
  /// **'{name} sieht dich an.'**
  String gericht_gewonnen(String name);

  /// Verhandlung nach einer gelösten Akte
  ///
  /// In de, this message translates to:
  /// **'{name} sieht wieder weg.'**
  String gericht_verloren(String name);

  /// Verhandlung nach einer gelösten Akte
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{Einen Zeugen darfst du noch aufrufen.} other{Du darfst noch {n} Zeugen aufrufen.}}'**
  String gericht_zeugen(int n);

  /// Verhandlung nach einer gelösten Akte
  ///
  /// In de, this message translates to:
  /// **'Du hast eine Frage.'**
  String get gericht_frage;

  /// Verhandlung nach einer gelösten Akte
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{Noch ein Satz.} other{Noch {n} Sätze.}}'**
  String gericht_saetze(int n);

  /// Verhandlung nach einer gelösten Akte
  ///
  /// In de, this message translates to:
  /// **'{n} von 12 Stühlen'**
  String gericht_stuehle(int n);

  /// Verhandlung nach einer gelösten Akte
  ///
  /// In de, this message translates to:
  /// **'Bisher am weitesten: {n} von 12.'**
  String gericht_beste(int n);

  /// Verhandlung nach einer gelösten Akte
  ///
  /// In de, this message translates to:
  /// **'{name}, {stand, select, ja{überzeugt} other{noch nicht überzeugt}}'**
  String gericht_stuhl(String name, String stand);

  /// Verhandlung nach einer gelösten Akte
  ///
  /// In de, this message translates to:
  /// **'Noch einmal verhandeln'**
  String get gericht_nochmal;

  /// Verhandlung nach einer gelösten Akte
  ///
  /// In de, this message translates to:
  /// **'Zurück zur Geschichte'**
  String get gericht_zurueck;

  /// Verhandlung nach einer gelösten Akte
  ///
  /// In de, this message translates to:
  /// **'Vorladung'**
  String get gericht_vorladung;

  /// Verhandlung nach einer gelösten Akte
  ///
  /// In de, this message translates to:
  /// **'Der Fall ist gelöst. Jetzt müssen zwölf Leute den ganzen Satz hören.'**
  String get gericht_vorladung_text;

  /// Verhandlung nach einer gelösten Akte
  ///
  /// In de, this message translates to:
  /// **'Den Saal betreten'**
  String get gericht_betreten;

  /// Verhandlung nach einer gelösten Akte
  ///
  /// In de, this message translates to:
  /// **'Weiter verhandeln'**
  String get gericht_weiter;

  /// Verhandlung nach einer gelösten Akte
  ///
  /// In de, this message translates to:
  /// **'Hier ist noch nichts zu verhandeln.'**
  String get gericht_zu;

  /// Verhandlung nach einer gelösten Akte
  ///
  /// In de, this message translates to:
  /// **'Zwölf Stühle'**
  String get abzeichen_gericht;

  /// Verhandlung nach einer gelösten Akte
  ///
  /// In de, this message translates to:
  /// **'Überzeuge vor Gericht alle zwölf.'**
  String get abzeichen_gericht_text;

  /// Zusatz nach den Regeln, wenn mehrere gemeinsam verhandeln.
  ///
  /// In de, this message translates to:
  /// **'Heute sitzt ihr zusammen auf der Bank, und jeder hat andere Beweise in der Hand. Redet miteinander. Vielleicht hält jemand anderes genau die Hälfte, die dir fehlt.'**
  String get gericht_verteilt;

  /// Warnung an Gäste, bevor sie den Saal betreten.
  ///
  /// In de, this message translates to:
  /// **'Hier kommt heraus, wer es war. Diese Akte hast du selbst noch nicht gelöst.'**
  String get gericht_verraet;

  /// Knopf unter der Warnung.
  ///
  /// In de, this message translates to:
  /// **'Trotzdem hinein'**
  String get gericht_trotzdem;

  /// Knopf unter der Warnung, führt zurück zur Runde.
  ///
  /// In de, this message translates to:
  /// **'Draußen warten'**
  String get gericht_draussen;

  /// Die anderen lesen noch, solange kann niemand weiterspielen.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{{namen} hört noch zu.} other{{namen} hören noch zu.}}'**
  String gericht_hoert_zu(int n, String namen);

  /// Bei Zeugen und Schlusswort, wenn mehrere verhandeln.
  ///
  /// In de, this message translates to:
  /// **'Du bist dran.'**
  String get gericht_du_dran;

  /// Wer nicht dran ist, zeigt auf eine Antwort.
  ///
  /// In de, this message translates to:
  /// **'{name} ist dran. Tipp an, was du nehmen würdest.'**
  String gericht_dran(String name);

  /// Überschrift über dem Beweis, den jemand hochhält.
  ///
  /// In de, this message translates to:
  /// **'{name} zeigt dir etwas'**
  String gericht_zeigt(String name);

  /// Antwort auf einen hochgehaltenen Beweis.
  ///
  /// In de, this message translates to:
  /// **'Passt'**
  String get gericht_passt;

  /// Antwort auf einen hochgehaltenen Beweis.
  ///
  /// In de, this message translates to:
  /// **'Passt nicht'**
  String get gericht_passt_nicht;

  /// Aufgabe unter dem halben Satz, wenn mehrere verhandeln.
  ///
  /// In de, this message translates to:
  /// **'Wer von euch hat den Beweis, der die andere Hälfte zurückbringt? Tipp eine Karte an, dann sehen sie alle.'**
  String get gericht_aufgabe_runde;

  /// Kurze Nachricht, wenn jemand anderes einen Beweis vorlegt.
  ///
  /// In de, this message translates to:
  /// **'{name} legt vor: {text}'**
  String gericht_legt(String name, String text);

  /// Kurze Nachricht, wenn jemand anderes einen Zeugen aufruft.
  ///
  /// In de, this message translates to:
  /// **'{name} ruft auf: {text}'**
  String gericht_ruft(String name, String text);

  /// Knopf nach dem Urteil, wenn mehrere verhandelt haben.
  ///
  /// In de, this message translates to:
  /// **'Zurück zur Runde'**
  String get gericht_zur_runde;

  /// Für Vorleser: was jemand gerade zeigt.
  ///
  /// In de, this message translates to:
  /// **'{name} hält hoch: {text}'**
  String gericht_haelt(String name, String text);

  /// Überschrift über den Verhandlungen in der Auswahl des Gastgebers.
  ///
  /// In de, this message translates to:
  /// **'Oder zusammen vor Gericht'**
  String get gemeinsam_gericht;

  /// Steht über den Verhandlungen in der Auswahl des Gastgebers.
  ///
  /// In de, this message translates to:
  /// **'Die Akte ist gelöst, jetzt müssen zwölf Geschworene überzeugt werden. Jeder von euch hält einen Teil der Beweise in der Hand.'**
  String get gemeinsam_gericht_text;

  /// Wie gericht_zeugen, wenn mehrere gemeinsam verhandeln.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{Einen Zeugen dürft ihr noch aufrufen.} other{Ihr dürft noch {n} Zeugen aufrufen.}}'**
  String gericht_zeugen_runde(int n);

  /// Wie gericht_frage, wenn mehrere gemeinsam verhandeln.
  ///
  /// In de, this message translates to:
  /// **'Ihr habt eine Frage.'**
  String get gericht_frage_runde;

  /// Name der Spielart: kurze Rätselnächte in einem aufgeschnittenen Puppenhaus
  ///
  /// In de, this message translates to:
  /// **'Das Puppenhaus'**
  String get phaus_titel;

  /// Startseite: kleine Zeile über dem Titel des Puppenhauses
  ///
  /// In de, this message translates to:
  /// **'Kurze Rätsel für zwischendurch, allein'**
  String get phaus_marke;

  /// Startseite: Knopf, öffnet die nächste ungelöste Nacht
  ///
  /// In de, this message translates to:
  /// **'Losknobeln'**
  String get phaus_beginnen;

  /// Startseite: Knopf zur Übersicht
  ///
  /// In de, this message translates to:
  /// **'Alle Häuser'**
  String get phaus_alle;

  /// Startseite: bisher gelöste Nächte
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{1 Nacht gelöst} other{{n} Nächte gelöst}}'**
  String phaus_stand(int n);

  /// Übersicht: Knopf zur Runde für zwei bis vier
  ///
  /// In de, this message translates to:
  /// **'Zu mehreren'**
  String get phaus_zu_mehreren;

  /// Spiel zu mehreren im Puppenhaus
  ///
  /// In de, this message translates to:
  /// **'Reihum der Dieb'**
  String get phaus_runde_titel;

  /// Erklärung in der Runde
  ///
  /// In de, this message translates to:
  /// **'Alle planen zugleich eine Nacht. Dann knobelt ihr sie nacheinander, und wer sie geplant hat, sieht zu.'**
  String get phaus_runde_text;

  /// Knopf des Gastgebers
  ///
  /// In de, this message translates to:
  /// **'Ins Puppenhaus'**
  String get phaus_runde_los;

  /// Planen zu mehreren: fertig
  ///
  /// In de, this message translates to:
  /// **'Den anderen vorsetzen'**
  String get phaus_runde_abgeben;

  /// Wer noch plant
  ///
  /// In de, this message translates to:
  /// **'Noch unterwegs: {namen}'**
  String phaus_runde_unterwegs(String namen);

  /// Knopf: ohne die anderen anfangen
  ///
  /// In de, this message translates to:
  /// **'Nicht länger warten'**
  String get phaus_runde_ohne;

  /// Titel beim Knobeln
  ///
  /// In de, this message translates to:
  /// **'Die Nacht von {name}'**
  String phaus_runde_nacht(String name);

  /// Titel beim Zusehen
  ///
  /// In de, this message translates to:
  /// **'Deine Nacht'**
  String get phaus_runde_deine;

  /// Zusehen
  ///
  /// In de, this message translates to:
  /// **'Die anderen knobeln an deiner Nacht. Jeder falsche Verdacht ist ein Punkt für dich.'**
  String get phaus_runde_zusehen;

  /// Zeile hinter dem Namen
  ///
  /// In de, this message translates to:
  /// **'knobelt'**
  String get phaus_runde_knobelt;

  /// Zeile hinter dem Namen: gelöst
  ///
  /// In de, this message translates to:
  /// **'hat dich durchschaut'**
  String get phaus_runde_durchschaut;

  /// Wen jemand zu Unrecht beschuldigt hat
  ///
  /// In de, this message translates to:
  /// **'Falscher Verdacht: {puppen}'**
  String phaus_runde_verdacht(String puppen);

  /// Die Uhr läuft, seit jemand gelöst hat; ich ist ja, wenn man es selbst war
  ///
  /// In de, this message translates to:
  /// **'{ich, select, ja{Du hast es} other{{name} hat es}}! Noch {n} Sekunden.'**
  String phaus_runde_zeit(String ich, String name, int n);

  /// Unter der Auflösung
  ///
  /// In de, this message translates to:
  /// **'Noch am Knobeln: {namen}'**
  String phaus_runde_warte(String namen);

  /// Zwischenstand: wer noch nicht weiter will
  ///
  /// In de, this message translates to:
  /// **'Es fehlt noch: {namen}'**
  String phaus_runde_bereit(String namen);

  /// Nach jeder Nacht
  ///
  /// In de, this message translates to:
  /// **'Zwischenstand'**
  String get phaus_runde_stand;

  /// Punkte
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{1 Punkt} other{{n} Punkte}}'**
  String phaus_runde_punkte(int n);

  /// Knopf im Zwischenstand
  ///
  /// In de, this message translates to:
  /// **'Weiter'**
  String get phaus_runde_weiter;

  /// Siegerehrung
  ///
  /// In de, this message translates to:
  /// **'{name} gewinnt!'**
  String phaus_runde_gewinnt(String name);

  /// Siegerehrung
  ///
  /// In de, this message translates to:
  /// **'Du gewinnst!'**
  String get phaus_runde_du_gewinnst;

  /// Siegerehrung
  ///
  /// In de, this message translates to:
  /// **'Gleichstand!'**
  String get phaus_runde_gleich;

  /// Knopf des Gastgebers
  ///
  /// In de, this message translates to:
  /// **'Noch eine Runde'**
  String get phaus_runde_nochmal;

  /// Zeile hinter dem Namen: Zeit war um
  ///
  /// In de, this message translates to:
  /// **'nicht gelöst'**
  String get phaus_runde_zeit_um;

  /// Abzeichen fürs Puppenhaus
  ///
  /// In de, this message translates to:
  /// **'Puppenspiel'**
  String get abzeichen_puppen;

  /// Abzeichen fürs Puppenhaus
  ///
  /// In de, this message translates to:
  /// **'Löse im Puppenhaus zehn Nächte.'**
  String get abzeichen_puppen_text;

  /// Abzeichen fürs Puppenhaus
  ///
  /// In de, this message translates to:
  /// **'Alle Lampen an'**
  String get abzeichen_zimmer;

  /// Abzeichen fürs Puppenhaus
  ///
  /// In de, this message translates to:
  /// **'Löse alle Nächte in allen sechs Häusern.'**
  String get abzeichen_zimmer_text;

  /// Abzeichen fürs Puppenhaus
  ///
  /// In de, this message translates to:
  /// **'Lichterkette'**
  String get abzeichen_lichter;

  /// Abzeichen fürs Puppenhaus
  ///
  /// In de, this message translates to:
  /// **'Löse an sieben Tagen hintereinander die Nacht des Tages.'**
  String get abzeichen_lichter_text;

  /// Abzeichen fürs Puppenhaus
  ///
  /// In de, this message translates to:
  /// **'Dieb unter Freunden'**
  String get abzeichen_reihum;

  /// Abzeichen fürs Puppenhaus
  ///
  /// In de, this message translates to:
  /// **'Spiel „Reihum der Dieb“ mit anderen bis zum Ende.'**
  String get abzeichen_reihum_text;

  /// Abzeichen für dein Büro
  ///
  /// In de, this message translates to:
  /// **'Volles Haus'**
  String get abzeichen_gaeste;

  /// Abzeichen für dein Büro
  ///
  /// In de, this message translates to:
  /// **'Empfang fünfundzwanzig Besuche in deinem Büro.'**
  String get abzeichen_gaeste_text;

  /// Abzeichen für dein Büro
  ///
  /// In de, this message translates to:
  /// **'Wunschlos glücklich'**
  String get abzeichen_wunschlos;

  /// Abzeichen für dein Büro
  ///
  /// In de, this message translates to:
  /// **'Erfüll den Leuten in deinem Büro zwölf Wünsche.'**
  String get abzeichen_wunschlos_text;

  /// Puppenhaus: jeden Tag eine Nacht, Überschrift
  ///
  /// In de, this message translates to:
  /// **'Nacht des Tages'**
  String get phaus_tag_titel;

  /// Unter der Überschrift
  ///
  /// In de, this message translates to:
  /// **'Jeden Tag eine neue, für alle dieselbe. Montags leicht, sonntags gemein.'**
  String get phaus_tag_text;

  /// Knopf
  ///
  /// In de, this message translates to:
  /// **'Heute lösen'**
  String get phaus_tag_los;

  /// Statt des Knopfs, wenn die Nacht gelöst ist
  ///
  /// In de, this message translates to:
  /// **'Für heute gelöst. Um Mitternacht geht das nächste Fenster auf.'**
  String get phaus_tag_fertig;

  /// Wie viele Tage hintereinander gelöst sind
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{1 Nacht} other{{n} Nächte}} in Folge'**
  String phaus_tag_serie(int n);

  /// Vorgelesen bei Fenstern, die noch kommen
  ///
  /// In de, this message translates to:
  /// **'noch zu'**
  String get phaus_tag_zu;

  /// Knopf nach der Lösung
  ///
  /// In de, this message translates to:
  /// **'Ergebnis verschicken'**
  String get phaus_tag_teilen;

  /// Wird mit einem Link verschickt; sterne sind drei Sternzeichen
  ///
  /// In de, this message translates to:
  /// **'Mordakte, das Puppenhaus vom {datum}: {sterne} Findest du heraus, wer lügt?'**
  String phaus_tag_teilen_text(String datum, String sterne);

  /// Knopf nach der Lösung
  ///
  /// In de, this message translates to:
  /// **'Zum Kalender'**
  String get phaus_tag_kalender;

  /// Pfeil im Kalender
  ///
  /// In de, this message translates to:
  /// **'Voriger Monat'**
  String get phaus_monat_davor;

  /// Pfeil im Kalender
  ///
  /// In de, this message translates to:
  /// **'Nächster Monat'**
  String get phaus_monat_danach;

  /// Untertitel der Übersicht
  ///
  /// In de, this message translates to:
  /// **'Eine Puppe hat etwas mitgenommen. Alle erzählen von ihrem Abend, und eine lügt.'**
  String get phaus_unter;

  /// Vier Uhrzeiten, durch Kommas getrennt; sie stehen in Sätzen wie „Um acht war ich …“
  ///
  /// In de, this message translates to:
  /// **'acht,neun,zehn,elf'**
  String get phaus_stunden;

  /// Nummer eines Rätsels
  ///
  /// In de, this message translates to:
  /// **'Nacht {n}'**
  String phaus_nacht(int n);

  /// Der Auftrag. Beispiel: Um neun ist die Teedose aus dem Salon verschwunden.
  ///
  /// In de, this message translates to:
  /// **'Um {zeit} ist {ding} {woher} verschwunden. Da war nur eine Puppe im Zimmer.'**
  String phaus_tat(String zeit, String ding, String woher);

  /// Der Auftrag, wenn zwei Uhrzeiten infrage kommen
  ///
  /// In de, this message translates to:
  /// **'Um {a} oder um {b} ist {ding} {woher} verschwunden. Da war nur eine Puppe im Zimmer.'**
  String phaus_tat_zwei(String a, String b, String ding, String woher);

  /// Eine Puppe sagt aus. {wo} ist „in der Küche“ oder „auf der Bühne“.
  ///
  /// In de, this message translates to:
  /// **'Um {zeit} war ich {wo}.'**
  String phaus_war(String zeit, String wo);

  /// Eine Puppe sagt aus
  ///
  /// In de, this message translates to:
  /// **'Um {zeit} war {wer} bei mir.'**
  String phaus_mit(String zeit, String wer);

  /// Eine Puppe sagt aus
  ///
  /// In de, this message translates to:
  /// **'Um {zeit} war ich ganz allein.'**
  String phaus_allein(String zeit);

  /// Eine Puppe sagt aus
  ///
  /// In de, this message translates to:
  /// **'Um {zeit} waren wir {n, select, 3{zu dritt} 4{zu viert} 5{zu fünft} other{alle beisammen}}.'**
  String phaus_zahl(String zeit, String n);

  /// Eine Puppe sagt aus
  ///
  /// In de, this message translates to:
  /// **'Den ganzen Abend war ich nie {wo}.'**
  String phaus_nie(String wo);

  /// Eine Puppe sagt aus
  ///
  /// In de, this message translates to:
  /// **'Von {von} bis {bis} habe ich mich nicht vom Fleck gerührt.'**
  String phaus_blieb(String von, String bis);

  /// Eine Puppe sagt aus
  ///
  /// In de, this message translates to:
  /// **'Um {zeit} war {wer} bei mir {wo}.'**
  String phaus_sah(String zeit, String wer, String wo);

  /// Eine Spur
  ///
  /// In de, this message translates to:
  /// **'Um {zeit} war niemand {wo}.'**
  String phaus_leer(String zeit, String wo);

  /// Eine Spur
  ///
  /// In de, this message translates to:
  /// **'Um {zeit} {n, select, 1{war genau eine Puppe} 2{waren genau zwei Puppen} 3{waren genau drei Puppen} 4{waren genau vier Puppen} other{waren genau fünf Puppen}} {wo}.'**
  String phaus_tassen(String zeit, String n, String wo);

  /// Eine Spur. {woher} ist „aus der Küche“.
  ///
  /// In de, this message translates to:
  /// **'Wer es war, kam geradewegs {woher}.'**
  String phaus_kam(String woher);

  /// Eine Spur
  ///
  /// In de, this message translates to:
  /// **'Wer es war, stand eine Stunde später {wo}.'**
  String phaus_ging(String wo);

  /// Eine Spur, zwei Zimmer nebeneinander
  ///
  /// In de, this message translates to:
  /// **'Zwischen {a} und {b} klemmt heute die Tür.'**
  String phaus_zu_tuer(String a, String b);

  /// Eine Spur, zwei Zimmer übereinander
  ///
  /// In de, this message translates to:
  /// **'Zwischen {a} und {b} fehlt heute die Leiter.'**
  String phaus_zu_leiter(String a, String b);

  /// Überschrift über den Spuren, die immer stimmen
  ///
  /// In de, this message translates to:
  /// **'Spuren'**
  String get phaus_spuren;

  /// Knopf: jemanden beschuldigen
  ///
  /// In de, this message translates to:
  /// **'Wer war’s?'**
  String get phaus_wer;

  /// Auftrag nach dem Knopf „Wer war’s?“
  ///
  /// In de, this message translates to:
  /// **'Tipp die Puppe an, die es war.'**
  String get phaus_wer_text;

  /// Knopf
  ///
  /// In de, this message translates to:
  /// **'Ein Tipp'**
  String get phaus_tipp;

  /// Überschrift nach einem falschen Verdacht oder einem Tipp
  ///
  /// In de, this message translates to:
  /// **'{name} kann es nicht gewesen sein'**
  String phaus_nicht(String name);

  /// Erklärung, darunter stehen die Sätze
  ///
  /// In de, this message translates to:
  /// **'Eine Stunde reicht nur bis ins nächste Zimmer. Zusammen mit {n, plural, =1{diesem Satz} other{diesen Sätzen}} geht es nicht auf:'**
  String phaus_nicht_text(int n);

  /// Knopf
  ///
  /// In de, this message translates to:
  /// **'Weiter knobeln'**
  String get phaus_weiter_knobeln;

  /// Überschrift bei der Auflösung
  ///
  /// In de, this message translates to:
  /// **'{name} war’s!'**
  String phaus_war_es(String name);

  /// Über den Sätzen der überführten Puppe
  ///
  /// In de, this message translates to:
  /// **'Gelogen war:'**
  String get phaus_gelogen;

  /// Auflösung
  ///
  /// In de, this message translates to:
  /// **'In Wahrheit stand {name} um {zeit} {wo}, und niemand sah hin.'**
  String phaus_wahrheit(String name, String zeit, String wo);

  /// Knopf
  ///
  /// In de, this message translates to:
  /// **'Nächste Nacht'**
  String get phaus_naechste;

  /// Knopf: spielt den Abend im Haus noch einmal ab
  ///
  /// In de, this message translates to:
  /// **'Noch einmal ansehen'**
  String get phaus_noch_einmal;

  /// Knopf
  ///
  /// In de, this message translates to:
  /// **'Zum Puppenhaus'**
  String get phaus_zurueck;

  /// Hinweis unter dem Haus, wenn eine Puppe zwei Türen auf einmal nehmen müsste
  ///
  /// In de, this message translates to:
  /// **'{name} schafft den Weg zwischen {von} und {bis} nicht.'**
  String phaus_zu_weit(String name, String von, String bis);

  /// Knopf an einer Aussage: durchstreichen
  ///
  /// In de, this message translates to:
  /// **'Das glaube ich nicht'**
  String get phaus_glaub_nicht;

  /// Knopf an einer durchgestrichenen Aussage
  ///
  /// In de, this message translates to:
  /// **'Das glaube ich doch'**
  String get phaus_glaub_doch;

  /// Bildschirmleser: Diese Puppe steht noch in keinem Zimmer
  ///
  /// In de, this message translates to:
  /// **'Wartet noch'**
  String get phaus_kiste;

  /// Erste Nacht, erster Schritt
  ///
  /// In de, this message translates to:
  /// **'Tipp einen Satz an. Dann stellt sich die Puppe von selbst dorthin.'**
  String get phaus_lern_1;

  /// Erste Nacht, zweiter Schritt
  ///
  /// In de, this message translates to:
  /// **'Die Uhren zeigen die Stunde. In einer Stunde kommt jede Puppe höchstens ein Zimmer weiter.'**
  String get phaus_lern_2;

  /// Erste Nacht, dritter Schritt
  ///
  /// In de, this message translates to:
  /// **'Wer kann zur Tatzeit im Zimmer gewesen sein? Zieh die Puppen und probier es aus.'**
  String get phaus_lern_3;

  /// Knopf und Überschrift der Regeln
  ///
  /// In de, this message translates to:
  /// **'So geht’s'**
  String get phaus_regeln;

  /// Regel
  ///
  /// In de, this message translates to:
  /// **'Eine Puppe lügt, und zwar nur über den Augenblick, in dem sie allein im Zimmer war und zugegriffen hat. Alles andere stimmt.'**
  String get phaus_regel_1;

  /// Regel
  ///
  /// In de, this message translates to:
  /// **'Von einer Stunde zur nächsten bleibt jede Puppe stehen oder geht ein Zimmer weiter, durch eine Tür oder über eine Leiter.'**
  String get phaus_regel_2;

  /// Regel
  ///
  /// In de, this message translates to:
  /// **'Zieh die Puppen in die Zimmer, für jede Stunde einzeln. Grün heißt, der Satz passt. Rot heißt, da stimmt etwas nicht.'**
  String get phaus_regel_3;

  /// Regel
  ///
  /// In de, this message translates to:
  /// **'Spuren stimmen immer. Es gibt genau eine Puppe, bei der alles aufgeht.'**
  String get phaus_regel_4;

  /// Gesperrtes Haus in der Übersicht
  ///
  /// In de, this message translates to:
  /// **'Öffnet nach {n, plural, =1{einer weiteren Nacht} other{{n} weiteren Nächten}} in „{haus}“.'**
  String phaus_offen_ab(int n, String haus);

  /// Fortschritt je Haus
  ///
  /// In de, this message translates to:
  /// **'{n} von {alle} Nächten gelöst'**
  String phaus_geloest(int n, int alle);

  /// Knopf: eine zufällige Nacht
  ///
  /// In de, this message translates to:
  /// **'Eine neue Nacht würfeln'**
  String get phaus_endlos;

  /// Titel einer zufälligen Nacht
  ///
  /// In de, this message translates to:
  /// **'Gewürfelte Nacht'**
  String get phaus_gewuerfelt;

  /// Knopf und Titel: selbst eine Nacht planen und verschicken
  ///
  /// In de, this message translates to:
  /// **'Du bist der Dieb'**
  String get phaus_planen;

  /// Erklärung zum Knopf
  ///
  /// In de, this message translates to:
  /// **'Schleich dich zum Fundstück, denk dir eine Ausrede aus und lass deine Freunde knobeln.'**
  String get phaus_planen_text;

  /// Titel einer Nacht, die jemand geschickt hat
  ///
  /// In de, this message translates to:
  /// **'Eine Nacht für dich'**
  String get phaus_geschickt;

  /// Fehler bei einer geschickten Nacht
  ///
  /// In de, this message translates to:
  /// **'Diese Nacht lässt sich nicht öffnen. Vielleicht fehlt ein Stück der Adresse.'**
  String get phaus_kaputt;

  /// Planen, erster Schritt
  ///
  /// In de, this message translates to:
  /// **'Wo soll es passieren?'**
  String get phaus_plan_haus;

  /// Planen: ein Zimmer antippen
  ///
  /// In de, this message translates to:
  /// **'Um {zeit}: Wohin gehst du?'**
  String phaus_plan_weg(String zeit);

  /// Planen: das Ziel. {ding} steht am Satzanfang, z. B. „Die Teedose“.
  ///
  /// In de, this message translates to:
  /// **'Du bist {name}. {ding} wartet {wo}. Sei dort einmal ganz allein.'**
  String phaus_plan_start(String name, String ding, String wo);

  /// Knopf beim Planen
  ///
  /// In de, this message translates to:
  /// **'Einen Schritt zurück'**
  String get phaus_plan_zurueck;

  /// Knopf beim Planen: die übrigen Puppen gehen andere Wege
  ///
  /// In de, this message translates to:
  /// **'Andere Gäste'**
  String get phaus_plan_neu;

  /// Planen: Ziel verfehlt
  ///
  /// In de, this message translates to:
  /// **'Du warst nie allein {wo}. Geh einen Schritt zurück und versuch es anders.'**
  String phaus_plan_nie_allein(String wo);

  /// Planen: ein Zimmer als Ausrede antippen
  ///
  /// In de, this message translates to:
  /// **'Um {zeit} hast du zugegriffen. Wo willst du gewesen sein?'**
  String phaus_plan_ausrede(String zeit);

  /// Planen: nicht eindeutig lösbar
  ///
  /// In de, this message translates to:
  /// **'Mit dieser Ausrede könnte es auch jemand anderes gewesen sein. Nimm eine andere.'**
  String get phaus_plan_schlecht;

  /// Planen: letzter Schritt
  ///
  /// In de, this message translates to:
  /// **'Deine Nacht steht'**
  String get phaus_plan_fertig;

  /// Planen: Einschätzung von eins bis vier
  ///
  /// In de, this message translates to:
  /// **'So knifflig ist sie: {n, select, 1{ein Kinderspiel} 2{ganz ordentlich} 3{ziemlich verzwickt} other{gemein}}'**
  String phaus_plan_stufe(String n);

  /// Knopf: dieselbe Nacht mit anderen Aussagen
  ///
  /// In de, this message translates to:
  /// **'Anders erzählen lassen'**
  String get phaus_plan_mischen;

  /// Knopf
  ///
  /// In de, this message translates to:
  /// **'Selbst ausprobieren'**
  String get phaus_plan_probe;

  /// Knopf: die Nacht teilen
  ///
  /// In de, this message translates to:
  /// **'Verschicken'**
  String get phaus_schicken;

  /// Nachricht an Freunde, danach folgt die Adresse
  ///
  /// In de, this message translates to:
  /// **'Im Puppenhaus ist {ding} verschwunden, und eine Puppe lügt. Findest du heraus, welche?'**
  String phaus_schicken_text(String ding);

  /// Meldung nach dem Kopieren am PC
  ///
  /// In de, this message translates to:
  /// **'Kopiert. Jetzt nur noch einfügen und abschicken.'**
  String get phaus_kopiert;

  /// Wie viele Abzeichen es schon sind
  ///
  /// In de, this message translates to:
  /// **'{n} von {alle} verliehen'**
  String abzeichen_zahl(int n, int alle);

  /// Seite mit allen Personen, die man in der langen Geschichte getroffen hat
  ///
  /// In de, this message translates to:
  /// **'Personenkartei'**
  String get kartei_titel;

  /// Personenkartei ohne Karten
  ///
  /// In de, this message translates to:
  /// **'Noch ist der Kasten leer. Wer dir begegnet, bekommt eine Karte.'**
  String get kartei_leer;

  /// Reiter der Kartei: die Kapitel, die heute spielen
  ///
  /// In de, this message translates to:
  /// **'Die Detektei heute'**
  String get kartei_detektei;

  /// Knopf im Gespräch: was die Person in früheren Kapiteln gesagt hat
  ///
  /// In de, this message translates to:
  /// **'Frühere Gespräche'**
  String get kartei_frueher;

  /// Für Bildschirmleser
  ///
  /// In de, this message translates to:
  /// **'Noch einmal hören'**
  String get kartei_hoeren;

  /// Für Bildschirmleser
  ///
  /// In de, this message translates to:
  /// **'Anhalten'**
  String get kartei_halt;

  /// Stempel auf dem Protokoll
  ///
  /// In de, this message translates to:
  /// **'Verhört'**
  String get kartei_verhoert;

  /// Im Protokoll
  ///
  /// In de, this message translates to:
  /// **'Du legst einen Beweis vor.'**
  String get kartei_beweis;

  /// Unter dem Titel der Kartei
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{Eine Person getroffen} other{{n} Personen getroffen}}'**
  String kartei_zahl(int n);

  /// In welchen Kapiteln man die Person getroffen hat
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{Kapitel {liste}} other{Kapitel {liste}}}'**
  String kartei_kapitel(int n, String liste);

  /// Kopf eines Protokolls
  ///
  /// In de, this message translates to:
  /// **'Kapitel {nr}'**
  String kartei_kapitel_nr(int nr);

  /// Im Protokoll, mit dem Titel des Beweises
  ///
  /// In de, this message translates to:
  /// **'Du zeigst: {beweis}'**
  String kartei_beweis_titel(String beweis);

  /// No description provided for @ermittlung_wohin.
  ///
  /// In de, this message translates to:
  /// **'Wohin?'**
  String get ermittlung_wohin;

  /// No description provided for @ermittlung_entscheidung.
  ///
  /// In de, this message translates to:
  /// **'Deine Entscheidung'**
  String get ermittlung_entscheidung;

  /// No description provided for @ermittlung_bericht_anleitung.
  ///
  /// In de, this message translates to:
  /// **'Tippe eine Lücke an und wähle, was hineingehört.'**
  String get ermittlung_bericht_anleitung;

  /// No description provided for @ermittlung_einreichen.
  ///
  /// In de, this message translates to:
  /// **'Bericht abschließen'**
  String get ermittlung_einreichen;

  /// No description provided for @ermittlung_bericht_falsch.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, one{Eine Lücke stimmt noch nicht.} other{{n} Lücken stimmen noch nicht.}}'**
  String ermittlung_bericht_falsch(int n);

  /// Am Ende eines Kapitels; darunter stehen die Antworten, die man gewählt hat.
  ///
  /// In de, this message translates to:
  /// **'So hast du entschieden'**
  String get ermittlung_so_entschieden;

  /// No description provided for @ermittlung_geschafft.
  ///
  /// In de, this message translates to:
  /// **'„{titel}“ ist geschafft'**
  String ermittlung_geschafft(String titel);

  /// No description provided for @ermittlung_sterne.
  ///
  /// In de, this message translates to:
  /// **'{n} von 3 Sternen'**
  String ermittlung_sterne(int n);

  /// No description provided for @ermittlung_dauer.
  ///
  /// In de, this message translates to:
  /// **'Gespielt: {minuten} Minuten'**
  String ermittlung_dauer(int minuten);

  /// No description provided for @ermittlung_zur_uebersicht.
  ///
  /// In de, this message translates to:
  /// **'Zur Akte'**
  String get ermittlung_zur_uebersicht;

  /// No description provided for @ermittlung_naechstes.
  ///
  /// In de, this message translates to:
  /// **'Nächstes Kapitel'**
  String get ermittlung_naechstes;

  /// No description provided for @ermittlung_fehler.
  ///
  /// In de, this message translates to:
  /// **'Dieses Kapitel lässt sich gerade nicht öffnen.'**
  String get ermittlung_fehler;

  /// No description provided for @ermittlung_vorlegen.
  ///
  /// In de, this message translates to:
  /// **'Was zeigst du {name}?'**
  String ermittlung_vorlegen(String name);

  /// No description provided for @ermittlung_du.
  ///
  /// In de, this message translates to:
  /// **'Du'**
  String get ermittlung_du;

  /// No description provided for @ermittlung_bericht_schreiben.
  ///
  /// In de, this message translates to:
  /// **'Bericht schreiben'**
  String get ermittlung_bericht_schreiben;

  /// No description provided for @ermittlung_luecke.
  ///
  /// In de, this message translates to:
  /// **'Lücke'**
  String get ermittlung_luecke;

  /// No description provided for @geschichte_plakat.
  ///
  /// In de, this message translates to:
  /// **'Der Fall ist gelöst. Etwas fehlt.'**
  String get geschichte_plakat;

  /// No description provided for @geschichte_plakat_weiter.
  ///
  /// In de, this message translates to:
  /// **'Weiter mit „{titel}“.'**
  String geschichte_plakat_weiter(String titel);

  /// No description provided for @geschichte_umfang.
  ///
  /// In de, this message translates to:
  /// **'Geschichte in {kapitel} Kapiteln, etwa {stunden} Stunden'**
  String geschichte_umfang(int kapitel, int stunden);

  /// No description provided for @geschichte_alle_kapitel.
  ///
  /// In de, this message translates to:
  /// **'Alle Kapitel'**
  String get geschichte_alle_kapitel;

  /// Große Geschichte: Knopf vor dem ersten Kapitel
  ///
  /// In de, this message translates to:
  /// **'Geschichte beginnen'**
  String get geschichte_beginnen;

  /// Große Geschichte: Knopf zum nächsten Kapitel
  ///
  /// In de, this message translates to:
  /// **'Weiterspielen'**
  String get geschichte_weiter;

  /// Große Geschichte: Zeile über dem nächsten Kapitel
  ///
  /// In de, this message translates to:
  /// **'Als Nächstes'**
  String get geschichte_als_naechstes;

  /// Große Geschichte: Fortschritt
  ///
  /// In de, this message translates to:
  /// **'{fertig} von {alle} Kapiteln gelöst'**
  String geschichte_fortschritt(int fertig, int alle);

  /// Große Geschichte: Stempel auf einem fertigen Teil
  ///
  /// In de, this message translates to:
  /// **'Gelöst'**
  String get geschichte_geloest;

  /// Große Geschichte: Teil ist spielbar
  ///
  /// In de, this message translates to:
  /// **'Offen'**
  String get geschichte_offen;

  /// Knopf an einem gelösten Kapitel
  ///
  /// In de, this message translates to:
  /// **'Noch einmal ermitteln'**
  String get geschichte_nochmal;

  /// Knopf an einem Kapitel, das noch nie offen war
  ///
  /// In de, this message translates to:
  /// **'Kapitel aufschlagen'**
  String get geschichte_aufschlagen;

  /// Große Geschichte: Teil oder Kapitel ist noch nicht dran
  ///
  /// In de, this message translates to:
  /// **'Noch versiegelt'**
  String get geschichte_versiegelt;

  /// Große Geschichte: zu diesem Teil gibt es noch keine Kapitel
  ///
  /// In de, this message translates to:
  /// **'Diese Akte liegt noch beim Buchbinder.'**
  String get geschichte_kommt_noch;

  /// Große Geschichte: Kapitel in der Liste
  ///
  /// In de, this message translates to:
  /// **'Kapitel {nr}: {titel}'**
  String geschichte_kapitel(int nr, String titel);

  /// Große Geschichte: versiegeltes Kapitel, ohne Titel
  ///
  /// In de, this message translates to:
  /// **'Kapitel {nr}'**
  String geschichte_kapitel_zu(int nr);

  /// Große Geschichte: Spielzeit eines Kapitels
  ///
  /// In de, this message translates to:
  /// **'Etwa {minuten} Minuten.'**
  String geschichte_minuten(int minuten);

  /// Große Geschichte: Inhalt fehlt oder ist nicht lesbar
  ///
  /// In de, this message translates to:
  /// **'Dieses Blatt lässt sich gerade nicht öffnen.'**
  String get geschichte_fehler;

  /// Name der Sendung von Marcy Ellison
  ///
  /// In de, this message translates to:
  /// **'Nachtradio'**
  String get geschichte_nachtradio;

  /// Nachtradio: Nummer der Folge
  ///
  /// In de, this message translates to:
  /// **'Folge {nr}'**
  String geschichte_folge(int nr);

  /// Nachtradio: Kopf der Mitschrift
  ///
  /// In de, this message translates to:
  /// **'Mitschrift der Sendung'**
  String get geschichte_mitschrift;

  /// Nachtradio: zeigt den nächsten Absatz der Sendung
  ///
  /// In de, this message translates to:
  /// **'Weiter zuhören'**
  String get geschichte_weiterhoeren;

  /// Nachtradio: startet die Sendung
  ///
  /// In de, this message translates to:
  /// **'Radio einschalten'**
  String get geschichte_einschalten;

  /// Nachtradio: zeigt die ganze Mitschrift, ohne zu hören
  ///
  /// In de, this message translates to:
  /// **'Lieber lesen'**
  String get geschichte_lieber_lesen;

  /// Nachtradio: steht im leeren Blatt, bevor die Sendung läuft
  ///
  /// In de, this message translates to:
  /// **'Das Radio steht bereit. Die Eule wartet.'**
  String get geschichte_radio_bereit;

  /// Nachtradio: Zeile über der Frage, was gefehlt hat
  ///
  /// In de, this message translates to:
  /// **'Marlies fragt'**
  String get geschichte_marlies_fragt;

  /// Übersicht: Hinweis auf eine neue Folge
  ///
  /// In de, this message translates to:
  /// **'Marcy Ellison erzählt, was bisher geschah.'**
  String get geschichte_radio_neu;

  /// Übersicht: Frage zur Folge richtig beantwortet
  ///
  /// In de, this message translates to:
  /// **'Du hast bemerkt, was gefehlt hat.'**
  String get geschichte_luecke_bemerkt;

  /// Frage: Knopf, solange nichts gewählt ist
  ///
  /// In de, this message translates to:
  /// **'Wähle eine Antwort'**
  String get geschichte_antwort_waehlen;

  /// Frage: Knopf, prüft die gewählte Antwort
  ///
  /// In de, this message translates to:
  /// **'So muss es sein'**
  String get geschichte_antwort_pruefen;

  /// Frage: Vorlesetext der richtigen Antwort
  ///
  /// In de, this message translates to:
  /// **'Richtig'**
  String get geschichte_richtig;

  /// Frage: Vorlesetext einer falschen Antwort
  ///
  /// In de, this message translates to:
  /// **'Kann nicht sein'**
  String get geschichte_falsch;

  /// Nebenfall: ein halbes Blatt, das jemandem fehlt
  ///
  /// In de, this message translates to:
  /// **'Zustellung'**
  String get geschichte_zustellung;

  /// Übersicht: Überschrift über den Nebenfällen
  ///
  /// In de, this message translates to:
  /// **'Zustellungen'**
  String get geschichte_zustellungen;

  /// Übersicht: Erklärung der Nebenfälle
  ///
  /// In de, this message translates to:
  /// **'Halbe Blätter aus dem Archiv. Finde heraus, was fehlt und wem. Walter bringt es hin.'**
  String get geschichte_zustellungen_text;

  /// Zustellung: Fragen erscheinen erst nach dem Lesen
  ///
  /// In de, this message translates to:
  /// **'Öffne zuerst alle Fundstücke.'**
  String get geschichte_erst_lesen;

  /// Zustellung: Zähler über der Frage
  ///
  /// In de, this message translates to:
  /// **'Schritt {nr} von {alle}'**
  String geschichte_schritt(int nr, int alle);

  /// Zustellung: Knopf in eine Aufgabe für die Hände
  ///
  /// In de, this message translates to:
  /// **'Selbst Hand anlegen'**
  String get geschichte_anfassen;

  /// Zustellung: Knopf, das ganze Blatt wird zugestellt
  ///
  /// In de, this message translates to:
  /// **'Walter losschicken'**
  String get geschichte_zustellen;

  /// Zustellung: Stempel und Zeile, wenn sie erledigt ist
  ///
  /// In de, this message translates to:
  /// **'Zugestellt'**
  String get geschichte_zugestellt;

  /// Zustellung: Kopf des Antwortbriefs
  ///
  /// In de, this message translates to:
  /// **'Antwort von {name}'**
  String geschichte_antwort_von(String name);

  /// Funkgerät: erste Hilfe
  ///
  /// In de, this message translates to:
  /// **'Dreh am Knopf. Schließt sich das grüne Auge, ist da jemand.'**
  String get handgriff_funk_hilfe;

  /// Funkgerät: eine Meldung ist vollständig mitgeschrieben
  ///
  /// In de, this message translates to:
  /// **'Das steht jetzt im Buch.'**
  String get handgriff_funk_steht;

  /// Funkgerät: ein Sender, der nur ablenkt
  ///
  /// In de, this message translates to:
  /// **'Der gehört nicht dazu. Such weiter.'**
  String get handgriff_funk_andere;

  /// Funkgerät: ein Sender morst
  ///
  /// In de, this message translates to:
  /// **'Morsezeichen. Schreib sie mit.'**
  String get handgriff_funk_morse;

  /// Funkgerät: Knopf, öffnet die Morsetafel
  ///
  /// In de, this message translates to:
  /// **'Mitschreiben'**
  String get handgriff_funk_mitschreiben;

  /// Funkgerät: Hilfe zur Morsetafel
  ///
  /// In de, this message translates to:
  /// **'Der Streifen zeigt den Buchstaben. Such ihn auf der Tafel.'**
  String get handgriff_funk_tafel;

  /// Funkgerät: Tipp auf der Skala
  ///
  /// In de, this message translates to:
  /// **'Dort, wo es leuchtet, sendet jemand.'**
  String get handgriff_funk_tipp;

  /// Funkgerät: Tipp auf der Morsetafel
  ///
  /// In de, this message translates to:
  /// **'Einer von diesen ist es.'**
  String get handgriff_funk_tipp_tafel;

  /// Funkgerät: Knopf, stellt die Schlussfrage
  ///
  /// In de, this message translates to:
  /// **'Buch auswerten'**
  String get handgriff_funk_fertig;

  /// An der Wand lauschen: Hilfe
  ///
  /// In de, this message translates to:
  /// **'Zieh das Glas über die Wand und folge der Stimme. Was leise wird, verstehst du nicht.'**
  String get handgriff_glas_hilfe;

  /// An der Wand lauschen: Knopf
  ///
  /// In de, this message translates to:
  /// **'Lauschen'**
  String get handgriff_glas_beginn;

  /// An der Wand lauschen: Knopf nach einer Runde mit Lücken
  ///
  /// In de, this message translates to:
  /// **'Weiter lauschen'**
  String get handgriff_glas_wieder;

  /// An der Wand lauschen: nach einer Runde mit Lücken
  ///
  /// In de, this message translates to:
  /// **'Da fehlt noch etwas Wichtiges. Sie fangen gleich wieder davon an.'**
  String get handgriff_glas_luecke;

  /// An der Wand lauschen: Tipp
  ///
  /// In de, this message translates to:
  /// **'Eine Runde lang siehst du, wo die Stimme ist.'**
  String get handgriff_glas_tipp;

  /// An der Wand lauschen: ein leiser Satz beginnt
  ///
  /// In de, this message translates to:
  /// **'Jetzt wird geflüstert. Du musst ganz nah heran.'**
  String get handgriff_glas_leise;

  /// Geräusche entlarven: Hilfe
  ///
  /// In de, this message translates to:
  /// **'Tipp auf eine Stelle im Band, dann probier die Sachen auf dem Tisch.'**
  String get handgriff_geraeusch_hilfe;

  /// Geräusche entlarven: Knopf, legt den Gegenstand an die Bandstelle
  ///
  /// In de, this message translates to:
  /// **'Hinlegen'**
  String get handgriff_geraeusch_legen;

  /// Geräusche entlarven: Knopf
  ///
  /// In de, this message translates to:
  /// **'Alles vergleichen'**
  String get handgriff_geraeusch_vergleich;

  /// Geräusche entlarven: Kärtchen für ein Geräusch, das niemand gemacht hat
  ///
  /// In de, this message translates to:
  /// **'Das ist echt'**
  String get handgriff_geraeusch_echt;

  /// Geräusche entlarven: so viele Stellen passen nicht
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{Eine Stelle klingt anders.} other{{n} Stellen klingen anders.}}'**
  String handgriff_geraeusch_falsch(int n);

  /// Geräusche entlarven: Tipp
  ///
  /// In de, this message translates to:
  /// **'Eine Stelle ist jetzt richtig belegt.'**
  String get handgriff_geraeusch_tipp;

  /// Geräusche entlarven: Beschriftung der oberen Welle
  ///
  /// In de, this message translates to:
  /// **'Band'**
  String get handgriff_geraeusch_band;

  /// Geräusche entlarven: Beschriftung der unteren Welle
  ///
  /// In de, this message translates to:
  /// **'Tisch'**
  String get handgriff_geraeusch_tisch;

  /// No description provided for @ermittlung_blick.
  ///
  /// In de, this message translates to:
  /// **'Der Blick weicht kurz aus.'**
  String get ermittlung_blick;

  /// No description provided for @ermittlung_widerlegt.
  ///
  /// In de, this message translates to:
  /// **'Widerlegt'**
  String get ermittlung_widerlegt;

  /// No description provided for @gemeinsam_titel.
  ///
  /// In de, this message translates to:
  /// **'Gemeinsam ermitteln'**
  String get gemeinsam_titel;

  /// No description provided for @gemeinsam_text.
  ///
  /// In de, this message translates to:
  /// **'Spielt die Geschichte zu zweit, zu dritt oder zu viert, jeder am eigenen Gerät. Was einer findet, wissen alle.'**
  String get gemeinsam_text;

  /// No description provided for @gemeinsam_oeffnen.
  ///
  /// In de, this message translates to:
  /// **'Runde eröffnen'**
  String get gemeinsam_oeffnen;

  /// No description provided for @gemeinsam_wieder_oeffnen.
  ///
  /// In de, this message translates to:
  /// **'Eure Runde wieder öffnen'**
  String get gemeinsam_wieder_oeffnen;

  /// No description provided for @gemeinsam_beitreten.
  ///
  /// In de, this message translates to:
  /// **'Mit Code beitreten'**
  String get gemeinsam_beitreten;

  /// No description provided for @gemeinsam_code.
  ///
  /// In de, this message translates to:
  /// **'Euer Rundencode'**
  String get gemeinsam_code;

  /// No description provided for @gemeinsam_code_hinweis.
  ///
  /// In de, this message translates to:
  /// **'Gib ihn den anderen weiter. Er bleibt gleich, auch beim nächsten Mal.'**
  String get gemeinsam_code_hinweis;

  /// No description provided for @gemeinsam_moechte_rein.
  ///
  /// In de, this message translates to:
  /// **'{name} möchte mitermitteln.'**
  String gemeinsam_moechte_rein(String name);

  /// No description provided for @gemeinsam_reinlassen.
  ///
  /// In de, this message translates to:
  /// **'Hereinlassen'**
  String get gemeinsam_reinlassen;

  /// No description provided for @gemeinsam_abweisen.
  ///
  /// In de, this message translates to:
  /// **'Nicht jetzt'**
  String get gemeinsam_abweisen;

  /// No description provided for @gemeinsam_klopft.
  ///
  /// In de, this message translates to:
  /// **'Du klopfst an …'**
  String get gemeinsam_klopft;

  /// No description provided for @gemeinsam_klopft_text.
  ///
  /// In de, this message translates to:
  /// **'Noch macht niemand auf. Ist die Runde geöffnet und der Code richtig?'**
  String get gemeinsam_klopft_text;

  /// No description provided for @gemeinsam_wartet.
  ///
  /// In de, this message translates to:
  /// **'Gleich geht die Tür auf'**
  String get gemeinsam_wartet;

  /// No description provided for @gemeinsam_wartet_text.
  ///
  /// In de, this message translates to:
  /// **'Wer die Runde eröffnet hat, muss dich noch hereinlassen.'**
  String get gemeinsam_wartet_text;

  /// No description provided for @gemeinsam_abgelehnt.
  ///
  /// In de, this message translates to:
  /// **'Diesmal bleibt die Tür zu. Frag noch einmal nach, ob du dabei sein kannst.'**
  String get gemeinsam_abgelehnt;

  /// No description provided for @gemeinsam_voll.
  ///
  /// In de, this message translates to:
  /// **'Die Runde ist voll. In ein Kapitel passen vier Leute, an den Tisch mit dem falschen Alibi acht.'**
  String get gemeinsam_voll;

  /// No description provided for @gemeinsam_warte_kapitel.
  ///
  /// In de, this message translates to:
  /// **'{name} sucht aus, was ihr spielt.'**
  String gemeinsam_warte_kapitel(String name);

  /// No description provided for @gemeinsam_kapitel.
  ///
  /// In de, this message translates to:
  /// **'Was spielt ihr?'**
  String get gemeinsam_kapitel;

  /// No description provided for @gemeinsam_aufschlagen.
  ///
  /// In de, this message translates to:
  /// **'Kapitel aufschlagen'**
  String get gemeinsam_aufschlagen;

  /// No description provided for @gemeinsam_wieder.
  ///
  /// In de, this message translates to:
  /// **'Ihr macht dort weiter, wo ihr aufgehört habt.'**
  String get gemeinsam_wieder;

  /// No description provided for @gemeinsam_ab_zwei.
  ///
  /// In de, this message translates to:
  /// **'Noch bist du allein. Gib den Code weiter, ab zwei Leuten geht es los.'**
  String get gemeinsam_ab_zwei;

  /// No description provided for @gemeinsam_allein.
  ///
  /// In de, this message translates to:
  /// **'Noch bist du allein. Fang ruhig an, die anderen kommen einfach dazu.'**
  String get gemeinsam_allein;

  /// No description provided for @gemeinsam_verlassen.
  ///
  /// In de, this message translates to:
  /// **'Runde verlassen'**
  String get gemeinsam_verlassen;

  /// No description provided for @gemeinsam_runde.
  ///
  /// In de, this message translates to:
  /// **'Eure Runde'**
  String get gemeinsam_runde;

  /// No description provided for @gemeinsam_du.
  ///
  /// In de, this message translates to:
  /// **'Du'**
  String get gemeinsam_du;

  /// No description provided for @gemeinsam_weg.
  ///
  /// In de, this message translates to:
  /// **'gerade nicht da'**
  String get gemeinsam_weg;

  /// No description provided for @gemeinsam_tut_verhoer.
  ///
  /// In de, this message translates to:
  /// **'verhört {person}'**
  String gemeinsam_tut_verhoer(String person);

  /// No description provided for @gemeinsam_tut_gespraech.
  ///
  /// In de, this message translates to:
  /// **'spricht mit {person}'**
  String gemeinsam_tut_gespraech(String person);

  /// No description provided for @gemeinsam_tut_raetsel.
  ///
  /// In de, this message translates to:
  /// **'knobelt an etwas'**
  String get gemeinsam_tut_raetsel;

  /// No description provided for @gemeinsam_tut_bericht.
  ///
  /// In de, this message translates to:
  /// **'schreibt am Bericht'**
  String get gemeinsam_tut_bericht;

  /// No description provided for @gemeinsam_tut_notizbuch.
  ///
  /// In de, this message translates to:
  /// **'liest im Notizbuch'**
  String get gemeinsam_tut_notizbuch;

  /// No description provided for @gemeinsam_tut_wahl.
  ///
  /// In de, this message translates to:
  /// **'überlegt'**
  String get gemeinsam_tut_wahl;

  /// No description provided for @gemeinsam_hingehen.
  ///
  /// In de, this message translates to:
  /// **'Hingehen'**
  String get gemeinsam_hingehen;

  /// No description provided for @gemeinsam_dazukommen.
  ///
  /// In de, this message translates to:
  /// **'Dazukommen'**
  String get gemeinsam_dazukommen;

  /// No description provided for @gemeinsam_mitlesen.
  ///
  /// In de, this message translates to:
  /// **'Nachlesen'**
  String get gemeinsam_mitlesen;

  /// No description provided for @gemeinsam_mitlesen_titel.
  ///
  /// In de, this message translates to:
  /// **'Was du verpasst hast'**
  String get gemeinsam_mitlesen_titel;

  /// No description provided for @gemeinsam_mitlesen_alles.
  ///
  /// In de, this message translates to:
  /// **'Alles nachlesen'**
  String get gemeinsam_mitlesen_alles;

  /// No description provided for @gemeinsam_mitlesen_leer.
  ///
  /// In de, this message translates to:
  /// **'Nichts verpasst. Was die anderen erleben, während du woanders bist, steht später hier.'**
  String get gemeinsam_mitlesen_leer;

  /// No description provided for @gemeinsam_fragt.
  ///
  /// In de, this message translates to:
  /// **'{name}: {text}'**
  String gemeinsam_fragt(String name, String text);

  /// No description provided for @gemeinsam_zeigt.
  ///
  /// In de, this message translates to:
  /// **'{name} zeigt: {text}'**
  String gemeinsam_zeigt(String name, String text);

  /// No description provided for @gemeinsam_hakt_nach.
  ///
  /// In de, this message translates to:
  /// **'{name} hakt nach'**
  String gemeinsam_hakt_nach(String name);

  /// No description provided for @gemeinsam_widerspricht.
  ///
  /// In de, this message translates to:
  /// **'{name} widerspricht'**
  String gemeinsam_widerspricht(String name);

  /// No description provided for @gemeinsam_zuruf_schau.
  ///
  /// In de, this message translates to:
  /// **'Schau mal hier!'**
  String get gemeinsam_zuruf_schau;

  /// No description provided for @gemeinsam_zuruf_komm.
  ///
  /// In de, this message translates to:
  /// **'Komm zu mir!'**
  String get gemeinsam_zuruf_komm;

  /// No description provided for @gemeinsam_zuruf_gefunden.
  ///
  /// In de, this message translates to:
  /// **'Ich hab was!'**
  String get gemeinsam_zuruf_gefunden;

  /// No description provided for @gemeinsam_zuruf_luegt.
  ///
  /// In de, this message translates to:
  /// **'Da lügt jemand.'**
  String get gemeinsam_zuruf_luegt;

  /// No description provided for @gemeinsam_zuruf_warte.
  ///
  /// In de, this message translates to:
  /// **'Warte kurz.'**
  String get gemeinsam_zuruf_warte;

  /// No description provided for @gemeinsam_zuruf_gut.
  ///
  /// In de, this message translates to:
  /// **'Gut gemacht!'**
  String get gemeinsam_zuruf_gut;

  /// No description provided for @gemeinsam_rufen.
  ///
  /// In de, this message translates to:
  /// **'Den anderen etwas zurufen'**
  String get gemeinsam_rufen;

  /// No description provided for @gemeinsam_zeigen_hinweis.
  ///
  /// In de, this message translates to:
  /// **'Drück lange auf den Boden, um den anderen eine Stelle zu zeigen.'**
  String get gemeinsam_zeigen_hinweis;

  /// No description provided for @gemeinsam_wahl.
  ///
  /// In de, this message translates to:
  /// **'Entscheidet zusammen'**
  String get gemeinsam_wahl;

  /// No description provided for @gemeinsam_fehlt.
  ///
  /// In de, this message translates to:
  /// **'Es fehlt noch: {namen}'**
  String gemeinsam_fehlt(String namen);

  /// No description provided for @gemeinsam_uneinig.
  ///
  /// In de, this message translates to:
  /// **'Ihr seid euch nicht einig. Redet darüber, oder lasst die Würfel entscheiden.'**
  String get gemeinsam_uneinig;

  /// No description provided for @gemeinsam_wuerfeln.
  ///
  /// In de, this message translates to:
  /// **'Würfeln'**
  String get gemeinsam_wuerfeln;

  /// No description provided for @gemeinsam_ohne.
  ///
  /// In de, this message translates to:
  /// **'Nicht länger warten'**
  String get gemeinsam_ohne;

  /// No description provided for @gemeinsam_wurf.
  ///
  /// In de, this message translates to:
  /// **'Die höchste Zahl entscheidet.'**
  String get gemeinsam_wurf;

  /// No description provided for @gemeinsam_entschieden.
  ///
  /// In de, this message translates to:
  /// **'Eure Entscheidung: {text}'**
  String gemeinsam_entschieden(String text);

  /// No description provided for @gemeinsam_geloest.
  ///
  /// In de, this message translates to:
  /// **'{name} hat es gelöst.'**
  String gemeinsam_geloest(String name);

  /// No description provided for @gemeinsam_da.
  ///
  /// In de, this message translates to:
  /// **'{name} ist dabei.'**
  String gemeinsam_da(String name);

  /// No description provided for @gemeinsam_gegangen.
  ///
  /// In de, this message translates to:
  /// **'{name} ist gerade weg.'**
  String gemeinsam_gegangen(String name);

  /// No description provided for @gemeinsam_getrennt.
  ///
  /// In de, this message translates to:
  /// **'Keine Verbindung. Du kannst weiterspielen, später gleicht sich alles ab.'**
  String get gemeinsam_getrennt;

  /// No description provided for @gemeinsam_naechstes.
  ///
  /// In de, this message translates to:
  /// **'{name} schlägt das nächste Kapitel auf.'**
  String gemeinsam_naechstes(String name);

  /// No description provided for @gemeinsam_einladung.
  ///
  /// In de, this message translates to:
  /// **'Ermittelst du mit mir in Mordakte? {link}\nRundencode: {code}'**
  String gemeinsam_einladung(String link, String code);

  /// No description provided for @gemeinsam_neu_fakt.
  ///
  /// In de, this message translates to:
  /// **'{name} hat gefunden: {text}'**
  String gemeinsam_neu_fakt(String name, String text);

  /// No description provided for @gemeinsam_neu_mehr.
  ///
  /// In de, this message translates to:
  /// **'{name} hat {zahl} Dinge gefunden'**
  String gemeinsam_neu_mehr(String name, int zahl);

  /// No description provided for @ermittlung_fehlt_noch.
  ///
  /// In de, this message translates to:
  /// **'Das passt zusammen, aber etwas fehlt noch.'**
  String get ermittlung_fehlt_noch;

  /// No description provided for @ermittlung_ziehen.
  ///
  /// In de, this message translates to:
  /// **'Zieh eine Notiz auf eine andere, wenn beide zusammen etwas Neues ergeben.'**
  String get ermittlung_ziehen;

  /// No description provided for @ermittlung_dazu.
  ///
  /// In de, this message translates to:
  /// **'Zum Verbinden nehmen'**
  String get ermittlung_dazu;

  /// No description provided for @ermittlung_faden.
  ///
  /// In de, this message translates to:
  /// **'Was gehört zusammen?'**
  String get ermittlung_faden;

  /// No description provided for @ermittlung_leerer_platz.
  ///
  /// In de, this message translates to:
  /// **'Notiz hierher'**
  String get ermittlung_leerer_platz;

  /// No description provided for @ermittlung_karten.
  ///
  /// In de, this message translates to:
  /// **'Karten'**
  String get ermittlung_karten;

  /// No description provided for @ermittlung_liste.
  ///
  /// In de, this message translates to:
  /// **'Liste'**
  String get ermittlung_liste;

  /// No description provided for @ermittlung_wand_gedanken.
  ///
  /// In de, this message translates to:
  /// **'Was du daraus schließt'**
  String get ermittlung_wand_gedanken;

  /// No description provided for @ermittlung_wand_funde.
  ///
  /// In de, this message translates to:
  /// **'Gefunden'**
  String get ermittlung_wand_funde;

  /// No description provided for @ermittlung_wand_frueher.
  ///
  /// In de, this message translates to:
  /// **'Aus früheren Kapiteln'**
  String get ermittlung_wand_frueher;

  /// No description provided for @ermittlung_wand_hilfe.
  ///
  /// In de, this message translates to:
  /// **'Zieh einen Faden von Nadel zu Nadel, wenn zwei Dinge zusammen etwas Neues ergeben.'**
  String get ermittlung_wand_hilfe;

  /// No description provided for @ermittlung_faden_spannen.
  ///
  /// In de, this message translates to:
  /// **'Faden spannen'**
  String get ermittlung_faden_spannen;

  /// No description provided for @ermittlung_faden_wohin.
  ///
  /// In de, this message translates to:
  /// **'Wohin führt der Faden? Tipp die zweite Karte an.'**
  String get ermittlung_faden_wohin;

  /// Gemeinsam ermitteln
  ///
  /// In de, this message translates to:
  /// **'hört gerade zu'**
  String get gemeinsam_tut_liest;

  /// Gemeinsam ermitteln
  ///
  /// In de, this message translates to:
  /// **'Nicht zuhören'**
  String get gemeinsam_weghoeren;

  /// Gemeinsam ermitteln
  ///
  /// In de, this message translates to:
  /// **'Weiterspielen: {titel}'**
  String gemeinsam_weiter_kapitel(String titel);

  /// Knopf statt Würfeln: Man führt das Gespräch mit einer Person selbst.
  ///
  /// In de, this message translates to:
  /// **'Selbst fragen'**
  String get befragen_knopf;

  /// Was Selbst fragen bringt.
  ///
  /// In de, this message translates to:
  /// **'Triffst du den Ton, wird es ein Erfolg, sonst ein Teilerfolg.'**
  String get befragen_folge;

  /// Was Selbst fragen bei gründlicher Suche bringt.
  ///
  /// In de, this message translates to:
  /// **'Du fragst gründlich: Ein falscher Ton ist frei.'**
  String get befragen_folge_gruendlich;

  /// Balken: wie offen die Person ist.
  ///
  /// In de, this message translates to:
  /// **'Vertrauen'**
  String get befragen_vertrauen;

  /// Auftrag, während die Person mehrere Sätze sagt.
  ///
  /// In de, this message translates to:
  /// **'Hör zu und sieh ins Gesicht. Bei einem Satz passt es nicht.'**
  String get befragen_gesicht;

  /// Danach wählt man den Satz.
  ///
  /// In de, this message translates to:
  /// **'Bei welchem Satz hat das Gesicht etwas anderes gesagt?'**
  String get befragen_gesicht_wahl;

  /// Die Sätze noch einmal abspielen.
  ///
  /// In de, this message translates to:
  /// **'Noch einmal'**
  String get befragen_nochmal;

  /// Falscher Satz angetippt.
  ///
  /// In de, this message translates to:
  /// **'Da war nichts. So ein Verdacht kostet Vertrauen.'**
  String get befragen_daneben;

  /// Auftrag beim Schweigen.
  ///
  /// In de, this message translates to:
  /// **'Jetzt nichts sagen. Halte den Knopf gedrückt und das Schweigen aus.'**
  String get befragen_schweigen;

  /// Der runde Knopf.
  ///
  /// In de, this message translates to:
  /// **'Gedrückt halten und schweigen'**
  String get befragen_halten;

  /// Während man hält.
  ///
  /// In de, this message translates to:
  /// **'Nicht loslassen …'**
  String get befragen_haelt;

  /// Das Schweigen läuft nach einem kurzen Tipp von allein weiter.
  ///
  /// In de, this message translates to:
  /// **'Kein Wort jetzt. Warte einfach ab …'**
  String get befragen_wartet;

  /// Nächster Schritt im Gespräch.
  ///
  /// In de, this message translates to:
  /// **'Weiter'**
  String get befragen_weiter;

  /// Ende des Gesprächs, die Person erzählt.
  ///
  /// In de, this message translates to:
  /// **'Zuhören'**
  String get befragen_zuhoeren;

  /// Ergebnis ohne Fehler.
  ///
  /// In de, this message translates to:
  /// **'Selbst gefragt, jeden Ton getroffen'**
  String get befragen_gut;

  /// Ergebnis mit Fehlern.
  ///
  /// In de, this message translates to:
  /// **'Selbst gefragt, mit einem Stolperer'**
  String get befragen_halb;

  /// Im Notizbuch statt der Würfel.
  ///
  /// In de, this message translates to:
  /// **'selbst gefragt'**
  String get befragen_protokoll;

  /// Das Gespräch auslassen und gleich die Aussage hören.
  ///
  /// In de, this message translates to:
  /// **'Überspringen'**
  String get befragen_ueberspringen;

  /// Belohnung am Ende eines Gesprächs ohne Fehler.
  ///
  /// In de, this message translates to:
  /// **'Jeden Ton getroffen. Das spart {min} Nachtminuten.'**
  String befragen_gewinn(int min);

  /// Überschrift der Aufträge, bei denen man jemandem durch die Stadt folgt.
  ///
  /// In de, this message translates to:
  /// **'Beschattungen'**
  String get beschattung_titel;

  /// Ein Satz unter der Überschrift.
  ///
  /// In de, this message translates to:
  /// **'Folge Leuten durch die Altstadt, mach Fotos und finde heraus, was wirklich dahintersteckt.'**
  String get beschattung_einleitung;

  /// Nummer eines Auftrags.
  ///
  /// In de, this message translates to:
  /// **'Auftrag {n}'**
  String beschattung_nr(int n);

  /// Gesammelte Sterne.
  ///
  /// In de, this message translates to:
  /// **'{da} von {alle} Sternen'**
  String beschattung_sterne(int alle, int da);

  /// Fehlermeldung beim Laden.
  ///
  /// In de, this message translates to:
  /// **'Die Aufträge lassen sich gerade nicht laden.'**
  String get beschattung_fehler;

  /// Während des Ladens.
  ///
  /// In de, this message translates to:
  /// **'Die Altstadt wacht auf …'**
  String get beschattung_laedt;

  /// Knopf: Auftrag beginnen.
  ///
  /// In de, this message translates to:
  /// **'Hinaus auf die Straße'**
  String get beschattung_los;

  /// Überschrift über der Beschreibung der gesuchten Person.
  ///
  /// In de, this message translates to:
  /// **'Daran erkennst du die Person'**
  String get beschattung_woran;

  /// Überschrift der Hilfe.
  ///
  /// In de, this message translates to:
  /// **'So bleibst du dran'**
  String get beschattung_hilfe_titel;

  /// Hilfe: Abstand.
  ///
  /// In de, this message translates to:
  /// **'Bleib vier bis acht Schritte zurück. Wer zu nah ist oder rennt, fällt auf.'**
  String get beschattung_hilfe_abstand;

  /// Hilfe: Tarnplätze.
  ///
  /// In de, this message translates to:
  /// **'An Bänken, Litfaßsäulen, Ständen und Haltestellen tauchst du unter. Dort beachtet dich niemand.'**
  String get beschattung_hilfe_tarnung;

  /// Hilfe: Kamera.
  ///
  /// In de, this message translates to:
  /// **'Heb die Kamera im richtigen Augenblick. Dein Film hat zwölf Bilder.'**
  String get beschattung_hilfe_kamera;

  /// Hilfe: umziehen.
  ///
  /// In de, this message translates to:
  /// **'Einmal je Auftrag kannst du Mantel und Hut tauschen. Dann kennt dich die Person nicht mehr.'**
  String get beschattung_hilfe_mantel;

  /// Hilfe: nachfragen.
  ///
  /// In de, this message translates to:
  /// **'Spur verloren? Frag zweimal je Auftrag jemanden nach dem Weg.'**
  String get beschattung_hilfe_fragen;

  /// Stern 1.
  ///
  /// In de, this message translates to:
  /// **'Alle wichtigen Augenblicke fotografiert'**
  String get beschattung_stern_bilder;

  /// Stern 2.
  ///
  /// In de, this message translates to:
  /// **'Nie aufgefallen und die Spur nie verloren'**
  String get beschattung_stern_unauffaellig;

  /// Stern 3.
  ///
  /// In de, this message translates to:
  /// **'An der Fotowand auf Anhieb richtig gelegen'**
  String get beschattung_stern_richtig;

  /// Tarnplatz.
  ///
  /// In de, this message translates to:
  /// **'Bank'**
  String get beschattung_bank;

  /// Tarnplatz.
  ///
  /// In de, this message translates to:
  /// **'Litfaßsäule'**
  String get beschattung_litfass;

  /// Tarnplatz.
  ///
  /// In de, this message translates to:
  /// **'Haltestelle'**
  String get beschattung_halt;

  /// Tarnplatz.
  ///
  /// In de, this message translates to:
  /// **'Kiosk'**
  String get beschattung_kiosk;

  /// Tarnplatz.
  ///
  /// In de, this message translates to:
  /// **'Brunnen'**
  String get beschattung_brunnen;

  /// Tarnplatz.
  ///
  /// In de, this message translates to:
  /// **'Marktstand'**
  String get beschattung_stand;

  /// Aktion am Tarnplatz: hinter einer Zeitung untertauchen.
  ///
  /// In de, this message translates to:
  /// **'Zeitung lesen'**
  String get beschattung_zeitung;

  /// Aktion am Tarnplatz.
  ///
  /// In de, this message translates to:
  /// **'Auf die Bahn warten'**
  String get beschattung_warten;

  /// Aktion am Tarnplatz: so tun, als sähe man sich um.
  ///
  /// In de, this message translates to:
  /// **'Umsehen'**
  String get beschattung_umsehen;

  /// Aktion an Passanten, wenn die Spur kalt wird.
  ///
  /// In de, this message translates to:
  /// **'Nach dem Weg fragen'**
  String get beschattung_fragen;

  /// Antwort eines Passanten.
  ///
  /// In de, this message translates to:
  /// **'„Eben noch gesehen. Dort lang: {ort}.“'**
  String beschattung_antwort_1(String ort);

  /// Antwort eines Passanten.
  ///
  /// In de, this message translates to:
  /// **'„Zuletzt hier: {ort}. Ganz ohne Eile.“'**
  String beschattung_antwort_2(String ort);

  /// Antwort eines Passanten.
  ///
  /// In de, this message translates to:
  /// **'„Schauen Sie da: {ort}. Fragen Sie für einen Freund?“'**
  String beschattung_antwort_3(String ort);

  /// Knopf: Kamera heben.
  ///
  /// In de, this message translates to:
  /// **'Kamera'**
  String get beschattung_kamera;

  /// Knopf: Kamera senken.
  ///
  /// In de, this message translates to:
  /// **'Kamera senken'**
  String get beschattung_kamera_weg;

  /// Knopf: Foto machen.
  ///
  /// In de, this message translates to:
  /// **'Auslösen'**
  String get beschattung_ausloesen;

  /// Wie viele Bilder der Film noch hat.
  ///
  /// In de, this message translates to:
  /// **'{n} Bilder übrig'**
  String beschattung_film(int n);

  /// Es geht kein Foto mehr.
  ///
  /// In de, this message translates to:
  /// **'Der Film ist voll.'**
  String get beschattung_film_leer;

  /// Knopf: umziehen.
  ///
  /// In de, this message translates to:
  /// **'Mantel und Hut tauschen'**
  String get beschattung_mantel;

  /// Meldung nach dem Umziehen.
  ///
  /// In de, this message translates to:
  /// **'Anderer Mantel, andere Mütze. Jetzt kennt dich niemand.'**
  String get beschattung_mantel_getauscht;

  /// Lage: alles gut.
  ///
  /// In de, this message translates to:
  /// **'Im Blick'**
  String get beschattung_lage_gut;

  /// Lage: getarnt.
  ///
  /// In de, this message translates to:
  /// **'Untergetaucht'**
  String get beschattung_lage_getarnt;

  /// Lage: gesehen.
  ///
  /// In de, this message translates to:
  /// **'Du wirst angesehen'**
  String get beschattung_lage_gesehen;

  /// Lage: Ankündigung.
  ///
  /// In de, this message translates to:
  /// **'Gleich ein Blick zurück'**
  String get beschattung_lage_dreht;

  /// Lage: Person außer Sicht.
  ///
  /// In de, this message translates to:
  /// **'Die Spur wird kalt'**
  String get beschattung_lage_kalt;

  /// Lage: Person noch nicht erschienen.
  ///
  /// In de, this message translates to:
  /// **'Noch ist niemand da'**
  String get beschattung_lage_warten;

  /// Güte eines Fotos: 1 von 3.
  ///
  /// In de, this message translates to:
  /// **'Man erkennt etwas'**
  String get beschattung_guete_1;

  /// Güte eines Fotos: 2 von 3.
  ///
  /// In de, this message translates to:
  /// **'Gutes Bild'**
  String get beschattung_guete_2;

  /// Güte eines Fotos: 3 von 3.
  ///
  /// In de, this message translates to:
  /// **'Genau der Augenblick'**
  String get beschattung_guete_3;

  /// Güte eines Fotos: 0.
  ///
  /// In de, this message translates to:
  /// **'Niemand Bekanntes im Bild'**
  String get beschattung_guete_0;

  /// Überschrift: Person ist fort.
  ///
  /// In de, this message translates to:
  /// **'Spur verloren'**
  String get beschattung_verloren;

  /// Überschrift: die Person spricht einen an.
  ///
  /// In de, this message translates to:
  /// **'Aufgeflogen'**
  String get beschattung_entdeckt;

  /// Knopf: neuer Versuch.
  ///
  /// In de, this message translates to:
  /// **'Ab der letzten Ecke weiter'**
  String get beschattung_weiter_ab;

  /// Rückfrage beim Verlassen.
  ///
  /// In de, this message translates to:
  /// **'Den Auftrag für heute abbrechen? Deine Bilder sind dann weg.'**
  String get beschattung_abbruch_frage;

  /// Knopf: nicht abbrechen.
  ///
  /// In de, this message translates to:
  /// **'Dranbleiben'**
  String get beschattung_bleiben;

  /// Knopf: abbrechen.
  ///
  /// In de, this message translates to:
  /// **'Auftrag abbrechen'**
  String get beschattung_abbrechen;

  /// Knopf.
  ///
  /// In de, this message translates to:
  /// **'Weiter'**
  String get beschattung_weiter;

  /// Überschrift der Fotowand.
  ///
  /// In de, this message translates to:
  /// **'Deine Bilder'**
  String get beschattung_wand_titel;

  /// Fotowand ohne Fotos.
  ///
  /// In de, this message translates to:
  /// **'Kein einziges Bild. Dann muss deine Erinnerung reichen.'**
  String get beschattung_wand_leer;

  /// Aufforderung, ein Foto als Beleg zu wählen.
  ///
  /// In de, this message translates to:
  /// **'Welches Bild zeigt es?'**
  String get beschattung_beweis_frage;

  /// Falsches Foto gewählt.
  ///
  /// In de, this message translates to:
  /// **'Darauf sieht man es nicht.'**
  String get beschattung_beweis_falsch;

  /// Knopf: ohne Beleg weiter.
  ///
  /// In de, this message translates to:
  /// **'Ich habe kein Bild davon'**
  String get beschattung_beweis_keins;

  /// Überschrift am Ende.
  ///
  /// In de, this message translates to:
  /// **'Auftrag erledigt'**
  String get beschattung_ergebnis;

  /// Überschrift über dem besten Foto.
  ///
  /// In de, this message translates to:
  /// **'Fürs Album'**
  String get beschattung_album;

  /// Knopf: Auftrag wiederholen.
  ///
  /// In de, this message translates to:
  /// **'Noch einmal'**
  String get beschattung_nochmal;

  /// Knopf.
  ///
  /// In de, this message translates to:
  /// **'Nächster Auftrag'**
  String get beschattung_naechster;

  /// Knopf: zur Übersicht.
  ///
  /// In de, this message translates to:
  /// **'Alle Aufträge'**
  String get beschattung_alle;

  /// Hinweis an einem gesperrten Auftrag.
  ///
  /// In de, this message translates to:
  /// **'Erst nach Auftrag {n}'**
  String beschattung_verschlossen(int n);

  /// Beschriftung eines Fotos für den Bildschirmleser.
  ///
  /// In de, this message translates to:
  /// **'Bild {nr}. {ort}.'**
  String beschattung_bild_von(int nr, String ort);

  /// Name über den eigenen Sätzen im Gespräch.
  ///
  /// In de, this message translates to:
  /// **'Du'**
  String get beschattung_du;

  /// Nach dem ersten Auftrag, bei dem der Mann in Grün auf einem eigenen Bild ist.
  ///
  /// In de, this message translates to:
  /// **'Auf einem deiner Bilder steht hinten jemand in Grün. Bestimmt Zufall.'**
  String get beschattung_gruen_eins;

  /// Der Mann in Grün ist wieder auf einem eigenen Bild.
  ///
  /// In de, this message translates to:
  /// **'Hinten im Bild steht wieder jemand in Grün. Das ist jetzt in {n} Aufträgen so.'**
  String beschattung_gruen(int n);

  /// Der eine Satz unter dem Titel der Beschattungen auf ihrem Plakat.
  ///
  /// In de, this message translates to:
  /// **'Folge ihm. Aber nicht zu nah.'**
  String get beschattung_plakat;

  /// Über dem Titel der Beschattungen auf der Startseite.
  ///
  /// In de, this message translates to:
  /// **'{anzahl, plural, =1{Ein Auftrag} other{{anzahl} Aufträge}} auf der Straße, allein'**
  String beschattung_umfang(int anzahl);

  /// Startseite: den nächsten offenen Auftrag beginnen.
  ///
  /// In de, this message translates to:
  /// **'Auftrag annehmen'**
  String get beschattung_annehmen;

  /// Lage beim Entdecken: in wie vielen Gegenden man den Verfolger gut fotografiert hat.
  ///
  /// In de, this message translates to:
  /// **'An {n} von {alle} Orten belegt'**
  String beschattung_lage_belegt(int alle, int n);

  /// Lage beim Führen: alles gut.
  ///
  /// In de, this message translates to:
  /// **'Er folgt dir'**
  String get beschattung_lage_vorn;

  /// Lage beim Führen: Man schaut zu ihm hin.
  ///
  /// In de, this message translates to:
  /// **'Nicht umdrehen!'**
  String get beschattung_lage_umgedreht;

  /// Lage beim Führen: zu weit weg.
  ///
  /// In de, this message translates to:
  /// **'Er verliert dich'**
  String get beschattung_lage_verliert;

  /// Schritte in der Nacht: Hilfe am Anfang
  ///
  /// In de, this message translates to:
  /// **'Der Weg beginnt hier: {raum}. Hör zu und tippe dann die Räume an, durch die er führt.'**
  String handgriff_schritte_hilfe(String raum);

  /// Schritte in der Nacht: Knopf, spielt den Gang ab
  ///
  /// In de, this message translates to:
  /// **'Zuhören'**
  String get handgriff_schritte_hoeren;

  /// Schritte in der Nacht: Knopf, hält an
  ///
  /// In de, this message translates to:
  /// **'Anhalten'**
  String get handgriff_schritte_halt;

  /// Schritte in der Nacht: Knopf, spielt den selbst gezeichneten Weg ab
  ///
  /// In de, this message translates to:
  /// **'Meine Spur'**
  String get handgriff_schritte_spur;

  /// Schritte in der Nacht: Knopf, zeigt Böden und Türen als Bild und Text
  ///
  /// In de, this message translates to:
  /// **'Mitschrift'**
  String get handgriff_schritte_mitschrift;

  /// Schritte in der Nacht: Knopf, wenn der Weg vollständig ist
  ///
  /// In de, this message translates to:
  /// **'Das war der Weg'**
  String get handgriff_schritte_vergleich;

  /// Schritte in der Nacht: falscher Raum angetippt
  ///
  /// In de, this message translates to:
  /// **'Von hier führt keine Tür dorthin.'**
  String get handgriff_schritte_kein_weg;

  /// Schritte in der Nacht: Der Weg stimmt nur bis zu diesem Raum
  ///
  /// In de, this message translates to:
  /// **'Bis hierher stimmt es: {raum}. Danach klang es anders.'**
  String handgriff_schritte_falsch(String raum);

  /// Schritte in der Nacht: Tipp
  ///
  /// In de, this message translates to:
  /// **'Der nächste Raum war: {raum}.'**
  String handgriff_schritte_tipp(String raum);

  /// Schritte in der Nacht: Name des Bodens
  ///
  /// In de, this message translates to:
  /// **'{boden, select, holz{Holz} stein{Stein} teppich{Teppich} kies{Kies} gras{Gras} schnee{Schnee} other{Sand}}'**
  String handgriff_schritte_boden(String boden);

  /// Schritte in der Nacht: ein Raum in der Mitschrift, n sind Schritte
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{1 Schritt} other{{n} Schritte}} auf {boden}, {seite, select, links{links} rechts{rechts} other{Mitte}}, {nah, select, nah{nah} other{fern}}'**
  String handgriff_schritte_zeile(
    int n,
    String boden,
    String seite,
    String nah,
  );

  /// Schritte in der Nacht: was man beim Weitergehen hört
  ///
  /// In de, this message translates to:
  /// **'{art, select, tuer{Tür} glas{Glastür} gitter{Gitter} vorhang{Vorhang} treppe{{stufen} Stufen} schwelle{Diele knarrt} other{kein Laut}}'**
  String handgriff_schritte_durch(String art, int stufen);

  /// Etwas auf der Straße ansehen (Knopf).
  ///
  /// In de, this message translates to:
  /// **'Ansehen'**
  String get altstadt_ansehen;

  /// Jemanden auf der Straße ansprechen (Knopf).
  ///
  /// In de, this message translates to:
  /// **'Ansprechen'**
  String get altstadt_ansprechen;

  /// Etwas Verlorenes aufheben (Knopf).
  ///
  /// In de, this message translates to:
  /// **'Aufheben'**
  String get altstadt_aufheben;

  /// Name eines Fundstücks, bevor man es aufhebt.
  ///
  /// In de, this message translates to:
  /// **'Da liegt etwas'**
  String get altstadt_etwas;

  /// An einer Stelle nachsehen (Knopf).
  ///
  /// In de, this message translates to:
  /// **'Nachsehen'**
  String get altstadt_nachsehen;

  /// Etwas an seinem Ziel tun (Knopf).
  ///
  /// In de, this message translates to:
  /// **'Erledigen'**
  String get altstadt_erledigen;

  /// Etwas festhalten, das davonlief (Knopf).
  ///
  /// In de, this message translates to:
  /// **'Festhalten'**
  String get altstadt_fangen;

  /// Die Tür zur eigenen Detektei.
  ///
  /// In de, this message translates to:
  /// **'Detektei'**
  String get altstadt_detektei;

  /// In die Detektei gehen (Knopf).
  ///
  /// In de, this message translates to:
  /// **'Hineingehen'**
  String get altstadt_heim;

  /// Antwort im Gespräch: nach einem Gefallen fragen.
  ///
  /// In de, this message translates to:
  /// **'Kann ich helfen?'**
  String get altstadt_helfen;

  /// Antwort im Gespräch: Fundsachen zeigen.
  ///
  /// In de, this message translates to:
  /// **'Gehört das Ihnen?'**
  String get altstadt_zeigen;

  /// Antwort im Gespräch: es beenden.
  ///
  /// In de, this message translates to:
  /// **'Auf Wiedersehen.'**
  String get altstadt_gehen;

  /// Einen Gefallen annehmen.
  ///
  /// In de, this message translates to:
  /// **'Das mache ich gern.'**
  String get altstadt_annehmen;

  /// Einen Gefallen ablehnen; man kann später wieder fragen.
  ///
  /// In de, this message translates to:
  /// **'Heute nicht. Vielleicht später.'**
  String get altstadt_spaeter;

  /// Der Detektiv zeigt eine Fundsache.
  ///
  /// In de, this message translates to:
  /// **'Ich habe etwas gefunden. Gehört das Ihnen?'**
  String get altstadt_gehoert_ihnen;

  /// Jemand hat gerade nichts zu erzählen.
  ///
  /// In de, this message translates to:
  /// **'Guten Tag. Ein andermal gern.'**
  String get altstadt_keine_zeit;

  /// Die Fundsache gehört jemand anderem.
  ///
  /// In de, this message translates to:
  /// **'Nein, meins ist das nicht.'**
  String get altstadt_abwinken_1;

  /// Die Fundsache gehört jemand anderem.
  ///
  /// In de, this message translates to:
  /// **'Das habe ich noch nie gesehen. Fragen Sie weiter.'**
  String get altstadt_abwinken_2;

  /// Die Fundsache gehört jemand anderem.
  ///
  /// In de, this message translates to:
  /// **'Schön wäre es. Aber nein.'**
  String get altstadt_abwinken_3;

  /// Nach dem Aufheben einer Fundsache.
  ///
  /// In de, this message translates to:
  /// **'Wem das wohl gehört?'**
  String get altstadt_wem;

  /// Zurück ins Menü (Knopf).
  ///
  /// In de, this message translates to:
  /// **'Altstadt verlassen'**
  String get altstadt_verlassen;

  /// Frage vor dem Verlassen der freien Altstadt.
  ///
  /// In de, this message translates to:
  /// **'Der Bummel wartet auf dich. Beim nächsten Mal stehst du wieder vor der Detektei.'**
  String get altstadt_gehen_frage;

  /// Weiter in der freien Altstadt (Knopf).
  ///
  /// In de, this message translates to:
  /// **'Weiter durch die Stadt'**
  String get altstadt_weiterbummeln;

  /// Überschrift und Knopf.
  ///
  /// In de, this message translates to:
  /// **'Notizbuch'**
  String get altstadt_notizbuch;

  /// Über einem neuen Bild.
  ///
  /// In de, this message translates to:
  /// **'Neu im Stadtalbum'**
  String get altstadt_neu_motiv;

  /// Über einem erledigten Gefallen.
  ///
  /// In de, this message translates to:
  /// **'Gefallen getan'**
  String get altstadt_neu_gefallen;

  /// Über einer zurückgebrachten Fundsache.
  ///
  /// In de, this message translates to:
  /// **'Zurückgebracht'**
  String get altstadt_neu_sache;

  /// Über einem neuen Kleidungsstück.
  ///
  /// In de, this message translates to:
  /// **'Neu in der Garderobe'**
  String get altstadt_neu_kleid;

  /// Man hat alle Geschichten einer Person gehört.
  ///
  /// In de, this message translates to:
  /// **'Gut bekannt'**
  String get altstadt_neu_bekannt;

  /// Begrüßung beim ersten Besuch der freien Altstadt.
  ///
  /// In de, this message translates to:
  /// **'Heute gibt es keinen Auftrag. Geh, wohin du willst. Sprich mit den Leuten, sieh dich um und nimm die Kamera mit.'**
  String get altstadt_willkommen;

  /// Einblendung, wenn es dämmert.
  ///
  /// In de, this message translates to:
  /// **'Die Laternen gehen an. Wer Feierabend hat, macht noch einen kleinen Umweg.'**
  String get altstadt_es_daemmert;

  /// Einblendung am Abend.
  ///
  /// In de, this message translates to:
  /// **'Es ist Abend. Hinter den Fenstern brennt Licht, und auf der Straße hört man die eigenen Schritte.'**
  String get altstadt_es_wird_nacht;

  /// Knopf der Einblendung.
  ///
  /// In de, this message translates to:
  /// **'Hinausgehen'**
  String get altstadt_hinaus;

  /// Von der Bank aufstehen (Knopf).
  ///
  /// In de, this message translates to:
  /// **'Aufstehen'**
  String get altstadt_aufstehen;

  /// Zeit vergehen lassen (Knopf).
  ///
  /// In de, this message translates to:
  /// **'Bleiben, bis es dämmert'**
  String get altstadt_bis_daemmerung;

  /// Zeit vergehen lassen (Knopf).
  ///
  /// In de, this message translates to:
  /// **'Bleiben, bis es Abend ist'**
  String get altstadt_bis_abend;

  /// Zeit bis zum nächsten Morgen vergehen lassen (Knopf).
  ///
  /// In de, this message translates to:
  /// **'Schluss für heute, bis morgen'**
  String get altstadt_bis_morgen;

  /// In der Detektei.
  ///
  /// In de, this message translates to:
  /// **'Marlies hat Kaffee gekocht und fragt nicht, wo du warst. Der Schirm im Ständer ist noch nass.'**
  String get altstadt_buero_text;

  /// Überschrift über Mänteln und Hüten.
  ///
  /// In de, this message translates to:
  /// **'Garderobe'**
  String get altstadt_garderobe;

  /// Noch keine geschenkte Kleidung.
  ///
  /// In de, this message translates to:
  /// **'Hier hängt nur dein eigener Mantel. Wer Gefallen tut, bekommt manchmal etwas geschenkt.'**
  String get altstadt_garderobe_leer;

  /// Eintrag in der Garderobe.
  ///
  /// In de, this message translates to:
  /// **'Dein eigener Mantel'**
  String get altstadt_eigener_mantel;

  /// Tageszeit.
  ///
  /// In de, this message translates to:
  /// **'Tag'**
  String get altstadt_tag;

  /// Tageszeit.
  ///
  /// In de, this message translates to:
  /// **'Dämmerung'**
  String get altstadt_daemmerung;

  /// Tageszeit.
  ///
  /// In de, this message translates to:
  /// **'Abend'**
  String get altstadt_abend;

  /// Reiter im Notizbuch.
  ///
  /// In de, this message translates to:
  /// **'Gefallen'**
  String get altstadt_gefallen;

  /// Reiter im Notizbuch.
  ///
  /// In de, this message translates to:
  /// **'Leute'**
  String get altstadt_leute;

  /// Reiter im Notizbuch.
  ///
  /// In de, this message translates to:
  /// **'Fotos'**
  String get altstadt_album;

  /// Reiter im Notizbuch.
  ///
  /// In de, this message translates to:
  /// **'Tasche'**
  String get altstadt_tasche;

  /// Notizbuch ohne offene Gefallen.
  ///
  /// In de, this message translates to:
  /// **'Im Augenblick hat dich niemand um etwas gebeten. Wer etwas auf dem Herzen hat, trägt ein kleines Zeichen über dem Kopf.'**
  String get altstadt_keine_gefallen;

  /// Leere rechte Seite im Notizbuch, Blatt Leute.
  ///
  /// In de, this message translates to:
  /// **'Such dir links jemanden aus. Hier steht dann, was du schon weißt.'**
  String get altstadt_buch_leute;

  /// Leere rechte Seite im Notizbuch, Blatt Fotos.
  ///
  /// In de, this message translates to:
  /// **'Hier klebt bald dein erstes Bild. Nimm die Kamera mit nach draußen.'**
  String get altstadt_buch_fotos;

  /// Person im Notizbuch, von der man noch nichts gehört hat.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Geschichte. Redet miteinander, dann steht hier, was du gehört hast.'**
  String get altstadt_buch_noch_nichts;

  /// Leere rechte Seite im Notizbuch, Blatt Gefallen.
  ///
  /// In de, this message translates to:
  /// **'Hier trägst du ein, was geschafft ist.'**
  String get altstadt_buch_nichts_erledigt;

  /// Knopf im Notizbuch: Der Detektiv geht zu dieser Person.
  ///
  /// In de, this message translates to:
  /// **'Hingehen'**
  String get altstadt_hingehen;

  /// Zielzeile, wenn man im Notizbuch jemanden zum Besuchen ausgesucht hat.
  ///
  /// In de, this message translates to:
  /// **'Du willst zu {wer}.'**
  String altstadt_besuch(String wer);

  /// Überschrift über den Geschichten einer Person im Notizbuch.
  ///
  /// In de, this message translates to:
  /// **'Was du gehört hast'**
  String get altstadt_buch_gehoert;

  /// Dieser Gefallen steht oben im Bild (Bildschirmleser).
  ///
  /// In de, this message translates to:
  /// **'Wird im Bild gezeigt'**
  String get altstadt_verfolgt;

  /// Eine Person, die man noch nicht kennt.
  ///
  /// In de, this message translates to:
  /// **'Noch nicht bekannt'**
  String get altstadt_unbekannt;

  /// Leere Tasche.
  ///
  /// In de, this message translates to:
  /// **'Deine Tasche ist leer. In der Stadt geht ständig etwas verloren. Halte die Augen offen.'**
  String get altstadt_tasche_leer;

  /// Wann ein Schritt möglich ist.
  ///
  /// In de, this message translates to:
  /// **'Geht wieder: {wann}'**
  String altstadt_wieder(String wann);

  /// Zeitangabe.
  ///
  /// In de, this message translates to:
  /// **'heute, {zeit}'**
  String altstadt_heute(String zeit);

  /// Zeitangabe.
  ///
  /// In de, this message translates to:
  /// **'morgen, {zeit}'**
  String altstadt_morgen(String zeit);

  /// Zeitangabe.
  ///
  /// In de, this message translates to:
  /// **'{tag} (in {tage} Tagen), {zeit}'**
  String altstadt_am(String tag, int tage, String zeit);

  /// Wie viele Tage man schon hier ist.
  ///
  /// In de, this message translates to:
  /// **'Tag {n}'**
  String altstadt_tag_nr(int n);

  /// Zahl der Gefallen.
  ///
  /// In de, this message translates to:
  /// **'Erledigt: {fertig} von {alle}'**
  String altstadt_erledigt(int alle, int fertig);

  /// Bildschirmleser.
  ///
  /// In de, this message translates to:
  /// **'{gehoert} von {alle} Geschichten gehört'**
  String altstadt_geschichten(int alle, int gehoert);

  /// Stand des Stadtalbums.
  ///
  /// In de, this message translates to:
  /// **'{da} von {alle} Bildern'**
  String altstadt_album_stand(int alle, int da);

  /// Stand der Fundsachen.
  ///
  /// In de, this message translates to:
  /// **'Zurückgebracht: {da} von {alle} Fundsachen'**
  String altstadt_zurueckgebracht(int alle, int da);

  /// Karte der freien Altstadt auf der Seite der Aufträge.
  ///
  /// In de, this message translates to:
  /// **'Lauf ohne Auftrag durch die Stadt. Lerne die Leute kennen, tu ihnen Gefallen, sammle Bilder.'**
  String get altstadt_einleitung;

  /// Name der freien Altstadt.
  ///
  /// In de, this message translates to:
  /// **'Freie Altstadt'**
  String get altstadt_titel;

  /// Stand auf der Karte.
  ///
  /// In de, this message translates to:
  /// **'{gefallen} von {alleGefallen} Gefallen, {bilder} von {alleBilder} Bildern'**
  String altstadt_stand(
    int gefallen,
    int alleGefallen,
    int bilder,
    int alleBilder,
  );

  /// Handgriff Locken (Schildkröte)
  ///
  /// In de, this message translates to:
  /// **'Tippe auf eine Stelle und leg ein Blatt hin. {name} schaut nur geradeaus.'**
  String handgriff_locken_hilfe(String name);

  /// Handgriff Locken (Schildkröte)
  ///
  /// In de, this message translates to:
  /// **'Das sieht {name} von dort nicht. Tippe das Blatt an, dann nimmst du es wieder.'**
  String handgriff_locken_blind(String name);

  /// Handgriff Locken (Schildkröte)
  ///
  /// In de, this message translates to:
  /// **'Eine Erdbeere! {name} hat alles andere vergessen. Du trägst ihn zurück.'**
  String handgriff_locken_beere(String name);

  /// Handgriff Locken (Schildkröte)
  ///
  /// In de, this message translates to:
  /// **'{name} sitzt wieder am Anfang und tut, als wäre nichts gewesen.'**
  String handgriff_locken_neu(String name);

  /// Handgriff Locken (Schildkröte)
  ///
  /// In de, this message translates to:
  /// **'{name} beeilt sich schon.'**
  String handgriff_locken_eilt(String name);

  /// Handgriff Locken (Schildkröte)
  ///
  /// In de, this message translates to:
  /// **'Das sieht er. Und Erdbeeren sieht {name} von dort keine.'**
  String handgriff_locken_tipp(String name);

  /// Handgriff Locken (Schildkröte)
  ///
  /// In de, this message translates to:
  /// **'Von vorn'**
  String get handgriff_locken_vorn;

  /// Handgriff Locken (Schildkröte)
  ///
  /// In de, this message translates to:
  /// **'{n} Blätter'**
  String handgriff_locken_rest(int n);

  /// Handgriff Locken (Schildkröte)
  ///
  /// In de, this message translates to:
  /// **'Reihe {reihe}, Feld {feld}: Hier sieht er ein Blatt.'**
  String handgriff_locken_feld(int reihe, int feld);

  /// Handgriff Lampen (Grubenlampen im Stollen)
  ///
  /// In de, this message translates to:
  /// **'Tippe auf den Gang und häng eine Lampe auf. Sie scheint geradeaus bis zum Fels.'**
  String get handgriff_lampen_hilfe;

  /// Handgriff Lampen (Grubenlampen im Stollen)
  ///
  /// In de, this message translates to:
  /// **'Jeder Strich am Fels heißt: Direkt daneben hängt eine Lampe. Ein Kreis heißt: keine.'**
  String get handgriff_lampen_kreide;

  /// Handgriff Lampen (Grubenlampen im Stollen)
  ///
  /// In de, this message translates to:
  /// **'Hier muss jemand durch. Hell soll es sein, aber hängen darf hier nichts.'**
  String get handgriff_lampen_eingang;

  /// Handgriff Lampen (Grubenlampen im Stollen)
  ///
  /// In de, this message translates to:
  /// **'Zwei Lampen scheinen sich an. Dann sieht dazwischen niemand mehr etwas.'**
  String get handgriff_lampen_blendet;

  /// Handgriff Lampen (Grubenlampen im Stollen)
  ///
  /// In de, this message translates to:
  /// **'Diese Lampe stört. An der Stelle ist jetzt ein Kreuz.'**
  String get handgriff_lampen_weg;

  /// Handgriff Lampen (Grubenlampen im Stollen)
  ///
  /// In de, this message translates to:
  /// **'Diese Lampe hängt richtig. Sieh nach, was sie noch dunkel lässt.'**
  String get handgriff_lampen_tipp;

  /// Handgriff Lampen (Grubenlampen im Stollen)
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =0{Alles hell} =1{Eine dunkle Stelle} other{{n} dunkle Stellen}}'**
  String handgriff_lampen_dunkel(int n);

  /// Handgriff Lampen (Grubenlampen im Stollen)
  ///
  /// In de, this message translates to:
  /// **'Reihe {reihe}, Feld {feld}: {was, select, lampe{eine Lampe} kreuz{hier hängt keine} hell{hell} other{dunkel}}.'**
  String handgriff_lampen_ansage(int reihe, int feld, String was);

  /// Handgriff Lampen (Grubenlampen im Stollen)
  ///
  /// In de, this message translates to:
  /// **'Reihe {reihe}, Feld {feld}: Fels mit Kreide, {n, plural, =0{daneben hängt keine Lampe} =1{daneben hängt eine Lampe} other{daneben hängen {n} Lampen}}.'**
  String handgriff_lampen_ansage_fels(int reihe, int feld, int n);

  /// Handgriff Sterne (Sternbilder nachziehen)
  ///
  /// In de, this message translates to:
  /// **'Finde am Himmel, was auf der Karte steht, und zieh es nach.'**
  String get handgriff_sterne_hilfe;

  /// Handgriff Sterne (Sternbilder nachziehen)
  ///
  /// In de, this message translates to:
  /// **'Gesucht: {bild}. Zieh von Stern zu Stern.'**
  String handgriff_sterne_hilfe_bild(String bild);

  /// Handgriff Sterne (Sternbilder nachziehen)
  ///
  /// In de, this message translates to:
  /// **'Zieh den Strich weiter, bis er fünfmal so lang ist. Dort wartet ein Stern.'**
  String get handgriff_sterne_hilfe_pol;

  /// Handgriff Sterne (Sternbilder nachziehen)
  ///
  /// In de, this message translates to:
  /// **'Unter dem Polarstern liegt Norden. Wo liegt also {wo, select, sued{Süden} ost{Osten} west{Westen} other{Norden}}?'**
  String handgriff_sterne_hilfe_richtung(String wo);

  /// Handgriff Sterne (Sternbilder nachziehen)
  ///
  /// In de, this message translates to:
  /// **'Diese beiden gehören nicht zusammen. Der Himmel hat sich gedreht, die Karte nicht.'**
  String get handgriff_sterne_falsch;

  /// Handgriff Sterne (Sternbilder nachziehen)
  ///
  /// In de, this message translates to:
  /// **'Noch nicht weit genug. Zähl die Kerben mit.'**
  String get handgriff_sterne_pol_kurz;

  /// Handgriff Sterne (Sternbilder nachziehen)
  ///
  /// In de, this message translates to:
  /// **'Zu weit. Fünf Kerben reichen, und ein kleines Stück.'**
  String get handgriff_sterne_pol_weit;

  /// Handgriff Sterne (Sternbilder nachziehen)
  ///
  /// In de, this message translates to:
  /// **'Dort nicht. Such erst den Polarstern, dann dreh dich in Gedanken um.'**
  String get handgriff_sterne_richtung_falsch;

  /// Handgriff Sterne (Sternbilder nachziehen)
  ///
  /// In de, this message translates to:
  /// **'Diese beiden Sterne gehören zusammen.'**
  String get handgriff_sterne_tipp_paar;

  /// Handgriff Sterne (Sternbilder nachziehen)
  ///
  /// In de, this message translates to:
  /// **'Diese Linie ist jetzt da. Such von dort aus weiter.'**
  String get handgriff_sterne_tipp_linie;

  /// Handgriff Sterne (Sternbilder nachziehen)
  ///
  /// In de, this message translates to:
  /// **'Fünf Kerben. Der Stern liegt ein kleines Stück dahinter.'**
  String get handgriff_sterne_tipp_pol;

  /// Handgriff Sterne (Sternbilder nachziehen)
  ///
  /// In de, this message translates to:
  /// **'Dort ist es nicht. Es bleiben weniger übrig.'**
  String get handgriff_sterne_tipp_richtung;

  /// Handgriff Sterne (Sternbilder nachziehen)
  ///
  /// In de, this message translates to:
  /// **'{n} von {alle}'**
  String handgriff_sterne_stand(int n, int alle);

  /// Handgriff Sterne (Sternbilder nachziehen)
  ///
  /// In de, this message translates to:
  /// **'Sternenhimmel. {n} von {alle} Linien gezogen.'**
  String handgriff_sterne_ansage(int n, int alle);

  /// Handgriff Sterne (Sternbilder nachziehen)
  ///
  /// In de, this message translates to:
  /// **'Bug'**
  String get handgriff_sterne_bug;

  /// Handgriff Sterne (Sternbilder nachziehen)
  ///
  /// In de, this message translates to:
  /// **'Heck'**
  String get handgriff_sterne_heck;

  /// Handgriff Sterne (Sternbilder nachziehen)
  ///
  /// In de, this message translates to:
  /// **'Backbord'**
  String get handgriff_sterne_backbord;

  /// Handgriff Sterne (Sternbilder nachziehen)
  ///
  /// In de, this message translates to:
  /// **'Steuerbord'**
  String get handgriff_sterne_steuerbord;

  /// Handgriff Sterne (Sternbilder nachziehen)
  ///
  /// In de, this message translates to:
  /// **'N'**
  String get handgriff_sterne_nord;

  /// Handgriff Sterne (Sternbilder nachziehen)
  ///
  /// In de, this message translates to:
  /// **'O'**
  String get handgriff_sterne_ost;

  /// Handgriff Sterne (Sternbilder nachziehen)
  ///
  /// In de, this message translates to:
  /// **'S'**
  String get handgriff_sterne_sued;

  /// Handgriff Sterne (Sternbilder nachziehen)
  ///
  /// In de, this message translates to:
  /// **'W'**
  String get handgriff_sterne_west;

  /// Handgriff Blicke (den Blicken in einem Bild folgen)
  ///
  /// In de, this message translates to:
  /// **'Folge jedem Blick mit dem Faden.'**
  String get handgriff_blicke_hilfe;

  /// Handgriff Blicke (den Blicken in einem Bild folgen)
  ///
  /// In de, this message translates to:
  /// **'{name}: Zieh das Knäuel, bis der Faden durch die Pupille geht.'**
  String handgriff_blicke_hilfe_faden(String name);

  /// Handgriff Blicke (den Blicken in einem Bild folgen)
  ///
  /// In de, this message translates to:
  /// **'Alle Fäden hängen. Tipp dorthin, wo sie sich treffen.'**
  String get handgriff_blicke_hilfe_treffen;

  /// Handgriff Blicke (den Blicken in einem Bild folgen)
  ///
  /// In de, this message translates to:
  /// **'Zieh die Leinwand nach unten auf.'**
  String get handgriff_blicke_hilfe_rolle;

  /// Handgriff Blicke (den Blicken in einem Bild folgen)
  ///
  /// In de, this message translates to:
  /// **'Schieb den Streifen an den rechten Rand des Bildes.'**
  String get handgriff_blicke_hilfe_anlegen;

  /// Handgriff Blicke (den Blicken in einem Bild folgen)
  ///
  /// In de, this message translates to:
  /// **'Der Faden geht an der Pupille vorbei.'**
  String get handgriff_blicke_vorbei;

  /// Handgriff Blicke (den Blicken in einem Bild folgen)
  ///
  /// In de, this message translates to:
  /// **'Hier kreuzen sich nur zwei oder drei. Such die Stelle, durch die fast alle laufen.'**
  String get handgriff_blicke_daneben;

  /// Handgriff Blicke (den Blicken in einem Bild folgen)
  ///
  /// In de, this message translates to:
  /// **'So schaut {name} wirklich.'**
  String handgriff_blicke_tipp_faden(String name);

  /// Handgriff Blicke (den Blicken in einem Bild folgen)
  ///
  /// In de, this message translates to:
  /// **'Neben dem Rahmen, fast auf Höhe der Wiese.'**
  String get handgriff_blicke_tipp_treffen;

  /// Handgriff Blicke (den Blicken in einem Bild folgen)
  ///
  /// In de, this message translates to:
  /// **'{n} von {alle}'**
  String handgriff_blicke_stand(int n, int alle);

  /// Handgriff Blicke (den Blicken in einem Bild folgen)
  ///
  /// In de, this message translates to:
  /// **'Ein Auge aus der Nähe: {name}. Der Faden zeigt auf {grad} Grad.'**
  String handgriff_blicke_ansage(String name, int grad);

  /// Handgriff Gebote (sehen, wer bei der Auktion wirklich bietet)
  ///
  /// In de, this message translates to:
  /// **'Wer bietet, hebt etwas und schaut dabei den Hammer an. Tipp auf diese Person.'**
  String get handgriff_gebote_hilfe;

  /// Handgriff Gebote (sehen, wer bei der Auktion wirklich bietet)
  ///
  /// In de, this message translates to:
  /// **'Zum Ersten!'**
  String get handgriff_gebote_ruf_eins;

  /// Handgriff Gebote (sehen, wer bei der Auktion wirklich bietet)
  ///
  /// In de, this message translates to:
  /// **'Zum Zweiten!'**
  String get handgriff_gebote_ruf_zwei;

  /// Handgriff Gebote (sehen, wer bei der Auktion wirklich bietet)
  ///
  /// In de, this message translates to:
  /// **'Zum Dritten?'**
  String get handgriff_gebote_ruf_drei;

  /// Handgriff Gebote (sehen, wer bei der Auktion wirklich bietet)
  ///
  /// In de, this message translates to:
  /// **'Das ging zu schnell. Noch einmal von vorn.'**
  String get handgriff_gebote_niemand;

  /// Handgriff Gebote (sehen, wer bei der Auktion wirklich bietet)
  ///
  /// In de, this message translates to:
  /// **'Das war kein Gebot. {name} hat etwas anderes gemacht.'**
  String handgriff_gebote_falsch(String name);

  /// Handgriff Gebote (sehen, wer bei der Auktion wirklich bietet)
  ///
  /// In de, this message translates to:
  /// **'Der Rahmen des Bildes'**
  String get handgriff_gebote_rahmen;

  /// Handgriff Gebote (sehen, wer bei der Auktion wirklich bietet)
  ///
  /// In de, this message translates to:
  /// **'Wer im Schatten sitzt, schaut nicht her. Achte auf die Augen, während die Hand oben ist.'**
  String get handgriff_gebote_tipp_blick;

  /// Handgriff Gebote (sehen, wer bei der Auktion wirklich bietet)
  ///
  /// In de, this message translates to:
  /// **'Im Saal schaut niemand her. Sieh dich dort um, wo keiner sitzt.'**
  String get handgriff_gebote_tipp_bild;

  /// Handgriff Gebote (sehen, wer bei der Auktion wirklich bietet)
  ///
  /// In de, this message translates to:
  /// **'{n} von {alle}'**
  String handgriff_gebote_stand(int n, int alle);

  /// Handgriff Gebote (sehen, wer bei der Auktion wirklich bietet)
  ///
  /// In de, this message translates to:
  /// **'{name}: {geste, select, karte{hebt eine Karte} nase{reibt sich die Nase} winken{winkt} faecher{fächelt} buch{hebt ein Buch} strecken{streckt sich} niesen{niest} finger{ein weißer Finger hebt sich} other{sitzt still}}, {blick, select, ja{Blick zum Hammer} other{Blick zur Seite}}.'**
  String handgriff_gebote_ansage(String name, String geste, String blick);

  /// Handgriff Magnet (im See angeln)
  ///
  /// In de, this message translates to:
  /// **'Lass den Magneten hinunter und zieh langsam wieder hoch.'**
  String get handgriff_magnet_hilfe;

  /// Handgriff Magnet (im See angeln)
  ///
  /// In de, this message translates to:
  /// **'Führ den Magneten langsam über den Grund.'**
  String get handgriff_magnet_hilfe_suchen;

  /// Handgriff Magnet (im See angeln)
  ///
  /// In de, this message translates to:
  /// **'Etwas hängt daran. Zieh es nach oben, aber nicht zu schnell.'**
  String get handgriff_magnet_hilfe_hoch;

  /// Handgriff Magnet (im See angeln)
  ///
  /// In de, this message translates to:
  /// **'Zu schnell. Es ist wieder hinuntergefallen.'**
  String get handgriff_magnet_ab;

  /// Handgriff Magnet (im See angeln)
  ///
  /// In de, this message translates to:
  /// **'Dort unten blinkt etwas.'**
  String get handgriff_magnet_tipp_wo;

  /// Handgriff Magnet (im See angeln)
  ///
  /// In de, this message translates to:
  /// **'Der Magnet hängt richtig. Jetzt ganz ruhig nach oben.'**
  String get handgriff_magnet_tipp_langsam;

  /// Handgriff Magnet (im See angeln)
  ///
  /// In de, this message translates to:
  /// **'{n} von {alle} geangelt'**
  String handgriff_magnet_stand(int n, int alle);

  /// Handgriff Magnet (im See angeln)
  ///
  /// In de, this message translates to:
  /// **'Magnet {tief, select, oben{knapp unter der Oberfläche} mitte{auf halber Tiefe} other{am Grund}}, {seite, select, links{links} rechts{rechts} other{in der Mitte}}.{haengt, select, ja{ Etwas hängt daran.} other{}}'**
  String handgriff_magnet_ansage(String tief, String seite, String haengt);

  /// Handgriff Klopfen (durch den Fels reden)
  ///
  /// In de, this message translates to:
  /// **'Da klopft jemand. Du schreibst jeden Schlag mit.'**
  String get handgriff_klopfen_hilfe_hoeren;

  /// Handgriff Klopfen (durch den Fels reden)
  ///
  /// In de, this message translates to:
  /// **'Erst die Reihe, dann die Spalte. Tippe den Buchstaben an.'**
  String get handgriff_klopfen_hilfe_lesen;

  /// Handgriff Klopfen (durch den Fels reden)
  ///
  /// In de, this message translates to:
  /// **'Was klopfst du zurück?'**
  String get handgriff_klopfen_hilfe_waehlen;

  /// Handgriff Klopfen (durch den Fels reden)
  ///
  /// In de, this message translates to:
  /// **'Tippe an den Fels: In welcher Reihe steht {b}?'**
  String handgriff_klopfen_hilfe_reihe(String b);

  /// Handgriff Klopfen (durch den Fels reden)
  ///
  /// In de, this message translates to:
  /// **'Und jetzt die Spalte: Wo in der Reihe steht {b}?'**
  String handgriff_klopfen_hilfe_spalte(String b);

  /// Handgriff Klopfen (durch den Fels reden)
  ///
  /// In de, this message translates to:
  /// **'Der ist es nicht. Zähl noch einmal: erst nach unten, dann nach rechts.'**
  String get handgriff_klopfen_andersherum;

  /// Handgriff Klopfen (durch den Fels reden)
  ///
  /// In de, this message translates to:
  /// **'Das war kein {b}. Drüben klopft jemand ungeduldig. Noch einmal.'**
  String handgriff_klopfen_verzaehlt(String b);

  /// Handgriff Klopfen (durch den Fels reden)
  ///
  /// In de, this message translates to:
  /// **'Dieser hier.'**
  String get handgriff_klopfen_tipp_lesen;

  /// Handgriff Klopfen (durch den Fels reden)
  ///
  /// In de, this message translates to:
  /// **'Hier steht er. Zähl von oben, dann von links.'**
  String get handgriff_klopfen_tipp_klopfen;

  /// Handgriff Klopfen (durch den Fels reden)
  ///
  /// In de, this message translates to:
  /// **'Noch einmal hören'**
  String get handgriff_klopfen_nochmal;

  /// Handgriff Klopfen (durch den Fels reden)
  ///
  /// In de, this message translates to:
  /// **'Reihe fertig'**
  String get handgriff_klopfen_reihe_fertig;

  /// Handgriff Klopfen (durch den Fels reden)
  ///
  /// In de, this message translates to:
  /// **'Spalte fertig'**
  String get handgriff_klopfen_spalte_fertig;

  /// Handgriff Klopfen (durch den Fels reden)
  ///
  /// In de, this message translates to:
  /// **'{n} von {alle}'**
  String handgriff_klopfen_stand(int n, int alle);

  /// Handgriff Klopfen (durch den Fels reden)
  ///
  /// In de, this message translates to:
  /// **'Von drüben: Reihe {reihe}, Spalte {spalte}.'**
  String handgriff_klopfen_ansage(int reihe, int spalte);

  /// Handgriff Klopfen (durch den Fels reden)
  ///
  /// In de, this message translates to:
  /// **'Der Fels. Tippe, um zu klopfen.'**
  String get handgriff_klopfen_fels;

  /// Handgriff Fernrohr
  ///
  /// In de, this message translates to:
  /// **'Schieb das Rohr über das Bild und stell scharf.'**
  String get handgriff_fernrohr_hilfe;

  /// Handgriff Fernrohr
  ///
  /// In de, this message translates to:
  /// **'{n} von {alle}'**
  String handgriff_fernrohr_stand(int n, int alle);

  /// Handgriff Fernrohr
  ///
  /// In de, this message translates to:
  /// **'Schärfe'**
  String get handgriff_fernrohr_schaerfe;

  /// Handgriff Fernrohr
  ///
  /// In de, this message translates to:
  /// **'Weiter links.'**
  String get handgriff_fernrohr_links;

  /// Handgriff Fernrohr
  ///
  /// In de, this message translates to:
  /// **'Weiter rechts.'**
  String get handgriff_fernrohr_rechts;

  /// Handgriff Fernrohr
  ///
  /// In de, this message translates to:
  /// **'Weiter oben.'**
  String get handgriff_fernrohr_hoch;

  /// Handgriff Fernrohr
  ///
  /// In de, this message translates to:
  /// **'Weiter unten.'**
  String get handgriff_fernrohr_runter;

  /// Handgriff Fernrohr
  ///
  /// In de, this message translates to:
  /// **'Hier ist etwas, aber weiter weg. Stell die Ferne scharf.'**
  String get handgriff_fernrohr_ferner;

  /// Handgriff Fernrohr
  ///
  /// In de, this message translates to:
  /// **'Hier ist etwas, aber näher. Stell die Nähe scharf.'**
  String get handgriff_fernrohr_naeher;

  /// Handgriff Stillhalten
  ///
  /// In de, this message translates to:
  /// **'Tu nichts. Drück nichts an. Schau nur hin.'**
  String get handgriff_stille_hilfe;

  /// Handgriff Stillhalten
  ///
  /// In de, this message translates to:
  /// **'Er macht sich klein und geht einen Schritt zurück.'**
  String get handgriff_stille_schreck;

  /// Handgriff Stillhalten auf der Bank
  ///
  /// In de, this message translates to:
  /// **'Er macht sich klein und rückt wieder ein Stück weg.'**
  String get handgriff_stille_schreck_bank;

  /// Handgriff Danebensehen
  ///
  /// In de, this message translates to:
  /// **'Wo du hinsiehst, ist nichts. Sieh an den Kindern vorbei und tippe dann das richtige an.'**
  String get handgriff_daneben_hilfe;

  /// Handgriff Danebensehen
  ///
  /// In de, this message translates to:
  /// **'Dort sitzt es. Sieh nicht hin, sieh daneben.'**
  String get handgriff_daneben_tipp;

  /// Handgriff Danebensehen
  ///
  /// In de, this message translates to:
  /// **'„Ich bin das nicht“, sagt jemand sehr höflich.'**
  String get handgriff_daneben_falsch;

  /// Handgriff Blinde Kuh (mit verbundenen Augen fangen und erraten)
  ///
  /// In de, this message translates to:
  /// **'Geh dorthin, wo du jemanden hörst, und greif zu.'**
  String get handgriff_kuh_hilfe;

  /// Handgriff Blinde Kuh (mit verbundenen Augen fangen und erraten)
  ///
  /// In de, this message translates to:
  /// **'Wen hast du am Ärmel? Horch, fühl nach und sag den Namen.'**
  String get handgriff_kuh_wer;

  /// Handgriff Blinde Kuh (mit verbundenen Augen fangen und erraten)
  ///
  /// In de, this message translates to:
  /// **'Horchen'**
  String get handgriff_kuh_horchen;

  /// Handgriff Blinde Kuh (mit verbundenen Augen fangen und erraten)
  ///
  /// In de, this message translates to:
  /// **'Hand'**
  String get handgriff_kuh_hand;

  /// Handgriff Blinde Kuh (mit verbundenen Augen fangen und erraten)
  ///
  /// In de, this message translates to:
  /// **'Ärmel'**
  String get handgriff_kuh_aermel;

  /// Handgriff Blinde Kuh (mit verbundenen Augen fangen und erraten)
  ///
  /// In de, this message translates to:
  /// **'Kalt, rund und sehr geduldig. Das war eine Säule oder eine Wand.'**
  String get handgriff_kuh_stoss;

  /// Handgriff Blinde Kuh (mit verbundenen Augen fangen und erraten)
  ///
  /// In de, this message translates to:
  /// **'Huch!'**
  String get handgriff_kuh_huch;

  /// Handgriff Blinde Kuh (mit verbundenen Augen fangen und erraten)
  ///
  /// In de, this message translates to:
  /// **'„Falsch!“, ruft jemand und ist schon wieder weg.'**
  String get handgriff_kuh_falsch;

  /// Handgriff Blinde Kuh (mit verbundenen Augen fangen und erraten)
  ///
  /// In de, this message translates to:
  /// **'Ganz in deiner Nähe hält jemand die Luft an und rührt sich nicht mehr.'**
  String get handgriff_kuh_tipp;

  /// Handgriff Blinde Kuh (mit verbundenen Augen fangen und erraten)
  ///
  /// In de, this message translates to:
  /// **'Du horchst und fühlst noch einmal in aller Ruhe.'**
  String get handgriff_kuh_tipp_tasten;

  /// Handgriff Blinde Kuh (mit verbundenen Augen fangen und erraten)
  ///
  /// In de, this message translates to:
  /// **'{name} kann es nicht sein.'**
  String handgriff_kuh_tipp_name(String name);

  /// Handgriff Blinde Kuh (mit verbundenen Augen fangen und erraten)
  ///
  /// In de, this message translates to:
  /// **'Es bleibt nur ein Name übrig: {name}.'**
  String handgriff_kuh_tipp_nur(String name);

  /// Handgriff Blinde Kuh (mit verbundenen Augen fangen und erraten)
  ///
  /// In de, this message translates to:
  /// **'Du hörst: {ruf}. {wo, select, links{Links von dir.} rechts{Rechts von dir.} vorn{Vor dir.} other{Hinter dir.}}'**
  String handgriff_kuh_ansage(String ruf, String wo);

  /// Handgriff Wunderkerzen (Licht von Paar zu Paar weitergeben)
  ///
  /// In de, this message translates to:
  /// **'Nimm das Streichholz und zieh es schnell über die Schachtel.'**
  String get handgriff_kerze_hilfe;

  /// Handgriff Wunderkerzen (Licht von Paar zu Paar weitergeben)
  ///
  /// In de, this message translates to:
  /// **'Jetzt hinüber zu einer Wunderkerze. Halt die Flamme daran, bis sie sprüht.'**
  String get handgriff_kerze_holz;

  /// Handgriff Wunderkerzen (Licht von Paar zu Paar weitergeben)
  ///
  /// In de, this message translates to:
  /// **'Nimm eine brennende Wunderkerze und halt sie an die daneben.'**
  String get handgriff_kerze_weiter;

  /// Handgriff Wunderkerzen (Licht von Paar zu Paar weitergeben)
  ///
  /// In de, this message translates to:
  /// **'Da steht noch niemand mit Licht daneben. Fang bei den Nachbarn an.'**
  String get handgriff_kerze_weit;

  /// Handgriff Wunderkerzen (Licht von Paar zu Paar weitergeben)
  ///
  /// In de, this message translates to:
  /// **'Eine Böe. Warte, bis sie vorbei ist.'**
  String get handgriff_kerze_wind;

  /// Handgriff Wunderkerzen (Licht von Paar zu Paar weitergeben)
  ///
  /// In de, this message translates to:
  /// **'{n} von {alle}'**
  String handgriff_kerze_stand(int n, int alle);

  /// Handgriff Takt (klopfen, bis alle zusammen zählen)
  ///
  /// In de, this message translates to:
  /// **'Klopf auf den Tisch, wenn der Ring die Glocke erreicht. Einmal je Sekunde.'**
  String get handgriff_takt_hilfe;

  /// Handgriff Takt (klopfen, bis alle zusammen zählen)
  ///
  /// In de, this message translates to:
  /// **'Ein bisschen zu früh. Hör auf die Uhr.'**
  String get handgriff_takt_frueh;

  /// Handgriff Takt (klopfen, bis alle zusammen zählen)
  ///
  /// In de, this message translates to:
  /// **'Ein bisschen zu spät. Hör auf die Uhr.'**
  String get handgriff_takt_spaet;

  /// Handgriff Takt (klopfen, bis alle zusammen zählen)
  ///
  /// In de, this message translates to:
  /// **'Beim nächsten Tick geht es von allein. Danach wieder du.'**
  String get handgriff_takt_tipp;

  /// Handgriff Takt (klopfen, bis alle zusammen zählen)
  ///
  /// In de, this message translates to:
  /// **'{n} von {alle}'**
  String handgriff_takt_stand(int n, int alle);

  /// Handgriff Schleifen (eine Schere am Schleifstein stumpf machen)
  ///
  /// In de, this message translates to:
  /// **'Tritt ein paarmal auf das Pedal, bis der Stein läuft.'**
  String get handgriff_schleifen_hilfe;

  /// Handgriff Schleifen (eine Schere am Schleifstein stumpf machen)
  ///
  /// In de, this message translates to:
  /// **'Jetzt drück die Schere auf den Stein und zieh sie der Länge nach darüber.'**
  String get handgriff_schleifen_schere;

  /// Handgriff Schleifen (eine Schere am Schleifstein stumpf machen)
  ///
  /// In de, this message translates to:
  /// **'Der Stein ist müde. Tritt noch einmal auf das Pedal.'**
  String get handgriff_schleifen_langsam;

  /// Handgriff Schleifen (eine Schere am Schleifstein stumpf machen)
  ///
  /// In de, this message translates to:
  /// **'Dort, wo es blitzt, ist sie noch scharf.'**
  String get handgriff_schleifen_tipp;

  /// Handgriff Vermittlung (alte Telefonvermittlung mit Schnüren und Kurbel)
  ///
  /// In de, this message translates to:
  /// **'Tippe auf ein Lämpchen, das blinkt, und hör hinein.'**
  String get handgriff_vermittlung_hilfe;

  /// Handgriff Vermittlung (alte Telefonvermittlung mit Schnüren und Kurbel)
  ///
  /// In de, this message translates to:
  /// **'Jetzt nimm die Schnur und steck sie unten in den richtigen Anschluss.'**
  String get handgriff_vermittlung_stecken;

  /// Handgriff Vermittlung (alte Telefonvermittlung mit Schnüren und Kurbel)
  ///
  /// In de, this message translates to:
  /// **'Dreh die Kurbel, immer rechtsherum.'**
  String get handgriff_vermittlung_kurbel;

  /// Handgriff Regler (Mischpult, Zeigerinstrument und Uhr)
  ///
  /// In de, this message translates to:
  /// **'Schieb den Regler ganz rechts langsam nach oben.'**
  String get handgriff_regler_hilfe;

  /// Handgriff Regler (Mischpult, Zeigerinstrument und Uhr)
  ///
  /// In de, this message translates to:
  /// **'Zu weit! Es pfeift. Zieh ein Stück zurück.'**
  String get handgriff_regler_pfeift;

  /// Handgriff Regler (Mischpult, Zeigerinstrument und Uhr)
  ///
  /// In de, this message translates to:
  /// **'Die Nadel stand nicht im Grünen. Noch einmal, in aller Ruhe.'**
  String get handgriff_regler_nochmal;

  /// Handgriff Regler (Mischpult, Zeigerinstrument und Uhr)
  ///
  /// In de, this message translates to:
  /// **'Bis zur Mitte, und dann ruhig halten. Die Nadel soll im Grünen bleiben.'**
  String get handgriff_regler_tipp;

  /// Handgriff Wählscheibe (Telefon, dessen Nummer auf einem Zettel umschrieben ist)
  ///
  /// In de, this message translates to:
  /// **'Finger ins Loch, drehen bis zum Anschlag, loslassen.'**
  String get handgriff_waehlen_hilfe;

  /// Handgriff Wählscheibe (Telefon, dessen Nummer auf einem Zettel umschrieben ist)
  ///
  /// In de, this message translates to:
  /// **'Ganz bis zum Anschlag drehen, sonst zählt es nicht.'**
  String get handgriff_waehlen_anschlag;

  /// Handgriff Wählscheibe (Telefon, dessen Nummer auf einem Zettel umschrieben ist)
  ///
  /// In de, this message translates to:
  /// **'Falsch verbunden. Lies den Zettel noch einmal.'**
  String get handgriff_waehlen_falsch;

  /// Handgriff Einschenken (Kanne über Tassen neigen)
  ///
  /// In de, this message translates to:
  /// **'Halt die Kanne fest und zieh nach unten, dann neigt sie sich. Schenk jede Tasse bis zum Strich ein.'**
  String get handgriff_einschenken_hilfe;

  /// Handgriff Einschenken (Kanne über Tassen neigen)
  ///
  /// In de, this message translates to:
  /// **'Das ging daneben. Gut, dass ein Lappen daliegt.'**
  String get handgriff_einschenken_daneben;

  /// Handgriff Einschenken (Kanne über Tassen neigen)
  ///
  /// In de, this message translates to:
  /// **'Zu voll! Tipp die Tasse an und trink einen Schluck ab.'**
  String get handgriff_einschenken_voll;

  /// Handgriff Einschenken (Kanne über Tassen neigen)
  ///
  /// In de, this message translates to:
  /// **'Bis zum hellen Strich, und dann rechtzeitig loslassen.'**
  String get handgriff_einschenken_tipp;

  /// Handgriff Zwinkern (im Fernsehstudio eine Leiche mit offenen Augen spielen)
  ///
  /// In de, this message translates to:
  /// **'Tipp, um zu blinzeln. Nur nicht, solange das rote Licht brennt.'**
  String get handgriff_zwinkern_hilfe;

  /// Handgriff Zwinkern (im Fernsehstudio eine Leiche mit offenen Augen spielen)
  ///
  /// In de, this message translates to:
  /// **'Schnitt! Die Leiche hat geblinzelt. Alles noch einmal.'**
  String get handgriff_zwinkern_schnitt;

  /// Handgriff Zwinkern (im Fernsehstudio eine Leiche mit offenen Augen spielen)
  ///
  /// In de, this message translates to:
  /// **'Blinzle ganz zum Schluss, beim dritten Lämpchen.'**
  String get handgriff_zwinkern_tipp;

  /// Handgriff Bilderschrift (mit einer Laterne eine Grabwand absuchen)
  ///
  /// In de, this message translates to:
  /// **'Zieh die Laterne über die Wand. Tipp an, was du suchst.'**
  String get handgriff_wandschrift_hilfe;

  /// Handgriff Bilderschrift (mit einer Laterne eine Grabwand absuchen)
  ///
  /// In de, this message translates to:
  /// **'Da liegt Staub darüber. Wisch ihn weg.'**
  String get handgriff_wandschrift_staub;

  /// Handgriff Bilderschrift (mit einer Laterne eine Grabwand absuchen)
  ///
  /// In de, this message translates to:
  /// **'Das ist es nicht. Sieh genau hin.'**
  String get handgriff_wandschrift_falsch;

  /// Handgriff Bilderschrift (mit einer Laterne eine Grabwand absuchen)
  ///
  /// In de, this message translates to:
  /// **'Hier ungefähr. Sieh genau hin.'**
  String get handgriff_wandschrift_tipp;

  /// Handgriff Bilderschrift (mit einer Laterne eine Grabwand absuchen)
  ///
  /// In de, this message translates to:
  /// **'{n} von {alle}'**
  String handgriff_wandschrift_stand(int n, int alle);

  /// Handgriff Zwerge (Gartenzwergen ihre Schilder umhängen)
  ///
  /// In de, this message translates to:
  /// **'Tipp den Zwerg an, zu dem das Schild passt. Tipp auf das Schild für das nächste.'**
  String get handgriff_zwerge_hilfe;

  /// Handgriff Zwerge (Gartenzwergen ihre Schilder umhängen)
  ///
  /// In de, this message translates to:
  /// **'Das ist nicht seins. Er lächelt trotzdem.'**
  String get handgriff_zwerge_falsch;

  /// Handgriff Trocknen (einen nassen Hut vor dem Ofen drehen)
  ///
  /// In de, this message translates to:
  /// **'Zieh am Hut, um ihn zu drehen. Dunkle Seiten sind noch nass.'**
  String get handgriff_trocknen_hilfe;

  /// Handgriff Trocknen (einen nassen Hut vor dem Ofen drehen)
  ///
  /// In de, this message translates to:
  /// **'Es riecht angebrannt. Schnell weiterdrehen!'**
  String get handgriff_trocknen_brenzlig;

  /// Handgriff Trocknen (einen nassen Hut vor dem Ofen drehen)
  ///
  /// In de, this message translates to:
  /// **'Die nasseste Seite zum Feuer. Nicht zu lange warten, und nicht kreiseln.'**
  String get handgriff_trocknen_tipp;

  /// Handgriff Tragen (zu zweit eine Torte tragen)
  ///
  /// In de, this message translates to:
  /// **'Zieh nach links oder rechts, um das Brett zu kippen. Die Torte rutscht dorthin.'**
  String get handgriff_tragen_hilfe;

  /// Handgriff Tragen (zu zweit eine Torte tragen)
  ///
  /// In de, this message translates to:
  /// **'Halt! Sie rutscht. Alle bleiben stehen.'**
  String get handgriff_tragen_rutscht;

  /// Handgriff Tragen (zu zweit eine Torte tragen)
  ///
  /// In de, this message translates to:
  /// **'Einen Augenblick hält der andere mit. Kleine Bewegungen, und früh.'**
  String get handgriff_tragen_tipp;

  /// Handgriff Kurve (Temperaturschreiber lesen)
  ///
  /// In de, this message translates to:
  /// **'Zieh das Papier nach oben, dann läuft die Nacht zurück. Tippe auf die Stelle, die auf dem Zettel steht.'**
  String get handgriff_kurve_hilfe;

  /// Handgriff Kurve (Temperaturschreiber lesen)
  ///
  /// In de, this message translates to:
  /// **'Hier ist auch etwas passiert. Aber nicht das.'**
  String get handgriff_kurve_anders;

  /// Handgriff Sicherungen (am Sicherungskasten schalten)
  ///
  /// In de, this message translates to:
  /// **'Tippe auf einen Schalter und sieh auf die Nadel. Im orangen Feld wird die Sicherung heiß.'**
  String get handgriff_sicherungen_hilfe;

  /// Handgriff Sicherungen (am Sicherungskasten schalten)
  ///
  /// In de, this message translates to:
  /// **'Es knallt. Dreh eine neue Sicherung hinein.'**
  String get handgriff_sicherungen_knall;

  /// Handgriff Sicherungen (am Sicherungskasten schalten)
  ///
  /// In de, this message translates to:
  /// **'Zieh im Kreis um die Sicherung. Erst die alte hinaus, dann die neue hinein.'**
  String get handgriff_sicherungen_drehen;

  /// Handgriff Taschenuhr (eine Uhr öffnen)
  ///
  /// In de, this message translates to:
  /// **'Greif nach dem, was zuerst drankommt. Dann ziehen, hebeln oder im Kreis drehen, immer gegen den Uhrzeiger.'**
  String get handgriff_taschenuhr_hilfe;

  /// Handgriff Taschenuhr (eine Uhr öffnen)
  ///
  /// In de, this message translates to:
  /// **'Noch nicht. Etwas anderes kommt vorher.'**
  String get handgriff_taschenuhr_zufrueh;

  /// Handgriff Taschenuhr (eine Uhr öffnen)
  ///
  /// In de, this message translates to:
  /// **'Langsamer. Klick für Klick.'**
  String get handgriff_taschenuhr_eile;

  /// Handgriff Kochen
  ///
  /// In de, this message translates to:
  /// **'Nimm, was als Erstes hineingehört, und bring es zum Topf. Antippen geht auch.'**
  String get handgriff_kochen_hilfe;

  /// Handgriff Kochen
  ///
  /// In de, this message translates to:
  /// **'Zieh das Messer nach unten, Schnitt für Schnitt.'**
  String get handgriff_kochen_schneiden;

  /// Handgriff Kochen
  ///
  /// In de, this message translates to:
  /// **'Rühr im Kreis. Nicht zu schnell.'**
  String get handgriff_kochen_ruehren;

  /// Handgriff Kochen
  ///
  /// In de, this message translates to:
  /// **'Drück den Teig mit langen Strichen weg, immer in eine andere Richtung.'**
  String get handgriff_kochen_kneten;

  /// Handgriff Kochen
  ///
  /// In de, this message translates to:
  /// **'Leg die Fladen nebeneinander auf die heiße Platte.'**
  String get handgriff_kochen_formen;

  /// Handgriff Kochen
  ///
  /// In de, this message translates to:
  /// **'Das kommt später.'**
  String get handgriff_kochen_spaeter;

  /// Handgriff Kochen
  ///
  /// In de, this message translates to:
  /// **'Erst umrühren.'**
  String get handgriff_kochen_erst;

  /// Handgriff Kochen
  ///
  /// In de, this message translates to:
  /// **'Erst kneten.'**
  String get handgriff_kochen_erst_kneten;

  /// Handgriff Kochen
  ///
  /// In de, this message translates to:
  /// **'Langsamer. Es spritzt.'**
  String get handgriff_kochen_eile;

  /// Handgriff Kochen
  ///
  /// In de, this message translates to:
  /// **'Rühren! Es setzt an.'**
  String get handgriff_kochen_brennt;

  /// Handgriff Kochen
  ///
  /// In de, this message translates to:
  /// **'Du siehst nichts mehr. Warte, bis die Tränen getrocknet sind.'**
  String get handgriff_kochen_weint;

  /// Handgriff Kochen
  ///
  /// In de, this message translates to:
  /// **'Nicht nachsehen.'**
  String get handgriff_kochen_nachsehen;

  /// Handgriff Kochen, Tipp
  ///
  /// In de, this message translates to:
  /// **'Als Nächstes: {was}.'**
  String handgriff_kochen_naechstes(String was);

  /// Handgriff Maschine
  ///
  /// In de, this message translates to:
  /// **'Greif ein Teil und bewege es, wie es sich bewegen lässt. Antippen geht auch.'**
  String get handgriff_maschine_hilfe;

  /// Handgriff Maschine
  ///
  /// In de, this message translates to:
  /// **'Noch nicht. Etwas anderes kommt vorher.'**
  String get handgriff_maschine_spaeter;

  /// Handgriff Maschine
  ///
  /// In de, this message translates to:
  /// **'Langsam. Das Ding ist älter als du.'**
  String get handgriff_maschine_eile;

  /// Handgriff Maschine
  ///
  /// In de, this message translates to:
  /// **'Eins nach dem anderen.'**
  String get handgriff_maschine_laeuten;

  /// Handgriff Maschine
  ///
  /// In de, this message translates to:
  /// **'Mehr Schwung, und nicht loslassen.'**
  String get handgriff_maschine_lahm;

  /// Handgriff Maschine
  ///
  /// In de, this message translates to:
  /// **'Finger weg. Jetzt heißt es warten.'**
  String get handgriff_maschine_ungeduld;

  /// Handgriff Maschine
  ///
  /// In de, this message translates to:
  /// **'Zu früh. Es hängt noch in der Luft.'**
  String get handgriff_maschine_zukurz;

  /// Handgriff Maschine
  ///
  /// In de, this message translates to:
  /// **'Zu spät. Es stößt an und federt zurück.'**
  String get handgriff_maschine_zuweit;

  /// Handgriff Chemie
  ///
  /// In de, this message translates to:
  /// **'Nimm etwas vom Tisch und halte es dorthin, wo es gebraucht wird. Antippen geht auch.'**
  String get handgriff_chemie_hilfe;

  /// Handgriff Chemie
  ///
  /// In de, this message translates to:
  /// **'Noch nicht. Etwas anderes kommt vorher.'**
  String get handgriff_chemie_spaeter;

  /// Handgriff Chemie
  ///
  /// In de, this message translates to:
  /// **'Warm genug. Stell das Glas zurück.'**
  String get handgriff_chemie_warm;

  /// Handgriff Chemie
  ///
  /// In de, this message translates to:
  /// **'Einer. Weg mit der Flasche, bevor der zweite fällt.'**
  String get handgriff_chemie_einer;

  /// Handgriff Chemie
  ///
  /// In de, this message translates to:
  /// **'Nass genug. Zieh das Papier heraus.'**
  String get handgriff_chemie_nass;

  /// Handgriff Chemie
  ///
  /// In de, this message translates to:
  /// **'Es kocht fast über. Halte es höher.'**
  String get handgriff_chemie_brodelt;

  /// Handgriff Chemie
  ///
  /// In de, this message translates to:
  /// **'Das war einer zu viel. Noch einmal von vorn.'**
  String get handgriff_chemie_zuviel;

  /// Handgriff Chemie
  ///
  /// In de, this message translates to:
  /// **'Zu schnell. Zähl langsamer.'**
  String get handgriff_chemie_eile;

  /// Handgriff Tasten (im Dunkeln eine Uhr fühlen)
  ///
  /// In de, this message translates to:
  /// **'Leg den Daumen auf die Uhr und fahr langsam darüber. Dann stell die Uhr im Kopf danach.'**
  String get handgriff_tasten_hilfe;

  /// Handgriff Tasten (im Dunkeln eine Uhr fühlen)
  ///
  /// In de, this message translates to:
  /// **'Vorsicht, die Zeiger liegen offen! Langsam tasten, nicht wischen.'**
  String get handgriff_tasten_hastig;

  /// Handgriff Tasten (im Dunkeln eine Uhr fühlen)
  ///
  /// In de, this message translates to:
  /// **'Das passt noch nicht. Fühl noch einmal nach.'**
  String get handgriff_tasten_falsch;

  /// Handgriff Tasten (im Dunkeln eine Uhr fühlen)
  ///
  /// In de, this message translates to:
  /// **'Der lange Zeiger stimmt. Fühl den kurzen, dicken noch einmal.'**
  String get handgriff_tasten_falsch_kurz;

  /// Handgriff Tasten (im Dunkeln eine Uhr fühlen)
  ///
  /// In de, this message translates to:
  /// **'Der kurze Zeiger stimmt fast. Fühl den langen, dünnen noch einmal.'**
  String get handgriff_tasten_falsch_lang;

  /// Handgriff Tasten (im Dunkeln eine Uhr fühlen)
  ///
  /// In de, this message translates to:
  /// **'Zwei Punkte nebeneinander: Dort ist die Zwölf.'**
  String get handgriff_tasten_tipp_oben;

  /// Handgriff Tasten (im Dunkeln eine Uhr fühlen)
  ///
  /// In de, this message translates to:
  /// **'Der lange, dünne Zeiger zeigt die Minuten.'**
  String get handgriff_tasten_tipp_lang;

  /// Handgriff Tasten (im Dunkeln eine Uhr fühlen)
  ///
  /// In de, this message translates to:
  /// **'Der kurze, dicke Zeiger zeigt die Stunde. Liegt er zwischen zweien, gilt die frühere.'**
  String get handgriff_tasten_tipp_kurz;

  /// Handgriff Tasten (im Dunkeln eine Uhr fühlen)
  ///
  /// In de, this message translates to:
  /// **'Früher'**
  String get handgriff_tasten_frueher;

  /// Handgriff Tasten (im Dunkeln eine Uhr fühlen)
  ///
  /// In de, this message translates to:
  /// **'Später'**
  String get handgriff_tasten_spaeter;

  /// Handgriff Tasten (im Dunkeln eine Uhr fühlen)
  ///
  /// In de, this message translates to:
  /// **'So spät ist es'**
  String get handgriff_tasten_pruefen;

  /// Handgriff Waage (Rollen wiegen)
  ///
  /// In de, this message translates to:
  /// **'Leg eine Rolle auf die Waage. Dann schieb die beiden Gewichte, bis der Balken gerade steht.'**
  String get handgriff_waage_hilfe;

  /// Handgriff Waage (Rollen wiegen)
  ///
  /// In de, this message translates to:
  /// **'Die ist ehrlich. Rechne ab, wer noch auf der Waage ist.'**
  String get handgriff_waage_falsch;

  /// Handgriff Waage (Rollen wiegen)
  ///
  /// In de, this message translates to:
  /// **'Die hier lügt'**
  String get handgriff_waage_urteil;

  /// Handgriff Waage (Rollen wiegen)
  ///
  /// In de, this message translates to:
  /// **'Buch'**
  String get handgriff_waage_buch;

  /// Handgriff Waage (Rollen wiegen)
  ///
  /// In de, this message translates to:
  /// **'Waage'**
  String get handgriff_waage_waage;

  /// Handgriff Waage (Rollen wiegen)
  ///
  /// In de, this message translates to:
  /// **'Leg diese Rolle auf die Waage.'**
  String get handgriff_waage_tipp_rolle;

  /// Handgriff Waage (Rollen wiegen)
  ///
  /// In de, this message translates to:
  /// **'So steht der Balken gerade. Oben sind die Zehner, unten die Einer.'**
  String get handgriff_waage_tipp_gewicht;

  /// Handgriff Waage (Rollen wiegen)
  ///
  /// In de, this message translates to:
  /// **'Bei dieser Rolle ist der Unterschied größer als bei allen anderen.'**
  String get handgriff_waage_tipp_luegt;

  /// Handgriff Bilderreihe (Bilder ordnen)
  ///
  /// In de, this message translates to:
  /// **'Tippe ein Bild an, um es genau anzusehen. Dann zieh es an seinen Platz.'**
  String get handgriff_bilder_hilfe;

  /// Handgriff Bilderreihe (Bilder ordnen)
  ///
  /// In de, this message translates to:
  /// **'So war es'**
  String get handgriff_bilder_pruefen;

  /// Handgriff Bilderreihe (Bilder ordnen)
  ///
  /// In de, this message translates to:
  /// **'Noch nicht. Schon am richtigen Platz: {zahl}.'**
  String handgriff_bilder_falsch(int zahl);

  /// Handgriff Bilderreihe (Bilder ordnen)
  ///
  /// In de, this message translates to:
  /// **'Dieses Bild gehört auf Platz {platz}.'**
  String handgriff_bilder_tipp(int platz);

  /// Handgriff Bilderreihe (Bilder ordnen)
  ///
  /// In de, this message translates to:
  /// **'Schau sie noch einmal in Ruhe durch. Es stimmt alles.'**
  String get handgriff_bilder_tipp_fertig;

  /// Handgriff Faust (mit verbundenen Augen erfühlen, was man in der Hand hat, dann Tauziehen)
  ///
  /// In de, this message translates to:
  /// **'Zieh an jedem Ding einmal.'**
  String get handgriff_faust_auftrag;

  /// Handgriff Faust (mit verbundenen Augen erfühlen, was man in der Hand hat, dann Tauziehen)
  ///
  /// In de, this message translates to:
  /// **'Zieh ein Ding vom Tuch zur Hand hinüber, und dann zieh kräftig daran.'**
  String get handgriff_faust_hilfe;

  /// Handgriff Faust (mit verbundenen Augen erfühlen, was man in der Hand hat, dann Tauziehen)
  ///
  /// In de, this message translates to:
  /// **'Jetzt halte das andere Ende fest und zieh.'**
  String get handgriff_faust_zieh;

  /// Handgriff Faust (mit verbundenen Augen erfühlen, was man in der Hand hat, dann Tauziehen)
  ///
  /// In de, this message translates to:
  /// **'Zu doll. Ziehen, nicht reißen.'**
  String get handgriff_faust_reisst;

  /// Handgriff Faust (mit verbundenen Augen erfühlen, was man in der Hand hat, dann Tauziehen)
  ///
  /// In de, this message translates to:
  /// **'Kopfschütteln. Das war es nicht.'**
  String get handgriff_faust_falsch;

  /// Handgriff Faust (mit verbundenen Augen erfühlen, was man in der Hand hat, dann Tauziehen)
  ///
  /// In de, this message translates to:
  /// **'Welches Ding war es? Gib es noch einmal in die Hand.'**
  String get handgriff_faust_nochmal;

  /// Handgriff Faust (mit verbundenen Augen erfühlen, was man in der Hand hat, dann Tauziehen)
  ///
  /// In de, this message translates to:
  /// **'Da zieht jemand zurück! Halte den Knoten zwischen den Strichen.'**
  String get handgriff_faust_kampf;

  /// Handgriff Faust (mit verbundenen Augen erfühlen, was man in der Hand hat, dann Tauziehen)
  ///
  /// In de, this message translates to:
  /// **'Weg ist es. Halte es fester und zieh gleich noch einmal.'**
  String get handgriff_faust_entgleitet;

  /// Handgriff Faust (mit verbundenen Augen erfühlen, was man in der Hand hat, dann Tauziehen)
  ///
  /// In de, this message translates to:
  /// **'Beinahe wäre jemand vom Stuhl gefallen. Nur halten, nicht umreißen.'**
  String get handgriff_faust_kippt;

  /// Handgriff Faust (mit verbundenen Augen erfühlen, was man in der Hand hat, dann Tauziehen)
  ///
  /// In de, this message translates to:
  /// **'Nimm eins, das noch niemand in der Hand hatte.'**
  String get handgriff_faust_tipp_probier;

  /// Handgriff Faust (mit verbundenen Augen erfühlen, was man in der Hand hat, dann Tauziehen)
  ///
  /// In de, this message translates to:
  /// **'Dieses war es bestimmt nicht. Eins weniger.'**
  String get handgriff_faust_tipp_weniger;

  /// Handgriff Faust (mit verbundenen Augen erfühlen, was man in der Hand hat, dann Tauziehen)
  ///
  /// In de, this message translates to:
  /// **'Jetzt ist nur noch eins übrig.'**
  String get handgriff_faust_tipp_dies;

  /// Handgriff Faust (mit verbundenen Augen erfühlen, was man in der Hand hat, dann Tauziehen)
  ///
  /// In de, this message translates to:
  /// **'Halte das lose Ende fest und zieh es langsam von der Hand weg, bis es spannt.'**
  String get handgriff_faust_tipp_zieh;

  /// Handgriff Faust (mit verbundenen Augen erfühlen, was man in der Hand hat, dann Tauziehen)
  ///
  /// In de, this message translates to:
  /// **'Lehnt sich da jemand zurück, dann zieh fester. Wird es locker, gib nach.'**
  String get handgriff_faust_tipp_halte;

  /// Handgriff Dunkelgang (jemandes Weg durch einen dunklen Keller Schritt für Schritt nachgehen)
  ///
  /// In de, this message translates to:
  /// **'Links, rechts. Tippe immer auf den Fuß, der dran ist.'**
  String get handgriff_dunkelgang_gehen;

  /// Handgriff Dunkelgang (jemandes Weg durch einen dunklen Keller Schritt für Schritt nachgehen)
  ///
  /// In de, this message translates to:
  /// **'Schieb die Klappe nach oben.'**
  String get handgriff_dunkelgang_klappe;

  /// Handgriff Dunkelgang (jemandes Weg durch einen dunklen Keller Schritt für Schritt nachgehen)
  ///
  /// In de, this message translates to:
  /// **'Bleib ganz still stehen.'**
  String get handgriff_dunkelgang_still;

  /// Handgriff Dunkelgang (jemandes Weg durch einen dunklen Keller Schritt für Schritt nachgehen)
  ///
  /// In de, this message translates to:
  /// **'Fang dich mit dem rechten Fuß.'**
  String get handgriff_dunkelgang_fangen;

  /// Handgriff Dunkelgang (jemandes Weg durch einen dunklen Keller Schritt für Schritt nachgehen)
  ///
  /// In de, this message translates to:
  /// **'Dreh dich, bis du etwas siehst.'**
  String get handgriff_dunkelgang_drehen;

  /// Handgriff Dunkelgang (jemandes Weg durch einen dunklen Keller Schritt für Schritt nachgehen)
  ///
  /// In de, this message translates to:
  /// **'Geh auf das Licht zu.'**
  String get handgriff_dunkelgang_weiter;

  /// Handgriff Dunkelgang (jemandes Weg durch einen dunklen Keller Schritt für Schritt nachgehen)
  ///
  /// In de, this message translates to:
  /// **'Zieh dich los.'**
  String get handgriff_dunkelgang_los;

  /// Handgriff Dunkelgang (jemandes Weg durch einen dunklen Keller Schritt für Schritt nachgehen)
  ///
  /// In de, this message translates to:
  /// **'Such mit der Hand nach einem Halt.'**
  String get handgriff_dunkelgang_greifen;

  /// Handgriff Dunkelgang (jemandes Weg durch einen dunklen Keller Schritt für Schritt nachgehen)
  ///
  /// In de, this message translates to:
  /// **'Zieh den Bund vom Haken.'**
  String get handgriff_dunkelgang_bund;

  /// Handgriff Dunkelgang (jemandes Weg durch einen dunklen Keller Schritt für Schritt nachgehen)
  ///
  /// In de, this message translates to:
  /// **'Lauf.'**
  String get handgriff_dunkelgang_lauf;

  /// Handgriff Dunkelgang (jemandes Weg durch einen dunklen Keller Schritt für Schritt nachgehen)
  ///
  /// In de, this message translates to:
  /// **'Versteck die Schlüssel.'**
  String get handgriff_dunkelgang_brot;

  /// Handgriff Dunkelgang (jemandes Weg durch einen dunklen Keller Schritt für Schritt nachgehen)
  ///
  /// In de, this message translates to:
  /// **'Halt die Hand fest.'**
  String get handgriff_dunkelgang_hand;

  /// Handgriff Dunkelgang (jemandes Weg durch einen dunklen Keller Schritt für Schritt nachgehen)
  ///
  /// In de, this message translates to:
  /// **'Hier kannst du nichts falsch machen. Geh einfach mit.'**
  String get handgriff_dunkelgang_tipp;

  /// Handgriff Diktat (jemandem Satz für Satz diktieren, der langsam schreibt und manches falsch hört)
  ///
  /// In de, this message translates to:
  /// **'Such den nächsten Satz aus und diktiere ihn.'**
  String get handgriff_diktat_auftrag;

  /// Handgriff Diktat (jemandem Satz für Satz diktieren, der langsam schreibt und manches falsch hört)
  ///
  /// In de, this message translates to:
  /// **'Such den nächsten Satz aus. Tippe für jedes Stück, sobald der Stift ruht.'**
  String get handgriff_diktat_hilfe;

  /// Handgriff Diktat (jemandem Satz für Satz diktieren, der langsam schreibt und manches falsch hört)
  ///
  /// In de, this message translates to:
  /// **'Tippe und sprich weiter, sobald der Stift ruht.'**
  String get handgriff_diktat_sag;

  /// Handgriff Diktat (jemandem Satz für Satz diktieren, der langsam schreibt und manches falsch hört)
  ///
  /// In de, this message translates to:
  /// **'Ein Wort stimmt nicht. Tippe es auf dem Blatt an.'**
  String get handgriff_diktat_pruefe;

  /// Handgriff Diktat (jemandem Satz für Satz diktieren, der langsam schreibt und manches falsch hört)
  ///
  /// In de, this message translates to:
  /// **'Da fehlt vorher noch etwas.'**
  String get handgriff_diktat_frueh;

  /// Handgriff Diktat (jemandem Satz für Satz diktieren, der langsam schreibt und manches falsch hört)
  ///
  /// In de, this message translates to:
  /// **'Langsam. Ich schreibe noch.'**
  String get handgriff_diktat_schnell;

  /// Handgriff Diktat (jemandem Satz für Satz diktieren, der langsam schreibt und manches falsch hört)
  ///
  /// In de, this message translates to:
  /// **'Punkt? Oder kommt da noch etwas?'**
  String get handgriff_diktat_halb;

  /// Handgriff Diktat (jemandem Satz für Satz diktieren, der langsam schreibt und manches falsch hört)
  ///
  /// In de, this message translates to:
  /// **'Das steht richtig da.'**
  String get handgriff_diktat_stimmt;

  /// Handgriff Diktat (jemandem Satz für Satz diktieren, der langsam schreibt und manches falsch hört)
  ///
  /// In de, this message translates to:
  /// **'Da stimmt noch ein Wort nicht.'**
  String get handgriff_diktat_offen;

  /// Handgriff Diktat (jemandem Satz für Satz diktieren, der langsam schreibt und manches falsch hört)
  ///
  /// In de, this message translates to:
  /// **'Dieser Satz kommt als Nächstes.'**
  String get handgriff_diktat_tipp_satz;

  /// Handgriff Diktat (jemandem Satz für Satz diktieren, der langsam schreibt und manches falsch hört)
  ///
  /// In de, this message translates to:
  /// **'Dieses Wort hat niemand gesagt.'**
  String get handgriff_diktat_tipp_wort;

  /// Handgriff Diktat (jemandem Satz für Satz diktieren, der langsam schreibt und manches falsch hört)
  ///
  /// In de, this message translates to:
  /// **'Du sprichst, und der Stift kommt mit.'**
  String get handgriff_diktat_tipp_selbst;

  /// Handgriff Dienst (den Abend eines Butlers mit seinen weißen Handschuhen nachspielen: Zeile im Plan wählen, dann selbst tun)
  ///
  /// In de, this message translates to:
  /// **'Sieh auf die Uhr. Welche Zeile gehört hierher?'**
  String get handgriff_dienst_auftrag;

  /// Handgriff Dienst (den Abend eines Butlers mit seinen weißen Handschuhen nachspielen: Zeile im Plan wählen, dann selbst tun)
  ///
  /// In de, this message translates to:
  /// **'Such die Zeile, die zur Uhrzeit passt, und tu, was darin steht.'**
  String get handgriff_dienst_hilfe;

  /// Handgriff Dienst (den Abend eines Butlers mit seinen weißen Handschuhen nachspielen: Zeile im Plan wählen, dann selbst tun)
  ///
  /// In de, this message translates to:
  /// **'Um diese Zeit war etwas anderes dran.'**
  String get handgriff_dienst_frueh;

  /// Handgriff Dienst (den Abend eines Butlers mit seinen weißen Handschuhen nachspielen: Zeile im Plan wählen, dann selbst tun)
  ///
  /// In de, this message translates to:
  /// **'Das bleibt liegen.'**
  String get handgriff_dienst_nie;

  /// Handgriff Dienst (den Abend eines Butlers mit seinen weißen Handschuhen nachspielen: Zeile im Plan wählen, dann selbst tun)
  ///
  /// In de, this message translates to:
  /// **'Es hat geklirrt. Warte einen Moment, dann geh langsamer.'**
  String get handgriff_dienst_klirrt;

  /// Handgriff Dienst (den Abend eines Butlers mit seinen weißen Handschuhen nachspielen: Zeile im Plan wählen, dann selbst tun)
  ///
  /// In de, this message translates to:
  /// **'Nimm es in die Hand und bring es hinüber.'**
  String get handgriff_dienst_tragen;

  /// Handgriff Dienst (den Abend eines Butlers mit seinen weißen Handschuhen nachspielen: Zeile im Plan wählen, dann selbst tun)
  ///
  /// In de, this message translates to:
  /// **'Langsam, damit nichts klirrt.'**
  String get handgriff_dienst_leise;

  /// Handgriff Dienst (den Abend eines Butlers mit seinen weißen Handschuhen nachspielen: Zeile im Plan wählen, dann selbst tun)
  ///
  /// In de, this message translates to:
  /// **'Reib, bis es glänzt.'**
  String get handgriff_dienst_reiben;

  /// Handgriff Dienst (den Abend eines Butlers mit seinen weißen Handschuhen nachspielen: Zeile im Plan wählen, dann selbst tun)
  ///
  /// In de, this message translates to:
  /// **'Tippe, bis es wieder rund ist.'**
  String get handgriff_dienst_schuetteln;

  /// Handgriff Dienst (den Abend eines Butlers mit seinen weißen Handschuhen nachspielen: Zeile im Plan wählen, dann selbst tun)
  ///
  /// In de, this message translates to:
  /// **'Tippe an die Tür.'**
  String get handgriff_dienst_klopfen;

  /// Handgriff Dienst (den Abend eines Butlers mit seinen weißen Handschuhen nachspielen: Zeile im Plan wählen, dann selbst tun)
  ///
  /// In de, this message translates to:
  /// **'Halte gedrückt und gieß ein.'**
  String get handgriff_dienst_giessen;

  /// Handgriff Dienst (den Abend eines Butlers mit seinen weißen Handschuhen nachspielen: Zeile im Plan wählen, dann selbst tun)
  ///
  /// In de, this message translates to:
  /// **'Halte gedrückt und bleib still.'**
  String get handgriff_dienst_warten;

  /// Handgriff Dienst (den Abend eines Butlers mit seinen weißen Handschuhen nachspielen: Zeile im Plan wählen, dann selbst tun)
  ///
  /// In de, this message translates to:
  /// **'Führ die Kerze zu den Lampen.'**
  String get handgriff_dienst_lampen;

  /// Handgriff Dienst (den Abend eines Butlers mit seinen weißen Handschuhen nachspielen: Zeile im Plan wählen, dann selbst tun)
  ///
  /// In de, this message translates to:
  /// **'Diese Zeile ist jetzt dran.'**
  String get handgriff_dienst_tipp_zeile;

  /// Handgriff Dienst (den Abend eines Butlers mit seinen weißen Handschuhen nachspielen: Zeile im Plan wählen, dann selbst tun)
  ///
  /// In de, this message translates to:
  /// **'Die Hände wissen, was sie tun.'**
  String get handgriff_dienst_tipp_tun;

  /// Handgriff Souffleur (vom Souffleurkasten aus jemandem auf der Bühne den passenden Satz zuflüstern)
  ///
  /// In de, this message translates to:
  /// **'Flüstere den Satz, der zu dem passt, was gespielt wird.'**
  String get handgriff_souffleur_auftrag;

  /// Handgriff Souffleur (vom Souffleurkasten aus jemandem auf der Bühne den passenden Satz zuflüstern)
  ///
  /// In de, this message translates to:
  /// **'Nimm eine Karte und zieh dein Flüstern bis zum Ohr auf der Bühne.'**
  String get handgriff_souffleur_hilfe;

  /// Handgriff Souffleur (vom Souffleurkasten aus jemandem auf der Bühne den passenden Satz zuflüstern)
  ///
  /// In de, this message translates to:
  /// **'Dieser Satz kommt an einer anderen Stelle.'**
  String get handgriff_souffleur_falsch;

  /// Handgriff Souffleur (vom Souffleurkasten aus jemandem auf der Bühne den passenden Satz zuflüstern)
  ///
  /// In de, this message translates to:
  /// **'Pst. Hier fehlt kein Satz.'**
  String get handgriff_souffleur_psst;

  /// Handgriff Souffleur (vom Souffleurkasten aus jemandem auf der Bühne den passenden Satz zuflüstern)
  ///
  /// In de, this message translates to:
  /// **'Diese Karte passt. Halte sie fest und zieh das Flüstern bis zum Ohr.'**
  String get handgriff_souffleur_tipp_karte;

  /// Handgriff Souffleur (vom Souffleurkasten aus jemandem auf der Bühne den passenden Satz zuflüstern)
  ///
  /// In de, this message translates to:
  /// **'Hör zu, so klingt es.'**
  String get handgriff_souffleur_tipp_selbst;

  /// Handgriff Souffleur (vom Souffleurkasten aus jemandem auf der Bühne den passenden Satz zuflüstern)
  ///
  /// In de, this message translates to:
  /// **'Gerade fehlt nichts. Bleib einfach still.'**
  String get handgriff_souffleur_tipp_pause;

  /// Handgriff Comic (eine Geschichte Bild für Bild auf eine Comicseite kleben und jedes Bild nachspielen)
  ///
  /// In de, this message translates to:
  /// **'Sieh dir die losen Bilder an. Welches kommt zuerst?'**
  String get handgriff_comic_hilfe;

  /// Handgriff Comic (eine Geschichte Bild für Bild auf eine Comicseite kleben und jedes Bild nachspielen)
  ///
  /// In de, this message translates to:
  /// **'Einkleben'**
  String get handgriff_comic_kleben;

  /// Handgriff Comic (eine Geschichte Bild für Bild auf eine Comicseite kleben und jedes Bild nachspielen)
  ///
  /// In de, this message translates to:
  /// **'Das kommt noch nicht. Davor ist etwas anderes passiert.'**
  String get handgriff_comic_frueh;

  /// Handgriff Comic (eine Geschichte Bild für Bild auf eine Comicseite kleben und jedes Bild nachspielen)
  ///
  /// In de, this message translates to:
  /// **'Fahr mit der Hand dem Punkt nach.'**
  String get handgriff_comic_fuehren;

  /// Handgriff Comic (eine Geschichte Bild für Bild auf eine Comicseite kleben und jedes Bild nachspielen)
  ///
  /// In de, this message translates to:
  /// **'Zieh ganz langsam, sonst quietscht es.'**
  String get handgriff_comic_leise;

  /// Handgriff Comic (eine Geschichte Bild für Bild auf eine Comicseite kleben und jedes Bild nachspielen)
  ///
  /// In de, this message translates to:
  /// **'Tippe, bis das Bild fertig ist.'**
  String get handgriff_comic_tippen;

  /// Handgriff Comic (eine Geschichte Bild für Bild auf eine Comicseite kleben und jedes Bild nachspielen)
  ///
  /// In de, this message translates to:
  /// **'Reib hin und her.'**
  String get handgriff_comic_reiben;

  /// Handgriff Comic (eine Geschichte Bild für Bild auf eine Comicseite kleben und jedes Bild nachspielen)
  ///
  /// In de, this message translates to:
  /// **'Drück auf das Bild und halte fest.'**
  String get handgriff_comic_halten;

  /// Handgriff Comic (eine Geschichte Bild für Bild auf eine Comicseite kleben und jedes Bild nachspielen)
  ///
  /// In de, this message translates to:
  /// **'Es quietscht. Noch langsamer.'**
  String get handgriff_comic_quietscht;

  /// Handgriff Comic (eine Geschichte Bild für Bild auf eine Comicseite kleben und jedes Bild nachspielen)
  ///
  /// In de, this message translates to:
  /// **'Dieses Bild ist als Nächstes dran.'**
  String get handgriff_comic_tipp_wahl;

  /// Handgriff Comic (eine Geschichte Bild für Bild auf eine Comicseite kleben und jedes Bild nachspielen)
  ///
  /// In de, this message translates to:
  /// **'Lehn dich zurück. Dieses Bild spielt sich selbst.'**
  String get handgriff_comic_tipp_spiel;

  /// Handgriff Knüll (zerknüllte Briefanfänge aufziehen, glatt streichen, den richtigen Satz finden und ordnen)
  ///
  /// In de, this message translates to:
  /// **'Nimm eins der Knäuel und zieh es langsam auseinander.'**
  String get handgriff_knuell_hilfe;

  /// Handgriff Knüll (zerknüllte Briefanfänge aufziehen, glatt streichen, den richtigen Satz finden und ordnen)
  ///
  /// In de, this message translates to:
  /// **'Ratsch. Zum Glück gibt es Klebeband. Zieh langsamer.'**
  String get handgriff_knuell_riss;

  /// Handgriff Knüll (zerknüllte Briefanfänge aufziehen, glatt streichen, den richtigen Satz finden und ordnen)
  ///
  /// In de, this message translates to:
  /// **'So schiebst du die Falten nur zusammen. Streich von der Mitte zum Rand.'**
  String get handgriff_knuell_gegen;

  /// Handgriff Knüll (zerknüllte Briefanfänge aufziehen, glatt streichen, den richtigen Satz finden und ordnen)
  ///
  /// In de, this message translates to:
  /// **'Welcher Satz stimmt? Tipp ihn an.'**
  String get handgriff_knuell_lies;

  /// Handgriff Knüll (zerknüllte Briefanfänge aufziehen, glatt streichen, den richtigen Satz finden und ordnen)
  ///
  /// In de, this message translates to:
  /// **'Alle Sätze sind da. Zieh sie in die Reihenfolge, in der man sie sagen kann.'**
  String get handgriff_knuell_ordne;

  /// Handgriff Knüll (zerknüllte Briefanfänge aufziehen, glatt streichen, den richtigen Satz finden und ordnen)
  ///
  /// In de, this message translates to:
  /// **'Vorlesen'**
  String get handgriff_knuell_vorlesen;

  /// Handgriff Knüll (zerknüllte Briefanfänge aufziehen, glatt streichen, den richtigen Satz finden und ordnen)
  ///
  /// In de, this message translates to:
  /// **'Hier stockt es. Dieser Satz kommt zu früh.'**
  String get handgriff_knuell_stockt;

  /// Handgriff Knüll (zerknüllte Briefanfänge aufziehen, glatt streichen, den richtigen Satz finden und ordnen)
  ///
  /// In de, this message translates to:
  /// **'Zieh das Papier von der Mitte nach außen, und zwar langsam.'**
  String get handgriff_knuell_tipp_ziehen;

  /// Handgriff Knüll (zerknüllte Briefanfänge aufziehen, glatt streichen, den richtigen Satz finden und ordnen)
  ///
  /// In de, this message translates to:
  /// **'Streich mit der Hand von der Mitte zum Rand, bis man alles lesen kann.'**
  String get handgriff_knuell_tipp_glaetten;

  /// Handgriff Knüll (zerknüllte Briefanfänge aufziehen, glatt streichen, den richtigen Satz finden und ordnen)
  ///
  /// In de, this message translates to:
  /// **'Der richtige Satz lässt nichts weg und schiebt es auf niemanden.'**
  String get handgriff_knuell_tipp_lesen;

  /// Handgriff Knüll (zerknüllte Briefanfänge aufziehen, glatt streichen, den richtigen Satz finden und ordnen)
  ///
  /// In de, this message translates to:
  /// **'Ein Satz liegt jetzt richtig. Lies es dir einmal laut vor.'**
  String get handgriff_knuell_tipp_ordnen;

  /// Handgriff Blitz (im Dunkeln mit einem Fotoblitz festhalten, wer durch eine Tür geht)
  ///
  /// In de, this message translates to:
  /// **'Im Dunkeln siehst du nur, was der Blitz zeigt. Tippe, sobald die Tür aufgeht.'**
  String get handgriff_blitz_hilfe;

  /// Handgriff Blitz (im Dunkeln mit einem Fotoblitz festhalten, wer durch eine Tür geht)
  ///
  /// In de, this message translates to:
  /// **'Licht aus'**
  String get handgriff_blitz_los;

  /// Handgriff Blitz (im Dunkeln mit einem Fotoblitz festhalten, wer durch eine Tür geht)
  ///
  /// In de, this message translates to:
  /// **'Der Blitz lädt noch.'**
  String get handgriff_blitz_laedt;

  /// Handgriff Blitz (im Dunkeln mit einem Fotoblitz festhalten, wer durch eine Tür geht)
  ///
  /// In de, this message translates to:
  /// **'Zu früh. {name} blinzelt. Warte, bis die Tür aufgeht.'**
  String handgriff_blitz_frueh(String name);

  /// Handgriff Blitz (im Dunkeln mit einem Fotoblitz festhalten, wer durch eine Tür geht)
  ///
  /// In de, this message translates to:
  /// **'Nur Dunkelheit, gut belichtet.'**
  String get handgriff_blitz_leer;

  /// Handgriff Blitz (im Dunkeln mit einem Fotoblitz festhalten, wer durch eine Tür geht)
  ///
  /// In de, this message translates to:
  /// **'{zahl, plural, =1{Ein Bild fehlt noch. Alles auf Anfang, diesmal langsamer.} other{Es fehlen noch {zahl} Bilder. Alles auf Anfang, diesmal langsamer.}}'**
  String handgriff_blitz_nochmal(int zahl);

  /// Handgriff Blitz (im Dunkeln mit einem Fotoblitz festhalten, wer durch eine Tür geht)
  ///
  /// In de, this message translates to:
  /// **'Erst muss es dunkel sein.'**
  String get handgriff_blitz_tipp_los;

  /// Handgriff Blitz (im Dunkeln mit einem Fotoblitz festhalten, wer durch eine Tür geht)
  ///
  /// In de, this message translates to:
  /// **'Achte auf den Lichtspalt. Ab jetzt zeigt dir ein Ring, wann die Tür aufgeht.'**
  String get handgriff_blitz_tipp;

  /// Handgriff Blitz (im Dunkeln mit einem Fotoblitz festhalten, wer durch eine Tür geht)
  ///
  /// In de, this message translates to:
  /// **'Bei der nächsten Tür drückt jemand für dich ab.'**
  String get handgriff_blitz_tipp_selbst;

  /// Handgriff Kette (Leute in der richtigen Reihenfolge an ein Kabel stellen, dann packen alle an)
  ///
  /// In de, this message translates to:
  /// **'Tippe alle einmal an, dann sagen sie, wo sie hinwollen. Zum Umstellen ziehen.'**
  String get handgriff_kette_hilfe;

  /// Handgriff Kette (Leute in der richtigen Reihenfolge an ein Kabel stellen, dann packen alle an)
  ///
  /// In de, this message translates to:
  /// **'Anpacken'**
  String get handgriff_kette_anpacken;

  /// Handgriff Kette (Leute in der richtigen Reihenfolge an ein Kabel stellen, dann packen alle an)
  ///
  /// In de, this message translates to:
  /// **'Licht aus'**
  String get handgriff_kette_dunkel;

  /// Handgriff Kette (Leute in der richtigen Reihenfolge an ein Kabel stellen, dann packen alle an)
  ///
  /// In de, this message translates to:
  /// **'An Stelle {platz} greift jemand ins Leere.'**
  String handgriff_kette_falsch(int platz);

  /// Handgriff Kette (Leute in der richtigen Reihenfolge an ein Kabel stellen, dann packen alle an)
  ///
  /// In de, this message translates to:
  /// **'Über manchen Köpfen sind noch drei Punkte. Frag die zuerst.'**
  String get handgriff_kette_tipp_frag;

  /// Handgriff Kette (Leute in der richtigen Reihenfolge an ein Kabel stellen, dann packen alle an)
  ///
  /// In de, this message translates to:
  /// **'Über manchen Figuren sind noch drei Punkte. Tippe die zuerst an.'**
  String get handgriff_kette_tipp_figur;

  /// Handgriff Kette (Leute in der richtigen Reihenfolge an ein Kabel stellen, dann packen alle an)
  ///
  /// In de, this message translates to:
  /// **'An Stelle {platz} gehört: {name}.'**
  String handgriff_kette_tipp(int platz, String name);

  /// Handgriff Kette (Leute in der richtigen Reihenfolge an ein Kabel stellen, dann packen alle an)
  ///
  /// In de, this message translates to:
  /// **'So passt es. Jetzt alle zusammen.'**
  String get handgriff_kette_tipp_fertig;

  /// Handgriff Kasse (Münzen zählen, dann hören, wer eine unterm Schuh hat)
  ///
  /// In de, this message translates to:
  /// **'Vergleiche jede Rinne mit dem Zettel.'**
  String get handgriff_kasse_auftrag;

  /// Handgriff Kasse (Münzen zählen, dann hören, wer eine unterm Schuh hat)
  ///
  /// In de, this message translates to:
  /// **'Tippe ein Häufchen an und wisch die Münzen in ihre Rinnen.'**
  String get handgriff_kasse_hilfe;

  /// Handgriff Kasse (Münzen zählen, dann hören, wer eine unterm Schuh hat)
  ///
  /// In de, this message translates to:
  /// **'{nummer} von {von} gezählt'**
  String handgriff_kasse_stand(int nummer, int von);

  /// Handgriff Kasse (Münzen zählen, dann hören, wer eine unterm Schuh hat)
  ///
  /// In de, this message translates to:
  /// **'Passt jede Rinne zur Zahl auf dem Zettel? Wenn nicht, tippe die falsche Rinne an.'**
  String get handgriff_kasse_vergleiche;

  /// Handgriff Kasse (Münzen zählen, dann hören, wer eine unterm Schuh hat)
  ///
  /// In de, this message translates to:
  /// **'Alles stimmt'**
  String get handgriff_kasse_stimmt;

  /// Handgriff Kasse (Münzen zählen, dann hören, wer eine unterm Schuh hat)
  ///
  /// In de, this message translates to:
  /// **'Auf den Cent genau.'**
  String get handgriff_kasse_gut;

  /// Handgriff Kasse (Münzen zählen, dann hören, wer eine unterm Schuh hat)
  ///
  /// In de, this message translates to:
  /// **'Hier fehlt etwas: {wert}.'**
  String handgriff_kasse_zuwenig(String wert);

  /// Handgriff Kasse (Münzen zählen, dann hören, wer eine unterm Schuh hat)
  ///
  /// In de, this message translates to:
  /// **'Hier ist etwas zu viel: {wert}.'**
  String handgriff_kasse_zuviel(String wert);

  /// Handgriff Kasse (Münzen zählen, dann hören, wer eine unterm Schuh hat)
  ///
  /// In de, this message translates to:
  /// **'{menge} Cent'**
  String handgriff_kasse_cent(String menge);

  /// Handgriff Kasse (Münzen zählen, dann hören, wer eine unterm Schuh hat)
  ///
  /// In de, this message translates to:
  /// **'Eine Rinne passt nicht zum Zettel. Zähl lieber noch einmal.'**
  String get handgriff_kasse_falsch;

  /// Handgriff Kasse (Münzen zählen, dann hören, wer eine unterm Schuh hat)
  ///
  /// In de, this message translates to:
  /// **'Diese Rinne stimmt: {wert}. Zähl noch einmal nach.'**
  String handgriff_kasse_rinne_stimmt(String wert);

  /// Handgriff Kasse (Münzen zählen, dann hören, wer eine unterm Schuh hat)
  ///
  /// In de, this message translates to:
  /// **'Tippe jemanden an und hör auf die Schritte.'**
  String get handgriff_kasse_gang;

  /// Handgriff Kasse (Münzen zählen, dann hören, wer eine unterm Schuh hat)
  ///
  /// In de, this message translates to:
  /// **'Schuh zeigen'**
  String get handgriff_kasse_schuh;

  /// Handgriff Kasse (Münzen zählen, dann hören, wer eine unterm Schuh hat)
  ///
  /// In de, this message translates to:
  /// **'Unter diesem Schuh klebt kein Geld.'**
  String get handgriff_kasse_sauber;

  /// Handgriff Kasse (Münzen zählen, dann hören, wer eine unterm Schuh hat)
  ///
  /// In de, this message translates to:
  /// **'Da klebt sie! Zieh fest daran.'**
  String get handgriff_kasse_klebt;

  /// Handgriff Kasse (Münzen zählen, dann hören, wer eine unterm Schuh hat)
  ///
  /// In de, this message translates to:
  /// **'Dieses Häufchen ist noch nicht gezählt.'**
  String get handgriff_kasse_tipp_haufen;

  /// Handgriff Kasse (Münzen zählen, dann hören, wer eine unterm Schuh hat)
  ///
  /// In de, this message translates to:
  /// **'Wisch quer über die Münzen, dann springen sie in ihre Rinnen.'**
  String get handgriff_kasse_tipp_wische;

  /// Handgriff Kasse (Münzen zählen, dann hören, wer eine unterm Schuh hat)
  ///
  /// In de, this message translates to:
  /// **'Jetzt steht an jeder Rinne, wie viele es sind. Vergleiche sie mit dem Zettel.'**
  String get handgriff_kasse_tipp_vergleiche;

  /// Handgriff Kasse (Münzen zählen, dann hören, wer eine unterm Schuh hat)
  ///
  /// In de, this message translates to:
  /// **'Sieh dir diese Rinne an. Tippe sie an.'**
  String get handgriff_kasse_tipp_rinne;

  /// Handgriff Kasse (Münzen zählen, dann hören, wer eine unterm Schuh hat)
  ///
  /// In de, this message translates to:
  /// **'Hier passt jede Rinne zum Zettel.'**
  String get handgriff_kasse_tipp_stimmt;

  /// Handgriff Kasse (Münzen zählen, dann hören, wer eine unterm Schuh hat)
  ///
  /// In de, this message translates to:
  /// **'Lass erst einmal alle ein paar Schritte gehen.'**
  String get handgriff_kasse_tipp_hoer;

  /// Handgriff Kasse (Münzen zählen, dann hören, wer eine unterm Schuh hat)
  ///
  /// In de, this message translates to:
  /// **'Dieses Geräusch kommt vom Schuh. Bei den anderen kommt es woandersher.'**
  String get handgriff_kasse_tipp_person;

  /// Handgriff Kasse (Münzen zählen, dann hören, wer eine unterm Schuh hat)
  ///
  /// In de, this message translates to:
  /// **'Halte die Münze fest und zieh sie weit weg.'**
  String get handgriff_kasse_tipp_zieh;

  /// Handgriff Pantomime (erraten, was jemand stumm zeigt)
  ///
  /// In de, this message translates to:
  /// **'Errate, was hier jemand ohne Worte zeigt.'**
  String get handgriff_pantomime_auftrag;

  /// Handgriff Pantomime (erraten, was jemand stumm zeigt)
  ///
  /// In de, this message translates to:
  /// **'Schau genau hin und halte dann die passende Karte hoch. Die Schilder am Tisch zeigen eine Geste noch einmal.'**
  String get handgriff_pantomime_hilfe;

  /// Handgriff Pantomime (erraten, was jemand stumm zeigt)
  ///
  /// In de, this message translates to:
  /// **'Bitte Ruhe'**
  String get handgriff_pantomime_ruhe;

  /// Handgriff Pantomime (erraten, was jemand stumm zeigt)
  ///
  /// In de, this message translates to:
  /// **'{nummer} von {von}'**
  String handgriff_pantomime_stand(int nummer, int von);

  /// Handgriff Pantomime (erraten, was jemand stumm zeigt)
  ///
  /// In de, this message translates to:
  /// **'Energisches Kopfschütteln. Das ist es überhaupt nicht.'**
  String get handgriff_pantomime_falsch;

  /// Handgriff Pantomime (erraten, was jemand stumm zeigt)
  ///
  /// In de, this message translates to:
  /// **'Eine flache Hand wackelt. Ein Teil stimmt, aber eben nicht alles.'**
  String get handgriff_pantomime_knapp;

  /// Handgriff Pantomime (erraten, was jemand stumm zeigt)
  ///
  /// In de, this message translates to:
  /// **'Achte vor allem auf diese Geste.'**
  String get handgriff_pantomime_tipp_geste;

  /// Handgriff Pantomime (erraten, was jemand stumm zeigt)
  ///
  /// In de, this message translates to:
  /// **'Diese Karten passen am wenigsten. Leg sie weg.'**
  String get handgriff_pantomime_tipp_weniger;

  /// Handgriff Pantomime (erraten, was jemand stumm zeigt)
  ///
  /// In de, this message translates to:
  /// **'Halte diese Karte hoch.'**
  String get handgriff_pantomime_tipp_karte;

  /// Handgriff Hörfolge (Geräusche ordnen)
  ///
  /// In de, this message translates to:
  /// **'Tippe ein Geräusch an, um es zu hören. Dann zieh es an seinen Platz.'**
  String get handgriff_toene_hilfe;

  /// Handgriff Hörfolge (Geräusche ordnen)
  ///
  /// In de, this message translates to:
  /// **'Hör genau zu. Gleich liegt alles durcheinander.'**
  String get handgriff_toene_vorspiel;

  /// Handgriff Hörfolge (Geräusche ordnen)
  ///
  /// In de, this message translates to:
  /// **'Abspielen'**
  String get handgriff_toene_abspielen;

  /// Handgriff Hörfolge (Geräusche ordnen)
  ///
  /// In de, this message translates to:
  /// **'{zahl, plural, =0{Schon das erste Geräusch stimmt nicht.} =1{Das erste Geräusch stimmt. Danach stolpert es.} other{Die ersten {zahl} stimmen. Danach stolpert es.}}'**
  String handgriff_toene_falsch(int zahl);

  /// Handgriff Hörfolge (Geräusche ordnen)
  ///
  /// In de, this message translates to:
  /// **'Dieses Geräusch kommt an Stelle {platz}.'**
  String handgriff_toene_tipp(int platz);

  /// Handgriff Hörfolge (Geräusche ordnen)
  ///
  /// In de, this message translates to:
  /// **'Es stimmt alles. Spiel es ab.'**
  String get handgriff_toene_tipp_fertig;

  /// Handgriff Streifen (Papier zusammenfügen)
  ///
  /// In de, this message translates to:
  /// **'Schieb die Streifen untereinander. Wenn zwei Kanten passen, hörst du es.'**
  String get handgriff_streifen_hilfe;

  /// Handgriff Streifen (Papier zusammenfügen)
  ///
  /// In de, this message translates to:
  /// **'Tippe einen Streifen an, dann dreht er sich um. Danach leg aneinander, was zusammengehört.'**
  String get handgriff_streifen_hilfe_spiegel;

  /// Handgriff Streifen (Papier zusammenfügen)
  ///
  /// In de, this message translates to:
  /// **'Lies das Ende des einen laut und dann den Anfang des anderen.'**
  String get handgriff_streifen_falsch;

  /// Handgriff Streifen (Papier zusammenfügen)
  ///
  /// In de, this message translates to:
  /// **'Langsamer. Das Papier hält keine Eile aus.'**
  String get handgriff_streifen_bricht;

  /// Handgriff Streifen (Papier zusammenfügen)
  ///
  /// In de, this message translates to:
  /// **'Diese beiden gehören zusammen.'**
  String get handgriff_streifen_tipp;

  /// Handgriff Streifen (Papier zusammenfügen)
  ///
  /// In de, this message translates to:
  /// **'Jetzt liegt alles richtig herum.'**
  String get handgriff_streifen_tipp_drehen;

  /// Handgriff Maschine
  ///
  /// In de, this message translates to:
  /// **'Nimm ein Stück und bring es dorthin, wo es hingehört. Antippen geht auch.'**
  String get handgriff_handwerk_hilfe;

  /// Handgriff Maschine
  ///
  /// In de, this message translates to:
  /// **'Dranbleiben. Nicht loslassen, bis es reicht.'**
  String get handgriff_maschine_los;

  /// Handgriff Maschine
  ///
  /// In de, this message translates to:
  /// **'Das gehört nicht dazu.'**
  String get handgriff_maschine_fremd;

  /// Handgriff Aufschneiden (mit der Schere an einer Kante entlang)
  ///
  /// In de, this message translates to:
  /// **'Nimm die Schere, setz sie an und führ sie langsam an der Linie entlang.'**
  String get handgriff_schere_hilfe;

  /// Handgriff Aufschneiden (mit der Schere an einer Kante entlang)
  ///
  /// In de, this message translates to:
  /// **'Langsam. Es soll nichts zerreißen.'**
  String get handgriff_schere_schnell;

  /// Handgriff Aufschneiden (mit der Schere an einer Kante entlang)
  ///
  /// In de, this message translates to:
  /// **'Bleib an der Kante. Hier wird nur aufgemacht.'**
  String get handgriff_schere_daneben;

  /// Handgriff Aufschneiden (mit der Schere an einer Kante entlang)
  ///
  /// In de, this message translates to:
  /// **'Immer nur ein kleines Stück, dann das nächste.'**
  String get handgriff_schere_tipp;

  /// Handgriff Glühbirnen (am Schminkspiegel herausdrehen)
  ///
  /// In de, this message translates to:
  /// **'Nimm eine Birne und dreh sie links herum.'**
  String get handgriff_birne_hilfe;

  /// Handgriff Glühbirnen (am Schminkspiegel herausdrehen)
  ///
  /// In de, this message translates to:
  /// **'Links herum. Antippen geht auch, ein paarmal hintereinander.'**
  String get handgriff_birne_tipp;

  /// Handgriff Glühbirnen (am Schminkspiegel herausdrehen)
  ///
  /// In de, this message translates to:
  /// **'Andersherum. So sitzt sie nur noch fester.'**
  String get handgriff_birne_falsch;

  /// Handgriff Schraffur (durchgedrückte Schrift mit dem Bleistift freireiben)
  ///
  /// In de, this message translates to:
  /// **'Reib mit dem Stift über das Blatt. Die Rillen bleiben weiß.'**
  String get handgriff_schraffur_hilfe;

  /// Handgriff Schraffur (durchgedrückte Schrift mit dem Bleistift freireiben)
  ///
  /// In de, this message translates to:
  /// **'Diese Zeile kommt schon durch. Reib weiter.'**
  String get handgriff_schraffur_tipp;

  /// Handgriff Rohrpost
  ///
  /// In de, this message translates to:
  /// **'Stell erst alle Weichen. Dann zieh für jede Büchse einmal am Hebel.'**
  String get handgriff_rohrpost_hilfe;

  /// Handgriff Rohrpost
  ///
  /// In de, this message translates to:
  /// **'Hebel ziehen'**
  String get handgriff_rohrpost_hebel;

  /// Handgriff Rohrpost
  ///
  /// In de, this message translates to:
  /// **'{n} von {alle}'**
  String handgriff_rohrpost_stand(int n, int alle);

  /// Handgriff Rohrpost
  ///
  /// In de, this message translates to:
  /// **'Die ist festgerostet. Durch sie geht es immer in dieselbe Richtung.'**
  String get handgriff_rohrpost_klemmt;

  /// Handgriff Rohrpost
  ///
  /// In de, this message translates to:
  /// **'Unter Druck lässt sich keine Weiche stellen. Erst müssen alle Büchsen durch oder zurück.'**
  String get handgriff_rohrpost_druck;

  /// Handgriff Rohrpost
  ///
  /// In de, this message translates to:
  /// **'{ort}: „Das ist nicht für uns!“ Alles kommt zurück.'**
  String handgriff_rohrpost_falsch(String ort);

  /// Handgriff Rohrpost
  ///
  /// In de, this message translates to:
  /// **'Kein Klack. Diese Büchse ist nirgends angekommen. Alles kommt zurück.'**
  String get handgriff_rohrpost_stumm;

  /// Handgriff Rohrpost
  ///
  /// In de, this message translates to:
  /// **'Diese Weiche muss am Anfang anders herum stehen.'**
  String get handgriff_rohrpost_tipp;

  /// Handgriff Rohrpost
  ///
  /// In de, this message translates to:
  /// **'Alle Weichen stehen richtig. Zieh am Hebel.'**
  String get handgriff_rohrpost_stimmt;

  /// Handgriff Rohrpost
  ///
  /// In de, this message translates to:
  /// **'Weiche {nr} steht nach {seite, select, links{links} other{rechts}}.'**
  String handgriff_rohrpost_ansage(int nr, String seite);

  /// Beet bepflanzen (Handgriff Tischordnung mit bild beet)
  ///
  /// In de, this message translates to:
  /// **'Zieh jede Pflanze an eine Stelle. Oder tippe erst die Pflanze an, dann die Stelle.'**
  String get handgriff_beet_hilfe;

  /// Beet bepflanzen (Handgriff Tischordnung mit bild beet)
  ///
  /// In de, this message translates to:
  /// **'{name}, Stelle {nummer}'**
  String handgriff_beet_platz(String name, int nummer);

  /// Beet bepflanzen (Handgriff Tischordnung mit bild beet)
  ///
  /// In de, this message translates to:
  /// **'Stelle {nummer} im Beet'**
  String handgriff_beet_stelle(int nummer);

  /// Beet bepflanzen (Handgriff Tischordnung mit bild beet)
  ///
  /// In de, this message translates to:
  /// **'{name}: Das ist die richtige Stelle.'**
  String handgriff_beet_tipp(String name);

  /// Sitzordnung: wie man Leute setzt
  ///
  /// In de, this message translates to:
  /// **'Zieh jeden auf einen Stuhl. Oder tippe erst die Person an, dann den Stuhl.'**
  String get handgriff_tisch_hilfe;

  /// Sitzordnung: Vorlesetext für jemanden, der sitzt
  ///
  /// In de, this message translates to:
  /// **'{name}, Stuhl {nummer}'**
  String handgriff_tisch_platz(String name, int nummer);

  /// Sitzordnung: Vorlesetext für einen Stuhl
  ///
  /// In de, this message translates to:
  /// **'Stuhl {nummer}'**
  String handgriff_tisch_stuhl(int nummer);

  /// Sitzordnung: Tipp hat jemanden gesetzt
  ///
  /// In de, this message translates to:
  /// **'{name} sitzt jetzt richtig.'**
  String handgriff_tisch_tipp(String name);

  /// Karten: erste Anleitung
  ///
  /// In de, this message translates to:
  /// **'Tippe eine Karte an und nimm sie in die Hand.'**
  String get handgriff_wenden_hilfe;

  /// Karten: Tipp zum Umdrehen
  ///
  /// In de, this message translates to:
  /// **'Karten haben zwei Seiten. Wisch zur Seite, dann dreht sie sich.'**
  String get handgriff_wenden_tipp;

  /// Reiter im Notizbuch: der kleine Fall
  ///
  /// In de, this message translates to:
  /// **'Fall'**
  String get altstadt_fall;

  /// Kleiner Fall: annehmen
  ///
  /// In de, this message translates to:
  /// **'Ich gehe der Sache nach.'**
  String get altstadt_fall_annehmen;

  /// Marlies nennt die Zeugen
  ///
  /// In de, this message translates to:
  /// **'Diese waren in der Nähe: {namen}. Fang dort an.'**
  String altstadt_fall_fang_an(String namen);

  /// Frage an Zeugen
  ///
  /// In de, this message translates to:
  /// **'Haben Sie {zeit} etwas gesehen?'**
  String altstadt_fall_gesehen(String zeit);

  /// Frage an Zeugen, die Kinder sind
  ///
  /// In de, this message translates to:
  /// **'Hast du {zeit} etwas gesehen?'**
  String altstadt_fall_gesehen_du(String zeit);

  /// Frage nach dem Alibi
  ///
  /// In de, this message translates to:
  /// **'Wo waren Sie {zeit}?'**
  String altstadt_fall_wo(String zeit);

  /// Frage nach dem Alibi, an Kinder
  ///
  /// In de, this message translates to:
  /// **'Wo warst du {zeit}?'**
  String altstadt_fall_wo_du(String zeit);

  /// Jemanden beschuldigen
  ///
  /// In de, this message translates to:
  /// **'Ich glaube, Sie waren es.'**
  String get altstadt_fall_sie;

  /// Ein Kind beschuldigen
  ///
  /// In de, this message translates to:
  /// **'Ich glaube, du warst es.'**
  String get altstadt_fall_sie_du;

  /// Rückfrage vor dem Beschuldigen
  ///
  /// In de, this message translates to:
  /// **'Bist du dir sicher? Wer zu Unrecht beschuldigt wird, vergisst das nicht so schnell. Es kostet einen Stern.'**
  String get altstadt_fall_sicher;

  /// Rückfrage, solange Hinweise fehlen
  ///
  /// In de, this message translates to:
  /// **'Du kennst noch nicht alle Hinweise. Bist du dir trotzdem sicher? Ein falscher Verdacht kostet einen Stern.'**
  String get altstadt_fall_sicher_offen;

  /// Beschuldigen bestätigen
  ///
  /// In de, this message translates to:
  /// **'Ja. Sie waren es.'**
  String get altstadt_fall_ja;

  /// Beschuldigen bestätigen, Kind
  ///
  /// In de, this message translates to:
  /// **'Ja. Du warst es.'**
  String get altstadt_fall_ja_du;

  /// Beschuldigen abbrechen
  ///
  /// In de, this message translates to:
  /// **'Noch nicht.'**
  String get altstadt_fall_nicht;

  /// Auftrag beim Suchen der Spur
  ///
  /// In de, this message translates to:
  /// **'Was ist hier liegen geblieben?'**
  String get altstadt_fall_spur;

  /// Alibi in zwei Worten
  ///
  /// In de, this message translates to:
  /// **'zu Hause'**
  String get altstadt_fall_zuhause;

  /// Hinweis auf einen neuen Fall
  ///
  /// In de, this message translates to:
  /// **'In der Detektei wartet jemand auf dich'**
  String get altstadt_fall_wartet;

  /// Verbindet die letzten zwei Namen einer Aufzählung
  ///
  /// In de, this message translates to:
  /// **'und'**
  String get altstadt_und;

  /// Kopf der Neuigkeit
  ///
  /// In de, this message translates to:
  /// **'Neuer Fall'**
  String get altstadt_fall_neu;

  /// Kopf der Neuigkeit
  ///
  /// In de, this message translates to:
  /// **'Fall gelöst'**
  String get altstadt_fall_geloest;

  /// Kopf der Neuigkeit und Überschrift
  ///
  /// In de, this message translates to:
  /// **'Dein Ruf in der Stadt'**
  String get altstadt_fall_ruf;

  /// In der Detektei
  ///
  /// In de, this message translates to:
  /// **'{name} wartet auf dich.'**
  String altstadt_fall_klient(String name);

  /// In der Detektei: den Fall anhören
  ///
  /// In de, this message translates to:
  /// **'Anhören'**
  String get altstadt_fall_anhoeren;

  /// Notizbuch ohne Fall
  ///
  /// In de, this message translates to:
  /// **'Gerade gibt es keinen Fall. Wenn in der Detektei jemand wartet, erfährst du es.'**
  String get altstadt_fall_keiner;

  /// Notizbuch, bevor es Fälle gibt
  ///
  /// In de, this message translates to:
  /// **'Tu erst ein paar Leuten einen Gefallen. Dann spricht sich herum, dass man dich fragen kann.'**
  String get altstadt_fall_erst;

  /// Überschrift
  ///
  /// In de, this message translates to:
  /// **'Hinweise: {da} von {alle}'**
  String altstadt_fall_hinweise(int da, int alle);

  /// Überschrift
  ///
  /// In de, this message translates to:
  /// **'Verdächtige'**
  String get altstadt_fall_verdaechtige;

  /// Erklärung zu den Verdächtigen
  ///
  /// In de, this message translates to:
  /// **'Tippe an, wer nicht infrage kommt.'**
  String get altstadt_fall_streichen;

  /// Vorlesetext
  ///
  /// In de, this message translates to:
  /// **'{name}, gestrichen'**
  String altstadt_fall_gestrichen(String name);

  /// Hinweis, der noch fehlt
  ///
  /// In de, this message translates to:
  /// **'Frag {name}'**
  String altstadt_fall_frag(String name);

  /// Spur, die noch fehlt
  ///
  /// In de, this message translates to:
  /// **'Such am Ort: {ort}'**
  String altstadt_fall_suche(String ort);

  /// Aktion am Ort
  ///
  /// In de, this message translates to:
  /// **'Spur suchen'**
  String get altstadt_fall_suchen;

  /// Herkunft der Spur
  ///
  /// In de, this message translates to:
  /// **'Am Ort gefunden'**
  String get altstadt_fall_vor_ort;

  /// Herkunft eines Hinweises
  ///
  /// In de, this message translates to:
  /// **'Sagt {name}'**
  String altstadt_fall_von(String name);

  /// Vorlesetext zum Schattenriss
  ///
  /// In de, this message translates to:
  /// **'Schattenriss: {was}'**
  String altstadt_fall_schatten(String was);

  /// Karte im Notizbuch
  ///
  /// In de, this message translates to:
  /// **'Ein Schatten hinter dem Vorhang'**
  String get altstadt_fall_schatten_kurz;

  /// Warnung bei schweren Fällen
  ///
  /// In de, this message translates to:
  /// **'Genau eine Aussage ist falsch.'**
  String get altstadt_fall_irrt;

  /// Alibi unbekannt
  ///
  /// In de, this message translates to:
  /// **'Noch nicht gefragt'**
  String get altstadt_fall_alibi_offen;

  /// Alibi in der Karte
  ///
  /// In de, this message translates to:
  /// **'War {wo}'**
  String altstadt_fall_alibi(String wo);

  /// Hilfe: streicht zwei Unschuldige
  ///
  /// In de, this message translates to:
  /// **'Marlies fragen (kostet einen Stern)'**
  String get altstadt_fall_hilfe;

  /// Auftragszeile, wenn alles gehört ist
  ///
  /// In de, this message translates to:
  /// **'Alle Hinweise sind da. Wer war es?'**
  String get altstadt_fall_wer;

  /// Bilanz
  ///
  /// In de, this message translates to:
  /// **'{faelle} gelöst, {sterne} Sterne'**
  String altstadt_fall_stand(int faelle, int sterne);

  /// Bilanz
  ///
  /// In de, this message translates to:
  /// **'Der nächste Ruf kommt nach {n} gelösten Fällen.'**
  String altstadt_fall_naechster(int n);

  /// Überschrift
  ///
  /// In de, this message translates to:
  /// **'Gelöste Fälle'**
  String get altstadt_fall_akten;

  /// Vorlesetext
  ///
  /// In de, this message translates to:
  /// **'{n} von 3 Sternen'**
  String altstadt_fall_sterne(int n);

  /// Die Person ist gerade in der Stadt
  ///
  /// In de, this message translates to:
  /// **'jetzt unterwegs'**
  String get altstadt_jetzt;

  /// Titel auf dem Filmplakat der freien Altstadt, höchstens 16 Zeichen.
  ///
  /// In de, this message translates to:
  /// **'Freie Altstadt'**
  String get altstadt_plakat_titel;

  /// Der eine Satz unter dem Titel auf der Startseite.
  ///
  /// In de, this message translates to:
  /// **'Kein Auftrag. Nur die Stadt und alle, die darin wohnen.'**
  String get altstadt_plakat;

  /// Kleine Angabe über dem Titel auf der Startseite.
  ///
  /// In de, this message translates to:
  /// **'Ohne Zeitdruck, immer neue kleine Fälle'**
  String get altstadt_plakat_marke;

  /// Bisheriges auf der Startseite.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{1 Gefallen getan} other{{n} Gefallen getan}}'**
  String altstadt_plakat_stand(int n);

  /// Kurzes Wort auf dem Knopf im Kopf der Spielwelt (PC).
  ///
  /// In de, this message translates to:
  /// **'Münze'**
  String get einsatz_muenze_kurz;

  /// Kurzes Wort auf dem Knopf im Kopf der Spielwelt (PC).
  ///
  /// In de, this message translates to:
  /// **'Umziehen'**
  String get beschattung_umziehen;

  /// Erster Hinweis in der Spielwelt am PC; danach stehen die Tasten W A S D
  ///
  /// In de, this message translates to:
  /// **'Klick auf den Boden, und du läufst hin. Oder nimm die Tasten:'**
  String get welt_hilfe_laufen_pc;

  /// Erster Hinweis in der Spielwelt am Handy
  ///
  /// In de, this message translates to:
  /// **'Tipp auf den Boden, und du läufst hin. Oder zieh unten links mit dem Daumen.'**
  String get welt_hilfe_laufen_handy;

  /// Erster Hinweis in der Spielwelt mit Controller
  ///
  /// In de, this message translates to:
  /// **'Lauf mit dem linken Stick.'**
  String get welt_hilfe_laufen_pad;

  /// Zweiter Hinweis in der Spielwelt am PC; danach steht die Taste E
  ///
  /// In de, this message translates to:
  /// **'Klick auf eine Person oder ein rundes Zeichen, und du kümmerst dich darum. Stehst du daneben, geht auch:'**
  String get welt_hilfe_tun_pc;

  /// Zweiter Hinweis in der Spielwelt am Handy
  ///
  /// In de, this message translates to:
  /// **'Tipp auf eine Person oder ein rundes Zeichen, und du kümmerst dich darum.'**
  String get welt_hilfe_tun_handy;

  /// Hinweis in einer Beschattung am PC, wie man jemandem folgt
  ///
  /// In de, this message translates to:
  /// **'Klick auf {name}, und du gehst mit etwas Abstand hinterher.'**
  String welt_hilfe_folgen_pc(String name);

  /// Hinweis in einer Beschattung am Handy, wie man jemandem folgt
  ///
  /// In de, this message translates to:
  /// **'Tipp auf {name}, und du gehst mit etwas Abstand hinterher.'**
  String welt_hilfe_folgen_handy(String name);

  /// Zettel, wenn in einer Beschattung etwas geschieht, das ein Foto wert ist
  ///
  /// In de, this message translates to:
  /// **'Da geschieht etwas. Heb die Kamera!'**
  String get beschattung_jetzt_bild;

  /// Im Sucher: Die Person ist zu weit entfernt
  ///
  /// In de, this message translates to:
  /// **'Zu weit weg, geh näher'**
  String get beschattung_mangel_weit;

  /// Im Sucher: Etwas steht zwischen Kamera und Person
  ///
  /// In de, this message translates to:
  /// **'Etwas ist im Weg'**
  String get beschattung_mangel_verdeckt;

  /// Im Sucher: Die Person versteckt sich hinter einer Zeitung
  ///
  /// In de, this message translates to:
  /// **'Die Zeitung verdeckt das Gesicht'**
  String get beschattung_mangel_zeitung;

  /// Im Sucher: Gleich geschieht etwas
  ///
  /// In de, this message translates to:
  /// **'Warte auf den Augenblick'**
  String get beschattung_mangel_warten;

  /// Fotowand: Das gewählte Bild zeigt etwas anderes
  ///
  /// In de, this message translates to:
  /// **'Darauf sieht man: {was}. Für diese Antwort reicht das nicht.'**
  String beschattung_beweis_anderes(String was);

  /// Unter dem Stern für die Bilder: was noch fehlt
  ///
  /// In de, this message translates to:
  /// **'Noch nicht im Bild: {was}'**
  String beschattung_stern_fehlt(String was);

  /// Unter dem Stern fürs unauffällige Folgen: zwei Zahlen
  ///
  /// In de, this message translates to:
  /// **'Aufgefallen: {a}, neu angesetzt: {b}'**
  String beschattung_stern_gestutzt(int a, int b);

  /// Knopf nach einer Befragung im Schlosskeller, allein gespielt: zurück zur Auswahl, wen man als Nächstes befragt
  ///
  /// In de, this message translates to:
  /// **'Nächste Person wählen'**
  String get befragung_naechste;

  /// Titel, wenn die Gäste dem Detektiv allein mit Bots einen Hinweis geben
  ///
  /// In de, this message translates to:
  /// **'Was man dir zuflüstert'**
  String get solo_fluestern;

  /// Nahaufnahme: Antwort auf ein Ding, das man wegziehen kann
  ///
  /// In de, this message translates to:
  /// **'Das lässt sich beiseiteschieben. Zieh daran.'**
  String get handgriff_ding_lose;

  /// Nahaufnahme: Antwort auf ein Ding ohne eigenen Satz
  ///
  /// In de, this message translates to:
  /// **'Daran ist nichts Besonderes.'**
  String get handgriff_ding_nichts;

  /// Abend allein: die gewählte Tat auf der Karte bestätigen
  ///
  /// In de, this message translates to:
  /// **'Ja, das mache ich'**
  String get party_solo_karte_ja;

  /// Abend allein: Überschrift nach einem Wurf mit Pech (am Tisch „Tischruf“)
  ///
  /// In de, this message translates to:
  /// **'Wie geht es weiter?'**
  String get party_solo_nach_pech;

  /// Abend allein: letzter Satz unter dem Schlussbild
  ///
  /// In de, this message translates to:
  /// **'Danke fürs Ermitteln und Mitgruseln.'**
  String get party_solo_dank;

  /// Handgriff Blinken
  ///
  /// In de, this message translates to:
  /// **'Halte irgendwo gedrückt, dann sind alle Lampen an. Kurz für einen Punkt, länger für einen Strich.'**
  String get handgriff_blinken_hilfe;

  /// Handgriff Blinken
  ///
  /// In de, this message translates to:
  /// **'Drüben blinkt es. Du schreibst jedes Licht auf.'**
  String get handgriff_blinken_hilfe_sehen;

  /// Handgriff Blinken
  ///
  /// In de, this message translates to:
  /// **'Welcher Buchstabe ist das? Tippe ihn an.'**
  String get handgriff_blinken_hilfe_lesen;

  /// Handgriff Blinken
  ///
  /// In de, this message translates to:
  /// **'Kurz'**
  String get handgriff_blinken_kurz;

  /// Handgriff Blinken
  ///
  /// In de, this message translates to:
  /// **'Lang'**
  String get handgriff_blinken_lang;

  /// Handgriff Blinken
  ///
  /// In de, this message translates to:
  /// **'Noch einmal zusehen'**
  String get handgriff_blinken_nochmal;

  /// Handgriff Blinken
  ///
  /// In de, this message translates to:
  /// **'Das war zu lang. Achtundzwanzig Lampen gehen aus, und das {b} fängt von vorn an.'**
  String handgriff_blinken_zulang(String b);

  /// Handgriff Blinken
  ///
  /// In de, this message translates to:
  /// **'Das war zu kurz. Halte das Licht länger. Das {b} fängt von vorn an.'**
  String handgriff_blinken_zukurz(String b);

  /// Handgriff Blinken
  ///
  /// In de, this message translates to:
  /// **'Das sieht nur ähnlich aus. Vergleiche Punkt für Punkt.'**
  String get handgriff_blinken_falsch;

  /// Handgriff Blinken
  ///
  /// In de, this message translates to:
  /// **'Alle zählen bis eins. Kurz.'**
  String get handgriff_blinken_tipp_kurz;

  /// Handgriff Blinken
  ///
  /// In de, this message translates to:
  /// **'Alle zählen bis drei. Lang.'**
  String get handgriff_blinken_tipp_lang;

  /// Handgriff Blinken
  ///
  /// In de, this message translates to:
  /// **'Der Kai bei Nacht. Halten macht alle Lampen an.'**
  String get handgriff_blinken_ansage;

  /// Handgriff Knoten
  ///
  /// In de, this message translates to:
  /// **'Zieh das leuchtende Ende die Punkte entlang.'**
  String get handgriff_knoten_hilfe;

  /// Handgriff Knoten
  ///
  /// In de, this message translates to:
  /// **'Tippe eine Kreuzung an: Mal liegt das dünne Tau oben, mal unten. Dann zieh fest.'**
  String get handgriff_knoten_hilfe_kreuzung;

  /// Handgriff Knoten
  ///
  /// In de, this message translates to:
  /// **'Zieh immer dann, wenn das lange Tau durchhängt.'**
  String get handgriff_knoten_hilfe_ziehen;

  /// Handgriff Knoten
  ///
  /// In de, this message translates to:
  /// **'Festziehen'**
  String get handgriff_knoten_ziehen;

  /// Handgriff Knoten
  ///
  /// In de, this message translates to:
  /// **'Jetzt zieht das Meer. Warte, bis das Tau durchhängt.'**
  String get handgriff_knoten_warte;

  /// Handgriff Knoten
  ///
  /// In de, this message translates to:
  /// **'Diese Kreuzung lag falsch herum. Jetzt stimmt sie.'**
  String get handgriff_knoten_tipp;

  /// Handgriff Knoten
  ///
  /// In de, this message translates to:
  /// **'Der Knoten stimmt. Zieh fest, wenn das Tau durchhängt.'**
  String get handgriff_knoten_stimmt;

  /// Handgriff Knoten
  ///
  /// In de, this message translates to:
  /// **'Kreuzung {nr}: Das dünne Tau liegt {lage, select, unten{unten} other{oben}}.'**
  String handgriff_knoten_ansage(int nr, String lage);

  /// No description provided for @buero_titel.
  ///
  /// In de, this message translates to:
  /// **'Dein Büro'**
  String get buero_titel;

  /// No description provided for @buero_unter.
  ///
  /// In de, this message translates to:
  /// **'Richte die Detektei ein, wie sie dir gefällt. Jeder gelöste Fall bringt Sterne für Möbel, Andenken und Besuch.'**
  String get buero_unter;

  /// No description provided for @buero_marke.
  ///
  /// In de, this message translates to:
  /// **'Zuhause'**
  String get buero_marke;

  /// No description provided for @buero_ab.
  ///
  /// In de, this message translates to:
  /// **'Offen nach dem ersten Kapitel der langen Geschichte'**
  String get buero_ab;

  /// No description provided for @buero_eintreten.
  ///
  /// In de, this message translates to:
  /// **'Hineingehen'**
  String get buero_eintreten;

  /// No description provided for @buero_verlassen.
  ///
  /// In de, this message translates to:
  /// **'Büro verlassen'**
  String get buero_verlassen;

  /// No description provided for @buero_laedt.
  ///
  /// In de, this message translates to:
  /// **'Marlies schließt auf …'**
  String get buero_laedt;

  /// No description provided for @buero_einrichten.
  ///
  /// In de, this message translates to:
  /// **'Einrichten'**
  String get buero_einrichten;

  /// No description provided for @buero_fertig.
  ///
  /// In de, this message translates to:
  /// **'Fertig'**
  String get buero_fertig;

  /// No description provided for @buero_sterne.
  ///
  /// In de, this message translates to:
  /// **'{n} Sterne übrig'**
  String buero_sterne(int n);

  /// No description provided for @buero_ansehen.
  ///
  /// In de, this message translates to:
  /// **'Ansehen'**
  String get buero_ansehen;

  /// No description provided for @buero_hinsetzen.
  ///
  /// In de, this message translates to:
  /// **'Hinsetzen'**
  String get buero_hinsetzen;

  /// No description provided for @buero_aufstehen.
  ///
  /// In de, this message translates to:
  /// **'Aufstehen'**
  String get buero_aufstehen;

  /// No description provided for @buero_abheben.
  ///
  /// In de, this message translates to:
  /// **'Abheben'**
  String get buero_abheben;

  /// No description provided for @buero_oeffnen.
  ///
  /// In de, this message translates to:
  /// **'Öffnen'**
  String get buero_oeffnen;

  /// No description provided for @buero_lauschen.
  ///
  /// In de, this message translates to:
  /// **'Einschalten'**
  String get buero_lauschen;

  /// No description provided for @buero_blaettern.
  ///
  /// In de, this message translates to:
  /// **'Blättern'**
  String get buero_blaettern;

  /// No description provided for @buero_auflegen.
  ///
  /// In de, this message translates to:
  /// **'Musik auflegen'**
  String get buero_auflegen;

  /// No description provided for @buero_hinausgehen.
  ///
  /// In de, this message translates to:
  /// **'Hinausgehen'**
  String get buero_hinausgehen;

  /// No description provided for @buero_spielen.
  ///
  /// In de, this message translates to:
  /// **'Anspielen'**
  String get buero_spielen;

  /// No description provided for @nebenbei_schuetteln.
  ///
  /// In de, this message translates to:
  /// **'Schütteln'**
  String get nebenbei_schuetteln;

  /// No description provided for @nebenbei_rascheln.
  ///
  /// In de, this message translates to:
  /// **'Rascheln'**
  String get nebenbei_rascheln;

  /// No description provided for @nebenbei_riechen.
  ///
  /// In de, this message translates to:
  /// **'Daran riechen'**
  String get nebenbei_riechen;

  /// No description provided for @nebenbei_klopfen.
  ///
  /// In de, this message translates to:
  /// **'Daran klopfen'**
  String get nebenbei_klopfen;

  /// No description provided for @nebenbei_hupen.
  ///
  /// In de, this message translates to:
  /// **'Hupen'**
  String get nebenbei_hupen;

  /// No description provided for @nebenbei_aufdrehen.
  ///
  /// In de, this message translates to:
  /// **'Aufdrehen'**
  String get nebenbei_aufdrehen;

  /// No description provided for @nebenbei_planschen.
  ///
  /// In de, this message translates to:
  /// **'Hineinfassen'**
  String get nebenbei_planschen;

  /// No description provided for @nebenbei_springen.
  ///
  /// In de, this message translates to:
  /// **'Hineinspringen'**
  String get nebenbei_springen;

  /// No description provided for @nebenbei_spuelen.
  ///
  /// In de, this message translates to:
  /// **'Spülen'**
  String get nebenbei_spuelen;

  /// No description provided for @nebenbei_spielen.
  ///
  /// In de, this message translates to:
  /// **'Spielen'**
  String get nebenbei_spielen;

  /// No description provided for @nebenbei_klingeln.
  ///
  /// In de, this message translates to:
  /// **'Klingeln'**
  String get nebenbei_klingeln;

  /// No description provided for @nebenbei_stoebern.
  ///
  /// In de, this message translates to:
  /// **'Stöbern'**
  String get nebenbei_stoebern;

  /// No description provided for @nebenbei_naschen.
  ///
  /// In de, this message translates to:
  /// **'Naschen'**
  String get nebenbei_naschen;

  /// No description provided for @nebenbei_abstauben.
  ///
  /// In de, this message translates to:
  /// **'Abstauben'**
  String get nebenbei_abstauben;

  /// No description provided for @nebenbei_lauschen.
  ///
  /// In de, this message translates to:
  /// **'Lauschen'**
  String get nebenbei_lauschen;

  /// No description provided for @nebenbei_umlegen.
  ///
  /// In de, this message translates to:
  /// **'Umlegen'**
  String get nebenbei_umlegen;

  /// No description provided for @nebenbei_ausprobieren.
  ///
  /// In de, this message translates to:
  /// **'Ausprobieren'**
  String get nebenbei_ausprobieren;

  /// No description provided for @nebenbei_zug.
  ///
  /// In de, this message translates to:
  /// **'Einen Zug machen'**
  String get nebenbei_zug;

  /// No description provided for @nebenbei_drehen.
  ///
  /// In de, this message translates to:
  /// **'Daran drehen'**
  String get nebenbei_drehen;

  /// No description provided for @nebenbei_sprechen.
  ///
  /// In de, this message translates to:
  /// **'Hineinsprechen'**
  String get nebenbei_sprechen;

  /// No description provided for @nebenbei_druecken.
  ///
  /// In de, this message translates to:
  /// **'Drücken'**
  String get nebenbei_druecken;

  /// No description provided for @nebenbei_spiegeln.
  ///
  /// In de, this message translates to:
  /// **'In den Spiegel sehen'**
  String get nebenbei_spiegeln;

  /// No description provided for @nebenbei_anstossen.
  ///
  /// In de, this message translates to:
  /// **'Anstupsen'**
  String get nebenbei_anstossen;

  /// No description provided for @nebenbei_aufschuetteln.
  ///
  /// In de, this message translates to:
  /// **'Aufschütteln'**
  String get nebenbei_aufschuetteln;

  /// No description provided for @nebenbei_schneeball.
  ///
  /// In de, this message translates to:
  /// **'Schneeball werfen'**
  String get nebenbei_schneeball;

  /// No description provided for @buero_zeichnen.
  ///
  /// In de, this message translates to:
  /// **'Zeichnen'**
  String get buero_zeichnen;

  /// No description provided for @buero_hindurchsehen.
  ///
  /// In de, this message translates to:
  /// **'Hindurchsehen'**
  String get buero_hindurchsehen;

  /// No description provided for @buero_zu_tagesfall.
  ///
  /// In de, this message translates to:
  /// **'Fall des Tages'**
  String get buero_zu_tagesfall;

  /// No description provided for @buero_zu_geschichte.
  ///
  /// In de, this message translates to:
  /// **'Alle Fälle'**
  String get buero_zu_geschichte;

  /// No description provided for @buero_zu_radio.
  ///
  /// In de, this message translates to:
  /// **'Nachtradio'**
  String get buero_zu_radio;

  /// No description provided for @buero_zu_kartei.
  ///
  /// In de, this message translates to:
  /// **'Personenkartei'**
  String get buero_zu_kartei;

  /// No description provided for @buero_zu_akte.
  ///
  /// In de, this message translates to:
  /// **'Akte aufschlagen'**
  String get buero_zu_akte;

  /// No description provided for @buero_zu_asservate.
  ///
  /// In de, this message translates to:
  /// **'Asservatenkammer'**
  String get buero_zu_asservate;

  /// No description provided for @buero_zu_wege.
  ///
  /// In de, this message translates to:
  /// **'Weggabelungen'**
  String get buero_zu_wege;

  /// No description provided for @buero_zu_profil.
  ///
  /// In de, this message translates to:
  /// **'Dein Ausweis'**
  String get buero_zu_profil;

  /// No description provided for @buero_zu_post.
  ///
  /// In de, this message translates to:
  /// **'Zustellungen'**
  String get buero_zu_post;

  /// No description provided for @buero_zu_abzeichen.
  ///
  /// In de, this message translates to:
  /// **'Abzeichen'**
  String get buero_zu_abzeichen;

  /// No description provided for @buero_zu_gemeinsam.
  ///
  /// In de, this message translates to:
  /// **'Gemeinsam ermitteln'**
  String get buero_zu_gemeinsam;

  /// No description provided for @buero_zu_sammlung.
  ///
  /// In de, this message translates to:
  /// **'Sammlung'**
  String get buero_zu_sammlung;

  /// No description provided for @buero_zu_ablage.
  ///
  /// In de, this message translates to:
  /// **'Ablage sortieren'**
  String get buero_zu_ablage;

  /// No description provided for @buero_zu_puppenhaus.
  ///
  /// In de, this message translates to:
  /// **'Puppenhaus'**
  String get buero_zu_puppenhaus;

  /// No description provided for @buero_zu_altstadt.
  ///
  /// In de, this message translates to:
  /// **'In die Altstadt'**
  String get buero_zu_altstadt;

  /// No description provided for @buero_zu_beschattung.
  ///
  /// In de, this message translates to:
  /// **'Jemanden beschatten'**
  String get buero_zu_beschattung;

  /// No description provided for @buero_zu_einsatz.
  ///
  /// In de, this message translates to:
  /// **'Nachteinsatz'**
  String get buero_zu_einsatz;

  /// No description provided for @buero_weiter_mit.
  ///
  /// In de, this message translates to:
  /// **'Weiter mit {titel}'**
  String buero_weiter_mit(String titel);

  /// No description provided for @buero_alles_geloest.
  ///
  /// In de, this message translates to:
  /// **'Kein offener Fall. Der Schreibtisch ist leer, und das ist ein seltsames Gefühl.'**
  String get buero_alles_geloest;

  /// No description provided for @buero_telefon_klingelt.
  ///
  /// In de, this message translates to:
  /// **'Das Telefon klingelt.'**
  String get buero_telefon_klingelt;

  /// No description provided for @buero_es_klopft.
  ///
  /// In de, this message translates to:
  /// **'Es klopft. {wer} ist da.'**
  String buero_es_klopft(String wer);

  /// No description provided for @buero_gruppe_andenken.
  ///
  /// In de, this message translates to:
  /// **'Andenken'**
  String get buero_gruppe_andenken;

  /// No description provided for @buero_gruppe_sitzen.
  ///
  /// In de, this message translates to:
  /// **'Sitzen'**
  String get buero_gruppe_sitzen;

  /// No description provided for @buero_gruppe_tische.
  ///
  /// In de, this message translates to:
  /// **'Tische'**
  String get buero_gruppe_tische;

  /// No description provided for @buero_gruppe_schraenke.
  ///
  /// In de, this message translates to:
  /// **'Schränke'**
  String get buero_gruppe_schraenke;

  /// No description provided for @buero_gruppe_licht.
  ///
  /// In de, this message translates to:
  /// **'Licht'**
  String get buero_gruppe_licht;

  /// No description provided for @buero_gruppe_gruen.
  ///
  /// In de, this message translates to:
  /// **'Pflanzen'**
  String get buero_gruppe_gruen;

  /// No description provided for @buero_gruppe_boden.
  ///
  /// In de, this message translates to:
  /// **'Teppiche'**
  String get buero_gruppe_boden;

  /// No description provided for @buero_gruppe_klang.
  ///
  /// In de, this message translates to:
  /// **'Klang'**
  String get buero_gruppe_klang;

  /// No description provided for @buero_gruppe_kurios.
  ///
  /// In de, this message translates to:
  /// **'Kurioses'**
  String get buero_gruppe_kurios;

  /// No description provided for @buero_gruppe_hof.
  ///
  /// In de, this message translates to:
  /// **'Hof'**
  String get buero_gruppe_hof;

  /// No description provided for @buero_gruppe_haus.
  ///
  /// In de, this message translates to:
  /// **'Lager'**
  String get buero_gruppe_haus;

  /// No description provided for @buero_gruppe_farbe.
  ///
  /// In de, this message translates to:
  /// **'Wände und Böden'**
  String get buero_gruppe_farbe;

  /// No description provided for @buero_einwand_boden.
  ///
  /// In de, this message translates to:
  /// **'Hier ist kein Boden.'**
  String get buero_einwand_boden;

  /// No description provided for @buero_einwand_besetzt.
  ///
  /// In de, this message translates to:
  /// **'Hier steht schon etwas.'**
  String get buero_einwand_besetzt;

  /// No description provided for @buero_einwand_draussen.
  ///
  /// In de, this message translates to:
  /// **'Das gehört in den Hof.'**
  String get buero_einwand_draussen;

  /// No description provided for @buero_einwand_drinnen.
  ///
  /// In de, this message translates to:
  /// **'Das gehört ins Haus.'**
  String get buero_einwand_drinnen;

  /// No description provided for @buero_einwand_tuer.
  ///
  /// In de, this message translates to:
  /// **'Vor der Tür muss es frei bleiben.'**
  String get buero_einwand_tuer;

  /// No description provided for @buero_einwand_weg.
  ///
  /// In de, this message translates to:
  /// **'So käme niemand mehr vorbei.'**
  String get buero_einwand_weg;

  /// No description provided for @buero_fest.
  ///
  /// In de, this message translates to:
  /// **'Das ist eingebaut und bleibt hier.'**
  String get buero_fest;

  /// No description provided for @buero_farbe.
  ///
  /// In de, this message translates to:
  /// **'Farbe'**
  String get buero_farbe;

  /// No description provided for @buero_zurueckgeben.
  ///
  /// In de, this message translates to:
  /// **'Zurückgeben'**
  String get buero_zurueckgeben;

  /// No description provided for @buero_ins_lager.
  ///
  /// In de, this message translates to:
  /// **'Ins Lager'**
  String get buero_ins_lager;

  /// No description provided for @buero_kostet.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{1 Stern} other{{n} Sterne}}'**
  String buero_kostet(int n);

  /// No description provided for @buero_umsonst.
  ///
  /// In de, this message translates to:
  /// **'geschenkt'**
  String get buero_umsonst;

  /// No description provided for @buero_steht_schon.
  ///
  /// In de, this message translates to:
  /// **'steht schon'**
  String get buero_steht_schon;

  /// No description provided for @buero_zu_teuer.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{Dafür fehlt noch ein Stern.} other{Dafür fehlen noch {n} Sterne.}}'**
  String buero_zu_teuer(int n);

  /// No description provided for @buero_nach_kapitel.
  ///
  /// In de, this message translates to:
  /// **'Kommt nach {titel}'**
  String buero_nach_kapitel(String titel);

  /// No description provided for @buero_lager_leer.
  ///
  /// In de, this message translates to:
  /// **'Das Lager ist leer. Hierher kommt, was du aus dem Haus wegräumst.'**
  String get buero_lager_leer;

  /// No description provided for @buero_zuruecksetzen.
  ///
  /// In de, this message translates to:
  /// **'Alles wie am ersten Tag'**
  String get buero_zuruecksetzen;

  /// No description provided for @buero_zuruecksetzen_frage.
  ///
  /// In de, this message translates to:
  /// **'Alles wieder so hinstellen wie am ersten Tag? Deine Sterne bekommst du zurück.'**
  String get buero_zuruecksetzen_frage;

  /// No description provided for @buero_hilfe_tippen.
  ///
  /// In de, this message translates to:
  /// **'Möbel antippen, dann ziehen. Neues aus der Schublade ins Zimmer ziehen oder antippen.'**
  String get buero_hilfe_tippen;

  /// No description provided for @buero_hilfe_tasten.
  ///
  /// In de, this message translates to:
  /// **'Klicke auf ein Möbel und ziehe es an seinen neuen Platz. Neues ziehst du aus der Schublade ins Zimmer.'**
  String get buero_hilfe_tasten;

  /// No description provided for @buero_hilfe_pad.
  ///
  /// In de, this message translates to:
  /// **'A nimmt ein Möbel und stellt es ab, Y färbt es um. X führt in die Schublade, B zurück ins Zimmer.'**
  String get buero_hilfe_pad;

  /// No description provided for @buero_woher.
  ///
  /// In de, this message translates to:
  /// **'Sterne gibt es überall: für Kapitel, Nachteinsätze, Beschattungen, das Puppenhaus, den Fall des Tages, das Gericht und Gefallen in der Altstadt.'**
  String get buero_woher;

  /// No description provided for @buero_wuensche.
  ///
  /// In de, this message translates to:
  /// **'Wünsche'**
  String get buero_wuensche;

  /// No description provided for @buero_wunsch_erfuellt.
  ///
  /// In de, this message translates to:
  /// **'Wunsch erfüllt'**
  String get buero_wunsch_erfuellt;

  /// No description provided for @buero_wunsch_lohn.
  ///
  /// In de, this message translates to:
  /// **'{n} Sterne dazu'**
  String buero_wunsch_lohn(int n);

  /// No description provided for @buero_gaestebuch.
  ///
  /// In de, this message translates to:
  /// **'Gästebuch'**
  String get buero_gaestebuch;

  /// No description provided for @buero_gaestebuch_leer.
  ///
  /// In de, this message translates to:
  /// **'Noch war niemand da. Nach jedem gelösten Fall kommt früher oder später Besuch.'**
  String get buero_gaestebuch_leer;

  /// No description provided for @buero_gaestebuch_vorn.
  ///
  /// In de, this message translates to:
  /// **'Wer hier war, steht drin. Wer fehlt, kommt noch.'**
  String get buero_gaestebuch_vorn;

  /// No description provided for @buero_blatt_zurueck.
  ///
  /// In de, this message translates to:
  /// **'Zurückblättern'**
  String get buero_blatt_zurueck;

  /// No description provided for @buero_blatt_vor.
  ///
  /// In de, this message translates to:
  /// **'Weiterblättern'**
  String get buero_blatt_vor;

  /// No description provided for @buero_will_reden.
  ///
  /// In de, this message translates to:
  /// **'{wer} möchte dir etwas sagen.'**
  String buero_will_reden(String wer);

  /// No description provided for @buero_stand.
  ///
  /// In de, this message translates to:
  /// **'{besuche, plural, =0{Noch kein Besuch} =1{Ein Besuch} other{{besuche} Besuche}}, {moebel, plural, =0{keine eigenen Möbel} =1{ein eigenes Möbel} other{{moebel} eigene Möbel}}'**
  String buero_stand(int besuche, int moebel);

  /// No description provided for @buero_gesperrt.
  ///
  /// In de, this message translates to:
  /// **'Öffnet, wenn der verschlossene Schrank offen ist: erstes Kapitel der Geschichte.'**
  String get buero_gesperrt;

  /// No description provided for @buero_wand.
  ///
  /// In de, this message translates to:
  /// **'Wandfarbe'**
  String get buero_wand;

  /// No description provided for @buero_boden_in.
  ///
  /// In de, this message translates to:
  /// **'Boden: {raum}'**
  String buero_boden_in(String raum);

  /// No description provided for @buero_wand_gruen.
  ///
  /// In de, this message translates to:
  /// **'Tannengrün'**
  String get buero_wand_gruen;

  /// No description provided for @buero_wand_nachtblau.
  ///
  /// In de, this message translates to:
  /// **'Nachtblau'**
  String get buero_wand_nachtblau;

  /// No description provided for @buero_wand_kirschrot.
  ///
  /// In de, this message translates to:
  /// **'Kirschrot'**
  String get buero_wand_kirschrot;

  /// No description provided for @buero_wand_senf.
  ///
  /// In de, this message translates to:
  /// **'Senfgelb'**
  String get buero_wand_senf;

  /// No description provided for @buero_wand_petrol.
  ///
  /// In de, this message translates to:
  /// **'Petrol'**
  String get buero_wand_petrol;

  /// No description provided for @buero_wand_altrosa.
  ///
  /// In de, this message translates to:
  /// **'Altrosa'**
  String get buero_wand_altrosa;

  /// No description provided for @buero_wand_grau.
  ///
  /// In de, this message translates to:
  /// **'Grau'**
  String get buero_wand_grau;

  /// No description provided for @buero_wand_hell.
  ///
  /// In de, this message translates to:
  /// **'Sandhell'**
  String get buero_wand_hell;

  /// No description provided for @buero_boden_parquet.
  ///
  /// In de, this message translates to:
  /// **'Parkett'**
  String get buero_boden_parquet;

  /// No description provided for @buero_boden_planks.
  ///
  /// In de, this message translates to:
  /// **'Dielen'**
  String get buero_boden_planks;

  /// No description provided for @buero_boden_carpet.
  ///
  /// In de, this message translates to:
  /// **'Teppichboden'**
  String get buero_boden_carpet;

  /// No description provided for @buero_boden_checker.
  ///
  /// In de, this message translates to:
  /// **'Schachbrett'**
  String get buero_boden_checker;

  /// No description provided for @buero_boden_tiles.
  ///
  /// In de, this message translates to:
  /// **'Fliesen'**
  String get buero_boden_tiles;

  /// No description provided for @buero_boden_linoleum.
  ///
  /// In de, this message translates to:
  /// **'Linoleum'**
  String get buero_boden_linoleum;

  /// No description provided for @buero_boden_stone.
  ///
  /// In de, this message translates to:
  /// **'Stein'**
  String get buero_boden_stone;

  /// No description provided for @buero_boden_gravel.
  ///
  /// In de, this message translates to:
  /// **'Kies'**
  String get buero_boden_gravel;

  /// No description provided for @buero_boden_grass.
  ///
  /// In de, this message translates to:
  /// **'Gras'**
  String get buero_boden_grass;

  /// No description provided for @buero_boden_gasse.
  ///
  /// In de, this message translates to:
  /// **'Kopfstein'**
  String get buero_boden_gasse;

  /// No description provided for @buero_boden_snow.
  ///
  /// In de, this message translates to:
  /// **'Schnee'**
  String get buero_boden_snow;

  /// Abzeichen für den Ohrenzeugen
  ///
  /// In de, this message translates to:
  /// **'Feines Gehör'**
  String get abzeichen_ohren;

  /// Abzeichen für den Ohrenzeugen
  ///
  /// In de, this message translates to:
  /// **'Beschrifte im Ohrenzeugen zehn Bänder.'**
  String get abzeichen_ohren_text;

  /// Abzeichen für den Ohrenzeugen
  ///
  /// In de, this message translates to:
  /// **'Goldenes Ohr'**
  String get abzeichen_goldohr;

  /// Abzeichen für den Ohrenzeugen
  ///
  /// In de, this message translates to:
  /// **'Beschrifte zehn Bänder ohne Ringe und ohne Fehler.'**
  String get abzeichen_goldohr_text;

  /// Abzeichen für den Ohrenzeugen
  ///
  /// In de, this message translates to:
  /// **'Nichts mehr ohne Zettel'**
  String get abzeichen_zettel;

  /// Abzeichen für den Ohrenzeugen
  ///
  /// In de, this message translates to:
  /// **'Beschrifte alle Bänder in Poldis acht Kisten.'**
  String get abzeichen_zettel_text;

  /// No description provided for @ohr_titel.
  ///
  /// In de, this message translates to:
  /// **'Ohrenzeuge'**
  String get ohr_titel;

  /// No description provided for @ohr_unter.
  ///
  /// In de, this message translates to:
  /// **'Du siehst nichts. Du hörst alles.'**
  String get ohr_unter;

  /// No description provided for @ohr_marke.
  ///
  /// In de, this message translates to:
  /// **'Acht Kisten Tonband'**
  String get ohr_marke;

  /// No description provided for @ohr_beginnen.
  ///
  /// In de, this message translates to:
  /// **'Band einlegen'**
  String get ohr_beginnen;

  /// No description provided for @ohr_alle.
  ///
  /// In de, this message translates to:
  /// **'Alle Kisten'**
  String get ohr_alle;

  /// No description provided for @ohr_vorwort.
  ///
  /// In de, this message translates to:
  /// **'Poldi Navratil, Geräuschemacher aus Wien, hat acht Kisten voller Tonbänder hinterlassen. Auf keinem steht, wer darauf zu hören ist. Setz den Kopfhörer auf, erkenne die Leute am Gang und schreib die Zettel, die er nie geschrieben hat.'**
  String get ohr_vorwort;

  /// No description provided for @ohr_los.
  ///
  /// In de, this message translates to:
  /// **'Abspielen'**
  String get ohr_los;

  /// No description provided for @ohr_halt.
  ///
  /// In de, this message translates to:
  /// **'Anhalten'**
  String get ohr_halt;

  /// No description provided for @ohr_zurueck.
  ///
  /// In de, this message translates to:
  /// **'Fünf Sekunden zurück'**
  String get ohr_zurueck;

  /// No description provided for @ohr_anfang.
  ///
  /// In de, this message translates to:
  /// **'Zum Anfang'**
  String get ohr_anfang;

  /// No description provided for @ohr_tempo.
  ///
  /// In de, this message translates to:
  /// **'Tempo'**
  String get ohr_tempo;

  /// No description provided for @ohr_links.
  ///
  /// In de, this message translates to:
  /// **'Nur linkes Ohr'**
  String get ohr_links;

  /// No description provided for @ohr_rechts.
  ///
  /// In de, this message translates to:
  /// **'Nur rechtes Ohr'**
  String get ohr_rechts;

  /// No description provided for @ohr_beide.
  ///
  /// In de, this message translates to:
  /// **'Beide Ohren'**
  String get ohr_beide;

  /// No description provided for @ohr_regal.
  ///
  /// In de, this message translates to:
  /// **'Poldis Schuhregal'**
  String get ohr_regal;

  /// No description provided for @ohr_regal_text.
  ///
  /// In de, this message translates to:
  /// **'Tippe auf Schuhe: Sie gehen ein paar Schritte. Dann tippe auf die Spur, zu der sie gehören.'**
  String get ohr_regal_text;

  /// No description provided for @ohr_hand.
  ///
  /// In de, this message translates to:
  /// **'{name} in der Hand. Zu welcher Spur?'**
  String ohr_hand(String name);

  /// No description provided for @ohr_wer.
  ///
  /// In de, this message translates to:
  /// **'Wer geht hier?'**
  String get ohr_wer;

  /// No description provided for @ohr_spur.
  ///
  /// In de, this message translates to:
  /// **'Spur {nr}'**
  String ohr_spur(int nr);

  /// No description provided for @ohr_spur_leer.
  ///
  /// In de, this message translates to:
  /// **'noch leer'**
  String get ohr_spur_leer;

  /// No description provided for @ohr_pruefen.
  ///
  /// In de, this message translates to:
  /// **'Zettel prüfen'**
  String get ohr_pruefen;

  /// No description provided for @ohr_fehlt.
  ///
  /// In de, this message translates to:
  /// **'Auf dem Zettel ist noch etwas frei.'**
  String get ohr_fehlt;

  /// No description provided for @ohr_falsch.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{Eine Angabe stimmt nicht.} other{{n} Angaben stimmen nicht.}}'**
  String ohr_falsch(int n);

  /// No description provided for @ohr_welche.
  ///
  /// In de, this message translates to:
  /// **'Welche? (ein Stern)'**
  String get ohr_welche;

  /// No description provided for @ohr_nochmal.
  ///
  /// In de, this message translates to:
  /// **'Noch einmal hören'**
  String get ohr_nochmal;

  /// No description provided for @ohr_rat.
  ///
  /// In de, this message translates to:
  /// **'Poldis Rat'**
  String get ohr_rat;

  /// No description provided for @ohr_licht.
  ///
  /// In de, this message translates to:
  /// **'Licht an!'**
  String get ohr_licht;

  /// No description provided for @ohr_weiter.
  ///
  /// In de, this message translates to:
  /// **'Nächstes Band'**
  String get ohr_weiter;

  /// No description provided for @ohr_bei_licht.
  ///
  /// In de, this message translates to:
  /// **'Bei Licht anhören'**
  String get ohr_bei_licht;

  /// No description provided for @ohr_kisten.
  ///
  /// In de, this message translates to:
  /// **'Zu den Kisten'**
  String get ohr_kisten;

  /// No description provided for @ohr_hier.
  ///
  /// In de, this message translates to:
  /// **'Hier ist es'**
  String get ohr_hier;

  /// No description provided for @ohr_hier_leer.
  ///
  /// In de, this message translates to:
  /// **'Halte das Band an der Stelle an und tippe auf „Hier ist es“.'**
  String get ohr_hier_leer;

  /// No description provided for @ohr_hier_bei.
  ///
  /// In de, this message translates to:
  /// **'Markiert bei {zeit}'**
  String ohr_hier_bei(String zeit);

  /// No description provided for @ohr_ringe.
  ///
  /// In de, this message translates to:
  /// **'Ringe zeigen'**
  String get ohr_ringe;

  /// No description provided for @ohr_ringe_text.
  ///
  /// In de, this message translates to:
  /// **'Ohne Ringe zählt nur dein Gehör. Dafür gibt es ein goldenes Ohr.'**
  String get ohr_ringe_text;

  /// No description provided for @ohr_gold.
  ///
  /// In de, this message translates to:
  /// **'Nur gehört, nichts gesehen: ein goldenes Ohr.'**
  String get ohr_gold;

  /// No description provided for @ohr_zu.
  ///
  /// In de, this message translates to:
  /// **'Öffnet nach {n} Bändern in „{kiste}“'**
  String ohr_zu(int n, String kiste);

  /// No description provided for @ohr_band.
  ///
  /// In de, this message translates to:
  /// **'Band {nr}'**
  String ohr_band(int nr);

  /// No description provided for @ohr_stand.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{Ein Band beschriftet} other{{n} Bänder beschriftet}}'**
  String ohr_stand(int n);

  /// No description provided for @ohr_kein_ton.
  ///
  /// In de, this message translates to:
  /// **'Der Ton ist aus. Darum steht unter dem Raum, was gerade zu hören wäre.'**
  String get ohr_kein_ton;

  /// No description provided for @ohr_kopfhoerer.
  ///
  /// In de, this message translates to:
  /// **'Am besten mit Kopfhörern: Dann hörst du, ob jemand links oder rechts geht. Zu zweit geht es auch: Eine Person hat die Kopfhörer, die andere den Zettel, und ihr müsst reden.'**
  String get ohr_kopfhoerer;

  /// No description provided for @ohr_reihe.
  ///
  /// In de, this message translates to:
  /// **'Tippe sie der Reihe nach an.'**
  String get ohr_reihe;

  /// No description provided for @ohr_weniger.
  ///
  /// In de, this message translates to:
  /// **'Eins weniger'**
  String get ohr_weniger;

  /// No description provided for @ohr_mehr.
  ///
  /// In de, this message translates to:
  /// **'Eins mehr'**
  String get ohr_mehr;

  /// No description provided for @ohr_laedt.
  ///
  /// In de, this message translates to:
  /// **'Das Band wird eingelegt …'**
  String get ohr_laedt;

  /// No description provided for @ohr_klang.
  ///
  /// In de, this message translates to:
  /// **'{name, select, absatz{Spitze Absätze} stiefel{Schwere Stiefel} schlappen{Pantoffeln} gummi{Quietschende Gummisohlen} holz{Hohles Holz} schlurf{Schleifende Sohlen} nagel{Genagelte Schuhe} barfuss{Nackte Füße} pfote{Pfoten mit Krallen} sandale{Leichte Sandalen} leder{Knarzendes Leder} sporn{Stiefel mit Schnallen} rad{Ein quietschendes Rad} socke{Socken} stock{Ein Stock} tuer{Eine Tür} other{Ein Geräusch}}'**
  String ohr_klang(String name);

  /// Bestätigen einer Entscheidung: was danach nicht mehr geht
  ///
  /// In de, this message translates to:
  /// **'Das ist endgültig. Die anderen Möglichkeiten fallen in dieser Entscheidung dann weg.'**
  String get party_karte_endgueltig;

  /// No description provided for @kab_titel.
  ///
  /// In de, this message translates to:
  /// **'Rätselkabinett'**
  String get kab_titel;

  /// No description provided for @kab_unter.
  ///
  /// In de, this message translates to:
  /// **'Ein alter Schrank mit vielen Schubladen. In jeder liegt etwas, das man mit den Händen löst.'**
  String get kab_unter;

  /// No description provided for @kab_marke.
  ///
  /// In de, this message translates to:
  /// **'Knobeln'**
  String get kab_marke;

  /// No description provided for @kab_stand.
  ///
  /// In de, this message translates to:
  /// **'{n} von {m} Rätseln der Geschichte gestempelt'**
  String kab_stand(int n, int m);

  /// No description provided for @kab_tag_titel.
  ///
  /// In de, this message translates to:
  /// **'Runde des Tages'**
  String get kab_tag_titel;

  /// No description provided for @kab_tag_text.
  ///
  /// In de, this message translates to:
  /// **'Fünf Aufgaben, für alle dieselben. Montags leicht, sonntags knifflig.'**
  String get kab_tag_text;

  /// No description provided for @kab_tag_fertig.
  ///
  /// In de, this message translates to:
  /// **'Für heute geschafft. Um Mitternacht liegen fünf neue auf dem Tablett.'**
  String get kab_tag_fertig;

  /// No description provided for @kab_tag_los.
  ///
  /// In de, this message translates to:
  /// **'Runde beginnen'**
  String get kab_tag_los;

  /// No description provided for @kab_tag_weiter.
  ///
  /// In de, this message translates to:
  /// **'Weiter mit Aufgabe {n}'**
  String kab_tag_weiter(int n);

  /// No description provided for @kab_tag_serie.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{1 Tag} other{{n} Tage}} in Folge'**
  String kab_tag_serie(int n);

  /// No description provided for @kab_tag_nr.
  ///
  /// In de, this message translates to:
  /// **'Aufgabe {n} von {m}'**
  String kab_tag_nr(int n, int m);

  /// No description provided for @kab_tag_ende.
  ///
  /// In de, this message translates to:
  /// **'Runde geschafft'**
  String get kab_tag_ende;

  /// No description provided for @kab_tag_sauber.
  ///
  /// In de, this message translates to:
  /// **'Alle fünf ohne einen einzigen Tipp. Davon erzählt man sich im Treppenhaus.'**
  String get kab_tag_sauber;

  /// No description provided for @kab_tag_gut.
  ///
  /// In de, this message translates to:
  /// **'Fünf Aufgaben, fünf Stempel. Morgen liegen neue bereit.'**
  String get kab_tag_gut;

  /// No description provided for @kab_tag_teilen.
  ///
  /// In de, this message translates to:
  /// **'Ergebnis verschicken'**
  String get kab_tag_teilen;

  /// No description provided for @kab_tag_teilen_text.
  ///
  /// In de, this message translates to:
  /// **'Mordakte, die Knobelrunde vom {datum}: {stempel} in {zeit}. Schaffst du sie auch?'**
  String kab_tag_teilen_text(String datum, String stempel, String zeit);

  /// No description provided for @kab_zeit.
  ///
  /// In de, this message translates to:
  /// **'Zeit {zeit}'**
  String kab_zeit(String zeit);

  /// No description provided for @kab_frisch.
  ///
  /// In de, this message translates to:
  /// **'Frische Aufgabe'**
  String get kab_frisch;

  /// No description provided for @kab_frisch_text.
  ///
  /// In de, this message translates to:
  /// **'Jedes Mal eine neue. Wer eine Stufe löst, darf an die nächste.'**
  String get kab_frisch_text;

  /// No description provided for @kab_stufe.
  ///
  /// In de, this message translates to:
  /// **'Stufe {n}'**
  String kab_stufe(int n);

  /// No description provided for @kab_stufe_zu.
  ///
  /// In de, this message translates to:
  /// **'Stufe {n}, noch verschlossen'**
  String kab_stufe_zu(int n);

  /// No description provided for @kab_geschichte.
  ///
  /// In de, this message translates to:
  /// **'Aus der Geschichte'**
  String get kab_geschichte;

  /// No description provided for @kab_verschlossen.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{Eine Karte ist noch verschlossen. Sie kommt mit einem späteren Kapitel.} other{{n} Karten sind noch verschlossen. Sie kommen mit späteren Kapiteln.}}'**
  String kab_verschlossen(int n);

  /// No description provided for @kab_alle_da.
  ///
  /// In de, this message translates to:
  /// **'Alle Karten dieser Schublade liegen offen.'**
  String get kab_alle_da;

  /// No description provided for @kab_fach_stand.
  ///
  /// In de, this message translates to:
  /// **'{n} von {m}'**
  String kab_fach_stand(int n, int m);

  /// No description provided for @kab_fach_neu.
  ///
  /// In de, this message translates to:
  /// **'immer neu'**
  String get kab_fach_neu;

  /// No description provided for @kab_geloest_mal.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{1 frische Aufgabe gelöst} other{{n} frische Aufgaben gelöst}}'**
  String kab_geloest_mal(int n);

  /// No description provided for @kab_rang_0.
  ///
  /// In de, this message translates to:
  /// **'Neuling'**
  String get kab_rang_0;

  /// No description provided for @kab_rang_1.
  ///
  /// In de, this message translates to:
  /// **'Lehrling'**
  String get kab_rang_1;

  /// No description provided for @kab_rang_2.
  ///
  /// In de, this message translates to:
  /// **'Geselle'**
  String get kab_rang_2;

  /// No description provided for @kab_rang_3.
  ///
  /// In de, this message translates to:
  /// **'Meister'**
  String get kab_rang_3;

  /// No description provided for @kab_rang_neu.
  ///
  /// In de, this message translates to:
  /// **'Neuer Rang in dieser Schublade: {rang}'**
  String kab_rang_neu(String rang);

  /// No description provided for @kab_sauber.
  ///
  /// In de, this message translates to:
  /// **'Ohne Hilfe'**
  String get kab_sauber;

  /// No description provided for @kab_gut.
  ///
  /// In de, this message translates to:
  /// **'Gelöst'**
  String get kab_gut;

  /// No description provided for @kab_hilfe.
  ///
  /// In de, this message translates to:
  /// **'Mit Hilfe'**
  String get kab_hilfe;

  /// No description provided for @kab_ungestempelt.
  ///
  /// In de, this message translates to:
  /// **'noch ohne Stempel'**
  String get kab_ungestempelt;

  /// No description provided for @kab_noch_einmal.
  ///
  /// In de, this message translates to:
  /// **'Noch einmal'**
  String get kab_noch_einmal;

  /// No description provided for @kab_naechste.
  ///
  /// In de, this message translates to:
  /// **'Nächste Aufgabe'**
  String get kab_naechste;

  /// No description provided for @kab_stempel_besser.
  ///
  /// In de, this message translates to:
  /// **'Löse sie ohne Tipp und ohne Fehler, dann wird der Stempel golden.'**
  String get kab_stempel_besser;

  /// No description provided for @kab_verschicken.
  ///
  /// In de, this message translates to:
  /// **'Diese Aufgabe verschicken'**
  String get kab_verschicken;

  /// No description provided for @kab_verschicken_text.
  ///
  /// In de, this message translates to:
  /// **'Mordakte, eine Aufgabe aus dem Rätselkabinett: „{titel}“. Kommst du ohne Tipp aus?'**
  String kab_verschicken_text(String titel);

  /// No description provided for @kab_kopiert.
  ///
  /// In de, this message translates to:
  /// **'Kopiert. Du kannst es jetzt einfügen.'**
  String get kab_kopiert;

  /// No description provided for @kab_zur_lade.
  ///
  /// In de, this message translates to:
  /// **'Zur Schublade'**
  String get kab_zur_lade;

  /// No description provided for @kab_zum_schrank.
  ///
  /// In de, this message translates to:
  /// **'Zum Schrank'**
  String get kab_zum_schrank;

  /// No description provided for @kab_ueberraschung.
  ///
  /// In de, this message translates to:
  /// **'Überrasch mich'**
  String get kab_ueberraschung;

  /// No description provided for @kab_ueberraschung_text.
  ///
  /// In de, this message translates to:
  /// **'Irgendetwas, das du lange nicht hattest'**
  String get kab_ueberraschung_text;

  /// No description provided for @kab_kaputt.
  ///
  /// In de, this message translates to:
  /// **'Diese Aufgabe gibt es nicht. Vielleicht fehlt am Ende der Adresse etwas.'**
  String get kab_kaputt;

  /// No description provided for @kab_stimmt.
  ///
  /// In de, this message translates to:
  /// **'Stimmt.'**
  String get kab_stimmt;

  /// No description provided for @kab_alle.
  ///
  /// In de, this message translates to:
  /// **'Schrank öffnen'**
  String get kab_alle;

  /// No description provided for @kab_plakat_stand.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{1 Runde geschafft} other{{n} Runden geschafft}}'**
  String kab_plakat_stand(int n);

  /// No description provided for @buero_zu_kabinett.
  ///
  /// In de, this message translates to:
  /// **'Rätselkabinett öffnen'**
  String get buero_zu_kabinett;

  /// No description provided for @abzeichen_stempler.
  ///
  /// In de, this message translates to:
  /// **'Gut gestempelt'**
  String get abzeichen_stempler;

  /// No description provided for @abzeichen_stempler_text.
  ///
  /// In de, this message translates to:
  /// **'Löse fünfzig Rätsel der Geschichte im Kabinett oder im Kapitel ohne Hilfe.'**
  String get abzeichen_stempler_text;

  /// No description provided for @abzeichen_tablett.
  ///
  /// In de, this message translates to:
  /// **'Leeres Tablett'**
  String get abzeichen_tablett;

  /// No description provided for @abzeichen_tablett_text.
  ///
  /// In de, this message translates to:
  /// **'Schaffe zehn Runden des Tages im Rätselkabinett.'**
  String get abzeichen_tablett_text;

  /// No description provided for @kab_turnier.
  ///
  /// In de, this message translates to:
  /// **'Rätselturnier'**
  String get kab_turnier;

  /// No description provided for @kab_turnier_text.
  ///
  /// In de, this message translates to:
  /// **'Zwei bis sechs Leute, ein Gerät. Jede Runde öffnet ihr eine Schublade, und alle lösen daraus eine eigene Aufgabe.'**
  String get kab_turnier_text;

  /// No description provided for @kab_turnier_los.
  ///
  /// In de, this message translates to:
  /// **'Turnier beginnen'**
  String get kab_turnier_los;

  /// No description provided for @kab_turnier_auf.
  ///
  /// In de, this message translates to:
  /// **'Turnier aufstellen'**
  String get kab_turnier_auf;

  /// No description provided for @kab_turnier_wer.
  ///
  /// In de, this message translates to:
  /// **'Wer spielt mit?'**
  String get kab_turnier_wer;

  /// No description provided for @kab_turnier_name.
  ///
  /// In de, this message translates to:
  /// **'Name'**
  String get kab_turnier_name;

  /// No description provided for @kab_turnier_gesicht.
  ///
  /// In de, this message translates to:
  /// **'Anderes Gesicht für {name}'**
  String kab_turnier_gesicht(String name);

  /// No description provided for @kab_turnier_dazu.
  ///
  /// In de, this message translates to:
  /// **'Noch jemand'**
  String get kab_turnier_dazu;

  /// No description provided for @kab_turnier_weg.
  ///
  /// In de, this message translates to:
  /// **'{name} spielt nicht mit'**
  String kab_turnier_weg(String name);

  /// No description provided for @kab_turnier_runden.
  ///
  /// In de, this message translates to:
  /// **'Runden'**
  String get kab_turnier_runden;

  /// No description provided for @kab_turnier_schwer.
  ///
  /// In de, this message translates to:
  /// **'Wie knifflig?'**
  String get kab_turnier_schwer;

  /// No description provided for @kab_turnier_leicht.
  ///
  /// In de, this message translates to:
  /// **'Gemütlich'**
  String get kab_turnier_leicht;

  /// No description provided for @kab_turnier_mittel.
  ///
  /// In de, this message translates to:
  /// **'Ordentlich'**
  String get kab_turnier_mittel;

  /// No description provided for @kab_turnier_hart.
  ///
  /// In de, this message translates to:
  /// **'Knifflig'**
  String get kab_turnier_hart;

  /// No description provided for @kab_turnier_dauer.
  ///
  /// In de, this message translates to:
  /// **'Dauert etwa {n} Minuten.'**
  String kab_turnier_dauer(int n);

  /// No description provided for @kab_turnier_runde.
  ///
  /// In de, this message translates to:
  /// **'Runde {n} von {m}'**
  String kab_turnier_runde(int n, int m);

  /// No description provided for @kab_turnier_sucht.
  ///
  /// In de, this message translates to:
  /// **'{name} sucht aus'**
  String kab_turnier_sucht(String name);

  /// No description provided for @kab_turnier_warum.
  ///
  /// In de, this message translates to:
  /// **'Wer hinten liegt, darf die Schublade wählen. Und wer wählt, fängt an.'**
  String get kab_turnier_warum;

  /// No description provided for @kab_turnier_warum_erst.
  ///
  /// In de, this message translates to:
  /// **'Noch liegt niemand hinten. Darum fängt {name} einfach an.'**
  String kab_turnier_warum_erst(String name);

  /// No description provided for @kab_turnier_dran.
  ///
  /// In de, this message translates to:
  /// **'{name} ist dran'**
  String kab_turnier_dran(String name);

  /// No description provided for @kab_turnier_gib.
  ///
  /// In de, this message translates to:
  /// **'Gib das Gerät an {name}. Die Uhr läuft erst, wenn die Aufgabe daliegt.'**
  String kab_turnier_gib(String name);

  /// No description provided for @kab_turnier_zusehen.
  ///
  /// In de, this message translates to:
  /// **'Zusehen ist erlaubt. Jeder bekommt eine andere Aufgabe.'**
  String get kab_turnier_zusehen;

  /// No description provided for @kab_turnier_bereit.
  ///
  /// In de, this message translates to:
  /// **'Ich bin so weit'**
  String get kab_turnier_bereit;

  /// No description provided for @kab_turnier_davor.
  ///
  /// In de, this message translates to:
  /// **'{name}: {stempel}, {zeit}'**
  String kab_turnier_davor(String name, String stempel, String zeit);

  /// No description provided for @kab_turnier_auf_wort.
  ///
  /// In de, this message translates to:
  /// **'Aufgegeben'**
  String get kab_turnier_auf_wort;

  /// No description provided for @kab_turnier_aufgeben.
  ///
  /// In de, this message translates to:
  /// **'Aufgeben?'**
  String get kab_turnier_aufgeben;

  /// No description provided for @kab_turnier_aufgeben_text.
  ///
  /// In de, this message translates to:
  /// **'Dann gibt es in dieser Runde keine Punkte für {name}.'**
  String kab_turnier_aufgeben_text(String name);

  /// No description provided for @kab_turnier_doch.
  ///
  /// In de, this message translates to:
  /// **'Weiterspielen'**
  String get kab_turnier_doch;

  /// No description provided for @kab_turnier_ja.
  ///
  /// In de, this message translates to:
  /// **'Aufgeben'**
  String get kab_turnier_ja;

  /// No description provided for @kab_turnier_stand.
  ///
  /// In de, this message translates to:
  /// **'So steht es'**
  String get kab_turnier_stand;

  /// No description provided for @kab_turnier_punkte.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{1 Punkt} other{{n} Punkte}}'**
  String kab_turnier_punkte(int n);

  /// No description provided for @kab_turnier_regel.
  ///
  /// In de, this message translates to:
  /// **'Ohne Hilfe gibt es drei Punkte, gelöst zwei, mit Hilfe einen. Wer am schnellsten war, bekommt zwei dazu.'**
  String get kab_turnier_regel;

  /// No description provided for @kab_turnier_naechste.
  ///
  /// In de, this message translates to:
  /// **'Nächste Runde'**
  String get kab_turnier_naechste;

  /// No description provided for @kab_turnier_zum_ende.
  ///
  /// In de, this message translates to:
  /// **'Zur Siegerehrung'**
  String get kab_turnier_zum_ende;

  /// No description provided for @kab_turnier_sieg.
  ///
  /// In de, this message translates to:
  /// **'{name} gewinnt'**
  String kab_turnier_sieg(String name);

  /// No description provided for @kab_turnier_gleich.
  ///
  /// In de, this message translates to:
  /// **'Gleich viele Punkte. {name} war nur schneller.'**
  String kab_turnier_gleich(String name);

  /// No description provided for @kab_turnier_sieg_text.
  ///
  /// In de, this message translates to:
  /// **'Der Schrank verbeugt sich. Es klemmt kurz, dann geht es wieder.'**
  String get kab_turnier_sieg_text;

  /// No description provided for @kab_turnier_revanche.
  ///
  /// In de, this message translates to:
  /// **'Revanche'**
  String get kab_turnier_revanche;

  /// No description provided for @kab_turnier_teilen_text.
  ///
  /// In de, this message translates to:
  /// **'Mordakte, Rätselturnier: {liste}. Wer traut sich beim nächsten Mal?'**
  String kab_turnier_teilen_text(String liste);

  /// No description provided for @kab_turnier_abbruch.
  ///
  /// In de, this message translates to:
  /// **'Turnier beenden?'**
  String get kab_turnier_abbruch;

  /// No description provided for @kab_turnier_abbruch_text.
  ///
  /// In de, this message translates to:
  /// **'Der Punktestand geht dabei verloren.'**
  String get kab_turnier_abbruch_text;

  /// No description provided for @kab_turnier_abbruch_ja.
  ///
  /// In de, this message translates to:
  /// **'Beenden'**
  String get kab_turnier_abbruch_ja;

  /// No description provided for @kab_mehr.
  ///
  /// In de, this message translates to:
  /// **'Weitere Karten ({n})'**
  String kab_mehr(int n);

  /// No description provided for @zeitung_kw_richtig.
  ///
  /// In de, this message translates to:
  /// **'Alles, was dasteht, stimmt.'**
  String get zeitung_kw_richtig;

  /// No description provided for @zeitung_kw_falsch.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, one{Ein Buchstabe stimmt nicht.} other{{n} Buchstaben stimmen nicht.}}'**
  String zeitung_kw_falsch(int n);

  /// No description provided for @zeitung_kw_gitter.
  ///
  /// In de, this message translates to:
  /// **'Kreuzworträtsel, {g} von {n} Wörtern gelöst'**
  String zeitung_kw_gitter(int g, int n);

  /// No description provided for @zeitung_kw_stand.
  ///
  /// In de, this message translates to:
  /// **'{g} von {n} Wörtern'**
  String zeitung_kw_stand(int g, int n);

  /// No description provided for @zeitung_kw_buchstabe.
  ///
  /// In de, this message translates to:
  /// **'Buchstabe zeigen'**
  String get zeitung_kw_buchstabe;

  /// No description provided for @zeitung_kw_pruefen.
  ///
  /// In de, this message translates to:
  /// **'Prüfen'**
  String get zeitung_kw_pruefen;

  /// No description provided for @zeitung_kw_quer.
  ///
  /// In de, this message translates to:
  /// **'Waagerecht'**
  String get zeitung_kw_quer;

  /// No description provided for @zeitung_kw_runter.
  ///
  /// In de, this message translates to:
  /// **'Senkrecht'**
  String get zeitung_kw_runter;

  /// No description provided for @zeitung_kw_davor.
  ///
  /// In de, this message translates to:
  /// **'Hinweis davor'**
  String get zeitung_kw_davor;

  /// No description provided for @zeitung_kw_danach.
  ///
  /// In de, this message translates to:
  /// **'Nächster Hinweis'**
  String get zeitung_kw_danach;

  /// No description provided for @zeitung_kw_laenge.
  ///
  /// In de, this message translates to:
  /// **'({n})'**
  String zeitung_kw_laenge(int n);

  /// No description provided for @zeitung_kw_loesung.
  ///
  /// In de, this message translates to:
  /// **'Lösungswort'**
  String get zeitung_kw_loesung;

  /// No description provided for @zeitung_kw_loeschen.
  ///
  /// In de, this message translates to:
  /// **'Buchstabe löschen'**
  String get zeitung_kw_loeschen;

  /// No description provided for @zeitung_kw_schreiben.
  ///
  /// In de, this message translates to:
  /// **'Buchstaben wählen'**
  String get zeitung_kw_schreiben;

  /// No description provided for @zeitung_bild_original.
  ///
  /// In de, this message translates to:
  /// **'Original'**
  String get zeitung_bild_original;

  /// No description provided for @zeitung_bild_faelschung.
  ///
  /// In de, this message translates to:
  /// **'Fälschung'**
  String get zeitung_bild_faelschung;

  /// No description provided for @zeitung_bild_stand.
  ///
  /// In de, this message translates to:
  /// **'{g} von {n} Unterschieden'**
  String zeitung_bild_stand(int g, int n);

  /// No description provided for @zeitung_bild_hilfe.
  ///
  /// In de, this message translates to:
  /// **'Ungefähr zeigen'**
  String get zeitung_bild_hilfe;

  /// No description provided for @zeitung_titel.
  ///
  /// In de, this message translates to:
  /// **'Der Laternenbote'**
  String get zeitung_titel;

  /// No description provided for @zeitung_motto.
  ///
  /// In de, this message translates to:
  /// **'Die Zeitung für alle, die abends noch wach sind'**
  String get zeitung_motto;

  /// No description provided for @zeitung_nummer.
  ///
  /// In de, this message translates to:
  /// **'Nummer {n}'**
  String zeitung_nummer(int n);

  /// No description provided for @zeitung_preis.
  ///
  /// In de, this message translates to:
  /// **'Preis: ein bisschen Zeit'**
  String get zeitung_preis;

  /// No description provided for @zeitung_kurz.
  ///
  /// In de, this message translates to:
  /// **'Kurz gemeldet'**
  String get zeitung_kurz;

  /// No description provided for @zeitung_detektei.
  ///
  /// In de, this message translates to:
  /// **'Aus der Detektei'**
  String get zeitung_detektei;

  /// No description provided for @zeitung_rat.
  ///
  /// In de, this message translates to:
  /// **'Fräulein Zwick rät'**
  String get zeitung_rat;

  /// No description provided for @zeitung_wetter.
  ///
  /// In de, this message translates to:
  /// **'Das Wetter'**
  String get zeitung_wetter;

  /// No description provided for @zeitung_kw_titel.
  ///
  /// In de, this message translates to:
  /// **'Kreuzworträtsel'**
  String get zeitung_kw_titel;

  /// No description provided for @zeitung_kw_text.
  ///
  /// In de, this message translates to:
  /// **'{n} Wörter und ein Lösungswort'**
  String zeitung_kw_text(int n);

  /// No description provided for @zeitung_kw_weiter.
  ///
  /// In de, this message translates to:
  /// **'Angefangen. Der Stift liegt noch da.'**
  String get zeitung_kw_weiter;

  /// No description provided for @zeitung_bild_titel.
  ///
  /// In de, this message translates to:
  /// **'Original und Fälschung'**
  String get zeitung_bild_titel;

  /// No description provided for @zeitung_bild_text.
  ///
  /// In de, this message translates to:
  /// **'Im zweiten Bild stimmen {n} Dinge nicht.'**
  String zeitung_bild_text(int n);

  /// No description provided for @zeitung_bild_gefunden.
  ///
  /// In de, this message translates to:
  /// **'Alle {n} Unterschiede gefunden. Dir macht so schnell keiner etwas vor.'**
  String zeitung_bild_gefunden(int n);

  /// No description provided for @zeitung_scheine.
  ///
  /// In de, this message translates to:
  /// **'Heute auch noch'**
  String get zeitung_scheine;

  /// No description provided for @zeitung_schein_fall.
  ///
  /// In de, this message translates to:
  /// **'Ein kleiner Fall, in zehn Minuten gelöst'**
  String get zeitung_schein_fall;

  /// No description provided for @zeitung_schein_nacht.
  ///
  /// In de, this message translates to:
  /// **'Ein Haus, eine Uhr, eine Frage: Wer war wo?'**
  String get zeitung_schein_nacht;

  /// No description provided for @zeitung_schein_runde.
  ///
  /// In de, this message translates to:
  /// **'Fünf Aufgaben, für alle dieselben'**
  String get zeitung_schein_runde;

  /// No description provided for @zeitung_schein_da.
  ///
  /// In de, this message translates to:
  /// **'Für heute eingelöst'**
  String get zeitung_schein_da;

  /// No description provided for @zeitung_anzeigen.
  ///
  /// In de, this message translates to:
  /// **'Kleinanzeigen'**
  String get zeitung_anzeigen;

  /// No description provided for @zeitung_anzeigen_text.
  ///
  /// In de, this message translates to:
  /// **'Gefällt dir eine? Antippen schneidet sie aus.'**
  String get zeitung_anzeigen_text;

  /// No description provided for @zeitung_ausschneiden.
  ///
  /// In de, this message translates to:
  /// **'Ausschneiden'**
  String get zeitung_ausschneiden;

  /// No description provided for @zeitung_loch.
  ///
  /// In de, this message translates to:
  /// **'Hier hast du eine Anzeige ausgeschnitten.'**
  String get zeitung_loch;

  /// No description provided for @zeitung_mappe.
  ///
  /// In de, this message translates to:
  /// **'Schnipselmappe'**
  String get zeitung_mappe;

  /// No description provided for @zeitung_mappe_stand.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =0{Schnipselmappe, noch leer} =1{Schnipselmappe, 1 Anzeige} other{Schnipselmappe, {n} Anzeigen}}'**
  String zeitung_mappe_stand(int n);

  /// No description provided for @zeitung_mappe_text.
  ///
  /// In de, this message translates to:
  /// **'{n} von {m} Anzeigen aus dem Laternenboten, alle selbst ausgeschnitten.'**
  String zeitung_mappe_text(int n, int m);

  /// No description provided for @zeitung_gestern.
  ///
  /// In de, this message translates to:
  /// **'Auflösung von gestern'**
  String get zeitung_gestern;

  /// No description provided for @zeitung_gestern_dreh.
  ///
  /// In de, this message translates to:
  /// **'Die Auflösung von gestern steht auf dem Kopf. Antippen dreht sie um.'**
  String get zeitung_gestern_dreh;

  /// No description provided for @zeitung_stapel.
  ///
  /// In de, this message translates to:
  /// **'Was noch herumliegt'**
  String get zeitung_stapel;

  /// No description provided for @zeitung_heute.
  ///
  /// In de, this message translates to:
  /// **'Heute'**
  String get zeitung_heute;

  /// No description provided for @zeitung_stapel_stand.
  ///
  /// In de, this message translates to:
  /// **'{n} von 2 Rätseln gelöst'**
  String zeitung_stapel_stand(int n);

  /// No description provided for @zeitung_zur_titelseite.
  ///
  /// In de, this message translates to:
  /// **'Zur Titelseite'**
  String get zeitung_zur_titelseite;

  /// No description provided for @zeitung_serie.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{1 Tag} other{{n} Tage}} in Folge gelesen'**
  String zeitung_serie(int n);

  /// No description provided for @zeitung_teilen.
  ///
  /// In de, this message translates to:
  /// **'Mordakte, Der Laternenbote vom {datum}:'**
  String zeitung_teilen(String datum);

  /// No description provided for @zeitung_unter.
  ///
  /// In de, this message translates to:
  /// **'Jeden Tag frisch: Kreuzworträtsel, Suchbild und alles, was in der Altstadt schiefgegangen ist.'**
  String get zeitung_unter;

  /// No description provided for @zeitung_marke.
  ///
  /// In de, this message translates to:
  /// **'Täglich'**
  String get zeitung_marke;

  /// No description provided for @zeitung_lesen.
  ///
  /// In de, this message translates to:
  /// **'Zeitung lesen'**
  String get zeitung_lesen;

  /// No description provided for @zeitung_gelesen.
  ///
  /// In de, this message translates to:
  /// **'Heute gelesen'**
  String get zeitung_gelesen;

  /// No description provided for @abzeichen_abonnent.
  ///
  /// In de, this message translates to:
  /// **'Stammabo'**
  String get abzeichen_abonnent;

  /// No description provided for @abzeichen_abonnent_text.
  ///
  /// In de, this message translates to:
  /// **'Löse an zehn Tagen beide Rätsel im Laternenboten.'**
  String get abzeichen_abonnent_text;

  /// No description provided for @abzeichen_schnipsel.
  ///
  /// In de, this message translates to:
  /// **'Spitze Schere'**
  String get abzeichen_schnipsel;

  /// No description provided for @abzeichen_schnipsel_text.
  ///
  /// In de, this message translates to:
  /// **'Schneide fünfundzwanzig Kleinanzeigen aus dem Laternenboten aus.'**
  String get abzeichen_schnipsel_text;

  /// No description provided for @zeitung_bote_kanal.
  ///
  /// In de, this message translates to:
  /// **'Die tägliche Zeitung'**
  String get zeitung_bote_kanal;

  /// No description provided for @zeitung_bote_leer.
  ///
  /// In de, this message translates to:
  /// **'Eine frische Ausgabe liegt vor der Tür.'**
  String get zeitung_bote_leer;

  /// No description provided for @zeitung_bote_dazu.
  ///
  /// In de, this message translates to:
  /// **'Kreuzworträtsel und Suchbild liegen bereit.'**
  String get zeitung_bote_dazu;

  /// No description provided for @zeitung_bote_titel.
  ///
  /// In de, this message translates to:
  /// **'Soll die Zeitung anklopfen?'**
  String get zeitung_bote_titel;

  /// No description provided for @zeitung_bote_text.
  ///
  /// In de, this message translates to:
  /// **'Einmal am Tag eine Meldung mit der Schlagzeile, sonst nie.'**
  String get zeitung_bote_text;

  /// No description provided for @zeitung_bote_um.
  ///
  /// In de, this message translates to:
  /// **'{n} Uhr'**
  String zeitung_bote_um(int n);

  /// No description provided for @zeitung_bote_nie.
  ///
  /// In de, this message translates to:
  /// **'Gar nicht'**
  String get zeitung_bote_nie;

  /// No description provided for @zeitung_bote_verboten.
  ///
  /// In de, this message translates to:
  /// **'Meldungen sind für Mordakte abgeschaltet. In den Einstellungen des Geräts lassen sie sich erlauben.'**
  String get zeitung_bote_verboten;

  /// No description provided for @zeitung_bote_widget.
  ///
  /// In de, this message translates to:
  /// **'Auf den Startbildschirm legen'**
  String get zeitung_bote_widget;

  /// No description provided for @zeitung_krimi.
  ///
  /// In de, this message translates to:
  /// **'Der Wochenkrimi'**
  String get zeitung_krimi;

  /// No description provided for @zeitung_krimi_reihe.
  ///
  /// In de, this message translates to:
  /// **'Frau Kiebitz sieht nach'**
  String get zeitung_krimi_reihe;

  /// No description provided for @zeitung_krimi_teil.
  ///
  /// In de, this message translates to:
  /// **'Teil {n} von 7'**
  String zeitung_krimi_teil(int n);

  /// No description provided for @zeitung_krimi_weiter.
  ///
  /// In de, this message translates to:
  /// **'Fortsetzung am {tag}'**
  String zeitung_krimi_weiter(String tag);

  /// No description provided for @zeitung_krimi_ende_heute.
  ///
  /// In de, this message translates to:
  /// **'Heute steht die Auflösung drin.'**
  String get zeitung_krimi_ende_heute;

  /// No description provided for @zeitung_krimi_tipp.
  ///
  /// In de, this message translates to:
  /// **'Mein Tipp'**
  String get zeitung_krimi_tipp;

  /// No description provided for @zeitung_krimi_streichen.
  ///
  /// In de, this message translates to:
  /// **'Durchstreichen'**
  String get zeitung_krimi_streichen;

  /// No description provided for @zeitung_krimi_zurueck.
  ///
  /// In de, this message translates to:
  /// **'Wieder verdächtig'**
  String get zeitung_krimi_zurueck;

  /// No description provided for @zeitung_krimi_hilfe.
  ///
  /// In de, this message translates to:
  /// **'Streich durch, wer es nicht gewesen sein kann. Wer früh richtig tippt, bekommt mehr Sterne.'**
  String get zeitung_krimi_hilfe;

  /// No description provided for @zeitung_krimi_getippt.
  ///
  /// In de, this message translates to:
  /// **'Dein Tipp steht seit {tag}. Bis Sonntag darfst du ihn ändern.'**
  String zeitung_krimi_getippt(String tag);

  /// No description provided for @zeitung_krimi_aufloesen.
  ///
  /// In de, this message translates to:
  /// **'Auflösung lesen'**
  String get zeitung_krimi_aufloesen;

  /// No description provided for @zeitung_krimi_erst.
  ///
  /// In de, this message translates to:
  /// **'Erst tippen, dann nachsehen.'**
  String get zeitung_krimi_erst;

  /// No description provided for @zeitung_krimi_so_war_es.
  ///
  /// In de, this message translates to:
  /// **'So war es'**
  String get zeitung_krimi_so_war_es;

  /// No description provided for @zeitung_krimi_richtig.
  ///
  /// In de, this message translates to:
  /// **'Richtig getippt'**
  String get zeitung_krimi_richtig;

  /// No description provided for @zeitung_krimi_falsch.
  ///
  /// In de, this message translates to:
  /// **'Knapp daneben'**
  String get zeitung_krimi_falsch;

  /// No description provided for @zeitung_krimi_lohn.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{Ein Stern} other{{n} Sterne}} für dein Büro, getippt am {tag}'**
  String zeitung_krimi_lohn(int n, String tag);

  /// No description provided for @zeitung_krimi_neu.
  ///
  /// In de, this message translates to:
  /// **'Am Montag beginnt ein neuer Fall.'**
  String get zeitung_krimi_neu;

  /// No description provided for @zeitung_krimi_entlastet.
  ///
  /// In de, this message translates to:
  /// **'Seit {tag} außer Verdacht'**
  String zeitung_krimi_entlastet(String tag);

  /// No description provided for @zeitung_krimi_wars.
  ///
  /// In de, this message translates to:
  /// **'Hier war es'**
  String get zeitung_krimi_wars;

  /// No description provided for @zeitung_krimi_stand_gestrichen.
  ///
  /// In de, this message translates to:
  /// **'durchgestrichen'**
  String get zeitung_krimi_stand_gestrichen;

  /// No description provided for @zeitung_krimi_stand_tipp.
  ///
  /// In de, this message translates to:
  /// **'dein Tipp'**
  String get zeitung_krimi_stand_tipp;

  /// No description provided for @zeitung_krimi_teilen.
  ///
  /// In de, this message translates to:
  /// **'Mordakte, Wochenkrimi „{titel}“: am {tag} richtig getippt.'**
  String zeitung_krimi_teilen(String titel, String tag);

  /// No description provided for @zeitung_bote_krimi_neu.
  ///
  /// In de, this message translates to:
  /// **'Heute beginnt ein neuer Wochenkrimi.'**
  String get zeitung_bote_krimi_neu;

  /// No description provided for @zeitung_bote_krimi_ende.
  ///
  /// In de, this message translates to:
  /// **'Heute steht drin, wer es war.'**
  String get zeitung_bote_krimi_ende;

  /// No description provided for @abzeichen_kiebitz.
  ///
  /// In de, this message translates to:
  /// **'Kiebitz'**
  String get abzeichen_kiebitz;

  /// No description provided for @abzeichen_kiebitz_text.
  ///
  /// In de, this message translates to:
  /// **'Bei fünf Wochenkrimis richtig getippt.'**
  String get abzeichen_kiebitz_text;

  /// No description provided for @ohr_tag.
  ///
  /// In de, this message translates to:
  /// **'Band des Tages'**
  String get ohr_tag;

  /// No description provided for @ohr_tag_text.
  ///
  /// In de, this message translates to:
  /// **'Für alle dasselbe, montags leicht, sonntags schwer.'**
  String get ohr_tag_text;

  /// No description provided for @ohr_tag_fertig.
  ///
  /// In de, this message translates to:
  /// **'Für heute beschriftet. Morgen liegt ein neues da.'**
  String get ohr_tag_fertig;

  /// No description provided for @ohr_serie.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{Ein Tag am Stück} other{{n} Tage am Stück}}'**
  String ohr_serie(int n);

  /// No description provided for @ohr_lose.
  ///
  /// In de, this message translates to:
  /// **'Lose Bänder'**
  String get ohr_lose;

  /// No description provided for @ohr_lose_text.
  ///
  /// In de, this message translates to:
  /// **'Ein ganzer Karton ohne Reihenfolge. Er wird nie leer.'**
  String get ohr_lose_text;

  /// No description provided for @ohr_leicht.
  ///
  /// In de, this message translates to:
  /// **'Leicht'**
  String get ohr_leicht;

  /// No description provided for @ohr_mittel.
  ///
  /// In de, this message translates to:
  /// **'Mittel'**
  String get ohr_mittel;

  /// No description provided for @ohr_schwer.
  ///
  /// In de, this message translates to:
  /// **'Schwer'**
  String get ohr_schwer;

  /// No description provided for @ohr_lose_stand.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{Ein loses Band beschriftet} other{{n} lose Bänder beschriftet}}'**
  String ohr_lose_stand(int n);

  /// No description provided for @ohr_fund.
  ///
  /// In de, this message translates to:
  /// **'Fund {nr}'**
  String ohr_fund(int nr);

  /// No description provided for @zeitung_schein_band.
  ///
  /// In de, this message translates to:
  /// **'Im Dunkeln lauschen: Wer geht da?'**
  String get zeitung_schein_band;

  /// No description provided for @ermittlung_zurueck_nochmal.
  ///
  /// In de, this message translates to:
  /// **'Noch einmal zurück, dann verlässt du das Kapitel. Dein Stand bleibt.'**
  String get ermittlung_zurueck_nochmal;

  /// No description provided for @zeitung_sammel.
  ///
  /// In de, this message translates to:
  /// **'Der Sammelband'**
  String get zeitung_sammel;

  /// No description provided for @zeitung_sammel_text.
  ///
  /// In de, this message translates to:
  /// **'Was Frau Kiebitz in den letzten Wochen aufgeklärt hat, zum Selberlösen. Du blätterst weiter, wann du willst. Je früher dein Tipp stimmt, desto mehr Sterne gibt es für dein Büro.'**
  String get zeitung_sammel_text;

  /// No description provided for @zeitung_sammel_stand.
  ///
  /// In de, this message translates to:
  /// **'{n} von {m} Fällen gelöst'**
  String zeitung_sammel_stand(int n, int m);

  /// No description provided for @zeitung_sammel_link.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =0{Der Sammelband: alles gelöst} =1{Der Sammelband: ein Fall zum Nachlösen} other{Der Sammelband: {n} Fälle zum Nachlösen}}'**
  String zeitung_sammel_link(int n);

  /// No description provided for @zeitung_sammel_weiter.
  ///
  /// In de, this message translates to:
  /// **'Weiter am {tag}'**
  String zeitung_sammel_weiter(String tag);

  /// No description provided for @zeitung_sammel_ende.
  ///
  /// In de, this message translates to:
  /// **'Alle Spuren sind beisammen.'**
  String get zeitung_sammel_ende;

  /// No description provided for @zeitung_sammel_naechster.
  ///
  /// In de, this message translates to:
  /// **'Nächster Fall'**
  String get zeitung_sammel_naechster;

  /// No description provided for @zeitung_sammel_bis.
  ///
  /// In de, this message translates to:
  /// **'Gelesen bis {tag}'**
  String zeitung_sammel_bis(String tag);

  /// No description provided for @zeitung_sammel_teilen.
  ///
  /// In de, this message translates to:
  /// **'Mordakte, Frau Kiebitz und „{titel}“: am {tag} richtig getippt.'**
  String zeitung_sammel_teilen(String titel, String tag);

  /// No description provided for @zeitung_sammel_neu.
  ///
  /// In de, this message translates to:
  /// **'Aufschlagen'**
  String get zeitung_sammel_neu;

  /// No description provided for @zeitung_roman.
  ///
  /// In de, this message translates to:
  /// **'Der Fortsetzungsroman'**
  String get zeitung_roman;

  /// No description provided for @zeitung_roman_auch.
  ///
  /// In de, this message translates to:
  /// **'Auch zum Mitschreiben:'**
  String get zeitung_roman_auch;

  /// No description provided for @zeitung_roman_teil.
  ///
  /// In de, this message translates to:
  /// **'Teil {n} von {m}'**
  String zeitung_roman_teil(int n, int m);

  /// No description provided for @zeitung_roman_von.
  ///
  /// In de, this message translates to:
  /// **'von {name}'**
  String zeitung_roman_von(String name);

  /// No description provided for @zeitung_roman_briefe.
  ///
  /// In de, this message translates to:
  /// **'Drei Briefe liegen bereit. Du entscheidest, welcher gedruckt wird.'**
  String get zeitung_roman_briefe;

  /// No description provided for @zeitung_roman_post.
  ///
  /// In de, this message translates to:
  /// **'Post für die Autorin'**
  String get zeitung_roman_post;

  /// No description provided for @zeitung_roman_post_text.
  ///
  /// In de, this message translates to:
  /// **'Einer wird abgedruckt. Danach richtet sich, wie es weitergeht.'**
  String get zeitung_roman_post_text;

  /// No description provided for @zeitung_roman_drucken.
  ///
  /// In de, this message translates to:
  /// **'Abdrucken'**
  String get zeitung_roman_drucken;

  /// No description provided for @zeitung_roman_gedruckt.
  ///
  /// In de, this message translates to:
  /// **'Abgedruckt'**
  String get zeitung_roman_gedruckt;

  /// No description provided for @zeitung_roman_wort.
  ///
  /// In de, this message translates to:
  /// **'Dem Setzer ist ein Wort heruntergefallen. Welches war es?'**
  String get zeitung_roman_wort;

  /// No description provided for @zeitung_roman_wort_erst.
  ///
  /// In de, this message translates to:
  /// **'Im Text fehlt noch ein Wort. Setz es ein, dann geht die Post weiter.'**
  String get zeitung_roman_wort_erst;

  /// No description provided for @zeitung_roman_notiz.
  ///
  /// In de, this message translates to:
  /// **'Anmerkung der Autorin'**
  String get zeitung_roman_notiz;

  /// No description provided for @zeitung_roman_redaktion.
  ///
  /// In de, this message translates to:
  /// **'Aus der Redaktion'**
  String get zeitung_roman_redaktion;

  /// No description provided for @zeitung_roman_zurueck.
  ///
  /// In de, this message translates to:
  /// **'Voriger Teil'**
  String get zeitung_roman_zurueck;

  /// No description provided for @zeitung_roman_vor.
  ///
  /// In de, this message translates to:
  /// **'Nächster Teil'**
  String get zeitung_roman_vor;

  /// No description provided for @zeitung_roman_schluesse.
  ///
  /// In de, this message translates to:
  /// **'{n} von {m} Schlüssen gefunden'**
  String zeitung_roman_schluesse(int n, int m);

  /// No description provided for @zeitung_roman_offen.
  ///
  /// In de, this message translates to:
  /// **'Noch nicht gefunden'**
  String get zeitung_roman_offen;

  /// No description provided for @zeitung_roman_neu.
  ///
  /// In de, this message translates to:
  /// **'Noch einmal von vorn'**
  String get zeitung_roman_neu;

  /// No description provided for @zeitung_roman_neu_text.
  ///
  /// In de, this message translates to:
  /// **'Andere Briefe, anderer Schluss. Es kommt darauf an, wen du am häufigsten druckst.'**
  String get zeitung_roman_neu_text;

  /// No description provided for @zeitung_roman_lohn.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, one{{n} Stern für dein Büro} other{{n} Sterne für dein Büro}}'**
  String zeitung_roman_lohn(int n);

  /// No description provided for @zeitung_roman_teilen.
  ///
  /// In de, this message translates to:
  /// **'„{titel}“, der Roman aus dem Laternenboten, hat bei mir diesen Schluss: {schluss}. Und bei dir?'**
  String zeitung_roman_teilen(String titel, String schluss);

  /// No description provided for @alibi_titel.
  ///
  /// In de, this message translates to:
  /// **'Das falsche Alibi'**
  String get alibi_titel;

  /// No description provided for @alibi_unter.
  ///
  /// In de, this message translates to:
  /// **'Alle waren dabei, bis auf eine Person. Drei bis acht Leute, ein Gerät, zehn Minuten.'**
  String get alibi_unter;

  /// No description provided for @alibi_marke.
  ///
  /// In de, this message translates to:
  /// **'Schnelles Spiel für die Runde'**
  String get alibi_marke;

  /// No description provided for @alibi_spielen.
  ///
  /// In de, this message translates to:
  /// **'An den Tisch'**
  String get alibi_spielen;

  /// No description provided for @alibi_plakat_stand.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{1 Mal gespielt} other{{n} Mal gespielt}}'**
  String alibi_plakat_stand(int n);

  /// No description provided for @alibi_wer.
  ///
  /// In de, this message translates to:
  /// **'Wer sitzt am Tisch?'**
  String get alibi_wer;

  /// No description provided for @alibi_was.
  ///
  /// In de, this message translates to:
  /// **'Was wollt ihr spielen?'**
  String get alibi_was;

  /// No description provided for @alibi_verhoer.
  ///
  /// In de, this message translates to:
  /// **'Das Verhör'**
  String get alibi_verhoer;

  /// No description provided for @alibi_verhoer_text.
  ///
  /// In de, this message translates to:
  /// **'Fragen, antworten, schwindeln. Eine Person weiß nicht, wo ihr wart.'**
  String get alibi_verhoer_text;

  /// No description provided for @alibi_geschichten.
  ///
  /// In de, this message translates to:
  /// **'Zwei Geschichten'**
  String get alibi_geschichten;

  /// No description provided for @alibi_geschichten_text.
  ///
  /// In de, this message translates to:
  /// **'Eine Person war woanders. Sie weiß es selbst nicht.'**
  String get alibi_geschichten_text;

  /// No description provided for @alibi_skizze.
  ///
  /// In de, this message translates to:
  /// **'Die Skizze'**
  String get alibi_skizze;

  /// No description provided for @alibi_skizze_text.
  ///
  /// In de, this message translates to:
  /// **'Alle zeichnen an einem Bild. Eine Person rät, was es wird.'**
  String get alibi_skizze_text;

  /// No description provided for @alibi_los.
  ///
  /// In de, this message translates to:
  /// **'Los geht es'**
  String get alibi_los;

  /// No description provided for @alibi_austeilen.
  ///
  /// In de, this message translates to:
  /// **'Karten austeilen'**
  String get alibi_austeilen;

  /// No description provided for @alibi_verhoer_1.
  ///
  /// In de, this message translates to:
  /// **'Alle bekommen heimlich eine Eintrittskarte. Darauf steht, wo ihr wart und was du dort gemacht hast. Eine Karte ist leer.'**
  String get alibi_verhoer_1;

  /// No description provided for @alibi_verhoer_2.
  ///
  /// In de, this message translates to:
  /// **'Dann fragt das Spiel reihum. Antwortet so, dass man euch glaubt, aber nicht zu genau. Die leere Karte hört mit.'**
  String get alibi_verhoer_2;

  /// No description provided for @alibi_verhoer_3.
  ///
  /// In de, this message translates to:
  /// **'Am Schluss stimmt ihr ab. Wer erwischt wird, darf noch raten, wo ihr wart.'**
  String get alibi_verhoer_3;

  /// No description provided for @alibi_geschichten_1.
  ///
  /// In de, this message translates to:
  /// **'Alle bekommen einen Ort. Nur eine Person bekommt einen anderen, und die beiden sind sich sehr ähnlich.'**
  String get alibi_geschichten_1;

  /// No description provided for @alibi_geschichten_2.
  ///
  /// In de, this message translates to:
  /// **'Niemand weiß, wer das ist. Achtet darauf, wessen Antworten nicht zu euren passen.'**
  String get alibi_geschichten_2;

  /// No description provided for @alibi_geschichten_3.
  ///
  /// In de, this message translates to:
  /// **'Vielleicht bist du es selbst. Dann hilft nur noch Schwindeln.'**
  String get alibi_geschichten_3;

  /// No description provided for @alibi_skizze_1.
  ///
  /// In de, this message translates to:
  /// **'Alle sehen heimlich, was gezeichnet wird. Eine Person kennt nur das Thema.'**
  String get alibi_skizze_1;

  /// No description provided for @alibi_skizze_2.
  ///
  /// In de, this message translates to:
  /// **'Ihr zeichnet reihum auf einem Blatt, immer nur einen Strich.'**
  String get alibi_skizze_2;

  /// No description provided for @alibi_skizze_3.
  ///
  /// In de, this message translates to:
  /// **'Deutlich genug, dass man dir glaubt. Undeutlich genug, dass man es nicht errät.'**
  String get alibi_skizze_3;

  /// No description provided for @alibi_nur_fuer.
  ///
  /// In de, this message translates to:
  /// **'Nur für {name}'**
  String alibi_nur_fuer(String name);

  /// No description provided for @alibi_weg.
  ///
  /// In de, this message translates to:
  /// **'Gib das Gerät an {name}. Alle anderen schauen weg.'**
  String alibi_weg(String name);

  /// No description provided for @alibi_finger.
  ///
  /// In de, this message translates to:
  /// **'Leg den Finger auf die Karte. Sie liegt nur offen, solange er dort bleibt.'**
  String get alibi_finger;

  /// No description provided for @alibi_druecken.
  ///
  /// In de, this message translates to:
  /// **'Halte die Karte gedrückt. Sie liegt nur offen, solange du drückst.'**
  String get alibi_druecken;

  /// No description provided for @alibi_karte_zeigen.
  ///
  /// In de, this message translates to:
  /// **'Karte aufdecken'**
  String get alibi_karte_zeigen;

  /// No description provided for @alibi_karte_zu.
  ///
  /// In de, this message translates to:
  /// **'Karte zudecken'**
  String get alibi_karte_zu;

  /// No description provided for @alibi_gemerkt.
  ///
  /// In de, this message translates to:
  /// **'Gemerkt, weiter an {name}'**
  String alibi_gemerkt(String name);

  /// No description provided for @alibi_gemerkt_letzte.
  ///
  /// In de, this message translates to:
  /// **'Gemerkt, es geht los'**
  String get alibi_gemerkt_letzte;

  /// No description provided for @alibi_erst_ansehen.
  ///
  /// In de, this message translates to:
  /// **'Erst die Karte ansehen'**
  String get alibi_erst_ansehen;

  /// No description provided for @alibi_du_warst.
  ///
  /// In de, this message translates to:
  /// **'Du warst {wo}.'**
  String alibi_du_warst(String wo);

  /// No description provided for @alibi_leer_titel.
  ///
  /// In de, this message translates to:
  /// **'Nicht dabei'**
  String get alibi_leer_titel;

  /// No description provided for @alibi_leer.
  ///
  /// In de, this message translates to:
  /// **'Alle anderen waren am selben Ort. Finde heraus, wo, und lass dir nichts anmerken.'**
  String get alibi_leer;

  /// No description provided for @alibi_zwei_fuss.
  ///
  /// In de, this message translates to:
  /// **'Eine Person war woanders. Vielleicht du.'**
  String get alibi_zwei_fuss;

  /// No description provided for @alibi_motiv_text.
  ///
  /// In de, this message translates to:
  /// **'Daran zeichnet ihr alle, immer nur einen Strich.'**
  String get alibi_motiv_text;

  /// No description provided for @alibi_skizze_leer.
  ///
  /// In de, this message translates to:
  /// **'Alle anderen kennen das Motiv. Zeichne mit und schau überzeugt.'**
  String get alibi_skizze_leer;

  /// No description provided for @alibi_frage_an.
  ///
  /// In de, this message translates to:
  /// **'Frage an {name}'**
  String alibi_frage_an(String name);

  /// No description provided for @alibi_mach_an.
  ///
  /// In de, this message translates to:
  /// **'{name} macht es vor'**
  String alibi_mach_an(String name);

  /// No description provided for @alibi_alle.
  ///
  /// In de, this message translates to:
  /// **'Alle zugleich'**
  String get alibi_alle;

  /// No description provided for @alibi_laut.
  ///
  /// In de, this message translates to:
  /// **'Laut vorlesen, dann antworten.'**
  String get alibi_laut;

  /// No description provided for @alibi_alle_text.
  ///
  /// In de, this message translates to:
  /// **'Lest die Karte vor. Auf drei machen es alle gleichzeitig.'**
  String get alibi_alle_text;

  /// No description provided for @alibi_weiter.
  ///
  /// In de, this message translates to:
  /// **'Weiter'**
  String get alibi_weiter;

  /// No description provided for @alibi_andere.
  ///
  /// In de, this message translates to:
  /// **'Andere Karte'**
  String get alibi_andere;

  /// No description provided for @alibi_genug.
  ///
  /// In de, this message translates to:
  /// **'Genug gehört'**
  String get alibi_genug;

  /// No description provided for @alibi_auf_drei.
  ///
  /// In de, this message translates to:
  /// **'Eins, zwei, drei'**
  String get alibi_auf_drei;

  /// No description provided for @alibi_jetzt.
  ///
  /// In de, this message translates to:
  /// **'Jetzt!'**
  String get alibi_jetzt;

  /// No description provided for @alibi_zeichnet.
  ///
  /// In de, this message translates to:
  /// **'{name} zeichnet'**
  String alibi_zeichnet(String name);

  /// No description provided for @alibi_ein_strich.
  ///
  /// In de, this message translates to:
  /// **'Ein einziger Strich. Wenn du absetzt, ist er fertig.'**
  String get alibi_ein_strich;

  /// No description provided for @alibi_strich_nr.
  ///
  /// In de, this message translates to:
  /// **'Strich {n} von {m}'**
  String alibi_strich_nr(int n, int m);

  /// No description provided for @alibi_radieren.
  ///
  /// In de, this message translates to:
  /// **'Noch einmal'**
  String get alibi_radieren;

  /// No description provided for @alibi_strich_weiter.
  ///
  /// In de, this message translates to:
  /// **'Weiter an {name}'**
  String alibi_strich_weiter(String name);

  /// No description provided for @alibi_bild_fertig.
  ///
  /// In de, this message translates to:
  /// **'Das Bild ist fertig'**
  String get alibi_bild_fertig;

  /// No description provided for @alibi_blatt.
  ///
  /// In de, this message translates to:
  /// **'Das gemeinsame Blatt mit {n} Strichen'**
  String alibi_blatt(int n);

  /// No description provided for @alibi_beraten.
  ///
  /// In de, this message translates to:
  /// **'Wer schwindelt?'**
  String get alibi_beraten;

  /// No description provided for @alibi_beraten_text.
  ///
  /// In de, this message translates to:
  /// **'Redet, beschuldigt, streitet alles ab. Sagt nur nicht laut, wo ihr wart.'**
  String get alibi_beraten_text;

  /// No description provided for @alibi_beraten_skizze.
  ///
  /// In de, this message translates to:
  /// **'Wessen Strich passt nicht ins Bild? Sagt nur nicht laut, was es werden sollte.'**
  String get alibi_beraten_skizze;

  /// No description provided for @alibi_zeit_um.
  ///
  /// In de, this message translates to:
  /// **'Die Zeit ist um'**
  String get alibi_zeit_um;

  /// No description provided for @alibi_abstimmen.
  ///
  /// In de, this message translates to:
  /// **'Geheim abstimmen'**
  String get alibi_abstimmen;

  /// No description provided for @alibi_zeigen.
  ///
  /// In de, this message translates to:
  /// **'Auf drei zeigen alle'**
  String get alibi_zeigen;

  /// No description provided for @alibi_zeigen_text.
  ///
  /// In de, this message translates to:
  /// **'Finger bereit? Auf drei zeigt ihr alle auf eine Person.'**
  String get alibi_zeigen_text;

  /// No description provided for @alibi_stimmt_ab.
  ///
  /// In de, this message translates to:
  /// **'{name} stimmt ab'**
  String alibi_stimmt_ab(String name);

  /// No description provided for @alibi_stimme_text.
  ///
  /// In de, this message translates to:
  /// **'Wer hat das falsche Alibi?'**
  String get alibi_stimme_text;

  /// No description provided for @alibi_bin_ich.
  ///
  /// In de, this message translates to:
  /// **'Ich bin {name}'**
  String alibi_bin_ich(String name);

  /// No description provided for @alibi_einwerfen.
  ///
  /// In de, this message translates to:
  /// **'Zettel einwerfen'**
  String get alibi_einwerfen;

  /// No description provided for @alibi_zeigt_auf.
  ///
  /// In de, this message translates to:
  /// **'Auf wen zeigt {name}?'**
  String alibi_zeigt_auf(String name);

  /// No description provided for @alibi_zaehlen.
  ///
  /// In de, this message translates to:
  /// **'Die Zettel werden ausgezählt'**
  String get alibi_zaehlen;

  /// No description provided for @alibi_echt.
  ///
  /// In de, this message translates to:
  /// **'Echt'**
  String get alibi_echt;

  /// No description provided for @alibi_falsch.
  ///
  /// In de, this message translates to:
  /// **'Falsch'**
  String get alibi_falsch;

  /// No description provided for @alibi_erwischt.
  ///
  /// In de, this message translates to:
  /// **'{name} ist enttarnt'**
  String alibi_erwischt(String name);

  /// No description provided for @alibi_entkommen.
  ///
  /// In de, this message translates to:
  /// **'{name} ist entkommen'**
  String alibi_entkommen(String name);

  /// No description provided for @alibi_stimmen.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =0{keine Stimme} =1{1 Stimme} other{{n} Stimmen}}'**
  String alibi_stimmen(int n);

  /// No description provided for @alibi_raet.
  ///
  /// In de, this message translates to:
  /// **'{name} darf noch raten'**
  String alibi_raet(String name);

  /// No description provided for @alibi_raet_ort.
  ///
  /// In de, this message translates to:
  /// **'Wo waren die anderen?'**
  String get alibi_raet_ort;

  /// No description provided for @alibi_raet_motiv.
  ///
  /// In de, this message translates to:
  /// **'Was sollte das Bild werden?'**
  String get alibi_raet_motiv;

  /// No description provided for @alibi_regel.
  ///
  /// In de, this message translates to:
  /// **'Richtig verdächtigt: {a} Punkte. Unentdeckt geblieben: {b}. Enttarnt und trotzdem richtig geraten: {a}.'**
  String alibi_regel(int a, int b);

  /// No description provided for @alibi_ihr_wart.
  ///
  /// In de, this message translates to:
  /// **'Ihr wart {wo}.'**
  String alibi_ihr_wart(String wo);

  /// No description provided for @alibi_ihr_und.
  ///
  /// In de, this message translates to:
  /// **'Ihr wart {wo}. {name} war {anders}.'**
  String alibi_ihr_und(String wo, String name, String anders);

  /// No description provided for @alibi_motiv_war.
  ///
  /// In de, this message translates to:
  /// **'Das Motiv: {motiv}'**
  String alibi_motiv_war(String motiv);

  /// No description provided for @alibi_schild.
  ///
  /// In de, this message translates to:
  /// **'Falsches Alibi'**
  String get alibi_schild;

  /// No description provided for @alibi_ende_text.
  ///
  /// In de, this message translates to:
  /// **'Das Protokoll ist geschlossen. Der Tee ist kalt geworden.'**
  String get alibi_ende_text;

  /// No description provided for @alibi_neuer_tisch.
  ///
  /// In de, this message translates to:
  /// **'Tisch ändern'**
  String get alibi_neuer_tisch;

  /// No description provided for @alibi_buch.
  ///
  /// In de, this message translates to:
  /// **'Skizzenbuch'**
  String get alibi_buch;

  /// No description provided for @alibi_buch_text.
  ///
  /// In de, this message translates to:
  /// **'Eure letzten gemeinsamen Bilder. Sie bleiben auf diesem Gerät.'**
  String get alibi_buch_text;

  /// No description provided for @alibi_buch_falsch.
  ///
  /// In de, this message translates to:
  /// **'{name} hatte keine Ahnung, was das wird.'**
  String alibi_buch_falsch(String name);

  /// No description provided for @alibi_buch_zu.
  ///
  /// In de, this message translates to:
  /// **'Zurück an den Tisch'**
  String get alibi_buch_zu;

  /// No description provided for @alibi_abbruch.
  ///
  /// In de, this message translates to:
  /// **'Spiel beenden?'**
  String get alibi_abbruch;

  /// No description provided for @alibi_abbruch_text.
  ///
  /// In de, this message translates to:
  /// **'Dann geht der Punktestand verloren.'**
  String get alibi_abbruch_text;

  /// No description provided for @alibi_abbruch_ja.
  ///
  /// In de, this message translates to:
  /// **'Beenden'**
  String get alibi_abbruch_ja;

  /// No description provided for @alibi_abbruch_nein.
  ///
  /// In de, this message translates to:
  /// **'Weiterspielen'**
  String get alibi_abbruch_nein;

  /// No description provided for @alibi_teilen.
  ///
  /// In de, this message translates to:
  /// **'Ergebnis teilen'**
  String get alibi_teilen;

  /// No description provided for @alibi_teilen_text.
  ///
  /// In de, this message translates to:
  /// **'Mordakte, Das falsche Alibi: {liste}. Wem glaubt man beim nächsten Mal?'**
  String alibi_teilen_text(String liste);

  /// No description provided for @alibi_unbekannt.
  ///
  /// In de, this message translates to:
  /// **'Unbekannt'**
  String get alibi_unbekannt;

  /// No description provided for @alibi_laut_mach.
  ///
  /// In de, this message translates to:
  /// **'Laut vorlesen, dann vormachen. Ohne ein Wort dazu.'**
  String get alibi_laut_mach;

  /// No description provided for @abzeichen_donner.
  ///
  /// In de, this message translates to:
  /// **'Donner mit der Hand'**
  String get abzeichen_donner;

  /// No description provided for @abzeichen_donner_text.
  ///
  /// In de, this message translates to:
  /// **'Bring in „Auf Sendung“ eine Folge zu Ende.'**
  String get abzeichen_donner_text;

  /// No description provided for @abzeichen_mikrofon.
  ///
  /// In de, this message translates to:
  /// **'Goldenes Mikrofon'**
  String get abzeichen_mikrofon;

  /// No description provided for @abzeichen_mikrofon_text.
  ///
  /// In de, this message translates to:
  /// **'Sende drei Folgen, in denen jeder Einsatz auf den Punkt kommt.'**
  String get abzeichen_mikrofon_text;

  /// No description provided for @abzeichen_sendeschluss.
  ///
  /// In de, this message translates to:
  /// **'Und der Nebel lichtet sich'**
  String get abzeichen_sendeschluss;

  /// No description provided for @abzeichen_sendeschluss_text.
  ///
  /// In de, this message translates to:
  /// **'Sende die ersten zehn Folgen von „Auf Sendung“.'**
  String get abzeichen_sendeschluss_text;

  /// No description provided for @send_leute.
  ///
  /// In de, this message translates to:
  /// **'Wer steht am Tisch?'**
  String get send_leute;

  /// No description provided for @send_leute_zahl.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{Eine Person} other{{n} Leute}}'**
  String send_leute_zahl(int n);

  /// No description provided for @send_leute_allein.
  ///
  /// In de, this message translates to:
  /// **'Du hast den ganzen Tisch für dich.'**
  String get send_leute_allein;

  /// No description provided for @send_leute_text.
  ///
  /// In de, this message translates to:
  /// **'Jeder bekommt eigene Dinge und eine Farbe. Im Manuskript steht, wer dran ist.'**
  String get send_leute_text;

  /// No description provided for @send_geraete.
  ///
  /// In de, this message translates to:
  /// **'Jeder am eigenen Gerät'**
  String get send_geraete;

  /// No description provided for @send_geraete_text.
  ///
  /// In de, this message translates to:
  /// **'Jedes Handy wird ein Stück vom Geräuschtisch. Im selben Zimmer oder jeder bei sich zu Hause.'**
  String get send_geraete_text;

  /// No description provided for @send_blau.
  ///
  /// In de, this message translates to:
  /// **'Blau'**
  String get send_blau;

  /// No description provided for @send_gelb.
  ///
  /// In de, this message translates to:
  /// **'Gelb'**
  String get send_gelb;

  /// No description provided for @send_gruen.
  ///
  /// In de, this message translates to:
  /// **'Grün'**
  String get send_gruen;

  /// No description provided for @send_rosa.
  ///
  /// In de, this message translates to:
  /// **'Rosa'**
  String get send_rosa;

  /// No description provided for @send_plan_titel.
  ///
  /// In de, this message translates to:
  /// **'Wer macht was?'**
  String get send_plan_titel;

  /// No description provided for @send_plan_text.
  ///
  /// In de, this message translates to:
  /// **'So liegt der Tisch heute. Geht jemand mitten in der Sendung, springt das Studio ein.'**
  String get send_plan_text;

  /// No description provided for @send_plan_fern.
  ///
  /// In de, this message translates to:
  /// **'Wir sitzen nicht im selben Zimmer'**
  String get send_plan_fern;

  /// No description provided for @send_plan_fern_text.
  ///
  /// In de, this message translates to:
  /// **'Jedes Gerät spielt die ganze Sendung. Am besten telefoniert ihr nebenbei.'**
  String get send_plan_fern_text;

  /// No description provided for @send_plan_nah_text.
  ///
  /// In de, this message translates to:
  /// **'Nur dieses Gerät macht Ton. Stell es laut und in die Mitte.'**
  String get send_plan_nah_text;

  /// No description provided for @send_plan_ich.
  ///
  /// In de, this message translates to:
  /// **'Ich mache auch Geräusche'**
  String get send_plan_ich;

  /// No description provided for @send_plan_ich_text.
  ///
  /// In de, this message translates to:
  /// **'Sonst ist dieses Gerät nur das Studio, etwa am Fernseher.'**
  String get send_plan_ich_text;

  /// No description provided for @send_plan_deins.
  ///
  /// In de, this message translates to:
  /// **'{name} schaltet gleich das rote Licht ein. Das hier ist dein Teil vom Tisch, probier ihn aus.'**
  String send_plan_deins(String name);

  /// No description provided for @send_plan_zu.
  ///
  /// In de, this message translates to:
  /// **'Du hast diesmal nichts am Tisch. Hör zu und rate mit, wer es war.'**
  String get send_plan_zu;

  /// No description provided for @gemeinsam_warte_studio.
  ///
  /// In de, this message translates to:
  /// **'{name} teilt gerade den Tisch auf.'**
  String gemeinsam_warte_studio(String name);

  /// No description provided for @send_wahl_runde.
  ///
  /// In de, this message translates to:
  /// **'Beratet euch. Wen du antippst, der steht im Schluss.'**
  String get send_wahl_runde;

  /// No description provided for @send_wahl_gast.
  ///
  /// In de, this message translates to:
  /// **'Tipp an, wen du verdächtigst. Die anderen sehen es, und das Studio entscheidet.'**
  String get send_wahl_gast;

  /// No description provided for @send_punktgenau.
  ///
  /// In de, this message translates to:
  /// **'{gut} von {von} auf den Punkt.'**
  String send_punktgenau(int gut, int von);

  /// No description provided for @send_daneben.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{Einmal danebengegriffen.} other{{n}-mal danebengegriffen.}}'**
  String send_daneben(int n);

  /// No description provided for @send_runde_unter.
  ///
  /// In de, this message translates to:
  /// **'Folge {nr}. Alle machen zusammen die Geräusche.'**
  String send_runde_unter(int nr);

  /// No description provided for @send_uebung.
  ///
  /// In de, this message translates to:
  /// **'Fingerübung'**
  String get send_uebung;

  /// No description provided for @send_uebung_text.
  ///
  /// In de, this message translates to:
  /// **'Ferdl liest alte Zettel vor, und am Tisch muss es sofort klingen. Es wird immer schneller, und es kommt immer mehr auf den Tisch. Drei Tassen Kaffee, dann ist Schluss.'**
  String get send_uebung_text;

  /// No description provided for @send_uebung_los.
  ///
  /// In de, this message translates to:
  /// **'Los'**
  String get send_uebung_los;

  /// No description provided for @send_uebung_zu.
  ///
  /// In de, this message translates to:
  /// **'Nach der ersten Folge räumt Poldi dafür den Tisch frei.'**
  String get send_uebung_zu;

  /// No description provided for @send_uebung_rekord.
  ///
  /// In de, this message translates to:
  /// **'Bestes Ergebnis: {n}'**
  String send_uebung_rekord(int n);

  /// No description provided for @send_uebung_punkte.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{Ein Griff} other{{n} Griffe}}'**
  String send_uebung_punkte(int n);

  /// No description provided for @send_uebung_tassen.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =0{Keine Tasse mehr} =1{Noch eine Tasse} other{Noch {n} Tassen}}'**
  String send_uebung_tassen(int n);

  /// No description provided for @send_uebung_neu.
  ///
  /// In de, this message translates to:
  /// **'Poldi räumt um.'**
  String get send_uebung_neu;

  /// No description provided for @send_uebung_nichts.
  ///
  /// In de, this message translates to:
  /// **'Nichts zu hören. Es wäre das hier gewesen: {was}.'**
  String send_uebung_nichts(String was);

  /// No description provided for @send_uebung_statt.
  ///
  /// In de, this message translates to:
  /// **'Das war: {was}. Es wäre das hier gewesen: {recht}.'**
  String send_uebung_statt(String recht, String was);

  /// No description provided for @send_uebung_nochmal.
  ///
  /// In de, this message translates to:
  /// **'Noch einmal'**
  String get send_uebung_nochmal;

  /// No description provided for @send_uebung_bestwert.
  ///
  /// In de, this message translates to:
  /// **'So schnell war dieser Tisch noch nie.'**
  String get send_uebung_bestwert;

  /// No description provided for @send_uebung_bereit.
  ///
  /// In de, this message translates to:
  /// **'Vier Dinge für den Anfang. Hör zu, greif zu.'**
  String get send_uebung_bereit;

  /// No description provided for @send_schreib.
  ///
  /// In de, this message translates to:
  /// **'Dein eigener Fall'**
  String get send_schreib;

  /// No description provided for @send_schreib_vorwort.
  ///
  /// In de, this message translates to:
  /// **'Frau Brandl hat Urlaub, das Blatt in der Maschine ist leer. Such dir aus, was fehlt, wer in der Nähe war und wie jeder klingt. Dann schick den Fall jemandem, der ihn lösen soll. Alle Stimmen und Geräusche sind schon da.'**
  String get send_schreib_vorwort;

  /// No description provided for @send_schreib_karte.
  ///
  /// In de, this message translates to:
  /// **'Denk dir selbst einen Kurzkrimi aus und schick ihn Freunden. Sie machen die Geräusche und müssen herausfinden, wer es war.'**
  String get send_schreib_karte;

  /// No description provided for @send_schreib_los.
  ///
  /// In de, this message translates to:
  /// **'Selbst schreiben'**
  String get send_schreib_los;

  /// No description provided for @send_schreib_was.
  ///
  /// In de, this message translates to:
  /// **'Was fehlt am Morgen?'**
  String get send_schreib_was;

  /// No description provided for @send_schreib_worauf.
  ///
  /// In de, this message translates to:
  /// **'Woran erkennt man den Täter?'**
  String get send_schreib_worauf;

  /// No description provided for @send_schreib_stufe1.
  ///
  /// In de, this message translates to:
  /// **'Am Gang und an dem, was er bei sich hat'**
  String get send_schreib_stufe1;

  /// No description provided for @send_schreib_stufe2.
  ///
  /// In de, this message translates to:
  /// **'Dazu, womit er kommt'**
  String get send_schreib_stufe2;

  /// No description provided for @send_schreib_stufe3.
  ///
  /// In de, this message translates to:
  /// **'Dazu, wie er sich meldet'**
  String get send_schreib_stufe3;

  /// No description provided for @send_schreib_wetter.
  ///
  /// In de, this message translates to:
  /// **'Und das Wetter?'**
  String get send_schreib_wetter;

  /// No description provided for @send_schreib_gang.
  ///
  /// In de, this message translates to:
  /// **'Geht so'**
  String get send_schreib_gang;

  /// No description provided for @send_schreib_mit.
  ///
  /// In de, this message translates to:
  /// **'Hat bei sich'**
  String get send_schreib_mit;

  /// No description provided for @send_schreib_fort.
  ///
  /// In de, this message translates to:
  /// **'Kommt mit'**
  String get send_schreib_fort;

  /// No description provided for @send_schreib_rein.
  ///
  /// In de, this message translates to:
  /// **'Meldet sich'**
  String get send_schreib_rein;

  /// No description provided for @send_schreib_anders.
  ///
  /// In de, this message translates to:
  /// **'anders als der Täter'**
  String get send_schreib_anders;

  /// No description provided for @send_schreib_sagt.
  ///
  /// In de, this message translates to:
  /// **'„{satz}“'**
  String send_schreib_sagt(String satz);

  /// No description provided for @send_schreib_vorige.
  ///
  /// In de, this message translates to:
  /// **'Zurückblättern'**
  String get send_schreib_vorige;

  /// No description provided for @send_schreib_naechste.
  ///
  /// In de, this message translates to:
  /// **'Weiterblättern'**
  String get send_schreib_naechste;

  /// No description provided for @send_schreib_war.
  ///
  /// In de, this message translates to:
  /// **'Hat es getan'**
  String get send_schreib_war;

  /// No description provided for @send_schreib_war_nicht.
  ///
  /// In de, this message translates to:
  /// **'War es nicht'**
  String get send_schreib_war_nicht;

  /// No description provided for @send_schreib_leicht.
  ///
  /// In de, this message translates to:
  /// **'Geht auf. Wer zuhört, hat es bald.'**
  String get send_schreib_leicht;

  /// No description provided for @send_schreib_mittel.
  ///
  /// In de, this message translates to:
  /// **'Geht auf. Da muss man gut hinhören.'**
  String get send_schreib_mittel;

  /// No description provided for @send_schreib_schwer.
  ///
  /// In de, this message translates to:
  /// **'Geht auf, und es ist gemein: Jeder weicht nur in einer Sache ab.'**
  String get send_schreib_schwer;

  /// No description provided for @send_schreib_gleich.
  ///
  /// In de, this message translates to:
  /// **'{wer} klingt genau wie {taeter}. Ändere etwas an einem von beiden.'**
  String send_schreib_gleich(String wer, String taeter);

  /// No description provided for @send_schreib_stimme.
  ///
  /// In de, this message translates to:
  /// **'Alle drei werden von derselben Person gesprochen, und im Studio steht sie nur einmal. Tausch jemanden aus.'**
  String get send_schreib_stimme;

  /// No description provided for @send_schreib_schicken.
  ///
  /// In de, this message translates to:
  /// **'Verschicken'**
  String get send_schreib_schicken;

  /// No description provided for @send_schreib_gruss.
  ///
  /// In de, this message translates to:
  /// **'Mordakte, ein Kurzkrimi von mir: „{titel}“. Mach die Geräusche und finde heraus, wer es war.'**
  String send_schreib_gruss(String titel);

  /// No description provided for @send_schreib_probe.
  ///
  /// In de, this message translates to:
  /// **'Selbst senden'**
  String get send_schreib_probe;

  /// No description provided for @send_schreib_runde.
  ///
  /// In de, this message translates to:
  /// **'Zusammen spielen'**
  String get send_schreib_runde;

  /// No description provided for @send_schreib_wuerfeln.
  ///
  /// In de, this message translates to:
  /// **'Anderer Fall'**
  String get send_schreib_wuerfeln;

  /// No description provided for @send_schreib_code.
  ///
  /// In de, this message translates to:
  /// **'Am PC geht es auch mit dem Code:'**
  String get send_schreib_code;

  /// No description provided for @send_schreib_weiter.
  ///
  /// In de, this message translates to:
  /// **'Weiterschreiben'**
  String get send_schreib_weiter;

  /// No description provided for @send_fall_oeffnen.
  ///
  /// In de, this message translates to:
  /// **'Code eingeben'**
  String get send_fall_oeffnen;

  /// No description provided for @send_fall_frage.
  ///
  /// In de, this message translates to:
  /// **'Hat dir jemand einen Fall geschrieben? Tippe hier den Code ein oder füge den ganzen Link ein.'**
  String get send_fall_frage;

  /// No description provided for @send_fall_feld.
  ///
  /// In de, this message translates to:
  /// **'Code oder Link'**
  String get send_fall_feld;

  /// No description provided for @send_fall_los.
  ///
  /// In de, this message translates to:
  /// **'Auf Sendung'**
  String get send_fall_los;

  /// No description provided for @send_fall_falsch.
  ///
  /// In de, this message translates to:
  /// **'Zu diesem Code gibt es keinen Fall. Fehlt ein Zeichen?'**
  String get send_fall_falsch;

  /// No description provided for @send_fall_von.
  ///
  /// In de, this message translates to:
  /// **'Ein Fall von {name}'**
  String send_fall_von(String name);

  /// No description provided for @send_fall_selbst.
  ///
  /// In de, this message translates to:
  /// **'Zurückschreiben'**
  String get send_fall_selbst;

  /// No description provided for @send_kurz.
  ///
  /// In de, this message translates to:
  /// **'Nebel in drei Minuten'**
  String get send_kurz;

  /// No description provided for @send_kurz_text.
  ///
  /// In de, this message translates to:
  /// **'Jeden Tag ein frischer Fall, für alle derselbe. Nachts kommt jemand und nimmt etwas mit, und du machst, wie es klingt. Danach kommen drei Verdächtige herein. Nur bei einem klingt alles genauso.'**
  String get send_kurz_text;

  /// No description provided for @send_kurz_zu.
  ///
  /// In de, this message translates to:
  /// **'Nach der ersten Folge darf der Kommissar täglich ins Programm.'**
  String get send_kurz_zu;

  /// No description provided for @send_kurz_heute.
  ///
  /// In de, this message translates to:
  /// **'Der Fall von heute'**
  String get send_kurz_heute;

  /// No description provided for @send_kurz_noch.
  ///
  /// In de, this message translates to:
  /// **'Noch ein Fall'**
  String get send_kurz_noch;

  /// No description provided for @send_kurz_stand.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{Ein Kurzkrimi gelöst} other{{n} Kurzkrimis gelöst}}'**
  String send_kurz_stand(int n);

  /// No description provided for @send_kurz_runde.
  ///
  /// In de, this message translates to:
  /// **'Nebel in drei Minuten. Der Fall von heute, alle machen zusammen die Geräusche.'**
  String get send_kurz_runde;

  /// No description provided for @abzeichen_stammhoerer.
  ///
  /// In de, this message translates to:
  /// **'Stammhörer'**
  String get abzeichen_stammhoerer;

  /// No description provided for @abzeichen_stammhoerer_text.
  ///
  /// In de, this message translates to:
  /// **'Löse zwanzig Kurzkrimis mit Kommissar Nebel.'**
  String get abzeichen_stammhoerer_text;

  /// No description provided for @abzeichen_finger.
  ///
  /// In de, this message translates to:
  /// **'Flinke Finger'**
  String get abzeichen_finger;

  /// No description provided for @abzeichen_finger_text.
  ///
  /// In de, this message translates to:
  /// **'Schaffe fünfzig Griffe in einer Fingerübung.'**
  String get abzeichen_finger_text;

  /// No description provided for @send_titel.
  ///
  /// In de, this message translates to:
  /// **'Auf Sendung'**
  String get send_titel;

  /// No description provided for @send_unter.
  ///
  /// In de, this message translates to:
  /// **'Funkhaus Wien, 1958. Du machst die Geräusche.'**
  String get send_unter;

  /// No description provided for @send_marke.
  ///
  /// In de, this message translates to:
  /// **'Zwanzig Live-Hörspiele'**
  String get send_marke;

  /// No description provided for @send_vorwort.
  ///
  /// In de, this message translates to:
  /// **'Kokosnüsse sind ein Pferd, ein Blech ist Donner. Was im Manuskript rot steht, machst du. Klingt es anders, spielen die Schauspieler weiter, als hätte es so sein sollen. Und jede Woche fehlt dieselbe Seite: die, auf der steht, wer es war. Du kommst trotzdem darauf, denn jedes Geräusch war von dir.'**
  String get send_vorwort;

  /// No description provided for @send_beginnen.
  ///
  /// In de, this message translates to:
  /// **'Ins Studio'**
  String get send_beginnen;

  /// No description provided for @send_folge.
  ///
  /// In de, this message translates to:
  /// **'Folge {nr}'**
  String send_folge(int nr);

  /// No description provided for @send_geduld.
  ///
  /// In de, this message translates to:
  /// **'Geduldige Regie'**
  String get send_geduld;

  /// No description provided for @send_geduld_text.
  ///
  /// In de, this message translates to:
  /// **'Das Stück wartet auf jeden Einsatz, so lange du brauchst.'**
  String get send_geduld_text;

  /// No description provided for @send_zu.
  ///
  /// In de, this message translates to:
  /// **'Erst muss Folge {nr} gelaufen sein.'**
  String send_zu(int nr);

  /// No description provided for @send_stand.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =0{Noch nichts gesendet} =1{Eine Folge gesendet} other{{n} Folgen gesendet}}'**
  String send_stand(int n);

  /// No description provided for @send_probe.
  ///
  /// In de, this message translates to:
  /// **'Probier alles aus. Noch hört niemand zu.'**
  String get send_probe;

  /// No description provided for @send_licht.
  ///
  /// In de, this message translates to:
  /// **'Rotes Licht an'**
  String get send_licht;

  /// No description provided for @send_gerede.
  ///
  /// In de, this message translates to:
  /// **'Gleich auf Sendung'**
  String get send_gerede;

  /// No description provided for @send_weiter.
  ///
  /// In de, this message translates to:
  /// **'Weiter'**
  String get send_weiter;

  /// No description provided for @send_auf_sendung.
  ///
  /// In de, this message translates to:
  /// **'Auf Sendung'**
  String get send_auf_sendung;

  /// No description provided for @send_aus_sendung.
  ///
  /// In de, this message translates to:
  /// **'Aus'**
  String get send_aus_sendung;

  /// No description provided for @send_manuskript.
  ///
  /// In de, this message translates to:
  /// **'Manuskript'**
  String get send_manuskript;

  /// No description provided for @send_jetzt.
  ///
  /// In de, this message translates to:
  /// **'Jetzt!'**
  String get send_jetzt;

  /// No description provided for @send_gleich.
  ///
  /// In de, this message translates to:
  /// **'Gleich'**
  String get send_gleich;

  /// No description provided for @send_still.
  ///
  /// In de, this message translates to:
  /// **'Nichts anfassen'**
  String get send_still;

  /// No description provided for @send_halten.
  ///
  /// In de, this message translates to:
  /// **'Drücken und halten'**
  String get send_halten;

  /// No description provided for @send_lauf.
  ///
  /// In de, this message translates to:
  /// **'Antippen hält es in Gang, Festhalten macht es still.'**
  String get send_lauf;

  /// No description provided for @send_festhalten.
  ///
  /// In de, this message translates to:
  /// **'Festhalten, bis es still ist'**
  String get send_festhalten;

  /// No description provided for @send_frei.
  ///
  /// In de, this message translates to:
  /// **'Irgendetwas. Du entscheidest.'**
  String get send_frei;

  /// No description provided for @send_selbst.
  ///
  /// In de, this message translates to:
  /// **'Das macht Poldi.'**
  String get send_selbst;

  /// No description provided for @send_tasten.
  ///
  /// In de, this message translates to:
  /// **'Die Tasten 1 bis 9 spielen den Tisch von links nach rechts.'**
  String get send_tasten;

  /// No description provided for @send_klingt.
  ///
  /// In de, this message translates to:
  /// **'klingt wie: {was}'**
  String send_klingt(String was);

  /// No description provided for @send_gehoert.
  ///
  /// In de, this message translates to:
  /// **'Was zu hören war'**
  String get send_gehoert;

  /// No description provided for @send_gehoert_text.
  ///
  /// In de, this message translates to:
  /// **'Tippe auf eine Zeile, um sie noch einmal zu hören.'**
  String get send_gehoert_text;

  /// No description provided for @send_mal.
  ///
  /// In de, this message translates to:
  /// **'{n}-mal'**
  String send_mal(int n);

  /// No description provided for @send_nichts.
  ///
  /// In de, this message translates to:
  /// **'nichts'**
  String get send_nichts;

  /// No description provided for @send_statt.
  ///
  /// In de, this message translates to:
  /// **'Zuerst war etwas anderes zu hören: {was}.'**
  String send_statt(String was);

  /// No description provided for @send_mitschnitt.
  ///
  /// In de, this message translates to:
  /// **'Mitschnitt anhören'**
  String get send_mitschnitt;

  /// No description provided for @send_mitschnitt_text.
  ///
  /// In de, this message translates to:
  /// **'Ferdl hat heimlich mitgeschnitten. Alles, auch das.'**
  String get send_mitschnitt_text;

  /// No description provided for @send_mitschnitt_halt.
  ///
  /// In de, this message translates to:
  /// **'Anhalten'**
  String get send_mitschnitt_halt;

  /// No description provided for @send_naechste.
  ///
  /// In de, this message translates to:
  /// **'Nächste Folge'**
  String get send_naechste;

  /// No description provided for @send_nochmal.
  ///
  /// In de, this message translates to:
  /// **'Noch einmal senden'**
  String get send_nochmal;

  /// No description provided for @send_alle.
  ///
  /// In de, this message translates to:
  /// **'Alle Folgen'**
  String get send_alle;

  /// No description provided for @send_post.
  ///
  /// In de, this message translates to:
  /// **'Hörerpost'**
  String get send_post;

  /// No description provided for @send_quote.
  ///
  /// In de, this message translates to:
  /// **'{p} % der Einsätze saßen'**
  String send_quote(int p);

  /// No description provided for @send_lacher.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =0{Niemand hat dazwischengelacht} =1{Leni hat einmal dazwischengelacht} other{Leni hat {n}-mal dazwischengelacht}}'**
  String send_lacher(int n);

  /// No description provided for @send_pause.
  ///
  /// In de, this message translates to:
  /// **'Pause'**
  String get send_pause;

  /// No description provided for @send_pause_text.
  ///
  /// In de, this message translates to:
  /// **'Die Schauspieler halten den Atem an.'**
  String get send_pause_text;

  /// No description provided for @send_fortsetzen.
  ///
  /// In de, this message translates to:
  /// **'Weiter senden'**
  String get send_fortsetzen;

  /// No description provided for @send_gold.
  ///
  /// In de, this message translates to:
  /// **'Jeder Einsatz auf den Punkt: ein goldenes Mikrofon.'**
  String get send_gold;

  /// No description provided for @send_richtig.
  ///
  /// In de, this message translates to:
  /// **'Du hast es gewusst.'**
  String get send_richtig;

  /// No description provided for @send_falsch.
  ///
  /// In de, this message translates to:
  /// **'Es war jemand anderer. Beim nächsten Mal hörst du genauer hin.'**
  String get send_falsch;

  /// No description provided for @send_kein_ton.
  ///
  /// In de, this message translates to:
  /// **'Der Ton ist aus. Du kannst trotzdem senden: Alles, was gesagt wird, steht hier.'**
  String get send_kein_ton;

  /// No description provided for @alibi_karte_frage.
  ///
  /// In de, this message translates to:
  /// **'Eine Person hatte keine Ahnung, was es wird. Wer?'**
  String get alibi_karte_frage;

  /// No description provided for @alibi_karte_teilen.
  ///
  /// In de, this message translates to:
  /// **'Skizze verschicken'**
  String get alibi_karte_teilen;

  /// No description provided for @alibi_jeder.
  ///
  /// In de, this message translates to:
  /// **'Jeder am eigenen Handy'**
  String get alibi_jeder;

  /// No description provided for @alibi_jeder_text.
  ///
  /// In de, this message translates to:
  /// **'Bis zu acht Leute. Jeder bekommt seine geheime Karte aufs eigene Gerät, gezeichnet wird auf einem gemeinsamen Blatt. Sitzt ihr nicht im selben Zimmer, ruft euch dazu an.'**
  String get alibi_jeder_text;

  /// No description provided for @alibi_noch.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{Noch eine Person, dann geht es los.} other{Noch {n} Leute, dann geht es los.}}'**
  String alibi_noch(int n);

  /// No description provided for @alibi_stellt_auf.
  ///
  /// In de, this message translates to:
  /// **'{name} sucht gerade die Runden aus.'**
  String alibi_stellt_auf(String name);

  /// No description provided for @alibi_du_dran.
  ///
  /// In de, this message translates to:
  /// **'Du bist dran'**
  String get alibi_du_dran;

  /// No description provided for @alibi_du_mach.
  ///
  /// In de, this message translates to:
  /// **'Mach es vor'**
  String get alibi_du_mach;

  /// No description provided for @alibi_du_antworte.
  ///
  /// In de, this message translates to:
  /// **'Antworte laut, aber nicht zu genau.'**
  String get alibi_du_antworte;

  /// No description provided for @alibi_du_vormachen.
  ///
  /// In de, this message translates to:
  /// **'Alle schauen zu. Ohne ein Wort dazu.'**
  String get alibi_du_vormachen;

  /// No description provided for @alibi_hoer_zu.
  ///
  /// In de, this message translates to:
  /// **'Hör gut hin. Passt das zu deiner Karte?'**
  String get alibi_hoer_zu;

  /// No description provided for @alibi_schau_zu.
  ///
  /// In de, this message translates to:
  /// **'Schau gut hin. Weiß da jemand, was es wird?'**
  String get alibi_schau_zu;

  /// No description provided for @alibi_geantwortet.
  ///
  /// In de, this message translates to:
  /// **'Geantwortet'**
  String get alibi_geantwortet;

  /// No description provided for @alibi_vorgemacht.
  ///
  /// In de, this message translates to:
  /// **'Vorgemacht'**
  String get alibi_vorgemacht;

  /// No description provided for @alibi_meine_karte.
  ///
  /// In de, this message translates to:
  /// **'Meine Karte'**
  String get alibi_meine_karte;

  /// No description provided for @alibi_karte_weg.
  ///
  /// In de, this message translates to:
  /// **'Karte einstecken'**
  String get alibi_karte_weg;

  /// No description provided for @alibi_deine_karte.
  ///
  /// In de, this message translates to:
  /// **'Deine Karte'**
  String get alibi_deine_karte;

  /// No description provided for @alibi_deine_karte_text.
  ///
  /// In de, this message translates to:
  /// **'Halte das Gerät so, dass niemand mitliest.'**
  String get alibi_deine_karte_text;

  /// No description provided for @alibi_du_gemerkt.
  ///
  /// In de, this message translates to:
  /// **'Gemerkt'**
  String get alibi_du_gemerkt;

  /// No description provided for @alibi_du_zeichnest.
  ///
  /// In de, this message translates to:
  /// **'Du zeichnest'**
  String get alibi_du_zeichnest;

  /// No description provided for @alibi_strich_ab.
  ///
  /// In de, this message translates to:
  /// **'Strich abgeben'**
  String get alibi_strich_ab;

  /// No description provided for @alibi_gleich_du.
  ///
  /// In de, this message translates to:
  /// **'Danach bist du dran.'**
  String get alibi_gleich_du;

  /// No description provided for @alibi_urne.
  ///
  /// In de, this message translates to:
  /// **'Dein Zettel ist in der Urne'**
  String get alibi_urne;

  /// No description provided for @alibi_ruht.
  ///
  /// In de, this message translates to:
  /// **'Zu wenige am Tisch'**
  String get alibi_ruht;

  /// No description provided for @alibi_ruht_text.
  ///
  /// In de, this message translates to:
  /// **'Ab drei Leuten geht es weiter, genau dort, wo ihr wart.'**
  String get alibi_ruht_text;

  /// No description provided for @alibi_neu_gemischt.
  ///
  /// In de, this message translates to:
  /// **'{name} ist gegangen und hat das falsche Alibi mitgenommen. Es gibt neue Karten.'**
  String alibi_neu_gemischt(String name);

  /// No description provided for @alibi_zuschauen.
  ///
  /// In de, this message translates to:
  /// **'Du bist ab der nächsten Runde dabei. Bis dahin darfst du zuhören.'**
  String get alibi_zuschauen;

  /// No description provided for @alibi_du_raetst.
  ///
  /// In de, this message translates to:
  /// **'Du darfst noch raten'**
  String get alibi_du_raetst;

  /// No description provided for @alibi_raet_noch.
  ///
  /// In de, this message translates to:
  /// **'{name} überlegt noch.'**
  String alibi_raet_noch(String name);

  /// No description provided for @alibi_fassung.
  ///
  /// In de, this message translates to:
  /// **'Auf deinem Gerät ist eine andere Fassung des Spiels. Bringt alle Geräte auf den neuesten Stand, dann passen die Karten zusammen.'**
  String get alibi_fassung;

  /// No description provided for @alibi_andere_runden.
  ///
  /// In de, this message translates to:
  /// **'Andere Runden'**
  String get alibi_andere_runden;

  /// No description provided for @alibi_ruf_aha.
  ///
  /// In de, this message translates to:
  /// **'Aha!'**
  String get alibi_ruf_aha;

  /// No description provided for @alibi_ruf_nie.
  ///
  /// In de, this message translates to:
  /// **'Das glaube ich dir nicht.'**
  String get alibi_ruf_nie;

  /// No description provided for @alibi_ruf_gut.
  ///
  /// In de, this message translates to:
  /// **'Gute Antwort.'**
  String get alibi_ruf_gut;

  /// No description provided for @alibi_ruf_ich.
  ///
  /// In de, this message translates to:
  /// **'Ich war das nicht!'**
  String get alibi_ruf_ich;

  /// No description provided for @alibi_ruf_was.
  ///
  /// In de, this message translates to:
  /// **'Warte, was?'**
  String get alibi_ruf_was;

  /// No description provided for @alibi_ruf_verdacht.
  ///
  /// In de, this message translates to:
  /// **'Sehr verdächtig.'**
  String get alibi_ruf_verdacht;

  /// No description provided for @alibi_ruf_genau.
  ///
  /// In de, this message translates to:
  /// **'Genau so war es.'**
  String get alibi_ruf_genau;

  /// No description provided for @alibi_ruf_schnell.
  ///
  /// In de, this message translates to:
  /// **'Beeil dich!'**
  String get alibi_ruf_schnell;

  /// No description provided for @alibi_ruft.
  ///
  /// In de, this message translates to:
  /// **'{name}: {text}'**
  String alibi_ruft(String name, String text);

  /// No description provided for @gemeinsam_zu_viele.
  ///
  /// In de, this message translates to:
  /// **'In ein Kapitel passen höchstens vier Leute. Zu mehreren spielt ihr am besten „Das falsche Alibi“.'**
  String get gemeinsam_zu_viele;

  /// No description provided for @alibi_unter_jeder.
  ///
  /// In de, this message translates to:
  /// **'Drei bis acht Leute, jeder am eigenen Handy.'**
  String get alibi_unter_jeder;

  /// Auflösung: Überschrift über den neun Entscheidungen des Abends
  ///
  /// In de, this message translates to:
  /// **'{solo, select, ja{Deine Spuren} other{Eure Spuren}}'**
  String spurenweg_titel(String solo);

  /// Auflösung: wie viele Entscheidungen zur besten Spur führten
  ///
  /// In de, this message translates to:
  /// **'{heiss} von {alle} waren heiß.'**
  String spurenweg_zahl(String heiss, String alle);

  /// Auflösung: ab wann das beste Ende wartet
  ///
  /// In de, this message translates to:
  /// **'{solo, select, ja{Ab {n} heißen Spuren kannst du alles beweisen.} other{Ab {n} heißen Spuren könnt ihr alles beweisen.}}'**
  String spurenweg_meister(String solo, String n);

  /// Auflösung: Die gewählte Möglichkeit war die beste
  ///
  /// In de, this message translates to:
  /// **'Heiße Spur: {option}'**
  String spurenweg_heiss(String option);

  /// Auflösung: Die Möglichkeit, die besser gewesen wäre; option ist etwa „Enzo befragen“
  ///
  /// In de, this message translates to:
  /// **'Heißer war: {option}.'**
  String spurenweg_besser(String option);

  /// Unter den Punkten am Ende eines Abends
  ///
  /// In de, this message translates to:
  /// **'{solo, select, ja{So oft bist du der heißen Spur gefolgt.} other{So oft seid ihr der heißen Spur gefolgt.}}'**
  String aufloesung_punkte_hinweis(String solo);

  /// No description provided for @zeuge_titel.
  ///
  /// In de, this message translates to:
  /// **'Der Augenzeuge'**
  String get zeuge_titel;

  /// No description provided for @zeuge_echt.
  ///
  /// In de, this message translates to:
  /// **'So war es'**
  String get zeuge_echt;

  /// No description provided for @zeuge_deins.
  ///
  /// In de, this message translates to:
  /// **'Dein Bild'**
  String get zeuge_deins;

  /// No description provided for @zeuge_gesucht.
  ///
  /// In de, this message translates to:
  /// **'Gesucht'**
  String get zeuge_gesucht;

  /// No description provided for @zeuge_stimmt.
  ///
  /// In de, this message translates to:
  /// **'stimmt'**
  String get zeuge_stimmt;

  /// No description provided for @zeuge_falsch.
  ///
  /// In de, this message translates to:
  /// **'stimmt nicht'**
  String get zeuge_falsch;

  /// No description provided for @zeuge_unter.
  ///
  /// In de, this message translates to:
  /// **'Ein Zug fährt vorbei. Hinter den hellen Fenstern sitzt jemand, und gleich danach wirst du gefragt.'**
  String get zeuge_unter;

  /// No description provided for @zeuge_allein.
  ///
  /// In de, this message translates to:
  /// **'Allein am Bahnübergang'**
  String get zeuge_allein;

  /// No description provided for @zeuge_zusammen.
  ///
  /// In de, this message translates to:
  /// **'Zusammen'**
  String get zeuge_zusammen;

  /// No description provided for @zeuge_tag.
  ///
  /// In de, this message translates to:
  /// **'Der Zug des Tages'**
  String get zeuge_tag;

  /// No description provided for @zeuge_tag_text.
  ///
  /// In de, this message translates to:
  /// **'Für alle derselbe. Dein erstes Ergebnis gilt.'**
  String get zeuge_tag_text;

  /// No description provided for @zeuge_tag_punkte.
  ///
  /// In de, this message translates to:
  /// **'Heute {n} von {m} Punkten'**
  String zeuge_tag_punkte(int n, int m);

  /// No description provided for @zeuge_bummel.
  ///
  /// In de, this message translates to:
  /// **'Der Bummelzug'**
  String get zeuge_bummel;

  /// No description provided for @zeuge_bummel_text.
  ///
  /// In de, this message translates to:
  /// **'Hält an jedem Fenster kurz an.'**
  String get zeuge_bummel_text;

  /// No description provided for @zeuge_eil.
  ///
  /// In de, this message translates to:
  /// **'Der Eilzug'**
  String get zeuge_eil;

  /// No description provided for @zeuge_eil_text.
  ///
  /// In de, this message translates to:
  /// **'Wird vor den Fenstern nur langsamer. Bis zu drei sind hell.'**
  String get zeuge_eil_text;

  /// No description provided for @zeuge_nacht.
  ///
  /// In de, this message translates to:
  /// **'Der Nachtexpress'**
  String get zeuge_nacht;

  /// No description provided for @zeuge_nacht_text.
  ///
  /// In de, this message translates to:
  /// **'Fährt durch. Bis zu vier Fenster sind hell.'**
  String get zeuge_nacht_text;

  /// No description provided for @zeuge_beste.
  ///
  /// In de, this message translates to:
  /// **'Bestes Ergebnis: {n} von {m}'**
  String zeuge_beste(int n, int m);

  /// No description provided for @zeuge_tisch.
  ///
  /// In de, this message translates to:
  /// **'Alle an einem Gerät'**
  String get zeuge_tisch;

  /// No description provided for @zeuge_tisch_text.
  ///
  /// In de, this message translates to:
  /// **'Eine Person sieht den Zug und beschreibt, die anderen bauen. Jedes Mal nach einer neuen Regel.'**
  String get zeuge_tisch_text;

  /// No description provided for @zeuge_jeder_text.
  ///
  /// In de, this message translates to:
  /// **'Zwei bis acht Leute. Alle bauen zugleich, danach hängen die Bilder nebeneinander.'**
  String get zeuge_jeder_text;

  /// No description provided for @zeuge_fahrt_nr.
  ///
  /// In de, this message translates to:
  /// **'Vorbeifahrt {n} von {m}'**
  String zeuge_fahrt_nr(int n, int m);

  /// No description provided for @zeuge_warte.
  ///
  /// In de, this message translates to:
  /// **'Die Schranke ist zu'**
  String get zeuge_warte;

  /// No description provided for @zeuge_warte_text.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{Gleich kommt der Zug. Ein Fenster ist hell. Merk dir das Gesicht.} other{Gleich kommt der Zug. Merk dir die Leute in allen {n} hellen Fenstern.}}'**
  String zeuge_warte_text(int n);

  /// No description provided for @zeuge_los.
  ///
  /// In de, this message translates to:
  /// **'Zug ab'**
  String get zeuge_los;

  /// No description provided for @zeuge_schau.
  ///
  /// In de, this message translates to:
  /// **'Schau genau hin'**
  String get zeuge_schau;

  /// No description provided for @zeuge_kommt.
  ///
  /// In de, this message translates to:
  /// **'Der Zug fährt vorbei'**
  String get zeuge_kommt;

  /// No description provided for @zeuge_bau.
  ///
  /// In de, this message translates to:
  /// **'Wen hast du gesehen?'**
  String get zeuge_bau;

  /// No description provided for @zeuge_bau_text.
  ///
  /// In de, this message translates to:
  /// **'Bau das Gesicht aus dem Fenster nach.'**
  String get zeuge_bau_text;

  /// No description provided for @zeuge_bau_fenster.
  ///
  /// In de, this message translates to:
  /// **'{i, select, 0{Bau die Person aus dem ersten Fenster nach.} 1{Bau die Person aus dem zweiten Fenster nach.} 2{Bau die Person aus dem dritten Fenster nach.} other{Bau die Person aus dem vierten Fenster nach.}}'**
  String zeuge_bau_fenster(String i);

  /// No description provided for @zeuge_so.
  ///
  /// In de, this message translates to:
  /// **'So sah die Person aus'**
  String get zeuge_so;

  /// No description provided for @zeuge_erkennen.
  ///
  /// In de, this message translates to:
  /// **'Wer saß im Zug?'**
  String get zeuge_erkennen;

  /// No description provided for @zeuge_erkennen_text.
  ///
  /// In de, this message translates to:
  /// **'Tipp auf die richtige Person. Die anderen sehen ihr nur ähnlich.'**
  String get zeuge_erkennen_text;

  /// No description provided for @zeuge_fremd.
  ///
  /// In de, this message translates to:
  /// **'Wer saß nicht im Zug?'**
  String get zeuge_fremd;

  /// No description provided for @zeuge_fremd_text.
  ///
  /// In de, this message translates to:
  /// **'Alle bis auf eine Person sind eben vorbeigefahren.'**
  String get zeuge_fremd_text;

  /// No description provided for @zeuge_noch_einer.
  ///
  /// In de, this message translates to:
  /// **'Nein. Einen Versuch hast du noch.'**
  String get zeuge_noch_einer;

  /// No description provided for @zeuge_treffer.
  ///
  /// In de, this message translates to:
  /// **'{n} von {m} Teilen stimmen'**
  String zeuge_treffer(int n, int m);

  /// No description provided for @zeuge_erkannt.
  ///
  /// In de, this message translates to:
  /// **'Richtig erkannt'**
  String get zeuge_erkannt;

  /// No description provided for @zeuge_verwechselt.
  ///
  /// In de, this message translates to:
  /// **'Verwechselt'**
  String get zeuge_verwechselt;

  /// No description provided for @zeuge_unterschied.
  ///
  /// In de, this message translates to:
  /// **'Der Unterschied: {was}.'**
  String zeuge_unterschied(String was);

  /// No description provided for @zeuge_ende.
  ///
  /// In de, this message translates to:
  /// **'Die Schranke geht hoch'**
  String get zeuge_ende;

  /// No description provided for @zeuge_punkte.
  ///
  /// In de, this message translates to:
  /// **'{n} von {m} Punkten'**
  String zeuge_punkte(int n, int m);

  /// No description provided for @zeuge_ende_0.
  ///
  /// In de, this message translates to:
  /// **'Der Schaffner glaubt dir, dass ein Zug vorbeigefahren ist.'**
  String get zeuge_ende_0;

  /// No description provided for @zeuge_ende_1.
  ///
  /// In de, this message translates to:
  /// **'Das hilft weiter. Jedenfalls ein bisschen.'**
  String get zeuge_ende_1;

  /// No description provided for @zeuge_ende_2.
  ///
  /// In de, this message translates to:
  /// **'Gute Augen. Die Wache hätte dich gern öfter am Bahnübergang.'**
  String get zeuge_ende_2;

  /// No description provided for @zeuge_ende_3.
  ///
  /// In de, this message translates to:
  /// **'Dir entgeht nichts. Im Zug sind jetzt alle ein wenig nervös.'**
  String get zeuge_ende_3;

  /// No description provided for @zeuge_nochmal.
  ///
  /// In de, this message translates to:
  /// **'Noch ein Zug'**
  String get zeuge_nochmal;

  /// No description provided for @zeuge_fahrplan.
  ///
  /// In de, this message translates to:
  /// **'Zum Fahrplan'**
  String get zeuge_fahrplan;

  /// No description provided for @zeuge_teilen.
  ///
  /// In de, this message translates to:
  /// **'Ergebnis verschicken'**
  String get zeuge_teilen;

  /// No description provided for @zeuge_teilen_text.
  ///
  /// In de, this message translates to:
  /// **'Der Augenzeuge, Zug des Tages: {n} von {m} Punkten {reihe}'**
  String zeuge_teilen_text(int n, int m, String reihe);

  /// No description provided for @zeuge_weg.
  ///
  /// In de, this message translates to:
  /// **'Den Bahnübergang verlassen?'**
  String get zeuge_weg;

  /// No description provided for @zeuge_weg_text.
  ///
  /// In de, this message translates to:
  /// **'Diese Fahrt zählt dann nicht.'**
  String get zeuge_weg_text;

  /// No description provided for @zeuge_weg_ja.
  ///
  /// In de, this message translates to:
  /// **'Weggehen'**
  String get zeuge_weg_ja;

  /// No description provided for @zeuge_weg_nein.
  ///
  /// In de, this message translates to:
  /// **'Bleiben'**
  String get zeuge_weg_nein;

  /// No description provided for @zeuge_wie_1.
  ///
  /// In de, this message translates to:
  /// **'Eine Person nimmt das Gerät und sieht den Zug allein.'**
  String get zeuge_wie_1;

  /// No description provided for @zeuge_wie_2.
  ///
  /// In de, this message translates to:
  /// **'Sie gibt das Gerät weiter und beschreibt das Gesicht, nach einer Regel, die alle kennen.'**
  String get zeuge_wie_2;

  /// No description provided for @zeuge_wie_3.
  ///
  /// In de, this message translates to:
  /// **'Die anderen bauen, bis die Zeit um ist. Dann hängen beide Bilder nebeneinander.'**
  String get zeuge_wie_3;

  /// No description provided for @zeuge_reihum.
  ///
  /// In de, this message translates to:
  /// **'Reihum ist jedes Mal jemand anderes dran.'**
  String get zeuge_reihum;

  /// No description provided for @zeuge_zeit.
  ///
  /// In de, this message translates to:
  /// **'Zeit zum Bauen'**
  String get zeuge_zeit;

  /// No description provided for @zeuge_sekunden.
  ///
  /// In de, this message translates to:
  /// **'{n} Sekunden'**
  String zeuge_sekunden(int n);

  /// No description provided for @zeuge_t_los.
  ///
  /// In de, this message translates to:
  /// **'Los geht es'**
  String get zeuge_t_los;

  /// No description provided for @zeuge_t_fenster.
  ///
  /// In de, this message translates to:
  /// **'Wer setzt sich ans Fenster?'**
  String get zeuge_t_fenster;

  /// No description provided for @zeuge_t_fenster_text.
  ///
  /// In de, this message translates to:
  /// **'Diese Person nimmt das Gerät. Alle anderen schauen weg.'**
  String get zeuge_t_fenster_text;

  /// No description provided for @zeuge_t_allein.
  ///
  /// In de, this message translates to:
  /// **'Niemand schaut mit'**
  String get zeuge_t_allein;

  /// No description provided for @zeuge_t_regel.
  ///
  /// In de, this message translates to:
  /// **'Gib das Gerät weiter'**
  String get zeuge_t_regel;

  /// No description provided for @zeuge_t_regel_text.
  ///
  /// In de, this message translates to:
  /// **'Lies vorher deine Regel laut vor. Auf das Gerät schaust du erst wieder, wenn die Zeit um ist.'**
  String get zeuge_t_regel_text;

  /// No description provided for @zeuge_t_andere.
  ///
  /// In de, this message translates to:
  /// **'Andere Regel'**
  String get zeuge_t_andere;

  /// No description provided for @zeuge_t_weiter.
  ///
  /// In de, this message translates to:
  /// **'Weitergegeben, Zeit läuft'**
  String get zeuge_t_weiter;

  /// No description provided for @zeuge_t_bau.
  ///
  /// In de, this message translates to:
  /// **'Baut, was ihr hört'**
  String get zeuge_t_bau;

  /// No description provided for @zeuge_t_fertig.
  ///
  /// In de, this message translates to:
  /// **'Fertig'**
  String get zeuge_t_fertig;

  /// No description provided for @zeuge_t_euer.
  ///
  /// In de, this message translates to:
  /// **'Euer Bild'**
  String get zeuge_t_euer;

  /// No description provided for @zeuge_t_naechste.
  ///
  /// In de, this message translates to:
  /// **'Nächster Zug'**
  String get zeuge_t_naechste;

  /// No description provided for @zeuge_t_ende.
  ///
  /// In de, this message translates to:
  /// **'Das Album ist voll'**
  String get zeuge_t_ende;

  /// No description provided for @zeuge_t_ende_0.
  ///
  /// In de, this message translates to:
  /// **'Beschrieben wurde viel. Erkannt hätte niemand jemanden.'**
  String get zeuge_t_ende_0;

  /// No description provided for @zeuge_t_ende_1.
  ///
  /// In de, this message translates to:
  /// **'Einzelne Hüte stimmen. Das ist ein Anfang.'**
  String get zeuge_t_ende_1;

  /// No description provided for @zeuge_t_ende_2.
  ///
  /// In de, this message translates to:
  /// **'Mit euren Bildern findet die Wache die meisten. Die anderen melden sich beleidigt von selbst.'**
  String get zeuge_t_ende_2;

  /// No description provided for @zeuge_t_ende_3.
  ///
  /// In de, this message translates to:
  /// **'So genau hat noch nie jemand hingehört.'**
  String get zeuge_t_ende_3;

  /// No description provided for @zeuge_zeile.
  ///
  /// In de, this message translates to:
  /// **'Ein Zug fährt vorbei, und du bist der einzige Mensch, der hingeschaut hat. Wer saß am Fenster?'**
  String get zeuge_zeile;

  /// No description provided for @zeuge_marke.
  ///
  /// In de, this message translates to:
  /// **'Gesichter merken und nachbauen'**
  String get zeuge_marke;

  /// No description provided for @zeuge_alle.
  ///
  /// In de, this message translates to:
  /// **'Zum Fahrplan'**
  String get zeuge_alle;

  /// No description provided for @zeuge_plakat_stand.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{1 Zug des Tages gesehen} other{{n} Züge des Tages gesehen}}'**
  String zeuge_plakat_stand(int n);

  /// No description provided for @zeuge_unter_jeder.
  ///
  /// In de, this message translates to:
  /// **'Zwei bis acht Leute, jeder am eigenen Handy.'**
  String get zeuge_unter_jeder;

  /// No description provided for @zeuge_hin.
  ///
  /// In de, this message translates to:
  /// **'Zum Bahnübergang'**
  String get zeuge_hin;

  /// No description provided for @zeuge_entwickelt.
  ///
  /// In de, this message translates to:
  /// **'Das echte Foto kommt'**
  String get zeuge_entwickelt;

  /// No description provided for @zeuge_ruht_text.
  ///
  /// In de, this message translates to:
  /// **'Zum Beschreiben braucht es noch jemanden, der baut. Sobald wieder zwei da sind, geht es weiter.'**
  String get zeuge_ruht_text;

  /// No description provided for @zeuge_j_1.
  ///
  /// In de, this message translates to:
  /// **'Reihum sieht eine Person den Zug, nur auf dem eigenen Handy.'**
  String get zeuge_j_1;

  /// No description provided for @zeuge_j_2.
  ///
  /// In de, this message translates to:
  /// **'Sie beschreibt das Gesicht nach einer verrückten Regel. Alle anderen bauen zugleich, jeder für sich.'**
  String get zeuge_j_2;

  /// No description provided for @zeuge_j_3.
  ///
  /// In de, this message translates to:
  /// **'Dann hängen alle Bilder nebeneinander. Punkte gibt es für jedes richtige Teil, auch für die Beschreibung.'**
  String get zeuge_j_3;

  /// No description provided for @zeuge_j_male.
  ///
  /// In de, this message translates to:
  /// **'So oft sieht jede Person den Zug'**
  String get zeuge_j_male;

  /// No description provided for @zeuge_j_mal.
  ///
  /// In de, this message translates to:
  /// **'{n} Mal'**
  String zeuge_j_mal(int n);

  /// No description provided for @zeuge_j_gegangen.
  ///
  /// In de, this message translates to:
  /// **'{name} ist gegangen und hat das Gesicht mitgenommen. Hier kommt ein neues.'**
  String zeuge_j_gegangen(String name);

  /// No description provided for @zeuge_j_sieht.
  ///
  /// In de, this message translates to:
  /// **'{name} sieht gerade den Zug'**
  String zeuge_j_sieht(String name);

  /// No description provided for @zeuge_j_sieht_text.
  ///
  /// In de, this message translates to:
  /// **'Gleich hörst du, wer am Fenster saß. Dann baust du.'**
  String get zeuge_j_sieht_text;

  /// No description provided for @zeuge_j_du.
  ///
  /// In de, this message translates to:
  /// **'Du sitzt am Bahnübergang'**
  String get zeuge_j_du;

  /// No description provided for @zeuge_j_du_text.
  ///
  /// In de, this message translates to:
  /// **'Nur du siehst den Zug. Gleich beschreibst du den anderen, wer am Fenster saß.'**
  String get zeuge_j_du_text;

  /// No description provided for @zeuge_j_regel.
  ///
  /// In de, this message translates to:
  /// **'Deine Regel'**
  String get zeuge_j_regel;

  /// No description provided for @zeuge_j_regel_text.
  ///
  /// In de, this message translates to:
  /// **'So musst du die Person beschreiben. Das Foto behältst nur du.'**
  String get zeuge_j_regel_text;

  /// No description provided for @zeuge_j_anfangen.
  ///
  /// In de, this message translates to:
  /// **'Ich fange an'**
  String get zeuge_j_anfangen;

  /// No description provided for @zeuge_j_beschreib.
  ///
  /// In de, this message translates to:
  /// **'Beschreib das Gesicht'**
  String get zeuge_j_beschreib;

  /// No description provided for @zeuge_j_beschreib_text.
  ///
  /// In de, this message translates to:
  /// **'Alle bauen gerade. Wer fertig ist, hat oben einen Haken.'**
  String get zeuge_j_beschreib_text;

  /// No description provided for @zeuge_j_beschreibt.
  ///
  /// In de, this message translates to:
  /// **'{name} beschreibt'**
  String zeuge_j_beschreibt(String name);

  /// No description provided for @zeuge_j_abgegeben.
  ///
  /// In de, this message translates to:
  /// **'Dein Bild ist abgegeben'**
  String get zeuge_j_abgegeben;

  /// No description provided for @zeuge_j_galerie.
  ///
  /// In de, this message translates to:
  /// **'Wer hat gut zugehört?'**
  String get zeuge_j_galerie;

  /// No description provided for @zeuge_j_beschrieb.
  ///
  /// In de, this message translates to:
  /// **'{name} hatte die Regel: {regel}'**
  String zeuge_j_beschrieb(String name, String regel);

  /// No description provided for @zeuge_j_wertung.
  ///
  /// In de, this message translates to:
  /// **'Ein Punkt je richtigem Teil. Wer beschreibt, bekommt so viel wie die anderen im Schnitt.'**
  String get zeuge_j_wertung;

  /// No description provided for @zeuge_ende_j.
  ///
  /// In de, this message translates to:
  /// **'Alle Züge sind durch. Die Bilder darfst du behalten, die Gesichter nicht.'**
  String get zeuge_ende_j;

  /// No description provided for @zeuge_ehre_auge.
  ///
  /// In de, this message translates to:
  /// **'Hört am genauesten hin'**
  String get zeuge_ehre_auge;

  /// No description provided for @zeuge_ehre_zunge.
  ///
  /// In de, this message translates to:
  /// **'Beschreibt am besten'**
  String get zeuge_ehre_zunge;

  /// No description provided for @zeuge_ruf_langsam.
  ///
  /// In de, this message translates to:
  /// **'Langsamer, bitte!'**
  String get zeuge_ruf_langsam;

  /// No description provided for @zeuge_ruf_farbe.
  ///
  /// In de, this message translates to:
  /// **'Welche Farbe?'**
  String get zeuge_ruf_farbe;

  /// No description provided for @zeuge_ruf_hut.
  ///
  /// In de, this message translates to:
  /// **'Hut oder kein Hut?'**
  String get zeuge_ruf_hut;

  /// No description provided for @zeuge_ruf_haare.
  ///
  /// In de, this message translates to:
  /// **'Und die Haare?'**
  String get zeuge_ruf_haare;

  /// No description provided for @zeuge_ruf_nochmal.
  ///
  /// In de, this message translates to:
  /// **'Noch mal von vorn.'**
  String get zeuge_ruf_nochmal;

  /// No description provided for @zeuge_ruf_klar.
  ///
  /// In de, this message translates to:
  /// **'Ich sehe es genau vor mir.'**
  String get zeuge_ruf_klar;

  /// No description provided for @zeitung_schein_sender.
  ///
  /// In de, this message translates to:
  /// **'Heute Nacht funkt jemand. Wo?'**
  String get zeitung_schein_sender;

  /// No description provided for @zeitung_schein_tisch.
  ///
  /// In de, this message translates to:
  /// **'Beim Essen lügt jemand ohne Fahrkarte'**
  String get zeitung_schein_tisch;

  /// No description provided for @zeitung_schein_kurz.
  ///
  /// In de, this message translates to:
  /// **'Ein Krimi, und du machst den Ton'**
  String get zeitung_schein_kurz;

  /// No description provided for @zeitung_schein_zug.
  ///
  /// In de, this message translates to:
  /// **'Augen auf: Wer saß am Fenster?'**
  String get zeitung_schein_zug;

  /// No description provided for @ohr_fund_von.
  ///
  /// In de, this message translates to:
  /// **'Fund von {name}'**
  String ohr_fund_von(Object name);

  /// No description provided for @ohr_schicken.
  ///
  /// In de, this message translates to:
  /// **'Band verschicken'**
  String get ohr_schicken;

  /// No description provided for @ohr_schicken_text.
  ///
  /// In de, this message translates to:
  /// **'Ein Band aus dem Karton, „{kiste}“: Wer geht da im Dunkeln? Ich habe {sterne}. Setz Kopfhörer auf und hör selbst.'**
  String ohr_schicken_text(Object kiste, Object sterne);

  /// No description provided for @ohr_schicken_tag.
  ///
  /// In de, this message translates to:
  /// **'Das Band des Tages: Wer geht da im Dunkeln? Ich habe {sterne}. Setz Kopfhörer auf und hör selbst.'**
  String ohr_schicken_tag(Object sterne);

  /// No description provided for @abzeichen_weltreise.
  ///
  /// In de, this message translates to:
  /// **'Weltreise'**
  String get abzeichen_weltreise;

  /// No description provided for @abzeichen_weltreise_text.
  ///
  /// In de, this message translates to:
  /// **'Bring Fräulein Fips wieder nach Hause.'**
  String get abzeichen_weltreise_text;

  /// No description provided for @send_takt_hoer.
  ///
  /// In de, this message translates to:
  /// **'Zuhören …'**
  String get send_takt_hoer;

  /// No description provided for @send_takt_du.
  ///
  /// In de, this message translates to:
  /// **'Jetzt du, im selben Takt'**
  String get send_takt_du;

  /// No description provided for @send_staffel1.
  ///
  /// In de, this message translates to:
  /// **'Kommissar Nebel'**
  String get send_staffel1;

  /// No description provided for @send_staffel2.
  ///
  /// In de, this message translates to:
  /// **'Fräulein Fips verreist'**
  String get send_staffel2;

  /// No description provided for @send_staffel2_unter.
  ///
  /// In de, this message translates to:
  /// **'Zweite Staffel, Herbst 1959 bis Frühling 1960'**
  String get send_staffel2_unter;

  /// No description provided for @send_staffel2_text.
  ///
  /// In de, this message translates to:
  /// **'Derselbe Tisch, aber nichts klingt mehr wie gelernt: Die Kokosnuss ist ein Herz, das Donnerblech ein Gletscher, und das Pferd fährt zur See. Zehn neue Fälle auf Reisen.'**
  String get send_staffel2_text;

  /// No description provided for @send_staffel2_zu.
  ///
  /// In de, this message translates to:
  /// **'Beginnt, sobald Folge 10 gelaufen ist.'**
  String get send_staffel2_zu;

  /// No description provided for @send_band_schicken.
  ///
  /// In de, this message translates to:
  /// **'Mitschnitt verschicken'**
  String get send_band_schicken;

  /// No description provided for @send_band_gruss.
  ///
  /// In de, this message translates to:
  /// **'Ich war auf Sendung! Hör dir „{titel}“ an, alle Geräusche sind von mir. Auch die falschen.'**
  String send_band_gruss(String titel);

  /// No description provided for @send_band.
  ///
  /// In de, this message translates to:
  /// **'Mitschnitt'**
  String get send_band;

  /// No description provided for @send_band_von.
  ///
  /// In de, this message translates to:
  /// **'Mitschnitt von {name}'**
  String send_band_von(String name);

  /// No description provided for @send_band_ende.
  ///
  /// In de, this message translates to:
  /// **'Das war die Sendung'**
  String get send_band_ende;

  /// No description provided for @send_band_ende_text.
  ///
  /// In de, this message translates to:
  /// **'Jedes Geräusch war von Hand gemacht, live und ohne zweiten Versuch. Kannst du das auch?'**
  String get send_band_ende_text;

  /// No description provided for @send_band_selbst.
  ///
  /// In de, this message translates to:
  /// **'Selbst ins Studio'**
  String get send_band_selbst;

  /// No description provided for @send_band_nochmal.
  ///
  /// In de, this message translates to:
  /// **'Noch einmal anhören'**
  String get send_band_nochmal;

  /// No description provided for @send_band_fremd.
  ///
  /// In de, this message translates to:
  /// **'Dieses Band läuft hier nicht'**
  String get send_band_fremd;

  /// No description provided for @send_band_fremd_text.
  ///
  /// In de, this message translates to:
  /// **'Es stammt aus einer anderen Fassung des Spiels, oder beim Kopieren ging etwas verloren. Lass dir den Link noch einmal schicken.'**
  String get send_band_fremd_text;

  /// No description provided for @peil_titel.
  ///
  /// In de, this message translates to:
  /// **'Der Peilwagen'**
  String get peil_titel;

  /// No description provided for @peil_unter.
  ///
  /// In de, this message translates to:
  /// **'Wo es still wird, dort wohnt er'**
  String get peil_unter;

  /// No description provided for @peil_vorwort.
  ///
  /// In de, this message translates to:
  /// **'Wien, Herbst 1959. In der Landstraße senden Leute, die nicht senden dürfen. Ein Bub vom Dachboden, ein Bäcker um vier Uhr früh, jemand aus der Gondel des Riesenrads. Du bist das neue Paar Ohren im grauen Wagen der Post. Dreh den Rahmen, bis nichts mehr zu hören ist, zieh deine Striche in den Stadtplan und läute an der richtigen Tür.'**
  String get peil_vorwort;

  /// No description provided for @peil_kopfhoerer.
  ///
  /// In de, this message translates to:
  /// **'Mit Ton am schönsten. Der Zeiger und die Mitschrift zeigen alles auch ohne.'**
  String get peil_kopfhoerer;

  /// No description provided for @peil_beginnen.
  ///
  /// In de, this message translates to:
  /// **'Einsteigen'**
  String get peil_beginnen;

  /// No description provided for @peil_weiter.
  ///
  /// In de, this message translates to:
  /// **'Weiter'**
  String get peil_weiter;

  /// No description provided for @peil_ueberspringen.
  ///
  /// In de, this message translates to:
  /// **'Überspringen'**
  String get peil_ueberspringen;

  /// No description provided for @peil_losfahren.
  ///
  /// In de, this message translates to:
  /// **'Losfahren'**
  String get peil_losfahren;

  /// No description provided for @peil_karte.
  ///
  /// In de, this message translates to:
  /// **'Stadtplan. Pfeiltasten wählen ein Ziel.'**
  String get peil_karte;

  /// No description provided for @peil_rad.
  ///
  /// In de, this message translates to:
  /// **'Peilrahmen'**
  String get peil_rad;

  /// No description provided for @peil_himmel.
  ///
  /// In de, this message translates to:
  /// **'NOSW'**
  String get peil_himmel;

  /// No description provided for @peil_zeiger.
  ///
  /// In de, this message translates to:
  /// **'Empfang'**
  String get peil_zeiger;

  /// No description provided for @peil_still.
  ///
  /// In de, this message translates to:
  /// **'still'**
  String get peil_still;

  /// No description provided for @peil_laut.
  ///
  /// In de, this message translates to:
  /// **'laut'**
  String get peil_laut;

  /// No description provided for @peil_welle.
  ///
  /// In de, this message translates to:
  /// **'Welle'**
  String get peil_welle;

  /// No description provided for @peil_nichts.
  ///
  /// In de, this message translates to:
  /// **'… Rauschen …'**
  String get peil_nichts;

  /// No description provided for @peil_vorher.
  ///
  /// In de, this message translates to:
  /// **'Noch ist nichts zu hören.'**
  String get peil_vorher;

  /// No description provided for @peil_ziel.
  ///
  /// In de, this message translates to:
  /// **'Haus oder Ecke antippen'**
  String get peil_ziel;

  /// No description provided for @peil_ziel_ecke.
  ///
  /// In de, this message translates to:
  /// **'Ecke antippen'**
  String get peil_ziel_ecke;

  /// No description provided for @peil_hin_frei.
  ///
  /// In de, this message translates to:
  /// **'Hinfahren'**
  String get peil_hin_frei;

  /// No description provided for @peil_laeuten_frei.
  ///
  /// In de, this message translates to:
  /// **'Läuten'**
  String get peil_laeuten_frei;

  /// No description provided for @peil_strich_frei.
  ///
  /// In de, this message translates to:
  /// **'Strich ziehen'**
  String get peil_strich_frei;

  /// No description provided for @peil_warten.
  ///
  /// In de, this message translates to:
  /// **'Bis drei Uhr warten'**
  String get peil_warten;

  /// No description provided for @peil_morgen.
  ///
  /// In de, this message translates to:
  /// **'Morgen um dieselbe Zeit'**
  String get peil_morgen;

  /// No description provided for @peil_tipp.
  ///
  /// In de, this message translates to:
  /// **'Frau Vrba fragen'**
  String get peil_tipp;

  /// No description provided for @peil_wischen.
  ///
  /// In de, this message translates to:
  /// **'Strich weg'**
  String get peil_wischen;

  /// No description provided for @peil_t_links.
  ///
  /// In de, this message translates to:
  /// **'Rahmen links'**
  String get peil_t_links;

  /// No description provided for @peil_t_rechts.
  ///
  /// In de, this message translates to:
  /// **'Rahmen rechts'**
  String get peil_t_rechts;

  /// No description provided for @peil_t_wechsel.
  ///
  /// In de, this message translates to:
  /// **'Plan oder Rahmen'**
  String get peil_t_wechsel;

  /// No description provided for @peil_lern_drehen.
  ///
  /// In de, this message translates to:
  /// **'Dreh das Rad, bis der Zeiger ganz links bei „still“ liegt.'**
  String get peil_lern_drehen;

  /// No description provided for @peil_lern_strich.
  ///
  /// In de, this message translates to:
  /// **'Hier ist es still: In dieser Richtung wohnt er. Zieh den Strich.'**
  String get peil_lern_strich;

  /// No description provided for @peil_lern_fahren.
  ///
  /// In de, this message translates to:
  /// **'Tipp auf eine Ecke, die weit neben dem Strich liegt, und fahr hin.'**
  String get peil_lern_fahren;

  /// No description provided for @peil_lern_haus.
  ///
  /// In de, this message translates to:
  /// **'Zwei Striche kreuzen sich. Tipp auf das Haus dort und läute.'**
  String get peil_lern_haus;

  /// No description provided for @peil_platz.
  ///
  /// In de, this message translates to:
  /// **'Such dir eine Ecke aus, an der ihr um drei stehen sollt.'**
  String get peil_platz;

  /// No description provided for @peil_formular.
  ///
  /// In de, this message translates to:
  /// **'Post- und Telegraphenverwaltung, Funküberwachung'**
  String get peil_formular;

  /// No description provided for @peil_genehmigt.
  ///
  /// In de, this message translates to:
  /// **'Genehmigung'**
  String get peil_genehmigt;

  /// No description provided for @peil_genehmigt_text.
  ///
  /// In de, this message translates to:
  /// **'Frau Vrba hat noch alte Formulare. Der Sender darf weitersenden.'**
  String get peil_genehmigt_text;

  /// No description provided for @peil_warnung.
  ///
  /// In de, this message translates to:
  /// **'Verwarnung'**
  String get peil_warnung;

  /// No description provided for @peil_warnung_text.
  ///
  /// In de, this message translates to:
  /// **'Kein Akt, aber eine Bedingung.'**
  String get peil_warnung_text;

  /// No description provided for @peil_anzeige.
  ///
  /// In de, this message translates to:
  /// **'Anzeige'**
  String get peil_anzeige;

  /// No description provided for @peil_anzeige_text.
  ///
  /// In de, this message translates to:
  /// **'So steht es in der Vorschrift. Ingenieur Sperl schreibt mit.'**
  String get peil_anzeige_text;

  /// No description provided for @peil_gold.
  ///
  /// In de, this message translates to:
  /// **'Goldener Kopfhörer: schnell, ohne falsche Tür und ohne zu fragen.'**
  String get peil_gold;

  /// No description provided for @peil_e_zeit.
  ///
  /// In de, this message translates to:
  /// **'Gefunden nach'**
  String get peil_e_zeit;

  /// No description provided for @peil_e_striche.
  ///
  /// In de, this message translates to:
  /// **'Striche'**
  String get peil_e_striche;

  /// No description provided for @peil_e_falsch.
  ///
  /// In de, this message translates to:
  /// **'Falsche Türen'**
  String get peil_e_falsch;

  /// No description provided for @peil_e_tipps.
  ///
  /// In de, this message translates to:
  /// **'Frau Vrba gefragt'**
  String get peil_e_tipps;

  /// No description provided for @peil_naechste.
  ///
  /// In de, this message translates to:
  /// **'Nächste Nacht'**
  String get peil_naechste;

  /// No description provided for @peil_nochmal.
  ///
  /// In de, this message translates to:
  /// **'Noch einmal'**
  String get peil_nochmal;

  /// No description provided for @peil_heim.
  ///
  /// In de, this message translates to:
  /// **'In die Garage'**
  String get peil_heim;

  /// No description provided for @peil_grad.
  ///
  /// In de, this message translates to:
  /// **'{grad} Grad'**
  String peil_grad(int grad);

  /// No description provided for @peil_hin.
  ///
  /// In de, this message translates to:
  /// **'Hinfahren, {min} Min.'**
  String peil_hin(int min);

  /// No description provided for @peil_laeuten.
  ///
  /// In de, this message translates to:
  /// **'Läuten, {min} Min.'**
  String peil_laeuten(int min);

  /// No description provided for @peil_strich.
  ///
  /// In de, this message translates to:
  /// **'Strich ziehen, {min} Min.'**
  String peil_strich(int min);

  /// No description provided for @peil_rest.
  ///
  /// In de, this message translates to:
  /// **'sendet noch {min} Min.'**
  String peil_rest(int min);

  /// No description provided for @peil_abend.
  ///
  /// In de, this message translates to:
  /// **'{nr}. Abend, noch {min} Min.'**
  String peil_abend(int nr, int min);

  /// No description provided for @peil_freund.
  ///
  /// In de, this message translates to:
  /// **'Dreh den Rahmen, bis der Strich genau durch „{ort}“ geht.'**
  String peil_freund(String ort);

  /// No description provided for @peil_akt.
  ///
  /// In de, this message translates to:
  /// **'Akt {nr}'**
  String peil_akt(int nr);

  /// No description provided for @peil_minuten.
  ///
  /// In de, this message translates to:
  /// **'{min} Minuten'**
  String peil_minuten(int min);

  /// No description provided for @peil_e_abende.
  ///
  /// In de, this message translates to:
  /// **'{n} Abenden'**
  String peil_e_abende(int n);

  /// No description provided for @peil_sterne.
  ///
  /// In de, this message translates to:
  /// **'{n} von 3 Sternen'**
  String peil_sterne(int n);

  /// No description provided for @peil_marke.
  ///
  /// In de, this message translates to:
  /// **'Wien bei Nacht'**
  String get peil_marke;

  /// No description provided for @peil_alle.
  ///
  /// In de, this message translates to:
  /// **'Alle Nächte'**
  String get peil_alle;

  /// No description provided for @peil_tag.
  ///
  /// In de, this message translates to:
  /// **'Der Sender des Tages'**
  String get peil_tag;

  /// No description provided for @peil_tag_text.
  ///
  /// In de, this message translates to:
  /// **'Heute Nacht sendet jemand. Für alle derselbe, an derselben Tür.'**
  String get peil_tag_text;

  /// No description provided for @peil_tag_fertig.
  ///
  /// In de, this message translates to:
  /// **'Gefunden. Morgen sendet jemand anderer.'**
  String get peil_tag_fertig;

  /// No description provided for @peil_lose.
  ///
  /// In de, this message translates to:
  /// **'Lose Nächte'**
  String get peil_lose;

  /// No description provided for @peil_lose_text.
  ///
  /// In de, this message translates to:
  /// **'Kleine Sender an gewürfelten Türen, so viele du willst.'**
  String get peil_lose_text;

  /// No description provided for @peil_noch_eine.
  ///
  /// In de, this message translates to:
  /// **'Noch eine Nacht'**
  String get peil_noch_eine;

  /// No description provided for @peil_wohnen.
  ///
  /// In de, this message translates to:
  /// **'Wer alles sendet'**
  String get peil_wohnen;

  /// No description provided for @peil_wohnen_text.
  ///
  /// In de, this message translates to:
  /// **'Tipp auf ein Gesicht, um den Sender noch einmal in Ruhe zu hören.'**
  String get peil_wohnen_text;

  /// No description provided for @peil_wohnen_leer.
  ///
  /// In de, this message translates to:
  /// **'Noch hängt hier niemand. Wen du findest, der bekommt sein Bild auf den Plan.'**
  String get peil_wohnen_leer;

  /// No description provided for @peil_stand.
  ///
  /// In de, this message translates to:
  /// **'{n} von 16 Nächten'**
  String peil_stand(int n);

  /// No description provided for @peil_weiterfahren.
  ///
  /// In de, this message translates to:
  /// **'Weiter mit Nacht {nr}'**
  String peil_weiterfahren(int nr);

  /// No description provided for @peil_lose_nr.
  ///
  /// In de, this message translates to:
  /// **'Lose Nacht {nr}'**
  String peil_lose_nr(int nr);

  /// No description provided for @peil_lose_von.
  ///
  /// In de, this message translates to:
  /// **'Lose Nacht von {name}'**
  String peil_lose_von(String name);

  /// No description provided for @peil_lose_stand.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{1 gefunden} other{{n} gefunden}}'**
  String peil_lose_stand(int n);

  /// No description provided for @peil_nachhoeren.
  ///
  /// In de, this message translates to:
  /// **'Nachhören: {name}'**
  String peil_nachhoeren(String name);

  /// No description provided for @peil_zu.
  ///
  /// In de, this message translates to:
  /// **'Erst Nacht {nr}'**
  String peil_zu(int nr);

  /// No description provided for @peil_schicken_text.
  ///
  /// In de, this message translates to:
  /// **'Der Peilwagen: Ich habe den Sender nach {min} Minuten gefunden. {sterne} Findest du ihn schneller?'**
  String peil_schicken_text(int min, String sterne);

  /// No description provided for @peil_schicken_tag.
  ///
  /// In de, this message translates to:
  /// **'Der Peilwagen, Sender des Tages: gefunden nach {min} Minuten. {sterne}'**
  String peil_schicken_tag(int min, String sterne);

  /// No description provided for @peil_hin_kurz.
  ///
  /// In de, this message translates to:
  /// **'Hin, {min} Min.'**
  String peil_hin_kurz(int min);

  /// No description provided for @peil_ziel_kurz.
  ///
  /// In de, this message translates to:
  /// **'Ziel antippen'**
  String get peil_ziel_kurz;

  /// No description provided for @abzeichen_antenne.
  ///
  /// In de, this message translates to:
  /// **'Es zieht'**
  String get abzeichen_antenne;

  /// No description provided for @abzeichen_antenne_text.
  ///
  /// In de, this message translates to:
  /// **'Finde den ersten geheimen Sender.'**
  String get abzeichen_antenne_text;

  /// No description provided for @abzeichen_genehmigung.
  ///
  /// In de, this message translates to:
  /// **'Nummer sieben'**
  String get abzeichen_genehmigung;

  /// No description provided for @abzeichen_genehmigung_text.
  ///
  /// In de, this message translates to:
  /// **'Erteile sieben Genehmigungen aus dem Jahr einunddreißig.'**
  String get abzeichen_genehmigung_text;

  /// No description provided for @abzeichen_haeferl.
  ///
  /// In de, this message translates to:
  /// **'Drei Uhr früh'**
  String get abzeichen_haeferl;

  /// No description provided for @abzeichen_haeferl_text.
  ///
  /// In de, this message translates to:
  /// **'Finde heraus, wer jede Nacht zwei Häferl hinstellt.'**
  String get abzeichen_haeferl_text;

  /// No description provided for @abzeichen_nachtzulage.
  ///
  /// In de, this message translates to:
  /// **'Nachtzulage'**
  String get abzeichen_nachtzulage;

  /// No description provided for @abzeichen_nachtzulage_text.
  ///
  /// In de, this message translates to:
  /// **'Finde fünfundzwanzig Sender in losen Nächten.'**
  String get abzeichen_nachtzulage_text;

  /// No description provided for @jagd_titel.
  ///
  /// In de, this message translates to:
  /// **'Die Fuchsjagd'**
  String get jagd_titel;

  /// No description provided for @jagd_unter.
  ///
  /// In de, this message translates to:
  /// **'Einer flieht mit dem Sender, die anderen peilen'**
  String get jagd_unter;

  /// No description provided for @jagd_vorwort.
  ///
  /// In de, this message translates to:
  /// **'Der Fuchs funkt von Ecke zu Ecke seine Nachricht. Nach jedem Stück fahren alle gleichzeitig: Er höchstens zwei Ecken, jeder Wagen auch. Wer ihm in den Weg kommt, hat ihn. Hat er alles gesagt, ist er entwischt.'**
  String get jagd_vorwort;

  /// No description provided for @jagd_jagen.
  ///
  /// In de, this message translates to:
  /// **'Den Fuchs jagen'**
  String get jagd_jagen;

  /// No description provided for @jagd_jagen_text.
  ///
  /// In de, this message translates to:
  /// **'Zehn Füchse, einer schlauer als der andere. Allein oder zusammen vor einem Gerät.'**
  String get jagd_jagen_text;

  /// No description provided for @jagd_fliehen.
  ///
  /// In de, this message translates to:
  /// **'Selbst der Fuchs sein'**
  String get jagd_fliehen;

  /// No description provided for @jagd_fliehen_text.
  ///
  /// In de, this message translates to:
  /// **'Zwei oder drei Wagen vom Computer sind dir auf den Fersen.'**
  String get jagd_fliehen_text;

  /// No description provided for @jagd_runde.
  ///
  /// In de, this message translates to:
  /// **'Jeder am eigenen Gerät'**
  String get jagd_runde;

  /// No description provided for @jagd_runde_text.
  ///
  /// In de, this message translates to:
  /// **'Zwei bis fünf Leute: Einer ist der Fuchs, die anderen sitzen in den Wagen und reden sich ab. Der Fuchs hört mit.'**
  String get jagd_runde_text;

  /// No description provided for @jagd_leicht.
  ///
  /// In de, this message translates to:
  /// **'Zwei müde Wagen'**
  String get jagd_leicht;

  /// No description provided for @jagd_mittel.
  ///
  /// In de, this message translates to:
  /// **'Zwei wache Wagen'**
  String get jagd_mittel;

  /// No description provided for @jagd_schwer.
  ///
  /// In de, this message translates to:
  /// **'Drei wache Wagen'**
  String get jagd_schwer;

  /// No description provided for @jagd_los.
  ///
  /// In de, this message translates to:
  /// **'Auf die Jagd'**
  String get jagd_los;

  /// No description provided for @jagd_zu.
  ///
  /// In de, this message translates to:
  /// **'Erst Jagd {nr}'**
  String jagd_zu(int nr);

  /// No description provided for @jagd_nr.
  ///
  /// In de, this message translates to:
  /// **'Jagd {nr}'**
  String jagd_nr(int nr);

  /// No description provided for @jagd_von_nr.
  ///
  /// In de, this message translates to:
  /// **'Runde {nr}'**
  String jagd_von_nr(int nr);

  /// No description provided for @jagd_wagen.
  ///
  /// In de, this message translates to:
  /// **'Wagen {nr}'**
  String jagd_wagen(int nr);

  /// No description provided for @jagd_nachricht.
  ///
  /// In de, this message translates to:
  /// **'Seine Nachricht'**
  String get jagd_nachricht;

  /// No description provided for @jagd_nachricht_du.
  ///
  /// In de, this message translates to:
  /// **'Deine Nachricht'**
  String get jagd_nachricht_du;

  /// No description provided for @jagd_noch.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =0{Alles gesagt} =1{Noch ein Stück} other{Noch {n} Stücke}}'**
  String jagd_noch(int n);

  /// No description provided for @jagd_strich.
  ///
  /// In de, this message translates to:
  /// **'Strich ziehen'**
  String get jagd_strich;

  /// No description provided for @jagd_strich_neu.
  ///
  /// In de, this message translates to:
  /// **'Strich neu ziehen'**
  String get jagd_strich_neu;

  /// No description provided for @jagd_hin.
  ///
  /// In de, this message translates to:
  /// **'Nach: {ort}'**
  String jagd_hin(String ort);

  /// No description provided for @jagd_bleiben.
  ///
  /// In de, this message translates to:
  /// **'Hier stehen bleiben'**
  String get jagd_bleiben;

  /// No description provided for @jagd_waehle.
  ///
  /// In de, this message translates to:
  /// **'Ecke antippen'**
  String get jagd_waehle;

  /// No description provided for @jagd_wartet.
  ///
  /// In de, this message translates to:
  /// **'Es fehlt noch: {wer}'**
  String jagd_wartet(String wer);

  /// No description provided for @jagd_ohne.
  ///
  /// In de, this message translates to:
  /// **'Nicht länger warten'**
  String get jagd_ohne;

  /// No description provided for @jagd_unterwegs.
  ///
  /// In de, this message translates to:
  /// **'Alle fahren …'**
  String get jagd_unterwegs;

  /// No description provided for @jagd_lern_drehen.
  ///
  /// In de, this message translates to:
  /// **'Dreh das Rad, bis der Zeiger ganz links bei „still“ liegt. Dann zieh den Strich.'**
  String get jagd_lern_drehen;

  /// No description provided for @jagd_lern_fahren.
  ///
  /// In de, this message translates to:
  /// **'Tipp auf eine helle Ecke. Dorthin fährt dieser Wagen, höchstens zwei Ecken weit.'**
  String get jagd_lern_fahren;

  /// No description provided for @jagd_lern_kreuz.
  ///
  /// In de, this message translates to:
  /// **'Wo sich die Striche kreuzen, war er eben. Stell ihm diesen Wagen dorthin, wo er jetzt hinwill.'**
  String get jagd_lern_kreuz;

  /// No description provided for @jagd_lern_fuchs.
  ///
  /// In de, this message translates to:
  /// **'Du hast gesendet, jetzt wissen sie ungefähr, wo du bist. Tipp auf eine helle Ecke und verschwinde.'**
  String get jagd_lern_fuchs;

  /// No description provided for @jagd_dach.
  ///
  /// In de, this message translates to:
  /// **'Auf einem goldenen Dach gehen zwei Stücke auf einmal hinaus.'**
  String get jagd_dach;

  /// No description provided for @jagd_senden.
  ///
  /// In de, this message translates to:
  /// **'Dorthin und senden'**
  String get jagd_senden;

  /// No description provided for @jagd_senden_hier.
  ///
  /// In de, this message translates to:
  /// **'Hier bleiben und senden'**
  String get jagd_senden_hier;

  /// No description provided for @jagd_fluestern.
  ///
  /// In de, this message translates to:
  /// **'Flüstern'**
  String get jagd_fluestern;

  /// No description provided for @jagd_fluestern_text.
  ///
  /// In de, this message translates to:
  /// **'Nur wer nahe steht, hört dich.'**
  String get jagd_fluestern_text;

  /// No description provided for @jagd_vollgas.
  ///
  /// In de, this message translates to:
  /// **'Vollgas'**
  String get jagd_vollgas;

  /// No description provided for @jagd_vollgas_text.
  ///
  /// In de, this message translates to:
  /// **'Diesmal drei Ecken statt zwei.'**
  String get jagd_vollgas_text;

  /// No description provided for @jagd_doppel.
  ///
  /// In de, this message translates to:
  /// **'Tonband'**
  String get jagd_doppel;

  /// No description provided for @jagd_doppel_text.
  ///
  /// In de, this message translates to:
  /// **'Läuft dort, wo du eben warst. Ihr Strich zeigt genau zwischen euch.'**
  String get jagd_doppel_text;

  /// No description provided for @jagd_mal.
  ///
  /// In de, this message translates to:
  /// **'noch {n}×'**
  String jagd_mal(int n);

  /// No description provided for @jagd_naechster.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{Der nächste Wagen steht eine Ecke weit weg.} other{Der nächste Wagen steht {n} Ecken weit weg.}}'**
  String jagd_naechster(int n);

  /// No description provided for @jagd_erwischt.
  ///
  /// In de, this message translates to:
  /// **'Erwischt!'**
  String get jagd_erwischt;

  /// No description provided for @jagd_entwischt.
  ///
  /// In de, this message translates to:
  /// **'Entwischt!'**
  String get jagd_entwischt;

  /// No description provided for @jagd_erwischt_von.
  ///
  /// In de, this message translates to:
  /// **'{wer} hat den Fuchs in Runde {nr}.'**
  String jagd_erwischt_von(int nr, String wer);

  /// No description provided for @jagd_entwischt_text.
  ///
  /// In de, this message translates to:
  /// **'Der Fuchs hat in {nr} Runden alles gesagt.'**
  String jagd_entwischt_text(int nr);

  /// No description provided for @jagd_film.
  ///
  /// In de, this message translates to:
  /// **'So war es wirklich'**
  String get jagd_film;

  /// No description provided for @jagd_film_weiter.
  ///
  /// In de, this message translates to:
  /// **'Zum Ergebnis'**
  String get jagd_film_weiter;

  /// No description provided for @jagd_e_runden.
  ///
  /// In de, this message translates to:
  /// **'Runden'**
  String get jagd_e_runden;

  /// No description provided for @jagd_e_gesagt.
  ///
  /// In de, this message translates to:
  /// **'Gesagt'**
  String get jagd_e_gesagt;

  /// No description provided for @jagd_e_von.
  ///
  /// In de, this message translates to:
  /// **'{n} von {alle}'**
  String jagd_e_von(int alle, int n);

  /// No description provided for @jagd_e_daecher.
  ///
  /// In de, this message translates to:
  /// **'Hohe Dächer'**
  String get jagd_e_daecher;

  /// No description provided for @jagd_e_knapp.
  ///
  /// In de, this message translates to:
  /// **'Knapp vorbei'**
  String get jagd_e_knapp;

  /// No description provided for @jagd_nochmal.
  ///
  /// In de, this message translates to:
  /// **'Noch einmal jagen'**
  String get jagd_nochmal;

  /// No description provided for @jagd_naechste.
  ///
  /// In de, this message translates to:
  /// **'Nächster Fuchs'**
  String get jagd_naechste;

  /// No description provided for @jagd_wieder.
  ///
  /// In de, this message translates to:
  /// **'Noch einmal fliehen'**
  String get jagd_wieder;

  /// No description provided for @jagd_zurueck.
  ///
  /// In de, this message translates to:
  /// **'Zurück'**
  String get jagd_zurueck;

  /// No description provided for @jagd_vrba.
  ///
  /// In de, this message translates to:
  /// **'Frau Vrba fragen'**
  String get jagd_vrba;

  /// No description provided for @jagd_stand.
  ///
  /// In de, this message translates to:
  /// **'{n} von 10 Füchsen'**
  String jagd_stand(int n);

  /// No description provided for @jagd_flucht_stand.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{Einmal entwischt} other{{n}-mal entwischt}}'**
  String jagd_flucht_stand(int n);

  /// No description provided for @jagd_fuchs.
  ///
  /// In de, this message translates to:
  /// **'Fuchs'**
  String get jagd_fuchs;

  /// No description provided for @jagd_computer.
  ///
  /// In de, this message translates to:
  /// **'Computer'**
  String get jagd_computer;

  /// No description provided for @jagd_du_bist.
  ///
  /// In de, this message translates to:
  /// **'Du bist der Fuchs'**
  String get jagd_du_bist;

  /// No description provided for @jagd_dein_wagen.
  ///
  /// In de, this message translates to:
  /// **'Du sitzt in Wagen {nr}'**
  String jagd_dein_wagen(int nr);

  /// No description provided for @jagd_wer_fuchs.
  ///
  /// In de, this message translates to:
  /// **'Wer ist der Fuchs?'**
  String get jagd_wer_fuchs;

  /// No description provided for @jagd_wer_fuchs_text.
  ///
  /// In de, this message translates to:
  /// **'Tipp auf den Namen. Leere Wagen lenkt der Computer, damit immer wenigstens zwei auf der Jagd sind.'**
  String get jagd_wer_fuchs_text;

  /// No description provided for @jagd_beginnen.
  ///
  /// In de, this message translates to:
  /// **'Bis hundert zählen'**
  String get jagd_beginnen;

  /// No description provided for @jagd_warte.
  ///
  /// In de, this message translates to:
  /// **'{name} teilt die Wagen ein.'**
  String jagd_warte(String name);

  /// No description provided for @jagd_reihum.
  ///
  /// In de, this message translates to:
  /// **'Der Nächste ist der Fuchs'**
  String get jagd_reihum;

  /// No description provided for @jagd_punkte.
  ///
  /// In de, this message translates to:
  /// **'Punkte'**
  String get jagd_punkte;

  /// No description provided for @jagd_punkte_text.
  ///
  /// In de, this message translates to:
  /// **'Der Fuchs bekommt einen Punkt für jedes gesendete Stück. Wer ihn fängt, bekommt fünf.'**
  String get jagd_punkte_text;

  /// No description provided for @jagd_karte.
  ///
  /// In de, this message translates to:
  /// **'Plan'**
  String get jagd_karte;

  /// No description provided for @jagd_wechsel.
  ///
  /// In de, this message translates to:
  /// **'Plan oder Rahmen'**
  String get jagd_wechsel;

  /// No description provided for @jagd_frei.
  ///
  /// In de, this message translates to:
  /// **'Fuchsjagd'**
  String get jagd_frei;

  /// No description provided for @peil_plan_ganz.
  ///
  /// In de, this message translates to:
  /// **'Den ganzen Plan zeigen'**
  String get peil_plan_ganz;

  /// No description provided for @peil_plan_nah.
  ///
  /// In de, this message translates to:
  /// **'Näher heran'**
  String get peil_plan_nah;

  /// No description provided for @abzeichen_fuchsbau.
  ///
  /// In de, this message translates to:
  /// **'Fuchsbau'**
  String get abzeichen_fuchsbau;

  /// No description provided for @abzeichen_fuchsbau_text.
  ///
  /// In de, this message translates to:
  /// **'Such alle zehn Füchse der Fuchsjagd.'**
  String get abzeichen_fuchsbau_text;

  /// No description provided for @abzeichen_reineke.
  ///
  /// In de, this message translates to:
  /// **'Reineke'**
  String get abzeichen_reineke;

  /// No description provided for @abzeichen_reineke_text.
  ///
  /// In de, this message translates to:
  /// **'Entwisch in der Fuchsjagd fünfmal als Fuchs.'**
  String get abzeichen_reineke_text;

  /// No description provided for @wette_titel.
  ///
  /// In de, this message translates to:
  /// **'Um die Wette'**
  String get wette_titel;

  /// No description provided for @wette_text.
  ///
  /// In de, this message translates to:
  /// **'Zwei bis acht Leute, jeder am eigenen Handy. Alle bekommen dieselbe Aufgabe aus dem Rätselkabinett, und die Uhr läuft.'**
  String get wette_text;

  /// No description provided for @wette_unter.
  ///
  /// In de, this message translates to:
  /// **'Zwei bis acht Leute, dieselbe Aufgabe, wer ist schneller?'**
  String get wette_unter;

  /// No description provided for @wette_hin.
  ///
  /// In de, this message translates to:
  /// **'Zum Schrank'**
  String get wette_hin;

  /// No description provided for @wette_1.
  ///
  /// In de, this message translates to:
  /// **'Wer hinten liegt, öffnet eine von drei Schubladen. Die anderen dürfen sich etwas wünschen.'**
  String get wette_1;

  /// No description provided for @wette_2.
  ///
  /// In de, this message translates to:
  /// **'Dann lösen alle dieselbe Aufgabe. Hat es jemand geschafft, läuft für die anderen die Zeit.'**
  String get wette_2;

  /// No description provided for @wette_3.
  ///
  /// In de, this message translates to:
  /// **'Wer fertig ist, spielt den anderen einen Streich. Oder zwei.'**
  String get wette_3;

  /// No description provided for @wette_streiche.
  ///
  /// In de, this message translates to:
  /// **'Streiche'**
  String get wette_streiche;

  /// No description provided for @wette_mit.
  ///
  /// In de, this message translates to:
  /// **'Erlaubt'**
  String get wette_mit;

  /// No description provided for @wette_ohne.
  ///
  /// In de, this message translates to:
  /// **'Heute nicht'**
  String get wette_ohne;

  /// No description provided for @wette_los.
  ///
  /// In de, this message translates to:
  /// **'Schrank aufschließen'**
  String get wette_los;

  /// No description provided for @wette_du.
  ///
  /// In de, this message translates to:
  /// **'Du suchst aus'**
  String get wette_du;

  /// No description provided for @wette_du_text.
  ///
  /// In de, this message translates to:
  /// **'Welche Schublade soll es sein? Die Gesichter zeigen, was sich die anderen wünschen.'**
  String get wette_du_text;

  /// No description provided for @wette_wunsch.
  ///
  /// In de, this message translates to:
  /// **'Tippe auf die Schublade, die du dir wünschst. {name} entscheidet.'**
  String wette_wunsch(String name);

  /// No description provided for @wette_gleich.
  ///
  /// In de, this message translates to:
  /// **'Gleich geht es los. Alle bekommen dieselbe Aufgabe.'**
  String get wette_gleich;

  /// No description provided for @wette_hat.
  ///
  /// In de, this message translates to:
  /// **'{name} hat es!'**
  String wette_hat(String name);

  /// No description provided for @wette_passt.
  ///
  /// In de, this message translates to:
  /// **'{name} gibt auf.'**
  String wette_passt(String name);

  /// No description provided for @wette_noch.
  ///
  /// In de, this message translates to:
  /// **'Noch {zeit}'**
  String wette_noch(String zeit);

  /// No description provided for @wette_geschafft.
  ///
  /// In de, this message translates to:
  /// **'Geschafft in {zeit}'**
  String wette_geschafft(String zeit);

  /// No description provided for @wette_vorbei.
  ///
  /// In de, this message translates to:
  /// **'Diesmal nicht'**
  String get wette_vorbei;

  /// No description provided for @wette_vorbei_text.
  ///
  /// In de, this message translates to:
  /// **'Die Aufgabe kommt zurück in die Schublade und schämt sich ein bisschen.'**
  String get wette_vorbei_text;

  /// No description provided for @wette_knobelt.
  ///
  /// In de, this message translates to:
  /// **'knobelt noch'**
  String get wette_knobelt;

  /// No description provided for @wette_schick.
  ///
  /// In de, this message translates to:
  /// **'Spiel ihnen einen Streich'**
  String get wette_schick;

  /// No description provided for @wette_uebrig.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =0{Das war es mit den Streichen.} =1{Einer geht noch.} other{Du hast {n}.}}'**
  String wette_uebrig(int n);

  /// No description provided for @wette_streich_tier.
  ///
  /// In de, this message translates to:
  /// **'Tier'**
  String get wette_streich_tier;

  /// No description provided for @wette_streich_licht.
  ///
  /// In de, this message translates to:
  /// **'Licht aus'**
  String get wette_streich_licht;

  /// No description provided for @wette_streich_fleck.
  ///
  /// In de, this message translates to:
  /// **'Kaffee'**
  String get wette_streich_fleck;

  /// No description provided for @wette_streich_flieger.
  ///
  /// In de, this message translates to:
  /// **'Flieger'**
  String get wette_streich_flieger;

  /// No description provided for @wette_streich_tier_satz.
  ///
  /// In de, this message translates to:
  /// **'{name} hat die Tür offen gelassen.'**
  String wette_streich_tier_satz(String name);

  /// No description provided for @wette_streich_licht_satz.
  ///
  /// In de, this message translates to:
  /// **'{name} macht das Licht aus.'**
  String wette_streich_licht_satz(String name);

  /// No description provided for @wette_streich_fleck_satz.
  ///
  /// In de, this message translates to:
  /// **'{name} hat Kaffee mitgebracht. Hoppla.'**
  String wette_streich_fleck_satz(String name);

  /// No description provided for @wette_streich_flieger_satz.
  ///
  /// In de, this message translates to:
  /// **'{name} faltet Papierflieger.'**
  String wette_streich_flieger_satz(String name);

  /// No description provided for @wette_regel.
  ///
  /// In de, this message translates to:
  /// **'Ohne Hilfe drei Punkte, gelöst zwei, mit Hilfe einen. Die Schnellsten bekommen zwei dazu, die Zweiten einen.'**
  String get wette_regel;

  /// No description provided for @wette_ehre_hand.
  ///
  /// In de, this message translates to:
  /// **'Die schnellsten Hände'**
  String get wette_ehre_hand;

  /// No description provided for @wette_ehre_sauber.
  ///
  /// In de, this message translates to:
  /// **'Die sauberste Arbeit'**
  String get wette_ehre_sauber;

  /// No description provided for @wette_ruht_text.
  ///
  /// In de, this message translates to:
  /// **'Allein gewinnt man immer. Sobald wieder zwei da sind, geht es weiter.'**
  String get wette_ruht_text;

  /// No description provided for @wette_ruf_gleich.
  ///
  /// In de, this message translates to:
  /// **'Gleich hab ich es!'**
  String get wette_ruf_gleich;

  /// No description provided for @wette_ruf_hae.
  ///
  /// In de, this message translates to:
  /// **'Was soll das sein?'**
  String get wette_ruf_hae;

  /// No description provided for @wette_ruf_gemein.
  ///
  /// In de, this message translates to:
  /// **'Das war gemein!'**
  String get wette_ruf_gemein;

  /// No description provided for @wette_ruf_stark.
  ///
  /// In de, this message translates to:
  /// **'Stark!'**
  String get wette_ruf_stark;

  /// No description provided for @wette_ruf_leicht.
  ///
  /// In de, this message translates to:
  /// **'Viel zu leicht!'**
  String get wette_ruf_leicht;

  /// No description provided for @wette_ruf_nochmal.
  ///
  /// In de, this message translates to:
  /// **'Das zahl ich dir heim!'**
  String get wette_ruf_nochmal;

  /// No description provided for @wette_kurz.
  ///
  /// In de, this message translates to:
  /// **'Jeder am eigenen Handy. Alle bekommen dieselbe Aufgabe, und die Uhr läuft.'**
  String get wette_kurz;

  /// No description provided for @bunt_titel.
  ///
  /// In de, this message translates to:
  /// **'Der bunte Abend'**
  String get bunt_titel;

  /// No description provided for @bunt_marke.
  ///
  /// In de, this message translates to:
  /// **'Ein ganzer Abend für die Runde'**
  String get bunt_marke;

  /// No description provided for @bunt_text.
  ///
  /// In de, this message translates to:
  /// **'Zwei bis acht Leute, jeder am eigenen Handy oder alle an einem. Philomena Samt führt durch ein Programm aus allen Partyspielen. Dazu zwölf Abende, an denen hinter dem Vorhang etwas fehlt.'**
  String get bunt_text;

  /// No description provided for @bunt_unter.
  ///
  /// In de, this message translates to:
  /// **'Alle Partyspiele in einem Programm, mit einem Punktestand für alles'**
  String get bunt_unter;

  /// No description provided for @bunt_hin.
  ///
  /// In de, this message translates to:
  /// **'Zur Bühne'**
  String get bunt_hin;

  /// No description provided for @bunt_1.
  ///
  /// In de, this message translates to:
  /// **'Große und kleine Nummern wechseln sich ab. Raten, zeichnen, flunkern, knobeln, alles kommt vor.'**
  String get bunt_1;

  /// No description provided for @bunt_2.
  ///
  /// In de, this message translates to:
  /// **'Jede große Nummer bringt fünf, drei oder zwei Punkte. Wer dabei war, bekommt immer einen.'**
  String get bunt_2;

  /// No description provided for @bunt_3.
  ///
  /// In de, this message translates to:
  /// **'Die letzte Nummer zählt doppelt. Bis dahin ist nichts entschieden.'**
  String get bunt_3;

  /// No description provided for @bunt_laenge.
  ///
  /// In de, this message translates to:
  /// **'Wie lang?'**
  String get bunt_laenge;

  /// No description provided for @bunt_nummern.
  ///
  /// In de, this message translates to:
  /// **'{n} Nummern'**
  String bunt_nummern(int n);

  /// No description provided for @bunt_los.
  ///
  /// In de, this message translates to:
  /// **'Vorhang auf'**
  String get bunt_los;

  /// No description provided for @bunt_nummer.
  ///
  /// In de, this message translates to:
  /// **'Nummer {n} von {von}'**
  String bunt_nummer(int n, int von);

  /// No description provided for @bunt_programm.
  ///
  /// In de, this message translates to:
  /// **'Das Programm'**
  String get bunt_programm;

  /// No description provided for @bunt_doppelt.
  ///
  /// In de, this message translates to:
  /// **'zählt doppelt'**
  String get bunt_doppelt;

  /// No description provided for @bunt_vonuns.
  ///
  /// In de, this message translates to:
  /// **'Wer von uns?'**
  String get bunt_vonuns;

  /// No description provided for @bunt_vonuns_text.
  ///
  /// In de, this message translates to:
  /// **'Tippe auf eine Person. Zwei Punkte, wenn die meisten so denken wie du.'**
  String get bunt_vonuns_text;

  /// No description provided for @bunt_vonuns_einig.
  ///
  /// In de, this message translates to:
  /// **'Ganz klar: {wer}'**
  String bunt_vonuns_einig(String wer);

  /// No description provided for @bunt_vonuns_uneinig.
  ///
  /// In de, this message translates to:
  /// **'Da ist sich niemand einig'**
  String get bunt_vonuns_uneinig;

  /// No description provided for @bunt_vonuns_urkunde.
  ///
  /// In de, this message translates to:
  /// **'Ein Punkt für {wer}, zwei für alle, die das auch fanden.'**
  String bunt_vonuns_urkunde(String wer);

  /// No description provided for @bunt_vonuns_niemand.
  ///
  /// In de, this message translates to:
  /// **'Alle meinen jemand anderen. Dafür gibt es keine Punkte, aber Gesprächsstoff.'**
  String get bunt_vonuns_niemand;

  /// No description provided for @bunt_glas.
  ///
  /// In de, this message translates to:
  /// **'Das volle Glas'**
  String get bunt_glas;

  /// No description provided for @bunt_glas_schau.
  ///
  /// In de, this message translates to:
  /// **'Schau genau hin'**
  String get bunt_glas_schau;

  /// No description provided for @bunt_glas_schau_text.
  ///
  /// In de, this message translates to:
  /// **'Gleich trägt Philomena das Glas wieder weg.'**
  String get bunt_glas_schau_text;

  /// No description provided for @bunt_glas_frage.
  ///
  /// In de, this message translates to:
  /// **'Wie viele {was} waren im Glas?'**
  String bunt_glas_frage(String was);

  /// No description provided for @bunt_glas_gib.
  ///
  /// In de, this message translates to:
  /// **'So viele waren es'**
  String get bunt_glas_gib;

  /// No description provided for @bunt_glas_loesung.
  ///
  /// In de, this message translates to:
  /// **'Es waren {n} {was}'**
  String bunt_glas_loesung(int n, String was);

  /// No description provided for @bunt_glas_loesung_text.
  ///
  /// In de, this message translates to:
  /// **'Drei Punkte für die beste Schätzung, zwei und einer für die nächsten. Wer genau trifft, bekommt einen dazu.'**
  String get bunt_glas_loesung_text;

  /// No description provided for @bunt_glas_knoepfe.
  ///
  /// In de, this message translates to:
  /// **'Knöpfe'**
  String get bunt_glas_knoepfe;

  /// No description provided for @bunt_glas_murmeln.
  ///
  /// In de, this message translates to:
  /// **'Murmeln'**
  String get bunt_glas_murmeln;

  /// No description provided for @bunt_glas_muttern.
  ///
  /// In de, this message translates to:
  /// **'Schraubenmuttern'**
  String get bunt_glas_muttern;

  /// No description provided for @bunt_glas_bonbons.
  ///
  /// In de, this message translates to:
  /// **'Bonbons'**
  String get bunt_glas_bonbons;

  /// No description provided for @bunt_zwoelf.
  ///
  /// In de, this message translates to:
  /// **'Punkt zwölf'**
  String get bunt_zwoelf;

  /// No description provided for @bunt_zwoelf_text.
  ///
  /// In de, this message translates to:
  /// **'Der Zeiger läuft einmal herum. Unterwegs geht das Licht aus. Tippe, wenn er wieder oben steht.'**
  String get bunt_zwoelf_text;

  /// No description provided for @bunt_zwoelf_los.
  ///
  /// In de, this message translates to:
  /// **'Zeiger loslassen'**
  String get bunt_zwoelf_los;

  /// No description provided for @bunt_zwoelf_jetzt.
  ///
  /// In de, this message translates to:
  /// **'Jetzt!'**
  String get bunt_zwoelf_jetzt;

  /// No description provided for @bunt_zwoelf_loesung.
  ///
  /// In de, this message translates to:
  /// **'So nah an zwölf'**
  String get bunt_zwoelf_loesung;

  /// No description provided for @bunt_zwoelf_frueh.
  ///
  /// In de, this message translates to:
  /// **'{zeit} s zu früh'**
  String bunt_zwoelf_frueh(String zeit);

  /// No description provided for @bunt_zwoelf_spaet.
  ///
  /// In de, this message translates to:
  /// **'{zeit} s zu spät'**
  String bunt_zwoelf_spaet(String zeit);

  /// No description provided for @bunt_zwoelf_genau.
  ///
  /// In de, this message translates to:
  /// **'Auf den Punkt'**
  String get bunt_zwoelf_genau;

  /// No description provided for @bunt_tat.
  ///
  /// In de, this message translates to:
  /// **'Auf frischer Tat'**
  String get bunt_tat;

  /// No description provided for @bunt_tat_text.
  ///
  /// In de, this message translates to:
  /// **'Tippe auf jedes Fenster, in dem der Einbrecher steht. Fünfmal schaut er heraus. Alle anderen wohnen dort.'**
  String get bunt_tat_text;

  /// No description provided for @bunt_tat_los.
  ///
  /// In de, this message translates to:
  /// **'Ich passe auf'**
  String get bunt_tat_los;

  /// No description provided for @bunt_tat_noch.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{Noch einmal} other{Noch {n}-mal}}'**
  String bunt_tat_noch(int n);

  /// No description provided for @bunt_tat_strafe.
  ///
  /// In de, this message translates to:
  /// **'Der wohnt hier! +1 s'**
  String get bunt_tat_strafe;

  /// No description provided for @bunt_tat_loesung.
  ///
  /// In de, this message translates to:
  /// **'Die schnellsten Finger'**
  String get bunt_tat_loesung;

  /// No description provided for @bunt_sekunden.
  ///
  /// In de, this message translates to:
  /// **'{zeit} s'**
  String bunt_sekunden(String zeit);

  /// No description provided for @bunt_naechste_text.
  ///
  /// In de, this message translates to:
  /// **'Drei Punkte für die Besten, danach zwei und einer.'**
  String get bunt_naechste_text;

  /// No description provided for @bunt_abgegeben.
  ///
  /// In de, this message translates to:
  /// **'Abgegeben'**
  String get bunt_abgegeben;

  /// No description provided for @bunt_ruht_text.
  ///
  /// In de, this message translates to:
  /// **'Allein ist es nur eine Probe. Sobald wieder zwei da sind, geht der Vorhang auf.'**
  String get bunt_ruht_text;

  /// No description provided for @bunt_ehre_zugnummer.
  ///
  /// In de, this message translates to:
  /// **'Die Zugnummer des Abends'**
  String get bunt_ehre_zugnummer;

  /// No description provided for @bunt_ehre_klein.
  ///
  /// In de, this message translates to:
  /// **'Groß in den kleinen Nummern'**
  String get bunt_ehre_klein;

  /// No description provided for @bunt_ehre_munde.
  ///
  /// In de, this message translates to:
  /// **'In aller Munde'**
  String get bunt_ehre_munde;

  /// No description provided for @bunt_ehre_treu.
  ///
  /// In de, this message translates to:
  /// **'Das treueste Publikum'**
  String get bunt_ehre_treu;

  /// No description provided for @bunt_zugabe.
  ///
  /// In de, this message translates to:
  /// **'Zugabe'**
  String get bunt_zugabe;

  /// No description provided for @bunt_ruf_applaus.
  ///
  /// In de, this message translates to:
  /// **'Applaus!'**
  String get bunt_ruf_applaus;

  /// No description provided for @bunt_ruf_bravo.
  ///
  /// In de, this message translates to:
  /// **'Bravo!'**
  String get bunt_ruf_bravo;

  /// No description provided for @bunt_ruf_buh.
  ///
  /// In de, this message translates to:
  /// **'Buh!'**
  String get bunt_ruf_buh;

  /// No description provided for @bunt_ruf_glueck.
  ///
  /// In de, this message translates to:
  /// **'Reines Glück!'**
  String get bunt_ruf_glueck;

  /// No description provided for @bunt_ruf_spannend.
  ///
  /// In de, this message translates to:
  /// **'Ist das spannend!'**
  String get bunt_ruf_spannend;

  /// No description provided for @bunt_plakat_stand.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{Ein Abend gespielt} other{{n} Abende gespielt}}'**
  String bunt_plakat_stand(int n);

  /// No description provided for @bunt_plakat_zeile.
  ///
  /// In de, this message translates to:
  /// **'Trommle deine Leute zusammen. Jeder nimmt das eigene Handy, den Rest sagt Philomena Samt an.'**
  String get bunt_plakat_zeile;

  /// No description provided for @bunt_tat_fenster.
  ///
  /// In de, this message translates to:
  /// **'Fenster {n}'**
  String bunt_tat_fenster(int n);

  /// No description provided for @bunt_tat_dieb.
  ///
  /// In de, this message translates to:
  /// **'der Einbrecher'**
  String get bunt_tat_dieb;

  /// No description provided for @bunt_tat_katze.
  ///
  /// In de, this message translates to:
  /// **'die Katze'**
  String get bunt_tat_katze;

  /// No description provided for @bunt_tat_oma.
  ///
  /// In de, this message translates to:
  /// **'die Großmutter'**
  String get bunt_tat_oma;

  /// No description provided for @bunt_tat_geist.
  ///
  /// In de, this message translates to:
  /// **'das Gespenst'**
  String get bunt_tat_geist;

  /// No description provided for @warte_laedt.
  ///
  /// In de, this message translates to:
  /// **'Gleich geht es los …'**
  String get warte_laedt;

  /// No description provided for @warte_fehler.
  ///
  /// In de, this message translates to:
  /// **'Hier fehlt gerade etwas. Vielleicht ist das Netz kurz weg.'**
  String get warte_fehler;

  /// Auftrag an der Schreibmaschine
  ///
  /// In de, this message translates to:
  /// **'Such den nächsten Satz aus und tipp ihn.'**
  String get handgriff_protokoll_auftrag;

  /// Erste Zeile an der Schreibmaschine
  ///
  /// In de, this message translates to:
  /// **'Such den nächsten Satz aus. Dann tippst du links und rechts im Wechsel.'**
  String get handgriff_protokoll_hilfe;

  /// Während man auf der Schreibmaschine tippt
  ///
  /// In de, this message translates to:
  /// **'Tipp links und rechts im Wechsel.'**
  String get handgriff_protokoll_tippe;

  /// Die Zeile ist zu Ende, der Wagen der Schreibmaschine muss zurück
  ///
  /// In de, this message translates to:
  /// **'Schieb den Wagen nach rechts.'**
  String get handgriff_protokoll_wagen;

  /// Zwei Typenhebel der Schreibmaschine sind verhakt
  ///
  /// In de, this message translates to:
  /// **'Streich die Hebel nach unten.'**
  String get handgriff_protokoll_klemmt;

  /// Das Farbband der Schreibmaschine ist leer
  ///
  /// In de, this message translates to:
  /// **'Dreh an der Spule.'**
  String get handgriff_protokoll_band;

  /// Der letzte Punkt auf der Schreibmaschine braucht Kraft
  ///
  /// In de, this message translates to:
  /// **'Halt gedrückt, hol aus und lass los.'**
  String get handgriff_protokoll_punkt;

  /// Falscher Satz an der Schreibmaschine
  ///
  /// In de, this message translates to:
  /// **'Der Satz ist noch nicht dran.'**
  String get handgriff_protokoll_frueh;

  /// Der letzte Punkt war zu leicht angeschlagen
  ///
  /// In de, this message translates to:
  /// **'Das war zu zart. Hol weiter aus.'**
  String get handgriff_protokoll_zart;

  /// Tipp an der Schreibmaschine: ein Zettel leuchtet
  ///
  /// In de, this message translates to:
  /// **'Dieser Zettel ist als Nächstes dran.'**
  String get handgriff_protokoll_tipp_satz;

  /// Tipp an der Schreibmaschine: der Rest des Satzes tippt sich von selbst
  ///
  /// In de, this message translates to:
  /// **'Sieh zu, der Satz tippt sich zu Ende.'**
  String get handgriff_protokoll_tipp_selbst;

  /// Auftrag an der Magnettafel
  ///
  /// In de, this message translates to:
  /// **'Häng die Zettel dahin, wo ihre Spuren sind.'**
  String get handgriff_magnettafel_auftrag;

  /// Erste Zeile an der Magnettafel
  ///
  /// In de, this message translates to:
  /// **'Zieh einen Zettel vom Boden an seinen Platz.'**
  String get handgriff_magnettafel_hilfe;

  /// Jemand tanzt gegen die Magnettafel, und Zettel rutschen ab
  ///
  /// In de, this message translates to:
  /// **'Schieb hoch, was rutscht!'**
  String get handgriff_magnettafel_tanz;

  /// Nach dem Tanz müssen gefallene Zettel wieder an die Magnettafel
  ///
  /// In de, this message translates to:
  /// **'Ein paar liegen wieder unten.'**
  String get handgriff_magnettafel_noch;

  /// Ein Zettel hängt an der Magnettafel falsch
  ///
  /// In de, this message translates to:
  /// **'Der gehört woandershin.'**
  String get handgriff_magnettafel_falsch;

  /// Tipp an der Magnettafel: Zettel und Platz leuchten
  ///
  /// In de, this message translates to:
  /// **'Dieser Zettel gehört an diesen Platz.'**
  String get handgriff_magnettafel_tipp_paar;

  /// Tipp an der Magnettafel, während jemand dagegentanzt
  ///
  /// In de, this message translates to:
  /// **'Du hältst alles auf einmal fest.'**
  String get handgriff_magnettafel_tipp_halt;

  /// Auftrag bei den Drahtknäueln
  ///
  /// In de, this message translates to:
  /// **'Dreh den Draht im Licht, bis sein Schatten ein Bild wird.'**
  String get handgriff_drahtschatten_auftrag;

  /// Erste Zeile bei den Drahtknäueln
  ///
  /// In de, this message translates to:
  /// **'Nimm ein Knäuel vom Tisch, dann dreh es im Licht.'**
  String get handgriff_drahtschatten_hilfe;

  /// Alle Drahtbilder sind erkannt, jetzt wird geordnet
  ///
  /// In de, this message translates to:
  /// **'Zieh die Zeilen in die richtige Reihenfolge, dann stemple.'**
  String get handgriff_drahtschatten_ordnen;

  /// Beim Stempeln stimmt die Reihenfolge noch nicht
  ///
  /// In de, this message translates to:
  /// **'Diese Zeile steht zu weit oben.'**
  String get handgriff_drahtschatten_frueh;

  /// Tipp bei den Drahtknäueln
  ///
  /// In de, this message translates to:
  /// **'Der Draht dreht sich ein Stück von selbst.'**
  String get handgriff_drahtschatten_tipp_dreh;

  /// Tipp beim Ordnen der Drahtbilder
  ///
  /// In de, this message translates to:
  /// **'Eine Zeile rückt an ihren Platz.'**
  String get handgriff_drahtschatten_tipp_zeile;

  /// Auftrag beim Kürzen einer Meldung am Telefon
  ///
  /// In de, this message translates to:
  /// **'Such den nächsten Satz aus.'**
  String get handgriff_kuerzen_auftrag;

  /// Ein Satz liegt auf dem Tisch und ist zu lang
  ///
  /// In de, this message translates to:
  /// **'Streich alles durch, was keiner braucht.'**
  String get handgriff_kuerzen_streich;

  /// Beim Telefonieren ist die Verbindung abgebrochen, die Gabel ist das, worauf der Hörer liegt
  ///
  /// In de, this message translates to:
  /// **'Die Leitung ist weg. Klopf auf die Gabel.'**
  String get handgriff_kuerzen_klopf;

  /// Erste Zeile beim Kürzen einer Meldung
  ///
  /// In de, this message translates to:
  /// **'Welcher Zettel kommt zuerst?'**
  String get handgriff_kuerzen_hilfe;

  /// Der erste Satz wurde ausgesucht
  ///
  /// In de, this message translates to:
  /// **'Das ist zu lang. Streich, was keiner braucht.'**
  String get handgriff_kuerzen_zulang;

  /// Falscher Zettel ausgesucht
  ///
  /// In de, this message translates to:
  /// **'Der kommt noch nicht dran.'**
  String get handgriff_kuerzen_frueh;

  /// Ein wichtiges Wort wurde gestrichen
  ///
  /// In de, this message translates to:
  /// **'Ohne das Wort versteht es keiner.'**
  String get handgriff_kuerzen_fehlt;

  /// Tipp beim Kürzen einer Meldung
  ///
  /// In de, this message translates to:
  /// **'Dieser Zettel ist als Nächstes dran.'**
  String get handgriff_kuerzen_tipp_zettel;

  /// Tipp beim Kürzen einer Meldung
  ///
  /// In de, this message translates to:
  /// **'Ein paar Wörter sind schon weg.'**
  String get handgriff_kuerzen_tipp_streich;

  /// Man stellt aus drei Papierstreifen eine Frage zusammen
  ///
  /// In de, this message translates to:
  /// **'Zieh an den Streifen, bis die Frage stimmt.'**
  String get handgriff_fragestreifen_auftrag;

  /// Erste Hilfe bei den Fragestreifen
  ///
  /// In de, this message translates to:
  /// **'Zieh an den Streifen und drück auf das Fragezeichen. Es antwortet jemand genau auf das, was dasteht.'**
  String get handgriff_fragestreifen_hilfe;

  /// Tipp bei den Fragestreifen, der Streifen leuchtet dabei
  ///
  /// In de, this message translates to:
  /// **'Auf diesem Streifen steht noch das falsche Stück.'**
  String get handgriff_fragestreifen_tipp;

  /// Man sieht von innen auf das Milchglas einer Haustür, draußen stehen viele Leute
  ///
  /// In de, this message translates to:
  /// **'Stell dir vor, wie es von drinnen aussieht.'**
  String get handgriff_milchglas_auftrag;

  /// Erste Hilfe beim Milchglas
  ///
  /// In de, this message translates to:
  /// **'Tipp einen Schatten an oder schieb ihn zur Seite. Zuletzt darf nur noch einer dastehen.'**
  String get handgriff_milchglas_hilfe;

  /// Die Scheibe ist beschlagen, man wischt sie mit dem Finger frei
  ///
  /// In de, this message translates to:
  /// **'Wisch die Scheibe frei.'**
  String get handgriff_milchglas_wischen;

  /// Auf Zetteln stehen Sätze, einen davon flüstert man dem Menschen hinter der Scheibe ins Ohr
  ///
  /// In de, this message translates to:
  /// **'Zieh den richtigen Zettel zum Schatten.'**
  String get handgriff_milchglas_fluestern;

  /// Tipp beim Milchglas, der Schatten leuchtet dabei
  ///
  /// In de, this message translates to:
  /// **'Wer hier steht, den versteht man nicht.'**
  String get handgriff_milchglas_tipp;

  /// Man steckt Geräte in eine alte Steckdosenleiste, bis es dunkel wird
  ///
  /// In de, this message translates to:
  /// **'Was war zusammen zu viel?'**
  String get handgriff_steckdosen_auftrag;

  /// Erste Hilfe bei der Steckdosenleiste
  ///
  /// In de, this message translates to:
  /// **'Zieh einen Stecker in eine freie Dose. Tipp ihn an, dann kommt er wieder heraus.'**
  String get handgriff_steckdosen_hilfe;

  /// Tipp bei der Steckdosenleiste, der Stecker leuchtet dabei
  ///
  /// In de, this message translates to:
  /// **'Dieser Stecker war nicht schuld.'**
  String get handgriff_steckdosen_tipp_raus;

  /// Tipp bei der Steckdosenleiste, der Stecker leuchtet dabei
  ///
  /// In de, this message translates to:
  /// **'Dieser Stecker gehört dazu.'**
  String get handgriff_steckdosen_tipp_rein;

  /// Steht klein auf einer Steckdosenleiste
  ///
  /// In de, this message translates to:
  /// **'höchstens {watt} W'**
  String handgriff_steckdosen_schild(String watt);

  /// Pappfigur in ein aufgeschnittenes Theater stellen
  ///
  /// In de, this message translates to:
  /// **'Stell die Figur dorthin, wo man sie gesehen hat.'**
  String get handgriff_zweimonde_auftrag;

  /// Erste Hilfe bei der Pappfigur im Theater
  ///
  /// In de, this message translates to:
  /// **'Zieh die Figur in ein Zimmer. Tipp sie an, dann dreht sie sich um.'**
  String get handgriff_zweimonde_hilfe;

  /// Die Pappfigur steht im richtigen Zimmer, aber falsch herum
  ///
  /// In de, this message translates to:
  /// **'Hier ist es richtig, aber die Figur sieht in die falsche Richtung. Tipp sie an.'**
  String get handgriff_zweimonde_drehen;

  /// Tipp bei der Pappfigur, ein Zimmer leuchtet dabei
  ///
  /// In de, this message translates to:
  /// **'Hier muss die Figur stehen.'**
  String get handgriff_zweimonde_tipp;

  /// Einen Tisch decken
  ///
  /// In de, this message translates to:
  /// **'Deck den Tisch für alle, die kommen.'**
  String get handgriff_tischdecken_auftrag;

  /// Erste Hilfe beim Tischdecken
  ///
  /// In de, this message translates to:
  /// **'Sieh in die Fenster, wer da wohnt. Dann stell Teller hin und läute die Glocke.'**
  String get handgriff_tischdecken_hilfe;

  /// Tipp beim Tischdecken, ein Fenster leuchtet dabei
  ///
  /// In de, this message translates to:
  /// **'Sieh nach, wer hier wohnt.'**
  String get handgriff_tischdecken_tipp_fenster;

  /// Tipp beim Tischdecken, ein Platz leuchtet dabei
  ///
  /// In de, this message translates to:
  /// **'Hier fehlt noch ein Teller.'**
  String get handgriff_tischdecken_tipp_hin;

  /// Tipp beim Tischdecken, ein Teller leuchtet dabei
  ///
  /// In de, this message translates to:
  /// **'Dieser Teller ist zu viel.'**
  String get handgriff_tischdecken_tipp_weg;

  /// Tipp beim Tischdecken, die Glocke leuchtet dabei
  ///
  /// In de, this message translates to:
  /// **'Alles steht. Läute die Glocke.'**
  String get handgriff_tischdecken_tipp_glocke;

  /// Mit der Laterne nachts Spuren im Schnee lesen
  ///
  /// In de, this message translates to:
  /// **'Geh der Spur nach und lies, was geschehen ist.'**
  String get handgriff_faehrte_auftrag;

  /// Erste Hilfe beim Spurenlesen
  ///
  /// In de, this message translates to:
  /// **'Zieh die Laterne über den Hof. Nur in ihrem Licht siehst du die Abdrücke.'**
  String get handgriff_faehrte_hilfe;

  /// Alle Abdrücke sind gefunden, jetzt soll man einen durch die Lupe ansehen
  ///
  /// In de, this message translates to:
  /// **'Tipp einen Abdruck an. Aus der Nähe sieht man mehr.'**
  String get handgriff_faehrte_lupe;

  /// Nummernschilder an Spuren stecken, der Reihe nach, wie sie entstanden sind
  ///
  /// In de, this message translates to:
  /// **'Zieh das Schild mit der {nummer} an seine Spur. Die älteste bekommt die 1.'**
  String handgriff_faehrte_schild(int nummer);

  /// Das Schild steckt an der falschen Spur
  ///
  /// In de, this message translates to:
  /// **'Nein. Sieh dort nach, wo sich die Spuren treffen. Der obere Abdruck ist der jüngere.'**
  String get handgriff_faehrte_oben;

  /// Falsche Tür beim Spurenlesen. Gemeint sind die Schuhspitzen
  ///
  /// In de, this message translates to:
  /// **'Nein. Achte darauf, wohin die Spitzen zeigen.'**
  String get handgriff_faehrte_spitzen;

  /// Blick durch die Lupe auf einen Abdruck
  ///
  /// In de, this message translates to:
  /// **'Ein rechter Stiefel. Alle Stollen sind da.'**
  String get handgriff_faehrte_rechts;

  /// Blick durch die Lupe auf einen Abdruck
  ///
  /// In de, this message translates to:
  /// **'Ein linker Stiefel. Alle Stollen sind da.'**
  String get handgriff_faehrte_links;

  /// Blick durch die Lupe auf einen Abdruck
  ///
  /// In de, this message translates to:
  /// **'Ein linker Stiefel. Hinten fehlt ein Stollen.'**
  String get handgriff_faehrte_luecke;

  /// Blick durch die Lupe auf einen Abdruck
  ///
  /// In de, this message translates to:
  /// **'Eine glatte Sohle mit einem Absatz.'**
  String get handgriff_faehrte_schuh;

  /// Blick durch die Lupe auf einen Abdruck
  ///
  /// In de, this message translates to:
  /// **'Eine Pfote mit feinen Krallen.'**
  String get handgriff_faehrte_pfote;

  /// Tipp beim Spurenlesen, eine Stelle leuchtet dabei
  ///
  /// In de, this message translates to:
  /// **'Hier geht die Spur weiter.'**
  String get handgriff_faehrte_tipp;

  /// Tipp beim Spurenlesen, eine Tür leuchtet dabei
  ///
  /// In de, this message translates to:
  /// **'Hier hört die Spur auf.'**
  String get handgriff_faehrte_tipp_tuer;

  /// Tipp beim Spurenlesen, eine Spur leuchtet dabei
  ///
  /// In de, this message translates to:
  /// **'An diese Spur gehört das Schild.'**
  String get handgriff_faehrte_tipp_schild;

  /// Tipp beim Spurenlesen, eine Stelle leuchtet dabei
  ///
  /// In de, this message translates to:
  /// **'Hierhin hast du noch nicht geleuchtet.'**
  String get handgriff_faehrte_tipp_dunkel;

  /// Gebäude am Burghof, kurzes Schild
  ///
  /// In de, this message translates to:
  /// **'Torhaus'**
  String get handgriff_faehrte_torhaus;

  /// Tor am Burghof, kurzes Schild
  ///
  /// In de, this message translates to:
  /// **'Burgtor'**
  String get handgriff_faehrte_tor;

  /// Turm am Burghof, kurzes Schild
  ///
  /// In de, this message translates to:
  /// **'Turm'**
  String get handgriff_faehrte_turm;

  /// Treppe vom Burghof in den Keller, kurzes Schild
  ///
  /// In de, this message translates to:
  /// **'Kellerhals'**
  String get handgriff_faehrte_keller;

  /// Mit einer Stoppuhr messen, wie weit Uhren nachgehen
  ///
  /// In de, this message translates to:
  /// **'Miss nach, wer wem hinterhergeht.'**
  String get handgriff_stoppuhr_auftrag;

  /// Erste Hilfe bei der Stoppuhr
  ///
  /// In de, this message translates to:
  /// **'Tipp etwas an, sobald es schlägt. Dann tipp an, was danach schlägt.'**
  String get handgriff_stoppuhr_hilfe;

  /// Die Stoppuhr steht
  ///
  /// In de, this message translates to:
  /// **'Warte, bis etwas schlägt, und tipp es sofort an.'**
  String get handgriff_stoppuhr_start;

  /// Die Stoppuhr läuft
  ///
  /// In de, this message translates to:
  /// **'Die Stoppuhr läuft. Tipp das Nächste an, sobald es schlägt.'**
  String get handgriff_stoppuhr_laeuft;

  /// Im falschen Augenblick angetippt
  ///
  /// In de, this message translates to:
  /// **'Das schlägt gerade nicht. Warte auf den Schlag.'**
  String get handgriff_stoppuhr_daneben;

  /// Die Stoppuhr lief, aber nichts wurde angetippt
  ///
  /// In de, this message translates to:
  /// **'Niemand hat gestoppt. In einer Viertelstunde schlägt es wieder.'**
  String get handgriff_stoppuhr_vergessen;

  /// Falsche Antwort, nach wem sich die Uhren richten
  ///
  /// In de, this message translates to:
  /// **'Nein. Das schlägt zu einer anderen Zeit.'**
  String get handgriff_stoppuhr_nein;

  /// Angetippt wurde eine der Uhren, um die es geht
  ///
  /// In de, this message translates to:
  /// **'Eine Uhr stellt sich nicht nach sich selbst. Such weiter.'**
  String get handgriff_stoppuhr_selbst;

  /// Tipp bei der Stoppuhr, ein Gegenstand leuchtet dabei
  ///
  /// In de, this message translates to:
  /// **'Miss, wie spät das hier schlägt. Fang mit etwas an, das du schon kennst.'**
  String get handgriff_stoppuhr_tipp;

  /// Tipp bei der Stoppuhr, ein Gegenstand leuchtet dabei
  ///
  /// In de, this message translates to:
  /// **'Danach richten sich alle anderen.'**
  String get handgriff_stoppuhr_tipp_wem;

  /// Zeichen der Legende auf eine alte Karte legen
  ///
  /// In de, this message translates to:
  /// **'Leg jedes Zeichen dorthin, wo es hingehört.'**
  String get handgriff_landkarte_auftrag;

  /// Erste Hilfe bei der alten Karte
  ///
  /// In de, this message translates to:
  /// **'Zieh ein Zeichen auf die Karte, dorthin, wo du es wiederfindest.'**
  String get handgriff_landkarte_hilfe;

  /// Kein Zeichen in der Hand
  ///
  /// In de, this message translates to:
  /// **'Nimm das nächste Zeichen.'**
  String get handgriff_landkarte_nimm;

  /// Ein Zeichen in der Hand
  ///
  /// In de, this message translates to:
  /// **'Wo auf der Karte findest du das wieder?'**
  String get handgriff_landkarte_wohin;

  /// Etwas fährt oder geht auf einer Linie der Karte
  ///
  /// In de, this message translates to:
  /// **'Zieh weiter, immer die Linie entlang.'**
  String get handgriff_landkarte_fahr;

  /// Ein Zeichen liegt an der falschen Stelle
  ///
  /// In de, this message translates to:
  /// **'Hier ist etwas anderes eingezeichnet.'**
  String get handgriff_landkarte_falsch;

  /// Ein Zeichen liegt im Leeren
  ///
  /// In de, this message translates to:
  /// **'Hier ist nichts eingezeichnet.'**
  String get handgriff_landkarte_leer;

  /// Das übrige Zeichen, irgendwo auf der Karte
  ///
  /// In de, this message translates to:
  /// **'Das gibt es auf dieser Karte nirgends.'**
  String get handgriff_landkarte_nirgends;

  /// Eines von mehreren gefunden
  ///
  /// In de, this message translates to:
  /// **'Davon gibt es noch eins.'**
  String get handgriff_landkarte_nochmal;

  /// Nur das übrige Zeichen fehlt noch
  ///
  /// In de, this message translates to:
  /// **'Ein Zeichen ist übrig. Zieh es dahin, wo die Karte abgeschnitten ist.'**
  String get handgriff_landkarte_rest;

  /// Ein Stück Papier klemmt oben im Rahmen
  ///
  /// In de, this message translates to:
  /// **'Unter dem Rahmen klemmt etwas. Zieh es herunter.'**
  String get handgriff_landkarte_fetzen;

  /// Tipp bei der alten Karte
  ///
  /// In de, this message translates to:
  /// **'Dieses Zeichen gehört dorthin, wo es leuchtet.'**
  String get handgriff_landkarte_tipp;

  /// Mit der Schere einen Umriss ausschneiden
  ///
  /// In de, this message translates to:
  /// **'Schneid den Umriss aus, möglichst in einem Zug.'**
  String get handgriff_scherenschnitt_auftrag;

  /// Die Schere liegt am Anfang der Linie
  ///
  /// In de, this message translates to:
  /// **'Setz die Schere an, wo es leuchtet, und fahr mit ihr einmal herum.'**
  String get handgriff_scherenschnitt_los;

  /// Auf einem alten Foto die Plätze abzählen
  ///
  /// In de, this message translates to:
  /// **'Zähl von links, einen Platz nach dem anderen.'**
  String get handgriff_scherenschnitt_links;

  /// Die Schere liegt da und wartet
  ///
  /// In de, this message translates to:
  /// **'Nimm die Schere und führ sie an der Linie entlang.'**
  String get handgriff_scherenschnitt_ansetzen;

  /// Die Schere steckt mitten im Papier
  ///
  /// In de, this message translates to:
  /// **'Setz wieder an der Schere an und schneid weiter.'**
  String get handgriff_scherenschnitt_weiter;

  /// Der Finger hat die Schere losgelassen
  ///
  /// In de, this message translates to:
  /// **'Hier hast du abgesetzt. Das sieht man dem Papier an.'**
  String get handgriff_scherenschnitt_abgesetzt;

  /// Fertig, ohne abzusetzen
  ///
  /// In de, this message translates to:
  /// **'In einem Zug geschnitten. Kein einziges Absetzen.'**
  String get handgriff_scherenschnitt_glatt;

  /// Fertig, mit Kerben
  ///
  /// In de, this message translates to:
  /// **'Da ist es. Wo du abgesetzt hast, sieht man es am Rand.'**
  String get handgriff_scherenschnitt_kerben;

  /// Tipp beim Scherenschnitt
  ///
  /// In de, this message translates to:
  /// **'Die Schere zeigt, wohin es geht. Lass den Finger auf dem Papier.'**
  String get handgriff_scherenschnitt_tipp;

  /// Krapfen in einer Reihe, in einem ist Senf
  ///
  /// In de, this message translates to:
  /// **'Iss alle, nur nicht den mit dem Senf.'**
  String get handgriff_krapfen_auftrag;

  /// Erste Hilfe bei den Krapfen
  ///
  /// In de, this message translates to:
  /// **'Tipp einen Krapfen an, dann liegt er vor dir. Tipp noch einmal, und du beißt hinein.'**
  String get handgriff_krapfen_hilfe;

  /// Man tippt einen anderen Krapfen an, obwohl schon einer angebissen ist
  ///
  /// In de, this message translates to:
  /// **'Erst aufessen, was angebissen ist.'**
  String get handgriff_krapfen_erst;

  /// Tipp bei den Krapfen, einer leuchtet dabei
  ///
  /// In de, this message translates to:
  /// **'Den hier kannst du essen.'**
  String get handgriff_krapfen_tipp;

  /// Beim Zeitraffer steht der Film an einer Lücke, man wählt eine Hand
  ///
  /// In de, this message translates to:
  /// **'Wessen Hand war das?'**
  String get handgriff_zeitraffer_wer;

  /// Beim Zeitraffer läuft der Film weiter, wenn man an der Uhr dreht
  ///
  /// In de, this message translates to:
  /// **'Dreh an der Uhr.'**
  String get handgriff_zeitraffer_dreh;

  /// Erste Zeile beim Zeitraffer
  ///
  /// In de, this message translates to:
  /// **'Dreh an der Uhr und sieh zu, was am Tisch geschieht.'**
  String get handgriff_zeitraffer_hilfe;

  /// Falsche Hand gewählt
  ///
  /// In de, this message translates to:
  /// **'Diese Hand war noch nicht dran.'**
  String get handgriff_zeitraffer_frueh;

  /// Tipp beim Zeitraffer
  ///
  /// In de, this message translates to:
  /// **'Diese Hand war es.'**
  String get handgriff_zeitraffer_tipp;

  /// Auftrag an der Doppellupe
  ///
  /// In de, this message translates to:
  /// **'Leg links und rechts denselben Buchstaben unter das Glas.'**
  String get handgriff_doppellupe_auftrag;

  /// Unter der Doppellupe liegt links und rechts derselbe Buchstabe
  ///
  /// In de, this message translates to:
  /// **'Dieselbe Schrift? Schieb die Naht darüber.'**
  String get handgriff_doppellupe_frage;

  /// Letzte Aufgabe an der Doppellupe
  ///
  /// In de, this message translates to:
  /// **'Tipp die Zeile an, die alles verrät.'**
  String get handgriff_doppellupe_lies;

  /// Erste Zeile an der Doppellupe
  ///
  /// In de, this message translates to:
  /// **'Zieh die Blätter unter dem Glas, oder tipp unten einen Buchstaben an. Dann liegt er in der Mitte.'**
  String get handgriff_doppellupe_hilfe;

  /// Zwei ganz gewöhnliche Buchstaben richtig verglichen
  ///
  /// In de, this message translates to:
  /// **'Stimmt. Nur verrät dieser Buchstabe nichts.'**
  String get handgriff_doppellupe_gewoehnlich;

  /// Falsche Antwort an der Doppellupe
  ///
  /// In de, this message translates to:
  /// **'Schieb die Naht noch einmal darüber.'**
  String get handgriff_doppellupe_falsch;

  /// Falsche Zeile angetippt
  ///
  /// In de, this message translates to:
  /// **'Diese Zeile verrät nichts.'**
  String get handgriff_doppellupe_daneben;

  /// Taste an der Doppellupe, kurz
  ///
  /// In de, this message translates to:
  /// **'gleich'**
  String get handgriff_doppellupe_gleich;

  /// Taste an der Doppellupe, kurz
  ///
  /// In de, this message translates to:
  /// **'verschieden'**
  String get handgriff_doppellupe_anders;

  /// Auftrag, wenn man mit geschlossenen Augen sieht, wie es vorher war
  ///
  /// In de, this message translates to:
  /// **'Halte gedrückt, dann sind die Augen zu. Was ist anders?'**
  String get handgriff_augen_auftrag;

  /// Erste Zeile bei: Augen zu, wie war es vorher
  ///
  /// In de, this message translates to:
  /// **'Mit geschlossenen Augen siehst du, wie es vorher war. Kurz tippen heißt: Hier ist etwas anders.'**
  String get handgriff_augen_hilfe;

  /// Gefunden: Dieses Ding fehlt jetzt
  ///
  /// In de, this message translates to:
  /// **'Hier lag vorhin noch etwas.'**
  String get handgriff_augen_weg;

  /// Gefunden: Dieses Ding ist neu dazugekommen
  ///
  /// In de, this message translates to:
  /// **'Das lag vorhin noch nicht hier.'**
  String get handgriff_augen_neu;

  /// Angetippt, aber hier hat sich nichts geändert
  ///
  /// In de, this message translates to:
  /// **'Das war vorhin auch schon da.'**
  String get handgriff_augen_da;

  /// Eine leere Stelle angetippt
  ///
  /// In de, this message translates to:
  /// **'Hier war auch vorhin nichts.'**
  String get handgriff_augen_leer;

  /// Auftrag beim Kleben von Tonbändern
  ///
  /// In de, this message translates to:
  /// **'Kleb die Bänder zusammen. Was war zuerst?'**
  String get handgriff_klebelade_auftrag;

  /// Das Tonband liegt in der Klebelade
  ///
  /// In de, this message translates to:
  /// **'Zieh den gelben Strich in den Schlitz. Dann schneiden.'**
  String get handgriff_klebelade_zieh;

  /// Das Tonband liegt mit der falschen Seite nach oben
  ///
  /// In de, this message translates to:
  /// **'Dreh das Band um.'**
  String get handgriff_klebelade_dreh;

  /// Die beiden Enden des Tonbands liegen aneinander, darüber klebt ein Streifen
  ///
  /// In de, this message translates to:
  /// **'Reib den Klebestreifen fest.'**
  String get handgriff_klebelade_reib;

  /// Das geklebte Stück Tonband läuft auf die Spule
  ///
  /// In de, this message translates to:
  /// **'Es läuft. Hör kurz hinein.'**
  String get handgriff_klebelade_hoer;

  /// Erste Zeile beim Kleben von Tonbändern
  ///
  /// In de, this message translates to:
  /// **'An jeder Karte hängt ein Stück Tonband.'**
  String get handgriff_klebelade_hilfe;

  /// Das erste Tonband liegt in der Klebelade
  ///
  /// In de, this message translates to:
  /// **'Zieh am Band, bis der gelbe Strich im Schlitz liegt. Dann nimm die Klinge.'**
  String get handgriff_klebelade_strich;

  /// Das Tonband liegt mit der falschen Seite nach oben
  ///
  /// In de, this message translates to:
  /// **'Die glänzende Seite liegt oben. Tipp das Band an, dann dreht es sich um.'**
  String get handgriff_klebelade_verkehrt;

  /// Ein altes Tonband darf man nur langsam ziehen
  ///
  /// In de, this message translates to:
  /// **'Langsam. Dieses Band ist alt.'**
  String get handgriff_klebelade_zart;

  /// Zu früh geschnitten
  ///
  /// In de, this message translates to:
  /// **'Halt. Der gelbe Strich liegt noch nicht im Schlitz.'**
  String get handgriff_klebelade_daneben;

  /// Das Tonband ist geschnitten und muss geklebt werden
  ///
  /// In de, this message translates to:
  /// **'Jetzt reib über den Klebestreifen, bis er glatt ist.'**
  String get handgriff_klebelade_reiben;

  /// Falsche Karte genommen
  ///
  /// In de, this message translates to:
  /// **'Davor kommt noch etwas anderes.'**
  String get handgriff_klebelade_frueh;

  /// Tipp beim Kleben von Tonbändern
  ///
  /// In de, this message translates to:
  /// **'Diese Karte ist als Nächste dran.'**
  String get handgriff_klebelade_tipp;

  /// No description provided for @unruh_titel.
  ///
  /// In de, this message translates to:
  /// **'Das Haus Unruh'**
  String get unruh_titel;

  /// No description provided for @unruh_unter.
  ///
  /// In de, this message translates to:
  /// **'Einer steht vor dem Schrank, der andere hat das Handbuch. Redet miteinander, bevor die Uhr abläuft.'**
  String get unruh_unter;

  /// No description provided for @unruh_unter_jeder.
  ///
  /// In de, this message translates to:
  /// **'Zwei bis acht, jeder am eigenen Gerät'**
  String get unruh_unter_jeder;

  /// No description provided for @unruh_hin.
  ///
  /// In de, this message translates to:
  /// **'Ins Haus Unruh'**
  String get unruh_hin;

  /// No description provided for @unruh_jeder_text.
  ///
  /// In de, this message translates to:
  /// **'Eine Person steht vor einem verschlossenen Schrank, die anderen haben das Handbuch dazu. Keiner sieht, was der andere sieht.'**
  String get unruh_jeder_text;

  /// No description provided for @unruh_schnur.
  ///
  /// In de, this message translates to:
  /// **'Schnur {nr}, {farbe}'**
  String unruh_schnur(int nr, String farbe);

  /// No description provided for @unruh_schnuere.
  ///
  /// In de, this message translates to:
  /// **'{n} Schnüre'**
  String unruh_schnuere(int n);

  /// No description provided for @unruh_schublade.
  ///
  /// In de, this message translates to:
  /// **'Schublade {stelle}, Nummer {nummer}'**
  String unruh_schublade(int stelle, int nummer);

  /// No description provided for @unruh_papagei_sagt.
  ///
  /// In de, this message translates to:
  /// **'Der Papagei sagt: {wort}'**
  String unruh_papagei_sagt(String wort);

  /// No description provided for @unruh_papagei_erst.
  ///
  /// In de, this message translates to:
  /// **'Was sagt der Papagei?'**
  String get unruh_papagei_erst;

  /// No description provided for @unruh_papagei_platz.
  ///
  /// In de, this message translates to:
  /// **'Er sagt „{wort}“. Lasst euch vorlesen, was {platz} hängt.'**
  String unruh_papagei_platz(String wort, String platz);

  /// No description provided for @unruh_papagei_dann.
  ///
  /// In de, this message translates to:
  /// **'Was steht auf dem Schild?'**
  String get unruh_papagei_dann;

  /// No description provided for @unruh_papagei_reihe.
  ///
  /// In de, this message translates to:
  /// **'Zu „{wort}“ gehört diese Reihe. Das erste Wort, das im Käfig hängt, wird gedrückt.'**
  String unruh_papagei_reihe(String wort);

  /// No description provided for @unruh_fenster.
  ///
  /// In de, this message translates to:
  /// **'Bild im Fenster, und bei welcher Ziffer ihr loslasst'**
  String get unruh_fenster;

  /// No description provided for @unruh_lade_platz.
  ///
  /// In de, this message translates to:
  /// **'die Schublade an Platz {n}'**
  String unruh_lade_platz(int n);

  /// No description provided for @unruh_lade_nummer.
  ///
  /// In de, this message translates to:
  /// **'die Schublade mit der Nummer {n}'**
  String unruh_lade_nummer(int n);

  /// No description provided for @unruh_lade_platz_wie.
  ///
  /// In de, this message translates to:
  /// **'der gleiche Platz wie in Runde {n}'**
  String unruh_lade_platz_wie(int n);

  /// No description provided for @unruh_lade_nummer_wie.
  ///
  /// In de, this message translates to:
  /// **'die gleiche Nummer wie in Runde {n}'**
  String unruh_lade_nummer_wie(int n);

  /// No description provided for @unruh_zug.
  ///
  /// In de, this message translates to:
  /// **'Runde {n}'**
  String unruh_zug(int n);

  /// No description provided for @unruh_zeigt.
  ///
  /// In de, this message translates to:
  /// **'Zeigt sie {n}'**
  String unruh_zeigt(int n);

  /// No description provided for @unruh_merk_platz.
  ///
  /// In de, this message translates to:
  /// **'Zum Merken: Platz'**
  String get unruh_merk_platz;

  /// No description provided for @unruh_merk_nummer.
  ///
  /// In de, this message translates to:
  /// **'Zum Merken: Nummer'**
  String get unruh_merk_nummer;

  /// No description provided for @unruh_feld.
  ///
  /// In de, this message translates to:
  /// **'Reihe {reihe}, Spalte {spalte}'**
  String unruh_feld(int reihe, int spalte);

  /// No description provided for @unruh_maus_feld.
  ///
  /// In de, this message translates to:
  /// **'Reißnägel: {a} und {b}. Die Maus: {maus}. Der Käse: {kaese}.'**
  String unruh_maus_feld(String a, String b, String maus, String kaese);

  /// No description provided for @unruh_plan.
  ///
  /// In de, this message translates to:
  /// **'Plan {n}, Reißnägel: {a} und {b}'**
  String unruh_plan(int n, String a, String b);

  /// No description provided for @unruh_schloss.
  ///
  /// In de, this message translates to:
  /// **'Schlüsselloch, oben: {griff}, Zacken von oben: {a}, {b}, {c}'**
  String unruh_schloss(String griff, String a, String b, String c);

  /// No description provided for @unruh_schluessel.
  ///
  /// In de, this message translates to:
  /// **'Schlüssel, Griff: {griff}, Zacken von oben: {a}, {b}, {c}'**
  String unruh_schluessel(String griff, String a, String b, String c);

  /// No description provided for @unruh_rohr_leer.
  ///
  /// In de, this message translates to:
  /// **'Das Rohr ist leer.'**
  String get unruh_rohr_leer;

  /// No description provided for @unruh_rohr_falsch.
  ///
  /// In de, this message translates to:
  /// **'Der passte nicht. Beschreib das Loch genauer.'**
  String get unruh_rohr_falsch;

  /// No description provided for @unruh_rohr_los.
  ///
  /// In de, this message translates to:
  /// **'Ab in die Rohrpost'**
  String get unruh_rohr_los;

  /// No description provided for @unruh_rohr_passt.
  ///
  /// In de, this message translates to:
  /// **'Er passt!'**
  String get unruh_rohr_passt;

  /// No description provided for @unruh_rohr_zurueck.
  ///
  /// In de, this message translates to:
  /// **'Der letzte Schlüssel kam zurück. Fragt noch einmal nach den Zacken.'**
  String get unruh_rohr_zurueck;

  /// No description provided for @unruh_lampe_an.
  ///
  /// In de, this message translates to:
  /// **'Lampe {n} leuchtet'**
  String unruh_lampe_an(int n);

  /// No description provided for @unruh_lampe_aus.
  ///
  /// In de, this message translates to:
  /// **'Lampe {n} ist aus'**
  String unruh_lampe_aus(int n);

  /// No description provided for @unruh_hebel.
  ///
  /// In de, this message translates to:
  /// **'Hebel {n}'**
  String unruh_hebel(int n);

  /// No description provided for @unruh_zweiter_hebel.
  ///
  /// In de, this message translates to:
  /// **'Der zweite Hebel'**
  String get unruh_zweiter_hebel;

  /// No description provided for @unruh_hebel_zugleich.
  ///
  /// In de, this message translates to:
  /// **'Zugleich! Genau so.'**
  String get unruh_hebel_zugleich;

  /// No description provided for @unruh_hebel_wartet.
  ///
  /// In de, this message translates to:
  /// **'Dein Hebel ist unten. Jetzt fehlt der andere.'**
  String get unruh_hebel_wartet;

  /// No description provided for @unruh_hebel_drueben.
  ///
  /// In de, this message translates to:
  /// **'Drüben ist schon gezogen!'**
  String get unruh_hebel_drueben;

  /// No description provided for @unruh_hebel_daneben.
  ///
  /// In de, this message translates to:
  /// **'{s} Sekunden daneben. Zählt laut bis drei.'**
  String unruh_hebel_daneben(String s);

  /// No description provided for @unruh_kachel.
  ///
  /// In de, this message translates to:
  /// **'Kachel {n}, {d} Vierteldrehungen'**
  String unruh_kachel(int n, int d);

  /// No description provided for @unruh_rahmen_zu.
  ///
  /// In de, this message translates to:
  /// **'Rahmen schließen'**
  String get unruh_rahmen_zu;

  /// No description provided for @unruh_lied.
  ///
  /// In de, this message translates to:
  /// **'Das Lied: {toene}. Eins ist tief, vier ist hoch.'**
  String unruh_lied(String toene);

  /// No description provided for @unruh_kurbel.
  ///
  /// In de, this message translates to:
  /// **'Kurbel'**
  String get unruh_kurbel;

  /// No description provided for @unruh_stellen.
  ///
  /// In de, this message translates to:
  /// **'Uhr stellen'**
  String get unruh_stellen;

  /// No description provided for @unruh_knopf.
  ///
  /// In de, this message translates to:
  /// **'Knopf, {farbe}, darauf steht „{wort}“'**
  String unruh_knopf(String farbe, String wort);

  /// No description provided for @unruh_knopf_tasten.
  ///
  /// In de, this message translates to:
  /// **'Eingabetaste drückt, noch einmal lässt los.'**
  String get unruh_knopf_tasten;

  /// No description provided for @unruh_hoch.
  ///
  /// In de, this message translates to:
  /// **'Nach oben'**
  String get unruh_hoch;

  /// No description provided for @unruh_rechts.
  ///
  /// In de, this message translates to:
  /// **'Nach rechts'**
  String get unruh_rechts;

  /// No description provided for @unruh_runter.
  ///
  /// In de, this message translates to:
  /// **'Nach unten'**
  String get unruh_runter;

  /// No description provided for @unruh_links.
  ///
  /// In de, this message translates to:
  /// **'Nach links'**
  String get unruh_links;

  /// No description provided for @unruh_krone.
  ///
  /// In de, this message translates to:
  /// **'Auf dem Schrank sitzt {tier}. Brennende Kerzen: {kerzen} von 4. Nummer am Schrank: {schild}.'**
  String unruh_krone(String tier, int kerzen, int schild);

  /// No description provided for @unruh_uhr.
  ///
  /// In de, this message translates to:
  /// **'Noch {zeit}'**
  String unruh_uhr(String zeit);

  /// No description provided for @unruh_fehler.
  ///
  /// In de, this message translates to:
  /// **'Fehler: {n} von {von}'**
  String unruh_fehler(int n, int von);

  /// No description provided for @unruh_tage.
  ///
  /// In de, this message translates to:
  /// **'So geht die Uhr an jedem Wochentag'**
  String get unruh_tage;

  /// No description provided for @unruh_uhr_stimmt.
  ///
  /// In de, this message translates to:
  /// **'geht richtig'**
  String get unruh_uhr_stimmt;

  /// No description provided for @unruh_uhr_dazu.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{eine Stunde dazu} other{{n} Stunden dazu}}'**
  String unruh_uhr_dazu(int n);

  /// No description provided for @unruh_uhr_weg.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{eine Stunde weniger} other{{n} Stunden weniger}}'**
  String unruh_uhr_weg(int n);

  /// No description provided for @unruh_falsch.
  ///
  /// In de, this message translates to:
  /// **'Das war falsch. Jetzt geht die Uhr schneller.'**
  String get unruh_falsch;

  /// No description provided for @unruh_falsch_drueben.
  ///
  /// In de, this message translates to:
  /// **'Drüben rappelt es. Das war falsch.'**
  String get unruh_falsch_drueben;

  /// No description provided for @unruh_fach_offen.
  ///
  /// In de, this message translates to:
  /// **'Offen: {titel}'**
  String unruh_fach_offen(String titel);

  /// No description provided for @unruh_licht_aus.
  ///
  /// In de, this message translates to:
  /// **'Das Licht ist aus! Leuchte mit dem Finger.'**
  String get unruh_licht_aus;

  /// No description provided for @unruh_wind.
  ///
  /// In de, this message translates to:
  /// **'Ein Windstoß blättert im Handbuch!'**
  String get unruh_wind;

  /// No description provided for @unruh_liest.
  ///
  /// In de, this message translates to:
  /// **'Die Seite dazu hat {name}.'**
  String unruh_liest(String name);

  /// No description provided for @unruh_zum_buch.
  ///
  /// In de, this message translates to:
  /// **'Hinüber zum Handbuch'**
  String get unruh_zum_buch;

  /// No description provided for @unruh_zum_schrank.
  ///
  /// In de, this message translates to:
  /// **'Zurück zum Schrank'**
  String get unruh_zum_schrank;

  /// No description provided for @unruh_handbuch.
  ///
  /// In de, this message translates to:
  /// **'Das Handbuch'**
  String get unruh_handbuch;

  /// No description provided for @unruh_seite_bei.
  ///
  /// In de, this message translates to:
  /// **'{titel}, liegt bei {name}'**
  String unruh_seite_bei(String titel, String name);

  /// No description provided for @unruh_seite_weg.
  ///
  /// In de, this message translates to:
  /// **'Diese Seite hat {name}. Das Buch ist beim Streit auseinandergefallen.'**
  String unruh_seite_weg(String name);

  /// No description provided for @unruh_frische.
  ///
  /// In de, this message translates to:
  /// **'Frische Schränke'**
  String get unruh_frische;

  /// No description provided for @unruh_frische_text.
  ///
  /// In de, this message translates to:
  /// **'Jedes Mal ein anderer Schrank, und auch im Handbuch stehen jedes Mal neue Regeln.'**
  String get unruh_frische_text;

  /// No description provided for @unruh_stufe1.
  ///
  /// In de, this message translates to:
  /// **'Leicht'**
  String get unruh_stufe1;

  /// No description provided for @unruh_stufe2.
  ///
  /// In de, this message translates to:
  /// **'Mittel'**
  String get unruh_stufe2;

  /// No description provided for @unruh_stufe3.
  ///
  /// In de, this message translates to:
  /// **'Schwer'**
  String get unruh_stufe3;

  /// No description provided for @unruh_stufe4.
  ///
  /// In de, this message translates to:
  /// **'Verrückt'**
  String get unruh_stufe4;

  /// No description provided for @unruh_frisch.
  ///
  /// In de, this message translates to:
  /// **'Frischer Schrank: {stufe}'**
  String unruh_frisch(String stufe);

  /// No description provided for @unruh_tag.
  ///
  /// In de, this message translates to:
  /// **'Der Schrank von heute'**
  String get unruh_tag;

  /// No description provided for @unruh_tag_offen.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{Der Schrank von heute: ein Stern} other{Der Schrank von heute: {n} Sterne}}'**
  String unruh_tag_offen(int n);

  /// No description provided for @unruh_schrank_nr.
  ///
  /// In de, this message translates to:
  /// **'Schrank {n}'**
  String unruh_schrank_nr(int n);

  /// No description provided for @unruh_schrank_zu.
  ///
  /// In de, this message translates to:
  /// **'Schrank {n}, noch unter dem Tuch'**
  String unruh_schrank_zu(int n);

  /// No description provided for @unruh_anselm.
  ///
  /// In de, this message translates to:
  /// **'Anselm schreibt'**
  String get unruh_anselm;

  /// No description provided for @unruh_wilhelmine.
  ///
  /// In de, this message translates to:
  /// **'Wilhelmine schreibt'**
  String get unruh_wilhelmine;

  /// No description provided for @unruh_fehlt_anselm.
  ///
  /// In de, this message translates to:
  /// **'Anselms Hälfte liest, wer vor dem Schrank steht.'**
  String get unruh_fehlt_anselm;

  /// No description provided for @unruh_fehlt_wilhelmine.
  ///
  /// In de, this message translates to:
  /// **'Wilhelmines Hälfte liest, wer das Handbuch hat.'**
  String get unruh_fehlt_wilhelmine;

  /// No description provided for @unruh_briefe.
  ///
  /// In de, this message translates to:
  /// **'Die Briefe'**
  String get unruh_briefe;

  /// No description provided for @unruh_briefe_text.
  ///
  /// In de, this message translates to:
  /// **'{n} von {von} Hälften gelesen'**
  String unruh_briefe_text(int n, int von);

  /// No description provided for @unruh_briefe_leer.
  ///
  /// In de, this message translates to:
  /// **'Noch kein Schrank ist offen. In jedem liegen zwei halbe Briefe.'**
  String get unruh_briefe_leer;

  /// No description provided for @unruh_pflaume.
  ///
  /// In de, this message translates to:
  /// **'Wer hat vor vierzig Jahren die letzte Pflaume gegessen?'**
  String get unruh_pflaume;

  /// No description provided for @unruh_offen.
  ///
  /// In de, this message translates to:
  /// **'Offen!'**
  String get unruh_offen;

  /// No description provided for @unruh_klemmt.
  ///
  /// In de, this message translates to:
  /// **'Verklemmt'**
  String get unruh_klemmt;

  /// No description provided for @unruh_zeit_um.
  ///
  /// In de, this message translates to:
  /// **'Zeit um'**
  String get unruh_zeit_um;

  /// No description provided for @unruh_rest.
  ///
  /// In de, this message translates to:
  /// **'Noch {zeit} auf der Uhr'**
  String unruh_rest(String zeit);

  /// No description provided for @unruh_offene_faecher.
  ///
  /// In de, this message translates to:
  /// **'{n} von {von} Fächern offen'**
  String unruh_offene_faecher(int n, int von);

  /// No description provided for @unruh_fehlerzahl.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =0{Kein Fehler} =1{Ein Fehler} other{{n} Fehler}}'**
  String unruh_fehlerzahl(int n);

  /// No description provided for @unruh_umdrehen.
  ///
  /// In de, this message translates to:
  /// **'Die andere Hälfte vorlesen lassen'**
  String get unruh_umdrehen;

  /// No description provided for @unruh_erzaehlt.
  ///
  /// In de, this message translates to:
  /// **'Die andere Hälfte liest gerade {name}. Erzählt sie euch.'**
  String unruh_erzaehlt(String name);

  /// No description provided for @unruh_tipp.
  ///
  /// In de, this message translates to:
  /// **'Beschreibt zuerst alles, bevor jemand etwas anfasst. Der Schrank ist beim nächsten Mal ein anderer, die Regeln bleiben gleich.'**
  String get unruh_tipp;

  /// No description provided for @unruh_erster.
  ///
  /// In de, this message translates to:
  /// **'Zum ersten Schrank'**
  String get unruh_erster;

  /// No description provided for @unruh_weiter.
  ///
  /// In de, this message translates to:
  /// **'Weiter mit Schrank {n}'**
  String unruh_weiter(int n);

  /// No description provided for @unruh_buch_auf.
  ///
  /// In de, this message translates to:
  /// **'Handbuch aufschlagen'**
  String get unruh_buch_auf;

  /// No description provided for @unruh_zum_haus.
  ///
  /// In de, this message translates to:
  /// **'Zurück ins Haus'**
  String get unruh_zum_haus;

  /// No description provided for @unruh_wahl_text.
  ///
  /// In de, this message translates to:
  /// **'Wer hat das Handbuch?'**
  String get unruh_wahl_text;

  /// No description provided for @unruh_weg_runde.
  ///
  /// In de, this message translates to:
  /// **'Zusammen, jeder am eigenen Gerät'**
  String get unruh_weg_runde;

  /// No description provided for @unruh_weg_runde_text.
  ///
  /// In de, this message translates to:
  /// **'Zwei bis acht Leute, verbunden über einen Code. Ab vier auch in zwei Mannschaften um die Wette.'**
  String get unruh_weg_runde_text;

  /// No description provided for @unruh_weg_zweites.
  ///
  /// In de, this message translates to:
  /// **'Handbuch auf einem zweiten Gerät oder auf Papier'**
  String get unruh_weg_zweites;

  /// No description provided for @unruh_weg_zweites_text.
  ///
  /// In de, this message translates to:
  /// **'Ohne Verbindung und ohne Internet, zum Beispiel im Zug oder am Küchentisch.'**
  String get unruh_weg_zweites_text;

  /// No description provided for @unruh_weg_allein.
  ///
  /// In de, this message translates to:
  /// **'Allein'**
  String get unruh_weg_allein;

  /// No description provided for @unruh_weg_allein_text.
  ///
  /// In de, this message translates to:
  /// **'Du läufst zwischen Schrank und Handbuch hin und her und musst dir alles merken.'**
  String get unruh_weg_allein_text;

  /// No description provided for @unruh_zeile.
  ///
  /// In de, this message translates to:
  /// **'{faecher, plural, =1{Ein Fach} other{{faecher} Fächer}}, {zeit} auf der Uhr, nach {fehler} Fehlern ist er zu.'**
  String unruh_zeile(int faecher, String zeit, int fehler);

  /// No description provided for @unruh_los.
  ///
  /// In de, this message translates to:
  /// **'Uhr aufziehen'**
  String get unruh_los;

  /// No description provided for @unruh_allein_1.
  ///
  /// In de, this message translates to:
  /// **'Sieh dir am Schrank ein Fach genau an.'**
  String get unruh_allein_1;

  /// No description provided for @unruh_allein_2.
  ///
  /// In de, this message translates to:
  /// **'Geh hinüber und such im Handbuch die Regel dazu. Den Schrank siehst du dort nicht.'**
  String get unruh_allein_2;

  /// No description provided for @unruh_allein_3.
  ///
  /// In de, this message translates to:
  /// **'Geh zurück und tu, was dort stand. Die Uhr läuft weiter.'**
  String get unruh_allein_3;

  /// No description provided for @unruh_zweites_text.
  ///
  /// In de, this message translates to:
  /// **'Auf dem zweiten Gerät das Haus Unruh öffnen, „Handbuch aufschlagen“ antippen und diese Auflage eintippen. Oder den Code abfotografieren.'**
  String get unruh_zweites_text;

  /// No description provided for @unruh_auflage.
  ///
  /// In de, this message translates to:
  /// **'Auflage'**
  String get unruh_auflage;

  /// No description provided for @unruh_qr.
  ///
  /// In de, this message translates to:
  /// **'QR-Code zum Handbuch, Auflage {n}'**
  String unruh_qr(int n);

  /// No description provided for @unruh_naechster.
  ///
  /// In de, this message translates to:
  /// **'Nächster Schrank'**
  String get unruh_naechster;

  /// No description provided for @unruh_nochmal.
  ///
  /// In de, this message translates to:
  /// **'Noch einmal'**
  String get unruh_nochmal;

  /// No description provided for @unruh_weg.
  ///
  /// In de, this message translates to:
  /// **'Den Schrank stehen lassen?'**
  String get unruh_weg;

  /// No description provided for @unruh_weg_text.
  ///
  /// In de, this message translates to:
  /// **'Die Uhr hält an, und er fängt beim nächsten Mal von vorn an.'**
  String get unruh_weg_text;

  /// No description provided for @unruh_weg_text_runde.
  ///
  /// In de, this message translates to:
  /// **'Die anderen spielen dann ohne dich weiter.'**
  String get unruh_weg_text_runde;

  /// No description provided for @unruh_weg_ja.
  ///
  /// In de, this message translates to:
  /// **'Gehen'**
  String get unruh_weg_ja;

  /// No description provided for @unruh_weg_nein.
  ///
  /// In de, this message translates to:
  /// **'Bleiben'**
  String get unruh_weg_nein;

  /// No description provided for @unruh_ruf_moment.
  ///
  /// In de, this message translates to:
  /// **'Moment!'**
  String get unruh_ruf_moment;

  /// No description provided for @unruh_ruf_langsam.
  ///
  /// In de, this message translates to:
  /// **'Langsamer!'**
  String get unruh_ruf_langsam;

  /// No description provided for @unruh_ruf_nochmal.
  ///
  /// In de, this message translates to:
  /// **'Noch mal, bitte'**
  String get unruh_ruf_nochmal;

  /// No description provided for @unruh_ruf_habs.
  ///
  /// In de, this message translates to:
  /// **'Ich hab es!'**
  String get unruh_ruf_habs;

  /// No description provided for @unruh_ruf_ja.
  ///
  /// In de, this message translates to:
  /// **'Ja!'**
  String get unruh_ruf_ja;

  /// No description provided for @unruh_ruf_nein.
  ///
  /// In de, this message translates to:
  /// **'Nein!'**
  String get unruh_ruf_nein;

  /// No description provided for @unruh_ruf_hoppla.
  ///
  /// In de, this message translates to:
  /// **'Hoppla.'**
  String get unruh_ruf_hoppla;

  /// No description provided for @unruh_ruht.
  ///
  /// In de, this message translates to:
  /// **'Es fehlt noch jemand'**
  String get unruh_ruht;

  /// No description provided for @unruh_ruht_text.
  ///
  /// In de, this message translates to:
  /// **'Für den Schrank und das Handbuch braucht es mindestens zwei Leute.'**
  String get unruh_ruht_text;

  /// No description provided for @unruh_aussuchen.
  ///
  /// In de, this message translates to:
  /// **'Such einen Schrank aus. Reihum steht jemand anderes davor.'**
  String get unruh_aussuchen;

  /// No description provided for @unruh_sucht.
  ///
  /// In de, this message translates to:
  /// **'{name} sucht den Schrank aus.'**
  String unruh_sucht(String name);

  /// No description provided for @unruh_so_1.
  ///
  /// In de, this message translates to:
  /// **'Eine Person steht vor dem Schrank, die anderen haben das Handbuch.'**
  String get unruh_so_1;

  /// No description provided for @unruh_so_2.
  ///
  /// In de, this message translates to:
  /// **'Schaut einander nicht auf den Bildschirm. Redet!'**
  String get unruh_so_2;

  /// No description provided for @unruh_so_3.
  ///
  /// In de, this message translates to:
  /// **'Jeder Fehler macht die Uhr schneller. Zu viele, und der Schrank klemmt.'**
  String get unruh_so_3;

  /// No description provided for @unruh_schrank_1.
  ///
  /// In de, this message translates to:
  /// **'Du siehst gleich ein Fach nach dem anderen. Beschreib, was du siehst.'**
  String get unruh_schrank_1;

  /// No description provided for @unruh_buch_1.
  ///
  /// In de, this message translates to:
  /// **'Du hast gleich die Regeln vor dir. Frag nach allem, was darin vorkommt.'**
  String get unruh_buch_1;

  /// No description provided for @unruh_du_schrank.
  ///
  /// In de, this message translates to:
  /// **'Du stehst vor dem Schrank'**
  String get unruh_du_schrank;

  /// No description provided for @unruh_du_buch.
  ///
  /// In de, this message translates to:
  /// **'Du hast das Handbuch'**
  String get unruh_du_buch;

  /// No description provided for @unruh_am_schrank.
  ///
  /// In de, this message translates to:
  /// **'Der Schrank'**
  String get unruh_am_schrank;

  /// No description provided for @unruh_am_schrank_text.
  ///
  /// In de, this message translates to:
  /// **'Beschreibt und fasst an.'**
  String get unruh_am_schrank_text;

  /// No description provided for @unruh_am_buch_text.
  ///
  /// In de, this message translates to:
  /// **'Fragt und sagt, was zu tun ist.'**
  String get unruh_am_buch_text;

  /// No description provided for @unruh_am_buch_viele.
  ///
  /// In de, this message translates to:
  /// **'Jeder hat andere Seiten.'**
  String get unruh_am_buch_viele;

  /// No description provided for @unruh_bereit.
  ///
  /// In de, this message translates to:
  /// **'Ich bin bereit'**
  String get unruh_bereit;

  /// No description provided for @unruh_warte.
  ///
  /// In de, this message translates to:
  /// **'Warten auf die anderen'**
  String get unruh_warte;

  /// No description provided for @unruh_ich_schrank.
  ///
  /// In de, this message translates to:
  /// **'Lieber ich vor den Schrank'**
  String get unruh_ich_schrank;

  /// No description provided for @unruh_buch_text.
  ///
  /// In de, this message translates to:
  /// **'Für die Person im anderen Zimmer. Die Nummer der Auflage steht am Schrank.'**
  String get unruh_buch_text;

  /// No description provided for @unruh_buch_hinweis.
  ///
  /// In de, this message translates to:
  /// **'Dieses Gerät braucht dafür kein Internet. Dieselbe Nummer ergibt immer dieselben Regeln.'**
  String get unruh_buch_hinweis;

  /// No description provided for @unruh_plakat_zeile.
  ///
  /// In de, this message translates to:
  /// **'Zwei Geschwister, zwei Zimmer, eine Wand. Du siehst den Schrank, dein Gegenüber das Handbuch, und die Uhr läuft.'**
  String get unruh_plakat_zeile;

  /// No description provided for @unruh_marke.
  ///
  /// In de, this message translates to:
  /// **'Für zwei, die gut reden können'**
  String get unruh_marke;

  /// No description provided for @unruh_plakat_stand.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{1 von 24 Schränken offen} other{{n} von 24 Schränken offen}}'**
  String unruh_plakat_stand(int n);

  /// No description provided for @unruh_rohr_waehle.
  ///
  /// In de, this message translates to:
  /// **'Tippt den Schlüssel an, der passt.'**
  String get unruh_rohr_waehle;

  /// No description provided for @zeitung_schein_schrank.
  ///
  /// In de, this message translates to:
  /// **'Einer beschreibt, einer hat das Handbuch'**
  String get zeitung_schein_schrank;

  /// No description provided for @unruh_taste_auf.
  ///
  /// In de, this message translates to:
  /// **'Bild ↑'**
  String get unruh_taste_auf;

  /// No description provided for @unruh_taste_ab.
  ///
  /// In de, this message translates to:
  /// **'Bild ↓'**
  String get unruh_taste_ab;

  /// No description provided for @unruh_taste_seite.
  ///
  /// In de, this message translates to:
  /// **'blättern'**
  String get unruh_taste_seite;

  /// No description provided for @unruh_taste_fach.
  ///
  /// In de, this message translates to:
  /// **'anderes Fach'**
  String get unruh_taste_fach;

  /// No description provided for @unruh_taste_zimmer.
  ///
  /// In de, this message translates to:
  /// **'anderes Zimmer'**
  String get unruh_taste_zimmer;

  /// No description provided for @unruh_druck_knopf.
  ///
  /// In de, this message translates to:
  /// **'Handbuch ausdrucken'**
  String get unruh_druck_knopf;

  /// No description provided for @unruh_druck_name.
  ///
  /// In de, this message translates to:
  /// **'Handbuch, Auflage {n}'**
  String unruh_druck_name(int n);

  /// No description provided for @unruh_druck_oder.
  ///
  /// In de, this message translates to:
  /// **'Kein zweites Gerät zur Hand? Das Handbuch gibt es auch auf Papier.'**
  String get unruh_druck_oder;

  /// No description provided for @unruh_druck_von.
  ///
  /// In de, this message translates to:
  /// **'geführt von Wilhelmine Unruh, und zwar gewissenhaft'**
  String get unruh_druck_von;

  /// No description provided for @unruh_druck_haus.
  ///
  /// In de, this message translates to:
  /// **'Passt zu den Schränken {von} bis {bis}'**
  String unruh_druck_haus(int von, int bis);

  /// No description provided for @unruh_druck_1.
  ///
  /// In de, this message translates to:
  /// **'Die Nummer vorn muss dieselbe sein wie die am Schrank. Sonst stimmt hier kein einziges Wort.'**
  String get unruh_druck_1;

  /// No description provided for @unruh_druck_2.
  ///
  /// In de, this message translates to:
  /// **'Wer dieses Heft hat, sieht den Schrank nicht. Setzt euch Rücken an Rücken oder geht in zwei Zimmer.'**
  String get unruh_druck_2;

  /// No description provided for @unruh_druck_3.
  ///
  /// In de, this message translates to:
  /// **'Zu mehreren nimmt sich jeder ein paar Seiten. Beim Streit ist das Buch ohnehin auseinandergefallen.'**
  String get unruh_druck_3;

  /// No description provided for @unruh_druck_platz.
  ///
  /// In de, this message translates to:
  /// **'Sucht das Wort, das er sagt. Lasst euch das Schild vorlesen, das an der roten Stelle hängt.'**
  String get unruh_druck_platz;

  /// No description provided for @unruh_druck_reihe.
  ///
  /// In de, this message translates to:
  /// **'Links steht das vorgelesene Schild. Das erste Wort der Reihe, das im Käfig hängt, wird gedrückt.'**
  String get unruh_druck_reihe;

  /// No description provided for @unruh_druck_seite.
  ///
  /// In de, this message translates to:
  /// **'Seite {n}'**
  String unruh_druck_seite(int n);

  /// No description provided for @unruh_leute_anselm.
  ///
  /// In de, this message translates to:
  /// **'Anselms Leute'**
  String get unruh_leute_anselm;

  /// No description provided for @unruh_leute_wilhelmine.
  ///
  /// In de, this message translates to:
  /// **'Wilhelmines Leute'**
  String get unruh_leute_wilhelmine;

  /// No description provided for @unruh_zusammen.
  ///
  /// In de, this message translates to:
  /// **'Alle zusammen'**
  String get unruh_zusammen;

  /// No description provided for @unruh_zwei_mannschaften.
  ///
  /// In de, this message translates to:
  /// **'Zwei Mannschaften'**
  String get unruh_zwei_mannschaften;

  /// No description provided for @unruh_mannschaften_text.
  ///
  /// In de, this message translates to:
  /// **'Zwei gleiche Schränke, zwei Mannschaften. Wer zuerst offen hat, gewinnt.'**
  String get unruh_mannschaften_text;

  /// No description provided for @unruh_mischen.
  ///
  /// In de, this message translates to:
  /// **'Neu mischen'**
  String get unruh_mischen;

  /// No description provided for @unruh_tausche.
  ///
  /// In de, this message translates to:
  /// **'Wer soll mit {name} tauschen?'**
  String unruh_tausche(String name);

  /// No description provided for @unruh_tauschen_so.
  ///
  /// In de, this message translates to:
  /// **'Zum Tauschen zwei Köpfe antippen.'**
  String get unruh_tauschen_so;

  /// No description provided for @unruh_steht_vorn.
  ///
  /// In de, this message translates to:
  /// **'am Schrank'**
  String get unruh_steht_vorn;

  /// No description provided for @unruh_wette_regel.
  ///
  /// In de, this message translates to:
  /// **'Nebenan steht derselbe Schrank. Jedes Fach, das ihr öffnet, macht drüben Ärger.'**
  String get unruh_wette_regel;

  /// No description provided for @unruh_gegen.
  ///
  /// In de, this message translates to:
  /// **'Gegen {name}'**
  String unruh_gegen(String name);

  /// No description provided for @unruh_gegner_fach.
  ///
  /// In de, this message translates to:
  /// **'{name}: {n} von {von} offen!'**
  String unruh_gegner_fach(String name, int n, int von);

  /// No description provided for @unruh_gegner_zu.
  ///
  /// In de, this message translates to:
  /// **'{name}: Der Schrank klemmt!'**
  String unruh_gegner_zu(String name);

  /// No description provided for @unruh_noch_nicht_da.
  ///
  /// In de, this message translates to:
  /// **'macht sich bereit'**
  String get unruh_noch_nicht_da;

  /// No description provided for @unruh_klemmt_kurz.
  ///
  /// In de, this message translates to:
  /// **'verklemmt'**
  String get unruh_klemmt_kurz;

  /// No description provided for @unruh_warten_andere.
  ///
  /// In de, this message translates to:
  /// **'Eurer ist zu. Drückt den anderen die Daumen, oder lieber nicht.'**
  String get unruh_warten_andere;

  /// No description provided for @unruh_zusehen.
  ///
  /// In de, this message translates to:
  /// **'Beide Mannschaften sind voll. Beim nächsten Schrank bist du dabei.'**
  String get unruh_zusehen;

  /// No description provided for @unruh_schneller.
  ///
  /// In de, this message translates to:
  /// **'Ihr wart schneller!'**
  String get unruh_schneller;

  /// No description provided for @unruh_langsamer.
  ///
  /// In de, this message translates to:
  /// **'Die anderen waren schneller'**
  String get unruh_langsamer;

  /// No description provided for @unruh_beide_zu.
  ///
  /// In de, this message translates to:
  /// **'Beide Schränke sind zu'**
  String get unruh_beide_zu;

  /// No description provided for @unruh_revanche.
  ///
  /// In de, this message translates to:
  /// **'Revanche'**
  String get unruh_revanche;

  /// No description provided for @jagd_weiter.
  ///
  /// In de, this message translates to:
  /// **'Weiterjagen: {name}, Runde {runde}'**
  String jagd_weiter(String name, int runde);

  /// No description provided for @reihum_titel.
  ///
  /// In de, this message translates to:
  /// **'Alle an einem Gerät'**
  String get reihum_titel;

  /// No description provided for @reihum_text.
  ///
  /// In de, this message translates to:
  /// **'Das Gerät wandert reihum. Vor allem Geheimen steht, wer es bekommt und wer wegschaut.'**
  String get reihum_text;

  /// No description provided for @reihum_wer.
  ///
  /// In de, this message translates to:
  /// **'Wer sitzt am Tisch?'**
  String get reihum_wer;

  /// No description provided for @reihum_sitzt.
  ///
  /// In de, this message translates to:
  /// **'Tragt euch so ein, wie ihr sitzt. Dann geht das Gerät im Kreis.'**
  String get reihum_sitzt;

  /// No description provided for @reihum_weiter.
  ///
  /// In de, this message translates to:
  /// **'Weiterspielen'**
  String get reihum_weiter;

  /// No description provided for @reihum_dran.
  ///
  /// In de, this message translates to:
  /// **'{name} ist dran'**
  String reihum_dran(String name);

  /// No description provided for @reihum_bauen.
  ///
  /// In de, this message translates to:
  /// **'Jetzt baut ihr'**
  String get reihum_bauen;

  /// No description provided for @reihum_bauen_text.
  ///
  /// In de, this message translates to:
  /// **'{name} schaut weg und beschreibt aus dem Kopf. Alle anderen bauen zusammen ein Gesicht.'**
  String reihum_bauen_text(String name);

  /// No description provided for @reihum_bereit.
  ///
  /// In de, this message translates to:
  /// **'Wir sind so weit'**
  String get reihum_bereit;

  /// No description provided for @reihum_hinten_text.
  ///
  /// In de, this message translates to:
  /// **'{name} hat gewonnen und darf hinter den Vorhang. Alle anderen schauen weg.'**
  String reihum_hinten_text(String name);

  /// No description provided for @reihum_zeigen_text.
  ///
  /// In de, this message translates to:
  /// **'Gib das Gerät an {name}. Zuschauen ist erlaubt.'**
  String reihum_zeigen_text(String name);

  /// No description provided for @reihum_zeuge_1.
  ///
  /// In de, this message translates to:
  /// **'Eine Person sieht allein, wer im Zug sitzt.'**
  String get reihum_zeuge_1;

  /// No description provided for @reihum_zeuge_2.
  ///
  /// In de, this message translates to:
  /// **'Sie gibt das Gerät weiter und beschreibt das Gesicht aus dem Kopf, nach einer verrückten Regel.'**
  String get reihum_zeuge_2;

  /// No description provided for @reihum_zeuge_3.
  ///
  /// In de, this message translates to:
  /// **'Alle anderen bauen es zusammen nach. Je genauer es wird, desto mehr Punkte gibt es für alle.'**
  String get reihum_zeuge_3;

  /// No description provided for @reihum_andere_leute.
  ///
  /// In de, this message translates to:
  /// **'Andere Leute'**
  String get reihum_andere_leute;

  /// No description provided for @reihum_merken.
  ///
  /// In de, this message translates to:
  /// **'Merk dir das Gesicht. Lies dann deine Regel laut vor und gib das Gerät weiter.'**
  String get reihum_merken;

  /// No description provided for @reihum_drei.
  ///
  /// In de, this message translates to:
  /// **'Dafür braucht es mindestens drei Leute.'**
  String get reihum_drei;

  /// No description provided for @geruecht_titel.
  ///
  /// In de, this message translates to:
  /// **'Das Gerücht'**
  String get geruecht_titel;

  /// No description provided for @geruecht_unter.
  ///
  /// In de, this message translates to:
  /// **'Zeichnen, raten, weitersagen, bis nichts mehr stimmt'**
  String get geruecht_unter;

  /// No description provided for @geruecht_text.
  ///
  /// In de, this message translates to:
  /// **'Du zeichnest einen Satz, die nächste Person rät ihn, die übernächste zeichnet, was dabei herauskam. Am Ende druckt der Laternenbote, was übrig ist. Zwei bis acht Leute, jeder am eigenen Handy oder alle an einem.'**
  String get geruecht_text;

  /// No description provided for @geruecht_hin.
  ///
  /// In de, this message translates to:
  /// **'Weitersagen'**
  String get geruecht_hin;

  /// No description provided for @geruecht_marke.
  ///
  /// In de, this message translates to:
  /// **'Zeichnen und raten für die Runde'**
  String get geruecht_marke;

  /// No description provided for @geruecht_zeile.
  ///
  /// In de, this message translates to:
  /// **'Aus der Gräfin in der Badewanne wird ein Pinguin auf dem Mond. Und morgen steht es in der Zeitung.'**
  String get geruecht_zeile;

  /// No description provided for @geruecht_plakat_stand.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{1 Gerücht in die Welt gesetzt} other{{n} Mal Gerüchte verbreitet}}'**
  String geruecht_plakat_stand(int n);

  /// No description provided for @geruecht_1.
  ///
  /// In de, this message translates to:
  /// **'Auf deinem Zettel steht ein Satz. Zeichne ihn, aber schreib kein Wort dazu.'**
  String get geruecht_1;

  /// No description provided for @geruecht_2.
  ///
  /// In de, this message translates to:
  /// **'Der Zettel geht weiter. Wer nur deine Zeichnung sieht, stellt ein, was darauf passiert.'**
  String get geruecht_2;

  /// No description provided for @geruecht_3.
  ///
  /// In de, this message translates to:
  /// **'Den neuen Satz zeichnet wieder jemand, und so weiter. Am Ende wird alles vorgelesen.'**
  String get geruecht_3;

  /// No description provided for @geruecht_punkte.
  ///
  /// In de, this message translates to:
  /// **'Kommt ein Teil heil an, gibt es einen Punkt für die Person, die gezeichnet, und einen für die, die geraten hat.'**
  String get geruecht_punkte;

  /// No description provided for @geruecht_blatt.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =0{Leeres Blatt} =1{Zeichnung mit 1 Strich} other{Zeichnung mit {n} Strichen}}'**
  String geruecht_blatt(int n);

  /// No description provided for @geruecht_stift_nimm.
  ///
  /// In de, this message translates to:
  /// **'Auswählen nimmt den Stift zur Hand'**
  String get geruecht_stift_nimm;

  /// No description provided for @geruecht_stift_auf.
  ///
  /// In de, this message translates to:
  /// **'Pfeile führen den Stift, Auswählen setzt ihn auf'**
  String get geruecht_stift_auf;

  /// No description provided for @geruecht_stift_ab.
  ///
  /// In de, this message translates to:
  /// **'Auswählen hebt den Stift wieder ab'**
  String get geruecht_stift_ab;

  /// No description provided for @geruecht_zeichne.
  ///
  /// In de, this message translates to:
  /// **'Zeichne das'**
  String get geruecht_zeichne;

  /// No description provided for @geruecht_rate.
  ///
  /// In de, this message translates to:
  /// **'Was ist hier los?'**
  String get geruecht_rate;

  /// No description provided for @geruecht_rate_text.
  ///
  /// In de, this message translates to:
  /// **'Das hat {name} gezeichnet. Stell ein, was du siehst.'**
  String geruecht_rate_text(String name);

  /// No description provided for @geruecht_wer.
  ///
  /// In de, this message translates to:
  /// **'Wer?'**
  String get geruecht_wer;

  /// No description provided for @geruecht_tut.
  ///
  /// In de, this message translates to:
  /// **'Macht was?'**
  String get geruecht_tut;

  /// No description provided for @geruecht_wo.
  ///
  /// In de, this message translates to:
  /// **'Wo?'**
  String get geruecht_wo;

  /// No description provided for @geruecht_ab.
  ///
  /// In de, this message translates to:
  /// **'Weitersagen'**
  String get geruecht_ab;

  /// No description provided for @geruecht_ab_bild.
  ///
  /// In de, this message translates to:
  /// **'Fertig gezeichnet'**
  String get geruecht_ab_bild;

  /// No description provided for @geruecht_farben.
  ///
  /// In de, this message translates to:
  /// **'Tinte|Rot|Blau|Grün|Gelb|Braun'**
  String get geruecht_farben;

  /// No description provided for @geruecht_dicken.
  ///
  /// In de, this message translates to:
  /// **'Dünner Stift|Normaler Stift|Breite Kreide'**
  String get geruecht_dicken;

  /// No description provided for @geruecht_zurueck.
  ///
  /// In de, this message translates to:
  /// **'Letzten Strich wegnehmen'**
  String get geruecht_zurueck;

  /// No description provided for @geruecht_neu.
  ///
  /// In de, this message translates to:
  /// **'Neues Blatt'**
  String get geruecht_neu;

  /// No description provided for @geruecht_unterwegs.
  ///
  /// In de, this message translates to:
  /// **'Dein Zettel ist unterwegs'**
  String get geruecht_unterwegs;

  /// No description provided for @geruecht_zettel.
  ///
  /// In de, this message translates to:
  /// **'Zettel {n} von {von}'**
  String geruecht_zettel(int n, int von);

  /// No description provided for @geruecht_anfang.
  ///
  /// In de, this message translates to:
  /// **'So fing es an'**
  String get geruecht_anfang;

  /// No description provided for @geruecht_malte.
  ///
  /// In de, this message translates to:
  /// **'Das hat {name} gezeichnet'**
  String geruecht_malte(String name);

  /// No description provided for @geruecht_sah.
  ///
  /// In de, this message translates to:
  /// **'Und {name} sieht darin'**
  String geruecht_sah(String name);

  /// No description provided for @geruecht_liest.
  ///
  /// In de, this message translates to:
  /// **'{name} liest vor.'**
  String geruecht_liest(String name);

  /// No description provided for @geruecht_lies.
  ///
  /// In de, this message translates to:
  /// **'Lies laut vor und lass dir Zeit.'**
  String get geruecht_lies;

  /// No description provided for @geruecht_uebrig_0.
  ///
  /// In de, this message translates to:
  /// **'Davon stimmt kein Wort mehr.'**
  String get geruecht_uebrig_0;

  /// No description provided for @geruecht_uebrig_1.
  ///
  /// In de, this message translates to:
  /// **'Ein Teil davon ist wahr. Für ein Gerücht ist das viel.'**
  String get geruecht_uebrig_1;

  /// No description provided for @geruecht_uebrig_2.
  ///
  /// In de, this message translates to:
  /// **'Fast richtig. Nur ein Teil ist unterwegs verloren gegangen.'**
  String get geruecht_uebrig_2;

  /// No description provided for @geruecht_uebrig_3.
  ///
  /// In de, this message translates to:
  /// **'Alles heil angekommen. So wird das nie ein Gerücht.'**
  String get geruecht_uebrig_3;

  /// No description provided for @geruecht_wahl.
  ///
  /// In de, this message translates to:
  /// **'Was kommt auf die Titelseite?'**
  String get geruecht_wahl;

  /// No description provided for @geruecht_wahl_text.
  ///
  /// In de, this message translates to:
  /// **'Such eine Zeichnung aus, nur nicht deine eigene. Jede Stimme ist ein Punkt.'**
  String get geruecht_wahl_text;

  /// No description provided for @geruecht_drucken.
  ///
  /// In de, this message translates to:
  /// **'In den Druck'**
  String get geruecht_drucken;

  /// No description provided for @geruecht_extra.
  ///
  /// In de, this message translates to:
  /// **'Extrablatt'**
  String get geruecht_extra;

  /// No description provided for @geruecht_zeitung.
  ///
  /// In de, this message translates to:
  /// **'Das steht morgen in der Zeitung'**
  String get geruecht_zeitung;

  /// No description provided for @geruecht_nichts.
  ///
  /// In de, this message translates to:
  /// **'Niemand hat etwas gezeichnet. Die Zeitung bleibt heute leer.'**
  String get geruecht_nichts;

  /// No description provided for @geruecht_zeichnung.
  ///
  /// In de, this message translates to:
  /// **'Zeichnung: {name}'**
  String geruecht_zeichnung(String name);

  /// No description provided for @geruecht_wahrheit.
  ///
  /// In de, this message translates to:
  /// **'Berichtigung:'**
  String get geruecht_wahrheit;

  /// No description provided for @geruecht_wahrheit_text.
  ///
  /// In de, this message translates to:
  /// **'Am Anfang hieß es, {satz}.'**
  String geruecht_wahrheit_text(String satz);

  /// No description provided for @geruecht_teilen.
  ///
  /// In de, this message translates to:
  /// **'Titelseite verschicken'**
  String get geruecht_teilen;

  /// No description provided for @geruecht_naechste.
  ///
  /// In de, this message translates to:
  /// **'Das nächste Gerücht'**
  String get geruecht_naechste;

  /// No description provided for @geruecht_heil.
  ///
  /// In de, this message translates to:
  /// **'{n} von {von} Teilen sind heil angekommen.'**
  String geruecht_heil(int n, int von);

  /// No description provided for @geruecht_ehre_hand.
  ///
  /// In de, this message translates to:
  /// **'Die klarste Hand am Stift'**
  String get geruecht_ehre_hand;

  /// No description provided for @geruecht_ehre_auge.
  ///
  /// In de, this message translates to:
  /// **'Das beste Auge für fremde Zeichnungen'**
  String get geruecht_ehre_auge;

  /// No description provided for @geruecht_ehre_titel.
  ///
  /// In de, this message translates to:
  /// **'Liebling der Druckerei'**
  String get geruecht_ehre_titel;

  /// No description provided for @geruecht_mappe.
  ///
  /// In de, this message translates to:
  /// **'Eure Titelseiten'**
  String get geruecht_mappe;

  /// No description provided for @geruecht_zeit.
  ///
  /// In de, this message translates to:
  /// **'Zeit zum Zeichnen'**
  String get geruecht_zeit;

  /// No description provided for @geruecht_sekunden.
  ///
  /// In de, this message translates to:
  /// **'{n} Sekunden'**
  String geruecht_sekunden(int n);

  /// No description provided for @geruecht_ruht_text.
  ///
  /// In de, this message translates to:
  /// **'Für ein Gerücht braucht es mindestens zwei Leute. Sobald wieder jemand da ist, geht es weiter.'**
  String get geruecht_ruht_text;

  /// No description provided for @geruecht_ein_text.
  ///
  /// In de, this message translates to:
  /// **'Ein einziger Zettel wandert durch alle Hände. Vor jedem Zeichnen und Raten steht, wer das Gerät bekommt.'**
  String get geruecht_ein_text;

  /// No description provided for @geruecht_ende.
  ///
  /// In de, this message translates to:
  /// **'Mehr weiß man nicht'**
  String get geruecht_ende;

  /// No description provided for @geruecht_ende_0.
  ///
  /// In de, this message translates to:
  /// **'Kaum ein Wort hat den Tisch heil überquert. So entstehen Legenden.'**
  String get geruecht_ende_0;

  /// No description provided for @geruecht_ende_1.
  ///
  /// In de, this message translates to:
  /// **'Einiges ist angekommen, das meiste ist besser geworden.'**
  String get geruecht_ende_1;

  /// No description provided for @geruecht_ende_2.
  ///
  /// In de, this message translates to:
  /// **'Ihr hört gut hin und zeichnet deutlich. Der Laternenbote macht sich Sorgen.'**
  String get geruecht_ende_2;

  /// No description provided for @geruecht_ende_3.
  ///
  /// In de, this message translates to:
  /// **'Fast alles stimmt. Als Klatschrunde seid ihr unbrauchbar, als Zeugen großartig.'**
  String get geruecht_ende_3;

  /// No description provided for @geruecht_ruf_schoen.
  ///
  /// In de, this message translates to:
  /// **'Wie schön!'**
  String get geruecht_ruf_schoen;

  /// No description provided for @geruecht_ruf_hilfe.
  ///
  /// In de, this message translates to:
  /// **'Ich kann nicht zeichnen!'**
  String get geruecht_ruf_hilfe;

  /// No description provided for @geruecht_ruf_nein.
  ///
  /// In de, this message translates to:
  /// **'O nein!'**
  String get geruecht_ruf_nein;

  /// No description provided for @geruecht_ruf_klar.
  ///
  /// In de, this message translates to:
  /// **'Das ist doch klar!'**
  String get geruecht_ruf_klar;

  /// No description provided for @geruecht_ruf_pferd.
  ///
  /// In de, this message translates to:
  /// **'Soll das ein Pferd sein?'**
  String get geruecht_ruf_pferd;

  /// No description provided for @unruh_vorlesen.
  ///
  /// In de, this message translates to:
  /// **'Vorlesen lassen'**
  String get unruh_vorlesen;

  /// No description provided for @unruh_vorlesen_halt.
  ///
  /// In de, this message translates to:
  /// **'Nicht weiterlesen'**
  String get unruh_vorlesen_halt;

  /// No description provided for @vorhang_titel.
  ///
  /// In de, this message translates to:
  /// **'Hinter dem Vorhang'**
  String get vorhang_titel;

  /// No description provided for @vorhang_frei.
  ///
  /// In de, this message translates to:
  /// **'Freies Programm'**
  String get vorhang_frei;

  /// No description provided for @vorhang_was.
  ///
  /// In de, this message translates to:
  /// **'Was wird gespielt?'**
  String get vorhang_was;

  /// No description provided for @vorhang_text.
  ///
  /// In de, this message translates to:
  /// **'Zwölf Abende im Theater Nadelöhr. An jedem fehlt etwas, und jemand aus dem Haus war es. Wer eine Nummer gewinnt, sieht sich hinter dem Vorhang um.'**
  String get vorhang_text;

  /// No description provided for @vorhang_abend.
  ///
  /// In de, this message translates to:
  /// **'{n}. Abend: {titel}'**
  String vorhang_abend(int n, String titel);

  /// No description provided for @vorhang_zu.
  ///
  /// In de, this message translates to:
  /// **'noch nicht offen'**
  String get vorhang_zu;

  /// No description provided for @vorhang_schon_richtig.
  ///
  /// In de, this message translates to:
  /// **'Diesen Fall hast du gelöst.'**
  String get vorhang_schon_richtig;

  /// No description provided for @vorhang_schon_gespielt.
  ///
  /// In de, this message translates to:
  /// **'Diesen Abend hast du schon gespielt.'**
  String get vorhang_schon_gespielt;

  /// No description provided for @vorhang_zettel_alle.
  ///
  /// In de, this message translates to:
  /// **'Gefundene Zettel'**
  String get vorhang_zettel_alle;

  /// No description provided for @vorhang_helfen.
  ///
  /// In de, this message translates to:
  /// **'Wir finden es heraus'**
  String get vorhang_helfen;

  /// No description provided for @vorhang_verdaechtig.
  ///
  /// In de, this message translates to:
  /// **'Wer war es?'**
  String get vorhang_verdaechtig;

  /// No description provided for @vorhang_streichen_text.
  ///
  /// In de, this message translates to:
  /// **'Tipp an, wen du ausschließt. Das siehst nur du.'**
  String get vorhang_streichen_text;

  /// No description provided for @vorhang_streichen.
  ///
  /// In de, this message translates to:
  /// **'{name} ausschließen'**
  String vorhang_streichen(String name);

  /// No description provided for @vorhang_zurueck.
  ///
  /// In de, this message translates to:
  /// **'{name} wieder verdächtigen'**
  String vorhang_zurueck(String name);

  /// No description provided for @vorhang_funde.
  ///
  /// In de, this message translates to:
  /// **'Was wir wissen'**
  String get vorhang_funde;

  /// No description provided for @vorhang_keine_funde.
  ///
  /// In de, this message translates to:
  /// **'Noch war niemand hinter dem Vorhang.'**
  String get vorhang_keine_funde;

  /// No description provided for @vorhang_nur_du.
  ///
  /// In de, this message translates to:
  /// **'Das weißt nur du.'**
  String get vorhang_nur_du;

  /// No description provided for @vorhang_gezeigt.
  ///
  /// In de, this message translates to:
  /// **'Gefunden von {name}'**
  String vorhang_gezeigt(String name);

  /// No description provided for @vorhang_du_darfst.
  ///
  /// In de, this message translates to:
  /// **'Du darfst hinter den Vorhang'**
  String get vorhang_du_darfst;

  /// No description provided for @vorhang_du_darfst_text.
  ///
  /// In de, this message translates to:
  /// **'Wo möchtest du dich umsehen? Den Fund siehst zuerst nur du.'**
  String get vorhang_du_darfst_text;

  /// No description provided for @vorhang_dort.
  ///
  /// In de, this message translates to:
  /// **'{name} ist hinter dem Vorhang'**
  String vorhang_dort(String name);

  /// No description provided for @vorhang_dort_text.
  ///
  /// In de, this message translates to:
  /// **'Gleich wissen wir, ob es etwas zu erzählen gibt.'**
  String get vorhang_dort_text;

  /// No description provided for @vorhang_gefunden.
  ///
  /// In de, this message translates to:
  /// **'Das hast du gefunden'**
  String get vorhang_gefunden;

  /// No description provided for @vorhang_gefunden_text.
  ///
  /// In de, this message translates to:
  /// **'Zeigst du es allen, bekommst du einen Punkt. Behältst du es, weißt du mehr als die anderen.'**
  String get vorhang_gefunden_text;

  /// No description provided for @vorhang_zeigen.
  ///
  /// In de, this message translates to:
  /// **'Allen zeigen'**
  String get vorhang_zeigen;

  /// No description provided for @vorhang_behalten.
  ///
  /// In de, this message translates to:
  /// **'Für mich behalten'**
  String get vorhang_behalten;

  /// No description provided for @vorhang_fund_von.
  ///
  /// In de, this message translates to:
  /// **'{name} hat etwas gefunden'**
  String vorhang_fund_von(String name);

  /// No description provided for @vorhang_schweigt.
  ///
  /// In de, this message translates to:
  /// **'{name} war hinter dem Vorhang und verrät nichts.'**
  String vorhang_schweigt(String name);

  /// No description provided for @vorhang_verdacht.
  ///
  /// In de, this message translates to:
  /// **'Wen hast du in Verdacht?'**
  String get vorhang_verdacht;

  /// No description provided for @vorhang_verdacht_text.
  ///
  /// In de, this message translates to:
  /// **'Alle entscheiden für sich. Wer richtig liegt, bekommt {n} Punkte.'**
  String vorhang_verdacht_text(int n);

  /// No description provided for @vorhang_war_es.
  ///
  /// In de, this message translates to:
  /// **'{name} war es'**
  String vorhang_war_es(String name);

  /// No description provided for @vorhang_steht.
  ///
  /// In de, this message translates to:
  /// **'Dein Verdacht steht'**
  String get vorhang_steht;

  /// No description provided for @vorhang_loesung.
  ///
  /// In de, this message translates to:
  /// **'{name} war es!'**
  String vorhang_loesung(String name);

  /// No description provided for @vorhang_richtig.
  ///
  /// In de, this message translates to:
  /// **'Richtig vermutet: {namen}'**
  String vorhang_richtig(String namen);

  /// No description provided for @vorhang_niemand.
  ///
  /// In de, this message translates to:
  /// **'Darauf ist niemand gekommen.'**
  String get vorhang_niemand;

  /// No description provided for @vorhang_behielt.
  ///
  /// In de, this message translates to:
  /// **'Das hat {name} für sich behalten:'**
  String vorhang_behielt(String name);

  /// No description provided for @vorhang_zettel.
  ///
  /// In de, this message translates to:
  /// **'Und dieser Zettel lag dabei:'**
  String get vorhang_zettel;

  /// No description provided for @vorhang_gross.
  ///
  /// In de, this message translates to:
  /// **'groß'**
  String get vorhang_gross;

  /// No description provided for @vorhang_klein.
  ///
  /// In de, this message translates to:
  /// **'klein'**
  String get vorhang_klein;

  /// No description provided for @vorhang_links.
  ///
  /// In de, this message translates to:
  /// **'schreibt links'**
  String get vorhang_links;

  /// No description provided for @vorhang_rechts.
  ///
  /// In de, this message translates to:
  /// **'schreibt rechts'**
  String get vorhang_rechts;

  /// No description provided for @vorhang_laut.
  ///
  /// In de, this message translates to:
  /// **'harte Absätze'**
  String get vorhang_laut;

  /// No description provided for @vorhang_quietscht.
  ///
  /// In de, this message translates to:
  /// **'Gummisohlen'**
  String get vorhang_quietscht;

  /// No description provided for @vorhang_leise.
  ///
  /// In de, this message translates to:
  /// **'Filzsohlen'**
  String get vorhang_leise;

  /// No description provided for @vorhang_ort_schnuerboden.
  ///
  /// In de, this message translates to:
  /// **'Schnürboden'**
  String get vorhang_ort_schnuerboden;

  /// No description provided for @vorhang_ort_licht.
  ///
  /// In de, this message translates to:
  /// **'Lichtbrücke'**
  String get vorhang_ort_licht;

  /// No description provided for @vorhang_ort_loge.
  ///
  /// In de, this message translates to:
  /// **'Loge sieben'**
  String get vorhang_ort_loge;

  /// No description provided for @vorhang_ort_garderobe.
  ///
  /// In de, this message translates to:
  /// **'Garderobe'**
  String get vorhang_ort_garderobe;

  /// No description provided for @vorhang_ort_maske.
  ///
  /// In de, this message translates to:
  /// **'Maske'**
  String get vorhang_ort_maske;

  /// No description provided for @vorhang_ort_souffleur.
  ///
  /// In de, this message translates to:
  /// **'Souffleurkasten'**
  String get vorhang_ort_souffleur;

  /// No description provided for @vorhang_ort_graben.
  ///
  /// In de, this message translates to:
  /// **'Orchestergraben'**
  String get vorhang_ort_graben;

  /// No description provided for @vorhang_ort_requisite.
  ///
  /// In de, this message translates to:
  /// **'Requisite'**
  String get vorhang_ort_requisite;

  /// No description provided for @vorhang_ort_unterbuehne.
  ///
  /// In de, this message translates to:
  /// **'Unter der Bühne'**
  String get vorhang_ort_unterbuehne;

  /// No description provided for @vorhang_ort_kasse.
  ///
  /// In de, this message translates to:
  /// **'Kasse'**
  String get vorhang_ort_kasse;

  /// No description provided for @vorhang_du_schweigst.
  ///
  /// In de, this message translates to:
  /// **'Was du hinter dem Vorhang gefunden hast, weißt nur du.'**
  String get vorhang_du_schweigst;

  /// No description provided for @start_kasse.
  ///
  /// In de, this message translates to:
  /// **'Was spielen wir?'**
  String get start_kasse;

  /// No description provided for @start_kasse_text.
  ///
  /// In de, this message translates to:
  /// **'Sagt, wie viele ihr seid und wie lange ihr Zeit habt. Kassandra sucht drei Spiele aus.'**
  String get start_kasse_text;

  /// No description provided for @kasse_titel.
  ///
  /// In de, this message translates to:
  /// **'Die Abendkasse'**
  String get kasse_titel;

  /// No description provided for @kasse_schild.
  ///
  /// In de, this message translates to:
  /// **'KASSE'**
  String get kasse_schild;

  /// No description provided for @kasse_wer.
  ///
  /// In de, this message translates to:
  /// **'Wie viele seid ihr?'**
  String get kasse_wer;

  /// No description provided for @kasse_zeit.
  ///
  /// In de, this message translates to:
  /// **'Wie viel Zeit habt ihr?'**
  String get kasse_zeit;

  /// No description provided for @kasse_lust.
  ///
  /// In de, this message translates to:
  /// **'Worauf habt ihr Lust?'**
  String get kasse_lust;

  /// No description provided for @kasse_leute_1.
  ///
  /// In de, this message translates to:
  /// **'allein'**
  String get kasse_leute_1;

  /// No description provided for @kasse_leute_2.
  ///
  /// In de, this message translates to:
  /// **'zu zweit'**
  String get kasse_leute_2;

  /// No description provided for @kasse_leute_3.
  ///
  /// In de, this message translates to:
  /// **'zu dritt'**
  String get kasse_leute_3;

  /// No description provided for @kasse_leute_4.
  ///
  /// In de, this message translates to:
  /// **'zu viert'**
  String get kasse_leute_4;

  /// No description provided for @kasse_leute_5.
  ///
  /// In de, this message translates to:
  /// **'zu fünft'**
  String get kasse_leute_5;

  /// No description provided for @kasse_leute_6.
  ///
  /// In de, this message translates to:
  /// **'zu sechst'**
  String get kasse_leute_6;

  /// No description provided for @kasse_leute_7.
  ///
  /// In de, this message translates to:
  /// **'zu siebt'**
  String get kasse_leute_7;

  /// No description provided for @kasse_leute_8.
  ///
  /// In de, this message translates to:
  /// **'zu acht'**
  String get kasse_leute_8;

  /// No description provided for @kasse_leute_9.
  ///
  /// In de, this message translates to:
  /// **'neun oder mehr'**
  String get kasse_leute_9;

  /// No description provided for @kasse_zeit_kurz.
  ///
  /// In de, this message translates to:
  /// **'Zehn Minuten'**
  String get kasse_zeit_kurz;

  /// No description provided for @kasse_zeit_stunde.
  ///
  /// In de, this message translates to:
  /// **'Eine Stunde'**
  String get kasse_zeit_stunde;

  /// No description provided for @kasse_zeit_abend.
  ///
  /// In de, this message translates to:
  /// **'Den ganzen Abend'**
  String get kasse_zeit_abend;

  /// No description provided for @kasse_dauer_kurz.
  ///
  /// In de, this message translates to:
  /// **'ab zehn Minuten'**
  String get kasse_dauer_kurz;

  /// No description provided for @kasse_dauer_stunde.
  ///
  /// In de, this message translates to:
  /// **'etwa eine Stunde'**
  String get kasse_dauer_stunde;

  /// No description provided for @kasse_dauer_abend.
  ///
  /// In de, this message translates to:
  /// **'ein ganzer Abend'**
  String get kasse_dauer_abend;

  /// No description provided for @kasse_lust_egal.
  ///
  /// In de, this message translates to:
  /// **'Überrasch uns'**
  String get kasse_lust_egal;

  /// No description provided for @kasse_lust_knobeln.
  ///
  /// In de, this message translates to:
  /// **'Knobeln'**
  String get kasse_lust_knobeln;

  /// No description provided for @kasse_lust_erzaehlen.
  ///
  /// In de, this message translates to:
  /// **'Eine Geschichte'**
  String get kasse_lust_erzaehlen;

  /// No description provided for @kasse_lust_lachen.
  ///
  /// In de, this message translates to:
  /// **'Lachen'**
  String get kasse_lust_lachen;

  /// No description provided for @kasse_lust_schleichen.
  ///
  /// In de, this message translates to:
  /// **'Schleichen'**
  String get kasse_lust_schleichen;

  /// No description provided for @kasse_lust_lauschen.
  ///
  /// In de, this message translates to:
  /// **'Lauschen'**
  String get kasse_lust_lauschen;

  /// No description provided for @kasse_womit_eins.
  ///
  /// In de, this message translates to:
  /// **'Ein Gerät für alle'**
  String get kasse_womit_eins;

  /// No description provided for @kasse_womit_jeder.
  ///
  /// In de, this message translates to:
  /// **'Jeder am eigenen'**
  String get kasse_womit_jeder;

  /// No description provided for @kasse_turnier.
  ///
  /// In de, this message translates to:
  /// **'Reihum an den Schrank, und jede Runde zählt.'**
  String get kasse_turnier;

  /// No description provided for @kasse_andere.
  ///
  /// In de, this message translates to:
  /// **'Andere Karten'**
  String get kasse_andere;

  /// No description provided for @kasse_einlass.
  ///
  /// In de, this message translates to:
  /// **'Einlass'**
  String get kasse_einlass;

  /// No description provided for @kasse_spruch_hallo.
  ///
  /// In de, this message translates to:
  /// **'Guten Abend! Sagt mir drei Dinge, und ich suche euch die Karten heraus.'**
  String get kasse_spruch_hallo;

  /// No description provided for @kasse_spruch_allein.
  ///
  /// In de, this message translates to:
  /// **'Ein einzelner Platz? Da sitzt man am besten. Niemand raschelt.'**
  String get kasse_spruch_allein;

  /// No description provided for @kasse_spruch_zwei.
  ///
  /// In de, this message translates to:
  /// **'Zwei Plätze nebeneinander. Ich frage nicht weiter.'**
  String get kasse_spruch_zwei;

  /// No description provided for @kasse_spruch_drei.
  ///
  /// In de, this message translates to:
  /// **'Drei Leute. Einer irrt sich immer, da fällt das kaum auf.'**
  String get kasse_spruch_drei;

  /// No description provided for @kasse_spruch_vier.
  ///
  /// In de, this message translates to:
  /// **'Eine schöne Runde. Bitte nicht alle gleichzeitig jemanden beschuldigen.'**
  String get kasse_spruch_vier;

  /// No description provided for @kasse_spruch_sechs.
  ///
  /// In de, this message translates to:
  /// **'So viele? Dann reiße ich die Karten lieber einzeln ab.'**
  String get kasse_spruch_sechs;

  /// No description provided for @kasse_spruch_acht.
  ///
  /// In de, this message translates to:
  /// **'Acht! Ich sage der Garderobe Bescheid.'**
  String get kasse_spruch_acht;

  /// No description provided for @kasse_spruch_viele.
  ///
  /// In de, this message translates to:
  /// **'Neun oder mehr. Ich hole die Klappstühle.'**
  String get kasse_spruch_viele;

  /// No description provided for @kasse_spruch_jeder.
  ///
  /// In de, this message translates to:
  /// **'Jeder mit eigenem Telefon. Aber im Saal bitte leise stellen.'**
  String get kasse_spruch_jeder;

  /// No description provided for @kasse_spruch_eins.
  ///
  /// In de, this message translates to:
  /// **'Ein Gerät für alle. Wer gerade nicht dran ist, schaut an die Decke.'**
  String get kasse_spruch_eins;

  /// No description provided for @kasse_spruch_kurz.
  ///
  /// In de, this message translates to:
  /// **'Zehn Minuten. Dafür zieht man nicht einmal den Mantel aus.'**
  String get kasse_spruch_kurz;

  /// No description provided for @kasse_spruch_stunde.
  ///
  /// In de, this message translates to:
  /// **'Eine Stunde. Genau so lange bleibt mein Kakao warm.'**
  String get kasse_spruch_stunde;

  /// No description provided for @kasse_spruch_abend.
  ///
  /// In de, this message translates to:
  /// **'Den ganzen Abend! Dann mache ich das Licht im Foyer gar nicht erst aus.'**
  String get kasse_spruch_abend;

  /// No description provided for @kasse_spruch_egal.
  ///
  /// In de, this message translates to:
  /// **'Ich weiß schon, was ihr nehmt. Mir glaubt nur nie einer.'**
  String get kasse_spruch_egal;

  /// No description provided for @kasse_spruch_knobeln.
  ///
  /// In de, this message translates to:
  /// **'Knobeln also. Den Bleistift hätte ich nachher gern zurück.'**
  String get kasse_spruch_knobeln;

  /// No description provided for @kasse_spruch_erzaehlen.
  ///
  /// In de, this message translates to:
  /// **'Eine Geschichte. Setzt euch bequem, es wird spät.'**
  String get kasse_spruch_erzaehlen;

  /// No description provided for @kasse_spruch_lachen.
  ///
  /// In de, this message translates to:
  /// **'Gelacht wird hier ab Reihe drei. Vorne sitzen die Kritiker.'**
  String get kasse_spruch_lachen;

  /// No description provided for @kasse_spruch_schleichen.
  ///
  /// In de, this message translates to:
  /// **'Schleichen, ja? Dann habe ich euch nie gesehen.'**
  String get kasse_spruch_schleichen;

  /// No description provided for @kasse_spruch_lauschen.
  ///
  /// In de, this message translates to:
  /// **'Zum Lauschen sind die Plätze an der Wand die besten.'**
  String get kasse_spruch_lauschen;

  /// No description provided for @kasse_spruch_neu1.
  ///
  /// In de, this message translates to:
  /// **'Nicht das Richtige? Ich habe noch mehr in der Schublade.'**
  String get kasse_spruch_neu1;

  /// No description provided for @kasse_spruch_neu2.
  ///
  /// In de, this message translates to:
  /// **'Die hätte ich auch genommen. Aber bitte, hier sind andere.'**
  String get kasse_spruch_neu2;

  /// No description provided for @kasse_bunt_reihum.
  ///
  /// In de, this message translates to:
  /// **'Philomena Samt sagt an, und das Gerät wandert reihum.'**
  String get kasse_bunt_reihum;

  /// No description provided for @kasse_dose.
  ///
  /// In de, this message translates to:
  /// **'Die Keksdose'**
  String get kasse_dose;

  /// No description provided for @kasse_dose_text.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{Ein Abschnitt liegt schon drin. Tippt ihn an, und es geht noch einmal hinein.} other{{n} Abschnitte, keiner weggeworfen. Tippt einen an, und es geht noch einmal hinein.}}'**
  String kasse_dose_text(int n);

  /// No description provided for @kasse_zusammen.
  ///
  /// In de, this message translates to:
  /// **'Ihr ermittelt zusammen, und das Spiel spielt die Gäste.'**
  String get kasse_zusammen;

  /// No description provided for @abend_personen_dazu.
  ///
  /// In de, this message translates to:
  /// **'Dazu ermittelt eine Person. Zusammen seid ihr {n}.'**
  String abend_personen_dazu(int n);

  /// No description provided for @kasse_nochmal.
  ///
  /// In de, this message translates to:
  /// **'Noch einmal spielen'**
  String get kasse_nochmal;

  /// No description provided for @kasse_spruch_wieder.
  ///
  /// In de, this message translates to:
  /// **'Da seid ihr ja wieder! Euer Abschnitt liegt in der Keksdose, bei den anderen.'**
  String get kasse_spruch_wieder;

  /// No description provided for @kino_kurbel.
  ///
  /// In de, this message translates to:
  /// **'Kurbel'**
  String get kino_kurbel;

  /// No description provided for @kino_saal.
  ///
  /// In de, this message translates to:
  /// **'Saal'**
  String get kino_saal;

  /// No description provided for @kino_klavier.
  ///
  /// In de, this message translates to:
  /// **'Klavier'**
  String get kino_klavier;

  /// No description provided for @kino_hinweis_taste.
  ///
  /// In de, this message translates to:
  /// **'Drück {taste}, wenn die Note unten ankommt.'**
  String kino_hinweis_taste(String taste);

  /// No description provided for @kino_hinweis_tipp.
  ///
  /// In de, this message translates to:
  /// **'Tipp auf die Taste, wenn die Note unten ankommt.'**
  String get kino_hinweis_tipp;

  /// No description provided for @kino_pause.
  ///
  /// In de, this message translates to:
  /// **'Pause'**
  String get kino_pause;

  /// No description provided for @kino_waehle.
  ///
  /// In de, this message translates to:
  /// **'Welches Blatt passt?'**
  String get kino_waehle;

  /// No description provided for @kino_anspielen.
  ///
  /// In de, this message translates to:
  /// **'Anspielen'**
  String get kino_anspielen;

  /// No description provided for @kino_weiterspielen.
  ///
  /// In de, this message translates to:
  /// **'Weiterspielen'**
  String get kino_weiterspielen;

  /// No description provided for @kino_gehen.
  ///
  /// In de, this message translates to:
  /// **'Klavier zuklappen'**
  String get kino_gehen;

  /// No description provided for @kino_naechster.
  ///
  /// In de, this message translates to:
  /// **'Weiter'**
  String get kino_naechster;

  /// No description provided for @kino_ueberspringen.
  ///
  /// In de, this message translates to:
  /// **'Überspringen'**
  String get kino_ueberspringen;

  /// No description provided for @kino_tisch_wo.
  ///
  /// In de, this message translates to:
  /// **'Wo fehlt etwas?'**
  String get kino_tisch_wo;

  /// No description provided for @kino_tisch_wo_text.
  ///
  /// In de, this message translates to:
  /// **'Geh den Streifen durch. Irgendwo ist die Bewegung zu Ende, bevor sie zu Ende ist. Wähl das erste Bild nach dem Schnitt.'**
  String get kino_tisch_wo_text;

  /// No description provided for @kino_tisch_was.
  ///
  /// In de, this message translates to:
  /// **'Was gehört hinein?'**
  String get kino_tisch_was;

  /// No description provided for @kino_tisch_was_text.
  ///
  /// In de, this message translates to:
  /// **'Drei Stücke liegen in der Keksdose. Nur eines schließt die Lücke, ohne dass jemand springt.'**
  String get kino_tisch_was_text;

  /// No description provided for @kino_tisch_da.
  ///
  /// In de, this message translates to:
  /// **'In der Ecke steht ein {buchstabe}'**
  String kino_tisch_da(String buchstabe);

  /// No description provided for @kino_tisch_da_text.
  ///
  /// In de, this message translates to:
  /// **'Mit einer Nadel in die Schicht geritzt. Wer das Bild nicht anhält, sieht nur ein Flackern.'**
  String get kino_tisch_da_text;

  /// No description provided for @kino_tisch_los.
  ///
  /// In de, this message translates to:
  /// **'Laufen lassen'**
  String get kino_tisch_los;

  /// No description provided for @kino_tisch_hier.
  ///
  /// In de, this message translates to:
  /// **'Hier fehlt etwas'**
  String get kino_tisch_hier;

  /// No description provided for @kino_schnitt_nein.
  ///
  /// In de, this message translates to:
  /// **'Nein, hier geht es glatt weiter. Achte auf Arme, Beine und Abstände.'**
  String get kino_schnitt_nein;

  /// No description provided for @kino_schnitt_anfang.
  ///
  /// In de, this message translates to:
  /// **'Vor dem ersten Bild ist nur der Vorspann.'**
  String get kino_schnitt_anfang;

  /// No description provided for @kino_stueck_nein.
  ///
  /// In de, this message translates to:
  /// **'Das ruckt. Dieses Stück gehört woanders hin.'**
  String get kino_stueck_nein;

  /// No description provided for @kino_bild.
  ///
  /// In de, this message translates to:
  /// **'Bild {n}'**
  String kino_bild(int n);

  /// No description provided for @kino_stueck.
  ///
  /// In de, this message translates to:
  /// **'Ein Stück Film'**
  String get kino_stueck;

  /// No description provided for @kino_ort.
  ///
  /// In de, this message translates to:
  /// **'Mondschein-Lichtspiele, Wien 1928'**
  String get kino_ort;

  /// No description provided for @kino_titel.
  ///
  /// In de, this message translates to:
  /// **'Kurbel und Klavier'**
  String get kino_titel;

  /// No description provided for @kino_vorwort.
  ///
  /// In de, this message translates to:
  /// **'Der Film ist stumm, das Klavier bist du. Auf der Leinwand rennt, schleicht und schwebt alles genau so schnell, wie du spielst, und wenn du aufhörst, bleibt die Zeit stehen. Nur eines passt nicht: In jeder Rolle fehlen ein paar Bilder. Jemand hat sie herausgeschnitten.'**
  String get kino_vorwort;

  /// No description provided for @kino_beginnen.
  ///
  /// In de, this message translates to:
  /// **'Ans Klavier'**
  String get kino_beginnen;

  /// No description provided for @kino_abend_weiter.
  ///
  /// In de, this message translates to:
  /// **'Weiter: {titel}'**
  String kino_abend_weiter(String titel);

  /// No description provided for @kino_wieder.
  ///
  /// In de, this message translates to:
  /// **'Noch einmal von vorn'**
  String get kino_wieder;

  /// No description provided for @kino_abend.
  ///
  /// In de, this message translates to:
  /// **'{n}. Abend'**
  String kino_abend(int n);

  /// No description provided for @kino_abend_zu.
  ///
  /// In de, this message translates to:
  /// **'{n}. Abend, noch nicht angelaufen'**
  String kino_abend_zu(int n);

  /// No description provided for @kino_ans_klavier.
  ///
  /// In de, this message translates to:
  /// **'Ans Klavier'**
  String get kino_ans_klavier;

  /// No description provided for @kino_an_tisch.
  ///
  /// In de, this message translates to:
  /// **'An den Leuchttisch'**
  String get kino_an_tisch;

  /// No description provided for @kino_gute_nacht.
  ///
  /// In de, this message translates to:
  /// **'Gute Nacht'**
  String get kino_gute_nacht;

  /// No description provided for @kino_nochmal.
  ///
  /// In de, this message translates to:
  /// **'Noch einmal spielen'**
  String get kino_nochmal;

  /// No description provided for @kino_sterne.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =0{Kein Stern} =1{Ein Stern} other{{n} Sterne}}'**
  String kino_sterne(int n);

  /// No description provided for @kino_urteil_falsch.
  ///
  /// In de, this message translates to:
  /// **'Der Saal hat gelacht. Das war nicht die Stelle dafür.'**
  String get kino_urteil_falsch;

  /// No description provided for @kino_urteil_gross.
  ///
  /// In de, this message translates to:
  /// **'Man hätte eine Stecknadel fallen hören.'**
  String get kino_urteil_gross;

  /// No description provided for @kino_urteil_gut.
  ///
  /// In de, this message translates to:
  /// **'Der Saal war ganz bei der Sache.'**
  String get kino_urteil_gut;

  /// No description provided for @kino_urteil_schief.
  ///
  /// In de, this message translates to:
  /// **'Schön gespielt, aber das Blatt saß schief.'**
  String get kino_urteil_schief;

  /// No description provided for @kino_urteil_holprig.
  ///
  /// In de, this message translates to:
  /// **'Die Kurbel ging schwer, der Film ging mit.'**
  String get kino_urteil_holprig;

  /// No description provided for @kino_finger.
  ///
  /// In de, this message translates to:
  /// **'Deine Finger'**
  String get kino_finger;

  /// No description provided for @kino_stufe_1.
  ///
  /// In de, this message translates to:
  /// **'Zwei Tasten'**
  String get kino_stufe_1;

  /// No description provided for @kino_stufe_1_text.
  ///
  /// In de, this message translates to:
  /// **'Links und rechts, die Begleitung läuft von selbst mit.'**
  String get kino_stufe_1_text;

  /// No description provided for @kino_stufe_2.
  ///
  /// In de, this message translates to:
  /// **'Vier Tasten'**
  String get kino_stufe_2;

  /// No description provided for @kino_stufe_2_text.
  ///
  /// In de, this message translates to:
  /// **'Für alle, die im Takt bleiben.'**
  String get kino_stufe_2_text;

  /// No description provided for @kino_stufe_3.
  ///
  /// In de, this message translates to:
  /// **'Virtuos'**
  String get kino_stufe_3;

  /// No description provided for @kino_stufe_3_text.
  ///
  /// In de, this message translates to:
  /// **'Vier Tasten, jede Note der Melodie, auch die schnellen.'**
  String get kino_stufe_3_text;

  /// No description provided for @kino_geduld.
  ///
  /// In de, this message translates to:
  /// **'Geduldiger Saal'**
  String get kino_geduld;

  /// No description provided for @kino_geduld_text.
  ///
  /// In de, this message translates to:
  /// **'Der Film wartet, so lange du willst, und brennt nicht durch.'**
  String get kino_geduld_text;

  /// No description provided for @kino_walze.
  ///
  /// In de, this message translates to:
  /// **'Walzenklavier'**
  String get kino_walze;

  /// No description provided for @kino_walze_text.
  ///
  /// In de, this message translates to:
  /// **'Das Klavier spielt allein. Du wählst nur die Blätter und siehst zu.'**
  String get kino_walze_text;

  /// No description provided for @kino_schrank.
  ///
  /// In de, this message translates to:
  /// **'Filmschrank'**
  String get kino_schrank;

  /// No description provided for @kino_schrank_zu.
  ///
  /// In de, this message translates to:
  /// **'Nach dem ersten Abend liegt hier jede Szene, die du begleitet hast.'**
  String get kino_schrank_zu;

  /// No description provided for @kino_schrank_text.
  ///
  /// In de, this message translates to:
  /// **'Jede Szene noch einmal. Auch mit dem falschen Blatt, wenn du wissen willst, was dann passiert.'**
  String get kino_schrank_text;

  /// No description provided for @kino_unter.
  ///
  /// In de, this message translates to:
  /// **'Wien, 1928. Der Film läuft so schnell, wie du spielst.'**
  String get kino_unter;

  /// No description provided for @kino_marke.
  ///
  /// In de, this message translates to:
  /// **'Zwölf Abende im Stummfilmkino'**
  String get kino_marke;

  /// No description provided for @kino_alle.
  ///
  /// In de, this message translates to:
  /// **'Alle Abende'**
  String get kino_alle;

  /// No description provided for @kino_stand.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{Einen Abend gespielt} other{{n} Abende gespielt}}'**
  String kino_stand(int n);

  /// No description provided for @kino_reste.
  ///
  /// In de, this message translates to:
  /// **'Restefilm'**
  String get kino_reste;

  /// No description provided for @kino_reste_text.
  ///
  /// In de, this message translates to:
  /// **'Beim Kleben fällt immer etwas auf den Boden. Jeden Tag klebt Herr Kratochwil drei Stücke zusammen, die nicht zusammengehören, und schreibt neue Tafeln dazu.'**
  String get kino_reste_text;

  /// No description provided for @kino_reste_zu.
  ///
  /// In de, this message translates to:
  /// **'Beim Kleben fällt immer etwas auf den Boden. Nach dem ersten Abend reicht es für einen ganzen Film.'**
  String get kino_reste_zu;

  /// No description provided for @kino_reste_heute.
  ///
  /// In de, this message translates to:
  /// **'Nur heute'**
  String get kino_reste_heute;

  /// No description provided for @kino_reste_los.
  ///
  /// In de, this message translates to:
  /// **'Vorführen'**
  String get kino_reste_los;

  /// No description provided for @kino_reste_noch.
  ///
  /// In de, this message translates to:
  /// **'Andere Reste'**
  String get kino_reste_noch;

  /// No description provided for @abzeichen_klavier.
  ///
  /// In de, this message translates to:
  /// **'Das neue Klavier'**
  String get abzeichen_klavier;

  /// No description provided for @abzeichen_klavier_text.
  ///
  /// In de, this message translates to:
  /// **'Begleite deinen ersten Abend in den Mondschein-Lichtspielen.'**
  String get abzeichen_klavier_text;

  /// No description provided for @abzeichen_buchstaben.
  ///
  /// In de, this message translates to:
  /// **'Zwölf Buchstaben'**
  String get abzeichen_buchstaben;

  /// No description provided for @abzeichen_buchstaben_text.
  ///
  /// In de, this message translates to:
  /// **'Finde heraus, wer „Die Nachtigall“ wirklich gedreht hat.'**
  String get abzeichen_buchstaben_text;

  /// No description provided for @abzeichen_lichtspiel.
  ///
  /// In de, this message translates to:
  /// **'Stecknadel im Saal'**
  String get abzeichen_lichtspiel;

  /// No description provided for @abzeichen_lichtspiel_text.
  ///
  /// In de, this message translates to:
  /// **'Spiel alle zwölf Abende mit drei Sternen.'**
  String get abzeichen_lichtspiel_text;

  /// No description provided for @abzeichen_reste.
  ///
  /// In de, this message translates to:
  /// **'Resteessen'**
  String get abzeichen_reste;

  /// No description provided for @abzeichen_reste_text.
  ///
  /// In de, this message translates to:
  /// **'Spiel zu fünfundzwanzig Restefilmen Klavier.'**
  String get abzeichen_reste_text;

  /// No description provided for @hotel_titel.
  ///
  /// In de, this message translates to:
  /// **'Hotel Sonderbar'**
  String get hotel_titel;

  /// No description provided for @hotel_unter.
  ///
  /// In de, this message translates to:
  /// **'Der Nachtportier kennt zu jedem Zimmer eine seltsame Geschichte. Fragt ihn aus: Er antwortet nur mit Ja oder Nein.'**
  String get hotel_unter;

  /// No description provided for @hotel_zeile.
  ///
  /// In de, this message translates to:
  /// **'Frau Findeisen ließ sich jeden Abend drei Kissen bringen und schlief auf keinem davon. Warum? Der Nachtportier weiß es und sagt nur Ja oder Nein.'**
  String get hotel_zeile;

  /// No description provided for @hotel_marke.
  ///
  /// In de, this message translates to:
  /// **'Allein oder mit allen am Tisch'**
  String get hotel_marke;

  /// No description provided for @hotel_hin.
  ///
  /// In de, this message translates to:
  /// **'Zur Rezeption'**
  String get hotel_hin;

  /// No description provided for @hotel_in_runde.
  ///
  /// In de, this message translates to:
  /// **'In der Runde'**
  String get hotel_in_runde;

  /// No description provided for @hotel_plakat_stand.
  ///
  /// In de, this message translates to:
  /// **'{n}/49 Zimmer'**
  String hotel_plakat_stand(int n);

  /// No description provided for @hotel_gruss.
  ///
  /// In de, this message translates to:
  /// **'Guten Abend. Leise mein Name, ich bin hier der Nachtportier. Nachts um drei hat man Zeit für Geschichten. Sie dürfen mich alles fragen, worauf ich mit Ja oder Nein antworten kann.'**
  String get hotel_gruss;

  /// No description provided for @hotel_wieder.
  ///
  /// In de, this message translates to:
  /// **'Da sind Sie ja wieder. Ich habe Ihnen einen Schlüssel zurückgelegt.'**
  String get hotel_wieder;

  /// No description provided for @hotel_alle.
  ///
  /// In de, this message translates to:
  /// **'Sie kennen jetzt jedes Zimmer im Haus. Und mich dazu.'**
  String get hotel_alle;

  /// No description provided for @hotel_stock_1.
  ///
  /// In de, this message translates to:
  /// **'Erster Stock'**
  String get hotel_stock_1;

  /// No description provided for @hotel_stock_2.
  ///
  /// In de, this message translates to:
  /// **'Zweiter Stock'**
  String get hotel_stock_2;

  /// No description provided for @hotel_stock_3.
  ///
  /// In de, this message translates to:
  /// **'Dritter Stock'**
  String get hotel_stock_3;

  /// No description provided for @hotel_stock_4.
  ///
  /// In de, this message translates to:
  /// **'Vierter Stock'**
  String get hotel_stock_4;

  /// No description provided for @hotel_zimmer.
  ///
  /// In de, this message translates to:
  /// **'Zimmer {n}'**
  String hotel_zimmer(int n);

  /// No description provided for @hotel_erster.
  ///
  /// In de, this message translates to:
  /// **'Den ersten Schlüssel nehmen'**
  String get hotel_erster;

  /// No description provided for @hotel_weiter.
  ///
  /// In de, this message translates to:
  /// **'Weiter mit Zimmer {n}'**
  String hotel_weiter(int n);

  /// No description provided for @hotel_letzter.
  ///
  /// In de, this message translates to:
  /// **'Der Schlüssel ohne Zimmer'**
  String get hotel_letzter;

  /// No description provided for @hotel_letzter_zu.
  ///
  /// In de, this message translates to:
  /// **'Der da? Den hat der Schreiner zu viel aufgehängt.'**
  String get hotel_letzter_zu;

  /// No description provided for @hotel_tee.
  ///
  /// In de, this message translates to:
  /// **'Eine Tasse Tee mit Herrn Leise'**
  String get hotel_tee;

  /// No description provided for @hotel_tee_zu.
  ///
  /// In de, this message translates to:
  /// **'Tee mit Herrn Leise, noch {n} Zimmer'**
  String hotel_tee_zu(int n);

  /// No description provided for @hotel_tee_weiter.
  ///
  /// In de, this message translates to:
  /// **'Und dann?'**
  String get hotel_tee_weiter;

  /// No description provided for @hotel_tee_ende.
  ///
  /// In de, this message translates to:
  /// **'Gute Nacht, Herr Leise'**
  String get hotel_tee_ende;

  /// No description provided for @hotel_ja.
  ///
  /// In de, this message translates to:
  /// **'Ja'**
  String get hotel_ja;

  /// No description provided for @hotel_nein.
  ///
  /// In de, this message translates to:
  /// **'Nein'**
  String get hotel_nein;

  /// No description provided for @hotel_egal.
  ///
  /// In de, this message translates to:
  /// **'Spielt keine Rolle'**
  String get hotel_egal;

  /// No description provided for @hotel_egal_kurz.
  ///
  /// In de, this message translates to:
  /// **'Egal'**
  String get hotel_egal_kurz;

  /// No description provided for @hotel_buch.
  ///
  /// In de, this message translates to:
  /// **'Gästebuch'**
  String get hotel_buch;

  /// No description provided for @hotel_buch_leer.
  ///
  /// In de, this message translates to:
  /// **'Noch leer'**
  String get hotel_buch_leer;

  /// No description provided for @hotel_notiert.
  ///
  /// In de, this message translates to:
  /// **'Das steht jetzt im Gästebuch: {was}'**
  String hotel_notiert(String was);

  /// No description provided for @hotel_nochmal.
  ///
  /// In de, this message translates to:
  /// **'Noch einmal erzählen'**
  String get hotel_nochmal;

  /// No description provided for @hotel_ich_weiss.
  ///
  /// In de, this message translates to:
  /// **'Ich weiß es!'**
  String get hotel_ich_weiss;

  /// No description provided for @hotel_wink.
  ///
  /// In de, this message translates to:
  /// **'Wink für einen Stern'**
  String get hotel_wink;

  /// No description provided for @hotel_winke_aus.
  ///
  /// In de, this message translates to:
  /// **'Mehr Winke gibt es nicht'**
  String get hotel_winke_aus;

  /// No description provided for @hotel_nun.
  ///
  /// In de, this message translates to:
  /// **'Nun? Was war da los?'**
  String get hotel_nun;

  /// No description provided for @hotel_sagen.
  ///
  /// In de, this message translates to:
  /// **'So war es!'**
  String get hotel_sagen;

  /// No description provided for @hotel_noch_fragen.
  ///
  /// In de, this message translates to:
  /// **'Noch etwas fragen'**
  String get hotel_noch_fragen;

  /// No description provided for @hotel_frei.
  ///
  /// In de, this message translates to:
  /// **'Noch {n} Fragen für alle Sterne'**
  String hotel_frei(int n);

  /// No description provided for @hotel_frei_1.
  ///
  /// In de, this message translates to:
  /// **'Noch eine Frage für alle Sterne'**
  String get hotel_frei_1;

  /// No description provided for @hotel_frei_0.
  ///
  /// In de, this message translates to:
  /// **'Die nächste Frage kostet einen Stern'**
  String get hotel_frei_0;

  /// No description provided for @hotel_gefragt.
  ///
  /// In de, this message translates to:
  /// **'{n} Fragen gestellt'**
  String hotel_gefragt(int n);

  /// No description provided for @hotel_gefragt_1.
  ///
  /// In de, this message translates to:
  /// **'Eine Frage gestellt'**
  String get hotel_gefragt_1;

  /// No description provided for @hotel_fehlt.
  ///
  /// In de, this message translates to:
  /// **'Dazu fehlt noch etwas'**
  String get hotel_fehlt;

  /// No description provided for @hotel_neu.
  ///
  /// In de, this message translates to:
  /// **'neu'**
  String get hotel_neu;

  /// No description provided for @hotel_so_wars.
  ///
  /// In de, this message translates to:
  /// **'So war es'**
  String get hotel_so_wars;

  /// No description provided for @hotel_naechstes.
  ///
  /// In de, this message translates to:
  /// **'Nächster Schlüssel: {n}'**
  String hotel_naechstes(int n);

  /// No description provided for @hotel_brett.
  ///
  /// In de, this message translates to:
  /// **'Zum Schlüsselbrett'**
  String get hotel_brett;

  /// No description provided for @hotel_wieder_fragen.
  ///
  /// In de, this message translates to:
  /// **'Noch einmal ausfragen'**
  String get hotel_wieder_fragen;

  /// No description provided for @hotel_runde_unter.
  ///
  /// In de, this message translates to:
  /// **'Eine Person ist der Nachtportier und kennt die Auflösung. Alle anderen fragen.'**
  String get hotel_runde_unter;

  /// No description provided for @hotel_runde_1.
  ///
  /// In de, this message translates to:
  /// **'Wer das Gerät hat, spielt den Nachtportier, liest das Rätsel laut vor und sieht ganz allein die Auflösung.'**
  String get hotel_runde_1;

  /// No description provided for @hotel_runde_2.
  ///
  /// In de, this message translates to:
  /// **'Alle anderen fragen durcheinander, was sie wollen. Der Portier sagt nur Ja, Nein oder „Spielt keine Rolle“ und tippt mit.'**
  String get hotel_runde_2;

  /// No description provided for @hotel_runde_3.
  ///
  /// In de, this message translates to:
  /// **'Wer die Geschichte als Erstes ganz erzählen kann, bekommt das Gerät und den nächsten Schlüssel.'**
  String get hotel_runde_3;

  /// No description provided for @hotel_runde_auto.
  ///
  /// In de, this message translates to:
  /// **'Geht auch im Auto und mit beliebig vielen Leuten.'**
  String get hotel_runde_auto;

  /// No description provided for @hotel_drei.
  ///
  /// In de, this message translates to:
  /// **'Welcher Schlüssel soll es sein?'**
  String get hotel_drei;

  /// No description provided for @hotel_drei_text.
  ///
  /// In de, this message translates to:
  /// **'Ab jetzt schaut nur noch der Nachtportier auf das Gerät.'**
  String get hotel_drei_text;

  /// No description provided for @hotel_andere.
  ///
  /// In de, this message translates to:
  /// **'Andere Schlüssel'**
  String get hotel_andere;

  /// No description provided for @hotel_vorlesen.
  ///
  /// In de, this message translates to:
  /// **'Lies das laut vor'**
  String get hotel_vorlesen;

  /// No description provided for @hotel_aufloesung.
  ///
  /// In de, this message translates to:
  /// **'Auflösung, nur für dich'**
  String get hotel_aufloesung;

  /// No description provided for @hotel_abhaken.
  ///
  /// In de, this message translates to:
  /// **'Hake ab, was sie herausgefunden haben'**
  String get hotel_abhaken;

  /// No description provided for @hotel_wink_vor.
  ///
  /// In de, this message translates to:
  /// **'Einen Wink vorlesen'**
  String get hotel_wink_vor;

  /// No description provided for @hotel_geloest_knopf.
  ///
  /// In de, this message translates to:
  /// **'Gelöst!'**
  String get hotel_geloest_knopf;

  /// No description provided for @hotel_aufgeben.
  ///
  /// In de, this message translates to:
  /// **'Auflösen'**
  String get hotel_aufgeben;

  /// No description provided for @hotel_runde_geschafft.
  ///
  /// In de, this message translates to:
  /// **'Gelöst mit {n} Fragen'**
  String hotel_runde_geschafft(int n);

  /// No description provided for @hotel_runde_verraten.
  ///
  /// In de, this message translates to:
  /// **'Nach {n} Fragen verraten'**
  String hotel_runde_verraten(int n);

  /// No description provided for @hotel_urteil_1.
  ///
  /// In de, this message translates to:
  /// **'Hellwach! Herr Leise zieht die Mütze.'**
  String get hotel_urteil_1;

  /// No description provided for @hotel_urteil_2.
  ///
  /// In de, this message translates to:
  /// **'Gut gefragt. Die Tür geht auf.'**
  String get hotel_urteil_2;

  /// No description provided for @hotel_urteil_3.
  ///
  /// In de, this message translates to:
  /// **'Es hat gedauert, aber die Nacht ist ja lang.'**
  String get hotel_urteil_3;

  /// No description provided for @hotel_urteil_4.
  ///
  /// In de, this message translates to:
  /// **'Diesmal behält Herr Leise den Schlüssel.'**
  String get hotel_urteil_4;

  /// No description provided for @hotel_vorlesen_loesung.
  ///
  /// In de, this message translates to:
  /// **'Jetzt lies allen vor, wie es war'**
  String get hotel_vorlesen_loesung;

  /// No description provided for @hotel_naechster_portier.
  ///
  /// In de, this message translates to:
  /// **'Nächster Nachtportier'**
  String get hotel_naechster_portier;

  /// No description provided for @hotel_heute.
  ///
  /// In de, this message translates to:
  /// **'Heute Nacht erzählt'**
  String get hotel_heute;

  /// No description provided for @hotel_bild.
  ///
  /// In de, this message translates to:
  /// **'Hinter dem Pult steht ein kleiner Nachtportier mit Schnurrbart und Mütze, hinter ihm das Schlüsselbrett.'**
  String get hotel_bild;

  /// No description provided for @hotel_glocke.
  ///
  /// In de, this message translates to:
  /// **'Die Glocke läuten'**
  String get hotel_glocke;

  /// No description provided for @hotel_glocke_1.
  ///
  /// In de, this message translates to:
  /// **'Ich stehe doch direkt vor Ihnen.'**
  String get hotel_glocke_1;

  /// No description provided for @hotel_glocke_2.
  ///
  /// In de, this message translates to:
  /// **'Bitte leise. Das Haus schläft.'**
  String get hotel_glocke_2;

  /// No description provided for @hotel_glocke_3.
  ///
  /// In de, this message translates to:
  /// **'Die Glocke ist für Notfälle. Und für Kinder.'**
  String get hotel_glocke_3;

  /// No description provided for @hotel_glocke_4.
  ///
  /// In de, this message translates to:
  /// **'Jetzt ist die Katze wach. Sie wird es Ihnen nachtragen.'**
  String get hotel_glocke_4;

  /// No description provided for @gesucht_titel.
  ///
  /// In de, this message translates to:
  /// **'Gesucht!'**
  String get gesucht_titel;

  /// No description provided for @gesucht_unter.
  ///
  /// In de, this message translates to:
  /// **'Eine Person sieht nicht, was auf ihrer Stirn steht. Alle anderen schon.'**
  String get gesucht_unter;

  /// No description provided for @gesucht_1.
  ///
  /// In de, this message translates to:
  /// **'Handy an die Stirn, das Glas zu den anderen.'**
  String get gesucht_1;

  /// No description provided for @gesucht_2.
  ///
  /// In de, this message translates to:
  /// **'Deine Bande beschreibt, was darauf steht. Ohne das Wort selbst zu sagen.'**
  String get gesucht_2;

  /// No description provided for @gesucht_3.
  ///
  /// In de, this message translates to:
  /// **'Erraten? Nicken. Zu schwer? Kopf in den Nacken.'**
  String get gesucht_3;

  /// No description provided for @gesucht_1_pc.
  ///
  /// In de, this message translates to:
  /// **'Eine Person setzt sich mit dem Rücken zum Bildschirm.'**
  String get gesucht_1_pc;

  /// No description provided for @gesucht_3_pc.
  ///
  /// In de, this message translates to:
  /// **'Erraten? Pfeil nach rechts. Zu schwer? Pfeil nach links.'**
  String get gesucht_3_pc;

  /// No description provided for @gesucht_faecher.
  ///
  /// In de, this message translates to:
  /// **'Welche Schubladen sind dabei?'**
  String get gesucht_faecher;

  /// No description provided for @gesucht_alle.
  ///
  /// In de, this message translates to:
  /// **'Alle'**
  String get gesucht_alle;

  /// No description provided for @gesucht_keine.
  ///
  /// In de, this message translates to:
  /// **'Mindestens eine Schublade muss offen sein.'**
  String get gesucht_keine;

  /// No description provided for @gesucht_banden.
  ///
  /// In de, this message translates to:
  /// **'Wie viele Banden?'**
  String get gesucht_banden;

  /// No description provided for @gesucht_banden_eine.
  ///
  /// In de, this message translates to:
  /// **'Alle zusammen'**
  String get gesucht_banden_eine;

  /// No description provided for @gesucht_banden_n.
  ///
  /// In de, this message translates to:
  /// **'{n} Banden'**
  String gesucht_banden_n(int n);

  /// No description provided for @gesucht_banden_text.
  ///
  /// In de, this message translates to:
  /// **'Teilt euch auf, wie ihr mögt. Tippt auf eine Bande, und sie heißt anders.'**
  String get gesucht_banden_text;

  /// No description provided for @gesucht_banden_text_eine.
  ///
  /// In de, this message translates to:
  /// **'Eine Bande gegen die eigene Bestleistung. Das geht schon zu zweit.'**
  String get gesucht_banden_text_eine;

  /// No description provided for @gesucht_zeit.
  ///
  /// In de, this message translates to:
  /// **'Zeit je Runde'**
  String get gesucht_zeit;

  /// No description provided for @gesucht_runden.
  ///
  /// In de, this message translates to:
  /// **'Runden je Bande'**
  String get gesucht_runden;

  /// No description provided for @gesucht_auftraege.
  ///
  /// In de, this message translates to:
  /// **'Sonderaufträge'**
  String get gesucht_auftraege;

  /// No description provided for @gesucht_auftraege_text.
  ///
  /// In de, this message translates to:
  /// **'Vor manchen Runden gibt es einen. Wer ihn annimmt, bekommt für jeden Treffer zwei Punkte.'**
  String get gesucht_auftraege_text;

  /// No description provided for @gesucht_los.
  ///
  /// In de, this message translates to:
  /// **'An die Wand damit'**
  String get gesucht_los;

  /// No description provided for @gesucht_best.
  ///
  /// In de, this message translates to:
  /// **'Bestleistung: {n}'**
  String gesucht_best(int n);

  /// No description provided for @gesucht_neu.
  ///
  /// In de, this message translates to:
  /// **'Noch nie geöffnet'**
  String get gesucht_neu;

  /// No description provided for @gesucht_art_erklaeren.
  ///
  /// In de, this message translates to:
  /// **'Beschreiben'**
  String get gesucht_art_erklaeren;

  /// No description provided for @gesucht_art_vormachen.
  ///
  /// In de, this message translates to:
  /// **'Vormachen, ohne zu reden'**
  String get gesucht_art_vormachen;

  /// No description provided for @gesucht_art_geraeusche.
  ///
  /// In de, this message translates to:
  /// **'Nur Geräusche'**
  String get gesucht_art_geraeusche;

  /// No description provided for @gesucht_art_mienen.
  ///
  /// In de, this message translates to:
  /// **'Nur mit dem Gesicht'**
  String get gesucht_art_mienen;

  /// No description provided for @gesucht_dran.
  ///
  /// In de, this message translates to:
  /// **'{bande} sind dran'**
  String gesucht_dran(String bande);

  /// No description provided for @gesucht_dran_alle.
  ///
  /// In de, this message translates to:
  /// **'Ihr seid dran'**
  String get gesucht_dran_alle;

  /// No description provided for @gesucht_dran_text.
  ///
  /// In de, this message translates to:
  /// **'Wer aus der Bande hat eine Stirn frei? Sucht euch zusammen eine Schublade aus.'**
  String get gesucht_dran_text;

  /// No description provided for @gesucht_runde.
  ///
  /// In de, this message translates to:
  /// **'Runde {n} von {von}'**
  String gesucht_runde(int n, int von);

  /// No description provided for @gesucht_schublade.
  ///
  /// In de, this message translates to:
  /// **'Eure Schublade'**
  String get gesucht_schublade;

  /// No description provided for @gesucht_auftrag.
  ///
  /// In de, this message translates to:
  /// **'Sonderauftrag'**
  String get gesucht_auftrag;

  /// No description provided for @gesucht_auftrag_an.
  ///
  /// In de, this message translates to:
  /// **'Angenommen. Jeder Treffer zählt doppelt.'**
  String get gesucht_auftrag_an;

  /// No description provided for @gesucht_auftrag_aus.
  ///
  /// In de, this message translates to:
  /// **'Antippen und annehmen: Jeder Treffer zählt doppelt.'**
  String get gesucht_auftrag_aus;

  /// No description provided for @gesucht_auftrag_stumm.
  ///
  /// In de, this message translates to:
  /// **'Hier gibt es keinen. Geredet wird in dieser Schublade nicht.'**
  String get gesucht_auftrag_stumm;

  /// No description provided for @gesucht_start.
  ///
  /// In de, this message translates to:
  /// **'Ich bin bereit'**
  String get gesucht_start;

  /// No description provided for @gesucht_anlegen.
  ///
  /// In de, this message translates to:
  /// **'Handy an die Stirn'**
  String get gesucht_anlegen;

  /// No description provided for @gesucht_anlegen_text.
  ///
  /// In de, this message translates to:
  /// **'Es geht los, sobald es still und aufrecht steht.'**
  String get gesucht_anlegen_text;

  /// No description provided for @gesucht_ohne.
  ///
  /// In de, this message translates to:
  /// **'Lieber tippen'**
  String get gesucht_ohne;

  /// No description provided for @gesucht_wegsehen.
  ///
  /// In de, this message translates to:
  /// **'Nicht hinsehen!'**
  String get gesucht_wegsehen;

  /// No description provided for @gesucht_richtig.
  ///
  /// In de, this message translates to:
  /// **'Richtig!'**
  String get gesucht_richtig;

  /// No description provided for @gesucht_weiter.
  ///
  /// In de, this message translates to:
  /// **'Weiter'**
  String get gesucht_weiter;

  /// No description provided for @gesucht_zeitum.
  ///
  /// In de, this message translates to:
  /// **'Zeit!'**
  String get gesucht_zeitum;

  /// No description provided for @gesucht_punkte.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, one{{n} Punkt} other{{n} Punkte}}'**
  String gesucht_punkte(int n);

  /// No description provided for @gesucht_treffer.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =0{Kein Treffer} one{Ein Treffer} other{{n} Treffer}}'**
  String gesucht_treffer(int n);

  /// No description provided for @gesucht_note_0.
  ///
  /// In de, this message translates to:
  /// **'Spurlos verschwunden. Kommt vor.'**
  String get gesucht_note_0;

  /// No description provided for @gesucht_note_1.
  ///
  /// In de, this message translates to:
  /// **'Eine erste heiße Spur.'**
  String get gesucht_note_1;

  /// No description provided for @gesucht_note_2.
  ///
  /// In de, this message translates to:
  /// **'Auf frischer Tat ertappt.'**
  String get gesucht_note_2;

  /// No description provided for @gesucht_note_3.
  ///
  /// In de, this message translates to:
  /// **'So etwas sieht man auf dem Revier selten.'**
  String get gesucht_note_3;

  /// No description provided for @gesucht_note_4.
  ///
  /// In de, this message translates to:
  /// **'Das ganze Revier steht auf und klatscht.'**
  String get gesucht_note_4;

  /// No description provided for @gesucht_neubest.
  ///
  /// In de, this message translates to:
  /// **'Neue Bestleistung in dieser Schublade!'**
  String get gesucht_neubest;

  /// No description provided for @gesucht_pruefen.
  ///
  /// In de, this message translates to:
  /// **'Stimmt alles? Tippt an, was anders war.'**
  String get gesucht_pruefen;

  /// No description provided for @gesucht_nichts.
  ///
  /// In de, this message translates to:
  /// **'Kein einziger Begriff. Das war eine sehr ruhige Runde.'**
  String get gesucht_nichts;

  /// No description provided for @gesucht_eintragen.
  ///
  /// In de, this message translates to:
  /// **'Ins Protokoll'**
  String get gesucht_eintragen;

  /// No description provided for @gesucht_stand.
  ///
  /// In de, this message translates to:
  /// **'Zwischenstand'**
  String get gesucht_stand;

  /// No description provided for @gesucht_pause.
  ///
  /// In de, this message translates to:
  /// **'Kurze Pause'**
  String get gesucht_pause;

  /// No description provided for @gesucht_pause_text.
  ///
  /// In de, this message translates to:
  /// **'Die Uhr steht. Niemand guckt auf das Wort!'**
  String get gesucht_pause_text;

  /// No description provided for @gesucht_weiterspielen.
  ///
  /// In de, this message translates to:
  /// **'Weiter geht es'**
  String get gesucht_weiterspielen;

  /// No description provided for @gesucht_runde_aus.
  ///
  /// In de, this message translates to:
  /// **'Runde beenden'**
  String get gesucht_runde_aus;

  /// No description provided for @gesucht_ende.
  ///
  /// In de, this message translates to:
  /// **'Aufgehängt!'**
  String get gesucht_ende;

  /// No description provided for @gesucht_ende_text.
  ///
  /// In de, this message translates to:
  /// **'Der neue Steckbrief hängt. Antippen zeigt ihn groß, von dort könnt ihr ihn verschicken.'**
  String get gesucht_ende_text;

  /// No description provided for @gesucht_nochmal.
  ///
  /// In de, this message translates to:
  /// **'Noch ein Spiel'**
  String get gesucht_nochmal;

  /// No description provided for @gesucht_steckbrief.
  ///
  /// In de, this message translates to:
  /// **'Gesucht'**
  String get gesucht_steckbrief;

  /// No description provided for @gesucht_wegen.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =0{wegen auffälliger Unauffälligkeit} one{wegen eines einzigen Treffers} other{wegen {n} Treffern an einem Abend}}'**
  String gesucht_wegen(int n);

  /// No description provided for @gesucht_und.
  ///
  /// In de, this message translates to:
  /// **'{a} und {b}'**
  String gesucht_und(String a, String b);

  /// No description provided for @gesucht_alle_wir.
  ///
  /// In de, this message translates to:
  /// **'Die ganze Bande'**
  String get gesucht_alle_wir;

  /// No description provided for @gesucht_spezialitaet.
  ///
  /// In de, this message translates to:
  /// **'Spezialität: {fach}'**
  String gesucht_spezialitaet(String fach);

  /// No description provided for @gesucht_zuletzt.
  ///
  /// In de, this message translates to:
  /// **'Zuletzt gesehen: {wo}'**
  String gesucht_zuletzt(String wo);

  /// No description provided for @gesucht_belohnung.
  ///
  /// In de, this message translates to:
  /// **'Belohnung'**
  String get gesucht_belohnung;

  /// No description provided for @gesucht_stempel.
  ///
  /// In de, this message translates to:
  /// **'Auf freiem Fuß'**
  String get gesucht_stempel;

  /// No description provided for @gesucht_teilen.
  ///
  /// In de, this message translates to:
  /// **'Steckbrief verschicken'**
  String get gesucht_teilen;

  /// No description provided for @gesucht_bande_0.
  ///
  /// In de, this message translates to:
  /// **'Klinkenputzer'**
  String get gesucht_bande_0;

  /// No description provided for @gesucht_bande_1.
  ///
  /// In de, this message translates to:
  /// **'Langfinger'**
  String get gesucht_bande_1;

  /// No description provided for @gesucht_bande_2.
  ///
  /// In de, this message translates to:
  /// **'Leisetreter'**
  String get gesucht_bande_2;

  /// No description provided for @gesucht_bande_3.
  ///
  /// In de, this message translates to:
  /// **'Spürnasen'**
  String get gesucht_bande_3;

  /// No description provided for @gesucht_bande_4.
  ///
  /// In de, this message translates to:
  /// **'Plaudertaschen'**
  String get gesucht_bande_4;

  /// No description provided for @gesucht_bande_5.
  ///
  /// In de, this message translates to:
  /// **'Nachteulen'**
  String get gesucht_bande_5;

  /// No description provided for @gesucht_bande_6.
  ///
  /// In de, this message translates to:
  /// **'Schlitzohren'**
  String get gesucht_bande_6;

  /// No description provided for @gesucht_bande_7.
  ///
  /// In de, this message translates to:
  /// **'Kichererbsen'**
  String get gesucht_bande_7;

  /// No description provided for @gesucht_umstellen.
  ///
  /// In de, this message translates to:
  /// **'Anders spielen'**
  String get gesucht_umstellen;

  /// No description provided for @gesucht_zeile.
  ///
  /// In de, this message translates to:
  /// **'Handy an die Stirn, und alle anderen reden mit Händen und Füßen. Nicken heißt richtig, Kopf in den Nacken heißt weiter.'**
  String get gesucht_zeile;

  /// No description provided for @gesucht_marke.
  ///
  /// In de, this message translates to:
  /// **'Ab zwei Leuten, ein Gerät'**
  String get gesucht_marke;

  /// No description provided for @gesucht_plakat_stand.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, one{Ein Steckbrief hängt schon} other{{n} Steckbriefe hängen schon}}'**
  String gesucht_plakat_stand(int n);

  /// Antwort im Gespräch in der Altstadt: sich zusammen ans Schachbrett setzen.
  ///
  /// In de, this message translates to:
  /// **'Eine Partie Schach?'**
  String get schach_frage;

  /// Antwort im Gespräch: eine angefangene Schachpartie fortsetzen.
  ///
  /// In de, this message translates to:
  /// **'Spielen wir unsere Partie weiter?'**
  String get schach_frage_weiter;

  /// Antwort im Gespräch mit der Kioskfrau: Schachaufgaben in ihrem Rätselheft lösen.
  ///
  /// In de, this message translates to:
  /// **'Zeigen Sie mir die Schachecke?'**
  String get schach_frage_heft;

  /// Name der Seite mit Schachaufgaben im Rätselheft.
  ///
  /// In de, this message translates to:
  /// **'Die Schachecke'**
  String get schach_ecke;

  /// Welche Schachaufgabe gerade dran ist.
  ///
  /// In de, this message translates to:
  /// **'Nummer {n} von {alle}'**
  String schach_nummer(int n, int alle);

  /// Schachaufgabe: in so vielen Zügen matt setzen.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{Weiß zieht und setzt sofort matt.} other{Weiß zieht und setzt in {n} Zügen matt.}}'**
  String schach_matt_in(int n);

  /// Knopf: die nächste Schachaufgabe.
  ///
  /// In de, this message translates to:
  /// **'Nächste Aufgabe'**
  String get schach_naechste;

  /// Knopf nach einer Schachpartie: gleich noch eine spielen.
  ///
  /// In de, this message translates to:
  /// **'Noch eine Partie'**
  String get schach_noch;

  /// Knopf beim Schach: einen guten Zug gezeigt bekommen.
  ///
  /// In de, this message translates to:
  /// **'Um Rat fragen'**
  String get schach_rat;

  /// Knopf beim Schach.
  ///
  /// In de, this message translates to:
  /// **'Zug zurücknehmen'**
  String get schach_zurueck;

  /// Knopf und Überschrift: Regeln für Schach.
  ///
  /// In de, this message translates to:
  /// **'So ziehen die Figuren'**
  String get schach_figuren;

  /// Knopf beim Schach: die Partie aufgeben.
  ///
  /// In de, this message translates to:
  /// **'Aufgeben'**
  String get schach_aufgeben;

  /// Knopf: das Schachbrett verlassen.
  ///
  /// In de, this message translates to:
  /// **'Aufstehen'**
  String get schach_aufstehen;

  /// Knopf: das Schachbrett verlassen, die Partie bleibt stehen.
  ///
  /// In de, this message translates to:
  /// **'Später weiterspielen'**
  String get schach_stehen_lassen;

  /// Beim Schach: der Spieler ist an der Reihe.
  ///
  /// In de, this message translates to:
  /// **'{farbe, select, weiss{Du bist am Zug, mit den hellen Figuren.} other{Du bist am Zug, mit den dunklen Figuren.}}'**
  String schach_dran(String farbe);

  /// Beim Schach: der Gegner ist an der Reihe.
  ///
  /// In de, this message translates to:
  /// **'{name} denkt nach.'**
  String schach_denkt(String name);

  /// Beim Schach: der eigene König ist bedroht.
  ///
  /// In de, this message translates to:
  /// **'Schach! Bring deinen König in Sicherheit.'**
  String get schach_im_schach;

  /// Ende einer Schachpartie.
  ///
  /// In de, this message translates to:
  /// **'Schachmatt. Du hast gewonnen.'**
  String get schach_matt_gewonnen;

  /// Ende einer Schachpartie.
  ///
  /// In de, this message translates to:
  /// **'Schachmatt. {name} hat gewonnen.'**
  String schach_matt_verloren(String name);

  /// Ende einer Schachpartie.
  ///
  /// In de, this message translates to:
  /// **'Patt. Niemand kann mehr ziehen, also gewinnt niemand.'**
  String get schach_patt;

  /// Ende einer Schachpartie.
  ///
  /// In de, this message translates to:
  /// **'Unentschieden. Mit so wenigen Figuren setzt niemand mehr matt.'**
  String get schach_zuwenig;

  /// Ende einer Schachpartie.
  ///
  /// In de, this message translates to:
  /// **'Unentschieden. Dieselbe Stellung stand jetzt dreimal auf dem Brett.'**
  String get schach_dreimal;

  /// Ende einer Schachpartie.
  ///
  /// In de, this message translates to:
  /// **'Unentschieden. Fünfzig Züge lang wurde nichts geschlagen.'**
  String get schach_lange;

  /// Nach dem Aufgeben beim Schach.
  ///
  /// In de, this message translates to:
  /// **'Diese Partie ist zu Ende.'**
  String get schach_abgebrochen;

  /// Bilanz mit einem Schachgegner.
  ///
  /// In de, this message translates to:
  /// **'Gewonnen {siege}, verloren {niederlagen}, unentschieden {remis}'**
  String schach_bilanz(int siege, int niederlagen, int remis);

  /// Beim Schach: Auswahl, wenn ein Bauer die letzte Reihe erreicht.
  ///
  /// In de, this message translates to:
  /// **'Was wird aus dem Bauern?'**
  String get schach_verwandeln;

  /// Für Bildschirmleser.
  ///
  /// In de, this message translates to:
  /// **'Schachbrett'**
  String get schach_brett;

  /// Für Bildschirmleser: eine Schachfigur und ihr Feld.
  ///
  /// In de, this message translates to:
  /// **'{figur, select, bauer{Bauer} springer{Springer} laeufer{Läufer} turm{Turm} dame{Dame} other{König}}, {farbe, select, weiss{hell} other{dunkel}}, {feld}'**
  String schach_stein(String figur, String farbe, String feld);

  /// Besondere Regeln beim Schach.
  ///
  /// In de, this message translates to:
  /// **'Rochade: Stehen König und Turm noch am Anfang, darf der König zwei Felder auf den Turm zu. Der Turm springt dann über ihn. Zwischen den beiden muss alles frei sein. Erreicht ein Bauer die letzte Reihe, wird er zu einer anderen Figur. Zieht ein Bauer zwei Felder an einem fremden Bauern vorbei, darf der ihn gleich im nächsten Zug schlagen. Er tut dann so, als wäre der andere nur ein Feld gegangen.'**
  String get schach_sonderregeln;

  /// Name eines Dings am Kanal: Dort hängt ein Magnet an einer Leine.
  ///
  /// In de, this message translates to:
  /// **'Eine Leine am Geländer'**
  String get kanal_leine;

  /// Aktion am Kanal: mit dem Magneten angeln.
  ///
  /// In de, this message translates to:
  /// **'Angeln'**
  String get kanal_angeln;

  /// Knopf am Kanal.
  ///
  /// In de, this message translates to:
  /// **'Den Magneten hinunterlassen'**
  String get kanal_hinunter;

  /// Eine Laterne, die nach und nach aus Schrott gebaut wird.
  ///
  /// In de, this message translates to:
  /// **'Die dreiundzwanzigste Laterne'**
  String get kanal_laterne;

  /// Name der Aufgabe, bei der man alte Sachen aus dem Kanal zieht.
  ///
  /// In de, this message translates to:
  /// **'Magnetangeln'**
  String get kanal_titel;

  /// Anleitung beim Magnetangeln.
  ///
  /// In de, this message translates to:
  /// **'Hol heraus, was unten liegt. Je schwerer etwas ist, desto langsamer.'**
  String get kanal_auftrag;

  /// Überschrift: was man aus dem Kanal gezogen hat.
  ///
  /// In de, this message translates to:
  /// **'Dein Fang'**
  String get kanal_fang;

  /// Hinweis bei einem Fund, der jemandem in der Stadt gehört.
  ///
  /// In de, this message translates to:
  /// **'Das fehlt bestimmt jemandem. Es ist in deiner Tasche.'**
  String get kanal_fehlt_jemandem;

  /// So viel Schrott ist heute dabei.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{Ein Stück Schrott} other{{n} Stück Schrott}}'**
  String kanal_schrott(int n);

  /// Fortschritt: so viel Schrott hat Wanda schon für ihre Laterne.
  ///
  /// In de, this message translates to:
  /// **'Schrott für die Laterne: {n} von {alle}'**
  String kanal_schrott_laterne(int n, int alle);

  /// Überschrift über einem Brief.
  ///
  /// In de, this message translates to:
  /// **'Post vom Angelverein'**
  String get kanal_post;

  /// Knopf: eine eiserne Kassette öffnen.
  ///
  /// In de, this message translates to:
  /// **'Aufmachen'**
  String get kanal_aufmachen;

  /// Überschrift im Notizbuch: die Sammlung der Funde.
  ///
  /// In de, this message translates to:
  /// **'Aus dem Kanal'**
  String get kanal_sammlung;

  /// Im Notizbuch bei einem Fund, den man noch nicht hat.
  ///
  /// In de, this message translates to:
  /// **'Das liegt noch unten.'**
  String get kanal_noch_unten;

  /// Im Notizbuch bei einem Fund, den man zurückgebracht hat.
  ///
  /// In de, this message translates to:
  /// **'Zurückgegeben an {name}.'**
  String kanal_zurueckgegeben(String name);

  /// Erklärung im Notizbuch.
  ///
  /// In de, this message translates to:
  /// **'Drei Leinen hängen unten am Kanal am Geländer. Tippe ein Fundstück an, um es dir noch einmal anzusehen.'**
  String get kanal_tipp;

  /// No description provided for @pass_titel.
  ///
  /// In de, this message translates to:
  /// **'Blinde Passagiere'**
  String get pass_titel;

  /// No description provided for @pass_unter.
  ///
  /// In de, this message translates to:
  /// **'Am Tisch der Kapitänin sitzen Leute ohne Fahrkarte. Wer lügt, verrät sich.'**
  String get pass_unter;

  /// No description provided for @pass_zum_hafen.
  ///
  /// In de, this message translates to:
  /// **'Zum Hafen'**
  String get pass_zum_hafen;

  /// No description provided for @pass_erste.
  ///
  /// In de, this message translates to:
  /// **'Die erste Überfahrt'**
  String get pass_erste;

  /// No description provided for @pass_neue.
  ///
  /// In de, this message translates to:
  /// **'Neue Überfahrt'**
  String get pass_neue;

  /// No description provided for @pass_weiterfahren.
  ///
  /// In de, this message translates to:
  /// **'Weiterfahren: {route}, Abend {tag}'**
  String pass_weiterfahren(int tag, String route);

  /// No description provided for @pass_willkommen.
  ///
  /// In de, this message translates to:
  /// **'Willkommen an Bord der Kormoran. Sie sind ab heute mein Zahlmeister, und beim Abendessen sitzen mehr Leute am Tisch als auf meiner Liste.'**
  String get pass_willkommen;

  /// No description provided for @pass_wieder_da.
  ///
  /// In de, this message translates to:
  /// **'Da sind Sie ja wieder. Die Kormoran liegt unter Dampf, Fiete hat Suppe gekocht.'**
  String get pass_wieder_da;

  /// No description provided for @pass_neue_seite.
  ///
  /// In de, this message translates to:
  /// **'In meinem Logbuch steht eine neue Seite. Lesen Sie ruhig, ich schaue so lange aufs Wasser.'**
  String get pass_neue_seite;

  /// No description provided for @pass_kapitaenstisch.
  ///
  /// In de, this message translates to:
  /// **'Tisch der Kapitänin'**
  String get pass_kapitaenstisch;

  /// No description provided for @pass_schiff.
  ///
  /// In de, this message translates to:
  /// **'Dampfschiff Kormoran'**
  String get pass_schiff;

  /// No description provided for @pass_tagestisch.
  ///
  /// In de, this message translates to:
  /// **'Tisch des Tages'**
  String get pass_tagestisch;

  /// No description provided for @pass_tagestisch_text.
  ///
  /// In de, this message translates to:
  /// **'Heute für alle derselbe Tisch. Drei Sterne ohne Fehler und ohne Rat.'**
  String get pass_tagestisch_text;

  /// No description provided for @pass_tagestisch_fertig.
  ///
  /// In de, this message translates to:
  /// **'Für heute gelöst. Morgen ist neu gedeckt.'**
  String get pass_tagestisch_fertig;

  /// No description provided for @pass_einzeln.
  ///
  /// In de, this message translates to:
  /// **'Ein einzelner Tisch'**
  String get pass_einzeln;

  /// No description provided for @pass_einzeln_text.
  ///
  /// In de, this message translates to:
  /// **'Ein Abend ohne Überfahrt, von klein bis Kapitänsdinner.'**
  String get pass_einzeln_text;

  /// No description provided for @pass_einzeln_unter.
  ///
  /// In de, this message translates to:
  /// **'Jeder Tisch ist neu ausgelost und geht immer auf.'**
  String get pass_einzeln_unter;

  /// No description provided for @pass_tisch_klein.
  ///
  /// In de, this message translates to:
  /// **'Sechs am Tisch'**
  String get pass_tisch_klein;

  /// No description provided for @pass_tisch_mittel.
  ///
  /// In de, this message translates to:
  /// **'Acht am Tisch'**
  String get pass_tisch_mittel;

  /// No description provided for @pass_tisch_gross.
  ///
  /// In de, this message translates to:
  /// **'Zehn am Tisch'**
  String get pass_tisch_gross;

  /// No description provided for @pass_tisch_dinner.
  ///
  /// In de, this message translates to:
  /// **'Kapitänsdinner'**
  String get pass_tisch_dinner;

  /// No description provided for @pass_groesse_klein.
  ///
  /// In de, this message translates to:
  /// **'Eine Person hat keine Karte. Fünf Minuten.'**
  String get pass_groesse_klein;

  /// No description provided for @pass_groesse_mittel.
  ///
  /// In de, this message translates to:
  /// **'Zwei haben keine Karte, und jemand spielt einen fremden Beruf.'**
  String get pass_groesse_mittel;

  /// No description provided for @pass_groesse_gross.
  ///
  /// In de, this message translates to:
  /// **'Drei haben keine Karte. Manchmal schaukelt es dabei.'**
  String get pass_groesse_gross;

  /// No description provided for @pass_groesse_dinner.
  ///
  /// In de, this message translates to:
  /// **'Zwölf Plätze, vier ohne Karte, darunter ein großer Name.'**
  String get pass_groesse_dinner;

  /// No description provided for @pass_noch_ein_tisch.
  ///
  /// In de, this message translates to:
  /// **'Noch ein Tisch'**
  String get pass_noch_ein_tisch;

  /// No description provided for @pass_nochmal.
  ///
  /// In de, this message translates to:
  /// **'Noch einmal'**
  String get pass_nochmal;

  /// No description provided for @pass_kartei.
  ///
  /// In de, this message translates to:
  /// **'Passagierkartei'**
  String get pass_kartei;

  /// No description provided for @pass_kartei_stand.
  ///
  /// In de, this message translates to:
  /// **'{da} von {alle} Leuten ohne Karte gefunden'**
  String pass_kartei_stand(int da, int alle);

  /// No description provided for @pass_kartei_leer.
  ///
  /// In de, this message translates to:
  /// **'Noch nicht gefunden'**
  String get pass_kartei_leer;

  /// No description provided for @pass_kartei_grund.
  ///
  /// In de, this message translates to:
  /// **'Warum ohne Karte?'**
  String get pass_kartei_grund;

  /// No description provided for @pass_kartei_karte.
  ///
  /// In de, this message translates to:
  /// **'Die Postkarte'**
  String get pass_kartei_karte;

  /// No description provided for @pass_stempel_nach.
  ///
  /// In de, this message translates to:
  /// **'Nachgelöst'**
  String get pass_stempel_nach;

  /// No description provided for @pass_stempel_mit.
  ///
  /// In de, this message translates to:
  /// **'Gültig'**
  String get pass_stempel_mit;

  /// No description provided for @pass_stempel_ohne.
  ///
  /// In de, this message translates to:
  /// **'Keine Karte'**
  String get pass_stempel_ohne;

  /// No description provided for @pass_logbuch.
  ///
  /// In de, this message translates to:
  /// **'Logbuch'**
  String get pass_logbuch;

  /// No description provided for @pass_logbuch_stand.
  ///
  /// In de, this message translates to:
  /// **'{da} von {alle} Seiten. Jede geschaffte Überfahrt bringt eine neue.'**
  String pass_logbuch_stand(int da, int alle);

  /// No description provided for @pass_logbuch_text.
  ///
  /// In de, this message translates to:
  /// **'Kapitänin Mewes schreibt nicht viel. Aber sie schreibt alles auf.'**
  String get pass_logbuch_text;

  /// No description provided for @pass_logbuch_lesen.
  ///
  /// In de, this message translates to:
  /// **'Neue Seite im Logbuch'**
  String get pass_logbuch_lesen;

  /// No description provided for @pass_ungelesen.
  ///
  /// In de, this message translates to:
  /// **'Noch nicht gelesen'**
  String get pass_ungelesen;

  /// No description provided for @pass_seite.
  ///
  /// In de, this message translates to:
  /// **'Seite {n} von {alle}'**
  String pass_seite(int n, int alle);

  /// No description provided for @pass_seite_zu.
  ///
  /// In de, this message translates to:
  /// **'Seite {n}'**
  String pass_seite_zu(int n);

  /// No description provided for @pass_seite_zu_text.
  ///
  /// In de, this message translates to:
  /// **'Nach der nächsten geschafften Überfahrt'**
  String get pass_seite_zu_text;

  /// No description provided for @pass_umblaettern.
  ///
  /// In de, this message translates to:
  /// **'Umblättern'**
  String get pass_umblaettern;

  /// No description provided for @pass_wohin.
  ///
  /// In de, this message translates to:
  /// **'Wohin soll es gehen?'**
  String get pass_wohin;

  /// No description provided for @pass_alte_endet.
  ///
  /// In de, this message translates to:
  /// **'Wenn du ablegst, ist deine angefangene Überfahrt zu Ende.'**
  String get pass_alte_endet;

  /// No description provided for @pass_ablegen.
  ///
  /// In de, this message translates to:
  /// **'Ablegen'**
  String get pass_ablegen;

  /// No description provided for @pass_route_zu.
  ///
  /// In de, this message translates to:
  /// **'Erst in „{route}“ ankommen'**
  String pass_route_zu(String route);

  /// No description provided for @pass_wind.
  ///
  /// In de, this message translates to:
  /// **'Windstärke {n}'**
  String pass_wind(int n);

  /// No description provided for @pass_windstille.
  ///
  /// In de, this message translates to:
  /// **'Windstille'**
  String get pass_windstille;

  /// No description provided for @pass_windstille_text.
  ///
  /// In de, this message translates to:
  /// **'Es gelten nur die üblichen Regeln.'**
  String get pass_windstille_text;

  /// No description provided for @pass_wind_mehr.
  ///
  /// In de, this message translates to:
  /// **'Mehr Wind'**
  String get pass_wind_mehr;

  /// No description provided for @pass_wind_weniger.
  ///
  /// In de, this message translates to:
  /// **'Weniger Wind'**
  String get pass_wind_weniger;

  /// No description provided for @pass_tag.
  ///
  /// In de, this message translates to:
  /// **'Abend {n} von {alle}'**
  String pass_tag(int n, int alle);

  /// No description provided for @pass_karte_text.
  ///
  /// In de, this message translates to:
  /// **'Such dir aus, wo wir heute anlegen. Du siehst auch, wie das Wetter am Abend wird.'**
  String get pass_karte_text;

  /// No description provided for @pass_kurs.
  ///
  /// In de, this message translates to:
  /// **'Kurs setzen'**
  String get pass_kurs;

  /// No description provided for @pass_wetter_abends.
  ///
  /// In de, this message translates to:
  /// **'Heute Abend: {wetter}'**
  String pass_wetter_abends(String wetter);

  /// No description provided for @pass_mannschaft.
  ///
  /// In de, this message translates to:
  /// **'Deine Mannschaft'**
  String get pass_mannschaft;

  /// No description provided for @pass_kojen_frei.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, one{Eine Koje ist frei. Wer ohne Karte erwischt wird, darf anheuern.} other{{n} Kojen sind frei. Wer ohne Karte erwischt wird, darf anheuern.}}'**
  String pass_kojen_frei(int n);

  /// No description provided for @pass_sachen.
  ///
  /// In de, this message translates to:
  /// **'In deinem Seesack'**
  String get pass_sachen;

  /// No description provided for @pass_sack_voll.
  ///
  /// In de, this message translates to:
  /// **'Dein Seesack ist voll.'**
  String get pass_sack_voll;

  /// No description provided for @pass_knoepfe.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, one{1 Messingknopf} other{{n} Messingknöpfe}}'**
  String pass_knoepfe(int n);

  /// No description provided for @pass_geduld.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, one{Die Geduld der Kapitänin reicht noch für 1 Fehler} other{Die Geduld der Kapitänin reicht noch für {n} Fehler}}'**
  String pass_geduld(int n);

  /// No description provided for @pass_gekauft.
  ///
  /// In de, this message translates to:
  /// **'Gekauft'**
  String get pass_gekauft;

  /// No description provided for @pass_blumen.
  ///
  /// In de, this message translates to:
  /// **'Einmal mehr Geduld bei der Kapitänin.'**
  String get pass_blumen;

  /// No description provided for @pass_kombuese_text.
  ///
  /// In de, this message translates to:
  /// **'Setzen Sie sich. Hier unten fragt niemand nach Fahrkarten, hier fragt nur Fiete, wer Kartoffeln schält.'**
  String get pass_kombuese_text;

  /// No description provided for @pass_schaelen.
  ///
  /// In de, this message translates to:
  /// **'Kartoffeln schälen'**
  String get pass_schaelen;

  /// No description provided for @pass_schaelen_text.
  ///
  /// In de, this message translates to:
  /// **'Die Kapitänin sieht es und freut sich: einmal mehr Geduld.'**
  String get pass_schaelen_text;

  /// No description provided for @pass_schaelen_danach.
  ///
  /// In de, this message translates to:
  /// **'Zwei Eimer, und nur ein Pflaster. Ich habe schon Schlimmeres eingestellt.'**
  String get pass_schaelen_danach;

  /// No description provided for @pass_schlafen.
  ///
  /// In de, this message translates to:
  /// **'Die Mannschaft ausschlafen lassen'**
  String get pass_schlafen;

  /// No description provided for @pass_schlafen_text.
  ///
  /// In de, this message translates to:
  /// **'Danach können alle ihr Talent gleich wieder einsetzen.'**
  String get pass_schlafen_text;

  /// No description provided for @pass_schlafen_danach.
  ///
  /// In de, this message translates to:
  /// **'Bis Mittag kein Mucks aus den Kojen. Jetzt sind alle wieder zu gebrauchen.'**
  String get pass_schlafen_danach;

  /// No description provided for @pass_suppe.
  ///
  /// In de, this message translates to:
  /// **'Suppe austeilen'**
  String get pass_suppe;

  /// No description provided for @pass_suppe_text.
  ///
  /// In de, this message translates to:
  /// **'Die Gäste geben Trinkgeld: drei Knöpfe.'**
  String get pass_suppe_text;

  /// No description provided for @pass_suppe_danach.
  ///
  /// In de, this message translates to:
  /// **'Alles leer, sogar der Topf vom Personal. Hier sind Ihre Knöpfe.'**
  String get pass_suppe_danach;

  /// No description provided for @pass_insel_danach.
  ///
  /// In de, this message translates to:
  /// **'{sache} liegt jetzt in deinem Seesack.'**
  String pass_insel_danach(String sache);

  /// No description provided for @pass_kaffee_text.
  ///
  /// In de, this message translates to:
  /// **'Fünf Leute am Kuchentisch, jemand hat keine Karte. Du darfst einmal fragen. Liegst du richtig, gibt es fünf Knöpfe.'**
  String get pass_kaffee_text;

  /// No description provided for @pass_kaffee_los.
  ///
  /// In de, this message translates to:
  /// **'Setz dich dazu'**
  String get pass_kaffee_los;

  /// No description provided for @pass_kaffee_gut.
  ///
  /// In de, this message translates to:
  /// **'Richtig gefragt. Fünf Knöpfe liegen auf der Untertasse, und ein Stück Kuchen gibt es auch.'**
  String get pass_kaffee_gut;

  /// No description provided for @pass_kaffee_schlecht.
  ///
  /// In de, this message translates to:
  /// **'Falsch gefragt. Kuchen gibt es trotzdem, nur eben ohne Knöpfe.'**
  String get pass_kaffee_schlecht;

  /// No description provided for @pass_post_knoepfe.
  ///
  /// In de, this message translates to:
  /// **'Vier Knöpfe im Umschlag'**
  String get pass_post_knoepfe;

  /// No description provided for @pass_post_danach.
  ///
  /// In de, this message translates to:
  /// **'Du steckst alles ein und heftest die Karte über deine Koje.'**
  String get pass_post_danach;

  /// No description provided for @pass_zu_tisch.
  ///
  /// In de, this message translates to:
  /// **'Zu Tisch'**
  String get pass_zu_tisch;

  /// No description provided for @pass_weiter.
  ///
  /// In de, this message translates to:
  /// **'Weiter'**
  String get pass_weiter;

  /// No description provided for @pass_und.
  ///
  /// In de, this message translates to:
  /// **'und'**
  String get pass_und;

  /// No description provided for @pass_vorspann.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, other{Heute sitzen {n} Leute am Tisch.}}'**
  String pass_vorspann(int n);

  /// No description provided for @pass_grundregel.
  ///
  /// In de, this message translates to:
  /// **'Wer eine Karte hat, sagt die Wahrheit. Tippe die Leute an und höre ihnen zu. Wen du erwischen willst, fragst du nach der Fahrkarte.'**
  String get pass_grundregel;

  /// No description provided for @pass_anfang.
  ///
  /// In de, this message translates to:
  /// **'Tippen Sie jemanden an und hören Sie zu. Und lächeln Sie dabei.'**
  String get pass_anfang;

  /// No description provided for @pass_weiter_tippen.
  ///
  /// In de, this message translates to:
  /// **'Hören Sie weiter zu. Früher oder später passen zwei Geschichten nicht zusammen.'**
  String get pass_weiter_tippen;

  /// No description provided for @pass_ohne_am_tisch.
  ///
  /// In de, this message translates to:
  /// **'Ohne Karte am Tisch:'**
  String get pass_ohne_am_tisch;

  /// No description provided for @pass_noch_ohne.
  ///
  /// In de, this message translates to:
  /// **'ohne Karte'**
  String get pass_noch_ohne;

  /// No description provided for @pass_noch_nicht_gehoert.
  ///
  /// In de, this message translates to:
  /// **'Du hast noch nicht mit dieser Person gesprochen.'**
  String get pass_noch_nicht_gehoert;

  /// No description provided for @pass_stumm_noch.
  ///
  /// In de, this message translates to:
  /// **'noch nicht angehört'**
  String get pass_stumm_noch;

  /// No description provided for @pass_mit.
  ///
  /// In de, this message translates to:
  /// **'hat eine Karte'**
  String get pass_mit;

  /// No description provided for @pass_ohne.
  ///
  /// In de, this message translates to:
  /// **'hat keine Karte'**
  String get pass_ohne;

  /// No description provided for @pass_fraglich.
  ///
  /// In de, this message translates to:
  /// **'fraglich'**
  String get pass_fraglich;

  /// No description provided for @pass_du_glaubst.
  ///
  /// In de, this message translates to:
  /// **'dein Zeichen: {was}'**
  String pass_du_glaubst(String was);

  /// No description provided for @pass_passt_nicht.
  ///
  /// In de, this message translates to:
  /// **'passt nicht zu deinen Zeichen'**
  String get pass_passt_nicht;

  /// No description provided for @pass_streit.
  ///
  /// In de, this message translates to:
  /// **'Das passt nicht zu deinen Zeichen.'**
  String get pass_streit;

  /// No description provided for @pass_heiser.
  ///
  /// In de, this message translates to:
  /// **'{name} hat heute keine Stimme und winkt nur freundlich.'**
  String pass_heiser(String name);

  /// No description provided for @pass_vielleicht.
  ///
  /// In de, this message translates to:
  /// **'vielleicht {name}'**
  String pass_vielleicht(String name);

  /// No description provided for @pass_leute_zeigen.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, one{Auf jemanden zeigen} other{Auf {n} Leute zeigen}}'**
  String pass_leute_zeigen(int n);

  /// No description provided for @pass_zeige.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, one{Tippe die Person an.} other{Tippe noch {n} Leute an.}}'**
  String pass_zeige(int n);

  /// No description provided for @pass_doch_nicht.
  ///
  /// In de, this message translates to:
  /// **'Doch nicht'**
  String get pass_doch_nicht;

  /// No description provided for @pass_regel_zeigen.
  ///
  /// In de, this message translates to:
  /// **'Was dieser Beruf kann'**
  String get pass_regel_zeigen;

  /// No description provided for @pass_notizblock.
  ///
  /// In de, this message translates to:
  /// **'Notizblock'**
  String get pass_notizblock;

  /// No description provided for @pass_notizblock_leer.
  ///
  /// In de, this message translates to:
  /// **'Noch ist alles leer. Hier steht später, wer was gesagt hat.'**
  String get pass_notizblock_leer;

  /// No description provided for @pass_zeichen_mit.
  ///
  /// In de, this message translates to:
  /// **'Hat eine Karte'**
  String get pass_zeichen_mit;

  /// No description provided for @pass_zeichen_fraglich.
  ///
  /// In de, this message translates to:
  /// **'Fraglich'**
  String get pass_zeichen_fraglich;

  /// No description provided for @pass_zeichen_ohne.
  ///
  /// In de, this message translates to:
  /// **'Hat keine Karte'**
  String get pass_zeichen_ohne;

  /// No description provided for @pass_karte_bitte.
  ///
  /// In de, this message translates to:
  /// **'Die Fahrkarte, bitte!'**
  String get pass_karte_bitte;

  /// No description provided for @pass_karte_von.
  ///
  /// In de, this message translates to:
  /// **'{name}, die Fahrkarte, bitte!'**
  String pass_karte_von(String name);

  /// No description provided for @pass_mit_titel.
  ///
  /// In de, this message translates to:
  /// **'Eine gültige Karte'**
  String get pass_mit_titel;

  /// No description provided for @pass_ohne_titel.
  ///
  /// In de, this message translates to:
  /// **'Keine Fahrkarte!'**
  String get pass_ohne_titel;

  /// No description provided for @pass_geschuetzt.
  ///
  /// In de, this message translates to:
  /// **'Das war nichts. Aber jemand aus Ihrer Mannschaft hat es mit einem Witz gerettet, und ich habe gelacht.'**
  String get pass_geschuetzt;

  /// No description provided for @pass_ruht.
  ///
  /// In de, this message translates to:
  /// **'Ruht sich noch aus.'**
  String get pass_ruht;

  /// No description provided for @pass_zu_dunkel.
  ///
  /// In de, this message translates to:
  /// **'Das Licht reicht für kein weiteres Gespräch. Jetzt müssen Sie mit dem auskommen, was Sie wissen.'**
  String get pass_zu_dunkel;

  /// No description provided for @pass_licht.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =0{Kein Licht mehr} one{Licht für 1 Gespräch} other{Licht für {n} Gespräche}}'**
  String pass_licht(int n);

  /// No description provided for @pass_rat.
  ///
  /// In de, this message translates to:
  /// **'Rat der Kapitänin'**
  String get pass_rat;

  /// No description provided for @pass_rat_preis.
  ///
  /// In de, this message translates to:
  /// **'Rat der Kapitänin für {n} Knöpfe'**
  String pass_rat_preis(int n);

  /// No description provided for @pass_rat_zu_teuer.
  ///
  /// In de, this message translates to:
  /// **'Mein Rat kostet {n} Knöpfe. So viele klimpern bei Ihnen gerade nicht.'**
  String pass_rat_zu_teuer(int n);

  /// No description provided for @pass_rat_mehr.
  ///
  /// In de, this message translates to:
  /// **'Aus dem, was Sie bis jetzt wissen, folgt noch nichts Sicheres. Hören Sie erst noch jemandem zu.'**
  String get pass_rat_mehr;

  /// No description provided for @pass_rat_nichts.
  ///
  /// In de, this message translates to:
  /// **'Mehr verraten die Sätze nicht. Jetzt hilft nur noch Ihre Nase.'**
  String get pass_rat_nichts;

  /// No description provided for @pass_rat_allen.
  ///
  /// In de, this message translates to:
  /// **'allen zusammen'**
  String get pass_rat_allen;

  /// No description provided for @pass_rat_aus.
  ///
  /// In de, this message translates to:
  /// **'Hören Sie noch einmal genau hin, was von {namen} kam.'**
  String pass_rat_aus(String namen, int n);

  /// No description provided for @pass_rat_ohne.
  ///
  /// In de, this message translates to:
  /// **'Dann kann {name} gar keine Karte haben.'**
  String pass_rat_ohne(String name);

  /// No description provided for @pass_rat_mit.
  ///
  /// In de, this message translates to:
  /// **'Dann hat {name} ganz sicher eine Karte.'**
  String pass_rat_mit(String name);

  /// No description provided for @pass_notiz_tasche_mit.
  ///
  /// In de, this message translates to:
  /// **'In der Tasche von {name} steckt eine Karte.'**
  String pass_notiz_tasche_mit(String name);

  /// No description provided for @pass_notiz_tasche_ohne.
  ///
  /// In de, this message translates to:
  /// **'In der Tasche von {name} steckt keine Karte.'**
  String pass_notiz_tasche_ohne(String name);

  /// No description provided for @pass_notiz_gleich.
  ///
  /// In de, this message translates to:
  /// **'{namen}: beide gleich.'**
  String pass_notiz_gleich(String namen);

  /// No description provided for @pass_notiz_verschieden.
  ///
  /// In de, this message translates to:
  /// **'{namen}: eine Karte, eine keine.'**
  String pass_notiz_verschieden(String namen);

  /// No description provided for @pass_notiz_dreier_ja.
  ///
  /// In de, this message translates to:
  /// **'{namen}: mindestens eine Person ohne Karte.'**
  String pass_notiz_dreier_ja(String namen);

  /// No description provided for @pass_notiz_dreier_nein.
  ///
  /// In de, this message translates to:
  /// **'{namen}: alle mit Karte.'**
  String pass_notiz_dreier_nein(String namen);

  /// No description provided for @pass_notiz_ehrlicher.
  ///
  /// In de, this message translates to:
  /// **'{name} hat ganz sicher eine Karte.'**
  String pass_notiz_ehrlicher(String name);

  /// No description provided for @pass_notiz_falsche.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =0{Bisher hat niemand etwas Falsches gesagt.} one{Bisher war 1 Satz falsch.} other{Bisher waren {n} Sätze falsch.}}'**
  String pass_notiz_falsche(int n);

  /// No description provided for @pass_notiz_verwirrt.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, one{Durcheinander, aber mit Karte: {namen}.} other{Durcheinander, aber mit Karte: {namen}.}}'**
  String pass_notiz_verwirrt(int n, String namen);

  /// No description provided for @pass_notiz_verwirrt_keiner.
  ///
  /// In de, this message translates to:
  /// **'Niemand am Tisch ist durcheinander.'**
  String get pass_notiz_verwirrt_keiner;

  /// No description provided for @pass_merkmal_hut.
  ///
  /// In de, this message translates to:
  /// **'Hut'**
  String get pass_merkmal_hut;

  /// No description provided for @pass_merkmal_brille.
  ///
  /// In de, this message translates to:
  /// **'Brille'**
  String get pass_merkmal_brille;

  /// No description provided for @pass_merkmal_bart.
  ///
  /// In de, this message translates to:
  /// **'Bart'**
  String get pass_merkmal_bart;

  /// No description provided for @pass_merkmal_rot.
  ///
  /// In de, this message translates to:
  /// **'rotes Haar'**
  String get pass_merkmal_rot;

  /// No description provided for @pass_merkmal_grau.
  ///
  /// In de, this message translates to:
  /// **'graues Haar'**
  String get pass_merkmal_grau;

  /// No description provided for @pass_heuern.
  ///
  /// In de, this message translates to:
  /// **'An Bord behalten'**
  String get pass_heuern;

  /// No description provided for @pass_heuern_statt.
  ///
  /// In de, this message translates to:
  /// **'Statt {name} ({kann})'**
  String pass_heuern_statt(String name, String kann);

  /// No description provided for @pass_in_kombuese.
  ///
  /// In de, this message translates to:
  /// **'In die Kombüse, gegen drei Knöpfe'**
  String get pass_in_kombuese;

  /// No description provided for @pass_alle_gefunden.
  ///
  /// In de, this message translates to:
  /// **'Alle gefunden'**
  String get pass_alle_gefunden;

  /// No description provided for @pass_anlegen.
  ///
  /// In de, this message translates to:
  /// **'Anlegen'**
  String get pass_anlegen;

  /// No description provided for @pass_morgen.
  ///
  /// In de, this message translates to:
  /// **'Zum nächsten Morgen'**
  String get pass_morgen;

  /// No description provided for @pass_trinkgeld.
  ///
  /// In de, this message translates to:
  /// **'Trinkgeld'**
  String get pass_trinkgeld;

  /// No description provided for @pass_posten_grund.
  ///
  /// In de, this message translates to:
  /// **'Ein ruhiger Abend'**
  String get pass_posten_grund;

  /// No description provided for @pass_posten_ungehoert.
  ///
  /// In de, this message translates to:
  /// **'Leute, die du nicht stören musstest'**
  String get pass_posten_ungehoert;

  /// No description provided for @pass_posten_wetter.
  ///
  /// In de, this message translates to:
  /// **'Schlechtes Wetter'**
  String get pass_posten_wetter;

  /// No description provided for @pass_posten_sauber.
  ///
  /// In de, this message translates to:
  /// **'Niemanden zu Unrecht gefragt'**
  String get pass_posten_sauber;

  /// No description provided for @pass_posten_mannschaft.
  ///
  /// In de, this message translates to:
  /// **'Deine Mannschaft'**
  String get pass_posten_mannschaft;

  /// No description provided for @pass_posten_summe.
  ///
  /// In de, this message translates to:
  /// **'Zusammen'**
  String get pass_posten_summe;

  /// No description provided for @pass_so_war_es.
  ///
  /// In de, this message translates to:
  /// **'So war es wirklich'**
  String get pass_so_war_es;

  /// No description provided for @pass_war_mit.
  ///
  /// In de, this message translates to:
  /// **'hatte eine Karte'**
  String get pass_war_mit;

  /// No description provided for @pass_war_seekrank.
  ///
  /// In de, this message translates to:
  /// **'hatte eine Karte und war seekrank'**
  String get pass_war_seekrank;

  /// No description provided for @pass_war_verwirrt.
  ///
  /// In de, this message translates to:
  /// **'hatte eine Karte und war durcheinander'**
  String get pass_war_verwirrt;

  /// No description provided for @pass_ende_kombuese.
  ///
  /// In de, this message translates to:
  /// **'Ab in die Kombüse'**
  String get pass_ende_kombuese;

  /// No description provided for @pass_ende_da.
  ///
  /// In de, this message translates to:
  /// **'Angekommen in {ort}'**
  String pass_ende_da(String ort);

  /// No description provided for @pass_ende_gut.
  ///
  /// In de, this message translates to:
  /// **'Alle Leute an Bord haben jetzt eine Karte, und alle hatten Suppe. Mehr kann man von einem Schiff nicht verlangen.'**
  String get pass_ende_gut;

  /// No description provided for @pass_ende_gefunden.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, one{Eine Person ohne Karte gefunden} other{{n} Leute ohne Karte gefunden}}'**
  String pass_ende_gefunden(int n);

  /// No description provided for @pass_neue_berufe.
  ///
  /// In de, this message translates to:
  /// **'Ab jetzt auch an Bord'**
  String get pass_neue_berufe;

  /// No description provided for @pass_verschicken.
  ///
  /// In de, this message translates to:
  /// **'Weitersagen'**
  String get pass_verschicken;

  /// No description provided for @pass_verschicken_text.
  ///
  /// In de, this message translates to:
  /// **'Angekommen: {route}, Windstärke {wind}. {n, plural, one{Eine Person} other{{n} Leute}} ohne Fahrkarte gefunden, alle hatten einen guten Grund.'**
  String pass_verschicken_text(String route, int wind, int n);

  /// No description provided for @pass_tag_teilen.
  ///
  /// In de, this message translates to:
  /// **'Blinde Passagiere, {tag}: {sterne}. Ich habe {n} Leuten zugehört. Und du?'**
  String pass_tag_teilen(String tag, String sterne, int n);

  /// No description provided for @pass_zeile.
  ///
  /// In de, this message translates to:
  /// **'Beim Abendessen auf der Kormoran sitzen Leute ohne Fahrkarte. Hör zu, wer sich verplappert.'**
  String get pass_zeile;

  /// No description provided for @pass_marke.
  ///
  /// In de, this message translates to:
  /// **'Allein auf See'**
  String get pass_marke;

  /// No description provided for @pass_an_bord.
  ///
  /// In de, this message translates to:
  /// **'An Bord gehen'**
  String get pass_an_bord;

  /// No description provided for @pass_zurueck_an_bord.
  ///
  /// In de, this message translates to:
  /// **'Zurück an Bord'**
  String get pass_zurueck_an_bord;

  /// No description provided for @pass_plakat_stand.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, one{1 Person ohne Karte gefunden} other{{n} Leute ohne Karte gefunden}}'**
  String pass_plakat_stand(int n);

  /// No description provided for @pass_kurz_mit.
  ///
  /// In de, this message translates to:
  /// **'Karte'**
  String get pass_kurz_mit;

  /// No description provided for @pass_kurz_ohne.
  ///
  /// In de, this message translates to:
  /// **'Keine'**
  String get pass_kurz_ohne;

  /// No description provided for @pass_einsetzen.
  ///
  /// In de, this message translates to:
  /// **'Jetzt einsetzen'**
  String get pass_einsetzen;

  /// No description provided for @kino_zuzweit.
  ///
  /// In de, this message translates to:
  /// **'Zu zweit'**
  String get kino_zuzweit;

  /// No description provided for @kino_zuzweit_text.
  ///
  /// In de, this message translates to:
  /// **'Eine Person dreht die Kurbel, die andere spielt. Und manchmal klemmt der Film.'**
  String get kino_zuzweit_text;

  /// No description provided for @kino_kurbel_los.
  ///
  /// In de, this message translates to:
  /// **'Drehen!'**
  String get kino_kurbel_los;

  /// No description provided for @kino_kurbel_schneller.
  ///
  /// In de, this message translates to:
  /// **'Schneller!'**
  String get kino_kurbel_schneller;

  /// No description provided for @kino_kurbel_ruhiger.
  ///
  /// In de, this message translates to:
  /// **'Ruhiger!'**
  String get kino_kurbel_ruhiger;

  /// No description provided for @kino_kurbel_gut.
  ///
  /// In de, this message translates to:
  /// **'Genau so!'**
  String get kino_kurbel_gut;

  /// No description provided for @kino_kurbel_klemmt.
  ///
  /// In de, this message translates to:
  /// **'Klemmt! Zurück!'**
  String get kino_kurbel_klemmt;

  /// No description provided for @kino_kurbel_tasten.
  ///
  /// In de, this message translates to:
  /// **'Oder ↑ → ↓ ← im Kreis'**
  String get kino_kurbel_tasten;

  /// No description provided for @kino_bruecke.
  ///
  /// In de, this message translates to:
  /// **'Der Film klemmt! Halte den Saal bei Laune: links, rechts, links, rechts!'**
  String get kino_bruecke;

  /// No description provided for @kino_kleben.
  ///
  /// In de, this message translates to:
  /// **'Selbst geklebt'**
  String get kino_kleben;

  /// No description provided for @kino_kleben_karte_text.
  ///
  /// In de, this message translates to:
  /// **'Kleb aus alten Szenen einen neuen Film, schreib die Tafeln dazu und schick ihn weiter. Wer ihn bekommt, setzt sich ans Klavier und rät, welche Musik du gemeint hast.'**
  String get kino_kleben_karte_text;

  /// No description provided for @kino_kleben_zu.
  ///
  /// In de, this message translates to:
  /// **'Nach dem ersten Abend darfst du an den Klebetisch.'**
  String get kino_kleben_zu;

  /// No description provided for @kino_kleben_text.
  ///
  /// In de, this message translates to:
  /// **'Zwei bis sechs Stücke, dazwischen deine eigenen Tafeln. Such zu jedem das Blatt aus, das du meinst: Wer den Film begleitet, findet es zwischen zwei falschen auf dem Pult.'**
  String get kino_kleben_text;

  /// No description provided for @kino_kleben_neu.
  ///
  /// In de, this message translates to:
  /// **'Neuen Film kleben'**
  String get kino_kleben_neu;

  /// No description provided for @kino_kleben_fremd.
  ///
  /// In de, this message translates to:
  /// **'Film von jemandem'**
  String get kino_kleben_fremd;

  /// No description provided for @kino_kleben_vor.
  ///
  /// In de, this message translates to:
  /// **'Vorführen'**
  String get kino_kleben_vor;

  /// No description provided for @kino_kleben_schicken.
  ///
  /// In de, this message translates to:
  /// **'Verschicken'**
  String get kino_kleben_schicken;

  /// No description provided for @kino_kleben_wuerfeln.
  ///
  /// In de, this message translates to:
  /// **'Alles neu würfeln'**
  String get kino_kleben_wuerfeln;

  /// No description provided for @kino_kleben_titel.
  ///
  /// In de, this message translates to:
  /// **'Wie heißt der Film?'**
  String get kino_kleben_titel;

  /// No description provided for @kino_kleben_ohne.
  ///
  /// In de, this message translates to:
  /// **'Ein Film ohne Titel'**
  String get kino_kleben_ohne;

  /// No description provided for @kino_kleben_karte.
  ///
  /// In de, this message translates to:
  /// **'Was steht auf der Tafel?'**
  String get kino_kleben_karte;

  /// No description provided for @kino_kleben_tafel.
  ///
  /// In de, this message translates to:
  /// **'Tafel würfeln'**
  String get kino_kleben_tafel;

  /// No description provided for @kino_kleben_leer.
  ///
  /// In de, this message translates to:
  /// **'Noch zu kurz. Nimm mindestens zwei Stücke aus der Dose.'**
  String get kino_kleben_leer;

  /// No description provided for @kino_kleben_dose.
  ///
  /// In de, this message translates to:
  /// **'Filmdose'**
  String get kino_kleben_dose;

  /// No description provided for @kino_kleben_dose_text.
  ///
  /// In de, this message translates to:
  /// **'Jede Szene, die du begleitet hast. Tipp eine an, und sie klebt hinten dran.'**
  String get kino_kleben_dose_text;

  /// No description provided for @kino_kleben_voll.
  ///
  /// In de, this message translates to:
  /// **'Mehr als sechs Stücke hält der Kleber nicht.'**
  String get kino_kleben_voll;

  /// No description provided for @kino_kleben_musik.
  ///
  /// In de, this message translates to:
  /// **'Musik'**
  String get kino_kleben_musik;

  /// No description provided for @kino_kleben_musik_text.
  ///
  /// In de, this message translates to:
  /// **'Welches Blatt meinst du?'**
  String get kino_kleben_musik_text;

  /// No description provided for @kino_kleben_farbe.
  ///
  /// In de, this message translates to:
  /// **'Farbe'**
  String get kino_kleben_farbe;

  /// No description provided for @kino_kleben_gang_0.
  ///
  /// In de, this message translates to:
  /// **'Gemächlich'**
  String get kino_kleben_gang_0;

  /// No description provided for @kino_kleben_gang_1.
  ///
  /// In de, this message translates to:
  /// **'Wie gedreht'**
  String get kino_kleben_gang_1;

  /// No description provided for @kino_kleben_gang_2.
  ///
  /// In de, this message translates to:
  /// **'Flott'**
  String get kino_kleben_gang_2;

  /// No description provided for @kino_kleben_gang_3.
  ///
  /// In de, this message translates to:
  /// **'Immer schneller'**
  String get kino_kleben_gang_3;

  /// No description provided for @kino_kleben_hoch.
  ///
  /// In de, this message translates to:
  /// **'Weiter nach vorn'**
  String get kino_kleben_hoch;

  /// No description provided for @kino_kleben_runter.
  ///
  /// In de, this message translates to:
  /// **'Weiter nach hinten'**
  String get kino_kleben_runter;

  /// No description provided for @kino_kleben_weg.
  ///
  /// In de, this message translates to:
  /// **'Herausschneiden'**
  String get kino_kleben_weg;

  /// No description provided for @kino_kleben_gruss.
  ///
  /// In de, this message translates to:
  /// **'„{titel}“, ein Stummfilm von mir. Setz dich ans Klavier und rate, welche Musik ich gemeint habe:'**
  String kino_kleben_gruss(String titel);

  /// No description provided for @kino_kleben_stuecke.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, =1{Ein Stück} other{{n} Stücke}}'**
  String kino_kleben_stuecke(int n);

  /// No description provided for @kino_kleben_loeschen.
  ///
  /// In de, this message translates to:
  /// **'Film wegwerfen'**
  String get kino_kleben_loeschen;

  /// No description provided for @kino_kleben_loeschen_frage.
  ///
  /// In de, this message translates to:
  /// **'„{titel}“ ist dann weg. Verschickte Links gehen weiter.'**
  String kino_kleben_loeschen_frage(String titel);

  /// No description provided for @kino_fremd_frage.
  ///
  /// In de, this message translates to:
  /// **'Füg hier den ganzen Link ein oder nur den Code.'**
  String get kino_fremd_frage;

  /// No description provided for @kino_fremd_feld.
  ///
  /// In de, this message translates to:
  /// **'Link oder Code'**
  String get kino_fremd_feld;

  /// No description provided for @kino_fremd_falsch.
  ///
  /// In de, this message translates to:
  /// **'Dieser Film ist unterwegs gerissen. Lass dir den Link noch einmal schicken und nimm ihn ganz.'**
  String get kino_fremd_falsch;

  /// No description provided for @kino_fremd_los.
  ///
  /// In de, this message translates to:
  /// **'Einlegen'**
  String get kino_fremd_los;

  /// No description provided for @kino_fremd_zeigt.
  ///
  /// In de, this message translates to:
  /// **'{name} zeigt'**
  String kino_fremd_zeigt(String name);

  /// No description provided for @kino_fremd_jemand.
  ///
  /// In de, this message translates to:
  /// **'Jemand zeigt'**
  String get kino_fremd_jemand;

  /// No description provided for @kino_fremd_text.
  ///
  /// In de, this message translates to:
  /// **'{n, plural, other{{n} Szenen}}, frisch geklebt. Vor jeder liegen drei Blätter auf dem Pult, und nur eins davon war gemeint.'**
  String kino_fremd_text(int n);

  /// No description provided for @kino_fremd_welches.
  ///
  /// In de, this message translates to:
  /// **'Welches Blatt war gemeint?'**
  String get kino_fremd_welches;

  /// No description provided for @kino_fremd_getroffen.
  ///
  /// In de, this message translates to:
  /// **'{n} von {alle} getroffen'**
  String kino_fremd_getroffen(int n, int alle);

  /// No description provided for @kino_fremd_genau.
  ///
  /// In de, this message translates to:
  /// **'Genau das war gemeint.'**
  String get kino_fremd_genau;

  /// No description provided for @kino_fremd_gemeint.
  ///
  /// In de, this message translates to:
  /// **'Gemeint war: {titel}'**
  String kino_fremd_gemeint(String titel);

  /// No description provided for @kino_fremd_zurueck.
  ///
  /// In de, this message translates to:
  /// **'Ergebnis zurückschicken'**
  String get kino_fremd_zurueck;

  /// No description provided for @kino_fremd_gruss.
  ///
  /// In de, this message translates to:
  /// **'„{titel}“ ist gelaufen. {n} von {alle} Blättern habe ich erraten, {sterne} von 3 Sternen gab es vom Saal.'**
  String kino_fremd_gruss(String titel, int n, int alle, int sterne);

  /// No description provided for @kino_fremd_selbst.
  ///
  /// In de, this message translates to:
  /// **'Selbst einen kleben'**
  String get kino_fremd_selbst;

  /// No description provided for @kino_eigen_ende.
  ///
  /// In de, this message translates to:
  /// **'Ende'**
  String get kino_eigen_ende;
}

class _LDelegate extends LocalizationsDelegate<L> {
  const _LDelegate();

  @override
  Future<L> load(Locale locale) {
    return SynchronousFuture<L>(lookupL(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_LDelegate old) => false;
}

L lookupL(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return LDe();
    case 'en':
      return LEn();
  }

  throw FlutterError(
    'L.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
