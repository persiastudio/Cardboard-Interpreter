FLID = id;
phase = 0.0;
i = 0;
bmt_layer = array_create(150);

// ===== VARIÁVEIS DO DESKTOP (antes no obj_basement_grid) =====
grid_columns = 0;
grid_rows = 0;
cell_spacing_x = 0;
icons_list = ds_list_create();
selected_icons = ds_list_create();
last_page = 0;

// Rubber band
rubber_band_active = false;
rubber_band_start_x = 0;
rubber_band_start_y = 0;
rubber_band_end_x = 0;
rubber_band_end_y = 0;
rbb_calc_x = 0;
rbb_calc_y = 0;

// Drag & drop
dragging_icon = noone;
drag_offset_x = 0;
drag_offset_y = 0;
drag_start_x = 0;
drag_start_y = 0;
drag_threshold = 5;
pending_click_icon = noone;
pending_click_was_selected = false;
pending_click_ctrl = false;
drag_started = false;