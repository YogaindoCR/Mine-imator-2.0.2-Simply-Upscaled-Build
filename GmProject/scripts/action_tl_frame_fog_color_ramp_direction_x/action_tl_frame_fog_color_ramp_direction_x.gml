function action_tl_frame_fog_color_ramp_direction_x(value, add)
{
	tl_value_set_start(action_tl_frame_fog_color_ramp_direction_x, true)
	tl_value_set(e_value.FOG_COLOR_RAMP_DIRECTION_X, value, add)
	tl_value_set_done()
}