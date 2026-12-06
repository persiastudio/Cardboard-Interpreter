draw_self();

draw_set_font(fnt_carlito_16b);
draw_set_colour(c_lime);
draw_set_halign(fa_center);
draw_set_valign(fa_middle);

draw_text(x + sprite_width/2, y + 16, "TinyBox Debugger");

draw_set_halign(fa_left);

for (var i=0; i<=32;i++)
{
	if (DbValOn[i])
	{
		yPos = 17 * i;
		draw_set_font(fnt_carlito_11);
	    draw_set_color(DbgCCol[i]);
	    draw_text(x + 10,y + 41 + yPos, DbgName[i] + string(DbgCont[i]));
	}
}

draw_set_valign(fa_top);