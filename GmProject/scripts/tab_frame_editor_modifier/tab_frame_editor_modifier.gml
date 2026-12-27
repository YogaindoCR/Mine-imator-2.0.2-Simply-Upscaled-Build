/// tab_frame_editor_modifier()
function tab_frame_editor_modifier()
{
	if (tl_edit.type != e_tl_type.MODIFIER)
	{
		if (!tl_edit.value_type[e_value_type.TRANSFORM])
			return 0

		tab_control_menu()
		draw_button_menu("frame_editor/modifier_add_effects", e_menu.LIST, dx, dy, dw, 24, null, "+", action_tl_modifier_add)
		tab_next()
		tab_frame_editor_modifier_tree(e_modifier.FRAMESKIP, e_modifier.SHAKE)
		return 0
	}

	if (tl_edit.modifier_type >= e_modifier.FOG_NOISE)
	{
		tab_frame_editor_modifier_fog(tl_edit.modifier_type)
		return 0
	}

	if (tl_edit.modifier_type != e_modifier.FRAMESKIP && tl_edit.modifier_type != e_modifier.SHAKE)
		return 0

	if (tl_edit.modifier_type = e_modifier.FRAMESKIP)
	{
	tab_control_switch()
	draw_switch(frame_inline_target != null ? "frame_editor/enabled" : "frame_editor/modifier/frame_skip", dx, dy, tl_edit.value[e_value.MODIFIER_FRAMESKIP], action_tl_frame_modifier_frameskip)
	tab_next()
	if (tl_edit.value[e_value.MODIFIER_FRAMESKIP])
	{
		tab_control_dragger()
		draw_dragger("frame_editor/modifier/frame_skipinterval", dx, dy, dragger_width, tl_edit.value[e_value.MODIFIER_FRAMESKIP_VALUE], 1, 1, 100, 1, 1, tab.modifier.tbx_modifier_frameskip_value, action_tl_frame_modifier_frameskip_value)
		tab_next()
	}

	}
	if (tl_edit.modifier_type = e_modifier.SHAKE)
	{
	tab_control_switch()
	if (frame_inline_target != null)
		draw_switch("frame_editor/enabled", dx, dy, tl_edit.value[e_value.MODIFIER_SHAKE], action_tl_frame_modifier_shake)
	else
		draw_button_collapse("frame_editor/modifier/shake", collapse_map[?"frame_editor/modifier/shake"], action_tl_frame_modifier_shake, tl_edit.value[e_value.MODIFIER_SHAKE], "frame_editor/modifier/shake")
	tab_next()
	if ((frame_inline_target != null || collapse_map[?"frame_editor/modifier/shake"]) && tl_edit.value[e_value.MODIFIER_SHAKE])
	{
		if (frame_inline_target = null)
			tab_collapse_start()
		
		tab_control_switch()
		draw_switch("frame_editor/modifier/shakeposition", dx, dy, tl_edit.value[e_value.MODIFIER_SHAKE_POSITION], action_tl_frame_modifier_shake_position)
		tab_next()
		tab_control_switch()
		draw_switch("frame_editor/modifier/shakerotation", dx, dy, tl_edit.value[e_value.MODIFIER_SHAKE_ROTATION], action_tl_frame_modifier_shake_rotation)
		tab_next()
		tab_control_switch()
		draw_switch("frame_editor/modifier/shakebend", dx, dy, tl_edit.value[e_value.MODIFIER_SHAKE_BEND], action_tl_frame_modifier_shake_bend)
		tab_next()
		
		// Shake Speed intensity
		dy += small_padding
		
		tab_control_dragger()
		draw_dragger("frame_editor/modifier/shakespeed", dx, dy, dragger_width, tl_edit.value[e_value.MODIFIER_SHAKE_SPEED], 0.1, 0, 100, 1, 0.1, tab.modifier.tbx_modifier_shake_speed, action_tl_frame_modifier_shake_speed)
		tab_next()
		tab_control_dragger()
		draw_dragger("frame_editor/modifier/shakeintensity", dx, dy, dragger_width, tl_edit.value[e_value.MODIFIER_SHAKE_INTENSITY], 0.1, 0, 100, 1, 0.1, tab.modifier.tbx_modifier_shake_intensity, action_tl_frame_modifier_shake_intensity)
		tab_next()
		
		// Shake Power
		dy += small_padding
		
		tab_control_dragger()
		draw_dragger("frame_editor/modifier/shakeposition_power", dx, dy, dragger_width, tl_edit.value[e_value.MODIFIER_SHAKE_POSITION_POWER], 0.01, 0, 5, 1, 0.01, tab.modifier.tbx_modifier_shake_position_power, action_tl_frame_modifier_shake_position_power)
		tab_next()
		tab_control_dragger()
		draw_dragger("frame_editor/modifier/shakerotation_power", dx, dy, dragger_width, tl_edit.value[e_value.MODIFIER_SHAKE_ROTATION_POWER], 0.01, 0, 5, 1, 0.01, tab.modifier.tbx_modifier_shake_rotation_power, action_tl_frame_modifier_shake_rotation_power)
		tab_next()
		tab_control_dragger()
		draw_dragger("frame_editor/modifier/shakebend_power", dx, dy, dragger_width, tl_edit.value[e_value.MODIFIER_SHAKE_BEND_POWER], 0.01, 0, 5, 1, 0.01, tab.modifier.tbx_modifier_shake_bend_power, action_tl_frame_modifier_shake_bend_power)
		tab_next()
		
		// Shake Offsets
		dy += small_padding
		
		tab_control_dragger()
		draw_dragger("frame_editor/modifier/shakeoffset", dx, dy, dragger_width, tl_edit.value[e_value.MODIFIER_SHAKE_OFFSET], 0.1, -100000, 100000, 1, 0.01, tab.modifier.tbx_modifier_shake_offset, action_tl_frame_modifier_shake_offset)
		tab_next()
		tab_control_switch()
		draw_switch("frame_editor/modifier/shakeautomaticoffset", dx, dy, tl_edit.value[e_value.MODIFIER_SHAKE_OFFSET_AUTOMATIC], action_tl_frame_modifier_shake_offset_automatic)
		tab_next()
		
		// Shake influence
		dy += small_padding
		
		tab_control_dragger()
		draw_dragger("frame_editor/modifier/shakekeyframeinfluence", dx, dy, dragger_width, tl_edit.value[e_value.MODIFIER_SHAKE_KEYFRAME_INFLUENCE] * 100, 1, -100, 100, 0, 0.1, tab.modifier.tbx_modifier_shake_keyframe_influence, action_tl_frame_modifier_shake_keyframe_influence, null, true, false, "frame_editor/modifier/shakekeyframeinfluencetip")
		tab_next()
		
		if (frame_inline_target = null)
			tab_collapse_end()
	}
	}
}

