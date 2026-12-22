function action_tl_frame_fog_top_cutoff_noise_threshold(value, add)
{
	tl_value_set_start(action_tl_frame_fog_top_cutoff_noise_threshold, true)
	tl_value_set(e_value.FOG_TOP_CUTOFF_NOISE_THRESHOLD, value / 100, add)
	tl_value_set_done()
}