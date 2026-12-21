; Boss battles (engine/battle/boss.asm, data/battle/bosses.asm)

DEF BOSS_MAX_EXTRA_BARS EQU 3 ; in a boss record; Hard mode adds one more

DEF BOSS_PIP_TILE EQU $5e ; 2 battle BG tiles: one pip, two pips (LoadHPBar)
DEF BOSS_PIPS_PER_TILE EQU 2

; wBossID values; BOSS_NONE is a normal battle
	const_def
	const BOSS_NONE
	const BOSS_RED_GYARADOS
	const BOSS_UNOWN_X
	const BOSS_ARTICUNO
	const BOSS_ZAPDOS
	const BOSS_MOLTRES
	const BOSS_REGIROCK
	const BOSS_REGICE
	const BOSS_REGISTEEL
; (Mewtwo to Lugia: their single battles, not used by the maps, which have the BOSS_RAID_* ones)
	const BOSS_MEWTWO
	const BOSS_KYOGRE
	const BOSS_GROUDON
	const BOSS_RAYQUAZA
	const BOSS_HO_OH
	const BOSS_LUGIA
; trainers' bosses (boss_mon in their parties)
	const BOSS_TD_SILVER    ; Ursaluna (title defense)
	const BOSS_TD_GREEN     ; Mega Blastoise (title defense)
	const BOSS_TD_WALLY     ; Mega Gardevoir (title defense)
	const BOSS_LANCE        ; Mega Dragonite (League rematch, title defense)
	const BOSS_AGATHA       ; Mega Gengar (League rematch, title defense)
	const BOSS_STEVEN       ; Mega Metagross (League rematch, title defense)
	const BOSS_TD_TATE_LIZA ; Mega Chimecho (title defense)
	const BOSS_TD_KIMONO    ; Sylveon (title defense)
	const BOSS_TD_TWINS     ; Ledian (title defense)
	const BOSS_TD_ACE_DUO   ; Tyranitar (title defense)
	const BOSS_RED          ; Pikachu (Mt. Silver, title defense)
	const BOSS_ARCHER       ; Mega Houndoom (title defense)
	const BOSS_JANE         ; Latias (title defense)
	const BOSS_ENTEI        ; Entei (Mt. Mortar, the old Moltres Lair)
	const BOSS_TOWER_HEAD   ; Mew (Battle Tower head)
	const BOSS_TD_GIOVANNI  ; Mewtwo (title defense)
	const BOSS_PETRA        ; Absol-X (title defense)
	const BOSS_SILPH_PORYGONZ ; Porygon-Z (Silph Co. 1F)
	const BOSS_TD_MARINA ; Marina's Froslassx (title defense)
	const BOSS_TD_JESS ; Jess's Annihilape (title defense)
	const BOSS_TD_RONALD ; Ronald's Aninetales (title defense)
	const BOSS_TD_KLUTCH ; Klutch's Gyaradosx (title defense)
	const BOSS_TD_AMAYA ; Amaya's Metagrossx (title defense)
	const BOSS_TD_DALORIC ; Daloric's Tyranitarx (title defense)
	const BOSS_TD_CRYSTAL ; Crystal's Noctowl2 (title defense)
	const BOSS_TD_ROSSOLON ; Rossolon's Salamencex (title defense)
	const BOSS_TD_BARTO ; Barto's Azumarill (title defense)
	const BOSS_TD_CHAOS ; Chaos's Mars (title defense)
	const BOSS_TD_EMMY ; Emmy's Gardevoirx (title defense)
	const BOSS_TD_DAVE ; Dave's Alakazamx (title defense)
	const BOSS_TD_ACCAD ; Accad's Kinglerx (title defense)
	const BOSS_TD_JEFF ; Jeff's Akueria (title defense)
	const BOSS_TD_KYLE ; Kyle's Snorlax (title defense)
	const BOSS_TD_AARON ; Aaron's Ironbundle (title defense)
	const BOSS_RAID_MEWTWO ; a raid (Cerulean Cave, the Test Room)
	const BOSS_RAID_HO_OH  ; a raid (Tin Tower, the Test Room)
	const BOSS_STORY_ARCHER ; Mega Houndoom (Radio Tower)
	const BOSS_STORY_PETRA  ; Absol-X (Safari Zone)
	const BOSS_STORY_JANE   ; Latias (Desert Shrine)
	const BOSS_RAID_LUGIA    ; a raid (Whirl Islands, the Test Room)
	const BOSS_RAID_KYOGRE   ; a raid (Cave of Origin, the Test Room)
	const BOSS_RAID_GROUDON  ; a raid (Mt. Chimney, the Test Room)
	const BOSS_RAID_RAYQUAZA ; a raid (Meteor Peak, the Test Room)
