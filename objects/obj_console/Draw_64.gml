var yy = 16;
/*
for (var i = 0; i < 32; i++)
{
    var ref = DbgCont[i];

    if (ref.toggle == 1)
    {
        var expr = ref.value_content;
        var out = "";

        if (expr != "")
        {
            out = execute_string(expr);
        }
		
		draw_set_font(fnt_carlito_12);
        draw_set_color(ref.custom_color);
        draw_text(x + 16, yy, ref.value_name + string(out));
        yy += 22;
    }
}