function frame_editor_inline_valid(owner, target)
{
	if (owner = null || target = null || !instance_exists(owner) || !instance_exists(target) || tl_edit != owner || !owner.selected)
		return false
	if (target.type = e_tl_type.MODIFIER)
		return target.parent = owner
	if (target.type != e_tl_type.CAMERA_EFFECT || owner.type != e_tl_type.CAMERA)
		return false

	var parent = target.parent;
	while (parent != null && parent != app && instance_exists(parent))
	{
		if (parent.type = e_tl_type.CAMERA)
			return parent = owner
		parent = parent.parent
	}
	return false
}

function frame_editor_inline_begin(owner, target)
{
	frame_inline_owner = owner
	frame_inline_target = target
	tl_edit = target
}

function frame_editor_inline_end()
{
	tl_edit = frame_inline_owner
	frame_inline_owner = null
	frame_inline_target = null
}

function frame_editor_control_id(name)
{
	if (frame_inline_target != null && frame_inline_target.type = e_tl_type.CAMERA_EFFECT)
		return name + "/inline/" + string(frame_inline_target.id)
	return name
}

function frame_editor_textbox(textbox)
{
	if (frame_inline_target = null || frame_inline_target.type != e_tl_type.CAMERA_EFFECT || textbox.frame_editor_textbox_owner = frame_inline_target)
		return textbox

	if (frame_inline_target.frame_editor_textboxes = null)
		frame_inline_target.frame_editor_textboxes = ds_map_create()

	var boxes = frame_inline_target.frame_editor_textboxes;
	var key = string(textbox);
	var copy = boxes[?key];
	if (is_undefined(copy))
	{
		copy = new_textbox(textbox.single_line, textbox.max_chars, textbox.filter_chars)
		copy.read_only = textbox.read_only
		copy.replace_char = textbox.replace_char
		copy.select_on_focus = textbox.select_on_focus
		copy.color_selected = textbox.color_selected
		copy.color_selection = textbox.color_selection
		copy.suffix = textbox.suffix
		copy.frame_editor_textbox_owner = frame_inline_target
		boxes[?key] = copy
	}
	return copy
}

