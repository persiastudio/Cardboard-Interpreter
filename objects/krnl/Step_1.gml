//Textfield Processing
global.tfield_frame++;
tb_input_step();

//Atualizar hora
krnl_time_update();

//Calcular surface do desktop
BsWidth = BsRight - BsmLeft;
BHeight = BBottom - BsmtTop;

//Modo de alta performance
switch(HiPMode)
{
	case 0: game_set_speed(Frmrate,gamespeed_fps); break;
	case 1: game_set_speed(1000	  ,gamespeed_fps); break;
}

event_user(2);