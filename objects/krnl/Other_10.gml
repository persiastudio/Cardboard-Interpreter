/// @desc Booting process
if (UserRdy[LgdUser])
{
	if Storage == 0 or Storage == 1
	{
		bios = krnl_boot_txt(1,xdraw);	//SATA
	}
	else
	{
		bios = krnl_boot_txt(2,xdraw);	//NVMe
	}
}
else
{
	bios = krnl_boot_txt(0,xdraw);	//Not installed
}