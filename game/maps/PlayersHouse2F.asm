	object_const_def
	const PLAYERSHOUSE2F_CONSOLE
	const PLAYERSHOUSE2F_DOLL_1
	const PLAYERSHOUSE2F_DOLL_2
	const PLAYERSHOUSE2F_BIG_DOLL

PlayersHouse2F_MapScripts:
	def_scene_scripts

	def_callbacks
	callback MAPCALLBACK_NEWMAP, PlayersHouse2FInitializeRoomCallback
	callback MAPCALLBACK_TILES, PlayersHouse2FSetUpTileDecorationsCallback

PlayersHouse2FInitializeRoomCallback:
	special ToggleDecorationsVisibility
	setevent EVENT_TEMPORARY_UNTIL_MAP_RELOAD_8
	checkevent EVENT_INITIALIZED_EVENTS
	iftrue .SkipInitialization
	jumpstd InitializeEventsScript
	endcallback

.SkipInitialization:
	endcallback

PlayersHouse2FSetUpTileDecorationsCallback:
	special ToggleMaptileDecorations
	endcallback

	db 0, 0, 0 ; unused

PlayersHouseDoll1Script::
	describedecoration DECODESC_LEFT_DOLL

PlayersHouseDoll2Script:
	describedecoration DECODESC_RIGHT_DOLL

PlayersHouseBigDollScript:
	describedecoration DECODESC_BIG_DOLL

PlayersHouseGameConsoleScript:
	describedecoration DECODESC_CONSOLE

PlayersHousePosterScript:
	conditional_event EVENT_PLAYERS_ROOM_POSTER, .Script

.Script:
	describedecoration DECODESC_POSTER

