MACRO treemon_map
	map_id \1
	db \2 ; treemon set
ENDM

TreeMonMaps:
	treemon_map ROUTE_26,                  TREEMON_SET_KANTO
	treemon_map ROUTE_27,                  TREEMON_SET_KANTO
	treemon_map ROUTE_29,                  TREEMON_SET_ROUTE
	treemon_map ROUTE_30,                  TREEMON_SET_ROUTE
	treemon_map ROUTE_31,                  TREEMON_SET_ROUTE
	treemon_map ROUTE_32,                  TREEMON_SET_KANTO
	treemon_map ROUTE_33,                  TREEMON_SET_TOWN
	treemon_map ROUTE_34,                  TREEMON_SET_ROUTE
	treemon_map ROUTE_35,                  TREEMON_SET_ROUTE
	treemon_map ROUTE_36,                  TREEMON_SET_ROUTE
	treemon_map ROUTE_37,                  TREEMON_SET_ROUTE
	treemon_map ROUTE_38,                  TREEMON_SET_ROUTE
	treemon_map ROUTE_39,                  TREEMON_SET_ROUTE
	treemon_map ROUTE_42,                  TREEMON_SET_TOWN
	treemon_map ROUTE_43,                  TREEMON_SET_LAKE
	treemon_map ROUTE_44,                  TREEMON_SET_CANYON
	treemon_map NEW_BARK_TOWN,             TREEMON_SET_CITY
	treemon_map VIOLET_CITY,               TREEMON_SET_CITY
	treemon_map AZALEA_TOWN,               TREEMON_SET_TOWN
	treemon_map CIANWOOD_CITY,             TREEMON_SET_CITY
	treemon_map ECRUTEAK_CITY,             TREEMON_SET_CITY
	treemon_map MAHOGANY_TOWN,             TREEMON_SET_CITY
	treemon_map LAKE_OF_RAGE,              TREEMON_SET_LAKE
	treemon_map ILEX_FOREST,               TREEMON_SET_FOREST
	treemon_map ILEX_WEST,                 TREEMON_SET_FOREST
	treemon_map ILEX_EAST,                 TREEMON_SET_FOREST
	treemon_map VIRIDIAN_FOREST,            TREEMON_SET_FOREST
	treemon_map ROUTE_48,                  TREEMON_SET_SNOW
	treemon_map PETALBURG_WOODS,           TREEMON_SET_HOENN
	treemon_map SAFARI_ZONE_NORTH,         TREEMON_SET_SAFARI
	treemon_map SAFARI_ZONE_WEST,          TREEMON_SET_SAFARI
	treemon_map MOUNT_MORTAR_SUMMIT,       TREEMON_SET_MOUNTAIN
	treemon_map ROUTE_2,                   TREEMON_SET_KANTO_TOWN
	treemon_map ROUTE_25,                  TREEMON_SET_KANTO_TOWN
	treemon_map VIRIDIAN_CITY,             TREEMON_SET_KANTO_TOWN
	treemon_map CELADON_CITY,              TREEMON_SET_KANTO_TOWN
	treemon_map FUCHSIA_CITY,              TREEMON_SET_KANTO_TOWN
	treemon_map ROUTE_8,                   TREEMON_SET_KANTO_ROUTE
	treemon_map ROUTE_9,                   TREEMON_SET_KANTO_ROUTE
	treemon_map ROUTE_10,                  TREEMON_SET_KANTO_ROUTE
	treemon_map ROUTE_11,                  TREEMON_SET_KANTO_ROUTE
	treemon_map ROUTE_12,                  TREEMON_SET_KANTO_ROUTE
	treemon_map ROUTE_13,                  TREEMON_SET_KANTO_ROUTE
	treemon_map ROUTE_14,                  TREEMON_SET_KANTO_ROUTE
	treemon_map ROUTE_18,                  TREEMON_SET_KANTO_ROUTE
	treemon_map FORTREE_CITY,              TREEMON_SET_JUNGLE
	treemon_map ROUTE_119_NORTH,           TREEMON_SET_JUNGLE
	treemon_map ROUTE_119_SOUTH,           TREEMON_SET_JUNGLE
	treemon_map ROUTE_120,                 TREEMON_SET_JUNGLE
	db -1

RockMonMaps:
	treemon_map CIANWOOD_CITY,             TREEMON_SET_ROCK
	treemon_map ROUTE_40,                  TREEMON_SET_ROCK
	treemon_map DARK_CAVE_VIOLET_ENTRANCE, TREEMON_SET_ROCK_CAVE
	treemon_map SLOWPOKE_WELL_B1F,         TREEMON_SET_ROCK
	treemon_map ICE_PATH_B3F,              TREEMON_SET_ROCK_CAVE
	treemon_map BURNED_TOWER_1F,           TREEMON_SET_ROCK_CAVE
	treemon_map MOUNT_MOON_SQUARE,         TREEMON_SET_ROCK_KANTO
	treemon_map MT_MOON_1F,                TREEMON_SET_ROCK_KANTO
	treemon_map MT_MOON_B1F,               TREEMON_SET_ROCK_KANTO
	treemon_map MT_MOON_B2F,               TREEMON_SET_ROCK_KANTO
	treemon_map ROCK_TUNNEL_1F,            TREEMON_SET_ROCK_KANTO
	treemon_map ROCK_TUNNEL_B1F,           TREEMON_SET_ROCK_KANTO
	treemon_map VICTORY_ROAD,              TREEMON_SET_ROCK_KANTO
	treemon_map DIGLETTS_CAVE,             TREEMON_SET_ROCK_KANTO
	treemon_map GRANITE_CAVE_B1F,          TREEMON_SET_ROCK_HOENN
	treemon_map GRANITE_CAVE_B2F,          TREEMON_SET_ROCK_HOENN
	treemon_map GRANITE_CAVE_B3F,          TREEMON_SET_ROCK_HOENN
	treemon_map RUSTURF_TUNNEL,            TREEMON_SET_ROCK_HOENN
	treemon_map METEOR_FALLS,              TREEMON_SET_ROCK_HOENN
	treemon_map FIERY_PATH,                TREEMON_SET_ROCK_HOENN
	db -1
