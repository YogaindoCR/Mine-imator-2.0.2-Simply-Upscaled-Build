function action_tl_frame_fog_noise_seed(value, add)
{
	tl_value_set_start(action_tl_frame_fog_noise_seed, true)
	tl_value_set(e_value.FOG_NOISE_SEED, value, add)
	tl_value_set_done()
}