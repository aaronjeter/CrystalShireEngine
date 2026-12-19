	object_const_def

LilycoveDeptStore6F_MapScripts:
	def_scene_scripts

	def_callbacks	

LilycoveDeptStore6FVendingMachine:
	jumpstd VendingMachineScript

LilycoveDeptStore6FDirectory:
	jumptext LilycoveDeptStore6FDirectoryText

LilycoveDeptStore6FDirectoryText:
	text "6F: Rooftop Square"
	line "Vending Machines"
	done

LilycoveDeptStore6F_MapEvents:
	db 0, 0 ; filler

	def_warp_events
	warp_event 15,  0, LILYCOVE_DEPT_STORE_5F, 2	
	warp_event 13,  0, LILYCOVE_DEPT_STORE_ROOF, 1
	warp_event  2,  0, LILYCOVE_DEPT_STORE_ELEVATOR, 1


	def_coord_events

	def_bg_events
	bg_event 14,  0, BGEVENT_READ, LilycoveDeptStore6FDirectory
	bg_event  3,  0, BGEVENT_READ, LilycoveDeptStore1FElevatorButton
	bg_event  8,  1, BGEVENT_UP, LilycoveDeptStore6FVendingMachine
	bg_event  9,  1, BGEVENT_UP, LilycoveDeptStore6FVendingMachine
	bg_event 10,  1, BGEVENT_UP, LilycoveDeptStore6FVendingMachine
	bg_event 11,  1, BGEVENT_UP, LilycoveDeptStore6FVendingMachine

	def_object_events
