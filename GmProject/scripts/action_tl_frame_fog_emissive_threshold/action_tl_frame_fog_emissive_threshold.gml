function action_tl_frame_fog_emissive_threshold(value, add)
{
	tl_value_set_start(action_tl_frame_fog_emissive_threshold, true)
	tl_value_set(e_value.FOG_EMISSIVE_THRESHOLD, value / 100, add)
	tl_value_set_done()
}