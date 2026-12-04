MACRO specialcall
; condition, contact (a PHONE_* constant), script
	dw \1
	db \2
	dba \3
ENDM

SpecialPhoneCallList:
; entries correspond to SPECIALCALL_* constants
	table_width SPECIALCALL_SIZE
	specialcall SpecialCallOnlyWhenOutside, PHONE_ELM,             ElmPhoneCallerScript
	specialcall SpecialCallOnlyWhenOutside, PHONE_ELM,             ElmPhoneCallerScript
	specialcall SpecialCallOnlyWhenOutside, PHONE_ELM,             ElmPhoneCallerScript
	specialcall SpecialCallOnlyWhenOutside, PHONE_ELM,             ElmPhoneCallerScript
	specialcall SpecialCallWhereverYouAre,  PHONE_ELM,             ElmPhoneCallerScript
	specialcall SpecialCallWhereverYouAre,  PHONE_BIKE_SHOP,       BikeShopPhoneCallerScript
	specialcall SpecialCallWhereverYouAre,  PHONE_MOM,             MomPhoneLectureScript
	specialcall SpecialCallOnlyWhenOutside, PHONE_ELM,             ElmPhoneCallerScript
	specialcall SpecialCallOnlyWhenOutside, PHONE_ELM,             ElmTravelCallerScript
	specialcall SpecialCallOnlyWhenOutside, PHONE_PROF_OAK,        OakTravelCallerScript
	specialcall SpecialCallOnlyWhenOutside, PHONE_PROF_BIRCH,      BirchTravelCallerScript
	assert_table_length NUM_SPECIALCALLS
