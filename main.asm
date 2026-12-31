SECTION "bank1", ROMX

INCLUDE "engine/link/place_waiting_text.asm"
INCLUDE "engine/gfx/load_push_oam.asm"
INCLUDE "engine/overworld/map_objects.asm"
INCLUDE "engine/menus/intro_menu.asm"
INCLUDE "engine/overworld/init_map.asm"
INCLUDE "engine/pokemon/learn.asm"
INCLUDE "engine/pokemon/correct_nick_errors.asm"
INCLUDE "engine/math/math.asm"
INCLUDE "data/items/attributes.asm"
INCLUDE "engine/overworld/npc_movement.asm"
INCLUDE "engine/events/happiness_egg.asm"
INCLUDE "engine/events/shuckle.asm"
INCLUDE "engine/events/haircut.asm"


SECTION "bank2", ROMX

INCLUDE "engine/gfx/color.asm"


SECTION "bank2.1", ROMX

INCLUDE "engine/overworld/player_object.asm"
INCLUDE "engine/math/sine.asm"
INCLUDE "engine/predef.asm"


SECTION "bank3", ROMX

INCLUDE "engine/events/checktime.asm"
INCLUDE "engine/events/specials.asm"
INCLUDE "engine/math/print_num.asm"
INCLUDE "engine/pokemon/health.asm"
INCLUDE "engine/events/overworld.asm"
INCLUDE "engine/items/items.asm"
INCLUDE "engine/battle/anim_hp_bar.asm"
INCLUDE "engine/pokemon/move_mon.asm"
INCLUDE "engine/pokemon/breedmon_level_growth.asm"
INCLUDE "engine/events/bug_contest/caught_mon.asm"
INCLUDE "engine/events/bug_contest/display_stats.asm"
INCLUDE "engine/items/item_effects.asm"
INCLUDE "engine/battle_anims/pokeball_wobble.asm"
INCLUDE "engine/pokemon/knows_move.asm"

SECTION "Load Map Part", ROMX

INCLUDE "engine/overworld/player_step.asm"
INCLUDE "engine/overworld/load_map_part.asm"

SECTION "bank4", ROMX

INCLUDE "engine/items/pack.asm"
INCLUDE "engine/overworld/time.asm"
INCLUDE "engine/items/tmhm2.asm"
INCLUDE "engine/menus/naming_screen.asm"
INCLUDE "engine/events/misc_scripts.asm"
INCLUDE "engine/events/heal_machine_anim.asm"
INCLUDE "engine/events/whiteout.asm"
INCLUDE "engine/events/forced_movement.asm"
INCLUDE "engine/events/itemfinder.asm"
INCLUDE "engine/menus/start_menu.asm"
INCLUDE "engine/pokemon/mon_menu.asm"
INCLUDE "engine/overworld/select_menu.asm"
INCLUDE "engine/events/elevator.asm"
INCLUDE "engine/events/bug_contest/contest.asm"
INCLUDE "engine/events/hidden_item.asm"
INCLUDE "engine/events/std_collision.asm"
INCLUDE "engine/events/bug_contest/judging.asm"
INCLUDE "engine/events/bug_contest/contest_2.asm"


SECTION "Registered Items", ROMX

INCLUDE "engine/items/registered_items.asm"


SECTION "bank5", ROMX

INCLUDE "engine/rtc/rtc.asm"
INCLUDE "engine/overworld/overworld.asm"
INCLUDE "engine/overworld/tile_events.asm"
INCLUDE "engine/menus/save.asm"
INCLUDE "engine/overworld/spawn_points.asm"
INCLUDE "engine/overworld/map_setup.asm"
INCLUDE "engine/events/pokecenter_pc.asm"
INCLUDE "engine/items/mart.asm"
INCLUDE "engine/events/money.asm"
INCLUDE "data/items/marts.asm"
INCLUDE "engine/events/mom.asm"
INCLUDE "engine/events/daycare.asm"
INCLUDE "engine/events/print_unown.asm"
INCLUDE "engine/events/print_photo.asm"
INCLUDE "engine/pokemon/breeding.asm"


SECTION "Roofs", ROMX

INCLUDE "engine/tilesets/mapgroup_roofs.asm"


SECTION "Clock Reset", ROMX

INCLUDE "engine/rtc/restart_clock.asm"


