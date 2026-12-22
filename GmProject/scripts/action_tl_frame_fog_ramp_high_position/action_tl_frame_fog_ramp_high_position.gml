function action_tl_frame_fog_ramp_high_position(value, add)
{
	tl_value_set_start(action_tl_frame_fog_ramp_high_position, true)
	var position = add ? tl_edit.value[e_value.FOG_RAMP_HIGH_POSITION] + value : value
	position = clamp(position, min(1, tl_edit.value[e_value.FOG_RAMP_LOW_POSITION] + 0.01), 1)
	tl_value_set(e_value.FOG_RAMP_HIGH_POSITION, position, false)
	tl_value_set_done()
}