; raids for any species: a style at each rank (data/battle/raid_styles.asm)
	const BOSS_BRUTE_1
	const BOSS_BRUTE_2
	const BOSS_BRUTE_3
	const BOSS_WALL_1
	const BOSS_WALL_2
	const BOSS_WALL_3
	const BOSS_SPEEDSTER_1
	const BOSS_SPEEDSTER_2
	const BOSS_SPEEDSTER_3
	const BOSS_ELEMENTALIST_1
	const BOSS_ELEMENTALIST_2
	const BOSS_ELEMENTALIST_3
	const BOSS_PACK_LEADER_1
	const BOSS_PACK_LEADER_2
	const BOSS_PACK_LEADER_3
	const BOSS_TRICKSTER_1
	const BOSS_TRICKSTER_2
	const BOSS_TRICKSTER_3
; more raids, one each (also in the Test Room)
	const BOSS_RAID_GYARADOS   ; the Red Gyarados (Lake of Rage)
	const BOSS_RAID_SNORLAX    ; Route 11
	const BOSS_RAID_UNOWN_X    ; Desert Shrine
	const BOSS_RAID_RATTATA    ; Joey's (Route 30)
	const BOSS_RAID_DELIBIRD   ; Ice Path B3F
	const BOSS_RAID_IRONBUNDLE ; Mossdeep Space Center
DEF NUM_BOSSES EQU const_value

; boss record flags
	const_def
	const BOSS_AUTO_CATCH_F  ; caught when its last bar runs out
	const BOSS_CAN_FLEE_F    ; the player may run
	const BOSS_KEEP_STATUS_F ; status and volatile effects stay on a new bar
	const BOSS_DOUBLE_F      ; a wild boss: a double battle, the boss alone; boss_call brings allies
	const BOSS_RAID_F        ; a wild boss: a raid, the player's three against the boss (engine/battle/raid.asm); boss_call brings allies
	const BOSS_CATCH_F       ; when its last bar runs out, the player picks a ball and it's caught for sure (BossCatchPhase)
DEF BOSS_AUTO_CATCH  EQU 1 << BOSS_AUTO_CATCH_F
DEF BOSS_CAN_FLEE    EQU 1 << BOSS_CAN_FLEE_F
DEF BOSS_KEEP_STATUS EQU 1 << BOSS_KEEP_STATUS_F
DEF BOSS_DOUBLE      EQU 1 << BOSS_DOUBLE_F
DEF BOSS_RAID        EQU 1 << BOSS_RAID_F
DEF BOSS_CATCH       EQU 1 << BOSS_CATCH_F

; aura and phase commands (BossRunCommands)
	const_def
	const BOSSCMD_END     ; boss_end
	const BOSSCMD_STAT    ; boss_stat STAT, stages (1-6)
	const BOSSCMD_WEATHER ; boss_weather WEATHER_*, turns (255: until replaced); WEATHER_NONE clears it
	const BOSSCMD_TEXT    ; boss_text TextLabel (in the "Boss Battles" section)
	const BOSSCMD_CALL    ; boss_call AllyRecord (boss_ally / boss_ally_map; BOSS_DOUBLE and BOSS_RAID bosses)
	const BOSSCMD_ACTIONS ; boss_actions n (BOSS_RAID bosses)
	const BOSSCMD_GUARD   ; boss_guard percent
	const BOSSCMD_MOVES   ; boss_moves MovesLabel (BOSS_RAID bosses)
	const BOSSCMD_MOVE    ; boss_move MOVE (BOSS_RAID bosses)
	const BOSSCMD_SLEEP   ; boss_sleep turns

DEF BOSS_NO_GUARD EQU 100 ; wBossGuard: the boss takes normal damage

; wBossActions: a raid boss's actions a turn
DEF BOSS_MAX_ACTIONS     EQU 3
DEF BOSS_ACTIONS_PER_FOE EQU BOSS_MAX_ACTIONS + 1 ; as many as the player has battlers out

; wRaidFlags
	const_def
	const RAID_BATTLE_F     ; this battle is a raid
	const RAID_BOSS_REPICKS_F ; the boss chooses again when its next action comes up this turn
	const RAID_BAR_LOST_F   ; the boss has lost a bar this turn: it can't lose another
	const RAID_BAR_HELD_F   ; its "is holding on!" text was shown this turn
	const RAID_BREAK_MOVE_F ; its break attack (boss_move) is running
	const RAID_CATCH_F      ; the Pack is open to pick a ball for it (BossCatchPhase)
	const RAID_BALL_PICKED_F ; a ball was picked there
	const RAID_CAN_LOSE_F   ; started as BATTLETYPE_CANLOSE (BossAura makes it BATTLETYPE_TRAP): a loss doesn't end a Nuzlocke run
