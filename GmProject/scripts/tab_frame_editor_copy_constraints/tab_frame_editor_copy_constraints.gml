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
		for (var axis = X; axis <= Z; axis++)
		{
			tab_control_switch()
			draw_switch("frame_editor/copy_position/" + axisnames[axis], dx, dy, tl_edit.value[e_value.COPY_POS_X + axis], posaxisactions[axis])
			tab_next()
			tab_control_dragger()
			draw_dragger("frame_editor/copy_position/offset_" + axisnames[axis], dx, dy, dragger_width, tl_edit.value[e_value.COPY_POS_OFFSET_X + axis], 0.1, -100000, 100000, 1, 0.1, tab.constraints.tbx_copy_pos_offset[axis], posoffsetactions[axis])
			tab_next()
		}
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
		for (var axis = X; axis <= Z; axis++)
		{
			tab_control_switch()
			draw_switch("frame_editor/copy_rotation/" + axisnames[axis], dx, dy, tl_edit.value[e_value.COPY_ROT_X + axis], rotaxisactions[axis])
			tab_next()
			tab_control_dragger()
			draw_dragger("frame_editor/copy_rotation/offset_" + axisnames[axis], dx, dy, dragger_width, tl_edit.value[e_value.COPY_ROT_OFFSET_X + axis], 1, -360, 360, 1, 1, tab.constraints.tbx_copy_rot_offset[axis], rotoffsetactions[axis])
			tab_next()
		}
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
