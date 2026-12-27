function tab_frame_editor_material()
{
	// Texture
	tab_frame_editor_texture()
	
	// Opacity
	tab_control_meter()
	draw_meter("frame_editor/opacity", dx, dy, dw, round(tl_edit.value[e_value.ALPHA] * 100), 0, 100, 100, 1, tab.material.tbx_alpha, action_tl_frame_alpha, "frame_editor/opacity_tip")
	tab_next()
	
	// Emissive
	if (tl_edit.value_type[e_value_type.MATERIAL_SURFACE])
	{
		tab_control_dragger()
		draw_dragger("frame_editor/emissive", dx, dy, dragger_width, round(tl_edit.value[e_value.EMISSIVE] * 100), .1, 0, no_limit, 0, 1, tab.material.tbx_emissive, action_tl_frame_emissive, null, true, false, "frame_editor/emissive_tip")
		tab_next()
	}

	// Color properties
	if (tl_edit.value_type[e_value_type.MATERIAL_COLOR])
		tab_frame_editor_color(tab.material.tbx_mix_percent)

	// Volumetric fog
	var volumetricFogEnabled = (tl_edit.volumetric_fog_override != null ? tl_edit.volumetric_fog_override : tl_edit.value[e_value.FOG_VOLUME_ENABLED]);
	if (volumetricFogEnabled)
	{
		var fogScaleModeDisplayName = "bounds";
		if (tl_edit.value[e_value.FOG_SCALE_MODE] = e_fog_scale_mode.TEXTURE)
			fogScaleModeDisplayName = "texture";
		tab_control_menu()
		draw_button_menu("frame_editor/fog_scale_mode", e_menu.LIST, dx, dy, dw, ui_small_height, tl_edit.value[e_value.FOG_SCALE_MODE], text_get("frame_editor/fog_scale_mode/" + fogScaleModeDisplayName), action_tl_frame_fog_scale_mode)
		tab_next()
		var phaseModelDisplayName = "power_lobe";
		if (tl_edit.value[e_value.FOG_PHASE_MODEL] = e_fog_phase_model.DUAL_HG)
			phaseModelDisplayName = "dual_hg";
		tab_control_menu()
		draw_button_menu("frame_editor/fog_phase_model", e_menu.LIST, dx, dy, dw, ui_small_height, tl_edit.value[e_value.FOG_PHASE_MODEL], text_get("frame_editor/fog_phase_model/" + phaseModelDisplayName), action_tl_frame_fog_phase_model)
		tab_next()

		tab_control_switch()
		draw_button_collapse("frame_editor/fog_volume", collapse_map[?"frame_editor/fog_volume"], null, true, "frame_editor/fog_volume")
		tab_next()
		if (collapse_map[?"frame_editor/fog_volume"])
		{
			tab_collapse_start()

			tab_control_color()
			draw_button_color("frame_editor/fog_volume/color", dx, dy, dw, tl_edit.value[e_value.FOG_VOLUME_COLOR], c_white, false, action_tl_frame_fog_volume_color)
			tab_next()

			tab_control_color()
			draw_button_color("frame_editor/fog_volume/extinction_color", dx, dy, dw, tl_edit.value[e_value.FOG_VOLUME_EXTINCTION_COLOR], c_white, false, action_tl_frame_fog_volume_extinction_color)
			tab_next()

			tab_control_dragger()
			draw_dragger("frame_editor/fog_volume/scattering", dx, dy, dragger_width, round(tl_edit.value[e_value.FOG_VOLUME_SCATTERING] * 100), .1, 0, 1000, 100, 1, tab.material.tbx_fog_volume_scattering, action_tl_frame_fog_volume_scattering)
			tab_next()

			tab_control_dragger()
			draw_dragger("frame_editor/fog_volume/absorption", dx, dy, dragger_width, round(tl_edit.value[e_value.FOG_VOLUME_ABSORPTION] * 100), .1, 0, 1000, 0, 1, tab.material.tbx_fog_volume_absorption, action_tl_frame_fog_volume_absorption)
			tab_next()

			tab_control_dragger()
			draw_dragger("frame_editor/fog_volume/anisotropy", dx, dy, dragger_width, round(tl_edit.value[e_value.FOG_VOLUME_ANISOTROPY] * 100), .1, -95, 95, 0, 1, tab.material.tbx_fog_volume_anisotropy, action_tl_frame_fog_volume_anisotropy)
			tab_next()

			tab_control_dragger()
			draw_dragger("frame_editor/fog_volume/density", dx, dy, dragger_width, round(tl_edit.value[e_value.FOG_VOLUME_DENSITY] * 100), .1, 0, 1000, 10, 1, tab.material.tbx_volumetric_fog_density, action_tl_frame_fog_volume_density)
			tab_next()

			tab_control_dragger()
			draw_dragger("frame_editor/fog_volume/edge", dx, dy, dragger_width, round(tl_edit.value[e_value.FOG_VOLUME_EDGE] * 100), .1, 0, 500, 0, 1, tab.material.tbx_volumetric_fog_edge, action_tl_frame_fog_volume_edge)
			tab_next()

			tab_collapse_end()
		}

		tab_control_menu()
		draw_button_menu("frame_editor/modifier_add_fog", e_menu.LIST, dx, dy, dw, ui_small_height, null, "+", action_tl_modifier_add)
		tab_next()
		tab_control_menu()
		draw_button_menu("frame_editor/modifier_list_fog", e_menu.LIST, dx, dy, dw, ui_small_height, null, text_get("frame_editor/modifier_list_fog"), action_tl_select_single)
		tab_next()
	}

	if (false)
	{
		var fogScaleModeName = "bounds";
		if (tl_edit.value[e_value.FOG_SCALE_MODE] = e_fog_scale_mode.TEXTURE)
			fogScaleModeName = "texture";
		tab_control_menu()
		draw_button_menu("frame_editor/fog_scale_mode", e_menu.LIST, dx, dy, dw, ui_small_height, tl_edit.value[e_value.FOG_SCALE_MODE], text_get("frame_editor/fog_scale_mode/" + fogScaleModeName), action_tl_frame_fog_scale_mode)
		tab_next()
		var phaseModelName = "power_lobe";
		if (tl_edit.value[e_value.FOG_PHASE_MODEL] = e_fog_phase_model.DUAL_HG)
			phaseModelName = "dual_hg";
		tab_control_menu()
		draw_button_menu("frame_editor/fog_phase_model", e_menu.LIST, dx, dy, dw, ui_small_height, tl_edit.value[e_value.FOG_PHASE_MODEL], text_get("frame_editor/fog_phase_model/" + phaseModelName), action_tl_frame_fog_phase_model)
		tab_next()

		tab_control_switch()
		draw_button_collapse("frame_editor/fog_volume", collapse_map[?"frame_editor/fog_volume"], null, true, "frame_editor/fog_volume")
		tab_next()
		if (collapse_map[?"frame_editor/fog_volume"])
		{
			tab_collapse_start()

			var colorRampEnabled = tl_edit.value[e_value.FOG_COLOR_RAMP_ENABLED];
			var colorSourceLabel = text_get("frame_editor/fog_color_source");
			tab_control(label_height + 8 + ui_small_height)
			draw_label(colorSourceLabel, dx, dy + (label_height / 2), fa_left, fa_middle, c_text_secondary, a_text_secondary, font_label)
			draw_help_circle("frame_editor/fog_color_source/tip", dx + string_width(colorSourceLabel) + 4, dy + (label_height / 2) - 10, false)

			var colorSourceY = dy + label_height + 8;
			var colorSourceFirstWidth = floor(dw / 2);
			for (var colorSourceIndex = 0; colorSourceIndex < 2; colorSourceIndex++)
			{
				var colorSourceGradient = (colorSourceIndex = 1);
				var colorSourceSelected = (colorSourceGradient = colorRampEnabled);
				var colorSourceX = dx + ((colorSourceIndex = 1) ? colorSourceFirstWidth : 0);
				var colorSourceWidth = (colorSourceIndex = 1) ? dw - colorSourceFirstWidth : colorSourceFirstWidth;
				var colorSourceText = text_get(colorSourceGradient ? "frame_editor/fog_color_source/gradient" : "frame_editor/fog_color_source/color");
				var colorSourceName = colorSourceGradient ? "frame_editor/fog_color_source/gradient" : "frame_editor/fog_color_source/color";
				var colorSourceMouseOn = app_mouse_box(colorSourceX, colorSourceY, colorSourceWidth, ui_small_height) && content_mouseon;
				var colorSourceMouseClick = colorSourceMouseOn && mouse_left;
				microani_set(colorSourceName, null, colorSourceMouseOn, colorSourceMouseClick, colorSourceSelected)
				var colorSourceFocus = max(microani_arr[e_microani.ACTIVE], microani_arr[e_microani.PRESS]);
				draw_box(colorSourceX, colorSourceY, colorSourceWidth, ui_small_height, false, c_input_background, 1)
				draw_box(colorSourceX, colorSourceY, colorSourceWidth, ui_small_height, false, c_accent_overlay, a_accent_overlay * colorSourceFocus)
				draw_outline(colorSourceX, colorSourceY, colorSourceWidth, ui_small_height, 1, merge_color(c_border, c_accent, colorSourceFocus), lerp(a_border, a_accent, colorSourceFocus), true)
				draw_box_hover(colorSourceX, colorSourceY, colorSourceWidth, ui_small_height, microani_arr[e_microani.PRESS])
				var colorSourceTextColor = merge_color(c_text_secondary, c_text_main, microani_arr[e_microani.HOVER]);
				colorSourceTextColor = merge_color(colorSourceTextColor, c_accent, colorSourceSelected);
				draw_label(colorSourceText, colorSourceX + colorSourceWidth / 2, colorSourceY + ui_small_height / 2, fa_center, fa_middle, colorSourceTextColor, a_text_main, font_button)
				microani_update(colorSourceMouseOn, colorSourceMouseClick, colorSourceSelected)
				if (colorSourceMouseOn && mouse_left_released && !colorSourceSelected)
					action_tl_frame_fog_color_ramp_enabled(colorSourceGradient)
			}
			tab_next()

			if (!colorRampEnabled)
			{
				tab_control_color()
				draw_button_color("frame_editor/fog_volume/color", dx, dy, dw, tl_edit.value[e_value.FOG_VOLUME_COLOR], c_white, false, action_tl_frame_fog_volume_color)
				tab_next()
			}
			else
			{
				tab_frame_editor_fog_ramp("frame_editor/fog_color_ramp", e_value.FOG_COLOR_RAMP, "frame_editor/fog_color_ramp/ramp", "frame_editor/fog_color_ramp/ramp_tip", tl_edit.value[e_value.FOG_COLOR_RAMP], 0, tl_edit.value[e_value.FOG_VOLUME_COLOR], 1, tl_edit.value[e_value.FOG_VOLUME_COLOR], tl_edit.value[e_value.FOG_COLOR_RAMP_INTERPOLATION])
				var colorRampInterpolationName = "linear";
				if (tl_edit.value[e_value.FOG_COLOR_RAMP_INTERPOLATION] = e_fog_interpolation.SMOOTH)
					colorRampInterpolationName = "smooth";
				else if (tl_edit.value[e_value.FOG_COLOR_RAMP_INTERPOLATION] = e_fog_interpolation.INSTANT)
					colorRampInterpolationName = "instant";
				tab_control_menu()
				draw_button_menu("frame_editor/fog_color_ramp/interpolation", e_menu.LIST, dx, dy, dw, ui_small_height, tl_edit.value[e_value.FOG_COLOR_RAMP_INTERPOLATION], text_get("frame_editor/fog_interpolation/" + colorRampInterpolationName), action_tl_frame_fog_color_ramp_interpolation)
				tab_next()
				draw_label(text_get("frame_editor/fog_color_ramp/direction"), dx, dy + 12, fa_left, fa_middle, c_text_secondary, a_text_secondary, font_label)
				dy += 26
				var colorRampSnap = (dragger_snap ? setting_snap_size_position : snap_min)
				textfield_group_add("frame_editor/fog_color_ramp/direction/x", tl_edit.value[e_value.FOG_COLOR_RAMP_DIRECTION_X], 1, action_tl_frame_fog_color_ramp_direction_x, X, tab.material.tbx_fog_color_ramp_direction[X])
				if (setting_z_is_up)
				{
					textfield_group_add("frame_editor/fog_color_ramp/direction/y", tl_edit.value[e_value.FOG_COLOR_RAMP_DIRECTION_Y], 0, action_tl_frame_fog_color_ramp_direction_y, Y, tab.material.tbx_fog_color_ramp_direction[Y])
					textfield_group_add("frame_editor/fog_color_ramp/direction/z", tl_edit.value[e_value.FOG_COLOR_RAMP_DIRECTION_Z], 0, action_tl_frame_fog_color_ramp_direction_z, Z, tab.material.tbx_fog_color_ramp_direction[Z])
				}
				else
				{
					textfield_group_add("frame_editor/fog_color_ramp/direction/y", tl_edit.value[e_value.FOG_COLOR_RAMP_DIRECTION_Z], 0, action_tl_frame_fog_color_ramp_direction_z, Y, tab.material.tbx_fog_color_ramp_direction[Y])
					textfield_group_add("frame_editor/fog_color_ramp/direction/z", tl_edit.value[e_value.FOG_COLOR_RAMP_DIRECTION_Y], 0, action_tl_frame_fog_color_ramp_direction_y, Z, tab.material.tbx_fog_color_ramp_direction[Z])
				}
				tab_control_textfield_group()
				draw_textfield_group("frame_editor/fog_color_ramp/direction", dx, dy, dw, null, -no_limit, no_limit, colorRampSnap, false, true, 1)
				tab_next()
			}

			tab_control_color()
			draw_button_color("frame_editor/fog_volume/extinction_color", dx, dy, dw, tl_edit.value[e_value.FOG_VOLUME_EXTINCTION_COLOR], c_white, false, action_tl_frame_fog_volume_extinction_color)
			tab_next()

			tab_control_dragger()
			draw_dragger("frame_editor/fog_volume/scattering", dx, dy, dragger_width, round(tl_edit.value[e_value.FOG_VOLUME_SCATTERING] * 100), .1, 0, 1000, 100, 1, tab.material.tbx_fog_volume_scattering, action_tl_frame_fog_volume_scattering)
			tab_next()

			tab_control_dragger()
			draw_dragger("frame_editor/fog_volume/absorption", dx, dy, dragger_width, round(tl_edit.value[e_value.FOG_VOLUME_ABSORPTION] * 100), .1, 0, 1000, 0, 1, tab.material.tbx_fog_volume_absorption, action_tl_frame_fog_volume_absorption)
			tab_next()

			tab_control_dragger()
			draw_dragger("frame_editor/fog_volume/anisotropy", dx, dy, dragger_width, round(tl_edit.value[e_value.FOG_VOLUME_ANISOTROPY] * 100), .1, -95, 95, 0, 1, tab.material.tbx_fog_volume_anisotropy, action_tl_frame_fog_volume_anisotropy)
			tab_next()

			tab_control_dragger()
			draw_dragger("frame_editor/fog_volume/density", dx, dy, dragger_width, round(tl_edit.value[e_value.FOG_VOLUME_DENSITY] * 100), .1, 0, 1000, 10, 1, tab.material.tbx_volumetric_fog_density, action_tl_frame_fog_volume_density)
			tab_next()

			if (false)
			{
			var rampStacked = !app.panel_compact && tab_columns_count > 1
			var rampLabel = text_get("frame_editor/fog_ramp/density")
			var rampLow = tl_edit.value[e_value.FOG_RAMP_LOW]
			var rampHigh = tl_edit.value[e_value.FOG_RAMP_HIGH]
			var rampLowPosition = tl_edit.value[e_value.FOG_RAMP_LOW_POSITION]
			var rampHighPosition = tl_edit.value[e_value.FOG_RAMP_HIGH_POSITION]
			var rampX, rampW, rampY, rampBarX, rampBarW, rampBarH, rampMarkerSize, rampMarkerY
			var labelWidth, rampColor, rampAlpha

			tab_control(ui_small_height + 12 + ((label_height + 8) * rampStacked))
			rampX = rampStacked ? dx : dx + floor(dw / 2)
			rampW = rampStacked ? dw : dw - floor(dw / 2)
			labelWidth = max((rampStacked ? dw : rampX - dx) - 28, 0)
			rampLabel = string_limit(rampLabel, labelWidth)
			rampY = dy + (rampStacked ? label_height + 8 : 0)
			rampBarX = rampX + 4
			rampBarW = rampW - 8
			rampBarH = ui_small_height - 4
			rampMarkerSize = 10
			rampMarkerY = rampY + 2 + rampBarH - 1

			draw_set_font(font_label)
			if (rampStacked)
				draw_label(rampLabel, dx, dy, fa_left, fa_top, c_text_secondary, a_text_secondary, font_label)
			else
				draw_label(rampLabel, dx, dy + ui_small_height / 2, fa_left, fa_middle, c_text_secondary, a_text_secondary, font_label)

			if (rampStacked)
			{
				if (string_width(rampLabel) + 24 < dw)
					draw_help_circle("frame_editor/fog_ramp/density_tip", dx + string_width(rampLabel) + 4, dy + (label_height / 2) - 10, false)
			}
			else if (dx + string_width(rampLabel) + 28 < rampX)
				draw_help_circle("frame_editor/fog_ramp/density_tip", dx + string_width(rampLabel) + 4, dy + (ui_small_height / 2) - 10, false)

			// Draw density gradient
			var rampLowCenter = rampBarX + round(rampLowPosition * (rampBarW - 1))
			var rampHighCenter = rampBarX + round(rampHighPosition * (rampBarW - 1))
			draw_box(rampBarX, rampY + 2, rampBarW, rampBarH, false, c_level_top, 1)
			draw_box(rampBarX + 1, rampY + 3, max(0, rampLowCenter - rampBarX), rampBarH - 2, false, rampLow, 1)
			draw_box(rampHighCenter, rampY + 3, max(0, rampBarX + rampBarW - rampHighCenter - 1), rampBarH - 2, false, rampHigh, 1)
			draw_primitive_begin(pr_trianglestrip)
			draw_vertex_color(rampLowCenter, rampY + 3, rampLow, draw_get_alpha())
			draw_vertex_color(rampHighCenter, rampY + 3, rampHigh, draw_get_alpha())
			draw_vertex_color(rampLowCenter, rampY + rampBarH + 1, rampLow, draw_get_alpha())
			draw_vertex_color(rampHighCenter, rampY + rampBarH + 1, rampHigh, draw_get_alpha())
			draw_primitive_end()
			draw_outline(rampBarX, rampY + 2, rampBarW, rampBarH, 1, c_border, a_border, true)

			// Low-noise color stop
			var rampLowX = rampLowCenter - floor(rampMarkerSize / 2)
			var rampLowName = "frame_editor/fog_ramp/low"
			var rampLowMouseOn = app_mouse_box(rampLowX, rampMarkerY, rampMarkerSize, rampMarkerSize) && content_mouseon
			var rampLowMouseClick = rampLowMouseOn && mouse_left
			var rampLowActive = settings_menu_name = "colorpicker" && colorpicker.value_name = rampLowName && colorpicker.camera_effect_edit_type = camera_effect_type_edit
			if (rampLowMouseOn)
				mouse_cursor = cr_handpoint
			context_menu_area(rampLowX, rampMarkerY, rampMarkerSize, rampMarkerSize, "context_menu/value", rampLow, e_context_type.COLOR, action_tl_frame_fog_ramp_low, c_black)
			microani_set(rampLowName, action_tl_frame_fog_ramp_low, rampLowMouseOn, rampLowMouseClick, rampLowActive, false, 1, true)
			rampColor = merge_color(c_border, c_text_tertiary, microani_arr[e_microani.HOVER])
			rampColor = merge_color(rampColor, c_accent, microani_arr[e_microani.ACTIVE])
			rampAlpha = lerp(a_border, a_text_tertiary, microani_arr[e_microani.HOVER])
			rampAlpha = lerp(rampAlpha, a_accent, microani_arr[e_microani.ACTIVE])
			draw_box(rampLowX, rampMarkerY, rampMarkerSize, rampMarkerSize, false, c_level_top, 1)
			draw_box(rampLowX + 2, rampMarkerY + 2, rampMarkerSize - 4, rampMarkerSize - 4, false, rampLow, 1)
			draw_outline(rampLowX, rampMarkerY, rampMarkerSize, rampMarkerSize, 1, rampColor, rampAlpha, true)
			draw_box_hover(rampLowX, rampMarkerY, rampMarkerSize, rampMarkerSize, microani_arr[e_microani.PRESS])
			microani_update(rampLowMouseOn, rampLowMouseClick, rampLowActive || (rampLowMouseOn && mouse_left), false, true)

			if (rampLowMouseOn && mouse_left_pressed)
				window_focus = rampLowName + "press"
			if (window_focus = rampLowName + "press")
			{
				if (!mouse_left)
				{
					window_focus = ""
					app_mouse_clear()
					colorpicker_show(rampLowName, rampLow, c_black, action_tl_frame_fog_ramp_low, rampLowX, rampMarkerY, rampMarkerSize, rampMarkerSize)
				}
				else if (mouse_dx != 0)
				{
					dragger_drag_value = rampLowPosition
					window_busy = rampLowName + "/drag"
					window_focus = ""
				}
			}
			if (window_busy = rampLowName + "/drag")
			{
				mouse_cursor = cr_none
				dragger_drag_value += (mouse_x - mouse_click_x) / max(rampBarW, 1)
				var rampLowDragPosition = clamp(dragger_drag_value, 0, rampHighPosition - 0.01)
				dragger_drag_value = rampLowDragPosition
				action_tl_frame_fog_ramp_low_position(rampLowDragPosition, false)
				window_mouse_set(mouse_click_x, mouse_click_y)
				if (!mouse_left)
				{
					window_busy = ""
					app_mouse_clear()
				}
			}

			// High-noise color stop
			var rampHighX = rampHighCenter - floor(rampMarkerSize / 2)
			var rampHighName = "frame_editor/fog_ramp/high"
			var rampHighMouseOn = app_mouse_box(rampHighX, rampMarkerY, rampMarkerSize, rampMarkerSize) && content_mouseon
			var rampHighMouseClick = rampHighMouseOn && mouse_left
			var rampHighActive = settings_menu_name = "colorpicker" && colorpicker.value_name = rampHighName && colorpicker.camera_effect_edit_type = camera_effect_type_edit
			if (rampHighMouseOn)
				mouse_cursor = cr_handpoint
			context_menu_area(rampHighX, rampMarkerY, rampMarkerSize, rampMarkerSize, "context_menu/value", rampHigh, e_context_type.COLOR, action_tl_frame_fog_ramp_high, c_white)
			microani_set(rampHighName, action_tl_frame_fog_ramp_high, rampHighMouseOn, rampHighMouseClick, rampHighActive, false, 1, true)
			rampColor = merge_color(c_border, c_text_tertiary, microani_arr[e_microani.HOVER])
			rampColor = merge_color(rampColor, c_accent, microani_arr[e_microani.ACTIVE])
			rampAlpha = lerp(a_border, a_text_tertiary, microani_arr[e_microani.HOVER])
			rampAlpha = lerp(rampAlpha, a_accent, microani_arr[e_microani.ACTIVE])
			draw_box(rampHighX, rampMarkerY, rampMarkerSize, rampMarkerSize, false, c_level_top, 1)
			draw_box(rampHighX + 2, rampMarkerY + 2, rampMarkerSize - 4, rampMarkerSize - 4, false, rampHigh, 1)
			draw_outline(rampHighX, rampMarkerY, rampMarkerSize, rampMarkerSize, 1, rampColor, rampAlpha, true)
			draw_box_hover(rampHighX, rampMarkerY, rampMarkerSize, rampMarkerSize, microani_arr[e_microani.PRESS])
			microani_update(rampHighMouseOn, rampHighMouseClick, rampHighActive || (rampHighMouseOn && mouse_left), false, true)

			if (rampHighMouseOn && mouse_left_pressed)
				window_focus = rampHighName + "press"
			if (window_focus = rampHighName + "press")
			{
				if (!mouse_left)
				{
					window_focus = ""
					app_mouse_clear()
					colorpicker_show(rampHighName, rampHigh, c_white, action_tl_frame_fog_ramp_high, rampHighX, rampMarkerY, rampMarkerSize, rampMarkerSize)
				}
				else if (mouse_dx != 0)
				{
					dragger_drag_value = rampHighPosition
					window_busy = rampHighName + "/drag"
					window_focus = ""
				}
			}
			if (window_busy = rampHighName + "/drag")
			{
				mouse_cursor = cr_none
				dragger_drag_value += (mouse_x - mouse_click_x) / max(rampBarW, 1)
				var rampHighDragPosition = clamp(dragger_drag_value, rampLowPosition + 0.01, 1)
				dragger_drag_value = rampHighDragPosition
				action_tl_frame_fog_ramp_high_position(rampHighDragPosition, false)
				window_mouse_set(mouse_click_x, mouse_click_y)
				if (!mouse_left)
				{
					window_busy = ""
					app_mouse_clear()
				}
			}
			}
			tab_frame_editor_fog_ramp("frame_editor/fog_ramp/density", e_value.FOG_DENSITY_RAMP, "frame_editor/fog_ramp/density", "frame_editor/fog_ramp/density_tip", tl_edit.value[e_value.FOG_DENSITY_RAMP], tl_edit.value[e_value.FOG_RAMP_LOW_POSITION], tl_edit.value[e_value.FOG_RAMP_LOW], tl_edit.value[e_value.FOG_RAMP_HIGH_POSITION], tl_edit.value[e_value.FOG_RAMP_HIGH], tl_edit.value[e_value.FOG_DENSITY_RAMP_INTERPOLATION])
			var densityRampInterpolationName = "linear";
			if (tl_edit.value[e_value.FOG_DENSITY_RAMP_INTERPOLATION] = e_fog_interpolation.SMOOTH)
				densityRampInterpolationName = "smooth";
			else if (tl_edit.value[e_value.FOG_DENSITY_RAMP_INTERPOLATION] = e_fog_interpolation.INSTANT)
				densityRampInterpolationName = "instant";
			tab_control_menu()
			draw_button_menu("frame_editor/fog_density_ramp/interpolation", e_menu.LIST, dx, dy, dw, ui_small_height, tl_edit.value[e_value.FOG_DENSITY_RAMP_INTERPOLATION], text_get("frame_editor/fog_interpolation/" + densityRampInterpolationName), action_tl_frame_fog_density_ramp_interpolation)
			tab_next()

			tab_control_dragger()
			draw_dragger("frame_editor/fog_volume/edge", dx, dy, dragger_width, round(tl_edit.value[e_value.FOG_VOLUME_EDGE] * 100), .1, 0, 500, 0, 1, tab.material.tbx_volumetric_fog_edge, action_tl_frame_fog_volume_edge)
			tab_next()

			// Density visibility path
			var fogDensityPath = tl_edit.value[e_value.FOG_DENSITY_PATH];
			content_text = (fogDensityPath != null && instance_exists(fogDensityPath) ? fogDensityPath.display_name : text_get("list/none"))
			tab_control_menu()
			draw_button_menu("frame_editor/fog_density_path", e_menu.LIST, dx, dy, dw, ui_small_height, fogDensityPath, content_text, action_tl_frame_fog_density_path, false, null, null, "", null, null, null, "frame_editor/fog_density_path_tip")
			tab_next()

			tab_collapse_end()
		}

		tab_control_switch()
		draw_button_collapse("frame_editor/fog_noise", collapse_map[?"frame_editor/fog_noise"], null, true, "frame_editor/fog_noise")
		tab_next()
		if (collapse_map[?"frame_editor/fog_noise"])
		{
			tab_collapse_start()

			tab_control_dragger()
			draw_dragger("frame_editor/fog_noise/strength", dx, dy, dragger_width, round(tl_edit.value[e_value.FOG_NOISE_STRENGTH] * 100), .1, 0, 100, 0, 1, tab.material.tbx_fog_noise_strength, action_tl_frame_fog_noise_strength, null, true, false, "frame_editor/fog_noise/strength_tip")
			tab_next()

			tab_control_dragger()
			draw_dragger("frame_editor/fog_noise/seed", dx, dy, dragger_width, tl_edit.value[e_value.FOG_NOISE_SEED], .5, 0, 32000, 0, 1, tab.material.tbx_fog_noise_seed, action_tl_frame_fog_noise_seed)
			tab_next()

			tab_control_dragger()
			draw_dragger("frame_editor/fog_noise/scale", dx, dy, dragger_width, tl_edit.value[e_value.FOG_NOISE_SCALE], .01, 0.0001, no_limit, 0.01, 0.001, tab.material.tbx_fog_noise_scale, action_tl_frame_fog_noise_scale, null, true, false, "frame_editor/fog_noise/scale_tip")
			tab_next()

			tab_control_dragger()
			draw_dragger("frame_editor/fog_noise/complexity", dx, dy, dragger_width, tl_edit.value[e_value.FOG_NOISE_COMPLEXITY], 1, 1, 8, 4, 1, tab.material.tbx_fog_noise_complexity, action_tl_frame_fog_noise_complexity)
			tab_next()

			tab_control_dragger()
			draw_dragger("frame_editor/fog_noise/detail", dx, dy, dragger_width, round(tl_edit.value[e_value.FOG_NOISE_DETAIL] * 100), .1, 0, 100, 50, 1, tab.material.tbx_fog_noise_detail, action_tl_frame_fog_noise_detail)
			tab_next()

			tab_control_dragger()
			draw_dragger("frame_editor/fog_noise/distortion", dx, dy, dragger_width, tl_edit.value[e_value.FOG_NOISE_DISTORTION], .01, 0, 4, 0, .01, tab.material.tbx_fog_noise_distortion, action_tl_frame_fog_noise_distortion)
			tab_next()

			tab_control_dragger()
			draw_dragger("frame_editor/fog_noise/power", dx, dy, dragger_width, tl_edit.value[e_value.FOG_NOISE_POWER], .01, .1, 4, 1, .01, tab.material.tbx_fog_noise_power, action_tl_frame_fog_noise_power)
			tab_next()

			draw_label(text_get("frame_editor/fog_noise/offset"), dx, dy + 12, fa_left, fa_middle, c_text_secondary, a_text_secondary, font_label)
			dy += 26
			var noiseOffsetSnap = (dragger_snap ? setting_snap_size_position : snap_min)
			textfield_group_add("frame_editor/fog_noise/offset/x", tl_edit.value[e_value.FOG_NOISE_OFFSET_X], 0, action_tl_frame_fog_noise_offset_x, X, tab.material.tbx_fog_noise_offset[X])
			if (setting_z_is_up)
			{
				textfield_group_add("frame_editor/fog_noise/offset/y", tl_edit.value[e_value.FOG_NOISE_OFFSET_Y], 0, action_tl_frame_fog_noise_offset_y, Y, tab.material.tbx_fog_noise_offset[Y])
				textfield_group_add("frame_editor/fog_noise/offset/z", tl_edit.value[e_value.FOG_NOISE_OFFSET_Z], 0, action_tl_frame_fog_noise_offset_z, Z, tab.material.tbx_fog_noise_offset[Z])
			}
			else
			{
				textfield_group_add("frame_editor/fog_noise/offset/y", tl_edit.value[e_value.FOG_NOISE_OFFSET_Z], 0, action_tl_frame_fog_noise_offset_z, Y, tab.material.tbx_fog_noise_offset[Y])
				textfield_group_add("frame_editor/fog_noise/offset/z", tl_edit.value[e_value.FOG_NOISE_OFFSET_Y], 0, action_tl_frame_fog_noise_offset_y, Z, tab.material.tbx_fog_noise_offset[Z])
			}
			tab_control_textfield_group()
			draw_textfield_group("frame_editor/fog_noise/offset", dx, dy, dw, null, -no_limit, no_limit, noiseOffsetSnap, false, true, 1)
			tab_next()

			tab_collapse_end()
		}

		tab_control_switch()
		draw_button_collapse("frame_editor/fog_emissive", collapse_map[?"frame_editor/fog_emissive"], null, true, "frame_editor/fog_emissive")
		tab_next()
		if (collapse_map[?"frame_editor/fog_emissive"])
		{
			tab_collapse_start()

			tab_control_color()
			draw_button_color("frame_editor/fog_emissive/color", dx, dy, dw, tl_edit.value[e_value.FOG_EMISSIVE_COLOR], c_white, false, action_tl_frame_fog_emissive_color)
			tab_next()

			tab_control_dragger()
			draw_dragger("frame_editor/fog_emissive/strength", dx, dy, dragger_width, round(tl_edit.value[e_value.FOG_EMISSIVE_STRENGTH] * 100), .1, 0, 10000, 0, 1, tab.material.tbx_fog_emissive_strength, action_tl_frame_fog_emissive_strength)
			tab_next()

			tab_control_dragger()
			draw_dragger("frame_editor/fog_emissive/threshold", dx, dy, dragger_width, round(tl_edit.value[e_value.FOG_EMISSIVE_THRESHOLD] * 100), .1, 0, 100, 50, 1, tab.material.tbx_fog_emissive_threshold, action_tl_frame_fog_emissive_threshold)
			tab_next()

			tab_control_dragger()
			draw_dragger("frame_editor/fog_emissive/softness", dx, dy, dragger_width, round(tl_edit.value[e_value.FOG_EMISSIVE_SOFTNESS] * 100), .1, 0, 100, 10, 1, tab.material.tbx_fog_emissive_softness, action_tl_frame_fog_emissive_softness)
			tab_next()

			tab_collapse_end()
		}

		tab_control_switch()
		draw_button_collapse("frame_editor/fog_wind", collapse_map[?"frame_editor/fog_wind"], action_tl_frame_fog_wind_enabled, tl_edit.value[e_value.FOG_WIND_ENABLED], "frame_editor/fog_wind/enabled")
		tab_next()
		if (tl_edit.value[e_value.FOG_WIND_ENABLED] && collapse_map[?"frame_editor/fog_wind"])
		{
			tab_collapse_start()

			tab_control_dragger()
			draw_dragger("frame_editor/fog_wind/speed", dx, dy, dragger_width, tl_edit.value[e_value.FOG_WIND_SPEED], .1, 0, no_limit, 0, 0.01, tab.material.tbx_fog_wind_speed, action_tl_frame_fog_wind_speed, null, true, false, "frame_editor/fog_wind/speed_tip")
			tab_next()

			draw_label(text_get("frame_editor/fog_wind/direction"), dx, dy + 12, fa_left, fa_middle, c_text_secondary, a_text_secondary, font_label)
			dy += 26

			var windDirectionSnap = (dragger_snap ? setting_snap_size_position : snap_min)
			textfield_group_add("frame_editor/fog_wind/direction/x", tl_edit.value[e_value.FOG_WIND_DIRECTION_X], 1, action_tl_frame_fog_wind_direction_x, X, tab.material.tbx_fog_wind_direction[X], null, 1)
			if (setting_z_is_up)
			{
				textfield_group_add("frame_editor/fog_wind/direction/y", tl_edit.value[e_value.FOG_WIND_DIRECTION_Y], 0, action_tl_frame_fog_wind_direction_y, Y, tab.material.tbx_fog_wind_direction[Y], null, 1)
				textfield_group_add("frame_editor/fog_wind/direction/z", tl_edit.value[e_value.FOG_WIND_DIRECTION_Z], 0, action_tl_frame_fog_wind_direction_z, Z, tab.material.tbx_fog_wind_direction[Z], null, 1)
			}
			else
			{
				textfield_group_add("frame_editor/fog_wind/direction/y", tl_edit.value[e_value.FOG_WIND_DIRECTION_Z], 0, action_tl_frame_fog_wind_direction_z, Z, tab.material.tbx_fog_wind_direction[Y], null, 1)
				textfield_group_add("frame_editor/fog_wind/direction/z", tl_edit.value[e_value.FOG_WIND_DIRECTION_Y], 0, action_tl_frame_fog_wind_direction_y, Y, tab.material.tbx_fog_wind_direction[Z], null, 1)
			}
			tab_control_textfield_group()
			draw_textfield_group("frame_editor/fog_wind/direction", dx, dy, dw, null, -no_limit, no_limit, windDirectionSnap, false, true, 1)
			tab_next()

			tab_control_dragger()
			draw_dragger("frame_editor/fog_wind/influence", dx, dy, dragger_width, round(tl_edit.value[e_value.FOG_WIND_INFLUENCE] * 100), .1, 0, 100, 100, 1, tab.material.tbx_fog_wind_influence, action_tl_frame_fog_wind_influence)
			tab_next()

			tab_control_dragger()
			draw_dragger("frame_editor/fog_wind/turbulence", dx, dy, dragger_width, round(tl_edit.value[e_value.FOG_WIND_TURBULENCE] * 100), .1, 0, 1000, 0, 1, tab.material.tbx_fog_wind_turbulence, action_tl_frame_fog_wind_turbulence)
			tab_next()

			tab_control_dragger()
			draw_dragger("frame_editor/fog_wind/turbulence_scale", dx, dy, dragger_width, tl_edit.value[e_value.FOG_WIND_TURBULENCE_SCALE], .1, 0.0001, no_limit, 0.1, 0.01, tab.material.tbx_fog_wind_turbulence_scale, action_tl_frame_fog_wind_turbulence_scale)
			tab_next()

			tab_collapse_end()
		}

		tab_control_switch()
		draw_button_collapse("frame_editor/fog_extras", collapse_map[?"frame_editor/fog_extras"], null, true, "frame_editor/fog_extras")
		tab_next()
		if (collapse_map[?"frame_editor/fog_extras"])
		{
			tab_collapse_start()

			tab_control_dragger()
			draw_dragger("frame_editor/fog_voxel/size", dx, dy, dragger_width, tl_edit.value[e_value.FOG_VOXEL_SIZE], .1, 0, no_limit, 0, 0.01, tab.material.tbx_fog_voxel_size, action_tl_frame_fog_voxel_size)
			tab_next()

			tab_control_dragger()
			draw_dragger("frame_editor/fog_voxel/randomness", dx, dy, dragger_width, round(tl_edit.value[e_value.FOG_VOXEL_RANDOMNESS] * 100), .1, 0, 100, 0, 1, tab.material.tbx_fog_voxel_randomness, action_tl_frame_fog_voxel_randomness)
			tab_next()

			tab_control_dragger()
			draw_dragger("frame_editor/fog/top_cutoff", dx, dy, dragger_width, tl_edit.value[e_value.FOG_TOP_CUTOFF], .1, 0, 16, 16, .1, tab.material.tbx_fog_top_cutoff, action_tl_frame_fog_top_cutoff, null, true, false, "frame_editor/fog/top_cutoff_tip")
			tab_next()

			tab_control_dragger()
			draw_dragger("frame_editor/fog/top_cutoff_noise_threshold", dx, dy, dragger_width, round(tl_edit.value[e_value.FOG_TOP_CUTOFF_NOISE_THRESHOLD] * 100), .1, 0, 100, 0, 1, tab.material.tbx_fog_top_cutoff_noise_threshold, action_tl_frame_fog_top_cutoff_noise_threshold, null, true, false, "frame_editor/fog/top_cutoff_noise_threshold_tip")
			tab_next()

			tab_control_dragger()
			draw_dragger("frame_editor/fog/top_cutoff_softness", dx, dy, dragger_width, round(tl_edit.value[e_value.FOG_TOP_CUTOFF_SOFTNESS] * 100), .1, 0, 100, 0, 1, tab.material.tbx_fog_top_cutoff_softness, action_tl_frame_fog_top_cutoff_softness, null, true, false, "frame_editor/fog/top_cutoff_softness_tip")
			tab_next()

			tab_collapse_end()
		}
	}
	
	// Only show more settings in 'Advanced mode'
	if (!setting_advanced_mode)
		return 0
	
	// Surface properties
	if (tl_edit.value_type[e_value_type.MATERIAL_SURFACE])
	{
		tab_control_switch()
		draw_button_collapse("frame_editor/material_surface", collapse_map[?"frame_editor/material_surface"], null, true, "frame_editor/surface")
		tab_next()
	
		if (collapse_map[?"frame_editor/material_surface"])
		{
			tab_collapse_start()
		
			// Material texture
			tab_frame_editor_texture_material()
		
			// Normal texture
			if (project_render_material_maps)
				tab_frame_editor_texture_normal()
		
			tab_collapse_end()
		}
	}
	
	// Subsurface properties
	if (tl_edit.value_type[e_value_type.MATERIAL_SUBSURFACE])
	{
		tab_control_switch()
		draw_button_collapse("frame_editor/material_subsurface", collapse_map[?"frame_editor/material_subsurface"], null, true, "frame_editor/subsurface")
		tab_next()
	
		if (collapse_map[?"frame_editor/material_subsurface"])
		{
			tab_collapse_start()
			
			// Subsurface radius
			tab_control_dragger()
			draw_dragger("frame_editor/subsurface/radius", dx, dy, dragger_width, tl_edit.value[e_value.SUBSURFACE], .1, 0, no_limit, 0, 0.01, tab.material.tbx_subsurface, action_tl_frame_subsurface)
			tab_next()
			
			// Subsurface RGB radius
			textfield_group_add("frame_editor/subsurface/radius/red", round(tl_edit.value[e_value.SUBSURFACE_RADIUS_RED] * 100), 100, action_tl_frame_subsurface_red, X, tab.material.tbx_subsurface_radius[X])
			textfield_group_add("frame_editor/subsurface/radius/green", round(tl_edit.value[e_value.SUBSURFACE_RADIUS_GREEN] * 100), 100, action_tl_frame_subsurface_green, X, tab.material.tbx_subsurface_radius[Y])
			textfield_group_add("frame_editor/subsurface/radius/blue", round(tl_edit.value[e_value.SUBSURFACE_RADIUS_BLUE] * 100), 100, action_tl_frame_subsurface_blue, X, tab.material.tbx_subsurface_radius[Z])
			
			tab_control_textfield_group()
			draw_textfield_group("frame_editor/subsurface/radius/rgb", dx, dy, dw, 1, 0, 100, .1, false, true, 3)
			tab_next()
	
			// Subsurface color
			tab_control_color()
			draw_button_color("frame_editor/subsurface/color", dx, dy, dw, tl_edit.value[e_value.SUBSURFACE_COLOR], c_white, false, action_tl_frame_subsurface_color)
			tab_next()
		
			tab_collapse_end()
		}
	}
	
	// Wind influence
	if (type_has_wind(tl_edit.type) && (tl_edit.wind || tl_edit.wind_terrain))
	{
		tab_control_meter()
		draw_meter("frame_editor/wind_influence", dx, dy, dw, round(tl_edit.value[e_value.WIND_INFLUENCE] * 100), 0, 100, 100, 1, tab.material.tbx_wind_influence, action_tl_frame_wind_influence)
		tab_next()
	}

}
