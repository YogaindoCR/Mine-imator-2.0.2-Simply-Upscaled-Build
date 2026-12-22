function action_tl_frame_fog_color_ramp_interpolation(interpolation)
{
	tl_value_set_start(action_tl_frame_fog_color_ramp_interpolation, true)
	tl_value_set(e_value.FOG_COLOR_RAMP_INTERPOLATION, interpolation, false)
	tl_value_set_done()
}