if (room != rm_desktop){exit;}
x = BsmLeft;
y = BsmtTop;

// ============================================================
// BLOQUEIA SE PASTA ESTIVER ABERTA
// ============================================================
if (instance_exists(obj_folder_window))
{
    rubber_band_active = false;
    rbb_calc_x = 0;
    rbb_calc_y = 0;
    exit;
}

if (!krnl_check_blocking())
&& (!ShMsCol)
&& (CurrBox == 0)
{
    // ------------------------------------------------------------
    // BOTÃO DIREITO - Menu de contexto
    // ------------------------------------------------------------
    if (mouse_check_button_pressed(mb_right))
    {
        if (instance_exists(obj_context_menu))
        {
            instance_destroy(obj_context_menu);
        }

        var right_clicked_icon = noone;

        for (var i = 0; i < ds_list_size(icons_list); i++)
        {
            var icon = icons_list[| i];

            if (icon.desktop_page == BsmPage)
            {
                if (point_in_rectangle(mouse_x, mouse_y, icon.x, icon.y, icon.x + 68, icon.y + 68))
                {
                    right_clicked_icon = icon;
                    break;
                }
            }
        }

        if (right_clicked_icon != noone)
        {
            var menu_type = "icon";

            if (object_get_name(right_clicked_icon.object_index) == "obj_app_folder")
            {
                menu_type = "folder";
            }

            instance_create_layer(mouse_x, mouse_y, BmLayer[148], obj_context_menu,
            {
                menu_type: menu_type,
                target_icon: right_clicked_icon
            });
        }
        else
        {
            instance_create_layer(mouse_x, mouse_y, BmLayer[148], obj_context_menu,
            {
                menu_type: "desktop",
                target_icon: noone
            });
        }
    }

    // ------------------------------------------------------------
    // MOUSE PRESSED
    // ------------------------------------------------------------
    if (mouse_check_button_pressed(mb_left))
    {
        var clicked_icon = noone;

        for (var i = 0; i < ds_list_size(icons_list); i++)
        {
            var icon = icons_list[| i];

            if (icon.desktop_page == BsmPage)
            {
                if point_in_rectangle(mouse_x, mouse_y, icon.x, icon.y, icon.x + 68, icon.y + 68)
                {
                    clicked_icon = icon;
                    break;
                }
            }
        }

        if (clicked_icon != noone)
        {
            pending_click_icon = clicked_icon;
            pending_click_ctrl = keyboard_check(vk_control);
            pending_click_was_selected = (ds_list_find_index(selected_icons, clicked_icon) != -1);

            if (pending_click_ctrl)
            {
                if (!pending_click_was_selected)
                {
                    ds_list_add(selected_icons, clicked_icon);
                    pending_click_was_selected = true;
                }
            }

            drag_start_x = mouse_x;
            drag_start_y = mouse_y;

            dragging_icon = clicked_icon;
            drag_offset_x = mouse_x - clicked_icon.x;
            drag_offset_y = mouse_y - clicked_icon.y;

            drag_started = false;
        }
        else
        {
            rubber_band_active = true;
            rubber_band_start_x = mouse_x;
            rubber_band_start_y = mouse_y;
            rubber_band_end_x = mouse_x;
            rubber_band_end_y = mouse_y;
            rbb_calc_x = mouse_x - rubber_band_start_x + 1;
            rbb_calc_y = mouse_y - rubber_band_start_y + 1;

            basement_clear_selection();

            pending_click_icon = noone;
            pending_click_was_selected = false;
            pending_click_ctrl = false;

            dragging_icon = noone;
            drag_started = false;
        }
    }

    // ------------------------------------------------------------
    // DRAG HOLD
    // ------------------------------------------------------------
    if (mouse_check_button(mb_left) && dragging_icon != noone)
    {
        var dist = point_distance(drag_start_x, drag_start_y, mouse_x, mouse_y);

        if (dist > drag_threshold)
        {
            if (!drag_started)
            {
                drag_started = true;

                if (!pending_click_ctrl && pending_click_icon != noone)
                {
                    if (ds_list_find_index(selected_icons, pending_click_icon) == -1)
                    {
                        basement_clear_selection();
                        ds_list_add(selected_icons, pending_click_icon);
                    }
                }

                if (ds_list_size(selected_icons) > 1)
                {
                    for (var j = 0; j < ds_list_size(selected_icons); j++)
                    {
                        var ic = selected_icons[| j];
                        ic.is_being_dragged = true;

                        if (ic != dragging_icon)
                        {
                            ic.drag_rel_x = ic.x - dragging_icon.x;
                            ic.drag_rel_y = ic.y - dragging_icon.y;
                        }
                    }
                }
                else
                {
                    dragging_icon.is_being_dragged = true;
                }
            }

            if (ds_list_size(selected_icons) > 1)
            {
                for (var k = 0; k < ds_list_size(selected_icons); k++)
                {
                    var icon2 = selected_icons[| k];
                    icon2.is_being_dragged = true;

                    if (icon2 == dragging_icon)
                    {
                        icon2.x = mouse_x - drag_offset_x;
                        icon2.y = mouse_y - drag_offset_y;
                    }
                    else
                    {
                        icon2.x = (mouse_x - drag_offset_x) + icon2.drag_rel_x;
                        icon2.y = (mouse_y - drag_offset_y) + icon2.drag_rel_y;
                    }
                }
            }
            else
            {
                dragging_icon.is_being_dragged = true;
                dragging_icon.x = mouse_x - drag_offset_x;
                dragging_icon.y = mouse_y - drag_offset_y;
            }
        }
    }

    // ------------------------------------------------------------
    // RUBBER BAND
    // ------------------------------------------------------------
    if (rubber_band_active)
    {
        rubber_band_end_x = mouse_x;
        rubber_band_end_y = mouse_y;
        rbb_calc_x = mouse_x - rubber_band_start_x + 1;
        rbb_calc_y = mouse_y - rubber_band_start_y + 1;

        basement_clear_selection();

        for (var i2 = 0; i2 < ds_list_size(icons_list); i2++)
        {
            var icon3 = icons_list[| i2];

            if (icon3.desktop_page == BsmPage)
            {
                if (basement_check_icon_rubber_band_collision(icon3))
                {
                    ds_list_add(selected_icons, icon3);
                }
            }
        }
    }
    else
    {
        rbb_calc_x = 0;
        rbb_calc_y = 0;
    }

    // ------------------------------------------------------------
    // MOUSE RELEASED
    // ------------------------------------------------------------
    if (mouse_check_button_released(mb_left))
    {
        rubber_band_active = false;

        if (!drag_started)
        {
            if (pending_click_icon != noone)
            {
                if (!pending_click_ctrl)
                {
                    if (ds_list_find_index(selected_icons, pending_click_icon) == -1)
                    {
                        basement_clear_selection();
                        ds_list_add(selected_icons, pending_click_icon);
                    }
                }
            }

            dragging_icon = noone;
        }
        else
        {
            if (dragging_icon != noone && dragging_icon.is_being_dragged)
            {
                if (ds_list_size(selected_icons) > 1)
                {
                    var dropped_on_folder_multi = noone;

                    with (obj_app_folder)
                    {
                        if (desktop_page == BsmPage)
                        {
                            var drag_center_x = other.dragging_icon.x + 32;
                            var drag_center_y = other.dragging_icon.y + 32;

                            if (point_in_rectangle(drag_center_x, drag_center_y, x, y, x + 68, y + 68))
                            {
                                dropped_on_folder_multi = id;
                                break;
                            }
                        }
                    }

                    if (dropped_on_folder_multi != noone)
                    {
                        for (var q = 0; q < ds_list_size(selected_icons); q++)
                        {
                            var icon_to_add = selected_icons[| q];

                            if (icon_to_add.object_index == obj_app_icon)
                            {
                                folder_add_icon(dropped_on_folder_multi, icon_to_add.app_id);

                                var idx = ds_list_find_index(icons_list, icon_to_add);
                                if (idx != -1)
                                {
                                    ds_list_delete(icons_list, idx);
                                }
                                instance_destroy(icon_to_add);
                            }
                        }

                        basement_clear_selection();
                        krnl_save("basement");
                    }
                    else
                    {
                        var target_cells = array_create(ds_list_size(selected_icons), -1);
                        var used_cells = ds_map_create();

                        for (var n = 0; n < ds_list_size(icons_list); n++)
                        {
                            var other_icon = icons_list[| n];
                            if (other_icon.desktop_page == BsmPage)
                            {
                                if (ds_list_find_index(selected_icons, other_icon) == -1)
                                {
                                    ds_map_add(used_cells, string(other_icon.grid_index), true);
                                }
                            }
                        }

                        for (var m = 0; m < ds_list_size(selected_icons); m++)
                        {
                            var icon4 = selected_icons[| m];
                            var nearest_cell = basement_get_nearest_cell_index(icon4.x, icon4.y);

                            if (nearest_cell != -1)
                            {
                                while (ds_map_exists(used_cells, string(nearest_cell)))
                                {
                                    nearest_cell++;
                                    if (nearest_cell >= grid_columns * grid_rows)
                                    {
                                        nearest_cell = -1;
                                        break;
                                    }
                                }

                                if (nearest_cell != -1)
                                {
                                    target_cells[m] = nearest_cell;
                                    ds_map_add(used_cells, string(nearest_cell), true);
                                }
                            }

                            icon4.is_being_dragged = false;

                            if (variable_instance_exists(icon4, "drag_rel_x"))
                            {
                                icon4.drag_rel_x = undefined;
                                icon4.drag_rel_y = undefined;
                            }
                        }

                        for (var p = 0; p < ds_list_size(selected_icons); p++)
                        {
                            var icon5 = selected_icons[| p];
                            if (target_cells[p] != -1)
							{
							    icon5.grid_index = target_cells[p];

							    // FORÇA atualização de posição
							    icon5.target_x = undefined;
							    icon5.target_y = undefined;
							}
                        }

                        ds_map_destroy(used_cells);
                        basement_update_icon_positions();
                        krnl_save("basement");
                    }
                }
                else
                {
                    var nearest_cell2 = basement_get_nearest_cell_index(dragging_icon.x, dragging_icon.y);
                    var dropped_on_folder = noone;

                    with (obj_app_folder)
                    {
                        if (id != other.dragging_icon)
                        {
                            if (desktop_page == BsmPage)
                            {
                                var drag_center_x = other.dragging_icon.x + 32;
                                var drag_center_y = other.dragging_icon.y + 32;

                                if (point_in_rectangle(drag_center_x, drag_center_y, x, y, x + 68, y + 68))
                                {
                                    dropped_on_folder = id;
                                    break;
                                }
                            }
                        }
                    }

                    if (dropped_on_folder != noone && dragging_icon.object_index == obj_app_icon)
                    {
                        folder_add_icon(dropped_on_folder, dragging_icon.app_id);

                        var idx = ds_list_find_index(icons_list, dragging_icon);
                        if (idx != -1)
                        {
                            ds_list_delete(icons_list, idx);
                        }
                        instance_destroy(dragging_icon);

                        krnl_save("basement");
                    }
                    else if (nearest_cell2 != -1)
                    {
                        basement_move_icon_to_cell(dragging_icon, nearest_cell2);
                    }

                    if (instance_exists(dragging_icon))
                    {
                        dragging_icon.is_being_dragged = false;
                    }
                    basement_update_icon_positions();
                }
            }

            dragging_icon = noone;
        }

        pending_click_icon = noone;
        pending_click_was_selected = false;
        pending_click_ctrl = false;
        drag_started = false;
    }

    // Detecta mudança de página
    if (BsmPage != last_page)
    {
        last_page = BsmPage;
        basement_update_icon_positions();
    }
}
else
{
    rubber_band_active = false;
}