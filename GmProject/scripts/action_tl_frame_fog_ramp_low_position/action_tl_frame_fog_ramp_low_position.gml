function action_tl_frame_fog_ramp_low_position(value, add)
{
	tl_value_set_start(action_tl_frame_fog_ramp_low_position, true)
	var position = add ? tl_edit.value[e_value.FOG_RAMP_LOW_POSITION] + value : value
	position = clamp(position, 0, max(0, tl_edit.value[e_value.FOG_RAMP_HIGH_POSITION] - 0.01))
	tl_value_set(e_value.FOG_RAMP_LOW_POSITION, position, false)
	tl_value_set_done()
}