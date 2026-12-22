function action_tl_frame_fog_wind_turbulence(value, add)
{
	tl_value_set_start(action_tl_frame_fog_wind_turbulence, true)
	tl_value_set(e_value.FOG_WIND_TURBULENCE, value / 100, add)
	tl_value_set_done()
}