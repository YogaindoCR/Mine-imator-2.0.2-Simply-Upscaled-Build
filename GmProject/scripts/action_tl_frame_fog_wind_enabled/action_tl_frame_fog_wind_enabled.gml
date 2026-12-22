function action_tl_frame_fog_wind_enabled(value)
{
	tl_value_set_start(action_tl_frame_fog_wind_enabled, true)
	tl_value_set(e_value.FOG_WIND_ENABLED, value, false)
	tl_value_set_done()
}