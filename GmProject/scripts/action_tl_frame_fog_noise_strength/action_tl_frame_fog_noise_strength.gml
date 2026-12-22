function action_tl_frame_fog_noise_strength(value, add)
{
	tl_value_set_start(action_tl_frame_fog_noise_strength, true)
	tl_value_set(e_value.FOG_NOISE_STRENGTH, value / 100, add)
	tl_value_set_done()
}