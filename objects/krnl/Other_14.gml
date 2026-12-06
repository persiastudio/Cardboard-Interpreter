/// @desc Update pics
SUpdPic = 0;
for(var i=0; i<5; i++)
{
	if (UserRdy[i])
	{
		var pic_path = UsrPath[i] + "/defaultpic.png";

		if (file_exists(pic_path))
		{
		    UserPic[i] = sprite_add(pic_path, 0, false, true, 30, 30);
		}
		else
		{
			UserPic[i] = spr_tb_usr_defaultpic;
		}
	}
}