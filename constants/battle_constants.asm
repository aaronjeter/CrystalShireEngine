; significant level values
DEF MAX_LEVEL EQU 100
DEF MIN_LEVEL EQU 2
DEF EGG_LEVEL EQU 5

; maximum moves known per mon
DEF NUM_MOVES EQU 4

; significant stat values
DEF BASE_STAT_LEVEL EQU 7
DEF MAX_STAT_LEVEL EQU 13

; turns that sleep lasts
DEF REST_SLEEP_TURNS EQU 2
DEF TREEMON_SLEEP_TURNS EQU 7

; default move priority
DEF BASE_PRIORITY EQU 1

; type effectiveness factors, scaled by 10
DEF SUPER_EFFECTIVE    EQU 20
DEF MORE_EFFECTIVE     EQU 15
DEF EFFECTIVE          EQU 10
DEF NOT_VERY_EFFECTIVE EQU 05
DEF NO_EFFECT          EQU 00

; wTypeModifier
DEF EFFECTIVENESS_MASK EQU %01111111
	const_def 7
	shift_const STAB_DAMAGE

; enemy AI behavior
DEF BASE_AI_SWITCH_SCORE EQU 10

; wPlayerStatLevels and wEnemyStatLevels indexes (see wram.asm)
; GetStatName arguments (see data/battle/stat_names.asm)
	const_def
	const ATTACK
	const DEFENSE
	const SPEED
	const SP_ATTACK
	const SP_DEFENSE
	const ACCURACY
	const EVASION
	const ABILITY ; used for BattleCommand_Curse
DEF NUM_LEVEL_STATS EQU const_value

; move struct members (see data/moves/moves.asm)
rsreset
DEF MOVE_ANIM   rb ; 0
DEF MOVE_EFFECT rb ; 1
DEF MOVE_POWER  rb ; 2
DEF MOVE_TYPE   rb ; 3
DEF MOVE_ACC    rb ; 4
DEF MOVE_PP     rb ; 5
DEF MOVE_CHANCE rb ; 6
DEF MOVE_LENGTH EQU _RS

; stat constants
; indexes for:
; - wPlayerStats and wEnemyStats (see wram.asm)
; - party_struct and battle_struct members (see macros/ram.asm)
	const_def 1
	const STAT_HP
	const STAT_ATK
	const STAT_DEF
	const STAT_SPD
	const STAT_SATK
DEF NUM_EXP_STATS EQU const_value - 1
	const STAT_SDEF
DEF NUM_STATS EQU const_value - 1
DEF NUM_BATTLE_STATS EQU NUM_STATS - 1 ; don't count HP

; stat formula constants
DEF STAT_MIN_NORMAL EQU 5
DEF STAT_MIN_HP EQU 10

DEF MAX_STAT_VALUE EQU 999

; shiny dvs
DEF ATKDEFDV_SHINY EQU $ff
DEF SPDSPCDV_SHINY EQU $ff

; battle classes (wBattleMode values)
	const_def 1
	const WILD_BATTLE
	const TRAINER_BATTLE

; battle types (wBattleType values)
	const_def
	const BATTLETYPE_NORMAL
	const BATTLETYPE_CANLOSE
	const BATTLETYPE_DEBUG
	const BATTLETYPE_TUTORIAL
	const BATTLETYPE_FISH
	const BATTLETYPE_ROAMING
	const BATTLETYPE_CONTEST
	const BATTLETYPE_FORCESHINY
	const BATTLETYPE_TREE
	const BATTLETYPE_TRAP
	const BATTLETYPE_FORCEITEM
	const BATTLETYPE_CELEBI
	const BATTLETYPE_SUICUNE
	const BATTLETYPE_CUP
	const BATTLETYPE_RECRUIT ; a recruit proving itself (the recruit macro): no running, no catching

