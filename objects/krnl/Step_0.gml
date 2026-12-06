/*										>|Boxy Kernel 2.1 (MDK)|<										
							Essa é uma grande refatoração que unifica o Kernel
							e tira a necessidade de vários objetos. O Step é o
									segundo grande passo rumo a isso!									*/

/*					>|Processamento de traduções (Substituindo obj_translation_controller)|<			*/
krnl_lang_update();

//Boxes
BoxName[0] = krnl_text(2,0);

for(var i=1;i<=12;i++)
{
	if BoxStts[i] == 0
	{
		BoxName[i] = krnl_text(2,1);
	}
}

/*				>|Atualiza Temas em tempo real (Substitui obj_theme_controller)|<					*/
krnl_thm_update();
event_user(2);

/*										>|Atualiza avatares|<										*/
if SUpdPic == 1
{
	event_user(4);
}