SECTION "bank9", ROMX

INCLUDE "data/text_buffers.asm"
INCLUDE "engine/menus/menu.asm"
INCLUDE "engine/items/update_item_description.asm"
INCLUDE "engine/events/pokepic.asm"
INCLUDE "engine/overworld/map_objects_2.asm"
INCLUDE "engine/menus/scrolling_menu.asm"
INCLUDE "engine/items/switch_items.asm"
INCLUDE "engine/menus/menu_2.asm"
INCLUDE "engine/pokemon/mon_submenu.asm"
INCLUDE "engine/battle/menu.asm"
INCLUDE "engine/items/buy_sell_toss.asm"
INCLUDE "engine/events/prof_oaks_pc.asm"
INCLUDE "engine/overworld/decorations.asm"
INCLUDE "engine/pokemon/level_up_happiness.asm"
INCLUDE "engine/battle/read_trainer_dvs.asm"
INCLUDE "engine/battle/returntobattle_useball.asm"
INCLUDE "engine/battle/consume_held_item.asm"
INCLUDE "data/moves/effects.asm"
INCLUDE "engine/events/kurt_selectquantity_interpretjoypad.asm"

SECTION "bank9.1", ROMX
INCLUDE "engine/menus/trainer_card.asm"

SECTION "bankA", ROMX

INCLUDE "engine/overworld/wildmons.asm"


SECTION "bankB", ROMX

INCLUDE "engine/battle/trainer_huds.asm"
INCLUDE "data/trainers/class_names.asm"
INCLUDE "engine/battle/ai/redundant.asm"
INCLUDE "engine/events/move_deleter.asm"
INCLUDE "engine/items/tmhm.asm"
INCLUDE "engine/pokemon/print_move_description.asm"
INCLUDE "engine/battle/start_battle.asm"
INCLUDE "engine/gfx/place_graphic.asm"


SECTION "Player Characters", ROMX

INCLUDE "engine/menus/new_game_setup.asm"
INCLUDE "engine/gfx/player_characters.asm"


SECTION "Type Icons", ROMX

INCLUDE "engine/gfx/type_icons.asm"


SECTION "Band Colors", ROMX

INCLUDE "engine/gfx/band_colors.asm"


SECTION "Pokedex List", ROMX

INCLUDE "engine/pokedex/pokedex_list.asm"


SECTION "Hall of Fame Team", ROMX

INCLUDE "engine/events/halloffame_team.asm"


SECTION "Move Reminder", ROMX

INCLUDE "engine/events/move_reminder.asm"
INCLUDE "engine/events/egg_move_tutor.asm"


SECTION "Deco Shop", ROMX

INCLUDE "engine/events/deco_shop.asm"
INCLUDE "engine/events/mon_palette_service.asm"


SECTION "Effect Commands", ROMX

INCLUDE "engine/battle/effect_commands.asm"


SECTION "AI Switch", ROMX

INCLUDE "engine/battle/ai/switch.asm"


SECTION "Enemy Trainers", ROMX

INCLUDE "engine/battle/ai/items.asm"
INCLUDE "engine/battle/ai/scoring.asm"
INCLUDE "engine/battle/read_trainer_attributes.asm"
INCLUDE "engine/battle/read_trainer_party.asm"


SECTION "Trainer Default Moves", ROMX

INCLUDE "engine/battle/trainer_default_moves.asm"


SECTION "Battle Core", ROMX

INCLUDE "engine/battle/core.asm"
INCLUDE "engine/battle/doubles.asm"


SECTION "bank10", ROMX

INCLUDE "engine/pokedex/pokedex.asm"
INCLUDE "engine/pokedex/pokedex_moves.asm"
INCLUDE "engine/pokedex/pokedex_evos.asm"
INCLUDE "engine/pokedex/pokedex_data.asm"
INCLUDE "data/moves/moves.asm"
INCLUDE "engine/pokemon/evolve.asm"


SECTION "bank11", ROMX

INCLUDE "engine/events/fruit_trees.asm"
INCLUDE "engine/battle/ai/move.asm"
INCLUDE "engine/pokedex/pokedex_2.asm"
INCLUDE "engine/pokemon/mail.asm"


SECTION "Crystal Features 1", ROMX