; BattleVarPairs indexes (see home/battle_vars.asm)
	const_def
	const BATTLE_VARS_SUBSTATUS1
	const BATTLE_VARS_SUBSTATUS2
	const BATTLE_VARS_SUBSTATUS3
	const BATTLE_VARS_SUBSTATUS4
	const BATTLE_VARS_SUBSTATUS5
	const BATTLE_VARS_SUBSTATUS1_OPP
	const BATTLE_VARS_SUBSTATUS2_OPP
	const BATTLE_VARS_SUBSTATUS3_OPP
	const BATTLE_VARS_SUBSTATUS4_OPP
	const BATTLE_VARS_SUBSTATUS5_OPP
	const BATTLE_VARS_STATUS
	const BATTLE_VARS_STATUS_OPP
	const BATTLE_VARS_MOVE_ANIM
	const BATTLE_VARS_MOVE_EFFECT
	const BATTLE_VARS_MOVE_POWER
	const BATTLE_VARS_MOVE_TYPE
	const BATTLE_VARS_MOVE
	const BATTLE_VARS_LAST_COUNTER_MOVE
	const BATTLE_VARS_LAST_COUNTER_MOVE_OPP
	const BATTLE_VARS_LAST_MOVE
	const BATTLE_VARS_LAST_MOVE_OPP
	const BATTLE_VARS_ABILITY
	const BATTLE_VARS_ABILITY_OPP
DEF NUM_BATTLE_VARS EQU const_value

; BattleVarLocations indexes (see home/battle_vars.asm)
	const_def
	const PLAYER_SUBSTATUS_1
	const ENEMY_SUBSTATUS_1
	const PLAYER_SUBSTATUS_2
	const ENEMY_SUBSTATUS_2
	const PLAYER_SUBSTATUS_3
	const ENEMY_SUBSTATUS_3
	const PLAYER_SUBSTATUS_4
	const ENEMY_SUBSTATUS_4
	const PLAYER_SUBSTATUS_5
	const ENEMY_SUBSTATUS_5
	const PLAYER_STATUS
	const ENEMY_STATUS
	const PLAYER_MOVE_ANIMATION
	const ENEMY_MOVE_ANIMATION
	const PLAYER_MOVE_EFFECT
	const ENEMY_MOVE_EFFECT
	const PLAYER_MOVE_POWER
	const ENEMY_MOVE_POWER
	const PLAYER_MOVE_TYPE
	const ENEMY_MOVE_TYPE
	const PLAYER_CUR_MOVE
	const ENEMY_CUR_MOVE
	const PLAYER_COUNTER_MOVE
	const ENEMY_COUNTER_MOVE
	const PLAYER_LAST_MOVE
	const ENEMY_LAST_MOVE
	const PLAYER_ABILITY
	const ENEMY_ABILITY
assert const_value % 2 == 0
DEF NUM_BATTLE_VAR_LOCATION_PAIRS EQU const_value / 2

; status condition bit flags
DEF SLP_MASK EQU %111 ; 0-7 turns
	const_def 3
	const PSN
	const BRN
	const FRZ
	const PAR

DEF ALL_STATUS EQU (1 << PSN) | (1 << BRN) | (1 << FRZ) | (1 << PAR) | SLP_MASK

; wPlayerSubStatus1 or wEnemySubStatus1 bit flags
	const_def
	const SUBSTATUS_NIGHTMARE
	const SUBSTATUS_CURSE
	const SUBSTATUS_PROTECT
	const SUBSTATUS_IDENTIFIED
	const SUBSTATUS_PERISH
	const SUBSTATUS_ENDURE
	const SUBSTATUS_ROLLOUT
	const SUBSTATUS_IN_LOVE

; wPlayerSubStatus2 or wEnemySubStatus2 bit flags
	const_def
	const SUBSTATUS_CURLED
