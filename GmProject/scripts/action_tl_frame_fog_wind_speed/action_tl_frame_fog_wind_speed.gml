function action_tl_frame_fog_wind_speed(value, add)
{
	tl_value_set_start(action_tl_frame_fog_wind_speed, true)
	tl_value_set(e_value.FOG_WIND_SPEED, value, add)
	tl_value_set_done()
}