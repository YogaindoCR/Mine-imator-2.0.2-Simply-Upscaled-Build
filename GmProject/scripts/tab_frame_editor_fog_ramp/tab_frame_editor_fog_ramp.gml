function tab_frame_editor_fog_ramp(rampName, valueId, labelName, helpName, rampValue, lowPosition, lowColor, highPosition, highColor, interpolation)
{
	var ramp = fog_ramp_parse(rampValue, lowPosition, lowColor, highPosition, highColor);
	var stopCount = min(array_length(ramp) div 2, 8);
	var rampStacked = !app.panel_compact && tab_columns_count > 1;
	var rampLabel = string_limit(text_get(labelName), max((rampStacked ? dw : floor(dw / 2)) - 28, 0));
	var rampX = rampStacked ? dx : dx + floor(dw / 2);
	var rampW = rampStacked ? dw : dw - floor(dw / 2);
	var rampY = dy + (rampStacked ? label_height + 8 : 0);
	var rampBarX = rampX + 4;
	var rampBarW = rampW - 8;
	var rampBarH = ui_small_height - 4;
	var markerSize = 10;
	var markerY = rampY + 2 + rampBarH - 1;
	var barMouseOn = app_mouse_box(rampBarX, rampY + 2, rampBarW, rampBarH) && content_mouseon;
	var handleMouseOn = false;
	var mouseHandle = -1;
	var rampColor = c_white;
	var stopMouse = array_create(stopCount, false);

	tab_control(ui_small_height + 12 + ((label_height + 8) * rampStacked))
	draw_set_font(font_label)
	if (rampStacked)
		draw_label(rampLabel, dx, dy, fa_left, fa_top, c_text_secondary, a_text_secondary, font_label)
	else
		draw_label(rampLabel, dx, dy + ui_small_height / 2, fa_left, fa_middle, c_text_secondary, a_text_secondary, font_label)
	if (helpName != "" && (rampStacked ? string_width(rampLabel) + 24 < dw : dx + string_width(rampLabel) + 28 < rampX))
		draw_help_circle(helpName, dx + string_width(rampLabel) + 4, dy + (rampStacked ? label_height / 2 - 10 : ui_small_height / 2 - 10), false)

	draw_box(rampBarX, rampY + 2, rampBarW, rampBarH, false, c_level_top, 1)
	var firstCenter = rampBarX + round(ramp[0] * (rampBarW - 1));
	draw_box(rampBarX + 1, rampY + 3, max(0, firstCenter - rampBarX), rampBarH - 2, false, ramp[1], 1)
	for (var i = 0; i < stopCount - 1; i++)
	{
		var leftCenter = rampBarX + round(ramp[i * 2] * (rampBarW - 1));
		var rightCenter = rampBarX + round(ramp[(i + 1) * 2] * (rampBarW - 1));
		if (rightCenter > leftCenter)
		{
			draw_primitive_begin(pr_trianglestrip)
			draw_vertex_color(leftCenter, rampY + 3, ramp[i * 2 + 1], draw_get_alpha())
			draw_vertex_color(rightCenter, rampY + 3, ramp[(i + 1) * 2 + 1], draw_get_alpha())
			draw_vertex_color(leftCenter, rampY + rampBarH + 1, ramp[i * 2 + 1], draw_get_alpha())
			draw_vertex_color(rightCenter, rampY + rampBarH + 1, ramp[(i + 1) * 2 + 1], draw_get_alpha())
			draw_primitive_end()
		}
	}
	var lastCenter = rampBarX + round(ramp[(stopCount - 1) * 2] * (rampBarW - 1));
	draw_box(lastCenter, rampY + 3, max(0, rampBarX + rampBarW - lastCenter - 1), rampBarH - 2, false, ramp[(stopCount - 1) * 2 + 1], 1)
	draw_outline(rampBarX, rampY + 2, rampBarW, rampBarH, 1, c_border, a_border, true)

	for (var i = 0; i < stopCount; i++)
	{
		var markerX = rampBarX + round(ramp[i * 2] * (rampBarW - 1)) - floor(markerSize / 2);
		var markerName = rampName + "/stop/" + string(i);
		stopMouse[i] = app_mouse_box(markerX, markerY, markerSize, markerSize) && content_mouseon;
		if (stopMouse[i])
		{
			handleMouseOn = true
			mouseHandle = i
			mouse_cursor = cr_handpoint
		}
		if (stopMouse[i] && mouse_right_pressed && stopCount > 2)
		{
			var reducedRamp = [];
			for (var n = 0; n < stopCount; n++)
				if (n != i)
				{
					array_push(reducedRamp, ramp[n * 2])
					array_push(reducedRamp, ramp[n * 2 + 1])
				}
			action_tl_frame_fog_ramp_set(valueId, fog_ramp_serialize(reducedRamp))
			app_mouse_clear()
			break
		}
		var active = settings_menu_name = "colorpicker" && colorpicker.value_name = markerName && colorpicker.camera_effect_edit_type = camera_effect_type_edit && colorpicker.inline_target = frame_inline_target;
		var markerColor = merge_color(c_border, c_text_tertiary, stopMouse[i] ? 1 : 0)
		markerColor = merge_color(markerColor, c_accent, active ? 1 : 0)
		draw_box(markerX, markerY, markerSize, markerSize, false, c_level_top, 1)
		draw_box(markerX + 2, markerY + 2, markerSize - 4, markerSize - 4, false, ramp[i * 2 + 1], 1)
		draw_outline(markerX, markerY, markerSize, markerSize, 1, markerColor, 1, true)

		if (stopMouse[i] && mouse_left_pressed)
			window_focus = markerName + "/press"
		if (window_focus = markerName + "/press")
		{
			if (!mouse_left)
			{
				window_focus = ""
				app_mouse_clear()
				fog_ramp_edit_value = valueId
				fog_ramp_edit_index = i
				fog_ramp_edit_low_position = lowPosition
				fog_ramp_edit_low_color = lowColor
				fog_ramp_edit_high_position = highPosition
				fog_ramp_edit_high_color = highColor
				colorpicker_show(markerName, ramp[i * 2 + 1], ramp[i * 2 + 1], action_tl_frame_fog_ramp_color, markerX, markerY, markerSize, markerSize)
			}
			else if (mouse_dx != 0)
			{
				dragger_drag_value = ramp[i * 2]
				window_busy = rampName + "/drag/" + string(i)
				window_focus = ""
			}
		}
		if (window_busy = rampName + "/drag/" + string(i))
		{
			mouse_cursor = cr_none
			dragger_drag_value += (mouse_x - mouse_click_x) / max(rampBarW, 1)
			var minimum = i > 0 ? ramp[(i - 1) * 2] + 0.01 : 0;
			var maximum = i < stopCount - 1 ? ramp[(i + 1) * 2] - 0.01 : 1;
			ramp[i * 2] = clamp(dragger_drag_value, minimum, maximum)
			dragger_drag_value = ramp[i * 2]
			action_tl_frame_fog_ramp_set(valueId, fog_ramp_serialize(ramp))
			window_mouse_set(mouse_click_x, mouse_click_y)
			if (!mouse_left)
			{
				window_busy = ""
				app_mouse_clear()
			}
		}
	}

	if (barMouseOn && !handleMouseOn && mouse_left_pressed && stopCount < 8)
	{
		var position = clamp((mouse_x - rampBarX) / max(rampBarW - 1, 1), 0, 1);
		var insertIndex = 0;
		while (insertIndex < stopCount && ramp[insertIndex * 2] < position)
			insertIndex++
		var gapLow = insertIndex > 0 ? ramp[(insertIndex - 1) * 2] : -1;
		var gapHigh = insertIndex < stopCount ? ramp[insertIndex * 2] : 2;
		if (position - gapLow >= 0.01 && gapHigh - position >= 0.01)
		{
			var color = fog_ramp_sample_color(ramp, position, interpolation);
			var expandedRamp = [];
			for (var i = 0; i <= stopCount; i++)
			{
				if (i = insertIndex)
				{
					array_push(expandedRamp, position)
					array_push(expandedRamp, color)
				}
				if (i < stopCount)
				{
					array_push(expandedRamp, ramp[i * 2])
					array_push(expandedRamp, ramp[i * 2 + 1])
				}
			}
			action_tl_frame_fog_ramp_set(valueId, fog_ramp_serialize(expandedRamp))
			app_mouse_clear()
		}
	}
	tab_next()
}