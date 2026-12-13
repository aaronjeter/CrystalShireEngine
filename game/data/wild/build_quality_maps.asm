MACRO wild_quality
; map, WILDQUALITY_* tier
	db GROUP_\1, MAP_\1, \2
ENDM

WildQualityMaps:
; Maps with their own wild build quality tier.
; Without an entry: WILDQUALITY_SEASONED in caves and forests (environment CAVE),
; else WILDQUALITY_NONE.
; the postgame dungeons
	wild_quality SILVER_CAVE_OUTSIDE,      WILDQUALITY_ELITE
	wild_quality SILVER_CAVE_ROOM_1,       WILDQUALITY_ELITE
	wild_quality SILVER_CAVE_ROOM_2,       WILDQUALITY_ELITE
	wild_quality SILVER_CAVE_ROOM_3,       WILDQUALITY_ELITE
	wild_quality SILVER_CAVE_ITEM_ROOMS,   WILDQUALITY_ELITE
	wild_quality CERULEAN_CAVE_1F,         WILDQUALITY_ELITE
	wild_quality CERULEAN_CAVE_B1F,        WILDQUALITY_ELITE
	wild_quality CINNABAR_VOLCANO,         WILDQUALITY_ELITE
	wild_quality CINNABAR_VOLCANO_CRATER,  WILDQUALITY_ELITE
	wild_quality METEOR_PEAK,              WILDQUALITY_ELITE
	wild_quality CAVE_OF_ORIGIN_DEPTHS,    WILDQUALITY_ELITE
	wild_quality METEOR_TUNNEL_CENTER,     WILDQUALITY_VETERAN
	wild_quality METEOR_TUNNEL_WEST,       WILDQUALITY_VETERAN
	wild_quality METEOR_TUNNEL_EAST,       WILDQUALITY_VETERAN
	wild_quality CAVE_OF_ORIGIN,           WILDQUALITY_VETERAN
	wild_quality SHOAL_CAVE_1F,            WILDQUALITY_VETERAN
	wild_quality SHOAL_CAVE_B1F,           WILDQUALITY_VETERAN
	wild_quality SHOAL_CAVE_B2F,           WILDQUALITY_VETERAN
	wild_quality DRAGONS_DEN_1F,           WILDQUALITY_VETERAN
	wild_quality DRAGONS_DEN_B1F,          WILDQUALITY_VETERAN
	wild_quality WHIRL_ISLAND_NW,          WILDQUALITY_VETERAN
	wild_quality WHIRL_ISLAND_NE,          WILDQUALITY_VETERAN
	wild_quality WHIRL_ISLAND_SW,          WILDQUALITY_VETERAN
	wild_quality WHIRL_ISLAND_SE,          WILDQUALITY_VETERAN
	wild_quality WHIRL_ISLAND_CAVE,        WILDQUALITY_VETERAN
	wild_quality WHIRL_ISLAND_B1F,         WILDQUALITY_VETERAN
	wild_quality WHIRL_ISLAND_B2F,         WILDQUALITY_VETERAN
	wild_quality SEAFOAM_ISLANDS_1F,       WILDQUALITY_VETERAN
	wild_quality SEAFOAM_ISLANDS_B1F,      WILDQUALITY_VETERAN
; the Victory Roads
	wild_quality VICTORY_ROAD,             WILDQUALITY_VETERAN
	wild_quality EVERGRANDE_DUNGEON,       WILDQUALITY_VETERAN
	wild_quality EVERGRANDE_DUNGEON_B1F,   WILDQUALITY_VETERAN
	wild_quality EVERGRANDE_DUNGEON_B2F,   WILDQUALITY_VETERAN
	wild_quality SILVER_PASS,              WILDQUALITY_VETERAN
	wild_quality ROUTE_47,                 WILDQUALITY_VETERAN
	wild_quality ROUTE_48,                 WILDQUALITY_VETERAN
; the Safari Zone and the desert
	wild_quality SAFARI_ZONE_SOUTH,        WILDQUALITY_VETERAN
	wild_quality SAFARI_ZONE_EAST,         WILDQUALITY_VETERAN
	wild_quality SAFARI_ZONE_NORTH,        WILDQUALITY_VETERAN
	wild_quality SAFARI_ZONE_WEST,         WILDQUALITY_VETERAN
	wild_quality LAVARIDGE_DESERT,         WILDQUALITY_VETERAN
	wild_quality DESERT_RUIN_1F,           WILDQUALITY_VETERAN
	wild_quality DESERT_RUIN_B1F,          WILDQUALITY_VETERAN
	wild_quality DESERT_SHRINE,            WILDQUALITY_VETERAN
	db -1 ; end
