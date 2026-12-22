function action_tl_frame_fog_ramp_high(color)
{
	tl_value_set_start(action_tl_frame_fog_ramp_high, true)
	tl_value_set(e_value.FOG_RAMP_HIGH, color, false)
	tl_value_set_done()
}