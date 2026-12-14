/// tab_frame_editor_copy_constraints()
function tab_frame_editor_copy_constraints()
{
	var axisnames = ["x", "y", "z"];
	var posaxisactions = [action_tl_frame_copy_pos_x, action_tl_frame_copy_pos_y, action_tl_frame_copy_pos_z];
	var posoffsetactions = [action_tl_frame_copy_pos_offset_x, action_tl_frame_copy_pos_offset_y, action_tl_frame_copy_pos_offset_z];
	var rotaxisactions = [action_tl_frame_copy_rot_x, action_tl_frame_copy_rot_y, action_tl_frame_copy_rot_z];
	var rotoffsetactions = [action_tl_frame_copy_rot_offset_x, action_tl_frame_copy_rot_offset_y, action_tl_frame_copy_rot_offset_z];
	var scaleaxisactions = [action_tl_frame_copy_scale_x, action_tl_frame_copy_scale_y, action_tl_frame_copy_scale_z];
	
	if (tl_edit.type = e_tl_type.PATH_POINT)
		return 0
	
	var target_text;
	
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
		
		togglebutton_add("frame_editor/copy_position/x", null, !tl_edit.value[e_value.COPY_POS_X], tl_edit.value[e_value.COPY_POS_X], action_tl_frame_copy_pos_x, X)
		togglebutton_add("frame_editor/copy_position/y", null, !tl_edit.value[e_value.COPY_POS_X + axis_edit], tl_edit.value[e_value.COPY_POS_Y], action_tl_frame_copy_pos_y, Y)
		togglebutton_add("frame_editor/copy_position/z", null, !tl_edit.value[e_value.COPY_POS_X + axis_edit], tl_edit.value[e_value.COPY_POS_Z], action_tl_frame_copy_pos_z, Z)
		tab_control_togglebutton()
		draw_togglebutton("frame_editor/copy_position/axis", dx, dy)
		tab_next()
		
		var mul, def, snapval;
		mul = max(1, point3D_distance(tl_edit.world_pos, cam_from)) / 100
		def = point3D(0, 0, 0)
		snapval = (dragger_snap ? setting_snap_size_position : snap_min)
		
		textfield_group_add("frame_editor/copy_position/x", tl_edit.value[e_value.COPY_POS_OFFSET_X], def[X], action_tl_frame_copy_pos_offset_x, X, tab.constraints.tbx_copy_pos_offset[X], null, mul)
		textfield_group_add("frame_editor/copy_position/y", tl_edit.value[e_value.COPY_POS_OFFSET_X + axis_edit], def[X + axis_edit], action_tl_frame_copy_pos_offset_y, Y, tab.constraints.tbx_copy_pos_offset[Y], null, mul)
		textfield_group_add("frame_editor/copy_position/z", tl_edit.value[e_value.COPY_POS_OFFSET_X + axis_edit], def[X + axis_edit], action_tl_frame_copy_pos_offset_z, Z, tab.constraints.tbx_copy_pos_offset[Z], null, mul)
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
		
		togglebutton_add("frame_editor/copy_rotation/x", null, !tl_edit.value[e_value.COPY_ROT_X], tl_edit.value[e_value.COPY_ROT_X], action_tl_frame_copy_rot_x, X)
		togglebutton_add("frame_editor/copy_rotation/y", null, !tl_edit.value[e_value.COPY_ROT_Y], tl_edit.value[e_value.COPY_ROT_Y], action_tl_frame_copy_rot_y, Y)
		togglebutton_add("frame_editor/copy_rotation/z", null, !tl_edit.value[e_value.COPY_ROT_Z], tl_edit.value[e_value.COPY_ROT_Z], action_tl_frame_copy_rot_z, Z)
		tab_control_togglebutton()
		draw_togglebutton("frame_editor/copy_rotation/axis", dx, dy)
		tab_next()
		
		
		var snapval = (dragger_snap ? setting_snap_size_position : snap_min)
		var def = point3D(0, 0, 0)
		
		// Wheels
		if (!app.panel_compact)
		{
			tab_control_wheel()
			axis_edit = X
			draw_wheel("frameeditorcopyrotxoffsetwheel", floor(dx + dw/6), dy + 24, c_axisred, tl_edit.value[e_value.COPY_ROT_OFFSET_X], -no_limit, no_limit, def[X], snapval, tab.constraints.tbx_copy_rot_offset[X], action_tl_frame_copy_rot_offset_x)
	
			axis_edit = Y
			draw_wheel("frameeditorcopyrotyoffsetwheel", floor(dx + dw/2), dy + 24, c_axisgreen, tl_edit.value[e_value.COPY_ROT_OFFSET_X + axis_edit], -no_limit, no_limit, def[X + axis_edit], snapval, tab.constraints.tbx_copy_rot_offset[Y], action_tl_frame_copy_rot_offset_y)
	
			axis_edit = Z
			draw_wheel("frameeditorcopyrotzoffsetwheel", floor(dx + dw - dw/6), dy + 24, c_axisblue, tl_edit.value[e_value.COPY_ROT_OFFSET_X + axis_edit], -no_limit, no_limit, def[X + axis_edit], snapval, tab.constraints.tbx_copy_rot_offset[Z], action_tl_frame_copy_rot_offset_z)
			tab_next()
		}
		
		// Textboxes
		textfield_group_add("frame_editor/copy_rotation/x", tl_edit.value[e_value.COPY_ROT_OFFSET_X], def[X], action_tl_frame_copy_rot_offset_x, X, tab.constraints.tbx_copy_rot_offset[X])
		textfield_group_add("frame_editor/copy_rotation/y", tl_edit.value[e_value.COPY_ROT_OFFSET_Y], def[Y], action_tl_frame_copy_rot_offset_y, Y, tab.constraints.tbx_copy_rot_offset[Y])
		textfield_group_add("frame_editor/copy_rotation/z", tl_edit.value[e_value.COPY_ROT_OFFSET_Z], def[Z], action_tl_frame_copy_rot_offset_z, Z, tab.constraints.tbx_copy_rot_offset[Z])
	
		tab_control_textfield_group(false)
		draw_textfield_group("frame_editor/copy_rotation/offset", dx, dy, dw, 0.1, -no_limit, no_limit, snapval, false, true, 1)
		tab_next()
		
		tab_control_switch()
		draw_switch("frame_editor/copy_rotation/bend", dx, dy, tl_edit.value[e_value.COPY_ROT_BEND], action_tl_frame_copy_rot_bend)
		tab_next()
		
		tab_collapse_end()
	}
	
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
		
		for (var axis = X; axis <= Z; axis++)
		{
			tab_control_switch()
			draw_switch("frame_editor/copy_scale/" + axisnames[axis], dx, dy, tl_edit.value[e_value.COPY_SCALE_X + axis], scaleaxisactions[axis])
			tab_next()
		}
		
		tab_collapse_end()
	}
}
