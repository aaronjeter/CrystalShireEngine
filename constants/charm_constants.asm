; Charms (engine/battle/charms.asm): one slot per party Pokémon (MON_CHARM), worn
; only in the party. In battle a charm adds a passive held effect or an ability to
; its wearer. LBC has no charms (every Pokémon reads 0); the forks fill the list.

DEF CHARM_INDEX_MASK EQU %01111111 ; MON_CHARM: the charm (bit 7 is spare)

; Charms entry kinds
	const_def
	const CHARMKIND_NONE
	const CHARMKIND_HELD    ; a passive held effect: HELD_*, its parameter
	const CHARMKIND_ABILITY ; an extra ability: ABILITY_*

DEF CHARM_ENTRY_LENGTH EQU 3 ; kind, two parameters

; charm constants (0: none)
	const_def 1
if DEF(_CHARM_TEST)
; test builds only (tools/claude_emu/test_charms.py)
	const CHARM_TEST_LEFTOVERS
	const CHARM_TEST_MACHO_BRACE
	const CHARM_TEST_ASSAULT_VEST
	const CHARM_TEST_CHOICE_SCARF
	const CHARM_TEST_LEVITATE
	const CHARM_TEST_INTIMIDATE
	const CHARM_TEST_POWER_BRACER
	const CHARM_TEST_SAFETY_GOGGLES
endc
DEF NUM_CHARMS EQU const_value - 1
	assert NUM_CHARMS <= CHARM_INDEX_MASK