PlayersHouseRadioScript:
if DEF(_DEBUG)
	opentext
	; full pokegear
	setflag ENGINE_POKEGEAR
	setflag ENGINE_PHONE_CARD
	setflag ENGINE_MAP_CARD
	setflag ENGINE_RADIO_CARD
	setflag ENGINE_EXPN_CARD
	; pokedex
	setflag ENGINE_POKEDEX
	giveitem FIELD_GUIDE
	; useful items
	giveitem RARE_CANDY, 99
	giveitem PROTEIN, 99
	giveitem CARBOS, 99
	giveitem MAX_REPEL, 99
	giveitem MASTER_BALL, 99
	giveitem BICYCLE
	giveitem GOOD_ROD
	giveitem THUNDERSTONE, 10
	giveitem FIRE_STONE, 10
	giveitem WATER_STONE, 10
	giveitem LEAF_STONE, 10
	giveitem MOON_STONE, 10
	giveitem SUN_STONE, 10
	giveitem DAWN_STONE, 10
	giveitem ICE_STONE, 10
	giveitem ORAN_BERRY, 10
	giveitem SITRUS_BERRY, 10
	giveitem CHESTO_BERRY, 10
	giveitem LEPPA_BERRY, 10
	giveitem QUICK_CLAW
	giveitem KINGS_ROCK
	giveitem METAL_COAT, 10
	giveitem DRAGON_SCALE, 10
	giveitem DRAGON_FANG
	giveitem SCOPE_LENS
	giveitem BIRD_WHISTLE
	giveitem LANTERN
	giveitem COIN_CASE
	givecoins 9000
	giveitem KANTOITE_X, 10
	giveitem KANTOITE_Y, 10
	giveitem JOHTOITE_X, 10
	giveitem HOENNITE_X, 10

	giveitem LIECHI_BERRY, 10
	giveitem GANLON_BERRY, 10
	giveitem SALAC_BERRY, 10
	giveitem PETAYA_BERRY, 10
	giveitem APICOT_BERRY, 10
	giveitem SILVER_LEAF, 10
	giveitem GOLD_LEAF, 10
	giveitem MARVEL_SCALE, 10

	; Give all HMs/TMs
	giveitem HM_CUT
	giveitem HM_FLY
	giveitem HM_SURF
	giveitem HM_WHIRLPOOL
	giveitem HM_WATERFALL
	giveitem HM_FLASH
	giveitem HM_STRENGTH


	giveitem TM_DYNAMICPUNCH
	giveitem TM_HEADBUTT
	giveitem TM_CURSE
	giveitem TM_ROLLOUT
	giveitem TM_ROAR
	giveitem TM_TOXIC
	giveitem TM_ZAP_CANNON
	giveitem TM_ROCK_SMASH
	giveitem TM_DARK_PULSE
	giveitem TM_HIDDEN_POWER
	giveitem TM_SUNNY_DAY
	giveitem TM_GRASS_KNOT
	giveitem TM_BODY_SLAM
	giveitem TM_BLIZZARD
	giveitem TM_HYPER_BEAM
	giveitem TM_ICY_WIND
	giveitem TM_PROTECT
	giveitem TM_RAIN_DANCE
	giveitem TM_GIGA_DRAIN
	giveitem TM_FLASHCANNON
	giveitem TM_TAUNT
	giveitem TM_SOLARBEAM
	giveitem TM_IRON_TAIL
	giveitem TM_DRAGONBREATH
	giveitem TM_THUNDER
	giveitem TM_EARTHQUAKE
	giveitem TM_RETURN
	giveitem TM_DIG
	giveitem TM_PSYCHIC_M
	giveitem TM_SHADOW_BALL
	giveitem TM_MUD_SLAP
	giveitem TM_SUBSTITUTE
	giveitem TM_ICE_PUNCH
	giveitem TM_HYPER_VOICE
	giveitem TM_SLEEP_TALK
	giveitem TM_SLUDGE_BOMB
	giveitem TM_SANDSTORM
	giveitem TM_FIRE_BLAST
	giveitem TM_SWIFT
	giveitem TM_DRAIN_PUNCH
	giveitem TM_THUNDERPUNCH
	giveitem TM_DREAM_EATER
	giveitem TM_ZEN_HEADBUTT
	giveitem TM_REST
	giveitem TM_ATTRACT
	giveitem TM_THIEF
	giveitem TM_STEEL_WING
	giveitem TM_FIRE_PUNCH
	giveitem TM_FURY_CUTTER
	giveitem TM_FACADE
	
	giveitem TM_SNOWSCAPE
	giveitem TM_FIRE_FANG
	giveitem TM_ICE_FANG
	giveitem TM_THUNDER_FANG
	giveitem TM_POISON_FANG

	giveitem TM_ROCK_TOMB
	giveitem TM_BULK_UP
	giveitem TM_SHOCK_WAVE
	giveitem TM_WILLOWISP
	giveitem TM_AERIAL_ACE
	giveitem TM_CALM_MIND
	giveitem TM_SCALD

	giveitem TM_BUBBLEBEAM
	giveitem TM_MAGICAL_LEAF

	giveitem TM_DRAGON_CLAW
	giveitem TM_BRICK_BREAK
	giveitem TM_ANCIENTPOWER

	giveitem TM_ELECTRIC_TERRAIN
	giveitem TM_GRASSY_TERRAIN
	giveitem TM_MISTY_TERRAIN
	giveitem TM_PSYCHIC_TERRAIN
	giveitem TM_STEALTH_ROCK
	giveitem TM_TOXIC_SPIKES
	giveitem TM_STICKY_WEB
	giveitem TM_DEFOG
	giveitem HEAVY_BOOTS

	giveitem HATCHET
	giveitem PICKAXE
	giveitem FLIPPERS

	; all badges
	setflag ENGINE_ZEPHYRBADGE
	setflag ENGINE_HIVEBADGE
	setflag ENGINE_PLAINBADGE
	setflag ENGINE_FOGBADGE
	setflag ENGINE_STORMBADGE
	setflag ENGINE_MINERALBADGE
	setflag ENGINE_GLACIERBADGE
	setflag ENGINE_RISINGBADGE
	setflag ENGINE_BOULDERBADGE
	setflag ENGINE_CASCADEBADGE
	setflag ENGINE_THUNDERBADGE
	setflag ENGINE_RAINBOWBADGE
	setflag ENGINE_MARSHBADGE
	setflag ENGINE_SOULBADGE
	setflag ENGINE_VOLCANOBADGE
	setflag ENGINE_EARTHBADGE
	setevent EVENT_BEAT_FALKNER
	setevent EVENT_BEAT_BUGSY
	setevent EVENT_BEAT_WHITNEY
	setevent EVENT_BEAT_MORTY
	setevent EVENT_BEAT_CHUCK
	setevent EVENT_BEAT_JASMINE
	setevent EVENT_BEAT_PRYCE
	setevent EVENT_BEAT_CLAIR
	setevent EVENT_BEAT_BROCK
	setevent EVENT_BEAT_MISTY
	setevent EVENT_BEAT_LTSURGE
	setevent EVENT_BEAT_ERIKA
	setevent EVENT_BEAT_JANINE
	setevent EVENT_BEAT_SABRINA
	setevent EVENT_BEAT_BLAINE
	setevent EVENT_BEAT_BLUE
	setevent EVENT_BEAT_ELITE_FOUR

	setflag ENGINE_STONEBADGE
	setflag ENGINE_KNUCKLEBADGE
	setflag ENGINE_DYNAMOBADGE
	setflag ENGINE_HEATBADGE
	setflag ENGINE_BALANCEBADGE
	setflag ENGINE_FEATHERBADGE
	setflag ENGINE_MINDBADGE
	setflag ENGINE_RAINBADGE

	setevent EVENT_DECIDED_TO_HELP_LANCE
	setevent EVENT_STARTED_RADIO_ROCKETS

	;setevent EVENT_GOT_A_POKEMON

	;clearevent EVENT_OLIVINE_GYM_JASMINE
	;setevent EVENT_MAHOGANY_TOWN_POKEFAN_M_BLOCKS_GYM

	setevent EVENT_DEFEATED_CELEBI_GUARDIAN_MR_MIME
	setevent EVENT_DEFEATED_CELEBI_GUARDIAN_SUNFLORA
	setevent EVENT_DEFEATED_CELEBI_GUARDIAN_HYPNO
	setevent EVENT_DEFEATED_CELEBI_GUARDIAN_VENOMOTH


	; fly anywhere
	setflag ENGINE_FLYPOINT_NEW_BARK
	setflag ENGINE_FLYPOINT_CHERRYGROVE
	setflag ENGINE_FLYPOINT_VIOLET
	setflag ENGINE_FLYPOINT_AZALEA
	setflag ENGINE_FLYPOINT_GOLDENROD
	setflag ENGINE_FLYPOINT_ECRUTEAK
	setflag ENGINE_FLYPOINT_OLIVINE
	setflag ENGINE_FLYPOINT_CIANWOOD
	setflag ENGINE_FLYPOINT_MAHOGANY
	setflag ENGINE_FLYPOINT_LAKE_OF_RAGE
	setflag ENGINE_FLYPOINT_BLACKTHORN
	setflag ENGINE_FLYPOINT_SILVER_TOWN
	setflag ENGINE_FLYPOINT_SILVER_CAVE
	setflag ENGINE_FLYPOINT_INDIGO_PLATEAU
	setflag ENGINE_FLYPOINT_PALLET
	setflag ENGINE_FLYPOINT_VIRIDIAN
	setflag ENGINE_FLYPOINT_PEWTER
	setflag ENGINE_FLYPOINT_CERULEAN
	setflag ENGINE_FLYPOINT_VERMILION
	setflag ENGINE_FLYPOINT_CELADON
	setflag ENGINE_FLYPOINT_ROCK_TUNNEL
	setflag ENGINE_FLYPOINT_LAVENDER
	setflag ENGINE_FLYPOINT_FUCHSIA
	setflag ENGINE_FLYPOINT_SAFFRON
	setflag ENGINE_FLYPOINT_CINNABAR

	setflag ENGINE_FLYPOINT_LITTLEROOT
	setflag ENGINE_FLYPOINT_OLDALE
	setflag ENGINE_FLYPOINT_PETALBURG
	setflag ENGINE_FLYPOINT_RUSTBORO
	setflag ENGINE_FLYPOINT_DEWFORD
	setflag ENGINE_FLYPOINT_SLATEPORT
	setflag ENGINE_FLYPOINT_MAUVILLE
	setflag ENGINE_FLYPOINT_VERDANTURF
	setflag ENGINE_FLYPOINT_LAVARIDGE
	setflag ENGINE_FLYPOINT_FALLARBOR
	setflag ENGINE_FLYPOINT_FORTREE
	setflag ENGINE_FLYPOINT_LILYCOVE
	setflag ENGINE_FLYPOINT_MOSSDEEP
	setflag ENGINE_FLYPOINT_SOOTOPOLIS
	setflag ENGINE_FLYPOINT_EVERGRANDE
	setflag ENGINE_FLYPOINT_BATTLE_RESORT
	; post-e4
	setflag ENGINE_CREDITS_SKIP
	; good party
	givepoke MILOTIC, 200

	loadmem wPartyMon1DVs+0, $ff
	loadmem wPartyMon1DVs+1, $ff

	; hm slaves
	givepoke SCEPTILE, 80, SACRED_ASH 
	loadmem wWildMonColor, MONCOLOR_WATER
	setnextability ABILITY_SLOT_1, GIFT_COLOR
	givepoke BLAZIKEN, 80, SACRED_ASH
	givepokemove FLY,        wPartyMon2, 0
	givepokemove SURF,       wPartyMon2, 1
	givepokemove SNOWSCAPE,		 wPartyMon2, 2
	givepokemove CUT,        wPartyMon2, 3
	givepokemove FLASH,      wPartyMon3, 0
	;givepokemove ROCK_SMASH, wPartyMon3, 1
	givepokemove HEADBUTT,   wPartyMon3, 2
	givepokemove WATERFALL,  wPartyMon3, 3
	; misc pokemon for testing
	loadmem wWildMonColor, MONCOLOR_KYOGRE
	setnextability ABILITY_SLOT_1, GIFT_COLOR
	givepoke MEW, 99, LIGHT_BALL
	loadmem wWildMonColor, MONCOLOR_GROUDON
	setnextability ABILITY_SLOT_1, GIFT_COLOR
	givepoke MEW, 99, SCOPE_LENS
	loadmem wWildMonColor, MONCOLOR_GROUND
	setnextability ABILITY_SLOT_1, GIFT_COLOR
	givepoke MEW, 99, PINK_BOW


	loadmem wPartyMon2DVs+0, $ff
	loadmem wPartyMon2DVs+1, $ff

	loadmem wPartyMon3AbilitySlot, (HP_TYPE_WATER + 1) << 2
	loadmem wPartyMon3DVs+1, $fe

	loadmem wPartyMon4AbilitySlot, (HP_TYPE_WATER + 1) << 2
	loadmem wPartyMon4DVs+1, $ff

	loadmem wPartyMon5AbilitySlot, (HP_TYPE_GROUND + 1) << 2
	loadmem wPartyMon5DVs+1, $ff

	loadmem wPartyMon6AbilitySlot, (HP_TYPE_GROUND + 1) << 2
	loadmem wPartyMon6DVs+1, $fe

	; intro events
	addcellnum PHONE_MOM
	setmapscene PLAYERS_HOUSE_1F, $1
	setevent EVENT_PLAYERS_HOUSE_MOM_1
	clearevent EVENT_PLAYERS_HOUSE_MOM_2

	setevent EVENT_BEAT_RIVAL_IN_MT_MOON

	closetext

	setevent EVENT_BEAT_HOENN_LEAGUE
	setevent EVENT_BEAT_INDIGO_LEAGUE

	scall PHLevelcap	

	;halloffame LEAGUE_WORLD_CUP
	;halloffame LEAGUE_KANTO
	;halloffame LEAGUE_JOHTO
	;halloffame LEAGUE_HOENN

	;warp WORLD_CUP_LOBBY, 09, 16
	;warp SAFARI_ZONE_WEST, 7, 9
	;warp SOOTOPOLIS_GYM, 10, 05
	;warp EVERGRANDE_DUNGEON_B2F, 52, 12
	;warp SAFFRON_CITY, 9, 7
	;warp OAKS_LAB, 7, 4
	;warp ELMS_LAB, 5, 11
	;warp BIRCHS_LAB, 9, 2
	end
