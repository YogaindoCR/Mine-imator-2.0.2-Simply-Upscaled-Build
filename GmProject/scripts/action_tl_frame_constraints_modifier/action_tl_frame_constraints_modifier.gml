/// Timeline constraint value actions
function action_tl_frame_look_at_target(target) { tl_value_set_start(action_tl_frame_look_at_target, false); tl_value_set(e_value.LOOK_AT_TARGET, target, false); tl_value_set_done() }
function action_tl_frame_look_at_blend(value, add) { tl_value_set_start(action_tl_frame_look_at_blend, true); tl_value_set(e_value.LOOK_AT_BLEND, value / 100, add); tl_value_set_done() }
function action_tl_frame_copy_pos_blend(value, add) { tl_value_set_start(action_tl_frame_copy_pos_blend, true); tl_value_set(e_value.COPY_POS_BLEND, value / 100, add); tl_value_set_done() }
function action_tl_frame_copy_rot_blend(value, add) { tl_value_set_start(action_tl_frame_copy_rot_blend, true); tl_value_set(e_value.COPY_ROT_BLEND, value / 100, add); tl_value_set_done() }
function action_tl_frame_copy_scale_target(target) { tl_value_set_start(action_tl_frame_copy_scale_target, false); tl_value_set(e_value.SCALE_TARGET, target, false); tl_value_set_done() }
function action_tl_frame_copy_scale_blend(value, add) { tl_value_set_start(action_tl_frame_copy_scale_blend, true); tl_value_set(e_value.COPY_SCALE_BLEND, value / 100, add); tl_value_set_done() }
function action_tl_frame_look_at_offset_x(value, add) { tl_value_set_start(action_tl_frame_look_at_offset_x, true); tl_value_set(e_value.LOOK_AT_OFFSET_X, value, add); tl_value_set_done() }
function action_tl_frame_look_at_offset_y(value, add) { tl_value_set_start(action_tl_frame_look_at_offset_y, true); tl_value_set(e_value.LOOK_AT_OFFSET_Y, value, add); tl_value_set_done() }
function action_tl_frame_look_at_offset_z(value, add) { tl_value_set_start(action_tl_frame_look_at_offset_z, true); tl_value_set(e_value.LOOK_AT_OFFSET_Z, value, add); tl_value_set_done() }
function action_tl_frame_copy_pos_x(value) { tl_value_set_start(action_tl_frame_copy_pos_x, false); tl_value_set(e_value.COPY_POS_X, value, false); tl_value_set_done() }
function action_tl_frame_copy_pos_y(value) { tl_value_set_start(action_tl_frame_copy_pos_y, false); tl_value_set(e_value.COPY_POS_Y, value, false); tl_value_set_done() }
function action_tl_frame_copy_pos_z(value) { tl_value_set_start(action_tl_frame_copy_pos_z, false); tl_value_set(e_value.COPY_POS_Z, value, false); tl_value_set_done() }
function action_tl_frame_copy_pos_child(value) { tl_value_set_start(action_tl_frame_copy_pos_child, false); tl_value_set(e_value.COPY_POS_CHILD, value, false); tl_value_set_done() }
function action_tl_frame_copy_pos_bend(value) { tl_value_set_start(action_tl_frame_copy_pos_bend, false); tl_value_set(e_value.COPY_POS_BEND, value, false); tl_value_set_done() }
function action_tl_frame_copy_pos_offset_x(value, add) { tl_value_set_start(action_tl_frame_copy_pos_offset_x, true); tl_value_set(e_value.COPY_POS_OFFSET_X, value, add); tl_value_set_done() }
function action_tl_frame_copy_pos_offset_y(value, add) { tl_value_set_start(action_tl_frame_copy_pos_offset_y, true); tl_value_set(e_value.COPY_POS_OFFSET_Y, value, add); tl_value_set_done() }
function action_tl_frame_copy_pos_offset_z(value, add) { tl_value_set_start(action_tl_frame_copy_pos_offset_z, true); tl_value_set(e_value.COPY_POS_OFFSET_Z, value, add); tl_value_set_done() }
function action_tl_frame_copy_rot_x(value) { tl_value_set_start(action_tl_frame_copy_rot_x, false); tl_value_set(e_value.COPY_ROT_X, value, false); tl_value_set_done() }
function action_tl_frame_copy_rot_y(value) { tl_value_set_start(action_tl_frame_copy_rot_y, false); tl_value_set(e_value.COPY_ROT_Y, value, false); tl_value_set_done() }
function action_tl_frame_copy_rot_z(value) { tl_value_set_start(action_tl_frame_copy_rot_z, false); tl_value_set(e_value.COPY_ROT_Z, value, false); tl_value_set_done() }
function action_tl_frame_copy_rot_bend(value) { tl_value_set_start(action_tl_frame_copy_rot_bend, false); tl_value_set(e_value.COPY_ROT_BEND, value, false); tl_value_set_done() }
function action_tl_frame_copy_rot_offset_x(value, add) { tl_value_set_start(action_tl_frame_copy_rot_offset_x, true); tl_value_set(e_value.COPY_ROT_OFFSET_X, value, add); tl_value_set_done() }
function action_tl_frame_copy_rot_offset_y(value, add) { tl_value_set_start(action_tl_frame_copy_rot_offset_y, true); tl_value_set(e_value.COPY_ROT_OFFSET_Y, value, add); tl_value_set_done() }
function action_tl_frame_copy_rot_offset_z(value, add) { tl_value_set_start(action_tl_frame_copy_rot_offset_z, true); tl_value_set(e_value.COPY_ROT_OFFSET_Z, value, add); tl_value_set_done() }
function action_tl_frame_copy_scale_x(value) { tl_value_set_start(action_tl_frame_copy_scale_x, false); tl_value_set(e_value.COPY_SCALE_X, value, false); tl_value_set_done() }
function action_tl_frame_copy_scale_y(value) { tl_value_set_start(action_tl_frame_copy_scale_y, false); tl_value_set(e_value.COPY_SCALE_Y, value, false); tl_value_set_done() }
function action_tl_frame_copy_scale_z(value) { tl_value_set_start(action_tl_frame_copy_scale_z, false); tl_value_set(e_value.COPY_SCALE_Z, value, false); tl_value_set_done() }
function action_tl_frame_copy_bend_target(target)
{
	if (target != null && (!instance_exists(target) || target = tl_edit || target = tl_edit.parent || target.type != e_tl_type.MODEL_PART || target.model_part = null || target.model_part.bend_part = null))
		return 0

	render_low_drawing = -1
	tl_value_set_start(action_tl_frame_copy_bend_target, true)
	tl_value_set(e_value.COPY_BEND_TARGET, target, false)

	if (target != null)
		for (var axis = X; axis <= Z; axis++)
			tl_value_set(e_value.COPY_BEND_OFFSET_X + axis, tl_edit.parent.value_inherit[e_value.BEND_ANGLE_X + axis] - target.value[e_value.BEND_ANGLE_X + axis], false)

	tl_value_set_done()
}
function action_tl_frame_copy_bend_axis(value) { tl_value_set_start(action_tl_frame_copy_bend_axis, false); tl_value_set(e_value.COPY_BEND_X + axis_edit, value, false); tl_value_set_done() }
function action_tl_frame_copy_bend_blend(value, add) { tl_value_set_start(action_tl_frame_copy_bend_blend, true); tl_value_set(e_value.COPY_BEND_BLEND, value / 100, add); tl_value_set_done() }
function action_tl_frame_copy_bend_offset(value, add) { tl_value_set_start(action_tl_frame_copy_bend_offset, true); tl_value_set(e_value.COPY_BEND_OFFSET_X + axis_edit, value, add); tl_value_set_done() }
function action_tl_frame_limit_clamp_transform(vid)
{
	if (self.id = noone || tl_edit.type = e_tl_type.MODIFIER)
		return 0

	var targets = ds_map_create()
	for (var t = 0; t < history_data.tl_set_amount; t++)
	{
		var target = save_id_find(history_data.tl_set_save_id[t])
		targets[?target.id] = target.value[vid]
	}
	for (var k = 0; k < history_data.kf_set_amount; k++)
	{
		var target = save_id_find(history_data.kf_set_tl_save_id[k]).keyframe_list[|history_data.kf_set_index[k]]
		targets[?target.id] = target.value[vid]
	}

	tl_value_set(vid, 0, false, false, targets)
	ds_map_destroy(targets)
}

