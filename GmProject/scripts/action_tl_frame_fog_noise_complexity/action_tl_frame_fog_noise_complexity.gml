function action_tl_frame_fog_noise_complexity(value, add)
{
	tl_value_set_start(action_tl_frame_fog_noise_complexity, true)
	tl_value_set(e_value.FOG_NOISE_COMPLEXITY, value, add)
	tl_value_set_done()
}