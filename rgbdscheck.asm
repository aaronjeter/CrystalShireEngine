IF !DEF(__RGBDS_MAJOR__) || !DEF(__RGBDS_MINOR__) || !DEF(__RGBDS_PATCH__)
	fail "pokecrystal requires rgbds v1.0.0 or newer."
ENDC
IF __RGBDS_MAJOR__ < 1
	fail "pokecrystal requires rgbds v1.0.0 or newer."
ENDC