INCLUDE "engine/menus/init_gender.asm"
INCLUDE "engine/items/pack_kris.asm"
INCLUDE "engine/events/move_tutor.asm"
INCLUDE "engine/gfx/crystal_layouts.asm"
INCLUDE "engine/events/celebi.asm"
INCLUDE "engine/menus/main_menu.asm"
INCLUDE "engine/pokemon/search_owned.asm"
INCLUDE "engine/events/buena_menu.asm"


SECTION "bank13", ROMX

INCLUDE "data/collision/collision_permissions.asm"
INCLUDE "engine/menus/empty_sram.asm"
INCLUDE "engine/menus/savemenu_copytilemapatonce.asm"
INCLUDE "engine/events/checksave.asm"
INCLUDE "game/data/maps/scenes.asm"
INCLUDE "engine/phone/phonering_copytilemapatonce.asm"


SECTION "bank13_2", ROMX

INCLUDE "engine/rtc/reset_password.asm"
INCLUDE "engine/menus/delete_save.asm"
INCLUDE "data/tilesets.asm"
INCLUDE "engine/smallflag.asm"
INCLUDE "engine/gfx/trademon_frontpic.asm"
INCLUDE "engine/events/lucky_number.asm"
INCLUDE "engine/pokemon/caught_data.asm"
INCLUDE "engine/pokemon/search_party.asm"
INCLUDE "engine/pokemon/stats_screen.asm"
INCLUDE "engine/events/catch_tutorial.asm"
INCLUDE "engine/movie/evolution_animation.asm"
INCLUDE "engine/movie/init_hof_credits.asm"
INCLUDE "engine/battle/sliding_intro.asm"
INCLUDE "engine/battle/check_battle_scene.asm"
INCLUDE "engine/movie/gbc_only.asm"
INCLUDE "engine/events/poke_seer.asm"


SECTION "bank14", ROMX

INCLUDE "engine/pokemon/party_menu.asm"
INCLUDE "engine/events/poisonstep.asm"
INCLUDE "engine/events/sweet_scent.asm"
INCLUDE "engine/events/squirtbottle.asm"
INCLUDE "engine/events/card_key.asm"
INCLUDE "engine/events/basement_key.asm"
INCLUDE "engine/events/sacred_ash.asm"
INCLUDE "engine/pokemon/tempmon.asm"
INCLUDE "engine/pokemon/types.asm"
INCLUDE "engine/pokemon/mon_stats.asm"
INCLUDE "engine/link/init_list.asm"
INCLUDE "engine/pokemon/experience.asm"
INCLUDE "engine/pokemon/switchpartymons.asm"
INCLUDE "engine/gfx/load_pics.asm"


SECTION "bank14.2", ROMX

INCLUDE "data/pokemon/base_stats.asm"


SECTION "bank 14.3", ROMX

INCLUDE "data/pokemon/names.asm"


SECTION "Crystal Phone Text", ROMX

SECTION "bank20", ROMX

INCLUDE "engine/overworld/player_movement.asm"
INCLUDE "engine/events/engine_flags.asm"


SECTION "Battle Text", ROMX

INCLUDE "data/text/battle.asm"


SECTION "bank21", ROMX

INCLUDE "engine/printer/printer_serial.asm"
INCLUDE "engine/printer/printer.asm"
INCLUDE "gfx/battle_anims.asm"
INCLUDE "engine/events/halloffame.asm"


SECTION "Crystal Features 2", ROMX

INCLUDE "engine/events/kurt.asm"
INCLUDE "engine/gfx/player_gfx.asm"
INCLUDE "engine/events/unown_walls.asm"
INCLUDE "engine/events/buena.asm"
INCLUDE "engine/events/dratini.asm"


SECTION "bank23", ROMX

INCLUDE "engine/tilesets/timeofday_pals.asm"
INCLUDE "engine/battle/battle_transition.asm"
INCLUDE "engine/events/field_moves.asm"
INCLUDE "engine/events/magnet_train.asm"
INCLUDE "engine/battle/battlestart_copytilemapatonce.asm"
INCLUDE "engine/sprite_anims/core.asm"
INCLUDE "engine/gfx/mon_icons.asm"


SECTION "bank24", ROMX