else

	checkevent EVENT_GOT_A_POKEMON
	iftrue .NormalRadio
	checkevent EVENT_LISTENED_TO_INITIAL_RADIO
	iftrue .AbbreviatedRadio
	playmusic MUSIC_POKEMON_TALK
	opentext
	writetext PlayersRadioText1
	pause 45
	writetext PlayersRadioText2
	pause 45
	writetext PlayersRadioText3
	pause 45
	musicfadeout MUSIC_NEW_BARK_TOWN, 16
	writetext PlayersRadioText4
	pause 45
	closetext
	setevent EVENT_LISTENED_TO_INITIAL_RADIO
	end

.NormalRadio:
	jumpstd Radio1Script

.AbbreviatedRadio:
	opentext
	writetext PlayersRadioText4
	pause 45
	closetext
	end

endc

PlayersHouseBookshelfScript:
	jumpstd PictureBookshelfScript

PlayersHouseWardrobeScript:
	opentext
	writetext WardrobeText
	loadmenu .MenuHeader
	verticalmenu
	closewindow
	ifequal 1, .outfit
	ifequal 2, .behind
	closetext
	end

.outfit
	special WardrobeColorMenu ; wScriptVar = new color, or -1 if cancelled
	ifequal -1, .done
	writemem wPlayerColor
	closetext
	warp PLAYERS_HOUSE_2F, 05, 02
	end

