function action_tl_frame_fog_color_ramp_enabled(enabled)
{
	tl_value_set_start(action_tl_frame_fog_color_ramp_enabled, true)
	tl_value_set(e_value.FOG_COLOR_RAMP_ENABLED, enabled, false)
	tl_value_set_done()
}