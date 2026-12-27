/// tab_frame_editor_copy_constraints()
function tab_frame_editor_copy_constraints()
{
	var axisnames = ["x", "y", "z"];
	var axismap = [X, (setting_z_is_up ? Y : Z), (setting_z_is_up ? Z : Y)];
	var posaxisactions = [action_tl_frame_copy_pos_x, action_tl_frame_copy_pos_y, action_tl_frame_copy_pos_z];
	var posoffsetactions = [action_tl_frame_copy_pos_offset_x, action_tl_frame_copy_pos_offset_y, action_tl_frame_copy_pos_offset_z];
	var rotaxisactions = [action_tl_frame_copy_rot_x, action_tl_frame_copy_rot_y, action_tl_frame_copy_rot_z];
	var rotoffsetactions = [action_tl_frame_copy_rot_offset_x, action_tl_frame_copy_rot_offset_y, action_tl_frame_copy_rot_offset_z];
	var scaleaxisactions = [action_tl_frame_copy_scale_x, action_tl_frame_copy_scale_y, action_tl_frame_copy_scale_z];
	
	if (tl_edit.type != e_tl_type.MODIFIER || tl_edit.modifier_type < e_modifier.COPY_POS || tl_edit.modifier_type > e_modifier.COPY_BEND)
		return 0
	
	var target_text;
	if (tl_edit.modifier_type = e_modifier.COPY_POS)
	{
	tab_control_switch()
	draw_button_collapse("frame_editor/copy_position", collapse_map[?"frame_editor/copy_position"], null, true, "frame_editor/copy_position")
	tab_next()
	
	if (collapse_map[?"frame_editor/copy_position"])
	{
		tab_collapse_start()
		target_text = (tl_edit.value[e_value.POS_TARGET] != null ? tl_edit.value[e_value.POS_TARGET].display_name : text_get("list/none"))
		
		tab_control_menu()
		draw_button_menu("frame_editor/copy_position/target", e_menu.TIMELINE, dx, dy, dw, 24, tl_edit.value[e_value.POS_TARGET], target_text, action_tl_frame_copy_pos_target)
		tab_next()
		
		tab_control_meter()
		draw_meter("frame_editor/copy_position/blend", dx, dy, dw, round(tl_edit.value[e_value.COPY_POS_BLEND] * 100), 0, 100, 100, 1, tab.constraints.tbx_copy_pos_blend, action_tl_frame_copy_pos_blend)
		tab_next()
		
		for (var displayaxis = X; displayaxis <= Z; displayaxis++)
		{
			var internalaxis = axismap[displayaxis];
			togglebutton_add("frame_editor/copy_position/" + axisnames[displayaxis], null, !tl_edit.value[e_value.COPY_POS_X + internalaxis], tl_edit.value[e_value.COPY_POS_X + internalaxis], posaxisactions[internalaxis], internalaxis)
		}
		tab_control_togglebutton()
		draw_togglebutton("frame_editor/copy_position/axis", dx, dy)
		tab_next()
		
		var mul, def, snapval;
		mul = max(1, point3D_distance(tl_edit.parent.world_pos, cam_from)) / 100
		def = point3D(0, 0, 0)
		snapval = (dragger_snap ? setting_snap_size_position : snap_min)
		
		for (var displayaxis = X; displayaxis <= Z; displayaxis++)
		{
			var internalaxis = axismap[displayaxis];
			textfield_group_add("frame_editor/copy_position/" + axisnames[displayaxis], tl_edit.value[e_value.COPY_POS_OFFSET_X + internalaxis], def[internalaxis], posoffsetactions[internalaxis], internalaxis, tab.constraints.tbx_copy_pos_offset[displayaxis], null, mul)
		}
		tab_control_textfield_group(false)
		draw_textfield_group("frame_editor/copy_position/offset", dx, dy, dw, null, -no_limit, no_limit, snapval, false, true, 1) 
		tab_next()
		
		tab_control_switch()
		draw_switch("frame_editor/copy_position/child", dx, dy, tl_edit.value[e_value.COPY_POS_CHILD], action_tl_frame_copy_pos_child)
		tab_next()
		
		tab_control_switch()
		draw_switch("frame_editor/copy_position/bend", dx, dy, tl_edit.value[e_value.COPY_POS_BEND], action_tl_frame_copy_pos_bend)
		tab_next()
		
		tab_collapse_end()
	}
	}
	if (tl_edit.modifier_type = e_modifier.COPY_ROT)
	{
	tab_control_switch()
	draw_button_collapse("frame_editor/copy_rotation", collapse_map[?"frame_editor/copy_rotation"], null, true, "frame_editor/copy_rotation")
	tab_next()
	if (collapse_map[?"frame_editor/copy_rotation"])
	{
		tab_collapse_start()
		
		target_text = (tl_edit.value[e_value.ROT_TARGET] != null ? tl_edit.value[e_value.ROT_TARGET].display_name : text_get("list/none"))
		tab_control_menu()
		draw_button_menu("frame_editor/copy_rotation/target", e_menu.TIMELINE, dx, dy, dw, 24, tl_edit.value[e_value.ROT_TARGET], target_text, action_tl_frame_copy_rot_target)
		tab_next()
		
		tab_control_meter()
		draw_meter("frame_editor/copy_rotation/blend", dx, dy, dw, round(tl_edit.value[e_value.COPY_ROT_BLEND] * 100), 0, 100, 100, 1, tab.constraints.tbx_copy_rot_blend, action_tl_frame_copy_rot_blend)
		tab_next()
		
		for (var displayaxis = X; displayaxis <= Z; displayaxis++)
		{
			var internalaxis = axismap[displayaxis];
			togglebutton_add("frame_editor/copy_rotation/" + axisnames[displayaxis], null, !tl_edit.value[e_value.COPY_ROT_X + internalaxis], tl_edit.value[e_value.COPY_ROT_X + internalaxis], rotaxisactions[internalaxis], internalaxis)
		}
		tab_control_togglebutton()
		draw_togglebutton("frame_editor/copy_rotation/axis", dx, dy)
		tab_next()
		
		
		var snapval = (dragger_snap ? setting_snap_size_rotation : snap_min)
		var def = point3D(0, 0, 0)
		
		// Wheels
		if (!app.panel_compact)
		{
			tab_control_wheel()
			axis_edit = axismap[X]
			draw_wheel("frameeditorcopyrotxoffsetwheel", floor(dx + dw/6), dy + 24, c_axisred, tl_edit.value[e_value.COPY_ROT_OFFSET_X + axis_edit], -no_limit, no_limit, def[axis_edit], snapval, tab.constraints.tbx_copy_rot_offset[X], rotoffsetactions[axis_edit])

			axis_edit = axismap[Y]
			draw_wheel("frameeditorcopyrotyoffsetwheel", floor(dx + dw/2), dy + 24, c_axisgreen, tl_edit.value[e_value.COPY_ROT_OFFSET_X + axis_edit], -no_limit, no_limit, def[axis_edit], snapval, tab.constraints.tbx_copy_rot_offset[Y], rotoffsetactions[axis_edit])

			axis_edit = axismap[Z]
			draw_wheel("frameeditorcopyrotzoffsetwheel", floor(dx + dw - dw/6), dy + 24, c_axisblue, tl_edit.value[e_value.COPY_ROT_OFFSET_X + axis_edit], -no_limit, no_limit, def[axis_edit], snapval, tab.constraints.tbx_copy_rot_offset[Z], rotoffsetactions[axis_edit])
			tab_next()
		}
		
		// Textboxes
		for (var displayaxis = X; displayaxis <= Z; displayaxis++)
		{
			var internalaxis = axismap[displayaxis];
			textfield_group_add("frame_editor/copy_rotation/" + axisnames[displayaxis], tl_edit.value[e_value.COPY_ROT_OFFSET_X + internalaxis], def[internalaxis], rotoffsetactions[internalaxis], internalaxis, tab.constraints.tbx_copy_rot_offset[displayaxis])
		}
	
		tab_control_textfield_group(false)
		draw_textfield_group("frame_editor/copy_rotation/offset", dx, dy, dw, 0.1, -no_limit, no_limit, snapval, false, true, 1)
		tab_next()
		
		tab_control_switch()
		draw_switch("frame_editor/copy_rotation/bend", dx, dy, tl_edit.value[e_value.COPY_ROT_BEND], action_tl_frame_copy_rot_bend)
		tab_next()
		
		tab_collapse_end()
	}
	}
	if (tl_edit.modifier_type = e_modifier.COPY_SCALE)
	{
	tab_control_switch()
	draw_button_collapse("frame_editor/copy_scale", collapse_map[?"frame_editor/copy_scale"], null, true, "frame_editor/copy_scale")
	tab_next()
	
	if (collapse_map[?"frame_editor/copy_scale"])
	{
		tab_collapse_start()
		target_text = (tl_edit.value[e_value.SCALE_TARGET] != null ? tl_edit.value[e_value.SCALE_TARGET].display_name : text_get("list/none"))
		
		tab_control_menu()
		draw_button_menu("frame_editor/copy_scale/target", e_menu.TIMELINE, dx, dy, dw, 24, tl_edit.value[e_value.SCALE_TARGET], target_text, action_tl_frame_copy_scale_target)
		tab_next()
		
		tab_control_meter()
		draw_meter("frame_editor/copy_scale/blend", dx, dy, dw, round(tl_edit.value[e_value.COPY_SCALE_BLEND] * 100), 0, 100, 100, 1, tab.constraints.tbx_copy_scale_blend, action_tl_frame_copy_scale_blend)
		tab_next()
		
		for (var displayaxis = X; displayaxis <= Z; displayaxis++)
		{
			var internalaxis = axismap[displayaxis];
			tab_control_switch()
			draw_switch("frame_editor/copy_scale/" + axisnames[displayaxis], dx, dy, tl_edit.value[e_value.COPY_SCALE_X + internalaxis], scaleaxisactions[internalaxis])
			tab_next()
		}
		
		tab_collapse_end()
	}

	}
	if (tl_edit.modifier_type = e_modifier.COPY_BEND && tl_edit.parent.type = e_tl_type.MODEL_PART && tl_edit.parent.model_part != null && tl_edit.parent.model_part.bend_part != null)
	{
		tab_control_switch()
		draw_button_collapse("frame_editor/copy_bend", collapse_map[?"frame_editor/copy_bend"], null, true, "frame_editor/copy_bend")
		tab_next()

		if (collapse_map[?"frame_editor/copy_bend"])
		{
			tab_collapse_start()
			target_text = (tl_edit.value[e_value.COPY_BEND_TARGET] != null ? tl_edit.value[e_value.COPY_BEND_TARGET].display_name : text_get("list/none"))

			tab_control_menu()
			draw_button_menu("frame_editor/copy_bend/target", e_menu.TIMELINE, dx, dy, dw, 24, tl_edit.value[e_value.COPY_BEND_TARGET], target_text, action_tl_frame_copy_bend_target)
			tab_next()

			tab_control_meter()
			draw_meter("frame_editor/copy_bend/blend", dx, dy, dw, round(tl_edit.value[e_value.COPY_BEND_BLEND] * 100), 0, 100, 100, 1, tab.constraints.tbx_copy_bend_blend, action_tl_frame_copy_bend_blend)
			tab_next()

			for (var displayaxis = X; displayaxis <= Z; displayaxis++)
			{
				var internalaxis = axismap[displayaxis];
				togglebutton_add("frame_editor/copy_bend/" + axisnames[displayaxis], null, !tl_edit.value[e_value.COPY_BEND_X + internalaxis], tl_edit.value[e_value.COPY_BEND_X + internalaxis], action_tl_frame_copy_bend_axis, internalaxis)
			}
			tab_control_togglebutton()
			draw_togglebutton("frame_editor/copy_bend/axis", dx, dy)
			tab_next()

			for (var displayaxis = X; displayaxis <= Z; displayaxis++)
			{
				var internalaxis = axismap[displayaxis];
				textfield_group_add("frame_editor/copy_bend/" + axisnames[displayaxis], tl_edit.value[e_value.COPY_BEND_OFFSET_X + internalaxis], 0, action_tl_frame_copy_bend_offset, internalaxis, tab.constraints.tbx_copy_bend_offset[displayaxis])
			}
			tab_control_textfield_group(false)
			draw_textfield_group("frame_editor/copy_bend/offset", dx, dy, dw, 0.1, -no_limit, no_limit, (dragger_snap ? setting_snap_size_rotation : snap_min), false, true, 1)
			tab_next()

			tab_collapse_end()
		}
	}
}
