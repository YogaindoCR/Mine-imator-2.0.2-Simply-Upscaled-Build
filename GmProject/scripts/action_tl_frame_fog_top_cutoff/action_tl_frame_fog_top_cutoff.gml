function action_tl_frame_fog_top_cutoff(value, add)
{
	tl_value_set_start(action_tl_frame_fog_top_cutoff, true)
	tl_value_set(e_value.FOG_TOP_CUTOFF, value, add)
	tl_value_set_done()
}