INCLUDE "engine/phone/phone.asm"
INCLUDE "engine/rtc/timeset.asm"
INCLUDE "engine/pokegear/pokegear.asm"
INCLUDE "engine/events/fish.asm"
INCLUDE "engine/games/slot_machine.asm"
INCLUDE "data/pokemon/first_stages.asm"

SECTION "Phone Scripts 1", ROMX

INCLUDE "engine/phone/scripts/bike_shop.asm"
INCLUDE "engine/phone/scripts/buena.asm"


SECTION "Phone Text", ROMX

SECTION "bank2E", ROMX

INCLUDE "engine/events/map_name_sign.asm"
INCLUDE "engine/events/checkforhiddenitems.asm"
INCLUDE "engine/events/treemons.asm"
INCLUDE "engine/events/fishing_gfx.asm"
INCLUDE "engine/pokegear/radio.asm"
INCLUDE "engine/pokemon/mail_2.asm"


SECTION "Phone Scripts 2", ROMX

INCLUDE "engine/events/std_scripts.asm"
INCLUDE "engine/phone/scripts/unused.asm"
INCLUDE "engine/phone/scripts/mom.asm"
INCLUDE "engine/phone/scripts/bill.asm"
INCLUDE "engine/phone/scripts/elm.asm"
INCLUDE "engine/events/trainer_scripts.asm"


SECTION "bank32", ROMX

INCLUDE "engine/battle_anims/bg_effects.asm"
INCLUDE "engine/events/poisonstep_pals.asm"


SECTION "Battle Animation Data", ROMX

INCLUDE "data/moves/animation_pointers.asm"


SECTION "Move Animations", ROMX

INCLUDE "engine/battle_anims/anim_commands.asm"
INCLUDE "engine/battle_anims/core.asm"
INCLUDE "engine/battle_anims/functions.asm"
INCLUDE "engine/battle_anims/helpers.asm"
INCLUDE "engine/battle_anims/doubles_anims.asm"
INCLUDE "data/battle_anims/oam.asm"
INCLUDE "data/battle_anims/object_gfx.asm"


SECTION "Pic Animations 1", ROMX

INCLUDE "engine/gfx/pic_animation.asm"
INCLUDE "gfx/pokemon/anim_pointers.asm"
INCLUDE "gfx/pokemon/anims.asm"
INCLUDE "gfx/pokemon/idle_pointers.asm"
INCLUDE "gfx/pokemon/idles.asm"


SECTION "Pic Animations 2", ROMX

INCLUDE "gfx/pokemon/frame_pointers.asm"
INCLUDE "gfx/pokemon/kanto_frames.asm"
INCLUDE "gfx/pokemon/unown_anim_pointers.asm"
INCLUDE "gfx/pokemon/unown_anims.asm"
INCLUDE "gfx/pokemon/unown_idle_pointers.asm"
INCLUDE "gfx/pokemon/unown_idles.asm"


SECTION "Pic Animations 3", ROMX

INCLUDE "gfx/pokemon/unown_frame_pointers.asm"
INCLUDE "gfx/pokemon/unown_frames.asm"
INCLUDE "gfx/pokemon/unown_bitmask_pointers.asm"
INCLUDE "gfx/pokemon/unown_bitmasks.asm"


SECTION "Pic Animations 4", ROMX

INCLUDE "gfx/pokemon/bitmask_pointers.asm"
INCLUDE "gfx/pokemon/bitmasks.asm"


SECTION "Pic Animations 5", ROMX

INCLUDE "gfx/pokemon/johto_frames.asm"


SECTION "Pic Animations 6", ROMX

INCLUDE "gfx/pokemon/hoenn_frames.asm"


SECTION "Pic Animations 7", ROMX

INCLUDE "gfx/pokemon/mega_frames.asm"


SECTION "bank38", ROMX

INCLUDE "engine/events/print_unown_2.asm"
INCLUDE "engine/games/card_flip.asm"
INCLUDE "engine/games/unown_puzzle.asm"


SECTION "bank39", ROMX

INCLUDE "engine/menus/options_menu.asm"


SECTION "bank3E", ROMX

INCLUDE "engine/events/play_slow_cry.asm"
INCLUDE "engine/battle/misc.asm"


SECTION "bank3E.2", ROMX

INCLUDE "engine/pokedex/new_pokedex_entry.asm"
INCLUDE "engine/pokedex/unown_dex.asm"
INCLUDE "engine/events/name_rater.asm"
INCLUDE "engine/events/magikarp.asm"
INCLUDE "engine/battle/hidden_power.asm"


