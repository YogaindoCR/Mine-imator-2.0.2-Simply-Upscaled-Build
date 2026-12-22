function action_tl_frame_fog_noise_distortion(value, add)
{
	tl_value_set_start(action_tl_frame_fog_noise_distortion, true)
	tl_value_set(e_value.FOG_NOISE_DISTORTION, value, add)
	tl_value_set_done()
}