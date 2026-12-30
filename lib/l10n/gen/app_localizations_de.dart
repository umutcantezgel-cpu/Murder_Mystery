// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class LDe extends L {
  LDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Mordakte';

  @override
  String get appSubtitle => 'Ein kooperativer Krimi';

  @override
  String get appLoading => 'Akten werden geladen …';

  @override
  String get common_back => 'Zurück';

  @override
  String get common_cancel => 'Abbrechen';

  @override
  String get common_ok => 'OK';

  @override
  String get common_save => 'Speichern';

  @override
  String get common_close => 'Schließen';

  @override
  String get common_locked => 'Gesperrt';

  @override
  String get common_you => 'Du';

  @override
  String common_unlock_at(String rank) {
    return 'ab $rank';
  }

  @override
  String common_minutes(int n) {
    return '$n Min.';
  }

  @override
  String common_xp(int xp) {
    return '$xp XP';
  }

  @override
  String common_xp_gain(int xp) {
    return '+$xp XP';
  }

  @override
  String hub_welcome(String name) {
    return 'Willkommen zurück, $name.';
  }

  @override
  String get hub_cases => 'Fallakten';

  @override
  String get hub_cases_sub => 'Solo mit KI-Partnern';

  @override
  String get hub_online => 'Online spielen';

  @override
  String get hub_online_sub => 'Mit bis zu fünf Freunden';

  @override
  String get hub_party => 'Partyabend: Spuk im Schlosskeller';

  @override
  String get hub_party_sub =>
      'Ein Krimi für 4 bis 20 Gäste, einen Detektiv und auf Wunsch einen Erzähler';

  @override
  String get hub_section_party => 'Partyabende';

  @override
  String get party_menu => 'Andere Abende & Fälle';

  @override
  String get party_solo_spielweise => 'Wie möchtest du spielen?';

  @override
  String get party_solo_party => 'Party am Gerät';

  @override
  String get party_solo_solo => 'Solo mit Bots';

  @override
  String get party_solo_einrichtung =>
      'Du ermittelst allein. Die Gäste sprechen und wählen als Bots; ihre geheimen Rollenkarten bleiben zu.';

  @override
  String get party_solo_rollen => 'Gäste mit Stimmrecht';

  @override
  String party_solo_rollen_anzahl(Object anzahl) {
    return '$anzahl Bot-Rollen';
  }

  @override
  String get party_solo_rollen_hinweis =>
      'Diese Gäste übernehmen die Rollen und wählen verdeckt. Weitere Gäste melden sich mit ihrem öffentlichen Wissen, wenn es gebraucht wird.';

  @override
  String get party_solo_name => 'Dein Name als Detektiv';

  @override
  String get party_solo_name_feld => 'Name (freiwillig)';

  @override
  String get party_solo_rollen_start =>
      'Du ermittelst, und das Spiel übernimmt die Gäste. Ihre Dossiers bleiben zu. Was du wissen musst, hörst du in den Runden.';

  @override
  String get party_solo_rollen_marke => 'Heute Abend dabei';

  @override
  String get party_solo_rollen_titel => 'Deine Gäste';

  @override
  String get party_solo_rollen_weiter => 'Zum Auftakt';

  @override
  String get party_solo_gespraeche => 'Gespräche mit den Gästen';

  @override
  String get party_solo_gespraeche_hinweis =>
      'Höre die öffentlichen Aussagen an, bevor du ermittelst. Behauptungen können falsch sein. Die Sprechblasen bleiben danach im Notizbuch.';

  @override
  String party_solo_fortschritt(Object gesamt, Object nr) {
    return 'Gespräch $nr von $gesamt';
  }

  @override
  String get party_solo_gehoert => 'Zum nächsten Gespräch';

  @override
  String get party_solo_vorheriges => 'Vorheriges Gespräch';

  @override
  String party_solo_fortschritt_mehrere(Object bis, Object gesamt, Object von) {
    return 'Gespräche $von bis $bis von $gesamt';
  }

  @override
  String get party_solo_gehoert_mehrere => 'Zu den nächsten Gesprächen';

  @override
  String get party_solo_vorherige => 'Vorherige Gespräche';

  @override
  String get party_solo_fertig =>
      'Alle Aussagen gehört. Jetzt entscheidest du auf der Karte.';

  @override
  String get party_solo_gruppenwahl =>
      'Die Gäste haben heimlich entschieden, ob sie dir helfen. Nur wer es war, kann dir dabei schaden. Wer was gewählt hat, erfährst du nicht.';

  @override
  String get party_solo_notizen => 'Gehörte Gespräche';

  @override
  String get hub_section_classic => 'Klassische Fälle';

  @override
  String get hub_section_meta => 'Sammlung und Profil';

  @override
  String get hub_party_keller => 'Spuk im Schlosskeller';

  @override
  String get hub_party_keller_sub => 'Party am Gerät oder Solo mit Bots';

  @override
  String get hub_party_gewoelbe => 'Spuk im Gewölbe';

  @override
  String get hub_party_gewoelbe_sub =>
      'Krimidinner auf Burg Schartenfels · Besetzung, Steckbriefe, Mappen';

  @override
  String hub_online_rejoin(String code) {
    return 'Zurück zu Raum $code';
  }

  @override
  String hud_room(String code) {
    return 'RAUM $code';
  }

  @override
  String toast_combo_known(String combo) {
    return '„$combo“ habt ihr schon kombiniert.';
  }

  @override
  String get hub_collection => 'Sammlung';

  @override
  String get hub_profile => 'Profil';

  @override
  String hub_streak(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage in Folge',
      one: '1 Tag in Folge',
      zero: 'Keine Serie',
    );
    return '$_temp0';
  }

  @override
  String get hub_daily_title => 'Fall des Tages';

  @override
  String get hub_daily_play => 'Ermitteln';

  @override
  String get hub_daily_done => 'Heute gelöst';

  @override
  String hub_daily_bonus(int xp) {
    return '+$xp XP Bonus';
  }

  @override
  String hub_rank_progress(int xp, int next) {
    return '$xp / $next XP';
  }

  @override
  String get hub_rank_max => 'Höchster Rang erreicht';

  @override
  String get hub_motto =>
      'Niemand verlässt das Haus, bevor der Fall gelöst ist.';

  @override
  String get name_prompt_title => 'Wie lautet Ihr Name, Detektiv?';

  @override
  String get name_prompt_text => 'Er steht ab sofort auf Ihrer Dienstmarke.';

  @override
  String get name_prompt_hint => 'Dein Name';

  @override
  String get name_prompt_title_du => 'Wer ermittelt?';

  @override
  String get name_prompt_text_du =>
      'Such dir ein Gesicht aus. Hut, Mantel und alles andere änderst du später im Profil.';

  @override
  String get name_prompt_confirm => 'Los geht’s';

  @override
  String get name_prompt_marke => 'Deine erste Nacht';

  @override
  String name_prompt_gesicht(int nummer) {
    return 'Gesicht $nummer';
  }

  @override
  String get name_edit => 'Name ändern';

  @override
  String get name_default => 'Detektiv';

  @override
  String get cases_title => 'Fallakten';

  @override
  String get cases_subtitle =>
      'Wähle eine Akte. Deine KI-Partner warten schon.';

  @override
  String case_file_no(String n) {
    return 'Akte Nr. $n';
  }

  @override
  String get case_difficulty => 'Schwierigkeit';

  @override
  String case_endings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Enden entdeckt',
      one: '1 Ende entdeckt',
      zero: 'Noch kein Ende entdeckt',
    );
    return '$_temp0';
  }

  @override
  String get case_story_solved => 'Story gelöst';

  @override
  String get case_daily_badge => 'Heute';

  @override
  String get case_start => 'Akte öffnen';

  @override
  String get case_starting => 'Akte wird geöffnet …';

  @override
  String get mode_story => 'Story';

  @override
  String get mode_story_desc =>
      'Der Originalfall, ideal für den ersten Durchlauf.';

  @override
  String get mode_random => 'Zufallsfall';

  @override
  String get mode_random_desc => 'Neuer Täter, neues Motiv, neue Waffe.';

  @override
  String get mode_daily => 'Fall des Tages';

  @override
  String get mode_daily_desc => 'Für alle gleich. Heute mit Bonus-XP.';

  @override
  String get mode_daily_other => 'Heute ist eine andere Akte dran.';

  @override
  String get online_title => 'Online spielen';

  @override
  String get online_create => 'Raum erstellen';

  @override
  String get online_create_sub => 'Du bist Gastgeber und wählst den Fall.';

  @override
  String get online_join => 'Raum beitreten';

  @override
  String get online_join_sub =>
      'Gib den vierstelligen Code deines Gastgebers ein.';

  @override
  String get online_join_button => 'Beitreten';

  @override
  String get online_advanced => 'Erweitert';

  @override
  String get online_server => 'Server-Adresse';

  @override
  String get online_server_reset => 'Standard';

  @override
  String get online_connecting => 'Verbinde …';

  @override
  String online_playing_as(String name) {
    return 'Du spielst als $name';
  }

  @override
  String get error_room_not_found =>
      'Diesen Raum gibt es nicht. Prüfe den Code.';

  @override
  String get error_room_full => 'Der Raum ist voll.';

  @override
  String get error_game_running => 'In diesem Raum läuft bereits ein Fall.';

  @override
  String get error_not_host => 'Das darf nur der Gastgeber.';

  @override
  String get error_too_far => 'Zu weit entfernt.';

  @override
  String get error_inventory_full => 'Deine Taschen sind voll.';

  @override
  String get error_cooldown => 'Noch nicht wieder bereit.';

  @override
  String get error_not_in_phase => 'Das geht gerade nicht.';

  @override
  String get error_no_charges => 'Keine Ladungen mehr in dieser Nacht.';

  @override
  String get error_invalid => 'Ungültige Eingabe.';

  @override
  String get error_connection => 'Keine Verbindung zum Server.';

  @override
  String get error_server_missing =>
      'Der öffentliche Spielserver ist noch nicht eingerichtet. Trage unter Erweitert die freigegebene Server-Adresse ein. Offline kannst du sofort spielen.';

  @override
  String get error_server_invalid =>
      'Bitte eine öffentliche wss-Adresse mit dem Pfad /ws eingeben. Lokale Adressen und Zugangsdaten in der URL sind nicht erlaubt.';

  @override
  String get error_unavailable => 'Der Online-Modus ist noch nicht verfügbar.';

  @override
  String get error_unknown => 'Etwas ist schiefgelaufen.';

  @override
  String get lobby_title => 'Lagebesprechung';

  @override
  String get lobby_room_code => 'Raumcode';

  @override
  String get lobby_copied => 'Code kopiert';

  @override
  String lobby_players(int count) {
    return 'Ermittler ($count/6)';
  }

  @override
  String get lobby_bot => 'KI';

  @override
  String get lobby_host => 'Gastgeber';

  @override
  String get lobby_ready => 'Bereit';

  @override
  String get lobby_waiting => 'Wartet';

  @override
  String get lobby_offline => 'Getrennt';

  @override
  String get lobby_loadout => 'Deine Ausrüstung';

  @override
  String get lobby_class => 'Klasse';

  @override
  String get lobby_coat => 'Mantel';

  @override
  String get lobby_hat => 'Hut';

  @override
  String get lobby_ability => 'Fähigkeit';

  @override
  String get lobby_passive => 'Passiv';

  @override
  String get lobby_case => 'Der Fall';

  @override
  String get lobby_scenario => 'Akte';

  @override
  String get lobby_mode => 'Modus';

  @override
  String get lobby_bots => 'KI-Partner';

  @override
  String get lobby_start => 'Ermittlung beginnen';

  @override
  String get lobby_set_ready => 'Ich bin bereit';

  @override
  String get lobby_unready => 'Doch nicht bereit';

  @override
  String get lobby_wait_host => 'Warte auf den Gastgeber …';

  @override
  String get lobby_pick_case => 'Akte wählen …';

  @override
  String get lobby_need_case =>
      'Wähle zuerst eine Akte, dann kann die Ermittlung beginnen.';

  @override
  String get lobby_leave => 'Lobby verlassen';

  @override
  String get lobby_empty_slot => 'Freier Platz';

  @override
  String get class_forensic_name => 'Forensikerin';

  @override
  String get class_forensic_ability =>
      'Adlerauge: 15 s lang verborgene Spuren sehen und schneller suchen.';

  @override
  String get class_forensic_passive =>
      'Laboranalysen gehen doppelt so schnell.';

  @override
  String get class_profiler_name => 'Profiler';

  @override
  String get class_profiler_ability =>
      'Ruhe bewahren: Fokus für alle in der Nähe, heilt Panik.';

  @override
  String get class_profiler_passive => 'Erkennt Lügen im Verhör.';

  @override
  String get class_excop_name => 'Ex-Polizist';

  @override
  String get class_excop_ability =>
      'Verscheuchen: Der Schatten in deiner Nähe flieht. 1× pro Nacht.';

  @override
  String get class_excop_passive => 'Vier statt drei Herzen.';

  @override
  String get class_journalist_name => 'Journalistin';

  @override
  String get class_journalist_ability =>
      'Quellen: Markiert den Ort eines ungefundenen Hinweises.';

  @override
  String get class_journalist_passive =>
      'Kann Verdächtige nach Gerüchten fragen.';

  @override
  String get class_medic_name => 'Sanitäter';

  @override
  String get class_medic_ability =>
      'Erste Hilfe: +1 Herz, heilt Verletzung und Gift beim nächsten Detektiv.';

  @override
  String get class_medic_passive => 'Wiederbelebt doppelt so schnell.';

  @override
  String get ability_scan => 'Adlerauge';

  @override
  String get ability_calm => 'Ruhe bewahren';

  @override
  String get ability_scare => 'Verscheuchen';

  @override
  String get ability_sources => 'Quellen';

  @override
  String get ability_firstaid => 'Erste Hilfe';

  @override
  String get hat_fedora => 'Fedora';

  @override
  String get hat_bowler => 'Melone';

  @override
  String get hat_cap => 'Schiebermütze';

  @override
  String get hat_beret => 'Baskenmütze';

  @override
  String get hat_cloche => 'Glockenhut';

  @override
  String get hat_top => 'Zylinder';

  @override
  String get hat_none => 'Ohne Hut';

  @override
  String coat_name(int n) {
    return 'Mantel $n';
  }

  @override
  String get effect_caffeine => 'Koffein';

  @override
  String get effect_caffeine_desc => 'Du läufst und suchst schneller.';

  @override
  String get effect_teamgeist => 'Teamgeist';

  @override
  String get effect_teamgeist_desc =>
      'In der Gruppe: schneller suchen, ruhige Nerven, Schutz vor dem Schatten.';

  @override
  String get effect_adrenaline => 'Adrenalin';

  @override
  String get effect_adrenaline_desc => 'Ein kurzer Sprint, nichts wie weg!';

  @override
  String get effect_eagle_eye => 'Adlerauge';

  @override
  String get effect_eagle_eye_desc =>
      'Du siehst verborgene Spuren und suchst schneller.';

  @override
  String get effect_focused => 'Fokussiert';

  @override
  String get effect_focused_desc =>
      'Deine Nerven erholen sich rasch, du suchst schneller.';

  @override
  String get effect_bright => 'Helle Lampe';

  @override
  String get effect_bright_desc => 'Deine Lampe leuchtet weiter.';

  @override
  String get effect_hidden => 'Versteckt';

  @override
  String get effect_hidden_desc =>
      'Unsichtbar für den Schatten, aber du kannst dich nicht bewegen.';

  @override
  String get effect_injured => 'Verletzt';

  @override
  String get effect_injured_desc => 'Du bist langsamer.';

  @override
  String get effect_panic => 'Panik';

  @override
  String get effect_panic_desc =>
      'Weniger Licht, langsameres Suchen. Bleib bei den anderen!';

  @override
  String get effect_poisoned => 'Vergiftet';

  @override
  String get effect_poisoned_desc =>
      'Du verlierst jede Minute ein Herz. Ein Gegengift hilft.';

  @override
  String get effect_blinded => 'Geblendet';

  @override
  String get effect_blinded_desc => 'Du siehst kaum etwas.';

  @override
  String get effect_suspicious => 'Verdächtig';

  @override
  String get effect_suspicious_desc =>
      'Verdächtige verweigern das Gespräch mit dir.';

  @override
  String get effect_buff => 'Vorteil';

  @override
  String get effect_debuff => 'Nachteil';

  @override
  String get item_coffee => 'Kaffee';

  @override
  String get item_coffee_desc => 'Koffein: schneller laufen und suchen.';

  @override
  String get item_battery => 'Batterie';

  @override
  String get item_battery_desc => 'Deine Lampe leuchtet weiter.';

  @override
  String get item_salts => 'Riechsalz';

  @override
  String get item_salts_desc => 'Fokus: Nerven beruhigen, Panik vertreiben.';

  @override
  String get item_antidote => 'Gegengift';

  @override
  String get item_antidote_desc => 'Heilt Vergiftung.';

  @override
  String get item_medkit => 'Verbandskasten';

  @override
  String get item_medkit_desc => '+1 Herz, heilt Verletzungen.';

  @override
  String get item_flare => 'Leuchtfackel';

  @override
  String get item_flare_desc => 'Vertreibt den Schatten in deiner Nähe.';

  @override
  String get quick_come_here => 'Komm her!';

  @override
  String get quick_found_clue => 'Ich habe was gefunden!';

  @override
  String get quick_help => 'Hilfe!';

  @override
  String get quick_stay_together => 'Bleibt zusammen!';

  @override
  String get quick_split_up => 'Wir teilen uns auf.';

  @override
  String get quick_suspect => 'Ich habe einen Verdacht.';

  @override
  String get quick_danger => 'Vorsicht, Gefahr!';

  @override
  String get quick_thanks => 'Danke!';

  @override
  String get emote_wave => 'Winken';

  @override
  String get emote_shock => 'Schock';

  @override
  String get emote_think => 'Grübeln';

  @override
  String get emote_laugh => 'Lachen';

  @override
  String get emote_scared => 'Angst';

  @override
  String get emote_thumbs => 'Daumen hoch';

  @override
  String get award_spurensucher => 'Spurensucher';

  @override
  String get award_spurensucher_desc => 'Die meisten Hinweise gefunden.';

  @override
  String get award_lebensretter => 'Lebensretter';

  @override
  String get award_lebensretter_desc => 'Die meisten Kollegen wiederbelebt.';

  @override
  String get award_kombinierer => 'Kombinierer';

  @override
  String get award_kombinierer_desc =>
      'Die meisten Schlussfolgerungen gezogen.';

  @override
  String get award_ueberlebender => 'Überlebender';

  @override
  String get award_ueberlebender_desc => 'Nie zu Boden gegangen.';

  @override
  String get award_geist => 'Rastloser Geist';

  @override
  String get award_geist_desc => 'Auch als Geist weiterermittelt.';

  @override
  String get award_teamplayer => 'Teamplayer';

  @override
  String get award_teamplayer_desc => 'Die meisten Hinweise geteilt.';

  @override
  String get rank_0 => 'Anwärter';

  @override
  String get rank_1 => 'Ermittler';

  @override
  String get rank_2 => 'Inspektor';

  @override
  String get rank_3 => 'Kommissar';

  @override
  String get rank_4 => 'Hauptkommissar';

  @override
  String get rank_5 => 'Legende';

  @override
  String get phase_lobby => 'Lobby';

  @override
  String get phase_intro => 'Einleitung';

  @override
  String get phase_investigation => 'Ermittlung';

  @override
  String get phase_council => 'Beratung';

  @override
  String get phase_night => 'Nacht';

  @override
  String get phase_accusation => 'Anklage';

  @override
  String get phase_ending => 'Abschluss';

  @override
  String hud_chapter(int n) {
    return 'Kapitel $n/3';
  }

  @override
  String get hud_notebook => 'Notizbuch';

  @override
  String get hud_signals => 'Signale';

  @override
  String get hud_map => 'Karte';

  @override
  String hud_map_ping(int left) {
    return 'Tippe auf die Karte, um einen Ort zu markieren ($left übrig).';
  }

  @override
  String get hud_map_no_ping => 'Keine Markierung mehr in diesem Kapitel.';

  @override
  String get hud_emotes => 'Gesten';

  @override
  String get hud_quick_chat => 'Schnellchat';

  @override
  String get hud_nerves => 'Nerven';

  @override
  String get hud_ability_ready => 'Bereit';

  @override
  String get hud_menu => 'Menü';

  @override
  String get hud_leave_title => 'Fall verlassen?';

  @override
  String get hud_leave_text => 'Dein Fortschritt in diesem Fall geht verloren.';

  @override
  String get hud_leave_confirm => 'Verlassen';

  @override
  String get hud_disconnected => 'Verbindung unterbrochen, verbinde neu …';

  @override
  String get hud_inventory_empty => 'Leerer Slot';

  @override
  String toast_clue_found(String clue) {
    return 'Hinweis gefunden: $clue';
  }

  @override
  String toast_hotspot_empty(String player) {
    return '$player war schneller, hier ist nichts mehr.';
  }

  @override
  String toast_nothing_found(String place) {
    return 'Nichts gefunden: $place';
  }

  @override
  String toast_clue_shared_me(String clue) {
    return 'An die Beweiswand gepinnt: $clue';
  }

  @override
  String toast_clue_shared(String player, String clue) {
    return '$player hat einen Hinweis geteilt: $clue';
  }

  @override
  String toast_clue_evolved(String clue) {
    return 'Neue Erkenntnis: $clue';
  }

  @override
  String toast_clue_lost(String clue) {
    return 'Der Schatten hat Notizen zerstört: $clue';
  }

  @override
  String toast_clue_lost_damaged(String clue) {
    return 'Der Schatten hat $clue beschädigt. Bring es noch einmal ins Labor.';
  }

  @override
  String toast_clue_lost_stolen(String clue) {
    return 'Der Schatten hat $clue gestohlen. Die Spur ist noch an ihrer Quelle.';
  }

  @override
  String toast_clues_faded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Spuren sind verblasst.',
      one: 'Eine Spur ist verblasst.',
    );
    return '$_temp0';
  }

  @override
  String toast_combo(String combo) {
    return 'Schlussfolgerung: $combo';
  }

  @override
  String get toast_combo_fail => 'Das passt nicht zusammen.';

  @override
  String toast_refused_silenced(String npc) {
    return '$npc will nicht mit dir reden.';
  }

  @override
  String toast_refused_dead(String npc) {
    return '$npc wird nie wieder sprechen.';
  }

  @override
  String toast_refused_busy(String npc) {
    return '$npc spricht gerade mit jemand anderem.';
  }

  @override
  String get accuse_contradicted => 'Widerspruch aufgedeckt';

  @override
  String toast_contradiction(String npc) {
    return 'Widerspruch! $npc hat gelogen. Beweisstärke +1';
  }

  @override
  String toast_effect_on(String effect, String desc) {
    return '$effect: $desc';
  }

  @override
  String toast_effect_off(String effect) {
    return '$effect lässt nach.';
  }

  @override
  String get toast_attacked_me => 'Du wurdest angegriffen!';

  @override
  String toast_attacked(String player) {
    return '$player wurde angegriffen!';
  }

  @override
  String get toast_downed_me => 'Du bist niedergeschlagen!';

  @override
  String toast_downed(String player) {
    return '$player liegt am Boden, hilf!';
  }

  @override
  String toast_revived(String by, String player) {
    return '$by hat $player wiederbelebt.';
  }

  @override
  String toast_revived_me(String by) {
    return '$by hat dich gerettet!';
  }

  @override
  String toast_died(String player) {
    return 'Der Schatten hat $player getötet.';
  }

  @override
  String get toast_died_me => 'Du bist gestorben … aber noch nicht fort.';

  @override
  String toast_npc_killed(String npc) {
    return 'Der Schatten hat $npc getötet.';
  }

  @override
  String get toast_repelled_group =>
      'Gemeinsam habt ihr den Schatten vertrieben!';

  @override
  String toast_repelled_scare(String player) {
    return '$player hat den Schatten verscheucht!';
  }

  @override
  String get toast_repelled_flare => 'Leuchtfackel! Der Schatten flieht.';

  @override
  String get toast_shadow_near => 'Etwas ist ganz nah …';

  @override
  String toast_lead_chosen(String lead) {
    return 'Spur gewählt: $lead';
  }

  @override
  String toast_ping(String player) {
    return '$player hat einen Ort markiert.';
  }

  @override
  String toast_signal(String player, String text) {
    return '$player: $text';
  }

  @override
  String toast_item_picked(String item) {
    return 'Eingesteckt: $item';
  }

  @override
  String toast_item_used_me(String item) {
    return '$item benutzt.';
  }

  @override
  String toast_item_used(String player, String item) {
    return '$player benutzt: $item';
  }

  @override
  String toast_ability_me(String ability) {
    return '$ability aktiviert.';
  }

  @override
  String toast_ability(String player, String ability) {
    return '$player nutzt $ability.';
  }

  @override
  String toast_sources(String place) {
    return 'Quelle markiert: $place';
  }

  @override
  String toast_lab_done(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Labor: $count Hinweise analysiert.',
      one: 'Labor: ein Hinweis analysiert.',
      zero: 'Labor: nichts zu analysieren.',
    );
    return '$_temp0';
  }

  @override
  String get toast_hidden => 'Du versteckst dich.';

  @override
  String get toast_unhidden => 'Du verlässt das Versteck.';

  @override
  String toast_phase(String phase, int chapter) {
    return '$phase · Kapitel $chapter';
  }

  @override
  String get intro_ready => 'Bereit';

  @override
  String get intro_waiting => 'Warte auf die anderen …';

  @override
  String get intro_victim => 'Das Opfer';

  @override
  String get intro_tap_to_skip => 'Tippen, um den Text sofort zu zeigen';

  @override
  String get notebook_title => 'Notizbuch';

  @override
  String get notebook_mine => 'Meine Hinweise';

  @override
  String get notebook_board => 'Beweiswand';

  @override
  String get notebook_empty_mine =>
      'Noch keine Hinweise. Durchsuche Orte und befrage Verdächtige.';

  @override
  String get notebook_empty_board =>
      'Die Wand ist leer. Teile Hinweise, damit das ganze Team sie sieht.';

  @override
  String get notebook_share => 'Teilen';

  @override
  String get notebook_share_hint => 'Ungeteilte Notizen sind nachts in Gefahr.';

  @override
  String get notebook_combine => 'Kombinieren';

  @override
  String get notebook_combine_hint =>
      'Wähle zwei Hinweise, die zusammenpassen.';

  @override
  String get notebook_combine_hint_second => 'Und jetzt den zweiten Hinweis.';

  @override
  String get notebook_deductions => 'Schlussfolgerungen';

  @override
  String get notebook_strength => 'Beweisstärke';

  @override
  String notebook_strength_hint(int solid, int perfect) {
    return 'Überführt ab $solid, lückenlos ab $perfect.';
  }

  @override
  String notebook_contradictions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Widersprüche',
      one: '1 Widerspruch',
      zero: 'Keine Widersprüche',
    );
    return '$_temp0';
  }

  @override
  String get clue_kind_trait => 'Merkmal';

  @override
  String get clue_kind_motive => 'Motiv';

  @override
  String get clue_kind_weapon => 'Tatwaffe';

  @override
  String get clue_kind_alibi => 'Alibi';

  @override
  String get clue_kind_story => 'Notiz';

  @override
  String get clue_kind_sighting => 'Sichtung';

  @override
  String get clue_kind_other => 'Hinweis';

  @override
  String get clue_pending_lab => 'Im Labor analysieren';

  @override
  String clue_pending_time(int chapter) {
    return 'Ergebnis in Kapitel $chapter';
  }

  @override
  String get clue_sighting_title => 'Sichtung';

  @override
  String clue_sighting(String trait, String value) {
    return 'Sichtung: $trait, $value';
  }

  @override
  String clue_found_by(String player) {
    return 'gefunden von $player';
  }

  @override
  String clue_shared_by(String player) {
    return 'geteilt von $player';
  }

  @override
  String get clue_unknown => 'Ein unleserlicher Zettel.';

  @override
  String get dialogue_topics => 'Befragen';

  @override
  String get ziel_durchsuchen => 'Durchsuchen';

  @override
  String get ziel_analysieren => 'Analysieren';

  @override
  String get ziel_verstecken => 'Verstecken';

  @override
  String get ziel_rauskommen => 'Rauskommen';

  @override
  String get ziel_untersuchen => 'Untersuchen';

  @override
  String get ziel_spur => 'Spur untersuchen';

  @override
  String get ziel_aufheben => 'Aufheben';

  @override
  String get ziel_naechste_spur => 'Zur nächsten Spur';

  @override
  String get ziel_zum_ziel => 'Zum Ziel';

  @override
  String get ziel_wiederbeleben => 'Wiederbeleben';

  @override
  String get topic_alibi => 'Wo waren Sie zur Tatzeit?';

  @override
  String get topic_victim => 'Was wissen Sie über das Opfer?';

  @override
  String get topic_observation => 'Ist Ihnen etwas aufgefallen?';

  @override
  String get topic_rumor => 'Was erzählt man sich?';

  @override
  String get topic_alibi_short => 'Alibi';

  @override
  String get topic_victim_short => 'Opfer';

  @override
  String get topic_observation_short => 'Beobachtung';

  @override
  String get topic_rumor_short => 'Gerüchte';

  @override
  String get dialogue_lie => 'Lüge erkannt';

  @override
  String get dialogue_present => 'Beweis vorlegen';

  @override
  String get dialogue_present_title => 'Welchen Beweis legst du vor?';

  @override
  String get dialogue_present_empty => 'Du hast noch nichts in der Hand.';

  @override
  String get dialogue_reaction_nervous => 'wirkt nervös';

  @override
  String get dialogue_reaction_annoyed => 'reagiert gereizt';

  @override
  String get dialogue_reaction_neutral => 'zeigt keine Regung.';

  @override
  String get dialogue_heard => 'schon gehört';

  @override
  String get dialogue_heard_team => 'Team hat gefragt';

  @override
  String dialogue_team_note(String name, String topics) {
    return 'Dein Team hat $name schon befragt ($topics). Frag selbst nach, um die Antworten zu hören.';
  }

  @override
  String dialogue_new_clue(String clue) {
    return 'Neuer Hinweis: $clue';
  }

  @override
  String get dialogue_profile => 'Steckbrief';

  @override
  String dialogue_presented(String clue) {
    return 'Du legst vor: $clue';
  }

  @override
  String get council_title => 'Beratung';

  @override
  String get council_subtitle => 'Welcher Spur folgt ihr als Nächstes?';

  @override
  String get council_vote => 'Dafür stimmen';

  @override
  String get council_your_vote => 'Deine Stimme';

  @override
  String get council_no_leads =>
      'Keine offenen Spuren. Die Nacht kommt trotzdem.';

  @override
  String get council_chosen => 'Bisher verfolgt';

  @override
  String get council_from_combo => 'Aus einer Schlussfolgerung';

  @override
  String get night_title => 'Die Nacht bricht herein';

  @override
  String get night_hint => 'Bleibt zusammen. Licht schützt.';

  @override
  String get downed_title => 'Niedergeschlagen';

  @override
  String get downed_text =>
      'Ein Teammitglied muss dich wiederbeleben, bevor die Zeit abläuft.';

  @override
  String get downed_help => 'Hilfe rufen';

  @override
  String downed_seconds(int s) {
    return '$s s';
  }

  @override
  String get ghost_title => 'Du bist ein Geist';

  @override
  String get ghost_text =>
      'Finde Echo-Spuren, nur du kannst sie sehen. Du hast einen Spuk-Ping.';

  @override
  String get accuse_title => 'Die Anklage';

  @override
  String get accuse_subtitle => 'Wer war es, warum und womit?';

  @override
  String get accuse_who => 'Täter';

  @override
  String get accuse_why => 'Motiv';

  @override
  String get accuse_how => 'Tatwaffe';

  @override
  String get accuse_optional => 'freiwillig, stärkt das Urteil';

  @override
  String get accuse_submit => 'Anklage erheben';

  @override
  String get accuse_update => 'Anklage ändern';

  @override
  String get accuse_submitted =>
      'Deine Anklage liegt vor. Ihr könnt sie bis zum Ende ändern.';

  @override
  String get accuse_pick_culprit => 'Wähle zuerst einen Täter.';

  @override
  String get accuse_open_notebook => 'Beweise ansehen';

  @override
  String get accuse_dead => 'tot';

  @override
  String get ending_case_closed => 'Akte geschlossen';

  @override
  String get ending_truth => 'Die Wahrheit';

  @override
  String get ending_accusation => 'Eure Anklage';

  @override
  String get ending_resolution => 'Auflösung';

  @override
  String get ending_culprit => 'Täter';

  @override
  String get ending_motive => 'Motiv';

  @override
  String get ending_weapon => 'Waffe';

  @override
  String get ending_none => '—';

  @override
  String get ending_strength => 'Beweisstärke';

  @override
  String get ending_team => 'Das Team';

  @override
  String get ending_epilogue => 'Epilog';

  @override
  String get ending_secret => 'Geheimes Ende';

  @override
  String get ending_awards => 'Auszeichnungen';

  @override
  String get ending_no_awards => 'Diesmal keine Auszeichnungen.';

  @override
  String get ending_xp => 'Erfahrung';

  @override
  String ending_rank_up(String rank) {
    return 'Beförderung: $rank!';
  }

  @override
  String get ending_unlocked => 'Freigeschaltet';

  @override
  String get ending_achievement => 'Erfolg errungen';

  @override
  String get ending_new_ending => 'Neues Ende entdeckt!';

  @override
  String get ending_known_ending => 'Dieses Ende kennst du bereits.';

  @override
  String ending_collection_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Enden in deiner Sammlung',
      one: '1 Ende in deiner Sammlung',
    );
    return '$_temp0';
  }

  @override
  String get ending_new_case => 'Neuer Fall';

  @override
  String get ending_hub => 'Zum Hub';

  @override
  String get ending_rematch => 'Neuer Fall in diesem Raum';

  @override
  String get ending_rematch_title => 'Welcher Fall als Nächstes?';

  @override
  String get ending_rematch_text => 'Alle im Raum ermitteln gemeinsam weiter.';

  @override
  String get ending_wait_host =>
      'Der Gastgeber kann einen neuen Fall in diesem Raum starten.';

  @override
  String ending_survivors(String names) {
    return 'Überlebende: $names';
  }

  @override
  String get ending_daily_bonus => 'Fall des Tages';

  @override
  String get ending_streak => 'Serie';

  @override
  String get verdict_stamp_perfect => 'Lückenlos';

  @override
  String get verdict_stamp_solid => 'Gelöst';

  @override
  String get verdict_stamp_partial => 'Knapp';

  @override
  String get verdict_stamp_wrong => 'Fehlurteil';

  @override
  String get verdict_stamp_unsolved => 'Ungelöst';

  @override
  String get team_all => 'Alle überlebt';

  @override
  String get team_some => 'Mit Verlusten';

  @override
  String get team_lone => 'Einer blieb';

  @override
  String get team_none => 'Keiner überlebte';

  @override
  String get collection_title => 'Sammlung';

  @override
  String get collection_endings => 'Enden';

  @override
  String get collection_achievements => 'Erfolge';

  @override
  String collection_discovered(int count) {
    return '$count entdeckt';
  }

  @override
  String get collection_no_endings =>
      'Noch kein Ende entdeckt. Löse diese Akte!';

  @override
  String get collection_grid => 'Urteil × Team';

  @override
  String get collection_secret => 'Geheimnis';

  @override
  String collection_achievements_count(int done, int total) {
    return '$done von $total errungen';
  }

  @override
  String get profile_title => 'Profil';

  @override
  String get profile_record => 'Dienstakte';

  @override
  String get profile_classes => 'Klassen';

  @override
  String get profile_hats => 'Hüte';

  @override
  String get profile_coats => 'Mäntel';

  @override
  String profile_next_rank(String rank) {
    return 'Nächster Rang: $rank';
  }

  @override
  String get stat_cases => 'Fälle';

  @override
  String get stat_solved => 'Gelöst';

  @override
  String get stat_perfect => 'Lückenlos';

  @override
  String get stat_revives => 'Rettungen';

  @override
  String get stat_combos => 'Kombinationen';

  @override
  String get stat_best_streak => 'Beste Serie';

  @override
  String get stat_abende => 'Abende';

  @override
  String get stat_akten => 'Akten';

  @override
  String get stat_enden => 'Enden';

  @override
  String get stat_karten => 'Karten';

  @override
  String get ach_geloest3 => 'Drei Treffer';

  @override
  String get ach_geloest3_desc =>
      'Überführe an drei Abenden die richtige Person.';

  @override
  String get ach_justizirrtum => 'Auch Kommissare irren';

  @override
  String get ach_justizirrtum_desc => 'Klage die falsche Person an.';

  @override
  String get ach_abstecher => 'Umwege lohnen sich';

  @override
  String get ach_abstecher_desc => 'Bring von einem Abstecher etwas mit.';

  @override
  String get ach_solo => 'Einzelgänger';

  @override
  String get ach_solo_desc => 'Schließe einen Abend ganz allein ab.';

  @override
  String get ach_lang => 'Lange Nacht';

  @override
  String get ach_lang_desc => 'Spiele einen langen Abend bis zum Schluss.';

  @override
  String get ach_alle_enden => 'Jedes Ende einmal';

  @override
  String get ach_alle_enden_desc => 'Erreiche in einer Akte alle vier Enden.';

  @override
  String get ach_karten25 => 'Dickes Sammelalbum';

  @override
  String get ach_karten25_desc => 'Sammle 25 verschiedene Karten.';

  @override
  String get ach_abende10 => 'Stammkundschaft';

  @override
  String get ach_abende10_desc => 'Schließe zehn Abende ab.';

  @override
  String get ach_first_case => 'Erste Akte';

  @override
  String get ach_first_case_desc => 'Schließe deinen ersten Fall ab.';

  @override
  String get ach_perfect => 'Lückenlos';

  @override
  String get ach_perfect_desc => 'Erreiche ein perfektes Urteil.';

  @override
  String get ach_all_survived => 'Keiner bleibt zurück';

  @override
  String get ach_all_survived_desc => 'Alle Ermittler überleben einen Fall.';

  @override
  String get ach_revive3 => 'Schutzengel';

  @override
  String get ach_revive3_desc => 'Belebe insgesamt drei Kollegen wieder.';

  @override
  String get ach_secret => 'Das Geheimnis';

  @override
  String get ach_secret_desc => 'Entdecke ein geheimes Ende.';

  @override
  String get ach_all_scenarios => 'Alle Akten geschlossen';

  @override
  String get ach_all_scenarios_desc => 'Löse jede Akte mindestens einmal.';

  @override
  String get ach_streak5 => 'Stammgast im Präsidium';

  @override
  String get ach_streak5_desc => 'Ermittle fünf Tage in Folge.';

  @override
  String get ach_ghost_helper => 'Stimme aus dem Jenseits';

  @override
  String get ach_ghost_helper_desc => 'Hilf deinem Team als Geist.';

  @override
  String get ach_online => 'Im Team';

  @override
  String get ach_online_desc => 'Spiele einen Fall online.';

  @override
  String get ach_combos10 => 'Meisterkombinierer';

  @override
  String get ach_combos10_desc => 'Ziehe insgesamt zehn Schlussfolgerungen.';

  @override
  String get error_unknown_scenario => 'Diese Akte ist unbekannt.';

  @override
  String get error_nothing_to_analyze =>
      'Nichts zu analysieren. Bring ungeklärte Hinweise mit.';

  @override
  String get error_nothing_to_scare =>
      'Hier ist nichts, das man verscheuchen könnte.';

  @override
  String get error_nothing_left => 'Hier ist nichts mehr zu holen.';

  @override
  String get error_nothing_to_heal => 'Niemand in der Nähe braucht Hilfe.';

  @override
  String get error_not_needed => 'Das brauchst du gerade nicht.';

  @override
  String get error_no_pings => 'Keine Markierung mehr in diesem Kapitel.';

  @override
  String get error_not_on_board =>
      'Dieser Hinweis hängt nicht an der Beweiswand.';

  @override
  String get item_trace => 'Schattenspur';

  @override
  String get item_trace_desc =>
      'Hier war der Schatten. Vielleicht hat er etwas verloren.';

  @override
  String get toast_trace_search => 'Du untersuchst die Spur des Schattens …';

  @override
  String get toast_trace_nothing => 'Nur Schlamm und Asche.';

  @override
  String get toast_revived_dawn_me => 'Im Morgengrauen findet man dich.';

  @override
  String toast_revived_dawn(String player) {
    return 'Im Morgengrauen wird $player gefunden.';
  }

  @override
  String get dialogue_not_questioned => 'Noch nicht befragt';

  @override
  String get dialogue_traits_hint =>
      'Merkmale: Vergleiche sie mit deinen Hinweisen.';

  @override
  String get error_server_error =>
      'Der Server hat ein Problem. Versuch es gleich noch einmal.';

  @override
  String get error_server_full =>
      'Der Server ist gerade voll. Versuch es später erneut.';

  @override
  String get error_timeout => 'Der Server antwortet nicht.';

  @override
  String get error_unreachable =>
      'Der Server ist nicht erreichbar. Prüfe deine Verbindung.';

  @override
  String get error_replaced =>
      'Du hast diesen Raum auf einem anderen Gerät betreten.';

  @override
  String get error_bad_message => 'Verbindungsfehler (ungültige Nachricht).';

  @override
  String get error_not_in_room => 'Du bist nicht mehr in diesem Raum.';

  @override
  String get error_protocol => 'Diese App-Version passt nicht zum Server.';

  @override
  String get error_room_lost => 'Der Raum ist verloren gegangen.';

  @override
  String get party_zug_auftakt => 'Die Lupe bereitlegen';

  @override
  String get party_zug_auftakt_hinweis =>
      'Eine kleine Probe, bevor die Ermittlung beginnt. Kein Hinweis, keine Wertung, keine Nachtminuten.';

  @override
  String get party_zug_auftakt_fertig => 'Bereit für die Ermittlung';

  @override
  String get party_zug_auftakt_weiter => 'Zur ersten Entscheidung';

  @override
  String get party_zug_weg => 'Unterwegs zum gewählten Ziel';

  @override
  String get party_zug_suchen => 'Die gewählte Stelle untersuchen';

  @override
  String get party_zug_befragen => 'Das Gespräch führen';

  @override
  String get party_zug_umweg => 'Ein anderer Zugang zur selben Quelle';

  @override
  String get party_zug_kurz => 'Szene abkürzen';

  @override
  String get party_zug_blockiert =>
      'Der Weg ist nicht erreichbar. Die Untersuchung bleibt offen.';

  @override
  String party_zug_nachtzeit(String min) {
    return '$min Nachtminuten übrig';
  }

  @override
  String party_zug_marken(String zahl) {
    return 'Marken: $zahl';
  }

  @override
  String get party_zug_gruendlich =>
      'Gründlich suchen · +2 auf den Wurf · 2 Nachtminuten mehr';

  @override
  String get party_zug_gruendlich_selbst =>
      'Gründlich suchen · ein Tipp frei oder +2 auf den Wurf · 2 Nachtminuten mehr';

  @override
  String get party_zug_wuerfel => 'Der Würfel';

  @override
  String party_zug_pate(String name) {
    return 'Gib das Gerät an $name, jetzt wird gewürfelt!';
  }

  @override
  String get party_zug_werfen => 'Würfeln';

  @override
  String get party_zug_marke_einsetzen => 'Eine Marke einsetzen · +1';

  @override
  String get party_zug_marke_deckel =>
      'Der Bonus liegt bereits bei +2. Keine Marke wird verbraucht.';

  @override
  String party_zug_chancen(String mod) {
    return 'Vor dem Wurf · Bonus $mod';
  }

  @override
  String get party_zug_garantie =>
      'Pech-Garantie: Dieser Anlauf gelingt mindestens teilweise.';

  @override
  String get party_zug_garantie_kurz => 'Garantie';

  @override
  String get party_zug_erfolg => 'Erfolg';

  @override
  String get party_zug_teilerfolg => 'Teilerfolg';

  @override
  String get party_zug_pech => 'Pech';

  @override
  String get party_zug_erfolg_folge =>
      'Du bekommst den Fund und gewinnst 7 Nachtminuten.';

  @override
  String get party_zug_teilerfolg_folge =>
      'Du bekommst den Fund. Zeit gewinnst du dabei nicht.';

  @override
  String get party_zug_pech_folge =>
      'Bei Pech gibt es noch keinen Fund, aber eine Marke. Dann versuchst du es noch einmal oder nimmst einen Umweg.';

  @override
  String get party_zug_auftakt_folge =>
      'Das ist nur ein Probewurf: Er bringt keinen Fund und kostet keine Zeit. Bei Pech bekommst du eine Marke.';

  @override
  String party_zug_rechnung(
    String a,
    String b,
    String mod,
    String summe,
    String anlauf,
  ) {
    return 'Gewürfelt: $a und $b, Bonus $mod, zusammen $summe · Anlauf $anlauf';
  }

  @override
  String get party_zug_tischruf => 'Tischruf: Wie geht es weiter?';

  @override
  String get party_zug_pech_szene =>
      'Dieser Versuch geht schief. Die Spur bleibt aber da, und zum Trost gibt es eine Marke.';

  @override
  String get party_zug_nochmal => 'Nochmal · 3 Nachtminuten';

  @override
  String get party_zug_umweg_knopf => 'Umweg · 3 Nachtminuten';

  @override
  String get party_zug_fund_zeigen => 'Fund ansehen';

  @override
  String get party_zug_protokoll => 'Würfelprotokoll';

  @override
  String get party_zug_kein_wurf =>
      'Noch kein Wurf. Befragungen bleiben würfelfrei.';

  @override
  String get party_zug_wahl_bindung =>
      'Geht der Wurf schief, versuchst du es hier noch einmal.';

  @override
  String get party_zug_wahl_selbst =>
      'Gleich versuchst du es selbst oder lässt die Würfel entscheiden.';

  @override
  String get logo_stamp => 'Ungelöst';

  @override
  String lobby_bot_slot(int n) {
    return 'KI-Partner $n';
  }

  @override
  String hub_streak_label(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Tage in Folge',
      one: 'Tag in Folge',
      zero: 'Keine Serie',
    );
    return '$_temp0';
  }

  @override
  String get detektei_neuer_abend => 'Neuer Abend';

  @override
  String get detektei_beitreten => 'Beitreten';

  @override
  String get recht_titel => 'Datenschutz und Impressum';

  @override
  String get recht_lizenzen => 'Lizenzen';

  @override
  String get app_oeffnen => 'In der App öffnen';

  @override
  String get app_oeffnen_frage => 'Mordakte ist schon auf diesem Gerät?';

  @override
  String get sprung_mitspielen => 'Mitspielen';

  @override
  String get sprung_mitspielen_dazu => 'Mit Raumcode beitreten';

  @override
  String get umzug_titel => 'Spielstand übertragen';

  @override
  String get umzug_senden_titel => 'Von diesem Gerät mitnehmen';

  @override
  String get umzug_senden_hinweis =>
      'Profil, Karten, Akten und ein laufender Abend ziehen auf ein anderes Handy, Tablet oder einen PC um. Hier bleibt alles, wie es ist.';

  @override
  String get umzug_senden_knopf => 'Code zeigen';

  @override
  String get umzug_holen_titel => 'Auf dieses Gerät holen';

  @override
  String get umzug_holen_hinweis =>
      'Das andere Gerät zeigt einen Code. Tippe ihn hier ein.';

  @override
  String get umzug_holen_knopf => 'Code eingeben';

  @override
  String get umzug_vorher_titel => 'Vorheriger Spielstand';

  @override
  String get umzug_vorher_knopf => 'Zurückholen';

  @override
  String umzug_info(String name, String rang, int abende) {
    String _temp0 = intl.Intl.pluralLogic(
      abende,
      locale: localeName,
      other: '$abende Abende',
      one: '1 Abend',
      zero: 'noch kein Abend',
    );
    return '$name, $rang, $_temp0';
  }

  @override
  String get umzug_ohne_name => 'Ohne Namen';

  @override
  String get umzug_verbinde => 'Verbindung wird aufgebaut';

  @override
  String get umzug_code_zeigen =>
      'Öffne Mordakte auf dem anderen Gerät. Tippe dort im Profil auf „Spielstand übertragen“ und dann auf „Code eingeben“.';

  @override
  String get umzug_code_wartet =>
      'Diese Seite wartet, bis sich das andere Gerät meldet.';

  @override
  String get umzug_zahl_frage => 'Zeigt das andere Gerät dieselbe Zahl?';

  @override
  String get umzug_zahl_hinweis =>
      'Eine andere Zahl heißt: Das ist ein fremdes Gerät. Sende dann nichts.';

  @override
  String get umzug_zahl_stimmt => 'Ja, senden';

  @override
  String get umzug_zahl_falsch => 'Andere Zahl';

  @override
  String get umzug_sendet => 'Der Spielstand wird gesendet';

  @override
  String get umzug_gesendet_titel => 'Angekommen';

  @override
  String get umzug_gesendet =>
      'Der Spielstand liegt jetzt auf beiden Geräten. Tippe auf dem anderen auf „Übernehmen“. Danach zählt jedes Gerät für sich weiter.';

  @override
  String get umzug_code_eingeben => 'Welchen Code zeigt das andere Gerät?';

  @override
  String get umzug_code_los => 'Verbinden';

  @override
  String get umzug_zahl_zeigen =>
      'Vergleiche diese Zahl mit dem anderen Gerät und tippe dort auf „Ja, senden“.';

  @override
  String get umzug_holt => 'Der Spielstand kommt an';

  @override
  String get umzug_angekommen => 'Dieser Spielstand ist da';

  @override
  String umzug_ersetzt(String stand) {
    return 'Er ersetzt den Spielstand auf diesem Gerät: $stand. Du kannst ihn auf dieser Seite wieder zurückholen.';
  }

  @override
  String get umzug_uebernehmen => 'Übernehmen';

  @override
  String get umzug_uebernommen_titel => 'Übernommen';

  @override
  String get umzug_uebernommen =>
      'Dieses Gerät spielt jetzt mit dem übertragenen Stand weiter.';

  @override
  String get umzug_fertig => 'Fertig';

  @override
  String get umzug_kein_netz =>
      'Keine Verbindung. Prüfe das Internet und versuche es noch einmal.';

  @override
  String get umzug_niemand =>
      'Unter diesem Code wartet kein Gerät. Prüfe den Code und lass die Seite auf dem anderen Gerät offen.';

  @override
  String get umzug_code_falsch =>
      'Diesen Code gibt es nicht. Er hat sechs Zeichen.';

  @override
  String get umzug_abgebrochen =>
      'Das andere Gerät antwortet nicht mehr. Versuche es mit einem neuen Code noch einmal.';

  @override
  String get umzug_unlesbar =>
      'Dieser Spielstand kommt aus einer neueren Fassung. Aktualisiere die App auf diesem Gerät.';

  @override
  String get stimmen_titel => 'Stimmen der Geschichte';

  @override
  String get stimmen_hinweis =>
      'Beim Öffnen einer Akte oder eines Kapitels lädt die App die Stimmen dazu. Fehlt eine, liest die Stimme deines Geräts.';

  @override
  String get stimmen_von_selbst => 'Stimmen von selbst laden';

  @override
  String stimmen_stand(double da, double gesamt) {
    final intl.NumberFormat daNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String daString = daNumberFormat.format(da);
    final intl.NumberFormat gesamtNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String gesamtString = gesamtNumberFormat.format(gesamt);

    return '$daString von $gesamtString MB geladen';
  }

  @override
  String stimmen_laeuft(double da, double gesamt) {
    final intl.NumberFormat daNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String daString = daNumberFormat.format(da);
    final intl.NumberFormat gesamtNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String gesamtString = gesamtNumberFormat.format(gesamt);

    return 'Stimmen werden geladen: $daString von $gesamtString MB';
  }

  @override
  String get stimmen_fehlen =>
      'Die Stimmen dazu sind noch nicht auf dem Gerät.';

  @override
  String get stimmen_kein_netz =>
      'Gerade kein Netz. Die App versucht es gleich wieder.';

  @override
  String get stimmen_kein_platz =>
      'Auf dem Gerät ist kein Platz mehr für die Stimmen.';

  @override
  String get stimmen_laden => 'Laden';

  @override
  String get stimmen_alle_laden => 'Alle laden';

  @override
  String get stimmen_anhalten => 'Anhalten';

  @override
  String get stimmen_loeschen => 'Vom Gerät löschen';

  @override
  String get detektei_beitreten_hinweis =>
      'Mit Raumcode oder QR-Code einem Abend beitreten.';

  @override
  String get detektei_bald => 'bald';

  @override
  String get detektei_kampagne => 'Kampagne';

  @override
  String get detektei_kampagne_hinweis => 'Die Akten der Reihe nach';

  @override
  String detektei_personen(int min, int max) {
    return '$min bis $max Personen';
  }

  @override
  String get detektei_ton_spuk => 'Spuk';

  @override
  String get detektei_ton_noir => 'Noir';

  @override
  String get detektei_ton_humor => 'Humor';

  @override
  String get detektei_ton_abenteuer => 'Abenteuer';

  @override
  String get detektei_reihe_geschichte => 'Die Geschichte';

  @override
  String get detektei_reihe_zwischendurch => 'Für zwischendurch';

  @override
  String get detektei_reihe_abende => 'Krimiabende';

  @override
  String get detektei_reihe_party => 'Partyspiele';

  @override
  String get detektei_sammlung => 'Sammlung';

  @override
  String get detektei_sammlung_hinweis => 'Die Karten der Figuren';

  @override
  String get detektei_profil => 'Profil';

  @override
  String get detektei_profil_hinweis => 'Rang, Name und Ausrüstung';

  @override
  String get detektei_akten_fehler => 'Die Akten konnten nicht geladen werden.';

  @override
  String get detektei_nochmal => 'Nochmal versuchen';

  @override
  String get detektei_akte_spielen => 'Diese Akte spielen';

  @override
  String get detektei_akte_druckmappe => 'Druckmappe';

  @override
  String get detektei_akte_unbekannt => 'Diese Akte gibt es nicht.';

  @override
  String get detektei_druck_titel => 'Druckmappe';

  @override
  String get detektei_druck_hinweis =>
      'So geht’s:\n1. Personen und Detektiv oder Detektivin einstellen.\n2. Unten auf „Druckmappe vorbereiten“ tippen.\n3. Datei antippen, kurz warten, dann speichern oder teilen.';

  @override
  String get detektei_druck_vorbereiten => 'Druckmappe vorbereiten';

  @override
  String get detektei_druck_pdfs => 'PDFs zum Ausdrucken';

  @override
  String get detektei_druck_personen => 'Personen am Tisch';

  @override
  String detektei_druck_personen_anzahl(String anzahl) {
    return '$anzahl Personen';
  }

  @override
  String detektei_druck_personen_rollen(String rollen) {
    return '$rollen Rollen, Detektiv und Erzähler';
  }

  @override
  String get detektei_druck_personen_weniger => 'Eine Person weniger';

  @override
  String get detektei_druck_personen_mehr => 'Eine Person mehr';

  @override
  String get detektei_druck_detektiv => 'Wer ermittelt?';

  @override
  String get detektei_druck_detektiv_m => 'Detektiv';

  @override
  String get detektei_druck_detektiv_w => 'Detektivin';

  @override
  String get detektei_druck_inhalt => 'Das liegt in der Mappe';

  @override
  String detektei_druck_hefte(int anzahl) {
    String _temp0 = intl.Intl.pluralLogic(
      anzahl,
      locale: localeName,
      other: '$anzahl Hefte',
      one: '1 Heft',
    );
    return '$_temp0';
  }

  @override
  String abend_schritt(int n, int gesamt) {
    return 'Schritt $n von $gesamt';
  }

  @override
  String get abend_schritt_akte => 'Akte';

  @override
  String get abend_schritt_spielweise => 'Spielweise';

  @override
  String get abend_schritt_einstellungen => 'Einstellungen';

  @override
  String get abend_schritt_start => 'Start';

  @override
  String get abend_akte_titel => 'Welche Akte spielt ihr?';

  @override
  String get abend_akte_hinweis =>
      'Jede Akte ist ein eigener Fall mit eigenen Figuren.';

  @override
  String get abend_spielweise_titel => 'Wie spielt ihr?';

  @override
  String get abend_spielweise_hinweis =>
      'Wähle zuerst die Spielweise. Sie bestimmt, wie der Abend abläuft.';

  @override
  String get abend_spielweise_solo => 'Solo mit Bots';

  @override
  String get abend_spielweise_solo_text =>
      'Du ermittelst allein. Bots übernehmen die Gäste.';

  @override
  String get abend_spielweise_reihum => 'Ein Gerät reihum';

  @override
  String get abend_spielweise_reihum_text =>
      'Ein Gerät geht am Tisch von Hand zu Hand. Jede Person liest ihre Rolle verdeckt.';

  @override
  String get abend_spielweise_eigene => 'Jeder am eigenen Gerät';

  @override
  String get abend_spielweise_eigene_text =>
      'Jede Person spielt an ihrem eigenen Gerät. Ihr verbindet euch über einen Raumcode.';

  @override
  String get abend_spielweise_eigene_bald =>
      'Kommt bald: Online-Abende mit Raumcode.';

  @override
  String get abend_einstellungen_titel => 'Einstellungen für den Abend';

  @override
  String get abend_laedt => 'Die Akte wird vorbereitet …';

  @override
  String get abend_fehler => 'Die Akte konnte nicht geladen werden.';

  @override
  String get abend_nochmal => 'Nochmal versuchen';

  @override
  String get abend_weiter => 'Weiter';

  @override
  String get abend_start_titel => 'Bereit?';

  @override
  String get abend_start_hinweis =>
      'Mit dem Start beginnt die Rollenverteilung.';

  @override
  String get abend_start_akte => 'Akte';

  @override
  String get abend_start_spielweise => 'Spielweise';

  @override
  String get abend_start_personen => 'Personen';

  @override
  String get abend_start_dauer => 'Rundendauer';

  @override
  String get abend_start => 'Abend beginnen';

  @override
  String get abend_pause => 'Pause';

  @override
  String get abend_pause_text =>
      'Der Abend ist gespeichert. Ihr könnt jederzeit aufhören und später genau hier weiterspielen.';

  @override
  String get abend_pause_text_solo =>
      'Der Abend ist gespeichert. Du kannst jederzeit aufhören und später genau hier weiterspielen.';

  @override
  String get abend_pause_verlassen => 'Später weiterspielen';

  @override
  String get abend_abbrechen => 'Abend abbrechen';

  @override
  String get abend_abbrechen_titel => 'Abend abbrechen?';

  @override
  String get abend_abbrechen_text =>
      'Der Abend endet hier, es gibt keine Belohnung. Er lässt sich danach nicht fortsetzen.';

  @override
  String get abend_abbrechen_ja => 'Abend abbrechen';

  @override
  String get abend_abbrechen_nein => 'Weiterspielen';

  @override
  String get abend_klasse_titel => 'Deine Ermittlerklasse';

  @override
  String get abend_klasse_hinweis =>
      'Dein Abend bringt dir immer eine Sammelkarte deiner Klasse.';

  @override
  String abend_klasse_gesperrt(String klasse, String rang) {
    return '$klasse, gesperrt, $rang';
  }

  @override
  String get abend_klasse_forensic_faehigkeit_name => 'Spurenblick';

  @override
  String get abend_klasse_forensic_faehigkeit =>
      'Suchstellen und Erkundungsorte leuchten schon von weitem.';

  @override
  String get abend_klasse_profiler_faehigkeit_name => 'Menschenkenner';

  @override
  String get abend_klasse_profiler_faehigkeit =>
      'Du siehst Gesprächspartner und ihre Stimmung sofort.';

  @override
  String get abend_klasse_excop_faehigkeit_name => 'Ortskundig';

  @override
  String get abend_klasse_excop_faehigkeit =>
      'Türen, verschlossene Türen und Treppen sind umrandet.';

  @override
  String get abend_klasse_journalist_faehigkeit_name => 'Gerüchte';

  @override
  String get abend_klasse_journalist_faehigkeit =>
      'Im Vorbeigehen schnappst du Gerüchte auf.';

  @override
  String get abend_klasse_medic_faehigkeit_name => 'Laufschritt';

  @override
  String get abend_klasse_medic_faehigkeit =>
      'Du läufst auf der Karte schneller.';

  @override
  String get abend_klasse_fair =>
      'Diese Fähigkeit ändert nie Fakten, Punkte oder Würfel.';

  @override
  String get abend_klasse_karte_titel => 'Auf der Karte';

  @override
  String get abend_klasse_karten_titel => 'Sammelkarten dieser Klasse';

  @override
  String get abend_klasse_karte_besessen => 'in deiner Sammlung';

  @override
  String get detektiv_karte_titel => 'Deine Detektivkarte';

  @override
  String get detektiv_karte_oeffnen => 'Detektivkarte';

  @override
  String get detektiv_karte_hinweis =>
      'Wer ermittelt, liest hier Auftrag und Regeln.';

  @override
  String get detektiv_karte_auftrag => 'Dein Auftrag';

  @override
  String get detektiv_karte_auftrag_1 => 'Finde heraus, wer es war.';

  @override
  String detektiv_karte_auftrag_2(int runden, int entscheidungen) {
    return '$runden Runden, $entscheidungen Entscheidungen, dann die Anklage.';
  }

  @override
  String get detektiv_karte_auftrag_3 =>
      'Anklage und Punkte bestimmen zusammen das Ende.';

  @override
  String get detektiv_karte_regeln => 'Deine Regeln';

  @override
  String get detektiv_karte_regel_1 =>
      'Je Entscheidung wählst du genau eine Möglichkeit.';

  @override
  String get detektiv_karte_regel_2 =>
      'Gute Entscheidungen geben Punkte, sichtbar erst am Ende.';

  @override
  String get detektiv_karte_regel_3 =>
      'Was dir zugeflüstert wird, prüfst du selbst.';

  @override
  String get detektiv_karte_klasse => 'Deine Klasse';

  @override
  String get detektiv_karte_belohnung =>
      'Jeder Abend bringt eine Sammelkarte deiner Klasse.';

  @override
  String get detektiv_karte_befragungen => 'So laufen Befragungen';

  @override
  String get detektiv_karte_befragung_1 => 'Frag gezielt: Wer war wann wo?';

  @override
  String get detektiv_karte_befragung_2 => 'Du fragst nach und hörst genau zu.';

  @override
  String get detektiv_karte_befragung_3 =>
      'Schreib auf, was nicht zusammenpasst.';

  @override
  String get abend_feste_loesung_titel => 'Feste Lösung';

  @override
  String get abend_feste_loesung_hinweis =>
      'Diese Akte hat eine feste Lösung. Wer sie schon kennt, spielt am besten eine Rolle statt der Ermittlung.';

  @override
  String get abend_feste_loesung_solo =>
      'Diese Akte hat eine feste Lösung. Wer sie schon kennt, wählt besser eine andere Akte.';

  @override
  String get abend_feste_loesung_online =>
      'Diese Akte hat eine feste Lösung. Wer sie schon kennt, spielt am besten eine Rolle statt der Ermittlung. Dann öffnet besser jemand anderes den Raum.';

  @override
  String get abend_druck_nur_pdfs =>
      'Nur die PDFs, ohne Abend? Die gibt es bei der Akte unter „PDFs zum Ausdrucken“.';

  @override
  String get abend_druck_mappe_hinweis =>
      'Das Kammerspiel spielt ihr ganz auf Papier, die App begleitet den Abend nicht. Personen und Detektiv stellst du in der Druckmappe ein, dort entstehen die PDFs.';

  @override
  String get abend_einstellungen_druck_hinweis =>
      'Zum Drucken gibt es hier nichts weiter einzustellen.';

  @override
  String get abend_start_druck_hinweis =>
      'Weiter geht es in der Druckmappe der Akte.';

  @override
  String get abend_zur_druckmappe => 'Zur Druckmappe';

  @override
  String get profil_klasse_hinweis =>
      'Tippe auf eine Klasse, um sie zu wählen. Dein Abend bringt dir eine Sammelkarte dieser Klasse.';

  @override
  String profil_klasse_akten(String akten) {
    return 'Wirkt nur in diesen Akten: $akten.';
  }

  @override
  String get profil_klasse_akten_allgemein =>
      'Die Fähigkeiten wirken nicht in jeder Akte.';

  @override
  String get profil_klasse_gewaehlt => 'Gewählt';

  @override
  String get karten_sammlung_titel => 'Sammlung';

  @override
  String get karten_sammlung_text =>
      'Die Karten der Figuren und Detektivklassen. Tippe eine Karte an, um sie groß zu sehen.';

  @override
  String get karten_seltenheit_zinn => 'Zinn';

  @override
  String get karten_seltenheit_messing => 'Messing';

  @override
  String get karten_seltenheit_blutgold => 'Blutgold';

  @override
  String get karten_rueckseite => 'Kartenrückseite';

  @override
  String profil_chip_semantik(String name, String rang, int xp) {
    return 'Profil von $name, $rang, $xp Erfahrungspunkte';
  }

  @override
  String karten_sammlung_fortschritt(int x, int y) {
    return '$x von $y Karten';
  }

  @override
  String karten_figur_fortschritt(int x, int y) {
    return '$x von $y';
  }

  @override
  String get karten_tab_klassen => 'Detektivklassen';

  @override
  String get karten_sammlung_leer =>
      'Für diese Akte gibt es noch keine Karten.';

  @override
  String get karten_laedt => 'Die Karten werden geladen …';

  @override
  String get karten_fehler => 'Die Karten konnten nicht geladen werden.';

  @override
  String get karten_unbekannt => 'Unbekannte Karte';

  @override
  String karten_unbekannt_semantik(String figur) {
    return '$figur: noch nicht gefunden';
  }

  @override
  String get karten_noch_nicht => 'Noch nicht gefunden';

  @override
  String get karten_neu => 'NEU';

  @override
  String karten_anzahl(int n) {
    return '$n×';
  }

  @override
  String karten_besitz(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Du besitzt $n Exemplare.',
      one: 'Du besitzt 1 Exemplar.',
    );
    return '$_temp0';
  }

  @override
  String karten_ladungen(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Ladungen',
      one: '1 Ladung',
    );
    return '$_temp0';
  }

  @override
  String get karten_seltenheit_gewoehnlich => 'Gewöhnlich';

  @override
  String get karten_seltenheit_selten => 'Selten';

  @override
  String get karten_seltenheit_legendaer => 'Legendär';

  @override
  String get karten_art_werkzeug => 'Werkzeug';

  @override
  String get karten_art_marke => 'Marke';

  @override
  String get karten_art_zeit => 'Zeit';

  @override
  String get karten_art_gruendlich => 'Gründlich';

  @override
  String get karten_art_nochmal => 'Nochmal';

  @override
  String get karten_art_umweg => 'Umweg';

  @override
  String get karten_art_abstecher => 'Abstecher';

  @override
  String get karten_art_erinnerung => 'Erinnerung';

  @override
  String get karten_art_kosmetik => 'Aussehen';

  @override
  String get karten_quelle_titel => 'So bekommst du sie';

  @override
  String get karten_quelle_rolle =>
      'Spiele diese Rolle oder Klasse zu Ende, oder habe die Figur an deinem Tisch.';

  @override
  String get karten_quelle_taeter =>
      'Überführe diese Figur mit einer richtigen Anklage.';

  @override
  String get karten_quelle_meister => 'Erreiche das Meister-Ende der Akte.';

  @override
  String get karten_quelle_abstecher =>
      'Erkunde einen Ort der Akte erfolgreich.';

  @override
  String get karten_quelle_start => 'Gehört zum Startset.';

  @override
  String get karten_deck_bearbeiten => 'Deck bearbeiten';

  @override
  String get karten_deck_titel => 'Dein Deck';

  @override
  String get karten_deck_text =>
      'Höchstens drei Karten, je Art eine. Am Abend liegen sie als gemeinsame Hilfe auf dem Tisch. Eine Karte gleicher Art ersetzt die bisherige.';

  @override
  String karten_deck_platz(int n) {
    return 'Platz $n';
  }

  @override
  String get karten_deck_leer => 'Leer';

  @override
  String karten_deck_ladungen(int x, int y) {
    return 'Ladungen $x von $y';
  }

  @override
  String get karten_deck_voll =>
      'Das Deck ist voll. Nimm zuerst eine Karte heraus.';

  @override
  String get karten_deck_zuviel => 'Zu viele Ladungen für das Deck.';

  @override
  String get karten_deck_deine => 'Deine spielbaren Karten';

  @override
  String get karten_deck_keine =>
      'Du hast noch keine spielbare Karte. Spiele Abende, um Karten zu finden.';

  @override
  String karten_deck_einsetzen(String titel) {
    return '$titel ins Deck legen';
  }

  @override
  String karten_deck_entfernen(String titel) {
    return '$titel aus dem Deck nehmen';
  }

  @override
  String get karten_deck_drin => 'Im Deck';

  @override
  String get karten_deck_fertig => 'Fertig';

  @override
  String get karten_deck_abend_titel => 'Deck für diesen Abend';

  @override
  String get karten_deck_abend_leer =>
      'Kein Deck gelegt. Der Abend läuft auch ohne Karten.';

  @override
  String get karten_deck_aendern => 'Deck ändern';

  @override
  String karten_detektei_neueste(String titel) {
    return 'Neueste Karte: $titel';
  }

  @override
  String get karten_hand_titel => 'Deine Karten';

  @override
  String karten_hand_karte(String titel, int rest, int max) {
    return '$titel, noch $rest von $max Ladungen';
  }

  @override
  String get karten_hand_spielbar => 'Jetzt spielbar';

  @override
  String get karten_hand_gesperrt => 'Jetzt nicht spielbar';

  @override
  String get karten_hand_gewaehlt => 'Eingesetzt';

  @override
  String get karten_hand_leer => 'Aufgebraucht';

  @override
  String get karten_hand_spielen => 'Spielen';

  @override
  String get karten_hand_schliessen => 'Schließen';

  @override
  String get karten_hand_wuerfel =>
      'Tippe die Werkzeug-Karte: +1 auf diesen Wurf.';

  @override
  String get karten_hand_tischruf =>
      'Tippe die passende Karte: Nochmal oder Umweg ohne Nachtminuten.';

  @override
  String get karten_hand_gruendlich =>
      'Tippe die Gründlich-Karte: gründlich ohne Nachtminuten.';

  @override
  String get karten_hand_karte_hinweis =>
      'Zeit-, Marken- und Erinnerungskarten spielst du zwischen den Zügen.';

  @override
  String get karten_hand_im_zug =>
      'Diese Karte wirkt im passenden Moment eines Zuges: beim Würfeln, nach Pech oder bei der Wahl.';

  @override
  String karten_erkunden(String name) {
    return 'Erkunden: $name';
  }

  @override
  String get karten_erkunden_marke => 'Abstecher';

  @override
  String get karten_erkunden_text =>
      'Freiwillig: ein kurzer Blick in eine Ecke. Das bringt Stimmung und vielleicht eine Karte, aber nie einen Hinweis zum Fall.';

  @override
  String karten_erkunden_kosten(int min, int pech) {
    return 'Kostet $min Nachtminuten. Bei Pech kommen $pech dazu.';
  }

  @override
  String get karten_erkunden_los => 'Erkunden';

  @override
  String get karten_erkunden_nein => 'Nicht jetzt';

  @override
  String karten_erkunden_karte(String titel) {
    return 'Abstecher-Karte einsetzen: $titel (ohne Nachtminuten)';
  }

  @override
  String get karten_erkunden_wuerfel =>
      'Pech zeigt hier nur ein Missgeschick. Einen Tischruf gibt es nicht.';

  @override
  String get karten_erkunden_fund => 'Nebenfund';

  @override
  String get karten_erkunden_liste => 'Freiwillig erkunden';

  @override
  String karten_gruendlich_karte(String titel) {
    return 'Gründlich-Karte einsetzen: $titel (ohne Nachtminuten)';
  }

  @override
  String get abend_belohnung_marke => 'Belohnung';

  @override
  String get abend_belohnung_titel => 'Abend abgeschlossen';

  @override
  String get abend_belohnung_karten => 'Neue Karten';

  @override
  String get abend_belohnung_tipp => 'Tippe eine Karte, um sie umzudrehen.';

  @override
  String get abend_belohnung_alle => 'Alle umdrehen';

  @override
  String get abend_belohnung_keine => 'Diesmal gibt es keine Karte.';

  @override
  String get abend_belohnung_doppelt => 'Doppelt';

  @override
  String abend_belohnung_verdeckt(int nr, int gesamt) {
    return 'Karte $nr von $gesamt, verdeckt. Tippen zum Umdrehen.';
  }

  @override
  String abend_belohnung_xp(int xp) {
    return '+$xp Erfahrungspunkte';
  }

  @override
  String get abend_belohnung_xp_titel => 'Erfahrung';

  @override
  String abend_belohnung_rang_stempel(String rang) {
    return 'BEFÖRDERT: $rang';
  }

  @override
  String abend_belohnung_rang_semantik(String rang) {
    return 'Neuer Rang: $rang';
  }

  @override
  String get abend_belohnung_erfolge => 'Neue Erfolge';

  @override
  String abend_belohnung_garderobe(String sachen) {
    return 'Neu im Profil: $sachen';
  }

  @override
  String get abend_belohnung_bereits => 'Dieser Abend ist schon verbucht.';

  @override
  String get abend_belohnung_laedt => 'Die Belohnung wird gezählt …';

  @override
  String get abend_belohnung_fehler =>
      'Die Belohnung konnte nicht verbucht werden.';

  @override
  String get abend_belohnung_detektei => 'Zur Detektei';

  @override
  String karten_erkunden_erfolg_folge(int min) {
    return 'Ein Fund für die Sammlung. Du gewinnst $min Nachtminuten.';
  }

  @override
  String get karten_erkunden_teilerfolg_folge =>
      'Ein kleiner Fund für die Sammlung. Die Nachtzeit bleibt, wie sie ist.';

  @override
  String karten_erkunden_pech_folge(int min) {
    return 'Nur ein Missgeschick. Das kostet $min Nachtminuten, dafür gibt es eine Marke.';
  }

  @override
  String get abend_belohnung_ansehen => 'Belohnung ansehen';

  @override
  String get online_einstellungen_hinweis =>
      'Wie viele Rollen es gibt, legst du gleich in der Lobby fest. Freie Rollen übernehmen Bots.';

  @override
  String get online_raum_oeffnen => 'Raum öffnen';

  @override
  String get online_start_hinweis =>
      'Beim Öffnen verbindet sich dein Gerät mit dem Spielserver. Danach treten die anderen mit dem Raumcode bei.';

  @override
  String get online_oeffnen_fehler => 'Der Raum konnte nicht angelegt werden.';

  @override
  String get online_lobby_marke => 'Jeder am eigenen Gerät';

  @override
  String get online_lobby_titel => 'Lobby';

  @override
  String get online_lobby_untertitel =>
      'Die anderen treten mit dem Raumcode bei. Sind alle bereit, startest du den Abend.';

  @override
  String get online_lobby_verbinde => 'Raum wird geöffnet …';

  @override
  String get online_lobby_fehler =>
      'Der Spielserver ist gerade nicht erreichbar. Prüfe die Internetverbindung und versuche es noch einmal.';

  @override
  String get online_abend_starten => 'Abend starten';

  @override
  String get online_code_titel => 'Raumcode';

  @override
  String online_code_semantik(String code) {
    return 'Raumcode $code';
  }

  @override
  String get online_code_kopieren => 'Code kopieren';

  @override
  String get online_link_kopieren => 'Link kopieren';

  @override
  String get online_einladung_teilen => 'Einladung teilen';

  @override
  String get online_einladung_betreff => 'Einladung zum Krimi-Abend';

  @override
  String online_einladung_text(String link, String code) {
    return 'Komm zu unserem Krimi-Abend! Öffne den Link, dann bist du dabei. Du musst nichts installieren.\n$link\nRaumcode: $code';
  }

  @override
  String get online_kopiert => 'Kopiert';

  @override
  String get online_qr_semantik => 'QR-Code zum Beitreten';

  @override
  String get online_qr_hinweis =>
      'Scannen oder in der Detektei auf „Beitreten“ tippen und den Code eingeben.';

  @override
  String get online_qr_hinweis_web =>
      'Mit der Handykamera scannen. Mitspielen geht direkt im Browser, ohne Installation.';

  @override
  String get online_tisch_titel => 'Am Tisch';

  @override
  String get online_tisch_leer => 'Noch ist niemand beigetreten.';

  @override
  String get online_spielleitung => 'Gastgeber';

  @override
  String get online_bereit => 'Bereit';

  @override
  String online_bereit_stand(int bereit, int alle) {
    return '$bereit von $alle bereit';
  }

  @override
  String get online_nicht_bereit => 'Nicht bereit';

  @override
  String get online_getrennt => 'Getrennt';

  @override
  String get online_verbunden => 'Verbunden';

  @override
  String get online_assistenz => 'Assistenz';

  @override
  String get online_alle_bereit => 'Alle sind bereit.';

  @override
  String get online_warten_bereit => 'Warten, bis alle bereit sind.';

  @override
  String get online_rollen_titel => 'Rollen';

  @override
  String online_rollen_anzahl(int n) {
    return '$n Rollen';
  }

  @override
  String get online_rollen_weniger => 'Weniger Rollen';

  @override
  String get online_rollen_mehr => 'Mehr Rollen';

  @override
  String online_rollen_bots(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Bots übernehmen die freien Rollen.',
      one: 'Ein Bot übernimmt die freie Rolle.',
      zero: 'Alle Rollen sind mit Gästen besetzt.',
    );
    return '$_temp0';
  }

  @override
  String get online_rollen_hinweis =>
      'Mindestens so viele Rollen wie Gäste, höchstens so viele, wie die Akte kennt.';

  @override
  String get online_schliessen_titel => 'Raum schließen?';

  @override
  String get online_schliessen_text =>
      'Alle, die schon beigetreten sind, werden getrennt.';

  @override
  String get online_schliessen_ja => 'Raum schließen';

  @override
  String get online_schliessen_nein => 'Weiter warten';

  @override
  String online_leiste_raum(String code) {
    return 'Raum $code';
  }

  @override
  String online_leiste_online(int n, int gesamt) {
    return '$n von $gesamt Gästen online';
  }

  @override
  String get online_menue => 'Raum und Gäste';

  @override
  String get online_beenden => 'Abend beenden';

  @override
  String get online_beenden_titel => 'Abend für alle beenden?';

  @override
  String get online_beenden_text =>
      'Alle Gäste werden getrennt. Der Abend lässt sich danach nicht fortsetzen.';

  @override
  String get online_beenden_ja => 'Abend beenden';

  @override
  String get online_beenden_nein => 'Weiterspielen';

  @override
  String get online_rollen_erklaerung =>
      'Jede Person liest ihre Rolle auf dem eigenen Gerät. Du hast keine Rolle zu lesen.';

  @override
  String online_rollen_warten(int x, int y) {
    return 'Warten auf die Gäste: $x von $y haben ihre Rolle gelesen';
  }

  @override
  String get online_rollen_alle => 'Alle Gäste haben ihre Rolle gelesen.';

  @override
  String get online_rollen_ohne_gaeste =>
      'Alle Rollen spielen Bots. Es kann weitergehen.';

  @override
  String get online_rollen_gelesen => 'Gelesen';

  @override
  String get online_rollen_liest => 'Liest noch';

  @override
  String get online_wahl_hinweis =>
      'Die Gäste wählen auf ihren Geräten. Die Bots stimmen von selbst ab.';

  @override
  String online_wahl_fortschritt(int x, int y) {
    return '$x von $y Gästen haben abgestimmt';
  }

  @override
  String get online_wahl_nur_bots =>
      'Alle Rollen spielen Bots, sie haben von selbst abgestimmt.';

  @override
  String get online_wahl_abgegeben_kurz => 'Abgestimmt';

  @override
  String get online_wahl_waehlt => 'Wählt noch';

  @override
  String online_wuerfelt(String name) {
    return '$name würfelt …';
  }

  @override
  String get online_fehler_nicht_bereit => 'Noch nicht alle sind bereit.';

  @override
  String get online_fehler_nicht_dran =>
      'Du bist gerade nicht mit Würfeln dran.';

  @override
  String get online_fehler_phase =>
      'Das geht in diesem Abschnitt gerade nicht.';

  @override
  String get online_fehler_schon_gewaehlt => 'Du hast schon gewählt.';

  @override
  String get online_fehler_keine_antwort =>
      'Keine Antwort vom Gastgeber. Versuche es noch einmal.';

  @override
  String get online_fehler_allgemein =>
      'Das hat nicht geklappt. Versuche es noch einmal.';

  @override
  String get online_fehler_code =>
      'Diesen Raumcode gibt es nicht. Er hat sechs Zeichen, nie ein B, G, I, O, Q, S oder Z und nur die Ziffern 3, 4, 7 und 9.';

  @override
  String get online_fehler_relay =>
      'Der Spielserver ist gerade nicht erreichbar. Prüfe deine Internetverbindung und versuche es noch einmal.';

  @override
  String get online_fehler_kein_raum =>
      'Es gibt keinen Raum mit diesem Code, oder der Gastgeber ist nicht online.';

  @override
  String get online_fehler_zeit =>
      'Keine Antwort in der Zeit. Versuche es noch einmal.';

  @override
  String get online_fehler_voll => 'Der Raum ist voll.';

  @override
  String get online_fehler_gestartet => 'Der Abend hat schon begonnen.';

  @override
  String get online_fehler_proto =>
      'Diese App-Version passt nicht zum Raum. Aktualisiere die App.';

  @override
  String get online_fehler_inhalt =>
      'Die Fassungen der Akten passen nicht zusammen. Aktualisiere die App auf beiden Geräten.';

  @override
  String get online_fehler_name => 'Bitte gib einen Namen ein.';

  @override
  String get online_beitreten_marke => 'Online-Abend';

  @override
  String get online_beitreten_titel => 'Einem Abend beitreten';

  @override
  String get online_beitreten_untertitel =>
      'Gib den Raumcode ein, den der Gastgeber zeigt.';

  @override
  String get online_code_feld => 'Raumcode';

  @override
  String get online_code_platzhalter => 'ABC-DEF';

  @override
  String get online_name_feld => 'Dein Name';

  @override
  String get online_name_platzhalter => 'So heißt du am Tisch';

  @override
  String get online_beitreten_los => 'Beitreten';

  @override
  String get online_beitreten_laeuft => 'Verbinde …';

  @override
  String online_zurueck_in_raum(String code) {
    return 'Zurück in Raum $code';
  }

  @override
  String get online_zurueck_hinweis =>
      'Du hast noch einen Platz in diesem Abend.';

  @override
  String get online_vergessen => 'Vergessen';

  @override
  String online_zurueck_zum_abend(String code) {
    return 'Zurück zum Abend $code';
  }

  @override
  String get online_zurueck_gastgeber_hinweis =>
      'Du führst diesen Abend. Er ist auf diesem Gerät gespeichert.';

  @override
  String get online_verwerfen => 'Verwerfen';

  @override
  String get online_rueckkehr_fehler => 'Die Rückkehr hat nicht geklappt.';

  @override
  String get online_status_verbinde => 'Verbinde …';

  @override
  String get online_status_pausiert => 'Gastgeber getrennt, Abend pausiert';

  @override
  String get online_status_geschlossen => 'Der Abend wurde beendet.';

  @override
  String get online_status_getrennt =>
      'Keine Verbindung. Prüfe dein Internet. Dein Platz bleibt reserviert.';

  @override
  String get online_lobby_getrennt =>
      'Die Verbindung zum Spielserver ist weg. Gäste können gerade nicht beitreten, und der Abend lässt sich nicht starten. Dein Gerät verbindet sich von selbst neu.';

  @override
  String get online_leiste_getrennt =>
      'Verbindung weg: Gäste erfahren gerade nichts';

  @override
  String get online_zur_detektei => 'Zur Detektei';

  @override
  String online_gast_marke(String code) {
    return 'Raum $code';
  }

  @override
  String get online_gast_lobby_titel => 'Warten auf den Start';

  @override
  String get online_gast_lobby_hinweis =>
      'Tippe auf „Bereit“. Sind alle bereit, startet der Gastgeber den Abend.';

  @override
  String get online_bereit_knopf => 'Bereit';

  @override
  String get online_bereit_zurueck => 'Doch nicht bereit';

  @override
  String get online_rolle_marke => 'Deine Rolle';

  @override
  String get online_dossier_wer => 'Wer ich bin';

  @override
  String get online_dossier_ziel => 'Mein Ziel';

  @override
  String get online_dossier_weiss => 'Was ich weiß';

  @override
  String get online_dossier_verbirgt => 'Was ich verberge';

  @override
  String get online_dossier_tarnung => 'Meine Tarngeschichte';

  @override
  String get online_dossier_tatwissen => 'Was wirklich geschah';

  @override
  String get online_dossier_besetzung => 'Besetzung';

  @override
  String get online_dossier_aufdecken => 'Aufdecken';

  @override
  String get online_dossier_zudecken => 'Wieder zudecken';

  @override
  String get online_dossier_stempel => 'Geheim';

  @override
  String get online_gelesen_knopf => 'Gelesen';

  @override
  String get online_gelesen_warten =>
      'Du hast deine Rolle gelesen. Es geht weiter, sobald alle gelesen haben.';

  @override
  String get online_assistenz_text =>
      'Du hast keine eigene Rolle und verfolgst den öffentlichen Verlauf des Abends mit.';

  @override
  String online_meine_rolle(String name) {
    return 'Meine Rolle: $name';
  }

  @override
  String get online_warten_spielleitung => 'Gleich geht es weiter …';

  @override
  String online_runde(int n) {
    return 'Runde $n';
  }

  @override
  String get online_erzaehler_titel => 'Erzähler';

  @override
  String get online_phase_rollen => 'Die Rollen werden gelesen';

  @override
  String get online_phase_intro => 'Die Nacht beginnt';

  @override
  String get online_phase_gespraeche => 'Gespräche';

  @override
  String get online_phase_entscheidungen => 'Ermittlung';

  @override
  String get online_phase_gruppenwahl => 'Gruppenwahl';

  @override
  String get online_phase_bonus => 'Ein Hinweis';

  @override
  String get online_phase_resuemee => 'Zwischenresümee';

  @override
  String get online_phase_anklage => 'Anklage';

  @override
  String get online_phase_finale => 'Finale';

  @override
  String get online_phase_aufloesung => 'Auflösung';

  @override
  String get online_phase_ende => 'Ende des Abends';

  @override
  String get online_phase_unbekannt => 'Der Abend läuft';

  @override
  String get online_gespraeche_titel => 'Deine Gespräche in dieser Runde';

  @override
  String get online_gespraeche_keine =>
      'In dieser Runde hast du kein Pflichtgespräch.';

  @override
  String online_gespraech_mit(String name) {
    return 'Gespräch mit $name';
  }

  @override
  String get online_gespraech_thema => 'Thema';

  @override
  String get online_gespraech_ziel => 'Dein Ziel';

  @override
  String get online_gespraech_eroeffnung => 'Eröffnung';

  @override
  String get online_bots_titel => 'Was am Tisch zu hören ist';

  @override
  String online_bot_spricht(String sprecher, String partner) {
    return '$sprecher spricht mit $partner';
  }

  @override
  String get online_preisgabe => 'Verrät';

  @override
  String get online_frage_titel => 'Die Frage';

  @override
  String get online_gewaehlt_titel => 'Gewählt';

  @override
  String get online_optionen_titel => 'Zur Wahl stehen';

  @override
  String get online_ermittlung_wartet => 'Der Detektiv wählt gerade …';

  @override
  String get online_ermittlung_fertig =>
      'Die Ermittlung dieser Runde ist abgeschlossen. Gleich geht es zur Gruppenwahl.';

  @override
  String get online_ermittlung_fertig_moment =>
      'Die Ermittlung dieser Runde ist abgeschlossen. Gleich zeigt sich, ob die Runde dem Detektiv etwas zuflüstert.';

  @override
  String online_nachtzeit(int min) {
    return 'Nachtzeit: $min Min.';
  }

  @override
  String online_marken(int n) {
    return 'Marken: $n';
  }

  @override
  String get online_auftakt => 'Der erste Wurf: Die Gruppe sucht nach Spuren.';

  @override
  String get online_abstecher => 'Der Detektiv erkundet einen Ort.';

  @override
  String get online_zug_aktion => 'Der Detektiv ist unterwegs …';

  @override
  String get online_wuerfel_titel => 'Würfel';

  @override
  String get online_wuerfel_du => 'Du würfelst für die Gruppe.';

  @override
  String online_chancen(int mod) {
    return 'Chancen (Modifikator $mod)';
  }

  @override
  String get online_stufe_erfolg => 'Erfolg';

  @override
  String get online_stufe_teilerfolg => 'Teilerfolg';

  @override
  String get online_stufe_pech => 'Pech';

  @override
  String get online_marke_einsetzen => 'Marke einsetzen';

  @override
  String online_werkzeug_einsetzen(String titel) {
    return 'Werkzeug-Karte einsetzen: $titel (+1)';
  }

  @override
  String get online_wuerfeln_knopf => 'Würfeln';

  @override
  String get online_wurf_titel => 'Wurf';

  @override
  String online_wurf_rechnung(int a, int b, int mod, int summe) {
    return '$a + $b + $mod = $summe';
  }

  @override
  String get online_wurf_garantie =>
      'Pech-Garantie: Pech zählt als Teilerfolg.';

  @override
  String online_wurf_zeile(String stufe, int a, int b, int mod, int summe) {
    return '$stufe: $a + $b + $mod = $summe';
  }

  @override
  String get online_wuerfe_titel => 'Würfelprotokoll';

  @override
  String get online_tischruf_wartet =>
      'Pech. Der Detektiv entscheidet, wie es weitergeht.';

  @override
  String get online_fund_titel => 'Fund';

  @override
  String get online_fund_wartet => 'Der Detektiv liest den Fund.';

  @override
  String get online_notizbuch_titel => 'Notizbuch';

  @override
  String get online_wahl_titel => 'Deine Wahl in dieser Runde';

  @override
  String get online_wahl_geheim =>
      'Niemand sieht, was du wählst. Tippe eine Karte an und gib deine Wahl ab.';

  @override
  String get online_wahl_abgeben => 'Wahl abgeben';

  @override
  String get online_wahl_abgegeben =>
      'Deine Stimme ist abgegeben. Warten auf die anderen …';

  @override
  String get online_wahl_assistenz =>
      'Die Gruppenwahl läuft. Du hast keine Stimme, weil du keine Rolle hast.';

  @override
  String get online_verdaechtige_titel => 'Verdächtige';

  @override
  String get online_anklage_wartet =>
      'Der Detektiv erhebt die Anklage gegen eine dieser Personen.';

  @override
  String get online_aufloesung_titel => 'Die Auflösung';

  @override
  String get online_aufloesung_taeter => 'Täter oder Täterin';

  @override
  String get online_aufloesung_punkte => 'Richtige Entscheidungen';

  @override
  String get online_aufloesung_ende => 'Ende';

  @override
  String get online_aufloesung_code => 'Fall-Code';

  @override
  String get online_musik_an => 'Musik hier abspielen';

  @override
  String get online_musik_aus => 'Musik hier ausschalten';

  @override
  String get online_musik_hinweis =>
      'Die Musik läuft jetzt auch hier. Sitzt ihr am selben Tisch, schaltet sie besser wieder aus.';

  @override
  String get online_verlassen => 'Abend verlassen';

  @override
  String get online_verlassen_titel => 'Abend verlassen?';

  @override
  String get online_verlassen_text =>
      'Du verlierst deinen Platz und deine Rolle in diesem Abend.';

  @override
  String get online_verlassen_ja => 'Verlassen';

  @override
  String get online_verlassen_nein => 'Bleiben';

  @override
  String get abend2_auftrag => 'Ermittlungsauftrag';

  @override
  String abend2_beweisstueck(String nr) {
    return 'Beweisstück Nr. $nr';
  }

  @override
  String get abend2_angeklagt => 'Angeklagt';

  @override
  String get online_bot_stempel => 'Bot';

  @override
  String get detektei_dienstausweis => 'Dienstausweis';

  @override
  String get detektei_dienstgrad => 'Dienstgrad';

  @override
  String get detektei_akte_lage => 'Die Lage';

  @override
  String get detektei_akte_schauplatz => 'Schauplatz';

  @override
  String get detektei_akte_anlass => 'Anlass';

  @override
  String get detektei_akte_zeitpunkt => 'Zeitpunkt';

  @override
  String get ton_an => 'Ton an';

  @override
  String get ton_aus => 'Ton aus';

  @override
  String get gespraech_ansprechen => 'Ansprechen';

  @override
  String get gespraech_marke => 'Vernehmung am Rande';

  @override
  String get gespraech_beenden => 'Gespräch beenden';

  @override
  String get gespraech_ich => 'Ich';

  @override
  String get gespraech_haltung_freundlich => 'Freundlich';

  @override
  String get gespraech_haltung_draengen => 'Drängen';

  @override
  String get gespraech_haltung_bluffen => 'Bluffen';

  @override
  String get gespraech_haltung_vorlegen => 'Vorlegen';

  @override
  String get nachspiel_titel => 'Nachspiel';

  @override
  String get nachspiel_hinweis => 'Was aus den Zeugen wurde';

  @override
  String get erster_fall_marke => 'Dein erster Fall';

  @override
  String get erster_fall_text =>
      'Ein Fest im Schlosskeller, ein Knall, dann ist es dunkel. Du ermittelst allein, Bots spielen die Gäste.';

  @override
  String get erster_fall_los => 'Sofort ermitteln';

  @override
  String get erster_fall_hinweis =>
      'Alles Weitere zeigt dir der Abend unterwegs.';

  @override
  String get abend_fortsetzen => 'Abend fortsetzen';

  @override
  String abend_fortsetzen_hinweis(String akte) {
    return '$akte. Es geht genau dort weiter, wo der Abend stand.';
  }

  @override
  String abend_fortsetzen_runde(String akte, int runde) {
    return '$akte, Runde $runde. Es geht genau dort weiter, wo der Abend stand.';
  }

  @override
  String get abend_fortsetzen_verwerfen => 'Abend verwerfen';

  @override
  String get abend_fortsetzen_fehler =>
      'Der Abend lässt sich gerade nicht öffnen. Versuch es gleich noch einmal.';

  @override
  String get abend_ersetzen_titel => 'Abend ersetzen?';

  @override
  String get abend_ersetzen_text =>
      'Ein unterbrochener Abend wartet noch in der Detektei. Ein neuer Abend ersetzt ihn.';

  @override
  String get abend_ersetzen_ja => 'Neuen Abend beginnen';

  @override
  String get abend_ersetzen_nein => 'Zurück';

  @override
  String get teilen_knopf => 'Teilen';

  @override
  String get teilen_marke => 'Abschlussbericht';

  @override
  String get teilen_aufruf => 'Schafft ihr es auch?';

  @override
  String get teilen_code_aufruf => 'Spielt denselben Fall:';

  @override
  String get teilen_fuss => 'Kostenlos, ohne Werbung, ohne Anmeldung';

  @override
  String teilen_betreff(String akte) {
    return 'Mordakte: $akte';
  }

  @override
  String teilen_text(String akte, String ende, String punkte) {
    return 'Fall geschlossen: „$akte“. $ende, $punkte Punkten. Schafft ihr es auch? Mordakte, kostenlos und ohne Werbung.';
  }

  @override
  String teilen_text_code(
    String akte,
    String ende,
    String punkte,
    String code,
  ) {
    return 'Fall geschlossen: „$akte“. $ende, $punkte Punkten. Spielt denselben Fall mit dem Code $code. Schafft ihr es auch? Mordakte, kostenlos und ohne Werbung.';
  }

  @override
  String get ton_titel => 'Ton';

  @override
  String get ton_musik => 'Musik';

  @override
  String get ton_stimme => 'Erzähler';

  @override
  String get platten_titel => 'Plattenkiste';

  @override
  String get platten_hinweis =>
      'Jede gespielte Akte bringt ihre Musik mit. Tippt eine Platte an, dann läuft sie in der Detektei. Noch ein Tipp dreht sie um.';

  @override
  String get platten_leer => 'Noch verschlossen';

  @override
  String get platten_laeuft => 'liegt auf';

  @override
  String get ton_effekte => 'Geräusche';

  @override
  String get ton_atmosphaere => 'Atmosphäre';

  @override
  String get ton_als_text => 'Geräusche als Text zeigen';

  @override
  String klangtext(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'quelle_gemurmel_paar': 'Zwei reden leise miteinander',
      'quelle_gemurmel_frauen': 'Zwei Frauen reden leise miteinander',
      'quelle_gemurmel_maenner': 'Zwei Männer reden leise miteinander',
      'donner': 'Donner grollt',
      'klopfen': 'Es klopft',
      'telefon': 'Das Telefon klingelt',
      'turmglocke': 'Die Turmuhr schlägt',
      'streichholz': 'Ein Streichholz zischt',
      'wecker': 'Der Wecker klingelt',
      'fern_kauz': 'Ein Käuzchen ruft',
      'fern_hund': 'In der Ferne bellt ein Hund',
      'fern_knarz': 'Holz knarrt',
      'fern_schritte': 'Schritte im Stock darüber',
      'fern_tuer': 'Irgendwo fällt eine Tür ins Schloss',
      'fern_kette': 'Eine Kette rasselt',
      'fern_laden': 'Ein Fensterladen klappert',
      'fern_heizung': 'Die Heizung klopft',
      'fern_auto': 'Draußen fährt ein Wagen vorbei',
      'fern_bahn': 'Die Straßenbahn klingelt',
      'fern_pfiff': 'Die Lokomotive pfeift',
      'fern_weiche': 'Der Zug poltert über eine Weiche',
      'fern_windspiel': 'Ein Windspiel klingt',
      'fern_kamel': 'Ein Kamel beschwert sich',
      'fern_gueterzug': 'Auf dem Bahndamm fährt ein Güterzug vorbei',
      'fern_brandung': 'Eine Welle bricht am Strand',
      'fern_palme': 'Eine Bö fährt in die Palmen',
      'fern_seil': 'Die Seile am Sendemast singen',
      'fern_eis': 'Eis fällt vom Sendemast',
      'regung_stuhl': 'Ein Stuhl knarrt',
      'regung_stoff': 'Ein Ärmel wird glatt gestrichen',
      'regung_finger': 'Finger trommeln auf den Tisch',
      'regung_ring': 'Ein Ring schlägt an die Tischkante',
      'regung_fuss': 'Ein Schuh scharrt unter dem Tisch',
      'regung_uhr': 'Eine Taschenuhr tickt',
      'regung_geschirr': 'Geschirr klappert',
      'regung_seide': 'Seide raschelt',
      'regung_taste': 'Eine Schreibmaschine klackt',
      'regung_schere': 'Eine kleine Schere klappt zu',
      'regung_glas': 'Ein Glas wird verschoben',
      'regung_gans': 'Im Kasten schnattert es',
      'regung_summen': 'Zwei Töne lang wird gesummt',
      'regung_stoppuhr': 'Eine Stoppuhr klickt',
      'fern_turm': 'Vom Kirchturm schlägt es',
      'fern_pfau': 'Irgendwo im Garten schreit der Pfau',
      'fern_gondel': 'Unten auf dem Kanal ruft ein Gondoliere',
      'quelle_geige': 'Irgendwo spielt jemand Geige',
      'quelle_fegen': 'Jemand fegt und pfeift dazu',
      'quelle_kasper': 'Eine Klatsche knallt, Kinder rufen',
      'quelle_walzerschritte': 'Jemand zählt leise bis drei',
      'quelle_kinder': 'Kinder hüpfen über Kreidestriche',
      'quelle_tippen': 'Weiter hinten tippt jemand',
      'quelle_gans': 'Aus einem Kasten schnattert es',
      'quelle_klavier': 'Nebenan spielt jemand Klavier',
      'quelle_klaviertief': 'Nebenan spielt jemand sehr leise Klavier',
      'quelle_schnarchen': 'Jemand schnarcht',
      'quelle_bleche': 'Ein Blech klappert, und jemand zählt leise',
      'quelle_viertakt': 'Vier Takte Klavier, dann eine Pause',
      'quelle_schluesselbein':
          'Jemand erklärt etwas sehr höflich und bekommt keine Antwort',
      'quelle_radiokind': 'Ein Radio redet, und jemand sagt „ja“',
      'quelle_brummer': 'Jemand brummt und zählt dann Werkzeuge auf',
      'quelle_summen': 'Jemand summt beim Rühren',
      'quelle_hauskonzert': 'Drei Hände, ein Akkordeon, und alle singen',
      'quelle_fahrstuhl': 'Der Fahrstuhl fährt. „Ping.“',
      'quelle_foyer': 'Im Foyer reden alle über denselben halben Satz',
      'quelle_huestuhr': 'Eine Standuhr holt aus und hustet',
      'quelle_naehmaschine': 'Eine Nähmaschine rattert los und bleibt stehen',
      'quelle_rohrklopfen':
          'Unten klopft es an ein Rohr: drei Mal, Pause, drei Mal',
      'quelle_hoererpendelt': 'Irgendwo tutet ein Hörer, der noch schwingt',
      'quelle_einzeltoene':
          'Jemand schlägt einzelne Töne an, einer ist verstimmt',
      'quelle_marcyszimmer': 'Ein Radio flüstert in einem leeren Zimmer',
      'quelle_rohrwand': 'In den Rohren atmet das ganze Haus',
      'quelle_vermittlung':
          'Eine Vermittlung summt, und an jeder Leitung wartet jemand',
      'quelle_notstrom': 'Ein Aggregat hustet und brummt weiter',
      'quelle_schlafradio':
          'Ein kleines Radio sendet, wie hundert Leute schlafen',
      'quelle_rositippt': 'Eine Schreibmaschine: fünf Anschläge, Pause, zwei Anschläge, ein Punkt',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get erzaehltiefe_titel => 'Gespräche mit Zeugen';

  @override
  String get erzaehltiefe_aus => 'Keine';

  @override
  String get erzaehltiefe_kurz => 'Kurz';

  @override
  String get erzaehltiefe_voll => 'Ausführlich';

  @override
  String get erzaehltiefe_hinweis =>
      'Zeugen auf der Karte ansprechen. Kostet keine Zeit und zählt nicht in die Wertung.';

  @override
  String get party_befragung_titel => 'Deine Befragungen';

  @override
  String get party_befragung_hinweis =>
      'Tippe eine Frage an, dann hörst du die Antwort. Behauptungen können falsch sein.';

  @override
  String get party_befragung_hinweis_tisch =>
      'Tippe die Frage an, die du am Tisch stellst. Die Antwort kennt nur die befragte Person.';

  @override
  String get party_befragung_hinweis_druck =>
      'Deine Befragungen stehen auch auf deinem Bogen. Stelle am Tisch eine der Fragen.';

  @override
  String get party_befragung_pflicht => 'Pflicht';

  @override
  String get party_befragung_frei_titel => 'Frei wählbar';

  @override
  String get party_befragung_frei_eine => 'Wähle noch eine Befragung frei.';

  @override
  String get party_befragung_frei_zwei => 'Wähle noch zwei Befragungen frei.';

  @override
  String get party_befragung_frei_fertig =>
      'Deine freien Wahlen sind getroffen.';

  @override
  String get party_befragung_vergeben => 'Keine freie Wahl mehr';

  @override
  String get party_befragung_thema => 'Thema';

  @override
  String get party_befragung_fragen => 'Deine Fragen';

  @override
  String get party_befragung_antwort => 'Antwort';

  @override
  String get party_befragung_nichts =>
      'Nichts Neues. Mehr weiß diese Person nicht.';

  @override
  String get party_befragung_erledigt => 'Erledigt';

  @override
  String get party_befragung_beantwortet => 'Beantwortet';

  @override
  String get party_befragung_antwort_zeigen => 'Antwort zeigen';

  @override
  String party_befragung_geraet(String name) {
    return 'Gib das Gerät kurz an $name.';
  }

  @override
  String get party_befragung_aufgeschnappt => 'Am Tisch aufgeschnappt';

  @override
  String get party_befragung_tisch_titel => 'Am Tisch in dieser Runde';

  @override
  String get party_befragung_tisch_hinweis =>
      'Jede Person führt ein Gespräch. Was sie sagt, steht auf ihrem Spickzettel.';

  @override
  String get party_befragung_fertig =>
      'Alle Befragungen geführt. Jetzt ermittelst du auf der Karte.';

  @override
  String get party_befragung_offen =>
      'Erst die Befragungen, dann geht es weiter.';

  @override
  String get party_befragung_notizen => 'Antworten aus deinen Befragungen';

  @override
  String get party_befragung_erzaehler_notizen => 'Vom Erzähler gehört';

  @override
  String get party_befragung_spickzettel => 'Mein Spickzettel';

  @override
  String get party_befragung_spickzettel_hinweis =>
      'Tippe deinen Namen an. Nur du siehst deinen Zettel für diese Runde.';

  @override
  String get party_befragung_tisch_eigen => 'Dein Tischgespräch';

  @override
  String get party_befragung_stichpunkte => 'Stichpunkte';

  @override
  String get party_befragung_anspricht => 'Wer dich anspricht';

  @override
  String get party_befragung_niemand =>
      'In dieser Runde spricht dich niemand an.';

  @override
  String get party_befragung_dich => 'Wenn der Detektiv dich befragt';

  @override
  String get party_befragung_sagen => 'Das sagst du';

  @override
  String party_befragung_behaupte(String text) {
    return 'Behaupte: $text';
  }

  @override
  String get party_befragung_sicher =>
      'Der Detektiv befragt dich in dieser Runde.';

  @override
  String get party_befragung_vielleicht =>
      'Der Detektiv kann dich in dieser Runde frei wählen.';

  @override
  String get party_befragung_entfaellt =>
      'In dieser Runde befragt dich der Detektiv nicht.';

  @override
  String party_befragung_fragt(String frage) {
    return 'Der Detektiv fragt dich: $frage';
  }

  @override
  String get party_befragung_runde_eins =>
      'Das ist dein Zettel für die erste Runde. Die nächsten Zettel siehst du in der Runde selbst.';

  @override
  String get party_befragung_oeffentlich => 'Wen der Detektiv befragt';

  @override
  String get abend_fortsetzen_veraltet =>
      'Dieser Abend stammt aus einer älteren Fassung der Akte. Er lässt sich nicht fortsetzen.';

  @override
  String get abend_rollen_titel => 'Rollen am Tisch';

  @override
  String get abend_erzaehler_feld => 'Name des Erzählers (optional)';

  @override
  String get abend_erzaehler_hinweis =>
      'Der Erzähler liest vor und führt weiter. Er ermittelt nicht.';

  @override
  String get abend_erzaehler_leer =>
      'Ohne Namen liest, wer gerade das Gerät hält.';

  @override
  String get abend_platz_titel => 'Dein Platz';

  @override
  String get abend_platz_detektiv => 'Detektiv';

  @override
  String get abend_platz_erzaehler => 'Erzähler';

  @override
  String get abend_platz_hinweis_detektiv =>
      'Du ermittelst. Ein Gast kann vorlesen.';

  @override
  String get abend_platz_hinweis_erzaehler =>
      'Du liest vor und führst weiter. Ein Gast ermittelt.';

  @override
  String get abend_start_erzaehler => 'Erzähler';

  @override
  String get abend_start_platz => 'Dein Platz';

  @override
  String get abend_start_ohne => 'keiner';

  @override
  String get erzaehlerpult_titel => 'Erzählerpult';

  @override
  String erzaehlerpult_geben(String name) {
    return 'Gib das Gerät an $name.';
  }

  @override
  String erzaehlerpult_nur(String name) {
    return 'Nur $name schaut hin und liest vor.';
  }

  @override
  String erzaehlerpult_texte(int anzahl) {
    return 'Texte in diesem Abschnitt: $anzahl';
  }

  @override
  String erzaehlerpult_zeigen(String name) {
    return 'Ich bin $name, zeig her';
  }

  @override
  String get erzaehlerpult_zudecken => 'Gelesen, zudecken';

  @override
  String get aussage_hoeren => 'Aussage anhören';

  @override
  String get aussage_halt => 'Anhalten';

  @override
  String get vorleser_titel => 'Vorlesen';

  @override
  String vorleser_liest(String name) {
    return '$name liest vor.';
  }

  @override
  String get vorleser_zuhoeren => 'Hört zu. Der Text steht nur dort.';

  @override
  String get vorleser_erzaehler => 'Der Erzähler';

  @override
  String vorleser_frist(String name) {
    return '$name ist getrennt. Gleich liest du.';
  }

  @override
  String vorleser_fuehrt(String name) {
    return '$name führt weiter.';
  }

  @override
  String get abend_tausch_hinweis =>
      'Zwei Porträts antippen tauscht die Namen.';

  @override
  String abend_tausch_portraet(String figur) {
    return 'Porträt $figur: Namen tauschen';
  }

  @override
  String get abend_platz_hinweis_allein => 'Du führst den Abend als Detektiv.';

  @override
  String get online_lobby_platz => 'Platz';

  @override
  String get online_lobby_figur => 'Figur';

  @override
  String get online_lobby_figur_spielen => 'Figur spielen';

  @override
  String get online_lobby_zufall => 'Zufall';

  @override
  String online_lobby_wunsch(String name) {
    return 'Wunsch: $name';
  }

  @override
  String online_lobby_vergeben(String name) {
    return 'hat $name';
  }

  @override
  String get online_lobby_gastgeber => 'Gastgeber';

  @override
  String online_lobby_wahl_titel(String name) {
    return 'Platz und Figur: $name';
  }

  @override
  String get online_lobby_wahl_hinweis => 'Platz und Figur wählen';

  @override
  String get online_lobby_detektiv_fehlt =>
      'Wähle zuerst, wer ermittelt. Tippe dazu auf einen Platz.';

  @override
  String get online_lobby_gaesteliste => 'Figuren aus der Gästeliste';

  @override
  String get online_gast_platz_titel => 'Dein Platz';

  @override
  String get online_gast_figur_titel => 'Deine Figur';

  @override
  String get online_gast_detektiv_text =>
      'Du ermittelst heute und spielst keine Figur.';

  @override
  String get online_gast_erzaehler_text =>
      'Du liest vor und führst durch den Abend.';

  @override
  String get online_gast_zufall_text => 'Deine Figur lost der Start.';

  @override
  String get online_gast_wunsch_titel => 'Dein Wunsch';

  @override
  String get online_gast_wunsch_hinweis => 'Wer zuteilt, sieht deinen Wunsch.';

  @override
  String get online_gast_kein_wunsch => 'Egal';

  @override
  String get online_gast_verteilen_titel => 'Figuren verteilen';

  @override
  String get online_fehler_sitze => 'Es fehlt noch der Detektiv.';

  @override
  String get online_fehler_nur_detektiv => 'Das darf nur der Detektiv.';

  @override
  String get online_fehler_nicht_leitung =>
      'Das darf nur, wer den Abend leitet.';

  @override
  String get online_weiter => 'Weiter';

  @override
  String get online_erzaehler_hinweis => 'Du liest vor und drückst „Weiter“.';

  @override
  String get online_sitz_rollen =>
      'Alle lesen ihre Rolle. Danach geht es weiter.';

  @override
  String get online_wahl_sitz =>
      'Die Gäste wählen geheim. Du wählst nicht mit.';

  @override
  String get erzaehler_paket_titel => 'Dein Erzählerpaket';

  @override
  String get erzaehler_paket_tisch => 'Am Tisch';

  @override
  String get erzaehler_paket_befragungen => 'Befragungen';

  @override
  String get erzaehler_paket_npc => 'Ungespielte Gäste';

  @override
  String erzaehler_paket_mit(String sprecher, String partner) {
    return '$sprecher mit $partner';
  }

  @override
  String get erzaehler_paket_pflicht => 'fest';

  @override
  String erzaehler_paket_frei(int n) {
    return 'Freie Wahlen in dieser Runde: $n';
  }

  @override
  String get erzaehler_paket_fragen => 'Fragen';

  @override
  String get erzaehler_paket_antwort => 'Antwort';

  @override
  String get erzaehler_pult_marke => 'Erzählerpult';

  @override
  String get erzaehler_zuschauer_titel => 'Was der Detektiv tut';

  @override
  String get erzaehler_detektiv_waehlt => 'Der Detektiv wählt gerade.';

  @override
  String get erzaehler_detektiv_fertig =>
      'Die Runde ist ermittelt. Du führst weiter.';

  @override
  String get erzaehler_befragt => 'Der Detektiv befragt den Tisch.';

  @override
  String get erzaehler_anklage_wartet =>
      'Der Detektiv erhebt gleich die Anklage.';

  @override
  String erzaehler_angeklagt(String name) {
    return 'Angeklagt: $name';
  }

  @override
  String get detektiv_gast_optionen =>
      'Wähle eine Spur. Die Karte zeigt das Ziel.';

  @override
  String detektiv_gast_karte_spielen(String titel) {
    return 'Spielen: $titel';
  }

  @override
  String detektiv_gast_karte_gruendlich(String titel) {
    return 'Gründlich mit Karte: $titel';
  }

  @override
  String detektiv_gast_karte_ruf(String titel) {
    return 'Mit Karte: $titel';
  }

  @override
  String get detektiv_gast_unterwegs => 'Du bist unterwegs.';

  @override
  String get detektiv_gast_anklage => 'Wen klagst du an?';

  @override
  String get detektiv_gast_notizen => 'Dein Notizbuch';

  @override
  String get rollen_uebersicht_titel => 'Wer macht was';

  @override
  String get rollen_uebersicht_oeffnen => 'Wer macht was?';

  @override
  String get rollen_uebersicht_hinweis =>
      'Je Abschnitt eine Aufgabe für jeden Platz.';

  @override
  String get uebersicht_weise_solo => 'Allein';

  @override
  String get uebersicht_weise_reihum => 'Ein Gerät';

  @override
  String get uebersicht_weise_online => 'Eigene Geräte';

  @override
  String get uebersicht_sitz_detektiv => 'Detektiv';

  @override
  String get uebersicht_sitz_erzaehler => 'Erzähler';

  @override
  String get uebersicht_sitz_rolle => 'Rolle';

  @override
  String get uebersicht_sitz_assistenz => 'Assistenz';

  @override
  String get uebersicht_sitz_detektiv_kurz => 'Ermittelt und klagt an.';

  @override
  String get uebersicht_sitz_erzaehler_kurz => 'Liest vor und führt weiter.';

  @override
  String get uebersicht_sitz_rolle_kurz => 'Spielt eine Figur mit Geheimnis.';

  @override
  String get uebersicht_sitz_assistenz_kurz =>
      'Verfolgt den Abend und würfelt mit.';

  @override
  String get uebersicht_phase_rollen => 'Rollen';

  @override
  String get uebersicht_phase_intro => 'Auftakt';

  @override
  String get uebersicht_phase_gespraeche => 'Gespräche';

  @override
  String get uebersicht_phase_entscheidungen => 'Ermittlung';

  @override
  String get uebersicht_phase_gruppenwahl => 'Gruppenwahl';

  @override
  String get uebersicht_phase_resuemee => 'Hinweis und Resümee';

  @override
  String get uebersicht_phase_anklage => 'Anklage';

  @override
  String get uebersicht_phase_finale => 'Finale und Auflösung';

  @override
  String get aufgabe_detektiv_rollen => 'Detektivkarte lesen';

  @override
  String get aufgabe_detektiv_intro => 'Zuhören, erste Notizen machen';

  @override
  String get aufgabe_detektiv_gespraeche => 'Drei bis fünf Personen befragen';

  @override
  String get aufgabe_detektiv_entscheidungen => 'Spuren auf der Karte wählen';

  @override
  String get aufgabe_detektiv_gruppenwahl => 'Notizen ordnen, die Gruppe wählt';

  @override
  String get aufgabe_detektiv_resuemee => 'Hinweis prüfen, Verdacht schärfen';

  @override
  String get aufgabe_detektiv_anklage => 'Eine Person anklagen';

  @override
  String get aufgabe_detektiv_finale => 'Auflösung lesen, Belohnung holen';

  @override
  String get aufgabe_detektiv_solo_intro => 'Auftakt lesen';

  @override
  String get aufgabe_detektiv_solo_gespraeche =>
      'Bots befragen, Antworten notieren';

  @override
  String get aufgabe_detektiv_solo_resuemee => 'Hinweis und Resümee lesen';

  @override
  String get aufgabe_erzaehler_rollen => 'Warten, bis alle gelesen haben';

  @override
  String get aufgabe_erzaehler_intro => 'Den Auftakt vorlesen';

  @override
  String get aufgabe_erzaehler_gespraeche =>
      'Rundenstart vorlesen, Gespräche anleiten';

  @override
  String get aufgabe_erzaehler_entscheidungen =>
      'Den Weg des Detektivs begleiten';

  @override
  String get aufgabe_erzaehler_gruppenwahl => 'Zur geheimen Wahl aufrufen';

  @override
  String get aufgabe_erzaehler_resuemee => 'Hinweis und Resümee vorlesen';

  @override
  String get aufgabe_erzaehler_anklage => 'Zur Anklage aufrufen';

  @override
  String get aufgabe_erzaehler_finale => 'Finale und Auflösung vorlesen';

  @override
  String get aufgabe_erzaehler_reihum => 'Pult öffnen, vorlesen, zudecken';

  @override
  String get aufgabe_rolle_rollen => 'Eigene Rolle verdeckt lesen';

  @override
  String get aufgabe_rolle_intro => 'Zuhören, in die Figur finden';

  @override
  String get aufgabe_rolle_gespraeche =>
      'Tischgespräch führen, Befragung beantworten';

  @override
  String get aufgabe_rolle_entscheidungen =>
      'Mitraten, würfeln, wenn du dran bist';

  @override
  String get aufgabe_rolle_gruppenwahl => 'Geheim A oder B wählen';

  @override
  String get aufgabe_rolle_resuemee => 'Zuhören, eigene Spur schützen';

  @override
  String get aufgabe_rolle_anklage => 'Verteidigen oder verdächtigen';

  @override
  String get aufgabe_rolle_finale => 'Auflösung hören, Belohnung holen';

  @override
  String get aufgabe_assistenz_rollen => 'Den Tisch kennenlernen';

  @override
  String get aufgabe_assistenz_intro => 'Zuhören und mitfiebern';

  @override
  String get aufgabe_assistenz_gespraeche => 'Verfolgen, wer mit wem spricht';

  @override
  String get aufgabe_assistenz_entscheidungen => 'Würfeln, wenn du dran bist';

  @override
  String get aufgabe_assistenz_gruppenwahl => 'Den Stand der Wahl verfolgen';

  @override
  String get aufgabe_assistenz_resuemee => 'Zuhören, mitraten';

  @override
  String get aufgabe_assistenz_anklage => 'Mitraten, wer es war';

  @override
  String get aufgabe_assistenz_finale => 'Auflösung lesen, Belohnung holen';

  @override
  String get erzaehlerpult_handy => 'Am eigenen Handy lesen';

  @override
  String get begleiter_titel => 'Erzähler am eigenen Handy';

  @override
  String begleiter_anleitung(String name) {
    return '$name öffnet Mordakte, tippt in der Detektei auf „Beitreten“ und gibt diesen Code ein.';
  }

  @override
  String get begleiter_hinweis =>
      'Danach stehen die Texte nur auf dem Handy. Dieses Gerät zeigt, wer vorliest.';

  @override
  String begleiter_liest(String name) {
    return '$name liest jetzt am eigenen Handy.';
  }

  @override
  String get begleiter_fehler =>
      'Dieses Gerät erreicht den Spielserver nicht. Lest am Pult weiter oder versucht es noch einmal.';

  @override
  String get begleiter_nochmal => 'Noch einmal versuchen';

  @override
  String get begleiter_zurueck => 'Zurück zum Abend';

  @override
  String get begleiter_beenden => 'Wieder am Pult lesen';

  @override
  String begleiter_handy_hinweis(String name) {
    return 'Der Text steht auf dem Handy von $name.';
  }

  @override
  String get online_lobby_gastgeber_platz =>
      'Du brauchst selbst einen Platz. Tippe dazu auf deine Karte.';

  @override
  String get druck_datei_laedt => 'Die Datei wird erstellt …';

  @override
  String druck_datei_teilen(String datei) {
    return 'Teilen: $datei';
  }

  @override
  String druck_datei_laden(String datei) {
    return 'Herunterladen: $datei';
  }

  @override
  String get druck_datei_teilen_kurz => 'Teilen';

  @override
  String get druck_datei_laden_kurz => 'Herunterladen';

  @override
  String druck_datei_gespeichert(String datei) {
    return 'Gespeichert: $datei';
  }

  @override
  String get druck_datei_fehler =>
      'Das hat nicht geklappt. Versuch es bitte noch einmal.';

  @override
  String get druck_je_person => 'Rollenhefte einzeln senden';

  @override
  String get druck_je_person_hinweis =>
      'Jede Person bekommt nur ihr eigenes Heft. Die Hefte gelten nur mit diesem Fall-Code.';

  @override
  String druck_senden_an(String name) {
    return 'Senden an $name';
  }

  @override
  String druck_rollenheft_von(String name) {
    return 'Rollenheft $name';
  }

  @override
  String get druck_erzaehlerheft_hinweis =>
      'Für den Erzähler: alle Texte zum Vorlesen, der Tisch und die Antworten der Befragungen. Der Detektiv liest es nicht.';

  @override
  String get druck_erzaehlerakte_hinweis =>
      'Für die Person, die erzählt: Hintergründe und Netz aller Figuren. Die Akte nennt nie den Täter. Gib sie nur dieser Person.';

  @override
  String druck_kammer_hinweis(String personen, String rollen) {
    return 'Für $personen Personen: $rollen Rollen, Detektiv und Erzähler. Druck alles einseitig aus, ohne es durchzulesen. Was an wen geht und was geschnitten, gefaltet und versiegelt wird, steht vorn im Erzählerheft.';
  }

  @override
  String get druck_kammer_je_person_hinweis =>
      'Jede Rolle bekommt vorab nur ihr eigenes Heft mit ihrer Aktionskarte. Der Detektiv bekommt den Detektivbogen, der Erzähler das Erzählerheft. Das Auflösungsheft bleibt versiegelt.';

  @override
  String druck_zusatzheft_von(String name) {
    return 'Zusatzheft $name';
  }

  @override
  String get detektei_akte_vorher => 'Vor dem Abend';

  @override
  String get detektei_akte_steckbriefe => 'Steckbriefe & Übersicht';

  @override
  String get steckbrief_titel => 'Steckbriefe & Übersicht';

  @override
  String get steckbrief_hinweis =>
      'Für die Wochen vor dem Abend: ohne Geheimnisse und ohne Fall-Code. Ihr dürft alles verschicken.';

  @override
  String get steckbrief_personen => 'Wie viele seid ihr?';

  @override
  String get steckbrief_personen_offen => 'Wissen wir noch nicht';

  @override
  String get steckbrief_personen_fest => 'Steht fest';

  @override
  String steckbrief_personen_wert(String anzahl) {
    return '$anzahl Personen am Tisch, dazu der Detektiv';
  }

  @override
  String get steckbrief_dateien => 'Zum Verschicken';

  @override
  String get steckbrief_gaeste => 'Gästeliste';

  @override
  String get steckbrief_gaeste_hinweis =>
      'Tragt ein, wer welche Figur spielt. Am Abend stehen die Namen schon in der Einrichtung.';

  @override
  String get steckbrief_gast_neu => 'Gast eintragen';

  @override
  String get steckbrief_gast_name => 'Name';

  @override
  String get steckbrief_gast_ohne => 'Noch keine Figur';

  @override
  String steckbrief_gast_nicht_dabei(String anzahl) {
    return 'Bei $anzahl Personen nicht dabei';
  }

  @override
  String get steckbrief_gast_entfernen => 'Gast entfernen';

  @override
  String get steckbrief_senden => 'Steckbrief senden';

  @override
  String steckbrief_von(String figur) {
    return 'Steckbrief $figur';
  }

  @override
  String online_lobby_gaesteliste_weg(int anzahl, String figuren) {
    return 'Bei $anzahl Rollen nicht dabei: $figuren.';
  }

  @override
  String get online_ermittlung_wartet_leitung =>
      'Die Spielleitung wählt gerade …';

  @override
  String get online_abstecher_leitung => 'Die Spielleitung erkundet einen Ort.';

  @override
  String get online_zug_aktion_leitung => 'Die Spielleitung ist unterwegs …';

  @override
  String get online_tischruf_wartet_leitung =>
      'Pech. Die Spielleitung entscheidet, wie es weitergeht.';

  @override
  String get online_fund_wartet_leitung => 'Die Spielleitung liest den Fund.';

  @override
  String get online_anklage_wartet_leitung =>
      'Die Spielleitung erhebt die Anklage gegen eine dieser Personen.';

  @override
  String get online_platz_neu_detektiv => 'Du ermittelst jetzt.';

  @override
  String get online_platz_neu_erzaehler => 'Du liest jetzt vor.';

  @override
  String online_platz_neu_rolle(String figur) {
    return 'Du spielst jetzt $figur.';
  }

  @override
  String get online_platz_neu_assistenz => 'Du schaust jetzt zu.';

  @override
  String online_ohne_weiter(String name) {
    return 'Ohne $name weiter';
  }

  @override
  String online_fuer_wuerfeln(String name) {
    return 'Für $name würfeln';
  }

  @override
  String get online_nicht_warten => 'Nicht länger warten';

  @override
  String online_detektiv_weg(String name) {
    return '$name ermittelt und ist getrennt. Kommt $name nicht zurück, gib den Detektiv-Sitz weiter.';
  }

  @override
  String get online_detektiv_weitergeben => 'Detektiv-Sitz weitergeben';

  @override
  String get online_detektiv_wer => 'Wer ermittelt weiter?';

  @override
  String online_detektiv_wer_hinweis(String name) {
    return 'Wer übernimmt, tauscht den Platz mit $name.';
  }

  @override
  String get online_detektiv_ich => 'Ich ermittle selbst';

  @override
  String online_detektiv_neu(String name) {
    return '$name ermittelt jetzt.';
  }

  @override
  String get party_runde_plus => 'Fünf Minuten dazu';

  @override
  String get party_runde_weiterlaufen => 'Uhr weiterlaufen lassen';

  @override
  String get party_runde_angehalten => 'Angehalten';

  @override
  String party_runde_stellt(String name) {
    return 'Die Uhr stellt $name.';
  }

  @override
  String get party_intro_naechstes => 'Nächstes Bild';

  @override
  String get fallwand => 'Fallwand';

  @override
  String get fallwand_titel => 'Die Fallwand';

  @override
  String get fallwand_tipp =>
      'Tipp auf eine Person, dann stehen nur die Funde über sie im Licht.';

  @override
  String get anklage_vortreten => 'Die Verdächtigen ansehen';

  @override
  String get aufloesung_alle => 'Alle auf einen Blick';

  @override
  String get wand_zurueck => 'Zurück';

  @override
  String get runde_an_den_tisch => 'An den Tisch';

  @override
  String get runde_erzaehler_nochmal => 'Erzähler nochmal';

  @override
  String get pinnwand_hinweis =>
      'Ein Faden führt zu allen, die auf dem Zettel stehen. Er ist kein Urteil.';

  @override
  String get aufloesung_entlastet => 'Entlastet';

  @override
  String get aufloesung_ueberfuehrt => 'Überführt';

  @override
  String get aufloesung_uebersehen => 'Übersehen';

  @override
  String party_intro_bild(String nr, String anzahl) {
    return 'Bild $nr von $anzahl';
  }

  @override
  String get rundgang_vorspiel => 'Vorspiel';

  @override
  String get rundgang_morgen => 'Der Morgen';

  @override
  String rundgang_marke(String teil, String uhrzeit) {
    return '$teil · $uhrzeit';
  }

  @override
  String rundgang_station(String nr, String anzahl) {
    return 'Station $nr von $anzahl';
  }

  @override
  String get rundgang_weiter => 'Nächste Station';

  @override
  String get rundgang_zur_einleitung => 'Weiter zur Einleitung';

  @override
  String get rundgang_zum_schluss => 'Weiter zum Schluss';

  @override
  String get rundgang_ueberspringen => 'Rundgang überspringen';

  @override
  String rundgang_fuehrt(String name) {
    return '$name führt durch den Rundgang.';
  }

  @override
  String get rundgang_laeuft_vorspiel => 'Das Vorspiel läuft.';

  @override
  String get rundgang_laeuft_morgen => 'Der Morgen läuft.';

  @override
  String get rundgang_karte_semantik =>
      'Karte des Rundgangs. Der Detektiv geht zur Station.';

  @override
  String get einstimmung_vorgeschichte => 'Vorgeschichte';

  @override
  String get einstimmung_vorstellung => 'Vorstellung';

  @override
  String einstimmung_zaehler(String teil, String nr, String von) {
    return '$teil · $nr von $von';
  }

  @override
  String get einstimmung_weiter => 'Weiter';

  @override
  String get einstimmung_zum_vorspiel => 'Weiter zum Vorspiel';

  @override
  String get einstimmung_ueberspringen_vorgeschichte =>
      'Vorgeschichte überspringen';

  @override
  String get einstimmung_ueberspringen_vorstellung =>
      'Vorstellung überspringen';

  @override
  String einstimmung_gespielt_von(String name) {
    return 'gespielt von $name';
  }

  @override
  String einstimmung_app_spielt(String name) {
    return 'Die App spielt $name';
  }

  @override
  String get einstimmung_du_bist_dran => 'Du bist dran';

  @override
  String einstimmung_fuehrt(String name) {
    return '$name führt durch die Einstimmung.';
  }

  @override
  String get einstimmung_laeuft => 'Die Einstimmung läuft.';

  @override
  String get abend_einstimmung_titel => 'Einstimmung';

  @override
  String get abend_einstimmung_schalter => 'Vorgeschichte und Vorstellung';

  @override
  String get abend_einstimmung_hinweis =>
      'Vor dem Auftakt: erst die Vorgeschichte, dann wird jede Figur vorgestellt.';

  @override
  String abend_einstimmung_dauer(int minuten) {
    return 'Dauert etwa $minuten Minuten.';
  }

  @override
  String get abend_start_einstimmung => 'Einstimmung';

  @override
  String get abend_einstimmung_an => 'Vorgeschichte und Vorstellung';

  @override
  String get abend_einstimmung_aus => 'Direkt zum Auftakt';

  @override
  String get uebersicht_phase_einstimmung => 'Einstimmung';

  @override
  String get aufgabe_detektiv_einstimmung => 'Zuhören, die Gäste kennenlernen';

  @override
  String get aufgabe_erzaehler_einstimmung =>
      'Vorgeschichte lesen, Figuren vorstellen';

  @override
  String get aufgabe_rolle_einstimmung =>
      'Zuhören, die anderen Figuren kennenlernen';

  @override
  String get aufgabe_assistenz_einstimmung =>
      'Zuhören und die Runde kennenlernen';

  @override
  String get erzaehlerakte_titel => 'Erzählerakte';

  @override
  String get erzaehlerakte_eintrag => 'Hintergründe und Netz aller Figuren';

  @override
  String erzaehlerakte_fuer(String name) {
    return 'Für $name';
  }

  @override
  String get erzaehlerakte_reiter_figuren => 'Figuren';

  @override
  String get erzaehlerakte_reiter_netz => 'Netz';

  @override
  String get erzaehlerakte_netz_tipp =>
      'Tipp auf eine Figur zeigt ihre Bindungen.';

  @override
  String get erzaehlerakte_netz_alle => 'Alle Bindungen';

  @override
  String get erzaehlerakte_pdf => 'Als PDF';

  @override
  String erzaehlerakte_figur_semantik(String name, int anzahl) {
    return '$name, $anzahl Bindungen';
  }

  @override
  String get online_uhr_titel => 'Zeit für diese Runde';

  @override
  String get online_uhr_start => 'Uhr starten';

  @override
  String get online_uhr_pause => 'Uhr anhalten';

  @override
  String get online_uhr_um => 'Die Zeit ist um.';

  @override
  String get online_detektiv_wer_figuren =>
      'Wer eine Figur spielt, behält sie. Übernehmen kannst du selbst oder ein Platz ohne Figur.';

  @override
  String get abend_fassung_titel => 'Länge des Abends';

  @override
  String get abend_fassung_kurz => 'Kurzer Abend';

  @override
  String get abend_fassung_lang => 'Langer Abend';

  @override
  String abend_fassung_mit_dauer(String fassung, int minuten) {
    return '$fassung · ca. $minuten Min.';
  }

  @override
  String get abend_fassung_hinweis_kurz => 'Der gewohnte Abend am Tisch.';

  @override
  String get abend_fassung_hinweis_lang =>
      'Streifzug durch Schloss, Hof und Garten.';

  @override
  String abend_dauer_ca(int minuten) {
    return 'Ganzer Abend: ca. $minuten Min.';
  }

  @override
  String get abend_dauer_lang_hinweis =>
      'Die Uhr läuft über den ganzen Streifzug.';

  @override
  String abend_ca_minuten(int minuten) {
    return 'ca. $minuten Min.';
  }

  @override
  String get abend_start_fassung => 'Abend';

  @override
  String get abend_moment_titel => 'Dein Moment';

  @override
  String get abend_moment_schalter => 'Heimliche Züge in jeder Runde';

  @override
  String get abend_moment_hinweis =>
      'Jede Rolle zieht geheim und formt Würfel, Zeit und Gerüchte. Aus: Gruppenwahl wie bisher.';

  @override
  String get abend_start_moment => 'Dein Moment';

  @override
  String get abend_moment_an => 'an';

  @override
  String get abend_moment_aus => 'aus';

  @override
  String get aufgabe_rolle_moment =>
      'Gespräch führen, geheim deinen Moment ziehen';

  @override
  String get aufgabe_detektiv_tischwerte =>
      'Tischwerte lesen, nach Pech gemeinsam rufen';

  @override
  String get aufgabe_erzaehler_folgen =>
      'Zu Beginn der Ermittlung die Folgen vorlesen';

  @override
  String get moment_titel => 'Dein Moment';

  @override
  String get moment_hinweis =>
      'Reihum zieht jede Person geheim einen Zug. Erst dann geht es weiter.';

  @override
  String moment_zeile(String zustand) {
    return 'Dein Moment: $zustand';
  }

  @override
  String get moment_offen => 'offen';

  @override
  String get moment_fertig => 'fertig';

  @override
  String get moment_alle => 'Alle haben ihren Moment gezogen.';

  @override
  String get moment_solo => 'Die Rollen der App ziehen ihren Moment selbst.';

  @override
  String moment_weitergeben(String name) {
    return 'Gib das Gerät an $name.';
  }

  @override
  String moment_zeig_her(String name) {
    return 'Ich bin $name, zeig her';
  }

  @override
  String get moment_zurueck => 'Zurück';

  @override
  String get moment_erfahren => 'Was du erfahren hast';

  @override
  String get moment_nichts => 'Diesmal hast du nichts erfahren.';

  @override
  String get moment_ziele => 'Deine Ziele';

  @override
  String moment_stern(int nr) {
    return 'Stern $nr';
  }

  @override
  String get moment_stand_offen => 'offen';

  @override
  String get moment_stand_erreicht => 'erreicht';

  @override
  String get moment_stand_verloren => 'verloren';

  @override
  String get moment_zug_waehlen => 'Dein Zug';

  @override
  String get moment_einmal => 'Schon gespielt';

  @override
  String get moment_gesperrt => 'Gerade nicht möglich';

  @override
  String get moment_ich_selbst => 'Ich selbst';

  @override
  String get moment_keine_ahnung => 'Keine Ahnung';

  @override
  String get moment_bestaetigen => 'Das ist mein Zug';

  @override
  String get moment_wie_letzte => 'Wie letzte Runde';

  @override
  String moment_zug_auf(String zug, String name) {
    return '$zug auf $name';
  }

  @override
  String moment_dein_zug(String zug) {
    return 'Gezogen: $zug';
  }

  @override
  String get moment_abgewartet => 'abgewartet';

  @override
  String get moment_erklaerung_1 => 'Jede Runde ziehst du geheim einen Zug';

  @override
  String get moment_erklaerung_2 => 'Er formt Würfel, Zeit und Gerüchte';

  @override
  String get moment_erklaerung_3 => 'Zwei Sterne sind deine geheimen Ziele';

  @override
  String get moment_gezogen_online =>
      'Dein Zug steht. Bis zu den Folgen kannst du ihn ändern.';

  @override
  String get moment_aufruf_knopf => 'Letzter Aufruf';

  @override
  String get moment_aufruf_hinweis =>
      'Noch nicht alle haben ihren Moment gezogen.';

  @override
  String moment_aufruf_laeuft(int sekunden) {
    return 'Letzter Aufruf: noch $sekunden Sekunden';
  }

  @override
  String get moment_aufruf_vorbei =>
      'Wer jetzt nicht gezogen hat, wartet diese Runde ab.';

  @override
  String get moment_warten => 'Alle ziehen gerade ihren Moment.';

  @override
  String get einfluss_folgen_titel => 'Die Folgen eures Moments';

  @override
  String get einfluss_folgen_weiter => 'Zur Ermittlung';

  @override
  String get einfluss_blasen_titel => 'Am Tisch geraunt';

  @override
  String get einfluss_tisch => 'Tisch';

  @override
  String get einfluss_umweg => 'Umweg';

  @override
  String get einfluss_randnotiz => 'Randnotiz';

  @override
  String einfluss_ausgepackt(String name) {
    return 'Ausgepackt: $name';
  }

  @override
  String get einfluss_leisten_titel => 'Stimmung am Tisch';

  @override
  String get einfluss_zusammenhalt => 'Zusammenhalt';

  @override
  String get einfluss_spuk => 'Spuk';

  @override
  String einfluss_leiste_stand(int wert, int max) {
    return '$wert von $max';
  }

  @override
  String get einfluss_ereignisse_titel => 'Was in dieser Runde geschah';

  @override
  String get einfluss_nachgereicht_titel => 'Jetzt sichtbar';

  @override
  String einfluss_nachfrage_offen(int n) {
    return 'Offene Nachfragen: $n';
  }

  @override
  String get einfluss_nachfrage_waehlen => 'Zu welcher Wahl fragst du nach?';

  @override
  String get einfluss_nachfrage_knopf => 'Nachfragen';

  @override
  String get einfluss_protokoll_titel => 'Protokoll der Nacht';

  @override
  String einfluss_runde(int nr) {
    return 'Runde $nr';
  }

  @override
  String get einfluss_bot => 'App';

  @override
  String get einfluss_sterne_titel => 'Sterne der Nacht';

  @override
  String get einfluss_tipps_titel => 'Geheime Tipps';

  @override
  String get einfluss_punkte => 'Punkte';

  @override
  String get einfluss_tischbonus => 'Tischbonus';

  @override
  String get einfluss_endwert => 'Endwert';

  @override
  String get einfluss_tafel_titel => 'Züge dieser Runde';

  @override
  String get einfluss_tafel_hinweis => 'Nur für dich. Nie vorlesen.';

  @override
  String get einfluss_tafel_leer => 'Noch hat niemand gezogen.';

  @override
  String get einfluss_verzoegert => 'Die Fakten kommen im Zwischenresümee.';

  @override
  String get abend_start_laenge => 'Länge';

  @override
  String get streifzug_titel => 'Streifzug';

  @override
  String get streifzug_ansprechen => 'Ansprechen';

  @override
  String streifzug_uhr_rest(String zeit) {
    return 'Noch $zeit';
  }

  @override
  String get streifzug_abkuerzen => 'Abkürzen';

  @override
  String get streifzug_zur_entscheidung => 'Zur Entscheidung';

  @override
  String get streifzug_los => 'Los geht’s';

  @override
  String get streifzug_zur_karte => 'Zurück zur Karte';

  @override
  String get streifzug_weiter_erkunden => 'Weiter erkunden';

  @override
  String get streifzug_rueckweg => 'Zurück in den Keller …';

  @override
  String get streifzug_unterwegs => 'Unterwegs …';

  @override
  String get streifzug_befragungen_fertig =>
      'Alle Befragungen dieser Runde sind geführt.';

  @override
  String get streifzug_moment_fehlt =>
      'Alle Befragungen sind geführt. Jetzt fehlen noch geheime Züge.';

  @override
  String streifzug_moment_offen(String namen) {
    return 'Noch offen: $namen';
  }

  @override
  String get streifzug_zu_momenten => 'Zu den geheimen Zügen';

  @override
  String streifzug_triff(String name, String ort) {
    return 'Triff $name $ort';
  }

  @override
  String get streifzug_antwort_offen => 'Antwort steht noch aus';

  @override
  String get streifzug_frei => 'Freie Wahl';

  @override
  String get streifzug_entscheidung_wartet =>
      'Die nächste Entscheidung wartet im Keller.';

  @override
  String get streifzug_deckel_titel => 'Zeit für den Tisch';

  @override
  String get streifzug_deckel_1 => 'Genug erkundet in dieser Runde.';

  @override
  String get streifzug_deckel_2 => 'Jetzt zählen Gruppe und Tisch.';

  @override
  String get streifzug_deckel_3 => 'Befragungen gehen weiter.';

  @override
  String streifzug_erkunde(String ort) {
    return 'Erkunde: $ort';
  }

  @override
  String get streifzug_tisch => 'Am Tisch';

  @override
  String get streifzug_tisch_unter => 'Gespräche und Spickzettel';

  @override
  String get streifzug_rundenstart => 'Rundenstart';

  @override
  String get streifzug_rundenstart_unter => 'Erzähler und Uhr';

  @override
  String get streifzug_abschnitt_treffen => 'Wen triffst du?';

  @override
  String get streifzug_abschnitt_orte => 'Was siehst du dir an?';

  @override
  String get streifzug_uhr_start => 'Rundenuhr starten';

  @override
  String get streifzug_uhr_titel => 'Rundenuhr';

  @override
  String get streifzug_impuls_titel => 'Am Tisch jetzt';

  @override
  String get streifzug_impuls_leer =>
      'Gerade spricht niemand mit ihr am Tisch.';

  @override
  String get streifzug_laeuft_titel => 'Streifzug läuft';

  @override
  String get streifzug_laeuft_text => 'Der Detektiv streift durchs Schloss.';

  @override
  String streifzug_trifft_dich(String ort) {
    return 'Der Detektiv trifft dich $ort.';
  }

  @override
  String streifzug_trifft(String name, String ort) {
    return 'Trifft $name $ort.';
  }

  @override
  String streifzug_ist(String ort) {
    return 'Gerade: $ort';
  }

  @override
  String get streifzug_im_keller => 'Im Keller';

  @override
  String get streifzug_zuschauer_titel => 'Streifzug des Detektivs';

  @override
  String common_nummer(String nr) {
    return 'Nr. $nr';
  }

  @override
  String common_zitat(String text) {
    return '„$text“';
  }

  @override
  String get rechner_titel => 'Bildschirm';

  @override
  String get rechner_vollbild => 'Vollbild';

  @override
  String get rechner_vollbild_an => 'Vollbild ist an';

  @override
  String get rechner_vollbild_aus => 'Vollbild ist aus';

  @override
  String get rechner_vollbild_verlassen => 'Vollbild verlassen';

  @override
  String get rechner_ruhig => 'Weniger Bewegung';

  @override
  String get rechner_ruhig_an => 'Weniger Bewegung ist an';

  @override
  String get rechner_ruhig_aus => 'Weniger Bewegung ist aus';

  @override
  String get rechner_groesse => 'Größe der Schrift und Karten';

  @override
  String get rechner_beenden => 'Spiel beenden';

  @override
  String get rechner_beenden_titel => 'Feierabend?';

  @override
  String get rechner_beenden_text => 'Dein Fortschritt ist gespeichert.';

  @override
  String get rechner_beenden_nein => 'Weiterspielen';

  @override
  String get rechner_tasten => 'Tasten';

  @override
  String get rechner_taste_waehlen => 'auswählen';

  @override
  String get rechner_taste_druecken => 'drücken';

  @override
  String get rechner_taste_zurueck => 'zurück';

  @override
  String get rechner_taste_pause => 'Pause im Abend';

  @override
  String get rechner_taste_laufen => 'laufen';

  @override
  String get rechner_taste_ansprechen => 'ansprechen, durchsuchen';

  @override
  String get rechner_taste_pfeile => 'Pfeile';

  @override
  String get rechner_taste_eingabe => 'Eingabe';

  @override
  String get rechner_taste_kreuz => 'Kreuz';

  @override
  String get rechner_taste_stick => 'Stick';

  @override
  String get rechner_taste_liste => 'Möglichkeiten auf der Karte';

  @override
  String get rechner_taste_notizbuch => 'Notizbuch auf der Karte';

  @override
  String get rechner_karte_hinweis =>
      'Klick auf ein leuchtendes Ziel oder lauf mit W A S D hin und drück E. Das Mausrad holt die Szene näher.';

  @override
  String get verlauf_titel => 'Der Abend';

  @override
  String get verlauf_rollen => 'Rollen';

  @override
  String get verlauf_auftakt => 'Auftakt';

  @override
  String get verlauf_anklage => 'Anklage';

  @override
  String get verlauf_aufloesung => 'Auflösung';

  @override
  String verlauf_runde(int nr) {
    return 'Runde $nr';
  }

  @override
  String get sprache_titel => 'Sprache';

  @override
  String sprache_fehlt(String akten) {
    return 'Noch auf Deutsch: $akten';
  }

  @override
  String get schreibmaschine_tippen => 'Tippen';

  @override
  String get schreibmaschine_leer => 'Leerzeichen';

  @override
  String get schreibmaschine_loeschen => 'Löschen';

  @override
  String get schreibmaschine_umschalten => 'Umschalten';

  @override
  String get schreibmaschine_fertig => 'Fertig';

  @override
  String wahrheit_titel(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '4': 'Vier Wahrheiten',
      'other': '$n Wahrheiten',
    });
    return '$_temp0';
  }

  @override
  String get wahrheit_titel_eine => 'Wie es weiterging';

  @override
  String wahrheit_hinweis_start(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '4': 'vier Leute',
      'other': '$n Leute',
    });
    return 'In dieser Akte könnten es $_temp0 gewesen sein. Wer es war, wechselt von Abend zu Abend. Für jeden gibt es hier ein eigenes Nachspiel. Es öffnet sich, sobald die Anklage stimmt.';
  }

  @override
  String get wahrheit_hinweis_weiter =>
      'Am nächsten Abend ist es meistens jemand anderes. Sicher ist das nie.';

  @override
  String get wahrheit_hinweis_alle =>
      'Alle Nachspiele sind offen. Mehr weiß niemand über diese Akte.';

  @override
  String get wahrheit_hinweis_eine =>
      'Hier steht, wie es danach weiterging. Das Nachspiel öffnet sich, sobald die Anklage stimmt.';

  @override
  String get wahrheit_hinweis_eine_offen =>
      'Das Nachspiel ist offen. Tippe auf das Bild, um es zu lesen.';

  @override
  String wahrheit_stand(int geloest, int n) {
    return '$geloest von $n gelöst';
  }

  @override
  String get wahrheit_versiegelt => 'Versiegelt';

  @override
  String get wahrheit_entwischt => 'Entwischt';

  @override
  String get wahrheit_lesen => 'Lesen';

  @override
  String get wahrheit_weglegen => 'Schließen';

  @override
  String wahrheit_umschlag_offen(String name) {
    return 'Nachspiel: $name';
  }

  @override
  String get nachspiel_marke => 'Nachspiel';

  @override
  String get nachspiel_zu => 'Bleibt zu, bis die Anklage stimmt';

  @override
  String get tipp_verstanden => 'Verstanden';

  @override
  String get tipp_zuhoeren_titel => 'Erst einmal zuhören';

  @override
  String get tipp_zuhoeren =>
      'Hier erzählt jeder seine Fassung der Nacht. Nicht alles davon stimmt. Klingt etwas faul, sag: Das glaube ich nicht. Am Ende zeigt sich, ob du recht hattest.';

  @override
  String get tipp_fragen_titel => 'Du stellst die Fragen';

  @override
  String get tipp_fragen =>
      'Tippe eine Frage an, dann steht die Antwort darunter. Nicht alles davon stimmt. Später liest du jede Antwort im Notizbuch nach.';

  @override
  String get tipp_gespraech_titel => 'Jetzt redet ihr';

  @override
  String get tipp_gespraech =>
      'Die Gespräche führt ihr selbst, am Tisch oder im Videochat. Wer mit wem spricht, steht weiter unten. Die Uhr ist nur eine Hilfe: Weiter geht es, wenn ihr so weit seid.';

  @override
  String get tipp_karte_titel => 'Mehrere Spuren, eine Wahl';

  @override
  String tipp_karte(String solo) {
    String _temp0 = intl.Intl.selectLogic(solo, {
      'ja': 'Zu jeder Frage leuchten auf der Karte mehrere Spuren. Du kannst nur einer davon folgen, und der Fall bleibt trotzdem lösbar. Nachtminuten sind Spielzeit. Sie laufen nur, wenn du etwas tust.',
      'other': 'Zu jeder Frage leuchten auf der Karte mehrere Spuren. Ihr könnt nur einer davon folgen, und der Fall bleibt trotzdem lösbar. Nachtminuten sind Spielzeit. Sie laufen nur, wenn ihr etwas tut.',
    });
    return '$_temp0';
  }

  @override
  String get tipp_wuerfel_titel => 'Keine Angst vor Pech';

  @override
  String tipp_wuerfel(String solo) {
    String _temp0 = intl.Intl.selectLogic(solo, {
      'ja': 'Der Würfel entscheidet nur, wie viel Zeit ein Fund kostet. Nach Pech versuchst du es noch einmal, spätestens der dritte Anlauf gelingt. Dazu gibt es eine Marke. Sie macht einen späteren Wurf besser.',
      'other': 'Der Würfel entscheidet nur, wie viel Zeit ein Fund kostet. Nach Pech versucht ihr es noch einmal, spätestens der dritte Anlauf gelingt. Dazu gibt es eine Marke. Sie macht einen späteren Wurf besser.',
    });
    return '$_temp0';
  }

  @override
  String get tipp_wahl_titel => 'Helfen oder nicht?';

  @override
  String tipp_wahl(String solo) {
    String _temp0 = intl.Intl.selectLogic(solo, {
      'ja': 'Jede Person am Tisch wählt geheim, ob sie dir hilft. Helfen genug, stimmt der nächste Hinweis. Sonst führt er dich vielleicht in die Irre.',
      'other': 'Jede Person wählt geheim, ob sie bei der Suche hilft. Helfen genug, stimmt der nächste Hinweis. Sonst führt er euch vielleicht in die Irre.',
    });
    return '$_temp0';
  }

  @override
  String get tipp_resuemee_titel => 'Eine Runde ist geschafft';

  @override
  String tipp_resuemee(String solo) {
    String _temp0 = intl.Intl.selectLogic(solo, {
      'ja': 'Hier steht, wer nach deinen Funden noch verdächtig ist. Was jemand nur behauptet hat, zählt dabei nicht.',
      'other': 'Hier steht, wer nach euren Funden noch verdächtig ist. Was jemand nur behauptet hat, zählt dabei nicht.',
    });
    return '$_temp0';
  }

  @override
  String get tipp_anklage_titel => 'Kein Grund zur Eile';

  @override
  String tipp_anklage(String solo) {
    String _temp0 = intl.Intl.selectLogic(solo, {
      'ja': 'Eine dieser vier Personen war es. Schlag im Notizbuch nach, was du gefunden hast. Liegst du daneben, erfährst du am Ende trotzdem die ganze Wahrheit.',
      'other': 'Eine dieser vier Personen war es. Schlagt im Notizbuch nach, was ihr gefunden habt. Liegt ihr daneben, erfahrt ihr am Ende trotzdem die ganze Wahrheit.',
    });
    return '$_temp0';
  }

  @override
  String get tipp_schalter_titel => 'Zum ersten Mal dabei?';

  @override
  String get tipp_schalter => 'Hinweise für Neulinge';

  @override
  String get tipp_schalter_hinweis =>
      'Kleine Zettel erklären, was zum ersten Mal vorkommt.';

  @override
  String get kostprobe_hoeren => 'Kostprobe anhören';

  @override
  String get tipp_gast_rolle_titel => 'Das liest nur du';

  @override
  String get tipp_gast_rolle =>
      'Das ist deine Figur für heute Abend. Auswendig lernen musst du nichts. Was du verbirgst, behältst du für dich. Unter „Meine Rolle“ schlägst du später alles wieder nach.';

  @override
  String get tipp_gast_vorlesen_titel => 'Du liest vor';

  @override
  String get tipp_gast_vorlesen =>
      'Lies den Text laut und in Ruhe vor. Geht es weiter, tippst du unten auf den Knopf. Alle anderen Geräte blättern dann mit.';

  @override
  String get tipp_gast_gespraech_titel => 'Jetzt redet ihr';

  @override
  String get tipp_gast_gespraech =>
      'Sprich die Leute auf deinen Karten an, am Tisch oder im Videochat. Sag in eigenen Worten, was auf der Karte steht. Niemand erwartet ein Theaterstück.';

  @override
  String get tipp_gast_fragen_titel => 'Du stellst die Fragen';

  @override
  String get tipp_gast_fragen =>
      'Tippe eine Frage an und stell sie laut, am Tisch oder im Videochat. Spielt die App eine Person, steht ihre Antwort gleich darunter. Nicht alles davon stimmt.';

  @override
  String get tipp_gast_ermittlung_titel => 'Rede ruhig mit';

  @override
  String get tipp_gast_ermittlung =>
      'Eine Person sucht die Spuren, und du siehst hier jeden Schritt. Sag laut, was du davon hältst. Manchmal würfelst du. Dann erscheint hier ein Knopf.';

  @override
  String get tipp_gast_karte_titel => 'Mehrere Spuren, eine Wahl';

  @override
  String get tipp_gast_karte =>
      'Zu jeder Frage gibt es mehrere Spuren. Du kannst nur einer davon folgen, und der Fall bleibt trotzdem lösbar. Frag ruhig die anderen, was sie meinen. Nachtminuten sind Spielzeit. Sie laufen nur, wenn du etwas tust.';

  @override
  String get tipp_gast_wahl_titel => 'Helfen oder nicht?';

  @override
  String get tipp_gast_wahl =>
      'Nur du siehst, was du wählst. Helfen genug, stimmt der nächste Hinweis. Sonst führt er die anderen vielleicht in die Irre. Entscheide so, wie es zu deiner Figur passt.';

  @override
  String get tipp_gast_anklage_titel => 'Sag, wen du verdächtigst';

  @override
  String get tipp_gast_anklage =>
      'Gleich fällt die Anklage. Sag laut, wer es deiner Meinung nach war. Hast du etwas zu verbergen, lenk ruhig von dir ab. Danach erfahrt ihr die ganze Wahrheit.';

  @override
  String get pult_titel => 'Klangpult';

  @override
  String get pult_oeffnen => 'Klangpult öffnen';

  @override
  String get pult_werbung =>
      'Musik, Geräusche und auf Wunsch eine Erzählerstimme zu eurem Abend auf Papier.';

  @override
  String get pult_hinweis =>
      'Stellt das Gerät laut gedreht auf den Tisch und tippt an, wo ihr gerade seid. Die Musik folgt. Was der Erzähler vorlesen soll, liest auf Wunsch die App.';

  @override
  String get pult_ankommen => 'Ankommen und Aufbau';

  @override
  String get pult_ablauf => 'So läuft der Abend';

  @override
  String get pult_vorgeschichte => 'Vorgeschichte';

  @override
  String get pult_vorstellung => 'Vorstellungsrunde';

  @override
  String get pult_tat => 'Der Tat-Moment';

  @override
  String get pult_tat_hinweis =>
      'Macht das Licht aus, bevor ihr das Hörspiel startet.';

  @override
  String get pult_auftrag => 'Auftrag und Lageplan';

  @override
  String get pult_pause => 'Pause';

  @override
  String get pult_tipp => 'Tipp-Runde';

  @override
  String get pult_anklage => 'Anklage';

  @override
  String get pult_aufloesung => 'Auflösung';

  @override
  String get pult_ausklang => 'Ausklang';

  @override
  String get pult_lesen_beginn => 'Beginn vorlesen';

  @override
  String get pult_lesen_schluss => 'Schluss vorlesen';

  @override
  String get pult_lesen_hoerspiel => 'Hörspiel starten';

  @override
  String get pult_lesen_lageplan => 'Lageplan erklären';

  @override
  String get pult_lesen_marker => 'Marker setzen lassen';

  @override
  String get pult_lesen_streifen => 'Zeugenstreifen erklären';

  @override
  String get pult_geraeusche => 'Geräusche';

  @override
  String get pult_g_donner => 'Donner';

  @override
  String get pult_g_klopfen => 'Klopfen';

  @override
  String get pult_g_tuer => 'Tür knarrt';

  @override
  String get pult_g_schritte => 'Schritte oben';

  @override
  String get pult_g_kette => 'Kette';

  @override
  String get pult_g_kauz => 'Käuzchen';

  @override
  String get pult_g_knall => 'Knall';

  @override
  String get pult_g_scheppern => 'Scheppern';

  @override
  String get pult_g_uhr => 'Turmuhr';

  @override
  String get pult_g_telefon => 'Telefon';

  @override
  String get pult_g_streichholz => 'Streichholz';

  @override
  String get pult_g_fund => 'Beweis!';

  @override
  String pult_runde(String nr) {
    return 'Runde $nr';
  }

  @override
  String get einladung_titel => 'Gäste einladen';

  @override
  String get einladung_text =>
      'Eine Hörnachricht für deine Gäste, eine halbe Minute lang. Wann und wo ihr euch trefft, schreibst du dazu.';

  @override
  String get einladung_hoeren => 'Einladung anhören';

  @override
  String get einladung_senden => 'Einladung verschicken';

  @override
  String get einladung_name => 'Einladung';

  @override
  String einladung_datei(String titel) {
    return 'Einladung $titel';
  }

  @override
  String get tonprobe_hoeren => 'Stimme probieren';

  @override
  String get pult_zeitansage => 'Restzeit ansagen';

  @override
  String get klare_schrift => 'Klare Schrift';

  @override
  String get klare_schrift_an => 'Klare Schrift ist an';

  @override
  String get klare_schrift_aus => 'Klare Schrift ist aus';

  @override
  String ermittler_er(String titel) {
    return '$titel (er)';
  }

  @override
  String ermittler_sie(String titel) {
    return '$titel (sie)';
  }

  @override
  String get druckspiel_hinweis =>
      'So geht’s:\n1. Personen und Ermittler einstellen.\n2. „Alles in einer Datei“ antippen.\n3. Einseitig ausdrucken, ohne mitzulesen.\nDas Spielleitungsheft führt durch den Abend.';

  @override
  String druckspiel_personen(String rollen, String detektiv) {
    return '$rollen Rollen, $detektiv und Spielleitung';
  }

  @override
  String get druckspiel_fall => 'Der Fall';

  @override
  String druckspiel_fall_hinweis(String code) {
    return 'Fall-Code $code. Er bestimmt, wer es war, und bleibt gemerkt. So passt ein nachgedrucktes Heft zu den anderen.';
  }

  @override
  String get druckspiel_fall_neu => 'Neuen Fall ziehen';

  @override
  String get abend_druck_papier_hinweis =>
      'Diesen Abend spielt ihr ganz auf Papier, die App begleitet ihn nicht. Personen und Detektiv stellst du in der Druckmappe ein, dort entstehen die PDFs.';

  @override
  String get druck_spielleitungsheft_hinweis =>
      'Für die Person, die vorliest: alle Texte zum Vorlesen und der Ablauf am Tisch. Die Lösung steht nicht darin.';

  @override
  String get teilen_rechner_titel => 'Euer Abschlussbericht';

  @override
  String teilen_rechner_bild(String ordner) {
    return 'Das Bild liegt im Ordner „$ordner“.';
  }

  @override
  String get teilen_rechner_text =>
      'Der Text dazu ist kopiert. Füge ihn einfach in eure Gruppe ein.';

  @override
  String get teilen_rechner_oeffnen => 'Bild öffnen';

  @override
  String get teilen_bild_speichern => 'Bild speichern';

  @override
  String get kopieren_selbst_titel => 'Zum Kopieren';

  @override
  String get kopieren_selbst =>
      'Das Kopieren hat hier nicht geklappt. Markiere den Text und kopiere ihn selbst.';

  @override
  String get fehler_blatt =>
      'Hier ist etwas schiefgegangen. Geh zurück oder starte das Spiel neu. Ein laufender Abend bleibt gespeichert.';

  @override
  String get protokoll_text =>
      'Klappt etwas nicht? Das Fehlerprotokoll hilft bei der Suche. Es bleibt auf diesem Rechner, bis du es jemandem schickst.';

  @override
  String get protokoll_zeigen => 'Protokoll zeigen';

  @override
  String get kombinieren_titel => 'Wer zieht die Schlüsse?';

  @override
  String get kombinieren_hilfe => 'Das Resümee hilft';

  @override
  String get kombinieren_hilfe_hinweis =>
      'Nach jeder Runde steht im Resümee, wer noch verdächtig ist.';

  @override
  String kombinieren_selbst(String solo) {
    String _temp0 = intl.Intl.selectLogic(solo, {
      'ja': 'Ich kombiniere selbst',
      'other': 'Wir kombinieren selbst',
    });
    return '$_temp0';
  }

  @override
  String kombinieren_selbst_hinweis(String solo) {
    String _temp0 = intl.Intl.selectLogic(solo, {
      'ja': 'Für Leute, die gern knobeln. Das Resümee nennt keine Verdächtigen, und den Ermittlungsbogen füllst du selbst aus.',
      'other': 'Für Leute, die gern knobeln. Das Resümee nennt keine Verdächtigen, und den Ermittlungsbogen füllt ihr selbst aus.',
    });
    return '$_temp0';
  }

  @override
  String resuemee_selbst(String solo) {
    String _temp0 = intl.Intl.selectLogic(solo, {
      'ja': 'Wer noch verdächtig ist, sagt dir diesmal niemand. Lies im Notizbuch nach und füll den Ermittlungsbogen aus.',
      'other': 'Wer noch verdächtig ist, sagt euch diesmal niemand. Lest im Notizbuch nach und füllt den Ermittlungsbogen aus.',
    });
    return '$_temp0';
  }

  @override
  String bogen_hinweis(String solo) {
    String _temp0 = intl.Intl.selectLogic(solo, {
      'ja': 'Die Kreuze kommen aus deinen Funden. Tippe auf einen Namen, um ihn durchzustreichen.',
      'other': 'Die Kreuze kommen aus euren Funden. Tippt auf einen Namen, um ihn durchzustreichen.',
    });
    return '$_temp0';
  }

  @override
  String bogen_hinweis_selbst(String solo) {
    String _temp0 = intl.Intl.selectLogic(solo, {
      'ja': 'Passt ein Fund zu einer Person, kreuzt du hier das Kästchen an. Tippe auf einen Namen, um ihn durchzustreichen.',
      'other': 'Passt ein Fund zu einer Person, kreuzt ihr hier das Kästchen an. Tippt auf einen Namen, um ihn durchzustreichen.',
    });
    return '$_temp0';
  }

  @override
  String bogen_feld(String name, String art) {
    return '$name, $art';
  }

  @override
  String bogen_streichen(String name) {
    return '$name durchstreichen';
  }

  @override
  String bogen_gestrichen(String name) {
    return '$name, durchgestrichen';
  }

  @override
  String get gastgeber_titel => 'Ideen für euren Abend';

  @override
  String get gastgeber_zettel =>
      'Essen, Deko, Kleidung und Musik passend zu dieser Akte, dazu ein Zeitplan zum Abhaken.';

  @override
  String get gastgeber_ansehen => 'Ideen ansehen';

  @override
  String get gastgeber_essen => 'Essen und Trinken';

  @override
  String get gastgeber_deko => 'Deko';

  @override
  String get gastgeber_kleidung => 'Kleidung';

  @override
  String get gastgeber_klang => 'Licht und Klang';

  @override
  String get gastgeber_einfach => 'Wenn es schnell gehen soll';

  @override
  String get gastgeber_plan => 'Zeitplan';

  @override
  String get gastgeber_plan_hinweis =>
      'Tippt an, was erledigt ist. Dieses Gerät merkt es sich.';

  @override
  String get gastgeber_plan_wochen => 'Zwei Wochen vorher';

  @override
  String get gastgeber_plan_tag => 'Am Tag davor';

  @override
  String get gastgeber_plan_stunde => 'Eine Stunde vorher';

  @override
  String get gastgeber_plan_start => 'Wenn alle da sind';

  @override
  String get gastgeber_schritt_einladen =>
      'Gäste einladen und sagen, wann der Abend beginnt.';

  @override
  String get gastgeber_schritt_steckbriefe =>
      'Steckbriefe verschicken, damit alle Zeit für ihr Kostüm haben.';

  @override
  String get gastgeber_schritt_fragen =>
      'Nach Allergien und Essenswünschen fragen.';

  @override
  String get gastgeber_schritt_einkaufen =>
      'Einkaufen und kochen, was über Nacht stehen darf.';

  @override
  String get gastgeber_schritt_geraete =>
      'Handys und Tablets laden. Wer auf Papier spielt, druckt jetzt die Mappe aus.';

  @override
  String get gastgeber_schritt_tisch =>
      'Stühle so stellen, dass sich alle sehen.';

  @override
  String get gastgeber_schritt_licht =>
      'Licht dimmen, aber zum Lesen hell genug lassen.';

  @override
  String get gastgeber_schritt_strom =>
      'Ladekabel, Stifte und Papier auf den Tisch legen.';

  @override
  String get gastgeber_schritt_essen =>
      'Erst essen, dann ermitteln. Mit vollen Händen liest niemand seine Rolle.';

  @override
  String get gastgeber_schritt_pause =>
      'Sagt gleich am Anfang, dass jeder um eine Pause bitten darf.';

  @override
  String get gastgeber_drucken => 'Alles als Blatt zum Ausdrucken';

  @override
  String get gastkarte_titel => 'Einladungskarte';

  @override
  String get gastkarte_hinweis =>
      'Trag ein, wann und wo ihr euch trefft. Die Karte füllt sich gleich mit und verrät nichts über den Fall.';

  @override
  String get gastkarte_wann => 'Wann';

  @override
  String get gastkarte_wann_beispiel => 'Samstag, 19 Uhr';

  @override
  String get gastkarte_wo => 'Wo';

  @override
  String get gastkarte_wo_beispiel => 'Bei mir im Wohnzimmer';

  @override
  String get gastkarte_kleidung => 'Kleidung';

  @override
  String get gastkarte_kleidung_beispiel => 'Komm, wie du magst';

  @override
  String get gastkarte_dazu => 'Noch etwas';

  @override
  String get gastkarte_dazu_beispiel => 'Bring Hunger mit!';

  @override
  String get gastkarte_worum =>
      'Ein Krimi-Abend mit Mordakte: Wir lösen zusammen einen Fall. Jeder spielt eine Rolle, Vorwissen brauchst du nicht.';

  @override
  String get gastkarte_bild => 'Karte als Bild';

  @override
  String get gastkarte_nachricht => 'Als Nachricht teilen';

  @override
  String get gastkarte_kopieren => 'Als Text kopieren';

  @override
  String get gastkarte_kopiert => 'Die Einladung liegt in der Zwischenablage.';

  @override
  String get gastkarte_vorschau => 'Vorschau der Einladungskarte';

  @override
  String get gastkarte_schreiben => 'Einladung schreiben';

  @override
  String gastkarte_betreff(String titel) {
    return 'Einladung: $titel';
  }

  @override
  String get tagesfall_titel => 'Fall des Tages';

  @override
  String get tagesfall_zettel => 'Zwei Minuten, drei Aussagen, eine Lüge.';

  @override
  String get tagesfall_loesen => 'Fall lösen';

  @override
  String get tagesfall_ansehen => 'Noch einmal ansehen';

  @override
  String get tagesfall_anleitung =>
      'Lies genau und tippe auf eine Person. Du hast zwei Versuche.';

  @override
  String get tagesfall_waehlen => 'Wähle eine Person';

  @override
  String get tagesfall_ehrlich => 'Ehrlich';

  @override
  String get tagesfall_ueberfuehrt => 'Überführt';

  @override
  String get tagesfall_sofort => 'Sofort durchschaut!';

  @override
  String get tagesfall_mit_hinweis => 'Mit Hinweis gelöst.';

  @override
  String get tagesfall_entwischt => 'Diesmal entwischt.';

  @override
  String get tagesfall_morgen => 'Um Mitternacht kommt der nächste Fall.';

  @override
  String get tagesfall_rueckblick => 'Die letzten Tage';

  @override
  String get tagesfall_offen => 'noch offen';

  @override
  String get tagesfall_teilen => 'Fall weitergeben';

  @override
  String get tagesfall_kopieren => 'Fall als Text kopieren';

  @override
  String get tagesfall_kopiert =>
      'Der Fall liegt in der Zwischenablage, ohne die Lösung.';

  @override
  String get tagesfall_teilen_sofort =>
      'Ich habe es sofort durchschaut. Und du?';

  @override
  String get tagesfall_teilen_hinweis =>
      'Ich habe einen Hinweis gebraucht. Und du?';

  @override
  String get tagesfall_teilen_entwischt =>
      'Mir ist die Person entwischt. Kommst du drauf?';

  @override
  String get tagesfall_fehler => 'Der Fall lässt sich gerade nicht öffnen.';

  @override
  String tagesfall_zitat(String text) {
    return '„$text“';
  }

  @override
  String tagesfall_irrtum(String name) {
    return '$name sagt die Wahrheit.';
  }

  @override
  String tagesfall_anklagen(String name) {
    return '$name beschuldigen';
  }

  @override
  String tagesfall_serie(int tage) {
    String _temp0 = intl.Intl.pluralLogic(
      tage,
      locale: localeName,
      other: '$tage Tage',
      one: '1 Tag',
    );
    return '$_temp0 in Folge gelöst';
  }

  @override
  String get titel_taste => 'Drück eine Taste';

  @override
  String detektei_akte_stand(int abende, int punkte) {
    String _temp0 = intl.Intl.pluralLogic(
      abende,
      locale: localeName,
      other: 'am besten $punkte von 9',
      one: '$punkte von 9 Punkten',
    );
    return '$_temp0';
  }

  @override
  String get solo_genug_gehoert =>
      'Das Wichtigste ist gesagt. Jetzt entscheidest du auf der Karte.';

  @override
  String get solo_am_rande => 'Am Rande gehört';

  @override
  String solo_am_rande_hinweis(int anzahl) {
    String _temp0 = intl.Intl.pluralLogic(
      anzahl,
      locale: localeName,
      other: '$anzahl Gespräche, in denen niemand etwas zur Nacht sagt.',
      one: 'Ein Gespräch, in dem niemand etwas zur Nacht sagt.',
    );
    return '$_temp0 Hör hinein, wenn du die Leute besser kennenlernen möchtest.';
  }

  @override
  String solo_am_rande_wer(String name, String partner) {
    return '$name mit $partner';
  }

  @override
  String get karte_hinweis_auf => 'Anleitung einblenden';

  @override
  String get karte_hinweis_zu => 'Anleitung ausblenden';

  @override
  String get solo_notiert => 'Fürs Notizbuch';

  @override
  String get solo_zweifeln => 'Das glaube ich nicht';

  @override
  String get solo_glauben => 'Doch, das glaube ich';

  @override
  String get solo_zweifel_stempel => 'Geflunkert?';

  @override
  String get flunkern_titel => 'Wer hat geflunkert?';

  @override
  String flunkern_zahl(int n, int alle) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Du hast $n von $alle Flunkereien durchschaut.',
      zero: 'Du hast keine der $alle Flunkereien angezweifelt.',
    );
    return '$_temp0';
  }

  @override
  String get flunkern_geheimnis =>
      'Wer damit durchkam, behält sein Geheimnis. Beim nächsten Mal sagst du: Das glaube ich nicht.';

  @override
  String get flunkern_durchschaut => 'durchschaut';

  @override
  String get flunkern_davongekommen => 'kam damit durch';

  @override
  String get flunkern_gestimmt => 'Das hat gestimmt';

  @override
  String get start_spielen => 'Spielen';

  @override
  String get start_ansehen => 'Akte ansehen';

  @override
  String start_akte_nummer(String n) {
    return 'Akte $n';
  }

  @override
  String get start_eigener_abend => 'Eigenen Abend planen';

  @override
  String get handgriff_hand => 'Hand';

  @override
  String get handgriff_lupe => 'Lupe';

  @override
  String get handgriff_lampe => 'Lampe';

  @override
  String get handgriff_uv => 'UV-Licht';

  @override
  String get handgriff_pinsel => 'Pinsel';

  @override
  String get handgriff_tipp => 'Tipp';

  @override
  String handgriff_tasten_bewegen(String pfeile) {
    return '$pfeile bewegen';
  }

  @override
  String handgriff_tasten_anfassen(String druck) {
    return '$druck anfassen';
  }

  @override
  String handgriff_tasten_druecken(String druck) {
    return '$druck drücken';
  }

  @override
  String get handgriff_taste_blaettern => 'Bild auf, ab';

  @override
  String get handgriff_tasten_scharf => 'scharf stellen';

  @override
  String get handgriff_tasten_waehlen => 'wählen';

  @override
  String get handgriff_tasten_drehen => 'drehen';

  @override
  String get handgriff_tasten_tippen => 'tippen';

  @override
  String get handgriff_tasten_nehmen => 'nehmen';

  @override
  String get handgriff_tasten_schieben => 'schieben';

  @override
  String get handgriff_tasten_fragen => 'fragen';

  @override
  String get handgriff_tasten_spielen => 'spielen';

  @override
  String get handgriff_tasten_hoeren => 'hören';

  @override
  String get handgriff_tasten_spulen => 'halten zum Spulen';

  @override
  String get handgriff_tasten_hinstellen => 'hinstellen';

  @override
  String get handgriff_tasten_weiter => 'weiter';

  @override
  String get handgriff_tasten_uhrzeit => 'Uhrzeit';

  @override
  String get handgriff_tasten_klopfen => 'klopfen';

  @override
  String handgriff_tasten_ziehen(String druck, String pfeile) {
    return '$druck halten und $pfeile ziehen';
  }

  @override
  String get handgriff_abgeben_titel => 'Soll jemand anders ran?';

  @override
  String get handgriff_abgeben_text =>
      'Niemand muss alles selbst können. Jemand mit ruhiger Hand erledigt das, und die Geschichte geht weiter.';

  @override
  String get handgriff_abgeben_leise =>
      'Niemand muss alles selbst können. Jemand mit leiseren Schuhen geht für dich, und du erfährst jedes Wort.';

  @override
  String get handgriff_abgeben_ja => 'Ja, bitte';

  @override
  String get handgriff_abgeben_nein => 'Ich mache weiter';

  @override
  String get handgriff_zurueck => 'Zurück';

  @override
  String get handgriff_sichern => 'Sichern';

  @override
  String get handgriff_weiter => 'Weiter';

  @override
  String get handgriff_genug => 'Fertig';

  @override
  String get handgriff_alles => 'Alles gesichert';

  @override
  String get handgriff_geschafft => 'Geschafft';

  @override
  String get handgriff_tipp_offen => 'Sieh hier genauer hin.';

  @override
  String get handgriff_tipp_unter => 'Hier liegt etwas darunter.';

  @override
  String get handgriff_tipp_lupe => 'Das ist winzig. Nimm die Lupe.';

  @override
  String get handgriff_tipp_lampe => 'Halte die Lampe schräg daneben.';

  @override
  String get handgriff_tipp_uv =>
      'Mit bloßem Auge siehst du hier nichts. Nimm das UV-Licht.';

  @override
  String get handgriff_tipp_pinsel => 'Wisch hier vorsichtig frei.';

  @override
  String get handgriff_brief_hilfe =>
      'Zieh die Stücke zusammen. Antippen dreht sie.';

  @override
  String get handgriff_brief_lesen =>
      'Welche Stelle verrät etwas? Tippe sie an.';

  @override
  String get handgriff_brief_nichts => 'Daran ist nichts Auffälliges.';

  @override
  String get handgriff_tipp_lege => 'Dieses Stück gehört hierher.';

  @override
  String get handgriff_tipp_lies => 'Lies diese Stelle noch einmal.';

  @override
  String get handgriff_abdruck_hilfe =>
      'Stäube mit dem Pinsel. Tippe einen klaren Abdruck an, um ihn abzuziehen.';

  @override
  String get handgriff_abdruck_verwischt =>
      'Verwischt. Damit lässt sich nichts anfangen.';

  @override
  String get handgriff_abdruck_vergleichen =>
      'Wem gehört er? Beide Lupen zeigen dieselbe Stelle.';

  @override
  String get handgriff_abdruck_falsch =>
      'Die Rillen laufen anders. Das ist ein anderer Finger.';

  @override
  String get handgriff_abdruck_doch => 'Sieh genauer hin. Eine Karte passt.';

  @override
  String get handgriff_abdruck_passt => 'Passt';

  @override
  String get handgriff_abdruck_keiner => 'Keine passt';

  @override
  String get handgriff_abdruck_fremd => 'Nicht in der Kartei';

  @override
  String get handgriff_abdruck_tatort => 'Vom Tatort';

  @override
  String get handgriff_vorige => 'Vorige';

  @override
  String get handgriff_naechste => 'Nächste';

  @override
  String get handgriff_tipp_staub => 'Stäube hier.';

  @override
  String get handgriff_tipp_abziehen => 'Dieser ist klar genug. Tippe ihn an.';

  @override
  String get handgriff_tipp_karte => 'Diese Karte scheidet aus.';

  @override
  String get handgriff_tat_hilfe =>
      'Zieh jede Figur an ihren Platz, Uhrzeit für Uhrzeit.';

  @override
  String get handgriff_tat_aussagen => 'Aussagen';

  @override
  String get handgriff_tat_los => 'Abspielen';

  @override
  String handgriff_tat_woanders(String zeit, String name) {
    return '$zeit: $name war woanders.';
  }

  @override
  String handgriff_tat_fehlt(String zeit, String name) {
    return '$zeit: $name fehlt noch.';
  }

  @override
  String handgriff_tat_nichthier(String zeit, String name) {
    return '$zeit: $name war gar nicht hier.';
  }

  @override
  String get handgriff_tat_stimmt => 'So war es';

  @override
  String handgriff_tipp_figur(String name) {
    return '$name gehört um diese Zeit hierher.';
  }

  @override
  String handgriff_tipp_weg(String name) {
    return '$name war um diese Zeit nicht hier.';
  }

  @override
  String handgriff_stand(int n, int m) {
    return '$n von $m';
  }

  @override
  String get zettel_titel => 'Unter dem Tisch';

  @override
  String get zettel_knopf => 'Zettel und Zwischenrufe';

  @override
  String zettel_fuer_dich(int zahl) {
    String _temp0 = intl.Intl.pluralLogic(
      zahl,
      locale: localeName,
      other: '$zahl Zettel für dich',
      one: 'Ein Zettel für dich',
    );
    return '$_temp0';
  }

  @override
  String get zettel_unterwegs => 'Unter dem Tisch wandert ein Zettel.';

  @override
  String get zettel_alle_offen => 'Alle Zettel liegen offen';

  @override
  String get zettel_alle_titel => 'Die Zettel des Abends';

  @override
  String get zettel_alle_keine => 'Heute Abend blieb alles über dem Tisch.';

  @override
  String get zettel_post => 'Für dich';

  @override
  String get zettel_auffalten => 'Zettel auffalten';

  @override
  String get zettel_schreiben => 'Zettel zustecken';

  @override
  String get zettel_hinweis =>
      'Der Tisch sieht nur, dass ein Zettel unterwegs ist. Zettel dürfen lügen.';

  @override
  String zettel_rest(int zahl) {
    String _temp0 = intl.Intl.pluralLogic(
      zahl,
      locale: localeName,
      other: 'Noch $zahl Zettel in dieser Runde',
      one: 'Noch ein Zettel in dieser Runde',
      zero: 'Kein Zettel mehr in dieser Runde',
    );
    return '$_temp0';
  }

  @override
  String get zettel_an => 'An wen?';

  @override
  String get zettel_was => 'Was steht darauf?';

  @override
  String get zettel_wer => 'Wen meinst du?';

  @override
  String get zettel_wo => 'Welcher Ort?';

  @override
  String get zettel_unterschreiben => 'Mit deinem Namen unterschreiben';

  @override
  String get zettel_zustecken => 'Zustecken';

  @override
  String get zettel_zugesteckt => 'Zugesteckt.';

  @override
  String get zettel_ohne_namen => 'Ohne Unterschrift';

  @override
  String zettel_runde(int runde) {
    return 'Runde $runde';
  }

  @override
  String zettel_von_an(String von, String an) {
    return '$von an $an';
  }

  @override
  String zettel_an_gelesen(String name) {
    return '$name hat deinen Zettel gelesen';
  }

  @override
  String zettel_an_ungelesen(String name) {
    return '$name hat deinen Zettel noch nicht gelesen';
  }

  @override
  String get zettel_satz_weissWas => 'Ich weiß, was du getan hast.';

  @override
  String get zettel_satz_luegst => 'Du lügst.';

  @override
  String get zettel_satz_schweige => 'Ich sage nichts. Noch nicht.';

  @override
  String get zettel_satz_angebot => 'Ich habe einen Vorschlag für dich.';

  @override
  String get zettel_satz_hilfe => 'Hilf mir, dann helfe ich dir.';

  @override
  String get zettel_satz_zusammen => 'Lass uns zusammenhalten.';

  @override
  String get zettel_satz_beobachtet => 'Du wirst beobachtet.';

  @override
  String get zettel_satz_ablenken => 'Lenk die anderen ab.';

  @override
  String get zettel_satz_verzeih => 'Es tut mir leid.';

  @override
  String get zettel_satz_danke => 'Danke. Das vergesse ich dir nicht.';

  @override
  String get zettel_satz_ja => 'Ja.';

  @override
  String get zettel_satz_nein => 'Nein.';

  @override
  String zettel_satz_traueNicht(String figur) {
    return 'Trau $figur nicht.';
  }

  @override
  String zettel_satz_luegt(String figur) {
    return '$figur lügt.';
  }

  @override
  String zettel_satz_gesehen(String figur) {
    return 'Ich habe $figur gesehen.';
  }

  @override
  String zettel_satz_fragNoch(String figur) {
    return 'Frag $figur noch einmal.';
  }

  @override
  String zettel_satz_treffen(String ort) {
    return 'Treffpunkt: $ort.';
  }

  @override
  String zettel_satz_schauNach(String ort) {
    return 'Schau noch einmal nach. Ort: $ort.';
  }

  @override
  String zettel_satz_warDort(String figur, String ort) {
    return '$figur war dort. Ort: $ort.';
  }

  @override
  String get ruf_titel => 'Dazwischenrufen';

  @override
  String get ruf_oh => 'Oho!';

  @override
  String get ruf_verdacht => 'Verdächtig!';

  @override
  String get ruf_unsinn => 'Unsinn!';

  @override
  String get ruf_bravo => 'Bravo!';

  @override
  String get ruf_ruhe => 'Ruhe!';

  @override
  String get online_fehler_zettel_leer =>
      'In dieser Runde hast du keinen Zettel mehr.';

  @override
  String get online_fehler_zu_schnell =>
      'Einen Moment, gleich darfst du wieder rufen.';

  @override
  String get profil_reiter_detektiv => 'Detektiv';

  @override
  String get profil_reiter_musik => 'Musik';

  @override
  String get profil_reiter_einstellungen => 'Einstellungen';

  @override
  String get profil_geschichte_abzeichen => 'Abzeichen der langen Geschichte';

  @override
  String get profil_medaillen => 'Medaillen';

  @override
  String get profil_fach_kleidung => 'Kleidung';

  @override
  String get profil_fach_gesicht => 'Gesicht';

  @override
  String get profil_fach_haare => 'Haare';

  @override
  String get profil_wuerfeln => 'Aussehen auswürfeln';

  @override
  String get profil_schal => 'Schal';

  @override
  String get profil_zuege => 'Züge';

  @override
  String get profil_zuege_markant => 'Markant';

  @override
  String get profil_zuege_weich => 'Weich';

  @override
  String get profil_haut => 'Hautton';

  @override
  String get profil_bart => 'Bart';

  @override
  String get profil_bart_ohne => 'Ohne';

  @override
  String get profil_bart_schnurrbart => 'Schnurrbart';

  @override
  String get profil_bart_vollbart => 'Vollbart';

  @override
  String get profil_brille => 'Brille';

  @override
  String get profil_frisur => 'Frisur';

  @override
  String get profil_haarfarbe => 'Haarfarbe';

  @override
  String get profil_frisur_kurz => 'Kurz';

  @override
  String get profil_frisur_seitenscheitel => 'Scheitel';

  @override
  String get profil_frisur_zurueck => 'Gekämmt';

  @override
  String get profil_frisur_locken => 'Locken';

  @override
  String get profil_frisur_lang => 'Lang';

  @override
  String get profil_frisur_zopf => 'Zopf';

  @override
  String get profil_frisur_glatze => 'Glatze';

  @override
  String profil_ton(int n) {
    return 'Ton $n';
  }

  @override
  String get karten_blatt_vorige => 'Vorige Karte';

  @override
  String get karten_blatt_naechste => 'Nächste Karte';

  @override
  String get handgriff_dietrich_hilfe =>
      'Halte einen Stift gedrückt und schieb ihn langsam hoch.';

  @override
  String get handgriff_dietrich_locker =>
      'Der ist noch locker. Ein anderer Stift klemmt.';

  @override
  String get handgriff_dietrich_klemmt =>
      'Dieser klemmt. Schieb ihn weiter, bis es klickt.';

  @override
  String get handgriff_dietrich_klick => 'Klick. Jetzt loslassen.';

  @override
  String get handgriff_dietrich_zuweit =>
      'Zu weit. Ein Stift ist wieder gefallen.';

  @override
  String get handgriff_tipp_stift =>
      'Dieser Stift klemmt. Schieb ihn bis zur Linie.';

  @override
  String get handgriff_tresor_hilfe =>
      'Dreh langsam und achte auf den lauten Klick.';

  @override
  String get handgriff_tresor_code => 'Stell die Zahlen nacheinander ein.';

  @override
  String get handgriff_tresor_rechts => 'Nach rechts drehen';

  @override
  String get handgriff_tresor_links => 'Nach links drehen';

  @override
  String get handgriff_tresor_nehmen => 'Hier';

  @override
  String get handgriff_tresor_sitzt => 'Die Zahl sitzt. Jetzt andersherum.';

  @override
  String get handgriff_tresor_nichts => 'Hier klickt nichts. Such weiter.';

  @override
  String get handgriff_tresor_falsch =>
      'Der Griff sitzt fest. Noch einmal von vorn.';

  @override
  String get handgriff_tresor_schnell => 'Zu schnell. So hörst du nichts.';

  @override
  String get handgriff_notizen => 'Notizen';

  @override
  String handgriff_tipp_zahl(String von, String bis) {
    return 'Lausch zwischen $von und $bis.';
  }

  @override
  String handgriff_tipp_code(String nr, String zahl) {
    return 'Die $nr. Zahl ist $zahl.';
  }

  @override
  String get schleichen_lauschen_naeher =>
      'Geh näher heran, aber bleib aus den gelben Blickfeldern.';

  @override
  String get schleichen_lauschen_weiter =>
      'Du verstehst jedes Wort. Bleib, wo du bist.';

  @override
  String get schleichen_gleich => 'Gleich dreht sich jemand um!';

  @override
  String get schleichen_gesehen => 'Weg aus dem Blickfeld, schnell!';

  @override
  String get schleichen_folgen_weiter => 'Bleib dran, aber nicht zu dicht.';

  @override
  String schleichen_folgen_naeher(String name) {
    return 'Beeil dich, sonst ist $name weg.';
  }

  @override
  String schleichen_folgen_kalt(String name) {
    return 'Du verlierst $name. Folge den Fußspuren!';
  }

  @override
  String get schleichen_belauscht => 'Du hast alles gehört.';

  @override
  String schleichen_gefolgt(String name) {
    return 'Du weißt jetzt, wohin $name wollte.';
  }

  @override
  String get schleichen_entdeckt => 'Man hat dich bemerkt.';

  @override
  String schleichen_verloren(String name) {
    return '$name ist verschwunden.';
  }

  @override
  String get selbst_knopf => 'Selbst nachsehen';

  @override
  String get selbst_folge =>
      'Ohne Tipp wird es ein Erfolg, mit Tipp ein Teilerfolg.';

  @override
  String get selbst_folge_gruendlich =>
      'Du suchst gründlich: Ein Tipp ist frei.';

  @override
  String get selbst_gefunden => 'Selbst gefunden, ganz ohne Hilfe';

  @override
  String get selbst_mit_hilfe => 'Selbst gefunden, mit etwas Hilfe';

  @override
  String get selbst_protokoll => 'selbst nachgesehen';

  @override
  String get handgriff_band_hilfe =>
      'Im Hintergrund tickt eine Uhr. Wo sie stolpert, fehlt ein Stück Band.';

  @override
  String get handgriff_band_schnitt => 'Schnitt';

  @override
  String get handgriff_band_nichts =>
      'Hier läuft die Uhr gleichmäßig. Such weiter.';

  @override
  String get handgriff_band_gefunden => 'Ja. Hier hat jemand geschnitten.';

  @override
  String get handgriff_band_schnipsel =>
      'Welcher Schnipsel passt? Hör auf die Uhr.';

  @override
  String get handgriff_band_kleben => 'Einkleben';

  @override
  String get handgriff_band_falsch =>
      'Die Uhr stolpert noch immer. Es ist ein anderer.';

  @override
  String get handgriff_band_langsam => 'Langsam';

  @override
  String get handgriff_band_tipp => 'Irgendwo in diesem hellen Stück.';

  @override
  String get handgriff_band_tipp_teil => 'Hör dir diesen noch einmal an.';

  @override
  String get handgriff_band_ganz => 'Und jetzt alles, ohne Lücke.';

  @override
  String get handgriff_klavier_hilfe =>
      'Hör zu und spiel nach. Es wird jedes Mal ein Stück länger.';

  @override
  String get handgriff_klavier_hoeren => 'Anhören';

  @override
  String get handgriff_klavier_nochmal => 'Noch einmal';

  @override
  String get handgriff_klavier_du => 'Jetzt du.';

  @override
  String get handgriff_klavier_falsch => 'Knapp daneben. Hör noch einmal hin.';

  @override
  String get handgriff_klavier_weiter => 'Gut. Und weiter.';

  @override
  String get handgriff_klavier_tipp => 'Diese Taste kommt als Nächste.';

  @override
  String get handgriff_stimme_hilfe =>
      'Dreh, bis alle Lampen grün sind. Beim Tempo müssen beide Wellen aufeinanderliegen.';

  @override
  String get handgriff_stimme_tempo => 'Tempo';

  @override
  String get handgriff_stimme_rauschen => 'Rauschen';

  @override
  String get handgriff_stimme_brummen => 'Brummen';

  @override
  String get handgriff_stimme_klar => 'Jetzt ist die Stimme klar.';

  @override
  String get handgriff_stimme_weiter => 'Vergleichen';

  @override
  String get handgriff_stimme_frage => 'Wer ist das am Telefon?';

  @override
  String get handgriff_stimme_vergleich =>
      'Wähl eine Stimme. Laufen die Linien über die Naht weiter, ist es dieselbe Person.';

  @override
  String get handgriff_stimme_anruf => 'Anruf';

  @override
  String get handgriff_stimme_keine => 'Keine davon';

  @override
  String get handgriff_stimme_wahl => 'Das ist die Stimme';

  @override
  String get handgriff_stimme_falsch =>
      'Nein. An der Naht passt nichts zusammen.';

  @override
  String get handgriff_stimme_tipp_tempo =>
      'Dreh am Tempo bis zu dem goldenen Punkt.';

  @override
  String get handgriff_stimme_tipp_regler =>
      'Dreh diesen Knopf bis zu dem goldenen Punkt.';

  @override
  String get handgriff_stimme_tipp_weg => 'Eine Stimme kannst du streichen.';

  @override
  String get pult_reiter_ablauf => 'Ablauf';

  @override
  String get pult_naechster => 'Nächster Schritt';

  @override
  String get notizbuch_alle => 'Alle';

  @override
  String get notizbuch_aussagen => 'Aussagen';

  @override
  String get notizbuch_funde => 'Funde';

  @override
  String get notizbuch_wuerfe => 'Würfe';

  @override
  String get notizbuch_filter =>
      'Tippe auf ein Gesicht, um nur zu lesen, was diese Person sagt oder was sie betrifft.';

  @override
  String notizbuch_nichts(String name) {
    return 'Zu $name steht hier noch nichts.';
  }

  @override
  String get tagesfall_markieren =>
      'Tippe auf einen Satz, um ihn anzustreichen.';

  @override
  String get handgriff_reihe_hilfe =>
      'Zieh die Zettel in die richtige Reihenfolge.';

  @override
  String get handgriff_faeden_hilfe =>
      'Verbinde mit Fäden, was zusammengehört.';

  @override
  String handgriff_stempel_hilfe(int anzahl) {
    String _temp0 = intl.Intl.pluralLogic(
      anzahl,
      locale: localeName,
      other: 'Stemple die $anzahl Antworten, die passen.',
      two: 'Stemple die zwei Antworten, die passen.',
      one: 'Stemple die eine Antwort, die passt.',
    );
    return '$_temp0';
  }

  @override
  String get handgriff_stempel_voll =>
      'Nimm erst einen Abdruck weg. Tippe ihn dazu an.';

  @override
  String handgriff_stempel_an(String text) {
    return '$text, gestempelt';
  }

  @override
  String handgriff_faden_an(String karte, String andere) {
    return '$karte, verbunden mit: $andere';
  }

  @override
  String get handgriff_wand_pruefen => 'Prüfen';

  @override
  String get handgriff_wand_nicht => 'Da passt noch etwas nicht.';

  @override
  String get handgriff_tipp_reihe => 'Alles mit goldener Nadel stimmt.';

  @override
  String get handgriff_tipp_faden =>
      'Der Faden mit den goldenen Nadeln stimmt.';

  @override
  String get handgriff_tipp_faellt => 'Ein falscher Zettel ist abgefallen.';

  @override
  String get handgriff_raedchen_hilfe =>
      'Dreh die Rädchen und drück dann auf den Bügel.';

  @override
  String handgriff_raedchen(int n) {
    return 'Rädchen $n';
  }

  @override
  String get handgriff_oeffnen => 'Öffnen';

  @override
  String get handgriff_tipp_raedchen =>
      'Das Rädchen mit dem goldenen Rand stimmt.';

  @override
  String get handgriff_scheibe_hilfe =>
      'Dreh die innere Scheibe, bis man den Text lesen kann.';

  @override
  String get handgriff_scheibe => 'Geheimscheibe';

  @override
  String handgriff_tipp_scheibe(String buchstabe) {
    return 'Das erste Wort beginnt mit $buchstabe.';
  }

  @override
  String get handgriff_tipp_scheibe_da => 'So lässt es sich lesen.';

  @override
  String get einsatz_plakat => 'Alle schlafen. Fast alle.';

  @override
  String einsatz_umfang(int anzahl) {
    String _temp0 = intl.Intl.pluralLogic(
      anzahl,
      locale: localeName,
      other: '$anzahl Nächte',
      one: 'Eine Nacht',
    );
    return '$_temp0 zum Schleichen, allein';
  }

  @override
  String get einsatz_titel => 'Nachteinsätze';

  @override
  String get einsatz_einleitung =>
      'Manches findet man nur heraus, wenn alle schlafen. Allein hinein, ungesehen wieder hinaus.';

  @override
  String einsatz_nacht(int nummer) {
    return '$nummer. Nacht';
  }

  @override
  String get einsatz_beginnen => 'Hineinschleichen';

  @override
  String get einsatz_nochmal => 'Noch einmal';

  @override
  String get einsatz_weiter => 'Weiter';

  @override
  String get einsatz_naechste => 'Nächste Nacht';

  @override
  String get einsatz_alle => 'Alle Einsätze';

  @override
  String get einsatz_abbrechen => 'Abbrechen';

  @override
  String get einsatz_abbruch_frage =>
      'Den Einsatz abbrechen? Was du bis hierher getan hast, geht verloren.';

  @override
  String get einsatz_dableiben => 'Weiterschleichen';

  @override
  String get einsatz_ausgang => 'Der Weg hinaus';

  @override
  String get einsatz_hinaus => 'Hinausschleichen';

  @override
  String get einsatz_jetzt_hinaus => 'Alles erledigt. Jetzt ungesehen hinaus.';

  @override
  String get einsatz_ducken => 'Ducken';

  @override
  String get einsatz_aufrecht => 'Aufrecht';

  @override
  String get einsatz_muenze => 'Münze werfen';

  @override
  String einsatz_muenzen(int anzahl) {
    String _temp0 = intl.Intl.pluralLogic(
      anzahl,
      locale: localeName,
      other: '$anzahl Münzen',
      one: 'Eine Münze',
      zero: 'Keine Münzen mehr',
    );
    return '$_temp0';
  }

  @override
  String get einsatz_muenze_hilfe =>
      'Lange auf den Boden drücken, um genau dorthin zu werfen.';

  @override
  String get einsatz_radio => 'Radio anschalten';

  @override
  String get einsatz_fernseher => 'Fernseher anschalten';

  @override
  String get einsatz_klavier => 'Eine Taste drücken';

  @override
  String get einsatz_uhr => 'Den Schlag stellen';

  @override
  String get einsatz_abstellen => 'Abstellen';

  @override
  String get einsatz_aufschliessen => 'Aufschließen';

  @override
  String get einsatz_schloss => 'Schloss öffnen';

  @override
  String get einsatz_ruetteln => 'Rütteln';

  @override
  String get einsatz_verschlossen =>
      'Verschlossen. Dafür braucht es einen Schlüssel.';

  @override
  String get einsatz_licht_an => 'Licht an';

  @override
  String get einsatz_licht_aus => 'Licht aus';

  @override
  String get einsatz_oeffnen => 'Öffnen';

  @override
  String get einsatz_schliessen => 'Schließen';

  @override
  String get einsatz_nachsehen => 'Nachsehen';

  @override
  String get einsatz_nehmen => 'Mitnehmen';

  @override
  String get einsatz_legen => 'Hinlegen';

  @override
  String get einsatz_ansehen => 'Ansehen';

  @override
  String einsatz_im_raum(String raum, String ziel) {
    return '$ziel  ·  $raum';
  }

  @override
  String get einsatz_erwischt => 'Erwischt';

  @override
  String get einsatz_erwischt_text =>
      'Man setzt dich vor die Tür. Was du in den Taschen hast, hat zum Glück niemand gesehen.';

  @override
  String get einsatz_erwischt_muede =>
      'Nach der Aufregung sind die Wachen müde. Sie sehen jetzt nicht mehr so weit und merken langsamer etwas.';

  @override
  String get einsatz_geschafft => 'Geschafft';

  @override
  String get einsatz_stern_ungesehen => 'Niemand hat dich erkannt';

  @override
  String einsatz_stern_zeit(String zeit) {
    return 'Unter $zeit';
  }

  @override
  String get einsatz_stern_funde => 'Alle Kleinigkeiten gefunden';

  @override
  String einsatz_deine_zeit(String zeit) {
    return 'Deine Zeit: $zeit';
  }

  @override
  String einsatz_bestzeit(String zeit) {
    return 'Bestzeit $zeit';
  }

  @override
  String get einsatz_neue_bestzeit => 'Neue Bestzeit';

  @override
  String einsatz_kleinigkeit(int alle, int nummer) {
    return 'Kleinigkeit $nummer von $alle';
  }

  @override
  String einsatz_kleinigkeiten(int alle, int nummer) {
    return 'Kleinigkeiten $nummer von $alle';
  }

  @override
  String get einsatz_gewarnt =>
      'In der letzten Nacht hat dich jemand gesehen. Das Haus passt heute besser auf.';

  @override
  String einsatz_verschlossen_bis(int nummer) {
    return 'Erst die $nummer. Nacht';
  }

  @override
  String einsatz_sterne(int alle, int anzahl) {
    return '$anzahl von $alle Sternen';
  }

  @override
  String get einsatz_hilfe_titel => 'So bleibst du unsichtbar';

  @override
  String get einsatz_hilfe_ducken =>
      'Geduckt hört dich niemand. Aufrecht bist du schnell, aber auf Holz und Kies laut.';

  @override
  String get einsatz_hilfe_licht =>
      'Im Dunkeln sehen Wachen nur halb so weit. Lampen lassen sich löschen.';

  @override
  String get einsatz_hilfe_laerm =>
      'Radio, Uhr oder eine geworfene Münze locken eine Wache fort.';

  @override
  String get einsatz_hilfe_flucht =>
      'Erkannt? Lauf um die Ecke und versteck dich. Erst wer eingeholt wird, ist erwischt.';

  @override
  String get einsatz_laedt => 'Das Haus wird dunkel …';

  @override
  String get einsatz_fehler => 'Dieser Einsatz lässt sich gerade nicht öffnen.';

  @override
  String get einsatz_status_ruhig => 'Niemand ahnt etwas';

  @override
  String get einsatz_status_sucht => 'Jemand sieht nach';

  @override
  String get einsatz_status_jagt => 'Man ist dir auf den Fersen';

  @override
  String get einsatz_status_versteckt => 'Im Versteck';

  @override
  String get ermittlung_weiter => 'Weiter';

  @override
  String get ermittlung_schliessen => 'Schließen';

  @override
  String get ermittlung_neu_notiert => 'Neu im Notizbuch';

  @override
  String get ermittlung_weitergehen => 'Weitergehen';

  @override
  String get ermittlung_zeigen => 'Etwas zeigen';

  @override
  String get ermittlung_sprechen => 'Ansprechen';

  @override
  String get ermittlung_ding_oeffnen => 'Öffnen';

  @override
  String get ermittlung_ding_schliessen => 'Schließen';

  @override
  String get ermittlung_ding_nachsehen => 'Nachsehen';

  @override
  String get ermittlung_ding_aufraeumen => 'Aufräumen';

  @override
  String get ermittlung_ding_licht_aus => 'Licht aus';

  @override
  String get ermittlung_ding_licht_an => 'Licht an';

  @override
  String get ermittlung_ding_probieren => 'Rütteln';

  @override
  String get ermittlung_verhoer => 'Zur Rede stellen';

  @override
  String ermittlung_runde(int runde, int gesamt) {
    return 'Runde $runde von $gesamt';
  }

  @override
  String ermittlung_geduld(int rest, int gesamt) {
    return 'Geduld: $rest von $gesamt';
  }

  @override
  String get ermittlung_verhoer_anleitung =>
      'Ein Satz stimmt nicht. Tippe die Sätze an, hör zu und sieh ins Gesicht.';

  @override
  String get ermittlung_hilfe => 'Hilfe';

  @override
  String get ermittlung_mehr_hilfe => 'Noch eine Hilfe';

  @override
  String get ermittlung_stockt => 'Steckst du fest? Hier liegt eine Hilfe.';

  @override
  String get ermittlung_nachhaken => 'Nachhaken';

  @override
  String get ermittlung_widersprechen => 'Widersprechen';

  @override
  String get ermittlung_passt_nicht =>
      'Daraus ergibt sich nichts. Etwas anderes gehört zusammen.';

  @override
  String get ermittlung_notizbuch => 'Notizbuch';

  @override
  String get ermittlung_verbinden_anleitung =>
      'Welche Notizen ergeben zusammen etwas Neues?';

  @override
  String get ermittlung_womit => 'Was legst du vor?';

  @override
  String get ermittlung_hand_zeigen => 'Vorlegen';

  @override
  String get ermittlung_hand_los => 'Loslassen';

  @override
  String get ermittlung_hand_gezeigt => 'Schon gezeigt';

  @override
  String get ermittlung_alles => 'Alles';

  @override
  String get ermittlung_dinge => 'Funde';

  @override
  String get ermittlung_aussagen => 'Aussagen';

  @override
  String get ermittlung_schriften => 'Schriftstücke';

  @override
  String get ermittlung_gedanken => 'Gedanken';

  @override
  String get ermittlung_notizbuch_leer =>
      'Noch leer. Sieh dich um und sprich mit den Leuten.';

  @override
  String get ermittlung_verbinden => 'Verbinden';

  @override
  String get ermittlung_abbrechen => 'Abbrechen';

  @override
  String get ermittlung_passt_zusammen => 'Das gehört zusammen';

  @override
  String get ermittlung_anstreichen => 'Diese Stelle';

  @override
  String get ermittlung_nicht_die_stelle =>
      'Das ist nicht die Stelle. Lies noch einmal genau.';

  @override
  String get ermittlung_ziele => 'Was gerade zu tun ist';

  @override
  String ermittlung_offene_schluesse(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'In deinem Notizbuch gibt es $n Verbindungen, die du noch nicht gezogen hast.',
      one: 'In deinem Notizbuch passen zwei Dinge zusammen, die du noch nicht verbunden hast.',
    );
    return '$_temp0';
  }

  @override
  String get ermittlung_schritt => 'Zeig mir den nächsten Schritt';

  @override
  String get ermittlung_weiter_verbinden =>
      'Im Notizbuch gehört etwas zusammen';

  @override
  String ermittlung_weiter_pruefen(String was) {
    return 'Genau lesen: $was';
  }

  @override
  String ermittlung_weiter_fragen(String wer) {
    return 'Noch zu fragen: $wer';
  }

  @override
  String ermittlung_weiter_verhoeren(String wer) {
    return 'Zur Rede stellen: $wer';
  }

  @override
  String ermittlung_weiter_zeigen(String wer, String was) {
    return '$wer noch etwas zeigen: $was';
  }

  @override
  String ermittlung_weiter_ansehen(String was) {
    return 'Noch anzusehen: $was';
  }

  @override
  String ermittlung_weiter_ausprobieren(String was) {
    return 'Noch auszuprobieren: $was';
  }

  @override
  String get ermittlung_weiter_umsehen => 'Sieh dich noch einmal um';

  @override
  String ermittlung_am_rand(int da, int alle) {
    return 'Am Rand gefunden: $da von $alle';
  }

  @override
  String get ermittlung_plan => 'Grundriss';

  @override
  String get ermittlung_plan_hier => 'Du bist hier';

  @override
  String get ermittlung_plan_geh => 'Hingehen';

  @override
  String get ermittlung_rueck => 'Was bisher geschah';

  @override
  String get ermittlung_rueck_jetzt => 'Und jetzt';

  @override
  String get ermittlung_rueck_weiter => 'Weiter ermitteln';

  @override
  String get ermittlung_rueck_ueberspringen => 'Überspringen';

  @override
  String get ermittlung_verhoer_hand =>
      'Ein Satz stimmt nicht. Hör zu, sieh ins Gesicht und zieh den Beweis auf den falschen Satz.';

  @override
  String get abzeichen_seite => 'Abzeichen';

  @override
  String get abzeichen_neu => 'Neues Abzeichen';

  @override
  String get abzeichen_verliehen => 'Verliehen.';

  @override
  String get abzeichen_offen => 'Noch offen.';

  @override
  String get abzeichen_schrank => 'Der Schrank ist offen';

  @override
  String get abzeichen_schrank_text => 'Löse das erste Kapitel.';

  @override
  String get abzeichen_akte => 'Akte geschlossen';

  @override
  String get abzeichen_akte_text => 'Löse alle Kapitel einer Akte.';

  @override
  String get abzeichen_haelfte => 'Die erste Hälfte';

  @override
  String get abzeichen_haelfte_text => 'Löse die Hälfte aller Kapitel.';

  @override
  String get abzeichen_ganz => 'Die andere Hälfte';

  @override
  String get abzeichen_ganz_text => 'Löse alle Kapitel.';

  @override
  String get abzeichen_sterne => 'Sauberer Bericht';

  @override
  String get abzeichen_sterne_text =>
      'Schließe ein Kapitel mit drei Sternen ab.';

  @override
  String get abzeichen_himmel => 'Sternenhimmel';

  @override
  String get abzeichen_himmel_text => 'Sammle hundert Sterne.';

  @override
  String get abzeichen_verhoer => 'Keine Karte zu viel';

  @override
  String get abzeichen_verhoer_text =>
      'Führe ein Verhör ohne einen falschen Beweis.';

  @override
  String get abzeichen_rand => 'Auch am Rand gesucht';

  @override
  String get abzeichen_rand_text =>
      'Finde in einem Kapitel alles, was am Rand liegt.';

  @override
  String get abzeichen_hilfe => 'Umschläge zu';

  @override
  String get abzeichen_hilfe_text => 'Löse ein Kapitel ganz ohne Hilfen.';

  @override
  String get abzeichen_schleichen => 'Auf Socken';

  @override
  String get abzeichen_schleichen_text =>
      'Schleich dich in einem Kapitel beim ersten Versuch durch.';

  @override
  String get abzeichen_zusammen => 'Vier Augen';

  @override
  String get abzeichen_zusammen_text =>
      'Löse ein Kapitel gemeinsam mit anderen.';

  @override
  String get abzeichen_post => 'Walters rechte Hand';

  @override
  String get abzeichen_post_text => 'Stelle zehn halbe Blätter zu.';

  @override
  String get abzeichen_radio => 'Nachteule';

  @override
  String get abzeichen_radio_text => 'Höre alle Folgen des Nachtradios.';

  @override
  String get siegel_wahl => 'Unter goldenem Siegel lösen';

  @override
  String get siegel_an => 'Unter goldenem Siegel';

  @override
  String siegel_regel(int n) {
    return 'Keine Hilfe, beim $n. Fehler bricht es. Hält es, klebt es für immer auf dem Foto.';
  }

  @override
  String get siegel_hilfe => 'Hilfe (bricht das Siegel)';

  @override
  String siegel_haelt(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Fehler',
      one: 'einen Fehler',
    );
    return 'Das Siegel hält noch $_temp0 aus.';
  }

  @override
  String get siegel_letzter => 'Noch ein Fehler, dann bricht das Siegel.';

  @override
  String get siegel_gebrochen =>
      'Das Siegel ist gebrochen. Der Fall geht trotzdem weiter.';

  @override
  String get siegel_geschafft => 'Das goldene Siegel hat gehalten';

  @override
  String get abzeichen_siegel => 'Ohne Netz';

  @override
  String get abzeichen_siegel_text => 'Löse ein Kapitel unter goldenem Siegel.';

  @override
  String get abzeichen_siegelkranz => 'Siegelbewahrer';

  @override
  String get abzeichen_siegelkranz_text =>
      'Löse zwanzig Kapitel unter goldenem Siegel.';

  @override
  String get asservate_titel => 'Asservatenkammer';

  @override
  String asservate_zahl(int n, int alle) {
    return '$n von $alle Stücken gefunden';
  }

  @override
  String get asservate_leer =>
      'Noch steht hier nichts. Was du aus einem Kapitel mitbringst, landet in diesem Regal.';

  @override
  String get asservate_unbekannt => 'Noch leer';

  @override
  String asservate_kapitel(int nr, String titel) {
    return 'Kapitel $nr: $titel';
  }

  @override
  String get asservate_fehlt => 'Hier fehlt noch etwas';

  @override
  String asservate_ort(String wo) {
    return 'Gefunden: $wo';
  }

  @override
  String asservate_person(String wer) {
    return 'Von $wer';
  }

  @override
  String get ablage_titel => 'Die Ablage';

  @override
  String get ablage_text => 'Alles durcheinander. Wohin gehört das?';

  @override
  String get ablage_akten => 'Nach Akten sortieren';

  @override
  String get ablage_kapitel => 'Nach Kapiteln sortieren';

  @override
  String ablage_gehoert(String kasten) {
    return 'Das gehört zu: $kasten';
  }

  @override
  String ablage_serie(int n) {
    return '$n in Folge';
  }

  @override
  String get ablage_leer => 'Dafür brauchst du mehr Fundstücke.';

  @override
  String ablage_ergebnis(int n, int alle) {
    return '$n von $alle richtig';
  }

  @override
  String get ablage_gut => 'Jedes Stück liegt, wo es hingehört.';

  @override
  String get ablage_mittel => 'Fast. Der Rest findet sich wieder.';

  @override
  String get ablage_schlecht =>
      'Es ist lange her. Schau ruhig noch einmal in die Kästen.';

  @override
  String ablage_beste(int n) {
    return 'Längste Serie: $n.';
  }

  @override
  String get ablage_daneben => 'Im falschen Kasten gelandet';

  @override
  String get ablage_nochmal => 'Neu mischen';

  @override
  String get ablage_regal => 'Zurück ans Regal';

  @override
  String get abzeichen_kammer => 'Volle Regale';

  @override
  String get abzeichen_kammer_text =>
      'Bringe dreihundert Stücke in die Asservatenkammer.';

  @override
  String get abzeichen_ablage => 'Ordnung im Kopf';

  @override
  String get abzeichen_ablage_text =>
      'Sortiere zwölf Fundstücke ohne Fehler ein.';

  @override
  String get postkarte_teilen => 'Als Bild teilen';

  @override
  String postkarte_geloest(int nr) {
    return 'Kapitel $nr gelöst';
  }

  @override
  String get wege_titel => 'Weggabelungen';

  @override
  String get wege_leer =>
      'Sobald du ein Kapitel gelöst hast, siehst du hier, wie du dich entschieden hast.';

  @override
  String wege_zahl(int da, int alle) {
    return '$da von $alle Wegen gegangen';
  }

  @override
  String get wege_deiner => 'Dein Weg';

  @override
  String get wege_frueher => 'Auch schon gegangen';

  @override
  String get wege_nie => 'Nicht gegangen';

  @override
  String get wege_abbiegen => 'Diesen Weg gehen';

  @override
  String get wege_nachlesen => 'Nachlesen, was dann geschah';

  @override
  String get wege_wirkt => 'Das wirkt noch nach.';

  @override
  String wege_kam_wieder(String kapitel) {
    return 'Wieder aufgetaucht in Kapitel $kapitel.';
  }

  @override
  String get wege_dunkel =>
      'Hier liegt noch eine Weggabelung. Auf deinem Weg bist du nicht an ihr vorbeigekommen.';

  @override
  String get wege_du => 'Du';

  @override
  String get wege_frage => 'Hier noch einmal abbiegen?';

  @override
  String get wege_frage_text =>
      'Das Kapitel geht ab dieser Entscheidung weiter. Sterne, Siegel und Fundstücke behältst du. Für die weitere Geschichte zählt, wie du dich jetzt entscheidest.';

  @override
  String get wege_frage_angefangen =>
      'Du hast dieses Kapitel gerade noch einmal angefangen. Dieser Durchgang geht dabei verloren.';

  @override
  String get wege_ja => 'Abbiegen';

  @override
  String get wege_knopf => 'Deine Wege';

  @override
  String get abzeichen_kreuzung => 'Beide Wege';

  @override
  String get abzeichen_kreuzung_text =>
      'Geh an zehn Weggabelungen mehr als einen Weg.';

  @override
  String get phantom_titel => 'Phantombild';

  @override
  String phantom_frage(String name) {
    return 'Wie sah $name aus?';
  }

  @override
  String get phantom_text => 'Schieb die Streifen, bis das Gesicht stimmt.';

  @override
  String get phantom_pruefen => 'So war das Gesicht';

  @override
  String get phantom_blick => 'Spicken kostet einen Streifen';

  @override
  String get phantom_geblickt => 'Schon gespickt';

  @override
  String phantom_treffer(int n) {
    return '$n von 4 Streifen richtig';
  }

  @override
  String get phantom_weiter => 'Nächstes Gesicht';

  @override
  String get phantom_auswerten => 'Zur Auswertung';

  @override
  String phantom_ergebnis(int n, int von) {
    return '$n von $von Streifen';
  }

  @override
  String get phantom_gut =>
      'Kein Streifen lag daneben. Dieses Auge entgeht man nicht.';

  @override
  String get phantom_mittel =>
      'Die meisten hättest du auf der Straße wiedererkannt.';

  @override
  String get phantom_schlecht =>
      'Mit diesen Bildern sucht die halbe Stadt nach Leuten, die es nicht gibt.';

  @override
  String phantom_beste(int n) {
    return 'Deine beste Runde: $n.';
  }

  @override
  String get phantom_dein => 'Dein Bild';

  @override
  String get phantom_echt => 'Das Gesicht';

  @override
  String get phantom_nochmal => 'Noch fünf Gesichter';

  @override
  String get phantom_kartei => 'Zurück zur Kartei';

  @override
  String get phantom_wenig => 'Dafür musst du erst mehr Leute kennenlernen.';

  @override
  String phantom_streifen(int i, int n, int von) {
    return 'Streifen $i von 4, Bild $n von $von';
  }

  @override
  String get phantom_vor => 'Nächstes Bild';

  @override
  String get phantom_rueck => 'Voriges Bild';

  @override
  String get abzeichen_phantom => 'Gutes Auge';

  @override
  String get abzeichen_phantom_text =>
      'Setze in einer Runde alle fünf Gesichter richtig zusammen.';

  @override
  String get bewertung_weg => 'Mordakte im Play Store bewerten';

  @override
  String get gericht_titel => 'Vor Gericht';

  @override
  String gericht_punkt(int n, int von) {
    return '$n. Satz von $von';
  }

  @override
  String get gericht_schnitt => 'Hier wurde abgeschnitten.';

  @override
  String get gericht_riss => 'Hier wurde abgerissen.';

  @override
  String get gericht_biss => 'Hier wurde abgebissen.';

  @override
  String get gericht_aufgabe =>
      'Welcher Beweis bringt die andere Hälfte zurück?';

  @override
  String get gericht_vorlegen => 'Vorlegen';

  @override
  String get gericht_weitergeht => 'Das Gericht geht zum nächsten Punkt über.';

  @override
  String get gericht_traut_ding => 'Glaubt, was man anfassen kann.';

  @override
  String get gericht_traut_aussage => 'Glaubt, was Menschen sagen.';

  @override
  String get gericht_traut_schrift => 'Glaubt, was geschrieben steht.';

  @override
  String get gericht_traut_gedanke => 'Glaubt, was zusammenpasst.';

  @override
  String gericht_gewonnen(String name) {
    return '$name sieht dich an.';
  }

  @override
  String gericht_verloren(String name) {
    return '$name sieht wieder weg.';
  }

  @override
  String gericht_zeugen(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Du darfst noch $n Zeugen aufrufen.',
      one: 'Einen Zeugen darfst du noch aufrufen.',
    );
    return '$_temp0';
  }

  @override
  String get gericht_frage => 'Du hast eine Frage.';

  @override
  String gericht_saetze(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Noch $n Sätze.',
      one: 'Noch ein Satz.',
    );
    return '$_temp0';
  }

  @override
  String gericht_stuehle(int n) {
    return '$n von 12 Stühlen';
  }

  @override
  String gericht_beste(int n) {
    return 'Bisher am weitesten: $n von 12.';
  }

  @override
  String gericht_stuhl(String name, String stand) {
    String _temp0 = intl.Intl.selectLogic(stand, {
      'ja': 'überzeugt',
      'other': 'noch nicht überzeugt',
    });
    return '$name, $_temp0';
  }

  @override
  String get gericht_nochmal => 'Noch einmal verhandeln';

  @override
  String get gericht_zurueck => 'Zurück zur Geschichte';

  @override
  String get gericht_vorladung => 'Vorladung';

  @override
  String get gericht_vorladung_text =>
      'Der Fall ist gelöst. Jetzt müssen zwölf Leute den ganzen Satz hören.';

  @override
  String get gericht_betreten => 'Den Saal betreten';

  @override
  String get gericht_weiter => 'Weiter verhandeln';

  @override
  String get gericht_zu => 'Hier ist noch nichts zu verhandeln.';

  @override
  String get abzeichen_gericht => 'Zwölf Stühle';

  @override
  String get abzeichen_gericht_text => 'Überzeuge vor Gericht alle zwölf.';

  @override
  String get gericht_verteilt =>
      'Heute sitzt ihr zusammen auf der Bank, und jeder hat andere Beweise in der Hand. Redet miteinander. Vielleicht hält jemand anderes genau die Hälfte, die dir fehlt.';

  @override
  String get gericht_verraet =>
      'Hier kommt heraus, wer es war. Diese Akte hast du selbst noch nicht gelöst.';

  @override
  String get gericht_trotzdem => 'Trotzdem hinein';

  @override
  String get gericht_draussen => 'Draußen warten';

  @override
  String gericht_hoert_zu(int n, String namen) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$namen hören noch zu.',
      one: '$namen hört noch zu.',
    );
    return '$_temp0';
  }

  @override
  String get gericht_du_dran => 'Du bist dran.';

  @override
  String gericht_dran(String name) {
    return '$name ist dran. Tipp an, was du nehmen würdest.';
  }

  @override
  String gericht_zeigt(String name) {
    return '$name zeigt dir etwas';
  }

  @override
  String get gericht_passt => 'Passt';

  @override
  String get gericht_passt_nicht => 'Passt nicht';

  @override
  String get gericht_aufgabe_runde =>
      'Wer von euch hat den Beweis, der die andere Hälfte zurückbringt? Tipp eine Karte an, dann sehen sie alle.';

  @override
  String gericht_legt(String name, String text) {
    return '$name legt vor: $text';
  }

  @override
  String gericht_ruft(String name, String text) {
    return '$name ruft auf: $text';
  }

  @override
  String get gericht_zur_runde => 'Zurück zur Runde';

  @override
  String gericht_haelt(String name, String text) {
    return '$name hält hoch: $text';
  }

  @override
  String get gemeinsam_gericht => 'Oder zusammen vor Gericht';

  @override
  String get gemeinsam_gericht_text =>
      'Die Akte ist gelöst, jetzt müssen zwölf Geschworene überzeugt werden. Jeder von euch hält einen Teil der Beweise in der Hand.';

  @override
  String gericht_zeugen_runde(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Ihr dürft noch $n Zeugen aufrufen.',
      one: 'Einen Zeugen dürft ihr noch aufrufen.',
    );
    return '$_temp0';
  }

  @override
  String get gericht_frage_runde => 'Ihr habt eine Frage.';

  @override
  String get phaus_titel => 'Das Puppenhaus';

  @override
  String get phaus_marke => 'Kurze Rätsel für zwischendurch, allein';

  @override
  String get phaus_beginnen => 'Losknobeln';

  @override
  String get phaus_alle => 'Alle Häuser';

  @override
  String phaus_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Nächte gelöst',
      one: '1 Nacht gelöst',
    );
    return '$_temp0';
  }

  @override
  String get phaus_zu_mehreren => 'Zu mehreren';

  @override
  String get phaus_runde_titel => 'Reihum der Dieb';

  @override
  String get phaus_runde_text =>
      'Alle planen zugleich eine Nacht. Dann knobelt ihr sie nacheinander, und wer sie geplant hat, sieht zu.';

  @override
  String get phaus_runde_los => 'Ins Puppenhaus';

  @override
  String get phaus_runde_abgeben => 'Den anderen vorsetzen';

  @override
  String phaus_runde_unterwegs(String namen) {
    return 'Noch unterwegs: $namen';
  }

  @override
  String get phaus_runde_ohne => 'Nicht länger warten';

  @override
  String phaus_runde_nacht(String name) {
    return 'Die Nacht von $name';
  }

  @override
  String get phaus_runde_deine => 'Deine Nacht';

  @override
  String get phaus_runde_zusehen =>
      'Die anderen knobeln an deiner Nacht. Jeder falsche Verdacht ist ein Punkt für dich.';

  @override
  String get phaus_runde_knobelt => 'knobelt';

  @override
  String get phaus_runde_durchschaut => 'hat dich durchschaut';

  @override
  String phaus_runde_verdacht(String puppen) {
    return 'Falscher Verdacht: $puppen';
  }

  @override
  String phaus_runde_zeit(String ich, String name, int n) {
    String _temp0 = intl.Intl.selectLogic(ich, {
      'ja': 'Du hast es',
      'other': '$name hat es',
    });
    return '$_temp0! Noch $n Sekunden.';
  }

  @override
  String phaus_runde_warte(String namen) {
    return 'Noch am Knobeln: $namen';
  }

  @override
  String phaus_runde_bereit(String namen) {
    return 'Es fehlt noch: $namen';
  }

  @override
  String get phaus_runde_stand => 'Zwischenstand';

  @override
  String phaus_runde_punkte(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Punkte',
      one: '1 Punkt',
    );
    return '$_temp0';
  }

  @override
  String get phaus_runde_weiter => 'Weiter';

  @override
  String phaus_runde_gewinnt(String name) {
    return '$name gewinnt!';
  }

  @override
  String get phaus_runde_du_gewinnst => 'Du gewinnst!';

  @override
  String get phaus_runde_gleich => 'Gleichstand!';

  @override
  String get phaus_runde_nochmal => 'Noch eine Runde';

  @override
  String get phaus_runde_zeit_um => 'nicht gelöst';

  @override
  String get abzeichen_puppen => 'Puppenspiel';

  @override
  String get abzeichen_puppen_text => 'Löse im Puppenhaus zehn Nächte.';

  @override
  String get abzeichen_zimmer => 'Alle Lampen an';

  @override
  String get abzeichen_zimmer_text =>
      'Löse alle Nächte in allen sechs Häusern.';

  @override
  String get abzeichen_lichter => 'Lichterkette';

  @override
  String get abzeichen_lichter_text =>
      'Löse an sieben Tagen hintereinander die Nacht des Tages.';

  @override
  String get abzeichen_reihum => 'Dieb unter Freunden';

  @override
  String get abzeichen_reihum_text =>
      'Spiel „Reihum der Dieb“ mit anderen bis zum Ende.';

  @override
  String get abzeichen_gaeste => 'Volles Haus';

  @override
  String get abzeichen_gaeste_text =>
      'Empfang fünfundzwanzig Besuche in deinem Büro.';

  @override
  String get abzeichen_wunschlos => 'Wunschlos glücklich';

  @override
  String get abzeichen_wunschlos_text =>
      'Erfüll den Leuten in deinem Büro zwölf Wünsche.';

  @override
  String get phaus_tag_titel => 'Nacht des Tages';

  @override
  String get phaus_tag_text =>
      'Jeden Tag eine neue, für alle dieselbe. Montags leicht, sonntags gemein.';

  @override
  String get phaus_tag_los => 'Heute lösen';

  @override
  String get phaus_tag_fertig =>
      'Für heute gelöst. Um Mitternacht geht das nächste Fenster auf.';

  @override
  String phaus_tag_serie(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Nächte',
      one: '1 Nacht',
    );
    return '$_temp0 in Folge';
  }

  @override
  String get phaus_tag_zu => 'noch zu';

  @override
  String get phaus_tag_teilen => 'Ergebnis verschicken';

  @override
  String phaus_tag_teilen_text(String datum, String sterne) {
    return 'Mordakte, das Puppenhaus vom $datum: $sterne Findest du heraus, wer lügt?';
  }

  @override
  String get phaus_tag_kalender => 'Zum Kalender';

  @override
  String get phaus_monat_davor => 'Voriger Monat';

  @override
  String get phaus_monat_danach => 'Nächster Monat';

  @override
  String get phaus_unter =>
      'Eine Puppe hat etwas mitgenommen. Alle erzählen von ihrem Abend, und eine lügt.';

  @override
  String get phaus_stunden => 'acht,neun,zehn,elf';

  @override
  String phaus_nacht(int n) {
    return 'Nacht $n';
  }

  @override
  String phaus_tat(String zeit, String ding, String woher) {
    return 'Um $zeit ist $ding $woher verschwunden. Da war nur eine Puppe im Zimmer.';
  }

  @override
  String phaus_tat_zwei(String a, String b, String ding, String woher) {
    return 'Um $a oder um $b ist $ding $woher verschwunden. Da war nur eine Puppe im Zimmer.';
  }

  @override
  String phaus_war(String zeit, String wo) {
    return 'Um $zeit war ich $wo.';
  }

  @override
  String phaus_mit(String zeit, String wer) {
    return 'Um $zeit war $wer bei mir.';
  }

  @override
  String phaus_allein(String zeit) {
    return 'Um $zeit war ich ganz allein.';
  }

  @override
  String phaus_zahl(String zeit, String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '3': 'zu dritt',
      '4': 'zu viert',
      '5': 'zu fünft',
      'other': 'alle beisammen',
    });
    return 'Um $zeit waren wir $_temp0.';
  }

  @override
  String phaus_nie(String wo) {
    return 'Den ganzen Abend war ich nie $wo.';
  }

  @override
  String phaus_blieb(String von, String bis) {
    return 'Von $von bis $bis habe ich mich nicht vom Fleck gerührt.';
  }

  @override
  String phaus_sah(String zeit, String wer, String wo) {
    return 'Um $zeit war $wer bei mir $wo.';
  }

  @override
  String phaus_leer(String zeit, String wo) {
    return 'Um $zeit war niemand $wo.';
  }

  @override
  String phaus_tassen(String zeit, String n, String wo) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': 'war genau eine Puppe',
      '2': 'waren genau zwei Puppen',
      '3': 'waren genau drei Puppen',
      '4': 'waren genau vier Puppen',
      'other': 'waren genau fünf Puppen',
    });
    return 'Um $zeit $_temp0 $wo.';
  }

  @override
  String phaus_kam(String woher) {
    return 'Wer es war, kam geradewegs $woher.';
  }

  @override
  String phaus_ging(String wo) {
    return 'Wer es war, stand eine Stunde später $wo.';
  }

  @override
  String phaus_zu_tuer(String a, String b) {
    return 'Zwischen $a und $b klemmt heute die Tür.';
  }

  @override
  String phaus_zu_leiter(String a, String b) {
    return 'Zwischen $a und $b fehlt heute die Leiter.';
  }

  @override
  String get phaus_spuren => 'Spuren';

  @override
  String get phaus_wer => 'Wer war’s?';

  @override
  String get phaus_wer_text => 'Tipp die Puppe an, die es war.';

  @override
  String get phaus_tipp => 'Ein Tipp';

  @override
  String phaus_nicht(String name) {
    return '$name kann es nicht gewesen sein';
  }

  @override
  String phaus_nicht_text(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'diesen Sätzen',
      one: 'diesem Satz',
    );
    return 'Eine Stunde reicht nur bis ins nächste Zimmer. Zusammen mit $_temp0 geht es nicht auf:';
  }

  @override
  String get phaus_weiter_knobeln => 'Weiter knobeln';

  @override
  String phaus_war_es(String name) {
    return '$name war’s!';
  }

  @override
  String get phaus_gelogen => 'Gelogen war:';

  @override
  String phaus_wahrheit(String name, String zeit, String wo) {
    return 'In Wahrheit stand $name um $zeit $wo, und niemand sah hin.';
  }

  @override
  String get phaus_naechste => 'Nächste Nacht';

  @override
  String get phaus_noch_einmal => 'Noch einmal ansehen';

  @override
  String get phaus_zurueck => 'Zum Puppenhaus';

  @override
  String phaus_zu_weit(String name, String von, String bis) {
    return '$name schafft den Weg zwischen $von und $bis nicht.';
  }

  @override
  String get phaus_glaub_nicht => 'Das glaube ich nicht';

  @override
  String get phaus_glaub_doch => 'Das glaube ich doch';

  @override
  String get phaus_kiste => 'Wartet noch';

  @override
  String get phaus_lern_1 =>
      'Tipp einen Satz an. Dann stellt sich die Puppe von selbst dorthin.';

  @override
  String get phaus_lern_2 =>
      'Die Uhren zeigen die Stunde. In einer Stunde kommt jede Puppe höchstens ein Zimmer weiter.';

  @override
  String get phaus_lern_3 =>
      'Wer kann zur Tatzeit im Zimmer gewesen sein? Zieh die Puppen und probier es aus.';

  @override
  String get phaus_regeln => 'So geht’s';

  @override
  String get phaus_regel_1 =>
      'Eine Puppe lügt, und zwar nur über den Augenblick, in dem sie allein im Zimmer war und zugegriffen hat. Alles andere stimmt.';

  @override
  String get phaus_regel_2 =>
      'Von einer Stunde zur nächsten bleibt jede Puppe stehen oder geht ein Zimmer weiter, durch eine Tür oder über eine Leiter.';

  @override
  String get phaus_regel_3 =>
      'Zieh die Puppen in die Zimmer, für jede Stunde einzeln. Grün heißt, der Satz passt. Rot heißt, da stimmt etwas nicht.';

  @override
  String get phaus_regel_4 =>
      'Spuren stimmen immer. Es gibt genau eine Puppe, bei der alles aufgeht.';

  @override
  String phaus_offen_ab(int n, String haus) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n weiteren Nächten',
      one: 'einer weiteren Nacht',
    );
    return 'Öffnet nach $_temp0 in „$haus“.';
  }

  @override
  String phaus_geloest(int n, int alle) {
    return '$n von $alle Nächten gelöst';
  }

  @override
  String get phaus_endlos => 'Eine neue Nacht würfeln';

  @override
  String get phaus_gewuerfelt => 'Gewürfelte Nacht';

  @override
  String get phaus_planen => 'Du bist der Dieb';

  @override
  String get phaus_planen_text =>
      'Schleich dich zum Fundstück, denk dir eine Ausrede aus und lass deine Freunde knobeln.';

  @override
  String get phaus_geschickt => 'Eine Nacht für dich';

  @override
  String get phaus_kaputt =>
      'Diese Nacht lässt sich nicht öffnen. Vielleicht fehlt ein Stück der Adresse.';

  @override
  String get phaus_plan_haus => 'Wo soll es passieren?';

  @override
  String phaus_plan_weg(String zeit) {
    return 'Um $zeit: Wohin gehst du?';
  }

  @override
  String phaus_plan_start(String name, String ding, String wo) {
    return 'Du bist $name. $ding wartet $wo. Sei dort einmal ganz allein.';
  }

  @override
  String get phaus_plan_zurueck => 'Einen Schritt zurück';

  @override
  String get phaus_plan_neu => 'Andere Gäste';

  @override
  String phaus_plan_nie_allein(String wo) {
    return 'Du warst nie allein $wo. Geh einen Schritt zurück und versuch es anders.';
  }

  @override
  String phaus_plan_ausrede(String zeit) {
    return 'Um $zeit hast du zugegriffen. Wo willst du gewesen sein?';
  }

  @override
  String get phaus_plan_schlecht =>
      'Mit dieser Ausrede könnte es auch jemand anderes gewesen sein. Nimm eine andere.';

  @override
  String get phaus_plan_fertig => 'Deine Nacht steht';

  @override
  String phaus_plan_stufe(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': 'ein Kinderspiel',
      '2': 'ganz ordentlich',
      '3': 'ziemlich verzwickt',
      'other': 'gemein',
    });
    return 'So knifflig ist sie: $_temp0';
  }

  @override
  String get phaus_plan_mischen => 'Anders erzählen lassen';

  @override
  String get phaus_plan_probe => 'Selbst ausprobieren';

  @override
  String get phaus_schicken => 'Verschicken';

  @override
  String phaus_schicken_text(String ding) {
    return 'Im Puppenhaus ist $ding verschwunden, und eine Puppe lügt. Findest du heraus, welche?';
  }

  @override
  String get phaus_kopiert =>
      'Kopiert. Jetzt nur noch einfügen und abschicken.';

  @override
  String abzeichen_zahl(int n, int alle) {
    return '$n von $alle verliehen';
  }

  @override
  String get kartei_titel => 'Personenkartei';

  @override
  String get kartei_leer =>
      'Noch ist der Kasten leer. Wer dir begegnet, bekommt eine Karte.';

  @override
  String get kartei_detektei => 'Die Detektei heute';

  @override
  String get kartei_frueher => 'Frühere Gespräche';

  @override
  String get kartei_hoeren => 'Noch einmal hören';

  @override
  String get kartei_halt => 'Anhalten';

  @override
  String get kartei_verhoert => 'Verhört';

  @override
  String get kartei_beweis => 'Du legst einen Beweis vor.';

  @override
  String kartei_zahl(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Personen getroffen',
      one: 'Eine Person getroffen',
    );
    return '$_temp0';
  }

  @override
  String kartei_kapitel(int n, String liste) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Kapitel $liste',
      one: 'Kapitel $liste',
    );
    return '$_temp0';
  }

  @override
  String kartei_kapitel_nr(int nr) {
    return 'Kapitel $nr';
  }

  @override
  String kartei_beweis_titel(String beweis) {
    return 'Du zeigst: $beweis';
  }

  @override
  String get ermittlung_wohin => 'Wohin?';

  @override
  String get ermittlung_entscheidung => 'Deine Entscheidung';

  @override
  String get ermittlung_bericht_anleitung =>
      'Tippe eine Lücke an und wähle, was hineingehört.';

  @override
  String get ermittlung_einreichen => 'Bericht abschließen';

  @override
  String ermittlung_bericht_falsch(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Lücken stimmen noch nicht.',
      one: 'Eine Lücke stimmt noch nicht.',
    );
    return '$_temp0';
  }

  @override
  String get ermittlung_so_entschieden => 'So hast du entschieden';

  @override
  String ermittlung_geschafft(String titel) {
    return '„$titel“ ist geschafft';
  }

  @override
  String ermittlung_sterne(int n) {
    return '$n von 3 Sternen';
  }

  @override
  String ermittlung_dauer(int minuten) {
    return 'Gespielt: $minuten Minuten';
  }

  @override
  String get ermittlung_zur_uebersicht => 'Zur Akte';

  @override
  String get ermittlung_naechstes => 'Nächstes Kapitel';

  @override
  String get ermittlung_fehler =>
      'Dieses Kapitel lässt sich gerade nicht öffnen.';

  @override
  String ermittlung_vorlegen(String name) {
    return 'Was zeigst du $name?';
  }

  @override
  String get ermittlung_du => 'Du';

  @override
  String get ermittlung_bericht_schreiben => 'Bericht schreiben';

  @override
  String get ermittlung_luecke => 'Lücke';

  @override
  String get geschichte_plakat => 'Der Fall ist gelöst. Etwas fehlt.';

  @override
  String geschichte_plakat_weiter(String titel) {
    return 'Weiter mit „$titel“.';
  }

  @override
  String geschichte_umfang(int kapitel, int stunden) {
    return 'Geschichte in $kapitel Kapiteln, etwa $stunden Stunden';
  }

  @override
  String get geschichte_alle_kapitel => 'Alle Kapitel';

  @override
  String get geschichte_beginnen => 'Geschichte beginnen';

  @override
  String get geschichte_weiter => 'Weiterspielen';

  @override
  String get geschichte_als_naechstes => 'Als Nächstes';

  @override
  String geschichte_fortschritt(int fertig, int alle) {
    return '$fertig von $alle Kapiteln gelöst';
  }

  @override
  String get geschichte_geloest => 'Gelöst';

  @override
  String get geschichte_offen => 'Offen';

  @override
  String get geschichte_nochmal => 'Noch einmal ermitteln';

  @override
  String get geschichte_aufschlagen => 'Kapitel aufschlagen';

  @override
  String get geschichte_versiegelt => 'Noch versiegelt';

  @override
  String get geschichte_kommt_noch => 'Diese Akte liegt noch beim Buchbinder.';

  @override
  String geschichte_kapitel(int nr, String titel) {
    return 'Kapitel $nr: $titel';
  }

  @override
  String geschichte_kapitel_zu(int nr) {
    return 'Kapitel $nr';
  }

  @override
  String geschichte_minuten(int minuten) {
    return 'Etwa $minuten Minuten.';
  }

  @override
  String get geschichte_fehler =>
      'Dieses Blatt lässt sich gerade nicht öffnen.';

  @override
  String get geschichte_nachtradio => 'Nachtradio';

  @override
  String geschichte_folge(int nr) {
    return 'Folge $nr';
  }

  @override
  String get geschichte_mitschrift => 'Mitschrift der Sendung';

  @override
  String get geschichte_weiterhoeren => 'Weiter zuhören';

  @override
  String get geschichte_einschalten => 'Radio einschalten';

  @override
  String get geschichte_lieber_lesen => 'Lieber lesen';

  @override
  String get geschichte_radio_bereit =>
      'Das Radio steht bereit. Die Eule wartet.';

  @override
  String get geschichte_marlies_fragt => 'Marlies fragt';

  @override
  String get geschichte_radio_neu =>
      'Marcy Ellison erzählt, was bisher geschah.';

  @override
  String get geschichte_luecke_bemerkt => 'Du hast bemerkt, was gefehlt hat.';

  @override
  String get geschichte_antwort_waehlen => 'Wähle eine Antwort';

  @override
  String get geschichte_antwort_pruefen => 'So muss es sein';

  @override
  String get geschichte_richtig => 'Richtig';

  @override
  String get geschichte_falsch => 'Kann nicht sein';

  @override
  String get geschichte_zustellung => 'Zustellung';

  @override
  String get geschichte_zustellungen => 'Zustellungen';

  @override
  String get geschichte_zustellungen_text =>
      'Halbe Blätter aus dem Archiv. Finde heraus, was fehlt und wem. Walter bringt es hin.';

  @override
  String get geschichte_erst_lesen => 'Öffne zuerst alle Fundstücke.';

  @override
  String geschichte_schritt(int nr, int alle) {
    return 'Schritt $nr von $alle';
  }

  @override
  String get geschichte_anfassen => 'Selbst Hand anlegen';

  @override
  String get geschichte_zustellen => 'Walter losschicken';

  @override
  String get geschichte_zugestellt => 'Zugestellt';

  @override
  String geschichte_antwort_von(String name) {
    return 'Antwort von $name';
  }

  @override
  String get handgriff_funk_hilfe =>
      'Dreh am Knopf. Schließt sich das grüne Auge, ist da jemand.';

  @override
  String get handgriff_funk_steht => 'Das steht jetzt im Buch.';

  @override
  String get handgriff_funk_andere => 'Der gehört nicht dazu. Such weiter.';

  @override
  String get handgriff_funk_morse => 'Morsezeichen. Schreib sie mit.';

  @override
  String get handgriff_funk_mitschreiben => 'Mitschreiben';

  @override
  String get handgriff_funk_tafel =>
      'Der Streifen zeigt den Buchstaben. Such ihn auf der Tafel.';

  @override
  String get handgriff_funk_tipp => 'Dort, wo es leuchtet, sendet jemand.';

  @override
  String get handgriff_funk_tipp_tafel => 'Einer von diesen ist es.';

  @override
  String get handgriff_funk_fertig => 'Buch auswerten';

  @override
  String get handgriff_glas_hilfe =>
      'Zieh das Glas über die Wand und folge der Stimme. Was leise wird, verstehst du nicht.';

  @override
  String get handgriff_glas_beginn => 'Lauschen';

  @override
  String get handgriff_glas_wieder => 'Weiter lauschen';

  @override
  String get handgriff_glas_luecke =>
      'Da fehlt noch etwas Wichtiges. Sie fangen gleich wieder davon an.';

  @override
  String get handgriff_glas_tipp =>
      'Eine Runde lang siehst du, wo die Stimme ist.';

  @override
  String get handgriff_glas_leise =>
      'Jetzt wird geflüstert. Du musst ganz nah heran.';

  @override
  String get handgriff_geraeusch_hilfe =>
      'Tipp auf eine Stelle im Band, dann probier die Sachen auf dem Tisch.';

  @override
  String get handgriff_geraeusch_legen => 'Hinlegen';

  @override
  String get handgriff_geraeusch_vergleich => 'Alles vergleichen';

  @override
  String get handgriff_geraeusch_echt => 'Das ist echt';

  @override
  String handgriff_geraeusch_falsch(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Stellen klingen anders.',
      one: 'Eine Stelle klingt anders.',
    );
    return '$_temp0';
  }

  @override
  String get handgriff_geraeusch_tipp =>
      'Eine Stelle ist jetzt richtig belegt.';

  @override
  String get handgriff_geraeusch_band => 'Band';

  @override
  String get handgriff_geraeusch_tisch => 'Tisch';

  @override
  String get ermittlung_blick => 'Der Blick weicht kurz aus.';

  @override
  String get ermittlung_widerlegt => 'Widerlegt';

  @override
  String get gemeinsam_titel => 'Gemeinsam ermitteln';

  @override
  String get gemeinsam_text =>
      'Spielt die Geschichte zu zweit, zu dritt oder zu viert, jeder am eigenen Gerät. Was einer findet, wissen alle.';

  @override
  String get gemeinsam_oeffnen => 'Runde eröffnen';

  @override
  String get gemeinsam_wieder_oeffnen => 'Eure Runde wieder öffnen';

  @override
  String get gemeinsam_beitreten => 'Mit Code beitreten';

  @override
  String get gemeinsam_code => 'Euer Rundencode';

  @override
  String get gemeinsam_code_hinweis =>
      'Gib ihn den anderen weiter. Er bleibt gleich, auch beim nächsten Mal.';

  @override
  String gemeinsam_moechte_rein(String name) {
    return '$name möchte mitermitteln.';
  }

  @override
  String get gemeinsam_reinlassen => 'Hereinlassen';

  @override
  String get gemeinsam_abweisen => 'Nicht jetzt';

  @override
  String get gemeinsam_klopft => 'Du klopfst an …';

  @override
  String get gemeinsam_klopft_text =>
      'Noch macht niemand auf. Ist die Runde geöffnet und der Code richtig?';

  @override
  String get gemeinsam_wartet => 'Gleich geht die Tür auf';

  @override
  String get gemeinsam_wartet_text =>
      'Wer die Runde eröffnet hat, muss dich noch hereinlassen.';

  @override
  String get gemeinsam_abgelehnt =>
      'Diesmal bleibt die Tür zu. Frag noch einmal nach, ob du dabei sein kannst.';

  @override
  String get gemeinsam_voll =>
      'Die Runde ist voll. In ein Kapitel passen vier Leute, an den Tisch mit dem falschen Alibi acht.';

  @override
  String gemeinsam_warte_kapitel(String name) {
    return '$name sucht aus, was ihr spielt.';
  }

  @override
  String get gemeinsam_kapitel => 'Was spielt ihr?';

  @override
  String get gemeinsam_aufschlagen => 'Kapitel aufschlagen';

  @override
  String get gemeinsam_wieder =>
      'Ihr macht dort weiter, wo ihr aufgehört habt.';

  @override
  String get gemeinsam_ab_zwei =>
      'Noch bist du allein. Gib den Code weiter, ab zwei Leuten geht es los.';

  @override
  String get gemeinsam_allein =>
      'Noch bist du allein. Fang ruhig an, die anderen kommen einfach dazu.';

  @override
  String get gemeinsam_verlassen => 'Runde verlassen';

  @override
  String get gemeinsam_runde => 'Eure Runde';

  @override
  String get gemeinsam_du => 'Du';

  @override
  String get gemeinsam_weg => 'gerade nicht da';

  @override
  String gemeinsam_tut_verhoer(String person) {
    return 'verhört $person';
  }

  @override
  String gemeinsam_tut_gespraech(String person) {
    return 'spricht mit $person';
  }

  @override
  String get gemeinsam_tut_raetsel => 'knobelt an etwas';

  @override
  String get gemeinsam_tut_bericht => 'schreibt am Bericht';

  @override
  String get gemeinsam_tut_notizbuch => 'liest im Notizbuch';

  @override
  String get gemeinsam_tut_wahl => 'überlegt';

  @override
  String get gemeinsam_hingehen => 'Hingehen';

  @override
  String get gemeinsam_dazukommen => 'Dazukommen';

  @override
  String get gemeinsam_mitlesen => 'Nachlesen';

  @override
  String get gemeinsam_mitlesen_titel => 'Was du verpasst hast';

  @override
  String get gemeinsam_mitlesen_alles => 'Alles nachlesen';

  @override
  String get gemeinsam_mitlesen_leer =>
      'Nichts verpasst. Was die anderen erleben, während du woanders bist, steht später hier.';

  @override
  String gemeinsam_fragt(String name, String text) {
    return '$name: $text';
  }

  @override
  String gemeinsam_zeigt(String name, String text) {
    return '$name zeigt: $text';
  }

  @override
  String gemeinsam_hakt_nach(String name) {
    return '$name hakt nach';
  }

  @override
  String gemeinsam_widerspricht(String name) {
    return '$name widerspricht';
  }

  @override
  String get gemeinsam_zuruf_schau => 'Schau mal hier!';

  @override
  String get gemeinsam_zuruf_komm => 'Komm zu mir!';

  @override
  String get gemeinsam_zuruf_gefunden => 'Ich hab was!';

  @override
  String get gemeinsam_zuruf_luegt => 'Da lügt jemand.';

  @override
  String get gemeinsam_zuruf_warte => 'Warte kurz.';

  @override
  String get gemeinsam_zuruf_gut => 'Gut gemacht!';

  @override
  String get gemeinsam_rufen => 'Den anderen etwas zurufen';

  @override
  String get gemeinsam_zeigen_hinweis =>
      'Drück lange auf den Boden, um den anderen eine Stelle zu zeigen.';

  @override
  String get gemeinsam_wahl => 'Entscheidet zusammen';

  @override
  String gemeinsam_fehlt(String namen) {
    return 'Es fehlt noch: $namen';
  }

  @override
  String get gemeinsam_uneinig =>
      'Ihr seid euch nicht einig. Redet darüber, oder lasst die Würfel entscheiden.';

  @override
  String get gemeinsam_wuerfeln => 'Würfeln';

  @override
  String get gemeinsam_ohne => 'Nicht länger warten';

  @override
  String get gemeinsam_wurf => 'Die höchste Zahl entscheidet.';

  @override
  String gemeinsam_entschieden(String text) {
    return 'Eure Entscheidung: $text';
  }

  @override
  String gemeinsam_geloest(String name) {
    return '$name hat es gelöst.';
  }

  @override
  String gemeinsam_da(String name) {
    return '$name ist dabei.';
  }

  @override
  String gemeinsam_gegangen(String name) {
    return '$name ist gerade weg.';
  }

  @override
  String get gemeinsam_getrennt =>
      'Keine Verbindung. Du kannst weiterspielen, später gleicht sich alles ab.';

  @override
  String gemeinsam_naechstes(String name) {
    return '$name schlägt das nächste Kapitel auf.';
  }

  @override
  String gemeinsam_einladung(String link, String code) {
    return 'Ermittelst du mit mir in Mordakte? $link\nRundencode: $code';
  }

  @override
  String gemeinsam_neu_fakt(String name, String text) {
    return '$name hat gefunden: $text';
  }

  @override
  String gemeinsam_neu_mehr(String name, int zahl) {
    return '$name hat $zahl Dinge gefunden';
  }

  @override
  String get ermittlung_fehlt_noch =>
      'Das passt zusammen, aber etwas fehlt noch.';

  @override
  String get ermittlung_ziehen =>
      'Zieh eine Notiz auf eine andere, wenn beide zusammen etwas Neues ergeben.';

  @override
  String get ermittlung_dazu => 'Zum Verbinden nehmen';

  @override
  String get ermittlung_faden => 'Was gehört zusammen?';

  @override
  String get ermittlung_leerer_platz => 'Notiz hierher';

  @override
  String get ermittlung_karten => 'Karten';

  @override
  String get ermittlung_liste => 'Liste';

  @override
  String get ermittlung_wand_gedanken => 'Was du daraus schließt';

  @override
  String get ermittlung_wand_funde => 'Gefunden';

  @override
  String get ermittlung_wand_frueher => 'Aus früheren Kapiteln';

  @override
  String get ermittlung_wand_hilfe =>
      'Zieh einen Faden von Nadel zu Nadel, wenn zwei Dinge zusammen etwas Neues ergeben.';

  @override
  String get ermittlung_faden_spannen => 'Faden spannen';

  @override
  String get ermittlung_faden_wohin =>
      'Wohin führt der Faden? Tipp die zweite Karte an.';

  @override
  String get gemeinsam_tut_liest => 'hört gerade zu';

  @override
  String get gemeinsam_weghoeren => 'Nicht zuhören';

  @override
  String gemeinsam_weiter_kapitel(String titel) {
    return 'Weiterspielen: $titel';
  }

  @override
  String get befragen_knopf => 'Selbst fragen';

  @override
  String get befragen_folge =>
      'Triffst du den Ton, wird es ein Erfolg, sonst ein Teilerfolg.';

  @override
  String get befragen_folge_gruendlich =>
      'Du fragst gründlich: Ein falscher Ton ist frei.';

  @override
  String get befragen_vertrauen => 'Vertrauen';

  @override
  String get befragen_gesicht =>
      'Hör zu und sieh ins Gesicht. Bei einem Satz passt es nicht.';

  @override
  String get befragen_gesicht_wahl =>
      'Bei welchem Satz hat das Gesicht etwas anderes gesagt?';

  @override
  String get befragen_nochmal => 'Noch einmal';

  @override
  String get befragen_daneben =>
      'Da war nichts. So ein Verdacht kostet Vertrauen.';

  @override
  String get befragen_schweigen =>
      'Jetzt nichts sagen. Halte den Knopf gedrückt und das Schweigen aus.';

  @override
  String get befragen_halten => 'Gedrückt halten und schweigen';

  @override
  String get befragen_haelt => 'Nicht loslassen …';

  @override
  String get befragen_wartet => 'Kein Wort jetzt. Warte einfach ab …';

  @override
  String get befragen_weiter => 'Weiter';

  @override
  String get befragen_zuhoeren => 'Zuhören';

  @override
  String get befragen_gut => 'Selbst gefragt, jeden Ton getroffen';

  @override
  String get befragen_halb => 'Selbst gefragt, mit einem Stolperer';

  @override
  String get befragen_protokoll => 'selbst gefragt';

  @override
  String get befragen_ueberspringen => 'Überspringen';

  @override
  String befragen_gewinn(int min) {
    return 'Jeden Ton getroffen. Das spart $min Nachtminuten.';
  }

  @override
  String get beschattung_titel => 'Beschattungen';

  @override
  String get beschattung_einleitung =>
      'Folge Leuten durch die Altstadt, mach Fotos und finde heraus, was wirklich dahintersteckt.';

  @override
  String beschattung_nr(int n) {
    return 'Auftrag $n';
  }

  @override
  String beschattung_sterne(int alle, int da) {
    return '$da von $alle Sternen';
  }

  @override
  String get beschattung_fehler =>
      'Die Aufträge lassen sich gerade nicht laden.';

  @override
  String get beschattung_laedt => 'Die Altstadt wacht auf …';

  @override
  String get beschattung_los => 'Hinaus auf die Straße';

  @override
  String get beschattung_woran => 'Daran erkennst du die Person';

  @override
  String get beschattung_hilfe_titel => 'So bleibst du dran';

  @override
  String get beschattung_hilfe_abstand =>
      'Bleib vier bis acht Schritte zurück. Wer zu nah ist oder rennt, fällt auf.';

  @override
  String get beschattung_hilfe_tarnung =>
      'An Bänken, Litfaßsäulen, Ständen und Haltestellen tauchst du unter. Dort beachtet dich niemand.';

  @override
  String get beschattung_hilfe_kamera =>
      'Heb die Kamera im richtigen Augenblick. Dein Film hat zwölf Bilder.';

  @override
  String get beschattung_hilfe_mantel =>
      'Einmal je Auftrag kannst du Mantel und Hut tauschen. Dann kennt dich die Person nicht mehr.';

  @override
  String get beschattung_hilfe_fragen =>
      'Spur verloren? Frag zweimal je Auftrag jemanden nach dem Weg.';

  @override
  String get beschattung_stern_bilder =>
      'Alle wichtigen Augenblicke fotografiert';

  @override
  String get beschattung_stern_unauffaellig =>
      'Nie aufgefallen und die Spur nie verloren';

  @override
  String get beschattung_stern_richtig =>
      'An der Fotowand auf Anhieb richtig gelegen';

  @override
  String get beschattung_bank => 'Bank';

  @override
  String get beschattung_litfass => 'Litfaßsäule';

  @override
  String get beschattung_halt => 'Haltestelle';

  @override
  String get beschattung_kiosk => 'Kiosk';

  @override
  String get beschattung_brunnen => 'Brunnen';

  @override
  String get beschattung_stand => 'Marktstand';

  @override
  String get beschattung_zeitung => 'Zeitung lesen';

  @override
  String get beschattung_warten => 'Auf die Bahn warten';

  @override
  String get beschattung_umsehen => 'Umsehen';

  @override
  String get beschattung_fragen => 'Nach dem Weg fragen';

  @override
  String beschattung_antwort_1(String ort) {
    return '„Eben noch gesehen. Dort lang: $ort.“';
  }

  @override
  String beschattung_antwort_2(String ort) {
    return '„Zuletzt hier: $ort. Ganz ohne Eile.“';
  }

  @override
  String beschattung_antwort_3(String ort) {
    return '„Schauen Sie da: $ort. Fragen Sie für einen Freund?“';
  }

  @override
  String get beschattung_kamera => 'Kamera';

  @override
  String get beschattung_kamera_weg => 'Kamera senken';

  @override
  String get beschattung_ausloesen => 'Auslösen';

  @override
  String beschattung_film(int n) {
    return '$n Bilder übrig';
  }

  @override
  String get beschattung_film_leer => 'Der Film ist voll.';

  @override
  String get beschattung_mantel => 'Mantel und Hut tauschen';

  @override
  String get beschattung_mantel_getauscht =>
      'Anderer Mantel, andere Mütze. Jetzt kennt dich niemand.';

  @override
  String get beschattung_lage_gut => 'Im Blick';

  @override
  String get beschattung_lage_getarnt => 'Untergetaucht';

  @override
  String get beschattung_lage_gesehen => 'Du wirst angesehen';

  @override
  String get beschattung_lage_dreht => 'Gleich ein Blick zurück';

  @override
  String get beschattung_lage_kalt => 'Die Spur wird kalt';

  @override
  String get beschattung_lage_warten => 'Noch ist niemand da';

  @override
  String get beschattung_guete_1 => 'Man erkennt etwas';

  @override
  String get beschattung_guete_2 => 'Gutes Bild';

  @override
  String get beschattung_guete_3 => 'Genau der Augenblick';

  @override
  String get beschattung_guete_0 => 'Niemand Bekanntes im Bild';

  @override
  String get beschattung_verloren => 'Spur verloren';

  @override
  String get beschattung_entdeckt => 'Aufgeflogen';

  @override
  String get beschattung_weiter_ab => 'Ab der letzten Ecke weiter';

  @override
  String get beschattung_abbruch_frage =>
      'Den Auftrag für heute abbrechen? Deine Bilder sind dann weg.';

  @override
  String get beschattung_bleiben => 'Dranbleiben';

  @override
  String get beschattung_abbrechen => 'Auftrag abbrechen';

  @override
  String get beschattung_weiter => 'Weiter';

  @override
  String get beschattung_wand_titel => 'Deine Bilder';

  @override
  String get beschattung_wand_leer =>
      'Kein einziges Bild. Dann muss deine Erinnerung reichen.';

  @override
  String get beschattung_beweis_frage => 'Welches Bild zeigt es?';

  @override
  String get beschattung_beweis_falsch => 'Darauf sieht man es nicht.';

  @override
  String get beschattung_beweis_keins => 'Ich habe kein Bild davon';

  @override
  String get beschattung_ergebnis => 'Auftrag erledigt';

  @override
  String get beschattung_album => 'Fürs Album';

  @override
  String get beschattung_nochmal => 'Noch einmal';

  @override
  String get beschattung_naechster => 'Nächster Auftrag';

  @override
  String get beschattung_alle => 'Alle Aufträge';

  @override
  String beschattung_verschlossen(int n) {
    return 'Erst nach Auftrag $n';
  }

  @override
  String beschattung_bild_von(int nr, String ort) {
    return 'Bild $nr. $ort.';
  }

  @override
  String get beschattung_du => 'Du';

  @override
  String get beschattung_gruen_eins =>
      'Auf einem deiner Bilder steht hinten jemand in Grün. Bestimmt Zufall.';

  @override
  String beschattung_gruen(int n) {
    return 'Hinten im Bild steht wieder jemand in Grün. Das ist jetzt in $n Aufträgen so.';
  }

  @override
  String get beschattung_plakat => 'Folge ihm. Aber nicht zu nah.';

  @override
  String beschattung_umfang(int anzahl) {
    String _temp0 = intl.Intl.pluralLogic(
      anzahl,
      locale: localeName,
      other: '$anzahl Aufträge',
      one: 'Ein Auftrag',
    );
    return '$_temp0 auf der Straße, allein';
  }

  @override
  String get beschattung_annehmen => 'Auftrag annehmen';

  @override
  String beschattung_lage_belegt(int alle, int n) {
    return 'An $n von $alle Orten belegt';
  }

  @override
  String get beschattung_lage_vorn => 'Er folgt dir';

  @override
  String get beschattung_lage_umgedreht => 'Nicht umdrehen!';

  @override
  String get beschattung_lage_verliert => 'Er verliert dich';

  @override
  String handgriff_schritte_hilfe(String raum) {
    return 'Der Weg beginnt hier: $raum. Hör zu und tippe dann die Räume an, durch die er führt.';
  }

  @override
  String get handgriff_schritte_hoeren => 'Zuhören';

  @override
  String get handgriff_schritte_halt => 'Anhalten';

  @override
  String get handgriff_schritte_spur => 'Meine Spur';

  @override
  String get handgriff_schritte_mitschrift => 'Mitschrift';

  @override
  String get handgriff_schritte_vergleich => 'Das war der Weg';

  @override
  String get handgriff_schritte_kein_weg => 'Von hier führt keine Tür dorthin.';

  @override
  String handgriff_schritte_falsch(String raum) {
    return 'Bis hierher stimmt es: $raum. Danach klang es anders.';
  }

  @override
  String handgriff_schritte_tipp(String raum) {
    return 'Der nächste Raum war: $raum.';
  }

  @override
  String handgriff_schritte_boden(String boden) {
    String _temp0 = intl.Intl.selectLogic(boden, {
      'holz': 'Holz',
      'stein': 'Stein',
      'teppich': 'Teppich',
      'kies': 'Kies',
      'gras': 'Gras',
      'schnee': 'Schnee',
      'other': 'Sand',
    });
    return '$_temp0';
  }

  @override
  String handgriff_schritte_zeile(
    int n,
    String boden,
    String seite,
    String nah,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Schritte',
      one: '1 Schritt',
    );
    String _temp1 = intl.Intl.selectLogic(seite, {
      'links': 'links',
      'rechts': 'rechts',
      'other': 'Mitte',
    });
    String _temp2 = intl.Intl.selectLogic(nah, {'nah': 'nah', 'other': 'fern'});
    return '$_temp0 auf $boden, $_temp1, $_temp2';
  }

  @override
  String handgriff_schritte_durch(String art, int stufen) {
    String _temp0 = intl.Intl.selectLogic(art, {
      'tuer': 'Tür',
      'glas': 'Glastür',
      'gitter': 'Gitter',
      'vorhang': 'Vorhang',
      'treppe': '$stufen Stufen',
      'schwelle': 'Diele knarrt',
      'other': 'kein Laut',
    });
    return '$_temp0';
  }

  @override
  String get altstadt_ansehen => 'Ansehen';

  @override
  String get altstadt_ansprechen => 'Ansprechen';

  @override
  String get altstadt_aufheben => 'Aufheben';

  @override
  String get altstadt_etwas => 'Da liegt etwas';

  @override
  String get altstadt_nachsehen => 'Nachsehen';

  @override
  String get altstadt_erledigen => 'Erledigen';

  @override
  String get altstadt_fangen => 'Festhalten';

  @override
  String get altstadt_detektei => 'Detektei';

  @override
  String get altstadt_heim => 'Hineingehen';

  @override
  String get altstadt_helfen => 'Kann ich helfen?';

  @override
  String get altstadt_zeigen => 'Gehört das Ihnen?';

  @override
  String get altstadt_gehen => 'Auf Wiedersehen.';

  @override
  String get altstadt_annehmen => 'Das mache ich gern.';

  @override
  String get altstadt_spaeter => 'Heute nicht. Vielleicht später.';

  @override
  String get altstadt_gehoert_ihnen =>
      'Ich habe etwas gefunden. Gehört das Ihnen?';

  @override
  String get altstadt_keine_zeit => 'Guten Tag. Ein andermal gern.';

  @override
  String get altstadt_abwinken_1 => 'Nein, meins ist das nicht.';

  @override
  String get altstadt_abwinken_2 =>
      'Das habe ich noch nie gesehen. Fragen Sie weiter.';

  @override
  String get altstadt_abwinken_3 => 'Schön wäre es. Aber nein.';

  @override
  String get altstadt_wem => 'Wem das wohl gehört?';

  @override
  String get altstadt_verlassen => 'Altstadt verlassen';

  @override
  String get altstadt_gehen_frage =>
      'Der Bummel wartet auf dich. Beim nächsten Mal stehst du wieder vor der Detektei.';

  @override
  String get altstadt_weiterbummeln => 'Weiter durch die Stadt';

  @override
  String get altstadt_notizbuch => 'Notizbuch';

  @override
  String get altstadt_neu_motiv => 'Neu im Stadtalbum';

  @override
  String get altstadt_neu_gefallen => 'Gefallen getan';

  @override
  String get altstadt_neu_sache => 'Zurückgebracht';

  @override
  String get altstadt_neu_kleid => 'Neu in der Garderobe';

  @override
  String get altstadt_neu_bekannt => 'Gut bekannt';

  @override
  String get altstadt_willkommen =>
      'Heute gibt es keinen Auftrag. Geh, wohin du willst. Sprich mit den Leuten, sieh dich um und nimm die Kamera mit.';

  @override
  String get altstadt_es_daemmert =>
      'Die Laternen gehen an. Wer Feierabend hat, macht noch einen kleinen Umweg.';

  @override
  String get altstadt_es_wird_nacht =>
      'Es ist Abend. Hinter den Fenstern brennt Licht, und auf der Straße hört man die eigenen Schritte.';

  @override
  String get altstadt_hinaus => 'Hinausgehen';

  @override
  String get altstadt_aufstehen => 'Aufstehen';

  @override
  String get altstadt_bis_daemmerung => 'Bleiben, bis es dämmert';

  @override
  String get altstadt_bis_abend => 'Bleiben, bis es Abend ist';

  @override
  String get altstadt_bis_morgen => 'Schluss für heute, bis morgen';

  @override
  String get altstadt_buero_text =>
      'Marlies hat Kaffee gekocht und fragt nicht, wo du warst. Der Schirm im Ständer ist noch nass.';

  @override
  String get altstadt_garderobe => 'Garderobe';

  @override
  String get altstadt_garderobe_leer =>
      'Hier hängt nur dein eigener Mantel. Wer Gefallen tut, bekommt manchmal etwas geschenkt.';

  @override
  String get altstadt_eigener_mantel => 'Dein eigener Mantel';

  @override
  String get altstadt_tag => 'Tag';

  @override
  String get altstadt_daemmerung => 'Dämmerung';

  @override
  String get altstadt_abend => 'Abend';

  @override
  String get altstadt_gefallen => 'Gefallen';

  @override
  String get altstadt_leute => 'Leute';

  @override
  String get altstadt_album => 'Fotos';

  @override
  String get altstadt_tasche => 'Tasche';

  @override
  String get altstadt_keine_gefallen =>
      'Im Augenblick hat dich niemand um etwas gebeten. Wer etwas auf dem Herzen hat, trägt ein kleines Zeichen über dem Kopf.';

  @override
  String get altstadt_verfolgt => 'Wird im Bild gezeigt';

  @override
  String get altstadt_unbekannt => 'Noch nicht bekannt';

  @override
  String get altstadt_tasche_leer =>
      'Deine Tasche ist leer. In der Stadt geht ständig etwas verloren. Halte die Augen offen.';

  @override
  String altstadt_wieder(String wann) {
    return 'Geht wieder: $wann';
  }

  @override
  String altstadt_heute(String zeit) {
    return 'heute, $zeit';
  }

  @override
  String altstadt_morgen(String zeit) {
    return 'morgen, $zeit';
  }

  @override
  String altstadt_am(String tag, int tage, String zeit) {
    return '$tag (in $tage Tagen), $zeit';
  }

  @override
  String altstadt_tag_nr(int n) {
    return 'Tag $n';
  }

  @override
  String altstadt_erledigt(int alle, int fertig) {
    return 'Erledigt: $fertig von $alle';
  }

  @override
  String altstadt_geschichten(int alle, int gehoert) {
    return '$gehoert von $alle Geschichten gehört';
  }

  @override
  String altstadt_album_stand(int alle, int da) {
    return '$da von $alle Bildern';
  }

  @override
  String altstadt_zurueckgebracht(int alle, int da) {
    return 'Zurückgebracht: $da von $alle Fundsachen';
  }

  @override
  String get altstadt_einleitung =>
      'Lauf ohne Auftrag durch die Stadt. Lerne die Leute kennen, tu ihnen Gefallen, sammle Bilder.';

  @override
  String get altstadt_titel => 'Freie Altstadt';

  @override
  String altstadt_stand(
    int gefallen,
    int alleGefallen,
    int bilder,
    int alleBilder,
  ) {
    return '$gefallen von $alleGefallen Gefallen, $bilder von $alleBilder Bildern';
  }

  @override
  String handgriff_locken_hilfe(String tier, String name) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'schwein':
          'Tippe auf eine Stelle und leg eine schiefe Praline hin. $name schaut nur geradeaus.',
      'pfau':
          'Tippe auf eine Stelle und leg ein Stück Krapfen hin. $name schaut nur geradeaus.',
      'other':
          'Tippe auf eine Stelle und leg ein Blatt hin. $name schaut nur geradeaus.',
    });
    return '$_temp0';
  }

  @override
  String handgriff_locken_blind(String tier, String name) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'schwein':
          'Das sieht $name von dort nicht. Tippe die Praline an, dann nimmst du sie wieder.',
      'pfau':
          'Das sieht $name von dort nicht. Tippe das Stück an, dann nimmst du es wieder.',
      'other':
          'Das sieht $name von dort nicht. Tippe das Blatt an, dann nimmst du es wieder.',
    });
    return '$_temp0';
  }

  @override
  String handgriff_locken_beere(String tier, String name) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'schwein':
          'Kartoffeln! $name hat alles andere vergessen. Du trägst es zurück. Es ist schwerer, als es aussieht.',
      'pfau':
          'Eine Taube! $name schlägt ein Rad und hat alles andere vergessen. Du trägst ihn zurück. Er lässt es gnädig geschehen.',
      'other':
          'Eine Erdbeere! $name hat alles andere vergessen. Du trägst ihn zurück.',
    });
    return '$_temp0';
  }

  @override
  String handgriff_locken_neu(String name) {
    return '$name sitzt wieder am Anfang und tut, als wäre nichts gewesen.';
  }

  @override
  String handgriff_locken_eilt(String name) {
    return '$name beeilt sich schon.';
  }

  @override
  String handgriff_locken_tipp(String tier, String name) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'schwein': 'Das sieht es. Und Kartoffeln sieht $name von dort keine.',
      'pfau': 'Das sieht er. Und Tauben sieht $name von dort keine.',
      'other': 'Das sieht er. Und Erdbeeren sieht $name von dort keine.',
    });
    return '$_temp0';
  }

  @override
  String get handgriff_locken_vorn => 'Von vorn';

  @override
  String handgriff_locken_rest(String tier, int n) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'schwein': '$n Pralinen',
      'pfau': '$n Stück Krapfen',
      'other': '$n Blätter',
    });
    return '$_temp0';
  }

  @override
  String handgriff_locken_feld(String tier, int reihe, int feld) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'schwein': 'Reihe $reihe, Feld $feld: Hier sieht es eine Praline.',
      'pfau': 'Reihe $reihe, Feld $feld: Hier sieht er ein Stück Krapfen.',
      'other': 'Reihe $reihe, Feld $feld: Hier sieht er ein Blatt.',
    });
    return '$_temp0';
  }

  @override
  String get handgriff_lampen_hilfe =>
      'Tippe auf den Gang und häng eine Lampe auf. Sie scheint geradeaus bis zum Fels.';

  @override
  String get handgriff_lampen_kreide =>
      'Jeder Strich am Fels heißt: Direkt daneben hängt eine Lampe. Ein Kreis heißt: keine.';

  @override
  String get handgriff_lampen_eingang =>
      'Hier muss jemand durch. Hell soll es sein, aber hängen darf hier nichts.';

  @override
  String get handgriff_lampen_blendet =>
      'Zwei Lampen scheinen sich an. Dann sieht dazwischen niemand mehr etwas.';

  @override
  String get handgriff_lampen_weg =>
      'Diese Lampe stört. An der Stelle ist jetzt ein Kreuz.';

  @override
  String get handgriff_lampen_tipp =>
      'Diese Lampe hängt richtig. Sieh nach, was sie noch dunkel lässt.';

  @override
  String handgriff_lampen_dunkel(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dunkle Stellen',
      one: 'Eine dunkle Stelle',
      zero: 'Alles hell',
    );
    return '$_temp0';
  }

  @override
  String handgriff_lampen_ansage(int reihe, int feld, String was) {
    String _temp0 = intl.Intl.selectLogic(was, {
      'lampe': 'eine Lampe',
      'kreuz': 'hier hängt keine',
      'hell': 'hell',
      'other': 'dunkel',
    });
    return 'Reihe $reihe, Feld $feld: $_temp0.';
  }

  @override
  String handgriff_lampen_ansage_fels(int reihe, int feld, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'daneben hängen $n Lampen',
      one: 'daneben hängt eine Lampe',
      zero: 'daneben hängt keine Lampe',
    );
    return 'Reihe $reihe, Feld $feld: Fels mit Kreide, $_temp0.';
  }

  @override
  String get handgriff_sterne_hilfe =>
      'Finde am Himmel, was auf der Karte steht, und zieh es nach.';

  @override
  String handgriff_sterne_hilfe_bild(String bild) {
    return 'Gesucht: $bild. Zieh von Stern zu Stern.';
  }

  @override
  String get handgriff_sterne_hilfe_pol =>
      'Zieh den Strich weiter, bis er fünfmal so lang ist. Dort wartet ein Stern.';

  @override
  String handgriff_sterne_hilfe_richtung(String wo) {
    String _temp0 = intl.Intl.selectLogic(wo, {
      'sued': 'Süden',
      'ost': 'Osten',
      'west': 'Westen',
      'other': 'Norden',
    });
    return 'Unter dem Polarstern liegt Norden. Wo liegt also $_temp0?';
  }

  @override
  String get handgriff_sterne_falsch =>
      'Diese beiden gehören nicht zusammen. Der Himmel hat sich gedreht, die Karte nicht.';

  @override
  String get handgriff_sterne_pol_kurz =>
      'Noch nicht weit genug. Zähl die Kerben mit.';

  @override
  String get handgriff_sterne_pol_weit =>
      'Zu weit. Fünf Kerben reichen, und ein kleines Stück.';

  @override
  String get handgriff_sterne_richtung_falsch =>
      'Dort nicht. Such erst den Polarstern, dann dreh dich in Gedanken um.';

  @override
  String get handgriff_sterne_tipp_paar =>
      'Diese beiden Sterne gehören zusammen.';

  @override
  String get handgriff_sterne_tipp_linie =>
      'Diese Linie ist jetzt da. Such von dort aus weiter.';

  @override
  String get handgriff_sterne_tipp_pol =>
      'Fünf Kerben. Der Stern liegt ein kleines Stück dahinter.';

  @override
  String get handgriff_sterne_tipp_richtung =>
      'Dort ist es nicht. Es bleiben weniger übrig.';

  @override
  String handgriff_sterne_stand(int n, int alle) {
    return '$n von $alle';
  }

  @override
  String handgriff_sterne_ansage(int n, int alle) {
    return 'Sternenhimmel. $n von $alle Linien gezogen.';
  }

  @override
  String get handgriff_sterne_bug => 'Bug';

  @override
  String get handgriff_sterne_heck => 'Heck';

  @override
  String get handgriff_sterne_backbord => 'Backbord';

  @override
  String get handgriff_sterne_steuerbord => 'Steuerbord';

  @override
  String get handgriff_sterne_nord => 'N';

  @override
  String get handgriff_sterne_ost => 'O';

  @override
  String get handgriff_sterne_sued => 'S';

  @override
  String get handgriff_sterne_west => 'W';

  @override
  String get handgriff_blicke_hilfe => 'Folge jedem Blick mit dem Faden.';

  @override
  String handgriff_blicke_hilfe_faden(String name) {
    return '$name: Zieh das Knäuel, bis der Faden durch die Pupille geht.';
  }

  @override
  String get handgriff_blicke_hilfe_treffen =>
      'Alle Fäden hängen. Tipp dorthin, wo sie sich treffen.';

  @override
  String get handgriff_blicke_hilfe_rolle =>
      'Zieh die Leinwand nach unten auf.';

  @override
  String get handgriff_blicke_hilfe_anlegen =>
      'Schieb den Streifen an den rechten Rand des Bildes.';

  @override
  String get handgriff_blicke_vorbei => 'Der Faden geht an der Pupille vorbei.';

  @override
  String get handgriff_blicke_daneben =>
      'Hier kreuzen sich nur zwei oder drei. Such die Stelle, durch die fast alle laufen.';

  @override
  String handgriff_blicke_tipp_faden(String name) {
    return 'So schaut $name wirklich.';
  }

  @override
  String get handgriff_blicke_tipp_treffen =>
      'Neben dem Rahmen, fast auf Höhe der Wiese.';

  @override
  String handgriff_blicke_stand(int n, int alle) {
    return '$n von $alle';
  }

  @override
  String handgriff_blicke_ansage(String name, int grad) {
    return 'Ein Auge aus der Nähe: $name. Der Faden zeigt auf $grad Grad.';
  }

  @override
  String get handgriff_gebote_hilfe =>
      'Wer bietet, hebt etwas und schaut dabei den Hammer an. Tipp auf diese Person.';

  @override
  String get handgriff_gebote_ruf_eins => 'Zum Ersten!';

  @override
  String get handgriff_gebote_ruf_zwei => 'Zum Zweiten!';

  @override
  String get handgriff_gebote_ruf_drei => 'Zum Dritten?';

  @override
  String get handgriff_gebote_niemand =>
      'Das ging zu schnell. Noch einmal von vorn.';

  @override
  String handgriff_gebote_falsch(String name) {
    return 'Das war kein Gebot. $name hat etwas anderes gemacht.';
  }

  @override
  String get handgriff_gebote_rahmen => 'Der Rahmen des Bildes';

  @override
  String get handgriff_gebote_tipp_blick =>
      'Wer im Schatten sitzt, schaut nicht her. Achte auf die Augen, während die Hand oben ist.';

  @override
  String get handgriff_gebote_tipp_bild =>
      'Im Saal schaut niemand her. Sieh dich dort um, wo keiner sitzt.';

  @override
  String handgriff_gebote_stand(int n, int alle) {
    return '$n von $alle';
  }

  @override
  String handgriff_gebote_ansage(String name, String geste, String blick) {
    String _temp0 = intl.Intl.selectLogic(geste, {
      'karte': 'hebt eine Karte',
      'nase': 'reibt sich die Nase',
      'winken': 'winkt',
      'faecher': 'fächelt',
      'buch': 'hebt ein Buch',
      'strecken': 'streckt sich',
      'niesen': 'niest',
      'finger': 'ein weißer Finger hebt sich',
      'other': 'sitzt still',
    });
    String _temp1 = intl.Intl.selectLogic(blick, {
      'ja': 'Blick zum Hammer',
      'other': 'Blick zur Seite',
    });
    return '$name: $_temp0, $_temp1.';
  }

  @override
  String get handgriff_magnet_hilfe =>
      'Lass den Magneten hinunter und zieh langsam wieder hoch.';

  @override
  String get handgriff_magnet_hilfe_suchen =>
      'Führ den Magneten langsam über den Grund.';

  @override
  String get handgriff_magnet_hilfe_hoch =>
      'Etwas hängt daran. Zieh es nach oben, aber nicht zu schnell.';

  @override
  String get handgriff_magnet_ab =>
      'Zu schnell. Es ist wieder hinuntergefallen.';

  @override
  String get handgriff_magnet_tipp_wo => 'Dort unten blinkt etwas.';

  @override
  String get handgriff_magnet_tipp_langsam =>
      'Der Magnet hängt richtig. Jetzt ganz ruhig nach oben.';

  @override
  String handgriff_magnet_stand(int n, int alle) {
    return '$n von $alle geangelt';
  }

  @override
  String handgriff_magnet_ansage(String tief, String seite, String haengt) {
    String _temp0 = intl.Intl.selectLogic(tief, {
      'oben': 'knapp unter der Oberfläche',
      'mitte': 'auf halber Tiefe',
      'other': 'am Grund',
    });
    String _temp1 = intl.Intl.selectLogic(seite, {
      'links': 'links',
      'rechts': 'rechts',
      'other': 'in der Mitte',
    });
    String _temp2 = intl.Intl.selectLogic(haengt, {
      'ja': ' Etwas hängt daran.',
      'other': '',
    });
    return 'Magnet $_temp0, $_temp1.$_temp2';
  }

  @override
  String get handgriff_klopfen_hilfe_hoeren =>
      'Da klopft jemand. Du schreibst jeden Schlag mit.';

  @override
  String get handgriff_klopfen_hilfe_lesen =>
      'Erst die Reihe, dann die Spalte. Tippe den Buchstaben an.';

  @override
  String get handgriff_klopfen_hilfe_waehlen => 'Was klopfst du zurück?';

  @override
  String handgriff_klopfen_hilfe_reihe(String b) {
    return 'Tippe an den Fels: In welcher Reihe steht $b?';
  }

  @override
  String handgriff_klopfen_hilfe_spalte(String b) {
    return 'Und jetzt die Spalte: Wo in der Reihe steht $b?';
  }

  @override
  String get handgriff_klopfen_andersherum =>
      'Der ist es nicht. Zähl noch einmal: erst nach unten, dann nach rechts.';

  @override
  String handgriff_klopfen_verzaehlt(String b) {
    return 'Das war kein $b. Drüben klopft jemand ungeduldig. Noch einmal.';
  }

  @override
  String get handgriff_klopfen_tipp_lesen => 'Dieser hier.';

  @override
  String get handgriff_klopfen_tipp_klopfen =>
      'Hier steht er. Zähl von oben, dann von links.';

  @override
  String get handgriff_klopfen_nochmal => 'Noch einmal hören';

  @override
  String get handgriff_klopfen_reihe_fertig => 'Reihe fertig';

  @override
  String get handgriff_klopfen_spalte_fertig => 'Spalte fertig';

  @override
  String handgriff_klopfen_stand(int n, int alle) {
    return '$n von $alle';
  }

  @override
  String handgriff_klopfen_ansage(int reihe, int spalte) {
    return 'Von drüben: Reihe $reihe, Spalte $spalte.';
  }

  @override
  String get handgriff_klopfen_fels => 'Der Fels. Tippe, um zu klopfen.';

  @override
  String get handgriff_fernrohr_hilfe =>
      'Schieb das Rohr über das Bild und stell scharf.';

  @override
  String handgriff_fernrohr_stand(int n, int alle) {
    return '$n von $alle';
  }

  @override
  String get handgriff_fernrohr_schaerfe => 'Schärfe';

  @override
  String get handgriff_fernrohr_links => 'Weiter links.';

  @override
  String get handgriff_fernrohr_rechts => 'Weiter rechts.';

  @override
  String get handgriff_fernrohr_hoch => 'Weiter oben.';

  @override
  String get handgriff_fernrohr_runter => 'Weiter unten.';

  @override
  String get handgriff_fernrohr_ferner =>
      'Hier ist etwas, aber weiter weg. Stell die Ferne scharf.';

  @override
  String get handgriff_fernrohr_naeher =>
      'Hier ist etwas, aber näher. Stell die Nähe scharf.';

  @override
  String get handgriff_stille_hilfe =>
      'Tu nichts. Drück nichts an. Schau nur hin.';

  @override
  String get handgriff_stille_schreck =>
      'Er macht sich klein und geht einen Schritt zurück.';

  @override
  String get handgriff_stille_schreck_bank =>
      'Er macht sich klein und rückt wieder ein Stück weg.';

  @override
  String get handgriff_daneben_hilfe =>
      'Wo du hinsiehst, ist nichts. Sieh an den Kindern vorbei und tippe dann das richtige an.';

  @override
  String get handgriff_daneben_tipp =>
      'Dort sitzt es. Sieh nicht hin, sieh daneben.';

  @override
  String get handgriff_daneben_falsch =>
      '„Ich bin das nicht“, sagt jemand sehr höflich.';

  @override
  String get handgriff_kuh_hilfe =>
      'Geh dorthin, wo du jemanden hörst, und greif zu.';

  @override
  String get handgriff_kuh_wer =>
      'Wen hast du am Ärmel? Horch, fühl nach und sag den Namen.';

  @override
  String get handgriff_kuh_horchen => 'Horchen';

  @override
  String get handgriff_kuh_hand => 'Hand';

  @override
  String get handgriff_kuh_aermel => 'Ärmel';

  @override
  String get handgriff_kuh_stoss =>
      'Kalt, rund und sehr geduldig. Das war eine Säule oder eine Wand.';

  @override
  String get handgriff_kuh_huch => 'Huch!';

  @override
  String get handgriff_kuh_falsch =>
      '„Falsch!“, ruft jemand und ist schon wieder weg.';

  @override
  String get handgriff_kuh_tipp =>
      'Ganz in deiner Nähe hält jemand die Luft an und rührt sich nicht mehr.';

  @override
  String get handgriff_kuh_tipp_tasten =>
      'Du horchst und fühlst noch einmal in aller Ruhe.';

  @override
  String handgriff_kuh_tipp_name(String name) {
    return '$name kann es nicht sein.';
  }

  @override
  String handgriff_kuh_tipp_nur(String name) {
    return 'Es bleibt nur ein Name übrig: $name.';
  }

  @override
  String handgriff_kuh_ansage(String ruf, String wo) {
    String _temp0 = intl.Intl.selectLogic(wo, {
      'links': 'Links von dir.',
      'rechts': 'Rechts von dir.',
      'vorn': 'Vor dir.',
      'other': 'Hinter dir.',
    });
    return 'Du hörst: $ruf. $_temp0';
  }

  @override
  String get handgriff_kerze_hilfe =>
      'Nimm das Streichholz und zieh es schnell über die Schachtel.';

  @override
  String get handgriff_kerze_holz =>
      'Jetzt hinüber zu einer Wunderkerze. Halt die Flamme daran, bis sie sprüht.';

  @override
  String get handgriff_kerze_weiter =>
      'Nimm eine brennende Wunderkerze und halt sie an die daneben.';

  @override
  String get handgriff_kerze_weit =>
      'Da steht noch niemand mit Licht daneben. Fang bei den Nachbarn an.';

  @override
  String get handgriff_kerze_wind => 'Eine Böe. Warte, bis sie vorbei ist.';

  @override
  String handgriff_kerze_stand(int n, int alle) {
    return '$n von $alle';
  }

  @override
  String get handgriff_takt_hilfe =>
      'Klopf auf den Tisch, wenn der Ring die Glocke erreicht. Einmal je Sekunde.';

  @override
  String get handgriff_takt_frueh => 'Ein bisschen zu früh. Hör auf die Uhr.';

  @override
  String get handgriff_takt_spaet => 'Ein bisschen zu spät. Hör auf die Uhr.';

  @override
  String get handgriff_takt_tipp =>
      'Beim nächsten Tick geht es von allein. Danach wieder du.';

  @override
  String handgriff_takt_stand(int n, int alle) {
    return '$n von $alle';
  }

  @override
  String get handgriff_schleifen_hilfe =>
      'Tritt ein paarmal auf das Pedal, bis der Stein läuft.';

  @override
  String get handgriff_schleifen_schere =>
      'Jetzt drück die Schere auf den Stein und zieh sie der Länge nach darüber.';

  @override
  String get handgriff_schleifen_langsam =>
      'Der Stein ist müde. Tritt noch einmal auf das Pedal.';

  @override
  String get handgriff_schleifen_tipp =>
      'Dort, wo es blitzt, ist sie noch scharf.';

  @override
  String get handgriff_vermittlung_hilfe =>
      'Tippe auf ein Lämpchen, das blinkt, und hör hinein.';

  @override
  String get handgriff_vermittlung_stecken =>
      'Jetzt nimm die Schnur und steck sie unten in den richtigen Anschluss.';

  @override
  String get handgriff_vermittlung_kurbel =>
      'Dreh die Kurbel, immer rechtsherum.';

  @override
  String get handgriff_regler_hilfe =>
      'Schieb den Regler ganz rechts langsam nach oben.';

  @override
  String get handgriff_regler_pfeift =>
      'Zu weit! Es pfeift. Zieh ein Stück zurück.';

  @override
  String get handgriff_regler_nochmal =>
      'Die Nadel stand nicht im Grünen. Noch einmal, in aller Ruhe.';

  @override
  String get handgriff_regler_tipp =>
      'Bis zur Mitte, und dann ruhig halten. Die Nadel soll im Grünen bleiben.';

  @override
  String get handgriff_waehlen_hilfe =>
      'Finger ins Loch, drehen bis zum Anschlag, loslassen.';

  @override
  String get handgriff_waehlen_anschlag =>
      'Ganz bis zum Anschlag drehen, sonst zählt es nicht.';

  @override
  String get handgriff_waehlen_falsch =>
      'Falsch verbunden. Lies den Zettel noch einmal.';

  @override
  String get handgriff_einschenken_hilfe =>
      'Halt die Kanne fest und zieh nach unten, dann neigt sie sich. Schenk jede Tasse bis zum Strich ein.';

  @override
  String get handgriff_einschenken_daneben =>
      'Das ging daneben. Gut, dass ein Lappen daliegt.';

  @override
  String get handgriff_einschenken_voll =>
      'Zu voll! Tipp die Tasse an und trink einen Schluck ab.';

  @override
  String get handgriff_einschenken_tipp =>
      'Bis zum hellen Strich, und dann rechtzeitig loslassen.';

  @override
  String get handgriff_zwinkern_hilfe =>
      'Tipp, um zu blinzeln. Nur nicht, solange das rote Licht brennt.';

  @override
  String get handgriff_zwinkern_schnitt =>
      'Schnitt! Die Leiche hat geblinzelt. Alles noch einmal.';

  @override
  String get handgriff_zwinkern_tipp =>
      'Blinzle ganz zum Schluss, beim dritten Lämpchen.';

  @override
  String get handgriff_wandschrift_hilfe =>
      'Zieh die Laterne über die Wand. Tipp an, was du suchst.';

  @override
  String get handgriff_wandschrift_staub =>
      'Da liegt Staub darüber. Wisch ihn weg.';

  @override
  String get handgriff_wandschrift_falsch =>
      'Das ist es nicht. Sieh genau hin.';

  @override
  String get handgriff_wandschrift_tipp => 'Hier ungefähr. Sieh genau hin.';

  @override
  String handgriff_wandschrift_stand(int n, int alle) {
    return '$n von $alle';
  }

  @override
  String get handgriff_zwerge_hilfe =>
      'Tipp den Zwerg an, zu dem das Schild passt. Tipp auf das Schild für das nächste.';

  @override
  String get handgriff_zwerge_falsch =>
      'Das ist nicht seins. Er lächelt trotzdem.';

  @override
  String get handgriff_trocknen_hilfe =>
      'Zieh am Hut, um ihn zu drehen. Dunkle Seiten sind noch nass.';

  @override
  String get handgriff_trocknen_brenzlig =>
      'Es riecht angebrannt. Schnell weiterdrehen!';

  @override
  String get handgriff_trocknen_tipp =>
      'Die nasseste Seite zum Feuer. Nicht zu lange warten, und nicht kreiseln.';

  @override
  String get handgriff_tragen_hilfe =>
      'Zieh nach links oder rechts, um das Brett zu kippen. Die Torte rutscht dorthin.';

  @override
  String get handgriff_tragen_rutscht =>
      'Halt! Sie rutscht. Alle bleiben stehen.';

  @override
  String get handgriff_tragen_tipp =>
      'Einen Augenblick hält der andere mit. Kleine Bewegungen, und früh.';

  @override
  String get handgriff_kurve_hilfe =>
      'Zieh das Papier nach oben, dann läuft die Nacht zurück. Tippe auf die Stelle, die auf dem Zettel steht.';

  @override
  String get handgriff_kurve_anders =>
      'Hier ist auch etwas passiert. Aber nicht das.';

  @override
  String get handgriff_sicherungen_hilfe =>
      'Tippe auf einen Schalter und sieh auf die Nadel. Im orangen Feld wird die Sicherung heiß.';

  @override
  String get handgriff_sicherungen_knall =>
      'Es knallt. Dreh eine neue Sicherung hinein.';

  @override
  String get handgriff_sicherungen_drehen =>
      'Zieh im Kreis um die Sicherung. Erst die alte hinaus, dann die neue hinein.';

  @override
  String get handgriff_taschenuhr_hilfe =>
      'Greif nach dem, was zuerst drankommt. Dann ziehen, hebeln oder im Kreis drehen, immer gegen den Uhrzeiger.';

  @override
  String get handgriff_taschenuhr_zufrueh =>
      'Noch nicht. Etwas anderes kommt vorher.';

  @override
  String get handgriff_taschenuhr_eile => 'Langsamer. Klick für Klick.';

  @override
  String get handgriff_kochen_hilfe =>
      'Nimm, was als Erstes hineingehört, und bring es zum Topf. Antippen geht auch.';

  @override
  String get handgriff_kochen_schneiden =>
      'Zieh das Messer nach unten, Schnitt für Schnitt.';

  @override
  String get handgriff_kochen_ruehren => 'Rühr im Kreis. Nicht zu schnell.';

  @override
  String get handgriff_kochen_kneten =>
      'Drück den Teig mit langen Strichen weg, immer in eine andere Richtung.';

  @override
  String get handgriff_kochen_formen =>
      'Leg die Fladen nebeneinander auf die heiße Platte.';

  @override
  String get handgriff_kochen_spaeter => 'Das kommt später.';

  @override
  String get handgriff_kochen_erst => 'Erst umrühren.';

  @override
  String get handgriff_kochen_erst_kneten => 'Erst kneten.';

  @override
  String get handgriff_kochen_eile => 'Langsamer. Es spritzt.';

  @override
  String get handgriff_kochen_brennt => 'Rühren! Es setzt an.';

  @override
  String get handgriff_kochen_weint =>
      'Du siehst nichts mehr. Warte, bis die Tränen getrocknet sind.';

  @override
  String get handgriff_kochen_nachsehen => 'Nicht nachsehen.';

  @override
  String handgriff_kochen_naechstes(String was) {
    return 'Als Nächstes: $was.';
  }

  @override
  String get handgriff_maschine_hilfe =>
      'Greif ein Teil und bewege es, wie es sich bewegen lässt. Antippen geht auch.';

  @override
  String get handgriff_maschine_spaeter =>
      'Noch nicht. Etwas anderes kommt vorher.';

  @override
  String get handgriff_maschine_eile => 'Langsam. Das Ding ist älter als du.';

  @override
  String get handgriff_maschine_laeuten => 'Eins nach dem anderen.';

  @override
  String get handgriff_maschine_lahm => 'Mehr Schwung, und nicht loslassen.';

  @override
  String get handgriff_maschine_ungeduld =>
      'Finger weg. Jetzt heißt es warten.';

  @override
  String get handgriff_maschine_zukurz => 'Zu früh. Es hängt noch in der Luft.';

  @override
  String get handgriff_maschine_zuweit =>
      'Zu spät. Es stößt an und federt zurück.';

  @override
  String get handgriff_chemie_hilfe =>
      'Nimm etwas vom Tisch und halte es dorthin, wo es gebraucht wird. Antippen geht auch.';

  @override
  String get handgriff_chemie_spaeter =>
      'Noch nicht. Etwas anderes kommt vorher.';

  @override
  String get handgriff_chemie_warm => 'Warm genug. Stell das Glas zurück.';

  @override
  String get handgriff_chemie_einer =>
      'Einer. Weg mit der Flasche, bevor der zweite fällt.';

  @override
  String get handgriff_chemie_nass => 'Nass genug. Zieh das Papier heraus.';

  @override
  String get handgriff_chemie_brodelt => 'Es kocht fast über. Halte es höher.';

  @override
  String get handgriff_chemie_zuviel =>
      'Das war einer zu viel. Noch einmal von vorn.';

  @override
  String get handgriff_chemie_eile => 'Zu schnell. Zähl langsamer.';

  @override
  String get handgriff_tasten_hilfe =>
      'Leg den Daumen auf die Uhr und fahr langsam darüber. Dann stell die Uhr im Kopf danach.';

  @override
  String get handgriff_tasten_hastig =>
      'Vorsicht, die Zeiger liegen offen! Langsam tasten, nicht wischen.';

  @override
  String get handgriff_tasten_falsch =>
      'Das passt noch nicht. Fühl noch einmal nach.';

  @override
  String get handgriff_tasten_falsch_kurz =>
      'Der lange Zeiger stimmt. Fühl den kurzen, dicken noch einmal.';

  @override
  String get handgriff_tasten_falsch_lang =>
      'Der kurze Zeiger stimmt fast. Fühl den langen, dünnen noch einmal.';

  @override
  String get handgriff_tasten_tipp_oben =>
      'Zwei Punkte nebeneinander: Dort ist die Zwölf.';

  @override
  String get handgriff_tasten_tipp_lang =>
      'Der lange, dünne Zeiger zeigt die Minuten.';

  @override
  String get handgriff_tasten_tipp_kurz =>
      'Der kurze, dicke Zeiger zeigt die Stunde. Liegt er zwischen zweien, gilt die frühere.';

  @override
  String get handgriff_tasten_frueher => 'Früher';

  @override
  String get handgriff_tasten_spaeter => 'Später';

  @override
  String get handgriff_tasten_pruefen => 'So spät ist es';

  @override
  String get handgriff_waage_hilfe =>
      'Leg eine Rolle auf die Waage. Dann schieb die beiden Gewichte, bis der Balken gerade steht.';

  @override
  String get handgriff_waage_falsch =>
      'Die ist ehrlich. Rechne ab, wer noch auf der Waage ist.';

  @override
  String get handgriff_waage_urteil => 'Die hier lügt';

  @override
  String get handgriff_waage_buch => 'Buch';

  @override
  String get handgriff_waage_waage => 'Waage';

  @override
  String get handgriff_waage_tipp_rolle => 'Leg diese Rolle auf die Waage.';

  @override
  String get handgriff_waage_tipp_gewicht =>
      'So steht der Balken gerade. Oben sind die Zehner, unten die Einer.';

  @override
  String get handgriff_waage_tipp_luegt =>
      'Bei dieser Rolle ist der Unterschied größer als bei allen anderen.';

  @override
  String get handgriff_bilder_hilfe =>
      'Tippe ein Bild an, um es genau anzusehen. Dann zieh es an seinen Platz.';

  @override
  String get handgriff_bilder_pruefen => 'So war es';

  @override
  String handgriff_bilder_falsch(int zahl) {
    return 'Noch nicht. Schon am richtigen Platz: $zahl.';
  }

  @override
  String handgriff_bilder_tipp(int platz) {
    return 'Dieses Bild gehört auf Platz $platz.';
  }

  @override
  String get handgriff_bilder_tipp_fertig =>
      'Schau sie noch einmal in Ruhe durch. Es stimmt alles.';

  @override
  String get handgriff_faust_auftrag => 'Zieh an jedem Ding einmal.';

  @override
  String get handgriff_faust_hilfe =>
      'Zieh ein Ding vom Tuch zur Hand hinüber, und dann zieh kräftig daran.';

  @override
  String get handgriff_faust_zieh =>
      'Jetzt halte das andere Ende fest und zieh.';

  @override
  String get handgriff_faust_reisst => 'Zu doll. Ziehen, nicht reißen.';

  @override
  String get handgriff_faust_falsch => 'Kopfschütteln. Das war es nicht.';

  @override
  String get handgriff_faust_nochmal =>
      'Welches Ding war es? Gib es noch einmal in die Hand.';

  @override
  String get handgriff_faust_kampf =>
      'Da zieht jemand zurück! Halte den Knoten zwischen den Strichen.';

  @override
  String get handgriff_faust_entgleitet =>
      'Weg ist es. Halte es fester und zieh gleich noch einmal.';

  @override
  String get handgriff_faust_kippt =>
      'Beinahe wäre jemand vom Stuhl gefallen. Nur halten, nicht umreißen.';

  @override
  String get handgriff_faust_tipp_probier =>
      'Nimm eins, das noch niemand in der Hand hatte.';

  @override
  String get handgriff_faust_tipp_weniger =>
      'Dieses war es bestimmt nicht. Eins weniger.';

  @override
  String get handgriff_faust_tipp_dies => 'Jetzt ist nur noch eins übrig.';

  @override
  String get handgriff_faust_tipp_zieh =>
      'Halte das lose Ende fest und zieh es langsam von der Hand weg, bis es spannt.';

  @override
  String get handgriff_faust_tipp_halte =>
      'Lehnt sich da jemand zurück, dann zieh fester. Wird es locker, gib nach.';

  @override
  String get handgriff_dunkelgang_gehen =>
      'Links, rechts. Tippe immer auf den Fuß, der dran ist.';

  @override
  String get handgriff_dunkelgang_klappe => 'Schieb die Klappe nach oben.';

  @override
  String get handgriff_dunkelgang_still => 'Bleib ganz still stehen.';

  @override
  String get handgriff_dunkelgang_fangen => 'Fang dich mit dem rechten Fuß.';

  @override
  String get handgriff_dunkelgang_drehen => 'Dreh dich, bis du etwas siehst.';

  @override
  String get handgriff_dunkelgang_weiter => 'Geh auf das Licht zu.';

  @override
  String get handgriff_dunkelgang_los => 'Zieh dich los.';

  @override
  String get handgriff_dunkelgang_greifen =>
      'Such mit der Hand nach einem Halt.';

  @override
  String get handgriff_dunkelgang_bund => 'Zieh den Bund vom Haken.';

  @override
  String get handgriff_dunkelgang_lauf => 'Lauf.';

  @override
  String get handgriff_dunkelgang_brot => 'Versteck die Schlüssel.';

  @override
  String get handgriff_dunkelgang_hand => 'Halt die Hand fest.';

  @override
  String get handgriff_dunkelgang_tipp =>
      'Hier kannst du nichts falsch machen. Geh einfach mit.';

  @override
  String get handgriff_diktat_auftrag =>
      'Such den nächsten Satz aus und diktiere ihn.';

  @override
  String get handgriff_diktat_hilfe =>
      'Such den nächsten Satz aus. Tippe für jedes Stück, sobald der Stift ruht.';

  @override
  String get handgriff_diktat_sag =>
      'Tippe und sprich weiter, sobald der Stift ruht.';

  @override
  String get handgriff_diktat_pruefe =>
      'Ein Wort stimmt nicht. Tippe es auf dem Blatt an.';

  @override
  String get handgriff_diktat_frueh => 'Da fehlt vorher noch etwas.';

  @override
  String get handgriff_diktat_schnell => 'Langsam. Ich schreibe noch.';

  @override
  String get handgriff_diktat_halb => 'Punkt? Oder kommt da noch etwas?';

  @override
  String get handgriff_diktat_stimmt => 'Das steht richtig da.';

  @override
  String get handgriff_diktat_offen => 'Da stimmt noch ein Wort nicht.';

  @override
  String get handgriff_diktat_tipp_satz => 'Dieser Satz kommt als Nächstes.';

  @override
  String get handgriff_diktat_tipp_wort => 'Dieses Wort hat niemand gesagt.';

  @override
  String get handgriff_diktat_tipp_selbst =>
      'Du sprichst, und der Stift kommt mit.';

  @override
  String get handgriff_dienst_auftrag =>
      'Sieh auf die Uhr. Welche Zeile gehört hierher?';

  @override
  String get handgriff_dienst_hilfe =>
      'Such die Zeile, die zur Uhrzeit passt, und tu, was darin steht.';

  @override
  String get handgriff_dienst_frueh => 'Um diese Zeit war etwas anderes dran.';

  @override
  String get handgriff_dienst_nie => 'Das bleibt liegen.';

  @override
  String get handgriff_dienst_klirrt =>
      'Es hat geklirrt. Warte einen Moment, dann geh langsamer.';

  @override
  String get handgriff_dienst_tragen =>
      'Nimm es in die Hand und bring es hinüber.';

  @override
  String get handgriff_dienst_leise => 'Langsam, damit nichts klirrt.';

  @override
  String get handgriff_dienst_reiben => 'Reib, bis es glänzt.';

  @override
  String get handgriff_dienst_schuetteln => 'Tippe, bis es wieder rund ist.';

  @override
  String get handgriff_dienst_klopfen => 'Tippe an die Tür.';

  @override
  String get handgriff_dienst_giessen => 'Halte gedrückt und gieß ein.';

  @override
  String get handgriff_dienst_warten => 'Halte gedrückt und bleib still.';

  @override
  String get handgriff_dienst_lampen => 'Führ die Kerze zu den Lampen.';

  @override
  String get handgriff_dienst_tipp_zeile => 'Diese Zeile ist jetzt dran.';

  @override
  String get handgriff_dienst_tipp_tun => 'Die Hände wissen, was sie tun.';

  @override
  String get handgriff_souffleur_auftrag =>
      'Flüstere den Satz, der zu dem passt, was gespielt wird.';

  @override
  String get handgriff_souffleur_hilfe =>
      'Nimm eine Karte und zieh dein Flüstern bis zum Ohr auf der Bühne.';

  @override
  String get handgriff_souffleur_falsch =>
      'Dieser Satz kommt an einer anderen Stelle.';

  @override
  String get handgriff_souffleur_psst => 'Pst. Hier fehlt kein Satz.';

  @override
  String get handgriff_souffleur_tipp_karte =>
      'Diese Karte passt. Halte sie fest und zieh das Flüstern bis zum Ohr.';

  @override
  String get handgriff_souffleur_tipp_selbst => 'Hör zu, so klingt es.';

  @override
  String get handgriff_souffleur_tipp_pause =>
      'Gerade fehlt nichts. Bleib einfach still.';

  @override
  String get handgriff_comic_hilfe =>
      'Sieh dir die losen Bilder an. Welches kommt zuerst?';

  @override
  String get handgriff_comic_kleben => 'Einkleben';

  @override
  String get handgriff_comic_frueh =>
      'Das kommt noch nicht. Davor ist etwas anderes passiert.';

  @override
  String get handgriff_comic_fuehren => 'Fahr mit der Hand dem Punkt nach.';

  @override
  String get handgriff_comic_leise => 'Zieh ganz langsam, sonst quietscht es.';

  @override
  String get handgriff_comic_tippen => 'Tippe, bis das Bild fertig ist.';

  @override
  String get handgriff_comic_reiben => 'Reib hin und her.';

  @override
  String get handgriff_comic_halten => 'Drück auf das Bild und halte fest.';

  @override
  String get handgriff_comic_quietscht => 'Es quietscht. Noch langsamer.';

  @override
  String get handgriff_comic_tipp_wahl => 'Dieses Bild ist als Nächstes dran.';

  @override
  String get handgriff_comic_tipp_spiel =>
      'Lehn dich zurück. Dieses Bild spielt sich selbst.';

  @override
  String get handgriff_knuell_hilfe =>
      'Nimm eins der Knäuel und zieh es langsam auseinander.';

  @override
  String get handgriff_knuell_riss =>
      'Ratsch. Zum Glück gibt es Klebeband. Zieh langsamer.';

  @override
  String get handgriff_knuell_gegen =>
      'So schiebst du die Falten nur zusammen. Streich von der Mitte zum Rand.';

  @override
  String get handgriff_knuell_lies => 'Welcher Satz stimmt? Tipp ihn an.';

  @override
  String get handgriff_knuell_ordne =>
      'Alle Sätze sind da. Zieh sie in die Reihenfolge, in der man sie sagen kann.';

  @override
  String get handgriff_knuell_vorlesen => 'Vorlesen';

  @override
  String get handgriff_knuell_stockt =>
      'Hier stockt es. Dieser Satz kommt zu früh.';

  @override
  String get handgriff_knuell_tipp_ziehen =>
      'Zieh das Papier von der Mitte nach außen, und zwar langsam.';

  @override
  String get handgriff_knuell_tipp_glaetten =>
      'Streich mit der Hand von der Mitte zum Rand, bis man alles lesen kann.';

  @override
  String get handgriff_knuell_tipp_lesen =>
      'Der richtige Satz lässt nichts weg und schiebt es auf niemanden.';

  @override
  String get handgriff_knuell_tipp_ordnen =>
      'Ein Satz liegt jetzt richtig. Lies es dir einmal laut vor.';

  @override
  String get handgriff_blitz_hilfe =>
      'Im Dunkeln siehst du nur, was der Blitz zeigt. Tippe, sobald die Tür aufgeht.';

  @override
  String get handgriff_blitz_los => 'Licht aus';

  @override
  String get handgriff_blitz_laedt => 'Der Blitz lädt noch.';

  @override
  String handgriff_blitz_frueh(String name) {
    return 'Zu früh. $name blinzelt. Warte, bis die Tür aufgeht.';
  }

  @override
  String get handgriff_blitz_leer => 'Nur Dunkelheit, gut belichtet.';

  @override
  String handgriff_blitz_nochmal(int zahl) {
    String _temp0 = intl.Intl.pluralLogic(
      zahl,
      locale: localeName,
      other:
          'Es fehlen noch $zahl Bilder. Alles auf Anfang, diesmal langsamer.',
      one: 'Ein Bild fehlt noch. Alles auf Anfang, diesmal langsamer.',
    );
    return '$_temp0';
  }

  @override
  String get handgriff_blitz_tipp_los => 'Erst muss es dunkel sein.';

  @override
  String get handgriff_blitz_tipp =>
      'Achte auf den Lichtspalt. Ab jetzt zeigt dir ein Ring, wann die Tür aufgeht.';

  @override
  String get handgriff_blitz_tipp_selbst =>
      'Bei der nächsten Tür drückt jemand für dich ab.';

  @override
  String get handgriff_kette_hilfe =>
      'Tippe alle einmal an, dann sagen sie, wo sie hinwollen. Zum Umstellen ziehen.';

  @override
  String get handgriff_kette_anpacken => 'Anpacken';

  @override
  String get handgriff_kette_dunkel => 'Licht aus';

  @override
  String handgriff_kette_falsch(int platz) {
    return 'An Stelle $platz greift jemand ins Leere.';
  }

  @override
  String get handgriff_kette_tipp_frag =>
      'Über manchen Köpfen sind noch drei Punkte. Frag die zuerst.';

  @override
  String get handgriff_kette_tipp_figur =>
      'Über manchen Figuren sind noch drei Punkte. Tippe die zuerst an.';

  @override
  String handgriff_kette_tipp(int platz, String name) {
    return 'An Stelle $platz gehört: $name.';
  }

  @override
  String get handgriff_kette_tipp_fertig => 'So passt es. Jetzt alle zusammen.';

  @override
  String get handgriff_kasse_auftrag => 'Vergleiche jede Rinne mit dem Zettel.';

  @override
  String get handgriff_kasse_hilfe =>
      'Tippe ein Häufchen an und wisch die Münzen in ihre Rinnen.';

  @override
  String handgriff_kasse_stand(int nummer, int von) {
    return '$nummer von $von gezählt';
  }

  @override
  String get handgriff_kasse_vergleiche =>
      'Passt jede Rinne zur Zahl auf dem Zettel? Wenn nicht, tippe die falsche Rinne an.';

  @override
  String get handgriff_kasse_stimmt => 'Alles stimmt';

  @override
  String get handgriff_kasse_gut => 'Auf den Cent genau.';

  @override
  String handgriff_kasse_zuwenig(String wert) {
    return 'Hier fehlt etwas: $wert.';
  }

  @override
  String handgriff_kasse_zuviel(String wert) {
    return 'Hier ist etwas zu viel: $wert.';
  }

  @override
  String handgriff_kasse_cent(String menge) {
    return '$menge Cent';
  }

  @override
  String get handgriff_kasse_falsch =>
      'Eine Rinne passt nicht zum Zettel. Zähl lieber noch einmal.';

  @override
  String handgriff_kasse_rinne_stimmt(String wert) {
    return 'Diese Rinne stimmt: $wert. Zähl noch einmal nach.';
  }

  @override
  String get handgriff_kasse_gang =>
      'Tippe jemanden an und hör auf die Schritte.';

  @override
  String get handgriff_kasse_schuh => 'Schuh zeigen';

  @override
  String get handgriff_kasse_sauber => 'Unter diesem Schuh klebt kein Geld.';

  @override
  String get handgriff_kasse_klebt => 'Da klebt sie! Zieh fest daran.';

  @override
  String get handgriff_kasse_tipp_haufen =>
      'Dieses Häufchen ist noch nicht gezählt.';

  @override
  String get handgriff_kasse_tipp_wische =>
      'Wisch quer über die Münzen, dann springen sie in ihre Rinnen.';

  @override
  String get handgriff_kasse_tipp_vergleiche =>
      'Jetzt steht an jeder Rinne, wie viele es sind. Vergleiche sie mit dem Zettel.';

  @override
  String get handgriff_kasse_tipp_rinne =>
      'Sieh dir diese Rinne an. Tippe sie an.';

  @override
  String get handgriff_kasse_tipp_stimmt => 'Hier passt jede Rinne zum Zettel.';

  @override
  String get handgriff_kasse_tipp_hoer =>
      'Lass erst einmal alle ein paar Schritte gehen.';

  @override
  String get handgriff_kasse_tipp_person =>
      'Dieses Geräusch kommt vom Schuh. Bei den anderen kommt es woandersher.';

  @override
  String get handgriff_kasse_tipp_zieh =>
      'Halte die Münze fest und zieh sie weit weg.';

  @override
  String get handgriff_pantomime_auftrag =>
      'Errate, was hier jemand ohne Worte zeigt.';

  @override
  String get handgriff_pantomime_hilfe =>
      'Schau genau hin und halte dann die passende Karte hoch. Die Schilder am Tisch zeigen eine Geste noch einmal.';

  @override
  String get handgriff_pantomime_ruhe => 'Bitte Ruhe';

  @override
  String handgriff_pantomime_stand(int nummer, int von) {
    return '$nummer von $von';
  }

  @override
  String get handgriff_pantomime_falsch =>
      'Energisches Kopfschütteln. Das ist es überhaupt nicht.';

  @override
  String get handgriff_pantomime_knapp =>
      'Eine flache Hand wackelt. Ein Teil stimmt, aber eben nicht alles.';

  @override
  String get handgriff_pantomime_tipp_geste =>
      'Achte vor allem auf diese Geste.';

  @override
  String get handgriff_pantomime_tipp_weniger =>
      'Diese Karten passen am wenigsten. Leg sie weg.';

  @override
  String get handgriff_pantomime_tipp_karte => 'Halte diese Karte hoch.';

  @override
  String get handgriff_toene_hilfe =>
      'Tippe ein Geräusch an, um es zu hören. Dann zieh es an seinen Platz.';

  @override
  String get handgriff_toene_vorspiel =>
      'Hör genau zu. Gleich liegt alles durcheinander.';

  @override
  String get handgriff_toene_abspielen => 'Abspielen';

  @override
  String handgriff_toene_falsch(int zahl) {
    String _temp0 = intl.Intl.pluralLogic(
      zahl,
      locale: localeName,
      other: 'Die ersten $zahl stimmen. Danach stolpert es.',
      one: 'Das erste Geräusch stimmt. Danach stolpert es.',
      zero: 'Schon das erste Geräusch stimmt nicht.',
    );
    return '$_temp0';
  }

  @override
  String handgriff_toene_tipp(int platz) {
    return 'Dieses Geräusch kommt an Stelle $platz.';
  }

  @override
  String get handgriff_toene_tipp_fertig => 'Es stimmt alles. Spiel es ab.';

  @override
  String get handgriff_streifen_hilfe =>
      'Schieb die Streifen untereinander. Wenn zwei Kanten passen, hörst du es.';

  @override
  String get handgriff_streifen_hilfe_spiegel =>
      'Tippe einen Streifen an, dann dreht er sich um. Danach leg aneinander, was zusammengehört.';

  @override
  String get handgriff_streifen_falsch =>
      'Lies das Ende des einen laut und dann den Anfang des anderen.';

  @override
  String get handgriff_streifen_bricht =>
      'Langsamer. Das Papier hält keine Eile aus.';

  @override
  String get handgriff_streifen_tipp => 'Diese beiden gehören zusammen.';

  @override
  String get handgriff_streifen_tipp_drehen =>
      'Jetzt liegt alles richtig herum.';

  @override
  String get handgriff_handwerk_hilfe =>
      'Nimm ein Stück und bring es dorthin, wo es hingehört. Antippen geht auch.';

  @override
  String get handgriff_maschine_los =>
      'Dranbleiben. Nicht loslassen, bis es reicht.';

  @override
  String get handgriff_maschine_fremd => 'Das gehört nicht dazu.';

  @override
  String get handgriff_schere_hilfe =>
      'Nimm die Schere, setz sie an und führ sie langsam an der Linie entlang.';

  @override
  String get handgriff_schere_schnell => 'Langsam. Es soll nichts zerreißen.';

  @override
  String get handgriff_schere_daneben =>
      'Bleib an der Kante. Hier wird nur aufgemacht.';

  @override
  String get handgriff_schere_tipp =>
      'Immer nur ein kleines Stück, dann das nächste.';

  @override
  String get handgriff_birne_hilfe =>
      'Nimm eine Birne und dreh sie links herum.';

  @override
  String get handgriff_birne_tipp =>
      'Links herum. Antippen geht auch, ein paarmal hintereinander.';

  @override
  String get handgriff_birne_falsch =>
      'Andersherum. So sitzt sie nur noch fester.';

  @override
  String get handgriff_schraffur_hilfe =>
      'Reib mit dem Stift über das Blatt. Die Rillen bleiben weiß.';

  @override
  String get handgriff_schraffur_tipp =>
      'Diese Zeile kommt schon durch. Reib weiter.';

  @override
  String get handgriff_rohrpost_hilfe =>
      'Stell erst alle Weichen. Dann zieh für jede Büchse einmal am Hebel.';

  @override
  String get handgriff_rohrpost_hebel => 'Hebel ziehen';

  @override
  String handgriff_rohrpost_stand(int n, int alle) {
    return '$n von $alle';
  }

  @override
  String get handgriff_rohrpost_klemmt =>
      'Die ist festgerostet. Durch sie geht es immer in dieselbe Richtung.';

  @override
  String get handgriff_rohrpost_druck =>
      'Unter Druck lässt sich keine Weiche stellen. Erst müssen alle Büchsen durch oder zurück.';

  @override
  String handgriff_rohrpost_falsch(String ort) {
    return '$ort: „Das ist nicht für uns!“ Alles kommt zurück.';
  }

  @override
  String get handgriff_rohrpost_stumm =>
      'Kein Klack. Diese Büchse ist nirgends angekommen. Alles kommt zurück.';

  @override
  String get handgriff_rohrpost_tipp =>
      'Diese Weiche muss am Anfang anders herum stehen.';

  @override
  String get handgriff_rohrpost_stimmt =>
      'Alle Weichen stehen richtig. Zieh am Hebel.';

  @override
  String handgriff_rohrpost_ansage(int nr, String seite) {
    String _temp0 = intl.Intl.selectLogic(seite, {
      'links': 'links',
      'other': 'rechts',
    });
    return 'Weiche $nr steht nach $_temp0.';
  }

  @override
  String get handgriff_beet_hilfe =>
      'Zieh jede Pflanze an eine Stelle. Oder tippe erst die Pflanze an, dann die Stelle.';

  @override
  String handgriff_beet_platz(String name, int nummer) {
    return '$name, Stelle $nummer';
  }

  @override
  String handgriff_beet_stelle(int nummer) {
    return 'Stelle $nummer im Beet';
  }

  @override
  String handgriff_beet_tipp(String name) {
    return '$name: Das ist die richtige Stelle.';
  }

  @override
  String get handgriff_tisch_hilfe =>
      'Zieh jeden auf einen Stuhl. Oder tippe erst die Person an, dann den Stuhl.';

  @override
  String handgriff_tisch_platz(String name, int nummer) {
    return '$name, Stuhl $nummer';
  }

  @override
  String handgriff_tisch_stuhl(int nummer) {
    return 'Stuhl $nummer';
  }

  @override
  String handgriff_tisch_tipp(String name) {
    return '$name sitzt jetzt richtig.';
  }

  @override
  String get handgriff_wenden_hilfe =>
      'Tippe eine Karte an und nimm sie in die Hand.';

  @override
  String get handgriff_wenden_tipp =>
      'Karten haben zwei Seiten. Wisch zur Seite, dann dreht sie sich.';

  @override
  String get altstadt_fall => 'Fall';

  @override
  String get altstadt_fall_annehmen => 'Ich gehe der Sache nach.';

  @override
  String altstadt_fall_fang_an(String namen) {
    return 'Diese waren in der Nähe: $namen. Fang dort an.';
  }

  @override
  String altstadt_fall_gesehen(String zeit) {
    return 'Haben Sie $zeit etwas gesehen?';
  }

  @override
  String altstadt_fall_gesehen_du(String zeit) {
    return 'Hast du $zeit etwas gesehen?';
  }

  @override
  String altstadt_fall_wo(String zeit) {
    return 'Wo waren Sie $zeit?';
  }

  @override
  String altstadt_fall_wo_du(String zeit) {
    return 'Wo warst du $zeit?';
  }

  @override
  String get altstadt_fall_sie => 'Ich glaube, Sie waren es.';

  @override
  String get altstadt_fall_sie_du => 'Ich glaube, du warst es.';

  @override
  String get altstadt_fall_sicher =>
      'Bist du dir sicher? Wer zu Unrecht beschuldigt wird, vergisst das nicht so schnell. Es kostet einen Stern.';

  @override
  String get altstadt_fall_sicher_offen =>
      'Du kennst noch nicht alle Hinweise. Bist du dir trotzdem sicher? Ein falscher Verdacht kostet einen Stern.';

  @override
  String get altstadt_fall_ja => 'Ja. Sie waren es.';

  @override
  String get altstadt_fall_ja_du => 'Ja. Du warst es.';

  @override
  String get altstadt_fall_nicht => 'Noch nicht.';

  @override
  String get altstadt_fall_spur => 'Was ist hier liegen geblieben?';

  @override
  String get altstadt_fall_zuhause => 'zu Hause';

  @override
  String get altstadt_fall_wartet => 'In der Detektei wartet jemand auf dich';

  @override
  String get altstadt_und => 'und';

  @override
  String get altstadt_fall_neu => 'Neuer Fall';

  @override
  String get altstadt_fall_geloest => 'Fall gelöst';

  @override
  String get altstadt_fall_ruf => 'Dein Ruf in der Stadt';

  @override
  String altstadt_fall_klient(String name) {
    return '$name wartet auf dich.';
  }

  @override
  String get altstadt_fall_anhoeren => 'Anhören';

  @override
  String get altstadt_fall_keiner =>
      'Gerade gibt es keinen Fall. Wenn in der Detektei jemand wartet, erfährst du es.';

  @override
  String get altstadt_fall_erst =>
      'Tu erst ein paar Leuten einen Gefallen. Dann spricht sich herum, dass man dich fragen kann.';

  @override
  String altstadt_fall_hinweise(int da, int alle) {
    return 'Hinweise: $da von $alle';
  }

  @override
  String get altstadt_fall_verdaechtige => 'Verdächtige';

  @override
  String get altstadt_fall_streichen => 'Tippe an, wer nicht infrage kommt.';

  @override
  String altstadt_fall_gestrichen(String name) {
    return '$name, gestrichen';
  }

  @override
  String altstadt_fall_frag(String name) {
    return 'Frag $name';
  }

  @override
  String altstadt_fall_suche(String ort) {
    return 'Such am Ort: $ort';
  }

  @override
  String get altstadt_fall_suchen => 'Spur suchen';

  @override
  String get altstadt_fall_vor_ort => 'Am Ort gefunden';

  @override
  String altstadt_fall_von(String name) {
    return 'Sagt $name';
  }

  @override
  String altstadt_fall_schatten(String was) {
    return 'Schattenriss: $was';
  }

  @override
  String get altstadt_fall_schatten_kurz => 'Ein Schatten hinter dem Vorhang';

  @override
  String get altstadt_fall_irrt => 'Genau eine Aussage ist falsch.';

  @override
  String get altstadt_fall_alibi_offen => 'Noch nicht gefragt';

  @override
  String altstadt_fall_alibi(String wo) {
    return 'War $wo';
  }

  @override
  String get altstadt_fall_hilfe => 'Marlies fragen (kostet einen Stern)';

  @override
  String get altstadt_fall_wer => 'Alle Hinweise sind da. Wer war es?';

  @override
  String altstadt_fall_stand(int faelle, int sterne) {
    return '$faelle gelöst, $sterne Sterne';
  }

  @override
  String altstadt_fall_naechster(int n) {
    return 'Der nächste Ruf kommt nach $n gelösten Fällen.';
  }

  @override
  String get altstadt_fall_akten => 'Gelöste Fälle';

  @override
  String altstadt_fall_sterne(int n) {
    return '$n von 3 Sternen';
  }

  @override
  String get altstadt_jetzt => 'jetzt unterwegs';

  @override
  String get altstadt_plakat_titel => 'Freie Altstadt';

  @override
  String get altstadt_plakat =>
      'Kein Auftrag. Nur die Stadt und alle, die darin wohnen.';

  @override
  String get altstadt_plakat_marke => 'Ohne Zeitdruck, immer neue kleine Fälle';

  @override
  String altstadt_plakat_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Gefallen getan',
      one: '1 Gefallen getan',
    );
    return '$_temp0';
  }

  @override
  String get einsatz_muenze_kurz => 'Münze';

  @override
  String get beschattung_umziehen => 'Umziehen';

  @override
  String get welt_hilfe_laufen_pc =>
      'Klick auf den Boden, und du läufst hin. Oder nimm die Tasten:';

  @override
  String get welt_hilfe_laufen_handy =>
      'Tipp auf den Boden, und du läufst hin. Oder zieh unten links mit dem Daumen.';

  @override
  String get welt_hilfe_laufen_pad => 'Lauf mit dem linken Stick.';

  @override
  String get welt_hilfe_tun_pc =>
      'Klick auf eine Person oder ein rundes Zeichen, und du kümmerst dich darum. Stehst du daneben, geht auch:';

  @override
  String get welt_hilfe_tun_handy =>
      'Tipp auf eine Person oder ein rundes Zeichen, und du kümmerst dich darum.';

  @override
  String welt_hilfe_folgen_pc(String name) {
    return 'Klick auf $name, und du gehst mit etwas Abstand hinterher.';
  }

  @override
  String welt_hilfe_folgen_handy(String name) {
    return 'Tipp auf $name, und du gehst mit etwas Abstand hinterher.';
  }

  @override
  String get beschattung_jetzt_bild => 'Da geschieht etwas. Heb die Kamera!';

  @override
  String get beschattung_mangel_weit => 'Zu weit weg, geh näher';

  @override
  String get beschattung_mangel_verdeckt => 'Etwas ist im Weg';

  @override
  String get beschattung_mangel_zeitung => 'Die Zeitung verdeckt das Gesicht';

  @override
  String get beschattung_mangel_warten => 'Warte auf den Augenblick';

  @override
  String beschattung_beweis_anderes(String was) {
    return 'Darauf sieht man: $was. Für diese Antwort reicht das nicht.';
  }

  @override
  String beschattung_stern_fehlt(String was) {
    return 'Noch nicht im Bild: $was';
  }

  @override
  String beschattung_stern_gestutzt(int a, int b) {
    return 'Aufgefallen: $a, neu angesetzt: $b';
  }

  @override
  String get befragung_naechste => 'Nächste Person wählen';

  @override
  String get solo_fluestern => 'Was man dir zuflüstert';

  @override
  String get handgriff_ding_lose =>
      'Das lässt sich beiseiteschieben. Zieh daran.';

  @override
  String get handgriff_ding_nichts => 'Daran ist nichts Besonderes.';

  @override
  String get party_solo_karte_ja => 'Ja, das mache ich';

  @override
  String get party_solo_nach_pech => 'Wie geht es weiter?';

  @override
  String get party_solo_dank => 'Danke fürs Ermitteln und Mitgruseln.';

  @override
  String get handgriff_blinken_hilfe =>
      'Halte irgendwo gedrückt, dann sind alle Lampen an. Kurz für einen Punkt, länger für einen Strich.';

  @override
  String get handgriff_blinken_hilfe_sehen =>
      'Drüben blinkt es. Du schreibst jedes Licht auf.';

  @override
  String get handgriff_blinken_hilfe_lesen =>
      'Welcher Buchstabe ist das? Tippe ihn an.';

  @override
  String get handgriff_blinken_kurz => 'Kurz';

  @override
  String get handgriff_blinken_lang => 'Lang';

  @override
  String get handgriff_blinken_nochmal => 'Noch einmal zusehen';

  @override
  String handgriff_blinken_zulang(String b) {
    return 'Das war zu lang. Achtundzwanzig Lampen gehen aus, und das $b fängt von vorn an.';
  }

  @override
  String handgriff_blinken_zukurz(String b) {
    return 'Das war zu kurz. Halte das Licht länger. Das $b fängt von vorn an.';
  }

  @override
  String get handgriff_blinken_falsch =>
      'Das sieht nur ähnlich aus. Vergleiche Punkt für Punkt.';

  @override
  String get handgriff_blinken_tipp_kurz => 'Alle zählen bis eins. Kurz.';

  @override
  String get handgriff_blinken_tipp_lang => 'Alle zählen bis drei. Lang.';

  @override
  String get handgriff_blinken_ansage =>
      'Der Kai bei Nacht. Halten macht alle Lampen an.';

  @override
  String get handgriff_knoten_hilfe =>
      'Zieh das leuchtende Ende die Punkte entlang.';

  @override
  String get handgriff_knoten_hilfe_kreuzung =>
      'Tippe eine Kreuzung an: Mal liegt das dünne Tau oben, mal unten. Dann zieh fest.';

  @override
  String get handgriff_knoten_hilfe_ziehen =>
      'Zieh immer dann, wenn das lange Tau durchhängt.';

  @override
  String get handgriff_knoten_ziehen => 'Festziehen';

  @override
  String get handgriff_knoten_warte =>
      'Jetzt zieht das Meer. Warte, bis das Tau durchhängt.';

  @override
  String get handgriff_knoten_tipp =>
      'Diese Kreuzung lag falsch herum. Jetzt stimmt sie.';

  @override
  String get handgriff_knoten_stimmt =>
      'Der Knoten stimmt. Zieh fest, wenn das Tau durchhängt.';

  @override
  String handgriff_knoten_ansage(int nr, String lage) {
    String _temp0 = intl.Intl.selectLogic(lage, {
      'unten': 'unten',
      'other': 'oben',
    });
    return 'Kreuzung $nr: Das dünne Tau liegt $_temp0.';
  }

  @override
  String get buero_titel => 'Dein Büro';

  @override
  String get buero_unter =>
      'Richte die Detektei ein, wie sie dir gefällt. Jeder gelöste Fall bringt Sterne für Möbel, Andenken und Besuch.';

  @override
  String get buero_marke => 'Zuhause';

  @override
  String get buero_ab => 'Offen nach dem ersten Kapitel der langen Geschichte';

  @override
  String get buero_eintreten => 'Hineingehen';

  @override
  String get buero_verlassen => 'Büro verlassen';

  @override
  String get buero_laedt => 'Marlies schließt auf …';

  @override
  String get buero_einrichten => 'Einrichten';

  @override
  String get buero_fertig => 'Fertig';

  @override
  String buero_sterne(int n) {
    return '$n Sterne übrig';
  }

  @override
  String get buero_ansehen => 'Ansehen';

  @override
  String get buero_hinsetzen => 'Hinsetzen';

  @override
  String get buero_aufstehen => 'Aufstehen';

  @override
  String get buero_abheben => 'Abheben';

  @override
  String get buero_oeffnen => 'Öffnen';

  @override
  String get buero_lauschen => 'Einschalten';

  @override
  String get buero_blaettern => 'Blättern';

  @override
  String get buero_auflegen => 'Musik auflegen';

  @override
  String get buero_hinausgehen => 'Hinausgehen';

  @override
  String get buero_spielen => 'Anspielen';

  @override
  String get nebenbei_schuetteln => 'Schütteln';

  @override
  String get nebenbei_rascheln => 'Rascheln';

  @override
  String get nebenbei_riechen => 'Daran riechen';

  @override
  String get nebenbei_klopfen => 'Daran klopfen';

  @override
  String get nebenbei_hupen => 'Hupen';

  @override
  String get nebenbei_aufdrehen => 'Aufdrehen';

  @override
  String get nebenbei_planschen => 'Hineinfassen';

  @override
  String get nebenbei_springen => 'Hineinspringen';

  @override
  String get nebenbei_spuelen => 'Spülen';

  @override
  String get nebenbei_spielen => 'Spielen';

  @override
  String get nebenbei_klingeln => 'Klingeln';

  @override
  String get nebenbei_stoebern => 'Stöbern';

  @override
  String get nebenbei_naschen => 'Naschen';

  @override
  String get nebenbei_abstauben => 'Abstauben';

  @override
  String get nebenbei_lauschen => 'Lauschen';

  @override
  String get nebenbei_umlegen => 'Umlegen';

  @override
  String get nebenbei_ausprobieren => 'Ausprobieren';

  @override
  String get nebenbei_zug => 'Einen Zug machen';

  @override
  String get nebenbei_drehen => 'Daran drehen';

  @override
  String get nebenbei_sprechen => 'Hineinsprechen';

  @override
  String get nebenbei_druecken => 'Drücken';

  @override
  String get nebenbei_spiegeln => 'In den Spiegel sehen';

  @override
  String get nebenbei_anstossen => 'Anstupsen';

  @override
  String get nebenbei_aufschuetteln => 'Aufschütteln';

  @override
  String get nebenbei_schneeball => 'Schneeball werfen';

  @override
  String get buero_zeichnen => 'Zeichnen';

  @override
  String get buero_hindurchsehen => 'Hindurchsehen';

  @override
  String get buero_zu_tagesfall => 'Fall des Tages';

  @override
  String get buero_zu_geschichte => 'Alle Fälle';

  @override
  String get buero_zu_radio => 'Nachtradio';

  @override
  String get buero_zu_kartei => 'Personenkartei';

  @override
  String get buero_zu_akte => 'Akte aufschlagen';

  @override
  String get buero_zu_asservate => 'Asservatenkammer';

  @override
  String get buero_zu_wege => 'Weggabelungen';

  @override
  String get buero_zu_profil => 'Dein Ausweis';

  @override
  String get buero_zu_post => 'Zustellungen';

  @override
  String get buero_zu_abzeichen => 'Abzeichen';

  @override
  String get buero_zu_gemeinsam => 'Gemeinsam ermitteln';

  @override
  String get buero_zu_sammlung => 'Sammlung';

  @override
  String get buero_zu_ablage => 'Ablage sortieren';

  @override
  String get buero_zu_puppenhaus => 'Puppenhaus';

  @override
  String get buero_zu_altstadt => 'In die Altstadt';

  @override
  String get buero_zu_beschattung => 'Jemanden beschatten';

  @override
  String get buero_zu_einsatz => 'Nachteinsatz';

  @override
  String buero_weiter_mit(String titel) {
    return 'Weiter mit $titel';
  }

  @override
  String get buero_alles_geloest =>
      'Kein offener Fall. Der Schreibtisch ist leer, und das ist ein seltsames Gefühl.';

  @override
  String get buero_telefon_klingelt => 'Das Telefon klingelt.';

  @override
  String buero_es_klopft(String wer) {
    return 'Es klopft. $wer ist da.';
  }

  @override
  String get buero_gruppe_andenken => 'Andenken';

  @override
  String get buero_gruppe_sitzen => 'Sitzen';

  @override
  String get buero_gruppe_tische => 'Tische';

  @override
  String get buero_gruppe_schraenke => 'Schränke';

  @override
  String get buero_gruppe_licht => 'Licht';

  @override
  String get buero_gruppe_gruen => 'Pflanzen';

  @override
  String get buero_gruppe_boden => 'Teppiche';

  @override
  String get buero_gruppe_klang => 'Klang';

  @override
  String get buero_gruppe_kurios => 'Kurioses';

  @override
  String get buero_gruppe_hof => 'Hof';

  @override
  String get buero_gruppe_haus => 'Lager';

  @override
  String get buero_gruppe_farbe => 'Wände und Böden';

  @override
  String get buero_einwand_boden => 'Hier ist kein Boden.';

  @override
  String get buero_einwand_besetzt => 'Hier steht schon etwas.';

  @override
  String get buero_einwand_draussen => 'Das gehört in den Hof.';

  @override
  String get buero_einwand_drinnen => 'Das gehört ins Haus.';

  @override
  String get buero_einwand_tuer => 'Vor der Tür muss es frei bleiben.';

  @override
  String get buero_einwand_weg => 'So käme niemand mehr vorbei.';

  @override
  String get buero_fest => 'Das ist eingebaut und bleibt hier.';

  @override
  String get buero_farbe => 'Farbe';

  @override
  String get buero_zurueckgeben => 'Zurückgeben';

  @override
  String get buero_ins_lager => 'Ins Lager';

  @override
  String buero_kostet(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Sterne',
      one: '1 Stern',
    );
    return '$_temp0';
  }

  @override
  String get buero_umsonst => 'geschenkt';

  @override
  String get buero_steht_schon => 'steht schon';

  @override
  String buero_zu_teuer(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Dafür fehlen noch $n Sterne.',
      one: 'Dafür fehlt noch ein Stern.',
    );
    return '$_temp0';
  }

  @override
  String buero_nach_kapitel(String titel) {
    return 'Kommt nach $titel';
  }

  @override
  String get buero_lager_leer =>
      'Das Lager ist leer. Hierher kommt, was du aus dem Haus wegräumst.';

  @override
  String get buero_zuruecksetzen => 'Alles wie am ersten Tag';

  @override
  String get buero_zuruecksetzen_frage =>
      'Alles wieder so hinstellen wie am ersten Tag? Deine Sterne bekommst du zurück.';

  @override
  String get buero_hilfe_tippen =>
      'Möbel antippen, dann ziehen. Neues aus der Schublade ins Zimmer ziehen oder antippen.';

  @override
  String get buero_hilfe_tasten =>
      'Klicke auf ein Möbel und ziehe es an seinen neuen Platz. Neues ziehst du aus der Schublade ins Zimmer.';

  @override
  String get buero_hilfe_pad =>
      'A nimmt ein Möbel und stellt es ab, Y färbt es um. X führt in die Schublade, B zurück ins Zimmer.';

  @override
  String get buero_woher =>
      'Sterne gibt es überall: für Kapitel, Nachteinsätze, Beschattungen, das Puppenhaus, den Fall des Tages, das Gericht und Gefallen in der Altstadt.';

  @override
  String get buero_wuensche => 'Wünsche';

  @override
  String get buero_wunsch_erfuellt => 'Wunsch erfüllt';

  @override
  String buero_wunsch_lohn(int n) {
    return '$n Sterne dazu';
  }

  @override
  String get buero_gaestebuch => 'Gästebuch';

  @override
  String get buero_gaestebuch_leer =>
      'Noch war niemand da. Nach jedem gelösten Fall kommt früher oder später Besuch.';

  @override
  String get buero_gaestebuch_vorn =>
      'Wer hier war, steht drin. Wer fehlt, kommt noch.';

  @override
  String get buero_blatt_zurueck => 'Zurückblättern';

  @override
  String get buero_blatt_vor => 'Weiterblättern';

  @override
  String buero_will_reden(String wer) {
    return '$wer möchte dir etwas sagen.';
  }

  @override
  String buero_stand(int besuche, int moebel) {
    String _temp0 = intl.Intl.pluralLogic(
      besuche,
      locale: localeName,
      other: '$besuche Besuche',
      one: 'Ein Besuch',
      zero: 'Noch kein Besuch',
    );
    String _temp1 = intl.Intl.pluralLogic(
      moebel,
      locale: localeName,
      other: '$moebel eigene Möbel',
      one: 'ein eigenes Möbel',
      zero: 'keine eigenen Möbel',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String get buero_gesperrt =>
      'Öffnet, wenn der verschlossene Schrank offen ist: erstes Kapitel der Geschichte.';

  @override
  String get buero_wand => 'Wandfarbe';

  @override
  String buero_boden_in(String raum) {
    return 'Boden: $raum';
  }

  @override
  String get buero_wand_gruen => 'Tannengrün';

  @override
  String get buero_wand_nachtblau => 'Nachtblau';

  @override
  String get buero_wand_kirschrot => 'Kirschrot';

  @override
  String get buero_wand_senf => 'Senfgelb';

  @override
  String get buero_wand_petrol => 'Petrol';

  @override
  String get buero_wand_altrosa => 'Altrosa';

  @override
  String get buero_wand_grau => 'Grau';

  @override
  String get buero_wand_hell => 'Sandhell';

  @override
  String get buero_boden_parquet => 'Parkett';

  @override
  String get buero_boden_planks => 'Dielen';

  @override
  String get buero_boden_carpet => 'Teppichboden';

  @override
  String get buero_boden_checker => 'Schachbrett';

  @override
  String get buero_boden_tiles => 'Fliesen';

  @override
  String get buero_boden_linoleum => 'Linoleum';

  @override
  String get buero_boden_stone => 'Stein';

  @override
  String get buero_boden_gravel => 'Kies';

  @override
  String get buero_boden_grass => 'Gras';

  @override
  String get buero_boden_gasse => 'Kopfstein';

  @override
  String get buero_boden_snow => 'Schnee';

  @override
  String get abzeichen_ohren => 'Feines Gehör';

  @override
  String get abzeichen_ohren_text => 'Beschrifte im Ohrenzeugen zehn Bänder.';

  @override
  String get abzeichen_goldohr => 'Goldenes Ohr';

  @override
  String get abzeichen_goldohr_text =>
      'Beschrifte zehn Bänder ohne Ringe und ohne Fehler.';

  @override
  String get abzeichen_zettel => 'Nichts mehr ohne Zettel';

  @override
  String get abzeichen_zettel_text =>
      'Beschrifte alle Bänder in Poldis acht Kisten.';

  @override
  String get ohr_titel => 'Ohrenzeuge';

  @override
  String get ohr_unter => 'Du siehst nichts. Du hörst alles.';

  @override
  String get ohr_marke => 'Sechzehn Kisten Tonband';

  @override
  String get ohr_beginnen => 'Band einlegen';

  @override
  String get ohr_alle => 'Alle Kisten';

  @override
  String get ohr_vorwort =>
      'Poldi Navratil, Geräuschemacher aus Wien, hat acht Kisten voller Tonbänder hinterlassen. Auf keinem steht, wer darauf zu hören ist. Setz den Kopfhörer auf, erkenne die Leute am Gang und schreib die Zettel, die er nie geschrieben hat.';

  @override
  String get ohr_los => 'Abspielen';

  @override
  String get ohr_halt => 'Anhalten';

  @override
  String get ohr_zurueck => 'Fünf Sekunden zurück';

  @override
  String get ohr_anfang => 'Zum Anfang';

  @override
  String get ohr_tempo => 'Tempo';

  @override
  String get ohr_links => 'Nur linkes Ohr';

  @override
  String get ohr_rechts => 'Nur rechtes Ohr';

  @override
  String get ohr_beide => 'Beide Ohren';

  @override
  String get ohr_regal => 'Poldis Schuhregal';

  @override
  String get ohr_regal_text =>
      'Tippe auf Schuhe: Sie gehen ein paar Schritte. Dann tippe auf die Spur, zu der sie gehören.';

  @override
  String ohr_hand(String name) {
    return '$name in der Hand. Zu welcher Spur?';
  }

  @override
  String get ohr_wer => 'Wer geht hier?';

  @override
  String ohr_spur(int nr) {
    return 'Spur $nr';
  }

  @override
  String get ohr_spur_leer => 'noch leer';

  @override
  String get ohr_pruefen => 'Zettel prüfen';

  @override
  String get ohr_fehlt => 'Auf dem Zettel ist noch etwas frei.';

  @override
  String ohr_falsch(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Angaben stimmen nicht.',
      one: 'Eine Angabe stimmt nicht.',
    );
    return '$_temp0';
  }

  @override
  String get ohr_welche => 'Welche? (ein Stern)';

  @override
  String get ohr_nochmal => 'Noch einmal hören';

  @override
  String get ohr_rat => 'Poldis Rat';

  @override
  String get ohr_licht => 'Licht an!';

  @override
  String get ohr_weiter => 'Nächstes Band';

  @override
  String get ohr_bei_licht => 'Bei Licht anhören';

  @override
  String get ohr_kisten => 'Zu den Kisten';

  @override
  String get ohr_hier => 'Hier ist es';

  @override
  String get ohr_hier_leer =>
      'Halte das Band an der Stelle an und tippe auf „Hier ist es“.';

  @override
  String ohr_hier_bei(String zeit) {
    return 'Markiert bei $zeit';
  }

  @override
  String get ohr_ringe => 'Ringe zeigen';

  @override
  String get ohr_ringe_text =>
      'Ohne Ringe zählt nur dein Gehör. Dafür gibt es ein goldenes Ohr.';

  @override
  String get ohr_gold => 'Nur gehört, nichts gesehen: ein goldenes Ohr.';

  @override
  String ohr_zu(int n, String kiste) {
    return 'Öffnet nach $n Bändern in „$kiste“';
  }

  @override
  String ohr_band(int nr) {
    return 'Band $nr';
  }

  @override
  String ohr_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Bänder beschriftet',
      one: 'Ein Band beschriftet',
    );
    return '$_temp0';
  }

  @override
  String get ohr_kein_ton =>
      'Der Ton ist aus. Darum steht unter dem Raum, was gerade zu hören wäre.';

  @override
  String get ohr_kopfhoerer =>
      'Am besten mit Kopfhörern: Dann hörst du, ob jemand links oder rechts geht. Zu zweit geht es auch: Eine Person hat die Kopfhörer, die andere den Zettel, und ihr müsst reden.';

  @override
  String get ohr_reihe => 'Tippe sie der Reihe nach an.';

  @override
  String get ohr_weniger => 'Eins weniger';

  @override
  String get ohr_mehr => 'Eins mehr';

  @override
  String get ohr_laedt => 'Das Band wird eingelegt …';

  @override
  String ohr_klang(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'absatz': 'Spitze Absätze',
      'stiefel': 'Schwere Stiefel',
      'schlappen': 'Pantoffeln',
      'gummi': 'Quietschende Gummisohlen',
      'holz': 'Hohles Holz',
      'schlurf': 'Schleifende Sohlen',
      'nagel': 'Genagelte Schuhe',
      'barfuss': 'Nackte Füße',
      'pfote': 'Pfoten mit Krallen',
      'sandale': 'Leichte Sandalen',
      'leder': 'Knarzendes Leder',
      'sporn': 'Stiefel mit Schnallen',
      'rad': 'Ein quietschendes Rad',
      'socke': 'Socken',
      'stock': 'Ein Stock',
      'tuer': 'Eine Tür',
      'other': 'Ein Geräusch',
    });
    return '$_temp0';
  }

  @override
  String get party_karte_endgueltig =>
      'Das ist endgültig. Die anderen Möglichkeiten fallen in dieser Entscheidung dann weg.';

  @override
  String get kab_titel => 'Rätselkabinett';

  @override
  String get kab_unter =>
      'Ein alter Schrank mit vielen Schubladen. In jeder liegt etwas, das man mit den Händen löst.';

  @override
  String get kab_marke => 'Knobeln';

  @override
  String kab_stand(int n, int m) {
    return '$n von $m Rätseln der Geschichte gestempelt';
  }

  @override
  String get kab_tag_titel => 'Runde des Tages';

  @override
  String get kab_tag_text =>
      'Fünf Aufgaben, für alle dieselben. Montags leicht, sonntags knifflig.';

  @override
  String get kab_tag_fertig =>
      'Für heute geschafft. Um Mitternacht liegen fünf neue auf dem Tablett.';

  @override
  String get kab_tag_los => 'Runde beginnen';

  @override
  String kab_tag_weiter(int n) {
    return 'Weiter mit Aufgabe $n';
  }

  @override
  String kab_tag_serie(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Tage',
      one: '1 Tag',
    );
    return '$_temp0 in Folge';
  }

  @override
  String kab_tag_nr(int n, int m) {
    return 'Aufgabe $n von $m';
  }

  @override
  String get kab_tag_ende => 'Runde geschafft';

  @override
  String get kab_tag_sauber =>
      'Alle fünf ohne einen einzigen Tipp. Davon erzählt man sich im Treppenhaus.';

  @override
  String get kab_tag_gut =>
      'Fünf Aufgaben, fünf Stempel. Morgen liegen neue bereit.';

  @override
  String get kab_tag_teilen => 'Ergebnis verschicken';

  @override
  String kab_tag_teilen_text(String datum, String stempel, String zeit) {
    return 'Mordakte, die Knobelrunde vom $datum: $stempel in $zeit. Schaffst du sie auch?';
  }

  @override
  String kab_zeit(String zeit) {
    return 'Zeit $zeit';
  }

  @override
  String get kab_frisch => 'Frische Aufgabe';

  @override
  String get kab_frisch_text =>
      'Jedes Mal eine neue. Wer eine Stufe löst, darf an die nächste.';

  @override
  String kab_stufe(int n) {
    return 'Stufe $n';
  }

  @override
  String kab_stufe_zu(int n) {
    return 'Stufe $n, noch verschlossen';
  }

  @override
  String get kab_geschichte => 'Aus der Geschichte';

  @override
  String kab_verschlossen(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n Karten sind noch verschlossen. Sie kommen mit späteren Kapiteln.',
      one: 'Eine Karte ist noch verschlossen. Sie kommt mit einem späteren Kapitel.',
    );
    return '$_temp0';
  }

  @override
  String get kab_alle_da => 'Alle Karten dieser Schublade liegen offen.';

  @override
  String kab_fach_stand(int n, int m) {
    return '$n von $m';
  }

  @override
  String get kab_fach_neu => 'immer neu';

  @override
  String kab_geloest_mal(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n frische Aufgaben gelöst',
      one: '1 frische Aufgabe gelöst',
    );
    return '$_temp0';
  }

  @override
  String get kab_rang_0 => 'Neuling';

  @override
  String get kab_rang_1 => 'Lehrling';

  @override
  String get kab_rang_2 => 'Geselle';

  @override
  String get kab_rang_3 => 'Meister';

  @override
  String kab_rang_neu(String rang) {
    return 'Neuer Rang in dieser Schublade: $rang';
  }

  @override
  String get kab_sauber => 'Ohne Hilfe';

  @override
  String get kab_gut => 'Gelöst';

  @override
  String get kab_hilfe => 'Mit Hilfe';

  @override
  String get kab_ungestempelt => 'noch ohne Stempel';

  @override
  String get kab_noch_einmal => 'Noch einmal';

  @override
  String get kab_naechste => 'Nächste Aufgabe';

  @override
  String get kab_stempel_besser =>
      'Löse sie ohne Tipp und ohne Fehler, dann wird der Stempel golden.';

  @override
  String get kab_verschicken => 'Diese Aufgabe verschicken';

  @override
  String kab_verschicken_text(String titel) {
    return 'Mordakte, eine Aufgabe aus dem Rätselkabinett: „$titel“. Kommst du ohne Tipp aus?';
  }

  @override
  String get kab_kopiert => 'Kopiert. Du kannst es jetzt einfügen.';

  @override
  String get kab_zur_lade => 'Zur Schublade';

  @override
  String get kab_zum_schrank => 'Zum Schrank';

  @override
  String get kab_ueberraschung => 'Überrasch mich';

  @override
  String get kab_ueberraschung_text =>
      'Irgendetwas, das du lange nicht hattest';

  @override
  String get kab_kaputt =>
      'Diese Aufgabe gibt es nicht. Vielleicht fehlt am Ende der Adresse etwas.';

  @override
  String get kab_stimmt => 'Stimmt.';

  @override
  String get kab_alle => 'Schrank öffnen';

  @override
  String kab_plakat_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Runden geschafft',
      one: '1 Runde geschafft',
    );
    return '$_temp0';
  }

  @override
  String get buero_zu_kabinett => 'Rätselkabinett öffnen';

  @override
  String get abzeichen_stempler => 'Gut gestempelt';

  @override
  String get abzeichen_stempler_text =>
      'Löse fünfzig Rätsel der Geschichte im Kabinett oder im Kapitel ohne Hilfe.';

  @override
  String get abzeichen_tablett => 'Leeres Tablett';

  @override
  String get abzeichen_tablett_text =>
      'Schaffe zehn Runden des Tages im Rätselkabinett.';

  @override
  String get kab_turnier => 'Rätselturnier';

  @override
  String get kab_turnier_text =>
      'Zwei bis sechs Leute, ein Gerät. Jede Runde öffnet ihr eine Schublade, und alle lösen daraus eine eigene Aufgabe.';

  @override
  String get kab_turnier_los => 'Turnier beginnen';

  @override
  String get kab_turnier_auf => 'Turnier aufstellen';

  @override
  String get kab_turnier_wer => 'Wer spielt mit?';

  @override
  String get kab_turnier_name => 'Name';

  @override
  String kab_turnier_gesicht(String name) {
    return 'Anderes Gesicht für $name';
  }

  @override
  String get kab_turnier_dazu => 'Noch jemand';

  @override
  String kab_turnier_weg(String name) {
    return '$name spielt nicht mit';
  }

  @override
  String get kab_turnier_runden => 'Runden';

  @override
  String get kab_turnier_schwer => 'Wie knifflig?';

  @override
  String get kab_turnier_leicht => 'Gemütlich';

  @override
  String get kab_turnier_mittel => 'Ordentlich';

  @override
  String get kab_turnier_hart => 'Knifflig';

  @override
  String kab_turnier_dauer(int n) {
    return 'Dauert etwa $n Minuten.';
  }

  @override
  String kab_turnier_runde(int n, int m) {
    return 'Runde $n von $m';
  }

  @override
  String kab_turnier_sucht(String name) {
    return '$name sucht aus';
  }

  @override
  String get kab_turnier_warum =>
      'Wer hinten liegt, darf die Schublade wählen. Und wer wählt, fängt an.';

  @override
  String kab_turnier_warum_erst(String name) {
    return 'Noch liegt niemand hinten. Darum fängt $name einfach an.';
  }

  @override
  String kab_turnier_dran(String name) {
    return '$name ist dran';
  }

  @override
  String kab_turnier_gib(String name) {
    return 'Gib das Gerät an $name. Die Uhr läuft erst, wenn die Aufgabe daliegt.';
  }

  @override
  String get kab_turnier_zusehen =>
      'Zusehen ist erlaubt. Jeder bekommt eine andere Aufgabe.';

  @override
  String get kab_turnier_bereit => 'Ich bin so weit';

  @override
  String kab_turnier_davor(String name, String stempel, String zeit) {
    return '$name: $stempel, $zeit';
  }

  @override
  String get kab_turnier_auf_wort => 'Aufgegeben';

  @override
  String get kab_turnier_aufgeben => 'Aufgeben?';

  @override
  String kab_turnier_aufgeben_text(String name) {
    return 'Dann gibt es in dieser Runde keine Punkte für $name.';
  }

  @override
  String get kab_turnier_doch => 'Weiterspielen';

  @override
  String get kab_turnier_ja => 'Aufgeben';

  @override
  String get kab_turnier_stand => 'So steht es';

  @override
  String kab_turnier_punkte(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Punkte',
      one: '1 Punkt',
    );
    return '$_temp0';
  }

  @override
  String get kab_turnier_regel =>
      'Ohne Hilfe gibt es drei Punkte, gelöst zwei, mit Hilfe einen. Wer am schnellsten war, bekommt zwei dazu.';

  @override
  String get kab_turnier_naechste => 'Nächste Runde';

  @override
  String get kab_turnier_zum_ende => 'Zur Siegerehrung';

  @override
  String kab_turnier_sieg(String name) {
    return '$name gewinnt';
  }

  @override
  String kab_turnier_gleich(String name) {
    return 'Gleich viele Punkte. $name war nur schneller.';
  }

  @override
  String get kab_turnier_sieg_text =>
      'Der Schrank verbeugt sich. Es klemmt kurz, dann geht es wieder.';

  @override
  String get kab_turnier_revanche => 'Revanche';

  @override
  String kab_turnier_teilen_text(String liste) {
    return 'Mordakte, Rätselturnier: $liste. Wer traut sich beim nächsten Mal?';
  }

  @override
  String get kab_turnier_abbruch => 'Turnier beenden?';

  @override
  String get kab_turnier_abbruch_text => 'Der Punktestand geht dabei verloren.';

  @override
  String get kab_turnier_abbruch_ja => 'Beenden';

  @override
  String kab_mehr(int n) {
    return 'Weitere Karten ($n)';
  }

  @override
  String get zeitung_kw_richtig => 'Alles, was dasteht, stimmt.';

  @override
  String zeitung_kw_falsch(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Buchstaben stimmen nicht.',
      one: 'Ein Buchstabe stimmt nicht.',
    );
    return '$_temp0';
  }

  @override
  String zeitung_kw_gitter(int g, int n) {
    return 'Kreuzworträtsel, $g von $n Wörtern gelöst';
  }

  @override
  String zeitung_kw_stand(int g, int n) {
    return '$g von $n Wörtern';
  }

  @override
  String get zeitung_kw_buchstabe => 'Buchstabe zeigen';

  @override
  String get zeitung_kw_pruefen => 'Prüfen';

  @override
  String get zeitung_kw_quer => 'Waagerecht';

  @override
  String get zeitung_kw_runter => 'Senkrecht';

  @override
  String get zeitung_kw_davor => 'Hinweis davor';

  @override
  String get zeitung_kw_danach => 'Nächster Hinweis';

  @override
  String zeitung_kw_laenge(int n) {
    return '($n)';
  }

  @override
  String get zeitung_kw_loesung => 'Lösungswort';

  @override
  String get zeitung_kw_loeschen => 'Buchstabe löschen';

  @override
  String get zeitung_kw_schreiben => 'Buchstaben wählen';

  @override
  String get zeitung_bild_original => 'Original';

  @override
  String get zeitung_bild_faelschung => 'Fälschung';

  @override
  String zeitung_bild_stand(int g, int n) {
    return '$g von $n Unterschieden';
  }

  @override
  String get zeitung_bild_hilfe => 'Ungefähr zeigen';

  @override
  String get zeitung_titel => 'Der Laternenbote';

  @override
  String get zeitung_motto => 'Die Zeitung für alle, die abends noch wach sind';

  @override
  String zeitung_nummer(int n) {
    return 'Nummer $n';
  }

  @override
  String get zeitung_preis => 'Preis: ein bisschen Zeit';

  @override
  String get zeitung_kurz => 'Kurz gemeldet';

  @override
  String get zeitung_detektei => 'Aus der Detektei';

  @override
  String get zeitung_rat => 'Fräulein Zwick rät';

  @override
  String get zeitung_wetter => 'Das Wetter';

  @override
  String get zeitung_kw_titel => 'Kreuzworträtsel';

  @override
  String zeitung_kw_text(int n) {
    return '$n Wörter und ein Lösungswort';
  }

  @override
  String get zeitung_kw_weiter => 'Angefangen. Der Stift liegt noch da.';

  @override
  String get zeitung_bild_titel => 'Original und Fälschung';

  @override
  String zeitung_bild_text(int n) {
    return 'Im zweiten Bild stimmen $n Dinge nicht.';
  }

  @override
  String zeitung_bild_gefunden(int n) {
    return 'Alle $n Unterschiede gefunden. Dir macht so schnell keiner etwas vor.';
  }

  @override
  String get zeitung_scheine => 'Heute auch noch';

  @override
  String get zeitung_schein_fall =>
      'Drei Aussagen, und eine davon stimmt nicht';

  @override
  String get zeitung_schein_nacht =>
      'Ein Haus, eine Uhr, eine Frage: Wer war wo?';

  @override
  String get zeitung_schein_runde => 'Fünf Aufgaben, für alle dieselben';

  @override
  String get zeitung_schein_da => 'Für heute eingelöst';

  @override
  String get zeitung_anzeigen => 'Kleinanzeigen';

  @override
  String get zeitung_anzeigen_text =>
      'Gefällt dir eine? Antippen schneidet sie aus.';

  @override
  String get zeitung_ausschneiden => 'Ausschneiden';

  @override
  String get zeitung_loch => 'Hier hast du eine Anzeige ausgeschnitten.';

  @override
  String get zeitung_mappe => 'Schnipselmappe';

  @override
  String zeitung_mappe_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Schnipselmappe, $n Anzeigen',
      one: 'Schnipselmappe, 1 Anzeige',
      zero: 'Schnipselmappe, noch leer',
    );
    return '$_temp0';
  }

  @override
  String zeitung_mappe_text(int n, int m) {
    return '$n von $m Anzeigen aus dem Laternenboten, alle selbst ausgeschnitten.';
  }

  @override
  String get zeitung_gestern => 'Auflösung von gestern';

  @override
  String get zeitung_gestern_dreh =>
      'Die Auflösung von gestern steht auf dem Kopf. Antippen dreht sie um.';

  @override
  String get zeitung_stapel => 'Was noch herumliegt';

  @override
  String get zeitung_heute => 'Heute';

  @override
  String zeitung_stapel_stand(int n) {
    return '$n von 2 Rätseln gelöst';
  }

  @override
  String get zeitung_zur_titelseite => 'Zur Titelseite';

  @override
  String zeitung_serie(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Tage',
      one: '1 Tag',
    );
    return '$_temp0 in Folge gelesen';
  }

  @override
  String zeitung_teilen(String datum) {
    return 'Mordakte, Der Laternenbote vom $datum:';
  }

  @override
  String get zeitung_unter =>
      'Jeden Tag frisch: Kreuzworträtsel, Suchbild und alles, was in der Altstadt schiefgegangen ist.';

  @override
  String get zeitung_marke => 'Täglich';

  @override
  String get zeitung_lesen => 'Zeitung lesen';

  @override
  String get zeitung_gelesen => 'Heute gelesen';

  @override
  String get abzeichen_abonnent => 'Stammabo';

  @override
  String get abzeichen_abonnent_text =>
      'Löse an zehn Tagen beide Rätsel im Laternenboten.';

  @override
  String get abzeichen_schnipsel => 'Spitze Schere';

  @override
  String get abzeichen_schnipsel_text =>
      'Schneide fünfundzwanzig Kleinanzeigen aus dem Laternenboten aus.';

  @override
  String get zeitung_bote_kanal => 'Die tägliche Zeitung';

  @override
  String get zeitung_bote_leer => 'Eine frische Ausgabe liegt vor der Tür.';

  @override
  String get zeitung_bote_dazu => 'Kreuzworträtsel und Suchbild liegen bereit.';

  @override
  String get zeitung_bote_titel => 'Soll die Zeitung anklopfen?';

  @override
  String get zeitung_bote_text =>
      'Einmal am Tag eine Meldung mit der Schlagzeile, sonst nie.';

  @override
  String zeitung_bote_um(int n) {
    return '$n Uhr';
  }

  @override
  String get zeitung_bote_nie => 'Gar nicht';

  @override
  String get zeitung_bote_verboten =>
      'Meldungen sind für Mordakte abgeschaltet. In den Einstellungen des Geräts lassen sie sich erlauben.';

  @override
  String get zeitung_bote_widget => 'Auf den Startbildschirm legen';

  @override
  String get zeitung_krimi => 'Der Wochenkrimi';

  @override
  String get zeitung_krimi_reihe => 'Frau Kiebitz sieht nach';

  @override
  String zeitung_krimi_teil(int n) {
    return 'Teil $n von 7';
  }

  @override
  String zeitung_krimi_weiter(String tag) {
    return 'Fortsetzung am $tag';
  }

  @override
  String get zeitung_krimi_ende_heute => 'Heute steht die Auflösung drin.';

  @override
  String get zeitung_krimi_tipp => 'Mein Tipp';

  @override
  String get zeitung_krimi_streichen => 'Durchstreichen';

  @override
  String get zeitung_krimi_zurueck => 'Wieder verdächtig';

  @override
  String get zeitung_krimi_hilfe =>
      'Streich durch, wer es nicht gewesen sein kann. Wer früh richtig tippt, bekommt mehr Sterne.';

  @override
  String zeitung_krimi_getippt(String tag) {
    return 'Dein Tipp steht seit $tag. Bis Sonntag darfst du ihn ändern.';
  }

  @override
  String get zeitung_krimi_aufloesen => 'Auflösung lesen';

  @override
  String get zeitung_krimi_erst => 'Erst tippen, dann nachsehen.';

  @override
  String get zeitung_krimi_so_war_es => 'So war es';

  @override
  String get zeitung_krimi_richtig => 'Richtig getippt';

  @override
  String get zeitung_krimi_falsch => 'Knapp daneben';

  @override
  String zeitung_krimi_lohn(int n, String tag) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Sterne',
      one: 'Ein Stern',
    );
    return '$_temp0 für dein Büro, getippt am $tag';
  }

  @override
  String get zeitung_krimi_neu => 'Am Montag beginnt ein neuer Fall.';

  @override
  String zeitung_krimi_entlastet(String tag) {
    return 'Seit $tag außer Verdacht';
  }

  @override
  String get zeitung_krimi_wars => 'Hier war es';

  @override
  String get zeitung_krimi_stand_gestrichen => 'durchgestrichen';

  @override
  String get zeitung_krimi_stand_tipp => 'dein Tipp';

  @override
  String zeitung_krimi_teilen(String titel, String tag) {
    return 'Mordakte, Wochenkrimi „$titel“: am $tag richtig getippt.';
  }

  @override
  String get zeitung_bote_krimi_neu => 'Heute beginnt ein neuer Wochenkrimi.';

  @override
  String get zeitung_bote_krimi_ende => 'Heute steht drin, wer es war.';

  @override
  String get abzeichen_kiebitz => 'Kiebitz';

  @override
  String get abzeichen_kiebitz_text => 'Bei fünf Wochenkrimis richtig getippt.';

  @override
  String get ohr_tag => 'Band des Tages';

  @override
  String get ohr_tag_text =>
      'Für alle dasselbe, montags leicht, sonntags schwer.';

  @override
  String get ohr_tag_fertig =>
      'Für heute beschriftet. Morgen liegt ein neues da.';

  @override
  String ohr_serie(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Tage am Stück',
      one: 'Ein Tag am Stück',
    );
    return '$_temp0';
  }

  @override
  String get ohr_lose => 'Lose Bänder';

  @override
  String get ohr_lose_text =>
      'Ein ganzer Karton ohne Reihenfolge. Er wird nie leer.';

  @override
  String get ohr_leicht => 'Leicht';

  @override
  String get ohr_mittel => 'Mittel';

  @override
  String get ohr_schwer => 'Schwer';

  @override
  String ohr_lose_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n lose Bänder beschriftet',
      one: 'Ein loses Band beschriftet',
    );
    return '$_temp0';
  }

  @override
  String ohr_fund(int nr) {
    return 'Fund $nr';
  }

  @override
  String get zeitung_schein_band => 'Im Dunkeln lauschen: Wer geht da?';

  @override
  String get ermittlung_zurueck_nochmal =>
      'Noch einmal zurück, dann verlässt du das Kapitel. Dein Stand bleibt.';

  @override
  String get zeitung_sammel => 'Der Sammelband';

  @override
  String get zeitung_sammel_text =>
      'Was Frau Kiebitz in den letzten Wochen aufgeklärt hat, zum Selberlösen. Du blätterst weiter, wann du willst. Je früher dein Tipp stimmt, desto mehr Sterne gibt es für dein Büro.';

  @override
  String zeitung_sammel_stand(int n, int m) {
    return '$n von $m Fällen gelöst';
  }

  @override
  String zeitung_sammel_link(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Der Sammelband: $n Fälle zum Nachlösen',
      one: 'Der Sammelband: ein Fall zum Nachlösen',
      zero: 'Der Sammelband: alles gelöst',
    );
    return '$_temp0';
  }

  @override
  String zeitung_sammel_weiter(String tag) {
    return 'Weiter am $tag';
  }

  @override
  String get zeitung_sammel_ende => 'Alle Spuren sind beisammen.';

  @override
  String get zeitung_sammel_naechster => 'Nächster Fall';

  @override
  String zeitung_sammel_bis(String tag) {
    return 'Gelesen bis $tag';
  }

  @override
  String zeitung_sammel_teilen(String titel, String tag) {
    return 'Mordakte, Frau Kiebitz und „$titel“: am $tag richtig getippt.';
  }

  @override
  String get zeitung_sammel_neu => 'Aufschlagen';

  @override
  String get zeitung_roman => 'Der Fortsetzungsroman';

  @override
  String get zeitung_roman_auch => 'Auch zum Mitschreiben:';

  @override
  String zeitung_roman_teil(int n, int m) {
    return 'Teil $n von $m';
  }

  @override
  String zeitung_roman_von(String name) {
    return 'von $name';
  }

  @override
  String get zeitung_roman_briefe =>
      'Drei Briefe liegen bereit. Du entscheidest, welcher gedruckt wird.';

  @override
  String get zeitung_roman_post => 'Post für die Autorin';

  @override
  String get zeitung_roman_post_text =>
      'Einer wird abgedruckt. Danach richtet sich, wie es weitergeht.';

  @override
  String get zeitung_roman_drucken => 'Abdrucken';

  @override
  String get zeitung_roman_gedruckt => 'Abgedruckt';

  @override
  String get zeitung_roman_wort =>
      'Dem Setzer ist ein Wort heruntergefallen. Welches war es?';

  @override
  String get zeitung_roman_wort_erst =>
      'Im Text fehlt noch ein Wort. Setz es ein, dann geht die Post weiter.';

  @override
  String get zeitung_roman_notiz => 'Anmerkung der Autorin';

  @override
  String get zeitung_roman_redaktion => 'Aus der Redaktion';

  @override
  String get zeitung_roman_zurueck => 'Voriger Teil';

  @override
  String get zeitung_roman_vor => 'Nächster Teil';

  @override
  String zeitung_roman_schluesse(int n, int m) {
    return '$n von $m Schlüssen gefunden';
  }

  @override
  String get zeitung_roman_offen => 'Noch nicht gefunden';

  @override
  String get zeitung_roman_neu => 'Noch einmal von vorn';

  @override
  String get zeitung_roman_neu_text =>
      'Andere Briefe, anderer Schluss. Es kommt darauf an, wen du am häufigsten druckst.';

  @override
  String zeitung_roman_lohn(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Sterne für dein Büro',
      one: '$n Stern für dein Büro',
    );
    return '$_temp0';
  }

  @override
  String zeitung_roman_teilen(String titel, String schluss) {
    return '„$titel“, der Roman aus dem Laternenboten, hat bei mir diesen Schluss: $schluss. Und bei dir?';
  }

  @override
  String get alibi_titel => 'Das falsche Alibi';

  @override
  String get alibi_unter =>
      'Alle waren dabei, bis auf eine Person. Drei bis acht Leute, ein Gerät, zehn Minuten.';

  @override
  String get alibi_marke => 'Schnelles Spiel für die Runde';

  @override
  String get alibi_spielen => 'An den Tisch';

  @override
  String alibi_plakat_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Mal gespielt',
      one: '1 Mal gespielt',
    );
    return '$_temp0';
  }

  @override
  String get alibi_wer => 'Wer sitzt am Tisch?';

  @override
  String get alibi_was => 'Was wollt ihr spielen?';

  @override
  String get alibi_verhoer => 'Das Verhör';

  @override
  String get alibi_verhoer_text =>
      'Fragen, antworten, schwindeln. Eine Person weiß nicht, wo ihr wart.';

  @override
  String get alibi_geschichten => 'Zwei Geschichten';

  @override
  String get alibi_geschichten_text =>
      'Eine Person war woanders. Sie weiß es selbst nicht.';

  @override
  String get alibi_skizze => 'Die Skizze';

  @override
  String get alibi_skizze_text =>
      'Alle zeichnen an einem Bild. Eine Person rät, was es wird.';

  @override
  String get alibi_los => 'Los geht es';

  @override
  String get alibi_austeilen => 'Karten austeilen';

  @override
  String get alibi_verhoer_1 =>
      'Alle bekommen heimlich eine Eintrittskarte. Darauf steht, wo ihr wart und was du dort gemacht hast. Eine Karte ist leer.';

  @override
  String get alibi_verhoer_2 =>
      'Dann fragt das Spiel reihum. Antwortet so, dass man euch glaubt, aber nicht zu genau. Die leere Karte hört mit.';

  @override
  String get alibi_verhoer_3 =>
      'Am Schluss stimmt ihr ab. Wer erwischt wird, darf noch raten, wo ihr wart.';

  @override
  String get alibi_geschichten_1 =>
      'Alle bekommen einen Ort. Nur eine Person bekommt einen anderen, und die beiden sind sich sehr ähnlich.';

  @override
  String get alibi_geschichten_2 =>
      'Niemand weiß, wer das ist. Achtet darauf, wessen Antworten nicht zu euren passen.';

  @override
  String get alibi_geschichten_3 =>
      'Vielleicht bist du es selbst. Dann hilft nur noch Schwindeln.';

  @override
  String get alibi_skizze_1 =>
      'Alle sehen heimlich, was gezeichnet wird. Eine Person kennt nur das Thema.';

  @override
  String get alibi_skizze_2 =>
      'Ihr zeichnet reihum auf einem Blatt, immer nur einen Strich.';

  @override
  String get alibi_skizze_3 =>
      'Deutlich genug, dass man dir glaubt. Undeutlich genug, dass man es nicht errät.';

  @override
  String alibi_nur_fuer(String name) {
    return 'Nur für $name';
  }

  @override
  String alibi_weg(String name) {
    return 'Gib das Gerät an $name. Alle anderen schauen weg.';
  }

  @override
  String get alibi_finger =>
      'Leg den Finger auf die Karte. Sie liegt nur offen, solange er dort bleibt.';

  @override
  String get alibi_druecken =>
      'Halte die Karte gedrückt. Sie liegt nur offen, solange du drückst.';

  @override
  String get alibi_karte_zeigen => 'Karte aufdecken';

  @override
  String get alibi_karte_zu => 'Karte zudecken';

  @override
  String alibi_gemerkt(String name) {
    return 'Gemerkt, weiter an $name';
  }

  @override
  String get alibi_gemerkt_letzte => 'Gemerkt, es geht los';

  @override
  String get alibi_erst_ansehen => 'Erst die Karte ansehen';

  @override
  String alibi_du_warst(String wo) {
    return 'Du warst $wo.';
  }

  @override
  String get alibi_leer_titel => 'Nicht dabei';

  @override
  String get alibi_leer =>
      'Alle anderen waren am selben Ort. Finde heraus, wo, und lass dir nichts anmerken.';

  @override
  String get alibi_zwei_fuss => 'Eine Person war woanders. Vielleicht du.';

  @override
  String get alibi_motiv_text =>
      'Daran zeichnet ihr alle, immer nur einen Strich.';

  @override
  String get alibi_skizze_leer =>
      'Alle anderen kennen das Motiv. Zeichne mit und schau überzeugt.';

  @override
  String alibi_frage_an(String name) {
    return 'Frage an $name';
  }

  @override
  String alibi_mach_an(String name) {
    return '$name macht es vor';
  }

  @override
  String get alibi_alle => 'Alle zugleich';

  @override
  String get alibi_laut => 'Laut vorlesen, dann antworten.';

  @override
  String get alibi_alle_text =>
      'Lest die Karte vor. Auf drei machen es alle gleichzeitig.';

  @override
  String get alibi_weiter => 'Weiter';

  @override
  String get alibi_andere => 'Andere Karte';

  @override
  String get alibi_genug => 'Genug gehört';

  @override
  String get alibi_auf_drei => 'Eins, zwei, drei';

  @override
  String get alibi_jetzt => 'Jetzt!';

  @override
  String alibi_zeichnet(String name) {
    return '$name zeichnet';
  }

  @override
  String get alibi_ein_strich =>
      'Ein einziger Strich. Wenn du absetzt, ist er fertig.';

  @override
  String alibi_strich_nr(int n, int m) {
    return 'Strich $n von $m';
  }

  @override
  String get alibi_radieren => 'Noch einmal';

  @override
  String alibi_strich_weiter(String name) {
    return 'Weiter an $name';
  }

  @override
  String get alibi_bild_fertig => 'Das Bild ist fertig';

  @override
  String alibi_blatt(int n) {
    return 'Das gemeinsame Blatt mit $n Strichen';
  }

  @override
  String get alibi_beraten => 'Wer schwindelt?';

  @override
  String get alibi_beraten_text =>
      'Redet, beschuldigt, streitet alles ab. Sagt nur nicht laut, wo ihr wart.';

  @override
  String get alibi_beraten_skizze =>
      'Wessen Strich passt nicht ins Bild? Sagt nur nicht laut, was es werden sollte.';

  @override
  String get alibi_zeit_um => 'Die Zeit ist um';

  @override
  String get alibi_abstimmen => 'Geheim abstimmen';

  @override
  String get alibi_zeigen => 'Auf drei zeigen alle';

  @override
  String get alibi_zeigen_text =>
      'Finger bereit? Auf drei zeigt ihr alle auf eine Person.';

  @override
  String alibi_stimmt_ab(String name) {
    return '$name stimmt ab';
  }

  @override
  String get alibi_stimme_text => 'Wer hat das falsche Alibi?';

  @override
  String alibi_bin_ich(String name) {
    return 'Ich bin $name';
  }

  @override
  String get alibi_einwerfen => 'Zettel einwerfen';

  @override
  String alibi_zeigt_auf(String name) {
    return 'Auf wen zeigt $name?';
  }

  @override
  String get alibi_zaehlen => 'Die Zettel werden ausgezählt';

  @override
  String get alibi_echt => 'Echt';

  @override
  String get alibi_falsch => 'Falsch';

  @override
  String alibi_erwischt(String name) {
    return '$name ist enttarnt';
  }

  @override
  String alibi_entkommen(String name) {
    return '$name ist entkommen';
  }

  @override
  String alibi_stimmen(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Stimmen',
      one: '1 Stimme',
      zero: 'keine Stimme',
    );
    return '$_temp0';
  }

  @override
  String alibi_raet(String name) {
    return '$name darf noch raten';
  }

  @override
  String get alibi_raet_ort => 'Wo waren die anderen?';

  @override
  String get alibi_raet_motiv => 'Was sollte das Bild werden?';

  @override
  String alibi_regel(int a, int b) {
    return 'Richtig verdächtigt: $a Punkte. Unentdeckt geblieben: $b. Enttarnt und trotzdem richtig geraten: $a.';
  }

  @override
  String alibi_ihr_wart(String wo) {
    return 'Ihr wart $wo.';
  }

  @override
  String alibi_ihr_und(String wo, String name, String anders) {
    return 'Ihr wart $wo. $name war $anders.';
  }

  @override
  String alibi_motiv_war(String motiv) {
    return 'Das Motiv: $motiv';
  }

  @override
  String get alibi_schild => 'Falsches Alibi';

  @override
  String get alibi_ende_text =>
      'Das Protokoll ist geschlossen. Der Tee ist kalt geworden.';

  @override
  String get alibi_neuer_tisch => 'Tisch ändern';

  @override
  String get alibi_buch => 'Skizzenbuch';

  @override
  String get alibi_buch_text =>
      'Eure letzten gemeinsamen Bilder. Sie bleiben auf diesem Gerät.';

  @override
  String alibi_buch_falsch(String name) {
    return '$name hatte keine Ahnung, was das wird.';
  }

  @override
  String get alibi_buch_zu => 'Zurück an den Tisch';

  @override
  String get alibi_abbruch => 'Spiel beenden?';

  @override
  String get alibi_abbruch_text => 'Dann geht der Punktestand verloren.';

  @override
  String get alibi_abbruch_ja => 'Beenden';

  @override
  String get alibi_abbruch_nein => 'Weiterspielen';

  @override
  String get alibi_teilen => 'Ergebnis teilen';

  @override
  String alibi_teilen_text(String liste) {
    return 'Mordakte, Das falsche Alibi: $liste. Wem glaubt man beim nächsten Mal?';
  }

  @override
  String get alibi_unbekannt => 'Unbekannt';

  @override
  String get alibi_laut_mach =>
      'Laut vorlesen, dann vormachen. Ohne ein Wort dazu.';

  @override
  String get abzeichen_donner => 'Donner mit der Hand';

  @override
  String get abzeichen_donner_text =>
      'Bring in „Auf Sendung“ eine Folge zu Ende.';

  @override
  String get abzeichen_mikrofon => 'Goldenes Mikrofon';

  @override
  String get abzeichen_mikrofon_text =>
      'Sende drei Folgen, in denen jeder Einsatz auf den Punkt kommt.';

  @override
  String get abzeichen_sendeschluss => 'Und der Nebel lichtet sich';

  @override
  String get abzeichen_sendeschluss_text =>
      'Sende die ersten zehn Folgen von „Auf Sendung“.';

  @override
  String get send_leute => 'Wer steht am Tisch?';

  @override
  String send_leute_zahl(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Leute',
      one: 'Eine Person',
    );
    return '$_temp0';
  }

  @override
  String get send_leute_allein => 'Du hast den ganzen Tisch für dich.';

  @override
  String get send_leute_text =>
      'Jeder bekommt eigene Dinge und eine Farbe. Im Manuskript steht, wer dran ist.';

  @override
  String get send_geraete => 'Jeder am eigenen Gerät';

  @override
  String get send_geraete_text =>
      'Jedes Handy wird ein Stück vom Geräuschtisch. Im selben Zimmer oder jeder bei sich zu Hause.';

  @override
  String get send_blau => 'Blau';

  @override
  String get send_gelb => 'Gelb';

  @override
  String get send_gruen => 'Grün';

  @override
  String get send_rosa => 'Rosa';

  @override
  String get send_plan_titel => 'Wer macht was?';

  @override
  String get send_plan_text =>
      'So liegt der Tisch heute. Geht jemand mitten in der Sendung, springt das Studio ein.';

  @override
  String get send_plan_fern => 'Wir sitzen nicht im selben Zimmer';

  @override
  String get send_plan_fern_text =>
      'Jedes Gerät spielt die ganze Sendung. Am besten telefoniert ihr nebenbei.';

  @override
  String get send_plan_nah_text =>
      'Nur dieses Gerät macht Ton. Stell es laut und in die Mitte.';

  @override
  String get send_plan_ich => 'Ich mache auch Geräusche';

  @override
  String get send_plan_ich_text =>
      'Sonst ist dieses Gerät nur das Studio, etwa am Fernseher.';

  @override
  String send_plan_deins(String name) {
    return '$name schaltet gleich das rote Licht ein. Das hier ist dein Teil vom Tisch, probier ihn aus.';
  }

  @override
  String get send_plan_zu =>
      'Du hast diesmal nichts am Tisch. Hör zu und rate mit, wer es war.';

  @override
  String gemeinsam_warte_studio(String name) {
    return '$name teilt gerade den Tisch auf.';
  }

  @override
  String get send_wahl_runde =>
      'Beratet euch. Wen du antippst, der steht im Schluss.';

  @override
  String get send_wahl_gast =>
      'Tipp an, wen du verdächtigst. Die anderen sehen es, und das Studio entscheidet.';

  @override
  String send_punktgenau(int gut, int von) {
    return '$gut von $von auf den Punkt.';
  }

  @override
  String send_daneben(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n-mal danebengegriffen.',
      one: 'Einmal danebengegriffen.',
    );
    return '$_temp0';
  }

  @override
  String send_runde_unter(int nr) {
    return 'Folge $nr. Alle machen zusammen die Geräusche.';
  }

  @override
  String get send_uebung => 'Fingerübung';

  @override
  String get send_uebung_text =>
      'Ferdl liest alte Zettel vor, und am Tisch muss es sofort klingen. Es wird immer schneller, und es kommt immer mehr auf den Tisch. Drei Tassen Kaffee, dann ist Schluss.';

  @override
  String get send_uebung_los => 'Los';

  @override
  String get send_uebung_zu =>
      'Nach der ersten Folge räumt Poldi dafür den Tisch frei.';

  @override
  String send_uebung_rekord(int n) {
    return 'Bestes Ergebnis: $n';
  }

  @override
  String send_uebung_punkte(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Griffe',
      one: 'Ein Griff',
    );
    return '$_temp0';
  }

  @override
  String send_uebung_tassen(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Noch $n Tassen',
      one: 'Noch eine Tasse',
      zero: 'Keine Tasse mehr',
    );
    return '$_temp0';
  }

  @override
  String get send_uebung_neu => 'Poldi räumt um.';

  @override
  String send_uebung_nichts(String was) {
    return 'Nichts zu hören. Es wäre das hier gewesen: $was.';
  }

  @override
  String send_uebung_statt(String recht, String was) {
    return 'Das war: $was. Es wäre das hier gewesen: $recht.';
  }

  @override
  String get send_uebung_nochmal => 'Noch einmal';

  @override
  String get send_uebung_bestwert => 'So schnell war dieser Tisch noch nie.';

  @override
  String get send_uebung_bereit =>
      'Vier Dinge für den Anfang. Hör zu, greif zu.';

  @override
  String get send_schreib => 'Dein eigener Fall';

  @override
  String get send_schreib_vorwort =>
      'Frau Brandl hat Urlaub, das Blatt in der Maschine ist leer. Such dir aus, was fehlt, wer in der Nähe war und wie jeder klingt. Dann schick den Fall jemandem, der ihn lösen soll. Alle Stimmen und Geräusche sind schon da.';

  @override
  String get send_schreib_karte =>
      'Denk dir selbst einen Kurzkrimi aus und schick ihn Freunden. Sie machen die Geräusche und müssen herausfinden, wer es war.';

  @override
  String get send_schreib_los => 'Selbst schreiben';

  @override
  String get send_schreib_was => 'Was fehlt am Morgen?';

  @override
  String get send_schreib_worauf => 'Woran erkennt man den Täter?';

  @override
  String get send_schreib_stufe1 => 'Am Gang und an dem, was er bei sich hat';

  @override
  String get send_schreib_stufe2 => 'Dazu, womit er kommt';

  @override
  String get send_schreib_stufe3 => 'Dazu, wie er sich meldet';

  @override
  String get send_schreib_wetter => 'Und das Wetter?';

  @override
  String get send_schreib_gang => 'Geht so';

  @override
  String get send_schreib_mit => 'Hat bei sich';

  @override
  String get send_schreib_fort => 'Kommt mit';

  @override
  String get send_schreib_rein => 'Meldet sich';

  @override
  String get send_schreib_anders => 'anders als der Täter';

  @override
  String send_schreib_sagt(String satz) {
    return '„$satz“';
  }

  @override
  String get send_schreib_vorige => 'Zurückblättern';

  @override
  String get send_schreib_naechste => 'Weiterblättern';

  @override
  String get send_schreib_war => 'Hat es getan';

  @override
  String get send_schreib_war_nicht => 'War es nicht';

  @override
  String get send_schreib_leicht => 'Geht auf. Wer zuhört, hat es bald.';

  @override
  String get send_schreib_mittel => 'Geht auf. Da muss man gut hinhören.';

  @override
  String get send_schreib_schwer =>
      'Geht auf, und es ist gemein: Jeder weicht nur in einer Sache ab.';

  @override
  String send_schreib_gleich(String wer, String taeter) {
    return '$wer klingt genau wie $taeter. Ändere etwas an einem von beiden.';
  }

  @override
  String get send_schreib_stimme =>
      'Alle drei werden von derselben Person gesprochen, und im Studio steht sie nur einmal. Tausch jemanden aus.';

  @override
  String get send_schreib_schicken => 'Verschicken';

  @override
  String send_schreib_gruss(String titel) {
    return 'Mordakte, ein Kurzkrimi von mir: „$titel“. Mach die Geräusche und finde heraus, wer es war.';
  }

  @override
  String get send_schreib_probe => 'Selbst senden';

  @override
  String get send_schreib_runde => 'Zusammen spielen';

  @override
  String get send_schreib_wuerfeln => 'Anderer Fall';

  @override
  String get send_schreib_code => 'Am PC geht es auch mit dem Code:';

  @override
  String get send_schreib_weiter => 'Weiterschreiben';

  @override
  String get send_fall_oeffnen => 'Code eingeben';

  @override
  String get send_fall_frage =>
      'Hat dir jemand einen Fall geschrieben? Tippe hier den Code ein oder füge den ganzen Link ein.';

  @override
  String get send_fall_feld => 'Code oder Link';

  @override
  String get send_fall_los => 'Auf Sendung';

  @override
  String get send_fall_falsch =>
      'Zu diesem Code gibt es keinen Fall. Fehlt ein Zeichen?';

  @override
  String send_fall_von(String name) {
    return 'Ein Fall von $name';
  }

  @override
  String get send_fall_selbst => 'Zurückschreiben';

  @override
  String get send_kurz => 'Nebel in drei Minuten';

  @override
  String get send_kurz_text =>
      'Jeden Tag ein frischer Fall, für alle derselbe. Nachts kommt jemand und nimmt etwas mit, und du machst, wie es klingt. Danach kommen drei Verdächtige herein. Nur bei einem klingt alles genauso.';

  @override
  String get send_kurz_zu =>
      'Nach der ersten Folge darf der Kommissar täglich ins Programm.';

  @override
  String get send_kurz_heute => 'Der Fall von heute';

  @override
  String get send_kurz_noch => 'Noch ein Fall';

  @override
  String send_kurz_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Kurzkrimis gelöst',
      one: 'Ein Kurzkrimi gelöst',
    );
    return '$_temp0';
  }

  @override
  String get send_kurz_runde =>
      'Nebel in drei Minuten. Der Fall von heute, alle machen zusammen die Geräusche.';

  @override
  String get abzeichen_stammhoerer => 'Stammhörer';

  @override
  String get abzeichen_stammhoerer_text =>
      'Löse zwanzig Kurzkrimis mit Kommissar Nebel.';

  @override
  String get abzeichen_finger => 'Flinke Finger';

  @override
  String get abzeichen_finger_text =>
      'Schaffe fünfzig Griffe in einer Fingerübung.';

  @override
  String get send_titel => 'Auf Sendung';

  @override
  String get send_unter => 'Funkhaus Wien, 1958. Du machst die Geräusche.';

  @override
  String get send_marke => 'Zwanzig Live-Hörspiele';

  @override
  String get send_vorwort =>
      'Kokosnüsse sind ein Pferd, ein Blech ist Donner. Was im Manuskript rot steht, machst du. Klingt es anders, spielen die Schauspieler weiter, als hätte es so sein sollen. Und jede Woche fehlt dieselbe Seite: die, auf der steht, wer es war. Du kommst trotzdem darauf, denn jedes Geräusch war von dir.';

  @override
  String get send_beginnen => 'Ins Studio';

  @override
  String send_folge(int nr) {
    return 'Folge $nr';
  }

  @override
  String get send_geduld => 'Geduldige Regie';

  @override
  String get send_geduld_text =>
      'Das Stück wartet auf jeden Einsatz, so lange du brauchst.';

  @override
  String send_zu(int nr) {
    return 'Erst muss Folge $nr gelaufen sein.';
  }

  @override
  String send_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Folgen gesendet',
      one: 'Eine Folge gesendet',
      zero: 'Noch nichts gesendet',
    );
    return '$_temp0';
  }

  @override
  String get send_probe => 'Probier alles aus. Noch hört niemand zu.';

  @override
  String get send_licht => 'Rotes Licht an';

  @override
  String get send_gerede => 'Gleich auf Sendung';

  @override
  String get send_weiter => 'Weiter';

  @override
  String get send_auf_sendung => 'Auf Sendung';

  @override
  String get send_aus_sendung => 'Aus';

  @override
  String get send_manuskript => 'Manuskript';

  @override
  String get send_jetzt => 'Jetzt!';

  @override
  String get send_gleich => 'Gleich';

  @override
  String get send_still => 'Nichts anfassen';

  @override
  String get send_halten => 'Drücken und halten';

  @override
  String get send_lauf =>
      'Antippen hält es in Gang, Festhalten macht es still.';

  @override
  String get send_festhalten => 'Festhalten, bis es still ist';

  @override
  String get send_frei => 'Irgendetwas. Du entscheidest.';

  @override
  String get send_selbst => 'Das macht Poldi.';

  @override
  String get send_tasten =>
      'Die Tasten 1 bis 9 spielen den Tisch von links nach rechts.';

  @override
  String send_klingt(String was) {
    return 'klingt wie: $was';
  }

  @override
  String get send_gehoert => 'Was zu hören war';

  @override
  String get send_gehoert_text =>
      'Tippe auf eine Zeile, um sie noch einmal zu hören.';

  @override
  String send_mal(int n) {
    return '$n-mal';
  }

  @override
  String get send_nichts => 'nichts';

  @override
  String send_statt(String was) {
    return 'Zuerst war etwas anderes zu hören: $was.';
  }

  @override
  String get send_mitschnitt => 'Mitschnitt anhören';

  @override
  String get send_mitschnitt_text =>
      'Ferdl hat heimlich mitgeschnitten. Alles, auch das.';

  @override
  String get send_mitschnitt_halt => 'Anhalten';

  @override
  String get send_naechste => 'Nächste Folge';

  @override
  String get send_nochmal => 'Noch einmal senden';

  @override
  String get send_alle => 'Alle Folgen';

  @override
  String get send_post => 'Hörerpost';

  @override
  String send_quote(int p) {
    return '$p % der Einsätze saßen';
  }

  @override
  String send_lacher(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Leni hat $n-mal dazwischengelacht',
      one: 'Leni hat einmal dazwischengelacht',
      zero: 'Niemand hat dazwischengelacht',
    );
    return '$_temp0';
  }

  @override
  String get send_pause => 'Pause';

  @override
  String get send_pause_text => 'Die Schauspieler halten den Atem an.';

  @override
  String get send_fortsetzen => 'Weiter senden';

  @override
  String get send_gold => 'Jeder Einsatz auf den Punkt: ein goldenes Mikrofon.';

  @override
  String get send_richtig => 'Du hast es gewusst.';

  @override
  String get send_falsch =>
      'Es war jemand anderer. Beim nächsten Mal hörst du genauer hin.';

  @override
  String get send_kein_ton =>
      'Der Ton ist aus. Du kannst trotzdem senden: Alles, was gesagt wird, steht hier.';

  @override
  String get alibi_karte_frage =>
      'Eine Person hatte keine Ahnung, was es wird. Wer?';

  @override
  String get alibi_karte_teilen => 'Skizze verschicken';

  @override
  String get alibi_jeder => 'Jeder am eigenen Handy';

  @override
  String get alibi_jeder_text =>
      'Bis zu acht Leute. Jeder bekommt seine geheime Karte aufs eigene Gerät, gezeichnet wird auf einem gemeinsamen Blatt. Sitzt ihr nicht im selben Zimmer, ruft euch dazu an.';

  @override
  String alibi_noch(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Noch $n Leute, dann geht es los.',
      one: 'Noch eine Person, dann geht es los.',
    );
    return '$_temp0';
  }

  @override
  String alibi_stellt_auf(String name) {
    return '$name sucht gerade die Runden aus.';
  }

  @override
  String get alibi_du_dran => 'Du bist dran';

  @override
  String get alibi_du_mach => 'Mach es vor';

  @override
  String get alibi_du_antworte => 'Antworte laut, aber nicht zu genau.';

  @override
  String get alibi_du_vormachen => 'Alle schauen zu. Ohne ein Wort dazu.';

  @override
  String get alibi_hoer_zu => 'Hör gut hin. Passt das zu deiner Karte?';

  @override
  String get alibi_schau_zu => 'Schau gut hin. Weiß da jemand, was es wird?';

  @override
  String get alibi_geantwortet => 'Geantwortet';

  @override
  String get alibi_vorgemacht => 'Vorgemacht';

  @override
  String get alibi_meine_karte => 'Meine Karte';

  @override
  String get alibi_karte_weg => 'Karte einstecken';

  @override
  String get alibi_deine_karte => 'Deine Karte';

  @override
  String get alibi_deine_karte_text =>
      'Halte das Gerät so, dass niemand mitliest.';

  @override
  String get alibi_du_gemerkt => 'Gemerkt';

  @override
  String get alibi_du_zeichnest => 'Du zeichnest';

  @override
  String get alibi_strich_ab => 'Strich abgeben';

  @override
  String get alibi_gleich_du => 'Danach bist du dran.';

  @override
  String get alibi_urne => 'Dein Zettel ist in der Urne';

  @override
  String get alibi_ruht => 'Zu wenige am Tisch';

  @override
  String get alibi_ruht_text =>
      'Ab drei Leuten geht es weiter, genau dort, wo ihr wart.';

  @override
  String alibi_neu_gemischt(String name) {
    return '$name ist gegangen und hat das falsche Alibi mitgenommen. Es gibt neue Karten.';
  }

  @override
  String get alibi_zuschauen =>
      'Du bist ab der nächsten Runde dabei. Bis dahin darfst du zuhören.';

  @override
  String get alibi_du_raetst => 'Du darfst noch raten';

  @override
  String alibi_raet_noch(String name) {
    return '$name überlegt noch.';
  }

  @override
  String get alibi_fassung =>
      'Auf deinem Gerät ist eine andere Fassung des Spiels. Bringt alle Geräte auf den neuesten Stand, dann passen die Karten zusammen.';

  @override
  String get alibi_andere_runden => 'Andere Runden';

  @override
  String get alibi_ruf_aha => 'Aha!';

  @override
  String get alibi_ruf_nie => 'Das glaube ich dir nicht.';

  @override
  String get alibi_ruf_gut => 'Gute Antwort.';

  @override
  String get alibi_ruf_ich => 'Ich war das nicht!';

  @override
  String get alibi_ruf_was => 'Warte, was?';

  @override
  String get alibi_ruf_verdacht => 'Sehr verdächtig.';

  @override
  String get alibi_ruf_genau => 'Genau so war es.';

  @override
  String get alibi_ruf_schnell => 'Beeil dich!';

  @override
  String alibi_ruft(String name, String text) {
    return '$name: $text';
  }

  @override
  String get gemeinsam_zu_viele =>
      'In ein Kapitel passen höchstens vier Leute. Zu mehreren spielt ihr am besten „Das falsche Alibi“.';

  @override
  String get alibi_unter_jeder =>
      'Drei bis acht Leute, jeder am eigenen Handy.';

  @override
  String spurenweg_titel(String solo) {
    String _temp0 = intl.Intl.selectLogic(solo, {
      'ja': 'Deine Spuren',
      'other': 'Eure Spuren',
    });
    return '$_temp0';
  }

  @override
  String spurenweg_zahl(String heiss, String alle) {
    return '$heiss von $alle waren heiß.';
  }

  @override
  String spurenweg_meister(String solo, String n) {
    String _temp0 = intl.Intl.selectLogic(solo, {
      'ja': 'Ab $n heißen Spuren kannst du alles beweisen.',
      'other': 'Ab $n heißen Spuren könnt ihr alles beweisen.',
    });
    return '$_temp0';
  }

  @override
  String spurenweg_heiss(String option) {
    return 'Heiße Spur: $option';
  }

  @override
  String spurenweg_besser(String option) {
    return 'Heißer war: $option.';
  }

  @override
  String aufloesung_punkte_hinweis(String solo) {
    String _temp0 = intl.Intl.selectLogic(solo, {
      'ja': 'So oft bist du der heißen Spur gefolgt.',
      'other': 'So oft seid ihr der heißen Spur gefolgt.',
    });
    return '$_temp0';
  }

  @override
  String get zeuge_titel => 'Der Augenzeuge';

  @override
  String get zeuge_echt => 'So war es';

  @override
  String get zeuge_deins => 'Dein Bild';

  @override
  String get zeuge_gesucht => 'Gesucht';

  @override
  String get zeuge_stimmt => 'stimmt';

  @override
  String get zeuge_falsch => 'stimmt nicht';

  @override
  String get zeuge_unter =>
      'Ein Zug fährt vorbei. Hinter den hellen Fenstern sitzt jemand, und gleich danach wirst du gefragt.';

  @override
  String get zeuge_allein => 'Allein am Bahnübergang';

  @override
  String get zeuge_zusammen => 'Zusammen';

  @override
  String get zeuge_tag => 'Der Zug des Tages';

  @override
  String get zeuge_tag_text => 'Für alle derselbe. Dein erstes Ergebnis gilt.';

  @override
  String zeuge_tag_punkte(int n, int m) {
    return 'Heute $n von $m Punkten';
  }

  @override
  String get zeuge_bummel => 'Der Bummelzug';

  @override
  String get zeuge_bummel_text => 'Hält an jedem Fenster kurz an.';

  @override
  String get zeuge_eil => 'Der Eilzug';

  @override
  String get zeuge_eil_text =>
      'Wird vor den Fenstern nur langsamer. Bis zu drei sind hell.';

  @override
  String get zeuge_nacht => 'Der Nachtexpress';

  @override
  String get zeuge_nacht_text => 'Fährt durch. Bis zu vier Fenster sind hell.';

  @override
  String zeuge_beste(int n, int m) {
    return 'Bestes Ergebnis: $n von $m';
  }

  @override
  String get zeuge_tisch => 'Alle an einem Gerät';

  @override
  String get zeuge_tisch_text =>
      'Eine Person sieht den Zug und beschreibt, die anderen bauen. Jedes Mal nach einer neuen Regel.';

  @override
  String get zeuge_jeder_text =>
      'Zwei bis acht Leute. Alle bauen zugleich, danach hängen die Bilder nebeneinander.';

  @override
  String zeuge_fahrt_nr(int n, int m) {
    return 'Vorbeifahrt $n von $m';
  }

  @override
  String get zeuge_warte => 'Die Schranke ist zu';

  @override
  String zeuge_warte_text(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'Gleich kommt der Zug. Merk dir die Leute in allen $n hellen Fenstern.',
      one: 'Gleich kommt der Zug. Ein Fenster ist hell. Merk dir das Gesicht.',
    );
    return '$_temp0';
  }

  @override
  String get zeuge_los => 'Zug ab';

  @override
  String get zeuge_schau => 'Schau genau hin';

  @override
  String get zeuge_kommt => 'Der Zug fährt vorbei';

  @override
  String get zeuge_bau => 'Wen hast du gesehen?';

  @override
  String get zeuge_bau_text => 'Bau das Gesicht aus dem Fenster nach.';

  @override
  String zeuge_bau_fenster(String i) {
    String _temp0 = intl.Intl.selectLogic(i, {
      '0': 'Bau die Person aus dem ersten Fenster nach.',
      '1': 'Bau die Person aus dem zweiten Fenster nach.',
      '2': 'Bau die Person aus dem dritten Fenster nach.',
      'other': 'Bau die Person aus dem vierten Fenster nach.',
    });
    return '$_temp0';
  }

  @override
  String get zeuge_so => 'So sah die Person aus';

  @override
  String get zeuge_erkennen => 'Wer saß im Zug?';

  @override
  String get zeuge_erkennen_text =>
      'Tipp auf die richtige Person. Die anderen sehen ihr nur ähnlich.';

  @override
  String get zeuge_fremd => 'Wer saß nicht im Zug?';

  @override
  String get zeuge_fremd_text =>
      'Alle bis auf eine Person sind eben vorbeigefahren.';

  @override
  String get zeuge_noch_einer => 'Nein. Einen Versuch hast du noch.';

  @override
  String zeuge_treffer(int n, int m) {
    return '$n von $m Teilen stimmen';
  }

  @override
  String get zeuge_erkannt => 'Richtig erkannt';

  @override
  String get zeuge_verwechselt => 'Verwechselt';

  @override
  String zeuge_unterschied(String was) {
    return 'Der Unterschied: $was.';
  }

  @override
  String get zeuge_ende => 'Die Schranke geht hoch';

  @override
  String zeuge_punkte(int n, int m) {
    return '$n von $m Punkten';
  }

  @override
  String get zeuge_ende_0 =>
      'Der Schaffner glaubt dir, dass ein Zug vorbeigefahren ist.';

  @override
  String get zeuge_ende_1 => 'Das hilft weiter. Jedenfalls ein bisschen.';

  @override
  String get zeuge_ende_2 =>
      'Gute Augen. Die Wache hätte dich gern öfter am Bahnübergang.';

  @override
  String get zeuge_ende_3 =>
      'Dir entgeht nichts. Im Zug sind jetzt alle ein wenig nervös.';

  @override
  String get zeuge_nochmal => 'Noch ein Zug';

  @override
  String get zeuge_fahrplan => 'Zum Fahrplan';

  @override
  String get zeuge_teilen => 'Ergebnis verschicken';

  @override
  String zeuge_teilen_text(int n, int m, String reihe) {
    return 'Der Augenzeuge, Zug des Tages: $n von $m Punkten $reihe';
  }

  @override
  String get zeuge_weg => 'Den Bahnübergang verlassen?';

  @override
  String get zeuge_weg_text => 'Diese Fahrt zählt dann nicht.';

  @override
  String get zeuge_weg_ja => 'Weggehen';

  @override
  String get zeuge_weg_nein => 'Bleiben';

  @override
  String get zeuge_wie_1 =>
      'Eine Person nimmt das Gerät und sieht den Zug allein.';

  @override
  String get zeuge_wie_2 =>
      'Sie gibt das Gerät weiter und beschreibt das Gesicht, nach einer Regel, die alle kennen.';

  @override
  String get zeuge_wie_3 =>
      'Die anderen bauen, bis die Zeit um ist. Dann hängen beide Bilder nebeneinander.';

  @override
  String get zeuge_reihum => 'Reihum ist jedes Mal jemand anderes dran.';

  @override
  String get zeuge_zeit => 'Zeit zum Bauen';

  @override
  String zeuge_sekunden(int n) {
    return '$n Sekunden';
  }

  @override
  String get zeuge_t_los => 'Los geht es';

  @override
  String get zeuge_t_fenster => 'Wer setzt sich ans Fenster?';

  @override
  String get zeuge_t_fenster_text =>
      'Diese Person nimmt das Gerät. Alle anderen schauen weg.';

  @override
  String get zeuge_t_allein => 'Niemand schaut mit';

  @override
  String get zeuge_t_regel => 'Gib das Gerät weiter';

  @override
  String get zeuge_t_regel_text =>
      'Lies vorher deine Regel laut vor. Auf das Gerät schaust du erst wieder, wenn die Zeit um ist.';

  @override
  String get zeuge_t_andere => 'Andere Regel';

  @override
  String get zeuge_t_weiter => 'Weitergegeben, Zeit läuft';

  @override
  String get zeuge_t_bau => 'Baut, was ihr hört';

  @override
  String get zeuge_t_fertig => 'Fertig';

  @override
  String get zeuge_t_euer => 'Euer Bild';

  @override
  String get zeuge_t_naechste => 'Nächster Zug';

  @override
  String get zeuge_t_ende => 'Das Album ist voll';

  @override
  String get zeuge_t_ende_0 =>
      'Beschrieben wurde viel. Erkannt hätte niemand jemanden.';

  @override
  String get zeuge_t_ende_1 => 'Einzelne Hüte stimmen. Das ist ein Anfang.';

  @override
  String get zeuge_t_ende_2 =>
      'Mit euren Bildern findet die Wache die meisten. Die anderen melden sich beleidigt von selbst.';

  @override
  String get zeuge_t_ende_3 => 'So genau hat noch nie jemand hingehört.';

  @override
  String get zeuge_zeile =>
      'Ein Zug fährt vorbei, und du bist der einzige Mensch, der hingeschaut hat. Wer saß am Fenster?';

  @override
  String get zeuge_marke => 'Gesichter merken und nachbauen';

  @override
  String get zeuge_alle => 'Zum Fahrplan';

  @override
  String zeuge_plakat_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Züge des Tages gesehen',
      one: '1 Zug des Tages gesehen',
    );
    return '$_temp0';
  }

  @override
  String get zeuge_unter_jeder =>
      'Zwei bis acht Leute, jeder am eigenen Handy.';

  @override
  String get zeuge_hin => 'Zum Bahnübergang';

  @override
  String get zeuge_entwickelt => 'Das echte Foto kommt';

  @override
  String get zeuge_ruht_text =>
      'Zum Beschreiben braucht es noch jemanden, der baut. Sobald wieder zwei da sind, geht es weiter.';

  @override
  String get zeuge_j_1 =>
      'Reihum sieht eine Person den Zug, nur auf dem eigenen Handy.';

  @override
  String get zeuge_j_2 =>
      'Sie beschreibt das Gesicht nach einer verrückten Regel. Alle anderen bauen zugleich, jeder für sich.';

  @override
  String get zeuge_j_3 =>
      'Dann hängen alle Bilder nebeneinander. Punkte gibt es für jedes richtige Teil, auch für die Beschreibung.';

  @override
  String get zeuge_j_male => 'So oft sieht jede Person den Zug';

  @override
  String zeuge_j_mal(int n) {
    return '$n Mal';
  }

  @override
  String zeuge_j_gegangen(String name) {
    return '$name ist gegangen und hat das Gesicht mitgenommen. Hier kommt ein neues.';
  }

  @override
  String zeuge_j_sieht(String name) {
    return '$name sieht gerade den Zug';
  }

  @override
  String get zeuge_j_sieht_text =>
      'Gleich hörst du, wer am Fenster saß. Dann baust du.';

  @override
  String get zeuge_j_du => 'Du sitzt am Bahnübergang';

  @override
  String get zeuge_j_du_text =>
      'Nur du siehst den Zug. Gleich beschreibst du den anderen, wer am Fenster saß.';

  @override
  String get zeuge_j_regel => 'Deine Regel';

  @override
  String get zeuge_j_regel_text =>
      'So musst du die Person beschreiben. Das Foto behältst nur du.';

  @override
  String get zeuge_j_anfangen => 'Ich fange an';

  @override
  String get zeuge_j_beschreib => 'Beschreib das Gesicht';

  @override
  String get zeuge_j_beschreib_text =>
      'Alle bauen gerade. Wer fertig ist, hat oben einen Haken.';

  @override
  String zeuge_j_beschreibt(String name) {
    return '$name beschreibt';
  }

  @override
  String get zeuge_j_abgegeben => 'Dein Bild ist abgegeben';

  @override
  String get zeuge_j_galerie => 'Wer hat gut zugehört?';

  @override
  String zeuge_j_beschrieb(String name, String regel) {
    return '$name hatte die Regel: $regel';
  }

  @override
  String get zeuge_j_wertung =>
      'Ein Punkt je richtigem Teil. Wer beschreibt, bekommt so viel wie die anderen im Schnitt.';

  @override
  String get zeuge_ende_j =>
      'Alle Züge sind durch. Die Bilder darfst du behalten, die Gesichter nicht.';

  @override
  String get zeuge_ehre_auge => 'Hört am genauesten hin';

  @override
  String get zeuge_ehre_zunge => 'Beschreibt am besten';

  @override
  String get zeuge_ruf_langsam => 'Langsamer, bitte!';

  @override
  String get zeuge_ruf_farbe => 'Welche Farbe?';

  @override
  String get zeuge_ruf_hut => 'Hut oder kein Hut?';

  @override
  String get zeuge_ruf_haare => 'Und die Haare?';

  @override
  String get zeuge_ruf_nochmal => 'Noch mal von vorn.';

  @override
  String get zeuge_ruf_klar => 'Ich sehe es genau vor mir.';

  @override
  String get zeitung_schein_sender => 'Heute Nacht funkt jemand. Wo?';

  @override
  String get zeitung_schein_tisch => 'Beim Essen lügt jemand ohne Fahrkarte';

  @override
  String get zeitung_schein_kurz => 'Ein Krimi, und du machst den Ton';

  @override
  String get zeitung_schein_zug => 'Augen auf: Wer saß am Fenster?';

  @override
  String ohr_fund_von(Object name) {
    return 'Fund von $name';
  }

  @override
  String get ohr_schicken => 'Band verschicken';

  @override
  String ohr_schicken_text(Object kiste, Object sterne) {
    return 'Ein Band aus dem Karton, „$kiste“: Wer geht da im Dunkeln? Ich habe $sterne. Setz Kopfhörer auf und hör selbst.';
  }

  @override
  String ohr_schicken_tag(Object sterne) {
    return 'Das Band des Tages: Wer geht da im Dunkeln? Ich habe $sterne. Setz Kopfhörer auf und hör selbst.';
  }

  @override
  String get abzeichen_weltreise => 'Weltreise';

  @override
  String get abzeichen_weltreise_text =>
      'Bring Fräulein Fips wieder nach Hause.';

  @override
  String get send_takt_hoer => 'Zuhören …';

  @override
  String get send_takt_du => 'Jetzt du, im selben Takt';

  @override
  String get send_staffel1 => 'Kommissar Nebel';

  @override
  String get send_staffel2 => 'Fräulein Fips verreist';

  @override
  String get send_staffel2_unter =>
      'Zweite Staffel, Herbst 1959 bis Frühling 1960';

  @override
  String get send_staffel2_text =>
      'Derselbe Tisch, aber nichts klingt mehr wie gelernt: Die Kokosnuss ist ein Herz, das Donnerblech ein Gletscher, und das Pferd fährt zur See. Zehn neue Fälle auf Reisen.';

  @override
  String get send_staffel2_zu => 'Beginnt, sobald Folge 10 gelaufen ist.';

  @override
  String get send_band_schicken => 'Mitschnitt verschicken';

  @override
  String send_band_gruss(String titel) {
    return 'Ich war auf Sendung! Hör dir „$titel“ an, alle Geräusche sind von mir. Auch die falschen.';
  }

  @override
  String get send_band => 'Mitschnitt';

  @override
  String send_band_von(String name) {
    return 'Mitschnitt von $name';
  }

  @override
  String get send_band_ende => 'Das war die Sendung';

  @override
  String get send_band_ende_text =>
      'Jedes Geräusch war von Hand gemacht, live und ohne zweiten Versuch. Kannst du das auch?';

  @override
  String get send_band_selbst => 'Selbst ins Studio';

  @override
  String get send_band_nochmal => 'Noch einmal anhören';

  @override
  String get send_band_fremd => 'Dieses Band läuft hier nicht';

  @override
  String get send_band_fremd_text =>
      'Es stammt aus einer anderen Fassung des Spiels, oder beim Kopieren ging etwas verloren. Lass dir den Link noch einmal schicken.';

  @override
  String get peil_titel => 'Der Peilwagen';

  @override
  String get peil_unter => 'Wo es still wird, dort wohnt er';

  @override
  String get peil_vorwort =>
      'Wien, Herbst 1959. In der Landstraße senden Leute, die nicht senden dürfen. Ein Bub vom Dachboden, ein Bäcker um vier Uhr früh, jemand aus der Gondel des Riesenrads. Du bist das neue Paar Ohren im grauen Wagen der Post. Dreh den Rahmen, bis nichts mehr zu hören ist, zieh deine Striche in den Stadtplan und läute an der richtigen Tür.';

  @override
  String get peil_kopfhoerer =>
      'Mit Ton am schönsten. Der Zeiger und die Mitschrift zeigen alles auch ohne.';

  @override
  String get peil_beginnen => 'Einsteigen';

  @override
  String get peil_weiter => 'Weiter';

  @override
  String get peil_ueberspringen => 'Überspringen';

  @override
  String get peil_losfahren => 'Losfahren';

  @override
  String get peil_karte => 'Stadtplan. Pfeiltasten wählen ein Ziel.';

  @override
  String get peil_rad => 'Peilrahmen';

  @override
  String get peil_himmel => 'NOSW';

  @override
  String get peil_zeiger => 'Empfang';

  @override
  String get peil_still => 'still';

  @override
  String get peil_laut => 'laut';

  @override
  String get peil_welle => 'Welle';

  @override
  String get peil_nichts => '… Rauschen …';

  @override
  String get peil_vorher => 'Noch ist nichts zu hören.';

  @override
  String get peil_ziel => 'Haus oder Ecke antippen';

  @override
  String get peil_ziel_ecke => 'Ecke antippen';

  @override
  String get peil_hin_frei => 'Hinfahren';

  @override
  String get peil_laeuten_frei => 'Läuten';

  @override
  String get peil_strich_frei => 'Strich ziehen';

  @override
  String get peil_warten => 'Bis drei Uhr warten';

  @override
  String get peil_morgen => 'Morgen um dieselbe Zeit';

  @override
  String get peil_tipp => 'Frau Vrba fragen';

  @override
  String get peil_wischen => 'Strich weg';

  @override
  String get peil_t_links => 'Rahmen links';

  @override
  String get peil_t_rechts => 'Rahmen rechts';

  @override
  String get peil_t_wechsel => 'Plan oder Rahmen';

  @override
  String get peil_lern_drehen =>
      'Dreh das Rad, bis der Zeiger ganz links bei „still“ liegt.';

  @override
  String get peil_lern_strich =>
      'Hier ist es still: In dieser Richtung wohnt er. Zieh den Strich.';

  @override
  String get peil_lern_fahren =>
      'Tipp auf eine Ecke, die weit neben dem Strich liegt, und fahr hin.';

  @override
  String get peil_lern_haus =>
      'Zwei Striche kreuzen sich. Tipp auf das Haus dort und läute.';

  @override
  String get peil_platz =>
      'Such dir eine Ecke aus, an der ihr um drei stehen sollt.';

  @override
  String get peil_formular =>
      'Post- und Telegraphenverwaltung, Funküberwachung';

  @override
  String get peil_genehmigt => 'Genehmigung';

  @override
  String get peil_genehmigt_text =>
      'Frau Vrba hat noch alte Formulare. Der Sender darf weitersenden.';

  @override
  String get peil_warnung => 'Verwarnung';

  @override
  String get peil_warnung_text => 'Kein Akt, aber eine Bedingung.';

  @override
  String get peil_anzeige => 'Anzeige';

  @override
  String get peil_anzeige_text =>
      'So steht es in der Vorschrift. Ingenieur Sperl schreibt mit.';

  @override
  String get peil_gold =>
      'Goldener Kopfhörer: schnell, ohne falsche Tür und ohne zu fragen.';

  @override
  String get peil_e_zeit => 'Gefunden nach';

  @override
  String get peil_e_striche => 'Striche';

  @override
  String get peil_e_falsch => 'Falsche Türen';

  @override
  String get peil_e_tipps => 'Frau Vrba gefragt';

  @override
  String get peil_naechste => 'Nächste Nacht';

  @override
  String get peil_nochmal => 'Noch einmal';

  @override
  String get peil_heim => 'In die Garage';

  @override
  String peil_grad(int grad) {
    return '$grad Grad';
  }

  @override
  String peil_hin(int min) {
    return 'Hinfahren, $min Min.';
  }

  @override
  String peil_laeuten(int min) {
    return 'Läuten, $min Min.';
  }

  @override
  String peil_strich(int min) {
    return 'Strich ziehen, $min Min.';
  }

  @override
  String peil_rest(int min) {
    return 'sendet noch $min Min.';
  }

  @override
  String peil_abend(int nr, int min) {
    return '$nr. Abend, noch $min Min.';
  }

  @override
  String peil_freund(String ort) {
    return 'Dreh den Rahmen, bis der Strich genau durch „$ort“ geht.';
  }

  @override
  String peil_akt(int nr) {
    return 'Akt $nr';
  }

  @override
  String peil_minuten(int min) {
    return '$min Minuten';
  }

  @override
  String peil_e_abende(int n) {
    return '$n Abenden';
  }

  @override
  String peil_sterne(int n) {
    return '$n von 3 Sternen';
  }

  @override
  String get peil_marke => 'Wien bei Nacht';

  @override
  String get peil_alle => 'Alle Nächte';

  @override
  String get peil_tag => 'Der Sender des Tages';

  @override
  String get peil_tag_text =>
      'Heute Nacht sendet jemand. Für alle derselbe, an derselben Tür.';

  @override
  String get peil_tag_fertig => 'Gefunden. Morgen sendet jemand anderer.';

  @override
  String get peil_lose => 'Lose Nächte';

  @override
  String get peil_lose_text =>
      'Kleine Sender an gewürfelten Türen, so viele du willst.';

  @override
  String get peil_noch_eine => 'Noch eine Nacht';

  @override
  String get peil_wohnen => 'Wer alles sendet';

  @override
  String get peil_wohnen_text =>
      'Tipp auf ein Gesicht, um den Sender noch einmal in Ruhe zu hören.';

  @override
  String get peil_wohnen_leer =>
      'Noch hängt hier niemand. Wen du findest, der bekommt sein Bild auf den Plan.';

  @override
  String peil_stand(int n) {
    return '$n von 16 Nächten';
  }

  @override
  String peil_weiterfahren(int nr) {
    return 'Weiter mit Nacht $nr';
  }

  @override
  String peil_lose_nr(int nr) {
    return 'Lose Nacht $nr';
  }

  @override
  String peil_lose_von(String name) {
    return 'Lose Nacht von $name';
  }

  @override
  String peil_lose_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n gefunden',
      one: '1 gefunden',
    );
    return '$_temp0';
  }

  @override
  String peil_nachhoeren(String name) {
    return 'Nachhören: $name';
  }

  @override
  String peil_zu(int nr) {
    return 'Erst Nacht $nr';
  }

  @override
  String peil_schicken_text(int min, String sterne) {
    return 'Der Peilwagen: Ich habe den Sender nach $min Minuten gefunden. $sterne Findest du ihn schneller?';
  }

  @override
  String peil_schicken_tag(int min, String sterne) {
    return 'Der Peilwagen, Sender des Tages: gefunden nach $min Minuten. $sterne';
  }

  @override
  String peil_hin_kurz(int min) {
    return 'Hin, $min Min.';
  }

  @override
  String get peil_ziel_kurz => 'Ziel antippen';

  @override
  String get abzeichen_antenne => 'Es zieht';

  @override
  String get abzeichen_antenne_text => 'Finde den ersten geheimen Sender.';

  @override
  String get abzeichen_genehmigung => 'Nummer sieben';

  @override
  String get abzeichen_genehmigung_text =>
      'Erteile sieben Genehmigungen aus dem Jahr einunddreißig.';

  @override
  String get abzeichen_haeferl => 'Drei Uhr früh';

  @override
  String get abzeichen_haeferl_text =>
      'Finde heraus, wer jede Nacht zwei Häferl hinstellt.';

  @override
  String get abzeichen_nachtzulage => 'Nachtzulage';

  @override
  String get abzeichen_nachtzulage_text =>
      'Finde fünfundzwanzig Sender in losen Nächten.';

  @override
  String get jagd_titel => 'Die Fuchsjagd';

  @override
  String get jagd_unter => 'Einer flieht mit dem Sender, die anderen peilen';

  @override
  String get jagd_vorwort =>
      'Der Fuchs funkt von Ecke zu Ecke seine Nachricht. Nach jedem Stück fahren alle gleichzeitig: Er höchstens zwei Ecken, jeder Wagen auch. Wer ihm in den Weg kommt, hat ihn. Hat er alles gesagt, ist er entwischt.';

  @override
  String get jagd_jagen => 'Den Fuchs jagen';

  @override
  String get jagd_jagen_text =>
      'Zehn Füchse, einer schlauer als der andere. Allein oder zusammen vor einem Gerät.';

  @override
  String get jagd_fliehen => 'Selbst der Fuchs sein';

  @override
  String get jagd_fliehen_text =>
      'Zwei oder drei Wagen vom Computer sind dir auf den Fersen.';

  @override
  String get jagd_runde => 'Jeder am eigenen Gerät';

  @override
  String get jagd_runde_text =>
      'Zwei bis fünf Leute: Einer ist der Fuchs, die anderen sitzen in den Wagen und reden sich ab. Der Fuchs hört mit.';

  @override
  String get jagd_leicht => 'Zwei müde Wagen';

  @override
  String get jagd_mittel => 'Zwei wache Wagen';

  @override
  String get jagd_schwer => 'Drei wache Wagen';

  @override
  String get jagd_los => 'Auf die Jagd';

  @override
  String jagd_zu(int nr) {
    return 'Erst Jagd $nr';
  }

  @override
  String jagd_nr(int nr) {
    return 'Jagd $nr';
  }

  @override
  String jagd_von_nr(int nr) {
    return 'Runde $nr';
  }

  @override
  String jagd_wagen(int nr) {
    return 'Wagen $nr';
  }

  @override
  String get jagd_nachricht => 'Seine Nachricht';

  @override
  String get jagd_nachricht_du => 'Deine Nachricht';

  @override
  String jagd_noch(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Noch $n Stücke',
      one: 'Noch ein Stück',
      zero: 'Alles gesagt',
    );
    return '$_temp0';
  }

  @override
  String get jagd_strich => 'Strich ziehen';

  @override
  String get jagd_strich_neu => 'Strich neu ziehen';

  @override
  String jagd_hin(String ort) {
    return 'Nach: $ort';
  }

  @override
  String get jagd_bleiben => 'Hier stehen bleiben';

  @override
  String get jagd_waehle => 'Ecke antippen';

  @override
  String jagd_wartet(String wer) {
    return 'Es fehlt noch: $wer';
  }

  @override
  String get jagd_ohne => 'Nicht länger warten';

  @override
  String get jagd_unterwegs => 'Alle fahren …';

  @override
  String get jagd_lern_drehen =>
      'Dreh das Rad, bis der Zeiger ganz links bei „still“ liegt. Dann zieh den Strich.';

  @override
  String get jagd_lern_fahren =>
      'Tipp auf eine helle Ecke. Dorthin fährt dieser Wagen, höchstens zwei Ecken weit.';

  @override
  String get jagd_lern_kreuz =>
      'Wo sich die Striche kreuzen, war er eben. Stell ihm diesen Wagen dorthin, wo er jetzt hinwill.';

  @override
  String get jagd_lern_fuchs =>
      'Du hast gesendet, jetzt wissen sie ungefähr, wo du bist. Tipp auf eine helle Ecke und verschwinde.';

  @override
  String get jagd_dach =>
      'Auf einem goldenen Dach gehen zwei Stücke auf einmal hinaus.';

  @override
  String get jagd_senden => 'Dorthin und senden';

  @override
  String get jagd_senden_hier => 'Hier bleiben und senden';

  @override
  String get jagd_fluestern => 'Flüstern';

  @override
  String get jagd_fluestern_text => 'Nur wer nahe steht, hört dich.';

  @override
  String get jagd_vollgas => 'Vollgas';

  @override
  String get jagd_vollgas_text => 'Diesmal drei Ecken statt zwei.';

  @override
  String get jagd_doppel => 'Tonband';

  @override
  String get jagd_doppel_text =>
      'Läuft dort, wo du eben warst. Ihr Strich zeigt genau zwischen euch.';

  @override
  String jagd_mal(int n) {
    return 'noch $n×';
  }

  @override
  String jagd_naechster(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Der nächste Wagen steht $n Ecken weit weg.',
      one: 'Der nächste Wagen steht eine Ecke weit weg.',
    );
    return '$_temp0';
  }

  @override
  String get jagd_erwischt => 'Erwischt!';

  @override
  String get jagd_entwischt => 'Entwischt!';

  @override
  String jagd_erwischt_von(int nr, String wer) {
    return '$wer hat den Fuchs in Runde $nr.';
  }

  @override
  String jagd_entwischt_text(int nr) {
    return 'Der Fuchs hat in $nr Runden alles gesagt.';
  }

  @override
  String get jagd_film => 'So war es wirklich';

  @override
  String get jagd_film_weiter => 'Zum Ergebnis';

  @override
  String get jagd_e_runden => 'Runden';

  @override
  String get jagd_e_gesagt => 'Gesagt';

  @override
  String jagd_e_von(int alle, int n) {
    return '$n von $alle';
  }

  @override
  String get jagd_e_daecher => 'Hohe Dächer';

  @override
  String get jagd_e_knapp => 'Knapp vorbei';

  @override
  String get jagd_nochmal => 'Noch einmal jagen';

  @override
  String get jagd_naechste => 'Nächster Fuchs';

  @override
  String get jagd_wieder => 'Noch einmal fliehen';

  @override
  String get jagd_zurueck => 'Zurück';

  @override
  String get jagd_vrba => 'Frau Vrba fragen';

  @override
  String jagd_stand(int n) {
    return '$n von 10 Füchsen';
  }

  @override
  String jagd_flucht_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n-mal entwischt',
      one: 'Einmal entwischt',
    );
    return '$_temp0';
  }

  @override
  String get jagd_fuchs => 'Fuchs';

  @override
  String get jagd_computer => 'Computer';

  @override
  String get jagd_du_bist => 'Du bist der Fuchs';

  @override
  String jagd_dein_wagen(int nr) {
    return 'Du sitzt in Wagen $nr';
  }

  @override
  String get jagd_wer_fuchs => 'Wer ist der Fuchs?';

  @override
  String get jagd_wer_fuchs_text =>
      'Tipp auf den Namen. Leere Wagen lenkt der Computer, damit immer wenigstens zwei auf der Jagd sind.';

  @override
  String get jagd_beginnen => 'Bis hundert zählen';

  @override
  String jagd_warte(String name) {
    return '$name teilt die Wagen ein.';
  }

  @override
  String get jagd_reihum => 'Der Nächste ist der Fuchs';

  @override
  String get jagd_punkte => 'Punkte';

  @override
  String get jagd_punkte_text =>
      'Der Fuchs bekommt einen Punkt für jedes gesendete Stück. Wer ihn fängt, bekommt fünf.';

  @override
  String get jagd_karte => 'Plan';

  @override
  String get jagd_wechsel => 'Plan oder Rahmen';

  @override
  String get jagd_frei => 'Fuchsjagd';

  @override
  String get peil_plan_ganz => 'Den ganzen Plan zeigen';

  @override
  String get peil_plan_nah => 'Näher heran';

  @override
  String get abzeichen_fuchsbau => 'Fuchsbau';

  @override
  String get abzeichen_fuchsbau_text => 'Such alle zehn Füchse der Fuchsjagd.';

  @override
  String get abzeichen_reineke => 'Reineke';

  @override
  String get abzeichen_reineke_text =>
      'Entwisch in der Fuchsjagd fünfmal als Fuchs.';

  @override
  String get wette_titel => 'Um die Wette';

  @override
  String get wette_text =>
      'Zwei bis acht Leute, jeder am eigenen Handy. Alle bekommen dieselbe Aufgabe aus dem Rätselkabinett, und die Uhr läuft.';

  @override
  String get wette_unter =>
      'Zwei bis acht Leute, dieselbe Aufgabe, wer ist schneller?';

  @override
  String get wette_hin => 'Zum Schrank';

  @override
  String get wette_1 =>
      'Wer hinten liegt, öffnet eine von drei Schubladen. Die anderen dürfen sich etwas wünschen.';

  @override
  String get wette_2 =>
      'Dann lösen alle dieselbe Aufgabe. Hat es jemand geschafft, läuft für die anderen die Zeit.';

  @override
  String get wette_3 =>
      'Wer fertig ist, spielt den anderen einen Streich. Oder zwei.';

  @override
  String get wette_streiche => 'Streiche';

  @override
  String get wette_mit => 'Erlaubt';

  @override
  String get wette_ohne => 'Heute nicht';

  @override
  String get wette_los => 'Schrank aufschließen';

  @override
  String get wette_du => 'Du suchst aus';

  @override
  String get wette_du_text =>
      'Welche Schublade soll es sein? Die Gesichter zeigen, was sich die anderen wünschen.';

  @override
  String wette_wunsch(String name) {
    return 'Tippe auf die Schublade, die du dir wünschst. $name entscheidet.';
  }

  @override
  String get wette_gleich =>
      'Gleich geht es los. Alle bekommen dieselbe Aufgabe.';

  @override
  String wette_hat(String name) {
    return '$name hat es!';
  }

  @override
  String wette_passt(String name) {
    return '$name gibt auf.';
  }

  @override
  String wette_noch(String zeit) {
    return 'Noch $zeit';
  }

  @override
  String wette_geschafft(String zeit) {
    return 'Geschafft in $zeit';
  }

  @override
  String get wette_vorbei => 'Diesmal nicht';

  @override
  String get wette_vorbei_text =>
      'Die Aufgabe kommt zurück in die Schublade und schämt sich ein bisschen.';

  @override
  String get wette_knobelt => 'knobelt noch';

  @override
  String get wette_schick => 'Spiel ihnen einen Streich';

  @override
  String wette_uebrig(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Du hast $n.',
      one: 'Einer geht noch.',
      zero: 'Das war es mit den Streichen.',
    );
    return '$_temp0';
  }

  @override
  String get wette_streich_tier => 'Tier';

  @override
  String get wette_streich_licht => 'Licht aus';

  @override
  String get wette_streich_fleck => 'Kaffee';

  @override
  String get wette_streich_flieger => 'Flieger';

  @override
  String wette_streich_tier_satz(String name) {
    return '$name hat die Tür offen gelassen.';
  }

  @override
  String wette_streich_licht_satz(String name) {
    return '$name macht das Licht aus.';
  }

  @override
  String wette_streich_fleck_satz(String name) {
    return '$name hat Kaffee mitgebracht. Hoppla.';
  }

  @override
  String wette_streich_flieger_satz(String name) {
    return '$name faltet Papierflieger.';
  }

  @override
  String get wette_regel =>
      'Ohne Hilfe drei Punkte, gelöst zwei, mit Hilfe einen. Die Schnellsten bekommen zwei dazu, die Zweiten einen.';

  @override
  String get wette_ehre_hand => 'Die schnellsten Hände';

  @override
  String get wette_ehre_sauber => 'Die sauberste Arbeit';

  @override
  String get wette_ruht_text =>
      'Allein gewinnt man immer. Sobald wieder zwei da sind, geht es weiter.';

  @override
  String get wette_ruf_gleich => 'Gleich hab ich es!';

  @override
  String get wette_ruf_hae => 'Was soll das sein?';

  @override
  String get wette_ruf_gemein => 'Das war gemein!';

  @override
  String get wette_ruf_stark => 'Stark!';

  @override
  String get wette_ruf_leicht => 'Viel zu leicht!';

  @override
  String get wette_ruf_nochmal => 'Das zahl ich dir heim!';

  @override
  String get wette_kurz =>
      'Jeder am eigenen Handy. Alle bekommen dieselbe Aufgabe, und die Uhr läuft.';

  @override
  String get bunt_titel => 'Der bunte Abend';

  @override
  String get bunt_marke => 'Ein ganzer Abend für die Runde';

  @override
  String get bunt_text =>
      'Zwei bis acht Leute, jeder am eigenen Handy oder alle an einem. Philomena Samt führt durch ein Programm aus allen Partyspielen. Dazu zwölf Abende, an denen hinter dem Vorhang etwas fehlt.';

  @override
  String get bunt_unter =>
      'Alle Partyspiele in einem Programm, mit einem Punktestand für alles';

  @override
  String get bunt_hin => 'Zur Bühne';

  @override
  String get bunt_1 =>
      'Große und kleine Nummern wechseln sich ab. Raten, zeichnen, flunkern, knobeln, alles kommt vor.';

  @override
  String get bunt_2 =>
      'Jede große Nummer bringt fünf, drei oder zwei Punkte. Wer dabei war, bekommt immer einen.';

  @override
  String get bunt_3 =>
      'Die letzte Nummer zählt doppelt. Bis dahin ist nichts entschieden.';

  @override
  String get bunt_laenge => 'Wie lang?';

  @override
  String bunt_nummern(int n) {
    return '$n Nummern';
  }

  @override
  String get bunt_los => 'Vorhang auf';

  @override
  String bunt_nummer(int n, int von) {
    return 'Nummer $n von $von';
  }

  @override
  String get bunt_programm => 'Das Programm';

  @override
  String get bunt_doppelt => 'zählt doppelt';

  @override
  String get bunt_vonuns => 'Wer von uns?';

  @override
  String get bunt_vonuns_text =>
      'Tippe auf eine Person. Zwei Punkte, wenn die meisten so denken wie du.';

  @override
  String bunt_vonuns_einig(String wer) {
    return 'Ganz klar: $wer';
  }

  @override
  String get bunt_vonuns_uneinig => 'Da ist sich niemand einig';

  @override
  String bunt_vonuns_urkunde(String wer) {
    return 'Ein Punkt für $wer, zwei für alle, die das auch fanden.';
  }

  @override
  String get bunt_vonuns_niemand =>
      'Alle meinen jemand anderen. Dafür gibt es keine Punkte, aber Gesprächsstoff.';

  @override
  String get bunt_glas => 'Das volle Glas';

  @override
  String get bunt_glas_schau => 'Schau genau hin';

  @override
  String get bunt_glas_schau_text =>
      'Gleich trägt Philomena das Glas wieder weg.';

  @override
  String bunt_glas_frage(String was) {
    return 'Wie viele $was waren im Glas?';
  }

  @override
  String get bunt_glas_gib => 'So viele waren es';

  @override
  String bunt_glas_loesung(int n, String was) {
    return 'Es waren $n $was';
  }

  @override
  String get bunt_glas_loesung_text =>
      'Drei Punkte für die beste Schätzung, zwei und einer für die nächsten. Wer genau trifft, bekommt einen dazu.';

  @override
  String get bunt_glas_knoepfe => 'Knöpfe';

  @override
  String get bunt_glas_murmeln => 'Murmeln';

  @override
  String get bunt_glas_muttern => 'Schraubenmuttern';

  @override
  String get bunt_glas_bonbons => 'Bonbons';

  @override
  String get bunt_zwoelf => 'Punkt zwölf';

  @override
  String get bunt_zwoelf_text =>
      'Der Zeiger läuft einmal herum. Unterwegs geht das Licht aus. Tippe, wenn er wieder oben steht.';

  @override
  String get bunt_zwoelf_los => 'Zeiger loslassen';

  @override
  String get bunt_zwoelf_jetzt => 'Jetzt!';

  @override
  String get bunt_zwoelf_loesung => 'So nah an zwölf';

  @override
  String bunt_zwoelf_frueh(String zeit) {
    return '$zeit s zu früh';
  }

  @override
  String bunt_zwoelf_spaet(String zeit) {
    return '$zeit s zu spät';
  }

  @override
  String get bunt_zwoelf_genau => 'Auf den Punkt';

  @override
  String get bunt_tat => 'Auf frischer Tat';

  @override
  String get bunt_tat_text =>
      'Tippe auf jedes Fenster, in dem der Einbrecher steht. Fünfmal schaut er heraus. Alle anderen wohnen dort.';

  @override
  String get bunt_tat_los => 'Ich passe auf';

  @override
  String bunt_tat_noch(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Noch $n-mal',
      one: 'Noch einmal',
    );
    return '$_temp0';
  }

  @override
  String get bunt_tat_strafe => 'Der wohnt hier! +1 s';

  @override
  String get bunt_tat_loesung => 'Die schnellsten Finger';

  @override
  String bunt_sekunden(String zeit) {
    return '$zeit s';
  }

  @override
  String get bunt_naechste_text =>
      'Drei Punkte für die Besten, danach zwei und einer.';

  @override
  String get bunt_abgegeben => 'Abgegeben';

  @override
  String get bunt_ruht_text =>
      'Allein ist es nur eine Probe. Sobald wieder zwei da sind, geht der Vorhang auf.';

  @override
  String get bunt_ehre_zugnummer => 'Die Zugnummer des Abends';

  @override
  String get bunt_ehre_klein => 'Groß in den kleinen Nummern';

  @override
  String get bunt_ehre_munde => 'In aller Munde';

  @override
  String get bunt_ehre_treu => 'Das treueste Publikum';

  @override
  String get bunt_zugabe => 'Zugabe';

  @override
  String get bunt_ruf_applaus => 'Applaus!';

  @override
  String get bunt_ruf_bravo => 'Bravo!';

  @override
  String get bunt_ruf_buh => 'Buh!';

  @override
  String get bunt_ruf_glueck => 'Reines Glück!';

  @override
  String get bunt_ruf_spannend => 'Ist das spannend!';

  @override
  String bunt_plakat_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Abende gespielt',
      one: 'Ein Abend gespielt',
    );
    return '$_temp0';
  }

  @override
  String get bunt_plakat_zeile =>
      'Trommle deine Leute zusammen. Jeder nimmt das eigene Handy, den Rest sagt Philomena Samt an.';

  @override
  String bunt_tat_fenster(int n) {
    return 'Fenster $n';
  }

  @override
  String get bunt_tat_dieb => 'der Einbrecher';

  @override
  String get bunt_tat_katze => 'die Katze';

  @override
  String get bunt_tat_oma => 'die Großmutter';

  @override
  String get bunt_tat_geist => 'das Gespenst';

  @override
  String get warte_laedt => 'Gleich geht es los …';

  @override
  String get warte_fehler =>
      'Hier fehlt gerade etwas. Vielleicht ist das Netz kurz weg.';

  @override
  String get handgriff_protokoll_auftrag =>
      'Such den nächsten Satz aus und tipp ihn.';

  @override
  String get handgriff_protokoll_hilfe =>
      'Such den nächsten Satz aus. Dann tippst du links und rechts im Wechsel.';

  @override
  String get handgriff_protokoll_tippe => 'Tipp links und rechts im Wechsel.';

  @override
  String get handgriff_protokoll_wagen => 'Schieb den Wagen nach rechts.';

  @override
  String get handgriff_protokoll_klemmt => 'Streich die Hebel nach unten.';

  @override
  String get handgriff_protokoll_band => 'Dreh an der Spule.';

  @override
  String get handgriff_protokoll_punkt =>
      'Halt gedrückt, hol aus und lass los.';

  @override
  String get handgriff_protokoll_frueh => 'Der Satz ist noch nicht dran.';

  @override
  String get handgriff_protokoll_zart => 'Das war zu zart. Hol weiter aus.';

  @override
  String get handgriff_protokoll_tipp_satz =>
      'Dieser Zettel ist als Nächstes dran.';

  @override
  String get handgriff_protokoll_tipp_selbst =>
      'Sieh zu, der Satz tippt sich zu Ende.';

  @override
  String get handgriff_magnettafel_auftrag =>
      'Häng die Zettel dahin, wo ihre Spuren sind.';

  @override
  String get handgriff_magnettafel_hilfe =>
      'Zieh einen Zettel vom Boden an seinen Platz.';

  @override
  String get handgriff_magnettafel_tanz => 'Schieb hoch, was rutscht!';

  @override
  String get handgriff_magnettafel_noch => 'Ein paar liegen wieder unten.';

  @override
  String get handgriff_magnettafel_falsch => 'Der gehört woandershin.';

  @override
  String get handgriff_magnettafel_tipp_paar =>
      'Dieser Zettel gehört an diesen Platz.';

  @override
  String get handgriff_magnettafel_tipp_halt =>
      'Du hältst alles auf einmal fest.';

  @override
  String get handgriff_drahtschatten_auftrag =>
      'Dreh den Draht im Licht, bis sein Schatten ein Bild wird.';

  @override
  String get handgriff_drahtschatten_hilfe =>
      'Nimm ein Knäuel vom Tisch, dann dreh es im Licht.';

  @override
  String get handgriff_drahtschatten_ordnen =>
      'Zieh die Zeilen in die richtige Reihenfolge, dann stemple.';

  @override
  String get handgriff_drahtschatten_frueh => 'Diese Zeile steht zu weit oben.';

  @override
  String get handgriff_drahtschatten_tipp_dreh =>
      'Der Draht dreht sich ein Stück von selbst.';

  @override
  String get handgriff_drahtschatten_tipp_zeile =>
      'Eine Zeile rückt an ihren Platz.';

  @override
  String get handgriff_kuerzen_auftrag => 'Such den nächsten Satz aus.';

  @override
  String get handgriff_kuerzen_streich =>
      'Streich alles durch, was keiner braucht.';

  @override
  String get handgriff_kuerzen_klopf =>
      'Die Leitung ist weg. Klopf auf die Gabel.';

  @override
  String get handgriff_kuerzen_hilfe => 'Welcher Zettel kommt zuerst?';

  @override
  String get handgriff_kuerzen_zulang =>
      'Das ist zu lang. Streich, was keiner braucht.';

  @override
  String get handgriff_kuerzen_frueh => 'Der kommt noch nicht dran.';

  @override
  String get handgriff_kuerzen_fehlt => 'Ohne das Wort versteht es keiner.';

  @override
  String get handgriff_kuerzen_tipp_zettel =>
      'Dieser Zettel ist als Nächstes dran.';

  @override
  String get handgriff_kuerzen_tipp_streich =>
      'Ein paar Wörter sind schon weg.';

  @override
  String get handgriff_fragestreifen_auftrag =>
      'Zieh an den Streifen, bis die Frage stimmt.';

  @override
  String get handgriff_fragestreifen_hilfe =>
      'Zieh an den Streifen und drück auf das Fragezeichen. Es antwortet jemand genau auf das, was dasteht.';

  @override
  String get handgriff_fragestreifen_tipp =>
      'Auf diesem Streifen steht noch das falsche Stück.';

  @override
  String get handgriff_milchglas_auftrag =>
      'Stell dir vor, wie es von drinnen aussieht.';

  @override
  String get handgriff_milchglas_hilfe =>
      'Tipp einen Schatten an oder schieb ihn zur Seite. Zuletzt darf nur noch einer dastehen.';

  @override
  String get handgriff_milchglas_wischen => 'Wisch die Scheibe frei.';

  @override
  String get handgriff_milchglas_fluestern =>
      'Zieh den richtigen Zettel zum Schatten.';

  @override
  String get handgriff_milchglas_tipp =>
      'Wer hier steht, den versteht man nicht.';

  @override
  String get handgriff_steckdosen_auftrag => 'Was war zusammen zu viel?';

  @override
  String get handgriff_steckdosen_hilfe =>
      'Zieh einen Stecker in eine freie Dose. Tipp ihn an, dann kommt er wieder heraus.';

  @override
  String get handgriff_steckdosen_tipp_raus =>
      'Dieser Stecker war nicht schuld.';

  @override
  String get handgriff_steckdosen_tipp_rein => 'Dieser Stecker gehört dazu.';

  @override
  String handgriff_steckdosen_schild(String watt) {
    return 'höchstens $watt W';
  }

  @override
  String get handgriff_zweimonde_auftrag =>
      'Stell die Figur dorthin, wo man sie gesehen hat.';

  @override
  String get handgriff_zweimonde_hilfe =>
      'Zieh die Figur in ein Zimmer. Tipp sie an, dann dreht sie sich um.';

  @override
  String get handgriff_zweimonde_drehen =>
      'Hier ist es richtig, aber die Figur sieht in die falsche Richtung. Tipp sie an.';

  @override
  String get handgriff_zweimonde_tipp => 'Hier muss die Figur stehen.';

  @override
  String get handgriff_tischdecken_auftrag =>
      'Deck den Tisch für alle, die kommen.';

  @override
  String get handgriff_tischdecken_hilfe =>
      'Sieh in die Fenster, wer da wohnt. Dann stell Teller hin und läute die Glocke.';

  @override
  String get handgriff_tischdecken_tipp_fenster => 'Sieh nach, wer hier wohnt.';

  @override
  String get handgriff_tischdecken_tipp_hin => 'Hier fehlt noch ein Teller.';

  @override
  String get handgriff_tischdecken_tipp_weg => 'Dieser Teller ist zu viel.';

  @override
  String get handgriff_tischdecken_tipp_glocke =>
      'Alles steht. Läute die Glocke.';

  @override
  String get handgriff_faehrte_auftrag =>
      'Geh der Spur nach und lies, was geschehen ist.';

  @override
  String get handgriff_faehrte_hilfe =>
      'Zieh die Laterne über den Hof. Nur in ihrem Licht siehst du die Abdrücke.';

  @override
  String get handgriff_faehrte_lupe =>
      'Tipp einen Abdruck an. Aus der Nähe sieht man mehr.';

  @override
  String handgriff_faehrte_schild(int nummer) {
    return 'Zieh das Schild mit der $nummer an seine Spur. Die älteste bekommt die 1.';
  }

  @override
  String get handgriff_faehrte_oben =>
      'Nein. Sieh dort nach, wo sich die Spuren treffen. Der obere Abdruck ist der jüngere.';

  @override
  String get handgriff_faehrte_spitzen =>
      'Nein. Achte darauf, wohin die Spitzen zeigen.';

  @override
  String get handgriff_faehrte_rechts =>
      'Ein rechter Stiefel. Alle Stollen sind da.';

  @override
  String get handgriff_faehrte_links =>
      'Ein linker Stiefel. Alle Stollen sind da.';

  @override
  String get handgriff_faehrte_luecke =>
      'Ein linker Stiefel. Hinten fehlt ein Stollen.';

  @override
  String get handgriff_faehrte_schuh => 'Eine glatte Sohle mit einem Absatz.';

  @override
  String get handgriff_faehrte_pfote => 'Eine Pfote mit feinen Krallen.';

  @override
  String get handgriff_faehrte_tipp => 'Hier geht die Spur weiter.';

  @override
  String get handgriff_faehrte_tipp_tuer => 'Hier hört die Spur auf.';

  @override
  String get handgriff_faehrte_tipp_schild =>
      'An diese Spur gehört das Schild.';

  @override
  String get handgriff_faehrte_tipp_dunkel =>
      'Hierhin hast du noch nicht geleuchtet.';

  @override
  String get handgriff_faehrte_torhaus => 'Torhaus';

  @override
  String get handgriff_faehrte_tor => 'Burgtor';

  @override
  String get handgriff_faehrte_turm => 'Turm';

  @override
  String get handgriff_faehrte_keller => 'Kellerhals';

  @override
  String get handgriff_stoppuhr_auftrag => 'Miss nach, wer wem hinterhergeht.';

  @override
  String get handgriff_stoppuhr_hilfe =>
      'Tipp etwas an, sobald es schlägt. Dann tipp an, was danach schlägt.';

  @override
  String get handgriff_stoppuhr_start =>
      'Warte, bis etwas schlägt, und tipp es sofort an.';

  @override
  String get handgriff_stoppuhr_laeuft =>
      'Die Stoppuhr läuft. Tipp das Nächste an, sobald es schlägt.';

  @override
  String get handgriff_stoppuhr_daneben =>
      'Das schlägt gerade nicht. Warte auf den Schlag.';

  @override
  String get handgriff_stoppuhr_vergessen =>
      'Niemand hat gestoppt. In einer Viertelstunde schlägt es wieder.';

  @override
  String get handgriff_stoppuhr_nein =>
      'Nein. Das schlägt zu einer anderen Zeit.';

  @override
  String get handgriff_stoppuhr_selbst =>
      'Eine Uhr stellt sich nicht nach sich selbst. Such weiter.';

  @override
  String get handgriff_stoppuhr_tipp =>
      'Miss, wie spät das hier schlägt. Fang mit etwas an, das du schon kennst.';

  @override
  String get handgriff_stoppuhr_tipp_wem => 'Danach richten sich alle anderen.';

  @override
  String get handgriff_landkarte_auftrag =>
      'Leg jedes Zeichen dorthin, wo es hingehört.';

  @override
  String get handgriff_landkarte_hilfe =>
      'Zieh ein Zeichen auf die Karte, dorthin, wo du es wiederfindest.';

  @override
  String get handgriff_landkarte_nimm => 'Nimm das nächste Zeichen.';

  @override
  String get handgriff_landkarte_wohin =>
      'Wo auf der Karte findest du das wieder?';

  @override
  String get handgriff_landkarte_fahr =>
      'Zieh weiter, immer die Linie entlang.';

  @override
  String get handgriff_landkarte_falsch =>
      'Hier ist etwas anderes eingezeichnet.';

  @override
  String get handgriff_landkarte_leer => 'Hier ist nichts eingezeichnet.';

  @override
  String get handgriff_landkarte_nirgends =>
      'Das gibt es auf dieser Karte nirgends.';

  @override
  String get handgriff_landkarte_nochmal => 'Davon gibt es noch eins.';

  @override
  String get handgriff_landkarte_rest =>
      'Ein Zeichen ist übrig. Zieh es dahin, wo die Karte abgeschnitten ist.';

  @override
  String get handgriff_landkarte_fetzen =>
      'Unter dem Rahmen klemmt etwas. Zieh es herunter.';

  @override
  String get handgriff_landkarte_tipp =>
      'Dieses Zeichen gehört dorthin, wo es leuchtet.';

  @override
  String get handgriff_scherenschnitt_auftrag =>
      'Schneid den Umriss aus, möglichst in einem Zug.';

  @override
  String get handgriff_scherenschnitt_los =>
      'Setz die Schere an, wo es leuchtet, und fahr mit ihr einmal herum.';

  @override
  String get handgriff_scherenschnitt_links =>
      'Zähl von links, einen Platz nach dem anderen.';

  @override
  String get handgriff_scherenschnitt_ansetzen =>
      'Nimm die Schere und führ sie an der Linie entlang.';

  @override
  String get handgriff_scherenschnitt_weiter =>
      'Setz wieder an der Schere an und schneid weiter.';

  @override
  String get handgriff_scherenschnitt_abgesetzt =>
      'Hier hast du abgesetzt. Das sieht man dem Papier an.';

  @override
  String get handgriff_scherenschnitt_glatt =>
      'In einem Zug geschnitten. Kein einziges Absetzen.';

  @override
  String get handgriff_scherenschnitt_kerben =>
      'Da ist es. Wo du abgesetzt hast, sieht man es am Rand.';

  @override
  String get handgriff_scherenschnitt_tipp =>
      'Die Schere zeigt, wohin es geht. Lass den Finger auf dem Papier.';

  @override
  String get handgriff_kerbzettel_auftrag =>
      'Leg den zerschnittenen Bogen wieder zusammen.';

  @override
  String get handgriff_kerbzettel_los =>
      'Zieh ein Stück an seinen Platz. Antippen dreht es.';

  @override
  String get handgriff_kerbzettel_passtnicht =>
      'Hier greifen die Wellen nicht ineinander.';

  @override
  String get handgriff_kerbzettel_verdreht =>
      'Dreh es erst richtig herum. Antippen genügt.';

  @override
  String get handgriff_kerbzettel_faecher =>
      'Halt ein Blatt über ein Stück. Beim richtigen siehst du das Loch nicht mehr.';

  @override
  String get handgriff_kerbzettel_hell =>
      'Das Blatt ist zu hell. Man sieht das Loch noch.';

  @override
  String get handgriff_kerbzettel_dunkel =>
      'Das Blatt ist zu dunkel. Man sieht das Loch noch.';

  @override
  String get handgriff_kerbzettel_jetzt => 'jetzt';

  @override
  String get handgriff_kerbzettel_ganz => 'So gehört es zusammen.';

  @override
  String get handgriff_kerbzettel_tipp =>
      'Dieses Stück gehört dorthin, wo es leuchtet. Dreh es, bis sein Rand passt.';

  @override
  String get handgriff_kerbzettel_tippfarbe =>
      'Dieses Blatt hat dieselbe Farbe wie das Papier darüber.';

  @override
  String get handgriff_haelften_auftrag =>
      'Leg zu jeder linken Hälfte die rechte.';

  @override
  String get handgriff_haelften_los =>
      'Zieh eine lose Hälfte neben eine linke. Dann lies laut.';

  @override
  String handgriff_haelften_satz(String satz) {
    return '„$satz“';
  }

  @override
  String get handgriff_haelften_kette =>
      'Alle liegen beieinander. Zieh an der Kette, dann geht unter dem Glas das Licht an.';

  @override
  String get handgriff_haelften_spalt =>
      'Wo Licht durch den Schnitt fällt, gehören sie nicht zusammen.';

  @override
  String get handgriff_haelften_ganz =>
      'Kein Spalt mehr. Jeder Satz ist wieder ganz.';

  @override
  String get handgriff_haelften_tipp => 'Diese beiden gehören zusammen.';

  @override
  String get handgriff_kurbelrechner_auftrag =>
      'Rechne nach, bis du den Fehler findest.';

  @override
  String handgriff_kurbelrechner_posten(
    String stueck,
    String ware,
    String preis,
  ) {
    return '$stueck $ware zu je $preis';
  }

  @override
  String handgriff_kurbelrechner_bezahlt(String summe) {
    return 'bezahlt: $summe';
  }

  @override
  String handgriff_kurbelrechner_fehlt(String summe) {
    return 'fehlt: $summe';
  }

  @override
  String get handgriff_kurbelrechner_los =>
      'Leg eine Rechnung vor die Maschine. Antippen genügt.';

  @override
  String handgriff_kurbelrechner_vor(String zahl, int mal) {
    String _temp0 = intl.Intl.pluralLogic(
      mal,
      locale: localeName,
      other: '$mal Mal',
      one: 'einmal',
    );
    return 'Stell oben $zahl ein und kurble $_temp0.';
  }

  @override
  String handgriff_kurbelrechner_zurueck(String zahl, int mal) {
    String _temp0 = intl.Intl.pluralLogic(
      mal,
      locale: localeName,
      other: '$mal Mal',
      one: 'einmal',
    );
    return 'Stell oben $zahl ein und kurble $_temp0 rückwärts.';
  }

  @override
  String get handgriff_kurbelrechner_schlitten =>
      'Schieb unten den Schlitten weiter. Dann zählt jede Umdrehung zehn.';

  @override
  String get handgriff_kurbelrechner_klemmt =>
      'Da sperrt sie. Weniger als nichts kann sie nicht.';

  @override
  String get handgriff_kurbelrechner_stimmt => 'Stimmt genau. Die nächste.';

  @override
  String get handgriff_kurbelrechner_voll =>
      'So voll war es am Anfang. Jetzt wird abgezogen.';

  @override
  String get handgriff_kurbelrechner_mehr =>
      'Das ist mehr, als bezahlt wurde. Zieh das Bezahlte ab.';

  @override
  String get handgriff_kurbelrechner_ganz => 'Da ist der Fehler.';

  @override
  String get handgriff_buecherwand_auftrag => 'Such das richtige Buch.';

  @override
  String get handgriff_buecherwand_los =>
      'Schieb die Leiter, oder tipp dorthin, wo du hinwillst.';

  @override
  String handgriff_buecherwand_titel(String titel) {
    return '„$titel“';
  }

  @override
  String get handgriff_buecherwand_klemmt => 'Es klemmt. Zieh noch einmal.';

  @override
  String get handgriff_buecherwand_ganz => 'Da ist es.';

  @override
  String get handgriff_buecherwand_tipp =>
      'In diesem Regal steht es. Das Schild leuchtet.';

  @override
  String get handgriff_buecherwand_staub =>
      'Auf den Brettern liegt Staub. Such die Stelle, wo keiner liegt.';

  @override
  String get handgriff_buecherwand_leer_a =>
      'Ein Buch ohne Titel. Es schweigt darüber.';

  @override
  String get handgriff_buecherwand_leer_b =>
      'Nur Zahlen. Jemand hat sie alle nachgezählt.';

  @override
  String get handgriff_buecherwand_leer_c =>
      'Sehr schwer, sehr klug, sehr leer.';

  @override
  String get handgriff_stofflupe_auftrag =>
      'Find die richtigen Leute auf dem Bild.';

  @override
  String get handgriff_stofflupe_los =>
      'Zieh die Lupe über das Bild. Das blaue Glas zeigt die echten Farben.';

  @override
  String get handgriff_stofflupe_kreis =>
      'Tipp in die Lupe, um jemanden einzukreisen.';

  @override
  String get handgriff_stofflupe_richtig => 'Genau. So jemand war gesucht.';

  @override
  String get handgriff_stofflupe_farbe =>
      'Der Stoff würde passen. Die Farbe nicht.';

  @override
  String get handgriff_stofflupe_stoff =>
      'Nein. Sieh dir noch einmal an, woraus es ist.';

  @override
  String get handgriff_stofflupe_schon => 'Hier ist schon ein Kringel.';

  @override
  String get handgriff_stofflupe_ganz =>
      'Alle gefunden. Und das Bild hat seine Farben zurück.';

  @override
  String get handgriff_stofflupe_tipp =>
      'Leg das blaue Glas unter die Lupe. Dann siehst du Stoff und Farbe zugleich.';

  @override
  String get handgriff_stofflupe_hier => 'Sieh hier einmal ganz genau hin.';

  @override
  String get handgriff_packen_auftrag => 'Pack alles ein, was mitsoll.';

  @override
  String get handgriff_packen_los =>
      'Zieh die Dinge in den Koffer. Antippen dreht sie.';

  @override
  String get handgriff_packen_klein =>
      'Kleines sucht sich selbst eine Lücke. Einmal antippen genügt.';

  @override
  String get handgriff_packen_passt => 'Da ist kein Platz.';

  @override
  String get handgriff_packen_klemmt => 'Zum Drehen ist es hier zu eng.';

  @override
  String get handgriff_packen_nein => 'Das bleibt hier.';

  @override
  String get handgriff_packen_voll => 'Alles drin. Drück auf den Deckel!';

  @override
  String get handgriff_packen_auf => 'Er springt wieder auf. Noch einmal!';

  @override
  String get handgriff_packen_fast => 'Fast. Einmal noch, mit beiden Händen!';

  @override
  String get handgriff_packen_ganz => 'Zu! Und nichts schaut heraus.';

  @override
  String get handgriff_packen_tipp =>
      'Fang mit dem Sperrigen an. Das Kleine findet später immer noch eine Lücke.';

  @override
  String get handgriff_packen_hier => 'Genau dorthin gehört es.';

  @override
  String get handgriff_laermstreifen_auftrag =>
      'Mach die Geräusche noch einmal und such sie auf dem Streifen.';

  @override
  String get handgriff_laermstreifen_los =>
      'Nimm ein Ding und lass es klingen. Die Feder schreibt mit.';

  @override
  String get handgriff_laermstreifen_zettel =>
      'Zieh den Streifen unter dem Zettel durch, bis zur richtigen Zeit.';

  @override
  String get handgriff_laermstreifen_schuetteln => 'Hin und her schütteln.';

  @override
  String get handgriff_laermstreifen_ruehren => 'Immer im Kreis rühren.';

  @override
  String get handgriff_laermstreifen_fallen => 'Hochheben und loslassen.';

  @override
  String get handgriff_laermstreifen_halten => 'Den Finger darauf lassen.';

  @override
  String get handgriff_laermstreifen_klopfen => 'Dreimal klopfen.';

  @override
  String get handgriff_laermstreifen_da => 'ist da';

  @override
  String get handgriff_laermstreifen_fehlt => 'fehlt';

  @override
  String get handgriff_laermstreifen_passt =>
      'Zacken auf Zacken. Das hat das Gerät gehört.';

  @override
  String get handgriff_laermstreifen_glatt =>
      'Eine glatte Linie, sonst nichts. Das hat das Gerät nicht gehört.';

  @override
  String get handgriff_laermstreifen_zeit =>
      'Auf dem Zettel steht eine andere Zeit.';

  @override
  String get handgriff_laermstreifen_echo =>
      'Dieselbe Form, nur zur falschen Zeit.';

  @override
  String get handgriff_laermstreifen_nurlinie =>
      'Hier ist doch nur eine glatte Linie.';

  @override
  String get handgriff_laermstreifen_dochda =>
      'Sieh durch den Zettel. Da steht es doch.';

  @override
  String get handgriff_laermstreifen_ohne =>
      'Erst ein Geräusch machen. Dann hast du etwas zum Vergleichen.';

  @override
  String get handgriff_laermstreifen_frage =>
      'Ab wann ist die Linie ganz glatt? Zieh sie dorthin und nimm den Rotstift.';

  @override
  String get handgriff_laermstreifen_schonglatt =>
      'Hier ist sie schon glatt. Wo fängt das an?';

  @override
  String get handgriff_laermstreifen_nochnicht =>
      'Hier zittert die Linie noch.';

  @override
  String get handgriff_laermstreifen_ganz =>
      'Jetzt steht fest, was das Gerät gehört hat und was nicht.';

  @override
  String get handgriff_laermstreifen_tippanfang =>
      'Hier hört das Zittern auf. Nimm den Rotstift.';

  @override
  String get handgriff_laermstreifen_tipphier =>
      'Das ist die richtige Zeit. Siehst du unter dem Zettel dieselbe Form?';

  @override
  String get handgriff_kantenprobe_auftrag =>
      'Womit wurde das Papier abgetrennt? Probier es aus.';

  @override
  String get handgriff_kantenprobe_los => 'Nimm ein Werkzeug aus dem Kasten.';

  @override
  String get handgriff_kantenprobe_ziehen =>
      'Zieh es auf dem Papier an der Linie entlang, von links nach rechts.';

  @override
  String get handgriff_kantenprobe_probe =>
      'Deine Probe liegt im Fach. Leg sie unter die Lupe.';

  @override
  String get handgriff_kantenprobe_nochmal => 'Mach es noch einmal genauso.';

  @override
  String get handgriff_kantenprobe_schere => 'Schere';

  @override
  String get handgriff_kantenprobe_messer => 'Messer';

  @override
  String get handgriff_kantenprobe_lineal => 'Lineal';

  @override
  String get handgriff_kantenprobe_hand => 'Hand';

  @override
  String get handgriff_kantenprobe_falz => 'Falzbein';

  @override
  String get handgriff_kantenprobe_wasser => 'Pinsel';

  @override
  String get handgriff_kantenprobe_zacken => 'Zackenrad';

  @override
  String get handgriff_kantenprobe_kranich => 'Kranichschere';

  @override
  String get handgriff_kantenprobe_fisch => 'Fischschere';

  @override
  String get handgriff_kantenprobe_stick => 'Stickschere';

  @override
  String get handgriff_kantenprobe_gebiss => 'Zähne';

  @override
  String get handgriff_kantenprobe_hatschuppen =>
      'An deiner Kante kleben Schuppen. An der alten nicht.';

  @override
  String get handgriff_kantenprobe_keineschuppen =>
      'An der alten Kante kleben Schuppen. An deiner nicht.';

  @override
  String get handgriff_kantenprobe_hatbiss =>
      'Deine Kante sieht abgebissen aus. Die alte nicht.';

  @override
  String get handgriff_kantenprobe_keinbiss =>
      'Die alte Kante sieht abgebissen aus. Deine nicht.';

  @override
  String get handgriff_kantenprobe_hatboegen =>
      'Deine Kante hat lauter kleine Bögen. Die alte nicht.';

  @override
  String get handgriff_kantenprobe_keineboegen =>
      'Die alte Kante hat lauter kleine Bögen. Deine nicht.';

  @override
  String get handgriff_kantenprobe_hatscharte =>
      'Deine Kante hüpft an einer Stelle. Die alte nicht.';

  @override
  String get handgriff_kantenprobe_keinescharte =>
      'Die alte Kante ist gerade und hüpft an einer einzigen Stelle. Deine nicht.';

  @override
  String get handgriff_kantenprobe_zuglatt =>
      'Deine Kante ist zu glatt. An der alten stehen Fasern hoch.';

  @override
  String get handgriff_kantenprobe_zupelzig =>
      'Deine Kante hat Fasern. Die alte ist glatt.';

  @override
  String get handgriff_kantenprobe_zukrumm =>
      'Deine Kante läuft krumm. Die alte ist gerade.';

  @override
  String get handgriff_kantenprobe_zugerade =>
      'Deine Kante ist gerade. Die alte läuft krumm.';

  @override
  String get handgriff_kantenprobe_hatzacken =>
      'Hübsch, aber die alte Kante hat keine Zacken.';

  @override
  String get handgriff_kantenprobe_keinezacken =>
      'Die alte Kante hat Zacken. Deine nicht.';

  @override
  String get handgriff_kantenprobe_hatfalte =>
      'Bei dir glänzt eine Falte. An der alten Kante ist keine.';

  @override
  String get handgriff_kantenprobe_keinefalte =>
      'An der alten Kante glänzt eine Falte. Bei dir fehlt sie.';

  @override
  String get handgriff_kantenprobe_hopser =>
      'Bei dir hopst die Kante zwischen zwei Schnitten. Die alte läuft durch.';

  @override
  String get handgriff_kantenprobe_keinhopser =>
      'Die alte Kante hopst zwischen zwei Schnitten. Deine läuft durch.';

  @override
  String get handgriff_kantenprobe_faserlang =>
      'Deine Fasern sind viel länger als die alten.';

  @override
  String get handgriff_kantenprobe_faserkurz =>
      'Die alten Fasern sind viel länger als deine.';

  @override
  String get handgriff_kantenprobe_passt => 'Kante an Kante. Das ist dasselbe.';

  @override
  String get handgriff_kantenprobe_ganz =>
      'Jetzt weißt du, womit das Papier abgetrennt wurde.';

  @override
  String get handgriff_kantenprobe_tippwerkzeug => 'Versuch es damit.';

  @override
  String get handgriff_kantenprobe_tippkarte =>
      'Diese Probe solltest du noch einmal unter die Lupe legen.';

  @override
  String get handgriff_kastanien_auftrag => 'Zu wem passen alle Sätze?';

  @override
  String get handgriff_kastanien_los => 'Stell jemanden auf die Bank.';

  @override
  String get handgriff_kastanien_wiekopf => 'Drück auf den Kopf.';

  @override
  String get handgriff_kastanien_wiekippen =>
      'Heb die Figur hoch und lass sie fallen. Kastanien halten das aus.';

  @override
  String get handgriff_kastanien_wielicht =>
      'Leuchte mit der Laterne ins Gesicht.';

  @override
  String get handgriff_kastanien_wierufen =>
      'Läute an der Haustür. Bis dorthin sind es zwölf Meter.';

  @override
  String get handgriff_kastanien_wiestreichen => 'Tipp auf den Farbeimer.';

  @override
  String get handgriff_kastanien_wiebahn => 'Tipp auf die Haltestelle.';

  @override
  String get handgriff_kastanien_wiehut => 'Nimm den Hut weg.';

  @override
  String get handgriff_kastanien_umdrehen =>
      'Auf dem Rücken. Tipp die Figur an und dreh sie um.';

  @override
  String get handgriff_kastanien_passt =>
      'Passt der Satz? Leg ihn auf einen der beiden Haufen.';

  @override
  String get handgriff_kastanien_falsch =>
      'Sieh noch einmal hin. Das war anders.';

  @override
  String get handgriff_kastanien_links => 'Passt';

  @override
  String get handgriff_kastanien_rechts => 'Passt nicht';

  @override
  String get handgriff_kastanien_kopfein => 'Weg ist der Kopf.';

  @override
  String get handgriff_kastanien_kopfbleibt => 'Der Kopf bleibt, wo er ist.';

  @override
  String get handgriff_kastanien_kippenselbst => 'Steht von allein wieder auf.';

  @override
  String get handgriff_kastanien_kippenhilfe =>
      'Einmal umgedreht, und es geht weiter.';

  @override
  String get handgriff_kastanien_kippenliegt => 'Bleibt einfach liegen.';

  @override
  String get handgriff_kastanien_lichtoben => 'Das Lid kommt von oben.';

  @override
  String get handgriff_kastanien_lichtunten => 'Das Lid kommt von unten.';

  @override
  String get handgriff_kastanien_lichtnie =>
      'Kein Blinzeln. Nicht einmal ein kleines.';

  @override
  String get handgriff_kastanien_rufenblitz => 'Zwei Sekunden für zwölf Meter.';

  @override
  String get handgriff_kastanien_rufenflink => 'Elf Sekunden für zwölf Meter.';

  @override
  String get handgriff_kastanien_rufenhalbe =>
      'Eine halbe Stunde für zwölf Meter.';

  @override
  String get handgriff_kastanien_rufennacht =>
      'Die ganze Nacht für zwölf Meter.';

  @override
  String get handgriff_kastanien_rufennie => 'Da kommt niemand.';

  @override
  String get handgriff_kastanien_ganz => 'Jeder Satz passt.';

  @override
  String get handgriff_kastanien_tippfigur => 'Versuch es einmal hiermit.';

  @override
  String get handgriff_tuch_auftrag => 'Welches Tuch war es?';

  @override
  String get handgriff_tuch_los => 'Nimm ein Tuch.';

  @override
  String get handgriff_tuch_zieh =>
      'Zieh es langsam über die Hand, bis ganz ans Ende.';

  @override
  String get handgriff_tuch_schnell => 'Langsamer. So spürt man nur den Wind.';

  @override
  String get handgriff_tuch_weiter => 'Das war es nicht. Versuch ein anderes.';

  @override
  String get handgriff_tuch_ganz => 'Das ist es.';

  @override
  String get handgriff_tuch_tipp => 'Versuch es einmal mit diesem.';

  @override
  String get handgriff_tuch_warm => 'warm';

  @override
  String get handgriff_tuch_kuehl => 'kühl';

  @override
  String get handgriff_tuch_leicht => 'kaum da';

  @override
  String get handgriff_tuch_schwer => 'schwer';

  @override
  String get handgriff_tuch_federn => 'kitzelt';

  @override
  String get handgriff_tuch_glatt => 'ganz glatt';

  @override
  String get handgriff_tuch_grob => 'grob gewebt';

  @override
  String get handgriff_tuch_gedreht => 'gedrehte Würmchen';

  @override
  String get handgriff_tuch_rippen => 'Rippen';

  @override
  String get handgriff_tuch_loecher => 'lauter Löcher';

  @override
  String get handgriff_tuch_flor => 'wie ein Fell';

  @override
  String get handgriff_tuch_flaum => 'noch mehr Federn';

  @override
  String get handgriff_tuch_saum => 'nur ein Saum';

  @override
  String get handgriff_tuch_quaste => 'eine Quaste';

  @override
  String get handgriff_tuch_knoten => 'ein Knoten';

  @override
  String get handgriff_tuch_bommel => 'ein Bommel';

  @override
  String get handgriff_tuch_bogen => 'lauter Bögen';

  @override
  String get handgriff_stange_auftrag => 'Was steht nicht auf der Quittung?';

  @override
  String get handgriff_stange_kopf => 'Faschingsverein Frohe Pilze';

  @override
  String get handgriff_stange_los =>
      'Schieb die Bügel auseinander und such dir einen aus.';

  @override
  String get handgriff_stange_zieh => 'Zieh das Schildchen auf seine Zeile.';

  @override
  String get handgriff_stange_falsch => 'Das passt da nicht hin.';

  @override
  String get handgriff_stange_voll => 'Da ist schon alles belegt.';

  @override
  String get handgriff_stange_ganz => 'Eines ist übrig.';

  @override
  String get handgriff_stange_tippbuegel => 'Versuch es mit diesem Bügel.';

  @override
  String get handgriff_stange_tippzeile => 'Sieh dir diese Zeile an.';

  @override
  String get handgriff_handyfoto_auftrag => 'Was ist auf diesem Bild seltsam?';

  @override
  String get handgriff_handyfoto_los =>
      'Das Bild bewegt sich. Zieh den Streifen darunter hin und her.';

  @override
  String get handgriff_handyfoto_kreis =>
      'Tippen holt heran. Mal einen Kreis um alles, was seltsam ist.';

  @override
  String get handgriff_handyfoto_tasten =>
      'Die Lupen holen heran. Drück auf alles, was seltsam ist.';

  @override
  String get handgriff_handyfoto_richtig =>
      'Eingekreist. Das ist wirklich seltsam.';

  @override
  String get handgriff_handyfoto_nichts =>
      'In diesem Augenblick ist daran nichts seltsam.';

  @override
  String get handgriff_handyfoto_leer => 'Da ist nichts. Nur Wand.';

  @override
  String get handgriff_handyfoto_gross =>
      'Da passt zu viel hinein. Geh näher heran.';

  @override
  String get handgriff_handyfoto_offen =>
      'Der Kreis ist noch offen. Mal ihn ganz herum.';

  @override
  String get handgriff_handyfoto_schon => 'Das ist schon eingekreist.';

  @override
  String get handgriff_handyfoto_tippzeit =>
      'Halt den Streifen an, wo er leuchtet.';

  @override
  String get handgriff_handyfoto_tippstelle => 'Hier. Geh ganz nah heran.';

  @override
  String get handgriff_hausordnung_auftrag => 'Such die Regel, die dir hilft.';

  @override
  String get handgriff_hausordnung_umsehen =>
      'Tippen heißt ansehen. Sieh dich erst einmal im Zimmer um.';

  @override
  String get handgriff_hausordnung_hilfe =>
      'Zieh eine Regel auf das Ding, für das sie gilt.';

  @override
  String get handgriff_hausordnung_beweis => 'Tipp auf das, was es beweist.';

  @override
  String get handgriff_hausordnung_wofuer => 'Und wofür soll das gelten?';

  @override
  String get handgriff_hausordnung_nichts =>
      'Damit ist heute nichts anzufangen.';

  @override
  String get handgriff_hausordnung_falschding =>
      'Davon steht in dieser Regel nichts.';

  @override
  String get handgriff_hausordnung_falschzeichen => 'Das beweist es nicht.';

  @override
  String get handgriff_hausordnung_stimmtnicht =>
      'Das stimmt gerade gar nicht. Abgelehnt.';

  @override
  String get handgriff_hausordnung_schon => 'Das ist schon genehmigt.';

  @override
  String get handgriff_hausordnung_tippkarte =>
      'Diese Regel hilft. Leg sie auf das, was leuchtet.';

  @override
  String get handgriff_hausordnung_tippbeweis => 'Hier kann man es sehen.';

  @override
  String get handgriff_hausordnung_tippweg =>
      'Das lässt sich nicht beweisen. Nimm eine andere Regel.';

  @override
  String get handgriff_hausordnung_stempel => 'GENEHMIGT';

  @override
  String get handgriff_hausordnung_tage => 'Mo,Di,Mi,Do,Fr,Sa,So';

  @override
  String get ohr_plan =>
      'Der Raum von oben. Tippe auf das Feld, in dem es war.';

  @override
  String ohr_plan_feld(int r, int c) {
    return 'Reihe $r, Feld $c';
  }

  @override
  String get ohr_tafel =>
      'Das Klopfalphabet: Zähle erst die Reihe, dann den Platz darin. Zweimal und fünfmal ist ein K.';

  @override
  String ohr_tafel_feld(String b, int r, int c) {
    return '$b: Reihe $r, Platz $c';
  }

  @override
  String get ohr_tafel_weg => 'Letzten Buchstaben löschen';

  @override
  String get ohr_verkehrt =>
      'Falsch herum aufgewickelt: Das Ende kommt zuerst, und jeder Klang läuft rückwärts.';

  @override
  String get ohr_ohneringe =>
      'Dieses Band beginnt ohne Ringe. Hör es so, wie Ida es hört.';

  @override
  String get ohr_brief => 'Ida, auf einer kleinen Spule aus Montevideo';

  @override
  String get ohr_ida => 'Ida';

  @override
  String get ohr_staffel_eins => 'Poldis acht Kisten';

  @override
  String get ohr_koffer => 'Ein Koffer voll Wien';

  @override
  String get ohr_koffer_text =>
      'Ida Kornfeld ist blind und lebt seit 1938 in Montevideo. Poldi soll ihr den Weg nach Hause aufnehmen, vom Westbahnhof bis zur Tür Nummer elf. Der Zoll will zu jedem Band einen Zettel. Den schreibst du.';

  @override
  String ohr_koffer_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Stationen sind im Koffer',
      one: 'Eine Station ist im Koffer',
      zero: 'Der Koffer ist noch leer',
    );
    return '$_temp0';
  }

  @override
  String get ohr_koffer_fertig =>
      'Inhalt: eine Stadt, gebraucht. Kein Handelswert.';

  @override
  String get handgriff_laufweg_auftrag => 'Klopf den Weg nach, der so klingt.';

  @override
  String get handgriff_laufweg_hilfe =>
      'Tipp auf den Hörer. So hat es geklungen.';

  @override
  String get handgriff_laufweg_tuer =>
      'Fang an einer Tür an und zieh den Schuh über den Boden.';

  @override
  String get handgriff_laufweg_kehrt =>
      'Hier blieb jemand stehen. Und jetzt hinaus.';

  @override
  String get handgriff_laufweg_erst => 'Erst zum Kreidekreis, dann hinaus.';

  @override
  String handgriff_laufweg_fehlt(String name) {
    return 'Das passt. Aber klingt es von „$name“ aus nicht genauso?';
  }

  @override
  String get handgriff_laufweg_gut => 'Genau so hat es geklungen.';

  @override
  String handgriff_laufweg_anders(int hin, int her) {
    return 'Hin $hin, zurück $her. Das klingt anders.';
  }

  @override
  String get handgriff_laufweg_tippvon => 'Fang an der Tür an, die leuchtet.';

  @override
  String get handgriff_laufweg_tippnach => 'Und da ging es hinaus.';

  @override
  String get handgriff_schreibprobe_hilfe =>
      'Tipp auf einen Zettel. Dann schreibst du ihn ab.';

  @override
  String get handgriff_schreibprobe_fremd => 'Was wurde nicht hier getippt?';

  @override
  String get handgriff_schreibprobe_hier => 'Was wurde hier getippt?';

  @override
  String get handgriff_schreibprobe_erst => 'Nimm erst einen Zettel.';

  @override
  String get handgriff_schreibprobe_tippen =>
      'Tipp drauflos oder streich über die Tasten.';

  @override
  String get handgriff_schreibprobe_legen =>
      'Fertig. Zieh den Zettel auf das Blatt.';

  @override
  String get handgriff_schreibprobe_gleich =>
      'Strich für Strich gleich. Das kommt von hier.';

  @override
  String get handgriff_schreibprobe_anders =>
      'Das hat eine andere Maschine getippt.';

  @override
  String get handgriff_schreibprobe_gegenprobe =>
      'Und zur Gegenprobe noch einen anderen Zettel.';

  @override
  String get handgriff_schreibprobe_tipp => 'Nimm den Zettel, der leuchtet.';

  @override
  String get abzeichen_heimweg => 'Kein Handelswert';

  @override
  String get abzeichen_heimweg_text =>
      'Beschrifte alle Bänder in „Ein Koffer voll Wien“.';

  @override
  String get handgriff_wochenplan_auftrag => 'Welcher Tag war es?';

  @override
  String get handgriff_wochenplan_kopf => 'Dienstplan';

  @override
  String get handgriff_wochenplan_tage => 'Mo,Di,Mi,Do,Fr,Sa,So';

  @override
  String get handgriff_wochenplan_monate =>
      'Januar,Februar,März,April,Mai,Juni,Juli,August,September,Oktober,November,Dezember';

  @override
  String get handgriff_wochenplan_hilfe => 'Zieh die Fundstücke auf ihren Tag.';

  @override
  String get handgriff_wochenplan_falsch => 'An dem Tag war das nicht.';

  @override
  String get handgriff_wochenplan_reib =>
      'Jetzt der Bleistift: Reib über die Tage, die noch übrig sind.';

  @override
  String get handgriff_wochenplan_stern =>
      'Ein ausradierter Stern. An dem Tag ging gar nichts.';

  @override
  String get handgriff_wochenplan_letzter =>
      'Nur ein Tag bleibt übrig. Tipp ihn an.';

  @override
  String get handgriff_wochenplan_offen =>
      'Andere Tage passen auch noch. Reib weiter.';

  @override
  String get handgriff_wochenplan_erst =>
      'Leg erst die Fundstücke auf ihren Tag.';

  @override
  String get handgriff_wochenplan_vorbei => 'Der Tag scheidet schon aus.';

  @override
  String get handgriff_wochenplan_niemand => 'An dem Tag hatte niemand Dienst.';

  @override
  String handgriff_wochenplan_andere(String name) {
    return 'An dem Tag hatte $name Dienst.';
  }

  @override
  String get handgriff_zwilling_auftrag =>
      'Bau die Leiste nach, bis die Naht verschwindet.';

  @override
  String get handgriff_zwilling_vorlage => 'Das Bild';

  @override
  String get handgriff_zwilling_bau => 'Dein Nachbau';

  @override
  String get handgriff_zwilling_hilfe =>
      'Oben ist das Bild, darunter dein Nachbau. Misch zuerst die Farbe.';

  @override
  String get handgriff_zwilling_dunkel =>
      'So dunkel sieht alles gleich aus. Dreh die Sonne hoch.';

  @override
  String get handgriff_zwilling_frage =>
      'Kein Unterschied mehr. Wessen Handy sieht so aus?';

  @override
  String get handgriff_zwilling_erst =>
      'Von diesem Handy weißt du noch nichts.';

  @override
  String get handgriff_zwilling_falsch => 'So sieht dieses Handy nicht aus.';

  @override
  String get handgriff_krapfen_auftrag =>
      'Iss alle, nur nicht den mit dem Senf.';

  @override
  String get handgriff_krapfen_hilfe =>
      'Tipp einen Krapfen an, dann liegt er vor dir. Tipp noch einmal, und du beißt hinein.';

  @override
  String get handgriff_krapfen_erst => 'Erst aufessen, was angebissen ist.';

  @override
  String get handgriff_krapfen_tipp => 'Den hier kannst du essen.';

  @override
  String get handgriff_zeitraffer_wer => 'Wessen Hand war das?';

  @override
  String get handgriff_zeitraffer_dreh => 'Dreh an der Uhr.';

  @override
  String get handgriff_zeitraffer_hilfe =>
      'Dreh an der Uhr und sieh zu, was am Tisch geschieht.';

  @override
  String get handgriff_zeitraffer_frueh => 'Diese Hand war noch nicht dran.';

  @override
  String get handgriff_zeitraffer_tipp => 'Diese Hand war es.';

  @override
  String get handgriff_statuen_wer => 'Und wer ist das? Nimm eine Karte.';

  @override
  String get handgriff_statuen_daneben =>
      'Leuchte nicht auf sie, leuchte daneben. Im Dämmerlicht hält es gleich jemand nicht mehr aus.';

  @override
  String get handgriff_statuen_karte =>
      'Hier zappelt jemand. Diese Karte passt dazu.';

  @override
  String get handgriff_zuruf_waehle => 'Nimm zuerst ein Wort.';

  @override
  String get handgriff_zuruf_halten =>
      'Halten heißt Luft holen. Loslassen heißt rufen.';

  @override
  String get handgriff_zuruf_leise =>
      'Zu wenig Luft. Das hat höchstens eine Ente gehört.';

  @override
  String get handgriff_zuruf_luft =>
      'Länger kannst du die Luft nicht anhalten. Noch einmal.';

  @override
  String get handgriff_zuruf_still =>
      'Der Wind legt sich eine Weile. Achte darauf, welche Buchstaben ins Wasser fallen.';

  @override
  String get handgriff_zuruf_trocken =>
      'Nur dieses Wort kommt trocken hinüber. Halten, dann loslassen.';

  @override
  String get handgriff_tanz_zusehen =>
      'Sieh zu, wohin die Füße gehen. Gleich bist du dran.';

  @override
  String get handgriff_tanz_frueh => 'Hoppla. Warte auf den Ring.';

  @override
  String get handgriff_tanz_daneben => 'Tritt auf den goldenen Schuh.';

  @override
  String get handgriff_tanz_kurz =>
      'Tiefer verbeugen. Bleib unten, bis der Kreis sich schließt.';

  @override
  String get handgriff_tanz_langsam =>
      'Die Spieluhr läuft jetzt langsamer. Beim nächsten Tipp wirst du geführt.';

  @override
  String get handgriff_tanz_gefuehrt =>
      'Jemand nimmt dich an der Hand. Diese Figur geht von allein.';

  @override
  String get handgriff_doppellupe_auftrag =>
      'Leg links und rechts denselben Buchstaben unter das Glas.';

  @override
  String get handgriff_doppellupe_frage =>
      'Dieselbe Schrift? Schieb die Naht darüber.';

  @override
  String get handgriff_doppellupe_lies =>
      'Tipp die Zeile an, die alles verrät.';

  @override
  String get handgriff_doppellupe_hilfe =>
      'Zieh die Blätter unter dem Glas, oder tipp unten einen Buchstaben an. Dann liegt er in der Mitte.';

  @override
  String get handgriff_doppellupe_gewoehnlich =>
      'Stimmt. Nur verrät dieser Buchstabe nichts.';

  @override
  String get handgriff_doppellupe_falsch =>
      'Schieb die Naht noch einmal darüber.';

  @override
  String get handgriff_doppellupe_daneben => 'Diese Zeile verrät nichts.';

  @override
  String get handgriff_doppellupe_gleich => 'gleich';

  @override
  String get handgriff_doppellupe_anders => 'verschieden';

  @override
  String get handgriff_augen_auftrag =>
      'Halte gedrückt, dann sind die Augen zu. Was ist anders?';

  @override
  String get handgriff_augen_hilfe =>
      'Mit geschlossenen Augen siehst du, wie es vorher war. Kurz tippen heißt: Hier ist etwas anders.';

  @override
  String get handgriff_augen_weg => 'Hier lag vorhin noch etwas.';

  @override
  String get handgriff_augen_neu => 'Das lag vorhin noch nicht hier.';

  @override
  String get handgriff_augen_da => 'Das war vorhin auch schon da.';

  @override
  String get handgriff_augen_leer => 'Hier war auch vorhin nichts.';

  @override
  String get handgriff_klebelade_auftrag =>
      'Kleb die Bänder zusammen. Was war zuerst?';

  @override
  String get handgriff_klebelade_zieh =>
      'Zieh den gelben Strich in den Schlitz. Dann schneiden.';

  @override
  String get handgriff_klebelade_dreh => 'Dreh das Band um.';

  @override
  String get handgriff_klebelade_reib => 'Reib den Klebestreifen fest.';

  @override
  String get handgriff_klebelade_hoer => 'Es läuft. Hör kurz hinein.';

  @override
  String get handgriff_klebelade_hilfe =>
      'An jeder Karte hängt ein Stück Tonband.';

  @override
  String get handgriff_klebelade_strich =>
      'Zieh am Band, bis der gelbe Strich im Schlitz liegt. Dann nimm die Klinge.';

  @override
  String get handgriff_klebelade_verkehrt =>
      'Die glänzende Seite liegt oben. Tipp das Band an, dann dreht es sich um.';

  @override
  String get handgriff_klebelade_zart => 'Langsam. Dieses Band ist alt.';

  @override
  String get handgriff_klebelade_daneben =>
      'Halt. Der gelbe Strich liegt noch nicht im Schlitz.';

  @override
  String get handgriff_klebelade_reiben =>
      'Jetzt reib über den Klebestreifen, bis er glatt ist.';

  @override
  String get handgriff_klebelade_frueh => 'Davor kommt noch etwas anderes.';

  @override
  String get handgriff_klebelade_tipp => 'Diese Karte ist als Nächste dran.';

  @override
  String get unruh_titel => 'Das Haus Unruh';

  @override
  String get unruh_unter =>
      'Einer steht vor dem Schrank, der andere hat das Handbuch. Redet miteinander, bevor die Uhr abläuft.';

  @override
  String get unruh_unter_jeder => 'Zwei bis acht, jeder am eigenen Gerät';

  @override
  String get unruh_hin => 'Ins Haus Unruh';

  @override
  String get unruh_jeder_text =>
      'Eine Person steht vor einem verschlossenen Schrank, die anderen haben das Handbuch dazu. Keiner sieht, was der andere sieht.';

  @override
  String unruh_schnur(int nr, String farbe) {
    return 'Schnur $nr, $farbe';
  }

  @override
  String unruh_schnuere(int n) {
    return '$n Schnüre';
  }

  @override
  String unruh_schublade(int stelle, int nummer) {
    return 'Schublade $stelle, Nummer $nummer';
  }

  @override
  String unruh_papagei_sagt(String wort) {
    return 'Der Papagei sagt: $wort';
  }

  @override
  String get unruh_papagei_erst => 'Was sagt der Papagei?';

  @override
  String unruh_papagei_platz(String wort, String platz) {
    return 'Er sagt „$wort“. Lasst euch vorlesen, was $platz hängt.';
  }

  @override
  String get unruh_papagei_dann => 'Was steht auf dem Schild?';

  @override
  String unruh_papagei_reihe(String wort) {
    return 'Zu „$wort“ gehört diese Reihe. Das erste Wort, das im Käfig hängt, wird gedrückt.';
  }

  @override
  String get unruh_fenster =>
      'Bild im Fenster, und bei welcher Ziffer ihr loslasst';

  @override
  String unruh_lade_platz(int n) {
    return 'die Schublade an Platz $n';
  }

  @override
  String unruh_lade_nummer(int n) {
    return 'die Schublade mit der Nummer $n';
  }

  @override
  String unruh_lade_platz_wie(int n) {
    return 'der gleiche Platz wie in Runde $n';
  }

  @override
  String unruh_lade_nummer_wie(int n) {
    return 'die gleiche Nummer wie in Runde $n';
  }

  @override
  String unruh_zug(int n) {
    return 'Runde $n';
  }

  @override
  String unruh_zeigt(int n) {
    return 'Zeigt sie $n';
  }

  @override
  String get unruh_merk_platz => 'Zum Merken: Platz';

  @override
  String get unruh_merk_nummer => 'Zum Merken: Nummer';

  @override
  String unruh_feld(int reihe, int spalte) {
    return 'Reihe $reihe, Spalte $spalte';
  }

  @override
  String unruh_maus_feld(String a, String b, String maus, String kaese) {
    return 'Reißnägel: $a und $b. Die Maus: $maus. Der Käse: $kaese.';
  }

  @override
  String unruh_plan(int n, String a, String b) {
    return 'Plan $n, Reißnägel: $a und $b';
  }

  @override
  String unruh_schloss(String griff, String a, String b, String c) {
    return 'Schlüsselloch, oben: $griff, Zacken von oben: $a, $b, $c';
  }

  @override
  String unruh_schluessel(String griff, String a, String b, String c) {
    return 'Schlüssel, Griff: $griff, Zacken von oben: $a, $b, $c';
  }

  @override
  String get unruh_rohr_leer => 'Das Rohr ist leer.';

  @override
  String get unruh_rohr_falsch =>
      'Der passte nicht. Beschreib das Loch genauer.';

  @override
  String get unruh_rohr_los => 'Ab in die Rohrpost';

  @override
  String get unruh_rohr_passt => 'Er passt!';

  @override
  String get unruh_rohr_zurueck =>
      'Der letzte Schlüssel kam zurück. Fragt noch einmal nach den Zacken.';

  @override
  String unruh_lampe_an(int n) {
    return 'Lampe $n leuchtet';
  }

  @override
  String unruh_lampe_aus(int n) {
    return 'Lampe $n ist aus';
  }

  @override
  String unruh_hebel(int n) {
    return 'Hebel $n';
  }

  @override
  String get unruh_zweiter_hebel => 'Der zweite Hebel';

  @override
  String get unruh_hebel_zugleich => 'Zugleich! Genau so.';

  @override
  String get unruh_hebel_wartet =>
      'Dein Hebel ist unten. Jetzt fehlt der andere.';

  @override
  String get unruh_hebel_drueben => 'Drüben ist schon gezogen!';

  @override
  String unruh_hebel_daneben(String s) {
    return '$s Sekunden daneben. Zählt laut bis drei.';
  }

  @override
  String unruh_kachel(int n, int d) {
    return 'Kachel $n, $d Vierteldrehungen';
  }

  @override
  String get unruh_rahmen_zu => 'Rahmen schließen';

  @override
  String unruh_lied(String toene) {
    return 'Das Lied: $toene. Eins ist tief, vier ist hoch.';
  }

  @override
  String get unruh_kurbel => 'Kurbel';

  @override
  String get unruh_stellen => 'Uhr stellen';

  @override
  String unruh_knopf(String farbe, String wort) {
    return 'Knopf, $farbe, darauf steht „$wort“';
  }

  @override
  String get unruh_knopf_tasten =>
      'Eingabetaste drückt, noch einmal lässt los.';

  @override
  String get unruh_hoch => 'Nach oben';

  @override
  String get unruh_rechts => 'Nach rechts';

  @override
  String get unruh_runter => 'Nach unten';

  @override
  String get unruh_links => 'Nach links';

  @override
  String unruh_krone(String tier, int kerzen, int schild) {
    return 'Auf dem Schrank sitzt $tier. Brennende Kerzen: $kerzen von 4. Nummer am Schrank: $schild.';
  }

  @override
  String unruh_uhr(String zeit) {
    return 'Noch $zeit';
  }

  @override
  String unruh_fehler(int n, int von) {
    return 'Fehler: $n von $von';
  }

  @override
  String get unruh_tage => 'So geht die Uhr an jedem Wochentag';

  @override
  String get unruh_uhr_stimmt => 'geht richtig';

  @override
  String unruh_uhr_dazu(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Stunden dazu',
      one: 'eine Stunde dazu',
    );
    return '$_temp0';
  }

  @override
  String unruh_uhr_weg(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Stunden weniger',
      one: 'eine Stunde weniger',
    );
    return '$_temp0';
  }

  @override
  String get unruh_falsch => 'Das war falsch. Jetzt geht die Uhr schneller.';

  @override
  String get unruh_falsch_drueben => 'Drüben rappelt es. Das war falsch.';

  @override
  String unruh_fach_offen(String titel) {
    return 'Offen: $titel';
  }

  @override
  String get unruh_licht_aus => 'Das Licht ist aus! Leuchte mit dem Finger.';

  @override
  String get unruh_wind => 'Ein Windstoß blättert im Handbuch!';

  @override
  String unruh_liest(String name) {
    return 'Die Seite dazu hat $name.';
  }

  @override
  String get unruh_zum_buch => 'Hinüber zum Handbuch';

  @override
  String get unruh_zum_schrank => 'Zurück zum Schrank';

  @override
  String get unruh_handbuch => 'Das Handbuch';

  @override
  String unruh_seite_bei(String titel, String name) {
    return '$titel, liegt bei $name';
  }

  @override
  String unruh_seite_weg(String name) {
    return 'Diese Seite hat $name. Das Buch ist beim Streit auseinandergefallen.';
  }

  @override
  String get unruh_frische => 'Frische Schränke';

  @override
  String get unruh_frische_text =>
      'Jedes Mal ein anderer Schrank, und auch im Handbuch stehen jedes Mal neue Regeln.';

  @override
  String get unruh_stufe1 => 'Leicht';

  @override
  String get unruh_stufe2 => 'Mittel';

  @override
  String get unruh_stufe3 => 'Schwer';

  @override
  String get unruh_stufe4 => 'Verrückt';

  @override
  String unruh_frisch(String stufe) {
    return 'Frischer Schrank: $stufe';
  }

  @override
  String get unruh_tag => 'Der Schrank von heute';

  @override
  String unruh_tag_offen(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Der Schrank von heute: $n Sterne',
      one: 'Der Schrank von heute: ein Stern',
    );
    return '$_temp0';
  }

  @override
  String unruh_schrank_nr(int n) {
    return 'Schrank $n';
  }

  @override
  String unruh_schrank_zu(int n) {
    return 'Schrank $n, noch unter dem Tuch';
  }

  @override
  String get unruh_anselm => 'Anselm schreibt';

  @override
  String get unruh_wilhelmine => 'Wilhelmine schreibt';

  @override
  String get unruh_fehlt_anselm =>
      'Anselms Hälfte liest, wer vor dem Schrank steht.';

  @override
  String get unruh_fehlt_wilhelmine =>
      'Wilhelmines Hälfte liest, wer das Handbuch hat.';

  @override
  String get unruh_briefe => 'Die Briefe';

  @override
  String unruh_briefe_text(int n, int von) {
    return '$n von $von Hälften gelesen';
  }

  @override
  String get unruh_briefe_leer =>
      'Noch kein Schrank ist offen. In jedem liegen zwei halbe Briefe.';

  @override
  String get unruh_pflaume =>
      'Wer hat vor vierzig Jahren die letzte Pflaume gegessen?';

  @override
  String get unruh_offen => 'Offen!';

  @override
  String get unruh_klemmt => 'Verklemmt';

  @override
  String get unruh_zeit_um => 'Zeit um';

  @override
  String unruh_rest(String zeit) {
    return 'Noch $zeit auf der Uhr';
  }

  @override
  String unruh_offene_faecher(int n, int von) {
    return '$n von $von Fächern offen';
  }

  @override
  String unruh_fehlerzahl(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Fehler',
      one: 'Ein Fehler',
      zero: 'Kein Fehler',
    );
    return '$_temp0';
  }

  @override
  String get unruh_umdrehen => 'Die andere Hälfte vorlesen lassen';

  @override
  String unruh_erzaehlt(String name) {
    return 'Die andere Hälfte liest gerade $name. Erzählt sie euch.';
  }

  @override
  String get unruh_tipp =>
      'Beschreibt zuerst alles, bevor jemand etwas anfasst. Der Schrank ist beim nächsten Mal ein anderer, die Regeln bleiben gleich.';

  @override
  String get unruh_erster => 'Zum ersten Schrank';

  @override
  String unruh_weiter(int n) {
    return 'Weiter mit Schrank $n';
  }

  @override
  String get unruh_buch_auf => 'Handbuch aufschlagen';

  @override
  String get unruh_zum_haus => 'Zurück ins Haus';

  @override
  String get unruh_wahl_text => 'Wer hat das Handbuch?';

  @override
  String get unruh_weg_runde => 'Zusammen, jeder am eigenen Gerät';

  @override
  String get unruh_weg_runde_text =>
      'Zwei bis acht Leute, verbunden über einen Code. Ab vier auch in zwei Mannschaften um die Wette.';

  @override
  String get unruh_weg_zweites =>
      'Handbuch auf einem zweiten Gerät oder auf Papier';

  @override
  String get unruh_weg_zweites_text =>
      'Ohne Verbindung und ohne Internet, zum Beispiel im Zug oder am Küchentisch.';

  @override
  String get unruh_weg_allein => 'Allein';

  @override
  String get unruh_weg_allein_text =>
      'Du läufst zwischen Schrank und Handbuch hin und her und musst dir alles merken.';

  @override
  String unruh_zeile(int faecher, String zeit, int fehler) {
    String _temp0 = intl.Intl.pluralLogic(
      faecher,
      locale: localeName,
      other: '$faecher Fächer',
      one: 'Ein Fach',
    );
    return '$_temp0, $zeit auf der Uhr, nach $fehler Fehlern ist er zu.';
  }

  @override
  String get unruh_los => 'Uhr aufziehen';

  @override
  String get unruh_allein_1 => 'Sieh dir am Schrank ein Fach genau an.';

  @override
  String get unruh_allein_2 =>
      'Geh hinüber und such im Handbuch die Regel dazu. Den Schrank siehst du dort nicht.';

  @override
  String get unruh_allein_3 =>
      'Geh zurück und tu, was dort stand. Die Uhr läuft weiter.';

  @override
  String get unruh_zweites_text =>
      'Auf dem zweiten Gerät das Haus Unruh öffnen, „Handbuch aufschlagen“ antippen und diese Auflage eintippen. Oder den Code abfotografieren.';

  @override
  String get unruh_auflage => 'Auflage';

  @override
  String unruh_qr(int n) {
    return 'QR-Code zum Handbuch, Auflage $n';
  }

  @override
  String get unruh_naechster => 'Nächster Schrank';

  @override
  String get unruh_nochmal => 'Noch einmal';

  @override
  String get unruh_weg => 'Den Schrank stehen lassen?';

  @override
  String get unruh_weg_text =>
      'Die Uhr hält an, und er fängt beim nächsten Mal von vorn an.';

  @override
  String get unruh_weg_text_runde =>
      'Die anderen spielen dann ohne dich weiter.';

  @override
  String get unruh_weg_ja => 'Gehen';

  @override
  String get unruh_weg_nein => 'Bleiben';

  @override
  String get unruh_ruf_moment => 'Moment!';

  @override
  String get unruh_ruf_langsam => 'Langsamer!';

  @override
  String get unruh_ruf_nochmal => 'Noch mal, bitte';

  @override
  String get unruh_ruf_habs => 'Ich hab es!';

  @override
  String get unruh_ruf_ja => 'Ja!';

  @override
  String get unruh_ruf_nein => 'Nein!';

  @override
  String get unruh_ruf_hoppla => 'Hoppla.';

  @override
  String get unruh_ruht => 'Es fehlt noch jemand';

  @override
  String get unruh_ruht_text =>
      'Für den Schrank und das Handbuch braucht es mindestens zwei Leute.';

  @override
  String get unruh_aussuchen =>
      'Such einen Schrank aus. Reihum steht jemand anderes davor.';

  @override
  String unruh_sucht(String name) {
    return '$name sucht den Schrank aus.';
  }

  @override
  String get unruh_so_1 =>
      'Eine Person steht vor dem Schrank, die anderen haben das Handbuch.';

  @override
  String get unruh_so_2 => 'Schaut einander nicht auf den Bildschirm. Redet!';

  @override
  String get unruh_so_3 =>
      'Jeder Fehler macht die Uhr schneller. Zu viele, und der Schrank klemmt.';

  @override
  String get unruh_schrank_1 =>
      'Du siehst gleich ein Fach nach dem anderen. Beschreib, was du siehst.';

  @override
  String get unruh_buch_1 =>
      'Du hast gleich die Regeln vor dir. Frag nach allem, was darin vorkommt.';

  @override
  String get unruh_du_schrank => 'Du stehst vor dem Schrank';

  @override
  String get unruh_du_buch => 'Du hast das Handbuch';

  @override
  String get unruh_am_schrank => 'Der Schrank';

  @override
  String get unruh_am_schrank_text => 'Beschreibt und fasst an.';

  @override
  String get unruh_am_buch_text => 'Fragt und sagt, was zu tun ist.';

  @override
  String get unruh_am_buch_viele => 'Jeder hat andere Seiten.';

  @override
  String get unruh_bereit => 'Ich bin bereit';

  @override
  String get unruh_warte => 'Warten auf die anderen';

  @override
  String get unruh_ich_schrank => 'Lieber ich vor den Schrank';

  @override
  String get unruh_buch_text =>
      'Für die Person im anderen Zimmer. Die Nummer der Auflage steht am Schrank.';

  @override
  String get unruh_buch_hinweis =>
      'Dieses Gerät braucht dafür kein Internet. Dieselbe Nummer ergibt immer dieselben Regeln.';

  @override
  String get unruh_plakat_zeile =>
      'Zwei Geschwister, zwei Zimmer, eine Wand. Du siehst den Schrank, dein Gegenüber das Handbuch, und die Uhr läuft.';

  @override
  String get unruh_marke => 'Für zwei, die gut reden können';

  @override
  String unruh_plakat_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n von 24 Schränken offen',
      one: '1 von 24 Schränken offen',
    );
    return '$_temp0';
  }

  @override
  String get unruh_rohr_waehle => 'Tippt den Schlüssel an, der passt.';

  @override
  String get zeitung_schein_schrank =>
      'Einer beschreibt, einer hat das Handbuch';

  @override
  String get unruh_taste_auf => 'Bild ↑';

  @override
  String get unruh_taste_ab => 'Bild ↓';

  @override
  String get unruh_taste_seite => 'blättern';

  @override
  String get unruh_taste_fach => 'anderes Fach';

  @override
  String get unruh_taste_zimmer => 'anderes Zimmer';

  @override
  String get unruh_druck_knopf => 'Handbuch ausdrucken';

  @override
  String unruh_druck_name(int n) {
    return 'Handbuch, Auflage $n';
  }

  @override
  String get unruh_druck_oder =>
      'Kein zweites Gerät zur Hand? Das Handbuch gibt es auch auf Papier.';

  @override
  String get unruh_druck_von =>
      'geführt von Wilhelmine Unruh, und zwar gewissenhaft';

  @override
  String unruh_druck_haus(int von, int bis) {
    return 'Passt zu den Schränken $von bis $bis';
  }

  @override
  String get unruh_druck_1 =>
      'Die Nummer vorn muss dieselbe sein wie die am Schrank. Sonst stimmt hier kein einziges Wort.';

  @override
  String get unruh_druck_2 =>
      'Wer dieses Heft hat, sieht den Schrank nicht. Setzt euch Rücken an Rücken oder geht in zwei Zimmer.';

  @override
  String get unruh_druck_3 =>
      'Zu mehreren nimmt sich jeder ein paar Seiten. Beim Streit ist das Buch ohnehin auseinandergefallen.';

  @override
  String get unruh_druck_platz =>
      'Sucht das Wort, das er sagt. Lasst euch das Schild vorlesen, das an der roten Stelle hängt.';

  @override
  String get unruh_druck_reihe =>
      'Links steht das vorgelesene Schild. Das erste Wort der Reihe, das im Käfig hängt, wird gedrückt.';

  @override
  String unruh_druck_seite(int n) {
    return 'Seite $n';
  }

  @override
  String get unruh_leute_anselm => 'Anselms Leute';

  @override
  String get unruh_leute_wilhelmine => 'Wilhelmines Leute';

  @override
  String get unruh_zusammen => 'Alle zusammen';

  @override
  String get unruh_zwei_mannschaften => 'Zwei Mannschaften';

  @override
  String get unruh_mannschaften_text =>
      'Zwei gleiche Schränke, zwei Mannschaften. Wer zuerst offen hat, gewinnt.';

  @override
  String get unruh_mischen => 'Neu mischen';

  @override
  String unruh_tausche(String name) {
    return 'Wer soll mit $name tauschen?';
  }

  @override
  String get unruh_tauschen_so => 'Zum Tauschen zwei Köpfe antippen.';

  @override
  String get unruh_steht_vorn => 'am Schrank';

  @override
  String get unruh_wette_regel =>
      'Nebenan steht derselbe Schrank. Jedes Fach, das ihr öffnet, macht drüben Ärger.';

  @override
  String unruh_gegen(String name) {
    return 'Gegen $name';
  }

  @override
  String unruh_gegner_fach(String name, int n, int von) {
    return '$name: $n von $von offen!';
  }

  @override
  String unruh_gegner_zu(String name) {
    return '$name: Der Schrank klemmt!';
  }

  @override
  String get unruh_noch_nicht_da => 'macht sich bereit';

  @override
  String get unruh_klemmt_kurz => 'verklemmt';

  @override
  String get unruh_warten_andere =>
      'Eurer ist zu. Drückt den anderen die Daumen, oder lieber nicht.';

  @override
  String get unruh_zusehen =>
      'Beide Mannschaften sind voll. Beim nächsten Schrank bist du dabei.';

  @override
  String get unruh_schneller => 'Ihr wart schneller!';

  @override
  String get unruh_langsamer => 'Die anderen waren schneller';

  @override
  String get unruh_beide_zu => 'Beide Schränke sind zu';

  @override
  String get unruh_revanche => 'Revanche';

  @override
  String jagd_weiter(String name, int runde) {
    return 'Weiterjagen: $name, Runde $runde';
  }

  @override
  String get reihum_titel => 'Alle an einem Gerät';

  @override
  String get reihum_text =>
      'Das Gerät wandert reihum. Vor allem Geheimen steht, wer es bekommt und wer wegschaut.';

  @override
  String get reihum_wer => 'Wer sitzt am Tisch?';

  @override
  String get reihum_sitzt =>
      'Tragt euch so ein, wie ihr sitzt. Dann geht das Gerät im Kreis.';

  @override
  String get reihum_weiter => 'Weiterspielen';

  @override
  String reihum_dran(String name) {
    return '$name ist dran';
  }

  @override
  String get reihum_bauen => 'Jetzt baut ihr';

  @override
  String reihum_bauen_text(String name) {
    return '$name schaut weg und beschreibt aus dem Kopf. Alle anderen bauen zusammen ein Gesicht.';
  }

  @override
  String get reihum_bereit => 'Wir sind so weit';

  @override
  String reihum_hinten_text(String name) {
    return '$name hat gewonnen und darf hinter den Vorhang. Alle anderen schauen weg.';
  }

  @override
  String reihum_zeigen_text(String name) {
    return 'Gib das Gerät an $name. Zuschauen ist erlaubt.';
  }

  @override
  String get reihum_zeuge_1 => 'Eine Person sieht allein, wer im Zug sitzt.';

  @override
  String get reihum_zeuge_2 =>
      'Sie gibt das Gerät weiter und beschreibt das Gesicht aus dem Kopf, nach einer verrückten Regel.';

  @override
  String get reihum_zeuge_3 =>
      'Alle anderen bauen es zusammen nach. Je genauer es wird, desto mehr Punkte gibt es für alle.';

  @override
  String get reihum_andere_leute => 'Andere Leute';

  @override
  String get reihum_merken =>
      'Merk dir das Gesicht. Lies dann deine Regel laut vor und gib das Gerät weiter.';

  @override
  String get reihum_drei => 'Dafür braucht es mindestens drei Leute.';

  @override
  String get geruecht_titel => 'Das Gerücht';

  @override
  String get geruecht_unter =>
      'Zeichnen, raten, weitersagen, bis nichts mehr stimmt';

  @override
  String get geruecht_text =>
      'Du zeichnest einen Satz, die nächste Person rät ihn, die übernächste zeichnet, was dabei herauskam. Am Ende druckt der Laternenbote, was übrig ist. Zwei bis acht Leute, jeder am eigenen Handy oder alle an einem.';

  @override
  String get geruecht_hin => 'Weitersagen';

  @override
  String get geruecht_marke => 'Zeichnen und raten für die Runde';

  @override
  String get geruecht_zeile =>
      'Aus der Gräfin in der Badewanne wird ein Pinguin auf dem Mond. Und morgen steht es in der Zeitung.';

  @override
  String geruecht_plakat_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Mal Gerüchte verbreitet',
      one: '1 Gerücht in die Welt gesetzt',
    );
    return '$_temp0';
  }

  @override
  String get geruecht_1 =>
      'Auf deinem Zettel steht ein Satz. Zeichne ihn, aber schreib kein Wort dazu.';

  @override
  String get geruecht_2 =>
      'Der Zettel geht weiter. Wer nur deine Zeichnung sieht, stellt ein, was darauf passiert.';

  @override
  String get geruecht_3 =>
      'Den neuen Satz zeichnet wieder jemand, und so weiter. Am Ende wird alles vorgelesen.';

  @override
  String get geruecht_punkte =>
      'Kommt ein Teil heil an, gibt es einen Punkt für die Person, die gezeichnet, und einen für die, die geraten hat.';

  @override
  String geruecht_blatt(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Zeichnung mit $n Strichen',
      one: 'Zeichnung mit 1 Strich',
      zero: 'Leeres Blatt',
    );
    return '$_temp0';
  }

  @override
  String get geruecht_stift_nimm => 'Auswählen nimmt den Stift zur Hand';

  @override
  String get geruecht_stift_auf =>
      'Pfeile führen den Stift, Auswählen setzt ihn auf';

  @override
  String get geruecht_stift_ab => 'Auswählen hebt den Stift wieder ab';

  @override
  String get geruecht_zeichne => 'Zeichne das';

  @override
  String get geruecht_rate => 'Was ist hier los?';

  @override
  String geruecht_rate_text(String name) {
    return 'Das hat $name gezeichnet. Stell ein, was du siehst.';
  }

  @override
  String get geruecht_wer => 'Wer?';

  @override
  String get geruecht_tut => 'Macht was?';

  @override
  String get geruecht_wo => 'Wo?';

  @override
  String get geruecht_ab => 'Weitersagen';

  @override
  String get geruecht_ab_bild => 'Fertig gezeichnet';

  @override
  String get geruecht_farben => 'Tinte|Rot|Blau|Grün|Gelb|Braun';

  @override
  String get geruecht_dicken => 'Dünner Stift|Normaler Stift|Breite Kreide';

  @override
  String get geruecht_zurueck => 'Letzten Strich wegnehmen';

  @override
  String get geruecht_neu => 'Neues Blatt';

  @override
  String get geruecht_unterwegs => 'Dein Zettel ist unterwegs';

  @override
  String geruecht_zettel(int n, int von) {
    return 'Zettel $n von $von';
  }

  @override
  String get geruecht_anfang => 'So fing es an';

  @override
  String geruecht_malte(String name) {
    return 'Das hat $name gezeichnet';
  }

  @override
  String geruecht_sah(String name) {
    return 'Und $name sieht darin';
  }

  @override
  String geruecht_liest(String name) {
    return '$name liest vor.';
  }

  @override
  String get geruecht_lies => 'Lies laut vor und lass dir Zeit.';

  @override
  String get geruecht_uebrig_0 => 'Davon stimmt kein Wort mehr.';

  @override
  String get geruecht_uebrig_1 =>
      'Ein Teil davon ist wahr. Für ein Gerücht ist das viel.';

  @override
  String get geruecht_uebrig_2 =>
      'Fast richtig. Nur ein Teil ist unterwegs verloren gegangen.';

  @override
  String get geruecht_uebrig_3 =>
      'Alles heil angekommen. So wird das nie ein Gerücht.';

  @override
  String get geruecht_wahl => 'Was kommt auf die Titelseite?';

  @override
  String get geruecht_wahl_text =>
      'Such eine Zeichnung aus, nur nicht deine eigene. Jede Stimme ist ein Punkt.';

  @override
  String get geruecht_drucken => 'In den Druck';

  @override
  String get geruecht_extra => 'Extrablatt';

  @override
  String get geruecht_zeitung => 'Das steht morgen in der Zeitung';

  @override
  String get geruecht_nichts =>
      'Niemand hat etwas gezeichnet. Die Zeitung bleibt heute leer.';

  @override
  String geruecht_zeichnung(String name) {
    return 'Zeichnung: $name';
  }

  @override
  String get geruecht_wahrheit => 'Berichtigung:';

  @override
  String geruecht_wahrheit_text(String satz) {
    return 'Am Anfang hieß es, $satz.';
  }

  @override
  String get geruecht_teilen => 'Titelseite verschicken';

  @override
  String get geruecht_naechste => 'Das nächste Gerücht';

  @override
  String geruecht_heil(int n, int von) {
    return '$n von $von Teilen sind heil angekommen.';
  }

  @override
  String get geruecht_ehre_hand => 'Die klarste Hand am Stift';

  @override
  String get geruecht_ehre_auge => 'Das beste Auge für fremde Zeichnungen';

  @override
  String get geruecht_ehre_titel => 'Liebling der Druckerei';

  @override
  String get geruecht_mappe => 'Eure Titelseiten';

  @override
  String get geruecht_zeit => 'Zeit zum Zeichnen';

  @override
  String geruecht_sekunden(int n) {
    return '$n Sekunden';
  }

  @override
  String get geruecht_ruht_text =>
      'Für ein Gerücht braucht es mindestens zwei Leute. Sobald wieder jemand da ist, geht es weiter.';

  @override
  String get geruecht_ein_text =>
      'Ein einziger Zettel wandert durch alle Hände. Vor jedem Zeichnen und Raten steht, wer das Gerät bekommt.';

  @override
  String get geruecht_ende => 'Mehr weiß man nicht';

  @override
  String get geruecht_ende_0 =>
      'Kaum ein Wort hat den Tisch heil überquert. So entstehen Legenden.';

  @override
  String get geruecht_ende_1 =>
      'Einiges ist angekommen, das meiste ist besser geworden.';

  @override
  String get geruecht_ende_2 =>
      'Ihr hört gut hin und zeichnet deutlich. Der Laternenbote macht sich Sorgen.';

  @override
  String get geruecht_ende_3 =>
      'Fast alles stimmt. Als Klatschrunde seid ihr unbrauchbar, als Zeugen großartig.';

  @override
  String get geruecht_ruf_schoen => 'Wie schön!';

  @override
  String get geruecht_ruf_hilfe => 'Ich kann nicht zeichnen!';

  @override
  String get geruecht_ruf_nein => 'O nein!';

  @override
  String get geruecht_ruf_klar => 'Das ist doch klar!';

  @override
  String get geruecht_ruf_pferd => 'Soll das ein Pferd sein?';

  @override
  String get unruh_vorlesen => 'Vorlesen lassen';

  @override
  String get unruh_vorlesen_halt => 'Nicht weiterlesen';

  @override
  String get vorhang_titel => 'Hinter dem Vorhang';

  @override
  String get vorhang_frei => 'Freies Programm';

  @override
  String get vorhang_was => 'Was wird gespielt?';

  @override
  String get vorhang_text =>
      'Zwölf Abende im Theater Nadelöhr. An jedem fehlt etwas, und jemand aus dem Haus war es. Wer eine Nummer gewinnt, sieht sich hinter dem Vorhang um.';

  @override
  String vorhang_abend(int n, String titel) {
    return '$n. Abend: $titel';
  }

  @override
  String get vorhang_zu => 'noch nicht offen';

  @override
  String get vorhang_schon_richtig => 'Diesen Fall hast du gelöst.';

  @override
  String get vorhang_schon_gespielt => 'Diesen Abend hast du schon gespielt.';

  @override
  String get vorhang_zettel_alle => 'Gefundene Zettel';

  @override
  String get vorhang_helfen => 'Wir finden es heraus';

  @override
  String get vorhang_verdaechtig => 'Wer war es?';

  @override
  String get vorhang_streichen_text =>
      'Tipp an, wen du ausschließt. Das siehst nur du.';

  @override
  String vorhang_streichen(String name) {
    return '$name ausschließen';
  }

  @override
  String vorhang_zurueck(String name) {
    return '$name wieder verdächtigen';
  }

  @override
  String get vorhang_funde => 'Was wir wissen';

  @override
  String get vorhang_keine_funde => 'Noch war niemand hinter dem Vorhang.';

  @override
  String get vorhang_nur_du => 'Das weißt nur du.';

  @override
  String vorhang_gezeigt(String name) {
    return 'Gefunden von $name';
  }

  @override
  String get vorhang_du_darfst => 'Du darfst hinter den Vorhang';

  @override
  String get vorhang_du_darfst_text =>
      'Wo möchtest du dich umsehen? Den Fund siehst zuerst nur du.';

  @override
  String vorhang_dort(String name) {
    return '$name ist hinter dem Vorhang';
  }

  @override
  String get vorhang_dort_text =>
      'Gleich wissen wir, ob es etwas zu erzählen gibt.';

  @override
  String get vorhang_gefunden => 'Das hast du gefunden';

  @override
  String get vorhang_gefunden_text =>
      'Zeigst du es allen, bekommst du einen Punkt. Behältst du es, weißt du mehr als die anderen.';

  @override
  String get vorhang_zeigen => 'Allen zeigen';

  @override
  String get vorhang_behalten => 'Für mich behalten';

  @override
  String vorhang_fund_von(String name) {
    return '$name hat etwas gefunden';
  }

  @override
  String vorhang_schweigt(String name) {
    return '$name war hinter dem Vorhang und verrät nichts.';
  }

  @override
  String get vorhang_verdacht => 'Wen hast du in Verdacht?';

  @override
  String vorhang_verdacht_text(int n) {
    return 'Alle entscheiden für sich. Wer richtig liegt, bekommt $n Punkte.';
  }

  @override
  String vorhang_war_es(String name) {
    return '$name war es';
  }

  @override
  String get vorhang_steht => 'Dein Verdacht steht';

  @override
  String vorhang_loesung(String name) {
    return '$name war es!';
  }

  @override
  String vorhang_richtig(String namen) {
    return 'Richtig vermutet: $namen';
  }

  @override
  String get vorhang_niemand => 'Darauf ist niemand gekommen.';

  @override
  String vorhang_behielt(String name) {
    return 'Das hat $name für sich behalten:';
  }

  @override
  String get vorhang_zettel => 'Und dieser Zettel lag dabei:';

  @override
  String get vorhang_gross => 'groß';

  @override
  String get vorhang_klein => 'klein';

  @override
  String get vorhang_links => 'schreibt links';

  @override
  String get vorhang_rechts => 'schreibt rechts';

  @override
  String get vorhang_laut => 'harte Absätze';

  @override
  String get vorhang_quietscht => 'Gummisohlen';

  @override
  String get vorhang_leise => 'Filzsohlen';

  @override
  String get vorhang_ort_schnuerboden => 'Schnürboden';

  @override
  String get vorhang_ort_licht => 'Lichtbrücke';

  @override
  String get vorhang_ort_loge => 'Loge sieben';

  @override
  String get vorhang_ort_garderobe => 'Garderobe';

  @override
  String get vorhang_ort_maske => 'Maske';

  @override
  String get vorhang_ort_souffleur => 'Souffleurkasten';

  @override
  String get vorhang_ort_graben => 'Orchestergraben';

  @override
  String get vorhang_ort_requisite => 'Requisite';

  @override
  String get vorhang_ort_unterbuehne => 'Unter der Bühne';

  @override
  String get vorhang_ort_kasse => 'Kasse';

  @override
  String get vorhang_du_schweigst =>
      'Was du hinter dem Vorhang gefunden hast, weißt nur du.';

  @override
  String get start_kasse => 'Was spielen wir?';

  @override
  String get start_kasse_text =>
      'Sagt, wie viele ihr seid und wie lange ihr Zeit habt. Kassandra sucht drei Spiele aus.';

  @override
  String get kasse_titel => 'Die Abendkasse';

  @override
  String get kasse_schild => 'KASSE';

  @override
  String get kasse_wer => 'Wie viele seid ihr?';

  @override
  String get kasse_zeit => 'Wie viel Zeit habt ihr?';

  @override
  String get kasse_lust => 'Worauf habt ihr Lust?';

  @override
  String get kasse_leute_1 => 'allein';

  @override
  String get kasse_leute_2 => 'zu zweit';

  @override
  String get kasse_leute_3 => 'zu dritt';

  @override
  String get kasse_leute_4 => 'zu viert';

  @override
  String get kasse_leute_5 => 'zu fünft';

  @override
  String get kasse_leute_6 => 'zu sechst';

  @override
  String get kasse_leute_7 => 'zu siebt';

  @override
  String get kasse_leute_8 => 'zu acht';

  @override
  String get kasse_leute_9 => 'neun oder mehr';

  @override
  String get kasse_zeit_kurz => 'Zehn Minuten';

  @override
  String get kasse_zeit_stunde => 'Eine Stunde';

  @override
  String get kasse_zeit_abend => 'Den ganzen Abend';

  @override
  String get kasse_dauer_kurz => 'ab zehn Minuten';

  @override
  String get kasse_dauer_stunde => 'etwa eine Stunde';

  @override
  String get kasse_dauer_abend => 'ein ganzer Abend';

  @override
  String get kasse_lust_egal => 'Überrasch uns';

  @override
  String get kasse_lust_knobeln => 'Knobeln';

  @override
  String get kasse_lust_erzaehlen => 'Eine Geschichte';

  @override
  String get kasse_lust_lachen => 'Lachen';

  @override
  String get kasse_lust_schleichen => 'Schleichen';

  @override
  String get kasse_lust_lauschen => 'Lauschen';

  @override
  String get kasse_womit_eins => 'Ein Gerät für alle';

  @override
  String get kasse_womit_jeder => 'Jeder am eigenen';

  @override
  String get kasse_turnier => 'Reihum an den Schrank, und jede Runde zählt.';

  @override
  String get kasse_andere => 'Andere Karten';

  @override
  String get kasse_einlass => 'Einlass';

  @override
  String get kasse_spruch_hallo =>
      'Guten Abend! Sagt mir drei Dinge, und ich suche euch die Karten heraus.';

  @override
  String get kasse_spruch_allein =>
      'Ein einzelner Platz? Da sitzt man am besten. Niemand raschelt.';

  @override
  String get kasse_spruch_zwei =>
      'Zwei Plätze nebeneinander. Ich frage nicht weiter.';

  @override
  String get kasse_spruch_drei =>
      'Drei Leute. Einer irrt sich immer, da fällt das kaum auf.';

  @override
  String get kasse_spruch_vier =>
      'Eine schöne Runde. Bitte nicht alle gleichzeitig jemanden beschuldigen.';

  @override
  String get kasse_spruch_sechs =>
      'So viele? Dann reiße ich die Karten lieber einzeln ab.';

  @override
  String get kasse_spruch_acht => 'Acht! Ich sage der Garderobe Bescheid.';

  @override
  String get kasse_spruch_viele => 'Neun oder mehr. Ich hole die Klappstühle.';

  @override
  String get kasse_spruch_jeder =>
      'Jeder mit eigenem Telefon. Aber im Saal bitte leise stellen.';

  @override
  String get kasse_spruch_eins =>
      'Ein Gerät für alle. Wer gerade nicht dran ist, schaut an die Decke.';

  @override
  String get kasse_spruch_kurz =>
      'Zehn Minuten. Dafür zieht man nicht einmal den Mantel aus.';

  @override
  String get kasse_spruch_stunde =>
      'Eine Stunde. Genau so lange bleibt mein Kakao warm.';

  @override
  String get kasse_spruch_abend =>
      'Den ganzen Abend! Dann mache ich das Licht im Foyer gar nicht erst aus.';

  @override
  String get kasse_spruch_egal =>
      'Ich weiß schon, was ihr nehmt. Mir glaubt nur nie einer.';

  @override
  String get kasse_spruch_knobeln =>
      'Knobeln also. Den Bleistift hätte ich nachher gern zurück.';

  @override
  String get kasse_spruch_erzaehlen =>
      'Eine Geschichte. Setzt euch bequem, es wird spät.';

  @override
  String get kasse_spruch_lachen =>
      'Gelacht wird hier ab Reihe drei. Vorne sitzen die Kritiker.';

  @override
  String get kasse_spruch_schleichen =>
      'Schleichen, ja? Dann habe ich euch nie gesehen.';

  @override
  String get kasse_spruch_lauschen =>
      'Zum Lauschen sind die Plätze an der Wand die besten.';

  @override
  String get kasse_spruch_neu1 =>
      'Nicht das Richtige? Ich habe noch mehr in der Schublade.';

  @override
  String get kasse_spruch_neu2 =>
      'Die hätte ich auch genommen. Aber bitte, hier sind andere.';

  @override
  String get kasse_bunt_reihum =>
      'Philomena Samt sagt an, und das Gerät wandert reihum.';

  @override
  String get kasse_dose => 'Die Keksdose';

  @override
  String kasse_dose_text(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n Abschnitte, keiner weggeworfen. Tippt einen an, und es geht noch einmal hinein.',
      one: 'Ein Abschnitt liegt schon drin. Tippt ihn an, und es geht noch einmal hinein.',
    );
    return '$_temp0';
  }

  @override
  String get kasse_zusammen =>
      'Ihr ermittelt zusammen, und das Spiel spielt die Gäste.';

  @override
  String abend_personen_dazu(int n) {
    return 'Dazu ermittelt eine Person. Zusammen seid ihr $n.';
  }

  @override
  String get kasse_nochmal => 'Noch einmal spielen';

  @override
  String get kasse_spruch_wieder =>
      'Da seid ihr ja wieder! Euer Abschnitt liegt in der Keksdose, bei den anderen.';

  @override
  String get kino_kurbel => 'Kurbel';

  @override
  String get kino_saal => 'Saal';

  @override
  String get kino_klavier => 'Klavier';

  @override
  String kino_hinweis_taste(String taste) {
    return 'Drück $taste, wenn die Note unten ankommt.';
  }

  @override
  String get kino_hinweis_tipp =>
      'Tipp auf die Taste, wenn die Note unten ankommt.';

  @override
  String get kino_pause => 'Pause';

  @override
  String get kino_waehle => 'Welches Blatt passt?';

  @override
  String get kino_anspielen => 'Anspielen';

  @override
  String get kino_weiterspielen => 'Weiterspielen';

  @override
  String get kino_gehen => 'Klavier zuklappen';

  @override
  String get kino_naechster => 'Weiter';

  @override
  String get kino_ueberspringen => 'Überspringen';

  @override
  String get kino_tisch_wo => 'Wo fehlt etwas?';

  @override
  String get kino_tisch_wo_text =>
      'Geh den Streifen durch. Irgendwo ist die Bewegung zu Ende, bevor sie zu Ende ist. Wähl das erste Bild nach dem Schnitt.';

  @override
  String get kino_tisch_was => 'Was gehört hinein?';

  @override
  String get kino_tisch_was_text =>
      'Drei Stücke liegen in der Keksdose. Nur eines schließt die Lücke, ohne dass jemand springt.';

  @override
  String kino_tisch_da(String buchstabe) {
    return 'In der Ecke steht ein $buchstabe';
  }

  @override
  String get kino_tisch_da_text =>
      'Mit einer Nadel in die Schicht geritzt. Wer das Bild nicht anhält, sieht nur ein Flackern.';

  @override
  String get kino_tisch_los => 'Laufen lassen';

  @override
  String get kino_tisch_hier => 'Hier fehlt etwas';

  @override
  String get kino_schnitt_nein =>
      'Nein, hier geht es glatt weiter. Achte auf Arme, Beine und Abstände.';

  @override
  String get kino_schnitt_anfang => 'Vor dem ersten Bild ist nur der Vorspann.';

  @override
  String get kino_stueck_nein => 'Das ruckt. Dieses Stück gehört woanders hin.';

  @override
  String kino_bild(int n) {
    return 'Bild $n';
  }

  @override
  String get kino_stueck => 'Ein Stück Film';

  @override
  String get kino_ort => 'Mondschein-Lichtspiele, Wien 1928';

  @override
  String get kino_titel => 'Kurbel und Klavier';

  @override
  String get kino_vorwort =>
      'Der Film ist stumm, das Klavier bist du. Auf der Leinwand rennt, schleicht und schwebt alles genau so schnell, wie du spielst, und wenn du aufhörst, bleibt die Zeit stehen. Nur eines passt nicht: In jeder Rolle fehlen ein paar Bilder. Jemand hat sie herausgeschnitten.';

  @override
  String get kino_beginnen => 'Ans Klavier';

  @override
  String kino_abend_weiter(String titel) {
    return 'Weiter: $titel';
  }

  @override
  String get kino_wieder => 'Noch einmal von vorn';

  @override
  String kino_abend(int n) {
    return '$n. Abend';
  }

  @override
  String kino_abend_zu(int n) {
    return '$n. Abend, noch nicht angelaufen';
  }

  @override
  String get kino_ans_klavier => 'Ans Klavier';

  @override
  String get kino_an_tisch => 'An den Leuchttisch';

  @override
  String get kino_gute_nacht => 'Gute Nacht';

  @override
  String get kino_nochmal => 'Noch einmal spielen';

  @override
  String kino_sterne(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Sterne',
      one: 'Ein Stern',
      zero: 'Kein Stern',
    );
    return '$_temp0';
  }

  @override
  String get kino_urteil_falsch =>
      'Der Saal hat gelacht. Das war nicht die Stelle dafür.';

  @override
  String get kino_urteil_gross => 'Man hätte eine Stecknadel fallen hören.';

  @override
  String get kino_urteil_gut => 'Der Saal war ganz bei der Sache.';

  @override
  String get kino_urteil_schief => 'Schön gespielt, aber das Blatt saß schief.';

  @override
  String get kino_urteil_holprig =>
      'Die Kurbel ging schwer, der Film ging mit.';

  @override
  String get kino_finger => 'Deine Finger';

  @override
  String get kino_stufe_1 => 'Zwei Tasten';

  @override
  String get kino_stufe_1_text =>
      'Links und rechts, die Begleitung läuft von selbst mit.';

  @override
  String get kino_stufe_2 => 'Vier Tasten';

  @override
  String get kino_stufe_2_text => 'Für alle, die im Takt bleiben.';

  @override
  String get kino_stufe_3 => 'Virtuos';

  @override
  String get kino_stufe_3_text =>
      'Vier Tasten, jede Note der Melodie, auch die schnellen.';

  @override
  String get kino_geduld => 'Geduldiger Saal';

  @override
  String get kino_geduld_text =>
      'Der Film wartet, so lange du willst, und brennt nicht durch.';

  @override
  String get kino_walze => 'Walzenklavier';

  @override
  String get kino_walze_text =>
      'Das Klavier spielt allein. Du wählst nur die Blätter und siehst zu.';

  @override
  String get kino_schrank => 'Filmschrank';

  @override
  String get kino_schrank_zu =>
      'Nach dem ersten Abend liegt hier jede Szene, die du begleitet hast.';

  @override
  String get kino_schrank_text =>
      'Jede Szene noch einmal. Auch mit dem falschen Blatt, wenn du wissen willst, was dann passiert.';

  @override
  String get kino_unter =>
      'Wien, 1928. Der Film läuft so schnell, wie du spielst.';

  @override
  String get kino_marke => 'Zwölf Abende im Stummfilmkino';

  @override
  String get kino_alle => 'Alle Abende';

  @override
  String kino_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Abende gespielt',
      one: 'Einen Abend gespielt',
    );
    return '$_temp0';
  }

  @override
  String get kino_reste => 'Restefilm';

  @override
  String get kino_reste_text =>
      'Beim Kleben fällt immer etwas auf den Boden. Jeden Tag klebt Herr Kratochwil drei Stücke zusammen, die nicht zusammengehören, und schreibt neue Tafeln dazu.';

  @override
  String get kino_reste_zu =>
      'Beim Kleben fällt immer etwas auf den Boden. Nach dem ersten Abend reicht es für einen ganzen Film.';

  @override
  String get kino_reste_heute => 'Nur heute';

  @override
  String get kino_reste_los => 'Vorführen';

  @override
  String get kino_reste_noch => 'Andere Reste';

  @override
  String get abzeichen_klavier => 'Das neue Klavier';

  @override
  String get abzeichen_klavier_text =>
      'Begleite deinen ersten Abend in den Mondschein-Lichtspielen.';

  @override
  String get abzeichen_buchstaben => 'Zwölf Buchstaben';

  @override
  String get abzeichen_buchstaben_text =>
      'Finde heraus, wer „Die Nachtigall“ wirklich gedreht hat.';

  @override
  String get abzeichen_lichtspiel => 'Stecknadel im Saal';

  @override
  String get abzeichen_lichtspiel_text =>
      'Spiel alle zwölf Abende mit drei Sternen.';

  @override
  String get abzeichen_reste => 'Resteessen';

  @override
  String get abzeichen_reste_text =>
      'Spiel zu fünfundzwanzig Restefilmen Klavier.';

  @override
  String get hotel_titel => 'Hotel Sonderbar';

  @override
  String get hotel_unter =>
      'Der Nachtportier kennt zu jedem Zimmer eine seltsame Geschichte. Fragt ihn aus: Er antwortet nur mit Ja oder Nein.';

  @override
  String get hotel_zeile =>
      'Frau Findeisen ließ sich jeden Abend drei Kissen bringen und schlief auf keinem davon. Warum? Der Nachtportier weiß es und sagt nur Ja oder Nein.';

  @override
  String get hotel_marke => 'Allein oder mit allen am Tisch';

  @override
  String get hotel_hin => 'Zur Rezeption';

  @override
  String get hotel_in_runde => 'In der Runde';

  @override
  String hotel_plakat_stand(int n) {
    return '$n/49 Zimmer';
  }

  @override
  String get hotel_gruss =>
      'Guten Abend. Leise mein Name, ich bin hier der Nachtportier. Nachts um drei hat man Zeit für Geschichten. Sie dürfen mich alles fragen, worauf ich mit Ja oder Nein antworten kann.';

  @override
  String get hotel_wieder =>
      'Da sind Sie ja wieder. Ich habe Ihnen einen Schlüssel zurückgelegt.';

  @override
  String get hotel_alle =>
      'Sie kennen jetzt jedes Zimmer im Haus. Und mich dazu.';

  @override
  String get hotel_stock_1 => 'Erster Stock';

  @override
  String get hotel_stock_2 => 'Zweiter Stock';

  @override
  String get hotel_stock_3 => 'Dritter Stock';

  @override
  String get hotel_stock_4 => 'Vierter Stock';

  @override
  String hotel_zimmer(int n) {
    return 'Zimmer $n';
  }

  @override
  String get hotel_erster => 'Den ersten Schlüssel nehmen';

  @override
  String hotel_weiter(int n) {
    return 'Weiter mit Zimmer $n';
  }

  @override
  String get hotel_letzter => 'Der Schlüssel ohne Zimmer';

  @override
  String get hotel_letzter_zu =>
      'Der da? Den hat der Schreiner zu viel aufgehängt.';

  @override
  String get hotel_tee => 'Eine Tasse Tee mit Herrn Leise';

  @override
  String hotel_tee_zu(int n) {
    return 'Tee mit Herrn Leise, noch $n Zimmer';
  }

  @override
  String get hotel_tee_weiter => 'Und dann?';

  @override
  String get hotel_tee_ende => 'Gute Nacht, Herr Leise';

  @override
  String get hotel_ja => 'Ja';

  @override
  String get hotel_nein => 'Nein';

  @override
  String get hotel_egal => 'Spielt keine Rolle';

  @override
  String get hotel_egal_kurz => 'Egal';

  @override
  String get hotel_buch => 'Gästebuch';

  @override
  String get hotel_buch_leer => 'Noch leer';

  @override
  String hotel_notiert(String was) {
    return 'Das steht jetzt im Gästebuch: $was';
  }

  @override
  String get hotel_nochmal => 'Noch einmal erzählen';

  @override
  String get hotel_ich_weiss => 'Ich weiß es!';

  @override
  String get hotel_wink => 'Wink für einen Stern';

  @override
  String get hotel_winke_aus => 'Mehr Winke gibt es nicht';

  @override
  String get hotel_nun => 'Nun? Was war da los?';

  @override
  String get hotel_sagen => 'So war es!';

  @override
  String get hotel_noch_fragen => 'Noch etwas fragen';

  @override
  String hotel_frei(int n) {
    return 'Noch $n Fragen für alle Sterne';
  }

  @override
  String get hotel_frei_1 => 'Noch eine Frage für alle Sterne';

  @override
  String get hotel_frei_0 => 'Die nächste Frage kostet einen Stern';

  @override
  String hotel_gefragt(int n) {
    return '$n Fragen gestellt';
  }

  @override
  String get hotel_gefragt_1 => 'Eine Frage gestellt';

  @override
  String get hotel_fehlt => 'Dazu fehlt noch etwas';

  @override
  String get hotel_neu => 'neu';

  @override
  String get hotel_so_wars => 'So war es';

  @override
  String hotel_naechstes(int n) {
    return 'Nächster Schlüssel: $n';
  }

  @override
  String get hotel_brett => 'Zum Schlüsselbrett';

  @override
  String get hotel_wieder_fragen => 'Noch einmal ausfragen';

  @override
  String get hotel_runde_unter =>
      'Eine Person ist der Nachtportier und kennt die Auflösung. Alle anderen fragen.';

  @override
  String get hotel_runde_1 =>
      'Wer das Gerät hat, spielt den Nachtportier, liest das Rätsel laut vor und sieht ganz allein die Auflösung.';

  @override
  String get hotel_runde_2 =>
      'Alle anderen fragen durcheinander, was sie wollen. Der Portier sagt nur Ja, Nein oder „Spielt keine Rolle“ und tippt mit.';

  @override
  String get hotel_runde_3 =>
      'Wer die Geschichte als Erstes ganz erzählen kann, bekommt das Gerät und den nächsten Schlüssel.';

  @override
  String get hotel_runde_auto =>
      'Geht auch im Auto und mit beliebig vielen Leuten.';

  @override
  String get hotel_drei => 'Welcher Schlüssel soll es sein?';

  @override
  String get hotel_drei_text =>
      'Ab jetzt schaut nur noch der Nachtportier auf das Gerät.';

  @override
  String get hotel_andere => 'Andere Schlüssel';

  @override
  String get hotel_vorlesen => 'Lies das laut vor';

  @override
  String get hotel_aufloesung => 'Auflösung, nur für dich';

  @override
  String get hotel_abhaken => 'Hake ab, was sie herausgefunden haben';

  @override
  String get hotel_wink_vor => 'Einen Wink vorlesen';

  @override
  String get hotel_geloest_knopf => 'Gelöst!';

  @override
  String get hotel_aufgeben => 'Auflösen';

  @override
  String hotel_runde_geschafft(int n) {
    return 'Gelöst mit $n Fragen';
  }

  @override
  String hotel_runde_verraten(int n) {
    return 'Nach $n Fragen verraten';
  }

  @override
  String get hotel_urteil_1 => 'Hellwach! Herr Leise zieht die Mütze.';

  @override
  String get hotel_urteil_2 => 'Gut gefragt. Die Tür geht auf.';

  @override
  String get hotel_urteil_3 => 'Es hat gedauert, aber die Nacht ist ja lang.';

  @override
  String get hotel_urteil_4 => 'Diesmal behält Herr Leise den Schlüssel.';

  @override
  String get hotel_vorlesen_loesung => 'Jetzt lies allen vor, wie es war';

  @override
  String get hotel_naechster_portier => 'Nächster Nachtportier';

  @override
  String get hotel_heute => 'Heute Nacht erzählt';

  @override
  String get hotel_bild =>
      'Hinter dem Pult steht ein kleiner Nachtportier mit Schnurrbart und Mütze, hinter ihm das Schlüsselbrett.';

  @override
  String get hotel_glocke => 'Die Glocke läuten';

  @override
  String get hotel_glocke_1 => 'Ich stehe doch direkt vor Ihnen.';

  @override
  String get hotel_glocke_2 => 'Bitte leise. Das Haus schläft.';

  @override
  String get hotel_glocke_3 => 'Die Glocke ist für Notfälle. Und für Kinder.';

  @override
  String get hotel_glocke_4 =>
      'Jetzt ist die Katze wach. Sie wird es Ihnen nachtragen.';

  @override
  String get gesucht_titel => 'Gesucht!';

  @override
  String get gesucht_unter =>
      'Eine Person sieht nicht, was auf ihrer Stirn steht. Alle anderen schon.';

  @override
  String get gesucht_1 => 'Handy an die Stirn, das Glas zu den anderen.';

  @override
  String get gesucht_2 =>
      'Deine Bande beschreibt, was darauf steht. Ohne das Wort selbst zu sagen.';

  @override
  String get gesucht_3 => 'Erraten? Nicken. Zu schwer? Kopf in den Nacken.';

  @override
  String get gesucht_1_pc =>
      'Eine Person setzt sich mit dem Rücken zum Bildschirm.';

  @override
  String get gesucht_3_pc =>
      'Erraten? Pfeil nach rechts. Zu schwer? Pfeil nach links.';

  @override
  String get gesucht_faecher => 'Welche Schubladen sind dabei?';

  @override
  String get gesucht_alle => 'Alle';

  @override
  String get gesucht_keine => 'Mindestens eine Schublade muss offen sein.';

  @override
  String get gesucht_banden => 'Wie viele Banden?';

  @override
  String get gesucht_banden_eine => 'Alle zusammen';

  @override
  String gesucht_banden_n(int n) {
    return '$n Banden';
  }

  @override
  String get gesucht_banden_text =>
      'Teilt euch auf, wie ihr mögt. Tippt auf eine Bande, und sie heißt anders.';

  @override
  String get gesucht_banden_text_eine =>
      'Eine Bande gegen die eigene Bestleistung. Das geht schon zu zweit.';

  @override
  String get gesucht_zeit => 'Zeit je Runde';

  @override
  String get gesucht_runden => 'Runden je Bande';

  @override
  String get gesucht_auftraege => 'Sonderaufträge';

  @override
  String get gesucht_auftraege_text =>
      'Vor manchen Runden gibt es einen. Wer ihn annimmt, bekommt für jeden Treffer zwei Punkte.';

  @override
  String get gesucht_los => 'An die Wand damit';

  @override
  String gesucht_best(int n) {
    return 'Bestleistung: $n';
  }

  @override
  String get gesucht_neu => 'Noch nie geöffnet';

  @override
  String get gesucht_art_erklaeren => 'Beschreiben';

  @override
  String get gesucht_art_vormachen => 'Vormachen, ohne zu reden';

  @override
  String get gesucht_art_geraeusche => 'Nur Geräusche';

  @override
  String get gesucht_art_mienen => 'Nur mit dem Gesicht';

  @override
  String gesucht_dran(String bande) {
    return '$bande sind dran';
  }

  @override
  String get gesucht_dran_alle => 'Ihr seid dran';

  @override
  String get gesucht_dran_text =>
      'Wer aus der Bande hat eine Stirn frei? Sucht euch zusammen eine Schublade aus.';

  @override
  String gesucht_runde(int n, int von) {
    return 'Runde $n von $von';
  }

  @override
  String get gesucht_schublade => 'Eure Schublade';

  @override
  String get gesucht_auftrag => 'Sonderauftrag';

  @override
  String get gesucht_auftrag_an => 'Angenommen. Jeder Treffer zählt doppelt.';

  @override
  String get gesucht_auftrag_aus =>
      'Antippen und annehmen: Jeder Treffer zählt doppelt.';

  @override
  String get gesucht_auftrag_stumm =>
      'Hier gibt es keinen. Geredet wird in dieser Schublade nicht.';

  @override
  String get gesucht_start => 'Ich bin bereit';

  @override
  String get gesucht_anlegen => 'Handy an die Stirn';

  @override
  String get gesucht_anlegen_text =>
      'Es geht los, sobald es still und aufrecht steht.';

  @override
  String get gesucht_ohne => 'Lieber tippen';

  @override
  String get gesucht_wegsehen => 'Nicht hinsehen!';

  @override
  String get gesucht_richtig => 'Richtig!';

  @override
  String get gesucht_weiter => 'Weiter';

  @override
  String get gesucht_zeitum => 'Zeit!';

  @override
  String gesucht_punkte(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Punkte',
      one: '$n Punkt',
    );
    return '$_temp0';
  }

  @override
  String gesucht_treffer(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Treffer',
      one: 'Ein Treffer',
      zero: 'Kein Treffer',
    );
    return '$_temp0';
  }

  @override
  String get gesucht_note_0 => 'Spurlos verschwunden. Kommt vor.';

  @override
  String get gesucht_note_1 => 'Eine erste heiße Spur.';

  @override
  String get gesucht_note_2 => 'Auf frischer Tat ertappt.';

  @override
  String get gesucht_note_3 => 'So etwas sieht man auf dem Revier selten.';

  @override
  String get gesucht_note_4 => 'Das ganze Revier steht auf und klatscht.';

  @override
  String get gesucht_neubest => 'Neue Bestleistung in dieser Schublade!';

  @override
  String get gesucht_pruefen => 'Stimmt alles? Tippt an, was anders war.';

  @override
  String get gesucht_nichts =>
      'Kein einziger Begriff. Das war eine sehr ruhige Runde.';

  @override
  String get gesucht_eintragen => 'Ins Protokoll';

  @override
  String get gesucht_stand => 'Zwischenstand';

  @override
  String get gesucht_pause => 'Kurze Pause';

  @override
  String get gesucht_pause_text => 'Die Uhr steht. Niemand guckt auf das Wort!';

  @override
  String get gesucht_weiterspielen => 'Weiter geht es';

  @override
  String get gesucht_runde_aus => 'Runde beenden';

  @override
  String get gesucht_ende => 'Aufgehängt!';

  @override
  String get gesucht_ende_text =>
      'Der neue Steckbrief hängt. Antippen zeigt ihn groß, von dort könnt ihr ihn verschicken.';

  @override
  String get gesucht_nochmal => 'Noch ein Spiel';

  @override
  String get gesucht_steckbrief => 'Gesucht';

  @override
  String gesucht_wegen(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'wegen $n Treffern an einem Abend',
      one: 'wegen eines einzigen Treffers',
      zero: 'wegen auffälliger Unauffälligkeit',
    );
    return '$_temp0';
  }

  @override
  String gesucht_und(String a, String b) {
    return '$a und $b';
  }

  @override
  String get gesucht_alle_wir => 'Die ganze Bande';

  @override
  String gesucht_spezialitaet(String fach) {
    return 'Spezialität: $fach';
  }

  @override
  String gesucht_zuletzt(String wo) {
    return 'Zuletzt gesehen: $wo';
  }

  @override
  String get gesucht_belohnung => 'Belohnung';

  @override
  String get gesucht_stempel => 'Auf freiem Fuß';

  @override
  String get gesucht_teilen => 'Steckbrief verschicken';

  @override
  String get gesucht_bande_0 => 'Klinkenputzer';

  @override
  String get gesucht_bande_1 => 'Langfinger';

  @override
  String get gesucht_bande_2 => 'Leisetreter';

  @override
  String get gesucht_bande_3 => 'Spürnasen';

  @override
  String get gesucht_bande_4 => 'Plaudertaschen';

  @override
  String get gesucht_bande_5 => 'Nachteulen';

  @override
  String get gesucht_bande_6 => 'Schlitzohren';

  @override
  String get gesucht_bande_7 => 'Kichererbsen';

  @override
  String get gesucht_umstellen => 'Anders spielen';

  @override
  String get gesucht_zeile =>
      'Handy an die Stirn, und alle anderen reden mit Händen und Füßen. Nicken heißt richtig, Kopf in den Nacken heißt weiter.';

  @override
  String get gesucht_marke => 'Ab zwei Leuten, ein Gerät';

  @override
  String gesucht_plakat_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Steckbriefe hängen schon',
      one: 'Ein Steckbrief hängt schon',
    );
    return '$_temp0';
  }

  @override
  String get schach_frage => 'Eine Partie Schach?';

  @override
  String get schach_frage_weiter => 'Spielen wir unsere Partie weiter?';

  @override
  String get schach_frage_heft => 'Zeigen Sie mir die Schachecke?';

  @override
  String get schach_ecke => 'Die Schachecke';

  @override
  String schach_nummer(int n, int alle) {
    return 'Nummer $n von $alle';
  }

  @override
  String schach_matt_in(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Weiß zieht und setzt in $n Zügen matt.',
      one: 'Weiß zieht und setzt sofort matt.',
    );
    return '$_temp0';
  }

  @override
  String get schach_naechste => 'Nächste Aufgabe';

  @override
  String get schach_noch => 'Noch eine Partie';

  @override
  String get schach_rat => 'Um Rat fragen';

  @override
  String get schach_zurueck => 'Zug zurücknehmen';

  @override
  String get schach_figuren => 'So ziehen die Figuren';

  @override
  String get schach_aufgeben => 'Aufgeben';

  @override
  String get schach_aufstehen => 'Aufstehen';

  @override
  String get schach_stehen_lassen => 'Später weiterspielen';

  @override
  String schach_dran(String farbe) {
    String _temp0 = intl.Intl.selectLogic(farbe, {
      'weiss': 'Du bist am Zug, mit den hellen Figuren.',
      'other': 'Du bist am Zug, mit den dunklen Figuren.',
    });
    return '$_temp0';
  }

  @override
  String schach_denkt(String name) {
    return '$name denkt nach.';
  }

  @override
  String get schach_im_schach => 'Schach! Bring deinen König in Sicherheit.';

  @override
  String get schach_matt_gewonnen => 'Schachmatt. Du hast gewonnen.';

  @override
  String schach_matt_verloren(String name) {
    return 'Schachmatt. $name hat gewonnen.';
  }

  @override
  String get schach_patt =>
      'Patt. Niemand kann mehr ziehen, also gewinnt niemand.';

  @override
  String get schach_zuwenig =>
      'Unentschieden. Mit so wenigen Figuren setzt niemand mehr matt.';

  @override
  String get schach_dreimal =>
      'Unentschieden. Dieselbe Stellung stand jetzt dreimal auf dem Brett.';

  @override
  String get schach_lange =>
      'Unentschieden. Fünfzig Züge lang wurde nichts geschlagen.';

  @override
  String get schach_abgebrochen => 'Diese Partie ist zu Ende.';

  @override
  String schach_bilanz(int siege, int niederlagen, int remis) {
    return 'Gewonnen $siege, verloren $niederlagen, unentschieden $remis';
  }

  @override
  String get schach_verwandeln => 'Was wird aus dem Bauern?';

  @override
  String get schach_brett => 'Schachbrett';

  @override
  String schach_stein(String figur, String farbe, String feld) {
    String _temp0 = intl.Intl.selectLogic(figur, {
      'bauer': 'Bauer',
      'springer': 'Springer',
      'laeufer': 'Läufer',
      'turm': 'Turm',
      'dame': 'Dame',
      'other': 'König',
    });
    String _temp1 = intl.Intl.selectLogic(farbe, {
      'weiss': 'hell',
      'other': 'dunkel',
    });
    return '$_temp0, $_temp1, $feld';
  }

  @override
  String get schach_sonderregeln =>
      'Rochade: Stehen König und Turm noch am Anfang, darf der König zwei Felder auf den Turm zu. Der Turm springt dann über ihn. Zwischen den beiden muss alles frei sein. Erreicht ein Bauer die letzte Reihe, wird er zu einer anderen Figur. Zieht ein Bauer zwei Felder an einem fremden Bauern vorbei, darf der ihn gleich im nächsten Zug schlagen. Er tut dann so, als wäre der andere nur ein Feld gegangen.';

  @override
  String get kanal_leine => 'Eine Leine am Geländer';

  @override
  String get kanal_angeln => 'Angeln';

  @override
  String get kanal_hinunter => 'Den Magneten hinunterlassen';

  @override
  String get kanal_laterne => 'Die dreiundzwanzigste Laterne';

  @override
  String get kanal_titel => 'Magnetangeln';

  @override
  String get kanal_auftrag =>
      'Hol heraus, was unten liegt. Je schwerer etwas ist, desto langsamer.';

  @override
  String get kanal_fang => 'Dein Fang';

  @override
  String get kanal_fehlt_jemandem =>
      'Das fehlt bestimmt jemandem. Es ist in deiner Tasche.';

  @override
  String kanal_schrott(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Stück Schrott',
      one: 'Ein Stück Schrott',
    );
    return '$_temp0';
  }

  @override
  String kanal_schrott_laterne(int n, int alle) {
    return 'Schrott für die Laterne: $n von $alle';
  }

  @override
  String get kanal_post => 'Post vom Angelverein';

  @override
  String get kanal_aufmachen => 'Aufmachen';

  @override
  String get kanal_sammlung => 'Aus dem Kanal';

  @override
  String get kanal_noch_unten => 'Das liegt noch unten.';

  @override
  String kanal_zurueckgegeben(String name) {
    return 'Zurückgegeben an $name.';
  }

  @override
  String get kanal_tipp =>
      'Drei Leinen hängen unten am Kanal am Geländer. Tippe ein Fundstück an, um es dir noch einmal anzusehen.';

  @override
  String get pass_titel => 'Blinde Passagiere';

  @override
  String get pass_unter =>
      'Am Tisch der Kapitänin sitzen Leute ohne Fahrkarte. Wer lügt, verrät sich.';

  @override
  String get pass_zum_hafen => 'Zum Hafen';

  @override
  String get pass_erste => 'Die erste Überfahrt';

  @override
  String get pass_neue => 'Neue Überfahrt';

  @override
  String pass_weiterfahren(int tag, String route) {
    return 'Weiterfahren: $route, Abend $tag';
  }

  @override
  String get pass_willkommen =>
      'Willkommen an Bord der Kormoran. Sie sind ab heute mein Zahlmeister, und beim Abendessen sitzen mehr Leute am Tisch als auf meiner Liste.';

  @override
  String get pass_wieder_da =>
      'Da sind Sie ja wieder. Die Kormoran liegt unter Dampf, Fiete hat Suppe gekocht.';

  @override
  String get pass_neue_seite =>
      'In meinem Logbuch steht eine neue Seite. Lesen Sie ruhig, ich schaue so lange aufs Wasser.';

  @override
  String get pass_kapitaenstisch => 'Tisch der Kapitänin';

  @override
  String get pass_schiff => 'Dampfschiff Kormoran';

  @override
  String get pass_tagestisch => 'Tisch des Tages';

  @override
  String get pass_tagestisch_text =>
      'Heute für alle derselbe Tisch. Drei Sterne ohne Fehler und ohne Rat.';

  @override
  String get pass_tagestisch_fertig =>
      'Für heute gelöst. Morgen ist neu gedeckt.';

  @override
  String get pass_einzeln => 'Ein einzelner Tisch';

  @override
  String get pass_einzeln_text =>
      'Ein Abend ohne Überfahrt, von klein bis Kapitänsdinner.';

  @override
  String get pass_einzeln_unter =>
      'Jeder Tisch ist neu ausgelost und geht immer auf.';

  @override
  String get pass_tisch_klein => 'Sechs am Tisch';

  @override
  String get pass_tisch_mittel => 'Acht am Tisch';

  @override
  String get pass_tisch_gross => 'Zehn am Tisch';

  @override
  String get pass_tisch_dinner => 'Kapitänsdinner';

  @override
  String get pass_groesse_klein => 'Eine Person hat keine Karte. Fünf Minuten.';

  @override
  String get pass_groesse_mittel =>
      'Zwei haben keine Karte, und jemand spielt einen fremden Beruf.';

  @override
  String get pass_groesse_gross =>
      'Drei haben keine Karte. Manchmal schaukelt es dabei.';

  @override
  String get pass_groesse_dinner =>
      'Zwölf Plätze, vier ohne Karte, darunter ein großer Name.';

  @override
  String get pass_noch_ein_tisch => 'Noch ein Tisch';

  @override
  String get pass_nochmal => 'Noch einmal';

  @override
  String get pass_kartei => 'Passagierkartei';

  @override
  String pass_kartei_stand(int da, int alle) {
    return '$da von $alle Leuten ohne Karte gefunden';
  }

  @override
  String get pass_kartei_leer => 'Noch nicht gefunden';

  @override
  String get pass_kartei_grund => 'Warum ohne Karte?';

  @override
  String get pass_kartei_karte => 'Die Postkarte';

  @override
  String get pass_stempel_nach => 'Nachgelöst';

  @override
  String get pass_stempel_mit => 'Gültig';

  @override
  String get pass_stempel_ohne => 'Keine Karte';

  @override
  String get pass_logbuch => 'Logbuch';

  @override
  String pass_logbuch_stand(int da, int alle) {
    return '$da von $alle Seiten. Jede geschaffte Überfahrt bringt eine neue.';
  }

  @override
  String get pass_logbuch_text =>
      'Kapitänin Mewes schreibt nicht viel. Aber sie schreibt alles auf.';

  @override
  String get pass_logbuch_lesen => 'Neue Seite im Logbuch';

  @override
  String get pass_ungelesen => 'Noch nicht gelesen';

  @override
  String pass_seite(int n, int alle) {
    return 'Seite $n von $alle';
  }

  @override
  String pass_seite_zu(int n) {
    return 'Seite $n';
  }

  @override
  String get pass_seite_zu_text => 'Nach der nächsten geschafften Überfahrt';

  @override
  String get pass_umblaettern => 'Umblättern';

  @override
  String get pass_wohin => 'Wohin soll es gehen?';

  @override
  String get pass_alte_endet =>
      'Wenn du ablegst, ist deine angefangene Überfahrt zu Ende.';

  @override
  String get pass_ablegen => 'Ablegen';

  @override
  String pass_route_zu(String route) {
    return 'Erst in „$route“ ankommen';
  }

  @override
  String pass_wind(int n) {
    return 'Windstärke $n';
  }

  @override
  String get pass_windstille => 'Windstille';

  @override
  String get pass_windstille_text => 'Es gelten nur die üblichen Regeln.';

  @override
  String get pass_wind_mehr => 'Mehr Wind';

  @override
  String get pass_wind_weniger => 'Weniger Wind';

  @override
  String pass_tag(int n, int alle) {
    return 'Abend $n von $alle';
  }

  @override
  String get pass_karte_text =>
      'Such dir aus, wo wir heute anlegen. Du siehst auch, wie das Wetter am Abend wird.';

  @override
  String get pass_kurs => 'Kurs setzen';

  @override
  String pass_wetter_abends(String wetter) {
    return 'Heute Abend: $wetter';
  }

  @override
  String get pass_mannschaft => 'Deine Mannschaft';

  @override
  String pass_kojen_frei(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Kojen sind frei. Wer ohne Karte erwischt wird, darf anheuern.',
      one: 'Eine Koje ist frei. Wer ohne Karte erwischt wird, darf anheuern.',
    );
    return '$_temp0';
  }

  @override
  String get pass_sachen => 'In deinem Seesack';

  @override
  String get pass_sack_voll => 'Dein Seesack ist voll.';

  @override
  String pass_knoepfe(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Messingknöpfe',
      one: '1 Messingknopf',
    );
    return '$_temp0';
  }

  @override
  String pass_geduld(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Die Geduld der Kapitänin reicht noch für $n Fehler',
      one: 'Die Geduld der Kapitänin reicht noch für 1 Fehler',
    );
    return '$_temp0';
  }

  @override
  String get pass_gekauft => 'Gekauft';

  @override
  String get pass_blumen => 'Einmal mehr Geduld bei der Kapitänin.';

  @override
  String get pass_kombuese_text =>
      'Setzen Sie sich. Hier unten fragt niemand nach Fahrkarten, hier fragt nur Fiete, wer Kartoffeln schält.';

  @override
  String get pass_schaelen => 'Kartoffeln schälen';

  @override
  String get pass_schaelen_text =>
      'Die Kapitänin sieht es und freut sich: einmal mehr Geduld.';

  @override
  String get pass_schaelen_danach =>
      'Zwei Eimer, und nur ein Pflaster. Ich habe schon Schlimmeres eingestellt.';

  @override
  String get pass_schlafen => 'Die Mannschaft ausschlafen lassen';

  @override
  String get pass_schlafen_text =>
      'Danach können alle ihr Talent gleich wieder einsetzen.';

  @override
  String get pass_schlafen_danach =>
      'Bis Mittag kein Mucks aus den Kojen. Jetzt sind alle wieder zu gebrauchen.';

  @override
  String get pass_suppe => 'Suppe austeilen';

  @override
  String get pass_suppe_text => 'Die Gäste geben Trinkgeld: drei Knöpfe.';

  @override
  String get pass_suppe_danach =>
      'Alles leer, sogar der Topf vom Personal. Hier sind Ihre Knöpfe.';

  @override
  String pass_insel_danach(String sache) {
    return '$sache liegt jetzt in deinem Seesack.';
  }

  @override
  String get pass_kaffee_text =>
      'Fünf Leute am Kuchentisch, jemand hat keine Karte. Du darfst einmal fragen. Liegst du richtig, gibt es fünf Knöpfe.';

  @override
  String get pass_kaffee_los => 'Setz dich dazu';

  @override
  String get pass_kaffee_gut =>
      'Richtig gefragt. Fünf Knöpfe liegen auf der Untertasse, und ein Stück Kuchen gibt es auch.';

  @override
  String get pass_kaffee_schlecht =>
      'Falsch gefragt. Kuchen gibt es trotzdem, nur eben ohne Knöpfe.';

  @override
  String get pass_post_knoepfe => 'Vier Knöpfe im Umschlag';

  @override
  String get pass_post_danach =>
      'Du steckst alles ein und heftest die Karte über deine Koje.';

  @override
  String get pass_zu_tisch => 'Zu Tisch';

  @override
  String get pass_weiter => 'Weiter';

  @override
  String get pass_und => 'und';

  @override
  String pass_vorspann(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Heute sitzen $n Leute am Tisch.',
    );
    return '$_temp0';
  }

  @override
  String get pass_grundregel =>
      'Wer eine Karte hat, sagt die Wahrheit. Tippe die Leute an und höre ihnen zu. Wen du erwischen willst, fragst du nach der Fahrkarte.';

  @override
  String get pass_anfang =>
      'Tippen Sie jemanden an und hören Sie zu. Und lächeln Sie dabei.';

  @override
  String get pass_weiter_tippen =>
      'Hören Sie weiter zu. Früher oder später passen zwei Geschichten nicht zusammen.';

  @override
  String get pass_ohne_am_tisch => 'Ohne Karte am Tisch:';

  @override
  String get pass_noch_ohne => 'ohne Karte';

  @override
  String get pass_noch_nicht_gehoert =>
      'Du hast noch nicht mit dieser Person gesprochen.';

  @override
  String get pass_stumm_noch => 'noch nicht angehört';

  @override
  String get pass_mit => 'hat eine Karte';

  @override
  String get pass_ohne => 'hat keine Karte';

  @override
  String get pass_fraglich => 'fraglich';

  @override
  String pass_du_glaubst(String was) {
    return 'dein Zeichen: $was';
  }

  @override
  String get pass_passt_nicht => 'passt nicht zu deinen Zeichen';

  @override
  String get pass_streit => 'Das passt nicht zu deinen Zeichen.';

  @override
  String pass_heiser(String name) {
    return '$name hat heute keine Stimme und winkt nur freundlich.';
  }

  @override
  String pass_vielleicht(String name) {
    return 'vielleicht $name';
  }

  @override
  String pass_leute_zeigen(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Auf $n Leute zeigen',
      one: 'Auf jemanden zeigen',
    );
    return '$_temp0';
  }

  @override
  String pass_zeige(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Tippe noch $n Leute an.',
      one: 'Tippe die Person an.',
    );
    return '$_temp0';
  }

  @override
  String get pass_doch_nicht => 'Doch nicht';

  @override
  String get pass_regel_zeigen => 'Was dieser Beruf kann';

  @override
  String get pass_notizblock => 'Notizblock';

  @override
  String get pass_notizblock_leer =>
      'Noch ist alles leer. Hier steht später, wer was gesagt hat.';

  @override
  String get pass_zeichen_mit => 'Hat eine Karte';

  @override
  String get pass_zeichen_fraglich => 'Fraglich';

  @override
  String get pass_zeichen_ohne => 'Hat keine Karte';

  @override
  String get pass_karte_bitte => 'Die Fahrkarte, bitte!';

  @override
  String pass_karte_von(String name) {
    return '$name, die Fahrkarte, bitte!';
  }

  @override
  String get pass_mit_titel => 'Eine gültige Karte';

  @override
  String get pass_ohne_titel => 'Keine Fahrkarte!';

  @override
  String get pass_geschuetzt =>
      'Das war nichts. Aber jemand aus Ihrer Mannschaft hat es mit einem Witz gerettet, und ich habe gelacht.';

  @override
  String get pass_ruht => 'Ruht sich noch aus.';

  @override
  String get pass_zu_dunkel =>
      'Das Licht reicht für kein weiteres Gespräch. Jetzt müssen Sie mit dem auskommen, was Sie wissen.';

  @override
  String pass_licht(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Licht für $n Gespräche',
      one: 'Licht für 1 Gespräch',
      zero: 'Kein Licht mehr',
    );
    return '$_temp0';
  }

  @override
  String get pass_rat => 'Rat der Kapitänin';

  @override
  String pass_rat_preis(int n) {
    return 'Rat der Kapitänin für $n Knöpfe';
  }

  @override
  String pass_rat_zu_teuer(int n) {
    return 'Mein Rat kostet $n Knöpfe. So viele klimpern bei Ihnen gerade nicht.';
  }

  @override
  String get pass_rat_mehr =>
      'Aus dem, was Sie bis jetzt wissen, folgt noch nichts Sicheres. Hören Sie erst noch jemandem zu.';

  @override
  String get pass_rat_nichts =>
      'Mehr verraten die Sätze nicht. Jetzt hilft nur noch Ihre Nase.';

  @override
  String get pass_rat_allen => 'allen zusammen';

  @override
  String pass_rat_aus(String namen, int n) {
    return 'Hören Sie noch einmal genau hin, was von $namen kam.';
  }

  @override
  String pass_rat_ohne(String name) {
    return 'Dann kann $name gar keine Karte haben.';
  }

  @override
  String pass_rat_mit(String name) {
    return 'Dann hat $name ganz sicher eine Karte.';
  }

  @override
  String pass_notiz_tasche_mit(String name) {
    return 'In der Tasche von $name steckt eine Karte.';
  }

  @override
  String pass_notiz_tasche_ohne(String name) {
    return 'In der Tasche von $name steckt keine Karte.';
  }

  @override
  String pass_notiz_gleich(String namen) {
    return '$namen: beide gleich.';
  }

  @override
  String pass_notiz_verschieden(String namen) {
    return '$namen: eine Karte, eine keine.';
  }

  @override
  String pass_notiz_dreier_ja(String namen) {
    return '$namen: mindestens eine Person ohne Karte.';
  }

  @override
  String pass_notiz_dreier_nein(String namen) {
    return '$namen: alle mit Karte.';
  }

  @override
  String pass_notiz_ehrlicher(String name) {
    return '$name hat ganz sicher eine Karte.';
  }

  @override
  String pass_notiz_falsche(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Bisher waren $n Sätze falsch.',
      one: 'Bisher war 1 Satz falsch.',
      zero: 'Bisher hat niemand etwas Falsches gesagt.',
    );
    return '$_temp0';
  }

  @override
  String pass_notiz_verwirrt(int n, String namen) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Durcheinander, aber mit Karte: $namen.',
      one: 'Durcheinander, aber mit Karte: $namen.',
    );
    return '$_temp0';
  }

  @override
  String get pass_notiz_verwirrt_keiner =>
      'Niemand am Tisch ist durcheinander.';

  @override
  String get pass_merkmal_hut => 'Hut';

  @override
  String get pass_merkmal_brille => 'Brille';

  @override
  String get pass_merkmal_bart => 'Bart';

  @override
  String get pass_merkmal_rot => 'rotes Haar';

  @override
  String get pass_merkmal_grau => 'graues Haar';

  @override
  String get pass_heuern => 'An Bord behalten';

  @override
  String pass_heuern_statt(String name, String kann) {
    return 'Statt $name ($kann)';
  }

  @override
  String get pass_in_kombuese => 'In die Kombüse, gegen drei Knöpfe';

  @override
  String get pass_alle_gefunden => 'Alle gefunden';

  @override
  String get pass_anlegen => 'Anlegen';

  @override
  String get pass_morgen => 'Zum nächsten Morgen';

  @override
  String get pass_trinkgeld => 'Trinkgeld';

  @override
  String get pass_posten_grund => 'Ein ruhiger Abend';

  @override
  String get pass_posten_ungehoert => 'Leute, die du nicht stören musstest';

  @override
  String get pass_posten_wetter => 'Schlechtes Wetter';

  @override
  String get pass_posten_sauber => 'Niemanden zu Unrecht gefragt';

  @override
  String get pass_posten_mannschaft => 'Deine Mannschaft';

  @override
  String get pass_posten_summe => 'Zusammen';

  @override
  String get pass_so_war_es => 'So war es wirklich';

  @override
  String get pass_war_mit => 'hatte eine Karte';

  @override
  String get pass_war_seekrank => 'hatte eine Karte und war seekrank';

  @override
  String get pass_war_verwirrt => 'hatte eine Karte und war durcheinander';

  @override
  String get pass_ende_kombuese => 'Ab in die Kombüse';

  @override
  String pass_ende_da(String ort) {
    return 'Angekommen in $ort';
  }

  @override
  String get pass_ende_gut =>
      'Alle Leute an Bord haben jetzt eine Karte, und alle hatten Suppe. Mehr kann man von einem Schiff nicht verlangen.';

  @override
  String pass_ende_gefunden(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Leute ohne Karte gefunden',
      one: 'Eine Person ohne Karte gefunden',
    );
    return '$_temp0';
  }

  @override
  String get pass_neue_berufe => 'Ab jetzt auch an Bord';

  @override
  String get pass_verschicken => 'Weitersagen';

  @override
  String pass_verschicken_text(String route, int wind, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Leute',
      one: 'Eine Person',
    );
    return 'Angekommen: $route, Windstärke $wind. $_temp0 ohne Fahrkarte gefunden, alle hatten einen guten Grund.';
  }

  @override
  String pass_tag_teilen(String tag, String sterne, int n) {
    return 'Blinde Passagiere, $tag: $sterne. Ich habe $n Leuten zugehört. Und du?';
  }

  @override
  String get pass_zeile =>
      'Beim Abendessen auf der Kormoran sitzen Leute ohne Fahrkarte. Hör zu, wer sich verplappert.';

  @override
  String get pass_marke => 'Allein auf See';

  @override
  String get pass_an_bord => 'An Bord gehen';

  @override
  String get pass_zurueck_an_bord => 'Zurück an Bord';

  @override
  String pass_plakat_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Leute ohne Karte gefunden',
      one: '1 Person ohne Karte gefunden',
    );
    return '$_temp0';
  }

  @override
  String get pass_kurz_mit => 'Karte';

  @override
  String get pass_kurz_ohne => 'Keine';

  @override
  String get pass_einsetzen => 'Jetzt einsetzen';

  @override
  String get maul_titel => 'Maulwurf im Haus';

  @override
  String get maul_unter =>
      'Fünf Aufträge in einer Nacht, und jemand am Tisch gräbt für die Gegenseite.';

  @override
  String get maul_unter_jeder =>
      'Für fünf bis zwölf: Wem vertraut ihr, wenn einer gräbt?';

  @override
  String get maul_zeile =>
      'Schickt nur Leute los, denen ihr traut. Mindestens zwei von euch graben.';

  @override
  String get maul_marke => '5 bis 12 Leute';

  @override
  String get maul_hin => 'An die Arbeit';

  @override
  String get maul_1 =>
      'Alle erfahren heimlich, wer sie sind. Die meisten halten zur Laterne. Die Maulwürfe graben für die Gegenseite.';

  @override
  String get maul_2 =>
      'Für jeden Auftrag schlägt eine Person ein paar Leute vor, und alle stimmen ab. Im Einsatz kann ein Maulwurf heimlich danebengreifen.';

  @override
  String get maul_3 =>
      'Drei geglückte Aufträge retten das Haus, drei Hügel untergraben es. Danach hat die andere Seite noch eine letzte Gelegenheit.';

  @override
  String get maul_ein_text =>
      'Das Gerät liegt in der Mitte. Wird es geheim, geht es von Hand zu Hand.';

  @override
  String get maul_jeder_text =>
      'Jeder sieht die eigene Rolle auf dem eigenen Gerät und stimmt dort ab. Geredet wird am Tisch, denn da sieht man die Gesichter.';

  @override
  String get maul_besetzung => 'Wer spielt mit?';

  @override
  String get maul_stufe_0 => 'Zum Kennenlernen';

  @override
  String get maul_stufe_1 => 'Mit Pannen';

  @override
  String get maul_stufe_2 => 'Für alte Hasen';

  @override
  String get maul_stufe_0_text =>
      'Laterne, Maulwürfe und die Quelle, die alles weiß und nichts sagen darf.';

  @override
  String get maul_stufe_1_text =>
      'Dazu ein Tollpatsch, der nichts dafür kann, und ab sechs Leuten die Zwillinge.';

  @override
  String get maul_stufe_2_text =>
      'Dazu der Schatten, den nicht einmal die Quelle sieht, und ab sieben Leuten ein Einzelgänger.';

  @override
  String maul_graben(int leute, int zahl) {
    return 'Bei $leute Leuten graben $zahl.';
  }

  @override
  String get maul_seite_laterne => 'Seite der Laterne';

  @override
  String get maul_seite_maulwurf => 'Seite der Maulwürfe';

  @override
  String get maul_r_laterne => 'Laterne';

  @override
  String get maul_r_quelle => 'Die Quelle';

  @override
  String get maul_r_zwilling => 'Zwilling';

  @override
  String get maul_r_tollpatsch => 'Tollpatsch';

  @override
  String get maul_r_maulwurf => 'Maulwurf';

  @override
  String get maul_r_schatten => 'Der Schatten';

  @override
  String get maul_r_einzelgaenger => 'Einzelgänger';

  @override
  String get maul_k_laterne =>
      'Du arbeitest sauber. Finde heraus, wer es nicht tut.';

  @override
  String maul_k_quelle(String namen) {
    return 'Du weißt, wer gräbt: $namen. Hilf dem Tisch, aber lass dir nichts anmerken.';
  }

  @override
  String get maul_k_quelle_fuss =>
      'Erraten die Maulwürfe dich am Ende, gehört das Haus ihnen.';

  @override
  String get maul_k_schatten_da =>
      'Einer gräbt im Schatten. Den siehst auch du nicht.';

  @override
  String maul_k_zwilling(String name) {
    return '$name arbeitet sauber, genau wie du. Das wisst nur ihr beide.';
  }

  @override
  String get maul_k_tollpatsch =>
      'Du meinst es gut. Aber bei deinem ersten Einsatz geht etwas schief, ob du willst oder nicht.';

  @override
  String maul_k_maulwurf(int zahl, String namen) {
    String _temp0 = intl.Intl.pluralLogic(
      zahl,
      locale: localeName,
      other: 'Mit dir graben $namen.',
      one: 'Mit dir gräbt $namen.',
    );
    return '$_temp0 Sorgt dafür, dass drei Aufträge schiefgehen.';
  }

  @override
  String get maul_k_maulwurf_allein =>
      'Du weißt von niemandem, der mit dir gräbt. Sorg dafür, dass drei Aufträge schiefgehen.';

  @override
  String get maul_k_noch_einer => 'Irgendwo gräbt noch jemand allein.';

  @override
  String maul_k_schatten(int zahl, String namen) {
    String _temp0 = intl.Intl.pluralLogic(
      zahl,
      locale: localeName,
      other: 'Mit dir graben $namen.',
      one: 'Mit dir gräbt $namen.',
    );
    return 'Die Quelle sieht dich nicht. $_temp0';
  }

  @override
  String get maul_k_einzelgaenger =>
      'Du gräbst allein. Die anderen Maulwürfe kennen dich nicht, und du kennst sie nicht.';

  @override
  String get maul_o_laterne => 'Weiß nichts, arbeitet sauber.';

  @override
  String get maul_o_quelle => 'Weiß, wer gräbt, und darf es nicht zeigen.';

  @override
  String get maul_o_zwilling =>
      'Zwei, die wissen, dass sie einander trauen können.';

  @override
  String get maul_o_tollpatsch =>
      'Greift beim ersten Einsatz daneben, ohne Absicht.';

  @override
  String get maul_o_maulwurf =>
      'Kennt die anderen Maulwürfe und kann danebengreifen.';

  @override
  String get maul_o_schatten => 'Ein Maulwurf, den die Quelle nicht sieht.';

  @override
  String get maul_o_einzelgaenger => 'Ein Maulwurf, von dem niemand weiß.';

  @override
  String get maul_wer_bist_du => 'Wer bist du heute Nacht?';

  @override
  String get maul_wer_text =>
      'Halt die Karte fest, solange du liest. Zeig sie niemandem.';

  @override
  String get maul_bescheid => 'Ich weiß Bescheid';

  @override
  String maul_auftrag(int n, int m) {
    return 'Auftrag $n von $m';
  }

  @override
  String maul_lampe(String name) {
    return '$name hat die Lampe';
  }

  @override
  String maul_wahl_text(int zahl, String name) {
    return '$zahl Leute übernehmen den Auftrag. Beratet euch, dann entscheidet $name. Selbst mitgehen ist erlaubt.';
  }

  @override
  String maul_wahl_warten(String name) {
    return '$name sucht aus. Redet ruhig mit.';
  }

  @override
  String get maul_vorschlagen => 'Diese Leute vorschlagen';

  @override
  String get maul_schicken => 'Losschicken';

  @override
  String maul_noch(int zahl) {
    return 'Noch $zahl';
  }

  @override
  String get maul_gilt_sofort =>
      'Zweimal abgelehnt: Dieser Vorschlag gilt ohne Abstimmung.';

  @override
  String get maul_zwei_patzer => 'Heute geht es erst bei zwei Patzern schief.';

  @override
  String get maul_vor_zettel => 'Wenn es glückt: ein Zettel über drei Leute';

  @override
  String get maul_vor_foto => 'Wenn es glückt: ein Foto von zwei Leuten';

  @override
  String get maul_vor_kartei => 'Wenn es glückt: eine Karteikarte';

  @override
  String get maul_abst_titel => 'Sollen sie gehen?';

  @override
  String get maul_abst_ein =>
      'Auf drei halten alle den Daumen hoch oder runter. Tippt an, wer dagegen ist.';

  @override
  String get maul_abst_jeder =>
      'Die Stimmen liegen erst offen, wenn alle gewählt haben.';

  @override
  String get maul_dafuer => 'Dafür';

  @override
  String get maul_dagegen => 'Dagegen';

  @override
  String maul_zaehlt(int ja, int nein) {
    return '$ja dafür, $nein dagegen';
  }

  @override
  String get maul_angenommen => 'Angenommen';

  @override
  String get maul_abgelehnt => 'Abgelehnt';

  @override
  String get maul_gestimmt => 'Deine Stimme liegt auf dem Tisch.';

  @override
  String get maul_einsatz => 'Im Einsatz';

  @override
  String get maul_einsatz_text =>
      'Leg eine der beiden Karten in den Umschlag. Niemand erfährt, welche deine war.';

  @override
  String get maul_sauber => 'Sauber gearbeitet';

  @override
  String get maul_sauber_text => 'Alles nach Plan.';

  @override
  String get maul_daneben => 'Danebengegriffen';

  @override
  String get maul_daneben_text => 'Huch. Wie konnte das nur passieren?';

  @override
  String get maul_geht_nicht =>
      'Das bringst du nicht übers Herz. Du hältst zur Laterne.';

  @override
  String get maul_stolpert =>
      'Dir rutscht heute etwas aus der Hand. Leg die saubere Karte hinein, schiefgehen wird es trotzdem.';

  @override
  String get maul_abgeben => 'In den Umschlag';

  @override
  String get maul_unterwegs => 'Sie sind unterwegs';

  @override
  String get maul_unterwegs_text =>
      'Schau dir in Ruhe die Gesichter an, die noch da sind.';

  @override
  String get maul_umschlaege => 'Die Umschläge kommen zurück';

  @override
  String get maul_geglueckt => 'Geglückt';

  @override
  String get maul_schief => 'Schiefgegangen';

  @override
  String maul_patzer(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Patzer',
      one: 'Ein Patzer',
      zero: 'Kein Patzer',
    );
    return '$_temp0';
  }

  @override
  String get maul_nachfrage => 'Zum Vorlesen';

  @override
  String get maul_fund => 'Ein Fund';

  @override
  String maul_leser_text(String name) {
    return '$name sucht aus, wer ihn ansehen darf. Erzählen darf diese Person, was sie will, auch Unsinn.';
  }

  @override
  String maul_soll_ansehen(String name) {
    return '$name soll ihn ansehen';
  }

  @override
  String get maul_wer_ansehen => 'Wer soll ihn ansehen?';

  @override
  String get maul_zettel => 'Ein Zettel';

  @override
  String get maul_foto => 'Ein Foto';

  @override
  String get maul_kartei => 'Eine Karteikarte';

  @override
  String maul_zettel_0(String namen) {
    return '$namen: Von ihnen gräbt niemand.';
  }

  @override
  String maul_zettel_1(String namen) {
    return '$namen: Genau eine Person davon gräbt.';
  }

  @override
  String maul_zettel_2(String namen) {
    return '$namen: Genau zwei davon graben.';
  }

  @override
  String maul_zettel_3(String namen) {
    return '$namen: Sie graben alle drei.';
  }

  @override
  String get maul_foto_wahl =>
      'Zwei Leute sind darauf. Such aus, welche zwei. Dann siehst du, ob sie auf derselben Seite stehen.';

  @override
  String maul_foto_gleich(String namen) {
    return '$namen stehen auf derselben Seite.';
  }

  @override
  String maul_foto_anders(String namen) {
    return '$namen stehen auf verschiedenen Seiten.';
  }

  @override
  String get maul_kartei_wahl => 'Eine Karte darfst du ziehen. Von wem?';

  @override
  String maul_kartei_gut(String namen) {
    return '$namen hält zur Laterne.';
  }

  @override
  String maul_kartei_boese(String namen) {
    return '$namen gräbt.';
  }

  @override
  String get maul_ansehen => 'Ansehen';

  @override
  String get maul_fund_text =>
      'Halt die Karte fest, solange du liest. Danach erzählst du, was du für richtig hältst.';

  @override
  String get maul_gelesen => 'Gelesen';

  @override
  String maul_liest(String name) {
    return '$name sieht sich den Fund an';
  }

  @override
  String maul_hat_gesehen(String name) {
    return '$name hat den Fund gesehen. Fragt nach.';
  }

  @override
  String get maul_anklage => 'Wer hat gegraben?';

  @override
  String maul_anklage_ein(int zahl, String name) {
    return 'Einigt euch auf $zahl Namen und zeigt auf drei. $name trägt sie ein. Stimmen alle, ist das Haus doch noch gerettet.';
  }

  @override
  String maul_anklage_jeder(int zahl) {
    return 'Wähl $zahl Namen. Es zählt, wen die meisten nennen. Stimmen alle, ist das Haus doch noch gerettet.';
  }

  @override
  String get maul_das_sind_sie => 'Das sind sie';

  @override
  String get maul_jagd => 'Wer war die Quelle?';

  @override
  String maul_jagd_text(String namen) {
    return '$namen: Kommt herauf und beratet laut. Trefft ihr die Quelle, gehört das Haus doch euch.';
  }

  @override
  String get maul_jagd_warten =>
      'Die Quelle verzieht jetzt besser keine Miene.';

  @override
  String get maul_das_ist_sie => 'Das ist die Quelle';

  @override
  String get maul_gerettet => 'Das Haus ist gerettet';

  @override
  String get maul_untergraben => 'Das Haus ist untergraben';

  @override
  String maul_ende_verkannt(String name, String quelle) {
    return '$name war gar nicht die Quelle. Das war $quelle.';
  }

  @override
  String maul_ende_entdeckt(String name) {
    return '$name wusste alles, und die Maulwürfe haben es gemerkt.';
  }

  @override
  String get maul_ende_erwischt =>
      'Im letzten Moment habt ihr sie alle erwischt.';

  @override
  String maul_ende_daneben(String namen) {
    return 'Ihr habt auf $namen gezeigt. Das war knapp daneben.';
  }

  @override
  String get maul_ende_geschwiegen =>
      'Drei Laternen brennen, und niemand hat die Quelle verraten.';

  @override
  String get maul_wahrheit => 'So war es wirklich';

  @override
  String maul_b_team(String namen) {
    return 'Im Einsatz: $namen';
  }

  @override
  String maul_b_patzer(String namen) {
    return 'Danebengegriffen: $namen';
  }

  @override
  String maul_b_vorher(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Vorschläge wurden vorher abgelehnt.',
      one: 'Ein Vorschlag wurde vorher abgelehnt.',
    );
    return '$_temp0';
  }

  @override
  String maul_b_fund(String name) {
    return 'Was $name gesehen hat:';
  }

  @override
  String get maul_urkunden => 'Urkunden';

  @override
  String get maul_u_durchschaut => 'Zu schlau';

  @override
  String get maul_u_durchschaut_text => 'wusste alles, und das sah man';

  @override
  String get maul_u_verkannt => 'Falsche Quelle';

  @override
  String get maul_u_verkannt_text =>
      'hat so klug geschaut, dass die Maulwürfe darauf hereinfielen';

  @override
  String get maul_u_schaufel => 'Goldene Schaufel';

  @override
  String get maul_u_schaufel_text => 'hat am fleißigsten gegraben';

  @override
  String get maul_u_unschuld => 'Unschuldsmiene';

  @override
  String get maul_u_unschuld_text =>
      'hat gegraben und kein einziges Mal danebengegriffen';

  @override
  String get maul_u_pech => 'Zwei linke Hände';

  @override
  String get maul_u_pech_text => 'hat gepatzt, ganz ohne böse Absicht';

  @override
  String get maul_u_nase => 'Spürnase';

  @override
  String get maul_u_nase_text =>
      'hat am besten gewusst, wen man lieber zu Hause lässt';

  @override
  String get maul_u_weste => 'Weiße Weste';

  @override
  String get maul_u_weste_text =>
      'war bei den meisten geglückten Aufträgen dabei';

  @override
  String get maul_u_vertrauen => 'Herz aus Gold';

  @override
  String get maul_u_vertrauen_text => 'hat den Maulwürfen am öftesten vertraut';

  @override
  String get maul_nochmal => 'Noch eine Nacht';

  @override
  String get maul_teilen => 'Bericht verschicken';

  @override
  String get maul_bericht => 'Nachtbericht';

  @override
  String get maul_ab_fuenf => 'Ihr braucht mindestens fünf Leute.';

  @override
  String get maul_ruht_text =>
      'Zum Graben braucht es mindestens vier Leute am Tisch.';

  @override
  String maul_plakat_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Nächte gespielt',
      one: 'Eine Nacht gespielt',
    );
    return '$_temp0';
  }

  @override
  String get maul_ruf_unschuldig => 'Ich war es nicht!';

  @override
  String get maul_ruf_verdacht => 'Sehr verdächtig.';

  @override
  String get maul_ruf_vertrau => 'Vertraut mir!';

  @override
  String get maul_ruf_nein => 'Bloß nicht!';

  @override
  String get maul_ruf_gut => 'Gute Leute.';

  @override
  String maul_laterne_an(int n) {
    return 'Auftrag $n: geglückt';
  }

  @override
  String maul_laterne_aus(int n) {
    return 'Auftrag $n: schiefgegangen';
  }

  @override
  String maul_laterne_offen(int n, int zahl) {
    return 'Auftrag $n: $zahl Leute';
  }

  @override
  String get maul_zentrale => 'Nachtzentrale';

  @override
  String get kino_zuzweit => 'Zu zweit';

  @override
  String get kino_zuzweit_text =>
      'Eine Person dreht die Kurbel, die andere spielt. Und manchmal klemmt der Film.';

  @override
  String get kino_kurbel_los => 'Drehen!';

  @override
  String get kino_kurbel_schneller => 'Schneller!';

  @override
  String get kino_kurbel_ruhiger => 'Ruhiger!';

  @override
  String get kino_kurbel_gut => 'Genau so!';

  @override
  String get kino_kurbel_klemmt => 'Klemmt! Zurück!';

  @override
  String get kino_kurbel_tasten => 'Oder ↑ → ↓ ← im Kreis';

  @override
  String get kino_bruecke =>
      'Der Film klemmt! Halte den Saal bei Laune: links, rechts, links, rechts!';

  @override
  String get kino_kleben => 'Selbst geklebt';

  @override
  String get kino_kleben_karte_text =>
      'Kleb aus alten Szenen einen neuen Film, schreib die Tafeln dazu und schick ihn weiter. Wer ihn bekommt, setzt sich ans Klavier und rät, welche Musik du gemeint hast.';

  @override
  String get kino_kleben_zu =>
      'Nach dem ersten Abend darfst du an den Klebetisch.';

  @override
  String get kino_kleben_text =>
      'Zwei bis sechs Stücke, dazwischen deine eigenen Tafeln. Such zu jedem das Blatt aus, das du meinst: Wer den Film begleitet, findet es zwischen zwei falschen auf dem Pult.';

  @override
  String get kino_kleben_neu => 'Neuen Film kleben';

  @override
  String get kino_kleben_fremd => 'Film von jemandem';

  @override
  String get kino_kleben_vor => 'Vorführen';

  @override
  String get kino_kleben_schicken => 'Verschicken';

  @override
  String get kino_kleben_wuerfeln => 'Alles neu würfeln';

  @override
  String get kino_kleben_titel => 'Wie heißt der Film?';

  @override
  String get kino_kleben_ohne => 'Ein Film ohne Titel';

  @override
  String get kino_kleben_karte => 'Was steht auf der Tafel?';

  @override
  String get kino_kleben_tafel => 'Tafel würfeln';

  @override
  String get kino_kleben_leer =>
      'Noch zu kurz. Nimm mindestens zwei Stücke aus der Dose.';

  @override
  String get kino_kleben_dose => 'Filmdose';

  @override
  String get kino_kleben_dose_text =>
      'Jede Szene, die du begleitet hast. Tipp eine an, und sie klebt hinten dran.';

  @override
  String get kino_kleben_voll => 'Mehr als sechs Stücke hält der Kleber nicht.';

  @override
  String get kino_kleben_musik => 'Musik';

  @override
  String get kino_kleben_musik_text => 'Welches Blatt meinst du?';

  @override
  String get kino_kleben_farbe => 'Farbe';

  @override
  String get kino_kleben_gang_0 => 'Gemächlich';

  @override
  String get kino_kleben_gang_1 => 'Wie gedreht';

  @override
  String get kino_kleben_gang_2 => 'Flott';

  @override
  String get kino_kleben_gang_3 => 'Immer schneller';

  @override
  String get kino_kleben_hoch => 'Weiter nach vorn';

  @override
  String get kino_kleben_runter => 'Weiter nach hinten';

  @override
  String get kino_kleben_weg => 'Herausschneiden';

  @override
  String kino_kleben_gruss(String titel) {
    return '„$titel“, ein Stummfilm von mir. Setz dich ans Klavier und rate, welche Musik ich gemeint habe:';
  }

  @override
  String kino_kleben_stuecke(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Stücke',
      one: 'Ein Stück',
    );
    return '$_temp0';
  }

  @override
  String get kino_kleben_loeschen => 'Film wegwerfen';

  @override
  String kino_kleben_loeschen_frage(String titel) {
    return '„$titel“ ist dann weg. Verschickte Links gehen weiter.';
  }

  @override
  String get kino_fremd_frage =>
      'Füg hier den ganzen Link ein oder nur den Code.';

  @override
  String get kino_fremd_feld => 'Link oder Code';

  @override
  String get kino_fremd_falsch =>
      'Dieser Film ist unterwegs gerissen. Lass dir den Link noch einmal schicken und nimm ihn ganz.';

  @override
  String get kino_fremd_los => 'Einlegen';

  @override
  String kino_fremd_zeigt(String name) {
    return '$name zeigt';
  }

  @override
  String get kino_fremd_jemand => 'Jemand zeigt';

  @override
  String kino_fremd_text(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Szenen',
    );
    return '$_temp0, frisch geklebt. Vor jeder liegen drei Blätter auf dem Pult, und nur eins davon war gemeint.';
  }

  @override
  String get kino_fremd_welches => 'Welches Blatt war gemeint?';

  @override
  String kino_fremd_getroffen(int n, int alle) {
    return '$n von $alle getroffen';
  }

  @override
  String get kino_fremd_genau => 'Genau das war gemeint.';

  @override
  String kino_fremd_gemeint(String titel) {
    return 'Gemeint war: $titel';
  }

  @override
  String get kino_fremd_zurueck => 'Ergebnis zurückschicken';

  @override
  String kino_fremd_gruss(String titel, int n, int alle, int sterne) {
    return '„$titel“ ist gelaufen. $n von $alle Blättern habe ich erraten, $sterne von 3 Sternen gab es vom Saal.';
  }

  @override
  String get kino_fremd_selbst => 'Selbst einen kleben';

  @override
  String get kino_eigen_ende => 'Ende';

  @override
  String kino_drehtag(int nr) {
    return 'Drehtag $nr';
  }

  @override
  String get kino_dreh_titel => 'Vilmas Film';

  @override
  String get kino_dreh_text =>
      'Frühling 1929. Vilma steht hinter der Leinwand und bewegt ihre Figuren nach Gehör: Was du spielst, entscheidet, was sie tun. In jeder Szene stecken drei verschiedene Filme.';

  @override
  String get kino_dreh_zu =>
      'Wenn alle zwölf Buchstaben beisammen sind, dreht hier jemand einen eigenen Film. Und du führst Regie, vom Klavier aus.';

  @override
  String kino_dreh_klappen(int n, int von) {
    return '$n von $von Klappen gedreht';
  }

  @override
  String kino_dreh_weiter(int nr, String titel) {
    return 'Drehtag $nr: $titel';
  }

  @override
  String get kino_dreh_wieder => 'Die Premiere noch einmal';

  @override
  String kino_dreh_seite(int nr) {
    return 'Drehbuch, Seite $nr';
  }

  @override
  String get kino_dreh_frage => 'Was spielst du?';

  @override
  String kino_dreh_szene(int s, int k) {
    return 'Szene $s, Klappe $k';
  }

  @override
  String get kino_dreh_wie => 'So stand es im Drehbuch';

  @override
  String get kino_dreh_anders => 'Stand nicht im Drehbuch';

  @override
  String get kino_dreh_offen => 'Noch nicht gedreht';

  @override
  String get kino_dreh_nimm => 'Die nehmen wir';

  @override
  String get kino_dreh_noch => 'Noch eine Klappe';

  @override
  String get kino_zuviel => 'Ein Bild zu viel';

  @override
  String get kino_zuviel_text =>
      'Auf einem dieser Bilder sitzt jemand, der im Drehbuch nicht vorkommt.';

  @override
  String get kino_zuviel_nein =>
      'Auf diesem Bild spielen alle mit, die mitspielen sollen.';

  @override
  String get kino_zuviel_hier => 'Auf diesem Bild';

  @override
  String get kino_zuviel_ja => 'Da sitzt er';

  @override
  String kino_zuviel_ja_text(int nr) {
    String _temp0 = intl.Intl.pluralLogic(
      nr,
      locale: localeName,
      other: 'Schon wieder der Vogel. Bild $nr für das Daumenkino.',
      one: 'Ein Vogel aus schwarzem Papier. Das erste Bild für das Daumenkino.',
    );
    return '$_temp0';
  }

  @override
  String get kino_daumenkino => 'Daumenkino';

  @override
  String kino_daumenkino_text(int n) {
    return '$n von 12 Bildern';
  }

  @override
  String get kino_daumenkino_los => 'Durchblättern';

  @override
  String get kino_wer_frage => 'Wer war es?';

  @override
  String get kino_wer_text =>
      'Elf Nächte, elf Vögel. Du hast alles gesehen, was man sehen konnte. Auf wen zeigst du?';

  @override
  String get stamm_titel => 'Die Stammrunde';

  @override
  String get stamm_unter => 'Eure Leute, euer Pokal, euer Buch.';

  @override
  String get stamm_zeile =>
      'Alle Partyspiele, ein Pokal: Wer gewinnt, nimmt ihn mit, und im Buch steht, wie es wirklich war.';

  @override
  String get stamm_marke => 'Für eure Runde · ab 2 Personen';

  @override
  String stamm_plakat_stand(int spiele) {
    String _temp0 = intl.Intl.pluralLogic(
      spiele,
      locale: localeName,
      other: '$spiele Spiele im Buch',
      one: 'Ein Spiel im Buch',
    );
    return '$_temp0';
  }

  @override
  String get stamm_rein => 'Ins Hinterzimmer';

  @override
  String get stamm_1 =>
      'Spielt, was ihr wollt. Jedes Partyspiel trägt sich hier von selbst ein.';

  @override
  String get stamm_2 =>
      'Wer gewinnt, bekommt den Wanderpokal. Mit jeder Übergabe hängt etwas mehr daran.';

  @override
  String get stamm_3 =>
      'Vierundzwanzig Vorhaben füllen das Zimmer: Uhr, Kuchen, Kronleuchter und eine ungeladene Katze.';

  @override
  String get stamm_wer => 'Wer ist heute da?';

  @override
  String get stamm_wer_text =>
      'Tippt an, wer mitspielt. Neue Leute setzt ihr unten dazu.';

  @override
  String get stamm_wer_erste =>
      'Setzt euch! Gesicht antippen zum Tauschen, Namen eintragen, fertig.';

  @override
  String get stamm_neue => 'Neu dabei';

  @override
  String get stamm_name => 'Wie heißt eure Runde?';

  @override
  String get stamm_name_vorschlag => 'Vorschlag';

  @override
  String get stamm_sitzen => 'Alle sitzen';

  @override
  String stamm_zahl(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Leute am Tisch',
      one: 'Eine Person, es fehlt noch jemand',
      zero: 'Noch niemand',
    );
    return '$_temp0';
  }

  @override
  String get stamm_was => 'Was spielen wir?';

  @override
  String stamm_sucht_aus(String name) {
    return '$name sucht aus';
  }

  @override
  String get stamm_sucht_aus_text =>
      'Wer hinten liegt, darf aussuchen. Reißt eine Karte ab.';

  @override
  String get stamm_ein_geraet => 'Ein Gerät für alle';

  @override
  String get stamm_jeder => 'Jeder am eigenen';

  @override
  String get stamm_andere => 'Andere Karten';

  @override
  String get stamm_fremd => 'Etwas anderes gespielt';

  @override
  String get stamm_fremd_text =>
      'Auch fremde Spiele kommen ins Buch. Wer hat gewonnen?';

  @override
  String get stamm_fremd_name => 'Wie hieß das Spiel?';

  @override
  String get stamm_fremd_ohne => 'ein fremdes Spiel';

  @override
  String get stamm_fremd_zusammen => 'Alle zusammen geschafft';

  @override
  String get stamm_eintragen => 'Ins Buch damit';

  @override
  String get stamm_umsetzen => 'Es fehlt jemand';

  @override
  String get stamm_schluss => 'Schluss für heute';

  @override
  String get stamm_zurueck => 'Zurück ins Zimmer';

  @override
  String get stamm_buch => 'Das Protokollbuch';

  @override
  String get stamm_buch_text => 'Geführt von Willibald Zwirn, Schriftführer.';

  @override
  String get stamm_buch_leer => 'Noch steht nichts darin.';

  @override
  String get stamm_buch_aelter => 'Weiter zurückblättern';

  @override
  String get stamm_leute => 'Wer dazugehört';

  @override
  String get stamm_leute_text =>
      'Unter jedem Gesicht hängen die Türschilder. Sie gehören, wem sie gerade zustehen.';

  @override
  String stamm_spiele(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Spiele',
      one: 'ein Spiel',
    );
    return '$_temp0';
  }

  @override
  String stamm_siege(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Siege',
      one: 'ein Sieg',
      zero: 'noch kein Sieg',
    );
    return '$_temp0';
  }

  @override
  String stamm_pokale(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Mal den Pokal geholt',
      one: 'Einmal den Pokal geholt',
      zero: 'Der Pokal war noch nie hier',
    );
    return '$_temp0';
  }

  @override
  String stamm_gern(String spiel) {
    return 'Am liebsten: $spiel';
  }

  @override
  String stamm_gegner(String name) {
    return 'Verliert am häufigsten gegen $name';
  }

  @override
  String get stamm_schild_frei => 'Noch zu vergeben';

  @override
  String get stamm_ruht => 'Setzt aus';

  @override
  String stamm_ruht_tun(String name) {
    return '$name aussetzen lassen';
  }

  @override
  String stamm_ruht_da(String name) {
    return '$name zurückholen';
  }

  @override
  String get stamm_vorhaben => 'Was wir vorhaben';

  @override
  String stamm_vorhaben_text(int da, int alle) {
    return '$da von $alle geschafft. Jedes bringt etwas ins Zimmer.';
  }

  @override
  String stamm_dafuer(String ding) {
    return 'Dafür: $ding';
  }

  @override
  String stamm_neu_im_zimmer(String ding) {
    return 'Neu im Zimmer: $ding';
  }

  @override
  String get stamm_pokal => 'Der Wanderpokal';

  @override
  String stamm_pokal_bei(String name) {
    return 'Er steht bei $name.';
  }

  @override
  String get stamm_pokal_frei =>
      'Er war einmal eine Kaffeekanne und wartet auf jemanden, der gewinnt.';

  @override
  String get stamm_pokal_wege => 'Wer ihn schon hatte';

  @override
  String get stamm_pokal_daran => 'Was daran hängt';

  @override
  String get stamm_umdrehen => 'Umdrehen';

  @override
  String get stamm_zurueckdrehen => 'Wieder hinstellen';

  @override
  String stamm_geht_an(String name) {
    return 'Der Pokal geht an $name';
  }

  @override
  String stamm_bleibt_bei(String name) {
    return '$name behält den Pokal';
  }

  @override
  String stamm_mal(int n) {
    return '$n Mal hintereinander';
  }

  @override
  String get stamm_zusammen_ja => 'Zusammen geschafft!';

  @override
  String get stamm_zusammen_nein => 'Diesmal nicht';

  @override
  String get stamm_steht_im_buch => 'Steht im Buch';

  @override
  String stamm_ding_neu(String ding) {
    return 'Neu daran: $ding';
  }

  @override
  String stamm_rede(String name) {
    return '$name, ein paar Worte!';
  }

  @override
  String get stamm_rede_text =>
      'Die Dankesrede dauert eine halbe Minute. Diese drei Wörter müssen vorkommen:';

  @override
  String get stamm_rede_los => 'Rede halten';

  @override
  String get stamm_rede_nein => 'Lieber nicht';

  @override
  String get stamm_rede_fertig => 'Beifall bitte!';

  @override
  String get stamm_klatschen => 'Klatscht!';

  @override
  String get stamm_klatschen_text =>
      'Tippt, so schnell ihr könnt, alle zusammen.';

  @override
  String get stamm_beifall_0 => 'Verlegenes Hüsteln';

  @override
  String get stamm_beifall_1 => 'Höflicher Beifall';

  @override
  String get stamm_beifall_2 => 'Kräftiger Beifall';

  @override
  String get stamm_beifall_3 => 'Der ganze Tisch steht!';

  @override
  String get stamm_weiter => 'Weiter';

  @override
  String get stamm_bild => 'Bild vom Abend';

  @override
  String get stamm_bild_knopf => 'Bild verschicken';

  @override
  String stamm_bild_pokal(String name) {
    return 'Mit dem Pokal nach Hause: $name';
  }

  @override
  String get stamm_zur_runde => 'Zur Stammrunde';

  @override
  String get stamm_steht => 'Eingetragen ins Buch der Stammrunde';

  @override
  String get stamm_mehr_leute => 'Mindestens zwei Leute';

  @override
  String get stamm_spiel_krimi => 'Der Krimiabend';

  @override
  String get stamm_versteckt => 'Das verrät Zwirn erst ganz am Schluss.';

  @override
  String stamm_seite_dabei(String namen) {
    return 'Dabei: $namen';
  }

  @override
  String get stamm_wer_gewann => 'Wer hat gewonnen?';

  @override
  String get stamm_wer_gewann_text => 'Sagt es Zwirn, er wartet mit dem Stift.';

  @override
  String get stamm_wer_gewann_seite => 'Tippt an, wer in der Siegerbande war.';

  @override
  String get vog_zeile =>
      'Eine Person ist die Elster und fährt unsichtbar durch Europa. Die anderen stellen das Netz.';

  @override
  String get vog_marke => 'Zwei bis sechs Leute oder allein';

  @override
  String vog_plakat_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Partien gespielt',
      one: 'Eine Partie gespielt',
    );
    return '$_temp0';
  }

  @override
  String get abzeichen_elster => 'Höflich abgeführt';

  @override
  String get abzeichen_elster_text =>
      'Erwische zehn Leute aus der Bande der Elstern.';

  @override
  String get abzeichen_kursbuch => 'Das Kursbuch auswendig';

  @override
  String get abzeichen_kursbuch_text =>
      'Bring in „Die Elstern“ alle zehn Kapitel ans Ziel.';

  @override
  String get abzeichen_wartesaal => 'Zwölf Abende im Wartesaal';

  @override
  String get abzeichen_wartesaal_text =>
      'Gewinn in „Vogelfrei“ jeden der zwölf Winterabende.';

  @override
  String get abzeichen_federn => 'Mit fremden Federn';

  @override
  String get abzeichen_federn_text =>
      'Gewinn „Vogelfrei“ fünfmal als Elster und fünfmal mit der Bahnpolizei.';

  @override
  String get hut_titel => 'Der Hut';

  @override
  String get hut_unter =>
      'Alle schreiben Zettel. Dieselben Zettel kommen dann in jeder Runde wieder dran: erst erzählen, dann ein Wort, dann nur noch vormachen.';

  @override
  String get hut_karte_text =>
      'Eure eigenen Zettel, dreimal hintereinander. Und jedes Mal dürft ihr weniger sagen.';

  @override
  String get hut_aufstellen => 'Hut aufstellen';

  @override
  String get hut_fortsetzen => 'Mit dem Hut weiter';

  @override
  String hut_drin(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Zettel im Hut',
      one: 'Ein Zettel im Hut',
      zero: 'Der Hut ist leer',
    );
    return '$_temp0';
  }

  @override
  String get hut_feld => 'Schreib es auf';

  @override
  String get hut_rein => 'In den Hut';

  @override
  String get hut_anstoss_neu => 'Andere Idee';

  @override
  String hut_von_dir(int n, int m) {
    return 'Dein Zettel $n von $m';
  }

  @override
  String get hut_doppelt =>
      'Liegt schon drin. Zwei Leute, ein Gedanke. Schreib etwas anderes.';

  @override
  String get hut_voll => 'Mehr passt nicht hinein.';

  @override
  String get hut_weitergeben => 'Deine drei sind drin.';

  @override
  String get hut_weitergeben_text =>
      'Jetzt schreibt die nächste Person. Was du geschrieben hast, sieht sie nicht.';

  @override
  String get hut_naechste => 'Ich bin dran';

  @override
  String get hut_noch_einer => 'Noch einer von mir';

  @override
  String get hut_ziehen => 'Überraschung dazu';

  @override
  String hut_gezogen(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n fremde Zettel liegen drin. Die kennt noch niemand.',
      one: 'Ein fremder Zettel liegt drin. Den kennt noch niemand.',
    );
    return '$_temp0';
  }

  @override
  String hut_auffuellen(int n) {
    return 'Auf $n auffüllen';
  }

  @override
  String get hut_aus_schublade => 'Aus eurer Schublade';

  @override
  String hut_alte_drin(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n alte Zettel von euch sind wieder dabei.',
      one: 'Ein alter Zettel von euch ist wieder dabei.',
    );
    return '$_temp0';
  }

  @override
  String get hut_schublade => 'Eure Schublade';

  @override
  String get hut_schublade_text =>
      'Was ihr selbst geschrieben habt. Es bleibt auf diesem Gerät.';

  @override
  String get hut_schublade_zeig => 'Schublade ansehen';

  @override
  String get hut_schublade_leer =>
      'Alles weg. Eure nächsten Zettel landen wieder hier.';

  @override
  String get hut_weg => 'Zettel wegwerfen';

  @override
  String hut_fehlen(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Noch $n Zettel, dann geht es los.',
      one: 'Noch ein Zettel, dann geht es los.',
    );
    return '$_temp0';
  }

  @override
  String get hut_genug =>
      'Ihr könnt anfangen. Zwanzig Zettel sind gut, dreißig sind besser.';

  @override
  String get hut_los => 'Hut schütteln';

  @override
  String get hut_leeren => 'Hut ausleeren';

  @override
  String get hut_leeren_ja => 'Wirklich alle Zettel weg?';

  @override
  String get hut_zugabe => 'Zugabe: nur Geräusche';

  @override
  String get hut_zugabe_text =>
      'Eine vierte Runde. Dann wird nur noch gequakt, gequietscht und gebrummt.';

  @override
  String get hut_art_einwort => 'Jede Person nur ein Wort';

  @override
  String hut_runde(int n, int m) {
    return 'Runde $n von $m';
  }

  @override
  String get hut_r_erklaeren => 'Erzählen';

  @override
  String get hut_r_einwort => 'Ein Wort';

  @override
  String get hut_r_vormachen => 'Vormachen';

  @override
  String get hut_r_geraeusche => 'Geräusche';

  @override
  String get hut_t_erklaeren =>
      'Sagt alles, was euch einfällt, nur nicht das, was auf dem Zettel steht.';

  @override
  String get hut_t_einwort =>
      'Jede Person sagt genau ein Wort. Dieselben Zettel wie eben, also erinnert euch gut.';

  @override
  String get hut_t_vormachen =>
      'Kein Ton mehr. Es gibt nur noch Hände, Füße und Gesichter.';

  @override
  String get hut_t_geraeusche =>
      'Keine Wörter, keine Hände. Quakt, quietscht und brummt.';

  @override
  String get hut_neu => 'Der Hut war leer. Jetzt sind alle Zettel wieder drin.';

  @override
  String hut_rest(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Sekunden sind noch übrig. Ihr fangt damit an.',
      one: 'Eine Sekunde ist noch übrig. Ihr fangt damit an.',
    );
    return '$_temp0';
  }

  @override
  String get hut_leer => 'Hut leer!';

  @override
  String get hut_ende => 'Der Hut ist leer';

  @override
  String get hut_ende_text =>
      'Immer dieselben Zettel, und trotzdem hat jemand gefragt, was das sein soll.';

  @override
  String hut_ende_allein(int n) {
    return 'Jeden Zettel in jeder Runde erraten. Gebraucht habt ihr dafür $n Anläufe.';
  }

  @override
  String get hut_abend => 'Zettel des Abends';

  @override
  String get hut_zaeh => 'Der hartnäckigste';

  @override
  String hut_zaeh_text(int n) {
    return 'Zusammen $n Sekunden lang oben';
  }

  @override
  String get hut_flink => 'Der schnellste';

  @override
  String hut_flink_text(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Erraten in $n Sekunden',
      one: 'Erraten in einer Sekunde',
    );
    return '$_temp0';
  }

  @override
  String get hut_wander => 'Der anhänglichste';

  @override
  String hut_wander_text(int n) {
    return '$n-mal zurück in den Hut geflogen';
  }

  @override
  String get hut_nochmal => 'Neuer Hut';

  @override
  String get handgriff_schluesselbund_auftrag =>
      'Finde zu jedem Schloss den richtigen Schlüssel.';

  @override
  String get handgriff_schluesselbund_hilfe =>
      'Die Ringe im Blech zeigen, wo der Bart Lücken braucht.';

  @override
  String get handgriff_schluesselbund_drehen =>
      'Er geht hinein. Jetzt dreh ihn rechts herum.';

  @override
  String get handgriff_schluesselbund_andersherum =>
      'Andersherum. Rechts herum geht es auf.';

  @override
  String get handgriff_schluesselbund_dick =>
      'Der Bart ist zu breit für dieses Loch.';

  @override
  String get handgriff_schluesselbund_duenn =>
      'Der dreht leer durch. Sein Bart ist zu schmal.';

  @override
  String get handgriff_schluesselbund_stift =>
      'Im Loch steht ein Stift. Hier muss ein hohler hinein.';

  @override
  String get handgriff_schluesselbund_schlitz =>
      'Das ist nur ein Schlitz. Hier muss ein flacher hinein.';

  @override
  String get handgriff_schluesselbund_rund =>
      'Ein flacher Schlüssel und ein rundes Loch. Nein.';

  @override
  String get handgriff_schluesselbund_klemmt =>
      'Er klemmt. Vergleich den Bart mit den Ringen im Blech.';

  @override
  String get handgriff_schluesselbund_punkte =>
      'Er klemmt. Die Punkte auf dem Griff sind andere.';

  @override
  String get handgriff_kopfhoerer_auftrag =>
      'Finde heraus, welcher Regler zu welchem Mikrofon gehört.';

  @override
  String get handgriff_kopfhoerer_hilfe =>
      'Steck den Kopfhörer in eine Buchse und hör hinein.';

  @override
  String get handgriff_kopfhoerer_kleben =>
      'Wo ist das? Tippe auf das Bild, das im selben Takt lebt.';

  @override
  String get handgriff_kopfhoerer_zuerst => 'Hör erst einen Augenblick hinein.';

  @override
  String get handgriff_kopfhoerer_wackelt =>
      'Wackelkontakt. Dreh den Stecker, bis es klar wird.';

  @override
  String get handgriff_kopfhoerer_leise =>
      'Da ist fast nichts. Dreh den Kopfhörer lauter.';

  @override
  String get handgriff_kopfhoerer_laut =>
      'Das war zu laut. Jetzt hört man auf einem Ohr das Meer.';

  @override
  String get handgriff_kopfhoerer_nein =>
      'Das klingt anders. Hör noch einmal hin.';

  @override
  String get handgriff_hausstrom_auftrag =>
      'Finde heraus, welche Sicherung wozu gehört.';

  @override
  String get handgriff_hausstrom_hilfe =>
      'Rate, häng das Schild an, und dann dreh die Sicherung heraus.';

  @override
  String get handgriff_hausstrom_drehen =>
      'Jetzt dreh sie links herum heraus. Wo wird es dunkel?';

  @override
  String get handgriff_hausstrom_andersherum =>
      'Andersherum. Links herum geht es auf.';

  @override
  String get handgriff_hausstrom_zuletzt =>
      'Und jetzt bleibt eine davon draußen.';

  @override
  String get handgriff_hausstrom_falsch =>
      'Die nicht. Die kommt wieder hinein.';

  @override
  String get handgriff_zeichensprache_auftrag => 'Mach es mit den Händen nach.';

  @override
  String get handgriff_zeichensprache_hilfe =>
      'Schau hin. Dann zieh eine Hand auf dein Spiegelbild und mach es nach.';

  @override
  String get handgriff_zeichensprache_form => 'Die Finger stehen noch anders.';

  @override
  String get handgriff_zeichensprache_stelle => 'Die Hand gehört woandershin.';

  @override
  String get handgriff_zeichensprache_beide => 'Dazu braucht man beide Hände.';

  @override
  String get handgriff_zeichensprache_tippen =>
      'Fast. Jetzt tipp zweimal auf die Hand.';

  @override
  String get handgriff_zeichensprache_huepfen =>
      'Fast. Jetzt lass sie zur Seite davonhüpfen.';

  @override
  String get handgriff_zeichensprache_still =>
      'Fast. Jetzt halt die Hand einen Moment fest.';

  @override
  String get handgriff_zeichensprache_wackeln =>
      'Fast. Jetzt wackel hin und her.';

  @override
  String get handgriff_zeichensprache_weg =>
      'Fast. Jetzt zieh die Hand nach vorn weg.';

  @override
  String get handgriff_zeichensprache_hoch =>
      'Fast. Jetzt zieh die Hand nach oben.';

  @override
  String get handgriff_zeichensprache_kreis =>
      'Fast. Jetzt führ sie einmal im Kreis.';

  @override
  String get handgriff_zeichensprache_anderes =>
      'Das war auch ein Wort. Nur nicht dieses.';

  @override
  String get handgriff_zeichensprache_unsinn => 'Das war leider kein Wort.';

  @override
  String get handgriff_zeichensprache_danach =>
      'Und jetzt du. Diesmal zeigt es dir niemand.';

  @override
  String get handgriff_zeichensprache_schau => 'Schau noch einmal genau hin.';

  @override
  String get handgriff_zeichensprache_finger =>
      'So stehen die Finger. Jetzt zieh die Hand an ihre Stelle.';

  @override
  String get handgriff_querschnitt_auftrag => 'Wer war wo?';

  @override
  String get handgriff_querschnitt_hilfe =>
      'Trag jemanden durch die dunklen Zimmer. Die Laterne geht mit.';

  @override
  String get handgriff_querschnitt_horch =>
      'Tippe auf ein dunkles Zimmer und hör hin.';

  @override
  String get handgriff_querschnitt_falsch => 'Hier war jemand anders.';

  @override
  String get handgriff_querschnitt_besetzt => 'Hier ist schon jemand.';

  @override
  String get handgriff_nachtragen_auftrag => 'Schreib die Sätze zu Ende.';

  @override
  String get handgriff_nachtragen_hilfe =>
      'Radier den Strich weg. Dann zieh einen Fund an den Satz.';

  @override
  String get handgriff_nachtragen_falsch =>
      'Der Satz stolpert. Radier das wieder weg.';

  @override
  String get handgriff_nachtragen_erst =>
      'Da steht schon etwas. Radier es erst weg.';

  @override
  String get handgriff_verteilen_auftrag => 'Gib jedem, was ihm gehört.';

  @override
  String get handgriff_verteilen_hilfe =>
      'Antippen zum Hineinsehen, hinziehen zum Geben. Fragen darf man auch.';

  @override
  String get handgriff_verteilen_falsch => 'Das gehört jemand anderem.';

  @override
  String get handgriff_verteilen_frage =>
      'Wer steht noch mit leeren Händen da?';

  @override
  String get handgriff_verteilen_bleibt => 'Eins bleibt übrig. Dreh es um.';

  @override
  String get handgriff_verteilen_rest => 'Auf der Rückseite steht nichts.';

  @override
  String get handgriff_verteilen_hat => 'Da ist schon etwas in der Hand.';

  @override
  String get handgriff_mitschrift_auftrag => 'Schreib mit, was du hörst.';

  @override
  String get handgriff_mitschrift_hilfe =>
      'Halt den Stift gedrückt, solange du etwas hörst. Ist es still, heb ihn an.';

  @override
  String get handgriff_mitschrift_heb => 'Still. Heb den Stift.';

  @override
  String get handgriff_mitschrift_zuviel =>
      'Dein Strich hat keine Pausen, dabei war es zwischendurch still. Noch einmal.';

  @override
  String get handgriff_mitschrift_luecke =>
      'Da fehlt etwas. Halt den Stift gedrückt, solange du etwas hörst.';

  @override
  String get handgriff_mitschrift_deiner => 'Deiner';

  @override
  String get handgriff_mitschrift_frage =>
      'Welcher Zettel klingt genauso wie deiner?';

  @override
  String get handgriff_mitschrift_falsch => 'Der klingt anders.';

  @override
  String get els_titel => 'Die Elstern';

  @override
  String get els_unter =>
      'Mit Nachtzug und Kursbuch quer durch Europa, einer sehr höflichen Bande hinterher.';

  @override
  String get els_so => 'So.';

  @override
  String get els_mo => 'Mo.';

  @override
  String get els_di => 'Di.';

  @override
  String get els_mi => 'Mi.';

  @override
  String get els_do => 'Do.';

  @override
  String get els_fr => 'Fr.';

  @override
  String get els_sa => 'Sa.';

  @override
  String get els_bummelzug => 'Bummelzug';

  @override
  String get els_eilzug => 'Eilzug';

  @override
  String get els_nachtzug => 'Nachtzug';

  @override
  String get els_schiff => 'Schiff';

  @override
  String els_stunden(int n) {
    return '$n Std.';
  }

  @override
  String els_minuten(int n) {
    return '$n Min.';
  }

  @override
  String els_stunden_minuten(int h, int m) {
    return '$h Std. $m Min.';
  }

  @override
  String get els_haar => 'Haar';

  @override
  String get els_haar_0 => 'schwarzes Haar';

  @override
  String get els_haar_1 => 'rotes Haar';

  @override
  String get els_haar_2 => 'blondes Haar';

  @override
  String get els_haar_3 => 'graues Haar';

  @override
  String get els_kopf => 'Kopf';

  @override
  String get els_kopf_0 => 'ohne Hut';

  @override
  String get els_kopf_1 => 'Melone';

  @override
  String get els_kopf_2 => 'Baskenmütze';

  @override
  String get els_kopf_3 => 'Schiebermütze';

  @override
  String get els_merkmal => 'Auffällig';

  @override
  String get els_merkmal_0 => 'Brille';

  @override
  String get els_merkmal_1 => 'roter Schal';

  @override
  String get els_merkmal_2 => 'gelber Schal';

  @override
  String get els_merkmal_3 => 'Pflaster auf der Wange';

  @override
  String get els_gepaeck => 'Gepäck';

  @override
  String get els_gepaeck_0 => 'Vogelkäfig';

  @override
  String get els_gepaeck_1 => 'Geigenkasten';

  @override
  String get els_gepaeck_2 => 'Hutschachtel';

  @override
  String get els_gepaeck_3 => 'Regenschirm';

  @override
  String get els_marotte => 'Marotte';

  @override
  String get els_marotte_0 => 'pfeift vor sich hin';

  @override
  String get els_marotte_1 => 'zählt Treppenstufen';

  @override
  String get els_marotte_2 => 'strickt';

  @override
  String get els_marotte_3 => 'redet mit Tauben';

  @override
  String get els_proviant => 'Proviant';

  @override
  String get els_proviant_0 => 'Lakritz';

  @override
  String get els_proviant_1 => 'Gewürzgurken';

  @override
  String get els_proviant_2 => 'Pfefferminz';

  @override
  String get els_proviant_3 => 'Käse';

  @override
  String get els_nord => 'Norden';

  @override
  String get els_nordost => 'Nordosten';

  @override
  String get els_ost => 'Osten';

  @override
  String get els_suedost => 'Südosten';

  @override
  String get els_sued => 'Süden';

  @override
  String get els_suedwest => 'Südwesten';

  @override
  String get els_west => 'Westen';

  @override
  String get els_nordwest => 'Nordwesten';

  @override
  String get els_gelogen => 'Das war geschwindelt.';

  @override
  String get els_taschen => 'Deine Manteltaschen';

  @override
  String get els_taschen_leer => 'Deine Manteltaschen sind leer.';

  @override
  String els_schild(String stadt) {
    return 'Am letzten Wagen hing ein Schild: $stadt.';
  }

  @override
  String els_frist(String tag, String zeit) {
    return 'Zeit bis $tag $zeit Uhr';
  }

  @override
  String get els_zum_gleis => 'Zum Zug';

  @override
  String get els_tafel => 'Abfahrten';

  @override
  String get els_karte => 'Karte von Europa';

  @override
  String get els_fuehrer => 'Reiseführer';

  @override
  String get els_steckbrief => 'Steckbrief';

  @override
  String get els_traeger => 'Gepäckträger';

  @override
  String get els_traeger_war => 'Hat dir alles gesagt, was er weiß.';

  @override
  String get els_traeger_text => 'Sieht jeden Zug und jede Richtung.';

  @override
  String get els_schlafen => 'Im Wartesaal schlafen';

  @override
  String els_schlafen_text(String zeit) {
    return 'Bis $zeit Uhr, dann öffnet die Stadt.';
  }

  @override
  String get els_telegramm => 'Telegramm an die Zentrale';

  @override
  String els_sterne_bis(String tag, String zeit) {
    return 'Drei Sterne gibt es bis $tag $zeit Uhr.';
  }

  @override
  String get els_ort_fertig => 'Hier ist alles gesagt.';

  @override
  String get els_ort_wieder => 'Hier kannst du noch etwas fragen.';

  @override
  String els_offen(int bis) {
    return 'Offen bis $bis Uhr';
  }

  @override
  String els_zu(int von, int bis) {
    return 'Zu, offen von $von bis $bis Uhr';
  }

  @override
  String els_warten(String zeit, String dauer) {
    return 'Bis $zeit Uhr warten ($dauer)';
  }

  @override
  String get els_kaffee => 'Mit einer Kanne Kaffee klopfen';

  @override
  String get els_frage_wohin => 'Wohin ging die Reise?';

  @override
  String get els_frage_wer => 'Wie sah sie aus?';

  @override
  String get els_brot => 'Käsebrot anbieten, das spart Zeit';

  @override
  String get els_in_die_stadt => 'Zurück in die Stadt';

  @override
  String get els_feder => 'Eine Feder am Kragen';

  @override
  String get els_fund => 'Hier liegt etwas';

  @override
  String get els_fund_fertig => 'Das Fundstück ist geklärt.';

  @override
  String get els_lupe => 'Mit der guten Lupe nachsehen';

  @override
  String els_danke(String wort) {
    return 'Danke heißt hier „$wort“.';
  }

  @override
  String get els_fuehrer_text =>
      'Welche Nachbarstadt passt zu dem, was du gehört hast?';

  @override
  String get els_doch => 'Doch möglich';

  @override
  String get els_streichen => 'Ausschließen';

  @override
  String get els_nichts_gehoert =>
      'Noch hat dir niemand etwas über das Ziel erzählt.';

  @override
  String els_richtung(String richtung) {
    return 'Liegt im $richtung';
  }

  @override
  String els_mit_schiff(String dauer) {
    return 'mit dem Schiff etwa $dauer';
  }

  @override
  String els_mit_zug(String dauer) {
    return 'mit dem Zug etwa $dauer';
  }

  @override
  String get els_karte_text =>
      'Tipp eine Stadt an. Dunkle Linien sind Strecken, hell gestrichelt fährt das Schiff.';

  @override
  String get els_von_hier => 'Von hier fahren Züge nach';

  @override
  String get els_tafel_text =>
      'Tipp einen Zug an, dann siehst du die Fahrkarte.';

  @override
  String els_an_bord(String stadt) {
    return 'An Bord nach $stadt';
  }

  @override
  String els_einsteigen(String stadt) {
    return 'Einsteigen nach $stadt';
  }

  @override
  String get els_spalte_ab => 'AB';

  @override
  String get els_spalte_ziel => 'NACH';

  @override
  String get els_spalte_gleis => 'GL.';

  @override
  String get els_nur_offene => 'Nur die möglichen Ziele zeigen';

  @override
  String els_auch_gestrichene(int n) {
    return 'Ausgeschlossene Ziele zeigen ($n)';
  }

  @override
  String els_ankunft(String tag, String zeit) {
    return 'an $tag $zeit';
  }

  @override
  String els_gleis(int n) {
    return 'Gleis $n';
  }

  @override
  String get els_morgen => 'morgen';

  @override
  String els_wartezeit(String dauer) {
    return 'Du wartest noch $dauer auf dem Bahnsteig.';
  }

  @override
  String get els_zu_spaet => 'Dieser Zug kommt erst nach deiner Frist an.';

  @override
  String get els_gueter => 'Sofort mit dem Güterzug';

  @override
  String get els_heizer => 'Mit dem Heizer reden, halbe Fahrzeit';

  @override
  String els_unterwegs(String von, String nach) {
    return '$von nach $nach';
  }

  @override
  String els_aussteigen(String stadt) {
    return 'Aussteigen in $stadt';
  }

  @override
  String get els_spaeter => 'Der Zug kommt später an.';

  @override
  String get els_frueher => 'Der Zug kommt früher an.';

  @override
  String get els_brief_text => 'Jeder Hinweis schließt jemanden aus.';

  @override
  String get els_brief_verkleidet =>
      'Eins stimmt im Zug nicht mehr: Hut, Schal oder Koffer kann man tauschen. Angewohnheiten nicht.';

  @override
  String get els_zurueck => 'Zurück';

  @override
  String get els_strittig => 'Die Zeugen sind sich nicht einig.';

  @override
  String els_passt(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Das passt auf $n Personen',
      one: 'Das passt nur auf eine Person',
      zero: 'Das passt auf niemanden',
    );
    return '$_temp0';
  }

  @override
  String get els_passt_niemand =>
      'Eine Angabe muss falsch sein. Sieh dir die Zeugen noch einmal genau an.';

  @override
  String get els_gesagt => 'Was du gehört hast';

  @override
  String els_aus(String stadt) {
    return 'Aus $stadt';
  }

  @override
  String els_abfahrt_um(String zeit) {
    return 'Abfahrt $zeit Uhr';
  }

  @override
  String els_noch(String dauer) {
    return 'noch $dauer';
  }

  @override
  String els_beschwerden(int n) {
    return '$n von 3 Beschwerden';
  }

  @override
  String get els_im_zug => 'Wer ist es?';

  @override
  String get els_im_zug_text =>
      'Der Zug steht bereit. Such das Abteil, in dem die Elster sitzt.';

  @override
  String els_im_zug_verkleidet(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Der Zug steht bereit. $n Dinge am Aussehen sind verkleidet.',
      one: 'Der Zug steht bereit. Eine Sache am Aussehen ist verkleidet.',
    );
    return '$_temp0';
  }

  @override
  String get els_pfeife => 'Trillerpfeife: Zug aufhalten';

  @override
  String get els_ohne_brief =>
      'Du hast noch gar keinen Hinweis, wie die Person aussieht.';

  @override
  String els_abteil(int n) {
    return 'Abteil $n';
  }

  @override
  String get els_greif_zu => 'Das ist die Elster';

  @override
  String get els_klopfen => 'Anklopfen';

  @override
  String get els_vierkant => 'Mit dem Vierkant hinein';

  @override
  String get els_naechstes => 'Nächstes Abteil';

  @override
  String get els_bahnsteig => 'Zurück auf den Bahnsteig';

  @override
  String get els_vergleich => 'Dein Steckbrief';

  @override
  String get els_stimmt => 'stimmt';

  @override
  String get els_stimmt_nicht => 'stimmt nicht';

  @override
  String get els_halt => 'Der Zug um 12:02 Uhr';

  @override
  String get els_halt_wartet =>
      'Der Bahnhof ist fertig. Auf dem Bahnsteig stehen dreiundzwanzig Leute und halten die Luft an. Nur das Signal steht noch auf Fahrt, wie jeden Tag. Den Hebel musst du ziehen.';

  @override
  String get els_halt_kommt => 'Da kommt er. Zieh den Hebel nach unten!';

  @override
  String get els_halt_vorbei =>
      'Vorbeigefahren, wie immer. „Morgen kommt er wieder“, sagt Henriette Elster. „Darauf ist Verlass.“';

  @override
  String get els_halt_bremst => 'Er bremst.';

  @override
  String get els_halt_steht =>
      'Zwölf Uhr zwei. Der Zug hält. Niemand sagt etwas, nur die Dampfwolke zischt. Dann geht eine Tür auf.';

  @override
  String get els_halt_bereit => 'Ich bin bereit';

  @override
  String get els_halt_morgen => 'Am nächsten Tag um 12:02';

  @override
  String get els_halt_hebel => 'Hebel ziehen';

  @override
  String get els_halt_tuer => 'Zur Tür gehen';

  @override
  String els_weiter(String stadt) {
    return 'Weiter in $stadt';
  }

  @override
  String get els_erster => 'Dienst antreten';

  @override
  String els_naechster(int k) {
    return 'Nächster Fall, Kapitel $k';
  }

  @override
  String get els_frei => 'Freie Jagd';

  @override
  String get els_brett_gefasst => 'GEFASST';

  @override
  String get els_brett_km => 'KILOMETER';

  @override
  String get els_gruss_neu =>
      '„Sie sind die neue Kraft? Mantel an lassen. Der Zug wartet auch auf niemanden.“';

  @override
  String get els_gruss_ende =>
      '„Es ist ruhig geworden. Ein wenig zu ruhig. Aber irgendwo liegt immer noch eine Feder.“';

  @override
  String els_gruss(String satz) {
    return '„$satz“';
  }

  @override
  String get els_gruss_0 =>
      'Heute Nacht sind elf Telegramme gekommen. Zwei davon ergeben Sinn.';

  @override
  String get els_gruss_1 =>
      'Nehmen Sie ein Brot mit. Im Speisewagen gibt es nur noch Meinungen.';

  @override
  String get els_gruss_2 =>
      'Ein Zug wartet nicht. Eine Elster auch nicht. Ich übrigens auch ungern.';

  @override
  String get els_gruss_3 =>
      'Falls jemand nett zu Ihnen ist, sehen Sie sich den Kragen an.';

  @override
  String get els_tagesjagd => 'Jagd des Tages';

  @override
  String get els_tagesjagd_text => 'Für alle dieselbe Elster, bis Mitternacht.';

  @override
  String get els_tagesjagd_fertig => 'Geschafft. Morgen gibt es eine neue.';

  @override
  String get els_akten => 'Die Fälle';

  @override
  String els_akten_stand(int n, int von) {
    return '$n von $von Kapiteln gelöst';
  }

  @override
  String get els_akten_text =>
      'Zehn Kapitel zu je drei Jagden. Zwei gefasste Elstern öffnen das nächste.';

  @override
  String els_kapitel_zu(int k) {
    return 'Kapitel $k, noch verschlossen';
  }

  @override
  String els_kapitel_fall(int k, int n) {
    return 'Kapitel $k, Fall $n';
  }

  @override
  String els_tatort(String stadt) {
    return 'Tatort $stadt';
  }

  @override
  String get els_offen_fall => 'Hier fehlt etwas.';

  @override
  String els_frei_text(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Stufen offen, jedes Mal eine andere Strecke',
      one: 'Eine Stufe offen, jedes Mal eine andere Strecke',
    );
    return '$_temp0';
  }

  @override
  String get els_frei_unter =>
      'Wer wohin flieht, wird jedes Mal neu ausgelost.';

  @override
  String get els_auslosen => 'Jagd auslosen';

  @override
  String els_stufe(int n) {
    return 'Stufe $n';
  }

  @override
  String els_stufe_weg(int n, int leute) {
    return 'Über $n Städte, $leute Leute im Zug.';
  }

  @override
  String els_stufe_verkleidet(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Die Elster verkleidet sich, $n Dinge stimmen nicht mehr.',
      one: 'Die Elster verkleidet sich, eine Sache stimmt nicht mehr.',
    );
    return '$_temp0';
  }

  @override
  String els_stufe_helfer(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Unterwegs schwindeln $n Leute. Achte auf Federn.',
      one: 'Unterwegs schwindelt jemand. Achte auf Federn.',
    );
    return '$_temp0';
  }

  @override
  String els_stufe_zu(int k) {
    return 'Fang erst zwei Elstern in Kapitel $k.';
  }

  @override
  String get els_regal => 'Fundbüro';

  @override
  String els_regal_stand(int n, int von) {
    return '$n von $von Stücken zurückgeholt';
  }

  @override
  String get els_regal_text => 'Was du zurückgeholt hast. Tipp ein Stück an.';

  @override
  String els_fehlt(String stadt) {
    return '$stadt: noch nichts gefunden';
  }

  @override
  String get els_kartei => 'Kartei';

  @override
  String els_kartei_stand(int n, int von) {
    return '$n von $von Elstern gefasst';
  }

  @override
  String get els_kartei_text =>
      'Alle, die zur Bande gehören. Gefasste erzählen dir, warum.';

  @override
  String els_gefasst_name(String name) {
    return '$name, gefasst';
  }

  @override
  String get els_gefasst_stempel => 'GEFASST';

  @override
  String els_staedte_stand(int n, int von) {
    return '$n von $von Städten besucht';
  }

  @override
  String get els_buch => 'Kursbuch';

  @override
  String get els_buch_text => 'Was zwischen den Fahrten geschah.';

  @override
  String els_blatt(int n, int von) {
    return 'Seite $n von $von';
  }

  @override
  String els_blatt_zu(int n) {
    return 'Seite $n';
  }

  @override
  String get els_blatt_zu_text => 'Kommt mit dem nächsten Kapitel.';

  @override
  String get els_zum_auftrag => 'Zum Auftrag';

  @override
  String get els_ins_dienstzimmer => 'Ins Dienstzimmer';

  @override
  String get els_regel_1 =>
      'Frag in der Stadt nach dem Ziel und nach dem Aussehen. Jede Frage kostet Zeit.';

  @override
  String get els_regel_2 =>
      'Such im Reiseführer die passende Stadt und fahr mit dem Zug hinterher.';

  @override
  String get els_regel_3 =>
      'Hast du die Elster eingeholt, erkenne sie in ihrem Abteil.';

  @override
  String get els_alte_endet => 'Damit endet die Jagd, die noch läuft.';

  @override
  String get els_hinfahren => 'Hinfahren';

  @override
  String get els_verpasst => 'Abgefahren';

  @override
  String get els_verpasst_text =>
      '„Der Zug ist weg. Aber am letzten Wagen hängt immer ein Schild. Hinterher!“';

  @override
  String get els_gefasst => 'Gefasst!';

  @override
  String els_gefasst_in(String stadt, String dauer, int km) {
    return 'In $stadt, nach $dauer und $km Kilometern.';
  }

  @override
  String els_tage_stunden(int t, int h) {
    String _temp0 = intl.Intl.pluralLogic(
      h,
      locale: localeName,
      other: '$h Stunden',
      one: 'einer Stunde',
    );
    String _temp1 = intl.Intl.pluralLogic(
      h,
      locale: localeName,
      other: '$h Stunden',
      one: 'einer Stunde',
    );
    String _temp2 = intl.Intl.pluralLogic(
      h,
      locale: localeName,
      other: '$h Stunden',
      one: 'einer Stunde',
    );
    String _temp3 = intl.Intl.pluralLogic(
      t,
      locale: localeName,
      other: '$t Tagen und $_temp0',
      one: 'einem Tag und $_temp1',
      zero: '$_temp2',
    );
    return '$_temp3';
  }

  @override
  String get els_beute_neu => 'Neu im Fundbüro';

  @override
  String get els_beute_zurueck => 'Wieder da';

  @override
  String els_neues_kapitel(int k) {
    return 'Weiter mit Kapitel $k';
  }

  @override
  String get els_noch_eine => 'Noch eine Jagd';

  @override
  String get els_verschicken => 'Weitergeben';

  @override
  String els_verschicken_text(
    String von,
    String nach,
    String dauer,
    String sterne,
  ) {
    return 'Die Elstern: Von $von bis $nach verfolgt, gefasst nach $dauer. $sterne Schaffst du das schneller?';
  }

  @override
  String get els_entwischt => 'Entwischt';

  @override
  String get els_nochmal => 'Noch einmal von vorn';

  @override
  String get els_so_war_es => 'So ist sie gefahren';

  @override
  String els_es_war(String name) {
    return 'Es war $name.';
  }

  @override
  String get els_zeile =>
      'Mit dem Nachtzug quer durch Europa, einer höflichen Diebesbande hinterher.';

  @override
  String get els_marke => 'Allein quer durch Europa';

  @override
  String get els_hinterher => 'Weiter verfolgen';

  @override
  String get els_antreten => 'Dienst antreten';

  @override
  String els_plakat_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Elstern gefasst',
      one: 'Eine Elster gefasst',
    );
    return '$_temp0';
  }

  @override
  String get els_klopf_an =>
      'Was du weißt, sieht man nicht. Klopf an und hör genau hin.';

  @override
  String get vog_titel => 'Vogelfrei';

  @override
  String get vog_w_klar => 'klar';

  @override
  String get vog_w_sturm => 'Sturm';

  @override
  String get vog_w_schnee => 'Schnee';

  @override
  String get vog_w_nebel => 'Nebel';

  @override
  String get vog_w_mond => 'Vollmond';

  @override
  String get vog_w_klar_text => 'Klare Nacht, alles fährt.';

  @override
  String get vog_w_sturm_text => 'Sturm auf See, kein Schiff fährt.';

  @override
  String get vog_w_schnee_text => 'Schnee, die weißen Strecken sind zu.';

  @override
  String get vog_w_nebel_text => 'Nebel, niemand sieht, womit sie fährt.';

  @override
  String get vog_w_mond_text =>
      'Vollmond, man sieht, in welche Richtung sie fährt.';

  @override
  String get vog_k_maske => 'Verkleidung';

  @override
  String get vog_k_tauch => 'Untertauchen';

  @override
  String get vog_k_taube => 'Taube';

  @override
  String get vog_k_feder => 'Falsche Feder';

  @override
  String get vog_k_karte => 'Falsche Fahrkarte';

  @override
  String get vog_k_zeitung => 'Zeitung aufgekauft';

  @override
  String get vog_k_maske_text =>
      'Wer morgen in deine Stadt kommt, erkennt dich nicht.';

  @override
  String get vog_k_tauch_text => 'Du bleibst diese Nacht, wo du bist.';

  @override
  String get vog_k_taube_text =>
      'Die Taube holt das Stück aus der Stadt nebenan. Alle glauben, du wärst dort gewesen.';

  @override
  String get vog_k_feder_text =>
      'In einer Stadt deiner Wahl heißt es, du wärst gestern dort gewesen.';

  @override
  String get vog_k_karte_text =>
      'Am Schalter heißt es Schiff statt Bahn und Bahn statt Schiff.';

  @override
  String get vog_k_zeitung_text =>
      'Der Diebstahl steht erst einen Tag später in der Zeitung.';

  @override
  String get vog_gestern => 'gestern Nacht';

  @override
  String vog_vor(int n) {
    return 'vor $n Nächten';
  }

  @override
  String get vog_s_nebel =>
      'Nebel am Bahnhof. Niemand hat gesehen, womit sie fuhr.';

  @override
  String get vog_s_bahn =>
      'Am Schalter: Sie hat die Bahn genommen, eine Strecke weit.';

  @override
  String get vog_s_schiff =>
      'Am Schalter: Sie hat das Schiff genommen, eine Strecke weit.';

  @override
  String get vog_s_nachtzug =>
      'Am Schalter: Sie saß im Nachtzug, zwei Strecken weit.';

  @override
  String get vog_s_nirgends =>
      'Keine Fahrkarte verkauft. Sie ist geblieben, wo sie war.';

  @override
  String get vog_s_sprung =>
      'Niemand weiß, wo sie jetzt ist. Bis zu drei Strecken kann sie geschafft haben.';

  @override
  String vog_s_richtung(String richtung) {
    return 'Im Mondlicht sah man sie nach $richtung fahren.';
  }

  @override
  String vog_vorhersage(String was) {
    return 'Nächste Nacht: $was';
  }

  @override
  String vog_nacht_von(int n, int alle) {
    return 'Nacht $n von $alle';
  }

  @override
  String vog_beute_von(int n, int alle) {
    return '$n von $alle Stücken gestohlen';
  }

  @override
  String vog_entwischt_noch(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n-mal kann sie noch entwischen',
      one: 'Einmal kann sie noch entwischen',
    );
    return '$_temp0';
  }

  @override
  String get vog_blatt => 'Die Frühpost';

  @override
  String vog_nach_nacht(int n) {
    return 'nach Nacht $n';
  }

  @override
  String vog_fehlt(String stadt, String was) {
    return 'In $stadt fehlt $was.';
  }

  @override
  String get vog_ans_brett => 'Ans Brett';

  @override
  String get vog_sucht_linie => 'Welche Strecke soll zu sein?';

  @override
  String get vog_sucht_stadt => 'Welche Stadt soll nachsehen?';

  @override
  String vog_steht(String wer, String stadt) {
    return '$wer steht in $stadt. Wohin?';
  }

  @override
  String vog_ist_da(String wer, String stadt) {
    return '$wer ist in $stadt.';
  }

  @override
  String get vog_alle_da => 'Alle sind angekommen.';

  @override
  String get vog_doch_nicht => 'Doch nicht';

  @override
  String get vog_schranke_zu => 'Schranke zu';

  @override
  String get vog_telegramm => 'Telegramm';

  @override
  String vog_telegramm_nach(String stadt) {
    return 'Telegramm nach $stadt';
  }

  @override
  String vog_nach(String stadt) {
    return 'Nach $stadt';
  }

  @override
  String vog_nach_greif(String stadt) {
    return 'Nach $stadt und zugreifen';
  }

  @override
  String vog_sonderzug(String stadt) {
    return 'Sonderzug nach $stadt';
  }

  @override
  String vog_nachtzug(String stadt) {
    return 'Nachtzug nach $stadt';
  }

  @override
  String get vog_bleiben => 'Hier warten';

  @override
  String get vog_nacht_werden => 'Es wird Nacht';

  @override
  String get vog_notizbuch => 'Notizbuch: Wo kann sie sein?';

  @override
  String get vog_sucht_feder => 'Wo soll die Feder liegen?';

  @override
  String get vog_spring => 'Um ein Haar! Wohin über die Dächer?';

  @override
  String get vog_spring_text =>
      'Dein letztes Stück ist weg. Bis zu drei Strecken kommst du jetzt ungesehen.';

  @override
  String vog_spring_los(String stadt) {
    return 'Über die Dächer nach $stadt';
  }

  @override
  String get vog_erster => 'Wo schlägst du zuerst zu?';

  @override
  String vog_erster_los(String stadt) {
    return 'Zuerst nach $stadt';
  }

  @override
  String vog_wohin(String stadt) {
    return 'Du bist in $stadt. Wohin heute Nacht?';
  }

  @override
  String vog_gefahr(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Figuren können morgen hier sein.',
      one: 'Eine Figur kann morgen hier sein.',
    );
    return '$_temp0';
  }

  @override
  String vog_zugreifen(String was) {
    return 'Zugreifen: $was';
  }

  @override
  String get vog_aermel => 'Im Ärmel, jedes einmal';

  @override
  String vog_karten(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Noch $n Nachtzugkarten: zwei Strecken auf einmal',
      one: 'Noch eine Nachtzugkarte: zwei Strecken auf einmal',
      zero: 'Keine Nachtzugkarte mehr',
    );
    return '$_temp0';
  }

  @override
  String get vog_feder_wo => 'Stadt antippen';

  @override
  String vog_feder_nach(String stadt) {
    return 'Feder nach $stadt';
  }

  @override
  String get vog_waehle => 'Stadt antippen';

  @override
  String get vog_unter =>
      'Eine Elster, ganz Europa und die Bahnpolizei hinterher.';

  @override
  String get vog_1 =>
      'Eine Person ist die Elster. Sie zieht jede Nacht heimlich weiter und holt sich, was glänzt.';

  @override
  String get vog_2 =>
      'Die Bahnpolizei zieht am Tag und hört sich um: Wann war sie hier? Womit ist sie gefahren?';

  @override
  String get vog_3 =>
      'Wer in dieselbe Stadt kommt, hat sie. Hat sie alle Stücke, hat sie gewonnen.';

  @override
  String get vog_hin => 'Karte ausbreiten';

  @override
  String get vog_weiter => 'Weiterspielen';

  @override
  String get vog_erster_abend => 'Der erste Winterabend';

  @override
  String get vog_naechster_abend => 'Der nächste Winterabend';

  @override
  String get vog_abende => 'Zwölf Winterabende';

  @override
  String vog_abende_text(int n, int alle) {
    return 'Eingeschneit im Wartesaal, $n von $alle Abenden gespielt';
  }

  @override
  String get vog_abende_unter =>
      'Der Zug steckt im Schnee fest, und im Fundbüro lag ein altes Brettspiel.';

  @override
  String vog_abend_nr(int n) {
    return '$n. Abend';
  }

  @override
  String get vog_abend_zu => 'Kommt nach dem Abend davor.';

  @override
  String vog_du_elster(String wer) {
    return 'Du bist die Elster, gegen $wer';
  }

  @override
  String vog_du_polizei(String wer) {
    return 'Du führst die Bahnpolizei, gegen $wer';
  }

  @override
  String get vog_nachlesen => 'Noch einmal nachlesen';

  @override
  String vog_seite_elster(int beute, int naechte) {
    return 'sitzt dir gegenüber. Du bist die Elster und brauchst $beute Stücke in $naechte Nächten.';
  }

  @override
  String vog_seite_polizei(int n, int beute) {
    return 'spielt die Elster und will $beute Stücke. Du führst $n Leute von der Bahnpolizei.';
  }

  @override
  String get vog_tag => 'Brett des Tages';

  @override
  String get vog_tag_elster => 'Heute für alle dasselbe. Du bist die Elster.';

  @override
  String get vog_tag_polizei =>
      'Heute für alle dasselbe. Du führst die Polizei.';

  @override
  String get vog_tag_fertig => 'Für heute gespielt. Noch einmal geht immer.';

  @override
  String get vog_frei => 'Freies Brett';

  @override
  String get vog_frei_text =>
      'Jedes Mal neu ausgelost, auf der Seite, die du magst.';

  @override
  String get vog_gruppe => 'Zusammen spielen';

  @override
  String get vog_gruppe_text =>
      'Zwei bis sechs Leute, an einem Gerät oder jeder am eigenen';

  @override
  String get vog_gruppe_unter =>
      'Eine Person flieht, alle anderen beraten sich laut.';

  @override
  String get vog_ein_text =>
      'Das Gerät liegt in der Mitte. Nur nachts bekommt es die Elster, und alle anderen schauen weg.';

  @override
  String get vog_deine_seite => 'Deine Seite';

  @override
  String get vog_polizei => 'Bahnpolizei';

  @override
  String get vog_elster => 'Elster';

  @override
  String get vog_wie_viele => 'Figuren der Polizei';

  @override
  String get vog_wie_schlau => 'Wie gut spielt die andere Seite?';

  @override
  String get vog_schlau_0 => 'verträumt';

  @override
  String get vog_schlau_1 => 'wach';

  @override
  String get vog_schlau_2 => 'gerissen';

  @override
  String get vog_schlau_3 => 'mit allen Wassern gewaschen';

  @override
  String get vog_wer_elster => 'Wer ist die Elster?';

  @override
  String get vog_das_los => 'Das Los entscheidet';

  @override
  String get vog_leichter => 'Wer soll es leichter haben?';

  @override
  String get vog_leicht_elster => 'die Elster';

  @override
  String get vog_leicht_niemand => 'niemand';

  @override
  String get vog_leicht_polizei => 'die Polizei';

  @override
  String get vog_mit_notizbuch => 'Notizbuch erlaubt: zeigt, wo sie sein kann';

  @override
  String vog_ist_elster(String wer) {
    return '$wer ist die Elster';
  }

  @override
  String get vog_ruht_text =>
      'Ohne Elster oder ohne Polizei geht es nicht weiter. Kommt jemand zurück, spielt ihr weiter.';

  @override
  String get vog_polizei_zieht => 'Die Bahnpolizei ist unterwegs';

  @override
  String vog_elster_zieht(String wer) {
    return '$wer zieht durch die Nacht';
  }

  @override
  String vog_wartet_auf(String wer) {
    return 'Noch unterwegs: $wer';
  }

  @override
  String get vog_nochmal => 'Noch einmal';

  @override
  String get vog_neues_brett => 'Neues Brett';

  @override
  String get vog_verschicken => 'Verschicken';

  @override
  String vog_teilen(String tag, String seite, String sterne, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Nächte',
      one: 'eine Nacht',
    );
    return 'Vogelfrei, Brett vom $tag: $seite $sterne, $_temp0. Und du?';
  }

  @override
  String get vog_gewonnen => 'Gewonnen!';

  @override
  String get vog_verloren => 'Diesmal nicht';

  @override
  String get vog_a_gefasst => 'Gefasst!';

  @override
  String get vog_a_umstellt => 'Umstellt!';

  @override
  String get vog_a_entkommen => 'Davongeflogen!';

  @override
  String get vog_a_verstrichen => 'Der Winter ist um';

  @override
  String vog_a_gefasst_text(String stadt, int n) {
    return 'In $stadt war Schluss, in Nacht $n.';
  }

  @override
  String vog_a_umstellt_text(String stadt) {
    return 'Aus $stadt führte kein Weg mehr hinaus.';
  }

  @override
  String vog_a_entkommen_text(int n) {
    return 'Alle Stücke beisammen, in Nacht $n.';
  }

  @override
  String vog_a_verstrichen_text(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Der Elster fehlten noch $n Stücke.',
      one: 'Der Elster fehlte noch ein Stück.',
    );
    return '$_temp0';
  }

  @override
  String vog_f_anfang(String stadt) {
    return 'Es beginnt in $stadt.';
  }

  @override
  String vog_f_bleibt(String stadt) {
    return 'Sie taucht in $stadt unter.';
  }

  @override
  String vog_f_nachtzug(String ueber, String stadt) {
    return 'Mit dem Nachtzug über $ueber nach $stadt.';
  }

  @override
  String vog_f_sprung(String stadt) {
    return 'Über die Dächer nach $stadt.';
  }

  @override
  String vog_f_schiff(String stadt) {
    return 'Mit dem Schiff nach $stadt.';
  }

  @override
  String vog_f_bahn(String stadt) {
    return 'Mit der Bahn nach $stadt.';
  }

  @override
  String vog_f_nimmt(String was) {
    return 'Weg ist: $was.';
  }

  @override
  String vog_f_kniff(String was) {
    return 'Aus dem Ärmel: $was.';
  }

  @override
  String get vog_f_fast => 'Und um ein Haar gefasst!';

  @override
  String get vog_f_zurueck => 'Eine Nacht zurück';

  @override
  String get vog_f_vor => 'Eine Nacht weiter';

  @override
  String get vog_f_halt => 'Anhalten';

  @override
  String get vog_f_spiel => 'Abspielen';

  @override
  String vog_z_km(int km) {
    return '$km Kilometer quer durch Europa';
  }

  @override
  String vog_z_knapp(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'In $n Nächten schlief jemand von der Polizei gleich nebenan.',
      one: 'In einer Nacht schlief jemand von der Polizei gleich nebenan.',
    );
    return '$_temp0';
  }

  @override
  String vog_z_feder(String wer) {
    return '$wer ist auf die falsche Feder hereingefallen.';
  }

  @override
  String get vog_rat_p1 =>
      'Tipp auf eine helle Stadt, dann auf den Knopf. Rückt dorthin, wo sie zuletzt war.';

  @override
  String get vog_rat_p2 =>
      'Die Fähnchen zeigen, in welcher Nacht sie dort war. Wo jemand ankommt, wird nachgefragt.';

  @override
  String get vog_rat_p3 =>
      'Jede Figur kann etwas, und das zweimal. Das Notizbuch zeigt, wo sie sein könnte.';

  @override
  String get vog_rat_p4 =>
      'Verteilt euch: Eine Figur neben jeder Stadt, in die sie fliehen könnte.';

  @override
  String get vog_rat_e1 =>
      'Fang dort an, wo niemand in der Nähe ist. Der erste Diebstahl steht morgen in der Zeitung.';

  @override
  String get vog_rat_e2 =>
      'Jetzt wissen alle, wo du warst. Schnell weg, am besten mit dem Nachtzug.';

  @override
  String get vog_rat_e3 =>
      'Wo ein Warnzeichen steht, kann morgen jemand ankommen. Geh lieber einen Umweg.';

  @override
  String get vog_rat_e4 =>
      'Nicht überall gleich zugreifen: Ohne Diebstahl weiß niemand, wo du bist.';

  @override
  String get vog_ruf_hierher => 'Alle zu mir!';

  @override
  String get vog_ruf_norden => 'Ich glaube, Norden';

  @override
  String get vog_ruf_sueden => 'Ich glaube, Süden';

  @override
  String get vog_ruf_spur => 'Die Spur ist heiß';

  @override
  String get vog_ruf_feder => 'Falsche Feder!';

  @override
  String get altstadt_buch_leute =>
      'Such dir links jemanden aus. Hier steht dann, was du schon weißt.';

  @override
  String get altstadt_buch_fotos =>
      'Hier klebt bald dein erstes Bild. Nimm die Kamera mit nach draußen.';

  @override
  String get altstadt_buch_noch_nichts =>
      'Noch keine Geschichte. Redet miteinander, dann steht hier, was du gehört hast.';

  @override
  String get altstadt_buch_nichts_erledigt =>
      'Hier trägst du ein, was geschafft ist.';

  @override
  String get altstadt_hingehen => 'Hingehen';

  @override
  String altstadt_besuch(String wer) {
    return 'Du willst zu $wer.';
  }

  @override
  String get altstadt_buch_gehoert => 'Was du gehört hast';

  @override
  String get abzeichen_nachtwache => 'Zehn Nächte unsichtbar';

  @override
  String get abzeichen_nachtwache_text => 'Bring zehn Nachteinsätze zu Ende.';

  @override
  String get abzeichen_meisterdieb => 'Dieb mit Dienstausweis';

  @override
  String get abzeichen_meisterdieb_text =>
      'Hol in zwölf Nachteinsätzen alle drei Sterne.';

  @override
  String get abzeichen_schatten => 'Drei Schritte dahinter';

  @override
  String get abzeichen_schatten_text => 'Erledige alle zehn Beschattungen.';

  @override
  String get abzeichen_gefallen => 'Eine Hand wäscht die andere';

  @override
  String get abzeichen_gefallen_text =>
      'Tu den Leuten in der Altstadt zwanzig Gefallen.';

  @override
  String get abzeichen_album => 'Bitte lächeln';

  @override
  String get abzeichen_album_text => 'Kleb vierzig Bilder in dein Stadtalbum.';

  @override
  String get abzeichen_magnet => 'Der Sache auf den Grund';

  @override
  String get abzeichen_magnet_text =>
      'Zieh fünfundzwanzig verschiedene Fundstücke aus dem Kanal.';

  @override
  String get abzeichen_matt => 'Schachmatt';

  @override
  String get abzeichen_matt_text =>
      'Gewinn in der Altstadt eine Partie Schach.';

  @override
  String get abzeichen_tagesfall => 'Jeden Tag ein Fall';

  @override
  String get abzeichen_tagesfall_text => 'Löse fünfzehn Fälle des Tages.';

  @override
  String get abzeichen_portier => 'Ja oder nein?';

  @override
  String get abzeichen_portier_text =>
      'Löse zwölf Geschichten im Hotel Sonderbar.';

  @override
  String get abzeichen_schluessel => 'Alle Schlüssel am Brett';

  @override
  String get abzeichen_schluessel_text =>
      'Löse alle achtundvierzig Geschichten im Hotel Sonderbar.';

  @override
  String get abzeichen_ankunft => 'Land in Sicht';

  @override
  String get abzeichen_ankunft_text =>
      'Bring die Kormoran einmal heil in den Hafen.';

  @override
  String get abzeichen_kartei => 'Ohne Fahrkarte';

  @override
  String get abzeichen_kartei_text =>
      'Erwisch fünfundzwanzig verschiedene blinde Passagiere.';

  @override
  String get abzeichen_orkan => 'Windstärke zwölf';

  @override
  String get abzeichen_orkan_text => 'Komm bei Windstärke zwölf ans Ziel.';

  @override
  String get abzeichen_gelogen => 'Glatt gelogen';

  @override
  String get abzeichen_gelogen_text =>
      'Spiel fünfmal „Das falsche Alibi“ bis zum Schluss.';

  @override
  String get abzeichen_zug => 'Dich kenn ich doch';

  @override
  String get abzeichen_zug_text =>
      'Beschreib an sieben Tagen das Gesicht aus dem Zug des Tages.';

  @override
  String get abzeichen_vorhang => 'Vorhang auf';

  @override
  String get abzeichen_vorhang_text =>
      'Bring fünf bunte Abende bis zum Schlussapplaus.';

  @override
  String get abzeichen_schlagzeile => 'Schlagzeile';

  @override
  String get abzeichen_schlagzeile_text =>
      'Bring fünf Gerüchte auf die Titelseite.';

  @override
  String get abzeichen_stirn => 'Zettel an der Stirn';

  @override
  String get abzeichen_stirn_text =>
      'Spiel zehnmal „Gesucht!“ bis zum Schluss.';

  @override
  String get abzeichen_grubenlicht => 'Das Licht bleibt an';

  @override
  String get abzeichen_grubenlicht_text =>
      'Rette in „Maulwurf im Haus“ drei Nächte.';

  @override
  String get abzeichen_hausfriede => 'Ruhe im Haus';

  @override
  String get abzeichen_hausfriede_text =>
      'Öffne alle vierundzwanzig Schränke im Haus Unruh.';

  @override
  String get abzeichen_briefpaar => 'Zwei Hälften, ein Brief';

  @override
  String get abzeichen_briefpaar_text =>
      'Lies im Haus Unruh von allen Briefen beide Hälften.';

  @override
  String get abzeichen_regal => 'Einmal quer durchs Regal';

  @override
  String get abzeichen_regal_text =>
      'Spiel acht verschiedene Spiele für den Tisch.';

  @override
  String get abzeichen_stammplatz => 'Stammplatz';

  @override
  String get abzeichen_stammplatz_text =>
      'Trag zehn Spiele ins Buch der Stammrunde ein.';

  @override
  String get abzeichen_hinterzimmer => 'Das Hinterzimmer ist voll';

  @override
  String get abzeichen_hinterzimmer_text =>
      'Schaff mit der Stammrunde alle vierundzwanzig Vorhaben.';

  @override
  String get abzeichen_anfang => 'Für den Anfang';

  @override
  String get abzeichen_nah => 'Fast geschafft';

  @override
  String get abzeichen_gruppe_geschichte => 'Die lange Geschichte';

  @override
  String get abzeichen_gruppe_stadt => 'Büro, Nacht und Altstadt';

  @override
  String get abzeichen_gruppe_knobeln => 'Zum Knobeln';

  @override
  String get abzeichen_gruppe_ton => 'Ton und Film';

  @override
  String get abzeichen_gruppe_tisch => 'Am Spieltisch';

  @override
  String stamm_weitere(int n) {
    return '$n weitere';
  }

  @override
  String get kal_titel => 'Der Abreißkalender';

  @override
  String get kal_wand => 'Fundbüro Altstadt';

  @override
  String get kal_wand_unter => 'Was weg ist, ist meistens hier.';

  @override
  String get kal_morgen => 'Das ist erst morgen dran.';

  @override
  String get kal_tag_nr => 'Tag';

  @override
  String get kal_auftrag =>
      'Drei Zettel für heute, jeder aus einer anderen Ecke der Stadt. Einer genügt, dann darf das Blatt ab.';

  @override
  String get kal_reif =>
      'Das Blatt ist reif. Zieh es nach unten, auf der Rückseite wartet etwas.';

  @override
  String get kal_noch_nicht =>
      'Noch hält es. Erledige erst einen der drei Zettel.';

  @override
  String get kal_ab_mehr =>
      'Das Blatt ist ab. Die anderen Zettel hängen noch bis Mitternacht.';

  @override
  String get kal_feierabend =>
      'Alles erledigt. Der Kalender hängt heute an einem goldenen Nagel.';

  @override
  String get kal_abreissen => 'Abreißen';

  @override
  String get kal_schon_ab => 'Für heute abgerissen';

  @override
  String get kal_rueckseite => 'Rückseite ansehen';

  @override
  String get kal_rueck_titel => 'Auf der Rückseite';

  @override
  String get kal_aufgaben => 'Zu den Zetteln';

  @override
  String get kal_mehr => 'Mehr im Laternenboten';

  @override
  String get kal_erledigt => 'Erledigt';

  @override
  String get kal_buch => 'Das Fundbuch';

  @override
  String get kal_kolb => 'Bruno Kolb, Fundbüro';

  @override
  String get kal_wem => 'Wem gehört es?';

  @override
  String get kal_richtig => 'Zurück bei der richtigen Person!';

  @override
  String get kal_falsch => 'Knapp daneben. Kolb hat es noch gemerkt.';

  @override
  String get kal_abgeholt => 'Abgeholt';

  @override
  String get kal_nicht_meins => 'Nicht meins';

  @override
  String get kal_wartet => 'Wartet noch auf jemanden';

  @override
  String get kal_wort => 'Das Kreuzworträtsel';

  @override
  String get kal_wort_text =>
      'Ein Gitter, ein Bleistift und ein Lösungswort im Laternenboten von heute.';

  @override
  String get kal_mond_neu => 'Neu-\nmond';

  @override
  String get kal_mond_voll => 'Voll-\nmond';

  @override
  String get kal_mond_zu => 'zu-\nnehmend';

  @override
  String get kal_mond_ab => 'ab-\nnehmend';

  @override
  String get kal_wt_1 => 'Montag';

  @override
  String get kal_wt_2 => 'Dienstag';

  @override
  String get kal_wt_3 => 'Mittwoch';

  @override
  String get kal_wt_4 => 'Donnerstag';

  @override
  String get kal_wt_5 => 'Freitag';

  @override
  String get kal_wt_6 => 'Samstag';

  @override
  String get kal_wt_7 => 'Sonntag';

  @override
  String get kal_mon_1 => 'Januar';

  @override
  String get kal_mon_2 => 'Februar';

  @override
  String get kal_mon_3 => 'März';

  @override
  String get kal_mon_4 => 'April';

  @override
  String get kal_mon_5 => 'Mai';

  @override
  String get kal_mon_6 => 'Juni';

  @override
  String get kal_mon_7 => 'Juli';

  @override
  String get kal_mon_8 => 'August';

  @override
  String get kal_mon_9 => 'September';

  @override
  String get kal_mon_10 => 'Oktober';

  @override
  String get kal_mon_11 => 'November';

  @override
  String get kal_mon_12 => 'Dezember';

  @override
  String kal_tag_noch(int tage) {
    return 'noch $tage';
  }

  @override
  String kal_minuten(int minuten) {
    return 'Etwa $minuten Minuten';
  }

  @override
  String kal_buch_knopf(int zahl) {
    return 'Fundbuch ($zahl)';
  }

  @override
  String kal_fund_nr(int nr) {
    return 'Fundstück Nr. $nr';
  }

  @override
  String kal_buch_text(int da, int alle, int richtig) {
    return '$da von $alle Fundstücken sind eingetragen, $richtig davon hast du auf Anhieb zurückgegeben. Mit jedem Kalenderblatt kommt eines dazu.';
  }

  @override
  String kal_sagt(String text) {
    return '„$text“';
  }

  @override
  String get abzeichen_kalenderblatt => 'Eine Woche dünner';

  @override
  String get abzeichen_kalenderblatt_text =>
      'Reiß sieben Blätter vom Abreißkalender.';

  @override
  String get abzeichen_finderlohn => 'Finderlohn';

  @override
  String get abzeichen_finderlohn_text =>
      'Gib vierundzwanzig Fundstücke gleich beim ersten Versuch richtig zurück.';

  @override
  String get kal_kurz => 'Kalenderblatt';

  @override
  String get kal_kurz_dazu => 'Drei kleine Aufgaben für heute';

  @override
  String get auftakt_losgehen => 'Losgehen';

  @override
  String get auftakt_hinweis_taste =>
      'Halte D oder → gedrückt, oder klick auf die Straße.';

  @override
  String get auftakt_hinweis_finger =>
      'Halte den Finger auf die Straße, um zu gehen.';

  @override
  String get auftakt_brief_auf => 'Den Brief öffnen';

  @override
  String get auftakt_brief_weg => 'Einstecken';

  @override
  String get auftakt_laeuten => 'Läuten';

  @override
  String get auftakt_nochmal => 'Noch einmal läuten';

  @override
  String get auftakt_eintreten => 'Eintreten';

  @override
  String get auftakt_ueberspringen => 'Überspringen';

  @override
  String get ankunft_weiter => 'Weiter';

  @override
  String get ankunft_halten_taste =>
      'Halte D oder → gedrückt, oder halte die Maustaste.';

  @override
  String get ankunft_halten_finger => 'Halte den Finger auf das Bild.';

  @override
  String get ankunft_wischen_maus =>
      'Zieh mit gedrückter Maustaste über das Bild.';

  @override
  String get ankunft_wischen_finger => 'Wisch mit dem Finger über das Bild.';

  @override
  String get ankunft_rm_bitten => 'Höflich bitten';

  @override
  String get ankunft_rm_bitte =>
      'Bitte.|Bitte recht freundlich.|Liebes Moor, bitte!';

  @override
  String get ankunft_rm_umdrehen => 'Karte umdrehen';

  @override
  String get ankunft_rm_scheibe => 'Scheibe freiwischen';

  @override
  String get ankunft_ne_warten => 'Warten';

  @override
  String get ankunft_ne_niesen => 'Niesen';

  @override
  String get ankunft_sg_prospekt => 'Prospekt aufschlagen';

  @override
  String get ankunft_sg_sieben => 'Sand sieben';

  @override
  String get ankunft_sg_wegsehen => 'Wegsehen';

  @override
  String get ankunft_bp_koffer => 'Koffer öffnen';

  @override
  String get ankunft_bp_klopfen => 'Gegen das Schild klopfen';

  @override
  String get ankunft_gw_hinauf => 'Hinaufsteigen';

  @override
  String get ankunft_gw_winken => 'Zurückwinken';

  @override
  String get ankunft_gw_lupe => 'Unter die Lupe nehmen';

  @override
  String get ankunft_gw_glueckauf => '„Glück auf“ sagen';

  @override
  String get ankunft_sk_umschlag => 'Umschlag öffnen';

  @override
  String get ankunft_sk_hut => 'Hut abbürsten';

  @override
  String get ankunft_sk_teller => 'Noch ein Teller';

  @override
  String get ankunft_sk_fragen => 'Endlich fragen';

  @override
  String get ankunft_sk_frage => 'Sagen Sie, warum bin ich eigentlich …';

  @override
  String get ankunft_ss_einsteigen => 'Einsteigen';

  @override
  String get ankunft_ss_hinauf => 'Hinauffahren';

  @override
  String get ankunft_ss_raten => 'Einen Rat geben';

  @override
  String get ankunft_ss_stuhl => 'Klappstuhl aufstellen';

  @override
  String get ankunft_ss_rat1 => 'Den Hörer nur mit Handschuhen anfassen.';

  @override
  String get ankunft_ss_rat2 => 'Am Tatort wird nicht gegessen.';

  @override
  String get ankunft_ss_rat3 => 'Und die Fußspuren bleiben liegen.';

  @override
  String get ankunft_ss_dunkel => 'Haben Sie Angst im Dunkeln?';

  @override
  String get ankunft_af_mappe => 'Mappe aufschlagen';

  @override
  String get ankunft_af_preis => 'Preisschild abmachen';

  @override
  String get ankunft_af_still => 'Stillhalten';

  @override
  String get ankunft_af_schild => 'Abendfrieden';

  @override
  String get ankunft_af_betrag => '9,90';

  @override
  String get vog_tag_text =>
      'Eine Flucht quer durch Europa. Heute hat ihr alle dasselbe Brett.';

  @override
  String get but_titel => 'Der Butler war’s!';

  @override
  String get but_unter =>
      'Es klingelt, das ganze Haus wartet, und du hast fünf Sekunden.';

  @override
  String get but_1 =>
      'Eine Glocke klingelt, ein Wort erscheint, und du tust es sofort.';

  @override
  String get but_2 =>
      'Du hast vier weiße Handschuhe. Geht etwas daneben, bekommt einer einen Fleck.';

  @override
  String get but_3 => 'Es wird immer schneller. Am Ende wartet der Hauptgang.';

  @override
  String get but_abende => 'Zwölf Abende';

  @override
  String but_abende_text(int n, int von) {
    return '$n von $von Abenden gedient';
  }

  @override
  String get but_abende_unter =>
      'In jedem Haus verschwindet etwas. Und es war natürlich der Butler.';

  @override
  String get but_erster => 'Zum Probedienst';

  @override
  String get but_naechster => 'Zum nächsten Abend';

  @override
  String but_abend_nr(int n) {
    return 'Abend $n';
  }

  @override
  String get but_abend_zu => 'Dieses Haus hat noch nicht geklingelt.';

  @override
  String get but_tag => 'Dienst des Tages';

  @override
  String get but_tag_text => 'Heute klingelt es überall gleich.';

  @override
  String get but_tag_fertig => 'Für heute hast du gedient.';

  @override
  String get but_ohneende => 'Überstunden';

  @override
  String get but_ohneende_text =>
      'Ohne Ende, bis alle Handschuhe voller Flecken sind.';

  @override
  String but_ohneende_rekord(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Klingeln',
      one: 'eine Klingel',
    );
    return 'Dein Rekord: $_temp0';
  }

  @override
  String get but_uebung => 'Übungsraum';

  @override
  String but_uebung_text(int n, int von) {
    return '$n von $von Aufgaben gekonnt';
  }

  @override
  String get but_uebung_unter =>
      'Eine Aufgabe, immer wieder. Drei Fehler sind erlaubt.';

  @override
  String but_reihe(int n) {
    return 'Beste Reihe: $n';
  }

  @override
  String get but_nie => 'Noch nicht gekonnt';

  @override
  String get but_unbekannt => 'Hat noch nicht geklingelt';

  @override
  String get but_reihum => 'Reihum';

  @override
  String get but_reihum_text =>
      'Zwei bis acht Leute, ein Gerät, und es klingelt immer schneller.';

  @override
  String get but_reihum_unter =>
      'Wer dran ist, hat ein paar Sekunden. Dann schnell weitergeben. Wer drei Flecken hat, scheidet aus.';

  @override
  String get but_duell => 'Duell';

  @override
  String get but_duell_text =>
      'Zwei Leute, ein Gerät, zur selben Zeit dieselbe Aufgabe.';

  @override
  String get but_duell_unter =>
      'Geschafft gibt einen Punkt, schneller geschafft gibt zwei. Wer zuerst zehn hat, gewinnt.';

  @override
  String get but_duell_tisch =>
      'Legt das Gerät zwischen euch. Die Person gegenüber spielt auf der oberen Hälfte.';

  @override
  String get but_duell_tasten =>
      'Links: W, A, S, D und Leertaste. Rechts: Pfeile und Eingabe.';

  @override
  String get but_gemaechlich => 'Gemächlicher Dienst';

  @override
  String get but_gemaechlich_text =>
      'Alles läuft langsamer. Sterne gibt es trotzdem.';

  @override
  String get but_pause => 'Kurze Pause';

  @override
  String get but_pause_text => 'Die Glocken halten still.';

  @override
  String get but_weiter => 'Weiter';

  @override
  String get but_feierabend => 'Feierabend machen';

  @override
  String but_zahl(int n, int von) {
    return 'Klingel $n von $von';
  }

  @override
  String but_klingel(int n) {
    return 'Klingel $n';
  }

  @override
  String get but_schneller => 'Schneller!';

  @override
  String get but_an_die_glocken => 'An die Glocken';

  @override
  String but_vermisst(String ding) {
    return 'Vermisst wird: $ding';
  }

  @override
  String get but_nochmal => 'Noch einmal';

  @override
  String get but_hilfe => 'Jemand räumt heimlich auf';

  @override
  String get but_hilfe_text =>
      'Die Geschichte geht weiter, Sterne gibt es dafür keine.';

  @override
  String get but_rekord_neu => 'Neuer Rekord!';

  @override
  String but_geschafft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Klingeln geschafft',
      one: 'Eine Klingel geschafft',
      zero: 'Keine Klingel geschafft',
    );
    return '$_temp0';
  }

  @override
  String but_flecken(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Flecken',
      one: 'Ein Fleck',
      zero: 'Kein einziger Fleck',
    );
    return '$_temp0';
  }

  @override
  String get but_zeugnis => 'Arbeitszeugnis';

  @override
  String but_zeugnis_agentur(String name) {
    return 'Agentur $name';
  }

  @override
  String get but_zeugnis_motto => 'Haltung, auch wenn das Dach brennt';

  @override
  String but_zeugnis_kopf(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Hat bei uns an $n Klingeln gedient.',
      one: 'Hat bei uns an einer Klingel gedient.',
    );
    return '$_temp0';
  }

  @override
  String get but_klartext => 'Im Klartext:';

  @override
  String get but_teilen => 'Zeugnis verschicken';

  @override
  String get but_teilen_text =>
      'Mein Arbeitszeugnis als Butler. Und wie ist deins?';

  @override
  String but_teilen_tag(String tag, String sterne) {
    return 'Dienst des Tages, $tag: $sterne Und du?';
  }

  @override
  String but_dran(String name) {
    return '$name, es klingelt!';
  }

  @override
  String get but_nehmen => 'Tippen, sobald du das Gerät hast';

  @override
  String but_raus(String name) {
    return '$name hat keine Handschuhe mehr';
  }

  @override
  String but_sieger(String name) {
    return '$name behält die weiße Weste';
  }

  @override
  String get but_sieger_text => 'Alle anderen helfen beim Abwasch.';

  @override
  String but_punkte(int a, int b) {
    return '$a zu $b';
  }

  @override
  String get but_beide => 'Beide gleich schnell';

  @override
  String get but_du_schneller => 'Schneller! Zwei Punkte';

  @override
  String get but_du_auch => 'Geschafft, ein Punkt';

  @override
  String get but_du_nicht => 'Daneben';

  @override
  String but_duell_sieg(String name) {
    return '$name gewinnt das Duell';
  }

  @override
  String get but_revanche => 'Revanche';

  @override
  String get but_schluss => 'Das Ende noch einmal lesen';

  @override
  String get but_wer => 'Wer spielt mit?';

  @override
  String get but_zeile =>
      'Es klingelt, du hast fünf Sekunden, und schon klingelt es wieder. Zweiundvierzig winzige Aufgaben, die immer schneller kommen.';

  @override
  String get but_marke => 'Allein, zu zweit oder bis zu acht Leute';

  @override
  String get but_hin => 'Es klingelt';

  @override
  String but_plakat_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Dienste',
      one: 'Ein Dienst',
    );
    return '$_temp0';
  }

  @override
  String get but_tag_schein =>
      'Zwölf Aufgaben und ein Hauptgang. Heute klingelt es überall gleich.';

  @override
  String get abzeichen_haltung => 'Haltung!';

  @override
  String get abzeichen_haltung_text =>
      'Diene in „Der Butler war’s!“ an allen zwölf Abenden.';

  @override
  String get abzeichen_weste => 'Die weiße Weste';

  @override
  String get abzeichen_weste_text =>
      'Beende in „Der Butler war’s!“ sechs Abende ohne einen einzigen Fleck.';

  @override
  String get abzeichen_dauerklingeln => 'Dauerklingeln';

  @override
  String get abzeichen_dauerklingeln_text =>
      'Schaff vierzig Klingeln in einer Schicht Überstunden.';

  @override
  String get ankunft_g2_nageln => 'Schild annageln';

  @override
  String get ankunft_g2_zeichnen => 'Kerzenständer zeichnen';

  @override
  String get ankunft_g2_geben => 'Überreichen';

  @override
  String get ankunft_g2_tasche => 'In die Tasche greifen';

  @override
  String get ankunft_g3_zaehlen => 'Stufen zählen';

  @override
  String get ankunft_g3_verzeihung => 'Verzeihung.';

  @override
  String get ankunft_g3_oeffnen => 'Tür öffnen';

  @override
  String get ankunft_g3_schild => 'Detektei';

  @override
  String get ankunft_g3_sender => 'Sender suchen';

  @override
  String get ankunft_g3_legen => 'Nebeneinanderlegen';

  @override
  String get ankunft_g3_spitzen => 'Bleistift spitzen';

  @override
  String get ankunft_g4_blaettern => 'Umblättern';

  @override
  String get ankunft_g4_taschentuch => 'Taschentuch reichen';

  @override
  String get ankunft_g4_lauschen => 'Zuhören';

  @override
  String get ankunft_g4_ausschalten => 'Ausschalten';

  @override
  String get ankunft_g4_abstauben => 'Abstauben';

  @override
  String get ankunft_g4_kaffee => 'Kaffee einschenken';

  @override
  String get ankunft_g5_stapfen => 'Durch den Schnee stapfen';

  @override
  String get ankunft_g5_leuchten => 'Hinleuchten';

  @override
  String get ankunft_g5_umdrehen => 'Umdrehen';

  @override
  String get ankunft_g5_doch => 'Doch.';

  @override
  String get ankunft_g5_klopfen => 'Anklopfen';

  @override
  String get ankunft_g5_museum => 'MUSEUM';

  @override
  String get ankunft_g5_gruss => 'Guten Abend, Schnee.';

  @override
  String get ankunft_g6_halten => 'Kiste festhalten';

  @override
  String get ankunft_g6_kiste => 'BLATTGOLD';

  @override
  String get ankunft_g6_fragen => 'Im Heft nachschlagen';

  @override
  String get ankunft_g6_schalter => 'SCHALTER 1';

  @override
  String get ankunft_g6_kilo => '38 kg';

  @override
  String get ankunft_g6_verboten => 'Ist das verboten?';

  @override
  String get ankunft_g6_nein => 'Nein.';

  @override
  String get ankunft_g6_warum => 'Fragen, warum';

  @override
  String get ankunft_g6_schnell => 'Ichbleibehiergutefahrt!';

  @override
  String get ankunft_g6_wa => 'Wa…';

  @override
  String get ankunft_g6_waru => 'Waru…';

  @override
  String get ankunft_g6_warumleise => '… rum?';

  @override
  String get ankunft_g6_wischen => 'Scheibe freiwischen';

  @override
  String get ankunft_g6_aussteigen => 'Aussteigen';

  @override
  String get ankunft_g7_zuklappen => 'Buch zuklappen';

  @override
  String get ankunft_g7_einschenken => 'Kaffee einschenken';

  @override
  String get ankunft_g7_frage => 'Erzählen Sie es mir?';

  @override
  String get ankunft_g7_nehmen => 'Karte nehmen';

  @override
  String get ankunft_g7_haus => 'KAMMERSPIELE';

  @override
  String get ankunft_g7_reihe => 'Reihe zwei, Mitte';

  @override
  String get ankunft_g7_datum => 'Donnerstag, 17. Dezember';

  @override
  String get ankunft_g7_dazu => 'Mehr Leute';

  @override
  String get ankunft_g7_naalso => 'Na also.';

  @override
  String get ankunft_g7_anstehen => 'Anstehen';

  @override
  String get ankunft_g7_abwischen => 'Schnee abwischen';

  @override
  String get ankunft_g8_heben => 'Tasse anheben';

  @override
  String get ankunft_g8_stellen => 'Wieder hinstellen';

  @override
  String get ankunft_g8_recht => 'Ganz recht';

  @override
  String get ankunft_g8_leise => 'Ganz recht.';

  @override
  String get ankunft_g8_laut => 'Ganz recht!';

  @override
  String get ankunft_g8_gehen => 'Handschuhe holen';

  @override
  String get ankunft_g8_hinauf => 'Treppe hinauf';

  @override
  String get ankunft_g8_schild => 'Detektei';

  @override
  String get ankunft_g9_kleben => 'Marke aufkleben';

  @override
  String get ankunft_g9_kontor => 'KONTOR';

  @override
  String get ankunft_g9_fehlt => 'Es fehlen 2 Cent';

  @override
  String get ankunft_g9_absender => 'H. S.\nHaus am Hang\nStation drei';

  @override
  String get ankunft_g9_schneiden => 'Schneiden';

  @override
  String get ankunft_g9_gehen => 'Zu Fuß weiter';

  @override
  String get ankunft_g9_tee => 'Einen Schluck Tee';

  @override
  String get ankunft_g9_hinterher => 'Hinterher';

  @override
  String get ankunft_g9_haus => 'Haus am Hang';

  @override
  String get ankunft_g10_vorbei => 'Nach vorn gehen';

  @override
  String get ankunft_g10_anstupsen => 'Anstupsen';

  @override
  String get ankunft_g10_aeh => 'Äh …';

  @override
  String get ankunft_g10_also => 'Also …';

  @override
  String get ankunft_g10_schnee => 'Schöner Schnee.';

  @override
  String get ankunft_g10_waage => 'Auf die Waage';

  @override
  String get ankunft_g10_nehmen => 'Schein nehmen';

  @override
  String get ankunft_g10_rampe => 'Laderampe 2';

  @override
  String get ankunft_g10_schein => 'Frachtschein';

  @override
  String get ankunft_g10_zerbrechlich => 'zerbrechlich';

  @override
  String get ankunft_g10_verderblich => 'verderblich';

  @override
  String get ankunft_g10_fragt => 'stellt Fragen';

  @override
  String get ankunft_g10_hinauf => 'Hinauffahren';

  @override
  String get ankunft_g10_sekunden => 'Sekunden';

  @override
  String get ankunft_g10_hoechstens => '2 Personen, 160 kg';

  @override
  String get ankunft_g10_hoehe => 'Tannenhöhe';

  @override
  String get ankunft_g10_aussteigen => 'Aussteigen';

  @override
  String get ankunft_g11_bonbon => 'Hustenbonbon reichen';

  @override
  String get ankunft_g11_mmh => 'Mhm.';

  @override
  String get ankunft_g11_legen => 'Hälften zusammenlegen';

  @override
  String get ankunft_g11_gehen => 'Nach hinten gehen';

  @override
  String get ankunft_g11_studio => 'Studio';

  @override
  String get ankunft_g11_regie => 'Regie';

  @override
  String get ankunft_g11_atem => 'Den Atem anhalten';

  @override
  String get ankunft_g11_sendung => 'Auf Sendung';

  @override
  String get ankunft_g12_ansehen => 'Einander ansehen';

  @override
  String get ankunft_g12_horchen => 'Ins Tal horchen';

  @override
  String get ankunft_g12_zwoelf => 'Zwölf!';

  @override
  String get ankunft_g12_elf => 'Elf!';

  @override
  String get ankunft_g12_zehn => 'Zehn!';

  @override
  String get ankunft_g12_glocke => 'Nach der Glocke greifen';

  @override
  String get bunt_butler_ruf => 'Acht Klingeln!';

  @override
  String get bunt_butler_bereit =>
      'Für alle dieselben.\nTippe, wenn du bereit bist.';

  @override
  String get bunt_butler_loesung => 'Dienstschluss';

  @override
  String get bunt_butler_loesung_text =>
      'Drei Punkte für die Besten, danach zwei und einer. Acht weiße Handschuhe bringen einen dazu.';

  @override
  String bunt_butler_wert(int gut, int alle, String zeit) {
    return '$gut von $alle, $zeit s';
  }

  @override
  String get pralinen_plakat =>
      'Du hast eine Schokoladenfabrik gewonnen, für einen ganzen Tag. Am Abend fehlt der Fabrikant.';

  @override
  String get handgriff_leitung_hilfe =>
      'Leg die Hand auf das Rohr und zieh sie weiter. Oder tippe dorthin, wo sie hin soll.';

  @override
  String get handgriff_leitung_auftrag =>
      'Such mit der Hand den Weg. Sehen kannst du ihn nicht.';

  @override
  String get handgriff_leitung_abdruck =>
      'Ein Abdruck aus Ruß. Hier hat sich schon jemand festgehalten.';

  @override
  String get handgriff_leitung_falsch => 'Hier geht es nicht weiter.';

  @override
  String get handgriff_leitung_heiss =>
      'Viel zu heiß! Deine Hand ist schon wieder am Abzweig, bevor du es merkst.';

  @override
  String get handgriff_leitung_da =>
      'Pling. Deine Hand liegt auf einem Rad aus Eisen.';

  @override
  String get handgriff_leitung_tipp =>
      'Hier entlang. Bis zur nächsten Biegung.';

  @override
  String get handgriff_faehrte_lager => 'Kakaolager';

  @override
  String get handgriff_faehrte_probier => 'Probiersaal';

  @override
  String get handgriff_faehrte_fabriktor => 'Fabriktor';

  @override
  String get handgriff_faehrte_pfoertner => 'Pförtnerhaus';

  @override
  String get handgriff_faehrte_kontor => 'Kontor';

  @override
  String get handgriff_faehrte_salon => 'Salon';

  @override
  String get handgriff_faehrte_muster => 'Musterzimmer';

  @override
  String get handgriff_faehrte_mal => 'Malstube';

  @override
  String get handgriff_faehrte_huf =>
      'Ein kleiner Huf, vorn in zwei Hälften geteilt.';

  @override
  String get handgriff_faehrte_filz => 'Eine weiche Sohle ohne Absatz.';

  @override
  String get handgriff_radiobau_auftrag =>
      'Ein Radio braucht vier Dinge. Ihr habt vier andere.';

  @override
  String get handgriff_radiobau_antenne => 'Antenne';

  @override
  String get handgriff_radiobau_antenne_tut => 'fängt alles auf';

  @override
  String get handgriff_radiobau_detektor => 'Detektor';

  @override
  String get handgriff_radiobau_detektor_tut => 'sucht das Richtige aus';

  @override
  String get handgriff_radiobau_strom => 'Strom';

  @override
  String get handgriff_radiobau_strom_tut => 'hält alles wach';

  @override
  String get handgriff_radiobau_lautsprecher => 'Lautsprecher';

  @override
  String get handgriff_radiobau_lautsprecher_tut => 'sagt es weiter';

  @override
  String get handgriff_radiobau_hilfe =>
      'Zieh jedes Ding dorthin, wo es etwas taugt.';

  @override
  String get handgriff_radiobau_woanders =>
      'Es liegt gut da. Es tut dort nur nichts.';

  @override
  String get handgriff_radiobau_unnuetz =>
      'Sehr nützlich. Nur leider nicht für ein Radio.';

  @override
  String get handgriff_radiobau_draehte =>
      'Nun die Drähte, nach Plan. Sie dürfen einander nie berühren.';

  @override
  String get handgriff_radiobau_kurz =>
      'Ein Kurzschluss. Er war sehr hübsch und sehr kurz.';

  @override
  String get handgriff_radiobau_quer =>
      'Die beiden haben laut Plan nichts miteinander zu tun.';

  @override
  String get handgriff_radiobau_verpolt =>
      'Plus und Minus sind vertauscht. Schau auf den Plan.';

  @override
  String get handgriff_radiobau_belegt =>
      'Da sitzt schon ein Draht. Tippe auf ihn, dann geht er ab.';

  @override
  String get handgriff_radiobau_schon => 'Die beiden sind schon verbunden.';

  @override
  String get handgriff_radiobau_zu =>
      'Da kommt keiner mehr durch. Nimm erst einen Draht weg.';

  @override
  String get handgriff_radiobau_rauscht =>
      'Es rauscht. Das ist bei Radios ein sehr gutes Zeichen.';

  @override
  String get handgriff_radiobau_nadel =>
      'Schieb die Nadel über den Kristall, bis jemand spricht.';

  @override
  String get handgriff_radiobau_halt => 'Da! Jetzt ganz ruhig halten.';

  @override
  String get handgriff_radiobau_rutscht =>
      'Vor Freude gewackelt. Such die Stelle noch einmal.';

  @override
  String get handgriff_tastenplan_auftrag =>
      'Jede Taste ist ein Zimmer. Nur welches?';

  @override
  String get handgriff_tastenplan_berg => 'Bergseite';

  @override
  String get handgriff_tastenplan_tal => 'Talseite';

  @override
  String get handgriff_tastenplan_weiss =>
      'Weiß ist Bergseite. Schwarz ist Talseite.';

  @override
  String get handgriff_tastenplan_schwarz =>
      'Schwarz ist Bergseite. Weiß ist Talseite.';

  @override
  String get handgriff_tastenplan_gerade => 'Links ist links.';

  @override
  String get handgriff_tastenplan_gespiegelt => 'Links ist rechts. Leider.';

  @override
  String get handgriff_tastenplan_hilfe =>
      'Hör hin und schau auf die Taste. Tippe auf ihr Zimmer.';

  @override
  String get handgriff_tastenplan_seite =>
      'Falsche Seite. Schau, ob die Taste weiß oder schwarz ist.';

  @override
  String get handgriff_tastenplan_platz =>
      'Die Seite stimmt. Wie weit links liegt die Taste?';

  @override
  String get handgriff_tastenplan_dann =>
      'Nun andersherum: Das Licht geht durchs Haus, du spielst dazu.';

  @override
  String get handgriff_tastenplan_oben =>
      'Erst zuhören. Such das Zimmer oben auf dem Plan.';

  @override
  String get handgriff_tastenplan_unten =>
      'Jetzt sind die Tasten dran. Drück die für dieses Zimmer.';

  @override
  String get handgriff_tastenplan_anders =>
      'Diese Taste meint das Zimmer mit den Strichen.';

  @override
  String get handgriff_tastenplan_stimmt =>
      'Und da kommt derselbe Ton vom Klavier.';

  @override
  String get handgriff_tastenplan_spaet =>
      'Der Ton war schneller. Das Zimmer kommt noch einmal.';

  @override
  String get boule_frage => 'Eine Runde Boule?';

  @override
  String get boule_frage_weiter => 'Spielen wir unsere Partie Boule weiter?';

  @override
  String get boule_titel => 'Boule im Stadtpark';

  @override
  String get boule_kiste => 'Kiste mit den Kugeln';

  @override
  String get boule_spielen => 'Boule spielen';

  @override
  String get boule_regel =>
      'Wer am Ende näher am Schweinchen liegt, bekommt einen Punkt, und für jede weitere bessere Kugel noch einen. Es wirft immer, wer gerade hinten liegt. Gespielt wird bis sieben.';

  @override
  String get boule_wer => 'Wer spielt mit?';

  @override
  String get boule_keiner =>
      'Gerade ist niemand unterwegs, der mitspielt. Komm zu einer anderen Zeit wieder.';

  @override
  String get boule_andere => 'Die anderen sind gerade nicht unterwegs.';

  @override
  String boule_stufe(int n) {
    return 'Wirft mit Stufe $n von fünf';
  }

  @override
  String boule_bilanz(int a, int b) {
    return 'Bisher $a gewonnen, $b verloren';
  }

  @override
  String get boule_ich => 'Du';

  @override
  String boule_stand(int ich, String name, int er) {
    return 'Punkte: du $ich, $name $er. Gespielt wird bis sieben.';
  }

  @override
  String get boule_rollen => 'Rollen';

  @override
  String get boule_legen => 'Legen';

  @override
  String get boule_schiessen => 'Schießen';

  @override
  String get boule_naeher => 'Näher hinsehen';

  @override
  String get boule_werfen => 'Werfen';

  @override
  String get boule_tipp_rollen =>
      'Rollt fast den ganzen Weg und zieht dabei nach links, zum Teich hin.';

  @override
  String get boule_tipp_legen =>
      'Fliegt im Bogen bis zum Kreuz und rollt dann noch bis zum Ring.';

  @override
  String get boule_tipp_schiessen =>
      'Trifft genau dort, wo der Ring ist. Gut, um eine Kugel wegzustoßen.';

  @override
  String get boule_hilfe_pc =>
      'Ziel mit der Maus oder den Pfeilen. Halte dann E oder die Maustaste gedrückt und lass los, wenn der Ring klein und grün ist.';

  @override
  String get boule_hilfe_finger =>
      'Zieh den Ring mit dem Finger ans Ziel. Halte dann „Werfen“ gedrückt und lass los, wenn der Ring klein und grün ist.';

  @override
  String get boule_sau_du => 'Du wirfst das Schweinchen, die kleine Zielkugel.';

  @override
  String boule_sau_er(String name) {
    return '$name wirft das Schweinchen.';
  }

  @override
  String get boule_sau_kurz =>
      'Das Schweinchen lag zu nah oder zu weit weg. Es kommt auf seinen Platz.';

  @override
  String get boule_du => 'Du bist dran.';

  @override
  String boule_er(String name) {
    return '$name ist dran.';
  }

  @override
  String get boule_ruhig => 'Ruhige Hand!';

  @override
  String get boule_frueh => 'Ein wenig zu früh losgelassen';

  @override
  String get boule_spaet => 'Ein wenig zu spät losgelassen';

  @override
  String get boule_vorn_ich => 'Deine Kugel liegt vorn.';

  @override
  String boule_vorn_er(String name) {
    return '$name liegt vorn.';
  }

  @override
  String boule_runde_ich(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Punkte für dich',
      one: 'Ein Punkt für dich',
    );
    return '$_temp0';
  }

  @override
  String boule_runde_er(int n, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Punkte für $name',
      one: 'Ein Punkt für $name',
    );
    return '$_temp0';
  }

  @override
  String boule_cm(int n) {
    return '$n cm';
  }

  @override
  String get boule_gewonnen => 'Gewonnen!';

  @override
  String boule_verloren(String name) {
    return '$name gewinnt.';
  }

  @override
  String get boule_noch => 'Noch eine Partie';

  @override
  String get boule_allein => 'Allein üben';

  @override
  String get boule_karten => 'Emils Karten';

  @override
  String boule_karten_stand(int n, int alle) {
    return '$n von $alle geschafft';
  }

  @override
  String boule_karte_nr(int n, int alle) {
    return 'Karte $n von $alle';
  }

  @override
  String boule_versuch(int n) {
    return 'Versuch $n';
  }

  @override
  String get boule_noch_wurf => 'Und jetzt der zweite Wurf.';

  @override
  String get boule_geschafft => 'Geschafft!';

  @override
  String get boule_nicht_ganz => 'Nicht ganz. Alles liegt wieder am Platz.';

  @override
  String get boule_andere_karte => 'Andere Karte';

  @override
  String get boule_naechste_karte => 'Nächste Karte';

  @override
  String get boule_umschlag => 'Umschlag öffnen';

  @override
  String get boule_zur_kiste => 'Zurück zur Kiste';

  @override
  String boule_tipp_emil(String art) {
    return 'Emils Stern zeigt, wohin er gezielt hat. Wurf: $art';
  }

  @override
  String get boule_kugeln => 'Deine Kugeln';

  @override
  String boule_kugeln_zu(String name) {
    return 'Gibt es für einen Sieg über $name.';
  }

  @override
  String get boule_kugeln_karten => 'Gibt es für alle zwölf Karten.';

  @override
  String boule_kugeln_neu(String name) {
    return 'Neu in deiner Kiste: $name';
  }

  @override
  String get boule_platz_verlassen => 'Platz verlassen';

  @override
  String get treff_marke => 'Gleich geht es los';

  @override
  String treff_gleich(String name, String text) {
    return '$name schlägt das hier gleich auf. $text';
  }

  @override
  String get treff_lust => 'Worauf hast du Lust?';

  @override
  String get treff_lust_text =>
      'Tippe an, was du gern spielen würdest. Die anderen sehen es.';

  @override
  String get treff_wuensche => 'Das wünschen sich die anderen';

  @override
  String treff_ab(int n) {
    return 'ab $n Leuten';
  }

  @override
  String treff_bis(int n) {
    return 'bis $n Leute';
  }

  @override
  String get fahnd_text =>
      'Eine Person rät, alle anderen sehen das Wort auf dem eigenen Schirm. Dumm nur: Alle haben eine heimliche Vorschrift und dürfen nur singen, nur flüstern oder nur Fragen stellen.';

  @override
  String get fahnd_unter =>
      'Alle sehen das Wort, nur eine Person nicht. Und beim Beschreiben gelten seltsame Regeln.';

  @override
  String get fahnd_hin => 'Fahndung beginnen';

  @override
  String get fahnd_1 =>
      'Eine Person rät und sucht sich eine Schublade aus. Alle anderen sehen das Wort und beschreiben es.';

  @override
  String get fahnd_2 =>
      'Beim Beschreiben hast du eine heimliche Vorschrift. Halte dich daran, auch wenn es albern wird.';

  @override
  String get fahnd_3 =>
      'Ist das Wort heraus, tippt jemand auf „Richtig“. Am Ende geht ein Stern an die besten Hinweise.';

  @override
  String get fahnd_punkte =>
      'Jedes erratene Wort bringt einen Punkt, der Stern zwei.';

  @override
  String get fahnd_schalter => 'Heimliche Vorschriften';

  @override
  String get fahnd_schalter_text =>
      'Alle bekommen eine andere: nur singen, nur flüstern, nur Fragen stellen.';

  @override
  String fahnd_zug(int n, int ganz) {
    return 'Zug $n von $ganz';
  }

  @override
  String get fahnd_du_raetst => 'Du rätst!';

  @override
  String get fahnd_du_raetst_text =>
      'Such dir eine Schublade aus. Dann sehen alle das Wort, nur du nicht.';

  @override
  String fahnd_raet(String name) {
    return '$name rät';
  }

  @override
  String get fahnd_raet_text =>
      'Gleich siehst du das Wort. Beschreibe es, aber sag es nicht.';

  @override
  String get fahnd_vorschrift => 'Nur für dich';

  @override
  String get fahnd_vorschrift_text =>
      'Das gilt, sobald geredet werden darf. Verrate es nicht.';

  @override
  String fahnd_stern_ging(String name) {
    return 'Der Stern ging an $name.';
  }

  @override
  String get fahnd_stern_dir => 'Der Stern ging an dich!';

  @override
  String get fahnd_ohren => 'Spitz die Ohren!';

  @override
  String get fahnd_schwer => 'Zu schwer';

  @override
  String get fahnd_stern => 'Wer hatte die besten Hinweise?';

  @override
  String get fahnd_stern_text =>
      'Jetzt siehst du, was alle durften. Tippe jemanden an, der Stern zählt zwei Punkte.';

  @override
  String fahnd_stern_andere(String name) {
    return '$name vergibt den Stern';
  }

  @override
  String get fahnd_niemand => 'Kein Stern';

  @override
  String get fahnd_woerter => 'Diese Wörter waren es';

  @override
  String get fahnd_ruht_text => 'Zum Raten braucht es wenigstens zwei Leute.';

  @override
  String get fahnd_ehre_ohr => 'Hat am meisten erraten';

  @override
  String get fahnd_ehre_stern => 'Die schönsten Hinweise';

  @override
  String get fahnd_stern_nur =>
      'Tippe jemanden an. Der Stern zählt zwei Punkte.';

  @override
  String get fahnd_augen => 'Augen auf!';

  @override
  String get fahnd_stirn_text =>
      'Such dir eine Schublade aus. Danach sehen alle das Wort, nur du nicht.';

  @override
  String get ankunft_g13_leuchten => 'Leuchten';

  @override
  String get ankunft_g13_tippen => 'An den Ast tippen';

  @override
  String get ankunft_g13_morgen => 'Morgen.';

  @override
  String get ankunft_g13_entlang => 'An den Büchern entlang';

  @override
  String get ankunft_g13_geben => 'Ein halbes Blatt einpacken';

  @override
  String get ankunft_g14_beissen => 'Hineinbeißen';

  @override
  String get ankunft_g14_fragen => 'Jemanden fragen';

  @override
  String get ankunft_g14_werSindSie => 'Wer sind Sie?';

  @override
  String get ankunft_g14_hinauf => 'Hinaufgehen';

  @override
  String get ankunft_g14_walter => 'Zu Walter';

  @override
  String get ankunft_g15_stiefel => 'Stiefel anziehen';

  @override
  String get ankunft_g15_telefon => 'Telefon';

  @override
  String get ankunft_g15_psst => 'psst';

  @override
  String get ankunft_g15_lauschen => 'Den Tropfen zuhören';

  @override
  String get ankunft_g15_klopfen => 'Laut klopfen';

  @override
  String get ankunft_g15_warten => 'Auf die Sonne warten';

  @override
  String get ankunft_g16_gleis => 'Zum Gleis gehen';

  @override
  String get ankunft_g16_schweigen => 'Nichts sagen';

  @override
  String get ankunft_g16_lochen => 'Ganz langsam lochen';

  @override
  String get ankunft_g16_muetze => 'Mütze gerade rücken';

  @override
  String get ankunft_g16_umschlag => 'Umschlag nehmen';

  @override
  String get ankunft_g16_hafen => 'Am Kai entlanggehen';

  @override
  String get ankunft_g16_tafel => '2 · Hamburg';

  @override
  String get ankunft_g16_karte => 'Hamburg';

  @override
  String get ankunft_g16_einfach => 'Einfache Fahrt';

  @override
  String get ankunft_g16_schild => 'Frühstück für zwei';

  @override
  String get ankunft_g17_abreissen => 'Blatt abreißen';

  @override
  String get ankunft_g17_sitzen => 'Neun Monate sitzen';

  @override
  String get ankunft_g17_brot => 'Noch ein Brot';

  @override
  String get ankunft_g17_graben => 'Umgraben';

  @override
  String get ankunft_g18_umdrehen => 'Karte umdrehen';

  @override
  String get ankunft_g18_quer => 'Karte quer halten';

  @override
  String get ankunft_g18_fahren => 'Nach Silberhau fahren';

  @override
  String get ankunft_g18_hinauf => 'Den Rest hinaufgehen';

  @override
  String get ankunft_g18_gruss => 'Grüße aus Silberhau';

  @override
  String get ankunft_g19_eis => 'Eiswürfel hineinwerfen';

  @override
  String get ankunft_g19_kasse => 'Kasse nachzählen';

  @override
  String get ankunft_g19_schildkasse => 'Kasse';

  @override
  String get ankunft_g19_hoch => 'Hinaufsehen';

  @override
  String get ankunft_g19_gesperrt => 'Gesperrt';

  @override
  String get ankunft_g19_gehen => 'Durch die Hitze gehen';

  @override
  String get ankunft_g19_kreuz => 'Durchs Drehkreuz';

  @override
  String get ankunft_g19_fest => '75 Jahre Freibad Lerchenfeld';

  @override
  String get ankunft_g20_schild => 'Schild gerade rücken';

  @override
  String get ankunft_g20_nichts => 'Nicht arbeiten';

  @override
  String get ankunft_g20_wunsch => 'Sich etwas wünschen';

  @override
  String get ankunft_g20_weiter => 'Weiterfahren';

  @override
  String get ankunft_g21_herbst => 'Auf Herbst umräumen';

  @override
  String get ankunft_g21_lauschen => 'Mithören';

  @override
  String get ankunft_g21_blaettern => 'Hefte durchsehen';

  @override
  String get ankunft_g21_hihi => 'hihi';

  @override
  String get ankunft_g21_fragen => 'Nach der Schule fragen';

  @override
  String get ankunft_g21_schneiden => 'Kuchen schneiden';

  @override
  String get ankunft_g21_hinein => 'Durchs Schultor';

  @override
  String get ankunft_g21_schule => 'Schule am Lindenwall';

  @override
  String get ankunft_g22_fallen => 'Fallen lassen';

  @override
  String get ankunft_g22_museum => 'Stadtmuseum';

  @override
  String get ankunft_g22_warten => 'Abwarten';

  @override
  String get ankunft_g22_nicken => 'Nicken';

  @override
  String get ankunft_g22_darf => 'Darf ich?';

  @override
  String get ankunft_g22_tuch => 'Unter das Tuch sehen';

  @override
  String get ankunft_g23_hochsehen => 'Nach oben sehen';

  @override
  String get ankunft_g23_dose => 'Kurz hineinsehen';

  @override
  String get ankunft_g23_auspacken => 'Weiter auspacken';

  @override
  String get ankunft_g23_november => 'Bis November warten';

  @override
  String get ankunft_g23_aussteigen => 'Aussteigen';

  @override
  String get ankunft_g24_suchen => 'Weitersuchen';

  @override
  String get ankunft_g24_umdrehen => 'Karte umdrehen';

  @override
  String get ankunft_g24_abzaehlen => 'Abzählen';

  @override
  String get ankunft_g24_finden => 'Nachzählen';

  @override
  String get ankunft_g24_los => 'Losgehen';

  @override
  String get ankunft_g24_gruss => 'Grüße aus der Brückenstraße';

  @override
  String get ankunft_zb_hoeren => 'Hinhören';

  @override
  String get ankunft_zb_dong => 'Dong!';

  @override
  String get ankunft_zb_schublade => 'Schublade aufziehen';

  @override
  String get ankunft_zb_hm => 'Hm.';

  @override
  String get ankunft_zb_huepfen => 'Hüpfen';

  @override
  String get ankunft_zb_gewonnen => 'Gewonnen!';

  @override
  String get ankunft_zb_schreiben => 'Antworten';

  @override
  String get ankunft_zb_atmen => 'Tief einatmen';

  @override
  String get ankunft_zb_tasche => 'In den Taschen suchen';

  @override
  String get ankunft_zb_notizbuch => 'Kein Notizbuch.';

  @override
  String get ankunft_zb_gruessgott => 'Grüß Gott!';

  @override
  String get handgriff_entlasten_auftrag => 'Nimm jedem Verdacht sein Gewicht.';

  @override
  String get handgriff_entlasten_hilfe =>
      'Zieh von unten etwas auf den Verdacht, zu dem es passt.';

  @override
  String get handgriff_entlasten_leicht =>
      'Und schon wiegt der Verdacht nichts mehr.';

  @override
  String get handgriff_entlasten_falsch =>
      'Das eine hat mit dem anderen nichts zu tun.';

  @override
  String get handgriff_entlasten_nichts =>
      'Das ist nett. Auf der Waage merkt man davon nichts.';

  @override
  String get handgriff_entlasten_streichen =>
      'Fahr mit dem Stift über den Namen. Er gehört hier nicht her.';

  @override
  String get spaet_unter =>
      'Alle fragen denselben Nachtportier aus. Wer zuerst weiß, was im Zimmer los war, klingelt.';

  @override
  String get spaet_text =>
      'Herr Leise erzählt, was in einem Zimmer Seltsames geschah. Reihum stellt ihr ihm eine Frage, und alle hören die Antwort. Wer es zu wissen glaubt, klingelt: je früher, desto mehr Punkte.';

  @override
  String get spaet_hin => 'An die Rezeption';

  @override
  String get spaet_1 =>
      'Der Nachtportier erzählt eine Geschichte, an der etwas fehlt. Wer dran ist, stellt ihm eine von drei Fragen.';

  @override
  String get spaet_2 =>
      'Alle hören die Antwort. Bringt deine Frage etwas ans Licht, bekommst du einen Punkt.';

  @override
  String get spaet_3 =>
      'Du weißt, was los war? Klingel und such die richtige Erklärung aus. Je früher, desto mehr ist sie wert, aber danach fragst du nicht mehr mit.';

  @override
  String get spaet_wie_viele => 'Wie viele Zimmer heute Nacht?';

  @override
  String spaet_nummer(int n, int ganz) {
    return 'Geschichte $n von $ganz';
  }

  @override
  String get spaet_du_fragst => 'Du bist dran. Was fragst du ihn?';

  @override
  String spaet_fragt(String name) {
    return '$name überlegt sich eine Frage.';
  }

  @override
  String get spaet_klingeln => 'Ich weiß es!';

  @override
  String spaet_punkte(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Punkte',
      one: 'Ein Punkt',
    );
    return '$_temp0';
  }

  @override
  String get spaet_letzte =>
      'Alle Fragen sind gestellt. Die richtige Erklärung bringt noch einen Punkt.';

  @override
  String get spaet_abgegeben =>
      'Deine Erklärung liegt beim Portier. Verrate nichts!';

  @override
  String get spaet_wartet => 'Der Portier wartet noch auf eine Erklärung.';

  @override
  String get spaet_bisher => 'Schon gefragt';

  @override
  String get spaet_geschichte => 'Die Geschichte';

  @override
  String get spaet_richtig => 'Das stimmt';

  @override
  String get spaet_niemand => 'Darauf ist niemand gekommen.';

  @override
  String get spaet_ohne => 'Hat nichts gesagt';

  @override
  String get spaet_naechstes => 'Nächstes Zimmer';

  @override
  String get spaet_ruht =>
      'Herr Leise erzählt erst weiter, wenn wenigstens zwei Leute am Pult stehen.';

  @override
  String get spaet_ehre_wissen => 'Wusste am öftesten, was los war';

  @override
  String get spaet_ehre_fragen => 'Die besten Fragen';

  @override
  String spaet_geklingelt(int n, String namen) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Haben schon geklingelt: $namen',
      one: 'Hat schon geklingelt: $namen',
    );
    return '$_temp0';
  }

  @override
  String get bunt_teilen => 'Gerecht geteilt';

  @override
  String get bunt_teilen_text =>
      'Ein einziger Schnitt, und beide Stücke sollen gleich groß sein.';

  @override
  String get bunt_teilen_zieh => 'Zieh das Messer quer über die Torte';

  @override
  String get bunt_teilen_tasten =>
      'Pfeile schieben und drehen, Eingabe schneidet';

  @override
  String get bunt_teilen_pad => 'Das Kreuz schiebt und dreht, A schneidet';

  @override
  String get bunt_teilen_torte => 'Eine schiefe Torte von oben';

  @override
  String get bunt_teilen_genau => 'Auf den Krümel genau!';

  @override
  String get bunt_teilen_gut => 'Fast perfekt!';

  @override
  String get bunt_teilen_geht => 'Da meckert niemand';

  @override
  String get bunt_teilen_streit => 'Das gibt Streit';

  @override
  String get bunt_teilen_daneben =>
      'Das ging an der Torte vorbei. Noch einmal!';

  @override
  String bunt_teilen_wert(String klein, String gross) {
    return '$klein zu $gross';
  }

  @override
  String get bunt_teilen_loesung => 'Genau in der Mitte?';

  @override
  String get bunt_teilen_loesung_text =>
      'Drei Punkte für den gerechtesten Schnitt, danach zwei und einer. Genau die Hälfte bringt einen dazu.';

  @override
  String get bunt_fehlt => 'Was fehlt?';

  @override
  String get bunt_fehlt_text =>
      'Merk dir, was auf dem Tisch liegt. Dann geht der Vorhang zu, und danach ist etwas weg. Das geht dreimal so.';

  @override
  String get bunt_fehlt_los => 'Vorhang auf';

  @override
  String get bunt_fehlt_merk => 'Merk dir alles!';

  @override
  String get bunt_fehlt_loesung => 'Die besten Augen im Haus';

  @override
  String bunt_sache(String was) {
    String _temp0 = intl.Intl.selectLogic(was, {
      'pokal': 'Pokal',
      'krone': 'Krone',
      'maske': 'Maske',
      'akkordeon': 'Akkordeon',
      'strohhut': 'Strohhut',
      'melone': 'Melone',
      'flamingo': 'Flamingo',
      'koffer': 'Koffer',
      'telefon': 'Telefon',
      'uhr': 'Taschenuhr',
      'brille': 'Brille',
      'lupe': 'Lupe',
      'giesskanne': 'Gießkanne',
      'rose': 'Rose',
      'apfel': 'Apfel',
      'zitrone': 'Zitrone',
      'osterei': 'Osterei',
      'papierlaterne': 'Laterne',
      'glocke': 'Glocke',
      'schachfigur': 'Schachpferd',
      'zinnsoldat': 'Zinnsoldat',
      'teetasse': 'Teetasse',
      'torte': 'Torte',
      'schluessel': 'Schlüssel',
      'brautstrauss': 'Blumenstrauß',
      'schildkroete': 'Schildkröte',
      'muschel': 'Muschel',
      'gartenzwerg': 'Gartenzwerg',
      'stiefel': 'Stiefel',
      'socken': 'Socken',
      'peruecke': 'Perücke',
      'bart': 'Falscher Bart',
      'mikrofon': 'Mikrofon',
      'garnrolle': 'Garnrolle',
      'filmkamera': 'Filmkamera',
      'spieluhr': 'Spieluhr',
      'schreibmaschine': 'Schreibmaschine',
      'papierkranich': 'Papierkranich',
      'moehre': 'Möhre',
      'kokosnuss': 'Kokosnuss',
      'honigglas': 'Honigglas',
      'zahnrad': 'Zahnrad',
      'schere': 'Schere',
      'eimer': 'Eimer',
      'other': 'Knopf',
    });
    return '$_temp0';
  }

  @override
  String get bunt_monokel => 'Das Monokel';

  @override
  String get bunt_monokel_text =>
      'Male einen Kreis in einem Zug. Je runder, desto besser sitzt das Glas.';

  @override
  String get bunt_monokel_mal => 'Male einen Kreis auf den Spiegel';

  @override
  String get bunt_monokel_tasten =>
      'Eingabe setzt an, Pfeile halten den Kreis rund';

  @override
  String get bunt_monokel_pad => 'A setzt an, das Kreuz hält den Kreis rund';

  @override
  String get bunt_monokel_halte => 'Rechts macht weiter, links macht enger';

  @override
  String get bunt_monokel_offen => 'Der Kreis ist noch offen. Noch einmal!';

  @override
  String get bunt_monokel_klein => 'Das passt auf kein Auge. Größer, bitte!';

  @override
  String get bunt_monokel_spiegel => 'Ein Schminkspiegel mit Philomena Samt';

  @override
  String bunt_monokel_wert(String prozent) {
    return '$prozent % rund';
  }

  @override
  String get bunt_monokel_genau => 'Wie gedrechselt!';

  @override
  String get bunt_monokel_gut => 'Das sitzt!';

  @override
  String get bunt_monokel_geht => 'Fast rund';

  @override
  String get bunt_monokel_ei => 'Ein schönes Ei';

  @override
  String get bunt_monokel_loesung => 'Wer sieht damit am besten aus?';

  @override
  String get bunt_monokel_loesung_text =>
      'Jede Person trägt, was sie gemalt hat. Drei Punkte für das rundeste Glas, danach zwei und einer.';

  @override
  String get bunt_applaus => 'Der Applaus';

  @override
  String get bunt_applaus_text =>
      'Philomena klatscht vor. Klatsch es genauso nach, dreimal.';

  @override
  String get bunt_applaus_los => 'Vorklatschen';

  @override
  String get bunt_applaus_hoer => 'Hör genau zu';

  @override
  String get bunt_applaus_du => 'Jetzt du! Tippe im Takt';

  @override
  String get bunt_applaus_tasten => 'Jetzt du! Eingabe klatscht';

  @override
  String get bunt_applaus_pad => 'Jetzt du! A klatscht';

  @override
  String get bunt_applaus_weiter => 'Weiter so';

  @override
  String get bunt_applaus_genau => 'Genau!';

  @override
  String get bunt_applaus_frueh => 'Etwas früh';

  @override
  String get bunt_applaus_spaet => 'Etwas spät';

  @override
  String get bunt_applaus_fehlt => 'Da fehlte noch etwas';

  @override
  String get bunt_applaus_flaeche => 'Klatschen';

  @override
  String bunt_applaus_wert(String sekunden) {
    return '$sekunden s daneben';
  }

  @override
  String get bunt_applaus_loesung => 'Wer hat den Takt?';

  @override
  String get probe_titel => 'Die Generalprobe';

  @override
  String get probe_unter =>
      'Sechs kurze Nummern, und kein Mensch im Saal. Nur die Mäuse schauen zu, und die klatschen nie aus Höflichkeit.';

  @override
  String get probe_gruss =>
      'Nur wir beide, sechs Nummern und ein leerer Saal. Fast leer. Im Parkett raschelt es.';

  @override
  String get probe_wieder =>
      'Da bist du ja! Die Mäuse sitzen schon, ich habe Krümel gestreut.';

  @override
  String get probe_schon =>
      'Das Programm von heute hatten wir schon. Mir fällt aber immer noch etwas ein.';

  @override
  String get probe_ende_0 =>
      'Genau dafür ist eine Generalprobe da. Morgen weiß das niemand mehr.';

  @override
  String get probe_ende_1 =>
      'Ein paar sind wach geblieben. Das schafft nicht jeder Tenor.';

  @override
  String get probe_ende_2 =>
      'Das war ordentlich. Die dritte Reihe hat sogar aufgehört zu kauen.';

  @override
  String get probe_ende_3 =>
      'Hörst du das? So klingt es, wenn sich sehr viele kleine Pfoten Mühe geben.';

  @override
  String get probe_ende_4 =>
      'Sie stehen auf den Sitzen! Verbeug dich tief, sonst sehen sie dein Gesicht nicht.';

  @override
  String get probe_heute => 'Programm von heute';

  @override
  String get probe_los => 'Probe beginnen';

  @override
  String get probe_frei => 'Freie Probe';

  @override
  String get probe_auf => 'Vorhang auf';

  @override
  String get probe_einzeln => 'Eine Nummer üben';

  @override
  String get probe_einzeln_text =>
      'Zählt nicht mit, aber der beste Beifall bleibt stehen.';

  @override
  String get probe_nie => 'noch nie';

  @override
  String probe_von_zehn(int n) {
    return '$n von 10';
  }

  @override
  String get probe_stamm => 'Stammgäste';

  @override
  String probe_stamm_bis(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Noch $n Mäuse müssen klatschen, dann kommt jemand Neues.',
      one: 'Nur noch eine Maus muss klatschen, dann kommt jemand Neues.',
    );
    return '$_temp0';
  }

  @override
  String get probe_stamm_alle =>
      'Alle sind da. Die erste Reihe war noch nie so gut besetzt.';

  @override
  String get probe_stamm_wer => 'Wer hier wohl sitzt?';

  @override
  String probe_nr(int n, int m) {
    return 'Nummer $n von $m';
  }

  @override
  String get probe_uebung => 'Übung';

  @override
  String probe_klatschen(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n von 10 Mäusen klatschen.',
      one: 'Eine einzige Maus klatscht. Aber wie!',
      zero: 'Niemand klatscht. Jemand hustet.',
    );
    return '$_temp0';
  }

  @override
  String get probe_klatschen_alle => 'Alle zehn Mäuse klatschen!';

  @override
  String get probe_schluss => 'Schlussapplaus';

  @override
  String probe_ergebnis(int n, int m) {
    return '$n von $m Mäusen';
  }

  @override
  String get probe_zettel => 'Zum Programm';

  @override
  String get probe_neu => 'Neu in der ersten Reihe';

  @override
  String get probe_teilen => 'Weitersagen';

  @override
  String probe_teilen_heute(String tag, String muster, int n, int m) {
    return 'Generalprobe am $tag: $muster\n$n von $m Mäusen haben geklatscht. Und bei dir?';
  }

  @override
  String probe_teilen_frei(int n, int m) {
    return 'Bei meiner Generalprobe haben $n von $m Mäusen geklatscht. Und bei dir?';
  }

  @override
  String get probe_schein =>
      'Sechs kurze Nummern, und sechzig Mäuse schauen zu.';

  @override
  String get probe_kasse =>
      'Sechs kurze Nummern für dich allein. Im Saal sitzen nur Mäuse.';

  @override
  String get probe_hin => 'Allein proben';

  @override
  String probe_heute_war(int n, int m) {
    return 'Heute haben $n von $m Mäusen geklatscht.';
  }

  @override
  String get probe_nochmal => 'Noch einmal';

  @override
  String probe_weiter(int n) {
    return 'Weiter mit Nummer $n';
  }

  @override
  String probe_tag_vom(String tag) {
    return 'Programm vom $tag';
  }

  @override
  String probe_getippt(int n) {
    return 'Getippt hast du $n.';
  }

  @override
  String get handgriff_fleckenprobe_auftrag =>
      'Mach denselben Fleck noch einmal.';

  @override
  String get handgriff_fleckenprobe_probe => 'DEINE PROBE';

  @override
  String get handgriff_fleckenprobe_hilfe => 'Nimm dir etwas aus dem Regal.';

  @override
  String get handgriff_fleckenprobe_wie =>
      'Tippen tropft. Wischen reibt ein. Festhalten drückt auf.';

  @override
  String get handgriff_fleckenprobe_mehr => 'Noch zu wenig. Da geht mehr.';

  @override
  String get handgriff_fleckenprobe_stoff =>
      'Die Art stimmt. Das Zeug ist falsch.';

  @override
  String get handgriff_fleckenprobe_art =>
      'Das Zeug stimmt. Aber so kam es nicht dahin.';

  @override
  String get handgriff_fleckenprobe_beides =>
      'Nein. Falsches Zeug, falsche Art.';

  @override
  String get handgriff_fleckenprobe_noch =>
      'So weit richtig. Aber da ist noch etwas.';

  @override
  String get handgriff_fleckenprobe_passt => 'Genau so sieht er aus.';

  @override
  String get handgriff_fleckenprobe_getropft => 'getropft';

  @override
  String get handgriff_fleckenprobe_gerieben => 'eingerieben';

  @override
  String get handgriff_fleckenprobe_gedrueckt => 'aufgedrückt';

  @override
  String get handgriff_stricken_auftrag =>
      'Strick zu jeder Stunde das Stück, das dabei entstanden ist.';

  @override
  String get handgriff_stricken_anfang =>
      'Halt ein Knäuel fest, dann klappern die Nadeln. Nah an den Nadeln wird es locker, weit weg wird es fest.';

  @override
  String get handgriff_stricken_los =>
      'Kurz losgelassen, und eine Masche fällt. Ganz losgelassen, und das Stück ist zu Ende.';

  @override
  String get handgriff_stricken_faellt => 'Hoppla. Eine Masche ist gefallen.';

  @override
  String get handgriff_stricken_anders =>
      'So ein Stück gibt es im Schal. Aber das war eine andere Stunde.';

  @override
  String get handgriff_stricken_farbe =>
      'Genau so gestrickt. Nur die Wolle ist die falsche.';

  @override
  String get handgriff_stricken_wellig =>
      'Mal locker, mal fest. Halt die Hand ganz ruhig.';

  @override
  String get handgriff_stricken_kurz =>
      'Zu kurz, daran erkennt man noch nichts. Halt länger fest.';

  @override
  String get handgriff_stricken_nichts =>
      'Ein schönes Stück. Nur gibt es im Schal keins, das so aussieht.';

  @override
  String get handgriff_stricken_tipp =>
      'Um dieses Stück geht es. Noch ein Tipp, und du siehst, wie es gestrickt wird.';

  @override
  String get handgriff_dirigieren_auftrag =>
      'Leg dem Chor das Lied hin, das die Frage beantwortet, und dirigier es.';

  @override
  String get handgriff_dirigieren_anfang =>
      'Such unten ein Lied aus, das auf die Frage passt.';

  @override
  String get handgriff_dirigieren_punkte =>
      'Führ den Taktstock von Punkt zu Punkt. Sie summen so schnell wie deine Hand.';

  @override
  String get handgriff_dirigieren_schnell =>
      'Nicht so schnell! Da kommt keiner mit.';

  @override
  String get handgriff_dirigieren_licht =>
      'Da kommt ein Licht. Halt den Taktstock still!';

  @override
  String get handgriff_dirigieren_ertappt =>
      'Alle sehen in die Sterne. Ganz zufällig.';

  @override
  String get handgriff_dirigieren_weiter =>
      'Das Licht ist fort. Weiter im Takt!';

  @override
  String get handgriff_dirigieren_falsch =>
      'Ein schönes Lied. Aber keine Antwort.';

  @override
  String get handgriff_dirigieren_tipp =>
      'Das Blatt, das gerade leuchtet. Das passt zur Frage.';

  @override
  String get handgriff_nachstellen_auftrag =>
      'Spiel jedes Geständnis nach und sieh hin, was geschieht.';

  @override
  String get handgriff_nachstellen_anfang =>
      'Halt gedrückt und lass los. Je länger, desto kräftiger. Unten suchst du aus, wer dran ist.';

  @override
  String get handgriff_nachstellen_zurueck =>
      'Losgelassen rutscht alles wieder zurück. Halt durch.';

  @override
  String get handgriff_nachstellen_tipp =>
      'Kurz halten ist sacht, lange halten ist kräftig. Probier beides aus.';

  @override
  String get handgriff_nachstellen_tippdauer =>
      'Hier zählt nicht die Kraft. Halt gedrückt, bis es zu Ende ist.';

  @override
  String get handgriff_zustellen_auftrag =>
      'Klingle an jeder Tür und such den Stempel, der dazu passt.';

  @override
  String get handgriff_zustellen_anfang =>
      'Zieh an der Klingel und sieh hin, was geschieht. Dann zieh den passenden Stempel auf den Brief.';

  @override
  String get handgriff_zustellen_erst =>
      'Erst klingeln, dann stempeln. So viel Zeit muss sein.';

  @override
  String get handgriff_zustellen_falsch =>
      'Das ist hier nicht passiert. Zum Glück geht die Farbe wieder ab.';

  @override
  String get handgriff_zustellen_frage =>
      'Und dieser Brief? Vor welcher Tür hat er gelegen?';

  @override
  String get handgriff_zustellen_nein =>
      'Dort war es anders. Sieh dir das Bild auf dem Stempel an.';

  @override
  String get handgriff_zustellen_tipp =>
      'Der Stempel, der gerade leuchtet. Sieh dir sein Bild an und dann die Tür.';

  @override
  String get handgriff_zustellen_tipptuer =>
      'Das Haus, das gerade leuchtet. Dort ist genau das geschehen.';

  @override
  String get handgriff_kerzen_auftrag =>
      'Dreh die Zeit zurück und lösch jede Kerze, sobald sie wieder ganz ist.';

  @override
  String get handgriff_kerzen_anfang =>
      'Dreh die Zeiger rückwärts oder halt den linken Knopf. Dann wachsen die Kerzen wieder.';

  @override
  String get handgriff_kerzen_neu => 'Neu';

  @override
  String get handgriff_kerzen_kurz =>
      'Die ist noch zu kurz. Sie hat da schon gebrannt.';

  @override
  String get handgriff_kerzen_lang =>
      'So lang war sie nie. Dreh wieder ein Stück vor.';

  @override
  String get handgriff_kerzen_vorwaerts =>
      'Und jetzt derselbe Abend, richtig herum.';

  @override
  String get handgriff_kerzen_tipp =>
      'Die ist als Nächste wieder ganz. Zähl ihre Kerben und vergleich sie mit der neuen.';

  @override
  String handgriff_kerzen_ganz(int zahl) {
    String _temp0 = intl.Intl.pluralLogic(
      zahl,
      locale: localeName,
      other: '$zahl Abschnitte',
      one: 'einen Abschnitt',
    );
    return 'Eine neue Kerze. Sie hat $_temp0, einen über dem anderen.';
  }

  @override
  String get handgriff_doppelsinn_auftrag =>
      'Finde für jede Nachricht den Satz, den nur einer versteht.';

  @override
  String get handgriff_doppelsinn_anfang =>
      'Unten auf dem gelben Zettel steht, was ankommen soll. Zieh einen Satz ans Mikrofon.';

  @override
  String get handgriff_doppelsinn_gut =>
      'Eine Person versteht. Die andere lächelt nur.';

  @override
  String get handgriff_doppelsinn_klar =>
      'Viel zu deutlich. Jetzt wissen es beide.';

  @override
  String get handgriff_doppelsinn_wirr =>
      'Das versteht niemand. Nicht einmal du.';

  @override
  String get handgriff_doppelsinn_anders =>
      'Schön gesagt. Aber es kommt etwas anderes an.';

  @override
  String get handgriff_doppelsinn_ganz => 'Und so klingt das Ganze:';

  @override
  String get handgriff_doppelsinn_tipp =>
      'Der Zettel, der gerade leuchtet. Lies ihn mit zwei Köpfen.';

  @override
  String get handgriff_regiebuch_auftrag =>
      'Finde heraus, was die Zeichen am Rand bedeuten.';

  @override
  String get handgriff_regiebuch_anfang =>
      'Oben wird gespielt. Beim Zeichen bist du dran.';

  @override
  String get handgriff_regiebuch_probier =>
      'Alle schauen dich an. Was will das Zeichen?';

  @override
  String get handgriff_regiebuch_kennst => 'Dieses Zeichen kennst du schon.';

  @override
  String get handgriff_regiebuch_haende => 'Hände weg, bis der Sand durch ist.';

  @override
  String get handgriff_regiebuch_gestoert =>
      'Du hast gezappelt. Dreh die Uhr noch einmal um.';

  @override
  String get handgriff_regiebuch_halten =>
      'Halt den Blasebalg fest, bis er voll ist.';

  @override
  String get handgriff_regiebuch_ohr => 'Zieh den Trichter nach oben, ans Ohr.';

  @override
  String get handgriff_regiebuch_ziehen => 'Zieh das Seil nach unten.';

  @override
  String get handgriff_regiebuch_schuetteln =>
      'Schüttle das Kissen hin und her.';

  @override
  String get handgriff_regiebuch_luft => 'Ah. Luft holen.';

  @override
  String get handgriff_regiebuch_warten =>
      'Ah. Warten, bis alle ausgelacht haben.';

  @override
  String get handgriff_regiebuch_fluestern => 'Ah. Leise vorsagen.';

  @override
  String get handgriff_regiebuch_vorhang => 'Ah. Vorhang.';

  @override
  String get handgriff_regiebuch_schnee => 'Ah. Schnee.';

  @override
  String get handgriff_regiebuch_luft_falsch =>
      'Oben holt jemand Luft. Und weiß nicht, wofür.';

  @override
  String get handgriff_regiebuch_warten_falsch =>
      'Alle warten. Niemand weiß, worauf.';

  @override
  String get handgriff_regiebuch_fluestern_falsch =>
      'Jetzt wurde es brav noch einmal gesagt.';

  @override
  String get handgriff_regiebuch_vorhang_falsch =>
      'Der Vorhang fällt. Dahinter wird weitergespielt.';

  @override
  String get handgriff_regiebuch_schnee_falsch =>
      'Es schneit. Niemand auf der Bühne ist dafür angezogen.';

  @override
  String get handgriff_tischrunde_auftrag =>
      'Unten fängt ein Satz an, nebenan hört er auf.';

  @override
  String get handgriff_tischrunde_legen =>
      'Links unten fängt ein Satz an. Leg das Blatt daneben, auf dem er aufhört.';

  @override
  String get handgriff_tischrunde_naechstes => 'Und wo hört dieser Satz auf?';

  @override
  String get handgriff_tischrunde_lesen =>
      'Jetzt lies hinüber, von links unten nach rechts oben.';

  @override
  String get handgriff_tischrunde_schluss =>
      'Der Kreis ist fast zu. Lies vom letzten Blatt zum ersten.';

  @override
  String get handgriff_tischrunde_falsch =>
      'Ein schöner Satz. Nur stimmt er nicht.';

  @override
  String get handgriff_anschrauben_auftrag =>
      'Wem gehört welche Leitung? Schraub die Schilder an.';

  @override
  String get handgriff_anschrauben_ansehen =>
      'Such dir eine Leitung aus und sieh sie dir an.';

  @override
  String get handgriff_anschrauben_welches =>
      'Noch einmal antippen, um hineinzuhören. Welches Schild gehört hierher?';

  @override
  String get handgriff_anschrauben_wohin =>
      'Wohin damit? Halt das Schild an eine Leitung.';

  @override
  String get handgriff_anschrauben_drehen =>
      'Jetzt beide Schrauben fest. Halten oder im Kreis drehen.';

  @override
  String get handgriff_anschrauben_besetzt =>
      'Da hängt schon eines, das nicht mehr locker ist.';

  @override
  String get handgriff_anschrauben_falsch =>
      'Falsch verbunden. Das Schild fällt wieder ab.';

  @override
  String get handgriff_anschrauben_richtig => 'Das Lämpchen bleibt an.';

  @override
  String get handgriff_papagei_auftrag =>
      'Fang seine Wörter. Wen macht er nach?';

  @override
  String get handgriff_papagei_zucker =>
      'Er schielt nach dem Zucker. Halte ihm ein Stück hin.';

  @override
  String get handgriff_papagei_mehr =>
      'Er hat noch mehr auf Lager. Noch ein Stück Zucker?';

  @override
  String get handgriff_papagei_fangen =>
      'Gleiche Federn, gleiche Stimme. Fang ihren Satz der Reihe nach.';

  @override
  String get handgriff_papagei_dinge =>
      'Wer redet so? Nimm die Federn von der Schnur.';

  @override
  String get handgriff_papagei_wohin =>
      'Und jetzt zu dem Ding, das zu dieser Stimme gehört.';

  @override
  String get handgriff_papagei_frueh =>
      'Dieselbe Stimme. Aber da fehlt noch ein Wort davor.';

  @override
  String get handgriff_papagei_eigen => 'Das war er selbst. Das zählt nicht.';

  @override
  String get handgriff_papagei_falsch =>
      'Er schüttelt den Kopf. So redet da niemand.';

  @override
  String get handgriff_papagei_richtig => 'Er nickt. Das ist die Stimme.';

  @override
  String get handgriff_gegenton_auftrag =>
      'Schieb die Spuren übereinander, bis sie sich auslöschen.';

  @override
  String get handgriff_gegenton_oben => 'WAS DU GEHÖRT HAST';

  @override
  String get handgriff_gegenton_unten => 'WAS AUS DER BOX KAM';

  @override
  String get handgriff_gegenton_uebrig => 'WAS ÜBRIG BLEIBT';

  @override
  String get handgriff_gegenton_echt => 'WIRKLICH PASSIERT';

  @override
  String get handgriff_gegenton_hilfe =>
      'Schieb die blaue Spur, bis sie zur goldenen passt.';

  @override
  String get handgriff_gegenton_laut =>
      'Der Ort stimmt. Jetzt noch die Lautstärke.';

  @override
  String get handgriff_gegenton_sitzt =>
      'Alles andere ist weg. Tipp an, was übrig bleibt.';

  @override
  String get handgriff_gegenton_erst => 'Da geht noch zu viel durcheinander.';

  @override
  String get handgriff_gegenton_band => 'Das war nicht echt. Es ist schon weg.';

  @override
  String get handgriff_planrolle_auftrag => 'Steck jeden Plan in seine Röhre.';

  @override
  String get handgriff_planrolle_hilfe => 'Tipp eine Rolle an.';

  @override
  String get handgriff_planrolle_zieh => 'Zieh die Rolle nach rechts auf.';

  @override
  String get handgriff_planrolle_beschwere =>
      'Beschwer die Ecken, sonst rollt es sich wieder zu.';

  @override
  String get handgriff_planrolle_rohr =>
      'Und jetzt in die richtige Röhre damit.';

  @override
  String get handgriff_planrolle_rutscht => 'Eins allein hält das nicht.';

  @override
  String get handgriff_planrolle_voll => 'Da steckt schon etwas drin.';

  @override
  String get handgriff_planrolle_erst => 'Leg zuerst einen Plan auf den Tisch.';

  @override
  String get handgriff_planrolle_falsch1 => 'Einer steckt noch falsch.';

  @override
  String get handgriff_planrolle_falsch2 => 'Zwei stecken noch falsch.';

  @override
  String get handgriff_planrolle_falschmehr => 'Da stecken noch einige falsch.';

  @override
  String get handgriff_klappbuch_auftrag =>
      'Blättere, bis alles an der Figur stimmt.';

  @override
  String get handgriff_klappbuch_wer => 'WER';

  @override
  String get handgriff_klappbuch_als => 'ALS WAS';

  @override
  String get handgriff_klappbuch_tut => 'TUT WAS';

  @override
  String get handgriff_klappbuch_hilfe =>
      'Zieh jeden Streifen für sich zur Seite.';

  @override
  String get handgriff_klappbuch_klammer =>
      'Passt die ganze Figur? Dann kommt die Klammer dran.';

  @override
  String get handgriff_klappbuch_zwei =>
      'Zwei Teile gehören zusammen. Das dritte noch nicht.';

  @override
  String get handgriff_klappbuch_keins =>
      'Hier passt noch gar nichts zusammen. Lustig ist es trotzdem.';

  @override
  String ankunft_ziehen_maus(Object pfeil) {
    return 'Zieh mit gedrückter Maustaste in Richtung $pfeil, oder halte $pfeil gedrückt.';
  }

  @override
  String ankunft_ziehen_finger(Object pfeil) {
    return 'Zieh mit dem Finger in Richtung $pfeil.';
  }

  @override
  String get ankunft_treffen_taste =>
      'Drück E oder klick, wenn das Licht in der Mitte ist.';

  @override
  String get ankunft_treffen_finger =>
      'Tipp auf das Bild, wenn das Licht in der Mitte ist.';

  @override
  String get ankunft_ra2_runter => 'Hinuntergehen';

  @override
  String get ankunft_ra2_umsehen => 'Umsehen';

  @override
  String get ankunft_ra2_tuer => 'Tür öffnen';

  @override
  String get ankunft_ra2_naeher => 'Näher treten';

  @override
  String get ankunft_ra2_nichts => 'Nichts sagen';

  @override
  String get ankunft_ra3_folgen => 'Dem Lied folgen';

  @override
  String get ankunft_ra3_atem => 'Nicht atmen';

  @override
  String get ankunft_ra3_lauschen => 'Weiter lauschen';

  @override
  String get ankunft_ra4_schleichen => 'Schleichen';

  @override
  String get ankunft_ra4_tuer => 'Tür aufschieben';

  @override
  String get ankunft_ra4_platz => 'Platz machen';

  @override
  String get ankunft_ra4_schnuppern => 'Schnuppern';

  @override
  String get ankunft_ra5_leuchter => 'Kerzen anzünden';

  @override
  String get ankunft_ra5_flasche => 'Flasche hinstellen';

  @override
  String get ankunft_ra5_hut => 'Hut gerade rücken';

  @override
  String get ankunft_ra6_haende => 'Hände woandershin';

  @override
  String get ankunft_ra6_tee => 'Tee eingießen';

  @override
  String get ankunft_ra6_fenster => 'Fenster öffnen';

  @override
  String get ankunft_ra6_nicken => 'Nicken';

  @override
  String get ankunft_ra7_spuelen => 'Tasse spülen';

  @override
  String get ankunft_ra7_loeffel => 'Löffel ablegen';

  @override
  String get ankunft_ra7_notieren => 'Aufschreiben';

  @override
  String get ankunft_ra7_nein => 'Nein.';

  @override
  String get ankunft_ra7_katze => 'Katze kraulen';

  @override
  String get ankunft_ra8_lauschen => 'Lauschen';

  @override
  String get ankunft_ra8_decke => 'Decke hochziehen';

  @override
  String get ankunft_ra8_rudern => 'Rudern';

  @override
  String get ankunft_ra8_rand => 'Den Rand ansehen';

  @override
  String get ankunft_ra9_zuhoeren => 'Zuhören';

  @override
  String get ankunft_ra9_seil => 'Kahn heranziehen';

  @override
  String get ankunft_ra9_nachsehen => 'Nachsehen';

  @override
  String get ankunft_ra9_hin => 'Hingehen';

  @override
  String get ankunft_n2_lauschen => 'Auf ein Geräusch warten';

  @override
  String get ankunft_n2_schnarchen => 'Weiterschnarchen';

  @override
  String get ankunft_n2_rubbeln => 'Stirn abreiben';

  @override
  String get ankunft_n2_sanduhr => 'Sanduhr umdrehen';

  @override
  String get ankunft_n3_kissen => 'Kissen aufschütteln';

  @override
  String get ankunft_n3_zaehlen => 'Nachzählen';

  @override
  String get ankunft_n3_hin => 'Zur Bordküche gehen';

  @override
  String get ankunft_n3_dampf => 'In den Dampf schauen';

  @override
  String get ankunft_n4_wischen => 'Teller wischen';

  @override
  String get ankunft_n4_ticken => 'Auf das Ticken hören';

  @override
  String get ankunft_n4_lupe => 'Lupe darüberschieben';

  @override
  String get ankunft_n5_lauschen => 'In den Gang horchen';

  @override
  String get ankunft_n5_klopfen => 'Anklopfen';

  @override
  String get ankunft_n5_gesundheit => 'Gesundheit sagen';

  @override
  String get ankunft_n5_kratzen => 'Tropfen abkratzen';

  @override
  String get ankunft_n6_herein => 'Hereinwinken';

  @override
  String get ankunft_n6_zeigen => 'Auf die Uhr zeigen';

  @override
  String get ankunft_n6_nicken => 'Nicken';

  @override
  String get ankunft_n6_gaehnen => 'Mitgähnen';

  @override
  String get ankunft_n7_nochmal => 'Noch einmal von vorn';

  @override
  String get ankunft_n7_sagen => 'Dem Spiegelbild sagen';

  @override
  String get ankunft_n7_taschen => 'Taschen ausleeren';

  @override
  String get ankunft_n7_schauen => 'Der Nächste, bitte';

  @override
  String get ankunft_n8_pfeifen => 'Pfeifen lassen';

  @override
  String get ankunft_n8_schleichen => 'Vorbeischleichen';

  @override
  String get ankunft_n8_zuklappen => 'Koffer zuklappen';

  @override
  String get ankunft_n8_niesen => 'Nicht niesen';

  @override
  String get ankunft_n9_balkon => 'Zum Balkon hinaufsehen';

  @override
  String get ankunft_n9_fuehlen => 'Nachfühlen';

  @override
  String get ankunft_n9_zaehlen => 'Schritte zählen';

  @override
  String get ankunft_n9_niesen => 'Niesen';

  @override
  String get ankunft_s2_atmen => 'Durch die Nase atmen';

  @override
  String get ankunft_s2_reden => 'Weiter zuhören';

  @override
  String get ankunft_s2_anbieten => 'Kaffee hinüberschieben';

  @override
  String get ankunft_s2_winken => 'Zurückwinken';

  @override
  String get ankunft_s3_strich => 'Strich malen';

  @override
  String get ankunft_s3_hoeren => 'Diesmal zuhören';

  @override
  String get ankunft_s3_wuenschen => 'Etwas wünschen';

  @override
  String get ankunft_s3_schrank => 'Schrank öffnen';

  @override
  String get ankunft_s4_naeher => 'Näher heran';

  @override
  String get ankunft_s4_hundert => 'Hinzählen';

  @override
  String get ankunft_s4_druecken => 'Drücken';

  @override
  String get ankunft_s4_blinzeln => 'Blinzeln';

  @override
  String get ankunft_s5_nach => 'Dem Schatten nach';

  @override
  String get ankunft_s5_raeuspern => 'Räuspern';

  @override
  String get ankunft_s5_ohren => 'Ohren zuhalten';

  @override
  String get ankunft_s5_platz => 'Platz machen';

  @override
  String get ankunft_s6_band => 'Klebeband glattstreichen';

  @override
  String get ankunft_s6_boden => 'HIER SITZEN';

  @override
  String get ankunft_s6_messen => 'Nachmessen';

  @override
  String get ankunft_s6_leihen => 'Verleihen';

  @override
  String get ankunft_s6_hut => 'Hut ins Gesicht';

  @override
  String get ankunft_s7_verstecken => 'Verstecken';

  @override
  String get ankunft_s7_bringen => 'Tassen hineintragen';

  @override
  String get ankunft_s7_methode => 'Nach Lehrbuch';

  @override
  String get ankunft_s8_ruetteln => 'An der Tür rütteln';

  @override
  String get ankunft_s8_leise => 'Leise durchs Haus';

  @override
  String get ankunft_s8_lesen => 'Weiterlesen';

  @override
  String get ankunft_s9_tropfen => 'Tropfen fangen';

  @override
  String get ankunft_s9_antworten => 'Antworten';

  @override
  String get ankunft_s9_gehen => 'Die Straße entlang';

  @override
  String get ankunft_s9_klingeln => 'Klingeln';

  @override
  String get ankunft_s9_falk => 'AUSSCHNITTBÜRO FALK';

  @override
  String get ankunft_s9_detektei => 'DETEKTEI';

  @override
  String get ankunft_bp2_serviette => 'Serviette reichen';

  @override
  String get ankunft_bp2_zuhoeren => 'Zuhören';

  @override
  String get ankunft_bp2_lauschen => 'Auf den Wind hören';

  @override
  String get ankunft_bp2_haut => 'Kaffee anstupsen';

  @override
  String get ankunft_bp3_lied => 'Lied drücken';

  @override
  String get ankunft_bp3_kreis => 'Einkreisen';

  @override
  String get ankunft_bp3_zaehlen => 'Mitzählen';

  @override
  String get ankunft_bp4_waten => 'Hineinwaten';

  @override
  String get ankunft_bp4_anstupsen => 'Schwan anstupsen';

  @override
  String get ankunft_bp4_angeln => 'Tasche heranziehen';

  @override
  String get ankunft_bp5_abwarten => 'Abwarten';

  @override
  String get ankunft_bp5_hinsehen => 'Hinsehen';

  @override
  String get ankunft_bp5_abwinken => 'Abwinken';

  @override
  String get ankunft_bp6_hoch => 'Nach oben sehen';

  @override
  String get ankunft_bp6_warten => 'Warten';

  @override
  String get ankunft_bp6_nagel => 'Nagel treffen';

  @override
  String get ankunft_bp7_reichen => 'Tasse reichen';

  @override
  String get ankunft_bp7_wischen => 'Scheibe wischen';

  @override
  String get ankunft_bp7_schweigen => 'Schweigen';

  @override
  String get ankunft_bp8_fenster => 'Fenster öffnen';

  @override
  String get ankunft_bp8_taste => 'e drücken';

  @override
  String get ankunft_bp8_oeffnen => 'Tür öffnen';

  @override
  String get ankunft_bp9_gruessen => 'Pelikan grüßen';

  @override
  String get ankunft_bp9_zusehen => 'Zusehen';

  @override
  String get ankunft_bp9_nachlesen => 'Nachlesen';

  @override
  String get ankunft_sk2_blinzeln => 'Blinzeln';

  @override
  String get ankunft_sk2_erinnern => 'Erinnern';

  @override
  String get ankunft_sk2_schimpfen => 'Ausschimpfen lassen';

  @override
  String get ankunft_sk2_reinhoeren => 'Reinhören';

  @override
  String get ankunft_sk3_tee => 'Tee verteilen';

  @override
  String get ankunft_sk3_vorbei => 'Vorbeischauen';

  @override
  String get ankunft_sk3_hinsehen => 'Zurücklächeln';

  @override
  String get ankunft_sk4_loeffeln => 'Löffeln';

  @override
  String get ankunft_sk4_anbieten => 'Löffel anbieten';

  @override
  String get ankunft_sk4_kamin => 'Zum Kamin gehen';

  @override
  String get ankunft_sk5_haube => 'Haube heben';

  @override
  String get ankunft_sk5_stuhl => 'Stühle rücken';

  @override
  String get ankunft_sk5_aushalten => 'Stille aushalten';

  @override
  String get ankunft_sk6_ansehen => 'Genau hinsehen';

  @override
  String get ankunft_sk6_riechen => 'Daran riechen';

  @override
  String get ankunft_sk6_mitgehen => 'Mitgehen';

  @override
  String get ankunft_sk6_nicken => 'Nicken';

  @override
  String get ankunft_sk7_gaehnen => 'Gähnen';

  @override
  String get ankunft_sk7_winken => 'Winken';

  @override
  String get ankunft_sk7_lauschen => 'Lauschen';

  @override
  String get ankunft_sk8_zuhoeren => 'Zuhören';

  @override
  String get ankunft_sk8_bericht => 'Bericht herausziehen';

  @override
  String get ankunft_sk8_anlegen => 'Andere Hälfte anlegen';

  @override
  String get ankunft_sk8_rand => 'Rand entlangfahren';

  @override
  String get ankunft_sk9_durchatmen => 'Durchatmen';

  @override
  String get ankunft_sk9_mitlesen => 'Mitlesen';

  @override
  String get ankunft_sk9_naeher => 'Näher treten';

  @override
  String get ankunft_sk9_nehmen => 'Handy nehmen';

  @override
  String get ankunft_gw2_streichen => 'Durchstreichen';

  @override
  String get ankunft_gw2_uhr => 'Auf die Uhr schauen';

  @override
  String get ankunft_gw2_soufflieren => 'Soufflieren';

  @override
  String get ankunft_gw2_anstossen => 'Anstoßen';

  @override
  String get ankunft_gw3_nachlegen => 'Holz nachlegen';

  @override
  String get ankunft_gw3_stellen => 'Auf fünfzehn stellen';

  @override
  String get ankunft_gw3_naeher => 'Näher kommen';

  @override
  String get ankunft_gw4_nachfragen => 'Nachfragen';

  @override
  String get ankunft_gw4_still => 'Still sein';

  @override
  String get ankunft_gw4_nachsehen => 'Ihm nachsehen';

  @override
  String get ankunft_gw4_mitreden => 'Mitreden';

  @override
  String get ankunft_gw5_leuchten => 'Hinleuchten';

  @override
  String get ankunft_gw5_weiter => 'Dem Gedanken folgen';

  @override
  String get ankunft_gw5_hinunter => 'Nach unten sehen';

  @override
  String get ankunft_gw5_hinsehen => 'Hinsehen';

  @override
  String get ankunft_gw6_zudecken => 'Zudecken';

  @override
  String get ankunft_gw6_drehen => 'Stiefel drehen';

  @override
  String get ankunft_gw6_ausrollen => 'Ausrollen';

  @override
  String get ankunft_gw6_umblaettern => 'Umblättern';

  @override
  String get ankunft_gw7_aufwachen => 'Aufwachen';

  @override
  String get ankunft_gw7_reiben => 'Hände reiben';

  @override
  String get ankunft_gw7_schleichen => 'Hinschleichen';

  @override
  String get ankunft_gw7_zaehlen => 'Schuhe zählen';

  @override
  String get ankunft_gw8_spuren => 'Spuren zählen';

  @override
  String get ankunft_gw8_pruefen => 'Nachprüfen';

  @override
  String get ankunft_gw8_licht => 'Gegen das Licht halten';

  @override
  String get ankunft_gw8_vorbei => 'Noch einmal vorbeigehen';

  @override
  String get ankunft_gw9_licht => 'Dem Licht folgen';

  @override
  String get ankunft_gw9_wecken => 'Wecken';

  @override
  String get ankunft_gw9_kabel => 'Dem Kabel folgen';

  @override
  String get ankunft_gw9_melden => 'Hand heben';

  @override
  String get ein_titel => 'Einbruch rückwärts';

  @override
  String get ein_unter =>
      'Oma Dietrich war Einbrecherin. Jetzt will sie alles zurückgeben, und ihr zwei seid ihre Beine.';

  @override
  String get ein_text =>
      'Jeder sieht etwas anderes: Du hältst die Lampe, ich sehe die Murmeln. Redet miteinander, aber leise, da schläft jemand.';

  @override
  String get ein_hin => 'Handschuhe an';

  @override
  String get ein_1 =>
      'Jede Nacht bringt ihr etwas zurück, das Oma einmal genommen hat. In jedem Zimmer wartet eine Aufgabe für zwei.';

  @override
  String get ein_2 =>
      'Du siehst nur die eine Hälfte, am anderen Ende der Leitung sieht man die andere. Ruft euch zu, was ihr seht.';

  @override
  String get ein_3 =>
      'Zu viel Lärm, und jemand sitzt aufrecht im Bett. Dann hilft nur eine gute Antwort.';

  @override
  String ein_zimmer_von(int n, int alle) {
    return 'Zimmer $n von $alle';
  }

  @override
  String get ein_hilfe => 'Oma macht das (kostet einen Stern)';

  @override
  String ein_pause_bei(String name) {
    return '$name macht kurz Pause.';
  }

  @override
  String get ein_wache_text =>
      'Du sitzt am Bett und summst. Schließt sich der Ring um den Mond, dann tippe. Drei Töne nacheinander, und das Haus wird ruhiger.';

  @override
  String get ein_wache => 'Du sitzt am Bett';

  @override
  String get ein_heim => 'Nach Hause';

  @override
  String ein_laerm(int n, int alle) {
    return 'Lärm: $n von $alle';
  }

  @override
  String get ein_wach => 'Da ist jemand aufgewacht!';

  @override
  String get ein_naechte => 'Omas zwölf Nächte';

  @override
  String ein_naechte_text(int n, int alle) {
    return '$n von $alle Dingen sind zurück.';
  }

  @override
  String get ein_erste => 'Oma zuhören';

  @override
  String ein_naechste(String titel) {
    return 'Weiter: $titel';
  }

  @override
  String get ein_mitten => 'Zurück ins Haus';

  @override
  String ein_mitten_text(String titel, int n) {
    return '$titel: Ihr steht noch vor Zimmer $n.';
  }

  @override
  String get ein_mit_oma => 'Allein, mit Oma am Funkgerät';

  @override
  String get ein_mit_oma_text =>
      'Du bist im Haus, und sie übernimmt immer die andere Hälfte.';

  @override
  String get ein_zu_zweit => 'Zu zweit, jeder am eigenen Gerät';

  @override
  String get ein_zu_zweit_text =>
      'Ein Code genügt. Auch zu dritt oder zu viert: Wer gerade nicht im Zimmer ist, summt am Bett.';

  @override
  String get ein_tag => 'Omas Auftrag für heute';

  @override
  String get ein_tag_text =>
      'Eine Kleinigkeit, vier Zimmer. Für alle dieselbe.';

  @override
  String get ein_tag_fertig => 'Für heute ist alles zurück.';

  @override
  String get ein_tag_schein =>
      'Eine Kleinigkeit muss zurück, und niemand darf aufwachen.';

  @override
  String get ein_frei => 'Einfach einsteigen';

  @override
  String get ein_frei_text => 'Ein anderes Haus, jedes Mal.';

  @override
  String get ein_uebung => 'Omas Keller';

  @override
  String ein_uebung_text(int n, int alle) {
    return 'Jede Aufgabe einzeln üben. $n von $alle kennst du schon.';
  }

  @override
  String get ein_wie_schwer => 'Wie schwer?';

  @override
  String get ein_stufe_0 => 'Gemütlich';

  @override
  String get ein_stufe_1 => 'Munter';

  @override
  String get ein_stufe_2 => 'Knifflig';

  @override
  String get ein_stufe_3 => 'Für Meisterdiebe';

  @override
  String get ein_bereit => 'Bereit';

  @override
  String ein_wartet(String wer) {
    return 'Gleich geht es los. Es fehlt noch: $wer';
  }

  @override
  String get ein_tuer => 'Hinein';

  @override
  String get ein_du => 'Das machst du';

  @override
  String ein_andere(String name) {
    return '$name macht den Rest.';
  }

  @override
  String ein_zusammen(String a, String b) {
    return 'Im Zimmer: $a und $b';
  }

  @override
  String get ein_morgen => 'Am nächsten Morgen';

  @override
  String get ein_still => 'Niemand ist aufgewacht.';

  @override
  String ein_geweckt(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Mal saß jemand aufrecht im Bett.',
      two: 'Zweimal saß jemand aufrecht im Bett.',
      one: 'Einmal saß jemand aufrecht im Bett.',
    );
    return '$_temp0';
  }

  @override
  String ein_geholfen(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Mal hat Oma ausgeholfen.',
      two: 'Zweimal hat Oma ausgeholfen.',
      one: 'Einmal hat Oma ausgeholfen.',
    );
    return '$_temp0';
  }

  @override
  String get ein_warum => 'Warum sie es genommen hat';

  @override
  String get ein_album => 'Omas Fotoalbum';

  @override
  String ein_album_text(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Auf $n von zwölf Fotos hast du ihn entdeckt.',
      zero:
          'Zwölf Fotos. Schau genau hin, es steht mehr darauf, als Oma zugibt.',
    );
    return '$_temp0';
  }

  @override
  String get ein_foto_tipp => 'Tipp auf das Foto, wenn dir jemand auffällt.';

  @override
  String get ein_foto_beschreibung =>
      'Ein altes Foto. Hinten steht ein Mann mit dem Rücken zur Kamera.';

  @override
  String get ein_foto_suchen => 'Den Mann im Hintergrund ansehen';

  @override
  String get ein_noch_zu =>
      'Dieses Foto klebt noch fest. Erst muss das Ding zurück.';

  @override
  String get ein_nochmal => 'Noch einmal';

  @override
  String get ein_neues_haus => 'Ein anderes Haus';

  @override
  String get ein_wahl_nacht => 'Was bringt ihr zurück?';

  @override
  String get ein_ruht => 'Alle halten den Atem an';

  @override
  String ein_ruht_text(String wer) {
    return '$wer ist gerade nicht da. Sobald ihr wieder vollzählig seid, geht es an derselben Stelle weiter.';
  }

  @override
  String get ein_laeuft =>
      'Die anderen sind schon im Haus. Beim nächsten Einbruch bist du dabei.';

  @override
  String ein_zurueck(String ding) {
    return 'Zurück ist: $ding';
  }

  @override
  String get ein_blatt => 'Rätselhafte Rückgabe';

  @override
  String get ein_ende_titel => 'Alles ist zurück';

  @override
  String get ein_schild => 'Oma Dietrich';

  @override
  String get abzeichen_rueckgabe => 'Alles zurück';

  @override
  String get abzeichen_rueckgabe_text =>
      'Bring alle zwölf Dinge zurück, die Oma Dietrich genommen hat.';

  @override
  String get abzeichen_sockenleise => 'Auf Socken';

  @override
  String get abzeichen_sockenleise_text =>
      'Bring zehnmal etwas zurück, ohne dass jemand aufwacht.';

  @override
  String get abzeichen_ruecken => 'Ein bekannter Rücken';

  @override
  String get abzeichen_ruecken_text =>
      'Entdecke auf allen zwölf Fotos in Omas Album denselben Mann.';

  @override
  String get ein_zeile =>
      'Großmutter Dietrich war einmal Einbrecherin. Jetzt will sie alles zurückgeben, nachts und auf Socken. Du siehst die eine Hälfte des Zimmers, am Funkgerät sieht man die andere.';

  @override
  String get ein_marke => 'Zu zweit, bis zu viert oder allein mit Oma';

  @override
  String ein_plakat_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n von zwölf Dingen sind zurück',
      one: 'Ein Ding ist zurück',
    );
    return '$_temp0';
  }

  @override
  String get ankunft_af2_klopfen => 'Klopfen';

  @override
  String get ankunft_af2_wiese => 'Hinübergehen';

  @override
  String get ankunft_af2_quietsch => 'quietsch';

  @override
  String get ankunft_af2_lauschen => 'Mitlauschen';

  @override
  String get ankunft_af2_abreissen => 'Jahre abreißen';

  @override
  String get ankunft_af2_warte => 'Warteliste';

  @override
  String get ankunft_af2_umdrehen => 'Umdrehen';

  @override
  String get ankunft_af3_tippen => 'Darauf tippen';

  @override
  String get ankunft_af3_wischen => 'Tinte verwischen';

  @override
  String get ankunft_af3_fragen => 'Liste durchgehen';

  @override
  String get ankunft_af3_nicken => 'Höflich nicken';

  @override
  String get ankunft_af3_zaehlen => 'Stühle zählen';

  @override
  String get ankunft_af4_zudrehen => 'Hahn zudrehen';

  @override
  String get ankunft_af4_lampen => 'Lampen anknipsen';

  @override
  String get ankunft_af4_hand => 'Hand halten';

  @override
  String get ankunft_af4_nachsehen => 'Hinterhersehen';

  @override
  String get ankunft_af5_dazu => 'Dazusetzen';

  @override
  String get ankunft_af5_wie => 'Wie bitte?';

  @override
  String get ankunft_af5_vergleichen => 'Vergleichen';

  @override
  String get ankunft_af5_stift => 'Stift annehmen';

  @override
  String get ankunft_af5_schreiben => 'Aufschreiben';

  @override
  String get ankunft_af6_horchen => 'Hinhören';

  @override
  String get ankunft_af6_blaettern => 'Blättern';

  @override
  String get ankunft_af6_pfeifen => 'Unschuldig pfeifen';

  @override
  String get ankunft_af6_standhalten => 'Dem Blick standhalten';

  @override
  String get ankunft_af6_nebeneinander => 'Nebeneinanderlegen';

  @override
  String get ankunft_af7_spatzen => 'Spatzen zusehen';

  @override
  String get ankunft_af7_butter => 'Butter weiterreichen';

  @override
  String get ankunft_af7_folgen => 'Ihrem Blick folgen';

  @override
  String get ankunft_af7_blatt => 'Ein Blatt anheben';

  @override
  String get ankunft_af8_hinaus => 'Hinausfahren';

  @override
  String get ankunft_af8_lupe => 'Lupe darüberführen';

  @override
  String get ankunft_af8_kante => 'Am Rand entlang';

  @override
  String get ankunft_af8_weg => 'Hineingehen';

  @override
  String get ankunft_af9_erinnern => 'Den Weg wissen';

  @override
  String get ankunft_af9_damals => 'Zurückdenken';

  @override
  String get ankunft_af9_leeren => 'In die Tasche greifen';

  @override
  String get ankunft_af9_zuknoepfen => 'Zuknöpfen';

  @override
  String get ankunft_sg2_festhalten => 'Festhalten';

  @override
  String get ankunft_sg2_auge => 'Ein Auge öffnen';

  @override
  String get ankunft_sg2_loslassen => 'Einen Finger lösen';

  @override
  String get ankunft_sg2_horchen => 'Hinhören';

  @override
  String get ankunft_sg2_aufstehen => 'Aufstehen';

  @override
  String get ankunft_sg3_schnuppern => 'Schnuppern';

  @override
  String get ankunft_sg3_wind => 'Nase in den Wind';

  @override
  String get ankunft_sg3_lampe => 'Lampe hochdrehen';

  @override
  String get ankunft_sg3_schliessen => 'Eins und eins';

  @override
  String get ankunft_sg4_zwinkern => 'Zurückzwinkern';

  @override
  String get ankunft_sg4_aufheben => 'Knopf für Knopf aufheben';

  @override
  String get ankunft_sg4_deckel => 'Deckel zudrücken';

  @override
  String get ankunft_sg4_mithelfen => 'Mit anpacken';

  @override
  String get ankunft_sg5_nachsehen => 'Hassan nachsehen';

  @override
  String get ankunft_sg5_glas => 'Glas hinhalten';

  @override
  String get ankunft_sg5_essen => 'Erst mal essen';

  @override
  String get ankunft_sg5_umdrehen => 'Umdrehen';

  @override
  String get ankunft_sg6_starren => 'Zurückstarren';

  @override
  String get ankunft_sg6_abgehen => 'Brot für Brot ansehen';

  @override
  String get ankunft_sg6_wind => 'Dem Wind folgen';

  @override
  String get ankunft_sg6_nase => 'Auch schnuppern';

  @override
  String get ankunft_sg7_auslaufen => 'Auslaufen lassen';

  @override
  String get ankunft_sg7_abziehen => 'Einen Streifen abziehen';

  @override
  String get ankunft_sg7_zusehen => 'Clara zusehen';

  @override
  String get ankunft_sg7_erinnern => 'Zurückdenken';

  @override
  String get ankunft_sg8_aufschlagen => 'Aufschlagen';

  @override
  String get ankunft_sg8_unterstreichen => 'Unterstreichen';

  @override
  String get ankunft_sg8_anzuenden => 'Lampe anzünden';

  @override
  String get ankunft_sg8_weiterlesen => 'Weiterlesen';

  @override
  String get ankunft_sg9_reiten => 'Weiterreiten';

  @override
  String get ankunft_sg9_summen => 'Mitsummen';

  @override
  String get ankunft_sg9_nicken => 'Nicken';

  @override
  String get ankunft_sg9_festhalten => 'Den Brief festhalten';

  @override
  String get ankunft_sg9_tragen => 'Weitertragen';

  @override
  String get ankunft_zb2_aufziehen => 'Das Tor aufziehen';

  @override
  String get ankunft_zb2_einrasten => 'Einrasten lassen';

  @override
  String get ankunft_zb2_nachsehen => 'Ihm nachsehen';

  @override
  String get ankunft_zb2_winken => 'Zurückwinken';

  @override
  String get ankunft_zb3_tassen => 'Tasse abstellen';

  @override
  String get ankunft_zb3_plaudern => 'Weiterplaudern';

  @override
  String get ankunft_zb3_licht => 'Ins Licht halten';

  @override
  String get ankunft_zb3_weitergehen => 'Zur nächsten Tür';

  @override
  String get ankunft_zb3_verzeihung => 'Verzeihung, Herr Igel.';

  @override
  String get ankunft_zb4_laeuten => 'Leise läuten';

  @override
  String get ankunft_zb4_ding => 'ding';

  @override
  String get ankunft_zb4_ansehen => 'Zurücksehen';

  @override
  String get ankunft_zb4_vorstellen => 'Sich das vorstellen';

  @override
  String get ankunft_zb4_ausstrecken => 'Die Hand ausstrecken';

  @override
  String get ankunft_zb5_runde => 'Die Runde anfangen';

  @override
  String get ankunft_zb5_hinaussehen => 'Hinaussehen';

  @override
  String get ankunft_zb5_anzuenden => 'Laterne anzünden';

  @override
  String get ankunft_zb5_mitgehen => 'Mitgehen';

  @override
  String get ankunft_zb6_warten => 'Warten';

  @override
  String get ankunft_zb6_eintauchen => 'Feder eintauchen';

  @override
  String get ankunft_zb6_hinhoeren => 'Genauer hinhören';

  @override
  String get ankunft_zb6_tick => 'tick';

  @override
  String get ankunft_zb6_tack => 'tack';

  @override
  String get ankunft_zb6_abwarten => 'Ihn denken lassen';

  @override
  String get ankunft_zb7_pst => 'Psst';

  @override
  String get ankunft_zb7_pssst => 'psst';

  @override
  String get ankunft_zb7_waermen => 'Warm werden lassen';

  @override
  String get ankunft_zb7_anheben => 'Die Ecke anheben';

  @override
  String get ankunft_zb8_zaehlen => 'Zählen';

  @override
  String get ankunft_zb8_nachschenken => 'Nachschenken';

  @override
  String get ankunft_zb8_licht => 'Kerzen anzünden';

  @override
  String get ankunft_zb8_bleiben => 'Die bleiben.';

  @override
  String get ankunft_zb8_nocheine => 'Gäbe es noch eine?';

  @override
  String get ankunft_zb9_aufmachen => 'Aufmachen';

  @override
  String get ankunft_zb9_telegramm => 'TELEGRAMM';

  @override
  String get ankunft_zb9_weiterlesen => 'Weiterlesen';

  @override
  String get ankunft_zb9_postamt => 'POSTAMT';

  @override
  String get ankunft_zb9_extra => 'Kostet das extra?';

  @override
  String get ankunft_zb9_antwort => 'Eine Antwort suchen';

  @override
  String get ankunft_zb9_also => 'Also …';

  @override
  String get ankunft_zb9_nun => 'Nun ja …';

  @override
  String get ankunft_zb9_tja => 'Tja …';

  @override
  String get ankunft_zb9_hinsehen => 'Hinsehen';

  @override
  String get haende_titel => 'Vier Hände';

  @override
  String get haende_spaeter => 'Später';

  @override
  String haende_neu(String ding) {
    return '$ding. Dafür braucht es vier Hände.';
  }

  @override
  String get haende_anpacken => 'Anpacken';

  @override
  String get haende_rufen => 'Die anderen rufen';

  @override
  String get haende_wartet =>
      'Dein Ruf ist draußen. Wer zuerst kommt, packt mit an.';

  @override
  String haende_ruft(String name, String ding) {
    return '$name braucht noch zwei Hände: $ding.';
  }

  @override
  String get haende_komme => 'Ich komme';

  @override
  String get haende_nicht => 'Gerade nicht';

  @override
  String haende_hilft(String name) {
    return 'Mit $name';
  }

  @override
  String haende_allein(String name) {
    return '$name steht zufällig in der Nähe und hat gerade nichts zu tun.';
  }

  @override
  String get haende_zusammen =>
      'Du kannst rufen, wer sonst noch hier unterwegs ist.';

  @override
  String get haende_keiner => 'Gerade ist sonst niemand in diesem Kapitel.';

  @override
  String haende_weg(String name) {
    return '$name ist gerade nicht mehr da. Ihr könnt es später noch einmal versuchen.';
  }

  @override
  String get haende_lassen => 'Den Rest überspringen';

  @override
  String get haende_rand => 'Am Rand des Dienstbuchs';

  @override
  String get haende_zu => 'Zuklappen';

  @override
  String get haende_frage => 'Was schreibt ihr darunter?';

  @override
  String get haende_frage_allein => 'Was schreibst du darunter?';

  @override
  String get haende_einig => 'Einigt euch, dann steht es da.';

  @override
  String get haende_verzeiht => 'Dafür drückt der Bericht einmal ein Auge zu.';

  @override
  String get haende_tut => 'hat gerade alle Hände voll zu tun';

  @override
  String get haende_sammlung => 'Randnotizen';

  @override
  String get haende_sammlung_text =>
      'Lenz schreibt mit Bleistift, Marlies himmelblau. Beide glaubten, das liest sonst niemand.';

  @override
  String get haende_leer =>
      'Noch steht nichts am Rand. In jedem Kapitel gibt es eine Stelle, an der man allein nicht weiterkommt. Dahinter wird es lesenswert.';

  @override
  String haende_zahl(int da, int alle) {
    return '$da von $alle gefunden';
  }

  @override
  String get haende_fehlt => 'Hier fehlt noch eine Notiz.';

  @override
  String get haende_deine => 'Darunter steht';

  @override
  String get abzeichen_haende => 'Vier Hände';

  @override
  String get abzeichen_haende_text =>
      'Finde in zehn Kapiteln, was nur zu zweit zu finden ist.';

  @override
  String get abzeichen_randnotiz => 'Bis an den Rand gelesen';

  @override
  String get abzeichen_randnotiz_text =>
      'Finde alle Notizen, die Lenz und Marlies an den Rand geschrieben haben.';

  @override
  String haende_besetzt(String a, String b) {
    return '$a und $b haben hier gerade alle Hände voll zu tun.';
  }

  @override
  String haende_geschafft(String a, String b) {
    return '$a und $b haben am Rand des Dienstbuchs etwas gefunden. Du kannst es im Archiv unter Randnotizen nachlesen.';
  }

  @override
  String get handgriff_zuzweit_auftrag => 'Bring zusammen, wer zusammengehört.';

  @override
  String get handgriff_zuzweit_anfang =>
      'Tipp die Leute an und schau, was sie den ganzen Tag machen.';

  @override
  String get handgriff_zuzweit_redet =>
      'Da stehen die beiden. Wer traut sich zuerst?';

  @override
  String get handgriff_zuzweit_gut =>
      'Na also. Die beiden hören gar nicht mehr auf.';

  @override
  String get handgriff_zuzweit_falsch1 =>
      'Beide loben das Wetter. Danach ist nichts mehr zu loben.';

  @override
  String get handgriff_zuzweit_falsch2 =>
      'Lange Stille. Jemand entdeckt die eigenen Schuhe.';

  @override
  String get handgriff_zuzweit_falsch3 => 'Sehr nett. Und sehr kurz.';

  @override
  String get handgriff_zuzweit_tipp =>
      'Die beiden, die gerade leuchten. Führ sie zueinander.';

  @override
  String get handgriff_ausprobieren_auftrag =>
      'Finde heraus, wofür die alten Dinge gut sind.';

  @override
  String get handgriff_ausprobieren_anfang =>
      'Was könnte helfen? Zieh etwas davon ins Bild.';

  @override
  String get handgriff_ausprobieren_hoch => 'Das passt. Jetzt zieh nach oben.';

  @override
  String get handgriff_ausprobieren_runter =>
      'Das passt. Jetzt schieb es nach unten hinein.';

  @override
  String get handgriff_ausprobieren_tippen => 'Das passt. Ein Schnipp genügt.';

  @override
  String get handgriff_ausprobieren_halten =>
      'Das passt. Jetzt halt es fest gedrückt.';

  @override
  String get handgriff_ausprobieren_reiben =>
      'Das passt. Jetzt hin und her, bis es gut ist.';

  @override
  String get handgriff_ausprobieren_falsch =>
      'Schön ausgedacht. Dafür war es nur nie gemacht.';

  @override
  String handgriff_ausprobieren_gut(String ding) {
    return 'Das ist es also: $ding.';
  }

  @override
  String get handgriff_treppenhaus_auftrag => 'Bring jedem, was ihm gehört.';

  @override
  String get handgriff_treppenhaus_anfang =>
      'Halt das Ohr an eine Tür. Oder schau unten durch den Briefschlitz.';

  @override
  String get handgriff_treppenhaus_weiter =>
      'Zieh das Nächste zu der Tür, hinter der jemand darauf wartet.';

  @override
  String get handgriff_treppenhaus_gut =>
      'Eine Hand nimmt es. Drinnen freut sich jemand.';

  @override
  String get handgriff_treppenhaus_falsch =>
      'Die Tür geht auf. Die Tür geht zu. Das war es nicht.';

  @override
  String get saal_mitspielen => 'Mitspielen';

  @override
  String get saal_kamera =>
      'Mit der Handykamera auf das Quadrat zielen oder den Code eingeben';

  @override
  String get saal_unter => 'Hier steht die Bühne. Eure Handys sind die Hände.';

  @override
  String get saal_niemand => 'Noch ist die erste Reihe leer.';

  @override
  String saal_stellt_ein(String name) {
    return '$name stellt am Handy alles ein und zieht dann den Vorhang auf.';
  }

  @override
  String get saal_weiter =>
      'Tippt alle einmal auf euer Handy, dann geht es weiter.';

  @override
  String get saal_vonuns_text =>
      'Tippt auf eurem Handy auf eine Person. Zwei Punkte, wenn die meisten so denken wie du.';

  @override
  String get saal_blick => 'Blick zur Bühne';

  @override
  String saal_platz(int platz) {
    return 'Platz $platz';
  }

  @override
  String saal_dazu(int punkte) {
    return '+$punkte';
  }

  @override
  String get saal_gleich => 'Gleich steht es auf der Bühne.';

  @override
  String saal_noch_leute(int fehlen) {
    String _temp0 = intl.Intl.pluralLogic(
      fehlen,
      locale: localeName,
      other: 'Noch $fehlen Leute fehlen, dann kann es losgehen.',
      one: 'Eine Person fehlt noch, dann kann es losgehen.',
    );
    return '$_temp0';
  }

  @override
  String saal_gesucht_fach(String name) {
    return '$name sucht am Handy eine Schublade aus. Alle anderen lesen ihre Vorschrift.';
  }

  @override
  String saal_gesucht_ohren(String name) {
    return 'Alle anderen sehen das Wort auf dem Handy und beschreiben es. $name spitzt die Ohren.';
  }

  @override
  String saal_gesucht_augen(String name) {
    return 'Alle anderen sehen das Wort auf dem Handy und spielen es vor. $name schaut genau hin.';
  }

  @override
  String get saal_erraten => 'erraten';

  @override
  String get saal_hotel_letzte =>
      'Alle Fragen sind gestellt. Sucht am Handy die richtige Erklärung aus.';

  @override
  String get saal_zeuge_bauen =>
      'Alle anderen setzen das Gesicht am Handy zusammen.';

  @override
  String get saal_geruecht_malen => 'Alle zeichnen';

  @override
  String get saal_geruecht_malen_text =>
      'Auf jedem Zettel steht ein anderer Satz. Schaut nicht bei den anderen.';

  @override
  String get saal_geruecht_raten => 'Alle raten';

  @override
  String get saal_geruecht_raten_text =>
      'Die Zettel sind eins weiter. Was ist auf der Zeichnung zu sehen?';

  @override
  String get saal_geruecht_wahl =>
      'Welche Zeichnung kommt auf die Titelseite? Stimmt am Handy ab.';

  @override
  String saal_wette_wunsch(String name) {
    return '$name sucht am Handy eine Schublade aus. Alle anderen dürfen sich etwas wünschen.';
  }

  @override
  String get saal_unruh_los => 'Der Schrank geht auf, wenn ihr redet';

  @override
  String get saal_unruh_wette => 'Zwei Schränke, zwei Mannschaften';

  @override
  String get saal_unruh_vorher =>
      'Eine Person sieht am Handy den Schrank, alle anderen das Handbuch. Tippt auf „Ich bin bereit“.';

  @override
  String get saal_unruh_redet =>
      'Beschreibt euch, was ihr seht. Den Bildschirm der anderen schaut ihr nicht an.';

  @override
  String saal_unruh_sieg(String mannschaft) {
    return '$mannschaft waren schneller';
  }

  @override
  String get saal_alibi_karten =>
      'Lest eure Karte am Handy. Eine Person hat das falsche Alibi. Verratet nichts.';

  @override
  String saal_alibi_antworte(String name) {
    return '$name antwortet laut. Alle anderen hören genau hin.';
  }

  @override
  String saal_alibi_macht(String name) {
    return '$name macht es vor. Alle anderen schauen genau hin.';
  }

  @override
  String get saal_alibi_strich =>
      'Ein einziger Strich am Handy, dann ist die nächste Person dran.';

  @override
  String get saal_alibi_stimmt =>
      'Wer erzählt Unsinn? Redet darüber und stimmt am Handy ab.';

  @override
  String get saal_titel => 'Große Bühne';

  @override
  String get saal_marke => 'Für den Fernseher und den PC';

  @override
  String get saal_worum =>
      'Ein großer Bildschirm zeigt das Spiel, eure Handys sind die Hände.';

  @override
  String get saal_1 =>
      'Öffne diese Seite auf dem Bildschirm, den alle sehen, und bau die Bühne auf.';

  @override
  String get saal_2 =>
      'Alle zielen mit der Handykamera auf das Quadrat. Eine Anmeldung braucht niemand.';

  @override
  String get saal_3 =>
      'Tippt am Handy auf ein Spiel, dann geht oben der Vorhang auf.';

  @override
  String saal_adresse(String adresse) {
    return 'Am Fernseher oder PC im Browser: $adresse';
  }

  @override
  String get saal_aufbauen => 'Bühne aufbauen';

  @override
  String get saal_dazukommen => 'Als Bühne zu einer Runde';

  @override
  String get saal_dazukommen_text =>
      'Jemand hat am Handy schon eine Runde offen? Dann gib hier den Code ein.';

  @override
  String get saal_schon =>
      'Dieses Gerät spielt schon in einer Runde mit. Eine Bühne spielt nicht, sie zeigt nur.';

  @override
  String get saal_zur_runde => 'Zurück zur Runde';

  @override
  String get saal_wuensche =>
      'Tippt am Handy auf ein Spiel, dann geht der Vorhang auf.';

  @override
  String saal_sucht(String name) {
    return '$name sucht am Handy aus, was gespielt wird.';
  }

  @override
  String get saal_nur_handys =>
      'Das spielt ihr ganz auf euren Handys. Danach geht es hier weiter.';

  @override
  String get saal_gast_text =>
      'Such dir ein Spiel aus. Auf der Bühne sehen alle, was du möchtest.';

  @override
  String get saal_vorhang_auf => 'Vorhang auf!';

  @override
  String get saal_klopft => 'Die Bühne klopft an';

  @override
  String get saal_klopft_text =>
      'Lasst sie am Handy herein, dann geht hier das Licht an.';

  @override
  String saal_dazuholen(String adresse) {
    return 'Mit Fernseher oder PC wird es größer: Öffne dort $adresse und gib den Code ein.';
  }

  @override
  String get saal_haengt => 'Die große Bühne ist mit dabei.';

  @override
  String saal_zeuge_schaut(String name) {
    return '$name schaut am Handy aus dem Fenster. Gleich hört ihr, wer dort saß.';
  }

  @override
  String get saal_zeile =>
      'Der Fernseher zeigt die Show, eure Handys spielen mit.';

  @override
  String get saal_zeigen => 'Auf den großen Bildschirm';

  @override
  String get saal_am_handy => 'Am Handy mitspielen';

  @override
  String get saal_handy_text =>
      'Dein Handy wird die Hand, nicht die Bühne. Öffne auf dem Fernseher oder am PC diese Adresse:';

  @override
  String get saal_doch_handy => 'Dieses Gerät ist die Bühne';

  @override
  String get saal_doch_handy_text =>
      'Das passt, wenn du seinen Bildschirm auf den Fernseher überträgst. Mitspielen kann es dann nicht.';

  @override
  String get kasse_saal =>
      'Ein Fernseher oder PC wird zur Bühne, ihr spielt am Handy.';

  @override
  String saal_vog_nacht(String name) {
    return '$name zieht heimlich am Handy weiter. Alle anderen raten schon einmal, wohin.';
  }

  @override
  String get saal_vog_tag =>
      'Beratet euch laut. Wer am Handy eine Stadt antippt, zeigt sie hier allen.';

  @override
  String saal_vog_fast(String stadt) {
    return 'Um ein Haar in $stadt!';
  }

  @override
  String get saal_gewonnen => 'Gewonnen!';

  @override
  String get saal_vog_verloren =>
      'Diesmal nicht. Oben läuft der ganze Weg noch einmal.';

  @override
  String get saal_vog_buch => 'Was man bisher weiß';

  @override
  String get saal_nicht_gewonnen => 'Diesmal nicht.';

  @override
  String saal_maul_rolle(String rolle) {
    return 'Du warst: $rolle.';
  }

  @override
  String get saal_maul_rollen =>
      'Schaut heimlich am Handy nach, wer ihr seid. Das alles gibt es heute Nacht:';

  @override
  String saal_maul_wahl(String name, int zahl) {
    return '$name sucht am Handy $zahl Leute aus. Redet mit: Hier seht ihr, an wen gerade gedacht wird.';
  }

  @override
  String get saal_maul_abst =>
      'Stimmt alle am Handy ab. Offen liegt es erst, wenn alle gewählt haben.';

  @override
  String get saal_maul_daumen => 'Hoch oder runter?';

  @override
  String get saal_maul_unterwegs =>
      'In jedem Umschlag steckt saubere Arbeit oder ein Patzer. Seht euch so lange die Gesichter an.';

  @override
  String saal_maul_umschlag(int da, int alle) {
    return '$da von $alle Umschlägen sind da';
  }

  @override
  String saal_maul_liest(String name) {
    return 'Nur $name sieht jetzt am Handy, was darauf steht. Fragt danach ruhig nach. Ob die Antwort stimmt, ist eine andere Frage.';
  }

  @override
  String saal_maul_anklage(int zahl) {
    return 'Redet darüber, dann wählt jeder am Handy $zahl Namen. Es zählt, wen die meisten nennen.';
  }

  @override
  String get saal_maul_lesen => 'Wer darf ihn ansehen?';

  @override
  String get vog_fertig_heute => 'Fertig für heute';

  @override
  String get umhoeren_titel => 'Hör dich um';

  @override
  String get umhoeren_zuhoeren => 'Zuhören';

  @override
  String umhoeren_stand(int gehoert, int gesamt) {
    return '$gehoert von $gesamt Gesprächen über die Nacht gehört';
  }

  @override
  String get umhoeren_nacheinander => 'Nacheinander anhören';

  @override
  String get umhoeren_selbst => 'Lieber selbst umhören';

  @override
  String get umhoeren_weiter => 'Weiter umhören';

  @override
  String get umhoeren_genug => 'Genug gehört';

  @override
  String get tipp_umhoeren_titel => 'Geh hin und hör zu';

  @override
  String get tipp_umhoeren =>
      'Überall stehen Leute zusammen. Wo es golden leuchtet, reden sie über die Nacht. Die kleinen Zeichen sind nur Geplauder. Sind zwei fertig, sucht sich jeder den Nächsten.';

  @override
  String get begruessen_titel => 'Sag allen Hallo';

  @override
  String get begruessen_hallo => 'Hallo sagen';

  @override
  String get begruessen_anfang =>
      'Geh hin, zu wem du magst. Wer dich sieht, winkt dir zu.';

  @override
  String begruessen_stand(int begruesst, int gesamt) {
    return '$begruesst von $gesamt kennst du schon';
  }

  @override
  String get begruessen_nacheinander => 'Nacheinander vorstellen lassen';

  @override
  String get begruessen_selbst => 'Lieber selbst begrüßen';

  @override
  String get begruessen_freut_mich => 'Freut mich';

  @override
  String get begruessen_zurueck => 'Willkommen! Schön, dass alle da sind.';

  @override
  String get anklage_selbst => 'Lieber selbst hingehen';

  @override
  String get anklage_nebeneinander => 'Alle nebeneinander ansehen';

  @override
  String get anklage_hingehen =>
      'Geh zu der Person, die es war. Du hast nur diesen einen Versuch.';

  @override
  String get haus_laedt_begruessen => 'Alle kommen nach und nach herein …';

  @override
  String get haus_laedt_umhoeren => 'Die Leute verteilen sich im Haus …';

  @override
  String get haus_laedt_anklage => 'Die vier treten vor …';

  @override
  String get saal_ohne_handys => 'Ohne Handys spielen';

  @override
  String get saal_tv_1 =>
      'Drück OK auf „Bühne aufbauen“. Dann erscheint hier ein Quadrat zum Scannen.';

  @override
  String get fernseher_abholen => 'Hol es dir aufs Handy';

  @override
  String get fernseher_abholen_text =>
      'Halt die Handykamera auf das Quadrat. Von dort kannst du es weiterschicken.';

  @override
  String get fernseher_qr => 'Quadrat zum Scannen mit dem Handy';

  @override
  String get taste_ok_halten => 'OK halten';

  @override
  String get welt_hilfe_laufen_fern =>
      'Lauf mit den Pfeilen auf der Fernbedienung.';

  @override
  String get buero_hilfe_fern =>
      'OK nimmt ein Möbel und stellt es ab. Halt OK gedrückt, dann geht es in die Schublade. Zurück führt wieder ins Zimmer.';

  @override
  String get saal_abbauen => 'Bühne abbauen?';

  @override
  String get saal_abbauen_alle => 'Dann ist auch auf den Handys Schluss.';

  @override
  String get saal_abbauen_weiter =>
      'Auf den Handys geht es ohne die Bühne weiter.';

  @override
  String get saal_abbauen_ja => 'Abbauen';

  @override
  String get saal_abbauen_nein => 'Stehen lassen';

  @override
  String get boule_hilfe_fern =>
      'Ziel mit den Pfeilen. Halt dann OK gedrückt und lass los, wenn der Ring klein und grün ist.';

  @override
  String halten_pad(String pfeil) {
    return 'Halte $pfeil gedrückt.';
  }

  @override
  String wischen_pad(String taste) {
    return 'Drück ein paar Mal $taste.';
  }

  @override
  String treffen_pad(String taste) {
    return 'Drück $taste, wenn das Licht in der Mitte ist.';
  }

  @override
  String get emp_titel => 'Großer Empfang';

  @override
  String get emp_unter =>
      'Es klingelt bei allen zugleich, und jeder dient am eigenen Handy.';

  @override
  String get emp_text =>
      'Alle bekommen im selben Augenblick dieselbe Aufgabe. Wer sie am schnellsten schafft, spielt jemandem einen Streich.';

  @override
  String get emp_hin => 'Zum Empfang';

  @override
  String get emp_1 =>
      'Es klingelt bei allen zugleich, und alle tun dasselbe. Jeder am eigenen Handy.';

  @override
  String get emp_2 =>
      'Geschafft gibt einen Punkt. Am schnellsten geschafft gibt noch einen dazu.';

  @override
  String get emp_3 =>
      'Wer am schnellsten war, macht jemandem die nächste Klingel schwerer.';

  @override
  String get emp_laenge => 'Wie viele Gänge?';

  @override
  String emp_kurz(int n) {
    return 'Kleiner Empfang, $n Klingeln';
  }

  @override
  String emp_lang(int n) {
    return 'Große Gesellschaft, $n Klingeln';
  }

  @override
  String get emp_streiche => 'Mit Streichen';

  @override
  String get emp_streiche_text =>
      'Kopfüber, im Dunkeln, mit Katze: Wer vorn liegt, darf gemein sein.';

  @override
  String get emp_gemaechlich_text =>
      'Nur auf diesem Gerät läuft alles langsamer. Verglichen wird trotzdem gerecht.';

  @override
  String get emp_los => 'Türen auf';

  @override
  String get emp_gang_0 => 'Der Gruß aus der Küche';

  @override
  String get emp_gang_1 => 'Die Vorspeise';

  @override
  String get emp_gang_2 => 'Die Suppe';

  @override
  String get emp_gang_3 => 'Der Fisch';

  @override
  String emp_gang_von(int n, int von) {
    return 'Gang $n von $von';
  }

  @override
  String emp_klingel_von(String gang, int n, int von) {
    return '$gang, $n von $von';
  }

  @override
  String get emp_waehle => 'Wo klingelt es gleich?';

  @override
  String emp_waehle_text(String gang) {
    return '$gang: Such das Zimmer aus, in dem alle dienen.';
  }

  @override
  String emp_waehlt(String name) {
    return '$name sucht das Zimmer aus';
  }

  @override
  String get emp_waehlt_text => 'Wer hinten liegt, darf wählen.';

  @override
  String get emp_waehlt_erst => 'Beim ersten Gang entscheidet das Los.';

  @override
  String get emp_haupt_text =>
      'Eine letzte lange Aufgabe für alle. Geschafft zählt sie dreifach.';

  @override
  String get emp_laeuft => 'Die anderen dienen noch';

  @override
  String get emp_geschafft => 'Geschafft!';

  @override
  String get emp_daneben => 'Daneben';

  @override
  String get emp_verpasst => 'Diese Klingel hast du verpasst';

  @override
  String get emp_plus_flink => 'Am schnellsten';

  @override
  String get emp_plus_standhaft => 'Dem Streich getrotzt';

  @override
  String get emp_plus_gelungen => 'Streich gelungen';

  @override
  String get emp_dein_streich => 'Du warst am schnellsten!';

  @override
  String get emp_dein_streich_text =>
      'Such einen Streich aus und tippe an, wen er treffen soll.';

  @override
  String emp_heckt(String name) {
    return '$name heckt etwas aus';
  }

  @override
  String get emp_heckt_text => 'Vielleicht trifft es dich.';

  @override
  String get emp_heckt_sicher => 'Dich trifft es diesmal nicht.';

  @override
  String get emp_heckt_saal => 'Wen trifft es?';

  @override
  String emp_streich_name(String was) {
    String _temp0 = intl.Intl.selectLogic(was, {
      'kopf': 'Kopfüber',
      'pudding': 'Wackelpudding',
      'puppe': 'Puppenstube',
      'dunkel': 'Licht aus',
      'katze': 'Die Katze',
      'konfetti': 'Konfetti',
      'eile': 'Eile',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String emp_trifft_dich(String was, String von) {
    String _temp0 = intl.Intl.selectLogic(was, {
      'kopf': '$von stellt dir das Haus auf den Kopf',
      'pudding': '$von serviert dir Wackelpudding',
      'puppe': '$von steckt dich in die Puppenstube',
      'dunkel': '$von macht dir das Licht aus',
      'katze': '$von schickt dir die Katze',
      'konfetti': '$von wirft dir Konfetti vor die Nase',
      'eile': '$von macht dir Beine',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String emp_trifft(String was, String von, String wen) {
    String _temp0 = intl.Intl.selectLogic(was, {
      'kopf': '$von stellt $wen das Haus auf den Kopf',
      'pudding': '$von serviert $wen Wackelpudding',
      'puppe': '$von steckt $wen in die Puppenstube',
      'dunkel': '$von macht $wen das Licht aus',
      'katze': '$von schickt $wen die Katze',
      'konfetti': '$von wirft $wen Konfetti vor die Nase',
      'eile': '$von macht $wen Beine',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get emp_ende_text => 'Alle sind satt, und niemand ist gefeuert.';

  @override
  String emp_ehre_flink(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n-mal am schnellsten',
      one: 'Einmal am schnellsten',
    );
    return '$_temp0';
  }

  @override
  String get emp_ehre_weste => 'Weiße Weste, kein einziger Fleck';

  @override
  String get emp_ehre_schelm => 'Die besten Streiche';

  @override
  String get emp_ehre_standhaft => 'Durch nichts aus der Ruhe zu bringen';

  @override
  String get emp_ruht_text =>
      'Der Empfang geht weiter, sobald wieder zwei Leute dienen.';

  @override
  String get emp_pause => 'Die anderen dienen weiter.';

  @override
  String get emp_ruf_haltung => 'Haltung!';

  @override
  String get emp_ruf_rache => 'Das gibt Rache!';

  @override
  String get abzeichen_empfang => 'Volles Haus';

  @override
  String get abzeichen_empfang_text => 'Dien bei drei großen Empfängen mit.';

  @override
  String get hand_titel => 'Der Fehdehandschuh';

  @override
  String hand_klingeln(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Klingeln',
      one: 'eine Klingel',
    );
    return '$_temp0';
  }

  @override
  String get hand_unter =>
      'Ein Duell in fünf kurzen Runden. Der Handschuh fliegt als Nachricht hin und her, jeder spielt, wann es passt.';

  @override
  String get hand_fordern => 'Zum Duell fordern';

  @override
  String get hand_niemand => 'Noch niemand';

  @override
  String get hand_1 =>
      'Du suchst eine Waffe aus und spielst eine kurze Runde. Weh tut keine davon.';

  @override
  String get hand_2 =>
      'Dann wirfst du den Handschuh. Er kommt als Link an, ohne Anmeldung.';

  @override
  String get hand_3 =>
      'Zurück kommt er mit einer Antwort und der nächsten Waffe. Wer drei Finger färbt, hat so gut wie gewonnen.';

  @override
  String get hand_einloesen => 'Handschuh aufheben';

  @override
  String get hand_einloesen_text =>
      'Hast du einen Link bekommen? Füge ihn hier ein.';

  @override
  String get hand_einfuegen => 'Einfügen';

  @override
  String get hand_kein_code => 'In diesem Text steckt kein Handschuh.';

  @override
  String get hand_club_neu =>
      'Zwölf Leute sind von dir beleidigt. Du hast keine Ahnung, warum.';

  @override
  String hand_club_text(int n, int von) {
    return '$n von $von Beleidigten besiegt';
  }

  @override
  String hand_club_offen(int n, int von) {
    return '$n von $von Sternen';
  }

  @override
  String get hand_rechnungen => 'Offene Rechnungen';

  @override
  String hand_bilanz(int a, int b) {
    return '$a zu $b';
  }

  @override
  String hand_bilanz_gegen(String name, int a, int b) {
    return 'Alle Duelle gegen $name: $a zu $b';
  }

  @override
  String get hand_kaputt => 'Dieser Handschuh hat ein Loch';

  @override
  String get hand_kaputt_text =>
      'Unterwegs ist ein Stück vom Link verloren gegangen. Lass ihn dir noch einmal schicken.';

  @override
  String get hand_neuer => 'Der Handschuh ist neuer als dein Spiel';

  @override
  String get hand_neuer_text =>
      'Aktualisiere das Spiel und öffne den Link noch einmal.';

  @override
  String hand_wirft(String name) {
    return '$name wirft dir den Fehdehandschuh hin';
  }

  @override
  String hand_wirft_zurueck(String name) {
    return 'Der Handschuh von $name ist wieder da';
  }

  @override
  String get hand_wirft_text =>
      'Fünf kurze Runden, fünf Finger. Wer mehr davon färbt, gewinnt.';

  @override
  String get hand_aufheben => 'Aufheben';

  @override
  String get hand_ansehen => 'Ansehen';

  @override
  String get hand_du_bist_dran => 'Du bist dran';

  @override
  String get hand_du_waehlst => 'Du bist dran';

  @override
  String get hand_du_waehlst_text => 'Such die nächste Waffe aus und leg vor.';

  @override
  String hand_vorgelegt(String name) {
    return '$name hat vorgelegt';
  }

  @override
  String hand_vorgelegt_text(String waffe) {
    return '$waffe ist an der Reihe. Das Ergebnis siehst du, sobald du selbst dran warst.';
  }

  @override
  String get hand_bereit => 'Der Handschuh will zurück';

  @override
  String get hand_bereit_text =>
      'Du hast gespielt. Jetzt musst du ihn nur noch werfen.';

  @override
  String get hand_unterwegs => 'Unterwegs';

  @override
  String get hand_unterwegs_text => 'Bisher hat ihn niemand aufgehoben.';

  @override
  String hand_wartet(String name) {
    return '$name ist dran';
  }

  @override
  String get hand_wartet_text =>
      'Sobald du eine Antwort bekommst, öffnest du den Link, und es geht hier weiter.';

  @override
  String get hand_bescheid => 'Bescheid geben';

  @override
  String get hand_revanche => 'Neues Duell';

  @override
  String get hand_nochmal => 'Noch einmal';

  @override
  String get hand_waffe => 'Waffe aussuchen';

  @override
  String get hand_antworten => 'Antworten';

  @override
  String get hand_werfen => 'Handschuh werfen';

  @override
  String get hand_erinnern => 'Noch einmal schicken';

  @override
  String get hand_wegwerfen => 'Duell vergessen';

  @override
  String hand_stand(int a, int b) {
    return '$a Finger zu $b';
  }

  @override
  String hand_gewonnen(int a, int b) {
    return 'Gewonnen, $a zu $b';
  }

  @override
  String hand_verloren(int a, int b) {
    return 'Verloren, $b zu $a';
  }

  @override
  String hand_remis(int a) {
    return 'Unentschieden, $a zu $a';
  }

  @override
  String hand_finger(int n) {
    return 'Finger $n von 5';
  }

  @override
  String get hand_koffer_text => 'Jede Waffe gibt es nur einmal im Duell.';

  @override
  String get hand_benutzt => 'schon benutzt';

  @override
  String get hand_kann => 'kann es gut';

  @override
  String get hand_schwach => 'mag das gar nicht';

  @override
  String get hand_schwach_text => 'Damit tut sich diese Person schwer.';

  @override
  String get hand_los => 'Zuschlagen';

  @override
  String get hand_aufgeben => 'Runde abgeben';

  @override
  String hand_gelegt(String name) {
    return '$name hat schon gespielt. Was dabei herauskam, bleibt geheim, bis du fertig bist.';
  }

  @override
  String get hand_letzter_versuch =>
      'Du hast die Runde schon einmal angefangen. Dieses Mal gilt es.';

  @override
  String get hand_zu_oft =>
      'Zweimal angefangen, zweimal weggelaufen. Diese Runde ist verloren.';

  @override
  String get hand_weg => 'weggelaufen';

  @override
  String get hand_verdeckt => 'noch geheim';

  @override
  String get hand_runde_du => 'Treffer für dich';

  @override
  String hand_runde_er(String name) {
    return 'Treffer für $name';
  }

  @override
  String get hand_runde_gleich => 'Gleich gut';

  @override
  String hand_vorlage(String name) {
    return 'Das muss $name erst einmal nachmachen.';
  }

  @override
  String get hand_vorlage_offen =>
      'Das muss dir erst einmal jemand nachmachen.';

  @override
  String get hand_weiter => 'Weiter';

  @override
  String get hand_ausgang => 'Zum Ergebnis';

  @override
  String get hand_wurf_neu => 'Wem wirfst du ihn hin?';

  @override
  String get hand_wurf_neu_text =>
      'Schick ihn einer Person oder gleich einer ganzen Gruppe. Wer ihn aufhebt, bekommt ein eigenes Duell mit dir.';

  @override
  String hand_wurf_zurueck(String name) {
    return 'Zurück zu $name';
  }

  @override
  String get hand_wurf_text => 'Schick ihn in dieselbe Unterhaltung.';

  @override
  String hand_wurf_ende(String name) {
    return '$name weiß noch nicht, wie es ausging.';
  }

  @override
  String get hand_wisch => 'Wisch ihn nach oben';

  @override
  String get hand_qr => 'QR-Code zeigen';

  @override
  String get hand_qr_zu => 'QR-Code weglegen';

  @override
  String get hand_qr_text =>
      'Für alle, die danebensitzen: Kamera drauf, und der Handschuh wechselt die Hand.';

  @override
  String get hand_spitze => 'Dazu sagst du:';

  @override
  String get hand_andere => 'Andere';

  @override
  String hand_post_neu(String name, String spitze) {
    return 'Klatsch! $name wirft dir den Fehdehandschuh hin. $spitze Fünf kurze Runden, du kannst sofort spielen:';
  }

  @override
  String hand_post_zurueck(String name, String spitze) {
    return 'Klatsch! $name hat geantwortet, und du bist wieder dran. $spitze';
  }

  @override
  String hand_post_ende(String a, String b, int x, int y, String spitze) {
    return 'Das Duell ist entschieden: $a gegen $b, $x zu $y. $spitze';
  }

  @override
  String hand_briefe(int n, int von) {
    return 'Brief $n von $von';
  }

  @override
  String hand_brief_an(String name) {
    return 'Brief an $name';
  }

  @override
  String get hand_brief_ansehen => 'Den Brief ansehen';

  @override
  String get hand_beweise => 'Was an den Briefen auffällt';

  @override
  String get hand_wer_wars => 'Wer hat sie geschrieben?';

  @override
  String get hand_naechster => 'Der nächste Handschuh';

  @override
  String get hand_wartet_draussen => 'Wartet noch vor der Tür';

  @override
  String get hand_wartet_draussen_text =>
      'Kommt dran, sobald der Platz frei ist.';

  @override
  String get hand_planche => 'Auf die Planche';

  @override
  String get hand_weiterfechten => 'Weiterfechten';

  @override
  String get hand_neu_anfangen => 'Duell abbrechen';

  @override
  String hand_laeuft(int a, int b) {
    return 'Das Duell läuft noch, es steht $a zu $b.';
  }

  @override
  String get hand_staerke => 'Wie ernst soll es werden?';

  @override
  String get hand_staerke_1 => 'Beleidigt';

  @override
  String get hand_staerke_2 => 'Empört';

  @override
  String get hand_staerke_3 => 'Außer sich';

  @override
  String get hand_beschuldigen => 'Such dir jemanden aus';

  @override
  String hand_beschuldigen_wen(String name) {
    return '$name beschuldigen';
  }

  @override
  String get hand_letztes => 'Zum letzten Duell';

  @override
  String get hand_ende => 'Ein Paar für alle';

  @override
  String get hand_in_den_club => 'In den Club';

  @override
  String get hand_zeile =>
      'Wirf jemandem per Nachricht den Handschuh hin und ficht mit Tortenheber, Fliegenklatsche und Einmachglas. Allein wartet ein ganzer Club, der von dir beleidigt ist.';

  @override
  String get hand_marke => 'Zu zweit über jede Entfernung, oder allein';

  @override
  String get hand_hin => 'Klatsch';

  @override
  String hand_plakat_wartet(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Handschuhe warten',
      one: 'Ein Handschuh wartet',
    );
    return '$_temp0';
  }

  @override
  String hand_plakat_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Duelle',
      one: 'Ein Duell',
    );
    return '$_temp0';
  }

  @override
  String get hand_zum_club => 'Fechtclub';

  @override
  String get abzeichen_klatsch => 'Klatsch!';

  @override
  String get abzeichen_klatsch_text =>
      'Trag ein Duell mit einem echten Menschen bis zum Ende aus.';

  @override
  String get abzeichen_satisfaktion => 'Satisfaktion';

  @override
  String get abzeichen_satisfaktion_text =>
      'Besiege alle zwölf Mitglieder im Fechtclub Blauer Fleck.';

  @override
  String get hand_getroffen => 'Du bist getroffen';

  @override
  String hand_briefe_knopf(int n, int von) {
    return 'Die Briefe, $n von $von';
  }

  @override
  String hand_fremd_titel(String a, String b) {
    return '$a gegen $b';
  }

  @override
  String hand_fremd_sieg(String name, int a, int b) {
    return '$name gewinnt, $a zu $b';
  }

  @override
  String get hand_fremd_text =>
      'Hier fechten zwei andere. Du darfst zusehen oder selbst jemandem den Handschuh hinwerfen.';
}