SECTION "bank3E.3", ROMX

INCLUDE "engine/gfx/load_font.asm"


SECTION "bank3E.4", ROMX

;INCLUDE "gfx/footprints.asm"


SECTION "bank3F", ROMX

INCLUDE "engine/tilesets/tileset_anims.asm"
INCLUDE "engine/events/npc_trade.asm"
INCLUDE "engine/events/mom_phone.asm"


SECTION "bank41", ROMX

INCLUDE "engine/gfx/dma_transfer.asm"
INCLUDE "gfx/emotes.asm"
INCLUDE "engine/overworld/warp_connection.asm"
INCLUDE "engine/battle/used_move_text.asm"


SECTION "Move Animation Framesets", ROMX

INCLUDE "engine/battle_anims/framesets.asm"


SECTION "Title", ROMX

INCLUDE "engine/movie/title.asm"


SECTION "mobile45", ROMX

INCLUDE "mobile/mobile_45_stadium.asm"


SECTION "mobile46", ROMX

INCLUDE "mobile/mobile_46.asm"


SECTION "bank5B", ROMX

INCLUDE "engine/movie/trade_animation.asm"


SECTION "Crystal Phone Text 2", ROMX

INCLUDE "data/phone/text/bike_shop.asm"


SECTION "UpdateBattleHUDs", ROMX

INCLUDE "engine/battle/update_battle_huds.asm"


SECTION "Phone Text 2", ROMX

INCLUDE "data/text/std_text.asm"


SECTION "Special Phone Text", ROMX

INCLUDE "data/phone/text/mom.asm"
INCLUDE "data/phone/text/bill.asm"
INCLUDE "data/phone/text/elm.asm"
INCLUDE "data/phone/text/unused.asm"


SECTION "Miscellaneous Text", ROMX

INCLUDE "data/items/names.asm"
INCLUDE "engine/items/print_item_description.asm"
INCLUDE "data/moves/names.asm"
INCLUDE "engine/overworld/landmarks.asm"


SECTION "Print Party", ROMX

INCLUDE "engine/printer/print_party.asm"


SECTION "bank77", ROMX

INCLUDE "engine/rtc/print_hours_mins.asm"
INCLUDE "engine/events/diploma.asm"
INCLUDE "engine/pokedex/pokedex_3.asm"
INCLUDE "engine/events/catch_tutorial_input.asm"
INCLUDE "engine/pokegear/townmap_convertlinebreakcharacters.asm"


SECTION "Crystal Events", ROMX

INCLUDE "engine/events/odd_egg.asm"


SECTION "Newbox", ROMX

INCLUDE "engine/pc/bills_pc.asm"
INCLUDE "engine/pc/bills_pc_ui.asm"


SECTION "Prism tilemap copy functions", ROMX

INCLUDE "engine/gfx/copy_tilemap_at_once.asm"


SECTION "VWF", ROMX

INCLUDE "engine/gfx/vwf.asm"


SECTION "Battle Weather Images", ROMX

INCLUDE "gfx/weather_images.asm"


SECTION "Dynamic Pals System", ROMX

INCLUDE "engine/gfx/sprite_palettes.asm"
INCLUDE "engine/gfx/dynamic_pals.asm"


SECTION "Fade System", ROMX

INCLUDE "engine/gfx/fade.asm"

SECTION "Overworld Weather", ROMX

INCLUDE "engine/overworld/weather.asm"

SECTION "ETB Abilities", ROMX

INCLUDE "engine/battle/entrance_abilities.asm"


SECTION "Abilities", ROMX

INCLUDE "engine/pokemon/abilities.asm"


SECTION "Ability Battle Effects", ROMX

INCLUDE "engine/battle/ability_effects.asm"


SECTION "Battler Swap", ROMX

INCLUDE "engine/battle/battler_swap.asm"


SECTION "Doubles Anim Window", ROMX

INCLUDE "engine/battle_anims/doubles_window.asm"


SECTION "Doubles Screen", ROMX, ALIGN[4] ; (its first tiles are copied with GDMA)

INCLUDE "engine/battle/doubles_screen.asm"


SECTION "Move Attributes", ROMX

