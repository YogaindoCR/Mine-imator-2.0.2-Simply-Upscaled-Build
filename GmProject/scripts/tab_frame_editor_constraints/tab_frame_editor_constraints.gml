function tab_frame_editor_constraints()
{
	if (tl_edit.type != e_tl_type.MODIFIER)
	{
		if (!tl_edit.value_type[e_value_type.TRANSFORM])
			return 0

		tab_control_menu()
		draw_button_menu("frame_editor/modifier_add_constraints", e_menu.LIST, dx, dy, dw, 24, null, "+", action_tl_modifier_add)
		tab_next()
		tab_control_menu()
		draw_button_menu("frame_editor/modifier_list_constraints", e_menu.LIST, dx, dy, dw, 24, null, text_get("frame_editor/modifier_list"), action_tl_select_single)
		tab_next()
		return 0
	}

	if (tl_edit.modifier_type >= e_modifier.FRAMESKIP)
		return 0

	// Follow path
	tab_frame_editor_path()
	
	// Inverse kinematics
	tab_frame_editor_ik()
	tab_frame_editor_bend_ik()
	
	// Extra Contraints
	tab_frame_editor_look_at()
	tab_frame_editor_copy_constraints()
	tab_frame_editor_limit_constraints()
}

function tab_frame_editor_limit_constraints()
{
	if (tl_edit.type != e_tl_type.MODIFIER)
		return 0

	var axisnames = ["x", "y", "z"];
	var axismap = [X, (setting_z_is_up ? Y : Z), (setting_z_is_up ? Z : Y)];
	switch (tl_edit.modifier_type)
	{
		case e_modifier.LIMIT_POS:
			tab_frame_editor_limit_section("frame_editor/limit_position", e_value.LIMIT_POS_MIN_ENABLED_X, e_value.LIMIT_POS_MIN_X, e_value.LIMIT_POS_MAX_ENABLED_X, e_value.LIMIT_POS_MAX_X, action_tl_frame_limit_pos_min_enabled, action_tl_frame_limit_pos_min, action_tl_frame_limit_pos_max_enabled, action_tl_frame_limit_pos_max, tab.constraints.tbx_limit_pos_min, tab.constraints.tbx_limit_pos_max, axisnames, axismap)
			break
		case e_modifier.LIMIT_ROT:
			tab_frame_editor_limit_section("frame_editor/limit_rotation", e_value.LIMIT_ROT_MIN_ENABLED_X, e_value.LIMIT_ROT_MIN_X, e_value.LIMIT_ROT_MAX_ENABLED_X, e_value.LIMIT_ROT_MAX_X, action_tl_frame_limit_rot_min_enabled, action_tl_frame_limit_rot_min, action_tl_frame_limit_rot_max_enabled, action_tl_frame_limit_rot_max, tab.constraints.tbx_limit_rot_min, tab.constraints.tbx_limit_rot_max, axisnames, axismap)
			break
		case e_modifier.LIMIT_BEND:
			tab_frame_editor_limit_section("frame_editor/limit_bend", e_value.LIMIT_BEND_MIN_ENABLED_X, e_value.LIMIT_BEND_MIN_X, e_value.LIMIT_BEND_MAX_ENABLED_X, e_value.LIMIT_BEND_MAX_X, action_tl_frame_limit_bend_min_enabled, action_tl_frame_limit_bend_min, action_tl_frame_limit_bend_max_enabled, action_tl_frame_limit_bend_max, tab.constraints.tbx_limit_bend_min, tab.constraints.tbx_limit_bend_max, axisnames, axismap)
			break
		case e_modifier.LIMIT_SCALE:
			tab_frame_editor_limit_section("frame_editor/limit_scale", e_value.LIMIT_SCALE_MIN_ENABLED_X, e_value.LIMIT_SCALE_MIN_X, e_value.LIMIT_SCALE_MAX_ENABLED_X, e_value.LIMIT_SCALE_MAX_X, action_tl_frame_limit_scale_min_enabled, action_tl_frame_limit_scale_min, action_tl_frame_limit_scale_max_enabled, action_tl_frame_limit_scale_max, tab.constraints.tbx_limit_scale_min, tab.constraints.tbx_limit_scale_max, axisnames, axismap)
			break
	}
}

function tab_frame_editor_limit_section(name, minenabled, minvalue, maxenabled, maxvalue, actionminenabled, actionmin, actionmaxenabled, actionmax, tbxmin, tbxmax, axisnames, axismap)
{
	tab_control_switch()
	draw_button_collapse(name, collapse_map[?name], null, true, name)
	tab_next()

	if (!collapse_map[?name])
		return 0

	tab_collapse_start()

	for (var axis = X; axis <= Z; axis++)
	{
		var internalaxis = axismap[axis];
		togglebutton_add(name + "/minimum_enabled/" + axisnames[axis], null, !tl_edit.value[minenabled + internalaxis], tl_edit.value[minenabled + internalaxis], actionminenabled, internalaxis)
	}
	tab_control_togglebutton()
	draw_togglebutton(name + "/minimum_enabled", dx, dy)
	tab_next()

	for (var axis = X; axis <= Z; axis++)
	{
		var internalaxis = axismap[axis];
		textfield_group_add(name + "/minimum/" + axisnames[axis], tl_edit.value[minvalue + internalaxis], 0, actionmin, internalaxis, tbxmin[axis], null, 1)
	}
	tab_control_textfield_group(false)
	draw_textfield_group(name + "/minimum_value", dx, dy, dw, null, -no_limit, no_limit, snap_min, false, true, 1)
	tab_next()

	for (var axis = X; axis <= Z; axis++)
	{
		var internalaxis = axismap[axis];
		togglebutton_add(name + "/maximum_enabled/" + axisnames[axis], null, !tl_edit.value[maxenabled + internalaxis], tl_edit.value[maxenabled + internalaxis], actionmaxenabled, internalaxis)
	}
	tab_control_togglebutton()
	draw_togglebutton(name + "/maximum_enabled", dx, dy)
	tab_next()

	for (var axis = X; axis <= Z; axis++)
	{
		var internalaxis = axismap[axis];
		textfield_group_add(name + "/maximum/" + axisnames[axis], tl_edit.value[maxvalue + internalaxis], 0, actionmax, internalaxis, tbxmax[axis], null, 1)
	}
	tab_control_textfield_group(false)
	draw_textfield_group(name + "/maximum_value", dx, dy, dw, null, -no_limit, no_limit, snap_min, false, true, 1)
	tab_next()

	tab_collapse_end()
}