function frame_editor_child_section(name, caption, tip = "")
{
	if (frame_inline_target != null)
		return true

	tab_control_switch()
	draw_button_collapse(name, collapse_map[?name], null, true, caption, tip)
	tab_next()
	return collapse_map[?name]
}

function frame_editor_tree_row(target, active)
{
	tab_control(ui_small_height)
	var mouseon = content_mouseon && app_mouse_box(dx, dy, max(0, dw - 20), ui_small_height);
	var clicked = draw_button_icon("frame_tree/" + string(target.id), dx - 8, dy + ui_small_height / 2 - 10, 20, 20, active, null, null, false, "", spr_chevron_ani);
	var remove = draw_button_icon("frame_tree/remove/" + string(target.id), dx + dw - 20, dy + ui_small_height / 2 - 10, 20, 20, false, icons.CLOSE_SMALL, null, false, "context_menu/tl/delete");
	if (mouseon)
	{
		mouse_cursor = cr_handpoint
		if (mouse_left_released)
		{
			clicked = true
			app_mouse_clear()
		}
	}
	draw_set_font(font_label)
	draw_label(string_limit(target.display_name, max(0, dw - 36)), dx + 16, dy + ui_small_height / 2, fa_left, fa_middle, active ? c_accent : c_text_secondary, active ? a_accent : a_text_secondary)
	tab_next()
	if (remove)
	{
		action_tl_remove_inline(target)
		return 2
	}
	return clicked ? 1 : 0
}

function frame_editor_modifier_select_inline(modifier)
{
	modifier.frame_editor_tree_open = true
}

function tab_frame_editor_modifier_tree(firsttype, lasttype)
{
	var owner = tl_edit;
	for (var i = 0; i < ds_list_size(owner.tree_list); i++)
	{
		var child = owner.tree_list[|i];
		if (child.type != e_tl_type.MODIFIER || child.parent != owner || child.modifier_type < firsttype || child.modifier_type > lasttype)
			continue
		var row = frame_editor_tree_row(child, child.frame_editor_tree_open);
		if (row = 2)
			break
		if (row)
			child.frame_editor_tree_open = !child.frame_editor_tree_open
		if (child.frame_editor_tree_open)
		{
			frame_editor_inline_begin(owner, child)
			collapse_ani = 1
			if (firsttype = e_modifier.PATH)
				tab_frame_editor_constraints()
			else
			{
				tab_collapse_start()
				if (firsttype = e_modifier.FRAMESKIP)
					tab_frame_editor_modifier()
				else
					tab_frame_editor_modifier_fog(child.modifier_type)
				tab_collapse_end()
			}
			frame_editor_inline_end()
		}
	}
}

