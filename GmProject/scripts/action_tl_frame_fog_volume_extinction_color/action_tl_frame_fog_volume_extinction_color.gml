function action_tl_frame_fog_volume_extinction_color(color)
{
	tl_value_set_start(action_tl_frame_fog_volume_extinction_color, true)
	tl_value_set(e_value.FOG_VOLUME_EXTINCTION_COLOR, color, false)
	tl_value_set_done()
}