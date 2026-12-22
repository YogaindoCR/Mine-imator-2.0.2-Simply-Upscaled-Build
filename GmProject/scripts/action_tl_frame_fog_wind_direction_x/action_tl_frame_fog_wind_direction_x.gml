function action_tl_frame_fog_wind_direction_x(value, add)
{
	tl_value_set_start(action_tl_frame_fog_wind_direction_x, true)
	tl_value_set(e_value.FOG_WIND_DIRECTION_X, value, add)
	tl_value_set_done()
}