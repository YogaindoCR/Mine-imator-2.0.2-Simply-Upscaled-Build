function tab_frame_editor_light()
{
	context_menu_group_temp = e_context_group.LIGHT
	
	tab_control_color()
	draw_button_color("frame_editor/light/color", dx, dy, dw, tl_edit.value[e_value.LIGHT_COLOR], c_white, false, action_tl_frame_light_color)
	tab_next()
	
	if (!tab.light.has_area_light)
	{
		tab_control_dragger()
		draw_dragger("frame_editor/light/size", dx, dy, dragger_width, tl_edit.value[e_value.LIGHT_SIZE], .05, 0, no_limit, 2, .05, tab.light.tbx_size, action_tl_frame_light_size)
		tab_next()
	}
	else
	{
		axis_edit = X
		tab_control_dragger()
		draw_dragger("frame_editor/light/area_size/x", dx, dy, dragger_width, tl_edit.value[e_value.LIGHT_AREA_SIZE_X], .05, 0, no_limit, 16, .05, tab.light.tbx_area_size_x, action_tl_frame_light_area_size)
		tab_next()

		axis_edit = Z
		tab_control_dragger()
		draw_dragger("frame_editor/light/area_size/z", dx, dy, dragger_width, tl_edit.value[e_value.LIGHT_AREA_SIZE_Z], .05, 0, no_limit, 16, .05, tab.light.tbx_area_size_z, action_tl_frame_light_area_size)
		tab_next()
	}
	
	tab_control_dragger()
	draw_dragger("frame_editor/light/range", dx, dy, dragger_width, tl_edit.value[e_value.LIGHT_RANGE], tl_edit.value[e_value.LIGHT_RANGE] / 100, 0, no_limit, 250, 0, tab.light.tbx_range, action_tl_frame_light_range)
	tab_next()
	
	if (!tl_edit.realistic_falloff)
	{
		tab_control_meter()
		draw_meter("frame_editor/light/fade_size", dx, dy, dw, floor(tl_edit.value[e_value.LIGHT_FADE_SIZE] * 100), 0, 100, 50, 1, tab.light.tbx_fade_size, action_tl_frame_light_fade_size)
		tab_next()
	}
	
	if (tab.light.has_spotlight)
	{
		tab_control_meter()
		draw_meter("frame_editor/light/spot_radius", dx, dy, dw, tl_edit.value[e_value.LIGHT_SPOT_RADIUS], 1, 150, 50, 1, tab.light.tbx_spot_radius, action_tl_frame_light_spot_radius)
		tab_next()
		
		tab_control_meter()
		draw_meter("frame_editor/light/spot_sharpness", dx, dy, dw, floor(tl_edit.value[e_value.LIGHT_SPOT_SHARPNESS] * 100), 0, 100, 50, 1, tab.light.tbx_spot_sharpness, action_tl_frame_light_spot_sharpness)
		tab_next()
	}

	tab_control_dragger()
	draw_dragger("frame_editor/light/strength", dx, dy, dragger_width, floor(tl_edit.value[e_value.LIGHT_STRENGTH] * 100), 0.1, 0, no_limit, 100, 1, tab.light.tbx_strength, action_tl_frame_light_strength)
	tab_next()

	tab_control_dragger()
	draw_dragger("frame_editor/light/volume_strength", dx, dy, dragger_width, floor(tl_edit.value[e_value.LIGHT_VOLUME_STRENGTH] * 100), 0.1, 0, no_limit, 100, 1, tab.light.tbx_volume_strength, action_tl_frame_light_volume_strength)
	tab_next()

	tab_control_dragger()
	draw_dragger("frame_editor/light/specular_strength", dx, dy, dragger_width, floor(tl_edit.value[e_value.LIGHT_SPECULAR_STRENGTH] * 100), 0.1, 0, no_limit, 100, 1, tab.light.tbx_specular_strength, action_tl_frame_light_specular_strength)
	tab_next()

	if (tab.light.has_spotlight || tab.light.has_area_light)
	{
		var texobj, tex;
		texobj = tl_edit.value[e_value.TEXTURE_OBJ]
		tex = null
		if (texobj != null)
		{
			content_text = texobj.display_name
			tex = texobj.texture
		}
		else
			content_text = text_get("list/none")
		if (texobj = null)
			content_text = text_get("list/default", content_text)

		tab_control_menu(ui_large_height)
		draw_button_menu("frame_editor/light/gobo/texture", e_menu.LIST, dx, dy, dw, ui_large_height, texobj, content_text, action_tl_frame_texture_obj, false, tex)
		tab_next()

		if (texobj != null)
		{
			axis_edit = X
			textfield_group_add("frame_editor/light/gobo/offset/x", tl_edit.value[e_value.LIGHT_SPOT_GOBO_H_OFFSET], 0, action_tl_frame_light_spot_gobo_offset, axis_edit, tab.light.tbx_spot_gobo_offset, null, 0.1, -no_limit, no_limit)
			axis_edit = Y
			textfield_group_add("frame_editor/light/gobo/offset/y", tl_edit.value[e_value.LIGHT_SPOT_GOBO_V_OFFSET], 0, action_tl_frame_light_spot_gobo_offset, axis_edit, tab.light.tbx_spot_gobo_offset, null, 0.1, -no_limit, no_limit)
			tab_control_textfield_group(true)
			draw_textfield_group("frame_editor/light/gobo/offset", dx, dy, dw, null, null, null, snap_min, true, 1, 3)
			tab_next()

			axis_edit = X
			textfield_group_add("frame_editor/light/gobo/repeat/x", tl_edit.value[e_value.LIGHT_SPOT_GOBO_H_REPEAT], 1, action_tl_frame_light_spot_gobo_repeat, axis_edit, tab.light.tbx_spot_gobo_repeat, null, 0.1, 0, no_limit)
			axis_edit = Y
			textfield_group_add("frame_editor/light/gobo/repeat/y", tl_edit.value[e_value.LIGHT_SPOT_GOBO_V_REPEAT], 1, action_tl_frame_light_spot_gobo_repeat, axis_edit, tab.light.tbx_spot_gobo_repeat, null, 0.1, 0, no_limit)
			tab_control_textfield_group(true)
			draw_textfield_group("frame_editor/light/gobo/repeat", dx, dy, dw, null, null, null, snap_min, true, 1, 3)
			tab_next()
		}
	}
	
	context_menu_group_temp = null
}
