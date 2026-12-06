///@desc Basement - Cria as layers

/*				Box IDs
	  0			—	Wallpapers
	  1			—	Patterns
	  2			—	Basement (desktop)
	  3 -  14	—	Box 1  [Layer 1-12]
	 15 -  26	—	Box 2  [Layer 1-12]
	 27 -  38	—	Box 3  [Layer 1-12]
	 39 -  50	—	Box 4  [Layer 1-12]
	 51 -  62	—	Box 5  [Layer 1-12]
	 63 -  74	—	Box 6  [Layer 1-12]
	 75 -  86	—	Box 7  [Layer 1-12]
	 87 -  98	—	Box 8  [Layer 1-12]
	 99 - 110	—	Box 9  [Layer 1-12]
	111 - 122	—	Box 10 [Layer 1-12]
	123 - 134	—	Box 11 [Layer 1-12]
	135 - 146	—	Box 12 [Layer 1-12]
	147			—	UI - Interface
	148			—	UI - Widgets
	149			—	UI - Warnings
	150			—	UI - Mouse 
											*/

switch(i)
{
	case 0: // Background
		BmLayer[i] = layer_create(200, "BG");
		layer_set_visible(BmLayer[i], true);
		phase = 1.1;
		event_user(3);
	break;

	case 1: // Patterns
		BmLayer[i] = layer_create(100, "PAT");
		layer_set_visible(BmLayer[i], true);
		phase = 1.2;
		event_user(3);
	break;

	case 2: // Basement
		BmLayer[i] = layer_create(0, "Basement");
		layer_set_visible(BmLayer[i], true);
		phase = 1.3;
		event_user(3);
	break;

	case 3: // Boxes
	{
		for(j = 1; j <= 12; j++)
		{
			for(k = 1; k <= 12; k++)
			{
				var L_Dep = -(j * 100) + -(k - 1);
				var L_Nam = "Box " + string(j) + "-L" + string(k);
				var L_Ind = 3 + ((j - 1) * 12) + (k - 1);
				BmLayer[L_Ind] = layer_create(L_Dep, L_Nam);
				layer_set_visible(BmLayer[L_Ind], false);
			}
		}
		phase = 1.4; event_user(3);
	} break;

	case 4: // UI - Interface
	{
		BmLayer[147] = layer_create(-8000, "UI-IF");
		layer_set_visible(BmLayer[147], true);
		phase = 1.5; event_user(3);
	} break;

	case 5: // UI - Widgets + Warnings/Popups
	{
		BmLayer[148] = layer_create(-9000, "UI-WN");
		layer_set_visible(BmLayer[148], true);

		BmLayer[149] = layer_create(-9500, "UI-WG");
		layer_set_visible(BmLayer[148], true);
		phase = 1.6; event_user(3);
	} break;

	case 6: // UI - Mouse
	{
		BmLayer[150] = layer_create(-9999, "UI-MS");
		layer_set_visible(BmLayer[149], true);
		phase = 1.7; event_user(3);
	} break;
}