; bits 1-3: Taunt's turns left (0: not taunted; counted down at the end of each turn)
DEF SUBSTATUS_TAUNT_SHIFT EQU 1
DEF SUBSTATUS_TAUNT_MASK  EQU %111 << SUBSTATUS_TAUNT_SHIFT
; bits 4-5: Yawn's drowsiness (2 when yawned at; it falls asleep when the count runs out)
DEF SUBSTATUS_YAWN_SHIFT EQU 4
DEF SUBSTATUS_YAWN_MASK  EQU %11 << SUBSTATUS_YAWN_SHIFT
DEF SUBSTATUS_INGRAIN   EQU 6 ; heals at the end of each turn; can't switch out or be forced out
DEF SUBSTATUS_AQUA_RING EQU 7 ; heals at the end of each turn

; wPlayerSubStatus3 or wEnemySubStatus3 bit flags
	const_def
	const SUBSTATUS_BIDE
	const SUBSTATUS_RAMPAGE
	const SUBSTATUS_IN_LOOP
	const SUBSTATUS_FLINCHED
	const SUBSTATUS_CHARGED
	const SUBSTATUS_UNDERGROUND
	const SUBSTATUS_FLYING
	const SUBSTATUS_CONFUSED

; wPlayerSubStatus4 or wEnemySubStatus4 bit flags
	const_def
	const SUBSTATUS_X_ACCURACY
	const SUBSTATUS_MIST
	const SUBSTATUS_FOCUS_ENERGY
	const SUBSTATUS_BINDING_BAND ; trapped by a Binding Band holder: 1/8 a turn instead of 1/16
	const SUBSTATUS_SUBSTITUTE
	const SUBSTATUS_RECHARGE
	const SUBSTATUS_RAGE
	const SUBSTATUS_LEECH_SEED

; wPlayerSubStatus5 or wEnemySubStatus5 bit flags
	const_def
	const SUBSTATUS_TOXIC
	const SUBSTATUS_HELPED ; Helping Hand: this turn's damaging moves x1.5 (cleared each turn)
	const SUBSTATUS_CENTER ; Follow Me, Rage Powder: draws foes' single-target moves this turn
	const SUBSTATUS_TRANSFORMED
	const SUBSTATUS_ENCORED
	const SUBSTATUS_LOCK_ON
	const SUBSTATUS_DESTINY_BOND
	const SUBSTATUS_CANT_RUN

; wPlayerScreens or wEnemyScreens bit flags
	const_def
	const SCREENS_SPIKES ; unused: the hazards are in wSideHazards (HAZARD_*)
	const_skip
	const SCREENS_SAFEGUARD
	const SCREENS_LIGHT_SCREEN
	const SCREENS_REFLECT
	const SCREENS_WIDE_GUARD ; this turn only: spread moves miss the side
	const SCREENS_QUICK_GUARD ; this turn only: priority moves miss the side
	const SCREENS_AURORA_VEIL ; acts as Reflect and Light Screen (GetAreaScreensByte)

; wSideHazards bytes (engine/battle/hazards.asm)
DEF HAZARD_SPIKES_MASK       EQU %00000011 ; layers
DEF HAZARD_TOXIC_SPIKES_MASK EQU %00001100 ; layers
DEF HAZARD_TOXIC_SPIKES_1    EQU %00000100 ; one layer
	const_def 4
	const HAZARD_STEALTH_ROCK_F
	const HAZARD_STICKY_WEB_F
DEF MAX_SPIKES_LAYERS       EQU 3
DEF MAX_TOXIC_SPIKES_LAYERS EQU 2

DEF LUCKY_CHANT_TURNS EQU 5

DEF TAILWIND_TURNS   EQU 4 ; with the turn it's used
DEF TRICK_ROOM_TURNS EQU 5

; wBattleTerrain (engine/battle/terrain.asm)
	const_def 1
	const TERRAIN_ELECTRIC ; Electric moves x1.3, no sleep
	const TERRAIN_GRASSY   ; Grass moves x1.3, heals 1/16 a turn, Earthquake & co. halved
	const TERRAIN_MISTY    ; no status or confusion, Dragon moves halved
	const TERRAIN_PSYCHIC  ; Psychic moves x1.3, priority moves fail
