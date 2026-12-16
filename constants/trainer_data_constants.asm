; TrainerClassAttributes struct members (see data/trainers/attributes.asm)
rsreset
DEF TRNATTR_ITEM1           rw ; 0
DEF TRNATTR_ITEM2           rw ; 1
DEF TRNATTR_BASEMONEY       rb ; 2
DEF TRNATTR_AI_MOVE_WEIGHTS rw ; 3
DEF TRNATTR_AI_ITEM_SWITCH  rw ; 5
DEF NUM_TRAINER_ATTRIBUTES EQU _RS

; TRNATTR_AI_MOVE_WEIGHTS bit flags (wEnemyTrainerAIFlags)
; AIScoringPointers indexes (see engine/battle/ai/move.asm)
	const_def
	shift_const AI_BASIC
	shift_const AI_SETUP
	shift_const AI_TYPES
	shift_const AI_OFFENSIVE
	shift_const AI_SMART
	shift_const AI_OPPORTUNIST
	shift_const AI_AGGRESSIVE
	shift_const AI_CAUTIOUS
	shift_const AI_STATUS
	shift_const AI_RISKY
	shift_const AI_ABILITY
	shift_const AI_PLAN ; engine/battle/ai/move_plan.asm (runs last)
	shift_const AI_KNOWS_LEARNSETS ; not a layer: the switch scorer assumes the player's level-up moves (switch_score.asm)

; wild AI profiles (WildAIProfiles, engine/battle/ai/wild_ai.asm)
	const_def
	const WILDAI_RANDOM   ; no layers: a random usable move
	const WILDAI_BASIC    ; no wasted moves
	const WILDAI_SKITTISH ; Basic; Roar, Whirlwind or Teleport to escape when hurt
	const WILDAI_FERAL    ; its strongest hits
	const WILDAI_CUNNING  ; status, set-up and smart moves
	const WILDAI_BOSS     ; the trainer bosses' layers
DEF NUM_WILDAI_PROFILES EQU const_value
DEF NO_AI EQU 0

; TRNATTR_AI_ITEM_SWITCH bit flags
	const_def
	shift_const SWITCH_OFTEN     ; 0
	shift_const SWITCH_RARELY    ; 1
	shift_const SWITCH_SOMETIMES ; 2
	const_skip
	shift_const ALWAYS_USE       ; 4
	shift_const UNKNOWN_USE      ; 5
	shift_const CONTEXT_USE      ; 6

; AI switch tiers (engine/battle/ai/switch_score.asm): AI_SwitchOrTryItem reads the class's
; SWITCH_* bit, one tier up on Hard
	const_def 1
	const SAI_TIER_RARELY    ; 1
	const SAI_TIER_SOMETIMES ; 2
	const SAI_TIER_OFTEN     ; 3
DEF NUM_SAI_TIERS EQU const_value - 1

; Party flags byte, after a trainer party's name (see data/trainers/parties.asm)
	const_def 4
	const TRAINERTYPE_DOUBLE_F ; 4: a double battle (claude/double-battles-plan.md)
	const TRAINERTYPE_HARD_F   ; 5: a Hard mode team follows the Normal one
	const TRAINERTYPE_SCALED_F ; 6: the party grows with progress (engine/battle/scaled_trainers.asm)
	const TRAINERTYPE_TRIPLE_F ; 7: a triple battle (claude/triple-raid-implementation-plan.md)

; A trainer Pokemon's level byte: the level (added to wBaseLevel) in the low bits,
; and the badge tier it joins from (`tier` in the party macros) in the top two:
; 0 (always), 2 (TIER2_BADGES or more badges) or 3 (TIER3_BADGES or more).
DEF TRAINER_LEVEL_MASK EQU %00111111
DEF TRAINER_TIER_MASK  EQU %11000000
DEF TIER2_BADGES EQU 4
DEF TIER3_BADGES EQU 14

