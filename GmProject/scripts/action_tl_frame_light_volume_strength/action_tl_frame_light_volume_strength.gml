function action_tl_frame_light_volume_strength(value, add)
{
	tl_value_set_start(action_tl_frame_light_volume_strength, true)
	tl_value_set(e_value.LIGHT_VOLUME_STRENGTH, value / 100, add)
	tl_value_set_done()
}