krnl_start(); //Inicia todas as vars do Kernel!
xdraw = 0;
bios = "";
tinyecho_recorder_init();

/*					>|Inicialização do TextField (Substitui obj_textfield_controller)|<					*/
tb_input_init();
global.tfield_frame = 0;

/*	4 alarms ao invés de usar step? Bem...
	Isso vai dinamizar algumas coisas e prevenir 
	alguns bugs que estavam rolando ao usar step.	*/
if room == rm_bios
{
	alarm[0] =  60;
	alarm[1] = 120;
	alarm[2] = 180;
	alarm[3] = 240;
}

//Outline
event_user(5);