function tab_frame_editor_modifier_fog(modifiertype)
{
	switch (modifiertype)
	{
		case e_modifier.FOG_NOISE:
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
			tab_frame_editor_fog_ramp("frame_editor/fog_ramp/density", e_value.FOG_DENSITY_RAMP, "frame_editor/fog_ramp/density", "frame_editor/fog_ramp/density_tip", tl_edit.value[e_value.FOG_DENSITY_RAMP], tl_edit.value[e_value.FOG_RAMP_LOW_POSITION], tl_edit.value[e_value.FOG_RAMP_LOW], tl_edit.value[e_value.FOG_RAMP_HIGH_POSITION], tl_edit.value[e_value.FOG_RAMP_HIGH], tl_edit.value[e_value.FOG_DENSITY_RAMP_INTERPOLATION])
			var densityRampInterpolationName = "linear";
			if (tl_edit.value[e_value.FOG_DENSITY_RAMP_INTERPOLATION] = e_fog_interpolation.SMOOTH)
				densityRampInterpolationName = "smooth";
			else if (tl_edit.value[e_value.FOG_DENSITY_RAMP_INTERPOLATION] = e_fog_interpolation.INSTANT)
				densityRampInterpolationName = "instant";
			tab_control_menu()
			draw_button_menu("frame_editor/fog_density_ramp/interpolation", e_menu.LIST, dx, dy, dw, ui_small_height, tl_edit.value[e_value.FOG_DENSITY_RAMP_INTERPOLATION], text_get("frame_editor/fog_interpolation/" + densityRampInterpolationName), action_tl_frame_fog_density_ramp_interpolation)
			tab_next()
			break

		case e_modifier.FOG_COLOR_RAMP:
			tab_control_switch()
			draw_switch("frame_editor/fog_color_source/gradient", dx, dy, tl_edit.value[e_value.FOG_COLOR_RAMP_ENABLED], action_tl_frame_fog_color_ramp_enabled)
			tab_next()
			if (tl_edit.value[e_value.FOG_COLOR_RAMP_ENABLED])
			{
				var baseColor = tl_edit.parent.value[e_value.FOG_VOLUME_COLOR];
				tab_frame_editor_fog_ramp("frame_editor/fog_color_ramp", e_value.FOG_COLOR_RAMP, "frame_editor/fog_color_ramp/ramp", "frame_editor/fog_color_ramp/ramp_tip", tl_edit.value[e_value.FOG_COLOR_RAMP], 0, baseColor, 1, baseColor, tl_edit.value[e_value.FOG_COLOR_RAMP_INTERPOLATION])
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
			break

		case e_modifier.FOG_EMISSIVE:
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
			break

		case e_modifier.FOG_WIND:
			tab_control_switch()
			draw_switch("frame_editor/fog_wind/enabled", dx, dy, tl_edit.value[e_value.FOG_WIND_ENABLED], action_tl_frame_fog_wind_enabled)
			tab_next()
			if (tl_edit.value[e_value.FOG_WIND_ENABLED])
			{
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
			}
			break

		case e_modifier.FOG_DENSITY_PATH:
			var fogDensityPath = tl_edit.value[e_value.FOG_DENSITY_PATH];
			content_text = (fogDensityPath != null && instance_exists(fogDensityPath) ? fogDensityPath.display_name : text_get("list/none"))
			tab_control_menu()
			draw_button_menu("frame_editor/fog_density_path", e_menu.LIST, dx, dy, dw, ui_small_height, fogDensityPath, content_text, action_tl_frame_fog_density_path, false, null, null, "", null, null, null, "frame_editor/fog_density_path_tip")
			tab_next()
			break

		case e_modifier.FOG_VOXEL:
			tab_control_dragger()
			draw_dragger("frame_editor/fog_voxel/size", dx, dy, dragger_width, tl_edit.value[e_value.FOG_VOXEL_SIZE], .1, 0, no_limit, 0, 0.01, tab.material.tbx_fog_voxel_size, action_tl_frame_fog_voxel_size)
			tab_next()
			tab_control_dragger()
			draw_dragger("frame_editor/fog_voxel/randomness", dx, dy, dragger_width, round(tl_edit.value[e_value.FOG_VOXEL_RANDOMNESS] * 100), .1, 0, 100, 0, 1, tab.material.tbx_fog_voxel_randomness, action_tl_frame_fog_voxel_randomness)
			tab_next()
			break

		case e_modifier.FOG_TOP_CUTOFF:
			tab_control_dragger()
			draw_dragger("frame_editor/fog/top_cutoff", dx, dy, dragger_width, tl_edit.value[e_value.FOG_TOP_CUTOFF], .1, 0, 16, 16, .1, tab.material.tbx_fog_top_cutoff, action_tl_frame_fog_top_cutoff, null, true, false, "frame_editor/fog/top_cutoff_tip")
			tab_next()
			tab_control_dragger()
			draw_dragger("frame_editor/fog/top_cutoff_noise_threshold", dx, dy, dragger_width, round(tl_edit.value[e_value.FOG_TOP_CUTOFF_NOISE_THRESHOLD] * 100), .1, 0, 100, 0, 1, tab.material.tbx_fog_top_cutoff_noise_threshold, action_tl_frame_fog_top_cutoff_noise_threshold, null, true, false, "frame_editor/fog/top_cutoff_noise_threshold_tip")
			tab_next()
			tab_control_dragger()
			draw_dragger("frame_editor/fog/top_cutoff_softness", dx, dy, dragger_width, round(tl_edit.value[e_value.FOG_TOP_CUTOFF_SOFTNESS] * 100), .1, 0, 100, 0, 1, tab.material.tbx_fog_top_cutoff_softness, action_tl_frame_fog_top_cutoff_softness, null, true, false, "frame_editor/fog/top_cutoff_softness_tip")
			tab_next()
			break
	}
}