DEF RAID_BATTLE   EQU 1 << RAID_BATTLE_F
DEF RAID_CAN_LOSE EQU 1 << RAID_CAN_LOSE_F

; boss record layout (BossRecords)
rsreset
DEF BOSS_EXTRA_BARS rb ; extra health bars (1 to BOSS_MAX_EXTRA_BARS)
DEF BOSS_FLAGS      rb ; BOSS_* flags
DEF BOSS_AURA       rw ; aura entry, or 0
DEF BOSS_PHASES     rw ; phase table (one command list or 0 per extra bar, in break order), or 0
DEF BOSS_AI         rb ; WILDAI_* move-choice profile (engine/battle/ai/wild_ai.asm)
DEF BOSS_ABILITY    rb ; ABILITY_* it has in the battle (0: its own)
DEF BOSS_RECORD_SIZE EQU _RS

; Raid styles (data/battle/raid_styles.asm, engine/battle/raid_styles.asm): a raid for any
; species is a style at a rank, 1 to NUM_RAID_RANKS
DEF NUM_RAID_RANKS EQU 3
DEF FIRST_STYLE_BOSS EQU BOSS_BRUTE_1
	const_def
	const RAID_STYLE_BRUTE_F
	const RAID_STYLE_WALL_F
	const RAID_STYLE_SPEEDSTER_F
	const RAID_STYLE_ELEMENTALIST_F
	const RAID_STYLE_PACK_LEADER_F
	const RAID_STYLE_TRICKSTER_F
DEF NUM_RAID_STYLES EQU const_value
DEF NUM_STYLE_BOSSES EQU NUM_RAID_STYLES * NUM_RAID_RANKS
	assert BOSS_TRICKSTER_3 == FIRST_STYLE_BOSS + NUM_STYLE_BOSSES - 1
DEF RAID_BRUTE        EQU 1 << RAID_STYLE_BRUTE_F
DEF RAID_WALL         EQU 1 << RAID_STYLE_WALL_F
DEF RAID_SPEEDSTER    EQU 1 << RAID_STYLE_SPEEDSTER_F
DEF RAID_ELEMENTALIST EQU 1 << RAID_STYLE_ELEMENTALIST_F
DEF RAID_PACK_LEADER  EQU 1 << RAID_STYLE_PACK_LEADER_F
DEF RAID_TRICKSTER    EQU 1 << RAID_STYLE_TRICKSTER_F

; boss command arguments that depend on the species
DEF BOSS_OWN_ATTACK      EQU $80 ; boss_stat: the attacking stat most of its moves use
DEF BOSS_WEAKER_DEFENSE  EQU $81 ; boss_stat: the lower of its defenses
DEF BOSS_TYPE_FIELD      EQU $80 ; boss_weather: the weather or terrain of its types (RaidTypeFields)
DEF BOSS_OWN_MOVES       EQU 0   ; boss_moves: its moves in RaidSpecies
DEF BOSS_OWN_PARTNER     EQU 0   ; boss_call: its partner in RaidSpecies
DEF BOSS_OWN_BREAK_MOVE  EQU 0   ; boss_move: its break attack in RaidSpecies
DEF BOSS_OWN_TRICK_1     EQU $ff01 ; boss_move: its status moves in RaidSpecies
DEF BOSS_OWN_TRICK_2     EQU $ff02
DEF RAID_PARTNER_GAP     EQU 10 ; levels a boss's partner is below it
DEF BELOW_BOSS_F         EQU 7  ; in the level of a boss_call's fixed species: levels below the boss
DEF RAID_FIELD_TERRAIN_F EQU 7  ; in RaidTypeFields: a TERRAIN_*, not a WEATHER_*

; RaidSpecies entries (raid_species)
rsreset
DEF RAIDMON_SPECIES rw
DEF RAIDMON_STYLES  rb ; RAID_* flags
DEF RAIDMON_PARTNER rw ; the Pokémon a Pack leader calls
DEF RAIDMON_MOVES   rw NUM_MOVES
DEF RAIDMON_BREAK   rw ; its break attack
DEF RAIDMON_TRICKS  rw 2 ; a Trickster's status moves
DEF RAIDMON_LENGTH EQU _RS
