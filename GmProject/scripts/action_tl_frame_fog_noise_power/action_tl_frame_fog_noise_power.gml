function action_tl_frame_fog_noise_power(value, add)
{
	tl_value_set_start(action_tl_frame_fog_noise_power, true)
	tl_value_set(e_value.FOG_NOISE_POWER, value, add)
	tl_value_set_done()
}