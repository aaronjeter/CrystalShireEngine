MACRO charm_held
; HELD_* effect, its parameter (as the item with the effect has in ItemAttributes)
	db CHARMKIND_HELD, \1, \2
ENDM

MACRO charm_ability
; ABILITY_*
	db CHARMKIND_ABILITY, \1, 0
ENDM

Charms::
; indexed by charm constant (constants/charm_constants.asm). A held-effect charm counts as
; the effect once: with an item that has the same effect too, it still applies once.
	table_width CHARM_ENTRY_LENGTH
if DEF(_CHARM_TEST)
	charm_held HELD_LEFTOVERS, 10      ; CHARM_TEST_LEFTOVERS
	charm_held HELD_MACHO_BRACE, 0     ; CHARM_TEST_MACHO_BRACE
	charm_held HELD_ASSAULT_VEST, 0    ; CHARM_TEST_ASSAULT_VEST
	charm_held HELD_CHOICE_SCARF, 0    ; CHARM_TEST_CHOICE_SCARF
	charm_ability ABILITY_LEVITATE     ; CHARM_TEST_LEVITATE
	charm_ability ABILITY_INTIMIDATE   ; CHARM_TEST_INTIMIDATE
	charm_held HELD_POWER_ITEM, 1      ; CHARM_TEST_POWER_BRACER (as Power Bracer)
	charm_held HELD_SAFETY_GOGGLES, 0  ; CHARM_TEST_SAFETY_GOGGLES
endc
	assert_table_length NUM_CHARMS
