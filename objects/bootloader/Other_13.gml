/// @desc Sizes & viewports
seq = 4;

if (UserRdy[0])
{
	room_set_width (rm_setup, ScrnWid);
	room_set_height(rm_setup, ScrnHgt);
}
else
{
	if !file_exists("fsc")
	{
		var size = krnl_calc_setup_scsize();
	
		ScrnWid  = size[0];
		ScrnHgt = size[1];
	}
}

room_set_width(rm_desktop, ScrnWid); room_set_height(rm_desktop, ScrnHgt);
room_set_width(rm_boot	 , ScrnWid); room_set_height(rm_boot   , ScrnHgt);
room_set_width(rm_login  , ScrnWid); room_set_height(rm_login  , ScrnHgt);
room_set_width(tr2       , ScrnWid); room_set_height(tr2       , ScrnHgt);

surface_resize
(
	application_surface, ScrnWid, ScrnHgt
);

event_user(4);