INCLUDE "data/moves/move_attributes.asm"


SECTION "Battle Core 2", ROMX, BANK[$7e] ; not floating: it must not fill the room it frees in Battle Core

INCLUDE "engine/battle/core_far.asm"
INCLUDE "engine/battle/ai/doubles_ai.asm"
INCLUDE "engine/battle/ai/switch_score.asm"
INCLUDE "engine/battle/ai/move_plan.asm"
INCLUDE "engine/battle/ai/wild_ai.asm"


SECTION "Effect Commands 2", ROMX, BANK[$7e] ; not floating: it must not fill the room it frees in Effect Commands

INCLUDE "engine/battle/effect_commands_far.asm"
INCLUDE "engine/battle/move_effects/support_moves.asm"
INCLUDE "engine/battle/move_effects/support_moves_2.asm"
INCLUDE "engine/battle/terrain.asm"
INCLUDE "engine/battle/held_items_far.asm"
INCLUDE "engine/battle/hazards.asm"
INCLUDE "engine/battle/charms.asm"


SECTION "16-bit ID stuff", ROMX

INCLUDE "engine/16/table_functions.asm"

; own section
INCLUDE "data/trainers/parties.asm"

INCLUDE "engine/overworld/follower.asm"

SECTION "Repel Wore Off Script", ROMX

INCLUDE "engine/events/repel.asm"

INCLUDE "engine/overworld/diagonal_scroll.asm"
INCLUDE "engine/overworld/free_movement.asm"


SECTION "Pokedex Aides", ROMX

INCLUDE "engine/events/pokedex_aides.asm"


SECTION "Badge Mart", ROMX

INCLUDE "engine/items/badge_mart.asm"

SECTION "Fish Level Scaling", ROMX

INCLUDE "engine/events/fish_level.asm"

SECTION "Stats Screen Pages", ROMX

INCLUDE "engine/pokemon/stats_screen_pages.asm"


SECTION "Party Menu Cards", ROMX

INCLUDE "engine/pokemon/party_cards.asm"
INCLUDE "engine/pokemon/party_info.asm"
INCLUDE "engine/battle/ability_popup.asm"


SECTION "Move Learn Screen", ROMX

INCLUDE "engine/pokemon/move_learn_screen.asm"


SECTION "Mon Colors", ROMX

INCLUDE "engine/pokemon/mon_colors.asm"

SECTION "Conditional Warps", ROMX

INCLUDE "engine/overworld/conditional_warps.asm"

SECTION "Nuzlocke", ROMX

INCLUDE "engine/events/nuzlocke.asm"

SECTION "Boss Battles", ROMX

INCLUDE "engine/battle/boss.asm"
INCLUDE "data/battle/bosses.asm"
INCLUDE "engine/battle/raid_styles.asm"
INCLUDE "data/battle/raid_styles.asm"
INCLUDE "engine/events/testroom_raids.asm"

SECTION "Follower Talk", ROMX

INCLUDE "engine/overworld/follower_talk.asm"

SECTION "Wild Spawns", ROMX

INCLUDE "engine/overworld/wild_spawns.asm"

SECTION "Save Extension Code", ROMX

INCLUDE "engine/menus/save_extension.asm"

SECTION "BP Shops", ROMX

INCLUDE "engine/events/bp_shop.asm"

SECTION "Challenge Facilities", ROMX

INCLUDE "engine/events/facility.asm"

SECTION "Battle Tower Streaks", ROMX

INCLUDE "engine/events/battle_tower_streaks.asm"

SECTION "Title Defense", ROMX

INCLUDE "engine/events/title_defense.asm"


SECTION "Region Travel", ROMX

INCLUDE "engine/events/region_travel.asm"


SECTION "Regi Gate", ROMX

INCLUDE "engine/events/regi_gate.asm"


SECTION "Shiny Gift", ROMX

INCLUDE "engine/events/shiny_gift.asm"

SECTION "Facility Eligibility", ROMX

INCLUDE "data/pokemon/facility_eligibility.asm"

SECTION "Overworld Behaviors", ROMX

INCLUDE "data/pokemon/overworld_behaviors.asm"

SECTION "Trainer Passport", ROMX

INCLUDE "engine/events/passport_stats.asm"
INCLUDE "engine/menus/passport.asm"

SECTION "Journal", ROMX

