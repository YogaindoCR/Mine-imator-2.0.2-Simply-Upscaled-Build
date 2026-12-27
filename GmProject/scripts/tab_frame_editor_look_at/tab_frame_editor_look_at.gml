/// tab_frame_editor_look_at()
function tab_frame_editor_look_at()
{
	var axisnames = ["x", "y", "z"];
	var axismap = [X, (setting_z_is_up ? Y : Z), (setting_z_is_up ? Z : Y)];
	var offsetactions = [action_tl_frame_look_at_offset_x, action_tl_frame_look_at_offset_y, action_tl_frame_look_at_offset_z];
	
	if (tl_edit.type != e_tl_type.MODIFIER || tl_edit.modifier_type != e_modifier.LOOK_AT)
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
	
	var snapval = (dragger_snap ? setting_snap_size_rotation : snap_min)
	var def = point3D(0, 0, 0)
	for (var displayaxis = X; displayaxis <= Z; displayaxis++)
	{
		var internalaxis = axismap[displayaxis];
		textfield_group_add("frame_editor/look_at/" + axisnames[displayaxis], tl_edit.value[e_value.LOOK_AT_OFFSET_X + internalaxis], def[internalaxis], offsetactions[internalaxis], internalaxis, tab.constraints.tbx_look_at_offset[displayaxis])
	}
	tab_control_textfield_group(true)
	draw_textfield_group("frame_editor/look_at/offset", dx, dy, dw, 0.1, -no_limit, no_limit, snapval, true, true, 1)
	tab_next()
	
	tab_collapse_end()
}
