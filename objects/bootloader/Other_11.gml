/// @desc Prefetch textures
seq = 1;

// 1. Definição dos Arrays de Textura
f[ 0] = texturegroup_get_textures("Default"			  );
f[ 1] = texturegroup_get_textures("ui_fonts"		  );
f[ 2] = texturegroup_get_textures("ui_buttons"		  );
f[ 3] = texturegroup_get_textures("colorpicker"		  );
f[ 4] = texturegroup_get_textures("ui_general"		  );
f[ 5] = texturegroup_get_textures("ui_boxes"		  );
f[ 6] = texturegroup_get_textures("app_icons"		  );
f[ 7] = texturegroup_get_textures("ui_wallpapers"	  );
f[ 8] = texturegroup_get_textures("ui_icons"		  );
f[ 9] = texturegroup_get_textures("ui_patterns"		  );

for (var i = 0; i < array_length(f); i += 1)
{
    for (var j = 0; j < array_length(f[i]); j += 1)
    {
        var _tex_id = f[i][j];
        if (texture_is_ready(_tex_id))
        {
            texture_prefetch(_tex_id);
        }
    }
}

event_user(2);