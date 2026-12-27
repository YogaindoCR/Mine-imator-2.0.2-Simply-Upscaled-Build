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
		tab_control_menu()
		draw_button_menu("frame_editor/modifier_list_effects", e_menu.LIST, dx, dy, dw, 24, null, text_get("frame_editor/modifier_list"), action_tl_select_single)
		tab_next()
		return 0
	}

	if (tl_edit.modifier_type != e_modifier.FRAMESKIP && tl_edit.modifier_type != e_modifier.SHAKE)
		return 0

	if (tl_edit.modifier_type = e_modifier.FRAMESKIP)
	{
	tab_control_switch()
	draw_switch("frame_editor/modifier/frame_skip", dx, dy, tl_edit.value[e_value.MODIFIER_FRAMESKIP], action_tl_frame_modifier_frameskip)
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
	draw_button_collapse("frame_editor/modifier/shake", collapse_map[?"frame_editor/modifier/shake"], action_tl_frame_modifier_shake, tl_edit.value[e_value.MODIFIER_SHAKE], "frame_editor/modifier/shake")
	tab_next()
	if (collapse_map[?"frame_editor/modifier/shake"] && tl_edit.value[e_value.MODIFIER_SHAKE])
	{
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
		
		tab_collapse_end()
	}
	}
}