function action_tl_frame_limit_pos_min_enabled(value) { tl_value_set_start(action_tl_frame_limit_pos_min_enabled, false); tl_value_set(e_value.LIMIT_POS_MIN_ENABLED_X + axis_edit, value, false); action_tl_frame_limit_clamp_transform(e_value.POS_X + axis_edit); tl_value_set_done() }
function action_tl_frame_limit_pos_min(value, add) { tl_value_set_start(action_tl_frame_limit_pos_min, true); tl_value_set(e_value.LIMIT_POS_MIN_X + axis_edit, value, add); action_tl_frame_limit_clamp_transform(e_value.POS_X + axis_edit); tl_value_set_done() }
function action_tl_frame_limit_pos_max_enabled(value) { tl_value_set_start(action_tl_frame_limit_pos_max_enabled, false); tl_value_set(e_value.LIMIT_POS_MAX_ENABLED_X + axis_edit, value, false); action_tl_frame_limit_clamp_transform(e_value.POS_X + axis_edit); tl_value_set_done() }
function action_tl_frame_limit_pos_max(value, add) { tl_value_set_start(action_tl_frame_limit_pos_max, true); tl_value_set(e_value.LIMIT_POS_MAX_X + axis_edit, value, add); action_tl_frame_limit_clamp_transform(e_value.POS_X + axis_edit); tl_value_set_done() }
function action_tl_frame_limit_rot_min_enabled(value) { tl_value_set_start(action_tl_frame_limit_rot_min_enabled, false); tl_value_set(e_value.LIMIT_ROT_MIN_ENABLED_X + axis_edit, value, false); action_tl_frame_limit_clamp_transform(e_value.ROT_X + axis_edit); tl_value_set_done() }
function action_tl_frame_limit_rot_min(value, add) { tl_value_set_start(action_tl_frame_limit_rot_min, true); tl_value_set(e_value.LIMIT_ROT_MIN_X + axis_edit, value, add); action_tl_frame_limit_clamp_transform(e_value.ROT_X + axis_edit); tl_value_set_done() }
function action_tl_frame_limit_rot_max_enabled(value) { tl_value_set_start(action_tl_frame_limit_rot_max_enabled, false); tl_value_set(e_value.LIMIT_ROT_MAX_ENABLED_X + axis_edit, value, false); action_tl_frame_limit_clamp_transform(e_value.ROT_X + axis_edit); tl_value_set_done() }
function action_tl_frame_limit_rot_max(value, add) { tl_value_set_start(action_tl_frame_limit_rot_max, true); tl_value_set(e_value.LIMIT_ROT_MAX_X + axis_edit, value, add); action_tl_frame_limit_clamp_transform(e_value.ROT_X + axis_edit); tl_value_set_done() }
function action_tl_frame_limit_bend_min_enabled(value) { tl_value_set_start(action_tl_frame_limit_bend_min_enabled, false); tl_value_set(e_value.LIMIT_BEND_MIN_ENABLED_X + axis_edit, value, false); action_tl_frame_limit_clamp_transform(e_value.BEND_ANGLE_X + axis_edit); tl_value_set_done() }
function action_tl_frame_limit_bend_min(value, add) { tl_value_set_start(action_tl_frame_limit_bend_min, true); tl_value_set(e_value.LIMIT_BEND_MIN_X + axis_edit, value, add); action_tl_frame_limit_clamp_transform(e_value.BEND_ANGLE_X + axis_edit); tl_value_set_done() }
function action_tl_frame_limit_bend_max_enabled(value) { tl_value_set_start(action_tl_frame_limit_bend_max_enabled, false); tl_value_set(e_value.LIMIT_BEND_MAX_ENABLED_X + axis_edit, value, false); action_tl_frame_limit_clamp_transform(e_value.BEND_ANGLE_X + axis_edit); tl_value_set_done() }
function action_tl_frame_limit_bend_max(value, add) { tl_value_set_start(action_tl_frame_limit_bend_max, true); tl_value_set(e_value.LIMIT_BEND_MAX_X + axis_edit, value, add); action_tl_frame_limit_clamp_transform(e_value.BEND_ANGLE_X + axis_edit); tl_value_set_done() }
function action_tl_frame_limit_scale_min_enabled(value) { tl_value_set_start(action_tl_frame_limit_scale_min_enabled, false); tl_value_set(e_value.LIMIT_SCALE_MIN_ENABLED_X + axis_edit, value, false); action_tl_frame_limit_clamp_transform(e_value.SCA_X + axis_edit); tl_value_set_done() }
function action_tl_frame_limit_scale_min(value, add) { tl_value_set_start(action_tl_frame_limit_scale_min, true); tl_value_set(e_value.LIMIT_SCALE_MIN_X + axis_edit, value, add); action_tl_frame_limit_clamp_transform(e_value.SCA_X + axis_edit); tl_value_set_done() }
function action_tl_frame_limit_scale_max_enabled(value) { tl_value_set_start(action_tl_frame_limit_scale_max_enabled, false); tl_value_set(e_value.LIMIT_SCALE_MAX_ENABLED_X + axis_edit, value, false); action_tl_frame_limit_clamp_transform(e_value.SCA_X + axis_edit); tl_value_set_done() }
function action_tl_frame_limit_scale_max(value, add) { tl_value_set_start(action_tl_frame_limit_scale_max, true); tl_value_set(e_value.LIMIT_SCALE_MAX_X + axis_edit, value, add); action_tl_frame_limit_clamp_transform(e_value.SCA_X + axis_edit); tl_value_set_done() }
function action_tl_frame_modifier_frameskip(value) { tl_value_set_start(action_tl_frame_modifier_frameskip, false); tl_value_set(e_value.MODIFIER_FRAMESKIP, value, false); tl_value_set_done() }
function action_tl_frame_modifier_frameskip_value(value, add) { tl_value_set_start(action_tl_frame_modifier_frameskip_value, true); tl_value_set(e_value.MODIFIER_FRAMESKIP_VALUE, value, add); tl_value_set_done() }
function action_tl_frame_modifier_shake(value) { tl_value_set_start(action_tl_frame_modifier_shake, false); tl_value_set(e_value.MODIFIER_SHAKE, value, false); tl_value_set_done() }
function action_tl_frame_modifier_shake_position(value) { tl_value_set_start(action_tl_frame_modifier_shake_position, false); tl_value_set(e_value.MODIFIER_SHAKE_POSITION, value, false); tl_value_set_done() }
function action_tl_frame_modifier_shake_rotation(value) { tl_value_set_start(action_tl_frame_modifier_shake_rotation, false); tl_value_set(e_value.MODIFIER_SHAKE_ROTATION, value, false); tl_value_set_done() }
function action_tl_frame_modifier_shake_bend(value) { tl_value_set_start(action_tl_frame_modifier_shake_bend, false); tl_value_set(e_value.MODIFIER_SHAKE_BEND, value, false); tl_value_set_done() }
function action_tl_frame_modifier_shake_speed(value, add) { tl_value_set_start(action_tl_frame_modifier_shake_speed, true); tl_value_set(e_value.MODIFIER_SHAKE_SPEED, value, add); tl_value_set_done() }
function action_tl_frame_modifier_shake_intensity(value, add) { tl_value_set_start(action_tl_frame_modifier_shake_intensity, true); tl_value_set(e_value.MODIFIER_SHAKE_INTENSITY, value, add); tl_value_set_done() }
function action_tl_frame_modifier_shake_position_power(value, add) { tl_value_set_start(action_tl_frame_modifier_shake_position_power, true); tl_value_set(e_value.MODIFIER_SHAKE_POSITION_POWER, value, add); tl_value_set_done() }
function action_tl_frame_modifier_shake_rotation_power(value, add) { tl_value_set_start(action_tl_frame_modifier_shake_rotation_power, true); tl_value_set(e_value.MODIFIER_SHAKE_ROTATION_POWER, value, add); tl_value_set_done() }
function action_tl_frame_modifier_shake_bend_power(value, add) { tl_value_set_start(action_tl_frame_modifier_shake_bend_power, true); tl_value_set(e_value.MODIFIER_SHAKE_BEND_POWER, value, add); tl_value_set_done() }
function action_tl_frame_modifier_shake_offset(value, add) { tl_value_set_start(action_tl_frame_modifier_shake_offset, true); tl_value_set(e_value.MODIFIER_SHAKE_OFFSET, value, add); tl_value_set_done() }
function action_tl_frame_modifier_shake_offset_automatic(value) { tl_value_set_start(action_tl_frame_modifier_shake_offset_automatic, false); tl_value_set(e_value.MODIFIER_SHAKE_OFFSET_AUTOMATIC, value, false); tl_value_set_done() }
function action_tl_frame_modifier_shake_keyframe_influence(value, add) { tl_value_set_start(action_tl_frame_modifier_shake_keyframe_influence, true); tl_value_set(e_value.MODIFIER_SHAKE_KEYFRAME_INFLUENCE, value / 100, add); tl_value_set_done() }
