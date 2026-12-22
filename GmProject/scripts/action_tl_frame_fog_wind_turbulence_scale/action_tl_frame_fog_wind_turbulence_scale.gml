function action_tl_frame_fog_wind_turbulence_scale(value, add)
{
	tl_value_set_start(action_tl_frame_fog_wind_turbulence_scale, true)
	tl_value_set(e_value.FOG_WIND_TURBULENCE_SCALE, value, add)
	tl_value_set_done()
}