///@desc Login
show_debug_message("[FORKLIFT] Login rendering - Start");

krnl_load("system");
krnl_load("themes");

instance_create_depth(0, 0, 100, obj_wallpaper_solid);
instance_create_depth(0,0,0,obj_mainbar);
instance_create_depth(16, 16,0,obj_tbos_micrologo);
instance_create_depth(mouse_x, mouse_y,-9999,mouse);
instance_create_depth(room_width/2, room_height/2 - 64,0,obj_login_frame);

show_debug_message("[FORKLIFT] Login rendering - Done");