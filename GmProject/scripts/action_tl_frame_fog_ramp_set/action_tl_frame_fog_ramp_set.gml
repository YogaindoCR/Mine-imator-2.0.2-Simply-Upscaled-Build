function action_tl_frame_fog_ramp_set(valueId, rampValue)
{
	tl_value_set_start(action_tl_frame_fog_ramp_set, true)
	tl_value_set(valueId, rampValue, false)
	tl_value_set_done()
}