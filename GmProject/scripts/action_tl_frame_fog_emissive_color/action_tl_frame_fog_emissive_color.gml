function action_tl_frame_fog_emissive_color(value)
{
	tl_value_set_start(action_tl_frame_fog_emissive_color, true)
	tl_value_set(e_value.FOG_EMISSIVE_COLOR, value, false)
	tl_value_set_done()
}