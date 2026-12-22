function action_tl_frame_fog_volume_edge(value, add)
{
	tl_value_set_start(action_tl_frame_fog_volume_edge, true)
	tl_value_set(e_value.FOG_VOLUME_EDGE, value / 100, add)
	tl_value_set_done()
}