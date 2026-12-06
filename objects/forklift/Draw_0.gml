///@desc Desktop draw — só executa na sala do desktop
if (room != rm_desktop) exit;

if (rubber_band_active)
{
    draw_set_alpha(0.3);
    draw_set_color(c_blue);
    draw_rectangle(rubber_band_start_x, rubber_band_start_y, mouse_x, mouse_y, false);
    draw_set_alpha(1);
    draw_rectangle_colour(rubber_band_start_x, rubber_band_start_y, mouse_x, mouse_y, Primary, Primary, Primary, Primary, true);

    draw_set_font(fnt_carlito_11b);
    draw_set_color(TextCol);

    if (rubber_band_end_x >= 0)
        draw_text(rubber_band_start_x - 2, rubber_band_start_y - 16, string(rbb_calc_x));
    else
        draw_text(rubber_band_start_x - 30, rubber_band_start_y - 2, string(rbb_calc_x));

    if (rubber_band_end_y >= 0)
        draw_text_transformed(rubber_band_start_x - 16, rubber_band_start_y + 25, string(rbb_calc_y), 1, 1, 90);
    else
        draw_text_transformed(rubber_band_start_x - 1, rubber_band_start_y + 2, string(rbb_calc_y), 1, 1, 90);
}

/*/ Desenha indicadores de células (debug - descomente para testar)
for (var i = 0; i < grid_columns * grid_rows; i++) 
{
    var pos = basement_get_icon_position(i);
    draw_set_color(c_red);
    var cx = round(pos.cell_x);
	var cy = round(pos.cell_y);
	draw_rectangle(cx, cy, cx + BCelWid + 1, cy + BCelHgt + 1, true);
}