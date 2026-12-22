function action_tl_frame_fog_ramp_low(color)
{
	tl_value_set_start(action_tl_frame_fog_ramp_low, true)
	tl_value_set(e_value.FOG_RAMP_LOW, color, false)
	tl_value_set_done()
}