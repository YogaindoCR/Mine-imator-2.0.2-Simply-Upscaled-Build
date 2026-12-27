/// tab_frame_editor_bend_ik()
function tab_frame_editor_bend_ik()
{
	if (tl_edit.type != e_tl_type.MODIFIER || tl_edit.modifier_type != e_modifier.BEND_IK || tl_edit.parent.model_part = null || tl_edit.parent.model_part.bend_part = null)
		return 0

	tab_control_switch()
	draw_button_collapse("frame_editor/bend_ik", collapse_map[?"frame_editor/bend_ik"], null, true, "frame_editor/bend_ik", "frame_editor/bend_ik/tip")
	tab_next()
	if (collapse_map[?"frame_editor/bend_ik"])
	{
		tab_collapse_start()
		var content_text;
		if (tl_edit.value[e_value.BEND_IK_TARGET] != null)
			content_text = tl_edit.value[e_value.BEND_IK_TARGET].display_name
		else
			content_text = text_get("list/none")
		tab_control_menu()
		draw_button_menu("frame_editor/bend_ik/target", e_menu.TIMELINE, dx, dy, dw, 24, tl_edit.value[e_value.BEND_IK_TARGET], content_text, action_tl_frame_bend_ik_target)
		tab_next()
		tab_control_dragger()
		draw_dragger("frame_editor/bend_ik/influence", dx, dy, dragger_width, round(tl_edit.value[e_value.BEND_IK_INFLUENCE] * 100), 1, 0, 100, 100, 1, tab.constraints.tbx_bend_ik_influence, action_tl_frame_bend_ik_influence, null, true, tl_edit.value[e_value.BEND_IK_TARGET] = null)
		tab_next()
		tab_collapse_end()
	}
}
