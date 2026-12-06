//Change box
if keyboard_check_direct(vk_tab){krnl_box_go_next();}

//Testroom
//if keyboard_check_direct(vk_f3){room_goto(tr2);}

//Disable AA
if keyboard_check_direct(vk_f4){display_reset(0,0);}

//Enable AA (8x)
if keyboard_check_direct(vk_f5){display_reset(8,0);}

//Console
if keyboard_check_direct(vk_f8){krnl_show_console();}

//Debugger
if keyboard_check_direct(vk_f9){krnl_show_debugger();}

//High Performance Mode
if keyboard_check_direct(vk_f10){HiPMode = !HiPMode;}

//Empty
if keyboard_check_direct(vk_f1){}
if keyboard_check_direct(vk_f2){}
if keyboard_check_direct(vk_f6){}
if keyboard_check_direct(vk_f7){}
if keyboard_check_direct(vk_f11){}