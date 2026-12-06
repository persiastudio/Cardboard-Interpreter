/// @desc GUI creation
if UserRdy[LgdUser]
{
	instance_create_depth(room_width/2, room_height/2, -9800, obj_tb_loadinglogo);
}
else
{
	instance_create_depth(room_width/2, room_height/2,-9800, obj_tb_setuplogo);
}