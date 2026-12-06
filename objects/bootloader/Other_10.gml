/// @desc Spawn controllers

seq = 2;
//Inicializa a DB antes do Kernel
instance_create_depth(0,0,0,db  );

//Inicializa o Kernel
instance_create_depth(0,0,0,krnl);
instance_create_depth(0,0,0,forklift);
instance_create_depth(0,0,0,obj_console_controller);
event_user(1);