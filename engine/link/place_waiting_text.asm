PlaceWaitingText::
	hlcoord 3, 10
	lb bc, 1, 11

	call Textbox
	hlcoord 4, 11
	ld de, .Waiting
	rst PlaceString
	ld c, 50
	jmp DelayFrames

.Waiting:
	db "Waiting...!@"
