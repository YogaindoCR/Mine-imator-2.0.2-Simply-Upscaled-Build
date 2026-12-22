function action_tl_frame_fog_noise_detail(value, add)
{
	tl_value_set_start(action_tl_frame_fog_noise_detail, true)
	tl_value_set(e_value.FOG_NOISE_DETAIL, value / 100, add)
	tl_value_set_done()
}