; Per-Pokemon flags byte in trainer parties and random lists: which optional
; fields follow the level and species, in this order (macros/data.asm)
	const_def
	const MONFLAG_ITEM_F     ; 0: dw item
	const MONFLAG_ABILITY_F  ; 1: db ability (resolved to the species' slot)
	const MONFLAG_MOVES_F    ; 2: db count (1-4), then that many dw moves
	const MONFLAG_DVS_F      ; 3: db atk/def, spd/spc
	const MONFLAG_EVS_F      ; 4: db EV spread (EVS_* preset)
	const MONFLAG_NICKNAME_F ; 5: "NAME@"
	const MONFLAG_SHINY_F    ; 6: no data; the Pokemon is shiny (MON_SHINY_F)
	const MONFLAG_BOSS_F     ; 7: db BOSS_* record: the trainer's boss Pokemon (engine/battle/boss.asm)
DEF END_PARTY_MONS EQU $ff ; in place of a flags byte: no more Pokemon (no Pokemon has these flags)
DEF WILDCARD_MON EQU $fd   ; in place of a flags byte: a level byte and a random list follow (`wildcard`; no Pokemon has these flags)
DEF ENTRY_LEVEL EQU TRAINER_LEVEL_MASK ; a wildcard's level: the drawn entry's own level

; dvs presets (dvs PRESET): atk/def byte << 8 | spd/spc byte
; A spd/spc byte of HP_SPDSPC_DV ($fe) marks a HP_<TYPE> preset, so plain presets avoid it.
; PERFECT: 15 everywhere but Special 13 (keeps the HP DV at 15).
DEF DVS_PERFECT EQU $fffd
; ALIGN: what a MONPAL_ALIGN service gives (Attack 11, Defense 10, Speed 11, Special 10: HP DV 10)
DEF DVS_ALIGN EQU $baba
; HP_<TYPE>: Hidden Power of that type, with DVS_PERFECT as the DVs;
; HP_<TYPE>_COLOR: the same, in the type's colors.
; (The atk/def byte is the type number, with HP_TYPE_COLOR_F for the colors.)
for _t, NUM_HIDDEN_POWER_TYPES
	REDEF _hp_type EQUS STRSLICE("FIGHTINGFLYING  POISON  GROUND  ROCK    BUG     GHOST   STEEL   FIRE    WATER   GRASS   ELECTRICPSYCHIC ICE     DRAGON  DARK    FAIRY   ", _t * 8, _t * 8 + 8)
	REDEF _hp_type EQUS STRRPL("{_hp_type}", " ", "")
	DEF DVS_HP_{_hp_type} EQU HP_TYPE_{_hp_type} << 8 | HP_SPDSPC_DV
	DEF DVS_HP_{_hp_type}_COLOR EQU (1 << HP_TYPE_COLOR_F | HP_TYPE_{_hp_type}) << 8 | HP_SPDSPC_DV
endr

; ev_spread presets (rows of TrainerEVSpreads, data/trainers/ev_spreads.asm)
	const_def 1
	const EVS_ATK_SPE ; 1
	const EVS_SAT_SPE ; 2
	const EVS_HP_ATK  ; 3
	const EVS_HP_SAT  ; 4
	const EVS_HP_DEF  ; 5
	const EVS_HP_SDF  ; 6
	const EVS_ALL     ; 7
DEF NUM_EV_SPREADS EQU const_value - 1

; class default EV tiers (TrainerClassEVs, data/trainers/class_evs.asm);
; Hard mode adds 1 (EV_TIER_MAX: MAX_EV in every stat, scaled like BOSS)
	const_def
	const EV_TIER_ROUTE ; 0: the shape scaled by level x 3 / 510 (full at L170)
	const EV_TIER_ELITE ; 1: scaled by level x 6 / 510 (full at L85)
	const EV_TIER_BOSS  ; 2: scaled by level x 4 / 256 (full at L64)
	const EV_TIER_MAX   ; 3: MAX_EV in every stat, scaled like BOSS (Hard mode bosses)
; class default shapes: a preset's off-stats (below 128) get CLASS_OFF_STAT_EV,
; EVS_ALL gets CLASS_ALL_STAT_EV in every stat (the same total, 1008)
DEF CLASS_OFF_STAT_EV EQU 126
DEF CLASS_ALL_STAT_EV EQU 168