.behind
	writetext WardrobeBehindText
	waitbutton
	closetext
	playsound SFX_EXIT_BUILDING
	warp TESTROOM, 19, 18
	end

.done
	closetext
	end

.MenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 0, 4, 13, TEXTBOX_Y - 1
	dw .MenuData
	db 1 ; default option

.MenuData:
	db STATICMENU_CURSOR ; flags
	db 3 ; items
	db "Outfit@"
	db "Look behind@"
	db "Cancel@"

WardrobeText:
	text "It's your"
	line "wardrobe."
	done

WardrobeBehindText:
	text "Something's behind"
	line "the clothes…"
	done

PlayersHousePCScript:
	opentext
	special PlayersHousePC
	iftrue .Warp
	closetext
	end
.Warp:
	warp NONE, 0, 0
	end

PHLevelcap:
	jumpstd UpdateWorldLevelsScript
	end

PlayersRadioText1:
	text "Prof.Oak'S #mon"
	line "Talk! Please tune"
	cont "in next time!"
	done

PlayersRadioText2:
	text "#mon Channel!"
	done

PlayersRadioText3:
	text "This is DJ Mary,"
	line "your co-host!"
	done

PlayersRadioText4:
	text "#mon!"
	line "#mon Channel…"
	done


PlayersHouse2F_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event  7,  0, PLAYERS_HOUSE_1F, 3
	warp_event  5,  2, TESTROOM, 1 ; behind the wardrobe

	def_coord_events

	def_bg_events
	bg_event  2,  1, BGEVENT_UP, PlayersHousePCScript
	bg_event  3,  1, BGEVENT_READ, PlayersHouseRadioScript
	bg_event  5,  1, BGEVENT_READ, PlayersHouseWardrobeScript
	bg_event  6,  0, BGEVENT_IFSET, PlayersHousePosterScript

	def_object_events
	object_event  4,  2, SPRITE_CONSOLE, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, PlayersHouseGameConsoleScript, EVENT_PLAYERS_HOUSE_2F_CONSOLE
	object_event  4,  4, SPRITE_DOLL_1, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, PlayersHouseDoll1Script, EVENT_PLAYERS_HOUSE_2F_DOLL_1
	object_event  5,  4, SPRITE_DOLL_2, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, PlayersHouseDoll2Script, EVENT_PLAYERS_HOUSE_2F_DOLL_2
	object_event  0,  1, SPRITE_BIG_DOLL, SPRITEMOVEDATA_BIGDOLL, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, PlayersHouseBigDollScript, EVENT_PLAYERS_HOUSE_2F_BIG_DOLL
	