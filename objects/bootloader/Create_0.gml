seq = 0; //Qualquer evento que travar a sequência de boot será imediatamente identificado.

//Globais ainda necessárias pro funcionamento do sistema
global.flid	= undefined; //ID do forklift
global.updatecfg = 0; //Opção legada para atualizar temas e configs
global.clipboard_icons = [];  // Array de app_ids cortados
global.clipboard_source = noone;  // De onde veio (pasta ou desktop)
global.clipboard_active = false;


event_user(0); //Spawnar os controladores