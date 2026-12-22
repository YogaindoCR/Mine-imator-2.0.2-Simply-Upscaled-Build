function action_tl_frame_fog_top_cutoff_softness(value, add)
{
	tl_value_set_start(action_tl_frame_fog_top_cutoff_softness, true)
	tl_value_set(e_value.FOG_TOP_CUTOFF_SOFTNESS, value / 100, add)
	tl_value_set_done()
}