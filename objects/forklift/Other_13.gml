///@desc Basement - Cria objetos
switch(phase)
{
	case 1.1: 
	{
		instance_create_layer(0, 0, BmLayer[0], obj_wallpaper_solid); i += 1; event_user(2);
	}	break;
	case 1.2: 
	{
		instance_create_layer(0, 0, BmLayer[1], obj_patterns);
		i += 1; event_user(2);
	}	break;
	case 1.3: alarm[0] = 2; i += 1; event_user(2); break;
	case 1.4: i += 1; event_user(2); break;
	case 1.5:
	{
		instance_create_layer(0, room_height - 56, BmLayer[147], obj_deskbar);
		instance_create_layer(0, 0, BmLayer[147], obj_topmenu);
		instance_create_layer(0, obj_deskbar.y - sprite_get_height(spr_latch_un) - 2, BmLayer[147], obj_latch);
		instance_create_layer(room_width - 35, obj_deskbar.y - sprite_get_height(spr_commonbutton) - 2, BmLayer[147], obj_tb_cfgbutton);
		var btop = obj_topmenu.bbox_bottom;
		instance_create_layer(0, btop + 2, BmLayer[147], obj_tb_leftmenu);
		instance_create_layer(room_width - 70, btop + 2, BmLayer[147], obj_tb_rightmenu);
		i += 1;
		event_user(2);
	}	break;
	case 1.6: alarm[1] = 4; i += 1; event_user(2); break;
	case 1.7:
	{
		instance_create_layer(mouse_x, mouse_y, BmLayer[150], mouse);
		show_debug_message("[FORKLIFT] Basement rendering - Done");
		phase = 0; i = 0;
	}	break;
}