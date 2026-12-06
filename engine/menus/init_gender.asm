InitCrystalData:
	ld a, $1
	ld [wd474], a
	xor a
	ld [wPlayerCharacter], a
	ld [wPlayerGender], a
	ld [wd475], a
	ld [wd476], a
	ld [wd477], a
	ld [wd478], a
	ld [wd002], a
	ld [wd003], a
	ld a, [wd479]
	res 0, a ; ???
	ld [wd479], a
	res 1, a ; ???
	ld [wd479], a
	ret
