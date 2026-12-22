function action_tl_frame_fog_noise_scale(value, add)
{
	tl_value_set_start(action_tl_frame_fog_noise_scale, true)
	tl_value_set(e_value.FOG_NOISE_SCALE, value, add)
	tl_value_set_done()
}