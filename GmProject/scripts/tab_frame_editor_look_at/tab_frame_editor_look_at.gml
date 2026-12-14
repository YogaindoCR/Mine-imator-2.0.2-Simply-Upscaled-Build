/// tab_frame_editor_look_at()
function tab_frame_editor_look_at()
{
	var axisnames = ["x", "y", "z"];
	var offsetactions = [action_tl_frame_look_at_offset_x, action_tl_frame_look_at_offset_y, action_tl_frame_look_at_offset_z];
	
	if (tl_edit.type = e_tl_type.PATH_POINT)
		return 0
		
	tab_control_switch()
	draw_button_collapse("frame_editor/look_at", collapse_map[?"frame_editor/look_at"], null, true, "frame_editor/look_at")
	tab_next()
	
	if (!collapse_map[?"frame_editor/look_at"])
		return 0
		
	tab_collapse_start()
	var target_text;
	target_text = (tl_edit.value[e_value.LOOK_AT_TARGET] != null ? tl_edit.value[e_value.LOOK_AT_TARGET].display_name : text_get("list/none"))
	
	tab_control_menu()
	draw_button_menu("frame_editor/look_at/target", e_menu.TIMELINE, dx, dy, dw, 24, tl_edit.value[e_value.LOOK_AT_TARGET], target_text, action_tl_frame_look_at_target)
	tab_next()
	
	tab_control_meter()
	draw_meter("frame_editor/look_at/blend", dx, dy, dw, round(tl_edit.value[e_value.LOOK_AT_BLEND] * 100), 0, 100, 100, 1, tab.constraints.tbx_look_at_blend, action_tl_frame_look_at_blend)
	tab_next()
	
	togglebutton_add("frame_editor/look_at/x", null, !tl_edit.value[e_value.LOOK_AT_OFFSET_X], tl_edit.value[e_value.LOOK_AT_OFFSET_X], action_tl_frame_copy_pos_x, X)
	togglebutton_add("frame_editor/look_at/y", null, !tl_edit.value[e_value.LOOK_AT_OFFSET_Y], tl_edit.value[e_value.LOOK_AT_OFFSET_Y], action_tl_frame_copy_pos_y, Y)
	togglebutton_add("frame_editor/look_at/z", null, !tl_edit.value[e_value.LOOK_AT_OFFSET_Z], tl_edit.value[e_value.LOOK_AT_OFFSET_Z], action_tl_frame_copy_pos_z, Z)
		
	tab_control_togglebutton()
	draw_togglebutton("frame_editor/look_at/offset", dx, dy)
	tab_next()
	
	tab_collapse_end()
}