INCLUDE "engine/menus/journal.asm"

SECTION "Boons", ROMX

INCLUDE "engine/menus/boons.asm"

SECTION "Pick One", ROMX

INCLUDE "engine/menus/pick_one.asm"
INCLUDE "engine/events/mon_shop.asm"


SECTION "Dialog Choice", ROMX

INCLUDE "engine/events/dialog_choice.asm"


SECTION "Recruit", ROMX

INCLUDE "engine/events/recruit.asm"

SECTION "Exp Candy", ROMX

INCLUDE "engine/items/exp_candy.asm"


SECTION "Wonder Trade", ROMX

INCLUDE "engine/events/wonder_trade.asm"


SECTION "Vs Seeker", ROMX

INCLUDE "engine/events/vs_seeker.asm"


SECTION "Scaled Trainers", ROMX

INCLUDE "engine/battle/scaled_trainers.asm"


SECTION "Paintress", ROMX

INCLUDE "engine/events/paintress.asm"


SECTION "Trainer Wildcard", ROMX

INCLUDE "engine/battle/trainer_wildcard.asm"


SECTION "Natures", ROMX

INCLUDE "engine/pokemon/natures.asm"
INCLUDE "engine/pokemon/catch_card.asm"


SECTION "Item Pictures", ROMX

INCLUDE "engine/items/item_pictures.asm"


SECTION "Level Scaling", ROMX

INCLUDE "engine/events/level_scaling.asm"


SECTION "Versus Splash", ROMX

INCLUDE "engine/battle/versus_splash.asm"


SECTION "Pack Repair", ROMX

INCLUDE "engine/items/pack_repair.asm"


SECTION "Spawn Sparkle", ROMX

INCLUDE "engine/overworld/spawn_sparkle.asm"


SECTION "Huffman Text", ROMX

INCLUDE "engine/text/huffman.asm"


SECTION "Script Variables", ROMX

INCLUDE "engine/overworld/variables.asm"


SECTION "Splash", ROMX

INCLUDE "engine/movie/splash.asm"


SECTION "Wild Build Quality", ROMX

INCLUDE "engine/pokemon/wild_quality.asm"


SECTION "Alphas", ROMX

INCLUDE "engine/events/alphas.asm"


SECTION "Wild Doubles", ROMX

INCLUDE "engine/battle/wild_doubles.asm"


SECTION "Effect Commands 3", ROMX

INCLUDE "engine/battle/move_effects/support_moves_3.asm"

SECTION "Doubles Screen Sum", ROMX

INCLUDE "engine/battle/doubles_screen_sum.asm"


SECTION "Testroom Party", ROMX

INCLUDE "engine/events/testroom_party.asm"


SECTION "Half-Size Pics", ROMX

INCLUDE "engine/battle/shrink_pic.asm"
INCLUDE "engine/battle/fill_pic.asm"
INCLUDE "engine/battle/small_pics.asm"


SECTION "Battle Text Flow", ROMX

INCLUDE "engine/battle/text_flow.asm"
INCLUDE "engine/battle/doubles_end_turn.asm"


SECTION "Battle Command Pointers", ROMX

INCLUDE "data/battle/effect_command_pointers.asm"


SECTION "Raid Battles", ROMX

INCLUDE "engine/battle/raid.asm"


SECTION "Raid Bar Break", ROMX

INCLUDE "engine/battle/raid_break.asm"


SECTION "Small Pic Hints", ROMX

INCLUDE "data/pokemon/small_pic_hints.asm"


SECTION "Starter Pick", ROMX

INCLUDE "game/starter_pick.asm"


SECTION "Title Sky", ROMX

INCLUDE "engine/movie/title_sky.asm"

SECTION "Field Gradient Code", ROMX

INCLUDE "engine/battle/field_gradient.asm"

SECTION "Menu Gradient", ROMX

INCLUDE "engine/gfx/menu_gradient.asm"
INCLUDE "engine/pokemon/stats_pic_white.asm"

SECTION "Return To Map With Textbox", ROMX

INCLUDE "engine/overworld/return_to_map.asm"
INCLUDE "engine/overworld/save_screen.asm"

SECTION "Menu Colors", ROMX

INCLUDE "engine/gfx/menu_colors.asm"
INCLUDE "engine/menus/journal_colors.asm"
