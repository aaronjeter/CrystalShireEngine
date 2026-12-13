SECTION "Map Headers", ROMX

INCLUDE "game/data/maps/maps.asm"


INCLUDE "game/data/maps/blocks.asm" ; first: it defines the <Map>_BLOCKS_LZ flags attributes.asm checks


SECTION "Map Attributes", ROMX

INCLUDE "game/data/maps/attributes.asm"

INCLUDE "game/data/maps/scripts.asm"