DEF NUM_TERRAINS EQU const_value - 1
DEF TERRAIN_TURNS EQU 5 ; with the turn it starts

; the battle screen's background gradient (engine/battle/field_gradient.asm)
DEF FIELD_GRADIENT_LINES EQU 4 ; per band
DEF FIELD_GRADIENT_BANDS EQU 144 / FIELD_GRADIENT_LINES
DEF FIELD_GRADIENT_TOP_BANDS   EQU 16 / FIELD_GRADIENT_LINES ; one color (field_gradient)
DEF FIELD_GRADIENT_SAME_F EQU 7 ; in a band's high byte: the color of the band above
; a band's entry
rsreset
DEF FIELD_GRADIENT_ENTRY_COLOR rw ; FIELD_GRADIENT_SAME_F in the high byte: the color of the band above
DEF FIELD_GRADIENT_ENTRY_LINE  rb ; for the interrupt that writes it: the next interrupt's line
DEF FIELD_GRADIENT_ENTRY_NEXT  rw ; and that one's entry: its address (wFieldGradientEntry); in a table,
                                  ; one byte, its offset in the table
DEF FIELD_GRADIENT_ENTRY_SIZE EQU 4 ; in a table
; FieldGradients indexes (engine/battle/field_gradient.asm): the field's looks. FieldScene
; (engine/battle/terrain.asm) picks one.
	const_def
	const FIELD_SCENE_MORN      ; outdoors, the times of day (in wTimeOfDay's order)
	const FIELD_SCENE_DAY
	const FIELD_SCENE_NITE
	const FIELD_SCENE_EVE
	const FIELD_SCENE_BUILDING  ; the places
	const FIELD_SCENE_CAVE
	const FIELD_SCENE_FOREST
	const FIELD_SCENE_WATER
	const FIELD_SCENE_RAIN      ; the weathers (in WEATHER_*'s order)
	const FIELD_SCENE_SUN
	const FIELD_SCENE_SANDSTORM
	const FIELD_SCENE_SNOW
	const FIELD_SCENE_ELECTRIC  ; the terrains (in TERRAIN_*'s order)
	const FIELD_SCENE_GRASSY
	const FIELD_SCENE_MISTY
	const FIELD_SCENE_PSYCHIC
DEF NUM_FIELD_SCENES EQU const_value
; more tables, which a look changes to and back by itself (FieldSwaps)
	const FIELD_TABLE_WATER_2
	const FIELD_TABLE_RAIN_FLASH
	const FIELD_TABLE_ELECTRIC_2
DEF NUM_FIELD_TABLES EQU const_value
; FieldGradients has every table once per layout of the battle screen (FieldSceneLayout,
; engine/battle/terrain.asm): a table's index is FIELD_LAYOUT_* * NUM_FIELD_TABLES + FIELD_SCENE_*
	const_def
	const FIELD_LAYOUT_SINGLES
	const FIELD_LAYOUT_DOUBLES
	const FIELD_LAYOUT_TRIPLES
	const FIELD_LAYOUT_RAID
DEF NUM_FIELD_LAYOUTS EQU const_value
; each layout's horizon (the far side's pics stand just below it) and the line its text box
; starts on
DEF FIELD_SINGLES_HORIZON EQU 40
DEF FIELD_SINGLES_BOTTOM  EQU 96
DEF FIELD_DOUBLES_HORIZON EQU 44
DEF FIELD_DOUBLES_BOTTOM  EQU 104
DEF FIELD_TRIPLES_HORIZON EQU 32
DEF FIELD_TRIPLES_BOTTOM  EQU 104
DEF FIELD_RAID_HORIZON    EQU 48
DEF FIELD_RAID_BOTTOM     EQU 104
; how FadeFieldGradient brings the new colors in (wFieldGradientWipe)
	const_def
	const FIELD_WIPE_NONE ; every band at once, blended over FIELD_GRADIENT_FADE_STEPS steps
	const FIELD_WIPE_DOWN ; an edge that moves down the field, the new colors above it
	const FIELD_WIPE_UP   ; an edge that moves up the field, the new colors below it

; FadeFieldGradient
DEF FIELD_GRADIENT_FADE_STEPS  EQU 8
DEF FIELD_GRADIENT_FADE_FRAMES EQU 2 ; per step
DEF FIELD_GRADIENT_WHITE       EQU $ff ; in place of a FIELD_SCENE_*

; wFieldGradientState
	const_def
	const FIELD_GRADIENT_OFF       ; 0
	const FIELD_GRADIENT_RUNNING   ; 1
	const FIELD_GRADIENT_EFFECT    ; 2 (running, and a per-line effect with it)

; values in wBattleWeather
	const_def
	const WEATHER_NONE
	const WEATHER_RAIN
	const WEATHER_SUN
	const WEATHER_SANDSTORM
	const WEATHER_SNOW
	const WEATHER_RAIN_END
	const WEATHER_SUN_END
	const WEATHER_SANDSTORM_END
	const WEATHER_SNOW_END

; wBattleAction
	const_def
	const BATTLEACTION_MOVE1
	const BATTLEACTION_MOVE2
	const BATTLEACTION_MOVE3
	const BATTLEACTION_MOVE4
	const BATTLEACTION_SWITCH1
	const BATTLEACTION_SWITCH2
	const BATTLEACTION_SWITCH3
	const BATTLEACTION_SWITCH4
	const BATTLEACTION_SWITCH5
	const BATTLEACTION_SWITCH6
	const_skip
	const_skip
	const_skip
	const BATTLEACTION_SKIPTURN
	const BATTLEACTION_STRUGGLE
	const BATTLEACTION_FORFEIT

; wBattlePlayerAction
	const_def
	const BATTLEPLAYERACTION_USEMOVE
	const BATTLEPLAYERACTION_USEITEM
	const BATTLEPLAYERACTION_SWITCH
	const BATTLEPLAYERACTION_BACK_TO_MENU ; a ball bounced off a boss: the battle menu again, no turn used
	const BATTLEPLAYERACTION_BOSS_EXTRA ; in wBattleActions: an empty slot's entry is the raid boss's extra action

; wBattleResult
	const_def
	const WIN
	const LOSE
	const DRAW

DEF BATTLERESULT_CAUGHT_CELEBI EQU 6
DEF BATTLERESULT_BOX_FULL EQU 7
DEF BATTLERESULT_BITMASK EQU (1 << BATTLERESULT_CAUGHT_CELEBI) | (1 << BATTLERESULT_BOX_FULL)

; link_battle_record struct
DEF LINK_BATTLE_RECORD_LENGTH EQU 2 + (NAME_LENGTH - 1) + 2 * 3
DEF NUM_LINK_BATTLE_RECORDS EQU 5

; battle_struct members (see macros/ram.asm; asserted in engine/battle/battler_swap.asm)
rsreset
DEF BATTLEMON_SPECIES    rb
DEF BATTLEMON_ITEM       rb
DEF BATTLEMON_MOVES      rb NUM_MOVES
DEF BATTLEMON_DVS        rw
DEF BATTLEMON_PP         rb NUM_MOVES
DEF BATTLEMON_HAPPINESS  rb
DEF BATTLEMON_LEVEL      rb
DEF BATTLEMON_STATUS     rb
DEF BATTLEMON_CHARM      rb
DEF BATTLEMON_HP         rw
DEF BATTLEMON_MAX_HP     rw
DEF BATTLEMON_STATS      rw NUM_BATTLE_STATS ; big endian: attack, defense, speed, sp.atk, sp.def
DEF BATTLEMON_TYPE1      rb
DEF BATTLEMON_TYPE2      rb
DEF BATTLE_STRUCT_LENGTH EQU _RS

; battler slots for double battles (see engine/battle/battler_swap.asm)
	const_def
	const BATTLER_SLOT_P1 ; 0
	const BATTLER_SLOT_P2 ; 1
	const BATTLER_SLOT_P3 ; 2
	const_skip            ; 3: not a slot
	const BATTLER_SLOT_E1 ; 4
	const BATTLER_SLOT_E2 ; 5
	const BATTLER_SLOT_E3 ; 6
DEF NUM_BATTLER_SLOTS EQU const_value ; slot numbers: a table or array by slot has this many entries
DEF BATTLER_SLOT_ENEMY_F EQU 2 ; set for the enemy's slots
DEF BATTLER_SLOT_ENEMY EQU 1 << BATTLER_SLOT_ENEMY_F
DEF BATTLER_SIDE_SLOTS EQU 3 ; slots a side
DEF NUM_DOUBLES_AI_CHOICES EQU NUM_MOVES * BATTLER_SIDE_SLOTS ; the AI's moves by foe
DEF NUM_BATTLERS EQU 2 * BATTLER_SIDE_SLOTS ; battlers at most: the stored slots, the action list
DEF BATTLER_SLOT_ALLY_F EQU 3 ; SwapInBattlerSlot's result: an ally was loaded as a target
DEF BATTLER_SLOT_MASK EQU %111 ; the bits of a slot number, where flags are packed above it
DEF ALL_BATTLER_SLOTS EQU %111 << BATTLER_SLOT_P1 | %111 << BATTLER_SLOT_E1 ; every slot, as a mask
; the slots a double battle never fills (marked empty for the whole battle)
; wDoubleBattle: 0 a single battle, BATTLE_TRIPLES a triple battle, anything else a double battle
DEF BATTLE_TRIPLES EQU 2

DEF DOUBLES_CLOSED_SLOTS EQU 1 << BATTLER_SLOT_P3 | 1 << 3 | 1 << BATTLER_SLOT_E3

; Spread moves in double battles (wDoublesSpread bits; see DoublesRunAction)
DEF DOUBLES_SPREAD_ACTIVE_F EQU 0 ; a spread move with more than one target out
DEF DOUBLES_SPREAD_ARMED_F  EQU 1 ; the move started (its "used" text, not disobeying)
DEF DOUBLES_SPREAD_HIT_F    EQU 2 ; an earlier pass hit: no animation, no user boost
DEF DOUBLES_SPREAD_PASS2_F  EQU 3 ; a later pass: no obedience, text, PP, charge, self-KO, roll
DEF DOUBLES_SPREAD_ALLY_F   EQU 4 ; the move hits the user's ally too (ALL_OTHERS), and it's out
DEF SPREAD_DAMAGE_PERCENT   EQU 75 ; damage of a move with more than one target

; The double battle screen (hDoublesScreen bits; see engine/battle/doubles_screen.asm)
DEF DOUBLES_SCREEN_F         EQU 0 ; the double battle layout is shown (5-row text box too)
DEF DOUBLES_PIC_ANIM_BANK1_F EQU 1 ; AnimateFrontpic leaves the pic in VRAM bank 1 at its end
DEF DOUBLES_LAYOUT_MASK      EQU %1100 ; which screen DOUBLES_SCREEN_F shows (DoublesGetGeometry):
DEF DOUBLES_LAYOUT_DOUBLES   EQU 0 << 2 ; two full-size pics a side
DEF DOUBLES_LAYOUT_TRIPLES   EQU 1 << 2 ; three half-size pics a side
DEF DOUBLES_LAYOUT_RAID      EQU 2 << 2 ; three half-size pics against a boss's full-size pic
DEF BATTLE_MESSAGE_FRAMES EQU 20 ; how long a standard battle message stays once printed

DEF DOUBLES_HUD_COLUMNS_F    EQU 4 ; DoublesSetPixel draws in an HP box (while one is drawn)
DEF DOUBLES_NO_WAIT_F        EQU 7 ; FinishBattleAnim leaves showing its colors to its caller (DoublesRefreshScreen)
DEF RAID_BOSS_SLOT           EQU BATTLER_SLOT_E2 ; the slot with the full-size pic on the raid screen
DEF SMALL_PIC_SIZE           EQU 4 ; a half-size pic's cell, in tiles a side
DEF DOUBLES_HUD_MAX_TILES    EQU 12 ; the widest HP box (the raid boss's)
DEF DOUBLES_MAX_PIC_TILES    EQU 170 ; a front pic with more tiles (with its frames) isn't animated

; Per-battler links to other battlers (double battles; wPlayerBattlerLinks/wEnemyBattlerLinks).
; Each is a mask of battler slots (1 << BATTLER_SLOT_*); 0 means none.
rsreset
DEF BATTLER_LINK_TARGET        rb ; the chosen target(s) of this battler's move
DEF BATTLER_LINK_SEEDED_BY     rb ; Leech Seed: the seeder's slot gets the HP
DEF BATTLER_LINK_TRAPPED_BY    rb ; Wrap, Bind...: ends when the trapper leaves
DEF BATTLER_LINK_MEAN_LOOK_BY  rb ; Mean Look, Spider Web: ends when the user leaves
DEF BATTLER_LINK_ATTRACTED_TO  rb ; ends when either leaves
DEF BATTLER_LINK_LOCKED_ON_TO  rb ; Lock-On, Mind Reader: ends when either leaves
DEF BATTLER_LINK_LAST_ATTACKER rb ; who last damaged this battler (Counter, Mirror Coat, Bide, Destiny Bond)
DEF NUM_BATTLER_LINKS EQU _RS

; Battler slot layout (wBattlerSlots): one field per BattlerSwapList entry, in the same order
; (engine/battle/battler_swap.asm asserts it). Read a stored battler's field at
; wBattlerSlots + slot * BATTLER_SLOT_SIZE + BSLOT_*, in WRAMX bank BANK(wBattlerSlots).
rsreset
DEF BSLOT_MOVE_STRUCT        rb MOVE_LENGTH
DEF BSLOT_NICKNAME           rb MON_NAME_LENGTH
DEF BSLOT_MON                rb BATTLE_STRUCT_LENGTH ; + BATTLEMON_*
DEF BSLOT_ABILITY            rb
DEF BSLOT_PARTY_INDEX        rb ; wCurBattleMon / wCurOTMon
DEF BSLOT_TEMP_SPECIES       rb
DEF BSLOT_SUBSTATUS          rb 5
DEF BSLOT_COUNTS             rb 8 ; rollout through protect
DEF BSLOT_DAMAGE_TAKEN       rw
DEF BSLOT_STATS              rb NUM_BATTLE_STATS * 2 + 1 ; + padding
DEF BSLOT_STAT_LEVELS        rb NUM_LEVEL_STATS
DEF BSLOT_TURNS_TAKEN        rb
DEF BSLOT_SUBSTITUTE_HP      rb
DEF BSLOT_CUR_MOVE           rb
DEF BSLOT_CUR_MOVE_NUM       rb
DEF BSLOT_DISABLED_MOVE      rb
DEF BSLOT_LAST_COUNTER_MOVE  rb
DEF BSLOT_MINIMIZED          rb
DEF BSLOT_IS_SWITCHING       rb
DEF BSLOT_LAST_MOVE          rb
DEF BSLOT_FUTURE_SIGHT_COUNT rb
DEF BSLOT_FUTURE_SIGHT_DAMAGE rw
DEF BSLOT_RAGE_COUNTER       rb
DEF BSLOT_TRAPPING_MOVE      rb
DEF BSLOT_WRAP_COUNT         rb
DEF BSLOT_CHARGING           rb
DEF BSLOT_JUST_GOT_FROZEN    rb
DEF BSLOT_LINKS              rb NUM_BATTLER_LINKS ; + BATTLER_LINK_*
DEF BSLOT_LAST_DAMAGE        rw ; damage from the last attacker this turn (Counter, Mirror Coat)
DEF BSLOT_FUTURE_SIGHT_TARGET rb ; slot mask Future Sight will hit
DEF BSLOT_CHOICE_MOVE        rb ; the move a Choice item locked it into, or 0
DEF BSLOT_METRONOME_COUNT    rb ; consecutive uses of the same move
; player slots only
DEF BSLOT_USED_MOVES         rb NUM_MOVES
DEF BSLOT_LAST_PLAYER_MON    rb
; enemy slots only (one-sided fields don't overlap; each slot has the same layout)
DEF BSLOT_BASE_STATS         rb NUM_EXP_STATS + 2 ; base stats, catch rate, base EXP
DEF BSLOT_ABILITY_SLOT       rb
DEF BSLOT_BACKUP_DVS         rw
DEF BSLOT_AI_SWITCH          rb 3 ; switch score, param, index
DEF BSLOT_BACKUP_BASE_STATS  rb NUM_EXP_STATS + 2
DEF BSLOT_PARTICIPANTS       rb ; wBattleParticipantsNotFainted
DEF BSLOT_PARTICIPANTS_ALL   rb ; wBattleParticipantsIncludingFainted
DEF BSLOT_HP_AT_PLAYER_SWITCH rw
DEF BSLOT_AI_ITEM_STATE      rb
DEF BSLOT_WILD_MOVES         rb NUM_MOVES ; wild double battles: each foe's wild data
DEF BSLOT_WILD_PP            rb NUM_MOVES
DEF BSLOT_WILD_MON           rb NUM_STATS + 7 ; wWildMonEVs through wNuzlockeEncounter
DEF BATTLER_SLOT_SIZE EQU _RS

; entrance ability target kinds (engine/battle/entrance_abilities.asm; double battles)
	const_def
	const ENTRANCE_FIELD        ; weather
	const ENTRANCE_SELF         ; the mon itself (stat boosts, status cures)
	const ENTRANCE_OWN_SIDE     ; its side (Safeguard, Reflect)
	const ENTRANCE_FOE_SIDE     ; the foes' side (Spikes)
	const ENTRANCE_EACH_FOE     ; each foe on the field, in turn (Intimidate, Mystify, Snare, Daunt)
	const ENTRANCE_OPPOSITE_FOE ; the foe in the opposite slot, else the other foe (Impostor)
DEF NUM_ENTRANCE_KINDS EQU const_value

; MoveAttributes target types (data/moves/move_attributes.asm; double battles)
	const_def
	const MOVE_TARGET_SELECTED   ; 0
	const MOVE_TARGET_BOTH_FOES  ; 1
	const MOVE_TARGET_ALL_OTHERS ; 2
	const MOVE_TARGET_USER       ; 3
	const MOVE_TARGET_USER_SIDE  ; 4
	const MOVE_TARGET_FOE_SIDE   ; 5
	const MOVE_TARGET_RANDOM_FOE ; 6
	const MOVE_TARGET_ALL        ; 7
	const MOVE_TARGET_FIELD      ; 8
	const MOVE_TARGET_COUNTER    ; 9
DEF NUM_MOVE_TARGETS EQU const_value

; MoveAttributes flags
	const_def
	shift_const MOVEFLAG_CONTACT ; 0
	shift_const MOVEFLAG_PUNCH   ; 1
	shift_const MOVEFLAG_BITE    ; 2
	shift_const MOVEFLAG_SLICING ; 3
	shift_const MOVEFLAG_SOUND   ; 4
