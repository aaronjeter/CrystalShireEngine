WorldLevelOffsets:
; The world level offset for each GetLevelScalingProgress value (0 to 24 badges).
; UpdateWorldLevelsScript adds the story bonuses, then sets wWildLevel to the
; offset + 1, wBaseLevel to the offset + 5 and wLevelCap to the offset + 16.
	db  0,  5, 10, 15, 20, 25, 30, 35, 40 ;  0-8
	db 42, 44, 46, 48, 50, 52, 54, 56     ;  9-16
	db 57, 58, 59, 60, 61, 62, 63, 64     ; 17-24
.end
