; Hand-made half-size pics, shown in place of the halved pic (ShrinkPic).
; A pic is a 32x32 greyscale PNG (white, light grey, dark grey, black) in the species'
; folder: gfx/pokemon/<name>/small_front.png or small_back.png, the Pokémon bottom-centre.
; `python3 tools/shrink_table.py --export <name>` writes the halved pics to start from.
; Each needs a line in one of the lists and a line with its tiles below them.
; Every Unown letter is the species UNOWN.

MACRO small_pic ; species, tiles
	dw \1
	dba \2
ENDM

SmallFrontPics:
	dw 0 ; end

SmallBackPics:
	dw 0 ; end
