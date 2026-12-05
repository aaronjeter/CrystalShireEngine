; Maps, scenes, map scripts and spawn points that engine code refers to.
; Engine code uses only the names on the left; a game with other maps changes
; this file and nothing in the engine.
;
; engine_map NAME, MAP     GROUP_NAME and MAP_NAME are MAP's (usable with map_id,
;                          warp, setmapscene and cp GROUP_/MAP_NAME)
; no_engine_map NAME       GROUP_NAME and MAP_NAME match no map
; A scene name can be "0" and a script name any label (a do-nothing script) when its
; map is gone.

MACRO engine_map
	DEF GROUP_\1 EQU GROUP_\2
	DEF MAP_\1 EQU MAP_\2
ENDM

MACRO no_engine_map
	DEF GROUP_\1 EQU $ff
	DEF MAP_\1 EQU $ff
ENDM

; The Bug-Catching Contest's gates (same map group): contest music, no map name sign,
; the warp and scenes after the results.
	engine_map BUG_CONTEST_ENTRY_GATE,   ROUTE_35_NATIONAL_PARK_GATE
	engine_map BUG_CONTEST_RESULTS_GATE, ROUTE_36_NATIONAL_PARK_GATE
DEF BUG_CONTEST_ENTRY_GATE_NOOP_SCENE   EQUS "SCENE_ROUTE35NATIONALPARKGATE_NOOP"
DEF BUG_CONTEST_RESULTS_GATE_NOOP_SCENE EQUS "SCENE_ROUTE36NATIONALPARKGATE_NOOP"

; Ports with no map name sign (same map group).
	engine_map NO_SIGN_PORT_1, OLIVINE_PORT
	engine_map NO_SIGN_PORT_2, VERMILION_PORT

; Outdoor maps inside indoor maps (same map group): Dig and Escape Rope don't lead to them.
	engine_map INNER_OUTDOOR_MAP_1, MOUNT_MOON_SQUARE
	engine_map INNER_OUTDOOR_MAP_2, TIN_TOWER_ROOF

; Rain until the Red Gyarados is gone; Magikarp there are longer.
	engine_map RED_GYARADOS_LAKE, LAKE_OF_RAGE

; Where the roaming Raikou and Entei start (must be real maps).
	engine_map RAIKOU_START_MAP, ROUTE_42
	engine_map ENTEI_START_MAP,  ROUTE_37

; The map group whose roof colors are looked up per map (HoennRoofMaps).
	engine_map HOENN_ROOFS_MAP, LITTLEROOT_TOWN

; Key items and the Squirtbottle: the map where each works and the script it runs.
	engine_map BASEMENT_KEY_MAP, GOLDENROD_UNDERGROUND
	engine_map CARD_KEY_MAP,     RADIO_TOWER_3F
	engine_map SQUIRTBOTTLE_MAP, ROUTE_36
DEF BASEMENT_KEY_SCRIPT EQUS "BasementDoorScript"
DEF CARD_KEY_SCRIPT     EQUS "CardKeySlotScript"
DEF SQUIRTBOTTLE_SCRIPT EQUS "WateredWeirdTreeScript"

; The town whose scene is reset when the Rockets take the Radio Tower.
	engine_map RADIO_ROCKETS_TOWN, MAHOGANY_TOWN
DEF RADIO_ROCKETS_TOWN_NOOP_SCENE EQUS "SCENE_MAHOGANYTOWN_NOOP"

; Mom's phone call: the map groups she names.
	engine_map MOM_TOWN_1, NEW_BARK_TOWN
	engine_map MOM_TOWN_2, CHERRYGROVE_CITY
	engine_map MOM_TOWN_3, VIOLET_CITY
	engine_map MOM_TOWN_4, AZALEA_TOWN
	engine_map MOM_TOWN_5, GOLDENROD_CITY

; The title defense challengers' lines (NUM_TITLE_CHALLENGERS rows of 3 texts).
DEF TITLE_DEFENSE_TEXTS EQUS "WCFinals_ChallengerTexts"

; Where Continue puts the player after beating Red.
DEF SPAWN_AFTER_RED EQU SPAWN_SILVER_CAVE
