// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class LEn extends L {
  LEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Mordakte';

  @override
  String get appSubtitle => 'A co-operative whodunnit';

  @override
  String get appLoading => 'Loading case files …';

  @override
  String get common_back => 'Back';

  @override
  String get common_cancel => 'Cancel';

  @override
  String get common_ok => 'OK';

  @override
  String get common_save => 'Save';

  @override
  String get common_close => 'Close';

  @override
  String get common_locked => 'Locked';

  @override
  String get common_you => 'You';

  @override
  String common_unlock_at(String rank) {
    return 'from $rank';
  }

  @override
  String common_minutes(int n) {
    return '$n min';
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
    return 'Welcome back, $name.';
  }

  @override
  String get hub_cases => 'Case files';

  @override
  String get hub_cases_sub => 'Solo with AI partners';

  @override
  String get hub_online => 'Play online';

  @override
  String get hub_online_sub => 'With up to five friends';

  @override
  String get hub_party => 'Party evening: Spooks in the Castle Cellar';

  @override
  String get hub_party_sub =>
      'A mystery for 4 to 20 guests, one detective and, if you like, a narrator';

  @override
  String get hub_section_party => 'Party evenings';

  @override
  String get party_menu => 'Other evenings & cases';

  @override
  String get party_solo_spielweise => 'How would you like to play?';

  @override
  String get party_solo_party => 'Party on one device';

  @override
  String get party_solo_solo => 'Solo with bots';

  @override
  String get party_solo_einrichtung =>
      'You investigate alone. The guests speak and choose as bots; their secret role cards stay closed.';

  @override
  String get party_solo_rollen => 'Guests with a vote';

  @override
  String party_solo_rollen_anzahl(Object anzahl) {
    return '$anzahl bot roles';
  }

  @override
  String get party_solo_rollen_hinweis =>
      'These guests take the roles and choose in secret. Other guests come forward with what they know in public whenever it is needed.';

  @override
  String get party_solo_name => 'Your name as the detective';

  @override
  String get party_solo_name_feld => 'Name (optional)';

  @override
  String get party_solo_rollen_start =>
      'You investigate, the game plays the guests. Their dossiers stay closed. You will hear everything you need during the rounds.';

  @override
  String get party_solo_rollen_marke => 'Here tonight';

  @override
  String get party_solo_rollen_titel => 'Your guests';

  @override
  String get party_solo_rollen_weiter => 'To the opening';

  @override
  String get party_solo_gespraeche => 'Conversations with the guests';

  @override
  String get party_solo_gespraeche_hinweis =>
      'Listen to what is said in public before you investigate. Claims may be false. The speech bubbles stay in your notebook afterwards.';

  @override
  String party_solo_fortschritt(Object gesamt, Object nr) {
    return 'Conversation $nr of $gesamt';
  }

  @override
  String get party_solo_gehoert => 'On to the next conversation';

  @override
  String get party_solo_vorheriges => 'Previous conversation';

  @override
  String party_solo_fortschritt_mehrere(Object bis, Object gesamt, Object von) {
    return 'Conversations $von to $bis of $gesamt';
  }

  @override
  String get party_solo_gehoert_mehrere => 'On to the next conversations';

  @override
  String get party_solo_vorherige => 'Previous conversations';

  @override
  String get party_solo_fertig =>
      'You have heard every statement. Now you decide on the map.';

  @override
  String get party_solo_gruppenwahl =>
      'The guests have secretly decided whether to help you. Only the culprit can use this to harm you. You won\'t find out who chose what.';

  @override
  String get party_solo_notizen => 'Conversations you heard';

  @override
  String get hub_section_classic => 'Classic cases';

  @override
  String get hub_section_meta => 'Collection and profile';

  @override
  String get hub_party_keller => 'Spooks in the Castle Cellar';

  @override
  String get hub_party_keller_sub => 'Party on one device or solo with bots';

  @override
  String get hub_party_gewoelbe => 'Spooks in the Vault';

  @override
  String get hub_party_gewoelbe_sub =>
      'A murder mystery dinner at Schartenfels Castle · cast, character profiles, folders';

  @override
  String hub_online_rejoin(String code) {
    return 'Back to room $code';
  }

  @override
  String hud_room(String code) {
    return 'ROOM $code';
  }

  @override
  String toast_combo_known(String combo) {
    return 'You have already combined “$combo”.';
  }

  @override
  String get hub_collection => 'Collection';

  @override
  String get hub_profile => 'Profile';

  @override
  String hub_streak(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days in a row',
      one: '1 day in a row',
      zero: 'No streak',
    );
    return '$_temp0';
  }

  @override
  String get hub_daily_title => 'Case of the day';

  @override
  String get hub_daily_play => 'Investigate';

  @override
  String get hub_daily_done => 'Solved today';

  @override
  String hub_daily_bonus(int xp) {
    return '+$xp XP bonus';
  }

  @override
  String hub_rank_progress(int xp, int next) {
    return '$xp / $next XP';
  }

  @override
  String get hub_rank_max => 'Highest rank reached';

  @override
  String get hub_motto => 'Nobody leaves the house until the case is solved.';

  @override
  String get name_prompt_title => 'What is your name, detective?';

  @override
  String get name_prompt_text => 'From now on it will be on your badge.';

  @override
  String get name_prompt_hint => 'Your name';

  @override
  String get name_prompt_title_du => 'Who’s on the case?';

  @override
  String get name_prompt_text_du =>
      'Pick a face. Hat, coat and everything else can be changed later in your profile.';

  @override
  String get name_prompt_confirm => 'Let’s go';

  @override
  String get name_prompt_marke => 'Your first night';

  @override
  String name_prompt_gesicht(int nummer) {
    return 'Face $nummer';
  }

  @override
  String get name_edit => 'Change name';

  @override
  String get name_default => 'Detective';

  @override
  String get cases_title => 'Case files';

  @override
  String get cases_subtitle =>
      'Choose a case file. Your AI partners are waiting.';

  @override
  String case_file_no(String n) {
    return 'Case file no. $n';
  }

  @override
  String get case_difficulty => 'Difficulty';

  @override
  String case_endings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count endings discovered',
      one: '1 ending discovered',
      zero: 'No ending discovered yet',
    );
    return '$_temp0';
  }

  @override
  String get case_story_solved => 'Story solved';

  @override
  String get case_daily_badge => 'Today';

  @override
  String get case_start => 'Open case file';

  @override
  String get case_starting => 'Opening case file …';

  @override
  String get mode_story => 'Story';

  @override
  String get mode_story_desc => 'The original case, ideal for your first time.';

  @override
  String get mode_random => 'Random case';

  @override
  String get mode_random_desc => 'New culprit, new motive, new weapon.';

  @override
  String get mode_daily => 'Case of the day';

  @override
  String get mode_daily_desc => 'The same for everyone. Bonus XP today.';

  @override
  String get mode_daily_other => 'Today it\'s a different case file\'s turn.';

  @override
  String get online_title => 'Play online';

  @override
  String get online_create => 'Create a room';

  @override
  String get online_create_sub => 'You are the host and choose the case.';

  @override
  String get online_join => 'Join a room';

  @override
  String get online_join_sub => 'Enter the four-character code from your host.';

  @override
  String get online_join_button => 'Join';

  @override
  String get online_advanced => 'Advanced';

  @override
  String get online_server => 'Server address';

  @override
  String get online_server_reset => 'Default';

  @override
  String get online_connecting => 'Connecting …';

  @override
  String online_playing_as(String name) {
    return 'You are playing as $name';
  }

  @override
  String get error_room_not_found => 'There is no such room. Check the code.';

  @override
  String get error_room_full => 'The room is full.';

  @override
  String get error_game_running => 'A case is already under way in this room.';

  @override
  String get error_not_host => 'Only the host can do that.';

  @override
  String get error_too_far => 'Too far away.';

  @override
  String get error_inventory_full => 'Your pockets are full.';

  @override
  String get error_cooldown => 'Not ready again yet.';

  @override
  String get error_not_in_phase => 'You can\'t do that right now.';

  @override
  String get error_no_charges => 'No charges left tonight.';

  @override
  String get error_invalid => 'Invalid input.';

  @override
  String get error_connection => 'No connection to the server.';

  @override
  String get error_server_missing =>
      'The public game server hasn\'t been set up yet. Enter an approved server address under Advanced. You can play offline right away.';

  @override
  String get error_server_invalid =>
      'Please enter a public wss address with the path /ws. Local addresses and login details in the URL are not allowed.';

  @override
  String get error_unavailable => 'Online mode isn\'t available yet.';

  @override
  String get error_unknown => 'Something went wrong.';

  @override
  String get lobby_title => 'Briefing';

  @override
  String get lobby_room_code => 'Room code';

  @override
  String get lobby_copied => 'Code copied';

  @override
  String lobby_players(int count) {
    return 'Investigators ($count/6)';
  }

  @override
  String get lobby_bot => 'AI';

  @override
  String get lobby_host => 'Host';

  @override
  String get lobby_ready => 'Ready';

  @override
  String get lobby_waiting => 'Waiting';

  @override
  String get lobby_offline => 'Disconnected';

  @override
  String get lobby_loadout => 'Your equipment';

  @override
  String get lobby_class => 'Class';

  @override
  String get lobby_coat => 'Coat';

  @override
  String get lobby_hat => 'Hat';

  @override
  String get lobby_ability => 'Ability';

  @override
  String get lobby_passive => 'Passive';

  @override
  String get lobby_case => 'The case';

  @override
  String get lobby_scenario => 'Case file';

  @override
  String get lobby_mode => 'Mode';

  @override
  String get lobby_bots => 'AI partners';

  @override
  String get lobby_start => 'Begin investigation';

  @override
  String get lobby_set_ready => 'I\'m ready';

  @override
  String get lobby_unready => 'Not ready after all';

  @override
  String get lobby_wait_host => 'Waiting for the host …';

  @override
  String get lobby_pick_case => 'Choose a case file …';

  @override
  String get lobby_need_case =>
      'Choose a case file first, then the investigation can begin.';

  @override
  String get lobby_leave => 'Leave lobby';

  @override
  String get lobby_empty_slot => 'Free seat';

  @override
  String get class_forensic_name => 'Forensic scientist';

  @override
  String get class_forensic_ability =>
      'Eagle Eye: see hidden traces for 15 s and search faster.';

  @override
  String get class_forensic_passive => 'Lab analyses take half the time.';

  @override
  String get class_profiler_name => 'Profiler';

  @override
  String get class_profiler_ability =>
      'Keep Calm: focus for everyone nearby, cures panic.';

  @override
  String get class_profiler_passive => 'Spots lies during questioning.';

  @override
  String get class_excop_name => 'Ex-cop';

  @override
  String get class_excop_ability =>
      'Scare Off: the Shadow near you flees. Once per night.';

  @override
  String get class_excop_passive => 'Four hearts instead of three.';

  @override
  String get class_journalist_name => 'Journalist';

  @override
  String get class_journalist_ability =>
      'Sources: marks the location of an undiscovered clue.';

  @override
  String get class_journalist_passive => 'Can ask suspects about rumours.';

  @override
  String get class_medic_name => 'Medic';

  @override
  String get class_medic_ability =>
      'First Aid: +1 heart, cures injury and poison for the nearest detective.';

  @override
  String get class_medic_passive => 'Revives twice as fast.';

  @override
  String get ability_scan => 'Eagle Eye';

  @override
  String get ability_calm => 'Keep Calm';

  @override
  String get ability_scare => 'Scare Off';

  @override
  String get ability_sources => 'Sources';

  @override
  String get ability_firstaid => 'First Aid';

  @override
  String get hat_fedora => 'Fedora';

  @override
  String get hat_bowler => 'Bowler hat';

  @override
  String get hat_cap => 'Flat cap';

  @override
  String get hat_beret => 'Beret';

  @override
  String get hat_cloche => 'Cloche';

  @override
  String get hat_top => 'Top hat';

  @override
  String get hat_none => 'No hat';

  @override
  String coat_name(int n) {
    return 'Coat $n';
  }

  @override
  String get effect_caffeine => 'Caffeine';

  @override
  String get effect_caffeine_desc => 'You walk and search faster.';

  @override
  String get effect_teamgeist => 'Team spirit';

  @override
  String get effect_teamgeist_desc =>
      'In a group: faster searching, steady nerves, protection from the Shadow.';

  @override
  String get effect_adrenaline => 'Adrenaline';

  @override
  String get effect_adrenaline_desc => 'A short sprint. Get out of there!';

  @override
  String get effect_eagle_eye => 'Eagle Eye';

  @override
  String get effect_eagle_eye_desc =>
      'You see hidden traces and search faster.';

  @override
  String get effect_focused => 'Focused';

  @override
  String get effect_focused_desc =>
      'Your nerves recover quickly and you search faster.';

  @override
  String get effect_bright => 'Bright lamp';

  @override
  String get effect_bright_desc => 'Your lamp shines further.';

  @override
  String get effect_hidden => 'Hidden';

  @override
  String get effect_hidden_desc =>
      'Invisible to the Shadow, but you can\'t move.';

  @override
  String get effect_injured => 'Injured';

  @override
  String get effect_injured_desc => 'You are slower.';

  @override
  String get effect_panic => 'Panic';

  @override
  String get effect_panic_desc =>
      'Less light, slower searching. Stay with the others!';

  @override
  String get effect_poisoned => 'Poisoned';

  @override
  String get effect_poisoned_desc =>
      'You lose a heart every minute. An antidote helps.';

  @override
  String get effect_blinded => 'Blinded';

  @override
  String get effect_blinded_desc => 'You can hardly see a thing.';

  @override
  String get effect_suspicious => 'Suspicious';

  @override
  String get effect_suspicious_desc => 'Suspects refuse to talk to you.';

  @override
  String get effect_buff => 'Benefit';

  @override
  String get effect_debuff => 'Drawback';

  @override
  String get item_coffee => 'Coffee';

  @override
  String get item_coffee_desc => 'Caffeine: walk and search faster.';

  @override
  String get item_battery => 'Battery';

  @override
  String get item_battery_desc => 'Your lamp shines further.';

  @override
  String get item_salts => 'Smelling salts';

  @override
  String get item_salts_desc =>
      'Focus: steadies the nerves, drives away panic.';

  @override
  String get item_antidote => 'Antidote';

  @override
  String get item_antidote_desc => 'Cures poisoning.';

  @override
  String get item_medkit => 'First-aid kit';

  @override
  String get item_medkit_desc => '+1 heart, heals injuries.';

  @override
  String get item_flare => 'Flare';

  @override
  String get item_flare_desc => 'Drives away the Shadow near you.';

  @override
  String get quick_come_here => 'Come here!';

  @override
  String get quick_found_clue => 'I\'ve found something!';

  @override
  String get quick_help => 'Help!';

  @override
  String get quick_stay_together => 'Stay together!';

  @override
  String get quick_split_up => 'Let\'s split up.';

  @override
  String get quick_suspect => 'I have a suspicion.';

  @override
  String get quick_danger => 'Careful, danger!';

  @override
  String get quick_thanks => 'Thank you!';

  @override
  String get emote_wave => 'Wave';

  @override
  String get emote_shock => 'Shock';

  @override
  String get emote_think => 'Ponder';

  @override
  String get emote_laugh => 'Laugh';

  @override
  String get emote_scared => 'Fear';

  @override
  String get emote_thumbs => 'Thumbs up';

  @override
  String get award_spurensucher => 'Bloodhound';

  @override
  String get award_spurensucher_desc => 'Found the most clues.';

  @override
  String get award_lebensretter => 'Lifesaver';

  @override
  String get award_lebensretter_desc => 'Revived the most colleagues.';

  @override
  String get award_kombinierer => 'Connector';

  @override
  String get award_kombinierer_desc => 'Made the most deductions.';

  @override
  String get award_ueberlebender => 'Survivor';

  @override
  String get award_ueberlebender_desc => 'Never went down.';

  @override
  String get award_geist => 'Restless ghost';

  @override
  String get award_geist_desc => 'Kept investigating even as a ghost.';

  @override
  String get award_teamplayer => 'Team player';

  @override
  String get award_teamplayer_desc => 'Shared the most clues.';

  @override
  String get rank_0 => 'Trainee';

  @override
  String get rank_1 => 'Investigator';

  @override
  String get rank_2 => 'Sergeant';

  @override
  String get rank_3 => 'Inspector';

  @override
  String get rank_4 => 'Chief Inspector';

  @override
  String get rank_5 => 'Legend';

  @override
  String get phase_lobby => 'Lobby';

  @override
  String get phase_intro => 'Introduction';

  @override
  String get phase_investigation => 'Investigation';

  @override
  String get phase_council => 'Council';

  @override
  String get phase_night => 'Night';

  @override
  String get phase_accusation => 'Accusation';

  @override
  String get phase_ending => 'Conclusion';

  @override
  String hud_chapter(int n) {
    return 'Chapter $n/3';
  }

  @override
  String get hud_notebook => 'Notebook';

  @override
  String get hud_signals => 'Signals';

  @override
  String get hud_map => 'Map';

  @override
  String hud_map_ping(int left) {
    return 'Tap the map to mark a place ($left left).';
  }

  @override
  String get hud_map_no_ping => 'No more markers in this chapter.';

  @override
  String get hud_emotes => 'Gestures';

  @override
  String get hud_quick_chat => 'Quick chat';

  @override
  String get hud_nerves => 'Nerves';

  @override
  String get hud_ability_ready => 'Ready';

  @override
  String get hud_menu => 'Menu';

  @override
  String get hud_leave_title => 'Leave the case?';

  @override
  String get hud_leave_text => 'Your progress in this case will be lost.';

  @override
  String get hud_leave_confirm => 'Leave';

  @override
  String get hud_disconnected => 'Connection lost, reconnecting …';

  @override
  String get hud_inventory_empty => 'Empty slot';

  @override
  String toast_clue_found(String clue) {
    return 'Clue found: $clue';
  }

  @override
  String toast_hotspot_empty(String player) {
    return '$player got here first. There is nothing left.';
  }

  @override
  String toast_nothing_found(String place) {
    return 'Nothing found: $place';
  }

  @override
  String toast_clue_shared_me(String clue) {
    return 'Pinned to the evidence board: $clue';
  }

  @override
  String toast_clue_shared(String player, String clue) {
    return '$player shared a clue: $clue';
  }

  @override
  String toast_clue_evolved(String clue) {
    return 'New insight: $clue';
  }

  @override
  String toast_clue_lost(String clue) {
    return 'The Shadow has destroyed notes: $clue';
  }

  @override
  String toast_clue_lost_damaged(String clue) {
    return 'The Shadow has damaged $clue. Take it to the lab again.';
  }

  @override
  String toast_clue_lost_stolen(String clue) {
    return 'The Shadow has stolen $clue. The trail is still where you found it.';
  }

  @override
  String toast_clues_faded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count traces have faded.',
      one: 'One trace has faded.',
    );
    return '$_temp0';
  }

  @override
  String toast_combo(String combo) {
    return 'Deduction: $combo';
  }

  @override
  String get toast_combo_fail => 'Those don\'t fit together.';

  @override
  String toast_refused_silenced(String npc) {
    return '$npc doesn\'t want to talk to you.';
  }

  @override
  String toast_refused_dead(String npc) {
    return '$npc will never speak again.';
  }

  @override
  String toast_refused_busy(String npc) {
    return '$npc is talking to someone else.';
  }

  @override
  String get accuse_contradicted => 'Contradiction exposed';

  @override
  String toast_contradiction(String npc) {
    return 'Contradiction! $npc lied. Strength of evidence +1';
  }

  @override
  String toast_effect_on(String effect, String desc) {
    return '$effect: $desc';
  }

  @override
  String toast_effect_off(String effect) {
    return '$effect is wearing off.';
  }

  @override
  String get toast_attacked_me => 'You have been attacked!';

  @override
  String toast_attacked(String player) {
    return '$player has been attacked!';
  }

  @override
  String get toast_downed_me => 'You have been knocked down!';

  @override
  String toast_downed(String player) {
    return '$player is down. Help!';
  }

  @override
  String toast_revived(String by, String player) {
    return '$by has revived $player.';
  }

  @override
  String toast_revived_me(String by) {
    return '$by has saved you!';
  }

  @override
  String toast_died(String player) {
    return 'The Shadow has killed $player.';
  }

  @override
  String get toast_died_me => 'You have died … but you are not gone yet.';

  @override
  String toast_npc_killed(String npc) {
    return 'The Shadow has killed $npc.';
  }

  @override
  String get toast_repelled_group => 'Together you have driven off the Shadow!';

  @override
  String toast_repelled_scare(String player) {
    return '$player has scared off the Shadow!';
  }

  @override
  String get toast_repelled_flare => 'A flare! The Shadow flees.';

  @override
  String get toast_shadow_near => 'Something is very close …';

  @override
  String toast_lead_chosen(String lead) {
    return 'Lead chosen: $lead';
  }

  @override
  String toast_ping(String player) {
    return '$player has marked a place.';
  }

  @override
  String toast_signal(String player, String text) {
    return '$player: $text';
  }

  @override
  String toast_item_picked(String item) {
    return 'Picked up: $item';
  }

  @override
  String toast_item_used_me(String item) {
    return '$item used.';
  }

  @override
  String toast_item_used(String player, String item) {
    return '$player uses: $item';
  }

  @override
  String toast_ability_me(String ability) {
    return '$ability activated.';
  }

  @override
  String toast_ability(String player, String ability) {
    return '$player uses $ability.';
  }

  @override
  String toast_sources(String place) {
    return 'Source marked: $place';
  }

  @override
  String toast_lab_done(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Lab: $count clues analysed.',
      one: 'Lab: one clue analysed.',
      zero: 'Lab: nothing to analyse.',
    );
    return '$_temp0';
  }

  @override
  String get toast_hidden => 'You are hiding.';

  @override
  String get toast_unhidden => 'You leave your hiding place.';

  @override
  String toast_phase(String phase, int chapter) {
    return '$phase · Chapter $chapter';
  }

  @override
  String get intro_ready => 'Ready';

  @override
  String get intro_waiting => 'Waiting for the others …';

  @override
  String get intro_victim => 'The victim';

  @override
  String get intro_tap_to_skip => 'Tap to show the whole text at once';

  @override
  String get notebook_title => 'Notebook';

  @override
  String get notebook_mine => 'My clues';

  @override
  String get notebook_board => 'Evidence board';

  @override
  String get notebook_empty_mine =>
      'No clues yet. Search places and question suspects.';

  @override
  String get notebook_empty_board =>
      'The board is empty. Share clues so the whole team can see them.';

  @override
  String get notebook_share => 'Share';

  @override
  String get notebook_share_hint =>
      'Notes you haven\'t shared are at risk at night.';

  @override
  String get notebook_combine => 'Combine';

  @override
  String get notebook_combine_hint => 'Choose two clues that fit together.';

  @override
  String get notebook_combine_hint_second => 'And now the second clue.';

  @override
  String get notebook_deductions => 'Deductions';

  @override
  String get notebook_strength => 'Strength of evidence';

  @override
  String notebook_strength_hint(int solid, int perfect) {
    return 'Convicted from $solid, airtight from $perfect.';
  }

  @override
  String notebook_contradictions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count contradictions',
      one: '1 contradiction',
      zero: 'No contradictions',
    );
    return '$_temp0';
  }

  @override
  String get clue_kind_trait => 'Trait';

  @override
  String get clue_kind_motive => 'Motive';

  @override
  String get clue_kind_weapon => 'Murder weapon';

  @override
  String get clue_kind_alibi => 'Alibi';

  @override
  String get clue_kind_story => 'Note';

  @override
  String get clue_kind_sighting => 'Sighting';

  @override
  String get clue_kind_other => 'Clue';

  @override
  String get clue_pending_lab => 'Analyse in the lab';

  @override
  String clue_pending_time(int chapter) {
    return 'Result in chapter $chapter';
  }

  @override
  String get clue_sighting_title => 'Sighting';

  @override
  String clue_sighting(String trait, String value) {
    return 'Sighting: $trait: $value';
  }

  @override
  String clue_found_by(String player) {
    return 'found by $player';
  }

  @override
  String clue_shared_by(String player) {
    return 'shared by $player';
  }

  @override
  String get clue_unknown => 'An illegible note.';

  @override
  String get dialogue_topics => 'Question';

  @override
  String get ziel_durchsuchen => 'Search';

  @override
  String get ziel_analysieren => 'Analyse';

  @override
  String get ziel_verstecken => 'Hide';

  @override
  String get ziel_rauskommen => 'Come out';

  @override
  String get ziel_untersuchen => 'Examine';

  @override
  String get ziel_spur => 'Examine the trace';

  @override
  String get ziel_aufheben => 'Pick up';

  @override
  String get ziel_naechste_spur => 'To the nearest lead';

  @override
  String get ziel_zum_ziel => 'Go there';

  @override
  String get ziel_wiederbeleben => 'Revive';

  @override
  String get topic_alibi => 'Where were you at the time of the crime?';

  @override
  String get topic_victim => 'What do you know about the victim?';

  @override
  String get topic_observation => 'Did you notice anything?';

  @override
  String get topic_rumor => 'What are people saying?';

  @override
  String get topic_alibi_short => 'Alibi';

  @override
  String get topic_victim_short => 'Victim';

  @override
  String get topic_observation_short => 'Observation';

  @override
  String get topic_rumor_short => 'Rumours';

  @override
  String get dialogue_lie => 'Lie detected';

  @override
  String get dialogue_present => 'Present evidence';

  @override
  String get dialogue_present_title =>
      'Which piece of evidence do you present?';

  @override
  String get dialogue_present_empty => 'You have nothing to show yet.';

  @override
  String get dialogue_reaction_nervous => 'seems nervous';

  @override
  String get dialogue_reaction_annoyed => 'reacts irritably';

  @override
  String get dialogue_reaction_neutral => 'shows no reaction.';

  @override
  String get dialogue_heard => 'already heard';

  @override
  String get dialogue_heard_team => 'asked by the team';

  @override
  String dialogue_team_note(String name, String topics) {
    return 'Your team has already questioned $name ($topics). Ask for yourself to hear the answers.';
  }

  @override
  String dialogue_new_clue(String clue) {
    return 'New clue: $clue';
  }

  @override
  String get dialogue_profile => 'Profile';

  @override
  String dialogue_presented(String clue) {
    return 'You present: $clue';
  }

  @override
  String get council_title => 'Council';

  @override
  String get council_subtitle => 'Which lead will you follow next?';

  @override
  String get council_vote => 'Vote for this';

  @override
  String get council_your_vote => 'Your vote';

  @override
  String get council_no_leads => 'No open leads. Night will fall all the same.';

  @override
  String get council_chosen => 'Followed so far';

  @override
  String get council_from_combo => 'From a deduction';

  @override
  String get night_title => 'Night is falling';

  @override
  String get night_hint => 'Stay together. Light protects you.';

  @override
  String get downed_title => 'Knocked down';

  @override
  String get downed_text =>
      'A team member has to revive you before time runs out.';

  @override
  String get downed_help => 'Call for help';

  @override
  String downed_seconds(int s) {
    return '$s s';
  }

  @override
  String get ghost_title => 'You are a ghost';

  @override
  String get ghost_text =>
      'Find echo traces. Only you can see them. You have one ghostly ping.';

  @override
  String get accuse_title => 'The accusation';

  @override
  String get accuse_subtitle => 'Who did it, why and with what?';

  @override
  String get accuse_who => 'Culprit';

  @override
  String get accuse_why => 'Motive';

  @override
  String get accuse_how => 'Murder weapon';

  @override
  String get accuse_optional => 'optional, strengthens the verdict';

  @override
  String get accuse_submit => 'Make the accusation';

  @override
  String get accuse_update => 'Change the accusation';

  @override
  String get accuse_submitted =>
      'Your accusation is in. You can change it until the end.';

  @override
  String get accuse_pick_culprit => 'Choose a culprit first.';

  @override
  String get accuse_open_notebook => 'View the evidence';

  @override
  String get accuse_dead => 'dead';

  @override
  String get ending_case_closed => 'Case closed';

  @override
  String get ending_truth => 'The truth';

  @override
  String get ending_accusation => 'Your accusation';

  @override
  String get ending_resolution => 'The solution';

  @override
  String get ending_culprit => 'Culprit';

  @override
  String get ending_motive => 'Motive';

  @override
  String get ending_weapon => 'Weapon';

  @override
  String get ending_none => '–';

  @override
  String get ending_strength => 'Strength of evidence';

  @override
  String get ending_team => 'The team';

  @override
  String get ending_epilogue => 'Epilogue';

  @override
  String get ending_secret => 'Secret ending';

  @override
  String get ending_awards => 'Awards';

  @override
  String get ending_no_awards => 'No awards this time.';

  @override
  String get ending_xp => 'Experience';

  @override
  String ending_rank_up(String rank) {
    return 'Promotion: $rank!';
  }

  @override
  String get ending_unlocked => 'Unlocked';

  @override
  String get ending_achievement => 'Achievement earned';

  @override
  String get ending_new_ending => 'New ending discovered!';

  @override
  String get ending_known_ending => 'You already know this ending.';

  @override
  String ending_collection_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count endings in your collection',
      one: '1 ending in your collection',
    );
    return '$_temp0';
  }

  @override
  String get ending_new_case => 'New case';

  @override
  String get ending_hub => 'To the hub';

  @override
  String get ending_rematch => 'New case in this room';

  @override
  String get ending_rematch_title => 'Which case comes next?';

  @override
  String get ending_rematch_text =>
      'Everyone in the room carries on investigating together.';

  @override
  String get ending_wait_host => 'The host can start a new case in this room.';

  @override
  String ending_survivors(String names) {
    return 'Survivors: $names';
  }

  @override
  String get ending_daily_bonus => 'Case of the day';

  @override
  String get ending_streak => 'Streak';

  @override
  String get verdict_stamp_perfect => 'Airtight';

  @override
  String get verdict_stamp_solid => 'Solved';

  @override
  String get verdict_stamp_partial => 'Narrow';

  @override
  String get verdict_stamp_wrong => 'Miscarriage of justice';

  @override
  String get verdict_stamp_unsolved => 'Unsolved';

  @override
  String get team_all => 'Everyone survived';

  @override
  String get team_some => 'With losses';

  @override
  String get team_lone => 'One remained';

  @override
  String get team_none => 'Nobody survived';

  @override
  String get collection_title => 'Collection';

  @override
  String get collection_endings => 'Endings';

  @override
  String get collection_achievements => 'Achievements';

  @override
  String collection_discovered(int count) {
    return '$count discovered';
  }

  @override
  String get collection_no_endings =>
      'No ending discovered yet. Solve this case!';

  @override
  String get collection_grid => 'Verdict × team';

  @override
  String get collection_secret => 'Secret';

  @override
  String collection_achievements_count(int done, int total) {
    return '$done of $total earned';
  }

  @override
  String get profile_title => 'Profile';

  @override
  String get profile_record => 'Service record';

  @override
  String get profile_classes => 'Classes';

  @override
  String get profile_hats => 'Hats';

  @override
  String get profile_coats => 'Coats';

  @override
  String profile_next_rank(String rank) {
    return 'Next rank: $rank';
  }

  @override
  String get stat_cases => 'Cases';

  @override
  String get stat_solved => 'Solved';

  @override
  String get stat_perfect => 'Airtight';

  @override
  String get stat_revives => 'Rescues';

  @override
  String get stat_combos => 'Combinations';

  @override
  String get stat_best_streak => 'Best streak';

  @override
  String get stat_abende => 'Evenings';

  @override
  String get stat_akten => 'Cases';

  @override
  String get stat_enden => 'Endings';

  @override
  String get stat_karten => 'Cards';

  @override
  String get ach_geloest3 => 'Three for three';

  @override
  String get ach_geloest3_desc => 'Accuse the right person on three evenings.';

  @override
  String get ach_justizirrtum => 'Even inspectors make mistakes';

  @override
  String get ach_justizirrtum_desc => 'Accuse the wrong person.';

  @override
  String get ach_abstecher => 'Worth the detour';

  @override
  String get ach_abstecher_desc => 'Bring something back from a side trip.';

  @override
  String get ach_solo => 'Lone wolf';

  @override
  String get ach_solo_desc => 'Finish an evening all on your own.';

  @override
  String get ach_lang => 'Long night';

  @override
  String get ach_lang_desc => 'Play a long evening to the very end.';

  @override
  String get ach_alle_enden => 'Every ending once';

  @override
  String get ach_alle_enden_desc => 'Reach all four endings in one case.';

  @override
  String get ach_karten25 => 'Bulging album';

  @override
  String get ach_karten25_desc => 'Collect 25 different cards.';

  @override
  String get ach_abende10 => 'Regular customer';

  @override
  String get ach_abende10_desc => 'Finish ten evenings.';

  @override
  String get ach_first_case => 'First file';

  @override
  String get ach_first_case_desc => 'Finish your first case.';

  @override
  String get ach_perfect => 'Airtight';

  @override
  String get ach_perfect_desc => 'Reach a perfect verdict.';

  @override
  String get ach_all_survived => 'Nobody left behind';

  @override
  String get ach_all_survived_desc => 'All investigators survive a case.';

  @override
  String get ach_revive3 => 'Guardian angel';

  @override
  String get ach_revive3_desc => 'Revive three colleagues in total.';

  @override
  String get ach_secret => 'The secret';

  @override
  String get ach_secret_desc => 'Discover a secret ending.';

  @override
  String get ach_all_scenarios => 'All files closed';

  @override
  String get ach_all_scenarios_desc => 'Solve every case at least once.';

  @override
  String get ach_streak5 => 'A regular at headquarters';

  @override
  String get ach_streak5_desc => 'Investigate five days in a row.';

  @override
  String get ach_ghost_helper => 'A voice from beyond';

  @override
  String get ach_ghost_helper_desc => 'Help your team as a ghost.';

  @override
  String get ach_online => 'Part of the team';

  @override
  String get ach_online_desc => 'Play a case online.';

  @override
  String get ach_combos10 => 'Master of deduction';

  @override
  String get ach_combos10_desc => 'Make ten deductions in total.';

  @override
  String get error_unknown_scenario => 'This case file is unknown.';

  @override
  String get error_nothing_to_analyze =>
      'Nothing to analyse. Bring clues that are still unclear.';

  @override
  String get error_nothing_to_scare => 'There is nothing here to scare off.';

  @override
  String get error_nothing_left => 'There is nothing left to find here.';

  @override
  String get error_nothing_to_heal => 'Nobody nearby needs help.';

  @override
  String get error_not_needed => 'You don\'t need that right now.';

  @override
  String get error_no_pings => 'No more markers in this chapter.';

  @override
  String get error_not_on_board => 'This clue isn\'t on the evidence board.';

  @override
  String get item_trace => 'Trace of the Shadow';

  @override
  String get item_trace_desc =>
      'The Shadow was here. Perhaps it lost something.';

  @override
  String get toast_trace_search => 'You examine the trace of the Shadow …';

  @override
  String get toast_trace_nothing => 'Only mud and ash.';

  @override
  String get toast_revived_dawn_me => 'At dawn, someone finds you.';

  @override
  String toast_revived_dawn(String player) {
    return 'At dawn, $player is found.';
  }

  @override
  String get dialogue_not_questioned => 'Not questioned yet';

  @override
  String get dialogue_traits_hint => 'Traits: compare them with your clues.';

  @override
  String get error_server_error =>
      'The server has a problem. Try again in a moment.';

  @override
  String get error_server_full =>
      'The server is full right now. Try again later.';

  @override
  String get error_timeout => 'The server isn\'t responding.';

  @override
  String get error_unreachable =>
      'The server can\'t be reached. Check your connection.';

  @override
  String get error_replaced => 'You have entered this room on another device.';

  @override
  String get error_bad_message => 'Connection error (invalid message).';

  @override
  String get error_not_in_room => 'You are no longer in this room.';

  @override
  String get error_protocol =>
      'This version of the app doesn\'t match the server.';

  @override
  String get error_room_lost => 'The room has been lost.';

  @override
  String get party_zug_auftakt => 'Get the magnifying glass ready';

  @override
  String get party_zug_auftakt_hinweis =>
      'A little practice before the investigation begins. No clue, no score, no night minutes.';

  @override
  String get party_zug_auftakt_fertig => 'Ready to investigate';

  @override
  String get party_zug_auftakt_weiter => 'To the first decision';

  @override
  String get party_zug_weg => 'On the way to the chosen place';

  @override
  String get party_zug_suchen => 'Searching the chosen spot';

  @override
  String get party_zug_befragen => 'Having the conversation';

  @override
  String get party_zug_umweg => 'Another way to the same source';

  @override
  String get party_zug_kurz => 'Shorten the scene';

  @override
  String get party_zug_blockiert =>
      'The way is blocked. The search stays open.';

  @override
  String party_zug_nachtzeit(String min) {
    return '$min night minutes left';
  }

  @override
  String party_zug_marken(String zahl) {
    return 'Tokens: $zahl';
  }

  @override
  String get party_zug_gruendlich =>
      'Search thoroughly · +2 to the roll · 2 more night minutes';

  @override
  String get party_zug_gruendlich_selbst =>
      'Search thoroughly · one free hint or +2 to the roll · 2 more night minutes';

  @override
  String get party_zug_wuerfel => 'The dice';

  @override
  String party_zug_pate(String name) {
    return 'Pass the device to $name. Time to roll!';
  }

  @override
  String get party_zug_werfen => 'Roll the dice';

  @override
  String get party_zug_marke_einsetzen => 'Use a token · +1';

  @override
  String get party_zug_marke_deckel =>
      'The bonus is already at +2. No token is used.';

  @override
  String party_zug_chancen(String mod) {
    return 'Before the roll · Bonus $mod';
  }

  @override
  String get party_zug_garantie =>
      'Bad-luck guarantee: this attempt succeeds at least partly.';

  @override
  String get party_zug_garantie_kurz => 'Guarantee';

  @override
  String get party_zug_erfolg => 'Success';

  @override
  String get party_zug_teilerfolg => 'Partial success';

  @override
  String get party_zug_pech => 'Bad luck';

  @override
  String get party_zug_erfolg_folge =>
      'The find is yours. You gain 7 night minutes.';

  @override
  String get party_zug_teilerfolg_folge =>
      'The find is yours, but you gain no time.';

  @override
  String get party_zug_pech_folge =>
      'Bad luck means no find yet, but you get a token. Then you try again or take a detour.';

  @override
  String get party_zug_auftakt_folge =>
      'This is only a practice roll. It brings no find and costs no time. Bad luck earns you a token.';

  @override
  String party_zug_rechnung(
    String a,
    String b,
    String mod,
    String summe,
    String anlauf,
  ) {
    return 'Rolled $a and $b, bonus $mod, total $summe · Attempt $anlauf';
  }

  @override
  String get party_zug_tischruf => 'Table call: what happens next?';

  @override
  String get party_zug_pech_szene =>
      'This attempt fails. The trail is still there, and you get a token as a consolation.';

  @override
  String get party_zug_nochmal => 'Second try · 3 night minutes';

  @override
  String get party_zug_umweg_knopf => 'Detour · 3 night minutes';

  @override
  String get party_zug_fund_zeigen => 'View the find';

  @override
  String get party_zug_protokoll => 'Dice log';

  @override
  String get party_zug_kein_wurf =>
      'No roll yet. Questioning never needs dice.';

  @override
  String get party_zug_wahl_bindung =>
      'If the roll goes wrong, you try again here.';

  @override
  String get party_zug_wahl_selbst =>
      'Next you try it yourself or let the dice decide.';

  @override
  String get logo_stamp => 'Unsolved';

  @override
  String lobby_bot_slot(int n) {
    return 'AI partner $n';
  }

  @override
  String hub_streak_label(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'days in a row',
      one: 'day in a row',
      zero: 'No streak',
    );
    return '$_temp0';
  }

  @override
  String get detektei_neuer_abend => 'New evening';

  @override
  String get detektei_beitreten => 'Join';

  @override
  String get recht_titel => 'Privacy and legal notice';

  @override
  String get recht_lizenzen => 'Licences';

  @override
  String get app_oeffnen => 'Open in the app';

  @override
  String get app_oeffnen_frage => 'Already have Mordakte on this device?';

  @override
  String get sprung_mitspielen => 'Join';

  @override
  String get sprung_mitspielen_dazu => 'Join with a room code';

  @override
  String get umzug_titel => 'Transfer progress';

  @override
  String get umzug_senden_titel => 'Take it from this device';

  @override
  String get umzug_senden_hinweis =>
      'Your profile, cards, cases and an evening in progress move to another phone, tablet or PC. Everything stays here as it is.';

  @override
  String get umzug_senden_knopf => 'Show code';

  @override
  String get umzug_holen_titel => 'Bring it to this device';

  @override
  String get umzug_holen_hinweis =>
      'The other device shows a code. Type it in here.';

  @override
  String get umzug_holen_knopf => 'Enter code';

  @override
  String get umzug_vorher_titel => 'Previous progress';

  @override
  String get umzug_vorher_knopf => 'Bring back';

  @override
  String umzug_info(String name, String rang, int abende) {
    String _temp0 = intl.Intl.pluralLogic(
      abende,
      locale: localeName,
      other: '$abende evenings',
      one: '1 evening',
      zero: 'no evenings yet',
    );
    return '$name, $rang, $_temp0';
  }

  @override
  String get umzug_ohne_name => 'No name';

  @override
  String get umzug_verbinde => 'Connecting';

  @override
  String get umzug_code_zeigen =>
      'Open Mordakte on the other device. In the profile, tap “Transfer progress” and then “Enter code”.';

  @override
  String get umzug_code_wartet =>
      'This page waits until the other device gets in touch.';

  @override
  String get umzug_zahl_frage => 'Does the other device show the same number?';

  @override
  String get umzug_zahl_hinweis =>
      'A different number means this is someone else\'s device. Do not send anything.';

  @override
  String get umzug_zahl_stimmt => 'Yes, send';

  @override
  String get umzug_zahl_falsch => 'Different number';

  @override
  String get umzug_sendet => 'Sending your progress';

  @override
  String get umzug_gesendet_titel => 'Arrived';

  @override
  String get umzug_gesendet =>
      'Your progress is now on both devices. Tap “Use it” on the other one. From then on, each device keeps its own count.';

  @override
  String get umzug_code_eingeben => 'Which code does the other device show?';

  @override
  String get umzug_code_los => 'Connect';

  @override
  String get umzug_zahl_zeigen =>
      'Compare this number with the other device and tap “Yes, send” there.';

  @override
  String get umzug_holt => 'Your progress is arriving';

  @override
  String get umzug_angekommen => 'This progress has arrived';

  @override
  String umzug_ersetzt(String stand) {
    return 'It replaces the progress on this device: $stand. You can bring it back on this page.';
  }

  @override
  String get umzug_uebernehmen => 'Use it';

  @override
  String get umzug_uebernommen_titel => 'Done';

  @override
  String get umzug_uebernommen =>
      'This device now continues with the transferred progress.';

  @override
  String get umzug_fertig => 'Close';

  @override
  String get umzug_kein_netz =>
      'No connection. Check your internet and try again.';

  @override
  String get umzug_niemand =>
      'No device is waiting under this code. Check the code and keep the page open on the other device.';

  @override
  String get umzug_code_falsch =>
      'This code does not exist. It has six characters.';

  @override
  String get umzug_abgebrochen =>
      'The other device has stopped responding. Try again with a new code.';

  @override
  String get umzug_unlesbar =>
      'This progress comes from a newer version. Update the app on this device.';

  @override
  String get stimmen_titel => 'Voices';

  @override
  String get stimmen_hinweis =>
      'When you open a case or a chapter, the app downloads its voices. If one is missing, your device\'s own voice reads instead.';

  @override
  String get stimmen_von_selbst => 'Download voices automatically';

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

    return '$daString of $gesamtString MB downloaded';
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

    return 'Downloading voices: $daString of $gesamtString MB';
  }

  @override
  String get stimmen_fehlen => 'The voices are not on your device yet.';

  @override
  String get stimmen_kein_netz =>
      'No connection right now. The app will try again shortly.';

  @override
  String get stimmen_kein_platz =>
      'There is no space left on your device for the voices.';

  @override
  String get stimmen_laden => 'Download';

  @override
  String get stimmen_alle_laden => 'Download all';

  @override
  String get stimmen_anhalten => 'Pause';

  @override
  String get stimmen_loeschen => 'Delete from device';

  @override
  String get detektei_beitreten_hinweis =>
      'Join an evening with a room code or QR code.';

  @override
  String get detektei_bald => 'soon';

  @override
  String get detektei_kampagne => 'Campaign';

  @override
  String get detektei_kampagne_hinweis => 'The case files in order';

  @override
  String detektei_personen(int min, int max) {
    return '$min to $max people';
  }

  @override
  String get detektei_ton_spuk => 'Spooky';

  @override
  String get detektei_ton_noir => 'Noir';

  @override
  String get detektei_ton_humor => 'Comedy';

  @override
  String get detektei_ton_abenteuer => 'Adventure';

  @override
  String get detektei_reihe_geschichte => 'The story';

  @override
  String get detektei_reihe_zwischendurch => 'Side jobs and puzzles';

  @override
  String get detektei_reihe_abende => 'Mystery nights';

  @override
  String get detektei_reihe_party => 'Party games';

  @override
  String get detektei_sammlung => 'Collection';

  @override
  String get detektei_sammlung_hinweis => 'The character cards';

  @override
  String get detektei_profil => 'Profile';

  @override
  String get detektei_profil_hinweis => 'Rank, name and equipment';

  @override
  String get detektei_akten_fehler => 'The case files couldn\'t be loaded.';

  @override
  String get detektei_nochmal => 'Try again';

  @override
  String get detektei_akte_spielen => 'Play this case';

  @override
  String get detektei_akte_druckmappe => 'Print folder';

  @override
  String get detektei_akte_unbekannt => 'This case file doesn\'t exist.';

  @override
  String get detektei_druck_titel => 'Print folder';

  @override
  String get detektei_druck_hinweis =>
      'How it works:\n1. Set the number of people and the detective.\n2. Tap “Prepare print folder” at the bottom.\n3. Tap a file, wait a moment, then save or share it.';

  @override
  String get detektei_druck_vorbereiten => 'Prepare print folder';

  @override
  String get detektei_druck_pdfs => 'PDFs to print';

  @override
  String get detektei_druck_personen => 'People at the table';

  @override
  String detektei_druck_personen_anzahl(String anzahl) {
    return '$anzahl people';
  }

  @override
  String detektei_druck_personen_rollen(String rollen) {
    return '$rollen roles, detective and narrator';
  }

  @override
  String get detektei_druck_personen_weniger => 'One person fewer';

  @override
  String get detektei_druck_personen_mehr => 'One person more';

  @override
  String get detektei_druck_detektiv => 'Who investigates?';

  @override
  String get detektei_druck_detektiv_m => 'Detective (he)';

  @override
  String get detektei_druck_detektiv_w => 'Detective (she)';

  @override
  String get detektei_druck_inhalt => 'What’s in the folder';

  @override
  String detektei_druck_hefte(int anzahl) {
    String _temp0 = intl.Intl.pluralLogic(
      anzahl,
      locale: localeName,
      other: '$anzahl booklets',
      one: '1 booklet',
    );
    return '$_temp0';
  }

  @override
  String abend_schritt(int n, int gesamt) {
    return 'Step $n of $gesamt';
  }

  @override
  String get abend_schritt_akte => 'Case file';

  @override
  String get abend_schritt_spielweise => 'Way of playing';

  @override
  String get abend_schritt_einstellungen => 'Settings';

  @override
  String get abend_schritt_start => 'Start';

  @override
  String get abend_akte_titel => 'Which case will you play?';

  @override
  String get abend_akte_hinweis =>
      'Every file is a case of its own with its own characters.';

  @override
  String get abend_spielweise_titel => 'How will you play?';

  @override
  String get abend_spielweise_hinweis =>
      'Choose the way of playing first. It decides how the evening runs.';

  @override
  String get abend_spielweise_solo => 'Solo with bots';

  @override
  String get abend_spielweise_solo_text =>
      'You investigate alone. Bots play the guests.';

  @override
  String get abend_spielweise_reihum => 'One device, passed around';

  @override
  String get abend_spielweise_reihum_text =>
      'One device goes from hand to hand at the table. Each person reads their role in secret.';

  @override
  String get abend_spielweise_eigene => 'Everyone on their own device';

  @override
  String get abend_spielweise_eigene_text =>
      'Each person plays on their own device. You connect with a room code.';

  @override
  String get abend_spielweise_eigene_bald =>
      'Coming soon: online evenings with a room code.';

  @override
  String get abend_einstellungen_titel => 'Settings for the evening';

  @override
  String get abend_laedt => 'Preparing the case file …';

  @override
  String get abend_fehler => 'The case file couldn\'t be loaded.';

  @override
  String get abend_nochmal => 'Try again';

  @override
  String get abend_weiter => 'Next';

  @override
  String get abend_start_titel => 'Ready?';

  @override
  String get abend_start_hinweis =>
      'The roles are handed out as soon as you start.';

  @override
  String get abend_start_akte => 'Case file';

  @override
  String get abend_start_spielweise => 'Way of playing';

  @override
  String get abend_start_personen => 'People';

  @override
  String get abend_start_dauer => 'Length of a round';

  @override
  String get abend_start => 'Begin the evening';

  @override
  String get abend_pause => 'Pause';

  @override
  String get abend_pause_text =>
      'The evening is saved. You can all stop at any time and carry on right here later.';

  @override
  String get abend_pause_text_solo =>
      'The evening is saved. You can stop at any time and carry on right here later.';

  @override
  String get abend_pause_verlassen => 'Carry on later';

  @override
  String get abend_abbrechen => 'Cancel the evening';

  @override
  String get abend_abbrechen_titel => 'Cancel the evening?';

  @override
  String get abend_abbrechen_text =>
      'The evening ends here and there is no reward. You can\'t continue it afterwards.';

  @override
  String get abend_abbrechen_ja => 'Cancel the evening';

  @override
  String get abend_abbrechen_nein => 'Keep playing';

  @override
  String get abend_klasse_titel => 'Your investigator class';

  @override
  String get abend_klasse_hinweis =>
      'Every evening earns you a collectible card for your class.';

  @override
  String abend_klasse_gesperrt(String klasse, String rang) {
    return '$klasse, locked, $rang';
  }

  @override
  String get abend_klasse_forensic_faehigkeit_name => 'Eye for traces';

  @override
  String get abend_klasse_forensic_faehigkeit =>
      'Search spots and places to explore glow from far away.';

  @override
  String get abend_klasse_profiler_faehigkeit_name => 'People reader';

  @override
  String get abend_klasse_profiler_faehigkeit =>
      'You see who you can talk to, and their mood, at once.';

  @override
  String get abend_klasse_excop_faehigkeit_name => 'Knows the way';

  @override
  String get abend_klasse_excop_faehigkeit =>
      'Doors, locked doors and stairs are outlined.';

  @override
  String get abend_klasse_journalist_faehigkeit_name => 'Rumours';

  @override
  String get abend_klasse_journalist_faehigkeit =>
      'You pick up rumours as you walk by.';

  @override
  String get abend_klasse_medic_faehigkeit_name => 'Brisk pace';

  @override
  String get abend_klasse_medic_faehigkeit => 'You walk faster on the map.';

  @override
  String get abend_klasse_fair =>
      'This ability never changes facts, points or dice.';

  @override
  String get abend_klasse_karte_titel => 'On the map';

  @override
  String get abend_klasse_karten_titel => 'Collectible cards for this class';

  @override
  String get abend_klasse_karte_besessen => 'in your collection';

  @override
  String get detektiv_karte_titel => 'Your detective card';

  @override
  String get detektiv_karte_oeffnen => 'Detective card';

  @override
  String get detektiv_karte_hinweis =>
      'Whoever investigates reads the assignment and the rules here.';

  @override
  String get detektiv_karte_auftrag => 'Your assignment';

  @override
  String get detektiv_karte_auftrag_1 => 'Find out who did it.';

  @override
  String detektiv_karte_auftrag_2(int runden, int entscheidungen) {
    return '$runden rounds, $entscheidungen decisions, then the accusation.';
  }

  @override
  String get detektiv_karte_auftrag_3 =>
      'The accusation and your points decide the ending together.';

  @override
  String get detektiv_karte_regeln => 'Your rules';

  @override
  String get detektiv_karte_regel_1 =>
      'For each decision you choose exactly one option.';

  @override
  String get detektiv_karte_regel_2 =>
      'Good decisions earn points, which you only see at the end.';

  @override
  String get detektiv_karte_regel_3 =>
      'Whatever is whispered to you, you check for yourself.';

  @override
  String get detektiv_karte_klasse => 'Your class';

  @override
  String get detektiv_karte_belohnung =>
      'Every evening earns a collectible card for your class.';

  @override
  String get detektiv_karte_befragungen => 'How questioning works';

  @override
  String get detektiv_karte_befragung_1 =>
      'Ask precisely: who was where, and when?';

  @override
  String get detektiv_karte_befragung_2 => 'You follow up and listen closely.';

  @override
  String get detektiv_karte_befragung_3 => 'Write down what doesn\'t add up.';

  @override
  String get abend_feste_loesung_titel => 'Fixed solution';

  @override
  String get abend_feste_loesung_hinweis =>
      'This case has a fixed solution. If you already know it, it\'s best to play a role instead of investigating.';

  @override
  String get abend_feste_loesung_solo =>
      'This case has a fixed solution. If you already know it, choose another case.';

  @override
  String get abend_feste_loesung_online =>
      'This case has a fixed solution. If you already know it, it\'s best to play a role instead of investigating. In that case, let someone else open the room.';

  @override
  String get abend_druck_nur_pdfs =>
      'Only the PDFs, without an evening? You\'ll find them on the case page under “PDFs to print”.';

  @override
  String get abend_druck_mappe_hinweis =>
      'You play the parlour game entirely on paper; the app doesn\'t accompany the evening. Set the number of people and the detective in the print folder, where the PDFs are made.';

  @override
  String get abend_einstellungen_druck_hinweis =>
      'There is nothing else to set here for printing.';

  @override
  String get abend_start_druck_hinweis =>
      'Carry on in the print folder of this case.';

  @override
  String get abend_zur_druckmappe => 'To the print folder';

  @override
  String get profil_klasse_hinweis =>
      'Tap a class to choose it. Your evening earns you a collectible card for this class.';

  @override
  String profil_klasse_akten(String akten) {
    return 'Only works in these cases: $akten.';
  }

  @override
  String get profil_klasse_akten_allgemein =>
      'The abilities don\'t work in every case.';

  @override
  String get profil_klasse_gewaehlt => 'Chosen';

  @override
  String get karten_sammlung_titel => 'Collection';

  @override
  String get karten_sammlung_text =>
      'The cards of the characters and detective classes. Tap a card to see it large.';

  @override
  String get karten_seltenheit_zinn => 'Tin';

  @override
  String get karten_seltenheit_messing => 'Brass';

  @override
  String get karten_seltenheit_blutgold => 'Blood gold';

  @override
  String get karten_rueckseite => 'Card back';

  @override
  String profil_chip_semantik(String name, String rang, int xp) {
    return 'Profile of $name, $rang, $xp experience points';
  }

  @override
  String karten_sammlung_fortschritt(int x, int y) {
    return '$x of $y cards';
  }

  @override
  String karten_figur_fortschritt(int x, int y) {
    return '$x of $y';
  }

  @override
  String get karten_tab_klassen => 'Detective classes';

  @override
  String get karten_sammlung_leer => 'There are no cards for this case yet.';

  @override
  String get karten_laedt => 'Loading the cards …';

  @override
  String get karten_fehler => 'The cards couldn\'t be loaded.';

  @override
  String get karten_unbekannt => 'Unknown card';

  @override
  String karten_unbekannt_semantik(String figur) {
    return '$figur: not found yet';
  }

  @override
  String get karten_noch_nicht => 'Not found yet';

  @override
  String get karten_neu => 'NEW';

  @override
  String karten_anzahl(int n) {
    return '$n×';
  }

  @override
  String karten_besitz(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'You own $n copies.',
      one: 'You own 1 copy.',
    );
    return '$_temp0';
  }

  @override
  String karten_ladungen(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n charges',
      one: '1 charge',
    );
    return '$_temp0';
  }

  @override
  String get karten_seltenheit_gewoehnlich => 'Common';

  @override
  String get karten_seltenheit_selten => 'Rare';

  @override
  String get karten_seltenheit_legendaer => 'Legendary';

  @override
  String get karten_art_werkzeug => 'Tool';

  @override
  String get karten_art_marke => 'Token';

  @override
  String get karten_art_zeit => 'Time';

  @override
  String get karten_art_gruendlich => 'Thorough';

  @override
  String get karten_art_nochmal => 'Second try';

  @override
  String get karten_art_umweg => 'Detour';

  @override
  String get karten_art_abstecher => 'Side trip';

  @override
  String get karten_art_erinnerung => 'Memory';

  @override
  String get karten_art_kosmetik => 'Appearance';

  @override
  String get karten_quelle_titel => 'How to get it';

  @override
  String get karten_quelle_rolle =>
      'Finish an evening as this role or class, or have the character at your table.';

  @override
  String get karten_quelle_taeter =>
      'Convict this character with a correct accusation.';

  @override
  String get karten_quelle_meister => 'Reach the master ending of the case.';

  @override
  String get karten_quelle_abstecher =>
      'Successfully explore a place in this case.';

  @override
  String get karten_quelle_start => 'Part of the starter set.';

  @override
  String get karten_deck_bearbeiten => 'Edit deck';

  @override
  String get karten_deck_titel => 'Your deck';

  @override
  String get karten_deck_text =>
      'Three cards at most, one of each kind. During the evening they lie on the table as shared help. A card of the same kind replaces the previous one.';

  @override
  String karten_deck_platz(int n) {
    return 'Slot $n';
  }

  @override
  String get karten_deck_leer => 'Empty';

  @override
  String karten_deck_ladungen(int x, int y) {
    return 'Charges $x of $y';
  }

  @override
  String get karten_deck_voll => 'The deck is full. Take a card out first.';

  @override
  String get karten_deck_zuviel => 'Too many charges for the deck.';

  @override
  String get karten_deck_deine => 'Your playable cards';

  @override
  String get karten_deck_keine =>
      'You have no playable card yet. Play evenings to find cards.';

  @override
  String karten_deck_einsetzen(String titel) {
    return 'Put $titel in the deck';
  }

  @override
  String karten_deck_entfernen(String titel) {
    return 'Take $titel out of the deck';
  }

  @override
  String get karten_deck_drin => 'In the deck';

  @override
  String get karten_deck_fertig => 'Done';

  @override
  String get karten_deck_abend_titel => 'Deck for this evening';

  @override
  String get karten_deck_abend_leer =>
      'No deck chosen. The evening works without cards too.';

  @override
  String get karten_deck_aendern => 'Change deck';

  @override
  String karten_detektei_neueste(String titel) {
    return 'Latest card: $titel';
  }

  @override
  String get karten_hand_titel => 'Your cards';

  @override
  String karten_hand_karte(String titel, int rest, int max) {
    return '$titel, $rest of $max charges left';
  }

  @override
  String get karten_hand_spielbar => 'Can be played now';

  @override
  String get karten_hand_gesperrt => 'Can\'t be played now';

  @override
  String get karten_hand_gewaehlt => 'In play';

  @override
  String get karten_hand_leer => 'Used up';

  @override
  String get karten_hand_spielen => 'Play';

  @override
  String get karten_hand_schliessen => 'Close';

  @override
  String get karten_hand_wuerfel => 'Tap the tool card: +1 to this roll.';

  @override
  String get karten_hand_tischruf =>
      'Tap the matching card: second try or detour with no night minutes.';

  @override
  String get karten_hand_gruendlich =>
      'Tap the Thorough card: thorough with no night minutes.';

  @override
  String get karten_hand_karte_hinweis =>
      'You play time, token and memory cards between turns.';

  @override
  String get karten_hand_im_zug =>
      'This card works at the right moment of a turn: when rolling, after bad luck or when choosing.';

  @override
  String karten_erkunden(String name) {
    return 'Explore: $name';
  }

  @override
  String get karten_erkunden_marke => 'Side trip';

  @override
  String get karten_erkunden_text =>
      'Optional: a quick look into a corner. It adds atmosphere and perhaps a card, but never a clue to the case.';

  @override
  String karten_erkunden_kosten(int min, int pech) {
    return 'Costs $min night minutes. Bad luck adds $pech more.';
  }

  @override
  String get karten_erkunden_los => 'Explore';

  @override
  String get karten_erkunden_nein => 'Not now';

  @override
  String karten_erkunden_karte(String titel) {
    return 'Use a side trip card: $titel (no night minutes)';
  }

  @override
  String get karten_erkunden_wuerfel =>
      'Bad luck only shows a mishap here. There is no table call.';

  @override
  String get karten_erkunden_fund => 'Side find';

  @override
  String get karten_erkunden_liste => 'Explore if you like';

  @override
  String karten_gruendlich_karte(String titel) {
    return 'Use a Thorough card: $titel (no night minutes)';
  }

  @override
  String get abend_belohnung_marke => 'Reward';

  @override
  String get abend_belohnung_titel => 'Evening complete';

  @override
  String get abend_belohnung_karten => 'New cards';

  @override
  String get abend_belohnung_tipp => 'Tap a card to turn it over.';

  @override
  String get abend_belohnung_alle => 'Turn them all over';

  @override
  String get abend_belohnung_keine => 'No card this time.';

  @override
  String get abend_belohnung_doppelt => 'Duplicate';

  @override
  String abend_belohnung_verdeckt(int nr, int gesamt) {
    return 'Card $nr of $gesamt, face down. Tap to turn it over.';
  }

  @override
  String abend_belohnung_xp(int xp) {
    return '+$xp experience points';
  }

  @override
  String get abend_belohnung_xp_titel => 'Experience';

  @override
  String abend_belohnung_rang_stempel(String rang) {
    return 'PROMOTED: $rang';
  }

  @override
  String abend_belohnung_rang_semantik(String rang) {
    return 'New rank: $rang';
  }

  @override
  String get abend_belohnung_erfolge => 'New achievements';

  @override
  String abend_belohnung_garderobe(String sachen) {
    return 'New in your profile: $sachen';
  }

  @override
  String get abend_belohnung_bereits =>
      'This evening has already been counted.';

  @override
  String get abend_belohnung_laedt => 'Counting your reward …';

  @override
  String get abend_belohnung_fehler => 'The reward couldn\'t be recorded.';

  @override
  String get abend_belohnung_detektei => 'To the agency';

  @override
  String karten_erkunden_erfolg_folge(int min) {
    return 'A find for the collection. You gain $min night minutes.';
  }

  @override
  String get karten_erkunden_teilerfolg_folge =>
      'A small find for the collection. The night time stays as it is.';

  @override
  String karten_erkunden_pech_folge(int min) {
    return 'Just a mishap. It costs $min night minutes, but you get a token for it.';
  }

  @override
  String get abend_belohnung_ansehen => 'View reward';

  @override
  String get online_einstellungen_hinweis =>
      'You set the number of roles in the lobby in a moment. Bots take any free roles.';

  @override
  String get online_raum_oeffnen => 'Open room';

  @override
  String get online_start_hinweis =>
      'When you open the room, your device connects to the game server. The others then join with the room code.';

  @override
  String get online_oeffnen_fehler => 'The room couldn\'t be created.';

  @override
  String get online_lobby_marke => 'Everyone on their own device';

  @override
  String get online_lobby_titel => 'Lobby';

  @override
  String get online_lobby_untertitel =>
      'The others join with the room code. Once everyone is ready, you start the evening.';

  @override
  String get online_lobby_verbinde => 'Opening the room …';

  @override
  String get online_lobby_fehler =>
      'The game server can\'t be reached right now. Check your internet connection and try again.';

  @override
  String get online_abend_starten => 'Start the evening';

  @override
  String get online_code_titel => 'Room code';

  @override
  String online_code_semantik(String code) {
    return 'Room code $code';
  }

  @override
  String get online_code_kopieren => 'Copy code';

  @override
  String get online_link_kopieren => 'Copy link';

  @override
  String get online_einladung_teilen => 'Share invitation';

  @override
  String get online_einladung_betreff =>
      'Invitation to a murder mystery evening';

  @override
  String online_einladung_text(String link, String code) {
    return 'Come to our murder mystery evening! Open the link and you\'re in. There is nothing to install.\n$link\nRoom code: $code';
  }

  @override
  String get online_kopiert => 'Copied';

  @override
  String get online_qr_semantik => 'QR code for joining';

  @override
  String get online_qr_hinweis =>
      'Scan it, or tap “Join” in the agency and enter the code.';

  @override
  String get online_qr_hinweis_web =>
      'Scan with a phone camera. You can join right in the browser, nothing to install.';

  @override
  String get online_tisch_titel => 'At the table';

  @override
  String get online_tisch_leer => 'Nobody has joined yet.';

  @override
  String get online_spielleitung => 'Host';

  @override
  String get online_bereit => 'Ready';

  @override
  String online_bereit_stand(int bereit, int alle) {
    return '$bereit of $alle ready';
  }

  @override
  String get online_nicht_bereit => 'Not ready';

  @override
  String get online_getrennt => 'Disconnected';

  @override
  String get online_verbunden => 'Connected';

  @override
  String get online_assistenz => 'Assistant';

  @override
  String get online_alle_bereit => 'Everyone is ready.';

  @override
  String get online_warten_bereit => 'Wait until everyone is ready.';

  @override
  String get online_rollen_titel => 'Roles';

  @override
  String online_rollen_anzahl(int n) {
    return '$n roles';
  }

  @override
  String get online_rollen_weniger => 'Fewer roles';

  @override
  String get online_rollen_mehr => 'More roles';

  @override
  String online_rollen_bots(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n bots take the free roles.',
      one: 'A bot takes the free role.',
      zero: 'Every role is played by a guest.',
    );
    return '$_temp0';
  }

  @override
  String get online_rollen_hinweis =>
      'At least as many roles as guests, and no more than the case has.';

  @override
  String get online_schliessen_titel => 'Close the room?';

  @override
  String get online_schliessen_text =>
      'Everyone who has already joined will be disconnected.';

  @override
  String get online_schliessen_ja => 'Close room';

  @override
  String get online_schliessen_nein => 'Keep waiting';

  @override
  String online_leiste_raum(String code) {
    return 'Room $code';
  }

  @override
  String online_leiste_online(int n, int gesamt) {
    return '$n of $gesamt guests online';
  }

  @override
  String get online_menue => 'Room and guests';

  @override
  String get online_beenden => 'End the evening';

  @override
  String get online_beenden_titel => 'End the evening for everyone?';

  @override
  String get online_beenden_text =>
      'All guests will be disconnected. The evening can\'t be continued afterwards.';

  @override
  String get online_beenden_ja => 'End the evening';

  @override
  String get online_beenden_nein => 'Keep playing';

  @override
  String get online_rollen_erklaerung =>
      'Each person reads their role on their own device. You have no role to read.';

  @override
  String online_rollen_warten(int x, int y) {
    return 'Waiting for the guests: $x of $y have read their role';
  }

  @override
  String get online_rollen_alle => 'All guests have read their role.';

  @override
  String get online_rollen_ohne_gaeste =>
      'Bots play every role. You can carry on.';

  @override
  String get online_rollen_gelesen => 'Read';

  @override
  String get online_rollen_liest => 'Still reading';

  @override
  String get online_wahl_hinweis =>
      'The guests choose on their devices. The bots vote by themselves.';

  @override
  String online_wahl_fortschritt(int x, int y) {
    return '$x of $y guests have voted';
  }

  @override
  String get online_wahl_nur_bots =>
      'Bots play every role and have voted by themselves.';

  @override
  String get online_wahl_abgegeben_kurz => 'Voted';

  @override
  String get online_wahl_waehlt => 'Still choosing';

  @override
  String online_wuerfelt(String name) {
    return '$name is rolling …';
  }

  @override
  String get online_fehler_nicht_bereit => 'Not everyone is ready yet.';

  @override
  String get online_fehler_nicht_dran => 'It isn\'t your turn to roll.';

  @override
  String get online_fehler_phase =>
      'You can\'t do that in this part right now.';

  @override
  String get online_fehler_schon_gewaehlt => 'You have already chosen.';

  @override
  String get online_fehler_keine_antwort =>
      'No answer from the host. Try again.';

  @override
  String get online_fehler_allgemein => 'That didn\'t work. Try again.';

  @override
  String get online_fehler_code =>
      'There is no such room code. It has six characters, never a B, G, I, O, Q, S or Z, and only the digits 3, 4, 7 and 9.';

  @override
  String get online_fehler_relay =>
      'The game server can\'t be reached right now. Check your internet connection and try again.';

  @override
  String get online_fehler_kein_raum =>
      'There is no room with this code, or the host isn\'t online.';

  @override
  String get online_fehler_zeit => 'No answer in time. Try again.';

  @override
  String get online_fehler_voll => 'The room is full.';

  @override
  String get online_fehler_gestartet => 'The evening has already begun.';

  @override
  String get online_fehler_proto =>
      'This version of the app doesn\'t match the room. Update the app.';

  @override
  String get online_fehler_inhalt =>
      'The versions of the case files don\'t match. Update the app on both devices.';

  @override
  String get online_fehler_name => 'Please enter a name.';

  @override
  String get online_beitreten_marke => 'Online evening';

  @override
  String get online_beitreten_titel => 'Join an evening';

  @override
  String get online_beitreten_untertitel =>
      'Enter the room code the host shows you.';

  @override
  String get online_code_feld => 'Room code';

  @override
  String get online_code_platzhalter => 'ABC-DEF';

  @override
  String get online_name_feld => 'Your name';

  @override
  String get online_name_platzhalter => 'What you\'re called at the table';

  @override
  String get online_beitreten_los => 'Join';

  @override
  String get online_beitreten_laeuft => 'Connecting …';

  @override
  String online_zurueck_in_raum(String code) {
    return 'Back to room $code';
  }

  @override
  String get online_zurueck_hinweis => 'You still have a seat in this evening.';

  @override
  String get online_vergessen => 'Forget';

  @override
  String online_zurueck_zum_abend(String code) {
    return 'Back to evening $code';
  }

  @override
  String get online_zurueck_gastgeber_hinweis =>
      'You are running this evening. It is saved on this device.';

  @override
  String get online_verwerfen => 'Discard';

  @override
  String get online_rueckkehr_fehler => 'Going back didn\'t work.';

  @override
  String get online_status_verbinde => 'Connecting …';

  @override
  String get online_status_pausiert => 'Host disconnected, evening paused';

  @override
  String get online_status_geschlossen => 'The evening has been ended.';

  @override
  String get online_status_getrennt =>
      'No connection. Check your internet. Your seat stays reserved.';

  @override
  String get online_lobby_getrennt =>
      'The connection to the game server is gone. Guests can\'t join right now and the evening can\'t be started. Your device reconnects by itself.';

  @override
  String get online_leiste_getrennt =>
      'Connection lost: guests hear nothing right now';

  @override
  String get online_zur_detektei => 'To the agency';

  @override
  String online_gast_marke(String code) {
    return 'Room $code';
  }

  @override
  String get online_gast_lobby_titel => 'Waiting for the start';

  @override
  String get online_gast_lobby_hinweis =>
      'Tap “Ready”. Once everyone is ready, the host starts the evening.';

  @override
  String get online_bereit_knopf => 'Ready';

  @override
  String get online_bereit_zurueck => 'Not ready after all';

  @override
  String get online_rolle_marke => 'Your role';

  @override
  String get online_dossier_wer => 'Who I am';

  @override
  String get online_dossier_ziel => 'My goal';

  @override
  String get online_dossier_weiss => 'What I know';

  @override
  String get online_dossier_verbirgt => 'What I\'m hiding';

  @override
  String get online_dossier_tarnung => 'My cover story';

  @override
  String get online_dossier_tatwissen => 'What really happened';

  @override
  String get online_dossier_besetzung => 'Cast';

  @override
  String get online_dossier_aufdecken => 'Reveal';

  @override
  String get online_dossier_zudecken => 'Cover again';

  @override
  String get online_dossier_stempel => 'Secret';

  @override
  String get online_gelesen_knopf => 'I\'ve read it';

  @override
  String get online_gelesen_warten =>
      'You have read your role. It continues as soon as everyone has finished reading.';

  @override
  String get online_assistenz_text =>
      'You have no role of your own and follow the public course of the evening.';

  @override
  String online_meine_rolle(String name) {
    return 'My role: $name';
  }

  @override
  String get online_warten_spielleitung => 'It continues in a moment …';

  @override
  String online_runde(int n) {
    return 'Round $n';
  }

  @override
  String get online_erzaehler_titel => 'Narrator';

  @override
  String get online_phase_rollen => 'Everyone is reading their role';

  @override
  String get online_phase_intro => 'The night begins';

  @override
  String get online_phase_gespraeche => 'Conversations';

  @override
  String get online_phase_entscheidungen => 'Investigation';

  @override
  String get online_phase_gruppenwahl => 'Group choice';

  @override
  String get online_phase_bonus => 'A clue';

  @override
  String get online_phase_resuemee => 'Interim summary';

  @override
  String get online_phase_anklage => 'Accusation';

  @override
  String get online_phase_finale => 'Finale';

  @override
  String get online_phase_aufloesung => 'Resolution';

  @override
  String get online_phase_ende => 'End of the evening';

  @override
  String get online_phase_unbekannt => 'The evening is under way';

  @override
  String get online_gespraeche_titel => 'Your conversations in this round';

  @override
  String get online_gespraeche_keine =>
      'You have no required conversation in this round.';

  @override
  String online_gespraech_mit(String name) {
    return 'Conversation with $name';
  }

  @override
  String get online_gespraech_thema => 'Topic';

  @override
  String get online_gespraech_ziel => 'Your goal';

  @override
  String get online_gespraech_eroeffnung => 'Opening line';

  @override
  String get online_bots_titel => 'What can be heard at the table';

  @override
  String online_bot_spricht(String sprecher, String partner) {
    return '$sprecher talks to $partner';
  }

  @override
  String get online_preisgabe => 'Reveals';

  @override
  String get online_frage_titel => 'The question';

  @override
  String get online_gewaehlt_titel => 'Chosen';

  @override
  String get online_optionen_titel => 'The options are';

  @override
  String get online_ermittlung_wartet => 'The detective is choosing …';

  @override
  String get online_ermittlung_fertig =>
      'The investigation for this round is finished. The group choice is next.';

  @override
  String get online_ermittlung_fertig_moment =>
      'The investigation for this round is finished. You are about to see whether the round whispers something to the detective.';

  @override
  String online_nachtzeit(int min) {
    return 'Night time: $min min';
  }

  @override
  String online_marken(int n) {
    return 'Tokens: $n';
  }

  @override
  String get online_auftakt =>
      'The first roll: the group is looking for traces.';

  @override
  String get online_abstecher => 'The detective is exploring a place.';

  @override
  String get online_zug_aktion => 'The detective is on the way …';

  @override
  String get online_wuerfel_titel => 'Dice';

  @override
  String get online_wuerfel_du => 'You are rolling for the group.';

  @override
  String online_chancen(int mod) {
    return 'Chances (modifier $mod)';
  }

  @override
  String get online_stufe_erfolg => 'Success';

  @override
  String get online_stufe_teilerfolg => 'Partial success';

  @override
  String get online_stufe_pech => 'Bad luck';

  @override
  String get online_marke_einsetzen => 'Use a token';

  @override
  String online_werkzeug_einsetzen(String titel) {
    return 'Use a tool card: $titel (+1)';
  }

  @override
  String get online_wuerfeln_knopf => 'Roll the dice';

  @override
  String get online_wurf_titel => 'Roll';

  @override
  String online_wurf_rechnung(int a, int b, int mod, int summe) {
    return '$a + $b + $mod = $summe';
  }

  @override
  String get online_wurf_garantie =>
      'Bad-luck guarantee: bad luck counts as a partial success.';

  @override
  String online_wurf_zeile(String stufe, int a, int b, int mod, int summe) {
    return '$stufe: $a + $b + $mod = $summe';
  }

  @override
  String get online_wuerfe_titel => 'Dice log';

  @override
  String get online_tischruf_wartet =>
      'Bad luck. The detective decides what happens next.';

  @override
  String get online_fund_titel => 'Find';

  @override
  String get online_fund_wartet => 'The detective is reading the find.';

  @override
  String get online_notizbuch_titel => 'Notebook';

  @override
  String get online_wahl_titel => 'Your choice in this round';

  @override
  String get online_wahl_geheim =>
      'Nobody sees what you choose. Tap a card and hand in your choice.';

  @override
  String get online_wahl_abgeben => 'Hand in choice';

  @override
  String get online_wahl_abgegeben =>
      'Your vote is in. Waiting for the others …';

  @override
  String get online_wahl_assistenz =>
      'The group choice is under way. You have no vote because you have no role.';

  @override
  String get online_verdaechtige_titel => 'Suspects';

  @override
  String get online_anklage_wartet =>
      'The detective is about to accuse one of these people.';

  @override
  String get online_aufloesung_titel => 'The resolution';

  @override
  String get online_aufloesung_taeter => 'Culprit';

  @override
  String get online_aufloesung_punkte => 'Correct decisions';

  @override
  String get online_aufloesung_ende => 'Ending';

  @override
  String get online_aufloesung_code => 'Case code';

  @override
  String get online_musik_an => 'Play music here';

  @override
  String get online_musik_aus => 'Turn off music here';

  @override
  String get online_musik_hinweis =>
      'The music is now playing here too. If you are all sitting at the same table, it is better to turn it off again.';

  @override
  String get online_verlassen => 'Leave the evening';

  @override
  String get online_verlassen_titel => 'Leave the evening?';

  @override
  String get online_verlassen_text =>
      'You lose your seat and your role in this evening.';

  @override
  String get online_verlassen_ja => 'Leave';

  @override
  String get online_verlassen_nein => 'Stay';

  @override
  String get abend2_auftrag => 'Assignment';

  @override
  String abend2_beweisstueck(String nr) {
    return 'Exhibit no. $nr';
  }

  @override
  String get abend2_angeklagt => 'Accused';

  @override
  String get online_bot_stempel => 'Bot';

  @override
  String get detektei_dienstausweis => 'Warrant card';

  @override
  String get detektei_dienstgrad => 'Rank';

  @override
  String get detektei_akte_lage => 'The situation';

  @override
  String get detektei_akte_schauplatz => 'Location';

  @override
  String get detektei_akte_anlass => 'Occasion';

  @override
  String get detektei_akte_zeitpunkt => 'Date';

  @override
  String get ton_an => 'Sound on';

  @override
  String get ton_aus => 'Sound off';

  @override
  String get gespraech_ansprechen => 'Talk';

  @override
  String get gespraech_marke => 'A quiet word';

  @override
  String get gespraech_beenden => 'End conversation';

  @override
  String get gespraech_ich => 'Me';

  @override
  String get gespraech_haltung_freundlich => 'Friendly';

  @override
  String get gespraech_haltung_draengen => 'Press';

  @override
  String get gespraech_haltung_bluffen => 'Bluff';

  @override
  String get gespraech_haltung_vorlegen => 'Show evidence';

  @override
  String get nachspiel_titel => 'Aftermath';

  @override
  String get nachspiel_hinweis => 'What became of the witnesses';

  @override
  String get erster_fall_marke => 'Your first case';

  @override
  String get erster_fall_text =>
      'A party in the castle cellar, a bang, then darkness. You investigate alone; bots play the guests.';

  @override
  String get erster_fall_los => 'Investigate now';

  @override
  String get erster_fall_hinweis =>
      'The evening shows you everything else along the way.';

  @override
  String get abend_fortsetzen => 'Continue evening';

  @override
  String abend_fortsetzen_hinweis(String akte) {
    return '$akte. You pick up exactly where the evening left off.';
  }

  @override
  String abend_fortsetzen_runde(String akte, int runde) {
    return '$akte, round $runde. You pick up exactly where the evening left off.';
  }

  @override
  String get abend_fortsetzen_verwerfen => 'Discard evening';

  @override
  String get abend_fortsetzen_fehler =>
      'The evening can\'t be opened right now. Try again in a moment.';

  @override
  String get abend_ersetzen_titel => 'Replace the evening?';

  @override
  String get abend_ersetzen_text =>
      'An interrupted evening is still waiting in the agency. A new evening replaces it.';

  @override
  String get abend_ersetzen_ja => 'Begin a new evening';

  @override
  String get abend_ersetzen_nein => 'Back';

  @override
  String get teilen_knopf => 'Share';

  @override
  String get teilen_marke => 'Final report';

  @override
  String get teilen_aufruf => 'Can you do it too?';

  @override
  String get teilen_code_aufruf => 'Play the same case:';

  @override
  String get teilen_fuss => 'Free, no ads, no sign-up';

  @override
  String teilen_betreff(String akte) {
    return 'Mordakte: $akte';
  }

  @override
  String teilen_text(String akte, String ende, String punkte) {
    return 'Case closed: “$akte”. $ende, $punkte points. Can you do it too? Mordakte, free and without ads.';
  }

  @override
  String teilen_text_code(
    String akte,
    String ende,
    String punkte,
    String code,
  ) {
    return 'Case closed: “$akte”. $ende, $punkte points. Play the same case with the code $code. Can you do it too? Mordakte, free and without ads.';
  }

  @override
  String get ton_titel => 'Sound';

  @override
  String get ton_musik => 'Music';

  @override
  String get ton_stimme => 'Narrator';

  @override
  String get platten_titel => 'Record box';

  @override
  String get platten_hinweis =>
      'Every case you have played brings its music along. Tap a record and it plays at the agency. Another tap turns it over.';

  @override
  String get platten_leer => 'Still sealed';

  @override
  String get platten_laeuft => 'now playing';

  @override
  String get ton_effekte => 'Sound effects';

  @override
  String get ton_atmosphaere => 'Atmosphere';

  @override
  String get ton_als_text => 'Show sounds as text';

  @override
  String klangtext(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'quelle_gemurmel_paar': 'Two people are talking quietly',
      'quelle_gemurmel_frauen': 'Two women are talking quietly',
      'quelle_gemurmel_maenner': 'Two men are talking quietly',
      'donner': 'Thunder rolls',
      'klopfen': 'A knock at the door',
      'telefon': 'The telephone rings',
      'turmglocke': 'The tower clock strikes',
      'streichholz': 'A match flares',
      'wecker': 'The alarm clock rings',
      'fern_kauz': 'An owl calls',
      'fern_hund': 'A dog barks in the distance',
      'fern_knarz': 'Wood creaks',
      'fern_schritte': 'Footsteps on the floor above',
      'fern_tuer': 'Somewhere a door falls shut',
      'fern_kette': 'A chain rattles',
      'fern_laden': 'A shutter bangs',
      'fern_heizung': 'The radiator knocks',
      'fern_auto': 'A car passes outside',
      'fern_bahn': 'The tram rings its bell',
      'fern_pfiff': 'The engine whistles',
      'fern_weiche': 'The train rumbles over a set of points',
      'fern_windspiel': 'Wind chimes ring',
      'fern_kamel': 'A camel complains',
      'fern_gueterzug': 'A freight train rolls along the embankment',
      'fern_brandung': 'A wave breaks on the beach',
      'fern_palme': 'A gust rattles the palm trees',
      'fern_seil': 'The guy wires on the mast are singing',
      'fern_eis': 'Ice falls from the mast',
      'regung_stuhl': 'A chair creaks',
      'regung_stoff': 'A sleeve is smoothed down',
      'regung_finger': 'Fingers drum on the table',
      'regung_ring': 'A ring taps the edge of the table',
      'regung_fuss': 'A shoe scrapes under the table',
      'regung_uhr': 'A pocket watch ticks',
      'regung_geschirr': 'Crockery rattles',
      'regung_seide': 'Silk rustles',
      'regung_taste': 'A typewriter key clacks',
      'regung_schere': 'A small pair of scissors snaps shut',
      'regung_glas': 'A glass is nudged aside',
      'regung_gans': 'Something honks inside the case',
      'regung_summen': 'Somebody hums two notes',
      'regung_stoppuhr': 'A stopwatch clicks',
      'fern_turm': 'The church tower strikes',
      'fern_pfau': 'Somewhere in the garden the peacock screams',
      'fern_gondel': 'A gondolier calls out on the canal below',
      'quelle_geige': 'Somewhere someone is playing the violin',
      'quelle_fegen': 'Someone is sweeping and whistling',
      'quelle_kasper': 'A slapstick cracks, children shout',
      'quelle_walzerschritte': 'Someone is quietly counting to three',
      'quelle_kinder': 'Children are hopping over chalk lines',
      'quelle_tippen': 'Further back, someone is typing',
      'quelle_gans': 'Something is honking inside a case',
      'quelle_klavier': 'Someone is playing the piano next door',
      'quelle_klaviertief':
          'Someone is playing the piano very softly next door',
      'quelle_schnarchen': 'Someone is snoring',
      'quelle_bleche':
          'A baking tray rattles, and someone counts under their breath',
      'quelle_viertakt': 'Four bars of piano, then a pause',
      'quelle_schluesselbein':
          'Someone explains something very politely and gets no answer',
      'quelle_radiokind': 'A radio talks, and someone says “yes”',
      'quelle_brummer': 'Someone hums, then lists tools',
      'quelle_summen': 'Someone hums while stirring',
      'quelle_hauskonzert': 'Three hands, one accordion, and everybody sings',
      'quelle_fahrstuhl': 'The lift is moving. “Ping.”',
      'quelle_foyer':
          'In the foyer everyone is discussing the same half sentence',
      'quelle_huestuhr': 'A grandfather clock takes a breath and coughs',
      'quelle_naehmaschine': 'A sewing machine rattles off and stops',
      'quelle_rohrklopfen':
          'Someone below knocks on a pipe: three times, a pause, three times',
      'quelle_hoererpendelt':
          'Somewhere a dangling receiver is giving the dial tone',
      'quelle_einzeltoene':
          'Somebody is striking single notes, and one of them is out of tune',
      'quelle_marcyszimmer': 'A radio whispers in an empty room',
      'quelle_rohrwand': 'The whole building is breathing in the tubes',
      'quelle_vermittlung':
          'A switchboard hums, and somebody is waiting on every line',
      'quelle_notstrom': 'A generator coughs and goes on humming',
      'quelle_schlafradio':
          'A small radio is broadcasting a hundred people asleep',
      'quelle_rositippt':
          'A typewriter: five strokes, a pause, a few more, a full stop',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get erzaehltiefe_titel => 'Conversations with witnesses';

  @override
  String get erzaehltiefe_aus => 'None';

  @override
  String get erzaehltiefe_kurz => 'Short';

  @override
  String get erzaehltiefe_voll => 'In depth';

  @override
  String get erzaehltiefe_hinweis =>
      'Talk to witnesses on the map. It costs no time and doesn\'t count towards the score.';

  @override
  String get party_befragung_titel => 'Your interviews';

  @override
  String get party_befragung_hinweis =>
      'Tap a question to hear the answer. Claims may be false.';

  @override
  String get party_befragung_hinweis_tisch =>
      'Tap the question you ask at the table. Only the person you question knows the answer.';

  @override
  String get party_befragung_hinweis_druck =>
      'Your interviews are also on your sheet. Ask one of the questions at the table.';

  @override
  String get party_befragung_pflicht => 'Required';

  @override
  String get party_befragung_frei_titel => 'Free choice';

  @override
  String get party_befragung_frei_eine => 'Choose one more interview freely.';

  @override
  String get party_befragung_frei_zwei => 'Choose two more interviews freely.';

  @override
  String get party_befragung_frei_fertig => 'You have made your free choices.';

  @override
  String get party_befragung_vergeben => 'No free choice left';

  @override
  String get party_befragung_thema => 'Topic';

  @override
  String get party_befragung_fragen => 'Your questions';

  @override
  String get party_befragung_antwort => 'Answer';

  @override
  String get party_befragung_nichts =>
      'Nothing new. This person knows nothing more.';

  @override
  String get party_befragung_erledigt => 'Done';

  @override
  String get party_befragung_beantwortet => 'Answered';

  @override
  String get party_befragung_antwort_zeigen => 'Show answer';

  @override
  String party_befragung_geraet(String name) {
    return 'Hand the device to $name for a moment.';
  }

  @override
  String get party_befragung_aufgeschnappt => 'Overheard at the table';

  @override
  String get party_befragung_tisch_titel => 'At the table in this round';

  @override
  String get party_befragung_tisch_hinweis =>
      'Everyone has one conversation. What they say is on their cue sheet.';

  @override
  String get party_befragung_fertig =>
      'All interviews are done. Now you investigate on the map.';

  @override
  String get party_befragung_offen => 'Interviews first, then you can go on.';

  @override
  String get party_befragung_notizen => 'Answers from your interviews';

  @override
  String get party_befragung_erzaehler_notizen => 'Heard from the narrator';

  @override
  String get party_befragung_spickzettel => 'My cue sheet';

  @override
  String get party_befragung_spickzettel_hinweis =>
      'Tap your name. Only you see your sheet for this round.';

  @override
  String get party_befragung_tisch_eigen => 'Your table conversation';

  @override
  String get party_befragung_stichpunkte => 'Key points';

  @override
  String get party_befragung_anspricht => 'Who talks to you';

  @override
  String get party_befragung_niemand => 'Nobody talks to you in this round.';

  @override
  String get party_befragung_dich => 'If the detective questions you';

  @override
  String get party_befragung_sagen => 'What you say';

  @override
  String party_befragung_behaupte(String text) {
    return 'Claim: $text';
  }

  @override
  String get party_befragung_sicher =>
      'The detective questions you in this round.';

  @override
  String get party_befragung_vielleicht =>
      'The detective may choose to question you in this round.';

  @override
  String get party_befragung_entfaellt =>
      'The detective doesn\'t question you in this round.';

  @override
  String party_befragung_fragt(String frage) {
    return 'The detective asks you: $frage';
  }

  @override
  String get party_befragung_runde_eins =>
      'This is your sheet for the first round. You\'ll see the next ones during the rounds themselves.';

  @override
  String get party_befragung_oeffentlich => 'Who the detective questions';

  @override
  String get abend_fortsetzen_veraltet =>
      'This evening comes from an older version of the case file. It can\'t be continued.';

  @override
  String get abend_rollen_titel => 'Roles at the table';

  @override
  String get abend_erzaehler_feld => 'Narrator\'s name (optional)';

  @override
  String get abend_erzaehler_hinweis =>
      'The narrator reads aloud and moves things along. They don\'t investigate.';

  @override
  String get abend_erzaehler_leer =>
      'Without a name, whoever holds the device reads.';

  @override
  String get abend_platz_titel => 'Your seat';

  @override
  String get abend_platz_detektiv => 'Detective';

  @override
  String get abend_platz_erzaehler => 'Narrator';

  @override
  String get abend_platz_hinweis_detektiv =>
      'You investigate. A guest can read aloud.';

  @override
  String get abend_platz_hinweis_erzaehler =>
      'You read aloud and move things along. A guest investigates.';

  @override
  String get abend_start_erzaehler => 'Narrator';

  @override
  String get abend_start_platz => 'Your seat';

  @override
  String get abend_start_ohne => 'nobody';

  @override
  String get erzaehlerpult_titel => 'Narrator\'s desk';

  @override
  String erzaehlerpult_geben(String name) {
    return 'Pass the device to $name.';
  }

  @override
  String erzaehlerpult_nur(String name) {
    return 'Only $name looks at it and reads aloud.';
  }

  @override
  String erzaehlerpult_texte(int anzahl) {
    return 'Texts in this part: $anzahl';
  }

  @override
  String erzaehlerpult_zeigen(String name) {
    return 'I am $name, show me';
  }

  @override
  String get erzaehlerpult_zudecken => 'Read, cover it up';

  @override
  String get aussage_hoeren => 'Listen to the statement';

  @override
  String get aussage_halt => 'Stop';

  @override
  String get vorleser_titel => 'Read aloud';

  @override
  String vorleser_liest(String name) {
    return '$name is reading aloud.';
  }

  @override
  String get vorleser_zuhoeren => 'Listen. The text is only shown there.';

  @override
  String get vorleser_erzaehler => 'The narrator';

  @override
  String vorleser_frist(String name) {
    return '$name is disconnected. You\'ll be reading in a moment.';
  }

  @override
  String vorleser_fuehrt(String name) {
    return '$name moves things along.';
  }

  @override
  String get abend_tausch_hinweis => 'Tap two portraits to swap the names.';

  @override
  String abend_tausch_portraet(String figur) {
    return 'Portrait of $figur: swap names';
  }

  @override
  String get abend_platz_hinweis_allein =>
      'You run the evening as the detective.';

  @override
  String get online_lobby_platz => 'Seat';

  @override
  String get online_lobby_figur => 'Character';

  @override
  String get online_lobby_figur_spielen => 'Play a character';

  @override
  String get online_lobby_zufall => 'Random';

  @override
  String online_lobby_wunsch(String name) {
    return 'Wish: $name';
  }

  @override
  String online_lobby_vergeben(String name) {
    return 'taken by $name';
  }

  @override
  String get online_lobby_gastgeber => 'Host';

  @override
  String online_lobby_wahl_titel(String name) {
    return 'Seat and character: $name';
  }

  @override
  String get online_lobby_wahl_hinweis => 'Choose seat and character';

  @override
  String get online_lobby_detektiv_fehlt =>
      'Choose who investigates first. Tap a seat to do so.';

  @override
  String get online_lobby_gaesteliste => 'Characters from the guest list';

  @override
  String get online_gast_platz_titel => 'Your seat';

  @override
  String get online_gast_figur_titel => 'Your character';

  @override
  String get online_gast_detektiv_text =>
      'You are investigating tonight and don\'t play a character.';

  @override
  String get online_gast_erzaehler_text =>
      'You read aloud and guide everyone through the evening.';

  @override
  String get online_gast_zufall_text => 'Your character is drawn at the start.';

  @override
  String get online_gast_wunsch_titel => 'Your wish';

  @override
  String get online_gast_wunsch_hinweis =>
      'Whoever hands out the characters sees your wish.';

  @override
  String get online_gast_kein_wunsch => 'I don\'t mind';

  @override
  String get online_gast_verteilen_titel => 'Hand out characters';

  @override
  String get online_fehler_sitze => 'The detective is still missing.';

  @override
  String get online_fehler_nur_detektiv => 'Only the detective can do that.';

  @override
  String get online_fehler_nicht_leitung =>
      'Only the person running the evening can do that.';

  @override
  String get online_weiter => 'Next';

  @override
  String get online_erzaehler_hinweis => 'You read aloud and press “Next”.';

  @override
  String get online_sitz_rollen =>
      'Everyone is reading their role. Then it continues.';

  @override
  String get online_wahl_sitz =>
      'The guests are choosing in secret. You don\'t take part in the choice.';

  @override
  String get erzaehler_paket_titel => 'Your narrator pack';

  @override
  String get erzaehler_paket_tisch => 'At the table';

  @override
  String get erzaehler_paket_befragungen => 'Interviews';

  @override
  String get erzaehler_paket_npc => 'Guests nobody plays';

  @override
  String erzaehler_paket_mit(String sprecher, String partner) {
    return '$sprecher with $partner';
  }

  @override
  String get erzaehler_paket_pflicht => 'fixed';

  @override
  String erzaehler_paket_frei(int n) {
    return 'Free choices in this round: $n';
  }

  @override
  String get erzaehler_paket_fragen => 'Questions';

  @override
  String get erzaehler_paket_antwort => 'Answer';

  @override
  String get erzaehler_pult_marke => 'Narrator\'s desk';

  @override
  String get erzaehler_zuschauer_titel => 'What the detective is doing';

  @override
  String get erzaehler_detektiv_waehlt => 'The detective is choosing.';

  @override
  String get erzaehler_detektiv_fertig =>
      'This round\'s investigation is done. You move things along.';

  @override
  String get erzaehler_befragt => 'The detective is questioning the table.';

  @override
  String get erzaehler_anklage_wartet =>
      'The detective is about to make the accusation.';

  @override
  String erzaehler_angeklagt(String name) {
    return 'Accused: $name';
  }

  @override
  String get detektiv_gast_optionen =>
      'Choose a lead. The map shows where it takes you.';

  @override
  String detektiv_gast_karte_spielen(String titel) {
    return 'Play: $titel';
  }

  @override
  String detektiv_gast_karte_gruendlich(String titel) {
    return 'Thorough with a card: $titel';
  }

  @override
  String detektiv_gast_karte_ruf(String titel) {
    return 'With a card: $titel';
  }

  @override
  String get detektiv_gast_unterwegs => 'You are on your way.';

  @override
  String get detektiv_gast_anklage => 'Who do you accuse?';

  @override
  String get detektiv_gast_notizen => 'Your notebook';

  @override
  String get rollen_uebersicht_titel => 'Who does what';

  @override
  String get rollen_uebersicht_oeffnen => 'Who does what?';

  @override
  String get rollen_uebersicht_hinweis => 'One task per part for every seat.';

  @override
  String get uebersicht_weise_solo => 'Alone';

  @override
  String get uebersicht_weise_reihum => 'One device';

  @override
  String get uebersicht_weise_online => 'Own devices';

  @override
  String get uebersicht_sitz_detektiv => 'Detective';

  @override
  String get uebersicht_sitz_erzaehler => 'Narrator';

  @override
  String get uebersicht_sitz_rolle => 'Role';

  @override
  String get uebersicht_sitz_assistenz => 'Assistant';

  @override
  String get uebersicht_sitz_detektiv_kurz =>
      'Investigates and makes the accusation.';

  @override
  String get uebersicht_sitz_erzaehler_kurz =>
      'Reads aloud and moves things along.';

  @override
  String get uebersicht_sitz_rolle_kurz => 'Plays a character with a secret.';

  @override
  String get uebersicht_sitz_assistenz_kurz =>
      'Follows the evening and helps with the dice.';

  @override
  String get uebersicht_phase_rollen => 'Roles';

  @override
  String get uebersicht_phase_intro => 'Opening';

  @override
  String get uebersicht_phase_gespraeche => 'Conversations';

  @override
  String get uebersicht_phase_entscheidungen => 'Investigation';

  @override
  String get uebersicht_phase_gruppenwahl => 'Group choice';

  @override
  String get uebersicht_phase_resuemee => 'Clue and summary';

  @override
  String get uebersicht_phase_anklage => 'Accusation';

  @override
  String get uebersicht_phase_finale => 'Finale and resolution';

  @override
  String get aufgabe_detektiv_rollen => 'Read the detective card';

  @override
  String get aufgabe_detektiv_intro => 'Listen and take first notes';

  @override
  String get aufgabe_detektiv_gespraeche => 'Question three to five people';

  @override
  String get aufgabe_detektiv_entscheidungen => 'Choose leads on the map';

  @override
  String get aufgabe_detektiv_gruppenwahl =>
      'Sort your notes while the group chooses';

  @override
  String get aufgabe_detektiv_resuemee =>
      'Check the clue, sharpen your suspicion';

  @override
  String get aufgabe_detektiv_anklage => 'Accuse one person';

  @override
  String get aufgabe_detektiv_finale =>
      'Read the resolution, collect your reward';

  @override
  String get aufgabe_detektiv_solo_intro => 'Read the opening';

  @override
  String get aufgabe_detektiv_solo_gespraeche =>
      'Question the bots, note the answers';

  @override
  String get aufgabe_detektiv_solo_resuemee => 'Read the clue and the summary';

  @override
  String get aufgabe_erzaehler_rollen =>
      'Wait until everyone has finished reading';

  @override
  String get aufgabe_erzaehler_intro => 'Read the opening aloud';

  @override
  String get aufgabe_erzaehler_gespraeche =>
      'Read the start of the round aloud, guide the conversations';

  @override
  String get aufgabe_erzaehler_entscheidungen => 'Follow the detective\'s path';

  @override
  String get aufgabe_erzaehler_gruppenwahl => 'Call for the secret choice';

  @override
  String get aufgabe_erzaehler_resuemee =>
      'Read the clue and the summary aloud';

  @override
  String get aufgabe_erzaehler_anklage => 'Call for the accusation';

  @override
  String get aufgabe_erzaehler_finale =>
      'Read the finale and the resolution aloud';

  @override
  String get aufgabe_erzaehler_reihum =>
      'Open the desk, read aloud, cover it up';

  @override
  String get aufgabe_rolle_rollen => 'Read your own role in secret';

  @override
  String get aufgabe_rolle_intro => 'Listen and get into character';

  @override
  String get aufgabe_rolle_gespraeche =>
      'Hold your table conversation, answer questions';

  @override
  String get aufgabe_rolle_entscheidungen =>
      'Guess along, roll when it\'s your turn';

  @override
  String get aufgabe_rolle_gruppenwahl => 'Choose A or B in secret';

  @override
  String get aufgabe_rolle_resuemee => 'Listen and protect your own secret';

  @override
  String get aufgabe_rolle_anklage => 'Defend yourself or cast suspicion';

  @override
  String get aufgabe_rolle_finale => 'Hear the resolution, collect your reward';

  @override
  String get aufgabe_assistenz_rollen => 'Get to know the table';

  @override
  String get aufgabe_assistenz_intro => 'Listen and feel the suspense';

  @override
  String get aufgabe_assistenz_gespraeche => 'Follow who is talking to whom';

  @override
  String get aufgabe_assistenz_entscheidungen => 'Roll when it\'s your turn';

  @override
  String get aufgabe_assistenz_gruppenwahl => 'Follow how the choice is going';

  @override
  String get aufgabe_assistenz_resuemee => 'Listen and guess along';

  @override
  String get aufgabe_assistenz_anklage => 'Guess who did it';

  @override
  String get aufgabe_assistenz_finale =>
      'Read the resolution, collect your reward';

  @override
  String get erzaehlerpult_handy => 'Read on my own phone';

  @override
  String get begleiter_titel => 'Narrator on their own phone';

  @override
  String begleiter_anleitung(String name) {
    return '$name opens Mordakte, taps “Join” in the agency and enters this code.';
  }

  @override
  String get begleiter_hinweis =>
      'After that, the texts appear only on the phone. This device shows who is reading.';

  @override
  String begleiter_liest(String name) {
    return '$name is now reading on their own phone.';
  }

  @override
  String get begleiter_fehler =>
      'This device can\'t reach the game server. Keep reading at the desk or try again.';

  @override
  String get begleiter_nochmal => 'Try again';

  @override
  String get begleiter_zurueck => 'Back to the evening';

  @override
  String get begleiter_beenden => 'Read at the desk again';

  @override
  String begleiter_handy_hinweis(String name) {
    return 'The text is on $name\'s phone.';
  }

  @override
  String get online_lobby_gastgeber_platz =>
      'You need a seat too. Tap your card to choose one.';

  @override
  String get druck_datei_laedt => 'Creating the file …';

  @override
  String druck_datei_teilen(String datei) {
    return 'Share: $datei';
  }

  @override
  String druck_datei_laden(String datei) {
    return 'Download: $datei';
  }

  @override
  String get druck_datei_teilen_kurz => 'Share';

  @override
  String get druck_datei_laden_kurz => 'Download';

  @override
  String druck_datei_gespeichert(String datei) {
    return 'Saved: $datei';
  }

  @override
  String get druck_datei_fehler => 'That didn\'t work. Please try again.';

  @override
  String get druck_je_person => 'Send role booklets one by one';

  @override
  String get druck_je_person_hinweis =>
      'Each person gets only their own booklet. The booklets only work with this case code.';

  @override
  String druck_senden_an(String name) {
    return 'Send to $name';
  }

  @override
  String druck_rollenheft_von(String name) {
    return 'Role booklet $name';
  }

  @override
  String get druck_erzaehlerheft_hinweis =>
      'For the narrator: everything to read aloud, the table and the answers for the interviews. The detective doesn\'t read it.';

  @override
  String get druck_erzaehlerakte_hinweis =>
      'For the person who narrates: background and connections of every character. The file never names the culprit. Give it only to this person.';

  @override
  String druck_kammer_hinweis(String personen, String rollen) {
    return 'For $personen people: $rollen roles, detective and narrator. Print everything single-sided, without reading it. The front of the narrator\'s booklet tells you who gets what and what to cut, fold and seal.';
  }

  @override
  String get druck_kammer_je_person_hinweis =>
      'Each role gets only its own booklet and action card in advance. The detective gets the detective\'s sheet, the narrator gets the narrator\'s booklet. The solution booklet stays sealed.';

  @override
  String druck_zusatzheft_von(String name) {
    return 'Extra booklet $name';
  }

  @override
  String get detektei_akte_vorher => 'Before the evening';

  @override
  String get detektei_akte_steckbriefe => 'Character profiles & overview';

  @override
  String get steckbrief_titel => 'Character profiles & overview';

  @override
  String get steckbrief_hinweis =>
      'For the weeks before the evening: no secrets and no case code. You can send all of it to everyone.';

  @override
  String get steckbrief_personen => 'How many of you are there?';

  @override
  String get steckbrief_personen_offen => 'We don\'t know yet';

  @override
  String get steckbrief_personen_fest => 'It\'s settled';

  @override
  String steckbrief_personen_wert(String anzahl) {
    return '$anzahl people at the table, plus the detective';
  }

  @override
  String get steckbrief_dateien => 'To send out';

  @override
  String get steckbrief_gaeste => 'Guest list';

  @override
  String get steckbrief_gaeste_hinweis =>
      'Enter who plays which character. On the evening, the names are already filled in.';

  @override
  String get steckbrief_gast_neu => 'Add a guest';

  @override
  String get steckbrief_gast_name => 'Name';

  @override
  String get steckbrief_gast_ohne => 'No character yet';

  @override
  String steckbrief_gast_nicht_dabei(String anzahl) {
    return 'Not included with $anzahl people';
  }

  @override
  String get steckbrief_gast_entfernen => 'Remove guest';

  @override
  String get steckbrief_senden => 'Send profile';

  @override
  String steckbrief_von(String figur) {
    return 'Profile of $figur';
  }

  @override
  String online_lobby_gaesteliste_weg(int anzahl, String figuren) {
    return 'Not included with $anzahl roles: $figuren.';
  }

  @override
  String get online_ermittlung_wartet_leitung => 'The host is choosing …';

  @override
  String get online_abstecher_leitung => 'The host is exploring a place.';

  @override
  String get online_zug_aktion_leitung => 'The host is on the way …';

  @override
  String get online_tischruf_wartet_leitung =>
      'Bad luck. The host decides what happens next.';

  @override
  String get online_fund_wartet_leitung => 'The host is reading the find.';

  @override
  String get online_anklage_wartet_leitung =>
      'The host is about to accuse one of these people.';

  @override
  String get online_platz_neu_detektiv => 'You are the detective now.';

  @override
  String get online_platz_neu_erzaehler => 'You are the one reading aloud now.';

  @override
  String online_platz_neu_rolle(String figur) {
    return 'You are playing $figur now.';
  }

  @override
  String get online_platz_neu_assistenz => 'You are watching now.';

  @override
  String online_ohne_weiter(String name) {
    return 'Carry on without $name';
  }

  @override
  String online_fuer_wuerfeln(String name) {
    return 'Roll for $name';
  }

  @override
  String get online_nicht_warten => 'Stop waiting';

  @override
  String online_detektiv_weg(String name) {
    return '$name is the detective and is disconnected. If $name doesn\'t come back, pass on the detective\'s seat.';
  }

  @override
  String get online_detektiv_weitergeben => 'Pass on the detective\'s seat';

  @override
  String get online_detektiv_wer => 'Who takes over the investigation?';

  @override
  String online_detektiv_wer_hinweis(String name) {
    return 'Whoever takes over swaps seats with $name.';
  }

  @override
  String get online_detektiv_ich => 'I\'ll investigate myself';

  @override
  String online_detektiv_neu(String name) {
    return '$name is the detective now.';
  }

  @override
  String get party_runde_plus => 'Add five minutes';

  @override
  String get party_runde_weiterlaufen => 'Let the clock run on';

  @override
  String get party_runde_angehalten => 'Paused';

  @override
  String party_runde_stellt(String name) {
    return '$name sets the clock.';
  }

  @override
  String get party_intro_naechstes => 'Next picture';

  @override
  String get fallwand => 'Case wall';

  @override
  String get fallwand_titel => 'The case wall';

  @override
  String get fallwand_tipp =>
      'Tap a person to light up only the findings about them.';

  @override
  String get anklage_vortreten => 'Face the suspects';

  @override
  String get aufloesung_alle => 'Everyone at a glance';

  @override
  String get wand_zurueck => 'Back';

  @override
  String get runde_an_den_tisch => 'To the table';

  @override
  String get runde_erzaehler_nochmal => 'Narrator again';

  @override
  String get pinnwand_hinweis =>
      'A thread leads to everyone named on the note. It is not a verdict.';

  @override
  String get aufloesung_entlastet => 'Cleared';

  @override
  String get aufloesung_ueberfuehrt => 'Caught';

  @override
  String get aufloesung_uebersehen => 'Missed';

  @override
  String party_intro_bild(String nr, String anzahl) {
    return 'Picture $nr of $anzahl';
  }

  @override
  String get rundgang_vorspiel => 'Prelude';

  @override
  String get rundgang_morgen => 'The morning';

  @override
  String rundgang_marke(String teil, String uhrzeit) {
    return '$teil · $uhrzeit';
  }

  @override
  String rundgang_station(String nr, String anzahl) {
    return 'Stop $nr of $anzahl';
  }

  @override
  String get rundgang_weiter => 'Next stop';

  @override
  String get rundgang_zur_einleitung => 'On to the introduction';

  @override
  String get rundgang_zum_schluss => 'On to the ending';

  @override
  String get rundgang_ueberspringen => 'Skip the tour';

  @override
  String rundgang_fuehrt(String name) {
    return '$name leads the tour.';
  }

  @override
  String get rundgang_laeuft_vorspiel => 'The prelude is under way.';

  @override
  String get rundgang_laeuft_morgen => 'The morning is under way.';

  @override
  String get rundgang_karte_semantik =>
      'Map of the tour. The detective walks to the next stop.';

  @override
  String get einstimmung_vorgeschichte => 'The story so far';

  @override
  String get einstimmung_vorstellung => 'Meet the guests';

  @override
  String einstimmung_zaehler(String teil, String nr, String von) {
    return '$teil · $nr of $von';
  }

  @override
  String get einstimmung_weiter => 'Next';

  @override
  String get einstimmung_zum_vorspiel => 'On to the prelude';

  @override
  String get einstimmung_ueberspringen_vorgeschichte => 'Skip the story so far';

  @override
  String get einstimmung_ueberspringen_vorstellung => 'Skip meeting the guests';

  @override
  String einstimmung_gespielt_von(String name) {
    return 'played by $name';
  }

  @override
  String einstimmung_app_spielt(String name) {
    return 'The app plays $name';
  }

  @override
  String get einstimmung_du_bist_dran => 'It\'s your turn';

  @override
  String einstimmung_fuehrt(String name) {
    return '$name leads the warm-up.';
  }

  @override
  String get einstimmung_laeuft => 'The warm-up is under way.';

  @override
  String get abend_einstimmung_titel => 'Warm-up';

  @override
  String get abend_einstimmung_schalter =>
      'The story so far and meeting the guests';

  @override
  String get abend_einstimmung_hinweis =>
      'Before the opening: first the story so far, then every character is introduced.';

  @override
  String abend_einstimmung_dauer(int minuten) {
    return 'Takes about $minuten minutes.';
  }

  @override
  String get abend_start_einstimmung => 'Warm-up';

  @override
  String get abend_einstimmung_an => 'The story so far and meeting the guests';

  @override
  String get abend_einstimmung_aus => 'Straight to the opening';

  @override
  String get uebersicht_phase_einstimmung => 'Warm-up';

  @override
  String get aufgabe_detektiv_einstimmung =>
      'Listen and get to know the guests';

  @override
  String get aufgabe_erzaehler_einstimmung =>
      'Read the story so far, introduce the characters';

  @override
  String get aufgabe_rolle_einstimmung =>
      'Listen and get to know the other characters';

  @override
  String get aufgabe_assistenz_einstimmung => 'Listen and get to know everyone';

  @override
  String get erzaehlerakte_titel => 'Narrator\'s file';

  @override
  String get erzaehlerakte_eintrag =>
      'Background and connections of every character';

  @override
  String erzaehlerakte_fuer(String name) {
    return 'For $name';
  }

  @override
  String get erzaehlerakte_reiter_figuren => 'Characters';

  @override
  String get erzaehlerakte_reiter_netz => 'Connections';

  @override
  String get erzaehlerakte_netz_tipp => 'Tap a character to see their ties.';

  @override
  String get erzaehlerakte_netz_alle => 'All ties';

  @override
  String get erzaehlerakte_pdf => 'As PDF';

  @override
  String erzaehlerakte_figur_semantik(String name, int anzahl) {
    return '$name, $anzahl ties';
  }

  @override
  String get online_uhr_titel => 'Time for this round';

  @override
  String get online_uhr_start => 'Start clock';

  @override
  String get online_uhr_pause => 'Stop clock';

  @override
  String get online_uhr_um => 'Time is up.';

  @override
  String get online_detektiv_wer_figuren =>
      'Anyone playing a character keeps it. You can take over yourself, or someone without a character can.';

  @override
  String get abend_fassung_titel => 'Length of the evening';

  @override
  String get abend_fassung_kurz => 'Short evening';

  @override
  String get abend_fassung_lang => 'Long evening';

  @override
  String abend_fassung_mit_dauer(String fassung, int minuten) {
    return '$fassung · approx. $minuten min';
  }

  @override
  String get abend_fassung_hinweis_kurz => 'The usual evening at the table.';

  @override
  String get abend_fassung_hinweis_lang =>
      'Explore the castle, courtyard and garden.';

  @override
  String abend_dauer_ca(int minuten) {
    return 'Whole evening: approx. $minuten min';
  }

  @override
  String get abend_dauer_lang_hinweis =>
      'The clock runs for the whole exploration.';

  @override
  String abend_ca_minuten(int minuten) {
    return 'approx. $minuten min';
  }

  @override
  String get abend_start_fassung => 'Evening';

  @override
  String get abend_moment_titel => 'Your Moment';

  @override
  String get abend_moment_schalter => 'Secret moves in every round';

  @override
  String get abend_moment_hinweis =>
      'Each role makes a secret move that shapes dice, time and rumours. Off: group choice as usual.';

  @override
  String get abend_start_moment => 'Your Moment';

  @override
  String get abend_moment_an => 'on';

  @override
  String get abend_moment_aus => 'off';

  @override
  String get aufgabe_rolle_moment =>
      'Hold your conversation, make your secret move';

  @override
  String get aufgabe_detektiv_tischwerte =>
      'Read the table values, decide the call together after bad luck';

  @override
  String get aufgabe_erzaehler_folgen =>
      'Read the consequences aloud when the investigation begins';

  @override
  String get moment_titel => 'Your Moment';

  @override
  String get moment_hinweis =>
      'One after another, each person makes a secret move. Only then does it continue.';

  @override
  String moment_zeile(String zustand) {
    return 'Your Moment: $zustand';
  }

  @override
  String get moment_offen => 'open';

  @override
  String get moment_fertig => 'done';

  @override
  String get moment_alle => 'Everyone has had their Moment.';

  @override
  String get moment_solo => 'The app\'s roles make their own moves.';

  @override
  String moment_weitergeben(String name) {
    return 'Pass the device to $name.';
  }

  @override
  String moment_zeig_her(String name) {
    return 'I am $name, show me';
  }

  @override
  String get moment_zurueck => 'Back';

  @override
  String get moment_erfahren => 'What you have learned';

  @override
  String get moment_nichts => 'You learned nothing this time.';

  @override
  String get moment_ziele => 'Your goals';

  @override
  String moment_stern(int nr) {
    return 'Star $nr';
  }

  @override
  String get moment_stand_offen => 'open';

  @override
  String get moment_stand_erreicht => 'achieved';

  @override
  String get moment_stand_verloren => 'lost';

  @override
  String get moment_zug_waehlen => 'Your move';

  @override
  String get moment_einmal => 'Already played';

  @override
  String get moment_gesperrt => 'Not possible right now';

  @override
  String get moment_ich_selbst => 'Myself';

  @override
  String get moment_keine_ahnung => 'No idea';

  @override
  String get moment_bestaetigen => 'That\'s my move';

  @override
  String get moment_wie_letzte => 'Same as last round';

  @override
  String moment_zug_auf(String zug, String name) {
    return '$zug: $name';
  }

  @override
  String moment_dein_zug(String zug) {
    return 'Your move: $zug';
  }

  @override
  String get moment_abgewartet => 'waited';

  @override
  String get moment_erklaerung_1 => 'Each round you make one secret move';

  @override
  String get moment_erklaerung_2 => 'It shapes dice, time and rumours';

  @override
  String get moment_erklaerung_3 => 'Two stars are your secret goals';

  @override
  String get moment_gezogen_online =>
      'Your move is set. You can change it until the consequences are read.';

  @override
  String get moment_aufruf_knopf => 'Last call';

  @override
  String get moment_aufruf_hinweis => 'Not everyone has had their Moment yet.';

  @override
  String moment_aufruf_laeuft(int sekunden) {
    return 'Last call: $sekunden seconds left';
  }

  @override
  String get moment_aufruf_vorbei =>
      'Anyone who hasn\'t moved by now sits this round out.';

  @override
  String get moment_warten => 'Everyone is having their Moment.';

  @override
  String get einfluss_folgen_titel => 'The consequences of your Moment';

  @override
  String get einfluss_folgen_weiter => 'To the investigation';

  @override
  String get einfluss_blasen_titel => 'Whispered at the table';

  @override
  String get einfluss_tisch => 'Table';

  @override
  String get einfluss_umweg => 'Detour';

  @override
  String get einfluss_randnotiz => 'Note in the margin';

  @override
  String einfluss_ausgepackt(String name) {
    return 'Came clean: $name';
  }

  @override
  String get einfluss_leisten_titel => 'Mood at the table';

  @override
  String get einfluss_zusammenhalt => 'Unity';

  @override
  String get einfluss_spuk => 'Spooks';

  @override
  String einfluss_leiste_stand(int wert, int max) {
    return '$wert of $max';
  }

  @override
  String get einfluss_ereignisse_titel => 'What happened in this round';

  @override
  String get einfluss_nachgereicht_titel => 'Now visible';

  @override
  String einfluss_nachfrage_offen(int n) {
    return 'Follow-up questions left: $n';
  }

  @override
  String get einfluss_nachfrage_waehlen =>
      'Which choice do you want to ask about?';

  @override
  String get einfluss_nachfrage_knopf => 'Follow up';

  @override
  String get einfluss_protokoll_titel => 'Record of the night';

  @override
  String einfluss_runde(int nr) {
    return 'Round $nr';
  }

  @override
  String get einfluss_bot => 'App';

  @override
  String get einfluss_sterne_titel => 'Stars of the night';

  @override
  String get einfluss_tipps_titel => 'Secret tips';

  @override
  String get einfluss_punkte => 'Points';

  @override
  String get einfluss_tischbonus => 'Table bonus';

  @override
  String get einfluss_endwert => 'Final score';

  @override
  String get einfluss_tafel_titel => 'Moves in this round';

  @override
  String get einfluss_tafel_hinweis =>
      'For your eyes only. Never read this aloud.';

  @override
  String get einfluss_tafel_leer => 'Nobody has moved yet.';

  @override
  String get einfluss_verzoegert => 'The facts come in the interim summary.';

  @override
  String get abend_start_laenge => 'Length';

  @override
  String get streifzug_titel => 'Exploration';

  @override
  String get streifzug_ansprechen => 'Talk';

  @override
  String streifzug_uhr_rest(String zeit) {
    return '$zeit left';
  }

  @override
  String get streifzug_abkuerzen => 'Shorten';

  @override
  String get streifzug_zur_entscheidung => 'To the decision';

  @override
  String get streifzug_los => 'Let\'s go';

  @override
  String get streifzug_zur_karte => 'Back to the map';

  @override
  String get streifzug_weiter_erkunden => 'Keep exploring';

  @override
  String get streifzug_rueckweg => 'Back to the cellar …';

  @override
  String get streifzug_unterwegs => 'On the way …';

  @override
  String get streifzug_befragungen_fertig =>
      'All interviews for this round are done.';

  @override
  String get streifzug_moment_fehlt =>
      'All interviews are done. Some secret moves are still missing.';

  @override
  String streifzug_moment_offen(String namen) {
    return 'Still to go: $namen';
  }

  @override
  String get streifzug_zu_momenten => 'To the secret moves';

  @override
  String streifzug_triff(String name, String ort) {
    return 'Meet $name $ort';
  }

  @override
  String get streifzug_antwort_offen => 'Answer still to come';

  @override
  String get streifzug_frei => 'Free choice';

  @override
  String get streifzug_entscheidung_wartet =>
      'The next decision is waiting in the cellar.';

  @override
  String get streifzug_deckel_titel => 'Time for the table';

  @override
  String get streifzug_deckel_1 => 'You\'ve explored enough in this round.';

  @override
  String get streifzug_deckel_2 =>
      'Now it\'s all about the group and the table.';

  @override
  String get streifzug_deckel_3 => 'Interviews continue.';

  @override
  String streifzug_erkunde(String ort) {
    return 'Explore: $ort';
  }

  @override
  String get streifzug_tisch => 'At the table';

  @override
  String get streifzug_tisch_unter => 'Conversations and cue sheets';

  @override
  String get streifzug_rundenstart => 'Start of the round';

  @override
  String get streifzug_rundenstart_unter => 'Narrator and clock';

  @override
  String get streifzug_abschnitt_treffen => 'Who will you meet?';

  @override
  String get streifzug_abschnitt_orte => 'What will you look at?';

  @override
  String get streifzug_uhr_start => 'Start the round clock';

  @override
  String get streifzug_uhr_titel => 'Round clock';

  @override
  String get streifzug_impuls_titel => 'At the table now';

  @override
  String get streifzug_impuls_leer =>
      'Nobody is talking to them at the table right now.';

  @override
  String get streifzug_laeuft_titel => 'Exploration under way';

  @override
  String get streifzug_laeuft_text => 'The detective is roaming the castle.';

  @override
  String streifzug_trifft_dich(String ort) {
    return 'The detective meets you $ort.';
  }

  @override
  String streifzug_trifft(String name, String ort) {
    return 'Meets $name $ort.';
  }

  @override
  String streifzug_ist(String ort) {
    return 'Now: $ort';
  }

  @override
  String get streifzug_im_keller => 'In the cellar';

  @override
  String get streifzug_zuschauer_titel => 'The detective\'s exploration';

  @override
  String common_nummer(String nr) {
    return 'No. $nr';
  }

  @override
  String common_zitat(String text) {
    return '“$text”';
  }

  @override
  String get rechner_titel => 'Display';

  @override
  String get rechner_vollbild => 'Full screen';

  @override
  String get rechner_vollbild_an => 'Full screen is on';

  @override
  String get rechner_vollbild_aus => 'Full screen is off';

  @override
  String get rechner_vollbild_verlassen => 'Leave full screen';

  @override
  String get rechner_ruhig => 'Less motion';

  @override
  String get rechner_ruhig_an => 'Less motion is on';

  @override
  String get rechner_ruhig_aus => 'Less motion is off';

  @override
  String get rechner_groesse => 'Size of text and cards';

  @override
  String get rechner_beenden => 'Quit game';

  @override
  String get rechner_beenden_titel => 'Calling it a night?';

  @override
  String get rechner_beenden_text => 'Your progress is saved.';

  @override
  String get rechner_beenden_nein => 'Keep playing';

  @override
  String get rechner_tasten => 'Keys';

  @override
  String get rechner_taste_waehlen => 'select';

  @override
  String get rechner_taste_druecken => 'press';

  @override
  String get rechner_taste_zurueck => 'back';

  @override
  String get rechner_taste_pause => 'Pause the evening';

  @override
  String get rechner_taste_laufen => 'walk';

  @override
  String get rechner_taste_ansprechen => 'talk, search';

  @override
  String get rechner_taste_pfeile => 'Arrows';

  @override
  String get rechner_taste_eingabe => 'Enter';

  @override
  String get rechner_taste_kreuz => 'D-pad';

  @override
  String get rechner_taste_stick => 'Stick';

  @override
  String get rechner_taste_liste => 'options on the map';

  @override
  String get rechner_taste_notizbuch => 'notebook on the map';

  @override
  String get rechner_karte_hinweis =>
      'Click a glowing target, or walk there with W A S D and press E. The mouse wheel brings the scene closer.';

  @override
  String get verlauf_titel => 'The evening';

  @override
  String get verlauf_rollen => 'Roles';

  @override
  String get verlauf_auftakt => 'Opening';

  @override
  String get verlauf_anklage => 'Accusation';

  @override
  String get verlauf_aufloesung => 'Solution';

  @override
  String verlauf_runde(int nr) {
    return 'Round $nr';
  }

  @override
  String get sprache_titel => 'Language';

  @override
  String sprache_fehlt(String akten) {
    return 'Still in German: $akten';
  }

  @override
  String get schreibmaschine_tippen => 'Type';

  @override
  String get schreibmaschine_leer => 'Space';

  @override
  String get schreibmaschine_loeschen => 'Delete';

  @override
  String get schreibmaschine_umschalten => 'Shift';

  @override
  String get schreibmaschine_fertig => 'Done';

  @override
  String wahrheit_titel(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '4': 'Four Truths',
      'other': '$n Truths',
    });
    return '$_temp0';
  }

  @override
  String get wahrheit_titel_eine => 'What Happened Next';

  @override
  String wahrheit_hinweis_start(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '4': 'four people',
      'other': '$n people',
    });
    return 'In this case it could have been $_temp0. Who it was changes from evening to evening. Each of them has an epilogue here. It opens as soon as you accuse the right person.';
  }

  @override
  String get wahrheit_hinweis_weiter =>
      'Next time it will usually be somebody else. But you can never be sure.';

  @override
  String get wahrheit_hinweis_alle =>
      'All the epilogues are open. Nobody knows more about this case.';

  @override
  String get wahrheit_hinweis_eine =>
      'This is what happened afterwards. The epilogue opens as soon as you accuse the right person.';

  @override
  String get wahrheit_hinweis_eine_offen =>
      'The epilogue is open. Tap the picture to read it.';

  @override
  String wahrheit_stand(int geloest, int n) {
    return '$geloest of $n solved';
  }

  @override
  String get wahrheit_versiegelt => 'Sealed';

  @override
  String get wahrheit_entwischt => 'Got away';

  @override
  String get wahrheit_lesen => 'Read';

  @override
  String get wahrheit_weglegen => 'Close';

  @override
  String wahrheit_umschlag_offen(String name) {
    return 'Epilogue: $name';
  }

  @override
  String get nachspiel_marke => 'Epilogue';

  @override
  String get nachspiel_zu => 'Stays shut until you accuse the right person';

  @override
  String get tipp_verstanden => 'Got it';

  @override
  String get tipp_zuhoeren_titel => 'Just listen for now';

  @override
  String get tipp_zuhoeren =>
      'Everyone here tells their own version of the night. Not all of it is true. If something sounds fishy, say: I don\'t believe that. In the end you\'ll find out if you were right.';

  @override
  String get tipp_fragen_titel => 'You ask the questions';

  @override
  String get tipp_fragen =>
      'Tap a question and the answer appears below it. Not all of it is true. You can read every answer again later in your notebook.';

  @override
  String get tipp_gespraech_titel => 'Now it’s your turn to talk';

  @override
  String get tipp_gespraech =>
      'You hold these conversations yourselves, around the table or on a video call. Who talks to whom is listed further down. The clock is only a guide. Move on whenever you are ready.';

  @override
  String get tipp_karte_titel => 'Several leads, one choice';

  @override
  String tipp_karte(String solo) {
    String _temp0 = intl.Intl.selectLogic(solo, {
      'ja': 'For every question, several leads glow on the map. You can only follow one of them, and the case can still be solved. Night minutes are game time. They only pass when you do something.',
      'other': 'For every question, several leads glow on the map. You can only follow one of them, and the case can still be solved. Night minutes are game time. They only pass when you do something.',
    });
    return '$_temp0';
  }

  @override
  String get tipp_wuerfel_titel => 'No need to fear bad luck';

  @override
  String tipp_wuerfel(String solo) {
    String _temp0 = intl.Intl.selectLogic(solo, {
      'ja': 'The die only decides how much time a find costs. After bad luck you try again, and the third attempt succeeds at the latest. You also get a token. It makes a later roll better.',
      'other': 'The die only decides how much time a find costs. After bad luck you try again, and the third attempt succeeds at the latest. You also get a token. It makes a later roll better.',
    });
    return '$_temp0';
  }

  @override
  String get tipp_wahl_titel => 'To help or not to help?';

  @override
  String tipp_wahl(String solo) {
    String _temp0 = intl.Intl.selectLogic(solo, {
      'ja': 'Everyone at the table secretly decides whether to help you. If enough of them do, the next clue is true. If not, it may lead you astray.',
      'other': 'Everyone secretly decides whether to help with the search. If enough of you do, the next clue is true. If not, it may lead you astray.',
    });
    return '$_temp0';
  }

  @override
  String get tipp_resuemee_titel => 'One round down';

  @override
  String tipp_resuemee(String solo) {
    String _temp0 = intl.Intl.selectLogic(solo, {
      'ja': 'This is who is still a suspect after everything you have found. What people merely claimed does not count here.',
      'other': 'This is who is still a suspect after everything you have found. What people merely claimed does not count here.',
    });
    return '$_temp0';
  }

  @override
  String get tipp_anklage_titel => 'No need to rush';

  @override
  String tipp_anklage(String solo) {
    String _temp0 = intl.Intl.selectLogic(solo, {
      'ja': 'One of these four people did it. Look up what you have found in your notebook. If you get it wrong, you will still learn the whole truth at the end.',
      'other': 'One of these four people did it. Look up what you have found in your notebook. If you get it wrong, you will still learn the whole truth at the end.',
    });
    return '$_temp0';
  }

  @override
  String get tipp_schalter_titel => 'First time playing?';

  @override
  String get tipp_schalter => 'Hints for newcomers';

  @override
  String get tipp_schalter_hinweis =>
      'Small notes explain whatever comes up for the first time.';

  @override
  String get kostprobe_hoeren => 'Listen to a taster';

  @override
  String get tipp_gast_rolle_titel => 'For your eyes only';

  @override
  String get tipp_gast_rolle =>
      'This is your character for tonight. You don’t have to learn anything by heart. Keep what you are hiding to yourself. You can look everything up again later under “My role”.';

  @override
  String get tipp_gast_vorlesen_titel => 'You read aloud';

  @override
  String get tipp_gast_vorlesen =>
      'Read the text aloud and take your time. When it is time to move on, tap the button at the bottom. All the other devices turn the page with you.';

  @override
  String get tipp_gast_gespraech_titel => 'Now it’s your turn to talk';

  @override
  String get tipp_gast_gespraech =>
      'Talk to the people on your cards, at the table or on a video call. Say what is on the card in your own words. Nobody expects a stage play.';

  @override
  String get tipp_gast_fragen_titel => 'You ask the questions';

  @override
  String get tipp_gast_fragen =>
      'Tap a question and ask it aloud, at the table or on a video call. If the app plays a person, their answer appears right below. Not all of it is true.';

  @override
  String get tipp_gast_ermittlung_titel => 'Do join in';

  @override
  String get tipp_gast_ermittlung =>
      'One person looks for the clues, and you see every step here. Say aloud what you make of it. Sometimes it is your turn to roll the dice. Then a button appears here.';

  @override
  String get tipp_gast_karte_titel => 'Several leads, one choice';

  @override
  String get tipp_gast_karte =>
      'Every question comes with several leads. You can only follow one of them, and the case can still be solved. Do ask the others what they think. Night minutes are game time. They only pass when you do something.';

  @override
  String get tipp_gast_wahl_titel => 'To help or not to help?';

  @override
  String get tipp_gast_wahl =>
      'Only you can see what you choose. If enough people help, the next clue is true. If not, it may lead the others astray. Choose whatever suits your character.';

  @override
  String get tipp_gast_anklage_titel => 'Say who you suspect';

  @override
  String get tipp_gast_anklage =>
      'The accusation is about to be made. Say aloud who you think it was. If you have something to hide, feel free to point elsewhere. After that you will all learn the whole truth.';

  @override
  String get pult_titel => 'Sound desk';

  @override
  String get pult_oeffnen => 'Open the sound desk';

  @override
  String get pult_werbung =>
      'Music, sound effects and, if you like, a narrator’s voice for your evening on paper.';

  @override
  String get pult_hinweis =>
      'Turn the volume up, put the device on the table and tap where you are in the evening. The music follows. If you like, the app reads out what the narrator would read.';

  @override
  String get pult_ankommen => 'Arriving and setting up';

  @override
  String get pult_ablauf => 'How the evening goes';

  @override
  String get pult_vorgeschichte => 'Backstory';

  @override
  String get pult_vorstellung => 'Round of introductions';

  @override
  String get pult_tat => 'Moment of the crime';

  @override
  String get pult_tat_hinweis =>
      'Switch off the lights before you start the audio scene.';

  @override
  String get pult_auftrag => 'The task and the floor plan';

  @override
  String get pult_pause => 'Break';

  @override
  String get pult_tipp => 'Guessing round';

  @override
  String get pult_anklage => 'Accusation';

  @override
  String get pult_aufloesung => 'Solution';

  @override
  String get pult_ausklang => 'Winding down';

  @override
  String get pult_lesen_beginn => 'Read the opening';

  @override
  String get pult_lesen_schluss => 'Read the ending';

  @override
  String get pult_lesen_hoerspiel => 'Start the audio scene';

  @override
  String get pult_lesen_lageplan => 'Explain the floor plan';

  @override
  String get pult_lesen_marker => 'Have the markers placed';

  @override
  String get pult_lesen_streifen => 'Explain the witness strips';

  @override
  String get pult_geraeusche => 'Sound effects';

  @override
  String get pult_g_donner => 'Thunder';

  @override
  String get pult_g_klopfen => 'Knocking';

  @override
  String get pult_g_tuer => 'Creaky door';

  @override
  String get pult_g_schritte => 'Steps upstairs';

  @override
  String get pult_g_kette => 'Chain';

  @override
  String get pult_g_kauz => 'Owl';

  @override
  String get pult_g_knall => 'Bang';

  @override
  String get pult_g_scheppern => 'Clatter';

  @override
  String get pult_g_uhr => 'Tower clock';

  @override
  String get pult_g_telefon => 'Telephone';

  @override
  String get pult_g_streichholz => 'Match';

  @override
  String get pult_g_fund => 'Evidence!';

  @override
  String pult_runde(String nr) {
    return 'Round $nr';
  }

  @override
  String get einladung_titel => 'Invite your guests';

  @override
  String get einladung_text =>
      'A voice message for your guests, half a minute long. You add when and where you are meeting.';

  @override
  String get einladung_hoeren => 'Listen to the invitation';

  @override
  String get einladung_senden => 'Send the invitation';

  @override
  String get einladung_name => 'Invitation';

  @override
  String einladung_datei(String titel) {
    return 'Invitation $titel';
  }

  @override
  String get tonprobe_hoeren => 'Try the voice';

  @override
  String get pult_zeitansage => 'Announce the time left';

  @override
  String get klare_schrift => 'Clear font';

  @override
  String get klare_schrift_an => 'Clear font is on';

  @override
  String get klare_schrift_aus => 'Clear font is off';

  @override
  String ermittler_er(String titel) {
    return '$titel (he)';
  }

  @override
  String ermittler_sie(String titel) {
    return '$titel (she)';
  }

  @override
  String get druckspiel_hinweis =>
      'How it works:\n1. Set the number of people and the detective.\n2. Tap “Everything in one file”.\n3. Print single-sided without reading along.\nThe host booklet guides you through the evening.';

  @override
  String druckspiel_personen(String rollen, String detektiv) {
    return '$rollen roles, $detektiv and host';
  }

  @override
  String get druckspiel_fall => 'The case';

  @override
  String druckspiel_fall_hinweis(String code) {
    return 'Case code $code. It decides who did it and is remembered, so a booklet you reprint later still matches the others.';
  }

  @override
  String get druckspiel_fall_neu => 'Draw a new case';

  @override
  String get abend_druck_papier_hinweis =>
      'You play this evening entirely on paper; the app doesn\'t accompany it. Set the number of people and the detective in the print folder, where the PDFs are made.';

  @override
  String get druck_spielleitungsheft_hinweis =>
      'For the person reading aloud: every text to read out and how the table is run. The solution isn\'t in it.';

  @override
  String get teilen_rechner_titel => 'Your final report';

  @override
  String teilen_rechner_bild(String ordner) {
    return 'The picture is in the folder “$ordner”.';
  }

  @override
  String get teilen_rechner_text =>
      'The text for it has been copied. Just paste it into your group.';

  @override
  String get teilen_rechner_oeffnen => 'Open picture';

  @override
  String get teilen_bild_speichern => 'Save picture';

  @override
  String get kopieren_selbst_titel => 'To copy';

  @override
  String get kopieren_selbst =>
      'Copying didn’t work here. Select the text and copy it yourself.';

  @override
  String get fehler_blatt =>
      'Something went wrong here. Go back or restart the game. An evening in progress stays saved.';

  @override
  String get protokoll_text =>
      'Is something not working? The error log helps to find the cause. It stays on this computer until you send it to someone.';

  @override
  String get protokoll_zeigen => 'Show log';

  @override
  String get kombinieren_titel => 'Who draws the conclusions?';

  @override
  String get kombinieren_hilfe => 'The summary helps';

  @override
  String get kombinieren_hilfe_hinweis =>
      'After each round the summary says who is still under suspicion.';

  @override
  String kombinieren_selbst(String solo) {
    String _temp0 = intl.Intl.selectLogic(solo, {
      'ja': 'I\'ll work it out myself',
      'other': 'We\'ll work it out ourselves',
    });
    return '$_temp0';
  }

  @override
  String kombinieren_selbst_hinweis(String solo) {
    String _temp0 = intl.Intl.selectLogic(solo, {
      'ja': 'For people who like a puzzle. The summary names no suspects, and you fill in the investigation sheet yourself.',
      'other': 'For people who like a puzzle. The summary names no suspects, and you fill in the investigation sheet yourselves.',
    });
    return '$_temp0';
  }

  @override
  String resuemee_selbst(String solo) {
    String _temp0 = intl.Intl.selectLogic(solo, {
      'ja': 'This time nobody tells you who is still under suspicion. Check your notebook and fill in the investigation sheet.',
      'other': 'This time nobody tells you who is still under suspicion. Check the notebook and fill in the investigation sheet together.',
    });
    return '$_temp0';
  }

  @override
  String bogen_hinweis(String solo) {
    return 'The crosses come from what you have found. Tap a name to strike it out.';
  }

  @override
  String bogen_hinweis_selbst(String solo) {
    return 'If a find fits a person, tick the box here. Tap a name to strike it out.';
  }

  @override
  String bogen_feld(String name, String art) {
    return '$name, $art';
  }

  @override
  String bogen_streichen(String name) {
    return 'Strike out $name';
  }

  @override
  String bogen_gestrichen(String name) {
    return '$name, struck out';
  }

  @override
  String get gastgeber_titel => 'Ideas for your evening';

  @override
  String get gastgeber_zettel =>
      'Food, decorations, clothes and music to go with this case, plus a checklist.';

  @override
  String get gastgeber_ansehen => 'See the ideas';

  @override
  String get gastgeber_essen => 'Food and drink';

  @override
  String get gastgeber_deko => 'Decorations';

  @override
  String get gastgeber_kleidung => 'What to wear';

  @override
  String get gastgeber_klang => 'Light and sound';

  @override
  String get gastgeber_einfach => 'If you are short of time';

  @override
  String get gastgeber_plan => 'Checklist';

  @override
  String get gastgeber_plan_hinweis =>
      'Tap whatever is done. This device remembers it.';

  @override
  String get gastgeber_plan_wochen => 'Two weeks before';

  @override
  String get gastgeber_plan_tag => 'The day before';

  @override
  String get gastgeber_plan_stunde => 'An hour before';

  @override
  String get gastgeber_plan_start => 'When everyone is there';

  @override
  String get gastgeber_schritt_einladen =>
      'Invite your guests and tell them when the evening starts.';

  @override
  String get gastgeber_schritt_steckbriefe =>
      'Send out the character sheets so that everyone has time for their costume.';

  @override
  String get gastgeber_schritt_fragen =>
      'Ask about allergies and what people like to eat.';

  @override
  String get gastgeber_schritt_einkaufen =>
      'Go shopping and cook anything that can wait overnight.';

  @override
  String get gastgeber_schritt_geraete =>
      'Charge phones and tablets. If you are playing on paper, print the folder now.';

  @override
  String get gastgeber_schritt_tisch =>
      'Arrange the chairs so that everyone can see each other.';

  @override
  String get gastgeber_schritt_licht =>
      'Dim the lights, but leave enough to read by.';

  @override
  String get gastgeber_schritt_strom =>
      'Put chargers, pens and paper on the table.';

  @override
  String get gastgeber_schritt_essen =>
      'Eat first, then investigate. Nobody can read their role with their hands full.';

  @override
  String get gastgeber_schritt_pause =>
      'Say right at the start that anyone may ask for a break.';

  @override
  String get gastgeber_drucken => 'Everything as a sheet to print';

  @override
  String get gastkarte_titel => 'Invitation card';

  @override
  String get gastkarte_hinweis =>
      'Fill in when and where you\'re meeting. The card updates as you type and gives nothing away about the case.';

  @override
  String get gastkarte_wann => 'When';

  @override
  String get gastkarte_wann_beispiel => 'Saturday, 7 pm';

  @override
  String get gastkarte_wo => 'Where';

  @override
  String get gastkarte_wo_beispiel => 'My living room';

  @override
  String get gastkarte_kleidung => 'Dress code';

  @override
  String get gastkarte_kleidung_beispiel => 'Come as you are';

  @override
  String get gastkarte_dazu => 'Anything else';

  @override
  String get gastkarte_dazu_beispiel => 'Come hungry!';

  @override
  String get gastkarte_worum =>
      'A murder mystery evening with Mordakte: we solve a case together. Everyone plays a role, no experience needed.';

  @override
  String get gastkarte_bild => 'Card as a picture';

  @override
  String get gastkarte_nachricht => 'Share as a message';

  @override
  String get gastkarte_kopieren => 'Copy as text';

  @override
  String get gastkarte_kopiert => 'The invitation is on your clipboard.';

  @override
  String get gastkarte_vorschau => 'Preview of the invitation card';

  @override
  String get gastkarte_schreiben => 'Write an invitation';

  @override
  String gastkarte_betreff(String titel) {
    return 'Invitation: $titel';
  }

  @override
  String get tagesfall_titel => 'Case of the day';

  @override
  String get tagesfall_zettel => 'Two minutes, three statements, one lie.';

  @override
  String get tagesfall_loesen => 'Solve the case';

  @override
  String get tagesfall_ansehen => 'Look at it again';

  @override
  String get tagesfall_anleitung =>
      'Read closely and tap a person. You have two tries.';

  @override
  String get tagesfall_waehlen => 'Choose a person';

  @override
  String get tagesfall_ehrlich => 'Honest';

  @override
  String get tagesfall_ueberfuehrt => 'Caught';

  @override
  String get tagesfall_sofort => 'Saw right through it!';

  @override
  String get tagesfall_mit_hinweis => 'Solved with a hint.';

  @override
  String get tagesfall_entwischt => 'Got away this time.';

  @override
  String get tagesfall_morgen => 'The next case arrives at midnight.';

  @override
  String get tagesfall_rueckblick => 'The last few days';

  @override
  String get tagesfall_offen => 'still open';

  @override
  String get tagesfall_teilen => 'Pass the case on';

  @override
  String get tagesfall_kopieren => 'Copy the case as text';

  @override
  String get tagesfall_kopiert =>
      'The case is on your clipboard, without the solution.';

  @override
  String get tagesfall_teilen_sofort => 'I saw right through it. Can you?';

  @override
  String get tagesfall_teilen_hinweis => 'I needed a hint. Do you?';

  @override
  String get tagesfall_teilen_entwischt =>
      'The culprit got away from me. Can you do better?';

  @override
  String get tagesfall_fehler => 'The case can\'t be opened right now.';

  @override
  String tagesfall_zitat(String text) {
    return '“$text”';
  }

  @override
  String tagesfall_irrtum(String name) {
    return '$name is telling the truth.';
  }

  @override
  String tagesfall_anklagen(String name) {
    return 'Accuse $name';
  }

  @override
  String tagesfall_serie(int tage) {
    String _temp0 = intl.Intl.pluralLogic(
      tage,
      locale: localeName,
      other: '$tage days',
      one: '1 day',
    );
    return 'Solved $_temp0 in a row';
  }

  @override
  String get titel_taste => 'Press any key';

  @override
  String detektei_akte_stand(int abende, int punkte) {
    String _temp0 = intl.Intl.pluralLogic(
      abende,
      locale: localeName,
      other: 'best $punkte out of 9',
      one: '$punkte out of 9',
    );
    return '$_temp0';
  }

  @override
  String get solo_genug_gehoert =>
      'You\'ve heard what matters. Now you decide on the map.';

  @override
  String get solo_am_rande => 'Overheard in passing';

  @override
  String solo_am_rande_hinweis(int anzahl) {
    String _temp0 = intl.Intl.pluralLogic(
      anzahl,
      locale: localeName,
      other:
          '$anzahl conversations in which nobody says anything about the night.',
      one: 'One conversation in which nobody says anything about the night.',
    );
    return '$_temp0 Listen in if you\'d like to get to know these people better.';
  }

  @override
  String solo_am_rande_wer(String name, String partner) {
    return '$name with $partner';
  }

  @override
  String get karte_hinweis_auf => 'Show instructions';

  @override
  String get karte_hinweis_zu => 'Hide instructions';

  @override
  String get solo_notiert => 'For the notebook';

  @override
  String get solo_zweifeln => 'I don\'t believe that';

  @override
  String get solo_glauben => 'I do believe it after all';

  @override
  String get solo_zweifel_stempel => 'A fib?';

  @override
  String get flunkern_titel => 'Who was fibbing?';

  @override
  String flunkern_zahl(int n, int alle) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'You saw through $n of $alle fibs.',
      zero: 'You didn\'t doubt any of the $alle fibs.',
    );
    return '$_temp0';
  }

  @override
  String get flunkern_geheimnis =>
      'Whoever got away with it keeps their secret. Next time you\'ll say: I don\'t believe that.';

  @override
  String get flunkern_durchschaut => 'caught out';

  @override
  String get flunkern_davongekommen => 'got away with it';

  @override
  String get flunkern_gestimmt => 'That was true';

  @override
  String get start_spielen => 'Play';

  @override
  String get start_ansehen => 'View case';

  @override
  String start_akte_nummer(String n) {
    return 'Case $n';
  }

  @override
  String get start_eigener_abend => 'Plan your own evening';

  @override
  String get handgriff_hand => 'Hand';

  @override
  String get handgriff_lupe => 'Magnifier';

  @override
  String get handgriff_lampe => 'Lamp';

  @override
  String get handgriff_uv => 'UV light';

  @override
  String get handgriff_pinsel => 'Brush';

  @override
  String get handgriff_tipp => 'Hint';

  @override
  String handgriff_tasten_bewegen(String pfeile) {
    return '$pfeile move';
  }

  @override
  String handgriff_tasten_anfassen(String druck) {
    return '$druck touch';
  }

  @override
  String handgriff_tasten_druecken(String druck) {
    return '$druck press';
  }

  @override
  String get handgriff_taste_blaettern => 'Page Up, Down';

  @override
  String get handgriff_tasten_scharf => 'focus';

  @override
  String get handgriff_tasten_waehlen => 'choose';

  @override
  String get handgriff_tasten_drehen => 'turn';

  @override
  String get handgriff_tasten_tippen => 'type';

  @override
  String get handgriff_tasten_nehmen => 'take';

  @override
  String get handgriff_tasten_schieben => 'slide';

  @override
  String get handgriff_tasten_fragen => 'ask';

  @override
  String get handgriff_tasten_spielen => 'play';

  @override
  String get handgriff_tasten_hoeren => 'listen';

  @override
  String get handgriff_tasten_spulen => 'hold to wind';

  @override
  String get handgriff_tasten_hinstellen => 'place';

  @override
  String get handgriff_tasten_weiter => 'next';

  @override
  String get handgriff_tasten_uhrzeit => 'time';

  @override
  String get handgriff_tasten_klopfen => 'knock';

  @override
  String handgriff_tasten_ziehen(String druck, String pfeile) {
    return 'hold $druck and $pfeile to drag';
  }

  @override
  String get handgriff_abgeben_titel => 'Shall someone else have a go?';

  @override
  String get handgriff_abgeben_text =>
      'Nobody has to do everything themselves. Someone with a steady hand will see to it, and the story goes on.';

  @override
  String get handgriff_abgeben_leise =>
      'Nobody has to do everything themselves. Someone with quieter shoes will go for you, and you will hear every word.';

  @override
  String get handgriff_abgeben_ja => 'Yes, please';

  @override
  String get handgriff_abgeben_nein => 'I’ll keep going';

  @override
  String get handgriff_zurueck => 'Back';

  @override
  String get handgriff_sichern => 'Secure';

  @override
  String get handgriff_weiter => 'Continue';

  @override
  String get handgriff_genug => 'Done';

  @override
  String get handgriff_alles => 'Everything secured';

  @override
  String get handgriff_geschafft => 'Solved';

  @override
  String get handgriff_tipp_offen => 'Take a closer look here.';

  @override
  String get handgriff_tipp_unter => 'Something is hidden under this.';

  @override
  String get handgriff_tipp_lupe => 'That is tiny. Use the magnifier.';

  @override
  String get handgriff_tipp_lampe => 'Hold the lamp beside it, at an angle.';

  @override
  String get handgriff_tipp_uv =>
      'You can\'t see anything here with the naked eye. Use the UV light.';

  @override
  String get handgriff_tipp_pinsel => 'Gently brush this clear.';

  @override
  String get handgriff_brief_hilfe =>
      'Drag the pieces together. Tap to turn them.';

  @override
  String get handgriff_brief_lesen =>
      'Which passage gives something away? Tap it.';

  @override
  String get handgriff_brief_nichts => 'Nothing unusual about that.';

  @override
  String get handgriff_tipp_lege => 'This piece belongs here.';

  @override
  String get handgriff_tipp_lies => 'Read this passage once more.';

  @override
  String get handgriff_abdruck_hilfe =>
      'Dust with the brush. Tap a clear print to lift it.';

  @override
  String get handgriff_abdruck_verwischt => 'Smudged. That one is no use.';

  @override
  String get handgriff_abdruck_vergleichen =>
      'Whose is it? Both magnifiers show the same spot.';

  @override
  String get handgriff_abdruck_falsch =>
      'The ridges run differently. That is another finger.';

  @override
  String get handgriff_abdruck_doch => 'Look closer. One card matches.';

  @override
  String get handgriff_abdruck_passt => 'Match';

  @override
  String get handgriff_abdruck_keiner => 'No match';

  @override
  String get handgriff_abdruck_fremd => 'Not on file';

  @override
  String get handgriff_abdruck_tatort => 'From the scene';

  @override
  String get handgriff_vorige => 'Previous';

  @override
  String get handgriff_naechste => 'Next';

  @override
  String get handgriff_tipp_staub => 'Dust here.';

  @override
  String get handgriff_tipp_abziehen => 'This one is clear enough. Tap it.';

  @override
  String get handgriff_tipp_karte => 'This card is ruled out.';

  @override
  String get handgriff_tat_hilfe =>
      'Drag every figure into place, one time after another.';

  @override
  String get handgriff_tat_aussagen => 'Statements';

  @override
  String get handgriff_tat_los => 'Play';

  @override
  String handgriff_tat_woanders(String zeit, String name) {
    return '$zeit: $name was somewhere else.';
  }

  @override
  String handgriff_tat_fehlt(String zeit, String name) {
    return '$zeit: $name is still missing.';
  }

  @override
  String handgriff_tat_nichthier(String zeit, String name) {
    return '$zeit: $name wasn\'t here at all.';
  }

  @override
  String get handgriff_tat_stimmt => 'That\'s how it happened';

  @override
  String handgriff_tipp_figur(String name) {
    return '$name belongs here at this time.';
  }

  @override
  String handgriff_tipp_weg(String name) {
    return '$name wasn\'t here at this time.';
  }

  @override
  String handgriff_stand(int n, int m) {
    return '$n of $m';
  }

  @override
  String get zettel_titel => 'Under the table';

  @override
  String get zettel_knopf => 'Notes and shouts';

  @override
  String zettel_fuer_dich(int zahl) {
    String _temp0 = intl.Intl.pluralLogic(
      zahl,
      locale: localeName,
      other: '$zahl notes for you',
      one: 'A note for you',
    );
    return '$_temp0';
  }

  @override
  String get zettel_unterwegs => 'A note is being passed under the table.';

  @override
  String get zettel_alle_offen => 'All notes are on the table';

  @override
  String get zettel_alle_titel => 'Tonight\'s notes';

  @override
  String get zettel_alle_keine => 'Tonight, everything stayed above the table.';

  @override
  String get zettel_post => 'For you';

  @override
  String get zettel_auffalten => 'Unfold note';

  @override
  String get zettel_schreiben => 'Pass a note';

  @override
  String get zettel_hinweis =>
      'The table only sees that a note is on its way. Notes may lie.';

  @override
  String zettel_rest(int zahl) {
    String _temp0 = intl.Intl.pluralLogic(
      zahl,
      locale: localeName,
      other: '$zahl notes left this round',
      one: 'One note left this round',
      zero: 'No notes left this round',
    );
    return '$_temp0';
  }

  @override
  String get zettel_an => 'To whom?';

  @override
  String get zettel_was => 'What does it say?';

  @override
  String get zettel_wer => 'Who do you mean?';

  @override
  String get zettel_wo => 'Which place?';

  @override
  String get zettel_unterschreiben => 'Sign with your name';

  @override
  String get zettel_zustecken => 'Pass it on';

  @override
  String get zettel_zugesteckt => 'Passed on.';

  @override
  String get zettel_ohne_namen => 'Unsigned';

  @override
  String zettel_runde(int runde) {
    return 'Round $runde';
  }

  @override
  String zettel_von_an(String von, String an) {
    return '$von to $an';
  }

  @override
  String zettel_an_gelesen(String name) {
    return '$name has read your note';
  }

  @override
  String zettel_an_ungelesen(String name) {
    return '$name hasn\'t read your note yet';
  }

  @override
  String get zettel_satz_weissWas => 'I know what you did.';

  @override
  String get zettel_satz_luegst => 'You\'re lying.';

  @override
  String get zettel_satz_schweige => 'I won\'t say a word. Not yet.';

  @override
  String get zettel_satz_angebot => 'I have a proposal for you.';

  @override
  String get zettel_satz_hilfe => 'Help me and I\'ll help you.';

  @override
  String get zettel_satz_zusammen => 'Let\'s stick together.';

  @override
  String get zettel_satz_beobachtet => 'You\'re being watched.';

  @override
  String get zettel_satz_ablenken => 'Distract the others.';

  @override
  String get zettel_satz_verzeih => 'I\'m sorry.';

  @override
  String get zettel_satz_danke => 'Thank you. I won\'t forget this.';

  @override
  String get zettel_satz_ja => 'Yes.';

  @override
  String get zettel_satz_nein => 'No.';

  @override
  String zettel_satz_traueNicht(String figur) {
    return 'Don\'t trust $figur.';
  }

  @override
  String zettel_satz_luegt(String figur) {
    return '$figur is lying.';
  }

  @override
  String zettel_satz_gesehen(String figur) {
    return 'I saw $figur.';
  }

  @override
  String zettel_satz_fragNoch(String figur) {
    return 'Ask $figur again.';
  }

  @override
  String zettel_satz_treffen(String ort) {
    return 'Meeting place: $ort.';
  }

  @override
  String zettel_satz_schauNach(String ort) {
    return 'Take another look. Place: $ort.';
  }

  @override
  String zettel_satz_warDort(String figur, String ort) {
    return '$figur was there. Place: $ort.';
  }

  @override
  String get ruf_titel => 'Call out';

  @override
  String get ruf_oh => 'Oho!';

  @override
  String get ruf_verdacht => 'Suspicious!';

  @override
  String get ruf_unsinn => 'Nonsense!';

  @override
  String get ruf_bravo => 'Bravo!';

  @override
  String get ruf_ruhe => 'Quiet!';

  @override
  String get online_fehler_zettel_leer => 'You have no notes left this round.';

  @override
  String get online_fehler_zu_schnell =>
      'One moment, you can call out again shortly.';

  @override
  String get profil_reiter_detektiv => 'Detective';

  @override
  String get profil_reiter_musik => 'Music';

  @override
  String get profil_reiter_einstellungen => 'Settings';

  @override
  String get profil_geschichte_abzeichen => 'Badges of the long story';

  @override
  String get profil_medaillen => 'Medals';

  @override
  String get profil_fach_kleidung => 'Clothes';

  @override
  String get profil_fach_gesicht => 'Face';

  @override
  String get profil_fach_haare => 'Hair';

  @override
  String get profil_wuerfeln => 'Roll a random look';

  @override
  String get profil_schal => 'Scarf';

  @override
  String get profil_zuege => 'Features';

  @override
  String get profil_zuege_markant => 'Angular';

  @override
  String get profil_zuege_weich => 'Soft';

  @override
  String get profil_haut => 'Skin tone';

  @override
  String get profil_bart => 'Beard';

  @override
  String get profil_bart_ohne => 'None';

  @override
  String get profil_bart_schnurrbart => 'Moustache';

  @override
  String get profil_bart_vollbart => 'Full beard';

  @override
  String get profil_brille => 'Glasses';

  @override
  String get profil_frisur => 'Hairstyle';

  @override
  String get profil_haarfarbe => 'Hair colour';

  @override
  String get profil_frisur_kurz => 'Short';

  @override
  String get profil_frisur_seitenscheitel => 'Parting';

  @override
  String get profil_frisur_zurueck => 'Slicked';

  @override
  String get profil_frisur_locken => 'Curls';

  @override
  String get profil_frisur_lang => 'Long';

  @override
  String get profil_frisur_zopf => 'Ponytail';

  @override
  String get profil_frisur_glatze => 'Bald';

  @override
  String profil_ton(int n) {
    return 'Shade $n';
  }

  @override
  String get karten_blatt_vorige => 'Previous card';

  @override
  String get karten_blatt_naechste => 'Next card';

  @override
  String get handgriff_dietrich_hilfe => 'Hold a pin and push it up slowly.';

  @override
  String get handgriff_dietrich_locker =>
      'That one is still loose. Another pin is binding.';

  @override
  String get handgriff_dietrich_klemmt =>
      'This one is binding. Keep pushing until it clicks.';

  @override
  String get handgriff_dietrich_klick => 'Click. Let go now.';

  @override
  String get handgriff_dietrich_zuweit => 'Too far. A pin has dropped again.';

  @override
  String get handgriff_tipp_stift =>
      'This pin is binding. Push it up to the line.';

  @override
  String get handgriff_tresor_hilfe =>
      'Turn slowly and listen for the loud click.';

  @override
  String get handgriff_tresor_code => 'Dial the numbers one after the other.';

  @override
  String get handgriff_tresor_rechts => 'Turn right';

  @override
  String get handgriff_tresor_links => 'Turn left';

  @override
  String get handgriff_tresor_nehmen => 'Here';

  @override
  String get handgriff_tresor_sitzt =>
      'That number is set. Now the other way round.';

  @override
  String get handgriff_tresor_nichts => 'Nothing clicks here. Keep looking.';

  @override
  String get handgriff_tresor_falsch =>
      'The handle won\'t move. Start again from the beginning.';

  @override
  String get handgriff_tresor_schnell =>
      'Too fast. You can\'t hear anything like that.';

  @override
  String get handgriff_notizen => 'Notes';

  @override
  String handgriff_tipp_zahl(String von, String bis) {
    return 'Listen between $von and $bis.';
  }

  @override
  String handgriff_tipp_code(String nr, String zahl) {
    return 'Number $nr is $zahl.';
  }

  @override
  String get schleichen_lauschen_naeher =>
      'Get closer, but stay out of the yellow fields of view.';

  @override
  String get schleichen_lauschen_weiter =>
      'You can hear every word. Stay where you are.';

  @override
  String get schleichen_gleich => 'Someone is about to turn round!';

  @override
  String get schleichen_gesehen => 'Get out of sight, quick!';

  @override
  String get schleichen_folgen_weiter =>
      'Stay on their trail, but not too close.';

  @override
  String schleichen_folgen_naeher(String name) {
    return 'Hurry, or $name will be gone.';
  }

  @override
  String schleichen_folgen_kalt(String name) {
    return 'You are losing $name. Follow the footprints!';
  }

  @override
  String get schleichen_belauscht => 'You heard it all.';

  @override
  String schleichen_gefolgt(String name) {
    return 'Now you know where $name was going.';
  }

  @override
  String get schleichen_entdeckt => 'You have been spotted.';

  @override
  String schleichen_verloren(String name) {
    return '$name has vanished.';
  }

  @override
  String get selbst_knopf => 'Look for yourself';

  @override
  String get selbst_folge =>
      'Without a hint it counts as a success, with a hint as a partial success.';

  @override
  String get selbst_folge_gruendlich =>
      'You are searching thoroughly: one hint is free.';

  @override
  String get selbst_gefunden => 'Found it yourself, without any help';

  @override
  String get selbst_mit_hilfe => 'Found it yourself, with a little help';

  @override
  String get selbst_protokoll => 'looked for yourself';

  @override
  String get handgriff_band_hilfe =>
      'A clock is ticking in the background. Where it stumbles, a piece of tape is missing.';

  @override
  String get handgriff_band_schnitt => 'Cut here';

  @override
  String get handgriff_band_nichts =>
      'The clock runs evenly here. Keep looking.';

  @override
  String get handgriff_band_gefunden => 'Yes. Someone made a cut here.';

  @override
  String get handgriff_band_schnipsel =>
      'Which scrap fits? Listen to the clock.';

  @override
  String get handgriff_band_kleben => 'Splice it in';

  @override
  String get handgriff_band_falsch =>
      'The clock still stumbles. It’s a different one.';

  @override
  String get handgriff_band_langsam => 'Slow';

  @override
  String get handgriff_band_tipp => 'Somewhere in this bright stretch.';

  @override
  String get handgriff_band_tipp_teil => 'Listen to this one again.';

  @override
  String get handgriff_band_ganz => 'And now all of it, with no gap.';

  @override
  String get handgriff_klavier_hilfe =>
      'Listen, then play it back. It gets a little longer each time.';

  @override
  String get handgriff_klavier_hoeren => 'Listen';

  @override
  String get handgriff_klavier_nochmal => 'Once more';

  @override
  String get handgriff_klavier_du => 'Your turn.';

  @override
  String get handgriff_klavier_falsch => 'Just off. Listen again.';

  @override
  String get handgriff_klavier_weiter => 'Good. And on.';

  @override
  String get handgriff_klavier_tipp => 'This key comes next.';

  @override
  String get handgriff_stimme_hilfe =>
      'Turn until all the lamps are green. For the speed, both waves must lie on top of each other.';

  @override
  String get handgriff_stimme_tempo => 'Speed';

  @override
  String get handgriff_stimme_rauschen => 'Hiss';

  @override
  String get handgriff_stimme_brummen => 'Hum';

  @override
  String get handgriff_stimme_klar => 'Now the voice is clear.';

  @override
  String get handgriff_stimme_weiter => 'Compare';

  @override
  String get handgriff_stimme_frage => 'Who is that on the phone?';

  @override
  String get handgriff_stimme_vergleich =>
      'Pick a voice. If the lines run on across the seam, it’s the same person.';

  @override
  String get handgriff_stimme_anruf => 'Call';

  @override
  String get handgriff_stimme_keine => 'None of them';

  @override
  String get handgriff_stimme_wahl => 'That’s the voice';

  @override
  String get handgriff_stimme_falsch => 'No. Nothing lines up at the seam.';

  @override
  String get handgriff_stimme_tipp_tempo => 'Turn the speed to the golden dot.';

  @override
  String get handgriff_stimme_tipp_regler =>
      'Turn this knob to the golden dot.';

  @override
  String get handgriff_stimme_tipp_weg => 'You can cross one voice off.';

  @override
  String get pult_reiter_ablauf => 'Evening';

  @override
  String get pult_naechster => 'Next step';

  @override
  String get notizbuch_alle => 'All';

  @override
  String get notizbuch_aussagen => 'Statements';

  @override
  String get notizbuch_funde => 'Finds';

  @override
  String get notizbuch_wuerfe => 'Rolls';

  @override
  String get notizbuch_filter =>
      'Tap a face to read only what that person says or what concerns them.';

  @override
  String notizbuch_nichts(String name) {
    return 'Nothing about $name here yet.';
  }

  @override
  String get tagesfall_markieren => 'Tap a sentence to highlight it.';

  @override
  String get handgriff_reihe_hilfe => 'Drag the notes into the right order.';

  @override
  String get handgriff_faeden_hilfe =>
      'Use threads to connect what belongs together.';

  @override
  String handgriff_stempel_hilfe(int anzahl) {
    String _temp0 = intl.Intl.pluralLogic(
      anzahl,
      locale: localeName,
      other: 'Stamp the $anzahl answers that fit.',
      two: 'Stamp the two answers that fit.',
      one: 'Stamp the one answer that fits.',
    );
    return '$_temp0';
  }

  @override
  String get handgriff_stempel_voll =>
      'Take one stamp mark off first. Tap it to do that.';

  @override
  String handgriff_stempel_an(String text) {
    return '$text, stamped';
  }

  @override
  String handgriff_faden_an(String karte, String andere) {
    return '$karte, connected to: $andere';
  }

  @override
  String get handgriff_wand_pruefen => 'Check';

  @override
  String get handgriff_wand_nicht => 'Something does not fit yet.';

  @override
  String get handgriff_tipp_reihe => 'Everything with a golden pin is right.';

  @override
  String get handgriff_tipp_faden =>
      'The thread with the golden pins is right.';

  @override
  String get handgriff_tipp_faellt => 'A wrong note has fallen off.';

  @override
  String get handgriff_raedchen_hilfe =>
      'Turn the wheels, then press the hasp.';

  @override
  String handgriff_raedchen(int n) {
    return 'Wheel $n';
  }

  @override
  String get handgriff_oeffnen => 'Open';

  @override
  String get handgriff_tipp_raedchen =>
      'The wheel with the golden rim is right.';

  @override
  String get handgriff_scheibe_hilfe =>
      'Turn the inner disc until you can read the text.';

  @override
  String get handgriff_scheibe => 'Cipher disc';

  @override
  String handgriff_tipp_scheibe(String buchstabe) {
    return 'The first word begins with $buchstabe.';
  }

  @override
  String get handgriff_tipp_scheibe_da => 'Now you can read it.';

  @override
  String get einsatz_plakat => 'Everyone is asleep. Almost everyone.';

  @override
  String einsatz_umfang(int anzahl) {
    String _temp0 = intl.Intl.pluralLogic(
      anzahl,
      locale: localeName,
      other: '$anzahl nights',
      one: 'One night',
    );
    return '$_temp0 of sneaking, solo';
  }

  @override
  String get einsatz_titel => 'Night jobs';

  @override
  String get einsatz_einleitung =>
      'Some things you only learn while everyone is asleep. In alone, out unseen.';

  @override
  String einsatz_nacht(int nummer) {
    return 'Night $nummer';
  }

  @override
  String get einsatz_beginnen => 'Slip inside';

  @override
  String get einsatz_nochmal => 'Once more';

  @override
  String get einsatz_weiter => 'Continue';

  @override
  String get einsatz_naechste => 'Next night';

  @override
  String get einsatz_alle => 'All night jobs';

  @override
  String get einsatz_abbrechen => 'Give up';

  @override
  String get einsatz_abbruch_frage =>
      'Give up this night job? What you have done so far is lost.';

  @override
  String get einsatz_dableiben => 'Keep sneaking';

  @override
  String get einsatz_ausgang => 'The way out';

  @override
  String get einsatz_hinaus => 'Slip out';

  @override
  String get einsatz_jetzt_hinaus => 'All done. Now out, unseen.';

  @override
  String get einsatz_ducken => 'Crouch';

  @override
  String get einsatz_aufrecht => 'Stand up';

  @override
  String get einsatz_muenze => 'Throw a coin';

  @override
  String einsatz_muenzen(int anzahl) {
    String _temp0 = intl.Intl.pluralLogic(
      anzahl,
      locale: localeName,
      other: '$anzahl coins',
      one: 'One coin',
      zero: 'No coins left',
    );
    return '$_temp0';
  }

  @override
  String get einsatz_muenze_hilfe =>
      'Press and hold the floor to throw to that exact spot.';

  @override
  String get einsatz_radio => 'Switch on the radio';

  @override
  String get einsatz_fernseher => 'Switch on the television';

  @override
  String get einsatz_klavier => 'Press a key';

  @override
  String get einsatz_uhr => 'Set it to strike';

  @override
  String get einsatz_abstellen => 'Switch off';

  @override
  String get einsatz_aufschliessen => 'Unlock';

  @override
  String get einsatz_schloss => 'Work the lock';

  @override
  String get einsatz_ruetteln => 'Rattle it';

  @override
  String get einsatz_verschlossen => 'Locked. This needs a key.';

  @override
  String get einsatz_licht_an => 'Light on';

  @override
  String get einsatz_licht_aus => 'Light out';

  @override
  String get einsatz_oeffnen => 'Open';

  @override
  String get einsatz_schliessen => 'Close';

  @override
  String get einsatz_nachsehen => 'Look inside';

  @override
  String get einsatz_nehmen => 'Take it';

  @override
  String get einsatz_legen => 'Put it down';

  @override
  String get einsatz_ansehen => 'Look at it';

  @override
  String einsatz_im_raum(String raum, String ziel) {
    return '$ziel  ·  $raum';
  }

  @override
  String get einsatz_erwischt => 'Caught';

  @override
  String get einsatz_erwischt_text =>
      'They put you out on the doorstep. Luckily nobody looked in your pockets.';

  @override
  String get einsatz_erwischt_muede =>
      'After all the excitement the guards are tired. They do not see as far now and are slower to notice you.';

  @override
  String get einsatz_geschafft => 'Done';

  @override
  String get einsatz_stern_ungesehen => 'Nobody recognised you';

  @override
  String einsatz_stern_zeit(String zeit) {
    return 'Under $zeit';
  }

  @override
  String get einsatz_stern_funde => 'Every curiosity found';

  @override
  String einsatz_deine_zeit(String zeit) {
    return 'Your time: $zeit';
  }

  @override
  String einsatz_bestzeit(String zeit) {
    return 'Best time $zeit';
  }

  @override
  String get einsatz_neue_bestzeit => 'New best time';

  @override
  String einsatz_kleinigkeit(int alle, int nummer) {
    return 'Curiosity $nummer of $alle';
  }

  @override
  String einsatz_kleinigkeiten(int alle, int nummer) {
    return 'Curiosities $nummer of $alle';
  }

  @override
  String get einsatz_gewarnt =>
      'Someone saw you last night. Tonight the house is on its guard.';

  @override
  String einsatz_verschlossen_bis(int nummer) {
    return 'Finish night $nummer first';
  }

  @override
  String einsatz_sterne(int alle, int anzahl) {
    return '$anzahl of $alle stars';
  }

  @override
  String get einsatz_hilfe_titel => 'How to stay unseen';

  @override
  String get einsatz_hilfe_ducken =>
      'Crouching, nobody hears you. Upright you are fast, but loud on wood and gravel.';

  @override
  String get einsatz_hilfe_licht =>
      'In the dark, guards see only half as far. Lamps can be put out.';

  @override
  String get einsatz_hilfe_laerm =>
      'A radio, a clock or a thrown coin draws a guard away.';

  @override
  String get einsatz_hilfe_flucht =>
      'Spotted? Run round a corner and hide. You are only caught when they reach you.';

  @override
  String get einsatz_laedt => 'The house goes dark …';

  @override
  String get einsatz_fehler => 'This night job cannot be opened right now.';

  @override
  String get einsatz_status_ruhig => 'Nobody suspects a thing';

  @override
  String get einsatz_status_sucht => 'Someone is checking';

  @override
  String get einsatz_status_jagt => 'They are after you';

  @override
  String get einsatz_status_versteckt => 'Hidden';

  @override
  String get ermittlung_weiter => 'Continue';

  @override
  String get ermittlung_schliessen => 'Close';

  @override
  String get ermittlung_neu_notiert => 'New in your notebook';

  @override
  String get ermittlung_weitergehen => 'Move on';

  @override
  String get ermittlung_zeigen => 'Show something';

  @override
  String get ermittlung_sprechen => 'Talk';

  @override
  String get ermittlung_ding_oeffnen => 'Open';

  @override
  String get ermittlung_ding_schliessen => 'Close';

  @override
  String get ermittlung_ding_nachsehen => 'Look inside';

  @override
  String get ermittlung_ding_aufraeumen => 'Tidy up';

  @override
  String get ermittlung_ding_licht_aus => 'Light out';

  @override
  String get ermittlung_ding_licht_an => 'Light on';

  @override
  String get ermittlung_ding_probieren => 'Rattle it';

  @override
  String get ermittlung_verhoer => 'Confront';

  @override
  String ermittlung_runde(int runde, int gesamt) {
    return 'Round $runde of $gesamt';
  }

  @override
  String ermittlung_geduld(int rest, int gesamt) {
    return 'Patience: $rest of $gesamt';
  }

  @override
  String get ermittlung_verhoer_anleitung =>
      'One sentence isn’t true. Tap them, listen, and watch the face.';

  @override
  String get ermittlung_hilfe => 'Hint';

  @override
  String get ermittlung_mehr_hilfe => 'Another hint';

  @override
  String get ermittlung_stockt => 'Stuck? There is a hint in here.';

  @override
  String get ermittlung_nachhaken => 'Press further';

  @override
  String get ermittlung_widersprechen => 'Contradict';

  @override
  String get ermittlung_passt_nicht =>
      'That leads nowhere. Something else belongs together.';

  @override
  String get ermittlung_notizbuch => 'Notebook';

  @override
  String get ermittlung_verbinden_anleitung =>
      'Which notes add up to something new?';

  @override
  String get ermittlung_womit => 'What do you show?';

  @override
  String get ermittlung_hand_zeigen => 'Show this';

  @override
  String get ermittlung_hand_los => 'Let go';

  @override
  String get ermittlung_hand_gezeigt => 'Already shown';

  @override
  String get ermittlung_alles => 'Everything';

  @override
  String get ermittlung_dinge => 'Finds';

  @override
  String get ermittlung_aussagen => 'Statements';

  @override
  String get ermittlung_schriften => 'Papers';

  @override
  String get ermittlung_gedanken => 'Thoughts';

  @override
  String get ermittlung_notizbuch_leer =>
      'Still empty. Look around and talk to people.';

  @override
  String get ermittlung_verbinden => 'Connect';

  @override
  String get ermittlung_abbrechen => 'Cancel';

  @override
  String get ermittlung_passt_zusammen => 'These belong together';

  @override
  String get ermittlung_anstreichen => 'This passage';

  @override
  String get ermittlung_nicht_die_stelle =>
      'That\'s not the passage. Read it closely once more.';

  @override
  String get ermittlung_ziele => 'What to do now';

  @override
  String ermittlung_offene_schluesse(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'There are $n connections in your notebook you haven\'t made yet.',
      one: 'Two things in your notebook belong together, and you haven\'t connected them yet.',
    );
    return '$_temp0';
  }

  @override
  String get ermittlung_schritt => 'Show me the next step';

  @override
  String get ermittlung_weiter_verbinden =>
      'Something in the notebook belongs together';

  @override
  String ermittlung_weiter_pruefen(String was) {
    return 'Read closely: $was';
  }

  @override
  String ermittlung_weiter_fragen(String wer) {
    return 'Still to ask: $wer';
  }

  @override
  String ermittlung_weiter_verhoeren(String wer) {
    return 'To confront: $wer';
  }

  @override
  String ermittlung_weiter_zeigen(String wer, String was) {
    return 'Still to show $wer: $was';
  }

  @override
  String ermittlung_weiter_ansehen(String was) {
    return 'Still to look at: $was';
  }

  @override
  String ermittlung_weiter_ausprobieren(String was) {
    return 'Still to try: $was';
  }

  @override
  String get ermittlung_weiter_umsehen => 'Take another look around';

  @override
  String ermittlung_am_rand(int da, int alle) {
    return 'Found along the way: $da of $alle';
  }

  @override
  String get ermittlung_plan => 'Floor plan';

  @override
  String get ermittlung_plan_hier => 'You are here';

  @override
  String get ermittlung_plan_geh => 'Go there';

  @override
  String get ermittlung_rueck => 'Previously';

  @override
  String get ermittlung_rueck_jetzt => 'And now';

  @override
  String get ermittlung_rueck_weiter => 'Back to the case';

  @override
  String get ermittlung_rueck_ueberspringen => 'Skip';

  @override
  String get ermittlung_verhoer_hand =>
      'One sentence isn’t true. Listen, watch the face, and drag your proof onto the false one.';

  @override
  String get abzeichen_seite => 'Badges';

  @override
  String get abzeichen_neu => 'New badge';

  @override
  String get abzeichen_verliehen => 'Earned.';

  @override
  String get abzeichen_offen => 'Still open.';

  @override
  String get abzeichen_schrank => 'The Cabinet Is Open';

  @override
  String get abzeichen_schrank_text => 'Solve the first chapter.';

  @override
  String get abzeichen_akte => 'Case Closed';

  @override
  String get abzeichen_akte_text => 'Solve every chapter of a case.';

  @override
  String get abzeichen_haelfte => 'The First Half';

  @override
  String get abzeichen_haelfte_text => 'Solve half of all chapters.';

  @override
  String get abzeichen_ganz => 'The Other Half';

  @override
  String get abzeichen_ganz_text => 'Solve every chapter.';

  @override
  String get abzeichen_sterne => 'A Clean Report';

  @override
  String get abzeichen_sterne_text => 'Finish a chapter with three stars.';

  @override
  String get abzeichen_himmel => 'Starry Sky';

  @override
  String get abzeichen_himmel_text => 'Collect a hundred stars.';

  @override
  String get abzeichen_verhoer => 'Not One Card Too Many';

  @override
  String get abzeichen_verhoer_text =>
      'Get through an interrogation without a single wrong piece of evidence.';

  @override
  String get abzeichen_rand => 'Searched the Margins';

  @override
  String get abzeichen_rand_text =>
      'Find everything off the beaten track in a chapter.';

  @override
  String get abzeichen_hilfe => 'Envelopes Sealed';

  @override
  String get abzeichen_hilfe_text => 'Solve a chapter without any hints.';

  @override
  String get abzeichen_schleichen => 'In Your Socks';

  @override
  String get abzeichen_schleichen_text =>
      'Sneak through in a chapter on the first attempt.';

  @override
  String get abzeichen_zusammen => 'Four Eyes';

  @override
  String get abzeichen_zusammen_text => 'Solve a chapter together with others.';

  @override
  String get abzeichen_post => 'Walter’s Right Hand';

  @override
  String get abzeichen_post_text => 'Deliver ten half sheets.';

  @override
  String get abzeichen_radio => 'Night Owl';

  @override
  String get abzeichen_radio_text =>
      'Listen to every episode of the night radio.';

  @override
  String get siegel_wahl => 'Solve under the golden seal';

  @override
  String get siegel_an => 'Under the golden seal';

  @override
  String siegel_regel(int n) {
    return 'No hints, and mistake number $n breaks it. If it holds, it stays on the photo forever.';
  }

  @override
  String get siegel_hilfe => 'Hint (breaks the seal)';

  @override
  String siegel_haelt(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n more mistakes',
      one: 'one more mistake',
    );
    return 'The seal can take $_temp0.';
  }

  @override
  String get siegel_letzter => 'One more mistake and the seal breaks.';

  @override
  String get siegel_gebrochen =>
      'The seal is broken. The case goes on all the same.';

  @override
  String get siegel_geschafft => 'The golden seal held';

  @override
  String get abzeichen_siegel => 'No Safety Net';

  @override
  String get abzeichen_siegel_text => 'Solve a chapter under the golden seal.';

  @override
  String get abzeichen_siegelkranz => 'Keeper of the Seals';

  @override
  String get abzeichen_siegelkranz_text =>
      'Solve twenty chapters under the golden seal.';

  @override
  String get asservate_titel => 'Evidence Room';

  @override
  String asservate_zahl(int n, int alle) {
    return '$n of $alle pieces found';
  }

  @override
  String get asservate_leer =>
      'Nothing here yet. Whatever you bring back from a chapter ends up on these shelves.';

  @override
  String get asservate_unbekannt => 'Still empty';

  @override
  String asservate_kapitel(int nr, String titel) {
    return 'Chapter $nr: $titel';
  }

  @override
  String get asservate_fehlt => 'Something is still missing here';

  @override
  String asservate_ort(String wo) {
    return 'Found: $wo';
  }

  @override
  String asservate_person(String wer) {
    return 'From $wer';
  }

  @override
  String get ablage_titel => 'Filing';

  @override
  String get ablage_text => 'Everything is mixed up. Where does this belong?';

  @override
  String get ablage_akten => 'Sort by case';

  @override
  String get ablage_kapitel => 'Sort by chapter';

  @override
  String ablage_gehoert(String kasten) {
    return 'That belongs to: $kasten';
  }

  @override
  String ablage_serie(int n) {
    return '$n in a row';
  }

  @override
  String get ablage_leer => 'You need more pieces for that.';

  @override
  String ablage_ergebnis(int n, int alle) {
    return '$n of $alle correct';
  }

  @override
  String get ablage_gut => 'Every piece is where it belongs.';

  @override
  String get ablage_mittel => 'Nearly. The rest will turn up.';

  @override
  String get ablage_schlecht =>
      'It has been a while. Have another look in the boxes.';

  @override
  String ablage_beste(int n) {
    return 'Longest streak: $n.';
  }

  @override
  String get ablage_daneben => 'Ended up in the wrong box';

  @override
  String get ablage_nochmal => 'Shuffle again';

  @override
  String get ablage_regal => 'Back to the shelves';

  @override
  String get abzeichen_kammer => 'Full Shelves';

  @override
  String get abzeichen_kammer_text =>
      'Bring three hundred pieces to the evidence room.';

  @override
  String get abzeichen_ablage => 'A Tidy Mind';

  @override
  String get abzeichen_ablage_text => 'File twelve pieces without a mistake.';

  @override
  String get postkarte_teilen => 'Share as a picture';

  @override
  String postkarte_geloest(int nr) {
    return 'Chapter $nr solved';
  }

  @override
  String get wege_titel => 'Forks in the road';

  @override
  String get wege_leer =>
      'Once you have solved a chapter, you can see your decisions here.';

  @override
  String wege_zahl(int da, int alle) {
    return '$da of $alle paths taken';
  }

  @override
  String get wege_deiner => 'Your path';

  @override
  String get wege_frueher => 'Taken before';

  @override
  String get wege_nie => 'Not taken';

  @override
  String get wege_abbiegen => 'Take this path';

  @override
  String get wege_nachlesen => 'Read what happened next';

  @override
  String get wege_wirkt => 'This will come up again.';

  @override
  String wege_kam_wieder(String kapitel) {
    return 'Came up again in chapter $kapitel.';
  }

  @override
  String get wege_dunkel =>
      'There is another fork here. Your path has not led past it yet.';

  @override
  String get wege_du => 'You';

  @override
  String get wege_frage => 'Turn off here this time?';

  @override
  String get wege_frage_text =>
      'The chapter carries on from this decision. You keep your stars, your seal and your finds. For the rest of the story, what you decide now is what counts.';

  @override
  String get wege_frage_angefangen =>
      'You are in the middle of playing this chapter again. That run will be lost.';

  @override
  String get wege_ja => 'Turn off here';

  @override
  String get wege_knopf => 'Your paths';

  @override
  String get abzeichen_kreuzung => 'Both roads';

  @override
  String get abzeichen_kreuzung_text =>
      'Take more than one path at ten forks in the road.';

  @override
  String get phantom_titel => 'Identikit';

  @override
  String phantom_frage(String name) {
    return 'What did $name look like?';
  }

  @override
  String get phantom_text => 'Slide the strips until the face is right.';

  @override
  String get phantom_pruefen => 'That was the face';

  @override
  String get phantom_blick => 'Peeking costs one strip';

  @override
  String get phantom_geblickt => 'Already peeked';

  @override
  String phantom_treffer(int n) {
    return '$n of 4 strips right';
  }

  @override
  String get phantom_weiter => 'Next face';

  @override
  String get phantom_auswerten => 'See the results';

  @override
  String phantom_ergebnis(int n, int von) {
    return '$n of $von strips';
  }

  @override
  String get phantom_gut => 'Not one strip was off. Nobody gets past that eye.';

  @override
  String get phantom_mittel =>
      'You would have recognised most of them in the street.';

  @override
  String get phantom_schlecht =>
      'With these pictures, half the town would be looking for people who do not exist.';

  @override
  String phantom_beste(int n) {
    return 'Your best round: $n.';
  }

  @override
  String get phantom_dein => 'Your picture';

  @override
  String get phantom_echt => 'The face';

  @override
  String get phantom_nochmal => 'Five more faces';

  @override
  String get phantom_kartei => 'Back to the cards';

  @override
  String get phantom_wenig => 'You need to meet more people first.';

  @override
  String phantom_streifen(int i, int n, int von) {
    return 'Strip $i of 4, picture $n of $von';
  }

  @override
  String get phantom_vor => 'Next picture';

  @override
  String get phantom_rueck => 'Previous picture';

  @override
  String get abzeichen_phantom => 'Good eye';

  @override
  String get abzeichen_phantom_text =>
      'Put all five faces together correctly in one round.';

  @override
  String get bewertung_weg => 'Rate Mordakte in the Play Store';

  @override
  String get gericht_titel => 'Before the Court';

  @override
  String gericht_punkt(int n, int von) {
    return 'Sentence $n of $von';
  }

  @override
  String get gericht_schnitt => 'It was cut off here.';

  @override
  String get gericht_riss => 'It was torn off here.';

  @override
  String get gericht_biss => 'It was bitten off here.';

  @override
  String get gericht_aufgabe =>
      'Which piece of evidence brings back the other half?';

  @override
  String get gericht_vorlegen => 'Present it';

  @override
  String get gericht_weitergeht => 'The court moves on to the next point.';

  @override
  String get gericht_traut_ding => 'Believes what can be touched.';

  @override
  String get gericht_traut_aussage => 'Believes what people say.';

  @override
  String get gericht_traut_schrift => 'Believes what is written down.';

  @override
  String get gericht_traut_gedanke => 'Believes what fits together.';

  @override
  String gericht_gewonnen(String name) {
    return '$name is looking at you.';
  }

  @override
  String gericht_verloren(String name) {
    return '$name looks away again.';
  }

  @override
  String gericht_zeugen(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'You may call $n more witnesses.',
      one: 'You may call one more witness.',
    );
    return '$_temp0';
  }

  @override
  String get gericht_frage => 'You have one question.';

  @override
  String gericht_saetze(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n more sentences.',
      one: 'One more sentence.',
    );
    return '$_temp0';
  }

  @override
  String gericht_stuehle(int n) {
    return '$n of 12 chairs';
  }

  @override
  String gericht_beste(int n) {
    return 'Your best so far: $n of 12.';
  }

  @override
  String gericht_stuhl(String name, String stand) {
    String _temp0 = intl.Intl.selectLogic(stand, {
      'ja': 'convinced',
      'other': 'not convinced yet',
    });
    return '$name, $_temp0';
  }

  @override
  String get gericht_nochmal => 'Try the case again';

  @override
  String get gericht_zurueck => 'Back to the story';

  @override
  String get gericht_vorladung => 'Summons';

  @override
  String get gericht_vorladung_text =>
      'The case is solved. Now twelve people have to hear the whole sentence.';

  @override
  String get gericht_betreten => 'Enter the courtroom';

  @override
  String get gericht_weiter => 'Resume the trial';

  @override
  String get gericht_zu => 'There is nothing to try here yet.';

  @override
  String get abzeichen_gericht => 'Twelve Chairs';

  @override
  String get abzeichen_gericht_text => 'Win over all twelve in court.';

  @override
  String get gericht_verteilt =>
      'Today you share the bench, and each of you holds different evidence. Talk to each other. Someone else may be holding the very half you are missing.';

  @override
  String get gericht_verraet =>
      'In here you will learn who did it. You have not solved this case yourself yet.';

  @override
  String get gericht_trotzdem => 'Go in anyway';

  @override
  String get gericht_draussen => 'Wait outside';

  @override
  String gericht_hoert_zu(int n, String namen) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$namen are still listening.',
      one: '$namen is still listening.',
    );
    return '$_temp0';
  }

  @override
  String get gericht_du_dran => 'It is your turn.';

  @override
  String gericht_dran(String name) {
    return 'It is $name\'s turn. Tap what you would choose.';
  }

  @override
  String gericht_zeigt(String name) {
    return '$name is showing you something';
  }

  @override
  String get gericht_passt => 'That fits';

  @override
  String get gericht_passt_nicht => 'That does not fit';

  @override
  String get gericht_aufgabe_runde =>
      'Which of you holds the evidence that brings back the other half? Tap a card and everyone can see it.';

  @override
  String gericht_legt(String name, String text) {
    return '$name presents: $text';
  }

  @override
  String gericht_ruft(String name, String text) {
    return '$name calls: $text';
  }

  @override
  String get gericht_zur_runde => 'Back to the group';

  @override
  String gericht_haelt(String name, String text) {
    return '$name holds up: $text';
  }

  @override
  String get gemeinsam_gericht => 'Or go to court together';

  @override
  String get gemeinsam_gericht_text =>
      'The case is solved, now twelve jurors need convincing. Each of you holds a share of the evidence.';

  @override
  String gericht_zeugen_runde(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'You may still call $n witnesses.',
      one: 'You may call one more witness.',
    );
    return '$_temp0';
  }

  @override
  String get gericht_frage_runde => 'You have one question.';

  @override
  String get phaus_titel => 'The Dollhouse';

  @override
  String get phaus_marke => 'Short puzzles for a quiet moment, solo';

  @override
  String get phaus_beginnen => 'Start puzzling';

  @override
  String get phaus_alle => 'All houses';

  @override
  String phaus_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n nights solved',
      one: '1 night solved',
    );
    return '$_temp0';
  }

  @override
  String get phaus_zu_mehreren => 'With friends';

  @override
  String get phaus_runde_titel => 'Thieves in Turn';

  @override
  String get phaus_runde_text =>
      'You all plan a night at the same time. Then you puzzle them out one by one, while the planner watches.';

  @override
  String get phaus_runde_los => 'Into the dollhouse';

  @override
  String get phaus_runde_abgeben => 'Serve it to the others';

  @override
  String phaus_runde_unterwegs(String namen) {
    return 'Still sneaking around: $namen';
  }

  @override
  String get phaus_runde_ohne => 'Stop waiting';

  @override
  String phaus_runde_nacht(String name) {
    return '$name’s night';
  }

  @override
  String get phaus_runde_deine => 'Your night';

  @override
  String get phaus_runde_zusehen =>
      'The others are puzzling over your night. Every wrong accusation is a point for you.';

  @override
  String get phaus_runde_knobelt => 'is puzzling';

  @override
  String get phaus_runde_durchschaut => 'saw through you';

  @override
  String phaus_runde_verdacht(String puppen) {
    return 'Wrongly accused: $puppen';
  }

  @override
  String phaus_runde_zeit(String ich, String name, int n) {
    String _temp0 = intl.Intl.selectLogic(ich, {
      'ja': 'You have it',
      'other': '$name has it',
    });
    return '$_temp0! $n seconds left.';
  }

  @override
  String phaus_runde_warte(String namen) {
    return 'Still puzzling: $namen';
  }

  @override
  String phaus_runde_bereit(String namen) {
    return 'Waiting for: $namen';
  }

  @override
  String get phaus_runde_stand => 'Standings';

  @override
  String phaus_runde_punkte(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n points',
      one: '1 point',
    );
    return '$_temp0';
  }

  @override
  String get phaus_runde_weiter => 'Continue';

  @override
  String phaus_runde_gewinnt(String name) {
    return '$name wins!';
  }

  @override
  String get phaus_runde_du_gewinnst => 'You win!';

  @override
  String get phaus_runde_gleich => 'It’s a tie!';

  @override
  String get phaus_runde_nochmal => 'Another round';

  @override
  String get phaus_runde_zeit_um => 'not solved';

  @override
  String get abzeichen_puppen => 'Playing with Dolls';

  @override
  String get abzeichen_puppen_text => 'Solve ten nights in the dollhouse.';

  @override
  String get abzeichen_zimmer => 'Every Lamp Lit';

  @override
  String get abzeichen_zimmer_text => 'Solve every night in all six houses.';

  @override
  String get abzeichen_lichter => 'String of Lights';

  @override
  String get abzeichen_lichter_text =>
      'Solve the night of the day seven days in a row.';

  @override
  String get abzeichen_reihum => 'Thief among Friends';

  @override
  String get abzeichen_reihum_text =>
      'Play “Thieves in Turn” with others to the end.';

  @override
  String get abzeichen_gaeste => 'Full House';

  @override
  String get abzeichen_gaeste_text =>
      'Receive twenty-five visits in your office.';

  @override
  String get abzeichen_wunschlos => 'Nothing Left to Wish For';

  @override
  String get abzeichen_wunschlos_text => 'Grant twelve wishes in your office.';

  @override
  String get phaus_tag_titel => 'Night of the day';

  @override
  String get phaus_tag_text =>
      'A new one every day, the same for everyone. Easy on Mondays, mean on Sundays.';

  @override
  String get phaus_tag_los => 'Solve today’s';

  @override
  String get phaus_tag_fertig =>
      'Solved for today. The next window opens at midnight.';

  @override
  String phaus_tag_serie(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n nights',
      one: '1 night',
    );
    return '$_temp0 in a row';
  }

  @override
  String get phaus_tag_zu => 'still closed';

  @override
  String get phaus_tag_teilen => 'Send your result';

  @override
  String phaus_tag_teilen_text(String datum, String sterne) {
    return 'Mordakte, the dollhouse of $datum: $sterne Can you find out who is lying?';
  }

  @override
  String get phaus_tag_kalender => 'To the calendar';

  @override
  String get phaus_monat_davor => 'Previous month';

  @override
  String get phaus_monat_danach => 'Next month';

  @override
  String get phaus_unter =>
      'One of the dolls has taken something. They all talk about their evening, and one of them is lying.';

  @override
  String get phaus_stunden => 'eight,nine,ten,eleven';

  @override
  String phaus_nacht(int n) {
    return 'Night $n';
  }

  @override
  String phaus_tat(String zeit, String ding, String woher) {
    return 'At $zeit $ding vanished from $woher. There was only one doll in the room.';
  }

  @override
  String phaus_tat_zwei(String a, String b, String ding, String woher) {
    return 'At $a or at $b $ding vanished from $woher. There was only one doll in the room.';
  }

  @override
  String phaus_war(String zeit, String wo) {
    return 'At $zeit I was $wo.';
  }

  @override
  String phaus_mit(String zeit, String wer) {
    return 'At $zeit $wer was with me.';
  }

  @override
  String phaus_allein(String zeit) {
    return 'At $zeit I was all alone.';
  }

  @override
  String phaus_zahl(String zeit, String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '3': 'three',
      '4': 'four',
      '5': 'five',
      'other': 'six',
    });
    return 'At $zeit there were $_temp0 of us in the room.';
  }

  @override
  String phaus_nie(String wo) {
    return 'I was never $wo all evening.';
  }

  @override
  String phaus_blieb(String von, String bis) {
    return 'From $von to $bis I did not move an inch.';
  }

  @override
  String phaus_sah(String zeit, String wer, String wo) {
    return 'At $zeit $wer was with me $wo.';
  }

  @override
  String phaus_leer(String zeit, String wo) {
    return 'At $zeit there was nobody $wo.';
  }

  @override
  String phaus_tassen(String zeit, String n, String wo) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': 'was exactly one doll',
      '2': 'were exactly two dolls',
      '3': 'were exactly three dolls',
      '4': 'were exactly four dolls',
      'other': 'were exactly five dolls',
    });
    return 'At $zeit there $_temp0 $wo.';
  }

  @override
  String phaus_kam(String woher) {
    return 'Whoever did it came straight from $woher.';
  }

  @override
  String phaus_ging(String wo) {
    return 'An hour later, whoever did it was $wo.';
  }

  @override
  String phaus_zu_tuer(String a, String b) {
    return 'The door between $a and $b is stuck tonight.';
  }

  @override
  String phaus_zu_leiter(String a, String b) {
    return 'The ladder between $a and $b is missing tonight.';
  }

  @override
  String get phaus_spuren => 'Traces';

  @override
  String get phaus_wer => 'Who did it?';

  @override
  String get phaus_wer_text => 'Tap the doll that did it.';

  @override
  String get phaus_tipp => 'A hint';

  @override
  String phaus_nicht(String name) {
    return 'It cannot have been $name';
  }

  @override
  String phaus_nicht_text(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'these statements',
      one: 'this statement',
    );
    return 'An hour is only enough to reach the next room. Together with $_temp0 it does not add up:';
  }

  @override
  String get phaus_weiter_knobeln => 'Keep puzzling';

  @override
  String phaus_war_es(String name) {
    return 'It was $name!';
  }

  @override
  String get phaus_gelogen => 'This was a lie:';

  @override
  String phaus_wahrheit(String name, String zeit, String wo) {
    return 'In truth $name was $wo at $zeit, and nobody was looking.';
  }

  @override
  String get phaus_naechste => 'Next night';

  @override
  String get phaus_noch_einmal => 'Watch again';

  @override
  String get phaus_zurueck => 'To the dollhouse';

  @override
  String phaus_zu_weit(String name, String von, String bis) {
    return '$name cannot make it that far between $von and $bis.';
  }

  @override
  String get phaus_glaub_nicht => 'I don\'t believe that';

  @override
  String get phaus_glaub_doch => 'I do believe that';

  @override
  String get phaus_kiste => 'Still waiting';

  @override
  String get phaus_lern_1 =>
      'Tap a statement. The doll will take its place by itself.';

  @override
  String get phaus_lern_2 =>
      'The clocks show the hour. In one hour each doll gets one room further at most.';

  @override
  String get phaus_lern_3 =>
      'Who could have been in the room at the time? Drag the dolls and try it out.';

  @override
  String get phaus_regeln => 'How it works';

  @override
  String get phaus_regel_1 =>
      'One doll is lying, and only about the moment when it was alone in the room and helped itself. Everything else is true.';

  @override
  String get phaus_regel_2 =>
      'From one hour to the next each doll stays put or moves one room, through a door or up or down a ladder.';

  @override
  String get phaus_regel_3 =>
      'Drag the dolls into the rooms, separately for each hour. Green means the statement fits. Red means something is wrong.';

  @override
  String get phaus_regel_4 =>
      'Traces are always true. There is exactly one doll for which everything adds up.';

  @override
  String phaus_offen_ab(int n, String haus) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n more nights',
      one: 'one more night',
    );
    return 'Opens after $_temp0 in “$haus”.';
  }

  @override
  String phaus_geloest(int n, int alle) {
    return '$n of $alle nights solved';
  }

  @override
  String get phaus_endlos => 'Roll a new night';

  @override
  String get phaus_gewuerfelt => 'Random night';

  @override
  String get phaus_planen => 'You are the thief';

  @override
  String get phaus_planen_text =>
      'Sneak to the treasure, think up an excuse and let your friends puzzle it out.';

  @override
  String get phaus_geschickt => 'A night for you';

  @override
  String get phaus_kaputt =>
      'This night cannot be opened. Maybe part of the address is missing.';

  @override
  String get phaus_plan_haus => 'Where shall it happen?';

  @override
  String phaus_plan_weg(String zeit) {
    return 'At $zeit: where do you go?';
  }

  @override
  String phaus_plan_start(String name, String ding, String wo) {
    return 'You are $name. $ding is waiting $wo. Be there all alone just once.';
  }

  @override
  String get phaus_plan_zurueck => 'One step back';

  @override
  String get phaus_plan_neu => 'Other guests';

  @override
  String phaus_plan_nie_allein(String wo) {
    return 'You were never alone $wo. Go one step back and try another way.';
  }

  @override
  String phaus_plan_ausrede(String zeit) {
    return 'At $zeit you helped yourself. Where do you claim to have been?';
  }

  @override
  String get phaus_plan_schlecht =>
      'With this excuse it could have been somebody else too. Pick another one.';

  @override
  String get phaus_plan_fertig => 'Your night is ready';

  @override
  String phaus_plan_stufe(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': 'child’s play',
      '2': 'decent',
      '3': 'pretty twisted',
      'other': 'mean',
    });
    return 'How tricky it is: $_temp0';
  }

  @override
  String get phaus_plan_mischen => 'Let them tell it differently';

  @override
  String get phaus_plan_probe => 'Try it yourself';

  @override
  String get phaus_schicken => 'Send';

  @override
  String phaus_schicken_text(String ding) {
    return 'In the dollhouse $ding has vanished, and one doll is lying. Can you find out which?';
  }

  @override
  String get phaus_kopiert => 'Copied. Just paste it and send.';

  @override
  String abzeichen_zahl(int n, int alle) {
    return '$n of $alle earned';
  }

  @override
  String get kartei_titel => 'Card Index';

  @override
  String get kartei_leer =>
      'The box is still empty. Everyone you meet gets a card.';

  @override
  String get kartei_detektei => 'The Agency Today';

  @override
  String get kartei_frueher => 'Earlier Talks';

  @override
  String get kartei_hoeren => 'Listen again';

  @override
  String get kartei_halt => 'Stop';

  @override
  String get kartei_verhoert => 'Questioned';

  @override
  String get kartei_beweis => 'You present a piece of evidence.';

  @override
  String kartei_zahl(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n people met',
      one: 'One person met',
    );
    return '$_temp0';
  }

  @override
  String kartei_kapitel(int n, String liste) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Chapters $liste',
      one: 'Chapter $liste',
    );
    return '$_temp0';
  }

  @override
  String kartei_kapitel_nr(int nr) {
    return 'Chapter $nr';
  }

  @override
  String kartei_beweis_titel(String beweis) {
    return 'You show: $beweis';
  }

  @override
  String get ermittlung_wohin => 'Where to?';

  @override
  String get ermittlung_entscheidung => 'Your decision';

  @override
  String get ermittlung_bericht_anleitung =>
      'Tap a gap and choose what belongs in it.';

  @override
  String get ermittlung_einreichen => 'Finish the report';

  @override
  String ermittlung_bericht_falsch(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n gaps aren\'t right yet.',
      one: 'One gap isn\'t right yet.',
    );
    return '$_temp0';
  }

  @override
  String get ermittlung_so_entschieden => 'What you decided';

  @override
  String ermittlung_geschafft(String titel) {
    return '“$titel” is complete';
  }

  @override
  String ermittlung_sterne(int n) {
    return '$n of 3 stars';
  }

  @override
  String ermittlung_dauer(int minuten) {
    return 'Time played: $minuten minutes';
  }

  @override
  String get ermittlung_zur_uebersicht => 'To the case';

  @override
  String get ermittlung_naechstes => 'Next chapter';

  @override
  String get ermittlung_fehler => 'This chapter can\'t be opened right now.';

  @override
  String ermittlung_vorlegen(String name) {
    return 'What do you show $name?';
  }

  @override
  String get ermittlung_du => 'You';

  @override
  String get ermittlung_bericht_schreiben => 'Write the report';

  @override
  String get ermittlung_luecke => 'Gap';

  @override
  String get geschichte_plakat => 'The case is solved. Something is missing.';

  @override
  String geschichte_plakat_weiter(String titel) {
    return 'Next up: “$titel”.';
  }

  @override
  String geschichte_umfang(int kapitel, int stunden) {
    return 'Story in $kapitel chapters, about $stunden hours';
  }

  @override
  String get geschichte_alle_kapitel => 'All chapters';

  @override
  String get geschichte_beginnen => 'Begin the story';

  @override
  String get geschichte_weiter => 'Continue';

  @override
  String get geschichte_als_naechstes => 'Up next';

  @override
  String geschichte_fortschritt(int fertig, int alle) {
    return '$fertig of $alle chapters solved';
  }

  @override
  String get geschichte_geloest => 'Solved';

  @override
  String get geschichte_offen => 'Open';

  @override
  String get geschichte_nochmal => 'Investigate again';

  @override
  String get geschichte_aufschlagen => 'Open the chapter';

  @override
  String get geschichte_versiegelt => 'Still sealed';

  @override
  String get geschichte_kommt_noch => 'This file is still at the bookbinder’s.';

  @override
  String geschichte_kapitel(int nr, String titel) {
    return 'Chapter $nr: $titel';
  }

  @override
  String geschichte_kapitel_zu(int nr) {
    return 'Chapter $nr';
  }

  @override
  String geschichte_minuten(int minuten) {
    return 'About $minuten minutes.';
  }

  @override
  String get geschichte_fehler => 'This sheet cannot be opened right now.';

  @override
  String get geschichte_nachtradio => 'Night Radio';

  @override
  String geschichte_folge(int nr) {
    return 'Episode $nr';
  }

  @override
  String get geschichte_mitschrift => 'Transcript of the show';

  @override
  String get geschichte_weiterhoeren => 'Keep listening';

  @override
  String get geschichte_einschalten => 'Turn on the radio';

  @override
  String get geschichte_lieber_lesen => 'Read it instead';

  @override
  String get geschichte_radio_bereit =>
      'The radio is ready. The owl is waiting.';

  @override
  String get geschichte_marlies_fragt => 'Marlies asks';

  @override
  String get geschichte_radio_neu => 'Marcy Ellison tells the story so far.';

  @override
  String get geschichte_luecke_bemerkt => 'You noticed what was missing.';

  @override
  String get geschichte_antwort_waehlen => 'Choose an answer';

  @override
  String get geschichte_antwort_pruefen => 'That must be it';

  @override
  String get geschichte_richtig => 'Correct';

  @override
  String get geschichte_falsch => 'Cannot be';

  @override
  String get geschichte_zustellung => 'Delivery';

  @override
  String get geschichte_zustellungen => 'Deliveries';

  @override
  String get geschichte_zustellungen_text =>
      'Half sheets from the archive. Find out what is missing and who misses it. Walter will deliver it.';

  @override
  String get geschichte_erst_lesen => 'Open every item first.';

  @override
  String geschichte_schritt(int nr, int alle) {
    return 'Step $nr of $alle';
  }

  @override
  String get geschichte_anfassen => 'Do it with your own hands';

  @override
  String get geschichte_zustellen => 'Send Walter off';

  @override
  String get geschichte_zugestellt => 'Delivered';

  @override
  String geschichte_antwort_von(String name) {
    return 'Reply from $name';
  }

  @override
  String get handgriff_funk_hilfe =>
      'Turn the dial. When the green eye closes, someone is there.';

  @override
  String get handgriff_funk_steht => 'That\'s in the log now.';

  @override
  String get handgriff_funk_andere => 'Not the one you want. Keep looking.';

  @override
  String get handgriff_funk_morse => 'Morse code. Write it down.';

  @override
  String get handgriff_funk_mitschreiben => 'Write it down';

  @override
  String get handgriff_funk_tafel =>
      'The paper strip shows the letter. Find it on the chart.';

  @override
  String get handgriff_funk_tipp => 'Someone is sending where it glows.';

  @override
  String get handgriff_funk_tipp_tafel => 'It\'s one of these.';

  @override
  String get handgriff_funk_fertig => 'Read the log';

  @override
  String get handgriff_glas_hilfe =>
      'Slide the glass across the wall and follow the voice. If it fades, you miss the words.';

  @override
  String get handgriff_glas_beginn => 'Listen';

  @override
  String get handgriff_glas_wieder => 'Keep listening';

  @override
  String get handgriff_glas_luecke =>
      'You missed something important. They\'re about to bring it up again.';

  @override
  String get handgriff_glas_tipp =>
      'For one round you can see where the voice is.';

  @override
  String get handgriff_glas_leise =>
      'They\'re whispering now. Get right up close.';

  @override
  String get handgriff_geraeusch_hilfe =>
      'Tap a spot on the tape, then try the things on the table.';

  @override
  String get handgriff_geraeusch_legen => 'Place it';

  @override
  String get handgriff_geraeusch_vergleich => 'Compare everything';

  @override
  String get handgriff_geraeusch_echt => 'This one is real';

  @override
  String handgriff_geraeusch_falsch(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n spots sound different.',
      one: 'One spot sounds different.',
    );
    return '$_temp0';
  }

  @override
  String get handgriff_geraeusch_tipp => 'One spot is now filled correctly.';

  @override
  String get handgriff_geraeusch_band => 'Tape';

  @override
  String get handgriff_geraeusch_tisch => 'Table';

  @override
  String get ermittlung_blick => 'The eyes flick away for a moment.';

  @override
  String get ermittlung_widerlegt => 'Disproved';

  @override
  String get gemeinsam_titel => 'Investigate together';

  @override
  String get gemeinsam_text =>
      'Play the story with one, two or three friends, everyone on their own device. What one finds, everyone knows.';

  @override
  String get gemeinsam_oeffnen => 'Open a group';

  @override
  String get gemeinsam_wieder_oeffnen => 'Reopen your group';

  @override
  String get gemeinsam_beitreten => 'Join with a code';

  @override
  String get gemeinsam_code => 'Your group code';

  @override
  String get gemeinsam_code_hinweis =>
      'Pass it on to the others. It stays the same next time.';

  @override
  String gemeinsam_moechte_rein(String name) {
    return '$name wants to join the investigation.';
  }

  @override
  String get gemeinsam_reinlassen => 'Let them in';

  @override
  String get gemeinsam_abweisen => 'Not now';

  @override
  String get gemeinsam_klopft => 'You are knocking …';

  @override
  String get gemeinsam_klopft_text =>
      'Nobody has opened yet. Is the group open and the code correct?';

  @override
  String get gemeinsam_wartet => 'The door is about to open';

  @override
  String get gemeinsam_wartet_text =>
      'Whoever opened the group still has to let you in.';

  @override
  String get gemeinsam_abgelehnt =>
      'The door stays closed this time. Ask again whether you can join.';

  @override
  String get gemeinsam_voll =>
      'The group is full. A chapter has room for four people, the table with the false alibi for eight.';

  @override
  String gemeinsam_warte_kapitel(String name) {
    return '$name is choosing what you will play.';
  }

  @override
  String get gemeinsam_kapitel => 'What will you play?';

  @override
  String get gemeinsam_aufschlagen => 'Open the chapter';

  @override
  String get gemeinsam_wieder => 'You carry on where you left off.';

  @override
  String get gemeinsam_ab_zwei =>
      'You are still alone. Share the code, it starts with two people.';

  @override
  String get gemeinsam_allein =>
      'You are still alone. Feel free to start, the others can join at any time.';

  @override
  String get gemeinsam_verlassen => 'Leave the group';

  @override
  String get gemeinsam_runde => 'Your group';

  @override
  String get gemeinsam_du => 'You';

  @override
  String get gemeinsam_weg => 'away right now';

  @override
  String gemeinsam_tut_verhoer(String person) {
    return 'is interrogating $person';
  }

  @override
  String gemeinsam_tut_gespraech(String person) {
    return 'is talking to $person';
  }

  @override
  String get gemeinsam_tut_raetsel => 'is working on a puzzle';

  @override
  String get gemeinsam_tut_bericht => 'is writing the report';

  @override
  String get gemeinsam_tut_notizbuch => 'is reading the notebook';

  @override
  String get gemeinsam_tut_wahl => 'is thinking it over';

  @override
  String get gemeinsam_hingehen => 'Go there';

  @override
  String get gemeinsam_dazukommen => 'Join in';

  @override
  String get gemeinsam_mitlesen => 'Read up';

  @override
  String get gemeinsam_mitlesen_titel => 'What you missed';

  @override
  String get gemeinsam_mitlesen_alles => 'Read everything';

  @override
  String get gemeinsam_mitlesen_leer =>
      'Nothing missed. Whatever the others experience while you are elsewhere will be listed here.';

  @override
  String gemeinsam_fragt(String name, String text) {
    return '$name: $text';
  }

  @override
  String gemeinsam_zeigt(String name, String text) {
    return '$name shows: $text';
  }

  @override
  String gemeinsam_hakt_nach(String name) {
    return '$name presses the point';
  }

  @override
  String gemeinsam_widerspricht(String name) {
    return '$name objects';
  }

  @override
  String get gemeinsam_zuruf_schau => 'Look here!';

  @override
  String get gemeinsam_zuruf_komm => 'Come to me!';

  @override
  String get gemeinsam_zuruf_gefunden => 'I found something!';

  @override
  String get gemeinsam_zuruf_luegt => 'Someone is lying.';

  @override
  String get gemeinsam_zuruf_warte => 'Wait a moment.';

  @override
  String get gemeinsam_zuruf_gut => 'Well done!';

  @override
  String get gemeinsam_rufen => 'Call out to the others';

  @override
  String get gemeinsam_zeigen_hinweis =>
      'Press and hold on the floor to point out a spot to the others.';

  @override
  String get gemeinsam_wahl => 'Decide together';

  @override
  String gemeinsam_fehlt(String namen) {
    return 'Still missing: $namen';
  }

  @override
  String get gemeinsam_uneinig =>
      'You do not agree. Talk it over, or let the dice decide.';

  @override
  String get gemeinsam_wuerfeln => 'Roll the dice';

  @override
  String get gemeinsam_ohne => 'Stop waiting';

  @override
  String get gemeinsam_wurf => 'The highest number decides.';

  @override
  String gemeinsam_entschieden(String text) {
    return 'Your decision: $text';
  }

  @override
  String gemeinsam_geloest(String name) {
    return '$name solved it.';
  }

  @override
  String gemeinsam_da(String name) {
    return '$name has joined.';
  }

  @override
  String gemeinsam_gegangen(String name) {
    return '$name is away.';
  }

  @override
  String get gemeinsam_getrennt =>
      'No connection. You can keep playing, everything syncs up later.';

  @override
  String gemeinsam_naechstes(String name) {
    return '$name opens the next chapter.';
  }

  @override
  String gemeinsam_einladung(String link, String code) {
    return 'Will you investigate with me in Mordakte? $link\nGroup code: $code';
  }

  @override
  String gemeinsam_neu_fakt(String name, String text) {
    return '$name found: $text';
  }

  @override
  String gemeinsam_neu_mehr(String name, int zahl) {
    return '$name found $zahl things';
  }

  @override
  String get ermittlung_fehlt_noch =>
      'These belong together, but something is still missing.';

  @override
  String get ermittlung_ziehen =>
      'Drag one note onto another if together they tell you something new.';

  @override
  String get ermittlung_dazu => 'Use for connecting';

  @override
  String get ermittlung_faden => 'What belongs together?';

  @override
  String get ermittlung_leerer_platz => 'Drop a note here';

  @override
  String get ermittlung_karten => 'Cards';

  @override
  String get ermittlung_liste => 'List';

  @override
  String get ermittlung_wand_gedanken => 'What it adds up to';

  @override
  String get ermittlung_wand_funde => 'Found';

  @override
  String get ermittlung_wand_frueher => 'From earlier chapters';

  @override
  String get ermittlung_wand_hilfe =>
      'Pull a thread from pin to pin when two things together tell you something new.';

  @override
  String get ermittlung_faden_spannen => 'Pull a thread';

  @override
  String get ermittlung_faden_wohin =>
      'Where does the thread lead? Tap the second card.';

  @override
  String get gemeinsam_tut_liest => 'is listening';

  @override
  String get gemeinsam_weghoeren => 'Stop listening';

  @override
  String gemeinsam_weiter_kapitel(String titel) {
    return 'Continue: $titel';
  }

  @override
  String get befragen_knopf => 'Ask yourself';

  @override
  String get befragen_folge =>
      'Strike the right note for a success, otherwise it is a partial success.';

  @override
  String get befragen_folge_gruendlich =>
      'You ask thoroughly: one wrong note is free.';

  @override
  String get befragen_vertrauen => 'Trust';

  @override
  String get befragen_gesicht =>
      'Listen and watch the face. With one sentence it does not match.';

  @override
  String get befragen_gesicht_wahl =>
      'At which sentence did the face say something else?';

  @override
  String get befragen_nochmal => 'Once more';

  @override
  String get befragen_daneben =>
      'Nothing there. A suspicion like that costs trust.';

  @override
  String get befragen_schweigen =>
      'Say nothing now. Hold the button and bear the silence.';

  @override
  String get befragen_halten => 'Hold and stay silent';

  @override
  String get befragen_haelt => 'Do not let go …';

  @override
  String get befragen_wartet => 'Not a word now. Just wait …';

  @override
  String get befragen_weiter => 'Continue';

  @override
  String get befragen_zuhoeren => 'Listen';

  @override
  String get befragen_gut => 'Asked in person, every note struck';

  @override
  String get befragen_halb => 'Asked in person, with a stumble';

  @override
  String get befragen_protokoll => 'asked in person';

  @override
  String get befragen_ueberspringen => 'Skip';

  @override
  String befragen_gewinn(int min) {
    return 'You found the right tone every time. That saves $min night minutes.';
  }

  @override
  String get beschattung_titel => 'Shadowing';

  @override
  String get beschattung_einleitung =>
      'Follow people through the old town, take photos and find out what is really going on.';

  @override
  String beschattung_nr(int n) {
    return 'Job $n';
  }

  @override
  String beschattung_sterne(int alle, int da) {
    return '$da of $alle stars';
  }

  @override
  String get beschattung_fehler => 'The jobs cannot be loaded right now.';

  @override
  String get beschattung_laedt => 'The old town is waking up…';

  @override
  String get beschattung_los => 'Out into the street';

  @override
  String get beschattung_woran => 'How to recognise the person';

  @override
  String get beschattung_hilfe_titel => 'How to keep up';

  @override
  String get beschattung_hilfe_abstand =>
      'Stay four to eight paces behind. If you get too close or run, you stand out.';

  @override
  String get beschattung_hilfe_tarnung =>
      'Benches, advertising pillars, stalls and tram stops give you cover. Nobody notices you there.';

  @override
  String get beschattung_hilfe_kamera =>
      'Raise the camera at the right moment. Your film has twelve pictures.';

  @override
  String get beschattung_hilfe_mantel =>
      'Once per job you can change your coat and hat. After that, the person no longer knows you.';

  @override
  String get beschattung_hilfe_fragen =>
      'Lost the trail? Twice per job you can ask a passer-by.';

  @override
  String get beschattung_stern_bilder => 'Every important moment photographed';

  @override
  String get beschattung_stern_unauffaellig =>
      'Never noticed and never lost the trail';

  @override
  String get beschattung_stern_richtig => 'Right first time at the photo wall';

  @override
  String get beschattung_bank => 'Bench';

  @override
  String get beschattung_litfass => 'Advertising pillar';

  @override
  String get beschattung_halt => 'Tram stop';

  @override
  String get beschattung_kiosk => 'Kiosk';

  @override
  String get beschattung_brunnen => 'Fountain';

  @override
  String get beschattung_stand => 'Market stall';

  @override
  String get beschattung_zeitung => 'Read the paper';

  @override
  String get beschattung_warten => 'Wait for the tram';

  @override
  String get beschattung_umsehen => 'Look around';

  @override
  String get beschattung_fragen => 'Ask which way';

  @override
  String beschattung_antwort_1(String ort) {
    return '“Saw them just now. That way: $ort.”';
  }

  @override
  String beschattung_antwort_2(String ort) {
    return '“Last seen here: $ort. In no hurry at all.”';
  }

  @override
  String beschattung_antwort_3(String ort) {
    return '“Try there: $ort. Are you asking for a friend?”';
  }

  @override
  String get beschattung_kamera => 'Camera';

  @override
  String get beschattung_kamera_weg => 'Lower the camera';

  @override
  String get beschattung_ausloesen => 'Take the picture';

  @override
  String beschattung_film(int n) {
    return '$n pictures left';
  }

  @override
  String get beschattung_film_leer => 'The film is used up.';

  @override
  String get beschattung_mantel => 'Change coat and hat';

  @override
  String get beschattung_mantel_getauscht =>
      'A different coat, a different cap. Nobody knows you now.';

  @override
  String get beschattung_lage_gut => 'You have them in sight';

  @override
  String get beschattung_lage_getarnt => 'Under cover';

  @override
  String get beschattung_lage_gesehen => 'You are being looked at';

  @override
  String get beschattung_lage_dreht => 'About to turn round';

  @override
  String get beschattung_lage_kalt => 'The trail is going cold';

  @override
  String get beschattung_lage_warten => 'Nobody here yet';

  @override
  String get beschattung_guete_1 => 'Something is visible';

  @override
  String get beschattung_guete_2 => 'Good picture';

  @override
  String get beschattung_guete_3 => 'Exactly the moment';

  @override
  String get beschattung_guete_0 => 'Nobody you know in the picture';

  @override
  String get beschattung_verloren => 'Trail lost';

  @override
  String get beschattung_entdeckt => 'Rumbled';

  @override
  String get beschattung_weiter_ab => 'Carry on from the last corner';

  @override
  String get beschattung_abbruch_frage =>
      'Stop this job for today? Your pictures will be lost.';

  @override
  String get beschattung_bleiben => 'Stay on it';

  @override
  String get beschattung_abbrechen => 'Stop the job';

  @override
  String get beschattung_weiter => 'Continue';

  @override
  String get beschattung_wand_titel => 'Your pictures';

  @override
  String get beschattung_wand_leer =>
      'Not a single picture. Your memory will have to do.';

  @override
  String get beschattung_beweis_frage => 'Which picture shows it?';

  @override
  String get beschattung_beweis_falsch => 'You cannot see it in this one.';

  @override
  String get beschattung_beweis_keins => 'I have no picture of it';

  @override
  String get beschattung_ergebnis => 'Job done';

  @override
  String get beschattung_album => 'For the album';

  @override
  String get beschattung_nochmal => 'Again';

  @override
  String get beschattung_naechster => 'Next job';

  @override
  String get beschattung_alle => 'All jobs';

  @override
  String beschattung_verschlossen(int n) {
    return 'After job $n';
  }

  @override
  String beschattung_bild_von(int nr, String ort) {
    return 'Picture $nr. $ort.';
  }

  @override
  String get beschattung_du => 'You';

  @override
  String get beschattung_gruen_eins =>
      'In one of your pictures there is someone in green at the back. A coincidence, surely.';

  @override
  String beschattung_gruen(int n) {
    return 'There is someone in green at the back again. That makes $n jobs now.';
  }

  @override
  String get beschattung_plakat => 'Follow him. But not too closely.';

  @override
  String beschattung_umfang(int anzahl) {
    String _temp0 = intl.Intl.pluralLogic(
      anzahl,
      locale: localeName,
      other: '$anzahl jobs',
      one: 'One job',
    );
    return '$_temp0 on the street, solo';
  }

  @override
  String get beschattung_annehmen => 'Take the job';

  @override
  String beschattung_lage_belegt(int alle, int n) {
    return 'Caught in $n of $alle places';
  }

  @override
  String get beschattung_lage_vorn => 'He is following you';

  @override
  String get beschattung_lage_umgedreht => 'Do not look back!';

  @override
  String get beschattung_lage_verliert => 'He is losing you';

  @override
  String handgriff_schritte_hilfe(String raum) {
    return 'The footsteps start here: $raum. Listen, then tap the rooms they pass through.';
  }

  @override
  String get handgriff_schritte_hoeren => 'Listen';

  @override
  String get handgriff_schritte_halt => 'Stop';

  @override
  String get handgriff_schritte_spur => 'My trail';

  @override
  String get handgriff_schritte_mitschrift => 'Transcript';

  @override
  String get handgriff_schritte_vergleich => 'That was the route';

  @override
  String get handgriff_schritte_kein_weg =>
      'There\'s no door from here to there.';

  @override
  String handgriff_schritte_falsch(String raum) {
    return 'Right up to here: $raum. After that it sounded different.';
  }

  @override
  String handgriff_schritte_tipp(String raum) {
    return 'The next room was: $raum.';
  }

  @override
  String handgriff_schritte_boden(String boden) {
    String _temp0 = intl.Intl.selectLogic(boden, {
      'holz': 'wood',
      'stein': 'stone',
      'teppich': 'carpet',
      'kies': 'gravel',
      'gras': 'grass',
      'schnee': 'snow',
      'other': 'sand',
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
      other: '$n steps',
      one: '1 step',
    );
    String _temp1 = intl.Intl.selectLogic(seite, {
      'links': 'left',
      'rechts': 'right',
      'other': 'centre',
    });
    String _temp2 = intl.Intl.selectLogic(nah, {'nah': 'near', 'other': 'far'});
    return '$_temp0 on $boden, $_temp1, $_temp2';
  }

  @override
  String handgriff_schritte_durch(String art, int stufen) {
    String _temp0 = intl.Intl.selectLogic(art, {
      'tuer': 'door',
      'glas': 'glass door',
      'gitter': 'iron gate',
      'vorhang': 'curtain',
      'treppe': '$stufen stairs',
      'schwelle': 'creaking board',
      'other': 'no sound',
    });
    return '$_temp0';
  }

  @override
  String get altstadt_ansehen => 'Look';

  @override
  String get altstadt_ansprechen => 'Talk';

  @override
  String get altstadt_aufheben => 'Pick up';

  @override
  String get altstadt_etwas => 'Something lies here';

  @override
  String get altstadt_nachsehen => 'Check here';

  @override
  String get altstadt_erledigen => 'Do it';

  @override
  String get altstadt_fangen => 'Catch';

  @override
  String get altstadt_detektei => 'Agency';

  @override
  String get altstadt_heim => 'Go in';

  @override
  String get altstadt_helfen => 'Can I help you?';

  @override
  String get altstadt_zeigen => 'Is this yours?';

  @override
  String get altstadt_gehen => 'Goodbye.';

  @override
  String get altstadt_annehmen => 'I would be glad to.';

  @override
  String get altstadt_spaeter => 'Not today. Perhaps later.';

  @override
  String get altstadt_gehoert_ihnen => 'I found something. Is it yours?';

  @override
  String get altstadt_keine_zeit => 'Good day. Another time, gladly.';

  @override
  String get altstadt_abwinken_1 => 'No, that is not mine.';

  @override
  String get altstadt_abwinken_2 =>
      'I have never seen that before. Keep asking.';

  @override
  String get altstadt_abwinken_3 => 'I wish it were. But no.';

  @override
  String get altstadt_wem => 'I wonder whose it is.';

  @override
  String get altstadt_verlassen => 'Leave the old town';

  @override
  String get altstadt_gehen_frage =>
      'Your walk will wait for you. Next time you start at the agency door again.';

  @override
  String get altstadt_weiterbummeln => 'Keep walking';

  @override
  String get altstadt_notizbuch => 'Notebook';

  @override
  String get altstadt_neu_motiv => 'New in the town album';

  @override
  String get altstadt_neu_gefallen => 'Favour done';

  @override
  String get altstadt_neu_sache => 'Returned';

  @override
  String get altstadt_neu_kleid => 'New in the wardrobe';

  @override
  String get altstadt_neu_bekannt => 'A good acquaintance';

  @override
  String get altstadt_willkommen =>
      'There is no job today. Go wherever you like. Talk to people, look around and take the camera with you.';

  @override
  String get altstadt_es_daemmert =>
      'The street lamps come on. Those who have finished work take the longer way home.';

  @override
  String get altstadt_es_wird_nacht =>
      'It is evening. There is light behind the windows, and you can hear your own steps in the street.';

  @override
  String get altstadt_hinaus => 'Step outside';

  @override
  String get altstadt_aufstehen => 'Get up';

  @override
  String get altstadt_bis_daemmerung => 'Stay until dusk';

  @override
  String get altstadt_bis_abend => 'Stay until evening';

  @override
  String get altstadt_bis_morgen => 'That is all for today';

  @override
  String get altstadt_buero_text =>
      'Marlies has made coffee and does not ask where you have been. The umbrella in the stand is still wet.';

  @override
  String get altstadt_garderobe => 'Wardrobe';

  @override
  String get altstadt_garderobe_leer =>
      'Only your own coat hangs here. Do a favour, and now and then you are given something.';

  @override
  String get altstadt_eigener_mantel => 'Your own coat';

  @override
  String get altstadt_tag => 'Day';

  @override
  String get altstadt_daemmerung => 'Dusk';

  @override
  String get altstadt_abend => 'Evening';

  @override
  String get altstadt_gefallen => 'Favours';

  @override
  String get altstadt_leute => 'People';

  @override
  String get altstadt_album => 'Photos';

  @override
  String get altstadt_tasche => 'Bag';

  @override
  String get altstadt_keine_gefallen =>
      'Nobody has asked you for anything at the moment. Whoever has something on their mind wears a small sign above their head.';

  @override
  String get altstadt_verfolgt => 'Shown on screen';

  @override
  String get altstadt_unbekannt => 'Not yet acquainted';

  @override
  String get altstadt_tasche_leer =>
      'Your bag is empty. People are always losing things in this town. Keep your eyes open.';

  @override
  String altstadt_wieder(String wann) {
    return 'Possible again: $wann';
  }

  @override
  String altstadt_heute(String zeit) {
    return 'today, $zeit';
  }

  @override
  String altstadt_morgen(String zeit) {
    return 'tomorrow, $zeit';
  }

  @override
  String altstadt_am(String tag, int tage, String zeit) {
    return '$tag (in $tage days), $zeit';
  }

  @override
  String altstadt_tag_nr(int n) {
    return 'Day $n';
  }

  @override
  String altstadt_erledigt(int alle, int fertig) {
    return 'Done: $fertig of $alle';
  }

  @override
  String altstadt_geschichten(int alle, int gehoert) {
    return '$gehoert of $alle stories heard';
  }

  @override
  String altstadt_album_stand(int alle, int da) {
    return '$da of $alle pictures';
  }

  @override
  String altstadt_zurueckgebracht(int alle, int da) {
    return 'Returned: $da of $alle lost things';
  }

  @override
  String get altstadt_einleitung =>
      'Walk through the town without a job. Get to know the people, do them favours, collect pictures.';

  @override
  String get altstadt_titel => 'The old town, just walking';

  @override
  String altstadt_stand(
    int gefallen,
    int alleGefallen,
    int bilder,
    int alleBilder,
  ) {
    return '$gefallen of $alleGefallen favours, $bilder of $alleBilder pictures';
  }

  @override
  String handgriff_locken_hilfe(String tier, String name) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'schwein':
          'Tap a spot to put down a crooked chocolate. $name only looks straight ahead.',
      'pfau':
          'Tap a spot to put down a piece of doughnut. $name only looks straight ahead.',
      'other':
          'Tap a spot to put down a leaf. $name only looks straight ahead.',
    });
    return '$_temp0';
  }

  @override
  String handgriff_locken_blind(String tier, String name) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'schwein':
          '$name can’t see that from there. Tap the chocolate to pick it up again.',
      'pfau':
          '$name can’t see that from there. Tap the piece to pick it up again.',
      'other':
          '$name can’t see that from there. Tap the leaf to pick it up again.',
    });
    return '$_temp0';
  }

  @override
  String handgriff_locken_beere(String tier, String name) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'schwein':
          'Potatoes! $name has forgotten everything else. You carry it back. It is heavier than it looks.',
      'pfau':
          'A pigeon! $name fans out his tail and has forgotten everything else. You carry him back. He graciously allows it.',
      'other':
          'A strawberry! $name has forgotten everything else. You carry him back.',
    });
    return '$_temp0';
  }

  @override
  String handgriff_locken_neu(String name) {
    return '$name is back at the start, acting as if nothing had happened.';
  }

  @override
  String handgriff_locken_eilt(String name) {
    return '$name is already hurrying.';
  }

  @override
  String handgriff_locken_tipp(String tier, String name) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'schwein':
          'It can see that. And $name can’t see any potatoes from there.',
      'pfau': 'He can see that. And $name can’t see any pigeons from there.',
      'other':
          'He can see that. And $name can’t see any strawberries from there.',
    });
    return '$_temp0';
  }

  @override
  String get handgriff_locken_vorn => 'Start over';

  @override
  String handgriff_locken_rest(String tier, int n) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'schwein': '$n chocolates',
      'pfau': '$n pieces of doughnut',
      'other': '$n leaves',
    });
    return '$_temp0';
  }

  @override
  String handgriff_locken_feld(String tier, int reihe, int feld) {
    String _temp0 = intl.Intl.selectLogic(tier, {
      'schwein': 'Row $reihe, square $feld: it would see a chocolate here.',
      'pfau':
          'Row $reihe, square $feld: he would see a piece of doughnut here.',
      'other': 'Row $reihe, square $feld: he would see a leaf here.',
    });
    return '$_temp0';
  }

  @override
  String get handgriff_lampen_hilfe =>
      'Tap the tunnel to hang up a lamp. It shines straight ahead until it meets rock.';

  @override
  String get handgriff_lampen_kreide =>
      'Every stroke on the rock means: a lamp hangs right beside it. A circle means: none.';

  @override
  String get handgriff_lampen_eingang =>
      'Somebody has to get through here. It should be bright, but nothing may hang here.';

  @override
  String get handgriff_lampen_blendet =>
      'Two lamps are shining at each other. Then nobody can see a thing in between.';

  @override
  String get handgriff_lampen_weg =>
      'This lamp is in the way. There is a cross on that spot now.';

  @override
  String get handgriff_lampen_tipp =>
      'This lamp is in the right place. See what it still leaves dark.';

  @override
  String handgriff_lampen_dunkel(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dark spots',
      one: 'One dark spot',
      zero: 'All bright',
    );
    return '$_temp0';
  }

  @override
  String handgriff_lampen_ansage(int reihe, int feld, String was) {
    String _temp0 = intl.Intl.selectLogic(was, {
      'lampe': 'a lamp',
      'kreuz': 'none hangs here',
      'hell': 'bright',
      'other': 'dark',
    });
    return 'Row $reihe, square $feld: $_temp0.';
  }

  @override
  String handgriff_lampen_ansage_fels(int reihe, int feld, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n lamps beside it',
      one: 'one lamp beside it',
      zero: 'no lamp beside it',
    );
    return 'Row $reihe, square $feld: rock with chalk, $_temp0.';
  }

  @override
  String get handgriff_sterne_hilfe =>
      'Find what is on the card up in the sky and trace it.';

  @override
  String handgriff_sterne_hilfe_bild(String bild) {
    return 'Looking for: $bild. Draw from star to star.';
  }

  @override
  String get handgriff_sterne_hilfe_pol =>
      'Pull the line on until it is five times as long. A star is waiting there.';

  @override
  String handgriff_sterne_hilfe_richtung(String wo) {
    String _temp0 = intl.Intl.selectLogic(wo, {
      'sued': 'south',
      'ost': 'east',
      'west': 'west',
      'other': 'north',
    });
    return 'North lies beneath the Pole Star. So where is $_temp0?';
  }

  @override
  String get handgriff_sterne_falsch =>
      'Those two don’t belong together. The sky has turned, the card hasn’t.';

  @override
  String get handgriff_sterne_pol_kurz =>
      'Not far enough yet. Count the notches.';

  @override
  String get handgriff_sterne_pol_weit =>
      'Too far. Five notches will do, and a little bit.';

  @override
  String get handgriff_sterne_richtung_falsch =>
      'Not there. Find the Pole Star first, then turn around in your mind.';

  @override
  String get handgriff_sterne_tipp_paar => 'These two stars belong together.';

  @override
  String get handgriff_sterne_tipp_linie =>
      'That line is there now. Carry on from it.';

  @override
  String get handgriff_sterne_tipp_pol =>
      'Five notches. The star lies a little bit further on.';

  @override
  String get handgriff_sterne_tipp_richtung =>
      'It isn’t there. That leaves fewer.';

  @override
  String handgriff_sterne_stand(int n, int alle) {
    return '$n of $alle';
  }

  @override
  String handgriff_sterne_ansage(int n, int alle) {
    return 'Night sky. $n of $alle lines drawn.';
  }

  @override
  String get handgriff_sterne_bug => 'Bow';

  @override
  String get handgriff_sterne_heck => 'Stern';

  @override
  String get handgriff_sterne_backbord => 'Port';

  @override
  String get handgriff_sterne_steuerbord => 'Starboard';

  @override
  String get handgriff_sterne_nord => 'N';

  @override
  String get handgriff_sterne_ost => 'E';

  @override
  String get handgriff_sterne_sued => 'S';

  @override
  String get handgriff_sterne_west => 'W';

  @override
  String get handgriff_blicke_hilfe => 'Follow every gaze with the thread.';

  @override
  String handgriff_blicke_hilfe_faden(String name) {
    return '$name: Pull the ball of wool until the thread runs through the pupil.';
  }

  @override
  String get handgriff_blicke_hilfe_treffen =>
      'All the threads are up. Tap where they meet.';

  @override
  String get handgriff_blicke_hilfe_rolle =>
      'Pull the canvas down to unroll it.';

  @override
  String get handgriff_blicke_hilfe_anlegen =>
      'Slide the strip to the right edge of the picture.';

  @override
  String get handgriff_blicke_vorbei => 'The thread misses the pupil.';

  @override
  String get handgriff_blicke_daneben =>
      'Only two or three cross here. Look for the spot that nearly all of them run through.';

  @override
  String handgriff_blicke_tipp_faden(String name) {
    return 'This is where $name is really looking.';
  }

  @override
  String get handgriff_blicke_tipp_treffen =>
      'Beside the frame, almost level with the grass.';

  @override
  String handgriff_blicke_stand(int n, int alle) {
    return '$n of $alle';
  }

  @override
  String handgriff_blicke_ansage(String name, int grad) {
    return 'An eye up close: $name. The thread points to $grad degrees.';
  }

  @override
  String get handgriff_gebote_hilfe =>
      'A real bidder raises something and looks at the hammer while doing it. Tap that person.';

  @override
  String get handgriff_gebote_ruf_eins => 'Going once!';

  @override
  String get handgriff_gebote_ruf_zwei => 'Going twice!';

  @override
  String get handgriff_gebote_ruf_drei => 'Gone?';

  @override
  String get handgriff_gebote_niemand =>
      'That was too quick. Once more from the top.';

  @override
  String handgriff_gebote_falsch(String name) {
    return 'That was no bid. $name was doing something else.';
  }

  @override
  String get handgriff_gebote_rahmen => 'The frame of the picture';

  @override
  String get handgriff_gebote_tipp_blick =>
      'Those in the shade are not looking this way. Watch the eyes while the hand is up.';

  @override
  String get handgriff_gebote_tipp_bild =>
      'Nobody in the hall is looking this way. Look where nobody is sitting.';

  @override
  String handgriff_gebote_stand(int n, int alle) {
    return '$n of $alle';
  }

  @override
  String handgriff_gebote_ansage(String name, String geste, String blick) {
    String _temp0 = intl.Intl.selectLogic(geste, {
      'karte': 'raises a card',
      'nase': 'rubs their nose',
      'winken': 'waves',
      'faecher': 'is fanning',
      'buch': 'raises a book',
      'strecken': 'stretches',
      'niesen': 'sneezes',
      'finger': 'a white finger goes up',
      'other': 'sits still',
    });
    String _temp1 = intl.Intl.selectLogic(blick, {
      'ja': 'looking at the hammer',
      'other': 'looking away',
    });
    return '$name: $_temp0, $_temp1.';
  }

  @override
  String get handgriff_magnet_hilfe =>
      'Let the magnet down and pull it up again slowly.';

  @override
  String get handgriff_magnet_hilfe_suchen =>
      'Guide the magnet slowly across the bottom.';

  @override
  String get handgriff_magnet_hilfe_hoch =>
      'Something is stuck to it. Bring it up, but not too fast.';

  @override
  String get handgriff_magnet_ab => 'Too fast. It has dropped off again.';

  @override
  String get handgriff_magnet_tipp_wo => 'Something is glinting down there.';

  @override
  String get handgriff_magnet_tipp_langsam =>
      'The magnet is in the right spot. Now steadily up.';

  @override
  String handgriff_magnet_stand(int n, int alle) {
    return '$n of $alle caught';
  }

  @override
  String handgriff_magnet_ansage(String tief, String seite, String haengt) {
    String _temp0 = intl.Intl.selectLogic(tief, {
      'oben': 'just below the surface',
      'mitte': 'halfway down',
      'other': 'at the bottom',
    });
    String _temp1 = intl.Intl.selectLogic(seite, {
      'links': 'on the left',
      'rechts': 'on the right',
      'other': 'in the middle',
    });
    String _temp2 = intl.Intl.selectLogic(haengt, {
      'ja': ' Something is stuck to it.',
      'other': '',
    });
    return 'Magnet $_temp0, $_temp1.$_temp2';
  }

  @override
  String get handgriff_klopfen_hilfe_hoeren =>
      'Somebody is knocking. You write down every knock.';

  @override
  String get handgriff_klopfen_hilfe_lesen =>
      'First the row, then the column. Tap the letter.';

  @override
  String get handgriff_klopfen_hilfe_waehlen => 'What do you knock back?';

  @override
  String handgriff_klopfen_hilfe_reihe(String b) {
    return 'Tap the rock: which row is $b in?';
  }

  @override
  String handgriff_klopfen_hilfe_spalte(String b) {
    return 'And now the column: where in that row is $b?';
  }

  @override
  String get handgriff_klopfen_andersherum =>
      'Not that one. Count again: first down, then across.';

  @override
  String handgriff_klopfen_verzaehlt(String b) {
    return 'That was not $b. Somebody knocks impatiently on the other side. Once more.';
  }

  @override
  String get handgriff_klopfen_tipp_lesen => 'This one here.';

  @override
  String get handgriff_klopfen_tipp_klopfen =>
      'Here it is. Count from the top, then from the left.';

  @override
  String get handgriff_klopfen_nochmal => 'Listen again';

  @override
  String get handgriff_klopfen_reihe_fertig => 'Row done';

  @override
  String get handgriff_klopfen_spalte_fertig => 'Column done';

  @override
  String handgriff_klopfen_stand(int n, int alle) {
    return '$n of $alle';
  }

  @override
  String handgriff_klopfen_ansage(int reihe, int spalte) {
    return 'From the other side: row $reihe, column $spalte.';
  }

  @override
  String get handgriff_klopfen_fels => 'The rock. Tap to knock.';

  @override
  String get handgriff_fernrohr_hilfe =>
      'Move the telescope across the scene and bring it into focus.';

  @override
  String handgriff_fernrohr_stand(int n, int alle) {
    return '$n of $alle';
  }

  @override
  String get handgriff_fernrohr_schaerfe => 'Focus';

  @override
  String get handgriff_fernrohr_links => 'Further left.';

  @override
  String get handgriff_fernrohr_rechts => 'Further right.';

  @override
  String get handgriff_fernrohr_hoch => 'Further up.';

  @override
  String get handgriff_fernrohr_runter => 'Further down.';

  @override
  String get handgriff_fernrohr_ferner =>
      'There is something here, but further away. Focus on the distance.';

  @override
  String get handgriff_fernrohr_naeher =>
      'There is something here, but closer. Focus nearer.';

  @override
  String get handgriff_stille_hilfe => 'Do nothing. Press nothing. Just watch.';

  @override
  String get handgriff_stille_schreck =>
      'He makes himself small and takes a step back.';

  @override
  String get handgriff_stille_schreck_bank =>
      'He makes himself small and moves away again.';

  @override
  String get handgriff_daneben_hilfe =>
      'Where you look, there is nothing. Look past the children, then tap the right one.';

  @override
  String get handgriff_daneben_tipp =>
      'That’s the seat. Don’t look at it, look beside it.';

  @override
  String get handgriff_daneben_falsch =>
      '“That’s not me,” says someone, very politely.';

  @override
  String get handgriff_kuh_hilfe =>
      'Walk towards the sounds and grab whoever is there.';

  @override
  String get handgriff_kuh_wer =>
      'Whose sleeve is this? Listen, feel, then say the name.';

  @override
  String get handgriff_kuh_horchen => 'Listen';

  @override
  String get handgriff_kuh_hand => 'Hand';

  @override
  String get handgriff_kuh_aermel => 'Sleeve';

  @override
  String get handgriff_kuh_stoss =>
      'Cold, solid and very patient. That was a pillar or a wall.';

  @override
  String get handgriff_kuh_huch => 'Whoops!';

  @override
  String get handgriff_kuh_falsch =>
      '“Wrong!” calls somebody, already gone again.';

  @override
  String get handgriff_kuh_tipp =>
      'Quite close to you, somebody is holding their breath and has stopped moving.';

  @override
  String get handgriff_kuh_tipp_tasten =>
      'You listen and feel once more, taking your time.';

  @override
  String handgriff_kuh_tipp_name(String name) {
    return 'It can’t be $name.';
  }

  @override
  String handgriff_kuh_tipp_nur(String name) {
    return 'Only one name is left: $name.';
  }

  @override
  String handgriff_kuh_ansage(String ruf, String wo) {
    String _temp0 = intl.Intl.selectLogic(wo, {
      'links': 'To your left.',
      'rechts': 'To your right.',
      'vorn': 'In front of you.',
      'other': 'Behind you.',
    });
    return 'You hear: $ruf. $_temp0';
  }

  @override
  String get handgriff_kerze_hilfe =>
      'Take the match and draw it quickly across the box.';

  @override
  String get handgriff_kerze_holz =>
      'Now over to a sparkler. Hold the flame to it until it catches.';

  @override
  String get handgriff_kerze_weiter =>
      'Take a burning sparkler and hold it to the one next to it.';

  @override
  String get handgriff_kerze_weit =>
      'Nobody next to them has a light yet. Start with the neighbours.';

  @override
  String get handgriff_kerze_wind => 'A gust. Wait until it has passed.';

  @override
  String handgriff_kerze_stand(int n, int alle) {
    return '$n of $alle';
  }

  @override
  String get handgriff_takt_hilfe =>
      'Knock on the table when the ring reaches the bell. Once every second.';

  @override
  String get handgriff_takt_frueh => 'A little too early. Listen to the clock.';

  @override
  String get handgriff_takt_spaet => 'A little too late. Listen to the clock.';

  @override
  String get handgriff_takt_tipp =>
      'The next tick will take care of itself. After that it is your turn again.';

  @override
  String handgriff_takt_stand(int n, int alle) {
    return '$n of $alle';
  }

  @override
  String get handgriff_schleifen_hilfe =>
      'Press the pedal a few times until the stone is turning.';

  @override
  String get handgriff_schleifen_schere =>
      'Now press the scissors onto the stone and draw them across it lengthwise.';

  @override
  String get handgriff_schleifen_langsam =>
      'The stone is getting tired. Press the pedal again.';

  @override
  String get handgriff_schleifen_tipp =>
      'Wherever it flashes, they are still sharp.';

  @override
  String get handgriff_vermittlung_hilfe =>
      'Tap a lamp that is blinking and listen in.';

  @override
  String get handgriff_vermittlung_stecken =>
      'Now take the cord and plug it into the right socket below.';

  @override
  String get handgriff_vermittlung_kurbel =>
      'Turn the crank, always clockwise.';

  @override
  String get handgriff_regler_hilfe =>
      'Push the fader on the far right up slowly.';

  @override
  String get handgriff_regler_pfeift =>
      'Too far! It’s whistling. Pull back a little.';

  @override
  String get handgriff_regler_nochmal =>
      'The needle wasn’t in the green. Once more, nice and calmly.';

  @override
  String get handgriff_regler_tipp =>
      'Up to the middle, then hold it steady. The needle should stay in the green.';

  @override
  String get handgriff_waehlen_hilfe =>
      'Finger in the hole, turn it to the stop, let go.';

  @override
  String get handgriff_waehlen_anschlag =>
      'Turn it right to the stop, or it doesn’t count.';

  @override
  String get handgriff_waehlen_falsch =>
      'Wrong number. Read the note once more.';

  @override
  String get handgriff_einschenken_hilfe =>
      'Hold the pot and pull down to tilt it. Fill each cup up to the line.';

  @override
  String get handgriff_einschenken_daneben =>
      'That missed. Good thing there’s a cloth lying there.';

  @override
  String get handgriff_einschenken_voll =>
      'Too full! Tap the cup and sip a little off.';

  @override
  String get handgriff_einschenken_tipp =>
      'Up to the bright line, and then let go in time.';

  @override
  String get handgriff_zwinkern_hilfe =>
      'Tap to blink. Just not while the red light is on.';

  @override
  String get handgriff_zwinkern_schnitt =>
      'Cut! The corpse blinked. Once more from the top.';

  @override
  String get handgriff_zwinkern_tipp =>
      'Blink at the very last moment, on the third little lamp.';

  @override
  String get handgriff_wandschrift_hilfe =>
      'Drag the lantern across the wall. Tap what you are looking for.';

  @override
  String get handgriff_wandschrift_staub => 'There is dust on it. Wipe it off.';

  @override
  String get handgriff_wandschrift_falsch => 'That isn’t it. Look closely.';

  @override
  String get handgriff_wandschrift_tipp =>
      'Somewhere around here. Look closely.';

  @override
  String handgriff_wandschrift_stand(int n, int alle) {
    return '$n of $alle';
  }

  @override
  String get handgriff_zwerge_hilfe =>
      'Tap the gnome the sign belongs to. Tap the sign for the next one.';

  @override
  String get handgriff_zwerge_falsch =>
      'That isn’t his. He smiles all the same.';

  @override
  String get handgriff_trocknen_hilfe =>
      'Drag the hat to turn it. The dark sides are still wet.';

  @override
  String get handgriff_trocknen_brenzlig =>
      'Something is scorching. Keep turning, quickly!';

  @override
  String get handgriff_trocknen_tipp =>
      'Wettest side to the fire. Don’t wait too long, and don’t spin it.';

  @override
  String get handgriff_tragen_hilfe =>
      'Drag left or right to tilt the board. The cake slides that way.';

  @override
  String get handgriff_tragen_rutscht =>
      'Stop! It’s slipping. Everybody stand still.';

  @override
  String get handgriff_tragen_tipp =>
      'You get some help for a moment. Small movements, and early.';

  @override
  String get handgriff_kurve_hilfe =>
      'Drag the paper up and the night runs backwards. Tap the place the note is talking about.';

  @override
  String get handgriff_kurve_anders =>
      'Something happened here, too. But not that.';

  @override
  String get handgriff_sicherungen_hilfe =>
      'Tap a switch and watch the needle. In the orange zone the fuse gets hot.';

  @override
  String get handgriff_sicherungen_knall => 'Bang. Screw in a new fuse.';

  @override
  String get handgriff_sicherungen_drehen =>
      'Drag in a circle around the fuse. First the old one out, then the new one in.';

  @override
  String get handgriff_taschenuhr_hilfe =>
      'Take hold of whatever comes first. Then pull, pry or turn in circles, always anticlockwise.';

  @override
  String get handgriff_taschenuhr_zufrueh =>
      'Not yet. Something else comes first.';

  @override
  String get handgriff_taschenuhr_eile => 'Slower. Click by click.';

  @override
  String get handgriff_kochen_hilfe =>
      'Take whatever goes in first and bring it to the pot. Tapping works too.';

  @override
  String get handgriff_kochen_schneiden =>
      'Draw the knife downwards, cut by cut.';

  @override
  String get handgriff_kochen_ruehren => 'Stir in circles. Not too fast.';

  @override
  String get handgriff_kochen_kneten =>
      'Push the dough away in long strokes, each time in a different direction.';

  @override
  String get handgriff_kochen_formen =>
      'Lay the flat loaves side by side on the hot plate.';

  @override
  String get handgriff_kochen_spaeter => 'That comes later.';

  @override
  String get handgriff_kochen_erst => 'Stir first.';

  @override
  String get handgriff_kochen_erst_kneten => 'Knead first.';

  @override
  String get handgriff_kochen_eile => 'Slower. It\'s splashing.';

  @override
  String get handgriff_kochen_brennt => 'Stir! It\'s sticking.';

  @override
  String get handgriff_kochen_weint =>
      'You can\'t see a thing. Wait until the tears have dried.';

  @override
  String get handgriff_kochen_nachsehen => 'No peeking.';

  @override
  String handgriff_kochen_naechstes(String was) {
    return 'Next: $was.';
  }

  @override
  String get handgriff_maschine_hilfe =>
      'Take hold of a part and move it the way it wants to go. Tapping works too.';

  @override
  String get handgriff_maschine_spaeter =>
      'Not yet. Something else comes first.';

  @override
  String get handgriff_maschine_eile =>
      'Slowly. This thing is older than you are.';

  @override
  String get handgriff_maschine_laeuten => 'One at a time.';

  @override
  String get handgriff_maschine_lahm =>
      'Put your back into it, and don\'t let go.';

  @override
  String get handgriff_maschine_ungeduld => 'Hands off. Now you have to wait.';

  @override
  String get handgriff_maschine_zukurz =>
      'Too soon. It is still hanging in mid-air.';

  @override
  String get handgriff_maschine_zuweit =>
      'Too late. It bumps and springs back.';

  @override
  String get handgriff_chemie_hilfe =>
      'Take something from the table and hold it where it is needed. Tapping works too.';

  @override
  String get handgriff_chemie_spaeter => 'Not yet. Something else comes first.';

  @override
  String get handgriff_chemie_warm => 'Warm enough. Put the glass back.';

  @override
  String get handgriff_chemie_einer =>
      'One. Away with the bottle before the second one falls.';

  @override
  String get handgriff_chemie_nass => 'Wet enough. Pull the paper out.';

  @override
  String get handgriff_chemie_brodelt =>
      'It is about to boil over. Hold it higher.';

  @override
  String get handgriff_chemie_zuviel => 'That was one too many. Start again.';

  @override
  String get handgriff_chemie_eile => 'Too fast. Count more slowly.';

  @override
  String get handgriff_tasten_hilfe =>
      'Put your thumb on the watch and move it slowly. Then set the clock in your head to match.';

  @override
  String get handgriff_tasten_hastig =>
      'Careful, the hands are uncovered! Feel slowly, don’t swipe.';

  @override
  String get handgriff_tasten_falsch => 'That isn’t it yet. Feel it once more.';

  @override
  String get handgriff_tasten_falsch_kurz =>
      'The long hand is right. Feel the short, thick one again.';

  @override
  String get handgriff_tasten_falsch_lang =>
      'The short hand is nearly right. Feel the long, thin one again.';

  @override
  String get handgriff_tasten_tipp_oben =>
      'Two dots side by side: that is where the twelve is.';

  @override
  String get handgriff_tasten_tipp_lang =>
      'The long, thin hand shows the minutes.';

  @override
  String get handgriff_tasten_tipp_kurz =>
      'The short, thick hand shows the hour. If it lies between two, the earlier one counts.';

  @override
  String get handgriff_tasten_frueher => 'Earlier';

  @override
  String get handgriff_tasten_spaeter => 'Later';

  @override
  String get handgriff_tasten_pruefen => 'That’s the time';

  @override
  String get handgriff_waage_hilfe =>
      'Put a roll on the scales. Then slide the two weights until the beam is level.';

  @override
  String get handgriff_waage_falsch =>
      'That one is honest. Subtract whoever else is on the scales.';

  @override
  String get handgriff_waage_urteil => 'This one’s lying';

  @override
  String get handgriff_waage_buch => 'Book';

  @override
  String get handgriff_waage_waage => 'Scales';

  @override
  String get handgriff_waage_tipp_rolle => 'Put this roll on the scales.';

  @override
  String get handgriff_waage_tipp_gewicht =>
      'Now the beam is level. Tens at the top, ones at the bottom.';

  @override
  String get handgriff_waage_tipp_luegt =>
      'With this roll the difference is bigger than with all the others.';

  @override
  String get handgriff_bilder_hilfe =>
      'Tap a picture to look at it closely. Then drag it to its place.';

  @override
  String get handgriff_bilder_pruefen => 'That’s how it was';

  @override
  String handgriff_bilder_falsch(int zahl) {
    return 'Not yet. Already in the right place: $zahl.';
  }

  @override
  String handgriff_bilder_tipp(int platz) {
    return 'This picture belongs in place $platz.';
  }

  @override
  String get handgriff_bilder_tipp_fertig =>
      'Look through them once more. Everything is right.';

  @override
  String get handgriff_faust_auftrag => 'Pull on each thing once.';

  @override
  String get handgriff_faust_hilfe =>
      'Drag something from the cloth over to the hand, then give it a good pull.';

  @override
  String get handgriff_faust_zieh => 'Now hold on to the other end and pull.';

  @override
  String get handgriff_faust_reisst => 'Too hard. Pull, don’t tear.';

  @override
  String get handgriff_faust_falsch => 'A shake of the head. That wasn’t it.';

  @override
  String get handgriff_faust_nochmal =>
      'Which thing was it? Put it in that hand once more.';

  @override
  String get handgriff_faust_kampf =>
      'Somebody is pulling back! Keep the knot between the marks.';

  @override
  String get handgriff_faust_entgleitet =>
      'It’s gone. Hold it tighter and pull once more.';

  @override
  String get handgriff_faust_kippt =>
      'Somebody nearly fell off the chair. Just hold on, don’t topple anyone.';

  @override
  String get handgriff_faust_tipp_probier =>
      'Take one that hasn’t been in that hand yet.';

  @override
  String get handgriff_faust_tipp_weniger =>
      'It certainly wasn’t this one. One less.';

  @override
  String get handgriff_faust_tipp_dies => 'Now there is only one left.';

  @override
  String get handgriff_faust_tipp_zieh =>
      'Hold the loose end and pull it slowly away from the hand until it goes tight.';

  @override
  String get handgriff_faust_tipp_halte =>
      'When the other side leans back, pull harder. When it goes slack, ease off.';

  @override
  String get handgriff_dunkelgang_gehen =>
      'Left, right. Always tap the foot whose turn it is.';

  @override
  String get handgriff_dunkelgang_klappe => 'Push the flap up.';

  @override
  String get handgriff_dunkelgang_still => 'Stand quite still.';

  @override
  String get handgriff_dunkelgang_fangen =>
      'Catch yourself with your right foot.';

  @override
  String get handgriff_dunkelgang_drehen => 'Turn until you can see something.';

  @override
  String get handgriff_dunkelgang_weiter => 'Walk towards the light.';

  @override
  String get handgriff_dunkelgang_los => 'Pull yourself free.';

  @override
  String get handgriff_dunkelgang_greifen =>
      'Reach for something to hold on to.';

  @override
  String get handgriff_dunkelgang_bund => 'Pull the keys off the hook.';

  @override
  String get handgriff_dunkelgang_lauf => 'Run.';

  @override
  String get handgriff_dunkelgang_brot => 'Hide the keys.';

  @override
  String get handgriff_dunkelgang_hand => 'Hold on to the hand.';

  @override
  String get handgriff_dunkelgang_tipp =>
      'You can’t do anything wrong here. Just go along with it.';

  @override
  String get handgriff_diktat_auftrag =>
      'Pick the next sentence and dictate it.';

  @override
  String get handgriff_diktat_hilfe =>
      'Pick the next sentence. Tap for each piece as soon as the pencil rests.';

  @override
  String get handgriff_diktat_sag =>
      'Tap to go on speaking as soon as the pencil rests.';

  @override
  String get handgriff_diktat_pruefe =>
      'One word is wrong. Tap it on the sheet.';

  @override
  String get handgriff_diktat_frueh => 'Something is missing before that.';

  @override
  String get handgriff_diktat_schnell => 'Slowly. I’m still writing.';

  @override
  String get handgriff_diktat_halb => 'Full stop? Or is there more?';

  @override
  String get handgriff_diktat_stimmt => 'That one is written correctly.';

  @override
  String get handgriff_diktat_offen => 'There is still a wrong word in there.';

  @override
  String get handgriff_diktat_tipp_satz => 'This sentence comes next.';

  @override
  String get handgriff_diktat_tipp_wort => 'Nobody said that word.';

  @override
  String get handgriff_diktat_tipp_selbst =>
      'You speak, and the pencil keeps up.';

  @override
  String get handgriff_dienst_auftrag =>
      'Look at the watch. Which line belongs here?';

  @override
  String get handgriff_dienst_hilfe =>
      'Find the line that fits the time, then do what it says.';

  @override
  String get handgriff_dienst_frueh =>
      'At this hour it was the turn of something else.';

  @override
  String get handgriff_dienst_nie => 'That stays where it is.';

  @override
  String get handgriff_dienst_klirrt =>
      'It jingled. Wait a moment, then go more slowly.';

  @override
  String get handgriff_dienst_tragen => 'Take hold of it and bring it across.';

  @override
  String get handgriff_dienst_leise => 'Slowly, so that nothing jingles.';

  @override
  String get handgriff_dienst_reiben => 'Rub until it shines.';

  @override
  String get handgriff_dienst_schuetteln => 'Tap until it is plump again.';

  @override
  String get handgriff_dienst_klopfen => 'Tap on the door.';

  @override
  String get handgriff_dienst_giessen => 'Press and hold to pour.';

  @override
  String get handgriff_dienst_warten => 'Press and hold, and keep still.';

  @override
  String get handgriff_dienst_lampen => 'Bring the candle to the lamps.';

  @override
  String get handgriff_dienst_tipp_zeile => 'It is the turn of this line now.';

  @override
  String get handgriff_dienst_tipp_tun => 'The hands know what they are doing.';

  @override
  String get handgriff_souffleur_auftrag =>
      'Whisper the line that goes with what is being acted.';

  @override
  String get handgriff_souffleur_hilfe =>
      'Take a card and draw your whisper all the way to the ear on the stage.';

  @override
  String get handgriff_souffleur_falsch => 'That line belongs somewhere else.';

  @override
  String get handgriff_souffleur_psst => 'Shh. There is no line missing here.';

  @override
  String get handgriff_souffleur_tipp_karte =>
      'This card fits. Hold on to it and draw the whisper up to the ear.';

  @override
  String get handgriff_souffleur_tipp_selbst =>
      'Listen, this is how it sounds.';

  @override
  String get handgriff_souffleur_tipp_pause =>
      'Nothing is missing just now. Simply stay quiet.';

  @override
  String get handgriff_comic_hilfe =>
      'Have a look at the loose pictures. Which one comes first?';

  @override
  String get handgriff_comic_kleben => 'Glue it in';

  @override
  String get handgriff_comic_frueh =>
      'Not yet. Something else happened before that.';

  @override
  String get handgriff_comic_fuehren => 'Follow the dot with your hand.';

  @override
  String get handgriff_comic_leise => 'Pull very slowly, or it will squeak.';

  @override
  String get handgriff_comic_tippen =>
      'Keep tapping until the picture is finished.';

  @override
  String get handgriff_comic_reiben => 'Rub back and forth.';

  @override
  String get handgriff_comic_halten => 'Press the picture and hold on.';

  @override
  String get handgriff_comic_quietscht => 'It squeaks. Even more slowly.';

  @override
  String get handgriff_comic_tipp_wahl => 'This picture comes next.';

  @override
  String get handgriff_comic_tipp_spiel =>
      'Sit back. This picture plays itself.';

  @override
  String get handgriff_knuell_hilfe =>
      'Take one of the paper balls and pull it open slowly.';

  @override
  String get handgriff_knuell_riss =>
      'Rip. Luckily there is sticky tape. Pull more slowly.';

  @override
  String get handgriff_knuell_gegen =>
      'That only pushes the creases together. Smooth from the middle to the edge.';

  @override
  String get handgriff_knuell_lies => 'Which sentence is the true one? Tap it.';

  @override
  String get handgriff_knuell_ordne =>
      'All the sentences are here. Drag them into an order you could say out loud.';

  @override
  String get handgriff_knuell_vorlesen => 'Read aloud';

  @override
  String get handgriff_knuell_stockt =>
      'It falters here. This sentence comes too early.';

  @override
  String get handgriff_knuell_tipp_ziehen =>
      'Pull the paper from the middle outwards, and do it slowly.';

  @override
  String get handgriff_knuell_tipp_glaetten =>
      'Smooth it with your hand from the middle to the edge until you can read everything.';

  @override
  String get handgriff_knuell_tipp_lesen =>
      'The right sentence leaves nothing out and doesn’t blame anybody.';

  @override
  String get handgriff_knuell_tipp_ordnen =>
      'One sentence is in the right place now. Try reading it out loud.';

  @override
  String get handgriff_blitz_hilfe =>
      'In the dark you only see what the flash shows you. Tap as soon as the door opens.';

  @override
  String get handgriff_blitz_los => 'Lights out';

  @override
  String get handgriff_blitz_laedt => 'The flash is still charging.';

  @override
  String handgriff_blitz_frueh(String name) {
    return 'Too early. $name blinks. Wait until the door opens.';
  }

  @override
  String get handgriff_blitz_leer => 'Nothing but darkness, nicely exposed.';

  @override
  String handgriff_blitz_nochmal(int zahl) {
    String _temp0 = intl.Intl.pluralLogic(
      zahl,
      locale: localeName,
      other:
          '$zahl pictures are still missing. Back to the start, slower this time.',
      one: 'One picture is still missing. Back to the start, slower this time.',
    );
    return '$_temp0';
  }

  @override
  String get handgriff_blitz_tipp_los => 'It has to be dark first.';

  @override
  String get handgriff_blitz_tipp =>
      'Watch for the strip of light. From now on a ring shows you when the door is about to open.';

  @override
  String get handgriff_blitz_tipp_selbst =>
      'At the next door, somebody presses the button for you.';

  @override
  String get handgriff_kette_hilfe =>
      'Tap everybody once and they will tell you where they want to be. Drag them to move them.';

  @override
  String get handgriff_kette_anpacken => 'Grab hold';

  @override
  String get handgriff_kette_dunkel => 'Lights out';

  @override
  String handgriff_kette_falsch(int platz) {
    return 'At number $platz somebody grabs at thin air.';
  }

  @override
  String get handgriff_kette_tipp_frag =>
      'There are still three dots over some of the heads. Ask those first.';

  @override
  String get handgriff_kette_tipp_figur =>
      'There are still three dots over some of the pieces. Tap those first.';

  @override
  String handgriff_kette_tipp(int platz, String name) {
    return 'Number $platz should be: $name.';
  }

  @override
  String get handgriff_kette_tipp_fertig => 'That’s right. Now all together.';

  @override
  String get handgriff_kasse_auftrag => 'Check every slot against the list.';

  @override
  String get handgriff_kasse_hilfe =>
      'Tap one of the piles and swipe the coins into their slots.';

  @override
  String handgriff_kasse_stand(int nummer, int von) {
    return '$nummer of $von counted';
  }

  @override
  String get handgriff_kasse_vergleiche =>
      'Does every slot match the number on the list? If not, tap the wrong slot.';

  @override
  String get handgriff_kasse_stimmt => 'All correct';

  @override
  String get handgriff_kasse_gut => 'Correct to the cent.';

  @override
  String handgriff_kasse_zuwenig(String wert) {
    return 'Something is missing here: $wert.';
  }

  @override
  String handgriff_kasse_zuviel(String wert) {
    return 'There is one too many here: $wert.';
  }

  @override
  String handgriff_kasse_cent(String menge) {
    return '$menge cents';
  }

  @override
  String get handgriff_kasse_falsch =>
      'One of the slots doesn’t match the list. Better count again.';

  @override
  String handgriff_kasse_rinne_stimmt(String wert) {
    return 'This slot is fine: $wert. Count again.';
  }

  @override
  String get handgriff_kasse_gang => 'Tap somebody and listen to their steps.';

  @override
  String get handgriff_kasse_schuh => 'Show the shoe';

  @override
  String get handgriff_kasse_sauber => 'There is no money stuck to this shoe.';

  @override
  String get handgriff_kasse_klebt => 'There it is! Pull hard.';

  @override
  String get handgriff_kasse_tipp_haufen =>
      'This pile hasn’t been counted yet.';

  @override
  String get handgriff_kasse_tipp_wische =>
      'Swipe across the coins and they jump into their slots.';

  @override
  String get handgriff_kasse_tipp_vergleiche =>
      'Now every slot shows how many there are. Compare them with the list.';

  @override
  String get handgriff_kasse_tipp_rinne => 'Look at this slot. Tap it.';

  @override
  String get handgriff_kasse_tipp_stimmt => 'Here every slot matches the list.';

  @override
  String get handgriff_kasse_tipp_hoer =>
      'Have everybody take a few steps first.';

  @override
  String get handgriff_kasse_tipp_person =>
      'This sound comes from the shoe. With the others it comes from somewhere else.';

  @override
  String get handgriff_kasse_tipp_zieh =>
      'Hold on to the coin and pull it far away.';

  @override
  String get handgriff_pantomime_auftrag =>
      'Guess what somebody here is showing you without words.';

  @override
  String get handgriff_pantomime_hilfe =>
      'Watch closely, then hold up the card that fits. The badges on the table show a gesture once more.';

  @override
  String get handgriff_pantomime_ruhe => 'Quiet please';

  @override
  String handgriff_pantomime_stand(int nummer, int von) {
    return '$nummer of $von';
  }

  @override
  String get handgriff_pantomime_falsch =>
      'A firm shake of the head. That isn’t it at all.';

  @override
  String get handgriff_pantomime_knapp =>
      'A flat hand wobbles. Part of it is right, just not all of it.';

  @override
  String get handgriff_pantomime_tipp_geste =>
      'Pay special attention to this gesture.';

  @override
  String get handgriff_pantomime_tipp_weniger =>
      'These cards fit least of all. Put them aside.';

  @override
  String get handgriff_pantomime_tipp_karte => 'Hold up this card.';

  @override
  String get handgriff_toene_hilfe =>
      'Tap a sound to hear it. Then drag it to its place.';

  @override
  String get handgriff_toene_vorspiel =>
      'Listen closely. In a moment it will all be jumbled up.';

  @override
  String get handgriff_toene_abspielen => 'Play it';

  @override
  String handgriff_toene_falsch(int zahl) {
    String _temp0 = intl.Intl.pluralLogic(
      zahl,
      locale: localeName,
      other: 'The first $zahl are right. After that it stumbles.',
      one: 'The first sound is right. After that it stumbles.',
      zero: 'Even the first sound is wrong.',
    );
    return '$_temp0';
  }

  @override
  String handgriff_toene_tipp(int platz) {
    return 'This sound comes in place $platz.';
  }

  @override
  String get handgriff_toene_tipp_fertig => 'Everything is right. Play it.';

  @override
  String get handgriff_streifen_hilfe =>
      'Slide the strips under one another. When two edges fit, you’ll hear it.';

  @override
  String get handgriff_streifen_hilfe_spiegel =>
      'Tap a strip to turn it over. Then put together what belongs together.';

  @override
  String get handgriff_streifen_falsch =>
      'Read the end of one out loud, and then the beginning of the other.';

  @override
  String get handgriff_streifen_bricht =>
      'Slower. This paper can’t stand being hurried.';

  @override
  String get handgriff_streifen_tipp => 'These two belong together.';

  @override
  String get handgriff_streifen_tipp_drehen =>
      'Now everything is the right way round.';

  @override
  String get handgriff_handwerk_hilfe =>
      'Take a piece and put it where it belongs. Tapping works too.';

  @override
  String get handgriff_maschine_los =>
      'Stay on it. Don’t let go until it’s enough.';

  @override
  String get handgriff_maschine_fremd => 'That isn’t part of it.';

  @override
  String get handgriff_schere_hilfe =>
      'Pick up the scissors, set them down at the start and guide them slowly along the line.';

  @override
  String get handgriff_schere_schnell => 'Slowly. Nothing is supposed to tear.';

  @override
  String get handgriff_schere_daneben =>
      'Stay on the edge. All we are doing is opening.';

  @override
  String get handgriff_schere_tipp =>
      'Just a little at a time, then a little more.';

  @override
  String get handgriff_birne_hilfe =>
      'Take hold of a bulb and turn it anticlockwise.';

  @override
  String get handgriff_birne_tipp =>
      'Anticlockwise. Tapping works too, a few times in a row.';

  @override
  String get handgriff_birne_falsch =>
      'The other way round. You are only screwing it in tighter.';

  @override
  String get handgriff_schraffur_hilfe =>
      'Rub the pencil across the sheet. The grooves stay white.';

  @override
  String get handgriff_schraffur_tipp =>
      'This line is showing already. Keep rubbing.';

  @override
  String get handgriff_rohrpost_hilfe =>
      'Set all the points first. Then pull the lever once for each canister.';

  @override
  String get handgriff_rohrpost_hebel => 'Pull the lever';

  @override
  String handgriff_rohrpost_stand(int n, int alle) {
    return '$n of $alle';
  }

  @override
  String get handgriff_rohrpost_klemmt =>
      'That one has rusted solid. It always sends things the same way.';

  @override
  String get handgriff_rohrpost_druck =>
      'You can’t move the points under pressure. All the canisters have to go through or come back first.';

  @override
  String handgriff_rohrpost_falsch(String ort) {
    return '$ort: “That isn’t for us!” Everything comes back.';
  }

  @override
  String get handgriff_rohrpost_stumm =>
      'No clack. That canister hasn’t arrived anywhere. Everything comes back.';

  @override
  String get handgriff_rohrpost_tipp =>
      'These points need to start the other way round.';

  @override
  String get handgriff_rohrpost_stimmt =>
      'All the points are set correctly. Pull the lever.';

  @override
  String handgriff_rohrpost_ansage(int nr, String seite) {
    String _temp0 = intl.Intl.selectLogic(seite, {
      'links': 'left',
      'other': 'right',
    });
    return 'Points $nr are set to the $_temp0.';
  }

  @override
  String get handgriff_beet_hilfe =>
      'Drag each plant to a spot. Or tap the plant first, then the spot.';

  @override
  String handgriff_beet_platz(String name, int nummer) {
    return '$name, spot $nummer';
  }

  @override
  String handgriff_beet_stelle(int nummer) {
    return 'Spot $nummer in the bed';
  }

  @override
  String handgriff_beet_tipp(String name) {
    return '$name: that’s the right spot.';
  }

  @override
  String get handgriff_tisch_hilfe =>
      'Drag everyone to a chair. Or tap the person first, then the chair.';

  @override
  String handgriff_tisch_platz(String name, int nummer) {
    return '$name, chair $nummer';
  }

  @override
  String handgriff_tisch_stuhl(int nummer) {
    return 'Chair $nummer';
  }

  @override
  String handgriff_tisch_tipp(String name) {
    return '$name is in the right seat now.';
  }

  @override
  String get handgriff_wenden_hilfe => 'Tap a card to pick it up.';

  @override
  String get handgriff_wenden_tipp =>
      'Cards have two sides. Swipe sideways to turn it over.';

  @override
  String get altstadt_fall => 'Case';

  @override
  String get altstadt_fall_annehmen => 'I will look into it.';

  @override
  String altstadt_fall_fang_an(String namen) {
    return 'These were nearby: $namen. Start there.';
  }

  @override
  String altstadt_fall_gesehen(String zeit) {
    return 'Did you see anything $zeit?';
  }

  @override
  String altstadt_fall_gesehen_du(String zeit) {
    return 'Did you see anything $zeit?';
  }

  @override
  String altstadt_fall_wo(String zeit) {
    return 'Where were you $zeit?';
  }

  @override
  String altstadt_fall_wo_du(String zeit) {
    return 'Where were you $zeit?';
  }

  @override
  String get altstadt_fall_sie => 'I think it was you.';

  @override
  String get altstadt_fall_sie_du => 'I think it was you.';

  @override
  String get altstadt_fall_sicher =>
      'Are you sure? People do not quickly forget being accused for nothing. It costs a star.';

  @override
  String get altstadt_fall_sicher_offen =>
      'You do not know all the clues yet. Are you sure anyway? A false accusation costs a star.';

  @override
  String get altstadt_fall_ja => 'Yes. It was you.';

  @override
  String get altstadt_fall_ja_du => 'Yes. It was you.';

  @override
  String get altstadt_fall_nicht => 'Not yet.';

  @override
  String get altstadt_fall_spur => 'What was left behind here?';

  @override
  String get altstadt_fall_zuhause => 'at home';

  @override
  String get altstadt_fall_wartet => 'Someone is waiting for you at the agency';

  @override
  String get altstadt_und => 'and';

  @override
  String get altstadt_fall_neu => 'New case';

  @override
  String get altstadt_fall_geloest => 'Case solved';

  @override
  String get altstadt_fall_ruf => 'Your reputation in town';

  @override
  String altstadt_fall_klient(String name) {
    return '$name is waiting for you.';
  }

  @override
  String get altstadt_fall_anhoeren => 'Listen';

  @override
  String get altstadt_fall_keiner =>
      'There is no case at the moment. You will hear when someone is waiting at the agency.';

  @override
  String get altstadt_fall_erst =>
      'Do a few people a favour first. Then word gets round that you are the one to ask.';

  @override
  String altstadt_fall_hinweise(int da, int alle) {
    return 'Clues: $da of $alle';
  }

  @override
  String get altstadt_fall_verdaechtige => 'Suspects';

  @override
  String get altstadt_fall_streichen => 'Tap anyone you can rule out.';

  @override
  String altstadt_fall_gestrichen(String name) {
    return '$name, ruled out';
  }

  @override
  String altstadt_fall_frag(String name) {
    return 'Ask $name';
  }

  @override
  String altstadt_fall_suche(String ort) {
    return 'Search the scene: $ort';
  }

  @override
  String get altstadt_fall_suchen => 'Look for traces';

  @override
  String get altstadt_fall_vor_ort => 'Found at the scene';

  @override
  String altstadt_fall_von(String name) {
    return 'Says $name';
  }

  @override
  String altstadt_fall_schatten(String was) {
    return 'Silhouette: $was';
  }

  @override
  String get altstadt_fall_schatten_kurz => 'A shadow behind the curtain';

  @override
  String get altstadt_fall_irrt => 'Exactly one statement is wrong.';

  @override
  String get altstadt_fall_alibi_offen => 'Not asked yet';

  @override
  String altstadt_fall_alibi(String wo) {
    return 'Was $wo';
  }

  @override
  String get altstadt_fall_hilfe => 'Ask Marlies (costs a star)';

  @override
  String get altstadt_fall_wer => 'You have all the clues. Who did it?';

  @override
  String altstadt_fall_stand(int faelle, int sterne) {
    return '$faelle solved, $sterne stars';
  }

  @override
  String altstadt_fall_naechster(int n) {
    return 'The next step comes after $n solved cases.';
  }

  @override
  String get altstadt_fall_akten => 'Solved cases';

  @override
  String altstadt_fall_sterne(int n) {
    return '$n of 3 stars';
  }

  @override
  String get altstadt_jetzt => 'out and about now';

  @override
  String get altstadt_plakat_titel => 'Old town stroll';

  @override
  String get altstadt_plakat =>
      'No job. Just the town and everyone who lives in it.';

  @override
  String get altstadt_plakat_marke => 'No clock, always a new little case';

  @override
  String altstadt_plakat_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n favours done',
      one: '1 favour done',
    );
    return '$_temp0';
  }

  @override
  String get einsatz_muenze_kurz => 'Coin';

  @override
  String get beschattung_umziehen => 'Change coat';

  @override
  String get welt_hilfe_laufen_pc =>
      'Click on the ground and you walk there. Or use the keys:';

  @override
  String get welt_hilfe_laufen_handy =>
      'Tap the ground and you walk there. Or drag with your thumb at the bottom left.';

  @override
  String get welt_hilfe_laufen_pad => 'Walk with the left stick.';

  @override
  String get welt_hilfe_tun_pc =>
      'Click on a person or a round marker to deal with it. When you stand next to it, you can also press:';

  @override
  String get welt_hilfe_tun_handy =>
      'Tap a person or a round marker to deal with it.';

  @override
  String welt_hilfe_folgen_pc(String name) {
    return 'Click on $name to follow at a safe distance.';
  }

  @override
  String welt_hilfe_folgen_handy(String name) {
    return 'Tap $name to follow at a safe distance.';
  }

  @override
  String get beschattung_jetzt_bild =>
      'Something is going on. Raise the camera!';

  @override
  String get beschattung_mangel_weit => 'Too far away, move closer';

  @override
  String get beschattung_mangel_verdeckt => 'Something is in the way';

  @override
  String get beschattung_mangel_zeitung => 'The newspaper hides the face';

  @override
  String get beschattung_mangel_warten => 'Wait for the moment';

  @override
  String beschattung_beweis_anderes(String was) {
    return 'This one shows: $was. It does not prove this answer.';
  }

  @override
  String beschattung_stern_fehlt(String was) {
    return 'Not in a picture yet: $was';
  }

  @override
  String beschattung_stern_gestutzt(int a, int b) {
    return 'Noticed: $a, started over: $b';
  }

  @override
  String get befragung_naechste => 'Choose the next person';

  @override
  String get solo_fluestern => 'What they whisper to you';

  @override
  String get handgriff_ding_lose => 'This can be moved. Drag it aside.';

  @override
  String get handgriff_ding_nichts => 'Nothing special about it.';

  @override
  String get party_solo_karte_ja => 'Yes, I’ll do that';

  @override
  String get party_solo_nach_pech => 'What happens next?';

  @override
  String get party_solo_dank =>
      'Thank you for investigating and shuddering along.';

  @override
  String get handgriff_blinken_hilfe =>
      'Press and hold anywhere to light every lamp. Short for a dot, longer for a dash.';

  @override
  String get handgriff_blinken_hilfe_sehen =>
      'There is a light flashing over there. You write down every flash.';

  @override
  String get handgriff_blinken_hilfe_lesen => 'Which letter is that? Tap it.';

  @override
  String get handgriff_blinken_kurz => 'Short';

  @override
  String get handgriff_blinken_lang => 'Long';

  @override
  String get handgriff_blinken_nochmal => 'Watch again';

  @override
  String handgriff_blinken_zulang(String b) {
    return 'That was too long. Every lamp goes out, and the $b starts again.';
  }

  @override
  String handgriff_blinken_zukurz(String b) {
    return 'That was too short. Hold the light for longer. The $b starts again.';
  }

  @override
  String get handgriff_blinken_falsch =>
      'That one only looks similar. Compare it dot by dot.';

  @override
  String get handgriff_blinken_tipp_kurz => 'Everybody counts to one. Short.';

  @override
  String get handgriff_blinken_tipp_lang => 'Everybody counts to three. Long.';

  @override
  String get handgriff_blinken_ansage =>
      'The quay at night. Hold to light every lamp.';

  @override
  String get handgriff_knoten_hilfe => 'Pull the glowing end along the dots.';

  @override
  String get handgriff_knoten_hilfe_kreuzung =>
      'Tap a crossing to switch the thin rope from over to under. Then pull tight.';

  @override
  String get handgriff_knoten_hilfe_ziehen =>
      'Pull whenever the long rope hangs slack.';

  @override
  String get handgriff_knoten_ziehen => 'Pull tight';

  @override
  String get handgriff_knoten_warte =>
      'The sea is pulling now. Wait until the rope hangs slack.';

  @override
  String get handgriff_knoten_tipp =>
      'This crossing was the wrong way round. Now it is right.';

  @override
  String get handgriff_knoten_stimmt =>
      'The knot is right. Pull tight when the rope hangs slack.';

  @override
  String handgriff_knoten_ansage(int nr, String lage) {
    String _temp0 = intl.Intl.selectLogic(lage, {
      'unten': 'under',
      'other': 'over',
    });
    return 'Crossing $nr: the thin rope lies $_temp0.';
  }

  @override
  String get buero_titel => 'Your office';

  @override
  String get buero_unter =>
      'Furnish the agency just as you like it. Every case you solve brings stars for furniture, keepsakes and visitors.';

  @override
  String get buero_marke => 'Home';

  @override
  String get buero_ab => 'Opens after the first chapter of the long story';

  @override
  String get buero_eintreten => 'Go inside';

  @override
  String get buero_verlassen => 'Leave the office';

  @override
  String get buero_laedt => 'Marlies is unlocking the door …';

  @override
  String get buero_einrichten => 'Furnish';

  @override
  String get buero_fertig => 'Done';

  @override
  String buero_sterne(int n) {
    return '$n stars left';
  }

  @override
  String get buero_ansehen => 'Look';

  @override
  String get buero_hinsetzen => 'Sit down';

  @override
  String get buero_aufstehen => 'Stand up';

  @override
  String get buero_abheben => 'Pick up';

  @override
  String get buero_oeffnen => 'Open';

  @override
  String get buero_lauschen => 'Switch on';

  @override
  String get buero_blaettern => 'Browse';

  @override
  String get buero_auflegen => 'Play some music';

  @override
  String get buero_hinausgehen => 'Go out';

  @override
  String get buero_spielen => 'Play a note';

  @override
  String get nebenbei_schuetteln => 'Shake';

  @override
  String get nebenbei_rascheln => 'Rustle';

  @override
  String get nebenbei_riechen => 'Smell it';

  @override
  String get nebenbei_klopfen => 'Knock on it';

  @override
  String get nebenbei_hupen => 'Honk';

  @override
  String get nebenbei_aufdrehen => 'Turn it on';

  @override
  String get nebenbei_planschen => 'Dip a hand in';

  @override
  String get nebenbei_springen => 'Jump in';

  @override
  String get nebenbei_spuelen => 'Flush';

  @override
  String get nebenbei_spielen => 'Play';

  @override
  String get nebenbei_klingeln => 'Ring';

  @override
  String get nebenbei_stoebern => 'Rummage';

  @override
  String get nebenbei_naschen => 'Have a nibble';

  @override
  String get nebenbei_abstauben => 'Dust it off';

  @override
  String get nebenbei_lauschen => 'Listen';

  @override
  String get nebenbei_umlegen => 'Flip it';

  @override
  String get nebenbei_ausprobieren => 'Try it out';

  @override
  String get nebenbei_zug => 'Make a move';

  @override
  String get nebenbei_drehen => 'Give it a turn';

  @override
  String get nebenbei_sprechen => 'Speak into it';

  @override
  String get nebenbei_druecken => 'Press';

  @override
  String get nebenbei_spiegeln => 'Look in the mirror';

  @override
  String get nebenbei_anstossen => 'Give it a nudge';

  @override
  String get nebenbei_aufschuetteln => 'Plump it up';

  @override
  String get nebenbei_schneeball => 'Throw a snowball';

  @override
  String get buero_zeichnen => 'Draw';

  @override
  String get buero_hindurchsehen => 'Look through';

  @override
  String get buero_zu_tagesfall => 'Case of the day';

  @override
  String get buero_zu_geschichte => 'All cases';

  @override
  String get buero_zu_radio => 'Night radio';

  @override
  String get buero_zu_kartei => 'Card index';

  @override
  String get buero_zu_akte => 'Open the file';

  @override
  String get buero_zu_asservate => 'Evidence room';

  @override
  String get buero_zu_wege => 'Crossroads';

  @override
  String get buero_zu_profil => 'Your badge';

  @override
  String get buero_zu_post => 'Deliveries';

  @override
  String get buero_zu_abzeichen => 'Badges';

  @override
  String get buero_zu_gemeinsam => 'Investigate together';

  @override
  String get buero_zu_sammlung => 'Collection';

  @override
  String get buero_zu_ablage => 'Sort the files';

  @override
  String get buero_zu_puppenhaus => 'Doll’s house';

  @override
  String get buero_zu_altstadt => 'Into the old town';

  @override
  String get buero_zu_beschattung => 'Tail someone';

  @override
  String get buero_zu_einsatz => 'Night mission';

  @override
  String buero_weiter_mit(String titel) {
    return 'Continue with $titel';
  }

  @override
  String get buero_alles_geloest =>
      'No open case. The desk is empty, and that is a strange feeling.';

  @override
  String get buero_telefon_klingelt => 'The telephone is ringing.';

  @override
  String buero_es_klopft(String wer) {
    return 'There is a knock. $wer is here.';
  }

  @override
  String get buero_gruppe_andenken => 'Keepsakes';

  @override
  String get buero_gruppe_sitzen => 'Seating';

  @override
  String get buero_gruppe_tische => 'Tables';

  @override
  String get buero_gruppe_schraenke => 'Cabinets';

  @override
  String get buero_gruppe_licht => 'Light';

  @override
  String get buero_gruppe_gruen => 'Plants';

  @override
  String get buero_gruppe_boden => 'Carpets';

  @override
  String get buero_gruppe_klang => 'Sound';

  @override
  String get buero_gruppe_kurios => 'Curiosities';

  @override
  String get buero_gruppe_hof => 'Yard';

  @override
  String get buero_gruppe_haus => 'Storage';

  @override
  String get buero_gruppe_farbe => 'Walls and floors';

  @override
  String get buero_einwand_boden => 'There is no floor here.';

  @override
  String get buero_einwand_besetzt => 'Something is already standing here.';

  @override
  String get buero_einwand_draussen => 'That belongs in the yard.';

  @override
  String get buero_einwand_drinnen => 'That belongs indoors.';

  @override
  String get buero_einwand_tuer => 'The space by the door has to stay clear.';

  @override
  String get buero_einwand_weg => 'Nobody could get past any more.';

  @override
  String get buero_fest => 'That is built in and stays here.';

  @override
  String get buero_farbe => 'Colour';

  @override
  String get buero_zurueckgeben => 'Return';

  @override
  String get buero_ins_lager => 'To storage';

  @override
  String buero_kostet(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n stars',
      one: '1 star',
    );
    return '$_temp0';
  }

  @override
  String get buero_umsonst => 'free';

  @override
  String get buero_steht_schon => 'already placed';

  @override
  String buero_zu_teuer(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'You still need $n stars for this.',
      one: 'You still need one star for this.',
    );
    return '$_temp0';
  }

  @override
  String buero_nach_kapitel(String titel) {
    return 'Arrives after $titel';
  }

  @override
  String get buero_lager_leer =>
      'Storage is empty. Anything you clear out of the house ends up here.';

  @override
  String get buero_zuruecksetzen => 'Everything as on day one';

  @override
  String get buero_zuruecksetzen_frage =>
      'Put everything back the way it was on day one? You will get your stars back.';

  @override
  String get buero_hilfe_tippen =>
      'Tap a piece, then drag it. Drag new things from the drawer into the room, or tap them.';

  @override
  String get buero_hilfe_tasten =>
      'Click a piece of furniture and drag it to its new place. Drag new things from the drawer into the room.';

  @override
  String get buero_hilfe_pad =>
      'A picks a piece up and puts it down, Y changes its colour. X leads to the drawer, B back to the room.';

  @override
  String get buero_woher =>
      'You earn stars everywhere: for chapters, night missions, tailing jobs, the doll’s house, the case of the day, the court and favours in the old town.';

  @override
  String get buero_wuensche => 'Wishes';

  @override
  String get buero_wunsch_erfuellt => 'Wish granted';

  @override
  String buero_wunsch_lohn(int n) {
    return '$n stars more';
  }

  @override
  String get buero_gaestebuch => 'Guest book';

  @override
  String get buero_gaestebuch_leer =>
      'Nobody has been here yet. After every solved case, visitors turn up sooner or later.';

  @override
  String get buero_gaestebuch_vorn =>
      'Everyone who has been here is in it. Everyone else is still to come.';

  @override
  String get buero_blatt_zurueck => 'Previous page';

  @override
  String get buero_blatt_vor => 'Next page';

  @override
  String buero_will_reden(String wer) {
    return '$wer has something to tell you.';
  }

  @override
  String buero_stand(int besuche, int moebel) {
    String _temp0 = intl.Intl.pluralLogic(
      besuche,
      locale: localeName,
      other: '$besuche visits',
      one: 'One visit',
      zero: 'No visits yet',
    );
    String _temp1 = intl.Intl.pluralLogic(
      moebel,
      locale: localeName,
      other: '$moebel pieces of your own',
      one: 'one piece of your own',
      zero: 'no furniture of your own',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String get buero_gesperrt =>
      'Opens once the locked cabinet is open: first chapter of the story.';

  @override
  String get buero_wand => 'Wall colour';

  @override
  String buero_boden_in(String raum) {
    return 'Floor: $raum';
  }

  @override
  String get buero_wand_gruen => 'Fir green';

  @override
  String get buero_wand_nachtblau => 'Night blue';

  @override
  String get buero_wand_kirschrot => 'Cherry red';

  @override
  String get buero_wand_senf => 'Mustard';

  @override
  String get buero_wand_petrol => 'Teal';

  @override
  String get buero_wand_altrosa => 'Old rose';

  @override
  String get buero_wand_grau => 'Grey';

  @override
  String get buero_wand_hell => 'Pale sand';

  @override
  String get buero_boden_parquet => 'Parquet';

  @override
  String get buero_boden_planks => 'Floorboards';

  @override
  String get buero_boden_carpet => 'Fitted carpet';

  @override
  String get buero_boden_checker => 'Chequered tiles';

  @override
  String get buero_boden_tiles => 'Tiles';

  @override
  String get buero_boden_linoleum => 'Linoleum';

  @override
  String get buero_boden_stone => 'Stone';

  @override
  String get buero_boden_gravel => 'Gravel';

  @override
  String get buero_boden_grass => 'Grass';

  @override
  String get buero_boden_gasse => 'Cobbles';

  @override
  String get buero_boden_snow => 'Snow';

  @override
  String get abzeichen_ohren => 'A Keen Ear';

  @override
  String get abzeichen_ohren_text => 'Label ten tapes in Earwitness.';

  @override
  String get abzeichen_goldohr => 'Golden Ear';

  @override
  String get abzeichen_goldohr_text =>
      'Label ten tapes without rings and without a mistake.';

  @override
  String get abzeichen_zettel => 'Everything Labelled';

  @override
  String get abzeichen_zettel_text =>
      'Label every tape in Poldi’s eight boxes.';

  @override
  String get ohr_titel => 'Earwitness';

  @override
  String get ohr_unter => 'You see nothing. You hear everything.';

  @override
  String get ohr_marke => 'Sixteen boxes of tape';

  @override
  String get ohr_beginnen => 'Thread a tape';

  @override
  String get ohr_alle => 'All boxes';

  @override
  String get ohr_vorwort =>
      'Poldi Navratil, sound effects artist from Vienna, left behind eight boxes full of tapes. None of them says who can be heard on it. Put on your headphones, recognise people by the way they walk, and write the labels he never wrote.';

  @override
  String get ohr_los => 'Play';

  @override
  String get ohr_halt => 'Stop';

  @override
  String get ohr_zurueck => 'Back five seconds';

  @override
  String get ohr_anfang => 'To the beginning';

  @override
  String get ohr_tempo => 'Speed';

  @override
  String get ohr_links => 'Left ear only';

  @override
  String get ohr_rechts => 'Right ear only';

  @override
  String get ohr_beide => 'Both ears';

  @override
  String get ohr_regal => 'Poldi\'s shoe rack';

  @override
  String get ohr_regal_text =>
      'Tap a pair of shoes: they take a few steps. Then tap the trail they belong to.';

  @override
  String ohr_hand(String name) {
    return '$name in your hand. Which trail?';
  }

  @override
  String get ohr_wer => 'Who is walking here?';

  @override
  String ohr_spur(int nr) {
    return 'Trail $nr';
  }

  @override
  String get ohr_spur_leer => 'still empty';

  @override
  String get ohr_pruefen => 'Check the label';

  @override
  String get ohr_fehlt => 'There is still a gap on the label.';

  @override
  String ohr_falsch(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n entries are wrong.',
      one: 'One entry is wrong.',
    );
    return '$_temp0';
  }

  @override
  String get ohr_welche => 'Which? (one star)';

  @override
  String get ohr_nochmal => 'Hear it again';

  @override
  String get ohr_rat => 'Poldi\'s advice';

  @override
  String get ohr_licht => 'Lights on!';

  @override
  String get ohr_weiter => 'Next tape';

  @override
  String get ohr_bei_licht => 'Listen with the lights on';

  @override
  String get ohr_kisten => 'To the boxes';

  @override
  String get ohr_hier => 'This is it';

  @override
  String get ohr_hier_leer => 'Stop the tape at the spot and tap “This is it”.';

  @override
  String ohr_hier_bei(String zeit) {
    return 'Marked at $zeit';
  }

  @override
  String get ohr_ringe => 'Show rings';

  @override
  String get ohr_ringe_text =>
      'Without rings only your hearing counts. That earns you a golden ear.';

  @override
  String get ohr_gold => 'Heard everything, saw nothing: a golden ear.';

  @override
  String ohr_zu(int n, String kiste) {
    return 'Opens after $n tapes in “$kiste”';
  }

  @override
  String ohr_band(int nr) {
    return 'Tape $nr';
  }

  @override
  String ohr_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n tapes labelled',
      one: 'One tape labelled',
    );
    return '$_temp0';
  }

  @override
  String get ohr_kein_ton =>
      'The sound is off. That is why the line below the room says what you would be hearing.';

  @override
  String get ohr_kopfhoerer =>
      'Best with headphones: you can hear whether someone walks on the left or on the right. It works for two as well: one of you has the headphones, the other has the label, and you will have to talk.';

  @override
  String get ohr_reihe => 'Tap them in order.';

  @override
  String get ohr_weniger => 'One less';

  @override
  String get ohr_mehr => 'One more';

  @override
  String get ohr_laedt => 'Threading the tape …';

  @override
  String ohr_klang(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'absatz': 'High heels',
      'stiefel': 'Heavy boots',
      'schlappen': 'Slippers',
      'gummi': 'Squeaking rubber soles',
      'holz': 'Hollow wood',
      'schlurf': 'Dragging soles',
      'nagel': 'Hobnailed shoes',
      'barfuss': 'Bare feet',
      'pfote': 'Paws with claws',
      'sandale': 'Light sandals',
      'leder': 'Creaking leather',
      'sporn': 'Boots with buckles',
      'rad': 'A squeaking wheel',
      'socke': 'Socks',
      'stock': 'A cane',
      'tuer': 'A door',
      'other': 'A sound',
    });
    return '$_temp0';
  }

  @override
  String get party_karte_endgueltig =>
      'This is final. The other options are then gone for this decision.';

  @override
  String get kab_titel => 'Puzzle Cabinet';

  @override
  String get kab_unter =>
      'An old cabinet with many drawers. Each holds something to be solved with your hands.';

  @override
  String get kab_marke => 'Puzzles';

  @override
  String kab_stand(int n, int m) {
    return '$n of $m story puzzles stamped';
  }

  @override
  String get kab_tag_titel => 'Round of the day';

  @override
  String get kab_tag_text =>
      'Five tasks, the same for everyone. Easy on Mondays, tricky on Sundays.';

  @override
  String get kab_tag_fertig =>
      'Done for today. At midnight there will be five new ones on the tray.';

  @override
  String get kab_tag_los => 'Start the round';

  @override
  String kab_tag_weiter(int n) {
    return 'Continue with task $n';
  }

  @override
  String kab_tag_serie(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return '$_temp0 in a row';
  }

  @override
  String kab_tag_nr(int n, int m) {
    return 'Task $n of $m';
  }

  @override
  String get kab_tag_ende => 'Round complete';

  @override
  String get kab_tag_sauber =>
      'All five without a single hint. They will talk about this on the stairs.';

  @override
  String get kab_tag_gut =>
      'Five tasks, five stamps. New ones will be waiting tomorrow.';

  @override
  String get kab_tag_teilen => 'Share the result';

  @override
  String kab_tag_teilen_text(String datum, String stempel, String zeit) {
    return 'Mordakte, the puzzle round of $datum: $stempel in $zeit. Can you do it, too?';
  }

  @override
  String kab_zeit(String zeit) {
    return 'Time $zeit';
  }

  @override
  String get kab_frisch => 'Fresh task';

  @override
  String get kab_frisch_text =>
      'A new one every time. Solve a level and the next one opens.';

  @override
  String kab_stufe(int n) {
    return 'Level $n';
  }

  @override
  String kab_stufe_zu(int n) {
    return 'Level $n, still locked';
  }

  @override
  String get kab_geschichte => 'From the story';

  @override
  String kab_verschlossen(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cards are still locked. They come with later chapters.',
      one: 'One card is still locked. It comes with a later chapter.',
    );
    return '$_temp0';
  }

  @override
  String get kab_alle_da => 'Every card in this drawer is open.';

  @override
  String kab_fach_stand(int n, int m) {
    return '$n of $m';
  }

  @override
  String get kab_fach_neu => 'always new';

  @override
  String kab_geloest_mal(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n fresh tasks solved',
      one: '1 fresh task solved',
    );
    return '$_temp0';
  }

  @override
  String get kab_rang_0 => 'Newcomer';

  @override
  String get kab_rang_1 => 'Apprentice';

  @override
  String get kab_rang_2 => 'Journeyman';

  @override
  String get kab_rang_3 => 'Master';

  @override
  String kab_rang_neu(String rang) {
    return 'New rank in this drawer: $rang';
  }

  @override
  String get kab_sauber => 'No help';

  @override
  String get kab_gut => 'Solved';

  @override
  String get kab_hilfe => 'With help';

  @override
  String get kab_ungestempelt => 'not stamped yet';

  @override
  String get kab_noch_einmal => 'Once more';

  @override
  String get kab_naechste => 'Next task';

  @override
  String get kab_stempel_besser =>
      'Solve it without a hint or a mistake and the stamp turns gold.';

  @override
  String get kab_verschicken => 'Share this task';

  @override
  String kab_verschicken_text(String titel) {
    return 'Mordakte, a task from the Puzzle Cabinet: “$titel”. Can you manage without a hint?';
  }

  @override
  String get kab_kopiert => 'Copied. You can paste it now.';

  @override
  String get kab_zur_lade => 'Back to the drawer';

  @override
  String get kab_zum_schrank => 'Back to the cabinet';

  @override
  String get kab_ueberraschung => 'Surprise me';

  @override
  String get kab_ueberraschung_text => 'Something you have not had for a while';

  @override
  String get kab_kaputt =>
      'This task does not exist. Perhaps something is missing at the end of the address.';

  @override
  String get kab_stimmt => 'Correct.';

  @override
  String get kab_alle => 'Open the cabinet';

  @override
  String kab_plakat_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n rounds complete',
      one: '1 round complete',
    );
    return '$_temp0';
  }

  @override
  String get buero_zu_kabinett => 'Open the Puzzle Cabinet';

  @override
  String get abzeichen_stempler => 'Well Stamped';

  @override
  String get abzeichen_stempler_text =>
      'Solve fifty story puzzles without help, in the cabinet or in their chapter.';

  @override
  String get abzeichen_tablett => 'Empty Tray';

  @override
  String get abzeichen_tablett_text =>
      'Complete ten rounds of the day in the Puzzle Cabinet.';

  @override
  String get kab_turnier => 'Puzzle tournament';

  @override
  String get kab_turnier_text =>
      'Two to six people, one device. Each round you open a drawer, and everyone solves a puzzle of their own from it.';

  @override
  String get kab_turnier_los => 'Start the tournament';

  @override
  String get kab_turnier_auf => 'Set up a tournament';

  @override
  String get kab_turnier_wer => 'Who is playing?';

  @override
  String get kab_turnier_name => 'Name';

  @override
  String kab_turnier_gesicht(String name) {
    return 'A different face for $name';
  }

  @override
  String get kab_turnier_dazu => 'One more';

  @override
  String kab_turnier_weg(String name) {
    return '$name is not playing';
  }

  @override
  String get kab_turnier_runden => 'Rounds';

  @override
  String get kab_turnier_schwer => 'How tricky?';

  @override
  String get kab_turnier_leicht => 'Easy-going';

  @override
  String get kab_turnier_mittel => 'Solid';

  @override
  String get kab_turnier_hart => 'Tricky';

  @override
  String kab_turnier_dauer(int n) {
    return 'Takes about $n minutes.';
  }

  @override
  String kab_turnier_runde(int n, int m) {
    return 'Round $n of $m';
  }

  @override
  String kab_turnier_sucht(String name) {
    return '$name chooses';
  }

  @override
  String get kab_turnier_warum =>
      'Whoever is behind picks the drawer. And whoever picks goes first.';

  @override
  String kab_turnier_warum_erst(String name) {
    return 'Nobody is behind yet, so $name simply goes first.';
  }

  @override
  String kab_turnier_dran(String name) {
    return '$name is up';
  }

  @override
  String kab_turnier_gib(String name) {
    return 'Hand the device to $name. The clock only starts once the puzzle is on the table.';
  }

  @override
  String get kab_turnier_zusehen =>
      'Watching is allowed. Everyone gets a different puzzle.';

  @override
  String get kab_turnier_bereit => 'I’m ready';

  @override
  String kab_turnier_davor(String name, String stempel, String zeit) {
    return '$name: $stempel, $zeit';
  }

  @override
  String get kab_turnier_auf_wort => 'Gave up';

  @override
  String get kab_turnier_aufgeben => 'Give up?';

  @override
  String kab_turnier_aufgeben_text(String name) {
    return 'Then $name gets no points this round.';
  }

  @override
  String get kab_turnier_doch => 'Keep playing';

  @override
  String get kab_turnier_ja => 'Give up';

  @override
  String get kab_turnier_stand => 'The score';

  @override
  String kab_turnier_punkte(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n points',
      one: '1 point',
    );
    return '$_temp0';
  }

  @override
  String get kab_turnier_regel =>
      'Three points without help, two for solving it, one with a hint. The fastest gets two more.';

  @override
  String get kab_turnier_naechste => 'Next round';

  @override
  String get kab_turnier_zum_ende => 'To the prize-giving';

  @override
  String kab_turnier_sieg(String name) {
    return '$name wins';
  }

  @override
  String kab_turnier_gleich(String name) {
    return 'The same number of points. $name was just quicker.';
  }

  @override
  String get kab_turnier_sieg_text =>
      'The cabinet takes a bow. It sticks for a moment, then it’s fine again.';

  @override
  String get kab_turnier_revanche => 'Rematch';

  @override
  String kab_turnier_teilen_text(String liste) {
    return 'Mordakte, puzzle tournament: $liste. Who dares next time?';
  }

  @override
  String get kab_turnier_abbruch => 'End the tournament?';

  @override
  String get kab_turnier_abbruch_text => 'The score will be lost.';

  @override
  String get kab_turnier_abbruch_ja => 'End it';

  @override
  String kab_mehr(int n) {
    return 'More cards ($n)';
  }

  @override
  String get zeitung_kw_richtig => 'Everything you have written is right.';

  @override
  String zeitung_kw_falsch(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n letters are wrong.',
      one: 'One letter is wrong.',
    );
    return '$_temp0';
  }

  @override
  String zeitung_kw_gitter(int g, int n) {
    return 'Crossword, $g of $n words solved';
  }

  @override
  String zeitung_kw_stand(int g, int n) {
    return '$g of $n words';
  }

  @override
  String get zeitung_kw_buchstabe => 'Show a letter';

  @override
  String get zeitung_kw_pruefen => 'Check';

  @override
  String get zeitung_kw_quer => 'Across';

  @override
  String get zeitung_kw_runter => 'Down';

  @override
  String get zeitung_kw_davor => 'Previous clue';

  @override
  String get zeitung_kw_danach => 'Next clue';

  @override
  String zeitung_kw_laenge(int n) {
    return '($n)';
  }

  @override
  String get zeitung_kw_loesung => 'Hidden word';

  @override
  String get zeitung_kw_loeschen => 'Delete letter';

  @override
  String get zeitung_kw_schreiben => 'Choose letters';

  @override
  String get zeitung_bild_original => 'Original';

  @override
  String get zeitung_bild_faelschung => 'Forgery';

  @override
  String zeitung_bild_stand(int g, int n) {
    return '$g of $n differences';
  }

  @override
  String get zeitung_bild_hilfe => 'Show roughly where';

  @override
  String get zeitung_titel => 'The Lantern';

  @override
  String get zeitung_motto => 'The paper for everyone still awake at night';

  @override
  String zeitung_nummer(int n) {
    return 'Number $n';
  }

  @override
  String get zeitung_preis => 'Price: a little time';

  @override
  String get zeitung_kurz => 'In brief';

  @override
  String get zeitung_detektei => 'From the agency';

  @override
  String get zeitung_rat => 'Miss Zwick advises';

  @override
  String get zeitung_wetter => 'The weather';

  @override
  String get zeitung_kw_titel => 'Crossword';

  @override
  String zeitung_kw_text(int n) {
    return '$n words and one hidden word';
  }

  @override
  String get zeitung_kw_weiter => 'Started. The pencil is still there.';

  @override
  String get zeitung_bild_titel => 'Original and forgery';

  @override
  String zeitung_bild_text(int n) {
    return '$n things are wrong in the second picture.';
  }

  @override
  String zeitung_bild_gefunden(int n) {
    return 'You found all $n differences. Not much gets past you.';
  }

  @override
  String get zeitung_scheine => 'Also today';

  @override
  String get zeitung_schein_fall =>
      'Three statements, and one of them is wrong';

  @override
  String get zeitung_schein_nacht =>
      'One house, one clock, one question: who was where?';

  @override
  String get zeitung_schein_runde => 'Five tasks, the same for everyone';

  @override
  String get zeitung_schein_da => 'Used for today';

  @override
  String get zeitung_anzeigen => 'Small ads';

  @override
  String get zeitung_anzeigen_text => 'Like one? Tap to cut it out.';

  @override
  String get zeitung_ausschneiden => 'Cut out';

  @override
  String get zeitung_loch => 'You cut an ad out here.';

  @override
  String get zeitung_mappe => 'Scrapbook';

  @override
  String zeitung_mappe_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Scrapbook, $n ads',
      one: 'Scrapbook, 1 ad',
      zero: 'Scrapbook, still empty',
    );
    return '$_temp0';
  }

  @override
  String zeitung_mappe_text(int n, int m) {
    return '$n of $m ads from The Lantern, all cut out by hand.';
  }

  @override
  String get zeitung_gestern => 'Yesterday’s solution';

  @override
  String get zeitung_gestern_dreh =>
      'Yesterday’s solution is printed upside down. Tap to turn it.';

  @override
  String get zeitung_stapel => 'Still lying around';

  @override
  String get zeitung_heute => 'Today';

  @override
  String zeitung_stapel_stand(int n) {
    return '$n of 2 puzzles solved';
  }

  @override
  String get zeitung_zur_titelseite => 'Back to the front page';

  @override
  String zeitung_serie(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return 'Read $_temp0 in a row';
  }

  @override
  String zeitung_teilen(String datum) {
    return 'Mordakte, The Lantern of $datum:';
  }

  @override
  String get zeitung_unter =>
      'Fresh every day: a crossword, a picture puzzle and everything that went wrong in the old town.';

  @override
  String get zeitung_marke => 'Daily';

  @override
  String get zeitung_lesen => 'Read the paper';

  @override
  String get zeitung_gelesen => 'Read today';

  @override
  String get abzeichen_abonnent => 'Subscriber';

  @override
  String get abzeichen_abonnent_text =>
      'Solve both puzzles in The Lantern on ten days.';

  @override
  String get abzeichen_schnipsel => 'Sharp Scissors';

  @override
  String get abzeichen_schnipsel_text =>
      'Cut twenty five small ads out of The Lantern.';

  @override
  String get zeitung_bote_kanal => 'The daily paper';

  @override
  String get zeitung_bote_leer => 'A fresh edition is waiting at the door.';

  @override
  String get zeitung_bote_dazu => 'Crossword and picture puzzle are waiting.';

  @override
  String get zeitung_bote_titel => 'Shall the paper knock?';

  @override
  String get zeitung_bote_text =>
      'One notification a day with the headline, never more.';

  @override
  String zeitung_bote_um(int n) {
    return '$n:00';
  }

  @override
  String get zeitung_bote_nie => 'Not at all';

  @override
  String get zeitung_bote_verboten =>
      'Notifications are switched off for Mordakte. You can allow them in the settings of your device.';

  @override
  String get zeitung_bote_widget => 'Put it on the home screen';

  @override
  String get zeitung_krimi => 'The Weekly Mystery';

  @override
  String get zeitung_krimi_reihe => 'Frau Kiebitz takes a look';

  @override
  String zeitung_krimi_teil(int n) {
    return 'Part $n of 7';
  }

  @override
  String zeitung_krimi_weiter(String tag) {
    return 'To be continued on $tag';
  }

  @override
  String get zeitung_krimi_ende_heute => 'Today: the solution.';

  @override
  String get zeitung_krimi_tipp => 'My guess';

  @override
  String get zeitung_krimi_streichen => 'Cross out';

  @override
  String get zeitung_krimi_zurueck => 'Suspect again';

  @override
  String get zeitung_krimi_hilfe =>
      'Cross out who cannot have done it. The sooner you guess right, the more stars you get.';

  @override
  String zeitung_krimi_getippt(String tag) {
    return 'Your guess has stood since $tag. You can change it until Sunday.';
  }

  @override
  String get zeitung_krimi_aufloesen => 'Read the solution';

  @override
  String get zeitung_krimi_erst => 'Make your guess first, then look.';

  @override
  String get zeitung_krimi_so_war_es => 'What really happened';

  @override
  String get zeitung_krimi_richtig => 'You were right';

  @override
  String get zeitung_krimi_falsch => 'Not quite';

  @override
  String zeitung_krimi_lohn(int n, String tag) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n stars',
      one: 'One star',
    );
    return '$_temp0 for your office, guessed on $tag';
  }

  @override
  String get zeitung_krimi_neu => 'A new case begins on Monday.';

  @override
  String zeitung_krimi_entlastet(String tag) {
    return 'In the clear since $tag';
  }

  @override
  String get zeitung_krimi_wars => 'This was the one';

  @override
  String get zeitung_krimi_stand_gestrichen => 'crossed out';

  @override
  String get zeitung_krimi_stand_tipp => 'your guess';

  @override
  String zeitung_krimi_teilen(String titel, String tag) {
    return 'Mordakte, weekly mystery “$titel”: guessed right on $tag.';
  }

  @override
  String get zeitung_bote_krimi_neu => 'A new weekly mystery begins today.';

  @override
  String get zeitung_bote_krimi_ende => 'Today you find out who did it.';

  @override
  String get abzeichen_kiebitz => 'Lapwing';

  @override
  String get abzeichen_kiebitz_text => 'Guessed five weekly mysteries right.';

  @override
  String get ohr_tag => 'Tape of the Day';

  @override
  String get ohr_tag_text =>
      'The same one for everybody, easy on Mondays, hard on Sundays.';

  @override
  String get ohr_tag_fertig =>
      'Labelled for today. There will be a new one tomorrow.';

  @override
  String ohr_serie(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days in a row',
      one: 'One day in a row',
    );
    return '$_temp0';
  }

  @override
  String get ohr_lose => 'Loose Tapes';

  @override
  String get ohr_lose_text =>
      'A whole box in no particular order. It never runs out.';

  @override
  String get ohr_leicht => 'Easy';

  @override
  String get ohr_mittel => 'Medium';

  @override
  String get ohr_schwer => 'Hard';

  @override
  String ohr_lose_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n loose tapes labelled',
      one: 'One loose tape labelled',
    );
    return '$_temp0';
  }

  @override
  String ohr_fund(int nr) {
    return 'Find $nr';
  }

  @override
  String get zeitung_schein_band => 'Listen in the dark: who is walking there?';

  @override
  String get ermittlung_zurueck_nochmal =>
      'Go back once more to leave the chapter. Your progress is saved.';

  @override
  String get zeitung_sammel => 'The Casebook';

  @override
  String get zeitung_sammel_text =>
      'Everything Frau Kiebitz has cleared up in recent weeks, for you to solve. You turn the page whenever you like. The earlier your guess is right, the more stars for your office.';

  @override
  String zeitung_sammel_stand(int n, int m) {
    return '$n of $m cases solved';
  }

  @override
  String zeitung_sammel_link(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'The Casebook: $n more cases to solve',
      one: 'The Casebook: one more case to solve',
      zero: 'The Casebook: all solved',
    );
    return '$_temp0';
  }

  @override
  String zeitung_sammel_weiter(String tag) {
    return 'On to $tag';
  }

  @override
  String get zeitung_sammel_ende => 'All the clues are in.';

  @override
  String get zeitung_sammel_naechster => 'Next case';

  @override
  String zeitung_sammel_bis(String tag) {
    return 'Read up to $tag';
  }

  @override
  String zeitung_sammel_teilen(String titel, String tag) {
    return 'Mordakte, Frau Kiebitz and “$titel”: right on $tag.';
  }

  @override
  String get zeitung_sammel_neu => 'Open';

  @override
  String get zeitung_roman => 'The Serial Novel';

  @override
  String get zeitung_roman_auch => 'Also waiting for your letters:';

  @override
  String zeitung_roman_teil(int n, int m) {
    return 'Part $n of $m';
  }

  @override
  String zeitung_roman_von(String name) {
    return 'by $name';
  }

  @override
  String get zeitung_roman_briefe =>
      'Three letters are waiting. You decide which one gets printed.';

  @override
  String get zeitung_roman_post => 'Letters to the Author';

  @override
  String get zeitung_roman_post_text =>
      'One of them gets printed. The novel then follows it.';

  @override
  String get zeitung_roman_drucken => 'Print this one';

  @override
  String get zeitung_roman_gedruckt => 'Printed';

  @override
  String get zeitung_roman_wort =>
      'The typesetter has dropped a word. Which one was it?';

  @override
  String get zeitung_roman_wort_erst =>
      'The text is still missing a word. Put it in, then you can deal with the letters.';

  @override
  String get zeitung_roman_notiz => 'Author’s note';

  @override
  String get zeitung_roman_redaktion => 'From the editor';

  @override
  String get zeitung_roman_zurueck => 'Previous part';

  @override
  String get zeitung_roman_vor => 'Next part';

  @override
  String zeitung_roman_schluesse(int n, int m) {
    return '$n of $m endings found';
  }

  @override
  String get zeitung_roman_offen => 'Not found yet';

  @override
  String get zeitung_roman_neu => 'Start again';

  @override
  String get zeitung_roman_neu_text =>
      'Different letters, different ending. It depends on whose letters you print most often.';

  @override
  String zeitung_roman_lohn(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n stars for your office',
      one: '$n star for your office',
    );
    return '$_temp0';
  }

  @override
  String zeitung_roman_teilen(String titel, String schluss) {
    return '“$titel”, the novel in The Lantern, ended like this for me: $schluss. How does yours end?';
  }

  @override
  String get alibi_titel => 'The False Alibi';

  @override
  String get alibi_unter =>
      'Everyone was there, except for one of you. Three to eight people, one device, ten minutes.';

  @override
  String get alibi_marke => 'Quick party game';

  @override
  String get alibi_spielen => 'Take a seat';

  @override
  String alibi_plakat_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Played $n times',
      one: 'Played once',
    );
    return '$_temp0';
  }

  @override
  String get alibi_wer => 'Who is at the table?';

  @override
  String get alibi_was => 'What do you want to play?';

  @override
  String get alibi_verhoer => 'The interrogation';

  @override
  String get alibi_verhoer_text =>
      'Ask, answer, bluff. One person has no idea where you were.';

  @override
  String get alibi_geschichten => 'Two stories';

  @override
  String get alibi_geschichten_text =>
      'One person was somewhere else and does not even know it.';

  @override
  String get alibi_skizze => 'The sketch';

  @override
  String get alibi_skizze_text =>
      'Everyone draws one picture. One person is guessing what it will be.';

  @override
  String get alibi_los => 'Let\'s go';

  @override
  String get alibi_austeilen => 'Deal the cards';

  @override
  String get alibi_verhoer_1 =>
      'Everyone secretly gets a ticket. It says where you were and what you did there. One ticket is blank.';

  @override
  String get alibi_verhoer_2 =>
      'Then the game asks the questions. Answer so that people believe you, but not too precisely. The blank ticket is listening.';

  @override
  String get alibi_verhoer_3 =>
      'In the end you vote. If you are caught, you still get to guess where everyone was.';

  @override
  String get alibi_geschichten_1 =>
      'Everyone gets a place. One person gets a different one, and the two are very much alike.';

  @override
  String get alibi_geschichten_2 =>
      'Nobody knows who it is. Watch whose answers do not fit yours.';

  @override
  String get alibi_geschichten_3 =>
      'It might be you. In that case only bluffing will help.';

  @override
  String get alibi_skizze_1 =>
      'Everyone secretly sees what to draw. One person only knows the theme.';

  @override
  String get alibi_skizze_2 =>
      'You take turns on one sheet of paper, only one line at a time.';

  @override
  String get alibi_skizze_3 =>
      'Clear enough to be believed. Vague enough not to give it away.';

  @override
  String alibi_nur_fuer(String name) {
    return 'For $name only';
  }

  @override
  String alibi_weg(String name) {
    return 'Hand the device to $name. Everyone else looks away.';
  }

  @override
  String get alibi_finger =>
      'Put your finger on the card. It only stays open while your finger is there.';

  @override
  String get alibi_druecken =>
      'Hold the card down. It only stays open while you press.';

  @override
  String get alibi_karte_zeigen => 'Turn the card over';

  @override
  String get alibi_karte_zu => 'Cover the card';

  @override
  String alibi_gemerkt(String name) {
    return 'Got it, on to $name';
  }

  @override
  String get alibi_gemerkt_letzte => 'Got it, let\'s start';

  @override
  String get alibi_erst_ansehen => 'Look at your card first';

  @override
  String alibi_du_warst(String wo) {
    return 'You were $wo.';
  }

  @override
  String get alibi_leer_titel => 'Not there';

  @override
  String get alibi_leer =>
      'Everyone else was at the same place. Find out where, and do not let it show.';

  @override
  String get alibi_zwei_fuss =>
      'One person was somewhere else. It might be you.';

  @override
  String get alibi_motiv_text =>
      'You are all drawing this, one line at a time.';

  @override
  String get alibi_skizze_leer =>
      'Everyone else knows what it is. Draw along and look convinced.';

  @override
  String alibi_frage_an(String name) {
    return 'A question for $name';
  }

  @override
  String alibi_mach_an(String name) {
    return '$name acts it out';
  }

  @override
  String get alibi_alle => 'All at once';

  @override
  String get alibi_laut => 'Read it out, then answer.';

  @override
  String get alibi_alle_text =>
      'Read the card out. On three, everyone does it at the same time.';

  @override
  String get alibi_weiter => 'Next';

  @override
  String get alibi_andere => 'Another card';

  @override
  String get alibi_genug => 'Heard enough';

  @override
  String get alibi_auf_drei => 'One, two, three';

  @override
  String get alibi_jetzt => 'Now!';

  @override
  String alibi_zeichnet(String name) {
    return '$name draws';
  }

  @override
  String get alibi_ein_strich =>
      'One single line. When you lift your finger, it is done.';

  @override
  String alibi_strich_nr(int n, int m) {
    return 'Line $n of $m';
  }

  @override
  String get alibi_radieren => 'Try again';

  @override
  String alibi_strich_weiter(String name) {
    return 'On to $name';
  }

  @override
  String get alibi_bild_fertig => 'The picture is done';

  @override
  String alibi_blatt(int n) {
    return 'The shared sheet with $n lines';
  }

  @override
  String get alibi_beraten => 'Who is bluffing?';

  @override
  String get alibi_beraten_text =>
      'Talk, accuse, deny everything. Just do not say out loud where you were.';

  @override
  String get alibi_beraten_skizze =>
      'Whose line does not belong? Just do not say out loud what it was meant to be.';

  @override
  String get alibi_zeit_um => 'Time is up';

  @override
  String get alibi_abstimmen => 'Vote in secret';

  @override
  String get alibi_zeigen => 'Everyone points on three';

  @override
  String get alibi_zeigen_text =>
      'Fingers ready? On three, everyone points at someone.';

  @override
  String alibi_stimmt_ab(String name) {
    return '$name votes';
  }

  @override
  String get alibi_stimme_text => 'Who has the false alibi?';

  @override
  String alibi_bin_ich(String name) {
    return 'I am $name';
  }

  @override
  String get alibi_einwerfen => 'Drop it in the box';

  @override
  String alibi_zeigt_auf(String name) {
    return 'Who is $name pointing at?';
  }

  @override
  String get alibi_zaehlen => 'The votes are being counted';

  @override
  String get alibi_echt => 'True';

  @override
  String get alibi_falsch => 'False';

  @override
  String alibi_erwischt(String name) {
    return '$name has been caught';
  }

  @override
  String alibi_entkommen(String name) {
    return '$name got away';
  }

  @override
  String alibi_stimmen(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n votes',
      one: '1 vote',
      zero: 'no votes',
    );
    return '$_temp0';
  }

  @override
  String alibi_raet(String name) {
    return '$name gets one guess';
  }

  @override
  String get alibi_raet_ort => 'Where was everyone else?';

  @override
  String get alibi_raet_motiv => 'What was the picture meant to be?';

  @override
  String alibi_regel(int a, int b) {
    return 'Suspected the right person: $a points. Not caught: $b. Caught but guessed right: $a.';
  }

  @override
  String alibi_ihr_wart(String wo) {
    return 'You were $wo.';
  }

  @override
  String alibi_ihr_und(String wo, String name, String anders) {
    return 'You were $wo. $name was $anders.';
  }

  @override
  String alibi_motiv_war(String motiv) {
    return 'The picture: $motiv';
  }

  @override
  String get alibi_schild => 'False alibi';

  @override
  String get alibi_ende_text =>
      'The minutes are closed. The tea has gone cold.';

  @override
  String get alibi_neuer_tisch => 'Change the table';

  @override
  String get alibi_buch => 'Sketchbook';

  @override
  String get alibi_buch_text =>
      'Your latest pictures. They stay on this device.';

  @override
  String alibi_buch_falsch(String name) {
    return '$name had no idea what it would be.';
  }

  @override
  String get alibi_buch_zu => 'Back to the table';

  @override
  String get alibi_abbruch => 'End the game?';

  @override
  String get alibi_abbruch_text => 'The score will be lost.';

  @override
  String get alibi_abbruch_ja => 'End it';

  @override
  String get alibi_abbruch_nein => 'Keep playing';

  @override
  String get alibi_teilen => 'Share the result';

  @override
  String alibi_teilen_text(String liste) {
    return 'Mordakte, The False Alibi: $liste. Who will you believe next time?';
  }

  @override
  String get alibi_unbekannt => 'Unknown';

  @override
  String get alibi_laut_mach => 'Read it out, then act it out. Without a word.';

  @override
  String get abzeichen_donner => 'Thunder by Hand';

  @override
  String get abzeichen_donner_text => 'Finish an episode of On the Air.';

  @override
  String get abzeichen_mikrofon => 'Golden Microphone';

  @override
  String get abzeichen_mikrofon_text =>
      'Air three episodes with every single cue right on the spot.';

  @override
  String get abzeichen_sendeschluss => 'And the Fog Lifts';

  @override
  String get abzeichen_sendeschluss_text =>
      'Air the first ten episodes of On the Air.';

  @override
  String get send_leute => 'Who’s at the table?';

  @override
  String send_leute_zahl(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n people',
      one: 'One person',
    );
    return '$_temp0';
  }

  @override
  String get send_leute_allein => 'You have the whole table to yourself.';

  @override
  String get send_leute_text =>
      'Everyone gets their own things and a colour. The script shows whose turn it is.';

  @override
  String get send_geraete => 'Everyone on their own device';

  @override
  String get send_geraete_text =>
      'Every phone becomes part of the sound table. In the same room, or everyone at home.';

  @override
  String get send_blau => 'Blue';

  @override
  String get send_gelb => 'Yellow';

  @override
  String get send_gruen => 'Green';

  @override
  String get send_rosa => 'Pink';

  @override
  String get send_plan_titel => 'Who does what?';

  @override
  String get send_plan_text =>
      'This is today’s table. If someone leaves in the middle of the show, the studio steps in.';

  @override
  String get send_plan_fern => 'We’re not in the same room';

  @override
  String get send_plan_fern_text =>
      'Every device plays the whole show. It’s best to be on a call at the same time.';

  @override
  String get send_plan_nah_text =>
      'Only this device makes any sound. Turn it up and put it in the middle.';

  @override
  String get send_plan_ich => 'I’m making sounds too';

  @override
  String get send_plan_ich_text =>
      'Otherwise this device is just the studio, on a TV for example.';

  @override
  String send_plan_deins(String name) {
    return '$name is about to turn on the red light. This is your part of the table, try it out.';
  }

  @override
  String get send_plan_zu =>
      'You have nothing on the table this time. Listen, and help work out who did it.';

  @override
  String gemeinsam_warte_studio(String name) {
    return '$name is dividing up the table.';
  }

  @override
  String get send_wahl_runde =>
      'Talk it over. Whoever you tap goes into the ending.';

  @override
  String get send_wahl_gast =>
      'Tap the person you suspect. The others will see it, and the studio decides.';

  @override
  String send_punktgenau(int gut, int von) {
    return '$gut out of $von right on cue.';
  }

  @override
  String send_daneben(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Grabbed the wrong thing $n times.',
      one: 'Grabbed the wrong thing once.',
    );
    return '$_temp0';
  }

  @override
  String send_runde_unter(int nr) {
    return 'Episode $nr. Everyone makes the sounds together.';
  }

  @override
  String get send_uebung => 'Finger Exercise';

  @override
  String get send_uebung_text =>
      'Ferdl reads out old slips of paper, and the table has to answer at once. It keeps getting faster, and more and more lands on the table. Three cups of coffee, then it’s over.';

  @override
  String get send_uebung_los => 'Go';

  @override
  String get send_uebung_zu =>
      'After the first episode Poldi clears the table for this.';

  @override
  String send_uebung_rekord(int n) {
    return 'Best result: $n';
  }

  @override
  String send_uebung_punkte(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n grabs',
      one: 'One grab',
    );
    return '$_temp0';
  }

  @override
  String send_uebung_tassen(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cups left',
      one: 'One cup left',
      zero: 'No cups left',
    );
    return '$_temp0';
  }

  @override
  String get send_uebung_neu => 'Poldi is rearranging.';

  @override
  String send_uebung_nichts(String was) {
    return 'Not a sound. It should have been this: $was.';
  }

  @override
  String send_uebung_statt(String recht, String was) {
    return 'That was: $was. It should have been this: $recht.';
  }

  @override
  String get send_uebung_nochmal => 'Once more';

  @override
  String get send_uebung_bestwert => 'This table has never been so fast.';

  @override
  String get send_uebung_bereit =>
      'Four things to begin with. Listen, then grab.';

  @override
  String get send_schreib => 'Your Own Case';

  @override
  String get send_schreib_vorwort =>
      'Frau Brandl is on holiday and the page in the typewriter is blank. Choose what is missing, who was nearby and what everyone sounds like. Then send the case to someone who has to solve it. All the voices and sounds are ready.';

  @override
  String get send_schreib_karte =>
      'Make up a short case yourself and send it to friends. They make the sounds and have to work out who did it.';

  @override
  String get send_schreib_los => 'Write one yourself';

  @override
  String get send_schreib_was => 'What is missing in the morning?';

  @override
  String get send_schreib_worauf => 'What gives the culprit away?';

  @override
  String get send_schreib_stufe1 => 'The walk, and what they carry';

  @override
  String get send_schreib_stufe2 => 'Also how they arrive';

  @override
  String get send_schreib_stufe3 => 'Also how they announce themselves';

  @override
  String get send_schreib_wetter => 'And the weather?';

  @override
  String get send_schreib_gang => 'Walks like this';

  @override
  String get send_schreib_mit => 'Carries';

  @override
  String get send_schreib_fort => 'Arrives by';

  @override
  String get send_schreib_rein => 'Announces themselves';

  @override
  String get send_schreib_anders => 'unlike the culprit';

  @override
  String send_schreib_sagt(String satz) {
    return '“$satz”';
  }

  @override
  String get send_schreib_vorige => 'Go back';

  @override
  String get send_schreib_naechste => 'Go on';

  @override
  String get send_schreib_war => 'Did it';

  @override
  String get send_schreib_war_nicht => 'Did not do it';

  @override
  String get send_schreib_leicht =>
      'It works. Anyone who listens will soon have it.';

  @override
  String get send_schreib_mittel => 'It works. You have to listen carefully.';

  @override
  String get send_schreib_schwer =>
      'It works, and it is mean: each of the others differs in just one thing.';

  @override
  String send_schreib_gleich(String wer, String taeter) {
    return '$wer sounds exactly like $taeter. Change something about one of them.';
  }

  @override
  String get send_schreib_stimme =>
      'All three are played by the same person, and there is only one of them in the studio. Swap somebody.';

  @override
  String get send_schreib_schicken => 'Send it';

  @override
  String send_schreib_gruss(String titel) {
    return 'Mordakte, a short case I wrote: “$titel”. Make the sounds and work out who did it.';
  }

  @override
  String get send_schreib_probe => 'Try it yourself';

  @override
  String get send_schreib_runde => 'Play it together';

  @override
  String get send_schreib_wuerfeln => 'Different case';

  @override
  String get send_schreib_code => 'On a PC the code works too:';

  @override
  String get send_schreib_weiter => 'Back to writing';

  @override
  String get send_fall_oeffnen => 'Enter a code';

  @override
  String get send_fall_frage =>
      'Has someone written you a case? Type the code here, or paste the whole link.';

  @override
  String get send_fall_feld => 'Code or link';

  @override
  String get send_fall_los => 'On the air';

  @override
  String get send_fall_falsch =>
      'There is no case for this code. Is a character missing?';

  @override
  String send_fall_von(String name) {
    return 'A case by $name';
  }

  @override
  String get send_fall_selbst => 'Write one back';

  @override
  String get send_kurz => 'Nebel in Three Minutes';

  @override
  String get send_kurz_text =>
      'A fresh case every day, the same one for everybody. At night somebody comes and takes something, and you make it sound that way. Then three suspects walk in. Only one of them sounds exactly the same.';

  @override
  String get send_kurz_zu =>
      'After the first episode the Inspector may go on air every day.';

  @override
  String get send_kurz_heute => 'Today\'s case';

  @override
  String get send_kurz_noch => 'Another case';

  @override
  String send_kurz_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n short cases solved',
      one: 'One short case solved',
    );
    return '$_temp0';
  }

  @override
  String get send_kurz_runde =>
      'Nebel in Three Minutes. Today\'s case, everybody makes the sounds together.';

  @override
  String get abzeichen_stammhoerer => 'Regular Listener';

  @override
  String get abzeichen_stammhoerer_text =>
      'Solve twenty short cases with Inspector Nebel.';

  @override
  String get abzeichen_finger => 'Nimble Fingers';

  @override
  String get abzeichen_finger_text =>
      'Manage fifty grabs in one finger exercise.';

  @override
  String get send_titel => 'On the Air';

  @override
  String get send_unter =>
      'Broadcasting House, Vienna, 1958. You make the sounds.';

  @override
  String get send_marke => 'Twenty live radio plays';

  @override
  String get send_vorwort =>
      'Coconuts are a horse, a sheet of tin is thunder. Whatever is red in the script, you do. If it sounds different, the actors carry on as if it had been meant that way. And every week the same page is missing: the one that says who did it. You can work it out all the same, because every sound was yours.';

  @override
  String get send_beginnen => 'Into the studio';

  @override
  String send_folge(int nr) {
    return 'Episode $nr';
  }

  @override
  String get send_geduld => 'Patient director';

  @override
  String get send_geduld_text =>
      'The play waits for every cue, for as long as you need.';

  @override
  String send_zu(int nr) {
    return 'Episode $nr has to go out first.';
  }

  @override
  String send_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n episodes broadcast',
      one: 'One episode broadcast',
      zero: 'Nothing broadcast yet',
    );
    return '$_temp0';
  }

  @override
  String get send_probe => 'Try everything. Nobody is listening yet.';

  @override
  String get send_licht => 'Red light on';

  @override
  String get send_gerede => 'Straight on the air';

  @override
  String get send_weiter => 'Continue';

  @override
  String get send_auf_sendung => 'On the air';

  @override
  String get send_aus_sendung => 'Off';

  @override
  String get send_manuskript => 'Script';

  @override
  String get send_jetzt => 'Now!';

  @override
  String get send_gleich => 'Next';

  @override
  String get send_still => 'Hands off';

  @override
  String get send_halten => 'Press and hold';

  @override
  String get send_lauf => 'Tapping keeps it going, holding it down stops it.';

  @override
  String get send_festhalten => 'Hold it until it is quiet';

  @override
  String get send_frei => 'Anything. You decide.';

  @override
  String get send_selbst => 'Poldi does this one.';

  @override
  String get send_tasten => 'Keys 1 to 9 play the table from left to right.';

  @override
  String send_klingt(String was) {
    return 'sounds like: $was';
  }

  @override
  String get send_gehoert => 'What there was to hear';

  @override
  String get send_gehoert_text => 'Tap a line to hear it again.';

  @override
  String send_mal(int n) {
    return '$n times';
  }

  @override
  String get send_nichts => 'nothing';

  @override
  String send_statt(String was) {
    return 'Something else could be heard first: $was.';
  }

  @override
  String get send_mitschnitt => 'Listen to the recording';

  @override
  String get send_mitschnitt_text =>
      'Ferdl secretly recorded it. All of it, even that.';

  @override
  String get send_mitschnitt_halt => 'Stop';

  @override
  String get send_naechste => 'Next episode';

  @override
  String get send_nochmal => 'Broadcast it again';

  @override
  String get send_alle => 'All episodes';

  @override
  String get send_post => 'Letters from listeners';

  @override
  String send_quote(int p) {
    return '$p% of your cues were right';
  }

  @override
  String send_lacher(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Leni laughed out of turn $n times',
      one: 'Leni laughed out of turn once',
      zero: 'Nobody laughed out of turn',
    );
    return '$_temp0';
  }

  @override
  String get send_pause => 'Pause';

  @override
  String get send_pause_text => 'The actors are holding their breath.';

  @override
  String get send_fortsetzen => 'Back on the air';

  @override
  String get send_gold => 'Every cue right on time: a golden microphone.';

  @override
  String get send_richtig => 'You knew it.';

  @override
  String get send_falsch =>
      'It was somebody else. Next time, listen more closely.';

  @override
  String get send_kein_ton =>
      'The sound is off. You can still broadcast: everything that is said appears here.';

  @override
  String get alibi_karte_frage =>
      'One of them had no idea what it would be. Who?';

  @override
  String get alibi_karte_teilen => 'Send the sketch';

  @override
  String get alibi_jeder => 'Everyone on their own phone';

  @override
  String get alibi_jeder_text =>
      'Up to eight people. Everyone gets their secret card on their own device, and you all draw on one shared sheet. If you are not in the same room, call each other as well.';

  @override
  String alibi_noch(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n more people and you can start.',
      one: 'One more person and you can start.',
    );
    return '$_temp0';
  }

  @override
  String alibi_stellt_auf(String name) {
    return '$name is choosing the rounds.';
  }

  @override
  String get alibi_du_dran => 'It is your turn';

  @override
  String get alibi_du_mach => 'Act it out';

  @override
  String get alibi_du_antworte => 'Answer out loud, but do not be too precise.';

  @override
  String get alibi_du_vormachen => 'Everyone is watching. Not a word.';

  @override
  String get alibi_hoer_zu => 'Listen closely. Does it fit your card?';

  @override
  String get alibi_schau_zu =>
      'Watch closely. Does this person know what it will be?';

  @override
  String get alibi_geantwortet => 'Answered';

  @override
  String get alibi_vorgemacht => 'Done';

  @override
  String get alibi_meine_karte => 'My card';

  @override
  String get alibi_karte_weg => 'Put the card away';

  @override
  String get alibi_deine_karte => 'Your card';

  @override
  String get alibi_deine_karte_text =>
      'Hold the device so that nobody can read along.';

  @override
  String get alibi_du_gemerkt => 'Got it';

  @override
  String get alibi_du_zeichnest => 'You are drawing';

  @override
  String get alibi_strich_ab => 'Hand in the line';

  @override
  String get alibi_gleich_du => 'You are next.';

  @override
  String get alibi_urne => 'Your slip is in the box';

  @override
  String get alibi_ruht => 'Too few at the table';

  @override
  String get alibi_ruht_text =>
      'With three people or more it goes on, exactly where you were.';

  @override
  String alibi_neu_gemischt(String name) {
    return '$name has left and taken the false alibi along. There are new cards.';
  }

  @override
  String get alibi_zuschauen =>
      'You are in from the next round. Until then you may listen.';

  @override
  String get alibi_du_raetst => 'You may still guess';

  @override
  String alibi_raet_noch(String name) {
    return '$name is still thinking.';
  }

  @override
  String get alibi_fassung =>
      'Your device has a different version of the game. Update all devices, then the cards will match.';

  @override
  String get alibi_andere_runden => 'Different rounds';

  @override
  String get alibi_ruf_aha => 'Aha!';

  @override
  String get alibi_ruf_nie => 'I do not believe you.';

  @override
  String get alibi_ruf_gut => 'Good answer.';

  @override
  String get alibi_ruf_ich => 'It was not me!';

  @override
  String get alibi_ruf_was => 'Wait, what?';

  @override
  String get alibi_ruf_verdacht => 'Very suspicious.';

  @override
  String get alibi_ruf_genau => 'That is how it was.';

  @override
  String get alibi_ruf_schnell => 'Hurry up!';

  @override
  String alibi_ruft(String name, String text) {
    return '$name: $text';
  }

  @override
  String get gemeinsam_zu_viele =>
      'A chapter has room for four people at most. With more of you, “The False Alibi” is the game to play.';

  @override
  String get alibi_unter_jeder =>
      'Three to eight people, everyone on their own phone.';

  @override
  String spurenweg_titel(String solo) {
    String _temp0 = intl.Intl.selectLogic(solo, {
      'ja': 'Your leads',
      'other': 'Your leads',
    });
    return '$_temp0';
  }

  @override
  String spurenweg_zahl(String heiss, String alle) {
    return '$heiss of $alle were hot.';
  }

  @override
  String spurenweg_meister(String solo, String n) {
    String _temp0 = intl.Intl.selectLogic(solo, {
      'ja': 'With $n hot leads you can prove it all.',
      'other': 'With $n hot leads you can prove it all.',
    });
    return '$_temp0';
  }

  @override
  String spurenweg_heiss(String option) {
    return 'Hot lead: $option';
  }

  @override
  String spurenweg_besser(String option) {
    return 'The hotter lead: $option.';
  }

  @override
  String aufloesung_punkte_hinweis(String solo) {
    String _temp0 = intl.Intl.selectLogic(solo, {
      'ja': 'That is how often you followed the hot lead.',
      'other': 'That is how often you followed the hot lead.',
    });
    return '$_temp0';
  }

  @override
  String get zeuge_titel => 'The Eyewitness';

  @override
  String get zeuge_echt => 'The real face';

  @override
  String get zeuge_deins => 'Your picture';

  @override
  String get zeuge_gesucht => 'Wanted';

  @override
  String get zeuge_stimmt => 'correct';

  @override
  String get zeuge_falsch => 'wrong';

  @override
  String get zeuge_unter =>
      'A train goes past. There is someone behind the lit windows, and you will be asked about them straight afterwards.';

  @override
  String get zeuge_allein => 'Alone at the crossing';

  @override
  String get zeuge_zusammen => 'Together';

  @override
  String get zeuge_tag => 'Train of the day';

  @override
  String get zeuge_tag_text =>
      'The same for everyone. Your first result counts.';

  @override
  String zeuge_tag_punkte(int n, int m) {
    return '$n of $m points today';
  }

  @override
  String get zeuge_bummel => 'The slow train';

  @override
  String get zeuge_bummel_text => 'Stops briefly at every window.';

  @override
  String get zeuge_eil => 'The fast train';

  @override
  String get zeuge_eil_text =>
      'Only slows down at the windows. Up to three are lit.';

  @override
  String get zeuge_nacht => 'The night express';

  @override
  String get zeuge_nacht_text =>
      'Does not slow down at all. Up to four windows are lit.';

  @override
  String zeuge_beste(int n, int m) {
    return 'Best result: $n of $m';
  }

  @override
  String get zeuge_tisch => 'Everyone on one device';

  @override
  String get zeuge_tisch_text =>
      'One person sees the train and describes, the others build. With a new rule every time.';

  @override
  String get zeuge_jeder_text =>
      'Two to eight people. Everyone builds at once, then the pictures hang side by side.';

  @override
  String zeuge_fahrt_nr(int n, int m) {
    return 'Train $n of $m';
  }

  @override
  String get zeuge_warte => 'The barrier is down';

  @override
  String zeuge_warte_text(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'The train is coming. Remember the people in all $n lit windows.',
      one: 'The train is coming. One window is lit. Remember the face.',
    );
    return '$_temp0';
  }

  @override
  String get zeuge_los => 'Send the train';

  @override
  String get zeuge_schau => 'Look closely';

  @override
  String get zeuge_kommt => 'The train is passing';

  @override
  String get zeuge_bau => 'Whom did you see?';

  @override
  String get zeuge_bau_text => 'Rebuild the face from the window.';

  @override
  String zeuge_bau_fenster(String i) {
    String _temp0 = intl.Intl.selectLogic(i, {
      '0': 'Rebuild the person from the first window.',
      '1': 'Rebuild the person from the second window.',
      '2': 'Rebuild the person from the third window.',
      'other': 'Rebuild the person from the fourth window.',
    });
    return '$_temp0';
  }

  @override
  String get zeuge_so => 'That is what they looked like';

  @override
  String get zeuge_erkennen => 'Who was on the train?';

  @override
  String get zeuge_erkennen_text =>
      'Tap the right person. The others only look like them.';

  @override
  String get zeuge_fremd => 'Who was not on the train?';

  @override
  String get zeuge_fremd_text => 'All but one of them have just gone past.';

  @override
  String get zeuge_noch_einer => 'No. You have one more try.';

  @override
  String zeuge_treffer(int n, int m) {
    return '$n of $m parts are right';
  }

  @override
  String get zeuge_erkannt => 'Well spotted';

  @override
  String get zeuge_verwechselt => 'Mixed up';

  @override
  String zeuge_unterschied(String was) {
    return 'The difference: $was.';
  }

  @override
  String get zeuge_ende => 'The barrier goes up';

  @override
  String zeuge_punkte(int n, int m) {
    return '$n of $m points';
  }

  @override
  String get zeuge_ende_0 => 'The guard believes you that a train went past.';

  @override
  String get zeuge_ende_1 => 'That helps. A little, anyway.';

  @override
  String get zeuge_ende_2 =>
      'Good eyes. The police would like to have you at the crossing more often.';

  @override
  String get zeuge_ende_3 =>
      'Nothing escapes you. Everyone on the train is a little nervous now.';

  @override
  String get zeuge_nochmal => 'Another train';

  @override
  String get zeuge_fahrplan => 'Back to the timetable';

  @override
  String get zeuge_teilen => 'Share the result';

  @override
  String zeuge_teilen_text(int n, int m, String reihe) {
    return 'The Eyewitness, train of the day: $n of $m points $reihe';
  }

  @override
  String get zeuge_weg => 'Leave the crossing?';

  @override
  String get zeuge_weg_text => 'This journey will not count then.';

  @override
  String get zeuge_weg_ja => 'Leave';

  @override
  String get zeuge_weg_nein => 'Stay';

  @override
  String get zeuge_wie_1 =>
      'One person takes the device and watches the train alone.';

  @override
  String get zeuge_wie_2 =>
      'They pass the device on and describe the face, following a rule that everyone knows.';

  @override
  String get zeuge_wie_3 =>
      'The others build until time is up. Then both pictures hang side by side.';

  @override
  String get zeuge_reihum =>
      'Take turns, so that it is someone else each time.';

  @override
  String get zeuge_zeit => 'Time to build';

  @override
  String zeuge_sekunden(int n) {
    return '$n seconds';
  }

  @override
  String get zeuge_t_los => 'Let us begin';

  @override
  String get zeuge_t_fenster => 'Who takes the window seat?';

  @override
  String get zeuge_t_fenster_text =>
      'That person takes the device. Everyone else looks away.';

  @override
  String get zeuge_t_allein => 'Nobody is peeking';

  @override
  String get zeuge_t_regel => 'Pass the device on';

  @override
  String get zeuge_t_regel_text =>
      'Read your rule aloud first. You may not look at the device again until time is up.';

  @override
  String get zeuge_t_andere => 'Another rule';

  @override
  String get zeuge_t_weiter => 'Passed on, start the clock';

  @override
  String get zeuge_t_bau => 'Build what you hear';

  @override
  String get zeuge_t_fertig => 'Done';

  @override
  String get zeuge_t_euer => 'Your picture';

  @override
  String get zeuge_t_naechste => 'Next train';

  @override
  String get zeuge_t_ende => 'The album is full';

  @override
  String get zeuge_t_ende_0 =>
      'A lot was described. Nobody would have recognised anybody.';

  @override
  String get zeuge_t_ende_1 => 'Some of the hats are right. That is a start.';

  @override
  String get zeuge_t_ende_2 =>
      'With your pictures the police will find most of them. The others will turn up offended of their own accord.';

  @override
  String get zeuge_t_ende_3 => 'Nobody has ever listened this closely.';

  @override
  String get zeuge_zeile =>
      'A train goes past, and you are the only one who looked. Who was at the window?';

  @override
  String get zeuge_marke => 'Remember faces and rebuild them';

  @override
  String get zeuge_alle => 'See the timetable';

  @override
  String zeuge_plakat_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n trains of the day seen',
      one: '1 train of the day seen',
    );
    return '$_temp0';
  }

  @override
  String get zeuge_unter_jeder =>
      'Two to eight people, everyone on their own phone.';

  @override
  String get zeuge_hin => 'To the crossing';

  @override
  String get zeuge_entwickelt => 'Here comes the real photo';

  @override
  String get zeuge_ruht_text =>
      'Describing needs someone who builds. As soon as there are two of you again, it goes on.';

  @override
  String get zeuge_j_1 =>
      'Taking turns, one person sees the train, only on their own phone.';

  @override
  String get zeuge_j_2 =>
      'They describe the face following an absurd rule. Everyone else builds at the same time, each on their own.';

  @override
  String get zeuge_j_3 =>
      'Then all the pictures hang side by side. Every correct part scores, and so does the description.';

  @override
  String get zeuge_j_male => 'How often everyone sees the train';

  @override
  String zeuge_j_mal(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n times',
      two: 'Twice',
      one: 'Once',
    );
    return '$_temp0';
  }

  @override
  String zeuge_j_gegangen(String name) {
    return '$name left and took the face along. Here comes a new one.';
  }

  @override
  String zeuge_j_sieht(String name) {
    return '$name is watching the train';
  }

  @override
  String get zeuge_j_sieht_text =>
      'In a moment you will hear who was at the window. Then you build.';

  @override
  String get zeuge_j_du => 'You are at the crossing';

  @override
  String get zeuge_j_du_text =>
      'Only you can see the train. Then you describe to the others who was at the window.';

  @override
  String get zeuge_j_regel => 'Your rule';

  @override
  String get zeuge_j_regel_text =>
      'This is how you have to describe the person. Only you keep the photo.';

  @override
  String get zeuge_j_anfangen => 'I am starting';

  @override
  String get zeuge_j_beschreib => 'Describe the face';

  @override
  String get zeuge_j_beschreib_text =>
      'Everyone is building. Whoever is done has a tick at the top.';

  @override
  String zeuge_j_beschreibt(String name) {
    return '$name is describing';
  }

  @override
  String get zeuge_j_abgegeben => 'Your picture is in';

  @override
  String get zeuge_j_galerie => 'Who listened well?';

  @override
  String zeuge_j_beschrieb(String name, String regel) {
    return '$name had the rule: $regel';
  }

  @override
  String get zeuge_j_wertung =>
      'One point for every correct part. Whoever describes gets the average of the others.';

  @override
  String get zeuge_ende_j =>
      'All the trains have gone through. You may keep the pictures, but not the faces.';

  @override
  String get zeuge_ehre_auge => 'Listens most closely';

  @override
  String get zeuge_ehre_zunge => 'Describes best';

  @override
  String get zeuge_ruf_langsam => 'Slower, please!';

  @override
  String get zeuge_ruf_farbe => 'What colour?';

  @override
  String get zeuge_ruf_hut => 'Hat or no hat?';

  @override
  String get zeuge_ruf_haare => 'And the hair?';

  @override
  String get zeuge_ruf_nochmal => 'From the top again.';

  @override
  String get zeuge_ruf_klar => 'I can see it before me.';

  @override
  String get zeitung_schein_sender => 'Someone is on the air tonight. Where?';

  @override
  String get zeitung_schein_tisch =>
      'Someone at dinner is lying about a ticket';

  @override
  String get zeitung_schein_kurz => 'A thriller, and you make the sounds';

  @override
  String get zeitung_schein_zug => 'Eyes open: who was at the window?';

  @override
  String ohr_fund_von(Object name) {
    return 'Find from $name';
  }

  @override
  String get ohr_schicken => 'Send this tape';

  @override
  String ohr_schicken_text(Object kiste, Object sterne) {
    return 'A tape from the box, “$kiste”: who is walking there in the dark? I got $sterne. Put your headphones on and listen for yourself.';
  }

  @override
  String ohr_schicken_tag(Object sterne) {
    return 'The tape of the day: who is walking there in the dark? I got $sterne. Put your headphones on and listen for yourself.';
  }

  @override
  String get abzeichen_weltreise => 'Round the World';

  @override
  String get abzeichen_weltreise_text => 'Bring Miss Fips safely home.';

  @override
  String get send_takt_hoer => 'Listen …';

  @override
  String get send_takt_du => 'Your turn, to the same beat';

  @override
  String get send_staffel1 => 'Inspector Nebel';

  @override
  String get send_staffel2 => 'Miss Fips Goes Away';

  @override
  String get send_staffel2_unter => 'Second season, autumn 1959 to spring 1960';

  @override
  String get send_staffel2_text =>
      'The same table, but nothing sounds the way you learned it: the coconut is a heart, the thunder sheet a glacier, and the horse goes to sea. Ten new cases on the road.';

  @override
  String get send_staffel2_zu => 'Starts once episode 10 has gone out.';

  @override
  String get send_band_schicken => 'Send the recording';

  @override
  String send_band_gruss(String titel) {
    return 'I was on the air! Listen to “$titel”, every sound in it is mine. Even the wrong ones.';
  }

  @override
  String get send_band => 'Recording';

  @override
  String send_band_von(String name) {
    return 'Recorded by $name';
  }

  @override
  String get send_band_ende => 'That was the show';

  @override
  String get send_band_ende_text =>
      'Every sound was made by hand, live, with no second try. Can you do that too?';

  @override
  String get send_band_selbst => 'Into the studio';

  @override
  String get send_band_nochmal => 'Listen again';

  @override
  String get send_band_fremd => 'This tape won\'t play here';

  @override
  String get send_band_fremd_text =>
      'It comes from a different version of the game, or something got lost in copying. Ask for the link once more.';

  @override
  String get peil_titel => 'The Detector Van';

  @override
  String get peil_unter => 'Where it goes quiet, that is where he lives';

  @override
  String get peil_vorwort =>
      'Vienna, autumn 1959. In the Landstrasse district people are broadcasting who are not supposed to: a boy in an attic, a baker at four in the morning, somebody in a cabin of the Giant Wheel. You are the new pair of ears in the Post Office\'s grey van. Turn the aerial until there is nothing left to hear, draw your lines on the city map and ring the right doorbell.';

  @override
  String get peil_kopfhoerer =>
      'Best with sound. The needle and the transcript show everything without it, too.';

  @override
  String get peil_beginnen => 'Get in';

  @override
  String get peil_weiter => 'Next';

  @override
  String get peil_ueberspringen => 'Skip';

  @override
  String get peil_losfahren => 'Drive off';

  @override
  String get peil_karte => 'City map. Arrow keys choose a destination.';

  @override
  String get peil_rad => 'Loop aerial';

  @override
  String get peil_himmel => 'NESW';

  @override
  String get peil_zeiger => 'Signal';

  @override
  String get peil_still => 'quiet';

  @override
  String get peil_laut => 'loud';

  @override
  String get peil_welle => 'Wave';

  @override
  String get peil_nichts => '… static …';

  @override
  String get peil_vorher => 'Nothing to hear yet.';

  @override
  String get peil_ziel => 'Tap a house or corner';

  @override
  String get peil_ziel_ecke => 'Tap a corner';

  @override
  String get peil_hin_frei => 'Drive there';

  @override
  String get peil_laeuten_frei => 'Ring the bell';

  @override
  String get peil_strich_frei => 'Draw a line';

  @override
  String get peil_warten => 'Wait until three';

  @override
  String get peil_morgen => 'Same time tomorrow';

  @override
  String get peil_tipp => 'Ask Mrs Vrba';

  @override
  String get peil_wischen => 'Erase line';

  @override
  String get peil_t_links => 'Turn left';

  @override
  String get peil_t_rechts => 'Turn right';

  @override
  String get peil_t_wechsel => 'Map or aerial';

  @override
  String get peil_lern_drehen =>
      'Turn the wheel until the needle lies right over on “quiet”.';

  @override
  String get peil_lern_strich =>
      'It is quiet here: he lives in this direction. Draw the line.';

  @override
  String get peil_lern_fahren =>
      'Tap a corner well away from the line and drive there.';

  @override
  String get peil_lern_haus =>
      'Two lines cross. Tap the house there and ring the bell.';

  @override
  String get peil_platz =>
      'Choose the corner where you want to be standing at three.';

  @override
  String get peil_formular =>
      'Post and Telegraph Administration, Radio Surveillance';

  @override
  String get peil_genehmigt => 'Licence';

  @override
  String get peil_genehmigt_text =>
      'Mrs Vrba still has some old forms. The station may go on broadcasting.';

  @override
  String get peil_warnung => 'Warning';

  @override
  String get peil_warnung_text => 'No file, but one condition.';

  @override
  String get peil_anzeige => 'Report';

  @override
  String get peil_anzeige_text =>
      'That is what the rules say. Mr Sperl takes it down.';

  @override
  String get peil_gold =>
      'Golden headphones: quick, no wrong door and no questions asked.';

  @override
  String get peil_e_zeit => 'Found after';

  @override
  String get peil_e_striche => 'Lines';

  @override
  String get peil_e_falsch => 'Wrong doors';

  @override
  String get peil_e_tipps => 'Asked Mrs Vrba';

  @override
  String get peil_naechste => 'Next night';

  @override
  String get peil_nochmal => 'Once more';

  @override
  String get peil_heim => 'To the garage';

  @override
  String peil_grad(int grad) {
    return '$grad degrees';
  }

  @override
  String peil_hin(int min) {
    return 'Drive there, $min min';
  }

  @override
  String peil_laeuten(int min) {
    return 'Ring the bell, $min min';
  }

  @override
  String peil_strich(int min) {
    return 'Draw a line, $min min';
  }

  @override
  String peil_rest(int min) {
    return 'on the air for $min more min';
  }

  @override
  String peil_abend(int nr, int min) {
    return 'Evening $nr, $min min left';
  }

  @override
  String peil_freund(String ort) {
    return 'Turn the loop until the line goes right through “$ort”.';
  }

  @override
  String peil_akt(int nr) {
    return 'File $nr';
  }

  @override
  String peil_minuten(int min) {
    return '$min minutes';
  }

  @override
  String peil_e_abende(int n) {
    return '$n evenings';
  }

  @override
  String peil_sterne(int n) {
    return '$n of 3 stars';
  }

  @override
  String get peil_marke => 'Vienna by Night';

  @override
  String get peil_alle => 'All nights';

  @override
  String get peil_tag => 'Station of the Day';

  @override
  String get peil_tag_text =>
      'Somebody is on the air tonight. The same station at the same door for everybody.';

  @override
  String get peil_tag_fertig =>
      'Found. Somebody else will be on the air tomorrow.';

  @override
  String get peil_lose => 'Loose Nights';

  @override
  String get peil_lose_text =>
      'Little stations behind random doors, as many as you like.';

  @override
  String get peil_noch_eine => 'One more night';

  @override
  String get peil_wohnen => 'Who is on the air';

  @override
  String get peil_wohnen_text =>
      'Tap a face to listen to that station again in peace.';

  @override
  String get peil_wohnen_leer =>
      'Nobody up here yet. Everybody you find gets a picture on the map.';

  @override
  String peil_stand(int n) {
    return '$n of 16 nights';
  }

  @override
  String peil_weiterfahren(int nr) {
    return 'Continue with night $nr';
  }

  @override
  String peil_lose_nr(int nr) {
    return 'Loose night $nr';
  }

  @override
  String peil_lose_von(String name) {
    return 'Loose night from $name';
  }

  @override
  String peil_lose_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n found',
      one: '1 found',
    );
    return '$_temp0';
  }

  @override
  String peil_nachhoeren(String name) {
    return 'Listen again: $name';
  }

  @override
  String peil_zu(int nr) {
    return 'Night $nr first';
  }

  @override
  String peil_schicken_text(int min, String sterne) {
    return 'The Detector Van: I found the station after $min minutes. $sterne Can you find it faster?';
  }

  @override
  String peil_schicken_tag(int min, String sterne) {
    return 'The Detector Van, station of the day: found after $min minutes. $sterne';
  }

  @override
  String peil_hin_kurz(int min) {
    return 'Go, $min min';
  }

  @override
  String get peil_ziel_kurz => 'Tap a target';

  @override
  String get abzeichen_antenne => 'A Draught';

  @override
  String get abzeichen_antenne_text => 'Find your first secret transmitter.';

  @override
  String get abzeichen_genehmigung => 'Number Seven';

  @override
  String get abzeichen_genehmigung_text =>
      'Grant seven licences from nineteen thirty-one.';

  @override
  String get abzeichen_haeferl => 'Three in the Morning';

  @override
  String get abzeichen_haeferl_text =>
      'Find out who sets out two cups every night.';

  @override
  String get abzeichen_nachtzulage => 'Night Bonus';

  @override
  String get abzeichen_nachtzulage_text =>
      'Find twenty-five transmitters on loose nights.';

  @override
  String get jagd_titel => 'The Fox Hunt';

  @override
  String get jagd_unter =>
      'One flees with the transmitter, the others take bearings';

  @override
  String get jagd_vorwort =>
      'The fox sends his message piece by piece, from corner to corner. After every piece everyone moves at once: he goes two corners at most, and so does every van. Get in his way and you have him. Once he has said it all, he has escaped.';

  @override
  String get jagd_jagen => 'Hunt the fox';

  @override
  String get jagd_jagen_text =>
      'Ten foxes, each more cunning than the last. Alone or together in front of one device.';

  @override
  String get jagd_fliehen => 'Be the fox yourself';

  @override
  String get jagd_fliehen_text =>
      'Two or three vans driven by the computer are at your heels.';

  @override
  String get jagd_runde => 'Everyone on their own device';

  @override
  String get jagd_runde_text =>
      'Two to five people: one is the fox, the others sit in the vans and plan out loud. The fox is listening.';

  @override
  String get jagd_leicht => 'Two sleepy vans';

  @override
  String get jagd_mittel => 'Two wide-awake vans';

  @override
  String get jagd_schwer => 'Three wide-awake vans';

  @override
  String get jagd_los => 'Start the hunt';

  @override
  String jagd_zu(int nr) {
    return 'Hunt $nr first';
  }

  @override
  String jagd_nr(int nr) {
    return 'Hunt $nr';
  }

  @override
  String jagd_von_nr(int nr) {
    return 'Round $nr';
  }

  @override
  String jagd_wagen(int nr) {
    return 'Van $nr';
  }

  @override
  String get jagd_nachricht => 'His message';

  @override
  String get jagd_nachricht_du => 'Your message';

  @override
  String jagd_noch(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pieces to go',
      one: 'One piece to go',
      zero: 'All said',
    );
    return '$_temp0';
  }

  @override
  String get jagd_strich => 'Draw the line';

  @override
  String get jagd_strich_neu => 'Redraw the line';

  @override
  String jagd_hin(String ort) {
    return 'To: $ort';
  }

  @override
  String get jagd_bleiben => 'Stay right here';

  @override
  String get jagd_waehle => 'Tap a corner';

  @override
  String jagd_wartet(String wer) {
    return 'Still waiting for: $wer';
  }

  @override
  String get jagd_ohne => 'Wait no longer';

  @override
  String get jagd_unterwegs => 'Everyone is moving …';

  @override
  String get jagd_lern_drehen =>
      'Turn the wheel until the needle rests on “quiet” at the far left. Then draw the line.';

  @override
  String get jagd_lern_fahren =>
      'Tap a bright corner. This van will drive there, two corners at most.';

  @override
  String get jagd_lern_kreuz =>
      'Where the lines cross is where he was a moment ago. Put this van where he wants to go next.';

  @override
  String get jagd_lern_fuchs =>
      'You have just transmitted, so now they know roughly where you are. Tap a bright corner and vanish.';

  @override
  String get jagd_dach => 'From a golden roof two pieces go out at once.';

  @override
  String get jagd_senden => 'Go there and transmit';

  @override
  String get jagd_senden_hier => 'Stay here and transmit';

  @override
  String get jagd_fluestern => 'Whisper';

  @override
  String get jagd_fluestern_text => 'Only those close by can hear you.';

  @override
  String get jagd_vollgas => 'Full throttle';

  @override
  String get jagd_vollgas_text => 'Three corners this time instead of two.';

  @override
  String get jagd_doppel => 'Tape recorder';

  @override
  String get jagd_doppel_text =>
      'Plays where you just were. Their line points exactly between the two.';

  @override
  String jagd_mal(int n) {
    return '$n× left';
  }

  @override
  String jagd_naechster(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'The nearest van is $n corners away.',
      one: 'The nearest van is one corner away.',
    );
    return '$_temp0';
  }

  @override
  String get jagd_erwischt => 'Caught!';

  @override
  String get jagd_entwischt => 'Got away!';

  @override
  String jagd_erwischt_von(int nr, String wer) {
    return '$wer caught the fox in round $nr.';
  }

  @override
  String jagd_entwischt_text(int nr) {
    return 'The fox said everything in $nr rounds.';
  }

  @override
  String get jagd_film => 'How it really went';

  @override
  String get jagd_film_weiter => 'To the result';

  @override
  String get jagd_e_runden => 'Rounds';

  @override
  String get jagd_e_gesagt => 'Said';

  @override
  String jagd_e_von(int alle, int n) {
    return '$n of $alle';
  }

  @override
  String get jagd_e_daecher => 'High roofs';

  @override
  String get jagd_e_knapp => 'Near misses';

  @override
  String get jagd_nochmal => 'Hunt again';

  @override
  String get jagd_naechste => 'Next fox';

  @override
  String get jagd_wieder => 'Flee again';

  @override
  String get jagd_zurueck => 'Back';

  @override
  String get jagd_vrba => 'Ask Mrs Vrba';

  @override
  String jagd_stand(int n) {
    return '$n of 10 foxes';
  }

  @override
  String jagd_flucht_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Got away $n times',
      one: 'Got away once',
    );
    return '$_temp0';
  }

  @override
  String get jagd_fuchs => 'Fox';

  @override
  String get jagd_computer => 'Computer';

  @override
  String get jagd_du_bist => 'You are the fox';

  @override
  String jagd_dein_wagen(int nr) {
    return 'You are in van $nr';
  }

  @override
  String get jagd_wer_fuchs => 'Who is the fox?';

  @override
  String get jagd_wer_fuchs_text =>
      'Tap a name. The computer drives the empty vans, so that at least two are always hunting.';

  @override
  String get jagd_beginnen => 'Count to a hundred';

  @override
  String jagd_warte(String name) {
    return '$name is handing out the vans.';
  }

  @override
  String get jagd_reihum => 'Next one is the fox';

  @override
  String get jagd_punkte => 'Points';

  @override
  String get jagd_punkte_text =>
      'The fox scores a point for every piece sent. Whoever catches him scores five.';

  @override
  String get jagd_karte => 'Map';

  @override
  String get jagd_wechsel => 'Map or frame';

  @override
  String get jagd_frei => 'Fox hunt';

  @override
  String get peil_plan_ganz => 'Show the whole map';

  @override
  String get peil_plan_nah => 'Closer';

  @override
  String get abzeichen_fuchsbau => 'Fox den';

  @override
  String get abzeichen_fuchsbau_text =>
      'Look for all ten foxes of the fox hunt.';

  @override
  String get abzeichen_reineke => 'Reynard';

  @override
  String get abzeichen_reineke_text =>
      'Get away five times as the fox in the fox hunt.';

  @override
  String get wette_titel => 'Puzzle Race';

  @override
  String get wette_text =>
      'Two to eight people, everyone on their own phone. You all get the same task from the Puzzle Cabinet, and the clock is running.';

  @override
  String get wette_unter =>
      'Two to eight people, the same task, who is faster?';

  @override
  String get wette_hin => 'To the cabinet';

  @override
  String get wette_1 =>
      'Whoever is behind opens one of three drawers. The others may make a wish.';

  @override
  String get wette_2 =>
      'Then everyone solves the same task. Once somebody has it, time starts running out for the rest.';

  @override
  String get wette_3 =>
      'If you are done, you play a prank on the others. Or two.';

  @override
  String get wette_streiche => 'Pranks';

  @override
  String get wette_mit => 'Allowed';

  @override
  String get wette_ohne => 'Not today';

  @override
  String get wette_los => 'Unlock the cabinet';

  @override
  String get wette_du => 'You choose';

  @override
  String get wette_du_text =>
      'Which drawer will it be? The faces show what the others are hoping for.';

  @override
  String wette_wunsch(String name) {
    return 'Tap the drawer you are hoping for. $name decides.';
  }

  @override
  String get wette_gleich => 'About to start. Everyone gets the same task.';

  @override
  String wette_hat(String name) {
    return '$name has it!';
  }

  @override
  String wette_passt(String name) {
    return '$name gives up.';
  }

  @override
  String wette_noch(String zeit) {
    return '$zeit left';
  }

  @override
  String wette_geschafft(String zeit) {
    return 'Solved in $zeit';
  }

  @override
  String get wette_vorbei => 'Not this time';

  @override
  String get wette_vorbei_text =>
      'The task goes back into its drawer, feeling a little guilty.';

  @override
  String get wette_knobelt => 'still at it';

  @override
  String get wette_schick => 'Play a prank on them';

  @override
  String wette_uebrig(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'You have $n.',
      one: 'One left.',
      zero: 'That was it for pranks.',
    );
    return '$_temp0';
  }

  @override
  String get wette_streich_tier => 'Animal';

  @override
  String get wette_streich_licht => 'Lights out';

  @override
  String get wette_streich_fleck => 'Coffee';

  @override
  String get wette_streich_flieger => 'Planes';

  @override
  String wette_streich_tier_satz(String name) {
    return '$name left the door open.';
  }

  @override
  String wette_streich_licht_satz(String name) {
    return '$name switches off the light.';
  }

  @override
  String wette_streich_fleck_satz(String name) {
    return '$name brought coffee. Oops.';
  }

  @override
  String wette_streich_flieger_satz(String name) {
    return '$name is folding paper planes.';
  }

  @override
  String get wette_regel =>
      'Three points without help, two if solved, one with help. The fastest get two extra, second place gets one.';

  @override
  String get wette_ehre_hand => 'The fastest hands';

  @override
  String get wette_ehre_sauber => 'The cleanest work';

  @override
  String get wette_ruht_text =>
      'Alone you always win. As soon as two of you are back, you carry on.';

  @override
  String get wette_ruf_gleich => 'Almost got it!';

  @override
  String get wette_ruf_hae => 'What is this supposed to be?';

  @override
  String get wette_ruf_gemein => 'That was mean!';

  @override
  String get wette_ruf_stark => 'Well done!';

  @override
  String get wette_ruf_leicht => 'Far too easy!';

  @override
  String get wette_ruf_nochmal => 'I will get you back for that!';

  @override
  String get wette_kurz =>
      'Everyone on their own phone. You all get the same task, and the clock is running.';

  @override
  String get bunt_titel => 'Variety Night';

  @override
  String get bunt_marke => 'A whole evening for your group';

  @override
  String get bunt_text =>
      'Two to eight people, on their own phones or all on one. Philomena Samt hosts a programme made of all the party games. Plus twelve nights on which something goes missing behind the curtain.';

  @override
  String get bunt_unter =>
      'All the party games in one programme, with one score for everything';

  @override
  String get bunt_hin => 'To the stage';

  @override
  String get bunt_1 =>
      'Big and small acts take turns. Guessing, drawing, bluffing, puzzling, it is all in there.';

  @override
  String get bunt_2 =>
      'Every big act is worth five, three or two points. Everyone who took part always gets one.';

  @override
  String get bunt_3 =>
      'The final act counts double. Nothing is decided until then.';

  @override
  String get bunt_laenge => 'How long?';

  @override
  String bunt_nummern(int n) {
    return '$n acts';
  }

  @override
  String get bunt_los => 'Raise the curtain';

  @override
  String bunt_nummer(int n, int von) {
    return 'Act $n of $von';
  }

  @override
  String get bunt_programm => 'The programme';

  @override
  String get bunt_doppelt => 'counts double';

  @override
  String get bunt_vonuns => 'Which of us?';

  @override
  String get bunt_vonuns_text =>
      'Tap a person. Two points if most of you agree.';

  @override
  String bunt_vonuns_einig(String wer) {
    return 'No doubt: $wer';
  }

  @override
  String get bunt_vonuns_uneinig => 'No two of you agree';

  @override
  String bunt_vonuns_urkunde(String wer) {
    return 'One point for $wer, two for everyone who thought so.';
  }

  @override
  String get bunt_vonuns_niemand =>
      'Everybody means somebody else. No points for that, but plenty to talk about.';

  @override
  String get bunt_glas => 'The full jar';

  @override
  String get bunt_glas_schau => 'Look closely';

  @override
  String get bunt_glas_schau_text =>
      'Philomena is about to carry the jar off again.';

  @override
  String bunt_glas_frage(String was) {
    return 'How many $was were in the jar?';
  }

  @override
  String get bunt_glas_gib => 'That many';

  @override
  String bunt_glas_loesung(int n, String was) {
    return 'There were $n $was';
  }

  @override
  String get bunt_glas_loesung_text =>
      'Three points for the best guess, two and one for the next. An exact hit earns one extra.';

  @override
  String get bunt_glas_knoepfe => 'buttons';

  @override
  String get bunt_glas_murmeln => 'marbles';

  @override
  String get bunt_glas_muttern => 'nuts';

  @override
  String get bunt_glas_bonbons => 'sweets';

  @override
  String get bunt_zwoelf => 'Twelve sharp';

  @override
  String get bunt_zwoelf_text =>
      'The hand goes round once. On the way the light goes out. Tap when it is back at the top.';

  @override
  String get bunt_zwoelf_los => 'Let it run';

  @override
  String get bunt_zwoelf_jetzt => 'Now!';

  @override
  String get bunt_zwoelf_loesung => 'This close to twelve';

  @override
  String bunt_zwoelf_frueh(String zeit) {
    return '$zeit s early';
  }

  @override
  String bunt_zwoelf_spaet(String zeit) {
    return '$zeit s late';
  }

  @override
  String get bunt_zwoelf_genau => 'Right on time';

  @override
  String get bunt_tat => 'Caught in the act';

  @override
  String get bunt_tat_text =>
      'Tap every window with the burglar in it. He looks out five times. Everyone else lives there.';

  @override
  String get bunt_tat_los => 'I am watching';

  @override
  String bunt_tat_noch(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n more times',
      one: 'Once more',
    );
    return '$_temp0';
  }

  @override
  String get bunt_tat_strafe => 'They live here! +1 s';

  @override
  String get bunt_tat_loesung => 'The fastest fingers';

  @override
  String bunt_sekunden(String zeit) {
    return '$zeit s';
  }

  @override
  String get bunt_naechste_text =>
      'Three points for the best, then two and one.';

  @override
  String get bunt_abgegeben => 'Handed in';

  @override
  String get bunt_ruht_text =>
      'On your own it is only a rehearsal. As soon as there are two of you again, the curtain goes up.';

  @override
  String get bunt_ehre_zugnummer => 'Star turn of the evening';

  @override
  String get bunt_ehre_klein => 'Great in the small acts';

  @override
  String get bunt_ehre_munde => 'The talk of the town';

  @override
  String get bunt_ehre_treu => 'The most loyal audience';

  @override
  String get bunt_zugabe => 'Encore';

  @override
  String get bunt_ruf_applaus => 'Applause!';

  @override
  String get bunt_ruf_bravo => 'Bravo!';

  @override
  String get bunt_ruf_buh => 'Boo!';

  @override
  String get bunt_ruf_glueck => 'Pure luck!';

  @override
  String get bunt_ruf_spannend => 'This is exciting!';

  @override
  String bunt_plakat_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n evenings played',
      one: 'One evening played',
    );
    return '$_temp0';
  }

  @override
  String get bunt_plakat_zeile =>
      'Round up your people. Everyone takes their own phone, Philomena Samt announces the rest.';

  @override
  String bunt_tat_fenster(int n) {
    return 'Window $n';
  }

  @override
  String get bunt_tat_dieb => 'the burglar';

  @override
  String get bunt_tat_katze => 'the cat';

  @override
  String get bunt_tat_oma => 'the grandmother';

  @override
  String get bunt_tat_geist => 'the ghost';

  @override
  String get warte_laedt => 'Just a moment …';

  @override
  String get warte_fehler =>
      'Something’s missing here. The connection may have dropped for a moment.';

  @override
  String get handgriff_protokoll_auftrag =>
      'Pick the next sentence and type it.';

  @override
  String get handgriff_protokoll_hilfe =>
      'Pick the next sentence. Then type left and right in turn.';

  @override
  String get handgriff_protokoll_tippe => 'Tap left and right in turn.';

  @override
  String get handgriff_protokoll_wagen => 'Push the carriage to the right.';

  @override
  String get handgriff_protokoll_klemmt => 'Stroke the type bars downwards.';

  @override
  String get handgriff_protokoll_band => 'Turn the spool.';

  @override
  String get handgriff_protokoll_punkt => 'Hold down, wind up and let go.';

  @override
  String get handgriff_protokoll_frueh => 'It is not that sentence’s turn yet.';

  @override
  String get handgriff_protokoll_zart =>
      'That was too gentle. Wind up further.';

  @override
  String get handgriff_protokoll_tipp_satz => 'This slip is next.';

  @override
  String get handgriff_protokoll_tipp_selbst =>
      'Watch, the sentence will finish itself.';

  @override
  String get handgriff_magnettafel_auftrag =>
      'Hang the notes where their traces are.';

  @override
  String get handgriff_magnettafel_hilfe =>
      'Drag a note from the floor to its place.';

  @override
  String get handgriff_magnettafel_tanz => 'Push up whatever slips!';

  @override
  String get handgriff_magnettafel_noch => 'A few are back on the floor.';

  @override
  String get handgriff_magnettafel_falsch => 'That one belongs somewhere else.';

  @override
  String get handgriff_magnettafel_tipp_paar =>
      'This note belongs in this place.';

  @override
  String get handgriff_magnettafel_tipp_halt => 'You hold everything at once.';

  @override
  String get handgriff_drahtschatten_auftrag =>
      'Turn the wire in the light until its shadow makes a picture.';

  @override
  String get handgriff_drahtschatten_hilfe =>
      'Take a tangle from the table, then turn it in the light.';

  @override
  String get handgriff_drahtschatten_ordnen =>
      'Drag the lines into the right order, then stamp the sheet.';

  @override
  String get handgriff_drahtschatten_frueh => 'This line is too far up.';

  @override
  String get handgriff_drahtschatten_tipp_dreh =>
      'The wire turns a little by itself.';

  @override
  String get handgriff_drahtschatten_tipp_zeile =>
      'One line moves to where it belongs.';

  @override
  String get handgriff_kuerzen_auftrag => 'Pick the next sentence.';

  @override
  String get handgriff_kuerzen_streich => 'Cross out everything nobody needs.';

  @override
  String get handgriff_kuerzen_klopf => 'The line is dead. Tap the cradle.';

  @override
  String get handgriff_kuerzen_hilfe => 'Which note comes first?';

  @override
  String get handgriff_kuerzen_zulang =>
      'That is too long. Cross out what nobody needs.';

  @override
  String get handgriff_kuerzen_frueh => 'It isn’t time for that one yet.';

  @override
  String get handgriff_kuerzen_fehlt =>
      'Nobody understands it without that word.';

  @override
  String get handgriff_kuerzen_tipp_zettel => 'This note comes next.';

  @override
  String get handgriff_kuerzen_tipp_streich => 'A few words are gone already.';

  @override
  String get handgriff_fragestreifen_auftrag =>
      'Pull the strips until the question is right.';

  @override
  String get handgriff_fragestreifen_hilfe =>
      'Pull the strips and press the question mark. You get an answer to exactly what it says.';

  @override
  String get handgriff_fragestreifen_tipp =>
      'This strip still shows the wrong piece.';

  @override
  String get handgriff_milchglas_auftrag =>
      'Imagine what it looks like from inside.';

  @override
  String get handgriff_milchglas_hilfe =>
      'Tap a shadow or push it aside. In the end only one of them should be standing there.';

  @override
  String get handgriff_milchglas_wischen => 'Wipe the pane clear.';

  @override
  String get handgriff_milchglas_fluestern =>
      'Drag the right note to the shadow.';

  @override
  String get handgriff_milchglas_tipp =>
      'Nobody can make out what this one is saying.';

  @override
  String get handgriff_steckdosen_auftrag => 'What was too much together?';

  @override
  String get handgriff_steckdosen_hilfe =>
      'Drag a plug to a free socket. Tap it and it comes out again.';

  @override
  String get handgriff_steckdosen_tipp_raus => 'This plug was not to blame.';

  @override
  String get handgriff_steckdosen_tipp_rein => 'This plug belongs in there.';

  @override
  String handgriff_steckdosen_schild(String watt) {
    return 'max. $watt W';
  }

  @override
  String get handgriff_zweimonde_auftrag => 'Put the figure where it was seen.';

  @override
  String get handgriff_zweimonde_hilfe =>
      'Drag the figure into a room. Tap it and it turns round.';

  @override
  String get handgriff_zweimonde_drehen =>
      'This is the right place, but the figure is facing the wrong way. Tap it.';

  @override
  String get handgriff_zweimonde_tipp => 'This is where the figure belongs.';

  @override
  String get handgriff_tischdecken_auftrag =>
      'Lay the table for everyone who is coming.';

  @override
  String get handgriff_tischdecken_hilfe =>
      'Look in the windows to see who lives there. Then put out plates and ring the bell.';

  @override
  String get handgriff_tischdecken_tipp_fenster =>
      'Have a look who lives here.';

  @override
  String get handgriff_tischdecken_tipp_hin =>
      'There is still a plate missing here.';

  @override
  String get handgriff_tischdecken_tipp_weg => 'This plate is one too many.';

  @override
  String get handgriff_tischdecken_tipp_glocke =>
      'Everything is in place. Ring the bell.';

  @override
  String get handgriff_faehrte_auftrag =>
      'Follow the trail and read what happened.';

  @override
  String get handgriff_faehrte_hilfe =>
      'Drag the lantern across the yard. You can only see the prints in its light.';

  @override
  String get handgriff_faehrte_lupe =>
      'Tap a print. You can see more from close up.';

  @override
  String handgriff_faehrte_schild(int nummer) {
    return 'Drag sign number $nummer to its trail. The oldest one gets number 1.';
  }

  @override
  String get handgriff_faehrte_oben =>
      'No. Look where the trails meet. The print on top is the later one.';

  @override
  String get handgriff_faehrte_spitzen =>
      'No. Notice which way the toes are pointing.';

  @override
  String get handgriff_faehrte_rechts =>
      'A right boot. All the studs are there.';

  @override
  String get handgriff_faehrte_links => 'A left boot. All the studs are there.';

  @override
  String get handgriff_faehrte_luecke =>
      'A left boot. One stud is missing at the back.';

  @override
  String get handgriff_faehrte_schuh => 'A smooth sole with a heel.';

  @override
  String get handgriff_faehrte_pfote => 'A paw with fine claws.';

  @override
  String get handgriff_faehrte_tipp => 'This is where the trail goes on.';

  @override
  String get handgriff_faehrte_tipp_tuer => 'This is where the trail ends.';

  @override
  String get handgriff_faehrte_tipp_schild =>
      'This is the trail the sign belongs to.';

  @override
  String get handgriff_faehrte_tipp_dunkel =>
      'You haven’t shone your light here yet.';

  @override
  String get handgriff_faehrte_torhaus => 'Gatehouse';

  @override
  String get handgriff_faehrte_tor => 'Castle gate';

  @override
  String get handgriff_faehrte_turm => 'Tower';

  @override
  String get handgriff_faehrte_keller => 'Cellar steps';

  @override
  String get handgriff_stoppuhr_auftrag =>
      'Measure who is running late behind whom.';

  @override
  String get handgriff_stoppuhr_hilfe =>
      'Tap something the moment it strikes. Then tap what strikes next.';

  @override
  String get handgriff_stoppuhr_start =>
      'Wait for something to strike and tap it at once.';

  @override
  String get handgriff_stoppuhr_laeuft =>
      'The stopwatch is running. Tap the next thing the moment it strikes.';

  @override
  String get handgriff_stoppuhr_daneben =>
      'That isn’t striking just now. Wait for it.';

  @override
  String get handgriff_stoppuhr_vergessen =>
      'Nobody stopped the watch. It will all strike again in a quarter of an hour.';

  @override
  String get handgriff_stoppuhr_nein => 'No. That strikes at a different time.';

  @override
  String get handgriff_stoppuhr_selbst =>
      'A clock isn’t set by itself. Keep looking.';

  @override
  String get handgriff_stoppuhr_tipp =>
      'Measure how late this one strikes. Start with something you already know.';

  @override
  String get handgriff_stoppuhr_tipp_wem =>
      'This is what all the others are set by.';

  @override
  String get handgriff_landkarte_auftrag =>
      'Put every symbol where it belongs.';

  @override
  String get handgriff_landkarte_hilfe =>
      'Drag a symbol onto the map, to the place where you can find it again.';

  @override
  String get handgriff_landkarte_nimm => 'Pick up the next symbol.';

  @override
  String get handgriff_landkarte_wohin => 'Where on the map can you find this?';

  @override
  String get handgriff_landkarte_fahr =>
      'Keep dragging, all the way along the line.';

  @override
  String get handgriff_landkarte_falsch => 'Something else is drawn here.';

  @override
  String get handgriff_landkarte_leer => 'Nothing is drawn here.';

  @override
  String get handgriff_landkarte_nirgends =>
      'This is nowhere to be found on this map.';

  @override
  String get handgriff_landkarte_nochmal => 'There is another one of these.';

  @override
  String get handgriff_landkarte_rest =>
      'One symbol is left over. Drag it to where the map has been cut off.';

  @override
  String get handgriff_landkarte_fetzen =>
      'Something is stuck under the frame. Pull it down.';

  @override
  String get handgriff_landkarte_tipp =>
      'This symbol belongs where it is glowing.';

  @override
  String get handgriff_scherenschnitt_auftrag =>
      'Cut out the outline, in one stroke if you can.';

  @override
  String get handgriff_scherenschnitt_los =>
      'Place the scissors where it glows and take them round once.';

  @override
  String get handgriff_scherenschnitt_links =>
      'Count from the left, one seat at a time.';

  @override
  String get handgriff_scherenschnitt_ansetzen =>
      'Take hold of the scissors and guide them along the line.';

  @override
  String get handgriff_scherenschnitt_weiter =>
      'Take hold of the scissors again and keep cutting.';

  @override
  String get handgriff_scherenschnitt_abgesetzt =>
      'You stopped here. The paper will always show it.';

  @override
  String get handgriff_scherenschnitt_glatt =>
      'Cut in one stroke. Not a single stop.';

  @override
  String get handgriff_scherenschnitt_kerben =>
      'There it is. Wherever you stopped, the edge shows it.';

  @override
  String get handgriff_scherenschnitt_tipp =>
      'The scissors point the way. Keep your finger on the paper.';

  @override
  String get handgriff_kerbzettel_auftrag =>
      'Put the cut-up sheet back together.';

  @override
  String get handgriff_kerbzettel_los =>
      'Drag a piece to its place. Tap to turn it.';

  @override
  String get handgriff_kerbzettel_passtnicht =>
      'The waves don’t fit together here.';

  @override
  String get handgriff_kerbzettel_verdreht =>
      'Turn it the right way round first. A tap will do.';

  @override
  String get handgriff_kerbzettel_faecher =>
      'Hold a leaf over a piece. With the right one you can’t see the hole any more.';

  @override
  String get handgriff_kerbzettel_hell =>
      'That leaf is too light. You can still see the hole.';

  @override
  String get handgriff_kerbzettel_dunkel =>
      'That leaf is too dark. You can still see the hole.';

  @override
  String get handgriff_kerbzettel_jetzt => 'now';

  @override
  String get handgriff_kerbzettel_ganz => 'That is how it belongs together.';

  @override
  String get handgriff_kerbzettel_tipp =>
      'This piece belongs where it glows. Turn it until its edge fits.';

  @override
  String get handgriff_kerbzettel_tippfarbe =>
      'This leaf has the same colour as the paper above it.';

  @override
  String get handgriff_haelften_auftrag =>
      'Give every left half its right half.';

  @override
  String get handgriff_haelften_los =>
      'Drag a loose half next to one on the left. Then read it aloud.';

  @override
  String handgriff_haelften_satz(String satz) {
    return '“$satz”';
  }

  @override
  String get handgriff_haelften_kette =>
      'They all lie side by side. Pull the chain and the light goes on under the glass.';

  @override
  String get handgriff_haelften_spalt =>
      'Where light shines through the cut, they don’t belong together.';

  @override
  String get handgriff_haelften_ganz =>
      'No gaps left. Every sentence is whole again.';

  @override
  String get handgriff_haelften_tipp => 'These two belong together.';

  @override
  String get handgriff_kurbelrechner_auftrag =>
      'Check the sums until you find the mistake.';

  @override
  String handgriff_kurbelrechner_posten(
    String stueck,
    String ware,
    String preis,
  ) {
    return '$stueck $ware at $preis each';
  }

  @override
  String handgriff_kurbelrechner_bezahlt(String summe) {
    return 'paid: $summe';
  }

  @override
  String handgriff_kurbelrechner_fehlt(String summe) {
    return 'missing: $summe';
  }

  @override
  String get handgriff_kurbelrechner_los =>
      'Put a bill in front of the machine. A tap will do.';

  @override
  String handgriff_kurbelrechner_vor(String zahl, int mal) {
    String _temp0 = intl.Intl.pluralLogic(
      mal,
      locale: localeName,
      other: '$mal times',
      one: 'once',
    );
    return 'Set $zahl at the top and turn the crank $_temp0.';
  }

  @override
  String handgriff_kurbelrechner_zurueck(String zahl, int mal) {
    String _temp0 = intl.Intl.pluralLogic(
      mal,
      locale: localeName,
      other: '$mal times',
      one: 'once',
    );
    return 'Set $zahl at the top and turn the crank backwards $_temp0.';
  }

  @override
  String get handgriff_kurbelrechner_schlitten =>
      'Slide the carriage along at the bottom. Then every turn counts as ten.';

  @override
  String get handgriff_kurbelrechner_klemmt =>
      'It won’t budge. It can’t do less than nothing.';

  @override
  String get handgriff_kurbelrechner_stimmt => 'Exactly right. Next one.';

  @override
  String get handgriff_kurbelrechner_voll =>
      'That is how full it was at the start. Now take away.';

  @override
  String get handgriff_kurbelrechner_mehr =>
      'That is more than was paid. Take away what was paid.';

  @override
  String get handgriff_kurbelrechner_ganz => 'There is the mistake.';

  @override
  String get handgriff_buecherwand_auftrag => 'Find the right book.';

  @override
  String get handgriff_buecherwand_los =>
      'Push the ladder, or tap where you want to go.';

  @override
  String handgriff_buecherwand_titel(String titel) {
    return '“$titel”';
  }

  @override
  String get handgriff_buecherwand_klemmt => 'It is stuck. Pull again.';

  @override
  String get handgriff_buecherwand_ganz => 'There it is.';

  @override
  String get handgriff_buecherwand_tipp =>
      'It is in this bookcase. The sign is lit.';

  @override
  String get handgriff_buecherwand_staub =>
      'There is dust on the shelves. Look for the spot where there isn’t any.';

  @override
  String get handgriff_buecherwand_leer_a =>
      'A book without a title. It won’t say why.';

  @override
  String get handgriff_buecherwand_leer_b =>
      'Nothing but numbers. Somebody has counted them all.';

  @override
  String get handgriff_buecherwand_leer_c =>
      'Very heavy, very clever, very empty.';

  @override
  String get handgriff_stofflupe_auftrag =>
      'Find the right people in the picture.';

  @override
  String get handgriff_stofflupe_los =>
      'Pull the magnifying glass across the picture. The blue pane shows the true colours.';

  @override
  String get handgriff_stofflupe_kreis =>
      'Tap inside the magnifying glass to circle somebody.';

  @override
  String get handgriff_stofflupe_richtig =>
      'Exactly. That is who we were after.';

  @override
  String get handgriff_stofflupe_farbe =>
      'The cloth would be right. The colour isn’t.';

  @override
  String get handgriff_stofflupe_stoff =>
      'No. Take another look at what it is made of.';

  @override
  String get handgriff_stofflupe_schon => 'There is a ring here already.';

  @override
  String get handgriff_stofflupe_ganz =>
      'Found them all. And the picture has its colours back.';

  @override
  String get handgriff_stofflupe_tipp =>
      'Put the blue pane under the magnifying glass. Then you can see cloth and colour at once.';

  @override
  String get handgriff_stofflupe_hier => 'Take a really close look here.';

  @override
  String get handgriff_packen_auftrag =>
      'Pack everything that is coming along.';

  @override
  String get handgriff_packen_los =>
      'Drag the things into the suitcase. Tap to turn them.';

  @override
  String get handgriff_packen_klein =>
      'Little things find a gap by themselves. One tap will do.';

  @override
  String get handgriff_packen_passt => 'There is no room there.';

  @override
  String get handgriff_packen_klemmt => 'It is too tight to turn it here.';

  @override
  String get handgriff_packen_nein => 'That stays here.';

  @override
  String get handgriff_packen_voll => 'Everything is in. Press down the lid!';

  @override
  String get handgriff_packen_auf => 'It springs open again. Once more!';

  @override
  String get handgriff_packen_fast => 'Nearly. Once more, with both hands!';

  @override
  String get handgriff_packen_ganz => 'Shut! And nothing is sticking out.';

  @override
  String get handgriff_packen_tipp =>
      'Start with the bulky things. The little ones will still find a gap later.';

  @override
  String get handgriff_packen_hier => 'That is exactly where it goes.';

  @override
  String get handgriff_laermstreifen_auftrag =>
      'Make the sounds again and look for them on the strip.';

  @override
  String get handgriff_laermstreifen_los =>
      'Pick a thing and make it sound. The pen writes along.';

  @override
  String get handgriff_laermstreifen_zettel =>
      'Pull the strip along under the slip until you reach the right time.';

  @override
  String get handgriff_laermstreifen_schuetteln => 'Shake it to and fro.';

  @override
  String get handgriff_laermstreifen_ruehren => 'Keep stirring in circles.';

  @override
  String get handgriff_laermstreifen_fallen => 'Lift it up and let go.';

  @override
  String get handgriff_laermstreifen_halten => 'Keep your finger on it.';

  @override
  String get handgriff_laermstreifen_klopfen => 'Knock three times.';

  @override
  String get handgriff_laermstreifen_da => 'it’s there';

  @override
  String get handgriff_laermstreifen_fehlt => 'missing';

  @override
  String get handgriff_laermstreifen_passt =>
      'Spike upon spike. The meter heard that.';

  @override
  String get handgriff_laermstreifen_glatt =>
      'A smooth line and nothing else. The meter didn’t hear that.';

  @override
  String get handgriff_laermstreifen_zeit => 'The slip says a different time.';

  @override
  String get handgriff_laermstreifen_echo =>
      'The same shape, only at the wrong time.';

  @override
  String get handgriff_laermstreifen_nurlinie =>
      'But there is only a smooth line here.';

  @override
  String get handgriff_laermstreifen_dochda =>
      'Look through the slip. There it is after all.';

  @override
  String get handgriff_laermstreifen_ohne =>
      'Make a sound first. Then you have something to compare.';

  @override
  String get handgriff_laermstreifen_frage =>
      'From when on is the line completely smooth? Pull it there and take the red pencil.';

  @override
  String get handgriff_laermstreifen_schonglatt =>
      'It is smooth here already. Where does that begin?';

  @override
  String get handgriff_laermstreifen_nochnicht =>
      'The line is still trembling here.';

  @override
  String get handgriff_laermstreifen_ganz =>
      'Now it is clear what the meter heard and what it didn’t.';

  @override
  String get handgriff_laermstreifen_tippanfang =>
      'This is where the trembling stops. Take the red pencil.';

  @override
  String get handgriff_laermstreifen_tipphier =>
      'This is the right time. Can you see the same shape under the slip?';

  @override
  String get handgriff_kantenprobe_auftrag =>
      'How was the paper separated? Try it out.';

  @override
  String get handgriff_kantenprobe_los => 'Take a tool from the box.';

  @override
  String get handgriff_kantenprobe_ziehen =>
      'Pull it along the line on the paper, from left to right.';

  @override
  String get handgriff_kantenprobe_probe =>
      'Your sample is in its tray. Put it under the lens.';

  @override
  String get handgriff_kantenprobe_nochmal => 'Do it once more, just the same.';

  @override
  String get handgriff_kantenprobe_schere => 'Scissors';

  @override
  String get handgriff_kantenprobe_messer => 'Knife';

  @override
  String get handgriff_kantenprobe_lineal => 'Ruler';

  @override
  String get handgriff_kantenprobe_hand => 'Hands';

  @override
  String get handgriff_kantenprobe_falz => 'Folder';

  @override
  String get handgriff_kantenprobe_wasser => 'Brush';

  @override
  String get handgriff_kantenprobe_zacken => 'Wheel';

  @override
  String get handgriff_kantenprobe_kranich => 'Crane scissors';

  @override
  String get handgriff_kantenprobe_fisch => 'Fish scissors';

  @override
  String get handgriff_kantenprobe_stick => 'Embroidery scissors';

  @override
  String get handgriff_kantenprobe_gebiss => 'Teeth';

  @override
  String get handgriff_kantenprobe_hatschuppen =>
      'There are fish scales on your edge. None on the old one.';

  @override
  String get handgriff_kantenprobe_keineschuppen =>
      'There are fish scales on the old edge. None on yours.';

  @override
  String get handgriff_kantenprobe_hatbiss =>
      'Your edge looks bitten off. The old one doesn’t.';

  @override
  String get handgriff_kantenprobe_keinbiss =>
      'The old edge looks bitten off. Yours doesn’t.';

  @override
  String get handgriff_kantenprobe_hatboegen =>
      'Your edge is all little curves. The old one isn’t.';

  @override
  String get handgriff_kantenprobe_keineboegen =>
      'The old edge is all little curves. Yours isn’t.';

  @override
  String get handgriff_kantenprobe_hatscharte =>
      'Your edge hops in one place. The old one doesn’t.';

  @override
  String get handgriff_kantenprobe_keinescharte =>
      'The old edge is straight and hops in one single place. Yours doesn’t.';

  @override
  String get handgriff_kantenprobe_zuglatt =>
      'Your edge is too smooth. The old one has fibres standing up.';

  @override
  String get handgriff_kantenprobe_zupelzig =>
      'Your edge has fibres. The old one is smooth.';

  @override
  String get handgriff_kantenprobe_zukrumm =>
      'Your edge runs crooked. The old one is straight.';

  @override
  String get handgriff_kantenprobe_zugerade =>
      'Your edge is straight. The old one runs crooked.';

  @override
  String get handgriff_kantenprobe_hatzacken =>
      'Pretty, but the old edge has no teeth.';

  @override
  String get handgriff_kantenprobe_keinezacken =>
      'The old edge has teeth. Yours doesn’t.';

  @override
  String get handgriff_kantenprobe_hatfalte =>
      'Yours has a shiny crease. The old edge has none.';

  @override
  String get handgriff_kantenprobe_keinefalte =>
      'There is a shiny crease on the old edge. Yours has none.';

  @override
  String get handgriff_kantenprobe_hopser =>
      'Yours hops between two cuts. The old one runs straight through.';

  @override
  String get handgriff_kantenprobe_keinhopser =>
      'The old edge hops between two cuts. Yours runs straight through.';

  @override
  String get handgriff_kantenprobe_faserlang =>
      'Your fibres are much longer than the old ones.';

  @override
  String get handgriff_kantenprobe_faserkurz =>
      'The old fibres are much longer than yours.';

  @override
  String get handgriff_kantenprobe_passt => 'Edge to edge. That is the same.';

  @override
  String get handgriff_kantenprobe_ganz =>
      'Now you know how the paper was separated.';

  @override
  String get handgriff_kantenprobe_tippwerkzeug => 'Try it with this.';

  @override
  String get handgriff_kantenprobe_tippkarte =>
      'You should put this sample under the lens once more.';

  @override
  String get handgriff_kastanien_auftrag => 'Who do all the sentences fit?';

  @override
  String get handgriff_kastanien_los => 'Put somebody on the bench.';

  @override
  String get handgriff_kastanien_wiekopf => 'Press on the head.';

  @override
  String get handgriff_kastanien_wiekippen =>
      'Lift the figure up and let it drop. Chestnuts can take it.';

  @override
  String get handgriff_kastanien_wielicht => 'Shine the lantern in its face.';

  @override
  String get handgriff_kastanien_wierufen =>
      'Ring at the front door. It is twelve metres away.';

  @override
  String get handgriff_kastanien_wiestreichen => 'Tap the paint bucket.';

  @override
  String get handgriff_kastanien_wiebahn => 'Tap the tram stop.';

  @override
  String get handgriff_kastanien_wiehut => 'Take the hat away.';

  @override
  String get handgriff_kastanien_umdrehen =>
      'Flat on its back. Tap the figure and turn it over.';

  @override
  String get handgriff_kastanien_passt =>
      'Does the sentence fit? Put it on one of the two piles.';

  @override
  String get handgriff_kastanien_falsch => 'Look again. That was different.';

  @override
  String get handgriff_kastanien_links => 'Fits';

  @override
  String get handgriff_kastanien_rechts => 'Doesn’t fit';

  @override
  String get handgriff_kastanien_kopfein => 'The head is gone.';

  @override
  String get handgriff_kastanien_kopfbleibt => 'The head stays where it is.';

  @override
  String get handgriff_kastanien_kippenselbst => 'Gets up again by itself.';

  @override
  String get handgriff_kastanien_kippenhilfe =>
      'Turned over once, and on it goes.';

  @override
  String get handgriff_kastanien_kippenliegt => 'Simply stays there.';

  @override
  String get handgriff_kastanien_lichtoben => 'The lid comes down from above.';

  @override
  String get handgriff_kastanien_lichtunten => 'The lid comes up from below.';

  @override
  String get handgriff_kastanien_lichtnie => 'No blinking. Not even a little.';

  @override
  String get handgriff_kastanien_rufenblitz => 'Two seconds for twelve metres.';

  @override
  String get handgriff_kastanien_rufenflink =>
      'Eleven seconds for twelve metres.';

  @override
  String get handgriff_kastanien_rufenhalbe =>
      'Half an hour for twelve metres.';

  @override
  String get handgriff_kastanien_rufennacht => 'All night for twelve metres.';

  @override
  String get handgriff_kastanien_rufennie => 'Nobody is coming.';

  @override
  String get handgriff_kastanien_ganz => 'Every sentence fits.';

  @override
  String get handgriff_kastanien_tippfigur => 'Try this one for a change.';

  @override
  String get handgriff_tuch_auftrag => 'Which cloth was it?';

  @override
  String get handgriff_tuch_los => 'Take a cloth.';

  @override
  String get handgriff_tuch_zieh =>
      'Draw it slowly across the hand, right to the very end.';

  @override
  String get handgriff_tuch_schnell =>
      'Slower. Like that you only feel the breeze.';

  @override
  String get handgriff_tuch_weiter => 'That wasn’t it. Try another one.';

  @override
  String get handgriff_tuch_ganz => 'That’s the one.';

  @override
  String get handgriff_tuch_tipp => 'Try this one for a change.';

  @override
  String get handgriff_tuch_warm => 'warm';

  @override
  String get handgriff_tuch_kuehl => 'cool';

  @override
  String get handgriff_tuch_leicht => 'barely there';

  @override
  String get handgriff_tuch_schwer => 'heavy';

  @override
  String get handgriff_tuch_federn => 'tickles';

  @override
  String get handgriff_tuch_glatt => 'quite smooth';

  @override
  String get handgriff_tuch_grob => 'coarse weave';

  @override
  String get handgriff_tuch_gedreht => 'twisted little worms';

  @override
  String get handgriff_tuch_rippen => 'ribs';

  @override
  String get handgriff_tuch_loecher => 'full of holes';

  @override
  String get handgriff_tuch_flor => 'like fur';

  @override
  String get handgriff_tuch_flaum => 'even more feathers';

  @override
  String get handgriff_tuch_saum => 'just a hem';

  @override
  String get handgriff_tuch_quaste => 'a tassel';

  @override
  String get handgriff_tuch_knoten => 'a knot';

  @override
  String get handgriff_tuch_bommel => 'a bobble';

  @override
  String get handgriff_tuch_bogen => 'little scallops';

  @override
  String get handgriff_stange_auftrag => 'What isn’t on the receipt?';

  @override
  String get handgriff_stange_kopf => 'Merry Mushrooms Carnival Club';

  @override
  String get handgriff_stange_los => 'Push the hangers apart and pick one.';

  @override
  String get handgriff_stange_zieh => 'Drag the tag onto its line.';

  @override
  String get handgriff_stange_falsch => 'That doesn’t go there.';

  @override
  String get handgriff_stange_voll => 'That line is full already.';

  @override
  String get handgriff_stange_ganz => 'There is one left over.';

  @override
  String get handgriff_stange_tippbuegel => 'Try this hanger.';

  @override
  String get handgriff_stange_tippzeile => 'Look at this line.';

  @override
  String get handgriff_handyfoto_auftrag => 'What’s odd in this picture?';

  @override
  String get handgriff_handyfoto_los =>
      'The picture moves. Drag the strip below it back and forth.';

  @override
  String get handgriff_handyfoto_kreis =>
      'Tap to get closer. Draw a circle around anything odd.';

  @override
  String get handgriff_handyfoto_tasten =>
      'The magnifiers get you closer. Press on anything odd.';

  @override
  String get handgriff_handyfoto_richtig => 'Circled. That really is odd.';

  @override
  String get handgriff_handyfoto_nichts =>
      'There’s nothing odd about that at this moment.';

  @override
  String get handgriff_handyfoto_leer => 'Nothing there. Just wall.';

  @override
  String get handgriff_handyfoto_gross => 'That takes in too much. Get closer.';

  @override
  String get handgriff_handyfoto_offen =>
      'The circle is still open. Go all the way round.';

  @override
  String get handgriff_handyfoto_schon => 'That’s circled already.';

  @override
  String get handgriff_handyfoto_tippzeit =>
      'Stop the strip where it lights up.';

  @override
  String get handgriff_handyfoto_tippstelle => 'Here. Get really close.';

  @override
  String get handgriff_hausordnung_auftrag => 'Find the rule that helps you.';

  @override
  String get handgriff_hausordnung_umsehen =>
      'Tap to look. Have a look round the room first.';

  @override
  String get handgriff_hausordnung_hilfe =>
      'Drag a rule onto the thing it applies to.';

  @override
  String get handgriff_hausordnung_beweis => 'Tap on whatever proves it.';

  @override
  String get handgriff_hausordnung_wofuer =>
      'And what is that supposed to apply to?';

  @override
  String get handgriff_hausordnung_nichts =>
      'There’s nothing you can do with that today.';

  @override
  String get handgriff_hausordnung_falschding =>
      'This rule says nothing about that.';

  @override
  String get handgriff_hausordnung_falschzeichen => 'That doesn’t prove it.';

  @override
  String get handgriff_hausordnung_stimmtnicht =>
      'That isn’t true at the moment. Refused.';

  @override
  String get handgriff_hausordnung_schon => 'That has been approved already.';

  @override
  String get handgriff_hausordnung_tippkarte =>
      'This rule helps. Put it on whatever is glowing.';

  @override
  String get handgriff_hausordnung_tippbeweis => 'You can see it here.';

  @override
  String get handgriff_hausordnung_tippweg =>
      'That can’t be proved. Take another rule.';

  @override
  String get handgriff_hausordnung_stempel => 'APPROVED';

  @override
  String get handgriff_hausordnung_tage => 'Mon,Tue,Wed,Thu,Fri,Sat,Sun';

  @override
  String get ohr_plan =>
      'The room from above. Tap the square where it happened.';

  @override
  String ohr_plan_feld(int r, int c) {
    return 'Row $r, square $c';
  }

  @override
  String get ohr_tafel =>
      'The knocking alphabet: first count the row, then the place in it. Two knocks and five knocks make a K.';

  @override
  String ohr_tafel_feld(String b, int r, int c) {
    return '$b: row $r, place $c';
  }

  @override
  String get ohr_tafel_weg => 'Delete the last letter';

  @override
  String get ohr_verkehrt =>
      'Wound the wrong way round: the end comes first, and every sound runs backwards.';

  @override
  String get ohr_ohneringe =>
      'This tape starts without rings. Listen to it the way Ida does.';

  @override
  String get ohr_brief => 'Ida, on a small reel from Montevideo';

  @override
  String get ohr_ida => 'Ida';

  @override
  String get ohr_staffel_eins => 'Poldi\'s Eight Boxes';

  @override
  String get ohr_koffer => 'A Suitcase Full of Vienna';

  @override
  String get ohr_koffer_text =>
      'Ida Kornfeld is blind and has lived in Montevideo since 1938. Poldi is to record the way home for her, from the Westbahnhof to door number eleven. Customs wants a label for every tape. You write them.';

  @override
  String ohr_koffer_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n stops are in the suitcase',
      one: 'One stop is in the suitcase',
      zero: 'The suitcase is still empty',
    );
    return '$_temp0';
  }

  @override
  String get ohr_koffer_fertig =>
      'Contents: one city, used. No commercial value.';

  @override
  String get handgriff_laufweg_auftrag =>
      'Tap out the route that sounds like this.';

  @override
  String get handgriff_laufweg_hilfe =>
      'Tap the receiver. That’s what it sounded like.';

  @override
  String get handgriff_laufweg_tuer =>
      'Start at a door and drag the shoe across the floor.';

  @override
  String get handgriff_laufweg_kehrt =>
      'This is where somebody stopped. Now for the way out.';

  @override
  String get handgriff_laufweg_erst => 'To the chalk circle first, then out.';

  @override
  String handgriff_laufweg_fehlt(String name) {
    return 'That fits. But wouldn’t it sound just the same from “$name”?';
  }

  @override
  String get handgriff_laufweg_gut => 'That’s exactly what it sounded like.';

  @override
  String handgriff_laufweg_anders(int hin, int her) {
    return '$hin there, $her back. That sounds different.';
  }

  @override
  String get handgriff_laufweg_tippvon => 'Start at the door that’s glowing.';

  @override
  String get handgriff_laufweg_tippnach => 'And that’s the way out.';

  @override
  String get handgriff_schreibprobe_hilfe => 'Tap a note. Then you copy it.';

  @override
  String get handgriff_schreibprobe_fremd => 'Which one wasn’t typed here?';

  @override
  String get handgriff_schreibprobe_hier => 'Which one was typed here?';

  @override
  String get handgriff_schreibprobe_erst => 'Take a note first.';

  @override
  String get handgriff_schreibprobe_tippen =>
      'Just type, or sweep across the keys.';

  @override
  String get handgriff_schreibprobe_legen =>
      'Done. Drag the note onto the sheet.';

  @override
  String get handgriff_schreibprobe_gleich =>
      'The same, stroke for stroke. That one is from here.';

  @override
  String get handgriff_schreibprobe_anders => 'A different machine typed that.';

  @override
  String get handgriff_schreibprobe_gegenprobe =>
      'And now another note, just to be sure.';

  @override
  String get handgriff_schreibprobe_tipp => 'Take the note that’s glowing.';

  @override
  String get abzeichen_heimweg => 'No Commercial Value';

  @override
  String get abzeichen_heimweg_text =>
      'Label every tape in “A Suitcase Full of Vienna”.';

  @override
  String get handgriff_wochenplan_auftrag => 'Which day was it?';

  @override
  String get handgriff_wochenplan_kopf => 'Duty roster';

  @override
  String get handgriff_wochenplan_tage => 'Mon,Tue,Wed,Thu,Fri,Sat,Sun';

  @override
  String get handgriff_wochenplan_monate =>
      'January,February,March,April,May,June,July,August,September,October,November,December';

  @override
  String get handgriff_wochenplan_hilfe => 'Drag the finds onto their day.';

  @override
  String get handgriff_wochenplan_falsch => 'It wasn’t that day.';

  @override
  String get handgriff_wochenplan_reib =>
      'Now the pencil: rub over the days that are left.';

  @override
  String get handgriff_wochenplan_stern =>
      'A star, rubbed out. Nothing worked that day.';

  @override
  String get handgriff_wochenplan_letzter => 'Only one day is left. Tap it.';

  @override
  String get handgriff_wochenplan_offen =>
      'Other days still fit. Keep rubbing.';

  @override
  String get handgriff_wochenplan_erst => 'Put the finds on their days first.';

  @override
  String get handgriff_wochenplan_vorbei => 'That day is already ruled out.';

  @override
  String get handgriff_wochenplan_niemand => 'Nobody was on duty that day.';

  @override
  String handgriff_wochenplan_andere(String name) {
    return '$name was on duty that day.';
  }

  @override
  String get handgriff_zwilling_auftrag =>
      'Rebuild the bar until the seam disappears.';

  @override
  String get handgriff_zwilling_vorlage => 'The picture';

  @override
  String get handgriff_zwilling_bau => 'Your copy';

  @override
  String get handgriff_zwilling_hilfe =>
      'The picture is on top, your copy below. Mix the colour first.';

  @override
  String get handgriff_zwilling_dunkel =>
      'Everything looks the same in the dark. Turn the sun up.';

  @override
  String get handgriff_zwilling_frage =>
      'No difference left. Whose phone looks like that?';

  @override
  String get handgriff_zwilling_erst =>
      'You don’t know anything about that phone yet.';

  @override
  String get handgriff_zwilling_falsch => 'That phone doesn’t look like this.';

  @override
  String get handgriff_krapfen_auftrag =>
      'Eat them all, except the one with mustard.';

  @override
  String get handgriff_krapfen_hilfe =>
      'Tap a doughnut and it is in front of you. Tap again and you take a bite.';

  @override
  String get handgriff_krapfen_erst =>
      'Finish the one you have bitten into first.';

  @override
  String get handgriff_krapfen_tipp => 'This one is safe to eat.';

  @override
  String get handgriff_zeitraffer_wer => 'Whose hand was that?';

  @override
  String get handgriff_zeitraffer_dreh => 'Turn the clock.';

  @override
  String get handgriff_zeitraffer_hilfe =>
      'Turn the clock and watch what happens at the desk.';

  @override
  String get handgriff_zeitraffer_frueh => 'It wasn’t that hand’s turn yet.';

  @override
  String get handgriff_zeitraffer_tipp => 'This was the hand.';

  @override
  String get handgriff_statuen_wer => 'And who is this? Pick a card.';

  @override
  String get handgriff_statuen_daneben =>
      'Don’t shine the light on them, shine it next to them. In the half-dark somebody is about to give in.';

  @override
  String get handgriff_statuen_karte =>
      'Somebody’s fidgeting here. This card fits.';

  @override
  String get handgriff_zuruf_waehle => 'Pick a word first.';

  @override
  String get handgriff_zuruf_halten => 'Hold to breathe in. Let go to shout.';

  @override
  String get handgriff_zuruf_leise =>
      'Not enough breath. A duck may have heard that.';

  @override
  String get handgriff_zuruf_luft =>
      'You can’t hold your breath any longer. Try again.';

  @override
  String get handgriff_zuruf_still =>
      'The wind drops for a while. Watch which letters fall into the water.';

  @override
  String get handgriff_zuruf_trocken =>
      'Only this word gets across dry. Hold, then let go.';

  @override
  String get handgriff_tanz_zusehen =>
      'Watch where the feet go. Your turn is next.';

  @override
  String get handgriff_tanz_frueh => 'Oops. Wait for the ring.';

  @override
  String get handgriff_tanz_daneben => 'Step on the golden shoe.';

  @override
  String get handgriff_tanz_kurz =>
      'Bow lower. Stay down until the circle closes.';

  @override
  String get handgriff_tanz_langsam =>
      'The musical clock is running more slowly now. The next hint will lead you through.';

  @override
  String get handgriff_tanz_gefuehrt =>
      'Somebody takes you by the hand. This figure dances itself.';

  @override
  String get handgriff_doppellupe_auftrag =>
      'Put the same letter under the glass on both sides.';

  @override
  String get handgriff_doppellupe_frage =>
      'The same type? Slide the seam across it.';

  @override
  String get handgriff_doppellupe_lies =>
      'Tap the line that gives it all away.';

  @override
  String get handgriff_doppellupe_hilfe =>
      'Drag the sheets under the glass, or tap a letter on the small sheets. That puts it in the middle.';

  @override
  String get handgriff_doppellupe_gewoehnlich =>
      'Correct. But this letter doesn’t give anything away.';

  @override
  String get handgriff_doppellupe_falsch =>
      'Slide the seam across it once more.';

  @override
  String get handgriff_doppellupe_daneben => 'This line gives nothing away.';

  @override
  String get handgriff_doppellupe_gleich => 'same';

  @override
  String get handgriff_doppellupe_anders => 'different';

  @override
  String get handgriff_augen_auftrag =>
      'Press and hold to close your eyes. What’s different now?';

  @override
  String get handgriff_augen_hilfe =>
      'With your eyes closed you see how it was before. A short tap means: something is different here.';

  @override
  String get handgriff_augen_weg => 'Something was lying here a moment ago.';

  @override
  String get handgriff_augen_neu => 'That wasn’t here a moment ago.';

  @override
  String get handgriff_augen_da => 'That was here before, too.';

  @override
  String get handgriff_augen_leer => 'There was nothing here before either.';

  @override
  String get handgriff_klebelade_auftrag =>
      'Splice the tapes together. Which came first?';

  @override
  String get handgriff_klebelade_zieh =>
      'Pull the yellow line into the slot. Then cut.';

  @override
  String get handgriff_klebelade_dreh => 'Turn the tape over.';

  @override
  String get handgriff_klebelade_reib => 'Rub the splicing tape down.';

  @override
  String get handgriff_klebelade_hoer => 'It’s running. Listen for a moment.';

  @override
  String get handgriff_klebelade_hilfe =>
      'A piece of tape hangs from every card.';

  @override
  String get handgriff_klebelade_strich =>
      'Pull the tape until the yellow line sits in the slot. Then take the blade.';

  @override
  String get handgriff_klebelade_verkehrt =>
      'The shiny side is facing up. Tap the tape to turn it over.';

  @override
  String get handgriff_klebelade_zart => 'Slowly. This tape is old.';

  @override
  String get handgriff_klebelade_daneben =>
      'Stop. The yellow line isn’t in the slot yet.';

  @override
  String get handgriff_klebelade_reiben =>
      'Now rub the splicing tape until it is smooth.';

  @override
  String get handgriff_klebelade_frueh => 'Something else comes before that.';

  @override
  String get handgriff_klebelade_tipp => 'This card comes next.';

  @override
  String get unruh_titel => 'The House of Unruh';

  @override
  String get unruh_unter =>
      'One of you stands before the cabinet, the other has the handbook. Talk to each other before the clock runs down.';

  @override
  String get unruh_unter_jeder => 'Two to eight, each on their own device';

  @override
  String get unruh_hin => 'Enter the House of Unruh';

  @override
  String get unruh_jeder_text =>
      'One person stands before a locked cabinet, the others have the handbook for it. Nobody sees what the others see.';

  @override
  String unruh_schnur(int nr, String farbe) {
    return 'Cord $nr, $farbe';
  }

  @override
  String unruh_schnuere(int n) {
    return '$n cords';
  }

  @override
  String unruh_schublade(int stelle, int nummer) {
    return 'Drawer $stelle, number $nummer';
  }

  @override
  String unruh_papagei_sagt(String wort) {
    return 'The parrot says: $wort';
  }

  @override
  String get unruh_papagei_erst => 'What does the parrot say?';

  @override
  String unruh_papagei_platz(String wort, String platz) {
    return 'He says “$wort”. Have the label at the $platz read out to you.';
  }

  @override
  String get unruh_papagei_dann => 'What does the label say?';

  @override
  String unruh_papagei_reihe(String wort) {
    return 'This is the row for “$wort”. Press the first of these words that hangs in the cage.';
  }

  @override
  String get unruh_fenster =>
      'Picture in the window, and the digit to let go on';

  @override
  String unruh_lade_platz(int n) {
    return 'the drawer in place $n';
  }

  @override
  String unruh_lade_nummer(int n) {
    return 'the drawer with the number $n';
  }

  @override
  String unruh_lade_platz_wie(int n) {
    return 'the same place as in round $n';
  }

  @override
  String unruh_lade_nummer_wie(int n) {
    return 'the same number as in round $n';
  }

  @override
  String unruh_zug(int n) {
    return 'Round $n';
  }

  @override
  String unruh_zeigt(int n) {
    return 'It shows $n';
  }

  @override
  String get unruh_merk_platz => 'To remember: place';

  @override
  String get unruh_merk_nummer => 'To remember: number';

  @override
  String unruh_feld(int reihe, int spalte) {
    return 'row $reihe, column $spalte';
  }

  @override
  String unruh_maus_feld(String a, String b, String maus, String kaese) {
    return 'Drawing pins: $a and $b. The mouse: $maus. The cheese: $kaese.';
  }

  @override
  String unruh_plan(int n, String a, String b) {
    return 'Plan $n, drawing pins: $a and $b';
  }

  @override
  String unruh_schloss(String griff, String a, String b, String c) {
    return 'Keyhole, top: $griff, teeth from the top: $a, $b, $c';
  }

  @override
  String unruh_schluessel(String griff, String a, String b, String c) {
    return 'Key, bow: $griff, teeth from the top: $a, $b, $c';
  }

  @override
  String get unruh_rohr_leer => 'The tube is empty.';

  @override
  String get unruh_rohr_falsch =>
      'That one did not fit. Describe the keyhole more closely.';

  @override
  String get unruh_rohr_los => 'Send it through the tube';

  @override
  String get unruh_rohr_passt => 'It fits!';

  @override
  String get unruh_rohr_zurueck =>
      'The last key came back. Ask about the teeth again.';

  @override
  String unruh_lampe_an(int n) {
    return 'Lamp $n is lit';
  }

  @override
  String unruh_lampe_aus(int n) {
    return 'Lamp $n is off';
  }

  @override
  String unruh_hebel(int n) {
    return 'Lever $n';
  }

  @override
  String get unruh_zweiter_hebel => 'The second lever';

  @override
  String get unruh_hebel_zugleich => 'Together! Just like that.';

  @override
  String get unruh_hebel_wartet => 'Your lever is down. Now the other one.';

  @override
  String get unruh_hebel_drueben => 'The other side has already pulled!';

  @override
  String unruh_hebel_daneben(String s) {
    return '$s seconds apart. Count to three out loud.';
  }

  @override
  String unruh_kachel(int n, int d) {
    return 'Tile $n, $d quarter turns';
  }

  @override
  String get unruh_rahmen_zu => 'Close the frame';

  @override
  String unruh_lied(String toene) {
    return 'The tune: $toene. One is low, four is high.';
  }

  @override
  String get unruh_kurbel => 'Crank';

  @override
  String get unruh_stellen => 'Set the clock';

  @override
  String unruh_knopf(String farbe, String wort) {
    return 'Button, $farbe, it says “$wort”';
  }

  @override
  String get unruh_knopf_tasten => 'Enter presses, once more lets go.';

  @override
  String get unruh_hoch => 'Up';

  @override
  String get unruh_rechts => 'Right';

  @override
  String get unruh_runter => 'Down';

  @override
  String get unruh_links => 'Left';

  @override
  String unruh_krone(String tier, int kerzen, int schild) {
    return 'On top of the cabinet sits $tier. Candles lit: $kerzen of 4. Number on the cabinet: $schild.';
  }

  @override
  String unruh_uhr(String zeit) {
    return '$zeit left';
  }

  @override
  String unruh_fehler(int n, int von) {
    return 'Mistakes: $n of $von';
  }

  @override
  String get unruh_tage => 'How the clock runs on each day of the week';

  @override
  String get unruh_uhr_stimmt => 'runs true';

  @override
  String unruh_uhr_dazu(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'add $n hours',
      one: 'add one hour',
    );
    return '$_temp0';
  }

  @override
  String unruh_uhr_weg(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'take away $n hours',
      one: 'take away one hour',
    );
    return '$_temp0';
  }

  @override
  String get unruh_falsch => 'That was wrong. Now the clock runs faster.';

  @override
  String get unruh_falsch_drueben =>
      'Something rattles next door. That was wrong.';

  @override
  String unruh_fach_offen(String titel) {
    return 'Open: $titel';
  }

  @override
  String get unruh_licht_aus => 'The light is out! Use your finger as a torch.';

  @override
  String get unruh_wind => 'A gust of wind turns the pages!';

  @override
  String unruh_liest(String name) {
    return '$name has the page for it.';
  }

  @override
  String get unruh_zum_buch => 'Over to the handbook';

  @override
  String get unruh_zum_schrank => 'Back to the cabinet';

  @override
  String get unruh_handbuch => 'The Handbook';

  @override
  String unruh_seite_bei(String titel, String name) {
    return '$titel, $name has it';
  }

  @override
  String unruh_seite_weg(String name) {
    return '$name has this page. The book fell apart during the quarrel.';
  }

  @override
  String get unruh_frische => 'Fresh cabinets';

  @override
  String get unruh_frische_text =>
      'A different cabinet every time, and the handbook has new rules every time, too.';

  @override
  String get unruh_stufe1 => 'Easy';

  @override
  String get unruh_stufe2 => 'Medium';

  @override
  String get unruh_stufe3 => 'Hard';

  @override
  String get unruh_stufe4 => 'Mad';

  @override
  String unruh_frisch(String stufe) {
    return 'Fresh cabinet: $stufe';
  }

  @override
  String get unruh_tag => 'Today\'s cabinet';

  @override
  String unruh_tag_offen(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Today\'s cabinet: $n stars',
      one: 'Today\'s cabinet: one star',
    );
    return '$_temp0';
  }

  @override
  String unruh_schrank_nr(int n) {
    return 'cabinet $n';
  }

  @override
  String unruh_schrank_zu(int n) {
    return 'Cabinet $n, still under its sheet';
  }

  @override
  String get unruh_anselm => 'Anselm writes';

  @override
  String get unruh_wilhelmine => 'Wilhelmine writes';

  @override
  String get unruh_fehlt_anselm =>
      'Whoever stands before the cabinet reads Anselm\'s half.';

  @override
  String get unruh_fehlt_wilhelmine =>
      'Whoever has the handbook reads Wilhelmine\'s half.';

  @override
  String get unruh_briefe => 'The letters';

  @override
  String unruh_briefe_text(int n, int von) {
    return '$n of $von halves read';
  }

  @override
  String get unruh_briefe_leer =>
      'No cabinet is open yet. Each one holds two half letters.';

  @override
  String get unruh_pflaume => 'Who ate the last plum forty years ago?';

  @override
  String get unruh_offen => 'Open!';

  @override
  String get unruh_klemmt => 'Jammed';

  @override
  String get unruh_zeit_um => 'Out of time';

  @override
  String unruh_rest(String zeit) {
    return '$zeit left on the clock';
  }

  @override
  String unruh_offene_faecher(int n, int von) {
    return '$n of $von compartments open';
  }

  @override
  String unruh_fehlerzahl(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n mistakes',
      one: 'One mistake',
      zero: 'No mistakes',
    );
    return '$_temp0';
  }

  @override
  String get unruh_umdrehen => 'Have the other half read out';

  @override
  String unruh_erzaehlt(String name) {
    return '$name is reading the other half. Tell each other.';
  }

  @override
  String get unruh_tipp =>
      'Describe everything before anyone touches a thing. The cabinet will be different next time, the rules stay the same.';

  @override
  String get unruh_erster => 'To the first cabinet';

  @override
  String unruh_weiter(int n) {
    return 'On to cabinet $n';
  }

  @override
  String get unruh_buch_auf => 'Open the handbook';

  @override
  String get unruh_zum_haus => 'Back to the house';

  @override
  String get unruh_wahl_text => 'Who has the handbook?';

  @override
  String get unruh_weg_runde => 'Together, each on their own device';

  @override
  String get unruh_weg_runde_text =>
      'Two to eight people, connected by a code. From four up you can also race in two crews.';

  @override
  String get unruh_weg_zweites => 'Handbook on a second device or on paper';

  @override
  String get unruh_weg_zweites_text =>
      'No connection and no internet needed, on a train or at the kitchen table.';

  @override
  String get unruh_weg_allein => 'Alone';

  @override
  String get unruh_weg_allein_text =>
      'You run back and forth between cabinet and handbook and have to remember everything.';

  @override
  String unruh_zeile(int faecher, String zeit, int fehler) {
    String _temp0 = intl.Intl.pluralLogic(
      faecher,
      locale: localeName,
      other: '$faecher compartments',
      one: 'One compartment',
    );
    return '$_temp0, $zeit on the clock, $fehler mistakes and it jams.';
  }

  @override
  String get unruh_los => 'Wind the clock';

  @override
  String get unruh_allein_1 =>
      'Take a close look at one compartment of the cabinet.';

  @override
  String get unruh_allein_2 =>
      'Go next door and find the rule in the handbook. You cannot see the cabinet from there.';

  @override
  String get unruh_allein_3 =>
      'Go back and do what it said. The clock keeps running.';

  @override
  String get unruh_zweites_text =>
      'On the second device, open the House of Unruh, tap “Open the handbook” and type in this edition. Or scan the code.';

  @override
  String get unruh_auflage => 'Edition';

  @override
  String unruh_qr(int n) {
    return 'QR code for the handbook, edition $n';
  }

  @override
  String get unruh_naechster => 'Next cabinet';

  @override
  String get unruh_nochmal => 'Once more';

  @override
  String get unruh_weg => 'Leave the cabinet?';

  @override
  String get unruh_weg_text =>
      'The clock stops, and next time it starts from the beginning.';

  @override
  String get unruh_weg_text_runde => 'The others will carry on without you.';

  @override
  String get unruh_weg_ja => 'Leave';

  @override
  String get unruh_weg_nein => 'Stay';

  @override
  String get unruh_ruf_moment => 'Wait!';

  @override
  String get unruh_ruf_langsam => 'Slower!';

  @override
  String get unruh_ruf_nochmal => 'Once more, please';

  @override
  String get unruh_ruf_habs => 'I have got it!';

  @override
  String get unruh_ruf_ja => 'Yes!';

  @override
  String get unruh_ruf_nein => 'No!';

  @override
  String get unruh_ruf_hoppla => 'Oops.';

  @override
  String get unruh_ruht => 'Someone is missing';

  @override
  String get unruh_ruht_text =>
      'It takes at least two people, one for the cabinet and one for the handbook.';

  @override
  String get unruh_aussuchen =>
      'Choose a cabinet. You take turns standing in front of it.';

  @override
  String unruh_sucht(String name) {
    return '$name is choosing the cabinet.';
  }

  @override
  String get unruh_so_1 =>
      'One person stands before the cabinet, the others have the handbook.';

  @override
  String get unruh_so_2 => 'Do not look at each other\'s screens. Talk!';

  @override
  String get unruh_so_3 =>
      'Every mistake makes the clock run faster. Too many, and the cabinet jams.';

  @override
  String get unruh_schrank_1 =>
      'You will see one compartment after another. Describe what you see.';

  @override
  String get unruh_buch_1 =>
      'You will have the rules in front of you. Ask about everything they mention.';

  @override
  String get unruh_du_schrank => 'You are at the cabinet';

  @override
  String get unruh_du_buch => 'You have the handbook';

  @override
  String get unruh_am_schrank => 'The cabinet';

  @override
  String get unruh_am_schrank_text => 'Describes and touches.';

  @override
  String get unruh_am_buch_text => 'Asks and says what to do.';

  @override
  String get unruh_am_buch_viele => 'Everyone has different pages.';

  @override
  String get unruh_bereit => 'I am ready';

  @override
  String get unruh_warte => 'Waiting for the others';

  @override
  String get unruh_ich_schrank => 'I would rather take the cabinet';

  @override
  String get unruh_buch_text =>
      'For the person in the other room. The edition number is shown at the cabinet.';

  @override
  String get unruh_buch_hinweis =>
      'This device needs no internet for it. The same number always gives the same rules.';

  @override
  String get unruh_plakat_zeile =>
      'Two siblings, two rooms, one wall. You see the cabinet, your partner has the handbook, and the clock is running.';

  @override
  String get unruh_marke => 'For two who talk well together';

  @override
  String unruh_plakat_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n of 24 cabinets open',
      one: '1 of 24 cabinets open',
    );
    return '$_temp0';
  }

  @override
  String get unruh_rohr_waehle => 'Tap the key that fits.';

  @override
  String get zeitung_schein_schrank =>
      'One describes, the other has the handbook';

  @override
  String get unruh_taste_auf => 'PgUp';

  @override
  String get unruh_taste_ab => 'PgDn';

  @override
  String get unruh_taste_seite => 'turn pages';

  @override
  String get unruh_taste_fach => 'other compartment';

  @override
  String get unruh_taste_zimmer => 'other room';

  @override
  String get unruh_druck_knopf => 'Print the handbook';

  @override
  String unruh_druck_name(int n) {
    return 'Handbook, edition $n';
  }

  @override
  String get unruh_druck_oder =>
      'No second device at hand? The handbook also comes on paper.';

  @override
  String get unruh_druck_von =>
      'kept by Wilhelmine Unruh, and conscientiously so';

  @override
  String unruh_druck_haus(int von, int bis) {
    return 'Fits cabinets $von to $bis';
  }

  @override
  String get unruh_druck_1 =>
      'The number on the cover must match the one on the cabinet. Otherwise not a single word in here is true.';

  @override
  String get unruh_druck_2 =>
      'Whoever holds this booklet does not see the cabinet. Sit back to back, or use two rooms.';

  @override
  String get unruh_druck_3 =>
      'With more people, everyone takes a few pages. The book fell apart in the quarrel anyway.';

  @override
  String get unruh_druck_platz =>
      'Find the word he says. Have them read out the sign that hangs in the red spot.';

  @override
  String get unruh_druck_reihe =>
      'On the left is the sign that was read out. Press the first word in the row that hangs in the cage.';

  @override
  String unruh_druck_seite(int n) {
    return 'Page $n';
  }

  @override
  String get unruh_leute_anselm => 'Anselm’s crew';

  @override
  String get unruh_leute_wilhelmine => 'Wilhelmine’s crew';

  @override
  String get unruh_zusammen => 'All together';

  @override
  String get unruh_zwei_mannschaften => 'Two crews';

  @override
  String get unruh_mannschaften_text =>
      'Two identical cabinets, two crews. Whoever opens theirs first wins.';

  @override
  String get unruh_mischen => 'Shuffle';

  @override
  String unruh_tausche(String name) {
    return 'Who should swap with $name?';
  }

  @override
  String get unruh_tauschen_so => 'Tap two faces to swap them.';

  @override
  String get unruh_steht_vorn => 'at the cabinet';

  @override
  String get unruh_wette_regel =>
      'The same cabinet stands next door. Every compartment you open causes trouble over there.';

  @override
  String unruh_gegen(String name) {
    return 'Against $name';
  }

  @override
  String unruh_gegner_fach(String name, int n, int von) {
    return '$name: $n of $von open!';
  }

  @override
  String unruh_gegner_zu(String name) {
    return '$name: their cabinet has jammed!';
  }

  @override
  String get unruh_noch_nicht_da => 'getting ready';

  @override
  String get unruh_klemmt_kurz => 'jammed';

  @override
  String get unruh_warten_andere =>
      'Yours is shut. Keep your fingers crossed for the others, or perhaps not.';

  @override
  String get unruh_zusehen =>
      'Both crews are full. You are in on the next cabinet.';

  @override
  String get unruh_schneller => 'You were faster!';

  @override
  String get unruh_langsamer => 'The others were faster';

  @override
  String get unruh_beide_zu => 'Both cabinets stay shut';

  @override
  String get unruh_revanche => 'Rematch';

  @override
  String jagd_weiter(String name, int runde) {
    return 'Resume: $name, round $runde';
  }

  @override
  String get reihum_titel => 'One device for everyone';

  @override
  String get reihum_text =>
      'The device goes round the table. Before anything secret it says who gets it and who looks away.';

  @override
  String get reihum_wer => 'Who is at the table?';

  @override
  String get reihum_sitzt =>
      'Enter your names in the order you are sitting. Then the device goes round in a circle.';

  @override
  String get reihum_weiter => 'Carry on';

  @override
  String reihum_dran(String name) {
    return '$name is up next';
  }

  @override
  String get reihum_bauen => 'Your turn to build';

  @override
  String reihum_bauen_text(String name) {
    return '$name looks away and describes from memory. Everyone else builds one face together.';
  }

  @override
  String get reihum_bereit => 'We are ready';

  @override
  String reihum_hinten_text(String name) {
    return '$name won and may go behind the curtain. Everyone else looks away.';
  }

  @override
  String reihum_zeigen_text(String name) {
    return 'Pass the device to $name. Watching is allowed.';
  }

  @override
  String get reihum_zeuge_1 => 'One person alone sees who is on the train.';

  @override
  String get reihum_zeuge_2 =>
      'They pass the device on and describe the face from memory, following a silly rule.';

  @override
  String get reihum_zeuge_3 =>
      'Everyone else rebuilds it together. The closer you get, the more points for everybody.';

  @override
  String get reihum_andere_leute => 'Different people';

  @override
  String get reihum_merken =>
      'Remember the face. Then read your rule aloud and pass the device on.';

  @override
  String get reihum_drei => 'This takes at least three people.';

  @override
  String get geruecht_titel => 'The Rumour';

  @override
  String get geruecht_unter =>
      'Draw, guess and pass it on until none of it is true';

  @override
  String get geruecht_text =>
      'You draw a sentence, the next person guesses it, and the one after that draws whatever came out. In the end The Lantern prints what is left. Two to eight people, on their own phones or all on one.';

  @override
  String get geruecht_hin => 'Pass it on';

  @override
  String get geruecht_marke => 'Drawing and guessing for the group';

  @override
  String get geruecht_zeile =>
      'The countess in the bathtub turns into a penguin on the moon. And tomorrow it is in the paper.';

  @override
  String geruecht_plakat_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Rumours spread $n times',
      one: '1 rumour started',
    );
    return '$_temp0';
  }

  @override
  String get geruecht_1 =>
      'There is a sentence on your sheet. Draw it, but do not write a single word.';

  @override
  String get geruecht_2 =>
      'The sheet moves on. The next person sees only your drawing and sets what is happening in it.';

  @override
  String get geruecht_3 =>
      'Somebody draws the new sentence, and so on. In the end it is all read out.';

  @override
  String get geruecht_punkte =>
      'If a part arrives in one piece, the person who drew it gets a point and so does the person who guessed it.';

  @override
  String geruecht_blatt(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Drawing with $n lines',
      one: 'Drawing with 1 line',
      zero: 'Empty sheet',
    );
    return '$_temp0';
  }

  @override
  String get geruecht_stift_nimm => 'Select picks up the pen';

  @override
  String get geruecht_stift_auf =>
      'Arrows move the pen, select puts it on the paper';

  @override
  String get geruecht_stift_ab => 'Select lifts the pen again';

  @override
  String get geruecht_zeichne => 'Draw this';

  @override
  String get geruecht_rate => 'What is this?';

  @override
  String geruecht_rate_text(String name) {
    return '$name drew this. Set what you see.';
  }

  @override
  String get geruecht_wer => 'Who?';

  @override
  String get geruecht_tut => 'Does what?';

  @override
  String get geruecht_wo => 'Where?';

  @override
  String get geruecht_ab => 'Pass it on';

  @override
  String get geruecht_ab_bild => 'Done drawing';

  @override
  String get geruecht_farben => 'Ink|Red|Blue|Green|Yellow|Brown';

  @override
  String get geruecht_dicken => 'Thin pen|Normal pen|Wide chalk';

  @override
  String get geruecht_zurueck => 'Take back the last line';

  @override
  String get geruecht_neu => 'Fresh sheet';

  @override
  String get geruecht_unterwegs => 'Your sheet is on its way';

  @override
  String geruecht_zettel(int n, int von) {
    return 'Sheet $n of $von';
  }

  @override
  String get geruecht_anfang => 'This is how it started';

  @override
  String geruecht_malte(String name) {
    return '$name drew this';
  }

  @override
  String geruecht_sah(String name) {
    return 'And $name sees';
  }

  @override
  String geruecht_liest(String name) {
    return '$name is reading it out.';
  }

  @override
  String get geruecht_lies => 'Read it out loud and take your time.';

  @override
  String get geruecht_uebrig_0 => 'Not a word of it is true any more.';

  @override
  String get geruecht_uebrig_1 =>
      'One part of it is true. For a rumour that is a lot.';

  @override
  String get geruecht_uebrig_2 =>
      'Almost right. Only one part got lost on the way.';

  @override
  String get geruecht_uebrig_3 =>
      'It all arrived in one piece. That will never make a rumour.';

  @override
  String get geruecht_wahl => 'What goes on the front page?';

  @override
  String get geruecht_wahl_text =>
      'Pick a drawing, just not your own. Every vote is a point.';

  @override
  String get geruecht_drucken => 'Send to print';

  @override
  String get geruecht_extra => 'Special edition';

  @override
  String get geruecht_zeitung => 'This will be in tomorrow\'s paper';

  @override
  String get geruecht_nichts =>
      'Nobody drew anything. The paper stays empty today.';

  @override
  String geruecht_zeichnung(String name) {
    return 'Drawing: $name';
  }

  @override
  String get geruecht_wahrheit => 'Correction:';

  @override
  String geruecht_wahrheit_text(String satz) {
    return 'At first it was said that $satz.';
  }

  @override
  String get geruecht_teilen => 'Send the front page';

  @override
  String get geruecht_naechste => 'The next rumour';

  @override
  String geruecht_heil(int n, int von) {
    return '$n of $von parts arrived in one piece.';
  }

  @override
  String get geruecht_ehre_hand => 'The clearest hand with a pen';

  @override
  String get geruecht_ehre_auge => 'The best eye for other people\'s drawings';

  @override
  String get geruecht_ehre_titel => 'The printer\'s favourite';

  @override
  String get geruecht_mappe => 'Your front pages';

  @override
  String get geruecht_zeit => 'Time to draw';

  @override
  String geruecht_sekunden(int n) {
    return '$n seconds';
  }

  @override
  String get geruecht_ruht_text =>
      'A rumour takes at least two people. As soon as somebody is back, it goes on.';

  @override
  String get geruecht_ein_text =>
      'A single sheet goes through all hands. Before every drawing and every guess it says who gets the device.';

  @override
  String get geruecht_ende => 'That is all anybody knows';

  @override
  String get geruecht_ende_0 =>
      'Hardly a word made it across the table. This is how legends are born.';

  @override
  String get geruecht_ende_1 =>
      'Some of it arrived, and most of it got better.';

  @override
  String get geruecht_ende_2 =>
      'You pay attention and draw clearly. The Lantern is getting worried.';

  @override
  String get geruecht_ende_3 =>
      'Almost all of it is right. As gossips you are useless, as witnesses you are superb.';

  @override
  String get geruecht_ruf_schoen => 'How lovely!';

  @override
  String get geruecht_ruf_hilfe => 'I can\'t draw!';

  @override
  String get geruecht_ruf_nein => 'Oh no!';

  @override
  String get geruecht_ruf_klar => 'That\'s obvious!';

  @override
  String get geruecht_ruf_pferd => 'Is that a horse?';

  @override
  String get unruh_vorlesen => 'Read it aloud';

  @override
  String get unruh_vorlesen_halt => 'Stop reading';

  @override
  String get vorhang_titel => 'Behind the Curtain';

  @override
  String get vorhang_frei => 'Mixed programme';

  @override
  String get vorhang_was => 'What is on tonight?';

  @override
  String get vorhang_text =>
      'Twelve nights at the Needle’s Eye Theatre. Every night something goes missing, and somebody in the house did it. Whoever wins an act looks around behind the curtain.';

  @override
  String vorhang_abend(int n, String titel) {
    return 'Night $n: $titel';
  }

  @override
  String get vorhang_zu => 'not open yet';

  @override
  String get vorhang_schon_richtig => 'You solved this case.';

  @override
  String get vorhang_schon_gespielt => 'You have played this night before.';

  @override
  String get vorhang_zettel_alle => 'Notes found so far';

  @override
  String get vorhang_helfen => 'We shall find out';

  @override
  String get vorhang_verdaechtig => 'Who was it?';

  @override
  String get vorhang_streichen_text =>
      'Tap to rule somebody out. Only you can see it.';

  @override
  String vorhang_streichen(String name) {
    return 'Rule out $name';
  }

  @override
  String vorhang_zurueck(String name) {
    return 'Suspect $name again';
  }

  @override
  String get vorhang_funde => 'What we know';

  @override
  String get vorhang_keine_funde => 'Nobody has been behind the curtain yet.';

  @override
  String get vorhang_nur_du => 'Only you know this.';

  @override
  String vorhang_gezeigt(String name) {
    return 'Found by $name';
  }

  @override
  String get vorhang_du_darfst => 'You may go behind the curtain';

  @override
  String get vorhang_du_darfst_text =>
      'Where would you like to look? At first only you will see what is there.';

  @override
  String vorhang_dort(String name) {
    return '$name is behind the curtain';
  }

  @override
  String get vorhang_dort_text =>
      'We shall soon know if there is anything to tell.';

  @override
  String get vorhang_gefunden => 'This is what you found';

  @override
  String get vorhang_gefunden_text =>
      'Show it to everyone and you get a point. Keep it and you know more than the others.';

  @override
  String get vorhang_zeigen => 'Show everyone';

  @override
  String get vorhang_behalten => 'Keep it to myself';

  @override
  String vorhang_fund_von(String name) {
    return '$name found something';
  }

  @override
  String vorhang_schweigt(String name) {
    return '$name was behind the curtain and is saying nothing.';
  }

  @override
  String get vorhang_verdacht => 'Whom do you suspect?';

  @override
  String vorhang_verdacht_text(int n) {
    return 'Everyone decides alone. A correct answer earns $n points.';
  }

  @override
  String vorhang_war_es(String name) {
    return 'It was $name';
  }

  @override
  String get vorhang_steht => 'Your answer is in';

  @override
  String vorhang_loesung(String name) {
    return 'It was $name!';
  }

  @override
  String vorhang_richtig(String namen) {
    return 'Guessed right: $namen';
  }

  @override
  String get vorhang_niemand => 'Nobody saw that coming.';

  @override
  String vorhang_behielt(String name) {
    return '$name kept this quiet:';
  }

  @override
  String get vorhang_zettel => 'And this note was with it:';

  @override
  String get vorhang_gross => 'tall';

  @override
  String get vorhang_klein => 'short';

  @override
  String get vorhang_links => 'left-handed';

  @override
  String get vorhang_rechts => 'right-handed';

  @override
  String get vorhang_laut => 'hard heels';

  @override
  String get vorhang_quietscht => 'rubber soles';

  @override
  String get vorhang_leise => 'felt soles';

  @override
  String get vorhang_ort_schnuerboden => 'Fly loft';

  @override
  String get vorhang_ort_licht => 'Lights';

  @override
  String get vorhang_ort_loge => 'Box seven';

  @override
  String get vorhang_ort_garderobe => 'Dressing room';

  @override
  String get vorhang_ort_maske => 'Make-up';

  @override
  String get vorhang_ort_souffleur => 'Prompt box';

  @override
  String get vorhang_ort_graben => 'Orchestra pit';

  @override
  String get vorhang_ort_requisite => 'Props';

  @override
  String get vorhang_ort_unterbuehne => 'Under the stage';

  @override
  String get vorhang_ort_kasse => 'Box office';

  @override
  String get vorhang_du_schweigst =>
      'Only you know what you found behind the curtain.';

  @override
  String get start_kasse => 'What shall we play?';

  @override
  String get start_kasse_text =>
      'Say how many you are and how much time you have. Kassandra picks three games.';

  @override
  String get kasse_titel => 'The Box Office';

  @override
  String get kasse_schild => 'TICKETS';

  @override
  String get kasse_wer => 'How many are you?';

  @override
  String get kasse_zeit => 'How much time do you have?';

  @override
  String get kasse_lust => 'What are you in the mood for?';

  @override
  String get kasse_leute_1 => 'on my own';

  @override
  String get kasse_leute_2 => 'two of us';

  @override
  String get kasse_leute_3 => 'three of us';

  @override
  String get kasse_leute_4 => 'four of us';

  @override
  String get kasse_leute_5 => 'five of us';

  @override
  String get kasse_leute_6 => 'six of us';

  @override
  String get kasse_leute_7 => 'seven of us';

  @override
  String get kasse_leute_8 => 'eight of us';

  @override
  String get kasse_leute_9 => 'nine or more';

  @override
  String get kasse_zeit_kurz => 'Ten minutes';

  @override
  String get kasse_zeit_stunde => 'An hour';

  @override
  String get kasse_zeit_abend => 'The whole evening';

  @override
  String get kasse_dauer_kurz => 'from ten minutes';

  @override
  String get kasse_dauer_stunde => 'about an hour';

  @override
  String get kasse_dauer_abend => 'a whole evening';

  @override
  String get kasse_lust_egal => 'Surprise us';

  @override
  String get kasse_lust_knobeln => 'Puzzles';

  @override
  String get kasse_lust_erzaehlen => 'A story';

  @override
  String get kasse_lust_lachen => 'Laughs';

  @override
  String get kasse_lust_schleichen => 'Sneaking';

  @override
  String get kasse_lust_lauschen => 'Listening';

  @override
  String get kasse_womit_eins => 'One device for all';

  @override
  String get kasse_womit_jeder => 'Everyone on their own';

  @override
  String get kasse_turnier =>
      'Take turns at the cabinet, and every round counts.';

  @override
  String get kasse_andere => 'Other tickets';

  @override
  String get kasse_einlass => 'Admit';

  @override
  String get kasse_spruch_hallo =>
      'Good evening! Tell me three things and I’ll find your tickets.';

  @override
  String get kasse_spruch_allein =>
      'A single seat? Best one in the house. Nobody rustles.';

  @override
  String get kasse_spruch_zwei => 'Two seats side by side. I won’t ask.';

  @override
  String get kasse_spruch_drei =>
      'Three of you. One is always wrong, so nobody will notice.';

  @override
  String get kasse_spruch_vier =>
      'A lovely party. Please don’t all accuse someone at once.';

  @override
  String get kasse_spruch_sechs =>
      'That many? Then I’d better tear these one at a time.';

  @override
  String get kasse_spruch_acht => 'Eight! I’ll warn the cloakroom.';

  @override
  String get kasse_spruch_viele =>
      'Nine or more. I’ll fetch the folding chairs.';

  @override
  String get kasse_spruch_jeder =>
      'Everyone with their own phone. Silent in the auditorium, please.';

  @override
  String get kasse_spruch_eins =>
      'One device for all. If it isn’t your turn, admire the ceiling.';

  @override
  String get kasse_spruch_kurz =>
      'Ten minutes. Hardly worth taking your coat off.';

  @override
  String get kasse_spruch_stunde =>
      'An hour. Exactly how long my cocoa stays warm.';

  @override
  String get kasse_spruch_abend =>
      'The whole evening! Then I won’t even switch off the foyer lights.';

  @override
  String get kasse_spruch_egal =>
      'I already know which one you’ll take. Nobody ever believes me.';

  @override
  String get kasse_spruch_knobeln =>
      'Puzzles, then. I’d like the pencil back afterwards.';

  @override
  String get kasse_spruch_erzaehlen =>
      'A story. Get comfortable, it will be a late one.';

  @override
  String get kasse_spruch_lachen =>
      'Laughing is allowed from row three. The critics sit in front.';

  @override
  String get kasse_spruch_schleichen =>
      'Sneaking, is it? Then I never saw you.';

  @override
  String get kasse_spruch_lauschen =>
      'For listening in, the seats by the wall are best.';

  @override
  String get kasse_spruch_neu1 => 'Not quite right? I have more in the drawer.';

  @override
  String get kasse_spruch_neu2 =>
      'I’d have taken those myself. But here you are.';

  @override
  String get kasse_bunt_reihum =>
      'Philomena Samt announces, and the device goes round.';

  @override
  String get kasse_dose => 'The Biscuit Tin';

  @override
  String kasse_dose_text(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n stubs, not one thrown away. Tap any of them to go straight back in.',
      one: 'One stub so far. Tap it to go straight back in.',
    );
    return '$_temp0';
  }

  @override
  String get kasse_zusammen =>
      'You investigate together, and the game plays the guests.';

  @override
  String abend_personen_dazu(int n) {
    return 'Plus one person to investigate. That makes $n of you.';
  }

  @override
  String get kasse_nochmal => 'Play again';

  @override
  String get kasse_spruch_wieder =>
      'There you are again! Your stub is in the biscuit tin, with all the others.';

  @override
  String get kino_kurbel => 'Crank';

  @override
  String get kino_saal => 'House';

  @override
  String get kino_klavier => 'Piano';

  @override
  String kino_hinweis_taste(String taste) {
    return 'Press $taste when the note reaches the bottom.';
  }

  @override
  String get kino_hinweis_tipp =>
      'Tap the key when the note reaches the bottom.';

  @override
  String get kino_pause => 'Paused';

  @override
  String get kino_waehle => 'Which sheet fits?';

  @override
  String get kino_anspielen => 'Try a few bars';

  @override
  String get kino_weiterspielen => 'Play on';

  @override
  String get kino_gehen => 'Close the piano';

  @override
  String get kino_naechster => 'Next';

  @override
  String get kino_ueberspringen => 'Skip';

  @override
  String get kino_tisch_wo => 'Where is something missing?';

  @override
  String get kino_tisch_wo_text =>
      'Go through the strip. Somewhere a movement is over before it is over. Pick the first frame after the cut.';

  @override
  String get kino_tisch_was => 'What belongs in the gap?';

  @override
  String get kino_tisch_was_text =>
      'Three pieces lie in the biscuit tin. Only one closes the gap without anyone jumping.';

  @override
  String kino_tisch_da(String buchstabe) {
    return 'There is a $buchstabe in the corner';
  }

  @override
  String get kino_tisch_da_text =>
      'Scratched into the film with a needle. Unless you stop the picture, all you see is a flicker.';

  @override
  String get kino_tisch_los => 'Run it';

  @override
  String get kino_tisch_hier => 'Something is missing here';

  @override
  String get kino_schnitt_nein =>
      'No, it runs smoothly here. Watch the arms, the legs and the distances.';

  @override
  String get kino_schnitt_anfang =>
      'Before the first frame there is only the title.';

  @override
  String get kino_stueck_nein =>
      'That jumps. This piece belongs somewhere else.';

  @override
  String kino_bild(int n) {
    return 'Frame $n';
  }

  @override
  String get kino_stueck => 'A piece of film';

  @override
  String get kino_ort => 'Mondschein Picture House, Vienna 1928';

  @override
  String get kino_titel => 'Crank and Keys';

  @override
  String get kino_vorwort =>
      'The film is silent. You are the piano. Everything on the screen runs, creeps and soars exactly as fast as you play, and when you stop, time stands still. Only one thing does not add up: a few frames are missing from every reel. Somebody cut them out.';

  @override
  String get kino_beginnen => 'To the piano';

  @override
  String kino_abend_weiter(String titel) {
    return 'Continue: $titel';
  }

  @override
  String get kino_wieder => 'Once more from the start';

  @override
  String kino_abend(int n) {
    return 'Evening $n';
  }

  @override
  String kino_abend_zu(int n) {
    return 'Evening $n, not showing yet';
  }

  @override
  String get kino_ans_klavier => 'To the piano';

  @override
  String get kino_an_tisch => 'To the light table';

  @override
  String get kino_gute_nacht => 'Good night';

  @override
  String get kino_nochmal => 'Play it again';

  @override
  String kino_sterne(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n stars',
      one: 'One star',
      zero: 'No star',
    );
    return '$_temp0';
  }

  @override
  String get kino_urteil_falsch =>
      'The house laughed. It was not that kind of scene.';

  @override
  String get kino_urteil_gross => 'You could have heard a pin drop.';

  @override
  String get kino_urteil_gut => 'The house was with you all the way.';

  @override
  String get kino_urteil_schief =>
      'Nicely played, but it was the wrong sort of sheet.';

  @override
  String get kino_urteil_holprig =>
      'The crank turned hard, and so did the film.';

  @override
  String get kino_finger => 'Your fingers';

  @override
  String get kino_stufe_1 => 'Two keys';

  @override
  String get kino_stufe_1_text =>
      'Left and right, the accompaniment plays itself.';

  @override
  String get kino_stufe_2 => 'Four keys';

  @override
  String get kino_stufe_2_text => 'For everyone who can keep a beat.';

  @override
  String get kino_stufe_3 => 'Virtuoso';

  @override
  String get kino_stufe_3_text =>
      'Four keys and every note of the tune, even the fast ones.';

  @override
  String get kino_geduld => 'Patient house';

  @override
  String get kino_geduld_text =>
      'The film waits as long as you like and never burns.';

  @override
  String get kino_walze => 'Player piano';

  @override
  String get kino_walze_text =>
      'The piano plays by itself. You choose the sheets and watch.';

  @override
  String get kino_schrank => 'Film cabinet';

  @override
  String get kino_schrank_zu =>
      'After the first evening, every scene you have played is kept here.';

  @override
  String get kino_schrank_text =>
      'Every scene once more. Even with the wrong sheet, if you want to see what happens.';

  @override
  String get kino_unter => 'Vienna, 1928. The film runs as fast as you play.';

  @override
  String get kino_marke => 'Twelve nights at the silent cinema';

  @override
  String get kino_alle => 'All evenings';

  @override
  String kino_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n evenings played',
      one: 'One evening played',
    );
    return '$_temp0';
  }

  @override
  String get kino_reste => 'Film of Leftovers';

  @override
  String get kino_reste_text =>
      'Something always lands on the floor when you splice. Every day Mr. Kratochwil glues together three pieces that do not belong together, and writes new title cards.';

  @override
  String get kino_reste_zu =>
      'Something always lands on the floor when you splice. After the first evening there will be enough for a whole film.';

  @override
  String get kino_reste_heute => 'Today only';

  @override
  String get kino_reste_los => 'Roll the film';

  @override
  String get kino_reste_noch => 'Other leftovers';

  @override
  String get abzeichen_klavier => 'The New Piano';

  @override
  String get abzeichen_klavier_text =>
      'Play for your first evening at the Mondschein Picture House.';

  @override
  String get abzeichen_buchstaben => 'Twelve Letters';

  @override
  String get abzeichen_buchstaben_text =>
      'Find out who really made \"The Nightingale\".';

  @override
  String get abzeichen_lichtspiel => 'You Could Hear a Pin Drop';

  @override
  String get abzeichen_lichtspiel_text =>
      'Play all twelve evenings with three stars.';

  @override
  String get abzeichen_reste => 'Leftovers for Dinner';

  @override
  String get abzeichen_reste_text =>
      'Play the piano for twenty-five films of leftovers.';

  @override
  String get hotel_titel => 'Hotel Peculiar';

  @override
  String get hotel_unter =>
      'The night porter knows a strange story about every room. Question him: he only ever answers yes or no.';

  @override
  String get hotel_zeile =>
      'Mrs. Findeisen had three pillows sent up every evening and slept on none of them. Why? The night porter knows, and he only says yes or no.';

  @override
  String get hotel_marke => 'On your own or with everyone at the table';

  @override
  String get hotel_hin => 'To the front desk';

  @override
  String get hotel_in_runde => 'As a group';

  @override
  String hotel_plakat_stand(int n) {
    return '$n/49 rooms';
  }

  @override
  String get hotel_gruss =>
      'Good evening. Leise is the name, I am the night porter here. At three in the morning there is time for stories. You may ask me anything I can answer with yes or no.';

  @override
  String get hotel_wieder => 'There you are again. I have kept a key for you.';

  @override
  String get hotel_alle =>
      'You know every room in the house now. And me as well.';

  @override
  String get hotel_stock_1 => 'First floor';

  @override
  String get hotel_stock_2 => 'Second floor';

  @override
  String get hotel_stock_3 => 'Third floor';

  @override
  String get hotel_stock_4 => 'Fourth floor';

  @override
  String hotel_zimmer(int n) {
    return 'Room $n';
  }

  @override
  String get hotel_erster => 'Take the first key';

  @override
  String hotel_weiter(int n) {
    return 'Go on with room $n';
  }

  @override
  String get hotel_letzter => 'The key without a room';

  @override
  String get hotel_letzter_zu =>
      'That one? The carpenter put up one hook too many.';

  @override
  String get hotel_tee => 'A cup of tea with Mr. Leise';

  @override
  String hotel_tee_zu(int n) {
    return 'Tea with Mr. Leise, $n more to go';
  }

  @override
  String get hotel_tee_weiter => 'And then?';

  @override
  String get hotel_tee_ende => 'Good night, Mr. Leise';

  @override
  String get hotel_ja => 'Yes';

  @override
  String get hotel_nein => 'No';

  @override
  String get hotel_egal => 'Makes no difference';

  @override
  String get hotel_egal_kurz => 'Neither';

  @override
  String get hotel_buch => 'Guest book';

  @override
  String get hotel_buch_leer => 'Still blank';

  @override
  String hotel_notiert(String was) {
    return 'Now in the guest book: $was';
  }

  @override
  String get hotel_nochmal => 'Tell me again';

  @override
  String get hotel_ich_weiss => 'I know!';

  @override
  String get hotel_wink => 'Hint for one star';

  @override
  String get hotel_winke_aus => 'No more hints';

  @override
  String get hotel_nun => 'Well? What was going on?';

  @override
  String get hotel_sagen => 'That is it!';

  @override
  String get hotel_noch_fragen => 'Ask something else';

  @override
  String hotel_frei(int n) {
    return '$n more questions for full stars';
  }

  @override
  String get hotel_frei_1 => 'One more question for full stars';

  @override
  String get hotel_frei_0 => 'The next question costs a star';

  @override
  String hotel_gefragt(int n) {
    return '$n questions asked';
  }

  @override
  String get hotel_gefragt_1 => 'One question asked';

  @override
  String get hotel_fehlt => 'Something is still missing here';

  @override
  String get hotel_neu => 'new';

  @override
  String get hotel_so_wars => 'How it was';

  @override
  String hotel_naechstes(int n) {
    return 'Next key: $n';
  }

  @override
  String get hotel_brett => 'To the key board';

  @override
  String get hotel_wieder_fragen => 'Question him again';

  @override
  String get hotel_runde_unter =>
      'One of you is the night porter and knows the answer. Everyone else asks.';

  @override
  String get hotel_runde_1 =>
      'Whoever holds the device is the night porter, reads the riddle aloud, and is the only one to see the answer.';

  @override
  String get hotel_runde_2 =>
      'Everyone else asks whatever they like. The porter only says yes, no or “makes no difference”, and taps along.';

  @override
  String get hotel_runde_3 =>
      'Whoever is first to tell the whole story gets the device and the next key.';

  @override
  String get hotel_runde_auto =>
      'Works in the car, too, and with any number of people.';

  @override
  String get hotel_drei => 'Which key shall it be?';

  @override
  String get hotel_drei_text =>
      'From now on only the night porter looks at the device.';

  @override
  String get hotel_andere => 'Other keys';

  @override
  String get hotel_vorlesen => 'Read this out loud';

  @override
  String get hotel_aufloesung => 'The answer, for your eyes only';

  @override
  String get hotel_abhaken => 'Tick what they have found out';

  @override
  String get hotel_wink_vor => 'Read out a hint';

  @override
  String get hotel_geloest_knopf => 'Solved!';

  @override
  String get hotel_aufgeben => 'Give the answer';

  @override
  String hotel_runde_geschafft(int n) {
    return 'Solved with $n questions';
  }

  @override
  String hotel_runde_verraten(int n) {
    return 'Told after $n questions';
  }

  @override
  String get hotel_urteil_1 => 'Wide awake! Mr. Leise tips his cap.';

  @override
  String get hotel_urteil_2 => 'Well asked. The door opens.';

  @override
  String get hotel_urteil_3 => 'It took a while, but the night is long.';

  @override
  String get hotel_urteil_4 => 'This time Mr. Leise keeps the key.';

  @override
  String get hotel_vorlesen_loesung => 'Now read everyone what really happened';

  @override
  String get hotel_naechster_portier => 'Next night porter';

  @override
  String get hotel_heute => 'Told tonight';

  @override
  String get hotel_bild =>
      'Behind the desk stands a small night porter with a moustache and a cap, the key board behind him.';

  @override
  String get hotel_glocke => 'Ring the bell';

  @override
  String get hotel_glocke_1 => 'I am standing right in front of you.';

  @override
  String get hotel_glocke_2 => 'Quietly, please. The house is asleep.';

  @override
  String get hotel_glocke_3 => 'The bell is for emergencies. And for children.';

  @override
  String get hotel_glocke_4 =>
      'Now the cat is awake. She will hold it against you.';

  @override
  String get gesucht_titel => 'Wanted!';

  @override
  String get gesucht_unter =>
      'One person cannot see what is on their forehead. Everybody else can.';

  @override
  String get gesucht_1 => 'Phone to your forehead, screen facing the others.';

  @override
  String get gesucht_2 =>
      'Your gang describes what it says. Without using the word itself.';

  @override
  String get gesucht_3 => 'Got it? Nod. Too hard? Tip your head back.';

  @override
  String get gesucht_1_pc => 'One person sits with their back to the screen.';

  @override
  String get gesucht_3_pc => 'Got it? Right arrow. Too hard? Left arrow.';

  @override
  String get gesucht_faecher => 'Which drawers are in?';

  @override
  String get gesucht_alle => 'All of them';

  @override
  String get gesucht_keine => 'At least one drawer has to be open.';

  @override
  String get gesucht_banden => 'How many gangs?';

  @override
  String get gesucht_banden_eine => 'All together';

  @override
  String gesucht_banden_n(int n) {
    return '$n gangs';
  }

  @override
  String get gesucht_banden_text =>
      'Split up however you like. Tap a gang to give it another name.';

  @override
  String get gesucht_banden_text_eine =>
      'One gang against its own best score. Two people are enough.';

  @override
  String get gesucht_zeit => 'Time per round';

  @override
  String get gesucht_runden => 'Rounds per gang';

  @override
  String get gesucht_auftraege => 'Special orders';

  @override
  String get gesucht_auftraege_text =>
      'Some rounds come with one. Accept it, and every hit counts double.';

  @override
  String get gesucht_los => 'Pin them up';

  @override
  String gesucht_best(int n) {
    return 'Best so far: $n';
  }

  @override
  String get gesucht_neu => 'Never opened';

  @override
  String get gesucht_art_erklaeren => 'Describe';

  @override
  String get gesucht_art_vormachen => 'Act it out, no talking';

  @override
  String get gesucht_art_geraeusche => 'Sounds only';

  @override
  String get gesucht_art_mienen => 'Faces only';

  @override
  String gesucht_dran(String bande) {
    return '$bande, your turn';
  }

  @override
  String get gesucht_dran_alle => 'Your turn';

  @override
  String get gesucht_dran_text =>
      'Whose forehead is free? Pick a drawer together.';

  @override
  String gesucht_runde(int n, int von) {
    return 'Round $n of $von';
  }

  @override
  String get gesucht_schublade => 'Your drawer';

  @override
  String get gesucht_auftrag => 'Special order';

  @override
  String get gesucht_auftrag_an => 'Accepted. Every hit counts double.';

  @override
  String get gesucht_auftrag_aus => 'Tap to accept: every hit counts double.';

  @override
  String get gesucht_auftrag_stumm =>
      'Not here. There is no talking in this drawer.';

  @override
  String get gesucht_start => 'I am ready';

  @override
  String get gesucht_anlegen => 'Phone to your forehead';

  @override
  String get gesucht_anlegen_text =>
      'It starts as soon as the phone is upright and still.';

  @override
  String get gesucht_ohne => 'Tap instead';

  @override
  String get gesucht_wegsehen => 'Look away!';

  @override
  String get gesucht_richtig => 'Got it!';

  @override
  String get gesucht_weiter => 'Skip';

  @override
  String get gesucht_zeitum => 'Time!';

  @override
  String gesucht_punkte(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n points',
      one: '$n point',
    );
    return '$_temp0';
  }

  @override
  String gesucht_treffer(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n hits',
      one: 'One hit',
      zero: 'No hits',
    );
    return '$_temp0';
  }

  @override
  String get gesucht_note_0 => 'Vanished without a trace. It happens.';

  @override
  String get gesucht_note_1 => 'A first hot lead.';

  @override
  String get gesucht_note_2 => 'Caught in the act.';

  @override
  String get gesucht_note_3 => 'The station rarely sees work like this.';

  @override
  String get gesucht_note_4 => 'The whole station is on its feet, clapping.';

  @override
  String get gesucht_neubest => 'A new record for this drawer!';

  @override
  String get gesucht_pruefen => 'All correct? Tap anything that was not.';

  @override
  String get gesucht_nichts =>
      'Not a single word. That was a very quiet round.';

  @override
  String get gesucht_eintragen => 'Into the records';

  @override
  String get gesucht_stand => 'Standings';

  @override
  String get gesucht_pause => 'Short break';

  @override
  String get gesucht_pause_text =>
      'The clock has stopped. Nobody peeks at the word!';

  @override
  String get gesucht_weiterspielen => 'Carry on';

  @override
  String get gesucht_runde_aus => 'End the round';

  @override
  String get gesucht_ende => 'Pinned up!';

  @override
  String get gesucht_ende_text =>
      'The new poster is up. Tap it to enlarge it and send it on.';

  @override
  String get gesucht_nochmal => 'Another game';

  @override
  String get gesucht_steckbrief => 'Wanted';

  @override
  String gesucht_wegen(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'for $n hits in one evening',
      one: 'for a single hit',
      zero: 'for being suspiciously unsuspicious',
    );
    return '$_temp0';
  }

  @override
  String gesucht_und(String a, String b) {
    return '$a and $b';
  }

  @override
  String get gesucht_alle_wir => 'The Whole Gang';

  @override
  String gesucht_spezialitaet(String fach) {
    return 'Speciality: $fach';
  }

  @override
  String gesucht_zuletzt(String wo) {
    return 'Last seen: $wo';
  }

  @override
  String get gesucht_belohnung => 'Reward';

  @override
  String get gesucht_stempel => 'At large';

  @override
  String get gesucht_teilen => 'Send the poster';

  @override
  String get gesucht_bande_0 => 'Door Knockers';

  @override
  String get gesucht_bande_1 => 'Light Fingers';

  @override
  String get gesucht_bande_2 => 'Tiptoers';

  @override
  String get gesucht_bande_3 => 'Bloodhounds';

  @override
  String get gesucht_bande_4 => 'Chatterboxes';

  @override
  String get gesucht_bande_5 => 'Night Owls';

  @override
  String get gesucht_bande_6 => 'Sly Foxes';

  @override
  String get gesucht_bande_7 => 'Gigglers';

  @override
  String get gesucht_umstellen => 'Change the setup';

  @override
  String get gesucht_zeile =>
      'Phone to your forehead while everybody else waves their arms. Nod if you got it, tip your head back to skip.';

  @override
  String get gesucht_marke => 'Two people or more, one device';

  @override
  String gesucht_plakat_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n posters are up already',
      one: 'One poster is up already',
    );
    return '$_temp0';
  }

  @override
  String get schach_frage => 'A game of chess?';

  @override
  String get schach_frage_weiter => 'Shall we finish our game?';

  @override
  String get schach_frage_heft => 'May I see the chess corner?';

  @override
  String get schach_ecke => 'The Chess Corner';

  @override
  String schach_nummer(int n, int alle) {
    return 'Number $n of $alle';
  }

  @override
  String schach_matt_in(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'White to move and mate in $n.',
      one: 'White to move and mate at once.',
    );
    return '$_temp0';
  }

  @override
  String get schach_naechste => 'Next puzzle';

  @override
  String get schach_noch => 'Another game';

  @override
  String get schach_rat => 'Ask for advice';

  @override
  String get schach_zurueck => 'Take back move';

  @override
  String get schach_figuren => 'How the pieces move';

  @override
  String get schach_aufgeben => 'Resign';

  @override
  String get schach_aufstehen => 'Stand up';

  @override
  String get schach_stehen_lassen => 'Continue later';

  @override
  String schach_dran(String farbe) {
    String _temp0 = intl.Intl.selectLogic(farbe, {
      'weiss': 'Your move, with the light pieces.',
      'other': 'Your move, with the dark pieces.',
    });
    return '$_temp0';
  }

  @override
  String schach_denkt(String name) {
    return '$name is thinking.';
  }

  @override
  String get schach_im_schach => 'Check! Get your king to safety.';

  @override
  String get schach_matt_gewonnen => 'Checkmate. You win.';

  @override
  String schach_matt_verloren(String name) {
    return 'Checkmate. $name wins.';
  }

  @override
  String get schach_patt => 'Stalemate. There is no move left, so nobody wins.';

  @override
  String get schach_zuwenig => 'A draw. Nobody can mate with so few pieces.';

  @override
  String get schach_dreimal =>
      'A draw. The same position has been on the board three times.';

  @override
  String get schach_lange =>
      'A draw. Nothing has been captured for fifty moves.';

  @override
  String get schach_abgebrochen => 'This game is over.';

  @override
  String schach_bilanz(int siege, int niederlagen, int remis) {
    return 'Won $siege, lost $niederlagen, drawn $remis';
  }

  @override
  String get schach_verwandeln => 'What shall the pawn become?';

  @override
  String get schach_brett => 'Chessboard';

  @override
  String schach_stein(String figur, String farbe, String feld) {
    String _temp0 = intl.Intl.selectLogic(figur, {
      'bauer': 'Pawn',
      'springer': 'Knight',
      'laeufer': 'Bishop',
      'turm': 'Rook',
      'dame': 'Queen',
      'other': 'King',
    });
    String _temp1 = intl.Intl.selectLogic(farbe, {
      'weiss': 'light',
      'other': 'dark',
    });
    return '$_temp0, $_temp1, $feld';
  }

  @override
  String get schach_sonderregeln =>
      'Castling: if king and rook are still on their starting squares, the king may move two squares towards the rook. The rook then jumps over him. There must be nothing between the two. A pawn that reaches the last row becomes another piece. If a pawn moves two squares past an enemy pawn, that pawn may capture it on the very next move. It then acts as if the other had only gone one square.';

  @override
  String get kanal_leine => 'A line on the railing';

  @override
  String get kanal_angeln => 'Fish';

  @override
  String get kanal_hinunter => 'Lower the magnet';

  @override
  String get kanal_laterne => 'The twenty-third lamp';

  @override
  String get kanal_titel => 'Magnet fishing';

  @override
  String get kanal_auftrag =>
      'Pull out whatever is down there. The heavier it is, the slower you go.';

  @override
  String get kanal_fang => 'Your catch';

  @override
  String get kanal_fehlt_jemandem =>
      'Somebody is surely missing this. It is in your bag.';

  @override
  String kanal_schrott(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pieces of scrap',
      one: 'One piece of scrap',
    );
    return '$_temp0';
  }

  @override
  String kanal_schrott_laterne(int n, int alle) {
    return 'Scrap for the lamp: $n of $alle';
  }

  @override
  String get kanal_post => 'A letter from the fishing club';

  @override
  String get kanal_aufmachen => 'Open it';

  @override
  String get kanal_sammlung => 'From the canal';

  @override
  String get kanal_noch_unten => 'That is still down there.';

  @override
  String kanal_zurueckgegeben(String name) {
    return 'Returned to $name.';
  }

  @override
  String get kanal_tipp =>
      'Three lines hang from the railing down by the canal. Tap a find to look at it again.';

  @override
  String get pass_titel => 'Stowaways';

  @override
  String get pass_unter =>
      'There are guests without tickets at the captain’s table. Whoever lies gives themselves away.';

  @override
  String get pass_zum_hafen => 'To the harbour';

  @override
  String get pass_erste => 'The first crossing';

  @override
  String get pass_neue => 'New crossing';

  @override
  String pass_weiterfahren(int tag, String route) {
    return 'Sail on: $route, evening $tag';
  }

  @override
  String get pass_willkommen =>
      'Welcome aboard the Kormoran. From today you are my purser, and at dinner there are more people at the table than on my list.';

  @override
  String get pass_wieder_da =>
      'There you are again. The Kormoran has steam up, and Fiete has made soup.';

  @override
  String get pass_neue_seite =>
      'There is a new page in my logbook. Do read it. I shall look at the water meanwhile.';

  @override
  String get pass_kapitaenstisch => 'The captain’s table';

  @override
  String get pass_schiff => 'Steamship Kormoran';

  @override
  String get pass_tagestisch => 'Table of the day';

  @override
  String get pass_tagestisch_text =>
      'The same table for everyone today. Three stars with no mistakes and no advice.';

  @override
  String get pass_tagestisch_fertig =>
      'Solved for today. The table is laid afresh tomorrow.';

  @override
  String get pass_einzeln => 'A single table';

  @override
  String get pass_einzeln_text =>
      'One evening without a crossing, from small to captain’s dinner.';

  @override
  String get pass_einzeln_unter =>
      'Every table is freshly drawn and can always be solved.';

  @override
  String get pass_tisch_klein => 'Six at the table';

  @override
  String get pass_tisch_mittel => 'Eight at the table';

  @override
  String get pass_tisch_gross => 'Ten at the table';

  @override
  String get pass_tisch_dinner => 'Captain’s dinner';

  @override
  String get pass_groesse_klein => 'One person has no ticket. Five minutes.';

  @override
  String get pass_groesse_mittel =>
      'Two have no ticket, and someone is playing another person’s job.';

  @override
  String get pass_groesse_gross =>
      'Three have no ticket. Sometimes the ship rolls, too.';

  @override
  String get pass_groesse_dinner =>
      'Twelve seats, four without a ticket, one of them a big name.';

  @override
  String get pass_noch_ein_tisch => 'Another table';

  @override
  String get pass_nochmal => 'Try again';

  @override
  String get pass_kartei => 'Passenger file';

  @override
  String pass_kartei_stand(int da, int alle) {
    return '$da of $alle people without a ticket found';
  }

  @override
  String get pass_kartei_leer => 'Not found yet';

  @override
  String get pass_kartei_grund => 'Why no ticket?';

  @override
  String get pass_kartei_karte => 'The postcard';

  @override
  String get pass_stempel_nach => 'Paid later';

  @override
  String get pass_stempel_mit => 'Valid';

  @override
  String get pass_stempel_ohne => 'No ticket';

  @override
  String get pass_logbuch => 'Logbook';

  @override
  String pass_logbuch_stand(int da, int alle) {
    return '$da of $alle pages. Every completed crossing brings a new one.';
  }

  @override
  String get pass_logbuch_text =>
      'Captain Mewes does not write much. But she writes everything down.';

  @override
  String get pass_logbuch_lesen => 'New page in the logbook';

  @override
  String get pass_ungelesen => 'Not read yet';

  @override
  String pass_seite(int n, int alle) {
    return 'Page $n of $alle';
  }

  @override
  String pass_seite_zu(int n) {
    return 'Page $n';
  }

  @override
  String get pass_seite_zu_text => 'After the next completed crossing';

  @override
  String get pass_umblaettern => 'Turn the page';

  @override
  String get pass_wohin => 'Where shall we go?';

  @override
  String get pass_alte_endet =>
      'If you cast off, the crossing you have started is over.';

  @override
  String get pass_ablegen => 'Cast off';

  @override
  String pass_route_zu(String route) {
    return 'Complete “$route” first';
  }

  @override
  String pass_wind(int n) {
    return 'Force $n';
  }

  @override
  String get pass_windstille => 'Calm';

  @override
  String get pass_windstille_text => 'Only the usual rules apply.';

  @override
  String get pass_wind_mehr => 'More wind';

  @override
  String get pass_wind_weniger => 'Less wind';

  @override
  String pass_tag(int n, int alle) {
    return 'Evening $n of $alle';
  }

  @override
  String get pass_karte_text =>
      'Choose where we stop today. You can also see what the weather will be in the evening.';

  @override
  String get pass_kurs => 'Set course';

  @override
  String pass_wetter_abends(String wetter) {
    return 'This evening: $wetter';
  }

  @override
  String get pass_mannschaft => 'Your crew';

  @override
  String pass_kojen_frei(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n berths are free. Anyone caught without a ticket may sign on.',
      one: 'One berth is free. Anyone caught without a ticket may sign on.',
    );
    return '$_temp0';
  }

  @override
  String get pass_sachen => 'In your kitbag';

  @override
  String get pass_sack_voll => 'Your kitbag is full.';

  @override
  String pass_knoepfe(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n brass buttons',
      one: '1 brass button',
    );
    return '$_temp0';
  }

  @override
  String pass_geduld(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'The captain has patience for $n more mistakes',
      one: 'The captain has patience for 1 more mistake',
    );
    return '$_temp0';
  }

  @override
  String get pass_gekauft => 'Bought';

  @override
  String get pass_blumen => 'The captain gains one more bit of patience.';

  @override
  String get pass_kombuese_text =>
      'Do sit down. Nobody asks for tickets down here. Fiete only asks who is peeling the potatoes.';

  @override
  String get pass_schaelen => 'Peel potatoes';

  @override
  String get pass_schaelen_text =>
      'The captain sees it and is pleased: one more bit of patience.';

  @override
  String get pass_schaelen_danach =>
      'Two buckets, and only one plaster. I have hired worse.';

  @override
  String get pass_schlafen => 'Let the crew sleep in';

  @override
  String get pass_schlafen_text =>
      'Afterwards everyone can use their talent again at once.';

  @override
  String get pass_schlafen_danach =>
      'Not a sound from the berths until noon. Now they are all fit for use again.';

  @override
  String get pass_suppe => 'Serve the soup';

  @override
  String get pass_suppe_text => 'The guests tip you: three buttons.';

  @override
  String get pass_suppe_danach =>
      'All gone, even the staff pot. Here are your buttons.';

  @override
  String pass_insel_danach(String sache) {
    return 'In your kitbag now: $sache.';
  }

  @override
  String get pass_kaffee_text =>
      'Five people at the cake table, and one has no ticket. You may ask once. Get it right and you earn five buttons.';

  @override
  String get pass_kaffee_los => 'Take a seat';

  @override
  String get pass_kaffee_gut =>
      'You asked the right person. There are five buttons on the saucer, and a slice of cake as well.';

  @override
  String get pass_kaffee_schlecht =>
      'You asked the wrong person. There is still cake, only without buttons.';

  @override
  String get pass_post_knoepfe => 'Four buttons in the envelope';

  @override
  String get pass_post_danach =>
      'You pocket it all and pin the card above your berth.';

  @override
  String get pass_zu_tisch => 'To dinner';

  @override
  String get pass_weiter => 'Continue';

  @override
  String get pass_und => 'and';

  @override
  String pass_vorspann(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'There are $n people at the table tonight.',
    );
    return '$_temp0';
  }

  @override
  String get pass_grundregel =>
      'Anyone with a ticket tells the truth. Tap people and listen to them. If you suspect someone, ask for their ticket.';

  @override
  String get pass_anfang => 'Tap someone and listen. And do smile.';

  @override
  String get pass_weiter_tippen =>
      'Keep listening. Sooner or later, two stories will not match.';

  @override
  String get pass_ohne_am_tisch => 'Without a ticket at this table:';

  @override
  String get pass_noch_ohne => 'no ticket';

  @override
  String get pass_noch_nicht_gehoert =>
      'You have not spoken to this person yet.';

  @override
  String get pass_stumm_noch => 'not heard yet';

  @override
  String get pass_mit => 'has a ticket';

  @override
  String get pass_ohne => 'has no ticket';

  @override
  String get pass_fraglich => 'doubtful';

  @override
  String pass_du_glaubst(String was) {
    return 'your mark: $was';
  }

  @override
  String get pass_passt_nicht => 'does not fit your marks';

  @override
  String get pass_streit => 'This does not fit your marks.';

  @override
  String pass_heiser(String name) {
    return '$name has lost their voice today and only gives a friendly wave.';
  }

  @override
  String pass_vielleicht(String name) {
    return 'perhaps $name';
  }

  @override
  String pass_leute_zeigen(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Point at $n people',
      one: 'Point at someone',
    );
    return '$_temp0';
  }

  @override
  String pass_zeige(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Tap $n more people.',
      one: 'Tap the person.',
    );
    return '$_temp0';
  }

  @override
  String get pass_doch_nicht => 'Never mind';

  @override
  String get pass_regel_zeigen => 'What this job does';

  @override
  String get pass_notizblock => 'Notepad';

  @override
  String get pass_notizblock_leer =>
      'Still empty. Later you can read here who said what.';

  @override
  String get pass_zeichen_mit => 'Has a ticket';

  @override
  String get pass_zeichen_fraglich => 'Doubtful';

  @override
  String get pass_zeichen_ohne => 'Has no ticket';

  @override
  String get pass_karte_bitte => 'Tickets, please!';

  @override
  String pass_karte_von(String name) {
    return '$name, your ticket, please!';
  }

  @override
  String get pass_mit_titel => 'A valid ticket';

  @override
  String get pass_ohne_titel => 'No ticket!';

  @override
  String get pass_geschuetzt =>
      'That was wrong. But one of your crew saved it with a joke, and I laughed.';

  @override
  String get pass_ruht => 'Still resting.';

  @override
  String get pass_zu_dunkel =>
      'There is not enough light for another chat. You will have to manage with what you know.';

  @override
  String pass_licht(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Light for $n chats',
      one: 'Light for 1 chat',
      zero: 'No light left',
    );
    return '$_temp0';
  }

  @override
  String get pass_rat => 'The captain’s advice';

  @override
  String pass_rat_preis(int n) {
    return 'The captain’s advice for $n buttons';
  }

  @override
  String pass_rat_zu_teuer(int n) {
    return 'My advice costs $n buttons. I do not hear that many jingling.';
  }

  @override
  String get pass_rat_mehr =>
      'What you know so far does not settle anything. Do listen to someone else first.';

  @override
  String get pass_rat_nichts =>
      'The statements give away no more than that. Now it is up to your nose.';

  @override
  String get pass_rat_allen => 'all of them together';

  @override
  String pass_rat_aus(String namen, int n) {
    return 'Listen again to what came from $namen.';
  }

  @override
  String pass_rat_ohne(String name) {
    return 'Then $name cannot possibly have a ticket.';
  }

  @override
  String pass_rat_mit(String name) {
    return 'Then $name definitely has a ticket.';
  }

  @override
  String pass_notiz_tasche_mit(String name) {
    return 'There is a ticket in $name’s pocket.';
  }

  @override
  String pass_notiz_tasche_ohne(String name) {
    return 'There is no ticket in $name’s pocket.';
  }

  @override
  String pass_notiz_gleich(String namen) {
    return '$namen: both the same.';
  }

  @override
  String pass_notiz_verschieden(String namen) {
    return '$namen: one ticket, one without.';
  }

  @override
  String pass_notiz_dreier_ja(String namen) {
    return '$namen: at least one person has no ticket.';
  }

  @override
  String pass_notiz_dreier_nein(String namen) {
    return '$namen: all have tickets.';
  }

  @override
  String pass_notiz_ehrlicher(String name) {
    return '$name definitely has a ticket.';
  }

  @override
  String pass_notiz_falsche(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n statements so far were false.',
      one: '1 statement so far was false.',
      zero: 'Nobody has said anything false so far.',
    );
    return '$_temp0';
  }

  @override
  String pass_notiz_verwirrt(int n, String namen) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Muddled, but with tickets: $namen.',
      one: 'Muddled, but with a ticket: $namen.',
    );
    return '$_temp0';
  }

  @override
  String get pass_notiz_verwirrt_keiner => 'Nobody at the table is muddled.';

  @override
  String get pass_merkmal_hut => 'Hat';

  @override
  String get pass_merkmal_brille => 'Glasses';

  @override
  String get pass_merkmal_bart => 'Beard';

  @override
  String get pass_merkmal_rot => 'red hair';

  @override
  String get pass_merkmal_grau => 'grey hair';

  @override
  String get pass_heuern => 'Keep on board';

  @override
  String pass_heuern_statt(String name, String kann) {
    return 'Instead of $name ($kann)';
  }

  @override
  String get pass_in_kombuese => 'To the galley, for three buttons';

  @override
  String get pass_alle_gefunden => 'Everyone found';

  @override
  String get pass_anlegen => 'Dock';

  @override
  String get pass_morgen => 'On to the morning';

  @override
  String get pass_trinkgeld => 'Tips';

  @override
  String get pass_posten_grund => 'A quiet evening';

  @override
  String get pass_posten_ungehoert => 'People you did not need to disturb';

  @override
  String get pass_posten_wetter => 'Bad weather';

  @override
  String get pass_posten_sauber => 'Nobody asked by mistake';

  @override
  String get pass_posten_mannschaft => 'Your crew';

  @override
  String get pass_posten_summe => 'Total';

  @override
  String get pass_so_war_es => 'How it really was';

  @override
  String get pass_war_mit => 'had a ticket';

  @override
  String get pass_war_seekrank => 'had a ticket and was seasick';

  @override
  String get pass_war_verwirrt => 'had a ticket and was muddled';

  @override
  String get pass_ende_kombuese => 'Off to the galley';

  @override
  String pass_ende_da(String ort) {
    return 'Arrived in $ort';
  }

  @override
  String get pass_ende_gut =>
      'Everyone on board has a ticket now, and everyone had soup. You cannot ask more of a ship.';

  @override
  String pass_ende_gefunden(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n people without a ticket found',
      one: 'One person without a ticket found',
    );
    return '$_temp0';
  }

  @override
  String get pass_neue_berufe => 'Now on board, too';

  @override
  String get pass_verschicken => 'Share';

  @override
  String pass_verschicken_text(String route, int wind, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n people',
      one: 'one person',
    );
    return 'Arrived: $route, force $wind. Found $_temp0 without a ticket, and every one had a good reason.';
  }

  @override
  String pass_tag_teilen(String tag, String sterne, int n) {
    return 'Stowaways, $tag: $sterne. I listened to $n people. How about you?';
  }

  @override
  String get pass_zeile =>
      'At dinner aboard the Kormoran there are guests without tickets. Listen for who slips up.';

  @override
  String get pass_marke => 'Solo at sea';

  @override
  String get pass_an_bord => 'Go aboard';

  @override
  String get pass_zurueck_an_bord => 'Back on board';

  @override
  String pass_plakat_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n stowaways found',
      one: '1 stowaway found',
    );
    return '$_temp0';
  }

  @override
  String get pass_kurz_mit => 'Ticket';

  @override
  String get pass_kurz_ohne => 'None';

  @override
  String get pass_einsetzen => 'Use it now';

  @override
  String get maul_titel => 'A Mole in the House';

  @override
  String get maul_unter =>
      'Five jobs in one night, and somebody at the table is digging for the other side.';

  @override
  String get maul_unter_jeder =>
      'For five to twelve: who do you trust when somebody is digging?';

  @override
  String get maul_zeile =>
      'Only send people you trust. At least two of you are digging.';

  @override
  String get maul_marke => '5 to 12 people';

  @override
  String get maul_hin => 'Get to work';

  @override
  String get maul_1 =>
      'Everyone learns in secret who they are. Most of you are with the lantern. The moles dig for the other side.';

  @override
  String get maul_2 =>
      'For each job one person proposes a few people, and everybody votes. On the job a mole may secretly botch it.';

  @override
  String get maul_3 =>
      'Three good jobs save the house, three hills undermine it. After that, the other side gets one last chance.';

  @override
  String get maul_ein_text =>
      'The device lies in the middle. When it gets secret, it goes from hand to hand.';

  @override
  String get maul_jeder_text =>
      'Everyone sees their own role and votes on their own device. The talking happens at the table, because that is where the faces are.';

  @override
  String get maul_besetzung => 'Who is in the cast?';

  @override
  String get maul_stufe_0 => 'First evening';

  @override
  String get maul_stufe_1 => 'With mishaps';

  @override
  String get maul_stufe_2 => 'For old hands';

  @override
  String get maul_stufe_0_text =>
      'The lantern, the moles, and the Source, who knows everything and must not say so.';

  @override
  String get maul_stufe_1_text =>
      'Plus a klutz who cannot help it and, from six people, the twins.';

  @override
  String get maul_stufe_2_text =>
      'Plus the Shadow, whom even the Source cannot see and, from seven people, a loner.';

  @override
  String maul_graben(int leute, int zahl) {
    return 'With $leute people, $zahl are digging.';
  }

  @override
  String get maul_seite_laterne => 'Side of the lantern';

  @override
  String get maul_seite_maulwurf => 'Side of the moles';

  @override
  String get maul_r_laterne => 'Lantern';

  @override
  String get maul_r_quelle => 'The Source';

  @override
  String get maul_r_zwilling => 'Twin';

  @override
  String get maul_r_tollpatsch => 'Klutz';

  @override
  String get maul_r_maulwurf => 'Mole';

  @override
  String get maul_r_schatten => 'The Shadow';

  @override
  String get maul_r_einzelgaenger => 'The Loner';

  @override
  String get maul_k_laterne => 'You do honest work. Find out who does not.';

  @override
  String maul_k_quelle(String namen) {
    return 'You know who is digging: $namen. Help the table, but do not let it show.';
  }

  @override
  String get maul_k_quelle_fuss =>
      'If the moles guess who you are at the end, the house is theirs.';

  @override
  String get maul_k_schatten_da =>
      'One is digging in the shadow. Not even you can see that one.';

  @override
  String maul_k_zwilling(String name) {
    return '$name does honest work, just like you. Only the two of you know.';
  }

  @override
  String get maul_k_tollpatsch =>
      'You mean well. But on your first job something goes wrong, whether you like it or not.';

  @override
  String maul_k_maulwurf(int zahl, String namen) {
    String _temp0 = intl.Intl.pluralLogic(
      zahl,
      locale: localeName,
      other: '$namen are digging with you.',
      one: '$namen is digging with you.',
    );
    return '$_temp0 See to it that three jobs go wrong.';
  }

  @override
  String get maul_k_maulwurf_allein =>
      'You know of nobody digging with you. See to it that three jobs go wrong.';

  @override
  String get maul_k_noch_einer => 'Somewhere, one more is digging alone.';

  @override
  String maul_k_schatten(int zahl, String namen) {
    String _temp0 = intl.Intl.pluralLogic(
      zahl,
      locale: localeName,
      other: '$namen are digging with you.',
      one: '$namen is digging with you.',
    );
    return 'The Source cannot see you. $_temp0';
  }

  @override
  String get maul_k_einzelgaenger =>
      'You dig alone. The other moles do not know you, and you do not know them.';

  @override
  String get maul_o_laterne => 'Knows nothing, does honest work.';

  @override
  String get maul_o_quelle => 'Knows who is digging and must not show it.';

  @override
  String get maul_o_zwilling => 'Two who know they can trust each other.';

  @override
  String get maul_o_tollpatsch => 'Botches their first job, quite by accident.';

  @override
  String get maul_o_maulwurf => 'Knows the other moles and can botch a job.';

  @override
  String get maul_o_schatten => 'A mole the Source cannot see.';

  @override
  String get maul_o_einzelgaenger => 'A mole nobody knows about.';

  @override
  String get maul_wer_bist_du => 'Who are you tonight?';

  @override
  String get maul_wer_text =>
      'Hold the card while you read. Show it to nobody.';

  @override
  String get maul_bescheid => 'I know who I am';

  @override
  String maul_auftrag(int n, int m) {
    return 'Job $n of $m';
  }

  @override
  String maul_lampe(String name) {
    return '$name holds the lamp';
  }

  @override
  String maul_wahl_text(int zahl, String name) {
    return '$zahl people take the job. Talk it over, then $name decides. Going along yourself is allowed.';
  }

  @override
  String maul_wahl_warten(String name) {
    return '$name is choosing. Feel free to interfere.';
  }

  @override
  String get maul_vorschlagen => 'Propose these people';

  @override
  String get maul_schicken => 'Send them';

  @override
  String maul_noch(int zahl) {
    return '$zahl more';
  }

  @override
  String get maul_gilt_sofort =>
      'Turned down twice: this choice stands without a vote.';

  @override
  String get maul_zwei_patzer => 'Tonight it takes two blunders to fail.';

  @override
  String get maul_vor_zettel => 'If it works: a note about three people';

  @override
  String get maul_vor_foto => 'If it works: a photo of two people';

  @override
  String get maul_vor_kartei => 'If it works: a file card';

  @override
  String get maul_abst_titel => 'Shall they go?';

  @override
  String get maul_abst_ein =>
      'On three, everybody shows thumbs up or thumbs down. Tap everyone who is against.';

  @override
  String get maul_abst_jeder =>
      'The votes stay face down until everyone has chosen.';

  @override
  String get maul_dafuer => 'In favour';

  @override
  String get maul_dagegen => 'Against';

  @override
  String maul_zaehlt(int ja, int nein) {
    return '$ja in favour, $nein against';
  }

  @override
  String get maul_angenommen => 'Carried';

  @override
  String get maul_abgelehnt => 'Turned down';

  @override
  String get maul_gestimmt => 'Your vote is on the table.';

  @override
  String get maul_einsatz => 'On the job';

  @override
  String get maul_einsatz_text =>
      'Put one of the two cards in the envelope. Nobody will learn which one was yours.';

  @override
  String get maul_sauber => 'Job well done';

  @override
  String get maul_sauber_text => 'All according to plan.';

  @override
  String get maul_daneben => 'Botched it';

  @override
  String get maul_daneben_text => 'Oops. However did that happen?';

  @override
  String get maul_geht_nicht =>
      'You cannot bring yourself to do it. You are with the lantern.';

  @override
  String get maul_stolpert =>
      'Something will slip through your fingers tonight. Put in the good card, it will go wrong all the same.';

  @override
  String get maul_abgeben => 'Into the envelope';

  @override
  String get maul_unterwegs => 'They are on their way';

  @override
  String get maul_unterwegs_text =>
      'Take your time and study the faces that stayed behind.';

  @override
  String get maul_umschlaege => 'The envelopes are back';

  @override
  String get maul_geglueckt => 'It worked';

  @override
  String get maul_schief => 'It went wrong';

  @override
  String maul_patzer(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n blunders',
      one: 'One blunder',
      zero: 'No blunders',
    );
    return '$_temp0';
  }

  @override
  String get maul_nachfrage => 'Read this aloud';

  @override
  String get maul_fund => 'A find';

  @override
  String maul_leser_text(String name) {
    return '$name decides who may look at it. That person may tell you anything they like, nonsense included.';
  }

  @override
  String maul_soll_ansehen(String name) {
    return 'Let $name look at it';
  }

  @override
  String get maul_wer_ansehen => 'Who shall look at it?';

  @override
  String get maul_zettel => 'A note';

  @override
  String get maul_foto => 'A photo';

  @override
  String get maul_kartei => 'A file card';

  @override
  String maul_zettel_0(String namen) {
    return '$namen: none of them is digging.';
  }

  @override
  String maul_zettel_1(String namen) {
    return '$namen: exactly one of them is digging.';
  }

  @override
  String maul_zettel_2(String namen) {
    return '$namen: exactly two of them are digging.';
  }

  @override
  String maul_zettel_3(String namen) {
    return '$namen: all three of them are digging.';
  }

  @override
  String get maul_foto_wahl =>
      'There are two people in it. Choose which two, and you will see whether they are on the same side.';

  @override
  String maul_foto_gleich(String namen) {
    return '$namen are on the same side.';
  }

  @override
  String maul_foto_anders(String namen) {
    return '$namen are on different sides.';
  }

  @override
  String get maul_kartei_wahl => 'You may draw one card. Whose?';

  @override
  String maul_kartei_gut(String namen) {
    return '$namen is with the lantern.';
  }

  @override
  String maul_kartei_boese(String namen) {
    return '$namen is digging.';
  }

  @override
  String get maul_ansehen => 'Have a look';

  @override
  String get maul_fund_text =>
      'Hold the card while you read. Afterwards, tell them whatever you think best.';

  @override
  String get maul_gelesen => 'I have read it';

  @override
  String maul_liest(String name) {
    return '$name is looking at the find';
  }

  @override
  String maul_hat_gesehen(String name) {
    return '$name has seen the find. Go ahead and ask.';
  }

  @override
  String get maul_anklage => 'Who was digging?';

  @override
  String maul_anklage_ein(int zahl, String name) {
    return 'Agree on $zahl names and point on three. $name enters them. If all of them are right, the house is saved after all.';
  }

  @override
  String maul_anklage_jeder(int zahl) {
    return 'Choose $zahl names. The ones named most often count. If all of them are right, the house is saved after all.';
  }

  @override
  String get maul_das_sind_sie => 'It was them';

  @override
  String get maul_jagd => 'Who was the Source?';

  @override
  String maul_jagd_text(String namen) {
    return '$namen: come up and talk it over aloud. If you find the Source, the house is yours after all.';
  }

  @override
  String get maul_jagd_warten =>
      'The Source had better keep a straight face now.';

  @override
  String get maul_das_ist_sie => 'That is the Source';

  @override
  String get maul_gerettet => 'The house is saved';

  @override
  String get maul_untergraben => 'The house is undermined';

  @override
  String maul_ende_verkannt(String name, String quelle) {
    return '$name was not the Source at all. That was $quelle.';
  }

  @override
  String maul_ende_entdeckt(String name) {
    return '$name knew everything, and the moles noticed.';
  }

  @override
  String get maul_ende_erwischt =>
      'At the very last moment you caught them all.';

  @override
  String maul_ende_daneben(String namen) {
    return 'You pointed at $namen. That was a near miss.';
  }

  @override
  String get maul_ende_geschwiegen =>
      'Three lanterns are lit, and nobody gave the Source away.';

  @override
  String get maul_wahrheit => 'What really happened';

  @override
  String maul_b_team(String namen) {
    return 'On the job: $namen';
  }

  @override
  String maul_b_patzer(String namen) {
    return 'Botched by: $namen';
  }

  @override
  String maul_b_vorher(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n proposals were turned down first.',
      one: 'One proposal was turned down first.',
    );
    return '$_temp0';
  }

  @override
  String maul_b_fund(String name) {
    return 'What $name saw:';
  }

  @override
  String get maul_urkunden => 'Certificates';

  @override
  String get maul_u_durchschaut => 'Too clever';

  @override
  String get maul_u_durchschaut_text => 'knew everything, and it showed';

  @override
  String get maul_u_verkannt => 'False Source';

  @override
  String get maul_u_verkannt_text =>
      'looked so knowing that the moles fell for it';

  @override
  String get maul_u_schaufel => 'The Golden Shovel';

  @override
  String get maul_u_schaufel_text => 'dug more than anybody';

  @override
  String get maul_u_unschuld => 'Face of Innocence';

  @override
  String get maul_u_unschuld_text =>
      'was a mole and never botched a single job';

  @override
  String get maul_u_pech => 'Two Left Hands';

  @override
  String get maul_u_pech_text => 'botched it, without meaning any harm';

  @override
  String get maul_u_nase => 'The Nose';

  @override
  String get maul_u_nase_text =>
      'had the best sense of who should stay at home';

  @override
  String get maul_u_weste => 'Clean Hands';

  @override
  String get maul_u_weste_text => 'was there for most of the good jobs';

  @override
  String get maul_u_vertrauen => 'Heart of Gold';

  @override
  String get maul_u_vertrauen_text =>
      'trusted the moles more often than anybody';

  @override
  String get maul_nochmal => 'Another night';

  @override
  String get maul_teilen => 'Send the report';

  @override
  String get maul_bericht => 'Night Report';

  @override
  String get maul_ab_fuenf => 'You need at least five people.';

  @override
  String get maul_ruht_text =>
      'Digging takes at least four people at the table.';

  @override
  String maul_plakat_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n nights played',
      one: 'One night played',
    );
    return '$_temp0';
  }

  @override
  String get maul_ruf_unschuldig => 'It was not me!';

  @override
  String get maul_ruf_verdacht => 'Very suspicious.';

  @override
  String get maul_ruf_vertrau => 'Trust me!';

  @override
  String get maul_ruf_nein => 'Certainly not!';

  @override
  String get maul_ruf_gut => 'Good people.';

  @override
  String maul_laterne_an(int n) {
    return 'Job $n: it worked';
  }

  @override
  String maul_laterne_aus(int n) {
    return 'Job $n: it went wrong';
  }

  @override
  String maul_laterne_offen(int n, int zahl) {
    return 'Job $n: $zahl people';
  }

  @override
  String get maul_zentrale => 'Night control';

  @override
  String get kino_zuzweit => 'Two of you';

  @override
  String get kino_zuzweit_text =>
      'One of you turns the crank, the other plays. And now and then the film jams.';

  @override
  String get kino_kurbel_los => 'Turn it!';

  @override
  String get kino_kurbel_schneller => 'Faster!';

  @override
  String get kino_kurbel_ruhiger => 'Easy now!';

  @override
  String get kino_kurbel_gut => 'Just like that!';

  @override
  String get kino_kurbel_klemmt => 'Jammed! Go back!';

  @override
  String get kino_kurbel_tasten => 'Or ↑ → ↓ ← in a circle';

  @override
  String get kino_bruecke =>
      'The film\'s stuck! Keep the house happy: left, right, left, right!';

  @override
  String get kino_kleben => 'Splice your own';

  @override
  String get kino_kleben_karte_text =>
      'Splice old scenes into a new film, write the title cards and send it on. Whoever gets it sits down at the piano and guesses which music you had in mind.';

  @override
  String get kino_kleben_zu =>
      'After the first night you may use the splicing table.';

  @override
  String get kino_kleben_text =>
      'Two to six pieces with your own title cards in between. Pick the sheet you mean for each one: whoever plays along will find it on the stand between two wrong ones.';

  @override
  String get kino_kleben_neu => 'Splice a new film';

  @override
  String get kino_kleben_fremd => 'A film from someone';

  @override
  String get kino_kleben_vor => 'Show it';

  @override
  String get kino_kleben_schicken => 'Send it';

  @override
  String get kino_kleben_wuerfeln => 'Roll a new one';

  @override
  String get kino_kleben_titel => 'What\'s the film called?';

  @override
  String get kino_kleben_ohne => 'A film without a title';

  @override
  String get kino_kleben_karte => 'What does the card say?';

  @override
  String get kino_kleben_tafel => 'Roll a card';

  @override
  String get kino_kleben_leer =>
      'Still too short. Take at least two pieces from the tin.';

  @override
  String get kino_kleben_dose => 'Film tin';

  @override
  String get kino_kleben_dose_text =>
      'Every scene you have played. Tap one to splice it onto the end.';

  @override
  String get kino_kleben_voll => 'Six pieces is all the glue will hold.';

  @override
  String get kino_kleben_musik => 'Music';

  @override
  String get kino_kleben_musik_text => 'Which sheet do you have in mind?';

  @override
  String get kino_kleben_farbe => 'Tint';

  @override
  String get kino_kleben_gang_0 => 'Leisurely';

  @override
  String get kino_kleben_gang_1 => 'As filmed';

  @override
  String get kino_kleben_gang_2 => 'Brisk';

  @override
  String get kino_kleben_gang_3 => 'Faster and faster';

  @override
  String get kino_kleben_hoch => 'Move up';

  @override
  String get kino_kleben_runter => 'Move down';

  @override
  String get kino_kleben_weg => 'Cut it out';

  @override
  String kino_kleben_gruss(String titel) {
    return '“$titel”, a silent film by me. Sit down at the piano and guess which music I had in mind:';
  }

  @override
  String kino_kleben_stuecke(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pieces',
      one: 'One piece',
    );
    return '$_temp0';
  }

  @override
  String get kino_kleben_loeschen => 'Throw this film away';

  @override
  String kino_kleben_loeschen_frage(String titel) {
    return '“$titel” will be gone. Links you have sent keep working.';
  }

  @override
  String get kino_fremd_frage => 'Paste the whole link here, or just the code.';

  @override
  String get kino_fremd_feld => 'Link or code';

  @override
  String get kino_fremd_falsch =>
      'This film tore on the way. Ask for the link again and copy all of it.';

  @override
  String get kino_fremd_los => 'Load it';

  @override
  String kino_fremd_zeigt(String name) {
    return '$name presents';
  }

  @override
  String get kino_fremd_jemand => 'Someone presents';

  @override
  String kino_fremd_text(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n scenes',
    );
    return '$_temp0, freshly spliced. Before each one there are three sheets on the stand, and only one of them was meant.';
  }

  @override
  String get kino_fremd_welches => 'Which sheet was meant?';

  @override
  String kino_fremd_getroffen(int n, int alle) {
    return '$n of $alle right';
  }

  @override
  String get kino_fremd_genau => 'That\'s the one.';

  @override
  String kino_fremd_gemeint(String titel) {
    return 'It was meant to be: $titel';
  }

  @override
  String get kino_fremd_zurueck => 'Send the result back';

  @override
  String kino_fremd_gruss(String titel, int n, int alle, int sterne) {
    return '“$titel” has been shown. I guessed $n of $alle sheets, and the house gave it $sterne of 3 stars.';
  }

  @override
  String get kino_fremd_selbst => 'Splice one myself';

  @override
  String get kino_eigen_ende => 'The End';

  @override
  String kino_drehtag(int nr) {
    return 'Shooting day $nr';
  }

  @override
  String get kino_dreh_titel => 'Vilma’s Film';

  @override
  String get kino_dreh_text =>
      'Spring 1929. Vilma stands behind the screen and moves her figures by ear: whatever you play decides what they do. There are three different films hidden in every scene.';

  @override
  String get kino_dreh_zu =>
      'Once all twelve letters are together, someone will shoot a film of their own here. And you will direct it from the piano.';

  @override
  String kino_dreh_klappen(int n, int von) {
    return '$n of $von takes shot';
  }

  @override
  String kino_dreh_weiter(int nr, String titel) {
    return 'Day $nr: $titel';
  }

  @override
  String get kino_dreh_wieder => 'The premiere once more';

  @override
  String kino_dreh_seite(int nr) {
    return 'Script, page $nr';
  }

  @override
  String get kino_dreh_frage => 'What will you play?';

  @override
  String kino_dreh_szene(int s, int k) {
    return 'Scene $s, take $k';
  }

  @override
  String get kino_dreh_wie => 'Just as the script says';

  @override
  String get kino_dreh_anders => 'Not in the script';

  @override
  String get kino_dreh_offen => 'Not shot yet';

  @override
  String get kino_dreh_nimm => 'That’s the one';

  @override
  String get kino_dreh_noch => 'One more take';

  @override
  String get kino_zuviel => 'One picture too many';

  @override
  String get kino_zuviel_text =>
      'On one of these pictures there is someone who isn’t in the script.';

  @override
  String get kino_zuviel_nein =>
      'Everyone on this picture is supposed to be there.';

  @override
  String get kino_zuviel_hier => 'On this picture';

  @override
  String get kino_zuviel_ja => 'There it is';

  @override
  String kino_zuviel_ja_text(int nr) {
    String _temp0 = intl.Intl.pluralLogic(
      nr,
      locale: localeName,
      other: 'The bird again. Picture $nr for the flip book.',
      one: 'A bird cut from black paper. The first picture for the flip book.',
    );
    return '$_temp0';
  }

  @override
  String get kino_daumenkino => 'Flip book';

  @override
  String kino_daumenkino_text(int n) {
    return '$n of 12 pictures';
  }

  @override
  String get kino_daumenkino_los => 'Flip through';

  @override
  String get kino_wer_frage => 'Who was it?';

  @override
  String get kino_wer_text =>
      'Eleven nights, eleven birds. You have seen everything there was to see. Who do you point at?';

  @override
  String get stamm_titel => 'The Regulars';

  @override
  String get stamm_unter => 'Your people, your cup, your book.';

  @override
  String get stamm_zeile =>
      'All the party games, one cup: whoever wins takes it home, and the book tells how it really was.';

  @override
  String get stamm_marke => 'For your group · 2 players or more';

  @override
  String stamm_plakat_stand(int spiele) {
    String _temp0 = intl.Intl.pluralLogic(
      spiele,
      locale: localeName,
      other: '$spiele games in the book',
      one: 'One game in the book',
    );
    return '$_temp0';
  }

  @override
  String get stamm_rein => 'Into the back room';

  @override
  String get stamm_1 =>
      'Play whatever you like. Every party game enters itself in the book.';

  @override
  String get stamm_2 =>
      'The winner gets the cup. Every time it changes hands, something new is attached to it.';

  @override
  String get stamm_3 =>
      'Twenty-four goals fill the room: a clock, a cake, a chandelier and an uninvited cat.';

  @override
  String get stamm_wer => 'Who is here today?';

  @override
  String get stamm_wer_text =>
      'Tap everyone who is playing. Add new people below.';

  @override
  String get stamm_wer_erste =>
      'Take a seat! Tap a face to swap it, type in the names, done.';

  @override
  String get stamm_neue => 'New here';

  @override
  String get stamm_name => 'What is your group called?';

  @override
  String get stamm_name_vorschlag => 'Suggest one';

  @override
  String get stamm_sitzen => 'Everyone is seated';

  @override
  String stamm_zahl(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n people at the table',
      one: 'One person, somebody is missing',
      zero: 'Nobody yet',
    );
    return '$_temp0';
  }

  @override
  String get stamm_was => 'What shall we play?';

  @override
  String stamm_sucht_aus(String name) {
    return '$name gets to choose';
  }

  @override
  String get stamm_sucht_aus_text =>
      'Whoever is trailing picks the game. Tear off a ticket.';

  @override
  String get stamm_ein_geraet => 'One device for all';

  @override
  String get stamm_jeder => 'Everyone on their own';

  @override
  String get stamm_andere => 'Other tickets';

  @override
  String get stamm_fremd => 'Played something else';

  @override
  String get stamm_fremd_text =>
      'Other people\'s games go in the book too. Who won?';

  @override
  String get stamm_fremd_name => 'What was the game called?';

  @override
  String get stamm_fremd_ohne => 'somebody else\'s game';

  @override
  String get stamm_fremd_zusammen => 'We did it together';

  @override
  String get stamm_eintragen => 'Put it in the book';

  @override
  String get stamm_umsetzen => 'Somebody is missing';

  @override
  String get stamm_schluss => 'Call it a night';

  @override
  String get stamm_zurueck => 'Back to the room';

  @override
  String get stamm_buch => 'The Minute Book';

  @override
  String get stamm_buch_text => 'Kept by Willibald Zwirn, secretary.';

  @override
  String get stamm_buch_leer => 'Nothing in it yet.';

  @override
  String get stamm_buch_aelter => 'Turn further back';

  @override
  String get stamm_leute => 'Who belongs here';

  @override
  String get stamm_leute_text =>
      'Nameplates hang beneath each face. They belong to whoever deserves them right now.';

  @override
  String stamm_spiele(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n games',
      one: 'one game',
    );
    return '$_temp0';
  }

  @override
  String stamm_siege(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n wins',
      one: 'one win',
      zero: 'no wins yet',
    );
    return '$_temp0';
  }

  @override
  String stamm_pokale(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Took the cup $n times',
      one: 'Took the cup once',
      zero: 'Has never held the cup',
    );
    return '$_temp0';
  }

  @override
  String stamm_gern(String spiel) {
    return 'Favourite: $spiel';
  }

  @override
  String stamm_gegner(String name) {
    return 'Loses most often to $name';
  }

  @override
  String get stamm_schild_frei => 'Still up for grabs';

  @override
  String get stamm_ruht => 'Taking a break';

  @override
  String stamm_ruht_tun(String name) {
    return 'Give $name a break';
  }

  @override
  String stamm_ruht_da(String name) {
    return 'Bring $name back';
  }

  @override
  String get stamm_vorhaben => 'What We Are Up To';

  @override
  String stamm_vorhaben_text(int da, int alle) {
    return '$da of $alle done. Each one brings something into the room.';
  }

  @override
  String stamm_dafuer(String ding) {
    return 'For it: $ding';
  }

  @override
  String stamm_neu_im_zimmer(String ding) {
    return 'New in the room: $ding';
  }

  @override
  String get stamm_pokal => 'The Cup';

  @override
  String stamm_pokal_bei(String name) {
    return '$name has it.';
  }

  @override
  String get stamm_pokal_frei =>
      'It used to be a coffee pot and is waiting for somebody to win.';

  @override
  String get stamm_pokal_wege => 'Who has held it';

  @override
  String get stamm_pokal_daran => 'What is attached';

  @override
  String get stamm_umdrehen => 'Turn it over';

  @override
  String get stamm_zurueckdrehen => 'Put it back';

  @override
  String stamm_geht_an(String name) {
    return 'The cup goes to $name';
  }

  @override
  String stamm_bleibt_bei(String name) {
    return '$name keeps the cup';
  }

  @override
  String stamm_mal(int n) {
    return '$n in a row';
  }

  @override
  String get stamm_zusammen_ja => 'Done, together!';

  @override
  String get stamm_zusammen_nein => 'Not this time';

  @override
  String get stamm_steht_im_buch => 'It is in the book';

  @override
  String stamm_ding_neu(String ding) {
    return 'New on it: $ding';
  }

  @override
  String stamm_rede(String name) {
    return '$name, a few words!';
  }

  @override
  String get stamm_rede_text =>
      'The speech of thanks lasts half a minute. These three words must be in it:';

  @override
  String get stamm_rede_los => 'Give the speech';

  @override
  String get stamm_rede_nein => 'Rather not';

  @override
  String get stamm_rede_fertig => 'Applause, please!';

  @override
  String get stamm_klatschen => 'Clap!';

  @override
  String get stamm_klatschen_text => 'Tap as fast as you can, all together.';

  @override
  String get stamm_beifall_0 => 'An embarrassed cough';

  @override
  String get stamm_beifall_1 => 'Polite applause';

  @override
  String get stamm_beifall_2 => 'Hearty applause';

  @override
  String get stamm_beifall_3 => 'The whole table is on its feet!';

  @override
  String get stamm_weiter => 'Go on';

  @override
  String get stamm_bild => 'Picture of the evening';

  @override
  String get stamm_bild_knopf => 'Send the picture';

  @override
  String stamm_bild_pokal(String name) {
    return 'Going home with the cup: $name';
  }

  @override
  String get stamm_zur_runde => 'To the Regulars';

  @override
  String get stamm_steht => 'Entered in the Regulars\' book';

  @override
  String get stamm_mehr_leute => 'At least two people';

  @override
  String get stamm_spiel_krimi => 'The Crime Evening';

  @override
  String get stamm_versteckt => 'Zwirn will only tell at the very end.';

  @override
  String stamm_seite_dabei(String namen) {
    return 'Present: $namen';
  }

  @override
  String get stamm_wer_gewann => 'Who won?';

  @override
  String get stamm_wer_gewann_text => 'Tell Zwirn, he has his pen ready.';

  @override
  String get stamm_wer_gewann_seite =>
      'Tap everyone who was in the winning gang.';

  @override
  String get vog_zeile =>
      'One of you is the magpie, travelling unseen across Europe. The others set the net.';

  @override
  String get vog_marke => 'Two to six people or alone';

  @override
  String vog_plakat_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n games played',
      one: 'One game played',
    );
    return '$_temp0';
  }

  @override
  String get abzeichen_elster => 'Politely Led Away';

  @override
  String get abzeichen_elster_text => 'Catch ten members of the Magpies’ gang.';

  @override
  String get abzeichen_kursbuch => 'The Timetable by Heart';

  @override
  String get abzeichen_kursbuch_text =>
      'See all ten chapters of “The Magpies” through to the end.';

  @override
  String get abzeichen_wartesaal => 'Twelve Evenings in the Waiting Room';

  @override
  String get abzeichen_wartesaal_text =>
      'Win each of the twelve winter evenings in “Flight Risk”.';

  @override
  String get abzeichen_federn => 'In Borrowed Feathers';

  @override
  String get abzeichen_federn_text =>
      'Win “Flight Risk” five times as the magpie and five times with the railway police.';

  @override
  String get hut_titel => 'The Hat';

  @override
  String get hut_unter =>
      'Everybody writes slips. The same slips then come up in every round: first you talk, then you get one word, then you only act.';

  @override
  String get hut_karte_text =>
      'Your own slips, three times in a row. And each time you may say less.';

  @override
  String get hut_aufstellen => 'Set up the hat';

  @override
  String get hut_fortsetzen => 'Carry on with the hat';

  @override
  String hut_drin(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n slips in the hat',
      one: 'One slip in the hat',
      zero: 'The hat is empty',
    );
    return '$_temp0';
  }

  @override
  String get hut_feld => 'Write it down';

  @override
  String get hut_rein => 'Into the hat';

  @override
  String get hut_anstoss_neu => 'Another idea';

  @override
  String hut_von_dir(int n, int m) {
    return 'Your slip $n of $m';
  }

  @override
  String get hut_doppelt =>
      'Already in there. Two people, one thought. Write something else.';

  @override
  String get hut_voll => 'It will not take any more.';

  @override
  String get hut_weitergeben => 'Your three are in.';

  @override
  String get hut_weitergeben_text =>
      'Now the next person writes. They cannot see what you wrote.';

  @override
  String get hut_naechste => 'I am next';

  @override
  String get hut_noch_einer => 'One more from me';

  @override
  String get hut_ziehen => 'Add a surprise';

  @override
  String hut_gezogen(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n strangers’ slips are in there. Nobody knows them yet.',
      one: 'A stranger’s slip is in there. Nobody knows it yet.',
    );
    return '$_temp0';
  }

  @override
  String hut_auffuellen(int n) {
    return 'Fill up to $n';
  }

  @override
  String get hut_aus_schublade => 'From your drawer';

  @override
  String hut_alte_drin(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n of your old slips are back in.',
      one: 'One of your old slips is back in.',
    );
    return '$_temp0';
  }

  @override
  String get hut_schublade => 'Your Drawer';

  @override
  String get hut_schublade_text =>
      'What you wrote yourselves. It stays on this device.';

  @override
  String get hut_schublade_zeig => 'Look in the drawer';

  @override
  String get hut_schublade_leer =>
      'All gone. Your next slips will end up here again.';

  @override
  String get hut_weg => 'Throw this slip away';

  @override
  String hut_fehlen(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n more slips and you can start.',
      one: 'One more slip and you can start.',
    );
    return '$_temp0';
  }

  @override
  String get hut_genug =>
      'You can start. Twenty slips are good, thirty are better.';

  @override
  String get hut_los => 'Shake the hat';

  @override
  String get hut_leeren => 'Empty the hat';

  @override
  String get hut_leeren_ja => 'Really throw all slips away?';

  @override
  String get hut_zugabe => 'Encore: noises only';

  @override
  String get hut_zugabe_text =>
      'A fourth round. Then there is nothing but quacking, squeaking and humming.';

  @override
  String get hut_art_einwort => 'One word per person';

  @override
  String hut_runde(int n, int m) {
    return 'Round $n of $m';
  }

  @override
  String get hut_r_erklaeren => 'Tell';

  @override
  String get hut_r_einwort => 'One word';

  @override
  String get hut_r_vormachen => 'Act';

  @override
  String get hut_r_geraeusche => 'Noises';

  @override
  String get hut_t_erklaeren =>
      'Say whatever comes to mind, just not what is on the slip.';

  @override
  String get hut_t_einwort =>
      'Each person says exactly one word. The same slips as before, so remember well.';

  @override
  String get hut_t_vormachen =>
      'Not a sound. All you have left are hands, feet and faces.';

  @override
  String get hut_t_geraeusche => 'No words, no hands. Quack, squeak and hum.';

  @override
  String get hut_neu => 'The hat was empty. Now all the slips are back in.';

  @override
  String hut_rest(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n seconds are left over. You start with them.',
      one: 'One second is left over. You start with it.',
    );
    return '$_temp0';
  }

  @override
  String get hut_leer => 'Hat empty!';

  @override
  String get hut_ende => 'The hat is empty';

  @override
  String get hut_ende_text =>
      'The same slips every time, and still somebody asked what that was supposed to be.';

  @override
  String hut_ende_allein(int n) {
    return 'Every slip guessed in every round. It took you $n goes.';
  }

  @override
  String get hut_abend => 'Slips of the evening';

  @override
  String get hut_zaeh => 'The most stubborn';

  @override
  String hut_zaeh_text(int n) {
    return 'On top for $n seconds in all';
  }

  @override
  String get hut_flink => 'The quickest';

  @override
  String hut_flink_text(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Guessed in $n seconds',
      one: 'Guessed in one second',
    );
    return '$_temp0';
  }

  @override
  String get hut_wander => 'The most attached';

  @override
  String hut_wander_text(int n) {
    return 'Went back into the hat $n times';
  }

  @override
  String get hut_nochmal => 'New hat';

  @override
  String get handgriff_schluesselbund_auftrag =>
      'Find the right key for every lock.';

  @override
  String get handgriff_schluesselbund_hilfe =>
      'The rings in the plate show where the key needs gaps.';

  @override
  String get handgriff_schluesselbund_drehen =>
      'It goes in. Now turn it clockwise.';

  @override
  String get handgriff_schluesselbund_andersherum =>
      'The other way. Clockwise to open.';

  @override
  String get handgriff_schluesselbund_dick =>
      'That bit is too wide for this hole.';

  @override
  String get handgriff_schluesselbund_duenn =>
      'That one just spins. Its bit is too narrow.';

  @override
  String get handgriff_schluesselbund_stift =>
      'There’s a pin in the hole. This needs a hollow key.';

  @override
  String get handgriff_schluesselbund_schlitz =>
      'That’s only a slot. This needs a flat key.';

  @override
  String get handgriff_schluesselbund_rund =>
      'A flat key and a round hole. No.';

  @override
  String get handgriff_schluesselbund_klemmt =>
      'It’s stuck. Compare the bit with the rings in the plate.';

  @override
  String get handgriff_schluesselbund_punkte =>
      'It’s stuck. The dots on the handle are different.';

  @override
  String get handgriff_kopfhoerer_auftrag =>
      'Find out which fader belongs to which microphone.';

  @override
  String get handgriff_kopfhoerer_hilfe =>
      'Plug the headphones into a socket and listen in.';

  @override
  String get handgriff_kopfhoerer_kleben =>
      'Where is that? Tap the picture that moves to the same beat.';

  @override
  String get handgriff_kopfhoerer_zuerst => 'Listen in for a moment first.';

  @override
  String get handgriff_kopfhoerer_wackelt =>
      'A loose contact. Turn the plug until it comes through clearly.';

  @override
  String get handgriff_kopfhoerer_leise =>
      'There’s hardly anything there. Turn the headphones up.';

  @override
  String get handgriff_kopfhoerer_laut =>
      'That was too loud. Now you can hear the sea in one ear.';

  @override
  String get handgriff_kopfhoerer_nein =>
      'That sounds different. Listen again.';

  @override
  String get handgriff_hausstrom_auftrag =>
      'Find out which fuse belongs to what.';

  @override
  String get handgriff_hausstrom_hilfe =>
      'Guess, hang up the sign, and then unscrew the fuse.';

  @override
  String get handgriff_hausstrom_drehen =>
      'Now unscrew it, anticlockwise. Where does it go dark?';

  @override
  String get handgriff_hausstrom_andersherum =>
      'The other way. Anticlockwise to open.';

  @override
  String get handgriff_hausstrom_zuletzt => 'And now one of them stays out.';

  @override
  String get handgriff_hausstrom_falsch =>
      'Not that one. That one goes back in.';

  @override
  String get handgriff_zeichensprache_auftrag => 'Copy it with your hands.';

  @override
  String get handgriff_zeichensprache_hilfe =>
      'Watch closely. Then drag a hand onto your reflection and copy it.';

  @override
  String get handgriff_zeichensprache_form =>
      'The fingers aren’t quite right yet.';

  @override
  String get handgriff_zeichensprache_stelle =>
      'The hand belongs somewhere else.';

  @override
  String get handgriff_zeichensprache_beide => 'You need both hands for that.';

  @override
  String get handgriff_zeichensprache_tippen =>
      'Nearly. Now tap the hand twice.';

  @override
  String get handgriff_zeichensprache_huepfen =>
      'Nearly. Now make it hop away to the side.';

  @override
  String get handgriff_zeichensprache_still =>
      'Nearly. Now hold the hand there for a moment.';

  @override
  String get handgriff_zeichensprache_wackeln =>
      'Nearly. Now wiggle it to and fro.';

  @override
  String get handgriff_zeichensprache_weg =>
      'Nearly. Now draw the hand down and away.';

  @override
  String get handgriff_zeichensprache_hoch =>
      'Nearly. Now draw the hand upwards.';

  @override
  String get handgriff_zeichensprache_kreis =>
      'Nearly. Now take it once round in a circle.';

  @override
  String get handgriff_zeichensprache_anderes =>
      'That was a word, too. Just not this one.';

  @override
  String get handgriff_zeichensprache_unsinn =>
      'I’m afraid that wasn’t a word.';

  @override
  String get handgriff_zeichensprache_danach =>
      'And now you. This time nobody will show you.';

  @override
  String get handgriff_zeichensprache_schau => 'Watch closely once more.';

  @override
  String get handgriff_zeichensprache_finger =>
      'That’s how the fingers go. Now drag the hand into place.';

  @override
  String get handgriff_querschnitt_auftrag => 'Who was where?';

  @override
  String get handgriff_querschnitt_hilfe =>
      'Carry someone through the dark rooms. The lantern goes along.';

  @override
  String get handgriff_querschnitt_horch => 'Tap a dark room and listen.';

  @override
  String get handgriff_querschnitt_falsch => 'Somebody else was here.';

  @override
  String get handgriff_querschnitt_besetzt => 'Somebody is here already.';

  @override
  String get handgriff_nachtragen_auftrag => 'Finish writing the sentences.';

  @override
  String get handgriff_nachtragen_hilfe =>
      'Rub out the line. Then drag something you found onto the sentence.';

  @override
  String get handgriff_nachtragen_falsch =>
      'The sentence trips over itself. Rub that out again.';

  @override
  String get handgriff_nachtragen_erst =>
      'Something is written there already. Rub it out first.';

  @override
  String get handgriff_verteilen_auftrag => 'Give everyone what is theirs.';

  @override
  String get handgriff_verteilen_hilfe =>
      'Tap to look inside, drag to hand over. You can ask people, too.';

  @override
  String get handgriff_verteilen_falsch => 'That belongs to somebody else.';

  @override
  String get handgriff_verteilen_frage =>
      'Who is still standing there empty-handed?';

  @override
  String get handgriff_verteilen_bleibt => 'One’s left over. Turn it round.';

  @override
  String get handgriff_verteilen_rest => 'There’s nothing on the back.';

  @override
  String get handgriff_verteilen_hat => 'Those hands are already full.';

  @override
  String get handgriff_mitschrift_auftrag => 'Write down what you hear.';

  @override
  String get handgriff_mitschrift_hilfe =>
      'Hold the pencil down while you can hear something. Lift it when it goes quiet.';

  @override
  String get handgriff_mitschrift_heb => 'Quiet. Lift the pencil.';

  @override
  String get handgriff_mitschrift_zuviel =>
      'Your line has no gaps, but it did go quiet. Once more.';

  @override
  String get handgriff_mitschrift_luecke =>
      'Something is missing. Hold the pencil down while you can hear it.';

  @override
  String get handgriff_mitschrift_deiner => 'Yours';

  @override
  String get handgriff_mitschrift_frage => 'Which note sounds just like yours?';

  @override
  String get handgriff_mitschrift_falsch => 'That one sounds different.';

  @override
  String get els_titel => 'The Magpies';

  @override
  String get els_unter =>
      'By night train and timetable across Europe, on the heels of a very polite gang.';

  @override
  String get els_so => 'Sun';

  @override
  String get els_mo => 'Mon';

  @override
  String get els_di => 'Tue';

  @override
  String get els_mi => 'Wed';

  @override
  String get els_do => 'Thu';

  @override
  String get els_fr => 'Fri';

  @override
  String get els_sa => 'Sat';

  @override
  String get els_bummelzug => 'Slow train';

  @override
  String get els_eilzug => 'Express';

  @override
  String get els_nachtzug => 'Night train';

  @override
  String get els_schiff => 'Boat';

  @override
  String els_stunden(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n hrs',
      one: '1 hr',
    );
    return '$_temp0';
  }

  @override
  String els_minuten(int n) {
    return '$n min';
  }

  @override
  String els_stunden_minuten(int h, int m) {
    String _temp0 = intl.Intl.pluralLogic(
      h,
      locale: localeName,
      other: '$h hrs',
      one: '1 hr',
    );
    return '$_temp0 $m min';
  }

  @override
  String get els_haar => 'Hair';

  @override
  String get els_haar_0 => 'black hair';

  @override
  String get els_haar_1 => 'red hair';

  @override
  String get els_haar_2 => 'blond hair';

  @override
  String get els_haar_3 => 'grey hair';

  @override
  String get els_kopf => 'Headwear';

  @override
  String get els_kopf_0 => 'no hat';

  @override
  String get els_kopf_1 => 'bowler hat';

  @override
  String get els_kopf_2 => 'beret';

  @override
  String get els_kopf_3 => 'flat cap';

  @override
  String get els_merkmal => 'Look out for';

  @override
  String get els_merkmal_0 => 'glasses';

  @override
  String get els_merkmal_1 => 'red scarf';

  @override
  String get els_merkmal_2 => 'yellow scarf';

  @override
  String get els_merkmal_3 => 'plaster on the cheek';

  @override
  String get els_gepaeck => 'Luggage';

  @override
  String get els_gepaeck_0 => 'birdcage';

  @override
  String get els_gepaeck_1 => 'violin case';

  @override
  String get els_gepaeck_2 => 'hatbox';

  @override
  String get els_gepaeck_3 => 'umbrella';

  @override
  String get els_marotte => 'Habit';

  @override
  String get els_marotte_0 => 'whistles all the time';

  @override
  String get els_marotte_1 => 'counts stairs';

  @override
  String get els_marotte_2 => 'knits';

  @override
  String get els_marotte_3 => 'talks to pigeons';

  @override
  String get els_proviant => 'Snack';

  @override
  String get els_proviant_0 => 'liquorice';

  @override
  String get els_proviant_1 => 'gherkins';

  @override
  String get els_proviant_2 => 'peppermints';

  @override
  String get els_proviant_3 => 'cheese';

  @override
  String get els_nord => 'north';

  @override
  String get els_nordost => 'north-east';

  @override
  String get els_ost => 'east';

  @override
  String get els_suedost => 'south-east';

  @override
  String get els_sued => 'south';

  @override
  String get els_suedwest => 'south-west';

  @override
  String get els_west => 'west';

  @override
  String get els_nordwest => 'north-west';

  @override
  String get els_gelogen => 'That was a fib.';

  @override
  String get els_taschen => 'Your coat pockets';

  @override
  String get els_taschen_leer => 'Your coat pockets are empty.';

  @override
  String els_schild(String stadt) {
    return 'There was a sign on the last carriage: $stadt.';
  }

  @override
  String els_frist(String tag, String zeit) {
    return 'You have until $tag $zeit';
  }

  @override
  String get els_zum_gleis => 'To the train';

  @override
  String get els_tafel => 'Departures';

  @override
  String get els_karte => 'Map of Europe';

  @override
  String get els_fuehrer => 'Guidebook';

  @override
  String get els_steckbrief => 'Description';

  @override
  String get els_traeger => 'Porter';

  @override
  String get els_traeger_war => 'Has told you all he knows.';

  @override
  String get els_traeger_text => 'Sees every train and every direction.';

  @override
  String get els_schlafen => 'Sleep in the waiting room';

  @override
  String els_schlafen_text(String zeit) {
    return 'Until $zeit, when the town opens.';
  }

  @override
  String get els_telegramm => 'Telegram to head office';

  @override
  String els_sterne_bis(String tag, String zeit) {
    return 'Three stars until $tag $zeit.';
  }

  @override
  String get els_ort_fertig => 'Nothing more to learn here.';

  @override
  String get els_ort_wieder => 'There is more to ask here.';

  @override
  String els_offen(int bis) {
    return 'Open until $bis:00';
  }

  @override
  String els_zu(int von, int bis) {
    return 'Closed, open $von:00 to $bis:00';
  }

  @override
  String els_warten(String zeit, String dauer) {
    return 'Wait until $zeit ($dauer)';
  }

  @override
  String get els_kaffee => 'Knock with a pot of coffee';

  @override
  String get els_frage_wohin => 'Where were they heading?';

  @override
  String get els_frage_wer => 'What did they look like?';

  @override
  String get els_brot => 'Offer a cheese sandwich, it saves time';

  @override
  String get els_in_die_stadt => 'Back to town';

  @override
  String get els_feder => 'A feather on the collar';

  @override
  String get els_fund => 'Something is lying here';

  @override
  String get els_fund_fertig => 'The find has been dealt with.';

  @override
  String get els_lupe => 'Use the good magnifying glass';

  @override
  String els_danke(String wort) {
    return 'Thank you is “$wort” here.';
  }

  @override
  String get els_fuehrer_text => 'Which nearby city fits what you have heard?';

  @override
  String get els_doch => 'Possible after all';

  @override
  String get els_streichen => 'Rule out';

  @override
  String get els_nichts_gehoert =>
      'Nobody has told you anything about the destination yet.';

  @override
  String els_richtung(String richtung) {
    return 'Lies to the $richtung';
  }

  @override
  String els_mit_schiff(String dauer) {
    return 'by boat about $dauer';
  }

  @override
  String els_mit_zug(String dauer) {
    return 'by train about $dauer';
  }

  @override
  String get els_karte_text =>
      'Tap a city. Dark lines are railways, pale dotted ones are boats.';

  @override
  String get els_von_hier => 'Trains from here go to';

  @override
  String get els_tafel_text => 'Tap a train to see the ticket.';

  @override
  String els_an_bord(String stadt) {
    return 'Aboard for $stadt';
  }

  @override
  String els_einsteigen(String stadt) {
    return 'Board for $stadt';
  }

  @override
  String get els_spalte_ab => 'DEP';

  @override
  String get els_spalte_ziel => 'TO';

  @override
  String get els_spalte_gleis => 'PL.';

  @override
  String get els_nur_offene => 'Show possible places only';

  @override
  String els_auch_gestrichene(int n) {
    return 'Show places ruled out ($n)';
  }

  @override
  String els_ankunft(String tag, String zeit) {
    return 'arr. $tag $zeit';
  }

  @override
  String els_gleis(int n) {
    return 'Platform $n';
  }

  @override
  String get els_morgen => 'tomorrow';

  @override
  String els_wartezeit(String dauer) {
    return 'You wait another $dauer on the platform.';
  }

  @override
  String get els_zu_spaet => 'This train arrives after your deadline.';

  @override
  String get els_gueter => 'At once, by goods train';

  @override
  String get els_heizer => 'Talk to the stoker, half the time';

  @override
  String els_unterwegs(String von, String nach) {
    return '$von to $nach';
  }

  @override
  String els_aussteigen(String stadt) {
    return 'Get off in $stadt';
  }

  @override
  String get els_spaeter => 'The train arrives later.';

  @override
  String get els_frueher => 'The train arrives early.';

  @override
  String get els_brief_text => 'Every clue rules somebody out.';

  @override
  String get els_brief_verkleidet =>
      'Something will have changed on the train: hats, scarves and cases can be swapped. Habits cannot.';

  @override
  String get els_zurueck => 'Back';

  @override
  String get els_strittig => 'The witnesses do not agree.';

  @override
  String els_passt(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'This fits $n people',
      one: 'This fits just one person',
      zero: 'This fits nobody',
    );
    return '$_temp0';
  }

  @override
  String get els_passt_niemand =>
      'One statement must be wrong. Take another good look at the witnesses.';

  @override
  String get els_gesagt => 'What you have heard';

  @override
  String els_aus(String stadt) {
    return 'From $stadt';
  }

  @override
  String els_abfahrt_um(String zeit) {
    return 'Departs $zeit';
  }

  @override
  String els_noch(String dauer) {
    return '$dauer left';
  }

  @override
  String els_beschwerden(int n) {
    return '$n of 3 complaints';
  }

  @override
  String get els_im_zug => 'Who is it?';

  @override
  String get els_im_zug_text =>
      'The train is waiting. Find the compartment with the magpie in it.';

  @override
  String els_im_zug_verkleidet(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'The train is waiting. $n things about the look are a disguise.',
      one: 'The train is waiting. One thing about the look is a disguise.',
    );
    return '$_temp0';
  }

  @override
  String get els_pfeife => 'Whistle: hold the train';

  @override
  String get els_ohne_brief =>
      'You have no clue yet what the person looks like.';

  @override
  String els_abteil(int n) {
    return 'Compartment $n';
  }

  @override
  String get els_greif_zu => 'That is the magpie';

  @override
  String get els_klopfen => 'Knock';

  @override
  String get els_vierkant => 'Use the carriage key';

  @override
  String get els_naechstes => 'Next compartment';

  @override
  String get els_bahnsteig => 'Back to the platform';

  @override
  String get els_vergleich => 'Your description';

  @override
  String get els_stimmt => 'matches';

  @override
  String get els_stimmt_nicht => 'does not match';

  @override
  String get els_halt => 'The 12:02 train';

  @override
  String get els_halt_wartet =>
      'The station is finished. Twenty-three people stand on the platform, holding their breath. Only the signal still says go, as it does every day. It is up to you to pull the lever.';

  @override
  String get els_halt_kommt => 'Here it comes. Pull the lever down!';

  @override
  String get els_halt_vorbei =>
      'Straight through, as always. “It will be back tomorrow,” says Henrietta Magpie. “That much is certain.”';

  @override
  String get els_halt_bremst => 'It is braking.';

  @override
  String get els_halt_steht =>
      'Two minutes past twelve. The train has stopped. Nobody says a word, there is only the hiss of steam. Then a door opens.';

  @override
  String get els_halt_bereit => 'I am ready';

  @override
  String get els_halt_morgen => 'Next day at 12:02';

  @override
  String get els_halt_hebel => 'Pull the lever';

  @override
  String get els_halt_tuer => 'Walk to the door';

  @override
  String els_weiter(String stadt) {
    return 'Carry on in $stadt';
  }

  @override
  String get els_erster => 'Start the job';

  @override
  String els_naechster(int k) {
    return 'Next case, chapter $k';
  }

  @override
  String get els_frei => 'Free chase';

  @override
  String get els_brett_gefasst => 'CAUGHT';

  @override
  String get els_brett_km => 'KILOMETRES';

  @override
  String get els_gruss_neu =>
      '“You are the new recruit? Keep your coat on. The train does not wait either.”';

  @override
  String get els_gruss_ende =>
      '“It has gone quiet. A little too quiet. But there is always one more feather lying about.”';

  @override
  String els_gruss(String satz) {
    return '“$satz”';
  }

  @override
  String get els_gruss_0 =>
      'Eleven telegrams came in last night. Two of them make sense.';

  @override
  String get els_gruss_1 =>
      'Take a sandwich. The dining car has nothing left but opinions.';

  @override
  String get els_gruss_2 =>
      'Trains do not wait. Magpies do not either. Nor, incidentally, do I.';

  @override
  String get els_gruss_3 =>
      'If somebody is nice to you, take a look at their collar.';

  @override
  String get els_tagesjagd => 'Chase of the day';

  @override
  String get els_tagesjagd_text =>
      'The same magpie for everyone, until midnight.';

  @override
  String get els_tagesjagd_fertig => 'Done. There is a new one tomorrow.';

  @override
  String get els_akten => 'The cases';

  @override
  String els_akten_stand(int n, int von) {
    return '$n of $von chapters solved';
  }

  @override
  String get els_akten_text =>
      'Ten chapters of three chases each. Two captures open the next one.';

  @override
  String els_kapitel_zu(int k) {
    return 'Chapter $k, still locked';
  }

  @override
  String els_kapitel_fall(int k, int n) {
    return 'Chapter $k, case $n';
  }

  @override
  String els_tatort(String stadt) {
    return 'Scene of the crime: $stadt';
  }

  @override
  String get els_offen_fall => 'Something is missing here.';

  @override
  String els_frei_text(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n levels open, a different route every time',
      one: 'One level open, a different route every time',
    );
    return '$_temp0';
  }

  @override
  String get els_frei_unter => 'Who runs where is drawn afresh every time.';

  @override
  String get els_auslosen => 'Draw a chase';

  @override
  String els_stufe(int n) {
    return 'Level $n';
  }

  @override
  String els_stufe_weg(int n, int leute) {
    return 'Across $n cities, $leute people on the train.';
  }

  @override
  String els_stufe_verkleidet(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'The magpie wears a disguise, $n things will not match.',
      one: 'The magpie wears a disguise, one thing will not match.',
    );
    return '$_temp0';
  }

  @override
  String els_stufe_helfer(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n people along the way tell fibs. Watch for feathers.',
      one: 'Somebody along the way tells fibs. Watch for feathers.',
    );
    return '$_temp0';
  }

  @override
  String els_stufe_zu(int k) {
    return 'First catch two magpies in chapter $k.';
  }

  @override
  String get els_regal => 'Lost property';

  @override
  String els_regal_stand(int n, int von) {
    return '$n of $von items recovered';
  }

  @override
  String get els_regal_text => 'Everything you have brought back. Tap an item.';

  @override
  String els_fehlt(String stadt) {
    return '$stadt: nothing found yet';
  }

  @override
  String get els_kartei => 'Card index';

  @override
  String els_kartei_stand(int n, int von) {
    return '$n of $von magpies caught';
  }

  @override
  String get els_kartei_text =>
      'Everyone in the gang. Those you caught will tell you why.';

  @override
  String els_gefasst_name(String name) {
    return '$name, caught';
  }

  @override
  String get els_gefasst_stempel => 'CAUGHT';

  @override
  String els_staedte_stand(int n, int von) {
    return '$n of $von cities visited';
  }

  @override
  String get els_buch => 'The timetable book';

  @override
  String get els_buch_text => 'What happened between the journeys.';

  @override
  String els_blatt(int n, int von) {
    return 'Page $n of $von';
  }

  @override
  String els_blatt_zu(int n) {
    return 'Page $n';
  }

  @override
  String get els_blatt_zu_text => 'Comes with the next chapter.';

  @override
  String get els_zum_auftrag => 'To the assignment';

  @override
  String get els_ins_dienstzimmer => 'To the office';

  @override
  String get els_regel_1 =>
      'Ask around town about the destination and the looks. Every question costs time.';

  @override
  String get els_regel_2 =>
      'Find the city that fits in the guidebook and follow by train.';

  @override
  String get els_regel_3 =>
      'Once you have caught up, pick the magpie out of the train.';

  @override
  String get els_alte_endet => 'This ends the chase that is still going.';

  @override
  String get els_hinfahren => 'Go there';

  @override
  String get els_verpasst => 'Gone';

  @override
  String get els_verpasst_text =>
      '“The train has left. But there is always a sign on the last carriage. After it!”';

  @override
  String get els_gefasst => 'Caught!';

  @override
  String els_gefasst_in(String stadt, String dauer, int km) {
    return 'In $stadt, after $dauer and $km kilometres.';
  }

  @override
  String els_tage_stunden(int t, int h) {
    String _temp0 = intl.Intl.pluralLogic(
      h,
      locale: localeName,
      other: '$h hours',
      one: 'one hour',
    );
    String _temp1 = intl.Intl.pluralLogic(
      h,
      locale: localeName,
      other: '$h hours',
      one: 'one hour',
    );
    String _temp2 = intl.Intl.pluralLogic(
      h,
      locale: localeName,
      other: '$h hours',
      one: 'one hour',
    );
    String _temp3 = intl.Intl.pluralLogic(
      t,
      locale: localeName,
      other: '$t days and $_temp0',
      one: 'one day and $_temp1',
      zero: '$_temp2',
    );
    return '$_temp3';
  }

  @override
  String get els_beute_neu => 'New in lost property';

  @override
  String get els_beute_zurueck => 'Back where it belongs';

  @override
  String els_neues_kapitel(int k) {
    return 'On to chapter $k';
  }

  @override
  String get els_noch_eine => 'Another chase';

  @override
  String get els_verschicken => 'Pass it on';

  @override
  String els_verschicken_text(
    String von,
    String nach,
    String dauer,
    String sterne,
  ) {
    return 'The Magpies: chased from $von to $nach, caught after $dauer. $sterne Can you do it faster?';
  }

  @override
  String get els_entwischt => 'Got away';

  @override
  String get els_nochmal => 'Try it again';

  @override
  String get els_so_war_es => 'This was the route';

  @override
  String els_es_war(String name) {
    return 'It was $name.';
  }

  @override
  String get els_zeile =>
      'By night train across Europe, on the heels of a polite gang of thieves.';

  @override
  String get els_marke => 'Solo, right across Europe';

  @override
  String get els_hinterher => 'Carry on chasing';

  @override
  String get els_antreten => 'Start the job';

  @override
  String els_plakat_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n magpies caught',
      one: 'One magpie caught',
    );
    return '$_temp0';
  }

  @override
  String get els_klopf_an =>
      'What you know cannot be seen. Knock and listen closely.';

  @override
  String get vog_titel => 'Flight Risk';

  @override
  String get vog_w_klar => 'clear';

  @override
  String get vog_w_sturm => 'storm';

  @override
  String get vog_w_schnee => 'snow';

  @override
  String get vog_w_nebel => 'fog';

  @override
  String get vog_w_mond => 'full moon';

  @override
  String get vog_w_klar_text => 'Clear night, everything runs.';

  @override
  String get vog_w_sturm_text => 'Storm at sea, no ship sails.';

  @override
  String get vog_w_schnee_text => 'Snow, the white lines are closed.';

  @override
  String get vog_w_nebel_text => 'Fog, nobody sees how she travels.';

  @override
  String get vog_w_mond_text => 'Full moon, people see which way she goes.';

  @override
  String get vog_k_maske => 'Disguise';

  @override
  String get vog_k_tauch => 'Lie low';

  @override
  String get vog_k_taube => 'Pigeon';

  @override
  String get vog_k_feder => 'False feather';

  @override
  String get vog_k_karte => 'False ticket';

  @override
  String get vog_k_zeitung => 'Bought all the papers';

  @override
  String get vog_k_maske_text =>
      'Whoever comes to your city tomorrow will not recognise you.';

  @override
  String get vog_k_tauch_text => 'You stay where you are tonight.';

  @override
  String get vog_k_taube_text =>
      'The pigeon fetches the piece from the city next door. Everyone will think you were there.';

  @override
  String get vog_k_feder_text =>
      'In a city of your choice they will say you were there last night.';

  @override
  String get vog_k_karte_text =>
      'At the counter they say ship instead of train, and train instead of ship.';

  @override
  String get vog_k_zeitung_text => 'The theft is in the paper a day later.';

  @override
  String get vog_gestern => 'last night';

  @override
  String vog_vor(int n) {
    return '$n nights ago';
  }

  @override
  String get vog_s_nebel => 'Fog at the station. Nobody saw how she travelled.';

  @override
  String get vog_s_bahn => 'At the counter: she took the train, one line.';

  @override
  String get vog_s_schiff => 'At the counter: she took the ship, one line.';

  @override
  String get vog_s_nachtzug =>
      'At the counter: she was on the night train, two lines.';

  @override
  String get vog_s_nirgends => 'No ticket sold. She stayed where she was.';

  @override
  String get vog_s_sprung =>
      'Nobody knows where she is now. She may have got as far as three lines.';

  @override
  String vog_s_richtung(String richtung) {
    return 'In the moonlight she was seen heading $richtung.';
  }

  @override
  String vog_vorhersage(String was) {
    return 'Next night: $was';
  }

  @override
  String vog_nacht_von(int n, int alle) {
    return 'Night $n of $alle';
  }

  @override
  String vog_beute_von(int n, int alle) {
    return '$n of $alle pieces stolen';
  }

  @override
  String vog_entwischt_noch(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'She can still slip away $n times',
      one: 'She can still slip away once',
    );
    return '$_temp0';
  }

  @override
  String get vog_blatt => 'The Early Post';

  @override
  String vog_nach_nacht(int n) {
    return 'after night $n';
  }

  @override
  String vog_fehlt(String stadt, String was) {
    return '$stadt is missing $was.';
  }

  @override
  String get vog_ans_brett => 'To the board';

  @override
  String get vog_sucht_linie => 'Which line should be closed?';

  @override
  String get vog_sucht_stadt => 'Which city should take a look?';

  @override
  String vog_steht(String wer, String stadt) {
    return '$wer is in $stadt. Where to?';
  }

  @override
  String vog_ist_da(String wer, String stadt) {
    return '$wer is in $stadt.';
  }

  @override
  String get vog_alle_da => 'Everyone has arrived.';

  @override
  String get vog_doch_nicht => 'Never mind';

  @override
  String get vog_schranke_zu => 'Close the barrier';

  @override
  String get vog_telegramm => 'Telegram';

  @override
  String vog_telegramm_nach(String stadt) {
    return 'Telegram to $stadt';
  }

  @override
  String vog_nach(String stadt) {
    return 'To $stadt';
  }

  @override
  String vog_nach_greif(String stadt) {
    return 'To $stadt and take it';
  }

  @override
  String vog_sonderzug(String stadt) {
    return 'Special train to $stadt';
  }

  @override
  String vog_nachtzug(String stadt) {
    return 'Night train to $stadt';
  }

  @override
  String get vog_bleiben => 'Wait here';

  @override
  String get vog_nacht_werden => 'Night falls';

  @override
  String get vog_notizbuch => 'Notebook: where can she be?';

  @override
  String get vog_sucht_feder => 'Where should the feather lie?';

  @override
  String get vog_spring => 'By a hair! Where to, across the roofs?';

  @override
  String get vog_spring_text =>
      'Your last piece is gone. You can get as far as three lines unseen.';

  @override
  String vog_spring_los(String stadt) {
    return 'Across the roofs to $stadt';
  }

  @override
  String get vog_erster => 'Where do you strike first?';

  @override
  String vog_erster_los(String stadt) {
    return '$stadt first';
  }

  @override
  String vog_wohin(String stadt) {
    return 'You are in $stadt. Where to tonight?';
  }

  @override
  String vog_gefahr(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n figures can be here tomorrow.',
      one: 'One figure can be here tomorrow.',
    );
    return '$_temp0';
  }

  @override
  String vog_zugreifen(String was) {
    return 'Take it: $was';
  }

  @override
  String get vog_aermel => 'Up your sleeve, once each';

  @override
  String vog_karten(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n night train tickets left: two lines in one go',
      one: 'One night train ticket left: two lines in one go',
      zero: 'No night train ticket left',
    );
    return '$_temp0';
  }

  @override
  String get vog_feder_wo => 'Tap a city';

  @override
  String vog_feder_nach(String stadt) {
    return 'Feather to $stadt';
  }

  @override
  String get vog_waehle => 'Tap a city';

  @override
  String get vog_unter =>
      'One magpie, all of Europe, and the railway police close behind.';

  @override
  String get vog_1 =>
      'One person is the magpie. Every night she moves on in secret and takes what shines.';

  @override
  String get vog_2 =>
      'The railway police move by day and ask around: when was she here? How did she leave?';

  @override
  String get vog_3 =>
      'Whoever arrives in the same city has got her. Once she has all the pieces, she has won.';

  @override
  String get vog_hin => 'Spread out the map';

  @override
  String get vog_weiter => 'Continue';

  @override
  String get vog_erster_abend => 'The first winter evening';

  @override
  String get vog_naechster_abend => 'The next winter evening';

  @override
  String get vog_abende => 'Twelve winter evenings';

  @override
  String vog_abende_text(int n, int alle) {
    return 'Snowed in at the waiting room, $n of $alle evenings played';
  }

  @override
  String get vog_abende_unter =>
      'The train is stuck in the snow, and in the lost property office lay an old board game.';

  @override
  String vog_abend_nr(int n) {
    return 'Evening $n';
  }

  @override
  String get vog_abend_zu => 'Comes after the evening before.';

  @override
  String vog_du_elster(String wer) {
    return 'You are the magpie, against $wer';
  }

  @override
  String vog_du_polizei(String wer) {
    return 'You lead the railway police, against $wer';
  }

  @override
  String get vog_nachlesen => 'Read it again';

  @override
  String vog_seite_elster(int beute, int naechte) {
    return 'sits opposite you. You are the magpie and need $beute pieces in $naechte nights.';
  }

  @override
  String vog_seite_polizei(int n, int beute) {
    return 'plays the magpie and wants $beute pieces. You lead $n people from the railway police.';
  }

  @override
  String get vog_tag => 'Board of the day';

  @override
  String get vog_tag_elster =>
      'The same for everyone today. You are the magpie.';

  @override
  String get vog_tag_polizei =>
      'The same for everyone today. You lead the police.';

  @override
  String get vog_tag_fertig => 'Played for today. You can always go again.';

  @override
  String get vog_frei => 'Free board';

  @override
  String get vog_frei_text =>
      'Drawn afresh every time, on whichever side you like.';

  @override
  String get vog_gruppe => 'Play together';

  @override
  String get vog_gruppe_text =>
      'Two to six people, on one device or each on their own';

  @override
  String get vog_gruppe_unter =>
      'One person runs, everybody else puts their heads together out loud.';

  @override
  String get vog_ein_text =>
      'The device lies in the middle. Only at night the magpie takes it, and everybody else looks away.';

  @override
  String get vog_deine_seite => 'Your side';

  @override
  String get vog_polizei => 'Railway police';

  @override
  String get vog_elster => 'Magpie';

  @override
  String get vog_wie_viele => 'Police figures';

  @override
  String get vog_wie_schlau => 'How well does the other side play?';

  @override
  String get vog_schlau_0 => 'dreamy';

  @override
  String get vog_schlau_1 => 'awake';

  @override
  String get vog_schlau_2 => 'crafty';

  @override
  String get vog_schlau_3 => 'up to every trick';

  @override
  String get vog_wer_elster => 'Who is the magpie?';

  @override
  String get vog_das_los => 'Draw lots';

  @override
  String get vog_leichter => 'Who should have it easier?';

  @override
  String get vog_leicht_elster => 'the magpie';

  @override
  String get vog_leicht_niemand => 'nobody';

  @override
  String get vog_leicht_polizei => 'the police';

  @override
  String get vog_mit_notizbuch => 'Notebook allowed: shows where she can be';

  @override
  String vog_ist_elster(String wer) {
    return '$wer is the magpie';
  }

  @override
  String get vog_ruht_text =>
      'Without a magpie or without police it cannot go on. Once somebody returns, you carry on.';

  @override
  String get vog_polizei_zieht => 'The railway police are on their way';

  @override
  String vog_elster_zieht(String wer) {
    return '$wer is moving through the night';
  }

  @override
  String vog_wartet_auf(String wer) {
    return 'Still on the move: $wer';
  }

  @override
  String get vog_nochmal => 'Play again';

  @override
  String get vog_neues_brett => 'New board';

  @override
  String get vog_verschicken => 'Share';

  @override
  String vog_teilen(String tag, String seite, String sterne, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n nights',
      one: 'one night',
    );
    return 'Flight Risk, board of $tag: $seite $sterne, $_temp0. And you?';
  }

  @override
  String get vog_gewonnen => 'You won!';

  @override
  String get vog_verloren => 'Not this time';

  @override
  String get vog_a_gefasst => 'Caught!';

  @override
  String get vog_a_umstellt => 'Surrounded!';

  @override
  String get vog_a_entkommen => 'Flown away!';

  @override
  String get vog_a_verstrichen => 'Winter is over';

  @override
  String vog_a_gefasst_text(String stadt, int n) {
    return 'It ended in $stadt, on night $n.';
  }

  @override
  String vog_a_umstellt_text(String stadt) {
    return 'There was no way out of $stadt any more.';
  }

  @override
  String vog_a_entkommen_text(int n) {
    return 'All pieces together, on night $n.';
  }

  @override
  String vog_a_verstrichen_text(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'The magpie was still $n pieces short.',
      one: 'The magpie was still one piece short.',
    );
    return '$_temp0';
  }

  @override
  String vog_f_anfang(String stadt) {
    return 'It begins in $stadt.';
  }

  @override
  String vog_f_bleibt(String stadt) {
    return 'She lies low in $stadt.';
  }

  @override
  String vog_f_nachtzug(String ueber, String stadt) {
    return 'By night train via $ueber to $stadt.';
  }

  @override
  String vog_f_sprung(String stadt) {
    return 'Across the roofs to $stadt.';
  }

  @override
  String vog_f_schiff(String stadt) {
    return 'By ship to $stadt.';
  }

  @override
  String vog_f_bahn(String stadt) {
    return 'By train to $stadt.';
  }

  @override
  String vog_f_nimmt(String was) {
    return 'Gone: $was.';
  }

  @override
  String vog_f_kniff(String was) {
    return 'Up her sleeve: $was.';
  }

  @override
  String get vog_f_fast => 'And caught by a hair!';

  @override
  String get vog_f_zurueck => 'Back one night';

  @override
  String get vog_f_vor => 'On one night';

  @override
  String get vog_f_halt => 'Pause';

  @override
  String get vog_f_spiel => 'Play';

  @override
  String vog_z_km(int km) {
    return '$km kilometres across Europe';
  }

  @override
  String vog_z_knapp(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'On $n nights someone from the police slept right next door.',
      one: 'On one night someone from the police slept right next door.',
    );
    return '$_temp0';
  }

  @override
  String vog_z_feder(String wer) {
    return '$wer fell for the false feather.';
  }

  @override
  String get vog_rat_p1 =>
      'Tap a bright city, then the button. Move towards where she was last.';

  @override
  String get vog_rat_p2 =>
      'The flags show on which night she was there. Wherever someone arrives, they ask around.';

  @override
  String get vog_rat_p3 =>
      'Every figure has a skill and can use it twice. The notebook shows where she could be.';

  @override
  String get vog_rat_p4 =>
      'Spread out: one figure next to every city she could flee to.';

  @override
  String get vog_rat_e1 =>
      'Start where nobody is near. The first theft is in the paper tomorrow.';

  @override
  String get vog_rat_e2 =>
      'Now everyone knows where you were. Off you go, best by night train.';

  @override
  String get vog_rat_e3 =>
      'Where there is a warning, someone can arrive tomorrow. Better take a detour.';

  @override
  String get vog_rat_e4 =>
      'Do not take things straight away everywhere: without a theft nobody knows where you are.';

  @override
  String get vog_ruf_hierher => 'Everyone to me!';

  @override
  String get vog_ruf_norden => 'I think north';

  @override
  String get vog_ruf_sueden => 'I think south';

  @override
  String get vog_ruf_spur => 'The trail is hot';

  @override
  String get vog_ruf_feder => 'False feather!';

  @override
  String get altstadt_buch_leute =>
      'Pick someone on the left. What you already know will be written here.';

  @override
  String get altstadt_buch_fotos =>
      'Your first picture will soon be stuck in here. Take the camera out with you.';

  @override
  String get altstadt_buch_noch_nichts =>
      'No story yet. Have a chat, and what you hear will be written down here.';

  @override
  String get altstadt_buch_nichts_erledigt =>
      'This is where you note down what is done.';

  @override
  String get altstadt_hingehen => 'Go there';

  @override
  String altstadt_besuch(String wer) {
    return 'You want to see $wer.';
  }

  @override
  String get altstadt_buch_gehoert => 'What you have heard';

  @override
  String get abzeichen_nachtwache => 'Ten Nights Unseen';

  @override
  String get abzeichen_nachtwache_text => 'Finish ten night missions.';

  @override
  String get abzeichen_meisterdieb => 'Burglar with a Badge';

  @override
  String get abzeichen_meisterdieb_text =>
      'Earn all three stars in twelve night missions.';

  @override
  String get abzeichen_schatten => 'Three Steps Behind';

  @override
  String get abzeichen_schatten_text => 'Finish all ten tailing jobs.';

  @override
  String get abzeichen_gefallen => 'One Good Turn';

  @override
  String get abzeichen_gefallen_text =>
      'Do twenty favours for the people of the old town.';

  @override
  String get abzeichen_album => 'Say Cheese';

  @override
  String get abzeichen_album_text => 'Put forty pictures in your town album.';

  @override
  String get abzeichen_magnet => 'Getting to the Bottom of It';

  @override
  String get abzeichen_magnet_text =>
      'Pull twenty-five different finds out of the canal.';

  @override
  String get abzeichen_matt => 'Checkmate';

  @override
  String get abzeichen_matt_text => 'Win a game of chess in the old town.';

  @override
  String get abzeichen_tagesfall => 'A Case a Day';

  @override
  String get abzeichen_tagesfall_text => 'Solve fifteen cases of the day.';

  @override
  String get abzeichen_portier => 'Yes or No?';

  @override
  String get abzeichen_portier_text =>
      'Solve twelve stories at the Hotel Peculiar.';

  @override
  String get abzeichen_schluessel => 'Every Key on Its Hook';

  @override
  String get abzeichen_schluessel_text =>
      'Solve all forty-eight stories at the Hotel Peculiar.';

  @override
  String get abzeichen_ankunft => 'Land Ahoy';

  @override
  String get abzeichen_ankunft_text =>
      'Bring the Cormorant safely into port once.';

  @override
  String get abzeichen_kartei => 'No Ticket';

  @override
  String get abzeichen_kartei_text => 'Catch twenty-five different stowaways.';

  @override
  String get abzeichen_orkan => 'Force Twelve';

  @override
  String get abzeichen_orkan_text => 'Reach port in a force twelve wind.';

  @override
  String get abzeichen_gelogen => 'Lying Through Your Teeth';

  @override
  String get abzeichen_gelogen_text =>
      'Play “The False Alibi” to the end five times.';

  @override
  String get abzeichen_zug => 'I Know That Face';

  @override
  String get abzeichen_zug_text =>
      'Describe the face from the train of the day on seven days.';

  @override
  String get abzeichen_vorhang => 'Curtain Up';

  @override
  String get abzeichen_vorhang_text =>
      'Take five variety nights all the way to the final applause.';

  @override
  String get abzeichen_schlagzeile => 'Headline';

  @override
  String get abzeichen_schlagzeile_text =>
      'Get five rumours onto the front page.';

  @override
  String get abzeichen_stirn => 'Stuck to Your Forehead';

  @override
  String get abzeichen_stirn_text => 'Play “Wanted!” to the end ten times.';

  @override
  String get abzeichen_grubenlicht => 'The Light Stays On';

  @override
  String get abzeichen_grubenlicht_text =>
      'Save three nights in “A Mole in the House”.';

  @override
  String get abzeichen_hausfriede => 'Peace in the House';

  @override
  String get abzeichen_hausfriede_text =>
      'Open all twenty-four cabinets in the House of Unruh.';

  @override
  String get abzeichen_briefpaar => 'Two Halves, One Letter';

  @override
  String get abzeichen_briefpaar_text =>
      'Read both halves of every letter in the House of Unruh.';

  @override
  String get abzeichen_regal => 'Right Across the Shelf';

  @override
  String get abzeichen_regal_text => 'Play eight different table games.';

  @override
  String get abzeichen_stammplatz => 'Regular Seat';

  @override
  String get abzeichen_stammplatz_text =>
      'Enter ten games in the Regulars’ book.';

  @override
  String get abzeichen_hinterzimmer => 'The Back Room Is Full';

  @override
  String get abzeichen_hinterzimmer_text =>
      'Complete all twenty-four of the Regulars’ goals.';

  @override
  String get abzeichen_anfang => 'For Starters';

  @override
  String get abzeichen_nah => 'Nearly There';

  @override
  String get abzeichen_gruppe_geschichte => 'The Long Story';

  @override
  String get abzeichen_gruppe_stadt => 'Office, Night and Old Town';

  @override
  String get abzeichen_gruppe_knobeln => 'To Puzzle Over';

  @override
  String get abzeichen_gruppe_ton => 'Sound and Film';

  @override
  String get abzeichen_gruppe_tisch => 'At the Table';

  @override
  String stamm_weitere(int n) {
    return '$n more';
  }

  @override
  String get kal_titel => 'The Tear-Off Calendar';

  @override
  String get kal_wand => 'Lost Property';

  @override
  String get kal_wand_unter => 'What is gone is mostly here.';

  @override
  String get kal_morgen => 'This one is not due until tomorrow.';

  @override
  String get kal_tag_nr => 'Day';

  @override
  String get kal_auftrag =>
      'Three notes for today, each from a different corner of the city. One will do, then the sheet may come off.';

  @override
  String get kal_reif =>
      'The sheet is ready. Pull it down, there is something waiting on the back.';

  @override
  String get kal_noch_nicht =>
      'It is holding on. Finish one of the three notes first.';

  @override
  String get kal_ab_mehr =>
      'The sheet is off. The other notes stay up until midnight.';

  @override
  String get kal_feierabend =>
      'All done. Today the calendar hangs from a golden nail.';

  @override
  String get kal_abreissen => 'Tear it off';

  @override
  String get kal_schon_ab => 'Torn off for today';

  @override
  String get kal_rueckseite => 'Look at the back';

  @override
  String get kal_rueck_titel => 'On the Back';

  @override
  String get kal_aufgaben => 'To the notes';

  @override
  String get kal_mehr => 'More in The Lantern';

  @override
  String get kal_erledigt => 'Done';

  @override
  String get kal_buch => 'The Finds Book';

  @override
  String get kal_kolb => 'Bruno Kolb, lost property';

  @override
  String get kal_wem => 'Whose is it?';

  @override
  String get kal_richtig => 'Back with the right person!';

  @override
  String get kal_falsch => 'Just missed. Kolb noticed in time.';

  @override
  String get kal_abgeholt => 'Collected';

  @override
  String get kal_nicht_meins => 'Not mine';

  @override
  String get kal_wartet => 'Still waiting for someone';

  @override
  String get kal_wort => 'The Crossword';

  @override
  String get kal_wort_text =>
      'A grid, a pencil and one final word in today’s Lantern.';

  @override
  String get kal_mond_neu => 'new\nmoon';

  @override
  String get kal_mond_voll => 'full\nmoon';

  @override
  String get kal_mond_zu => 'waxing';

  @override
  String get kal_mond_ab => 'waning';

  @override
  String get kal_wt_1 => 'Monday';

  @override
  String get kal_wt_2 => 'Tuesday';

  @override
  String get kal_wt_3 => 'Wednesday';

  @override
  String get kal_wt_4 => 'Thursday';

  @override
  String get kal_wt_5 => 'Friday';

  @override
  String get kal_wt_6 => 'Saturday';

  @override
  String get kal_wt_7 => 'Sunday';

  @override
  String get kal_mon_1 => 'January';

  @override
  String get kal_mon_2 => 'February';

  @override
  String get kal_mon_3 => 'March';

  @override
  String get kal_mon_4 => 'April';

  @override
  String get kal_mon_5 => 'May';

  @override
  String get kal_mon_6 => 'June';

  @override
  String get kal_mon_7 => 'July';

  @override
  String get kal_mon_8 => 'August';

  @override
  String get kal_mon_9 => 'September';

  @override
  String get kal_mon_10 => 'October';

  @override
  String get kal_mon_11 => 'November';

  @override
  String get kal_mon_12 => 'December';

  @override
  String kal_tag_noch(int tage) {
    return '$tage left';
  }

  @override
  String kal_minuten(int minuten) {
    return 'About $minuten minutes';
  }

  @override
  String kal_buch_knopf(int zahl) {
    return 'Finds book ($zahl)';
  }

  @override
  String kal_fund_nr(int nr) {
    return 'Find no. $nr';
  }

  @override
  String kal_buch_text(int da, int alle, int richtig) {
    return '$da of $alle finds are entered, and you returned $richtig of them at the first try. Every calendar sheet adds one more.';
  }

  @override
  String kal_sagt(String text) {
    return '“$text”';
  }

  @override
  String get abzeichen_kalenderblatt => 'A Week Thinner';

  @override
  String get abzeichen_kalenderblatt_text =>
      'Tear seven sheets off the calendar.';

  @override
  String get abzeichen_finderlohn => 'Finder’s Reward';

  @override
  String get abzeichen_finderlohn_text =>
      'Return twenty-four finds to the right person at the first try.';

  @override
  String get kal_kurz => 'Calendar sheet';

  @override
  String get kal_kurz_dazu => 'Three small tasks for today';

  @override
  String get auftakt_losgehen => 'Set off';

  @override
  String get auftakt_hinweis_taste => 'Hold D or →, or click on the street.';

  @override
  String get auftakt_hinweis_finger =>
      'Hold your finger on the street to walk.';

  @override
  String get auftakt_brief_auf => 'Open the letter';

  @override
  String get auftakt_brief_weg => 'Put it away';

  @override
  String get auftakt_laeuten => 'Ring the bell';

  @override
  String get auftakt_nochmal => 'Ring once more';

  @override
  String get auftakt_eintreten => 'Go in';

  @override
  String get auftakt_ueberspringen => 'Skip';

  @override
  String get ankunft_weiter => 'Continue';

  @override
  String get ankunft_halten_taste => 'Hold D or →, or hold the mouse button.';

  @override
  String get ankunft_halten_finger => 'Hold your finger on the picture.';

  @override
  String get ankunft_wischen_maus => 'Drag the mouse across the picture.';

  @override
  String get ankunft_wischen_finger => 'Wipe your finger across the picture.';

  @override
  String get ankunft_rm_bitten => 'Ask politely';

  @override
  String get ankunft_rm_bitte =>
      'Please.|If you would be so kind.|Dear moor, please!';

  @override
  String get ankunft_rm_umdrehen => 'Turn the card over';

  @override
  String get ankunft_rm_scheibe => 'Wipe the window';

  @override
  String get ankunft_ne_warten => 'Wait';

  @override
  String get ankunft_ne_niesen => 'Sneeze';

  @override
  String get ankunft_sg_prospekt => 'Open the brochure';

  @override
  String get ankunft_sg_sieben => 'Sift the sand';

  @override
  String get ankunft_sg_wegsehen => 'Look away';

  @override
  String get ankunft_bp_koffer => 'Open the suitcase';

  @override
  String get ankunft_bp_klopfen => 'Knock on the sign';

  @override
  String get ankunft_gw_hinauf => 'Climb up';

  @override
  String get ankunft_gw_winken => 'Wave back';

  @override
  String get ankunft_gw_lupe => 'Use the magnifying glass';

  @override
  String get ankunft_gw_glueckauf => 'Say “Glück auf”';

  @override
  String get ankunft_sk_umschlag => 'Open the envelope';

  @override
  String get ankunft_sk_hut => 'Brush the hat';

  @override
  String get ankunft_sk_teller => 'One more plate';

  @override
  String get ankunft_sk_fragen => 'Finally ask';

  @override
  String get ankunft_sk_frage => 'Tell me, why exactly am I …';

  @override
  String get ankunft_ss_einsteigen => 'Get in';

  @override
  String get ankunft_ss_hinauf => 'Ride up';

  @override
  String get ankunft_ss_raten => 'Give some advice';

  @override
  String get ankunft_ss_stuhl => 'Set up the folding chair';

  @override
  String get ankunft_ss_rat1 => 'Gloves on before you touch the phone.';

  @override
  String get ankunft_ss_rat2 => 'Nobody eats at a crime scene.';

  @override
  String get ankunft_ss_rat3 => 'And the footprints stay where they are.';

  @override
  String get ankunft_ss_dunkel => 'Are you afraid of the dark?';

  @override
  String get ankunft_af_mappe => 'Open the folder';

  @override
  String get ankunft_af_preis => 'Tear off the price tag';

  @override
  String get ankunft_af_still => 'Hold still';

  @override
  String get ankunft_af_schild => 'Evenrest Gardens';

  @override
  String get ankunft_af_betrag => '9.90';

  @override
  String get vog_tag_text =>
      'A flight across Europe. Today everyone gets the same board.';

  @override
  String get but_titel => 'The Butler Did It!';

  @override
  String get but_unter =>
      'A bell rings, the whole house is waiting, and you have five seconds.';

  @override
  String get but_1 => 'A bell rings, a word appears, and you do it at once.';

  @override
  String get but_2 =>
      'You have four white gloves. Whenever something goes wrong, one of them gets a stain.';

  @override
  String get but_3 =>
      'It gets faster and faster. At the end the main course is waiting.';

  @override
  String get but_abende => 'Twelve evenings';

  @override
  String but_abende_text(int n, int von) {
    return '$n of $von evenings served';
  }

  @override
  String get but_abende_unter =>
      'In every house something disappears. And of course the butler did it.';

  @override
  String get but_erster => 'To the trial shift';

  @override
  String get but_naechster => 'To the next evening';

  @override
  String but_abend_nr(int n) {
    return 'Evening $n';
  }

  @override
  String get but_abend_zu => 'This house has not rung yet.';

  @override
  String get but_tag => 'Shift of the day';

  @override
  String get but_tag_text => 'Today the same bells ring everywhere.';

  @override
  String get but_tag_fertig => 'You have served for today.';

  @override
  String get but_ohneende => 'Overtime';

  @override
  String get but_ohneende_text => 'No end, until every glove is stained.';

  @override
  String but_ohneende_rekord(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n bells',
      one: 'one bell',
    );
    return 'Your record: $_temp0';
  }

  @override
  String get but_uebung => 'Practice room';

  @override
  String but_uebung_text(int n, int von) {
    return '$n of $von tasks mastered';
  }

  @override
  String get but_uebung_unter =>
      'One task, over and over. Three mistakes are allowed.';

  @override
  String but_reihe(int n) {
    return 'Best run: $n';
  }

  @override
  String get but_nie => 'Not mastered yet';

  @override
  String get but_unbekannt => 'Has not rung yet';

  @override
  String get but_reihum => 'Pass it round';

  @override
  String get but_reihum_text =>
      'Two to eight people, one device, and the bells keep getting faster.';

  @override
  String get but_reihum_unter =>
      'Whoever is up has a few seconds. Then pass it on quickly. Three stains and you are out.';

  @override
  String get but_duell => 'Duel';

  @override
  String get but_duell_text =>
      'Two people, one device, the same task at the same time.';

  @override
  String get but_duell_unter =>
      'Doing it earns one point, doing it faster earns two. First to ten wins.';

  @override
  String get but_duell_tisch =>
      'Lay the device between you. The person opposite plays on the upper half.';

  @override
  String get but_duell_tasten =>
      'Left: W, A, S, D and space. Right: arrows and Enter.';

  @override
  String get but_gemaechlich => 'Leisurely service';

  @override
  String get but_gemaechlich_text =>
      'Everything runs slower. You still earn stars.';

  @override
  String get but_pause => 'Short break';

  @override
  String get but_pause_text => 'The bells are holding still.';

  @override
  String get but_weiter => 'Continue';

  @override
  String get but_feierabend => 'Call it a night';

  @override
  String but_zahl(int n, int von) {
    return 'Bell $n of $von';
  }

  @override
  String but_klingel(int n) {
    return 'Bell $n';
  }

  @override
  String get but_schneller => 'Faster!';

  @override
  String get but_an_die_glocken => 'To the bells';

  @override
  String but_vermisst(String ding) {
    return 'Missing: $ding';
  }

  @override
  String get but_nochmal => 'Once more';

  @override
  String get but_hilfe => 'Someone quietly tidies up';

  @override
  String get but_hilfe_text => 'The story goes on, but this earns no stars.';

  @override
  String get but_rekord_neu => 'New record!';

  @override
  String but_geschafft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n bells answered',
      one: 'One bell answered',
      zero: 'No bells answered',
    );
    return '$_temp0';
  }

  @override
  String but_flecken(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n stains',
      one: 'One stain',
      zero: 'Not a single stain',
    );
    return '$_temp0';
  }

  @override
  String get but_zeugnis => 'Letter of reference';

  @override
  String but_zeugnis_agentur(String name) {
    return '$name’s Agency';
  }

  @override
  String get but_zeugnis_motto => 'Composure, even when the roof is on fire';

  @override
  String but_zeugnis_kopf(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Has served at $n bells in our employ.',
      one: 'Has served at one bell in our employ.',
    );
    return '$_temp0';
  }

  @override
  String get but_klartext => 'In plain words:';

  @override
  String get but_teilen => 'Send the letter';

  @override
  String get but_teilen_text =>
      'My letter of reference as a butler. What does yours say?';

  @override
  String but_teilen_tag(String tag, String sterne) {
    return 'Shift of the day, $tag: $sterne And you?';
  }

  @override
  String but_dran(String name) {
    return '$name, the bell!';
  }

  @override
  String get but_nehmen => 'Tap as soon as you have the device';

  @override
  String but_raus(String name) {
    return '$name has run out of gloves';
  }

  @override
  String but_sieger(String name) {
    return '$name keeps a clean pair of gloves';
  }

  @override
  String get but_sieger_text => 'Everyone else helps with the washing up.';

  @override
  String but_punkte(int a, int b) {
    return '$a to $b';
  }

  @override
  String get but_beide => 'Both just as fast';

  @override
  String get but_du_schneller => 'Faster! Two points';

  @override
  String get but_du_auch => 'Done, one point';

  @override
  String get but_du_nicht => 'Missed';

  @override
  String but_duell_sieg(String name) {
    return '$name wins the duel';
  }

  @override
  String get but_revanche => 'Rematch';

  @override
  String get but_schluss => 'Read the ending again';

  @override
  String get but_wer => 'Who is playing?';

  @override
  String get but_zeile =>
      'A bell rings, you have five seconds, and then it rings again. Forty-two tiny tasks, coming faster and faster.';

  @override
  String get but_marke => 'Alone, as a pair or up to eight people';

  @override
  String get but_hin => 'The bell is ringing';

  @override
  String but_plakat_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n shifts',
      one: 'One shift',
    );
    return '$_temp0';
  }

  @override
  String get but_tag_schein =>
      'Twelve tasks and a main course. Today the same bells ring everywhere.';

  @override
  String get abzeichen_haltung => 'Composure!';

  @override
  String get abzeichen_haltung_text =>
      'Serve on all twelve evenings of “The Butler Did It!”.';

  @override
  String get abzeichen_weste => 'Spotless';

  @override
  String get abzeichen_weste_text =>
      'Finish six evenings of “The Butler Did It!” without a single stain.';

  @override
  String get abzeichen_dauerklingeln => 'Forever Ringing';

  @override
  String get abzeichen_dauerklingeln_text =>
      'Answer forty bells in one shift of overtime.';

  @override
  String get ankunft_g2_nageln => 'Nail up the sign';

  @override
  String get ankunft_g2_zeichnen => 'Draw a candlestick';

  @override
  String get ankunft_g2_geben => 'Hand it over';

  @override
  String get ankunft_g2_tasche => 'Reach into your pocket';

  @override
  String get ankunft_g3_zaehlen => 'Count the steps';

  @override
  String get ankunft_g3_verzeihung => 'I beg your pardon.';

  @override
  String get ankunft_g3_oeffnen => 'Open the door';

  @override
  String get ankunft_g3_schild => 'Agency';

  @override
  String get ankunft_g3_sender => 'Find the station';

  @override
  String get ankunft_g3_legen => 'Put them side by side';

  @override
  String get ankunft_g3_spitzen => 'Sharpen a pencil';

  @override
  String get ankunft_g4_blaettern => 'Turn the page';

  @override
  String get ankunft_g4_taschentuch => 'Hand over a handkerchief';

  @override
  String get ankunft_g4_lauschen => 'Listen';

  @override
  String get ankunft_g4_ausschalten => 'Switch it off';

  @override
  String get ankunft_g4_abstauben => 'Dust it';

  @override
  String get ankunft_g4_kaffee => 'Pour coffee';

  @override
  String get ankunft_g5_stapfen => 'Trudge through the snow';

  @override
  String get ankunft_g5_leuchten => 'Shine the torch';

  @override
  String get ankunft_g5_umdrehen => 'Turn it over';

  @override
  String get ankunft_g5_doch => 'Oh yes.';

  @override
  String get ankunft_g5_klopfen => 'Knock';

  @override
  String get ankunft_g5_museum => 'MUSEUM';

  @override
  String get ankunft_g5_gruss => 'Good evening, snow.';

  @override
  String get ankunft_g6_halten => 'Hold the crate';

  @override
  String get ankunft_g6_kiste => 'GOLDLEAF';

  @override
  String get ankunft_g6_fragen => 'Look it up';

  @override
  String get ankunft_g6_schalter => 'WINDOW 1';

  @override
  String get ankunft_g6_kilo => '38 kg';

  @override
  String get ankunft_g6_verboten => 'Is that forbidden?';

  @override
  String get ankunft_g6_nein => 'No.';

  @override
  String get ankunft_g6_warum => 'Ask why';

  @override
  String get ankunft_g6_schnell => 'Imstayingheresafetravels!';

  @override
  String get ankunft_g6_wa => 'Wh…';

  @override
  String get ankunft_g6_waru => 'Why d…';

  @override
  String get ankunft_g6_warumleise => '… not?';

  @override
  String get ankunft_g6_wischen => 'Wipe the window';

  @override
  String get ankunft_g6_aussteigen => 'Get off';

  @override
  String get ankunft_g7_zuklappen => 'Close the book';

  @override
  String get ankunft_g7_einschenken => 'Pour the coffee';

  @override
  String get ankunft_g7_frage => 'Will you tell me?';

  @override
  String get ankunft_g7_nehmen => 'Take the ticket';

  @override
  String get ankunft_g7_haus => 'LITTLE PLAYHOUSE';

  @override
  String get ankunft_g7_reihe => 'Row two, centre';

  @override
  String get ankunft_g7_datum => 'Thursday, 17 December';

  @override
  String get ankunft_g7_dazu => 'More people';

  @override
  String get ankunft_g7_naalso => 'There we are.';

  @override
  String get ankunft_g7_anstehen => 'Queue up';

  @override
  String get ankunft_g7_abwischen => 'Wipe off the snow';

  @override
  String get ankunft_g8_heben => 'Lift the cup';

  @override
  String get ankunft_g8_stellen => 'Put it back';

  @override
  String get ankunft_g8_recht => 'That suits me';

  @override
  String get ankunft_g8_leise => 'Suits me.';

  @override
  String get ankunft_g8_laut => 'Suits me!';

  @override
  String get ankunft_g8_gehen => 'Fetch the gloves';

  @override
  String get ankunft_g8_hinauf => 'Up the stairs';

  @override
  String get ankunft_g8_schild => 'Agency';

  @override
  String get ankunft_g9_kleben => 'Stick on a stamp';

  @override
  String get ankunft_g9_kontor => 'COUNTING HOUSE';

  @override
  String get ankunft_g9_fehlt => '2 cents short';

  @override
  String get ankunft_g9_absender => 'H. S.\nHillside House\nWard three';

  @override
  String get ankunft_g9_schneiden => 'Cut';

  @override
  String get ankunft_g9_gehen => 'Walk the rest';

  @override
  String get ankunft_g9_tee => 'A sip of tea';

  @override
  String get ankunft_g9_hinterher => 'After her';

  @override
  String get ankunft_g9_haus => 'Hillside House';

  @override
  String get ankunft_g10_vorbei => 'Walk to the front';

  @override
  String get ankunft_g10_anstupsen => 'Nudge them';

  @override
  String get ankunft_g10_aeh => 'Er …';

  @override
  String get ankunft_g10_also => 'So …';

  @override
  String get ankunft_g10_schnee => 'Nice snow.';

  @override
  String get ankunft_g10_waage => 'Onto the scales';

  @override
  String get ankunft_g10_nehmen => 'Take the note';

  @override
  String get ankunft_g10_rampe => 'Loading ramp 2';

  @override
  String get ankunft_g10_schein => 'Freight note';

  @override
  String get ankunft_g10_zerbrechlich => 'fragile';

  @override
  String get ankunft_g10_verderblich => 'perishable';

  @override
  String get ankunft_g10_fragt => 'asks questions';

  @override
  String get ankunft_g10_hinauf => 'Ride up';

  @override
  String get ankunft_g10_sekunden => 'seconds';

  @override
  String get ankunft_g10_hoechstens => '2 persons, 160 kg';

  @override
  String get ankunft_g10_hoehe => 'Fir Hill';

  @override
  String get ankunft_g10_aussteigen => 'Step out';

  @override
  String get ankunft_g11_bonbon => 'Pass a cough drop';

  @override
  String get ankunft_g11_mmh => 'Mhm.';

  @override
  String get ankunft_g11_legen => 'Join the halves';

  @override
  String get ankunft_g11_gehen => 'Walk to the back';

  @override
  String get ankunft_g11_studio => 'Studio';

  @override
  String get ankunft_g11_regie => 'Control room';

  @override
  String get ankunft_g11_atem => 'Hold your breath';

  @override
  String get ankunft_g11_sendung => 'On the air';

  @override
  String get ankunft_g12_ansehen => 'Look at each other';

  @override
  String get ankunft_g12_horchen => 'Listen to the valley';

  @override
  String get ankunft_g12_zwoelf => 'Twelve!';

  @override
  String get ankunft_g12_elf => 'Eleven!';

  @override
  String get ankunft_g12_zehn => 'Ten!';

  @override
  String get ankunft_g12_glocke => 'Reach for the bell';

  @override
  String get bunt_butler_ruf => 'Eight bells!';

  @override
  String get bunt_butler_bereit =>
      'The same for everyone.\nTap when you are ready.';

  @override
  String get bunt_butler_loesung => 'End of shift';

  @override
  String get bunt_butler_loesung_text =>
      'Three points for the best, then two and one. Eight white gloves earn one more.';

  @override
  String bunt_butler_wert(int gut, int alle, String zeit) {
    return '$gut of $alle, $zeit s';
  }

  @override
  String get pralinen_plakat =>
      'You have won a chocolate factory for one whole day. By evening its owner is missing.';

  @override
  String get handgriff_leitung_hilfe =>
      'Put your hand on the pipe and pull it along. Or tap where you want it to go.';

  @override
  String get handgriff_leitung_auftrag =>
      'Find the way with your hand. You can’t see it.';

  @override
  String get handgriff_leitung_abdruck =>
      'A print in soot. Somebody has held on here before.';

  @override
  String get handgriff_leitung_falsch => 'This doesn’t lead anywhere.';

  @override
  String get handgriff_leitung_heiss =>
      'Much too hot! Your hand is back at the junction before you know it.';

  @override
  String get handgriff_leitung_da =>
      'Ping. Your hand is resting on an iron wheel.';

  @override
  String get handgriff_leitung_tipp => 'This way. As far as the next bend.';

  @override
  String get handgriff_faehrte_lager => 'Cocoa store';

  @override
  String get handgriff_faehrte_probier => 'Tasting room';

  @override
  String get handgriff_faehrte_fabriktor => 'Factory gate';

  @override
  String get handgriff_faehrte_pfoertner => 'Gatehouse';

  @override
  String get handgriff_faehrte_kontor => 'Office';

  @override
  String get handgriff_faehrte_salon => 'Drawing room';

  @override
  String get handgriff_faehrte_muster => 'Sample room';

  @override
  String get handgriff_faehrte_mal => 'Painting room';

  @override
  String get handgriff_faehrte_huf =>
      'A small hoof, split in two at the front.';

  @override
  String get handgriff_faehrte_filz => 'A soft sole without a heel.';

  @override
  String get handgriff_radiobau_auftrag =>
      'A radio needs four things. You have four different ones.';

  @override
  String get handgriff_radiobau_antenne => 'Aerial';

  @override
  String get handgriff_radiobau_antenne_tut => 'catches everything';

  @override
  String get handgriff_radiobau_detektor => 'Detector';

  @override
  String get handgriff_radiobau_detektor_tut => 'picks out the right thing';

  @override
  String get handgriff_radiobau_strom => 'Power';

  @override
  String get handgriff_radiobau_strom_tut => 'keeps it all awake';

  @override
  String get handgriff_radiobau_lautsprecher => 'Loudspeaker';

  @override
  String get handgriff_radiobau_lautsprecher_tut => 'passes it on';

  @override
  String get handgriff_radiobau_hilfe =>
      'Drag each thing to where it might be of use.';

  @override
  String get handgriff_radiobau_woanders =>
      'It looks good there. It just doesn’t do anything.';

  @override
  String get handgriff_radiobau_unnuetz =>
      'Very useful. Just not for a radio, sadly.';

  @override
  String get handgriff_radiobau_draehte =>
      'Now the wires, as on the plan. They must never touch.';

  @override
  String get handgriff_radiobau_kurz =>
      'A short circuit. It was very pretty and very short.';

  @override
  String get handgriff_radiobau_quer =>
      'According to the plan, those two have nothing to do with each other.';

  @override
  String get handgriff_radiobau_verpolt =>
      'Plus and minus are the wrong way round. Look at the plan.';

  @override
  String get handgriff_radiobau_belegt =>
      'There’s already a wire on it. Tap the wire to take it off.';

  @override
  String get handgriff_radiobau_schon => 'Those two are already connected.';

  @override
  String get handgriff_radiobau_zu =>
      'There’s no way through. Take one of the wires away first.';

  @override
  String get handgriff_radiobau_rauscht =>
      'It’s hissing. With radios that’s a very good sign.';

  @override
  String get handgriff_radiobau_nadel =>
      'Slide the needle across the crystal until somebody speaks.';

  @override
  String get handgriff_radiobau_halt => 'There! Now keep it perfectly still.';

  @override
  String get handgriff_radiobau_rutscht =>
      'It wobbled with joy. Find the spot again.';

  @override
  String get handgriff_tastenplan_auftrag =>
      'Every key is a room. But which one?';

  @override
  String get handgriff_tastenplan_berg => 'hill side';

  @override
  String get handgriff_tastenplan_tal => 'valley side';

  @override
  String get handgriff_tastenplan_weiss =>
      'White is the hill side. Black is the valley side.';

  @override
  String get handgriff_tastenplan_schwarz =>
      'Black is the hill side. White is the valley side.';

  @override
  String get handgriff_tastenplan_gerade => 'Left is left.';

  @override
  String get handgriff_tastenplan_gespiegelt => 'Left is right. Sorry.';

  @override
  String get handgriff_tastenplan_hilfe =>
      'Listen and look at the key. Then tap its room.';

  @override
  String get handgriff_tastenplan_seite =>
      'Wrong side. Check whether the key is white or black.';

  @override
  String get handgriff_tastenplan_platz =>
      'The side is right. How far to the left is the key?';

  @override
  String get handgriff_tastenplan_dann =>
      'Now the other way round: follow the light and play its room.';

  @override
  String get handgriff_tastenplan_oben =>
      'Listen first. Find the room up on the plan.';

  @override
  String get handgriff_tastenplan_unten =>
      'Now it’s the keys’ turn. Press the one for this room.';

  @override
  String get handgriff_tastenplan_anders =>
      'That key means the room with the pencil lines.';

  @override
  String get handgriff_tastenplan_stimmt =>
      'And there it is, the same note from the piano.';

  @override
  String get handgriff_tastenplan_spaet =>
      'The note was quicker. You’ll get that room again.';

  @override
  String get boule_frage => 'A game of boules?';

  @override
  String get boule_frage_weiter => 'Shall we carry on with our game of boules?';

  @override
  String get boule_titel => 'Boules in the park';

  @override
  String get boule_kiste => 'The box of boules';

  @override
  String get boule_spielen => 'Play boules';

  @override
  String get boule_regel =>
      'Whoever ends up closer to the jack scores a point, plus one for every other boule that beats the opponent’s best. Whoever is behind throws next. The game goes to seven.';

  @override
  String get boule_wer => 'Who is playing?';

  @override
  String get boule_keiner =>
      'Nobody who plays is about just now. Come back at another time.';

  @override
  String get boule_andere => 'The others are not out and about just now.';

  @override
  String boule_stufe(int n) {
    return 'Throws at level $n of five';
  }

  @override
  String boule_bilanz(int a, int b) {
    return 'So far $a won, $b lost';
  }

  @override
  String get boule_ich => 'You';

  @override
  String boule_stand(int ich, String name, int er) {
    return 'Points: you $ich, $name $er. The game goes to seven.';
  }

  @override
  String get boule_rollen => 'Roll';

  @override
  String get boule_legen => 'Lob';

  @override
  String get boule_schiessen => 'Shoot';

  @override
  String get boule_naeher => 'Take a closer look';

  @override
  String get boule_werfen => 'Throw';

  @override
  String get boule_tipp_rollen =>
      'Rolls most of the way and drifts to the left, towards the pond.';

  @override
  String get boule_tipp_legen =>
      'Flies in an arc to the cross, then rolls on to the ring.';

  @override
  String get boule_tipp_schiessen =>
      'Hits exactly where the ring is. Good for knocking a boule away.';

  @override
  String get boule_hilfe_pc =>
      'Aim with the mouse or the arrow keys. Then hold E or the mouse button and let go when the ring is small and green.';

  @override
  String get boule_hilfe_finger =>
      'Drag the ring to your target. Then hold “Throw” and let go when the ring is small and green.';

  @override
  String get boule_sau_du => 'You throw the jack, the small target ball.';

  @override
  String boule_sau_er(String name) {
    return '$name throws the jack.';
  }

  @override
  String get boule_sau_kurz =>
      'The jack was too close or too far. It goes back to its spot.';

  @override
  String get boule_du => 'Your turn.';

  @override
  String boule_er(String name) {
    return '$name is up.';
  }

  @override
  String get boule_ruhig => 'A steady hand!';

  @override
  String get boule_frueh => 'Let go a little too early';

  @override
  String get boule_spaet => 'Let go a little too late';

  @override
  String get boule_vorn_ich => 'Your boule is closest.';

  @override
  String boule_vorn_er(String name) {
    return '$name is closest.';
  }

  @override
  String boule_runde_ich(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n points for you',
      one: 'One point for you',
    );
    return '$_temp0';
  }

  @override
  String boule_runde_er(int n, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n points for $name',
      one: 'One point for $name',
    );
    return '$_temp0';
  }

  @override
  String boule_cm(int n) {
    return '$n cm';
  }

  @override
  String get boule_gewonnen => 'You win!';

  @override
  String boule_verloren(String name) {
    return '$name wins.';
  }

  @override
  String get boule_noch => 'Play again';

  @override
  String get boule_allein => 'Practise on your own';

  @override
  String get boule_karten => 'Emil’s cards';

  @override
  String boule_karten_stand(int n, int alle) {
    return '$n of $alle done';
  }

  @override
  String boule_karte_nr(int n, int alle) {
    return 'Card $n of $alle';
  }

  @override
  String boule_versuch(int n) {
    return 'Attempt $n';
  }

  @override
  String get boule_noch_wurf => 'And now the second throw.';

  @override
  String get boule_geschafft => 'Done!';

  @override
  String get boule_nicht_ganz => 'Not quite. Everything is back in place.';

  @override
  String get boule_andere_karte => 'Another card';

  @override
  String get boule_naechste_karte => 'Next card';

  @override
  String get boule_umschlag => 'Open the envelope';

  @override
  String get boule_zur_kiste => 'Back to the box';

  @override
  String boule_tipp_emil(String art) {
    return 'Emil’s star shows where he aimed. Throw: $art';
  }

  @override
  String get boule_kugeln => 'Your boules';

  @override
  String boule_kugeln_zu(String name) {
    return 'Yours once you beat $name.';
  }

  @override
  String get boule_kugeln_karten => 'Yours once you finish all twelve cards.';

  @override
  String boule_kugeln_neu(String name) {
    return 'New in your box: $name';
  }

  @override
  String get boule_platz_verlassen => 'Leave the pitch';

  @override
  String get treff_marke => 'About to start';

  @override
  String treff_gleich(String name, String text) {
    return '$name is about to open this one. $text';
  }

  @override
  String get treff_lust => 'What do you fancy?';

  @override
  String get treff_lust_text =>
      'Tap whatever you would like to play. The others can see it.';

  @override
  String get treff_wuensche => 'The others would like';

  @override
  String treff_ab(int n) {
    return '$n people or more';
  }

  @override
  String treff_bis(int n) {
    return 'up to $n people';
  }

  @override
  String get fahnd_text =>
      'One person guesses while everyone else sees the word on their own screen. The catch: each of them has a secret rule and may only sing, only whisper or only ask questions.';

  @override
  String get fahnd_unter =>
      'Everyone can see the word except one of you. And the clues have to follow strange rules.';

  @override
  String get fahnd_hin => 'Start the manhunt';

  @override
  String get fahnd_1 =>
      'One person guesses and picks a drawer. Everyone else sees the word and describes it.';

  @override
  String get fahnd_2 =>
      'While describing you have a secret rule. Stick to it, however silly it gets.';

  @override
  String get fahnd_3 =>
      'Once the word is out, somebody taps “Got it”. At the end a star goes to the best clues.';

  @override
  String get fahnd_punkte =>
      'Every word you guess scores one point, the star scores two.';

  @override
  String get fahnd_schalter => 'Secret rules';

  @override
  String get fahnd_schalter_text =>
      'Everyone gets a different one: only sing, only whisper, only ask questions.';

  @override
  String fahnd_zug(int n, int ganz) {
    return 'Turn $n of $ganz';
  }

  @override
  String get fahnd_du_raetst => 'You are guessing!';

  @override
  String get fahnd_du_raetst_text =>
      'Pick a drawer. Then everyone will see the word except you.';

  @override
  String fahnd_raet(String name) {
    return '$name is guessing';
  }

  @override
  String get fahnd_raet_text =>
      'You are about to see the word. Describe it, but do not say it.';

  @override
  String get fahnd_vorschrift => 'For your eyes only';

  @override
  String get fahnd_vorschrift_text =>
      'It counts as soon as talking is allowed. Do not tell.';

  @override
  String fahnd_stern_ging(String name) {
    return 'The star went to $name.';
  }

  @override
  String get fahnd_stern_dir => 'The star went to you!';

  @override
  String get fahnd_ohren => 'Prick up your ears!';

  @override
  String get fahnd_schwer => 'Too hard';

  @override
  String get fahnd_stern => 'Whose clues were the best?';

  @override
  String get fahnd_stern_text =>
      'Now you can see what they were allowed to do. Tap somebody, the star is worth two points.';

  @override
  String fahnd_stern_andere(String name) {
    return '$name is awarding the star';
  }

  @override
  String get fahnd_niemand => 'No star';

  @override
  String get fahnd_woerter => 'These were the words';

  @override
  String get fahnd_ruht_text => 'It takes at least two people to guess.';

  @override
  String get fahnd_ehre_ohr => 'Guessed the most';

  @override
  String get fahnd_ehre_stern => 'The finest clues';

  @override
  String get fahnd_stern_nur => 'Tap somebody. The star is worth two points.';

  @override
  String get fahnd_augen => 'Keep your eyes open!';

  @override
  String get fahnd_stirn_text =>
      'Pick a drawer. After that everyone sees the word except you.';

  @override
  String get ankunft_g13_leuchten => 'Shine the torch';

  @override
  String get ankunft_g13_tippen => 'Tap the branch';

  @override
  String get ankunft_g13_morgen => 'Tomorrow.';

  @override
  String get ankunft_g13_entlang => 'Along the books';

  @override
  String get ankunft_g13_geben => 'Pack half a page';

  @override
  String get ankunft_g14_beissen => 'Take a bite';

  @override
  String get ankunft_g14_fragen => 'Ask somebody';

  @override
  String get ankunft_g14_werSindSie => 'Who are you?';

  @override
  String get ankunft_g14_hinauf => 'Go up the steps';

  @override
  String get ankunft_g14_walter => 'Over to Walter';

  @override
  String get ankunft_g15_stiefel => 'Put your boots on';

  @override
  String get ankunft_g15_telefon => 'Telephone';

  @override
  String get ankunft_g15_psst => 'psst';

  @override
  String get ankunft_g15_lauschen => 'Listen to the drops';

  @override
  String get ankunft_g15_klopfen => 'Knock loudly';

  @override
  String get ankunft_g15_warten => 'Wait for the sun';

  @override
  String get ankunft_g16_gleis => 'Walk to the platform';

  @override
  String get ankunft_g16_schweigen => 'Say nothing';

  @override
  String get ankunft_g16_lochen => 'Punch it very slowly';

  @override
  String get ankunft_g16_muetze => 'Straighten the cap';

  @override
  String get ankunft_g16_umschlag => 'Take the envelope';

  @override
  String get ankunft_g16_hafen => 'Walk along the quay';

  @override
  String get ankunft_g16_tafel => '2 · Hamburg';

  @override
  String get ankunft_g16_karte => 'Hamburg';

  @override
  String get ankunft_g16_einfach => 'Single';

  @override
  String get ankunft_g16_schild => 'Breakfast for two';

  @override
  String get ankunft_g17_abreissen => 'Tear off a page';

  @override
  String get ankunft_g17_sitzen => 'Sit for nine months';

  @override
  String get ankunft_g17_brot => 'Another sandwich';

  @override
  String get ankunft_g17_graben => 'Dig';

  @override
  String get ankunft_g18_umdrehen => 'Turn the card over';

  @override
  String get ankunft_g18_quer => 'Turn the card sideways';

  @override
  String get ankunft_g18_fahren => 'Ride to Silberhau';

  @override
  String get ankunft_g18_hinauf => 'Climb the rest';

  @override
  String get ankunft_g18_gruss => 'Greetings from Silberhau';

  @override
  String get ankunft_g19_eis => 'Throw in an ice cube';

  @override
  String get ankunft_g19_kasse => 'Count the till again';

  @override
  String get ankunft_g19_schildkasse => 'Tickets';

  @override
  String get ankunft_g19_hoch => 'Look up';

  @override
  String get ankunft_g19_gesperrt => 'Closed';

  @override
  String get ankunft_g19_gehen => 'Walk through the heat';

  @override
  String get ankunft_g19_kreuz => 'Through the turnstile';

  @override
  String get ankunft_g19_fest => 'Larkfield Lido, 75 years';

  @override
  String get ankunft_g20_schild => 'Straighten the sign';

  @override
  String get ankunft_g20_nichts => 'Do not work';

  @override
  String get ankunft_g20_wunsch => 'Make a wish';

  @override
  String get ankunft_g20_weiter => 'Sail on';

  @override
  String get ankunft_g21_herbst => 'Make room for autumn';

  @override
  String get ankunft_g21_lauschen => 'Listen in';

  @override
  String get ankunft_g21_blaettern => 'Go through the papers';

  @override
  String get ankunft_g21_hihi => 'hee hee';

  @override
  String get ankunft_g21_fragen => 'Ask about school';

  @override
  String get ankunft_g21_schneiden => 'Cut the cake';

  @override
  String get ankunft_g21_hinein => 'Through the school gate';

  @override
  String get ankunft_g21_schule => 'Lindenwall School';

  @override
  String get ankunft_g22_fallen => 'Let it drop';

  @override
  String get ankunft_g22_museum => 'City Museum';

  @override
  String get ankunft_g22_warten => 'Wait';

  @override
  String get ankunft_g22_nicken => 'Nod';

  @override
  String get ankunft_g22_darf => 'May I?';

  @override
  String get ankunft_g22_tuch => 'Look under the cloth';

  @override
  String get ankunft_g23_hochsehen => 'Look up';

  @override
  String get ankunft_g23_dose => 'Take a quick peek';

  @override
  String get ankunft_g23_auspacken => 'Keep unpacking';

  @override
  String get ankunft_g23_november => 'Wait for November';

  @override
  String get ankunft_g23_aussteigen => 'Get off';

  @override
  String get ankunft_g24_suchen => 'Keep searching';

  @override
  String get ankunft_g24_umdrehen => 'Turn the card over';

  @override
  String get ankunft_g24_abzaehlen => 'Count them';

  @override
  String get ankunft_g24_finden => 'Count again';

  @override
  String get ankunft_g24_los => 'Set off';

  @override
  String get ankunft_g24_gruss => 'Greetings from Brückenstraße';

  @override
  String get ankunft_zb_hoeren => 'Listen';

  @override
  String get ankunft_zb_dong => 'Dong!';

  @override
  String get ankunft_zb_schublade => 'Pull out a drawer';

  @override
  String get ankunft_zb_hm => 'Hm.';

  @override
  String get ankunft_zb_huepfen => 'Jump for joy';

  @override
  String get ankunft_zb_gewonnen => 'I won!';

  @override
  String get ankunft_zb_schreiben => 'Answer';

  @override
  String get ankunft_zb_atmen => 'Breathe in deeply';

  @override
  String get ankunft_zb_tasche => 'Search your pockets';

  @override
  String get ankunft_zb_notizbuch => 'No notebook.';

  @override
  String get ankunft_zb_gruessgott => 'Good day to you!';

  @override
  String get handgriff_entlasten_auftrag =>
      'Take the weight out of every suspicion.';

  @override
  String get handgriff_entlasten_hilfe =>
      'Drag something onto the suspicion it answers.';

  @override
  String get handgriff_entlasten_leicht =>
      'And just like that, the suspicion weighs nothing.';

  @override
  String get handgriff_entlasten_falsch =>
      'One has nothing to do with the other.';

  @override
  String get handgriff_entlasten_nichts =>
      'That’s nice. The scales don’t feel a thing.';

  @override
  String get handgriff_entlasten_streichen =>
      'Run the pen across the name. It doesn’t belong here.';

  @override
  String get spaet_unter =>
      'Everyone questions the same night porter. Whoever knows first what went on in the room rings the bell.';

  @override
  String get spaet_text =>
      'Mr. Leise tells you what strange thing happened in one of the rooms. You take turns asking him a question, and everyone hears the answer. If you think you know, ring the bell: the sooner, the more points.';

  @override
  String get spaet_hin => 'To the front desk';

  @override
  String get spaet_1 =>
      'The night porter tells a story with something missing. When it is your turn, ask him one of three questions.';

  @override
  String get spaet_2 =>
      'Everyone hears the answer. If your question brings something to light, you score a point.';

  @override
  String get spaet_3 =>
      'You know what was going on? Ring and pick the right explanation. The sooner, the more it is worth, but after that you ask no more questions.';

  @override
  String get spaet_wie_viele => 'How many rooms tonight?';

  @override
  String spaet_nummer(int n, int ganz) {
    return 'Story $n of $ganz';
  }

  @override
  String get spaet_du_fragst => 'Your turn. What do you ask him?';

  @override
  String spaet_fragt(String name) {
    return '$name is thinking of a question.';
  }

  @override
  String get spaet_klingeln => 'I know it!';

  @override
  String spaet_punkte(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n points',
      one: 'One point',
    );
    return '$_temp0';
  }

  @override
  String get spaet_letzte =>
      'All the questions have been asked. The right explanation still scores one point.';

  @override
  String get spaet_abgegeben =>
      'The porter has your explanation. Do not give anything away!';

  @override
  String get spaet_wartet => 'The porter is still waiting for an explanation.';

  @override
  String get spaet_bisher => 'Asked so far';

  @override
  String get spaet_geschichte => 'The story';

  @override
  String get spaet_richtig => 'That is right';

  @override
  String get spaet_niemand => 'Nobody thought of that.';

  @override
  String get spaet_ohne => 'Did not say anything';

  @override
  String get spaet_naechstes => 'Next room';

  @override
  String get spaet_ruht =>
      'Mr. Leise only carries on once at least two people are standing at the desk.';

  @override
  String get spaet_ehre_wissen => 'Knew most often what was going on';

  @override
  String get spaet_ehre_fragen => 'The best questions';

  @override
  String spaet_geklingelt(int n, String namen) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Rang the bell: $namen',
      one: 'Rang the bell: $namen',
    );
    return '$_temp0';
  }

  @override
  String get bunt_teilen => 'Fair Shares';

  @override
  String get bunt_teilen_text =>
      'One single cut, and both pieces should be the same size.';

  @override
  String get bunt_teilen_zieh => 'Draw the knife right across the cake';

  @override
  String get bunt_teilen_tasten => 'Arrows move and turn, Enter cuts';

  @override
  String get bunt_teilen_pad => 'The D-pad moves and turns, A cuts';

  @override
  String get bunt_teilen_torte => 'A lopsided cake, seen from above';

  @override
  String get bunt_teilen_genau => 'Exact to the crumb!';

  @override
  String get bunt_teilen_gut => 'Almost perfect!';

  @override
  String get bunt_teilen_geht => 'Nobody will complain';

  @override
  String get bunt_teilen_streit => 'That will cause trouble';

  @override
  String get bunt_teilen_daneben => 'That missed the cake. Try again!';

  @override
  String bunt_teilen_wert(String klein, String gross) {
    return '$klein to $gross';
  }

  @override
  String get bunt_teilen_loesung => 'Right down the middle?';

  @override
  String get bunt_teilen_loesung_text =>
      'Three points for the fairest cut, then two and one. Exactly half earns one extra.';

  @override
  String get bunt_fehlt => 'What Is Missing?';

  @override
  String get bunt_fehlt_text =>
      'Remember what is lying on the table. Then the curtain closes, and after that something is gone. That happens three times.';

  @override
  String get bunt_fehlt_los => 'Curtain up';

  @override
  String get bunt_fehlt_merk => 'Remember everything!';

  @override
  String get bunt_fehlt_loesung => 'The sharpest eyes in the house';

  @override
  String bunt_sache(String was) {
    String _temp0 = intl.Intl.selectLogic(was, {
      'pokal': 'Trophy',
      'krone': 'Crown',
      'maske': 'Mask',
      'akkordeon': 'Accordion',
      'strohhut': 'Straw hat',
      'melone': 'Bowler hat',
      'flamingo': 'Flamingo',
      'koffer': 'Suitcase',
      'telefon': 'Telephone',
      'uhr': 'Pocket watch',
      'brille': 'Glasses',
      'lupe': 'Magnifying glass',
      'giesskanne': 'Watering can',
      'rose': 'Rose',
      'apfel': 'Apple',
      'zitrone': 'Lemon',
      'osterei': 'Easter egg',
      'papierlaterne': 'Lantern',
      'glocke': 'Bell',
      'schachfigur': 'Chess knight',
      'zinnsoldat': 'Tin soldier',
      'teetasse': 'Teacup',
      'torte': 'Cake',
      'schluessel': 'Key',
      'brautstrauss': 'Bouquet',
      'schildkroete': 'Tortoise',
      'muschel': 'Shell',
      'gartenzwerg': 'Garden gnome',
      'stiefel': 'Boots',
      'socken': 'Socks',
      'peruecke': 'Wig',
      'bart': 'False beard',
      'mikrofon': 'Microphone',
      'garnrolle': 'Reel of thread',
      'filmkamera': 'Film camera',
      'spieluhr': 'Music box',
      'schreibmaschine': 'Typewriter',
      'papierkranich': 'Paper crane',
      'moehre': 'Carrot',
      'kokosnuss': 'Coconut',
      'honigglas': 'Jar of honey',
      'zahnrad': 'Cogwheel',
      'schere': 'Scissors',
      'eimer': 'Bucket',
      'other': 'Button',
    });
    return '$_temp0';
  }

  @override
  String get bunt_monokel => 'The Monocle';

  @override
  String get bunt_monokel_text =>
      'Draw a circle in a single stroke. The rounder it is, the better the lens fits.';

  @override
  String get bunt_monokel_mal => 'Draw a circle on the mirror';

  @override
  String get bunt_monokel_tasten =>
      'Enter starts, the arrows keep the circle round';

  @override
  String get bunt_monokel_pad => 'A starts, the D-pad keeps the circle round';

  @override
  String get bunt_monokel_halte =>
      'Right makes it wider, left makes it tighter';

  @override
  String get bunt_monokel_offen => 'The circle is still open. Try again!';

  @override
  String get bunt_monokel_klein =>
      'That would not fit any eye. Bigger, please!';

  @override
  String get bunt_monokel_spiegel => 'A dressing mirror with Philomena Samt';

  @override
  String bunt_monokel_wert(String prozent) {
    return '$prozent% round';
  }

  @override
  String get bunt_monokel_genau => 'As if made on a lathe!';

  @override
  String get bunt_monokel_gut => 'A perfect fit!';

  @override
  String get bunt_monokel_geht => 'Nearly round';

  @override
  String get bunt_monokel_ei => 'A lovely egg';

  @override
  String get bunt_monokel_loesung => 'Who wears it best?';

  @override
  String get bunt_monokel_loesung_text =>
      'Everyone wears what they drew. Three points for the roundest lens, then two and one.';

  @override
  String get bunt_applaus => 'The Applause';

  @override
  String get bunt_applaus_text =>
      'Philomena claps first. Clap it back exactly the same, three times.';

  @override
  String get bunt_applaus_los => 'Show me';

  @override
  String get bunt_applaus_hoer => 'Listen closely';

  @override
  String get bunt_applaus_du => 'Your turn! Tap in time';

  @override
  String get bunt_applaus_tasten => 'Your turn! Enter claps';

  @override
  String get bunt_applaus_pad => 'Your turn! A claps';

  @override
  String get bunt_applaus_weiter => 'Keep going';

  @override
  String get bunt_applaus_genau => 'Spot on!';

  @override
  String get bunt_applaus_frueh => 'A little early';

  @override
  String get bunt_applaus_spaet => 'A little late';

  @override
  String get bunt_applaus_fehlt => 'Something was missing';

  @override
  String get bunt_applaus_flaeche => 'Clap';

  @override
  String bunt_applaus_wert(String sekunden) {
    return '$sekunden s off';
  }

  @override
  String get bunt_applaus_loesung => 'Who has rhythm?';

  @override
  String get probe_titel => 'The Dress Rehearsal';

  @override
  String get probe_unter =>
      'Six short acts and not a human in the house. Only the mice are watching, and they never clap out of politeness.';

  @override
  String get probe_gruss =>
      'Just the two of us, six acts and an empty house. Almost empty. Something is rustling in the stalls.';

  @override
  String get probe_wieder =>
      'There you are! The mice are already seated, I put out some crumbs.';

  @override
  String get probe_schon =>
      'We have already done today’s programme. But I can always think of something else.';

  @override
  String get probe_ende_0 =>
      'This is exactly what a dress rehearsal is for. By tomorrow nobody will remember.';

  @override
  String get probe_ende_1 =>
      'A few of them stayed awake. Not every tenor manages that.';

  @override
  String get probe_ende_2 =>
      'That was decent. The third row even stopped chewing.';

  @override
  String get probe_ende_3 =>
      'Do you hear that? That is the sound of a great many small paws making an effort.';

  @override
  String get probe_ende_4 =>
      'They are standing on their seats! Take a deep bow, or they will not see your face.';

  @override
  String get probe_heute => 'Today’s programme';

  @override
  String get probe_los => 'Start rehearsal';

  @override
  String get probe_frei => 'Free rehearsal';

  @override
  String get probe_auf => 'Curtain up';

  @override
  String get probe_einzeln => 'Practise one act';

  @override
  String get probe_einzeln_text =>
      'Does not count, but your best applause stays up.';

  @override
  String get probe_nie => 'not yet';

  @override
  String probe_von_zehn(int n) {
    return '$n of 10';
  }

  @override
  String get probe_stamm => 'Regulars';

  @override
  String probe_stamm_bis(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n more mice have to clap before someone new turns up.',
      one: 'Just one more mouse has to clap before someone new turns up.',
    );
    return '$_temp0';
  }

  @override
  String get probe_stamm_alle =>
      'Everyone is here. The front row has never been in better company.';

  @override
  String get probe_stamm_wer => 'Who might be sitting here?';

  @override
  String probe_nr(int n, int m) {
    return 'Act $n of $m';
  }

  @override
  String get probe_uebung => 'Practice';

  @override
  String probe_klatschen(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n out of 10 mice are clapping.',
      one: 'A single mouse claps. But how!',
      zero: 'Nobody claps. Somebody coughs.',
    );
    return '$_temp0';
  }

  @override
  String get probe_klatschen_alle => 'All ten mice are clapping!';

  @override
  String get probe_schluss => 'Final applause';

  @override
  String probe_ergebnis(int n, int m) {
    return '$n of $m mice';
  }

  @override
  String get probe_zettel => 'Back to the programme';

  @override
  String get probe_neu => 'New in the front row';

  @override
  String get probe_teilen => 'Share';

  @override
  String probe_teilen_heute(String tag, String muster, int n, int m) {
    return 'Dress rehearsal, $tag: $muster\n$n of $m mice clapped. How about you?';
  }

  @override
  String probe_teilen_frei(int n, int m) {
    return 'At my dress rehearsal $n of $m mice clapped. How about you?';
  }

  @override
  String get probe_schein => 'Six short acts, with sixty mice looking on.';

  @override
  String get probe_kasse =>
      'Six short acts all to yourself. The house is full of mice.';

  @override
  String get probe_hin => 'Rehearse alone';

  @override
  String probe_heute_war(int n, int m) {
    return 'Today $n of $m mice clapped.';
  }

  @override
  String get probe_nochmal => 'Once more';

  @override
  String probe_weiter(int n) {
    return 'Continue with act $n';
  }

  @override
  String probe_tag_vom(String tag) {
    return 'Programme of $tag';
  }

  @override
  String probe_getippt(int n) {
    return 'You guessed $n.';
  }

  @override
  String get handgriff_fleckenprobe_auftrag =>
      'Make the very same stain again.';

  @override
  String get handgriff_fleckenprobe_probe => 'YOUR SAMPLE';

  @override
  String get handgriff_fleckenprobe_hilfe => 'Take something from the shelf.';

  @override
  String get handgriff_fleckenprobe_wie =>
      'Tap to drip. Swipe to rub in. Hold to press.';

  @override
  String get handgriff_fleckenprobe_mehr => 'Not enough yet. Keep going.';

  @override
  String get handgriff_fleckenprobe_stoff => 'Right method. Wrong stuff.';

  @override
  String get handgriff_fleckenprobe_art =>
      'Right stuff. But that’s not how it got there.';

  @override
  String get handgriff_fleckenprobe_beides => 'No. Wrong stuff, wrong method.';

  @override
  String get handgriff_fleckenprobe_noch =>
      'Right so far. But there’s something else.';

  @override
  String get handgriff_fleckenprobe_passt =>
      'That’s exactly what it looks like.';

  @override
  String get handgriff_fleckenprobe_getropft => 'dripped';

  @override
  String get handgriff_fleckenprobe_gerieben => 'rubbed in';

  @override
  String get handgriff_fleckenprobe_gedrueckt => 'pressed on';

  @override
  String get handgriff_stricken_auftrag =>
      'Knit the piece that goes with each hour.';

  @override
  String get handgriff_stricken_anfang =>
      'Hold a ball of wool and the needles start clicking. Close to the needles it’s loose, further away it’s tight.';

  @override
  String get handgriff_stricken_los =>
      'Let go for a moment and a stitch drops. Let go for good and the piece is finished.';

  @override
  String get handgriff_stricken_faellt => 'Whoops. A stitch has dropped.';

  @override
  String get handgriff_stricken_anders =>
      'There’s a piece like that in the scarf. But that was another hour.';

  @override
  String get handgriff_stricken_farbe =>
      'Knitted exactly like that. It’s just the wrong wool.';

  @override
  String get handgriff_stricken_wellig =>
      'Now loose, now tight. Keep your hand very still.';

  @override
  String get handgriff_stricken_kurz =>
      'Too short, you can’t tell anything from that yet. Hold on for longer.';

  @override
  String get handgriff_stricken_nichts =>
      'A lovely piece. There just isn’t one like it in the scarf.';

  @override
  String get handgriff_stricken_tipp =>
      'This is the piece you want. One more tip and you’ll see how it’s knitted.';

  @override
  String get handgriff_dirigieren_auftrag =>
      'Give the choir the song that answers the question, and conduct it.';

  @override
  String get handgriff_dirigieren_anfang =>
      'Pick a song below that fits the question.';

  @override
  String get handgriff_dirigieren_punkte =>
      'Move the baton from dot to dot. They hum as fast as your hand moves.';

  @override
  String get handgriff_dirigieren_schnell => 'Not so fast! Nobody can keep up.';

  @override
  String get handgriff_dirigieren_licht =>
      'There’s a light coming. Hold the baton still!';

  @override
  String get handgriff_dirigieren_ertappt =>
      'They’re all looking at the stars. Purely by chance.';

  @override
  String get handgriff_dirigieren_weiter => 'The light’s gone. Carry on!';

  @override
  String get handgriff_dirigieren_falsch => 'A lovely song. But not an answer.';

  @override
  String get handgriff_dirigieren_tipp =>
      'The sheet that’s glowing. It fits the question.';

  @override
  String get handgriff_nachstellen_auftrag =>
      'Act out each confession and see what happens.';

  @override
  String get handgriff_nachstellen_anfang =>
      'Press and hold, then let go. The longer, the stronger. Pick whose turn it is below.';

  @override
  String get handgriff_nachstellen_zurueck =>
      'Let go and it all slides back again. Keep holding.';

  @override
  String get handgriff_nachstellen_tipp =>
      'A short press is gentle, a long one is strong. Try both.';

  @override
  String get handgriff_nachstellen_tippdauer =>
      'Strength doesn’t count here. Keep holding until it’s over.';

  @override
  String get handgriff_zustellen_auftrag =>
      'Ring at each door and find the stamp that fits.';

  @override
  String get handgriff_zustellen_anfang =>
      'Pull the bell and watch what happens. Then drag the right stamp onto the letter.';

  @override
  String get handgriff_zustellen_erst =>
      'Ring first, then stamp. There’s always time for that.';

  @override
  String get handgriff_zustellen_falsch =>
      'That’s not what happened here. Luckily the ink comes off again.';

  @override
  String get handgriff_zustellen_frage =>
      'And what about this letter? Which door was it lying at?';

  @override
  String get handgriff_zustellen_nein =>
      'It was different there. Look at the picture on the stamp.';

  @override
  String get handgriff_zustellen_tipp =>
      'It’s the stamp that’s glowing. Look at its picture, and then at the door.';

  @override
  String get handgriff_zustellen_tipptuer =>
      'It’s the house that’s glowing. That’s exactly what happened there.';

  @override
  String get handgriff_kerzen_auftrag =>
      'Turn back time and put out each candle as soon as it’s whole again.';

  @override
  String get handgriff_kerzen_anfang =>
      'Turn the hands backwards or hold the left button. The candles will grow again.';

  @override
  String get handgriff_kerzen_neu => 'New';

  @override
  String get handgriff_kerzen_kurz =>
      'That one’s still too short. It was already burning by then.';

  @override
  String get handgriff_kerzen_lang =>
      'It was never that long. Turn forward a little.';

  @override
  String get handgriff_kerzen_vorwaerts =>
      'And now the same evening, the right way round.';

  @override
  String get handgriff_kerzen_tipp =>
      'This is the next one to be whole again. Count its notches and compare it with the new one.';

  @override
  String handgriff_kerzen_ganz(int zahl) {
    String _temp0 = intl.Intl.pluralLogic(
      zahl,
      locale: localeName,
      other: '$zahl sections',
      one: 'one section',
    );
    return 'A new candle. It has $_temp0, one above the other.';
  }

  @override
  String get handgriff_doppelsinn_auftrag =>
      'Find a line for each message that only one of them will understand.';

  @override
  String get handgriff_doppelsinn_anfang =>
      'The yellow note says what has to get across. Drag a line to the microphone.';

  @override
  String get handgriff_doppelsinn_gut =>
      'One of them understands. The other just smiles.';

  @override
  String get handgriff_doppelsinn_klar => 'Much too plain. Now they both know.';

  @override
  String get handgriff_doppelsinn_wirr =>
      'Nobody understands that. Not even you.';

  @override
  String get handgriff_doppelsinn_anders =>
      'Nicely put. But something else gets across.';

  @override
  String get handgriff_doppelsinn_ganz => 'And this is the whole thing:';

  @override
  String get handgriff_doppelsinn_tipp =>
      'The slip that is glowing. Read it with two heads.';

  @override
  String get handgriff_regiebuch_auftrag =>
      'Find out what the signs in the margin mean.';

  @override
  String get handgriff_regiebuch_anfang =>
      'They’re acting up there. At the sign it’s your turn.';

  @override
  String get handgriff_regiebuch_probier =>
      'Everyone’s looking at you. What does the sign want?';

  @override
  String get handgriff_regiebuch_kennst => 'You already know this sign.';

  @override
  String get handgriff_regiebuch_haende =>
      'Hands off until the sand has run through.';

  @override
  String get handgriff_regiebuch_gestoert =>
      'You fidgeted. Turn the hourglass over again.';

  @override
  String get handgriff_regiebuch_halten =>
      'Hold the bellows until they’re full.';

  @override
  String get handgriff_regiebuch_ohr => 'Drag the funnel up to the ear.';

  @override
  String get handgriff_regiebuch_ziehen => 'Pull the rope down.';

  @override
  String get handgriff_regiebuch_schuetteln =>
      'Shake the pillow from side to side.';

  @override
  String get handgriff_regiebuch_luft => 'Ah. Breathe in.';

  @override
  String get handgriff_regiebuch_warten =>
      'Ah. Wait until everyone’s done laughing.';

  @override
  String get handgriff_regiebuch_fluestern => 'Ah. Whisper the next word.';

  @override
  String get handgriff_regiebuch_vorhang => 'Ah. Curtain.';

  @override
  String get handgriff_regiebuch_schnee => 'Ah. Snow.';

  @override
  String get handgriff_regiebuch_luft_falsch =>
      'Someone up there takes a deep breath. And doesn’t know what for.';

  @override
  String get handgriff_regiebuch_warten_falsch =>
      'Everyone waits. Nobody knows what for.';

  @override
  String get handgriff_regiebuch_fluestern_falsch =>
      'Now it’s been said all over again, very obediently.';

  @override
  String get handgriff_regiebuch_vorhang_falsch =>
      'The curtain falls. Behind it, they just carry on.';

  @override
  String get handgriff_regiebuch_schnee_falsch =>
      'It’s snowing. Nobody on stage is dressed for it.';

  @override
  String get handgriff_tischrunde_auftrag =>
      'A sentence starts at the bottom and ends next door.';

  @override
  String get handgriff_tischrunde_legen =>
      'A sentence starts at the bottom left. Lay down the sheet where it ends.';

  @override
  String get handgriff_tischrunde_naechstes =>
      'And where does this sentence end?';

  @override
  String get handgriff_tischrunde_lesen =>
      'Now read across, from bottom left to top right.';

  @override
  String get handgriff_tischrunde_schluss =>
      'The circle’s almost closed. Read from the last sheet to the first.';

  @override
  String get handgriff_tischrunde_falsch =>
      'A lovely sentence. It just isn’t true.';

  @override
  String get handgriff_anschrauben_auftrag =>
      'Whose line is which? Screw the labels on.';

  @override
  String get handgriff_anschrauben_ansehen =>
      'Pick a line and take a look at it.';

  @override
  String get handgriff_anschrauben_welches =>
      'Tap again to listen in. Which label belongs here?';

  @override
  String get handgriff_anschrauben_wohin =>
      'Where does it go? Hold the label up to a line.';

  @override
  String get handgriff_anschrauben_drehen =>
      'Now tighten both screws. Hold, or turn in circles.';

  @override
  String get handgriff_anschrauben_besetzt =>
      'There’s already one there, and it’s no longer loose.';

  @override
  String get handgriff_anschrauben_falsch =>
      'Wrong number. The label drops off again.';

  @override
  String get handgriff_anschrauben_richtig => 'The little lamp stays on.';

  @override
  String get handgriff_papagei_auftrag =>
      'Catch his words. Who is he imitating?';

  @override
  String get handgriff_papagei_zucker =>
      'He’s eyeing the sugar. Hold out a lump.';

  @override
  String get handgriff_papagei_mehr =>
      'He’s got more in store. Another lump of sugar?';

  @override
  String get handgriff_papagei_fangen =>
      'Same feathers, same voice. Catch each sentence word by word.';

  @override
  String get handgriff_papagei_dinge =>
      'Who talks like that? Take the feathers off the line.';

  @override
  String get handgriff_papagei_wohin =>
      'Now take them to the thing that goes with this voice.';

  @override
  String get handgriff_papagei_frueh =>
      'Same voice. But there’s a word missing before that.';

  @override
  String get handgriff_papagei_eigen =>
      'That was the parrot himself. It doesn’t count.';

  @override
  String get handgriff_papagei_falsch =>
      'He shakes his head. Nobody there talks like that.';

  @override
  String get handgriff_papagei_richtig => 'He nods. That’s the voice.';

  @override
  String get handgriff_gegenton_auftrag =>
      'Slide the tracks together until they cancel out.';

  @override
  String get handgriff_gegenton_oben => 'WHAT YOU HEARD';

  @override
  String get handgriff_gegenton_unten => 'WHAT CAME FROM THE SPEAKER';

  @override
  String get handgriff_gegenton_uebrig => 'WHAT IS LEFT';

  @override
  String get handgriff_gegenton_echt => 'REALLY HAPPENED';

  @override
  String get handgriff_gegenton_hilfe =>
      'Slide the blue track until it matches the golden one.';

  @override
  String get handgriff_gegenton_laut =>
      'The position is right. Now for the volume.';

  @override
  String get handgriff_gegenton_sitzt =>
      'Everything else is gone. Tap what is left.';

  @override
  String get handgriff_gegenton_erst => 'It’s still too much of a muddle.';

  @override
  String get handgriff_gegenton_band => 'That wasn’t real. It’s already gone.';

  @override
  String get handgriff_planrolle_auftrag => 'Put every plan in its tube.';

  @override
  String get handgriff_planrolle_hilfe => 'Tap one of the rolls.';

  @override
  String get handgriff_planrolle_zieh => 'Pull the roll open to the right.';

  @override
  String get handgriff_planrolle_beschwere =>
      'Weigh down the corners or it will roll up again.';

  @override
  String get handgriff_planrolle_rohr => 'And now into the right tube with it.';

  @override
  String get handgriff_planrolle_rutscht => 'One on its own won’t hold it.';

  @override
  String get handgriff_planrolle_voll => 'There is something in there already.';

  @override
  String get handgriff_planrolle_erst => 'Put a plan on the table first.';

  @override
  String get handgriff_planrolle_falsch1 => 'One is still in the wrong tube.';

  @override
  String get handgriff_planrolle_falsch2 => 'Two are still in the wrong tubes.';

  @override
  String get handgriff_planrolle_falschmehr =>
      'Quite a few are still in the wrong tubes.';

  @override
  String get handgriff_klappbuch_auftrag =>
      'Turn the strips until the whole figure fits.';

  @override
  String get handgriff_klappbuch_wer => 'WHO';

  @override
  String get handgriff_klappbuch_als => 'AS WHAT';

  @override
  String get handgriff_klappbuch_tut => 'DOES WHAT';

  @override
  String get handgriff_klappbuch_hilfe => 'Pull each strip aside on its own.';

  @override
  String get handgriff_klappbuch_klammer =>
      'Does the whole figure fit? Then it’s time for the peg.';

  @override
  String get handgriff_klappbuch_zwei =>
      'Two of the parts belong together. The third doesn’t yet.';

  @override
  String get handgriff_klappbuch_keins =>
      'Nothing here goes together yet. It’s funny, though.';

  @override
  String ankunft_ziehen_maus(Object pfeil) {
    return 'Drag with the mouse button held, this way: $pfeil. Or hold $pfeil.';
  }

  @override
  String ankunft_ziehen_finger(Object pfeil) {
    return 'Drag your finger this way: $pfeil';
  }

  @override
  String get ankunft_treffen_taste =>
      'Press E or click when the light is in the middle.';

  @override
  String get ankunft_treffen_finger =>
      'Tap the picture when the light is in the middle.';

  @override
  String get ankunft_ra2_runter => 'Go downstairs';

  @override
  String get ankunft_ra2_umsehen => 'Look around';

  @override
  String get ankunft_ra2_tuer => 'Open the door';

  @override
  String get ankunft_ra2_naeher => 'Step closer';

  @override
  String get ankunft_ra2_nichts => 'Say nothing';

  @override
  String get ankunft_ra3_folgen => 'Follow the song';

  @override
  String get ankunft_ra3_atem => 'Don’t breathe';

  @override
  String get ankunft_ra3_lauschen => 'Keep listening';

  @override
  String get ankunft_ra4_schleichen => 'Creep closer';

  @override
  String get ankunft_ra4_tuer => 'Push the door open';

  @override
  String get ankunft_ra4_platz => 'Step aside';

  @override
  String get ankunft_ra4_schnuppern => 'Sniff the air';

  @override
  String get ankunft_ra5_leuchter => 'Light the candles';

  @override
  String get ankunft_ra5_flasche => 'Put the bottle down';

  @override
  String get ankunft_ra5_hut => 'Straighten the hat';

  @override
  String get ankunft_ra6_haende => 'Put your hands somewhere else';

  @override
  String get ankunft_ra6_tee => 'Pour the tea';

  @override
  String get ankunft_ra6_fenster => 'Open the window';

  @override
  String get ankunft_ra6_nicken => 'Nod';

  @override
  String get ankunft_ra7_spuelen => 'Wash the cup';

  @override
  String get ankunft_ra7_loeffel => 'Put the spoon down';

  @override
  String get ankunft_ra7_notieren => 'Write it down';

  @override
  String get ankunft_ra7_nein => 'No.';

  @override
  String get ankunft_ra7_katze => 'Stroke the cat';

  @override
  String get ankunft_ra8_lauschen => 'Listen';

  @override
  String get ankunft_ra8_decke => 'Pull up the blanket';

  @override
  String get ankunft_ra8_rudern => 'Row';

  @override
  String get ankunft_ra8_rand => 'Look at the edge';

  @override
  String get ankunft_ra9_zuhoeren => 'Listen';

  @override
  String get ankunft_ra9_seil => 'Pull the boat in';

  @override
  String get ankunft_ra9_nachsehen => 'Check';

  @override
  String get ankunft_ra9_hin => 'Walk over';

  @override
  String get ankunft_n2_lauschen => 'Listen for a sound';

  @override
  String get ankunft_n2_schnarchen => 'Keep snoring';

  @override
  String get ankunft_n2_rubbeln => 'Rub your forehead';

  @override
  String get ankunft_n2_sanduhr => 'Turn the hourglass';

  @override
  String get ankunft_n3_kissen => 'Plump the pillow';

  @override
  String get ankunft_n3_zaehlen => 'Count again';

  @override
  String get ankunft_n3_hin => 'Walk to the galley';

  @override
  String get ankunft_n3_dampf => 'Look into the steam';

  @override
  String get ankunft_n4_wischen => 'Wipe the plate';

  @override
  String get ankunft_n4_ticken => 'Listen to the ticking';

  @override
  String get ankunft_n4_lupe => 'Slide the loupe over it';

  @override
  String get ankunft_n5_lauschen => 'Listen down the corridor';

  @override
  String get ankunft_n5_klopfen => 'Knock';

  @override
  String get ankunft_n5_gesundheit => 'Say bless you';

  @override
  String get ankunft_n5_kratzen => 'Scrape off a drop';

  @override
  String get ankunft_n6_herein => 'Wave them in';

  @override
  String get ankunft_n6_zeigen => 'Point at the clock';

  @override
  String get ankunft_n6_nicken => 'Nod';

  @override
  String get ankunft_n6_gaehnen => 'Yawn along';

  @override
  String get ankunft_n7_nochmal => 'Start again';

  @override
  String get ankunft_n7_sagen => 'Tell your reflection';

  @override
  String get ankunft_n7_taschen => 'Empty your pockets';

  @override
  String get ankunft_n7_schauen => 'Next, please';

  @override
  String get ankunft_n8_pfeifen => 'Blow the whistle';

  @override
  String get ankunft_n8_schleichen => 'Sneak past';

  @override
  String get ankunft_n8_zuklappen => 'Close a suitcase';

  @override
  String get ankunft_n8_niesen => 'Don\'t sneeze';

  @override
  String get ankunft_n9_balkon => 'Look up at the balcony';

  @override
  String get ankunft_n9_fuehlen => 'Check it\'s there';

  @override
  String get ankunft_n9_zaehlen => 'Count the steps';

  @override
  String get ankunft_n9_niesen => 'Sneeze';

  @override
  String get ankunft_s2_atmen => 'Breathe through your nose';

  @override
  String get ankunft_s2_reden => 'Keep listening';

  @override
  String get ankunft_s2_anbieten => 'Slide the coffee over';

  @override
  String get ankunft_s2_winken => 'Wave back';

  @override
  String get ankunft_s3_strich => 'Draw a stroke';

  @override
  String get ankunft_s3_hoeren => 'Listen this time';

  @override
  String get ankunft_s3_wuenschen => 'Wish for something';

  @override
  String get ankunft_s3_schrank => 'Open the cupboard';

  @override
  String get ankunft_s4_naeher => 'Closer';

  @override
  String get ankunft_s4_hundert => 'Count it out';

  @override
  String get ankunft_s4_druecken => 'Push';

  @override
  String get ankunft_s4_blinzeln => 'Blink';

  @override
  String get ankunft_s5_nach => 'Follow the shadow';

  @override
  String get ankunft_s5_raeuspern => 'Clear your throat';

  @override
  String get ankunft_s5_ohren => 'Cover your ears';

  @override
  String get ankunft_s5_platz => 'Make way';

  @override
  String get ankunft_s6_band => 'Smooth down the tape';

  @override
  String get ankunft_s6_boden => 'SIT HERE';

  @override
  String get ankunft_s6_messen => 'Measure it';

  @override
  String get ankunft_s6_leihen => 'Lend it';

  @override
  String get ankunft_s6_hut => 'Hat over your face';

  @override
  String get ankunft_s7_verstecken => 'Hide';

  @override
  String get ankunft_s7_bringen => 'Carry the cups in';

  @override
  String get ankunft_s7_methode => 'By the book';

  @override
  String get ankunft_s8_ruetteln => 'Rattle the door';

  @override
  String get ankunft_s8_leise => 'Quietly through the building';

  @override
  String get ankunft_s8_lesen => 'Read on';

  @override
  String get ankunft_s9_tropfen => 'Catch a drop';

  @override
  String get ankunft_s9_antworten => 'Answer';

  @override
  String get ankunft_s9_gehen => 'Along the street';

  @override
  String get ankunft_s9_klingeln => 'Ring the bell';

  @override
  String get ankunft_s9_falk => 'FALK CUTTINGS BUREAU';

  @override
  String get ankunft_s9_detektei => 'DETECTIVE AGENCY';

  @override
  String get ankunft_bp2_serviette => 'Hand over a napkin';

  @override
  String get ankunft_bp2_zuhoeren => 'Listen';

  @override
  String get ankunft_bp2_lauschen => 'Listen to the wind';

  @override
  String get ankunft_bp2_haut => 'Poke the coffee';

  @override
  String get ankunft_bp3_lied => 'Pick a song';

  @override
  String get ankunft_bp3_kreis => 'Circle a name';

  @override
  String get ankunft_bp3_zaehlen => 'Count along';

  @override
  String get ankunft_bp4_waten => 'Wade in';

  @override
  String get ankunft_bp4_anstupsen => 'Nudge a swan';

  @override
  String get ankunft_bp4_angeln => 'Pull the bag in';

  @override
  String get ankunft_bp5_abwarten => 'Wait it out';

  @override
  String get ankunft_bp5_hinsehen => 'Look';

  @override
  String get ankunft_bp5_abwinken => 'Wave it away';

  @override
  String get ankunft_bp6_hoch => 'Look up';

  @override
  String get ankunft_bp6_warten => 'Wait';

  @override
  String get ankunft_bp6_nagel => 'Hit the nail';

  @override
  String get ankunft_bp7_reichen => 'Hand over the cup';

  @override
  String get ankunft_bp7_wischen => 'Wipe the windscreen';

  @override
  String get ankunft_bp7_schweigen => 'Say nothing';

  @override
  String get ankunft_bp8_fenster => 'Open the window';

  @override
  String get ankunft_bp8_taste => 'Press e';

  @override
  String get ankunft_bp8_oeffnen => 'Open the door';

  @override
  String get ankunft_bp9_gruessen => 'Greet the pelican';

  @override
  String get ankunft_bp9_zusehen => 'Watch';

  @override
  String get ankunft_bp9_nachlesen => 'Read them again';

  @override
  String get ankunft_sk2_blinzeln => 'Blink';

  @override
  String get ankunft_sk2_erinnern => 'Remember';

  @override
  String get ankunft_sk2_schimpfen => 'Let the grumbling out';

  @override
  String get ankunft_sk2_reinhoeren => 'Listen in';

  @override
  String get ankunft_sk3_tee => 'Hand out tea';

  @override
  String get ankunft_sk3_vorbei => 'Look past her';

  @override
  String get ankunft_sk3_hinsehen => 'Smile back';

  @override
  String get ankunft_sk4_loeffeln => 'Eat your soup';

  @override
  String get ankunft_sk4_anbieten => 'Offer a spoonful';

  @override
  String get ankunft_sk4_kamin => 'Walk to the fire';

  @override
  String get ankunft_sk5_haube => 'Lift the lid';

  @override
  String get ankunft_sk5_stuhl => 'Move the chairs';

  @override
  String get ankunft_sk5_aushalten => 'Bear the silence';

  @override
  String get ankunft_sk6_ansehen => 'Look closely';

  @override
  String get ankunft_sk6_riechen => 'Smell it';

  @override
  String get ankunft_sk6_mitgehen => 'Walk with him';

  @override
  String get ankunft_sk6_nicken => 'Nod';

  @override
  String get ankunft_sk7_gaehnen => 'Yawn';

  @override
  String get ankunft_sk7_winken => 'Wave';

  @override
  String get ankunft_sk7_lauschen => 'Listen';

  @override
  String get ankunft_sk8_zuhoeren => 'Listen';

  @override
  String get ankunft_sk8_bericht => 'Pull out the report';

  @override
  String get ankunft_sk8_anlegen => 'Add the other half';

  @override
  String get ankunft_sk8_rand => 'Trace the edge';

  @override
  String get ankunft_sk9_durchatmen => 'Take a breath';

  @override
  String get ankunft_sk9_mitlesen => 'Read along';

  @override
  String get ankunft_sk9_naeher => 'Step closer';

  @override
  String get ankunft_sk9_nehmen => 'Take the phone';

  @override
  String get ankunft_gw2_streichen => 'Strike it out';

  @override
  String get ankunft_gw2_uhr => 'Look at the clock';

  @override
  String get ankunft_gw2_soufflieren => 'Prompt him';

  @override
  String get ankunft_gw2_anstossen => 'Raise a glass';

  @override
  String get ankunft_gw3_nachlegen => 'Add a log';

  @override
  String get ankunft_gw3_stellen => 'Set to fifteen';

  @override
  String get ankunft_gw3_naeher => 'Come closer';

  @override
  String get ankunft_gw4_nachfragen => 'Ask again';

  @override
  String get ankunft_gw4_still => 'Keep still';

  @override
  String get ankunft_gw4_nachsehen => 'Watch him go';

  @override
  String get ankunft_gw4_mitreden => 'Join in';

  @override
  String get ankunft_gw5_leuchten => 'Shine a light';

  @override
  String get ankunft_gw5_weiter => 'Follow the thought';

  @override
  String get ankunft_gw5_hinunter => 'Look down';

  @override
  String get ankunft_gw5_hinsehen => 'Look at him';

  @override
  String get ankunft_gw6_zudecken => 'Tuck them in';

  @override
  String get ankunft_gw6_drehen => 'Turn the boot';

  @override
  String get ankunft_gw6_ausrollen => 'Unroll it';

  @override
  String get ankunft_gw6_umblaettern => 'Turn the page';

  @override
  String get ankunft_gw7_aufwachen => 'Wake up';

  @override
  String get ankunft_gw7_reiben => 'Rub your hands';

  @override
  String get ankunft_gw7_schleichen => 'Tiptoe over';

  @override
  String get ankunft_gw7_zaehlen => 'Count the shoes';

  @override
  String get ankunft_gw8_spuren => 'Count the trails';

  @override
  String get ankunft_gw8_pruefen => 'Check it';

  @override
  String get ankunft_gw8_licht => 'Hold it to the light';

  @override
  String get ankunft_gw8_vorbei => 'Walk past once more';

  @override
  String get ankunft_gw9_licht => 'Follow the light';

  @override
  String get ankunft_gw9_wecken => 'Wake them';

  @override
  String get ankunft_gw9_kabel => 'Follow the wire';

  @override
  String get ankunft_gw9_melden => 'Raise your hand';

  @override
  String get ein_titel => 'Breaking and Returning';

  @override
  String get ein_unter =>
      'Granny Lockett was a burglar. Now she wants to give everything back, and the two of you are her legs.';

  @override
  String get ein_text =>
      'You each see something different: you hold the lamp, I see the marbles. Talk to each other, but quietly, somebody is asleep.';

  @override
  String get ein_hin => 'Gloves on';

  @override
  String get ein_1 =>
      'Every night you return something Granny once took. In every room there is a task for two.';

  @override
  String get ein_2 =>
      'You only see one half, the other end of the line sees the other. Call out what you see.';

  @override
  String get ein_3 =>
      'Too much noise, and somebody sits up in bed. Then only a good answer will help.';

  @override
  String ein_zimmer_von(int n, int alle) {
    return 'Room $n of $alle';
  }

  @override
  String get ein_hilfe => 'Let Granny do it (costs a star)';

  @override
  String ein_pause_bei(String name) {
    return '$name is taking a short break.';
  }

  @override
  String get ein_wache_text =>
      'You are sitting by the bed, humming. When the ring closes around the moon, tap. Three notes in a row and the house grows quieter.';

  @override
  String get ein_wache => 'You sit by the bed';

  @override
  String get ein_heim => 'Go home';

  @override
  String ein_laerm(int n, int alle) {
    return 'Noise: $n of $alle';
  }

  @override
  String get ein_wach => 'Somebody has woken up!';

  @override
  String get ein_naechte => 'Granny’s twelve nights';

  @override
  String ein_naechte_text(int n, int alle) {
    return '$n of $alle things are back.';
  }

  @override
  String get ein_erste => 'Listen to Granny';

  @override
  String ein_naechste(String titel) {
    return 'Next: $titel';
  }

  @override
  String get ein_mitten => 'Back into the house';

  @override
  String ein_mitten_text(String titel, int n) {
    return '$titel: you are still outside room $n.';
  }

  @override
  String get ein_mit_oma => 'Alone, with Granny on the radio';

  @override
  String get ein_mit_oma_text =>
      'You are in the house, and she always takes the other half.';

  @override
  String get ein_zu_zweit => 'Together, each on your own device';

  @override
  String get ein_zu_zweit_text =>
      'One code is all it takes. Three or four can play as well: whoever is not in the room hums by the bed.';

  @override
  String get ein_tag => 'Granny’s errand for today';

  @override
  String get ein_tag_text =>
      'One small thing, four rooms. The same for everybody.';

  @override
  String get ein_tag_fertig => 'Everything is back for today.';

  @override
  String get ein_tag_schein =>
      'One small thing has to go back, and nobody must wake up.';

  @override
  String get ein_frei => 'Just climb in';

  @override
  String get ein_frei_text => 'A different house every time.';

  @override
  String get ein_uebung => 'Granny’s cellar';

  @override
  String ein_uebung_text(int n, int alle) {
    return 'Practise each task on its own. You know $n of $alle already.';
  }

  @override
  String get ein_wie_schwer => 'How hard?';

  @override
  String get ein_stufe_0 => 'Cosy';

  @override
  String get ein_stufe_1 => 'Lively';

  @override
  String get ein_stufe_2 => 'Tricky';

  @override
  String get ein_stufe_3 => 'For master thieves';

  @override
  String get ein_bereit => 'Ready';

  @override
  String ein_wartet(String wer) {
    return 'Nearly there. Still waiting for: $wer';
  }

  @override
  String get ein_tuer => 'In we go';

  @override
  String get ein_du => 'Your part';

  @override
  String ein_andere(String name) {
    return '$name does the rest.';
  }

  @override
  String ein_zusammen(String a, String b) {
    return 'In the room: $a and $b';
  }

  @override
  String get ein_morgen => 'The next morning';

  @override
  String get ein_still => 'Nobody woke up.';

  @override
  String ein_geweckt(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n times, somebody sat up in bed.',
      two: 'Twice, somebody sat up in bed.',
      one: 'Once, somebody sat up in bed.',
    );
    return '$_temp0';
  }

  @override
  String ein_geholfen(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Granny helped out $n times.',
      two: 'Granny helped out twice.',
      one: 'Granny helped out once.',
    );
    return '$_temp0';
  }

  @override
  String get ein_warum => 'Why she took it';

  @override
  String get ein_album => 'Granny’s photo album';

  @override
  String ein_album_text(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'You have spotted him in $n of twelve photographs.',
      zero: 'Twelve photographs. Look closely, there is more in them than Granny admits.',
    );
    return '$_temp0';
  }

  @override
  String get ein_foto_tipp =>
      'Tap the photograph if somebody catches your eye.';

  @override
  String get ein_foto_beschreibung =>
      'An old photograph. In the background stands a man with his back to the camera.';

  @override
  String get ein_foto_suchen => 'Look at the man in the background';

  @override
  String get ein_noch_zu =>
      'This photograph is still stuck down. First the thing has to go back.';

  @override
  String get ein_nochmal => 'Once more';

  @override
  String get ein_neues_haus => 'Another house';

  @override
  String get ein_wahl_nacht => 'What are you taking back?';

  @override
  String get ein_ruht => 'Everybody is holding their breath';

  @override
  String ein_ruht_text(String wer) {
    return '$wer is away just now. As soon as you are all back, it carries on at the same spot.';
  }

  @override
  String get ein_laeuft =>
      'The others are already in the house. You will be in on the next break-in.';

  @override
  String ein_zurueck(String ding) {
    return 'Returned: $ding';
  }

  @override
  String get ein_blatt => 'A Puzzling Return';

  @override
  String get ein_ende_titel => 'Everything is back';

  @override
  String get ein_schild => 'Granny Lockett';

  @override
  String get abzeichen_rueckgabe => 'All Returned';

  @override
  String get abzeichen_rueckgabe_text =>
      'Return all twelve things that Granny Lockett took.';

  @override
  String get abzeichen_sockenleise => 'On Tiptoe';

  @override
  String get abzeichen_sockenleise_text =>
      'Return something ten times without waking anybody.';

  @override
  String get abzeichen_ruecken => 'A Familiar Back';

  @override
  String get abzeichen_ruecken_text =>
      'Spot the same man in all twelve photographs in Granny’s album.';

  @override
  String get ein_zeile =>
      'Granny Lockett used to be a burglar. Now she wants to give everything back, at night and in socks. You see one half of the room, the voice on the radio sees the other.';

  @override
  String get ein_marke => 'For two, up to four, or alone with Granny';

  @override
  String ein_plakat_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n of twelve things are back',
      one: 'One thing is back',
    );
    return '$_temp0';
  }

  @override
  String get ankunft_af2_klopfen => 'Knock';

  @override
  String get ankunft_af2_wiese => 'Walk over';

  @override
  String get ankunft_af2_quietsch => 'squeak';

  @override
  String get ankunft_af2_lauschen => 'Listen with him';

  @override
  String get ankunft_af2_abreissen => 'Tear off the years';

  @override
  String get ankunft_af2_warte => 'Waiting list';

  @override
  String get ankunft_af2_umdrehen => 'Turn around';

  @override
  String get ankunft_af3_tippen => 'Tap the line';

  @override
  String get ankunft_af3_wischen => 'Smudge the ink';

  @override
  String get ankunft_af3_fragen => 'Go through the list';

  @override
  String get ankunft_af3_nicken => 'Nod politely';

  @override
  String get ankunft_af3_zaehlen => 'Count the chairs';

  @override
  String get ankunft_af4_zudrehen => 'Turn off the tap';

  @override
  String get ankunft_af4_lampen => 'Switch on the lamps';

  @override
  String get ankunft_af4_hand => 'Hold its hand';

  @override
  String get ankunft_af4_nachsehen => 'Watch her go';

  @override
  String get ankunft_af5_dazu => 'Join them';

  @override
  String get ankunft_af5_wie => 'Pardon?';

  @override
  String get ankunft_af5_vergleichen => 'Compare';

  @override
  String get ankunft_af5_stift => 'Take the pen';

  @override
  String get ankunft_af5_schreiben => 'Write it down';

  @override
  String get ankunft_af6_horchen => 'Listen closely';

  @override
  String get ankunft_af6_blaettern => 'Turn the page';

  @override
  String get ankunft_af6_pfeifen => 'Whistle innocently';

  @override
  String get ankunft_af6_standhalten => 'Hold her gaze';

  @override
  String get ankunft_af6_nebeneinander => 'Lay side by side';

  @override
  String get ankunft_af7_spatzen => 'Watch the sparrows';

  @override
  String get ankunft_af7_butter => 'Pass the butter';

  @override
  String get ankunft_af7_folgen => 'Follow her eyes';

  @override
  String get ankunft_af7_blatt => 'Lift a leaf';

  @override
  String get ankunft_af8_hinaus => 'Ride to the end';

  @override
  String get ankunft_af8_lupe => 'Move the glass';

  @override
  String get ankunft_af8_kante => 'Along the edge';

  @override
  String get ankunft_af8_weg => 'Go in';

  @override
  String get ankunft_af9_erinnern => 'Know the way';

  @override
  String get ankunft_af9_damals => 'Think back';

  @override
  String get ankunft_af9_leeren => 'Reach into your pocket';

  @override
  String get ankunft_af9_zuknoepfen => 'Do up the buttons';

  @override
  String get ankunft_sg2_festhalten => 'Hold on';

  @override
  String get ankunft_sg2_auge => 'Open an eye';

  @override
  String get ankunft_sg2_loslassen => 'Lift one finger';

  @override
  String get ankunft_sg2_horchen => 'Listen';

  @override
  String get ankunft_sg2_aufstehen => 'Get up';

  @override
  String get ankunft_sg3_schnuppern => 'Sniff';

  @override
  String get ankunft_sg3_wind => 'Nose to the wind';

  @override
  String get ankunft_sg3_lampe => 'Turn up the lamp';

  @override
  String get ankunft_sg3_schliessen => 'Put two and two together';

  @override
  String get ankunft_sg4_zwinkern => 'Wink back';

  @override
  String get ankunft_sg4_aufheben => 'Pick up button after button';

  @override
  String get ankunft_sg4_deckel => 'Push the lid down';

  @override
  String get ankunft_sg4_mithelfen => 'Lend a hand';

  @override
  String get ankunft_sg5_nachsehen => 'Watch him go';

  @override
  String get ankunft_sg5_glas => 'Hold out your glass';

  @override
  String get ankunft_sg5_essen => 'Eat first';

  @override
  String get ankunft_sg5_umdrehen => 'Turn round';

  @override
  String get ankunft_sg6_starren => 'Stare back';

  @override
  String get ankunft_sg6_abgehen => 'Look at each loaf';

  @override
  String get ankunft_sg6_wind => 'Follow the wind';

  @override
  String get ankunft_sg6_nase => 'Sniff along';

  @override
  String get ankunft_sg7_auslaufen => 'Let it run down';

  @override
  String get ankunft_sg7_abziehen => 'Peel off a strip';

  @override
  String get ankunft_sg7_zusehen => 'Watch Clara';

  @override
  String get ankunft_sg7_erinnern => 'Think back';

  @override
  String get ankunft_sg8_aufschlagen => 'Open the notebook';

  @override
  String get ankunft_sg8_unterstreichen => 'Underline';

  @override
  String get ankunft_sg8_anzuenden => 'Light a lamp';

  @override
  String get ankunft_sg8_weiterlesen => 'Read on';

  @override
  String get ankunft_sg9_reiten => 'Ride on';

  @override
  String get ankunft_sg9_summen => 'Hum along';

  @override
  String get ankunft_sg9_nicken => 'Nod';

  @override
  String get ankunft_sg9_festhalten => 'Hold on to the letter';

  @override
  String get ankunft_sg9_tragen => 'Carry it on';

  @override
  String get ankunft_zb2_aufziehen => 'Wind up the gate';

  @override
  String get ankunft_zb2_einrasten => 'Let it click into place';

  @override
  String get ankunft_zb2_nachsehen => 'Watch him go';

  @override
  String get ankunft_zb2_winken => 'Wave back';

  @override
  String get ankunft_zb3_tassen => 'Put down the cup';

  @override
  String get ankunft_zb3_plaudern => 'Keep chatting';

  @override
  String get ankunft_zb3_licht => 'Hold it up to the light';

  @override
  String get ankunft_zb3_weitergehen => 'To the next door';

  @override
  String get ankunft_zb3_verzeihung => 'I beg your pardon, Mr Hedgehog.';

  @override
  String get ankunft_zb4_laeuten => 'Ring quietly';

  @override
  String get ankunft_zb4_ding => 'ding';

  @override
  String get ankunft_zb4_ansehen => 'Look back at him';

  @override
  String get ankunft_zb4_vorstellen => 'Picture that';

  @override
  String get ankunft_zb4_ausstrecken => 'Reach out your hand';

  @override
  String get ankunft_zb5_runde => 'Start the round';

  @override
  String get ankunft_zb5_hinaussehen => 'Look outside';

  @override
  String get ankunft_zb5_anzuenden => 'Light a lantern';

  @override
  String get ankunft_zb5_mitgehen => 'Go with him';

  @override
  String get ankunft_zb6_warten => 'Wait';

  @override
  String get ankunft_zb6_eintauchen => 'Dip the pen';

  @override
  String get ankunft_zb6_hinhoeren => 'Listen closely';

  @override
  String get ankunft_zb6_tick => 'tick';

  @override
  String get ankunft_zb6_tack => 'tock';

  @override
  String get ankunft_zb6_abwarten => 'Let him think';

  @override
  String get ankunft_zb7_pst => 'Shh';

  @override
  String get ankunft_zb7_pssst => 'shh';

  @override
  String get ankunft_zb7_waermen => 'Let it warm up';

  @override
  String get ankunft_zb7_anheben => 'Lift the corner';

  @override
  String get ankunft_zb8_zaehlen => 'Count';

  @override
  String get ankunft_zb8_nachschenken => 'Pour';

  @override
  String get ankunft_zb8_licht => 'Light the candles';

  @override
  String get ankunft_zb8_bleiben => 'They\'re staying.';

  @override
  String get ankunft_zb8_nocheine => 'Might there be another?';

  @override
  String get ankunft_zb9_aufmachen => 'Open the door';

  @override
  String get ankunft_zb9_telegramm => 'TELEGRAM';

  @override
  String get ankunft_zb9_weiterlesen => 'Read on';

  @override
  String get ankunft_zb9_postamt => 'POST OFFICE';

  @override
  String get ankunft_zb9_extra => 'Is that extra?';

  @override
  String get ankunft_zb9_antwort => 'Look for an answer';

  @override
  String get ankunft_zb9_also => 'Well …';

  @override
  String get ankunft_zb9_nun => 'You see …';

  @override
  String get ankunft_zb9_tja => 'Hmm …';

  @override
  String get ankunft_zb9_hinsehen => 'Look closely';

  @override
  String get haende_titel => 'Four Hands';

  @override
  String get haende_spaeter => 'Later';

  @override
  String haende_neu(String ding) {
    return '$ding. That takes four hands.';
  }

  @override
  String get haende_anpacken => 'Lend a hand';

  @override
  String get haende_rufen => 'Call the others';

  @override
  String get haende_wartet =>
      'You have called. Whoever gets here first lends a hand.';

  @override
  String haende_ruft(String name, String ding) {
    return '$name needs two more hands: $ding.';
  }

  @override
  String get haende_komme => 'On my way';

  @override
  String get haende_nicht => 'Not just now';

  @override
  String haende_hilft(String name) {
    return 'With $name';
  }

  @override
  String haende_allein(String name) {
    return '$name happens to be nearby and has nothing to do just now.';
  }

  @override
  String get haende_zusammen => 'You can call whoever else is about.';

  @override
  String get haende_keiner => 'Nobody else is in this chapter just now.';

  @override
  String haende_weg(String name) {
    return '$name has stepped away. You can try again later.';
  }

  @override
  String get haende_lassen => 'Skip the rest';

  @override
  String get haende_rand => 'In the margin of the casebook';

  @override
  String get haende_zu => 'Close the book';

  @override
  String get haende_frage => 'What do you two write underneath?';

  @override
  String get haende_frage_allein => 'What do you write underneath?';

  @override
  String get haende_einig => 'Agree on one and it goes in.';

  @override
  String get haende_verzeiht =>
      'In return the report will turn a blind eye once.';

  @override
  String get haende_tut => 'has both hands full';

  @override
  String get haende_sammlung => 'Margin Notes';

  @override
  String get haende_sammlung_text =>
      'Lenz writes in pencil, Marlies in sky blue. Neither thought anybody else would read it.';

  @override
  String get haende_leer =>
      'Nothing in the margins yet. Every chapter has one spot where a single pair of hands is not enough. Behind it, things get worth reading.';

  @override
  String haende_zahl(int da, int alle) {
    return '$da of $alle found';
  }

  @override
  String get haende_fehlt => 'There is a note missing here.';

  @override
  String get haende_deine => 'Underneath it says';

  @override
  String get abzeichen_haende => 'Four Hands';

  @override
  String get abzeichen_haende_text =>
      'In ten chapters, find what only two can find.';

  @override
  String get abzeichen_randnotiz => 'Read to the Margins';

  @override
  String get abzeichen_randnotiz_text =>
      'Find every note Lenz and Marlies left in the margins.';

  @override
  String haende_besetzt(String a, String b) {
    return '$a and $b have their hands full here just now.';
  }

  @override
  String haende_geschafft(String a, String b) {
    return '$a and $b have found something in the margin of the casebook. You can read it in the archive under Margin Notes.';
  }

  @override
  String get handgriff_zuzweit_auftrag =>
      'Bring together the ones who belong together.';

  @override
  String get handgriff_zuzweit_anfang =>
      'Tap the people and see what they do all day.';

  @override
  String get handgriff_zuzweit_redet =>
      'There they are, the two of them. Who’ll go first?';

  @override
  String get handgriff_zuzweit_gut => 'There you go. Those two won’t stop now.';

  @override
  String get handgriff_zuzweit_falsch1 =>
      'They both praise the weather. Then there’s nothing left to praise.';

  @override
  String get handgriff_zuzweit_falsch2 =>
      'A long silence. Somebody discovers their own shoes.';

  @override
  String get handgriff_zuzweit_falsch3 => 'Very nice. And very short.';

  @override
  String get handgriff_zuzweit_tipp =>
      'The two who are glowing. Lead them to each other.';

  @override
  String get handgriff_ausprobieren_auftrag =>
      'Find out what the old things are for.';

  @override
  String get handgriff_ausprobieren_anfang =>
      'What might help? Drag one of these into the picture.';

  @override
  String get handgriff_ausprobieren_hoch => 'That fits. Now pull upwards.';

  @override
  String get handgriff_ausprobieren_runter =>
      'That fits. Now push it down inside.';

  @override
  String get handgriff_ausprobieren_tippen => 'That fits. One snip will do.';

  @override
  String get handgriff_ausprobieren_halten => 'That fits. Now press and hold.';

  @override
  String get handgriff_ausprobieren_reiben =>
      'That fits. Now back and forth until it feels right.';

  @override
  String get handgriff_ausprobieren_falsch =>
      'Nicely thought of. It just was never made for that.';

  @override
  String handgriff_ausprobieren_gut(String ding) {
    return 'So that’s what it is: $ding.';
  }

  @override
  String get handgriff_treppenhaus_auftrag =>
      'Bring everyone what belongs to them.';

  @override
  String get handgriff_treppenhaus_anfang =>
      'Put your ear to a door. Or peek through the letter slot below.';

  @override
  String get handgriff_treppenhaus_weiter =>
      'Drag the next one to the door where somebody’s waiting for it.';

  @override
  String get handgriff_treppenhaus_gut =>
      'A hand takes it. Somebody inside is very pleased.';

  @override
  String get handgriff_treppenhaus_falsch =>
      'The door opens. The door shuts. That wasn’t it.';

  @override
  String get saal_mitspielen => 'Join in';

  @override
  String get saal_kamera =>
      'Point your phone camera at the square or type in the code';

  @override
  String get saal_unter => 'This is the stage. Your phones are the hands.';

  @override
  String get saal_niemand => 'The front row is still empty.';

  @override
  String saal_stellt_ein(String name) {
    return '$name sets everything up on their phone and then raises the curtain.';
  }

  @override
  String get saal_weiter => 'Tap your phones once, all of you, and on we go.';

  @override
  String get saal_vonuns_text =>
      'Tap a person on your phone. Two points if most people think like you.';

  @override
  String get saal_blick => 'Eyes on the stage';

  @override
  String saal_platz(int platz) {
    return 'Place $platz';
  }

  @override
  String saal_dazu(int punkte) {
    return '+$punkte';
  }

  @override
  String get saal_gleich => 'The stage will show it in a moment.';

  @override
  String saal_noch_leute(int fehlen) {
    String _temp0 = intl.Intl.pluralLogic(
      fehlen,
      locale: localeName,
      other: '$fehlen more people, then we can start.',
      one: 'One more person, then we can start.',
    );
    return '$_temp0';
  }

  @override
  String saal_gesucht_fach(String name) {
    return '$name is picking a drawer on their phone. Everyone else reads their secret rule.';
  }

  @override
  String saal_gesucht_ohren(String name) {
    return 'Everyone else sees the word on their phone and describes it. $name is all ears.';
  }

  @override
  String saal_gesucht_augen(String name) {
    return 'Everyone else sees the word on their phone and acts it out. $name watches closely.';
  }

  @override
  String get saal_erraten => 'guessed';

  @override
  String get saal_hotel_letzte =>
      'All questions have been asked. Pick the right explanation on your phone.';

  @override
  String get saal_zeuge_bauen =>
      'Everyone else puts the face together on their phone.';

  @override
  String get saal_geruecht_malen => 'Everybody draws';

  @override
  String get saal_geruecht_malen_text =>
      'Every note has a different sentence. No peeking at the others.';

  @override
  String get saal_geruecht_raten => 'Everybody guesses';

  @override
  String get saal_geruecht_raten_text =>
      'The notes have moved on by one. What does the drawing show?';

  @override
  String get saal_geruecht_wahl =>
      'Which drawing goes on the front page? Vote on your phone.';

  @override
  String saal_wette_wunsch(String name) {
    return '$name picks a drawer on the phone. Everyone else may make a wish.';
  }

  @override
  String get saal_unruh_los => 'Talk, and the cabinet will open';

  @override
  String get saal_unruh_wette => 'Two cabinets, two teams';

  @override
  String get saal_unruh_vorher =>
      'One person sees the cabinet on their phone, everyone else the manual. Tap “I am ready”.';

  @override
  String get saal_unruh_redet =>
      'Describe what you see. No peeking at the others’ screens.';

  @override
  String saal_unruh_sieg(String mannschaft) {
    return '$mannschaft were faster';
  }

  @override
  String get saal_alibi_karten =>
      'Read your card on your phone. One person has the false alibi. Give nothing away.';

  @override
  String saal_alibi_antworte(String name) {
    return '$name answers out loud. Everyone else listens closely.';
  }

  @override
  String saal_alibi_macht(String name) {
    return '$name acts it out. Everyone else watches closely.';
  }

  @override
  String get saal_alibi_strich =>
      'A single stroke on the phone, then it is the next person’s turn.';

  @override
  String get saal_alibi_stimmt =>
      'Who is making it up? Talk it over and vote on your phones.';

  @override
  String get saal_titel => 'Big Stage';

  @override
  String get saal_marke => 'For your TV or computer';

  @override
  String get saal_worum =>
      'One big screen shows the game, your phones are the hands.';

  @override
  String get saal_1 =>
      'Open this page on the screen everyone can see and set the stage.';

  @override
  String get saal_2 =>
      'Everyone points their phone camera at the square. Nobody needs an account.';

  @override
  String get saal_3 => 'Tap a game on your phone and the curtain goes up.';

  @override
  String saal_adresse(String adresse) {
    return 'On your TV or computer, in the browser: $adresse';
  }

  @override
  String get saal_aufbauen => 'Set the stage';

  @override
  String get saal_dazukommen => 'Join a group as the stage';

  @override
  String get saal_dazukommen_text =>
      'Someone already has a group open on their phone? Then enter the code here.';

  @override
  String get saal_schon =>
      'This device is already playing in a group. A stage does not play, it only shows.';

  @override
  String get saal_zur_runde => 'Back to the group';

  @override
  String get saal_wuensche =>
      'Tap a game on your phone and the curtain goes up.';

  @override
  String saal_sucht(String name) {
    return '$name is choosing the game on the phone.';
  }

  @override
  String get saal_nur_handys =>
      'You play this one entirely on your phones. After that, the show goes on here.';

  @override
  String get saal_gast_text =>
      'Pick a game. Everyone can see your wish on the stage.';

  @override
  String get saal_vorhang_auf => 'Raise the curtain!';

  @override
  String get saal_klopft => 'The stage is knocking';

  @override
  String get saal_klopft_text =>
      'Let it in on the phone and the lights go on here.';

  @override
  String saal_dazuholen(String adresse) {
    return 'Make it bigger with a TV or computer: open $adresse there and enter the code.';
  }

  @override
  String get saal_haengt => 'The big stage is with you.';

  @override
  String saal_zeuge_schaut(String name) {
    return '$name is looking out of the window on the phone. Soon you will hear who sat there.';
  }

  @override
  String get saal_zeile => 'The telly shows the show, your phones play along.';

  @override
  String get saal_zeigen => 'On the big screen';

  @override
  String get saal_am_handy => 'Play on this phone';

  @override
  String get saal_handy_text =>
      'Your phone is the hand, not the stage. Open this address on the telly or the PC:';

  @override
  String get saal_doch_handy => 'This device is the stage';

  @override
  String get saal_doch_handy_text =>
      'This works if you are mirroring its screen to the telly. It cannot play as well.';

  @override
  String get kasse_saal =>
      'A telly or PC becomes the stage, you play on your phones.';

  @override
  String saal_vog_nacht(String name) {
    return '$name moves on in secret, on the phone. Everybody else can start guessing where.';
  }

  @override
  String get saal_vog_tag =>
      'Talk it over out loud. Tap a town on your phone and everybody sees it here.';

  @override
  String saal_vog_fast(String stadt) {
    return 'A near miss in $stadt!';
  }

  @override
  String get saal_gewonnen => 'You won!';

  @override
  String get saal_vog_verloren =>
      'Not this time. The whole route is showing again on the big screen.';

  @override
  String get saal_vog_buch => 'What is known so far';

  @override
  String get saal_nicht_gewonnen => 'Not this time.';

  @override
  String saal_maul_rolle(String rolle) {
    return 'You were: $rolle.';
  }

  @override
  String get saal_maul_rollen =>
      'Check your phone in secret to see who you are. These are all in the house tonight:';

  @override
  String saal_maul_wahl(String name, int zahl) {
    return '$name is choosing $zahl people on the phone. Have your say: this shows who is being considered.';
  }

  @override
  String get saal_maul_abst =>
      'Everybody votes on their phone. Nothing is shown until all votes are in.';

  @override
  String get saal_maul_daumen => 'Up or down?';

  @override
  String get saal_maul_unterwegs =>
      'Every envelope holds clean work or a slip. Meanwhile, take a good look at the faces.';

  @override
  String saal_maul_umschlag(int da, int alle) {
    return '$da of $alle envelopes are in';
  }

  @override
  String saal_maul_liest(String name) {
    return 'Only $name can see on the phone what it says. Do ask about it afterwards. Whether the answer is true is another matter.';
  }

  @override
  String saal_maul_anklage(int zahl) {
    return 'Talk it over, then everybody picks $zahl names on their phone. The names chosen most often count.';
  }

  @override
  String get saal_maul_lesen => 'Who gets to look at it?';

  @override
  String get vog_fertig_heute => 'Done for today';

  @override
  String get umhoeren_titel => 'Keep your ears open';

  @override
  String get umhoeren_zuhoeren => 'Listen in';

  @override
  String umhoeren_stand(int gehoert, int gesamt) {
    return '$gehoert of $gesamt conversations about the night heard';
  }

  @override
  String get umhoeren_nacheinander => 'Hear them one by one';

  @override
  String get umhoeren_selbst => 'Walk around and listen';

  @override
  String get umhoeren_weiter => 'Keep listening';

  @override
  String get umhoeren_genug => 'That will do';

  @override
  String get tipp_umhoeren_titel => 'Walk over and listen';

  @override
  String get tipp_umhoeren =>
      'People are standing about in pairs. Where it glows gold, they are talking about the night. The small signs are just gossip. When two of them are done, each goes off to find someone else.';

  @override
  String get begruessen_titel => 'Say hello to everyone';

  @override
  String get begruessen_hallo => 'Say hello';

  @override
  String get begruessen_anfang =>
      'Walk up to anyone you like. If they can see you, they will wave.';

  @override
  String begruessen_stand(int begruesst, int gesamt) {
    return 'You have met $begruesst of $gesamt';
  }

  @override
  String get begruessen_nacheinander => 'Meet them one after another';

  @override
  String get begruessen_selbst => 'Rather greet them yourself';

  @override
  String get begruessen_freut_mich => 'Pleased to meet you';

  @override
  String get begruessen_zurueck => 'Welcome! So glad everyone could come.';

  @override
  String get anklage_selbst => 'Rather walk up to them';

  @override
  String get anklage_nebeneinander => 'See them side by side';

  @override
  String get anklage_hingehen =>
      'Walk up to the person who did it. You only get this one try.';

  @override
  String get haus_laedt_begruessen => 'Everyone is drifting in …';

  @override
  String get haus_laedt_umhoeren =>
      'People are spreading out through the house …';

  @override
  String get haus_laedt_anklage => 'The four step forward …';

  @override
  String get saal_ohne_handys => 'Play without phones';

  @override
  String get saal_tv_1 =>
      'Press OK on “Set up the stage”. A square to scan will appear here.';

  @override
  String get fernseher_abholen => 'Take it to your phone';

  @override
  String get fernseher_abholen_text =>
      'Point your phone camera at the square. You can send it on from there.';

  @override
  String get fernseher_qr => 'Square to scan with your phone';

  @override
  String get taste_ok_halten => 'Hold OK';

  @override
  String get welt_hilfe_laufen_fern => 'Walk with the arrows on your remote.';

  @override
  String get buero_hilfe_fern =>
      'OK picks up a piece of furniture and puts it down. Hold OK to reach the drawer. Back returns you to the room.';

  @override
  String get saal_abbauen => 'Take down the stage?';

  @override
  String get saal_abbauen_alle =>
      'That ends the evening on the phones as well.';

  @override
  String get saal_abbauen_weiter => 'The phones carry on without the stage.';

  @override
  String get saal_abbauen_ja => 'Take it down';

  @override
  String get saal_abbauen_nein => 'Keep it up';

  @override
  String get boule_hilfe_fern =>
      'Aim with the arrows. Then hold OK and let go when the ring is small and green.';

  @override
  String halten_pad(String pfeil) {
    return 'Hold $pfeil.';
  }

  @override
  String wischen_pad(String taste) {
    return 'Press $taste a few times.';
  }

  @override
  String treffen_pad(String taste) {
    return 'Press $taste when the light is in the middle.';
  }

  @override
  String get emp_titel => 'Grand Reception';

  @override
  String get emp_unter =>
      'Every bell rings at once, and everyone serves on their own phone.';

  @override
  String get emp_text =>
      'Everyone gets the same task at the same moment. Whoever is fastest plays a trick on somebody.';

  @override
  String get emp_hin => 'To the reception';

  @override
  String get emp_1 =>
      'The bell rings for everyone at once, and everyone does the same. Each on their own phone.';

  @override
  String get emp_2 =>
      'Getting it done earns a point. Getting it done fastest earns another.';

  @override
  String get emp_3 =>
      'Whoever was fastest makes the next bell harder for somebody.';

  @override
  String get emp_laenge => 'How many courses?';

  @override
  String emp_kurz(int n) {
    return 'Small reception, $n bells';
  }

  @override
  String emp_lang(int n) {
    return 'Great banquet, $n bells';
  }

  @override
  String get emp_streiche => 'With tricks';

  @override
  String get emp_streiche_text =>
      'Upside down, in the dark, with a cat: whoever is ahead may be mean.';

  @override
  String get emp_gemaechlich_text =>
      'Everything runs slower on this device only. The comparison stays fair.';

  @override
  String get emp_los => 'Open the doors';

  @override
  String get emp_gang_0 => 'Compliments of the Kitchen';

  @override
  String get emp_gang_1 => 'The Starter';

  @override
  String get emp_gang_2 => 'The Soup';

  @override
  String get emp_gang_3 => 'The Fish';

  @override
  String emp_gang_von(int n, int von) {
    return 'Course $n of $von';
  }

  @override
  String emp_klingel_von(String gang, int n, int von) {
    return '$gang, $n of $von';
  }

  @override
  String get emp_waehle => 'Where will the bell ring?';

  @override
  String emp_waehle_text(String gang) {
    return '$gang: choose the room where everyone will serve.';
  }

  @override
  String emp_waehlt(String name) {
    return '$name is choosing the room';
  }

  @override
  String get emp_waehlt_text => 'Whoever is behind gets to choose.';

  @override
  String get emp_waehlt_erst =>
      'For the first course, chance decides who chooses.';

  @override
  String get emp_haupt_text =>
      'One last long task for everyone. Getting it done counts three times.';

  @override
  String get emp_laeuft => 'The others are still serving';

  @override
  String get emp_geschafft => 'Done!';

  @override
  String get emp_daneben => 'Missed it';

  @override
  String get emp_verpasst => 'You missed this bell';

  @override
  String get emp_plus_flink => 'Fastest';

  @override
  String get emp_plus_standhaft => 'Defied the trick';

  @override
  String get emp_plus_gelungen => 'Trick worked';

  @override
  String get emp_dein_streich => 'You were the fastest!';

  @override
  String get emp_dein_streich_text =>
      'Pick a trick, then tap the person it should hit.';

  @override
  String emp_heckt(String name) {
    return '$name is up to something';
  }

  @override
  String get emp_heckt_text => 'It might hit you.';

  @override
  String get emp_heckt_sicher => 'It will not hit you this time.';

  @override
  String get emp_heckt_saal => 'Who will it be?';

  @override
  String emp_streich_name(String was) {
    String _temp0 = intl.Intl.selectLogic(was, {
      'kopf': 'Upside down',
      'pudding': 'Wobbly pudding',
      'puppe': 'Doll’s house',
      'dunkel': 'Lights out',
      'katze': 'The cat',
      'konfetti': 'Confetti',
      'eile': 'Hurry',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String emp_trifft_dich(String was, String von) {
    String _temp0 = intl.Intl.selectLogic(was, {
      'kopf': '$von turns the house upside down for you',
      'pudding': '$von serves you wobbly pudding',
      'puppe': '$von puts you in the doll’s house',
      'dunkel': '$von switches your lights off',
      'katze': '$von sends you the cat',
      'konfetti': '$von throws confetti at your nose',
      'eile': '$von makes you hurry',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String emp_trifft(String was, String von, String wen) {
    String _temp0 = intl.Intl.selectLogic(was, {
      'kopf': '$von turns the house upside down for $wen',
      'pudding': '$von serves $wen wobbly pudding',
      'puppe': '$von puts $wen in the doll’s house',
      'dunkel': '$von switches the lights off for $wen',
      'katze': '$von sends $wen the cat',
      'konfetti': '$von throws confetti at $wen',
      'eile': '$von makes $wen hurry',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get emp_ende_text => 'Everyone is full, and nobody is fired.';

  @override
  String emp_ehre_flink(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Fastest $n times',
      one: 'Fastest once',
    );
    return '$_temp0';
  }

  @override
  String get emp_ehre_weste => 'Spotless, not a single stain';

  @override
  String get emp_ehre_schelm => 'The best tricks';

  @override
  String get emp_ehre_standhaft => 'Unshakeable';

  @override
  String get emp_ruht_text =>
      'The reception goes on as soon as two people are serving again.';

  @override
  String get emp_pause => 'The others keep serving.';

  @override
  String get emp_ruf_haltung => 'Composure!';

  @override
  String get emp_ruf_rache => 'I want revenge!';

  @override
  String get abzeichen_empfang => 'Full House';

  @override
  String get abzeichen_empfang_text => 'Serve at three grand receptions.';

  @override
  String get hand_titel => 'The Gauntlet';

  @override
  String hand_klingeln(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n bells',
      one: 'one bell',
    );
    return '$_temp0';
  }

  @override
  String get hand_unter =>
      'A duel in five short rounds. The glove flies back and forth as a message, and you each play whenever it suits you.';

  @override
  String get hand_fordern => 'Challenge somebody';

  @override
  String get hand_niemand => 'Nobody yet';

  @override
  String get hand_1 =>
      'You pick a weapon and play one short round. None of them hurt.';

  @override
  String get hand_2 =>
      'Then you throw the glove. It arrives as a link, no sign-up needed.';

  @override
  String get hand_3 =>
      'It comes back with an answer and the next weapon. Colour three fingers and you have as good as won.';

  @override
  String get hand_einloesen => 'Pick up a glove';

  @override
  String get hand_einloesen_text => 'Have you been sent a link? Paste it here.';

  @override
  String get hand_einfuegen => 'Paste';

  @override
  String get hand_kein_code => 'There is no glove in this text.';

  @override
  String get hand_club_neu =>
      'Twelve people are offended by you. You have no idea why.';

  @override
  String hand_club_text(int n, int von) {
    return '$n of $von offended members beaten';
  }

  @override
  String hand_club_offen(int n, int von) {
    return '$n of $von stars';
  }

  @override
  String get hand_rechnungen => 'Old scores';

  @override
  String hand_bilanz(int a, int b) {
    return '$a to $b';
  }

  @override
  String hand_bilanz_gegen(String name, int a, int b) {
    return 'All duels against $name: $a to $b';
  }

  @override
  String get hand_kaputt => 'This glove has a hole in it';

  @override
  String get hand_kaputt_text =>
      'Part of the link got lost on the way. Ask for it to be sent again.';

  @override
  String get hand_neuer => 'This glove is newer than your game';

  @override
  String get hand_neuer_text => 'Update the game and open the link again.';

  @override
  String hand_wirft(String name) {
    return '$name throws down the gauntlet';
  }

  @override
  String hand_wirft_zurueck(String name) {
    return 'The glove from $name is back';
  }

  @override
  String get hand_wirft_text =>
      'Five short rounds, five fingers. Whoever colours more of them wins.';

  @override
  String get hand_aufheben => 'Pick it up';

  @override
  String get hand_ansehen => 'Take a look';

  @override
  String get hand_du_bist_dran => 'It is your turn';

  @override
  String get hand_du_waehlst => 'It is your turn';

  @override
  String get hand_du_waehlst_text => 'Pick the next weapon and set the mark.';

  @override
  String hand_vorgelegt(String name) {
    return '$name has set the mark';
  }

  @override
  String hand_vorgelegt_text(String waffe) {
    return '$waffe is up next. You will see the result as soon as you have had your go.';
  }

  @override
  String get hand_bereit => 'The glove wants to go back';

  @override
  String get hand_bereit_text =>
      'You have played. Now all you have to do is throw it.';

  @override
  String get hand_unterwegs => 'On its way';

  @override
  String get hand_unterwegs_text => 'Nobody has picked it up so far.';

  @override
  String hand_wartet(String name) {
    return 'It is $name’s turn';
  }

  @override
  String get hand_wartet_text =>
      'As soon as you get an answer, open the link and the duel goes on here.';

  @override
  String get hand_bescheid => 'Tell them';

  @override
  String get hand_revanche => 'New duel';

  @override
  String get hand_nochmal => 'Once more';

  @override
  String get hand_waffe => 'Pick a weapon';

  @override
  String get hand_antworten => 'Answer';

  @override
  String get hand_werfen => 'Throw the glove';

  @override
  String get hand_erinnern => 'Send it again';

  @override
  String get hand_wegwerfen => 'Forget this duel';

  @override
  String hand_stand(int a, int b) {
    return '$a fingers to $b';
  }

  @override
  String hand_gewonnen(int a, int b) {
    return 'You win, $a to $b';
  }

  @override
  String hand_verloren(int a, int b) {
    return 'You lose, $b to $a';
  }

  @override
  String hand_remis(int a) {
    return 'A draw, $a all';
  }

  @override
  String hand_finger(int n) {
    return 'Finger $n of 5';
  }

  @override
  String get hand_koffer_text => 'Each weapon can be used only once in a duel.';

  @override
  String get hand_benutzt => 'already used';

  @override
  String get hand_kann => 'good at this';

  @override
  String get hand_schwach => 'hates this one';

  @override
  String get hand_schwach_text => 'This person struggles with these.';

  @override
  String get hand_los => 'Strike';

  @override
  String get hand_aufgeben => 'Give up this round';

  @override
  String hand_gelegt(String name) {
    return '$name has already played. The result stays secret until you are done.';
  }

  @override
  String get hand_letzter_versuch =>
      'You have started this round once before. This time it counts.';

  @override
  String get hand_zu_oft =>
      'Started twice, ran away twice. This round is lost.';

  @override
  String get hand_weg => 'ran away';

  @override
  String get hand_verdeckt => 'still secret';

  @override
  String get hand_runde_du => 'The hit is yours';

  @override
  String hand_runde_er(String name) {
    return '$name scores the hit';
  }

  @override
  String get hand_runde_gleich => 'Neck and neck';

  @override
  String hand_vorlage(String name) {
    return 'Now let $name try to match that.';
  }

  @override
  String get hand_vorlage_offen => 'Now let somebody try to match that.';

  @override
  String get hand_weiter => 'Next';

  @override
  String get hand_ausgang => 'See the result';

  @override
  String get hand_wurf_neu => 'Who are you throwing it to?';

  @override
  String get hand_wurf_neu_text =>
      'Send it to one person or to a whole group. Whoever picks it up gets their own duel with you.';

  @override
  String hand_wurf_zurueck(String name) {
    return 'Back to $name';
  }

  @override
  String get hand_wurf_text => 'Send it to the same conversation.';

  @override
  String hand_wurf_ende(String name) {
    return '$name does not know yet how it ended.';
  }

  @override
  String get hand_wisch => 'Flick it upwards';

  @override
  String get hand_qr => 'Show a QR code';

  @override
  String get hand_qr_zu => 'Hide the QR code';

  @override
  String get hand_qr_text =>
      'For anybody sitting next to you: point a camera at it and the glove changes hands.';

  @override
  String get hand_spitze => 'And you say:';

  @override
  String get hand_andere => 'Others';

  @override
  String hand_post_neu(String name, String spitze) {
    return 'Slap! $name throws down the gauntlet. $spitze Five short rounds, and you can play right away:';
  }

  @override
  String hand_post_zurueck(String name, String spitze) {
    return 'Slap! $name has answered, and it is your turn again. $spitze';
  }

  @override
  String hand_post_ende(String a, String b, int x, int y, String spitze) {
    return 'The duel is decided: $a against $b, $x to $y. $spitze';
  }

  @override
  String hand_briefe(int n, int von) {
    return 'Letter $n of $von';
  }

  @override
  String hand_brief_an(String name) {
    return 'Letter to $name';
  }

  @override
  String get hand_brief_ansehen => 'Look at the letter';

  @override
  String get hand_beweise => 'What stands out about the letters';

  @override
  String get hand_wer_wars => 'Who wrote them?';

  @override
  String get hand_naechster => 'The next glove';

  @override
  String get hand_wartet_draussen => 'Still waiting outside';

  @override
  String get hand_wartet_draussen_text => 'Comes in as soon as there is room.';

  @override
  String get hand_planche => 'On to the piste';

  @override
  String get hand_weiterfechten => 'Keep fencing';

  @override
  String get hand_neu_anfangen => 'Call off the duel';

  @override
  String hand_laeuft(int a, int b) {
    return 'The duel is still on, the score is $a to $b.';
  }

  @override
  String get hand_staerke => 'How serious should it get?';

  @override
  String get hand_staerke_1 => 'Offended';

  @override
  String get hand_staerke_2 => 'Outraged';

  @override
  String get hand_staerke_3 => 'Beside themselves';

  @override
  String get hand_beschuldigen => 'Pick somebody';

  @override
  String hand_beschuldigen_wen(String name) {
    return 'Accuse $name';
  }

  @override
  String get hand_letztes => 'To the final duel';

  @override
  String get hand_ende => 'A pair for everybody';

  @override
  String get hand_in_den_club => 'To the club';

  @override
  String get hand_zeile =>
      'Throw down the gauntlet by message and fence with a cake server, a fly swatter and a preserving jar. Alone, a whole club is waiting that is offended by you.';

  @override
  String get hand_marke => 'Two people at any distance, or alone';

  @override
  String get hand_hin => 'Slap';

  @override
  String hand_plakat_wartet(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n gloves are waiting',
      one: 'One glove is waiting',
    );
    return '$_temp0';
  }

  @override
  String hand_plakat_stand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n duels',
      one: 'One duel',
    );
    return '$_temp0';
  }

  @override
  String get hand_zum_club => 'Fencing club';

  @override
  String get abzeichen_klatsch => 'Slap!';

  @override
  String get abzeichen_klatsch_text =>
      'See a duel with a real person through to the end.';

  @override
  String get abzeichen_satisfaktion => 'Satisfaction';

  @override
  String get abzeichen_satisfaktion_text =>
      'Beat all twelve members of the Blue Bruise Fencing Club.';

  @override
  String get hand_getroffen => 'You are hit';

  @override
  String hand_briefe_knopf(int n, int von) {
    return 'The letters, $n of $von';
  }

  @override
  String hand_fremd_titel(String a, String b) {
    return '$a against $b';
  }

  @override
  String hand_fremd_sieg(String name, int a, int b) {
    return '$name wins, $a to $b';
  }

  @override
  String get hand_fremd_text =>
      'Two other people are fencing here. You may watch, or throw down the gauntlet yourself.';
}
