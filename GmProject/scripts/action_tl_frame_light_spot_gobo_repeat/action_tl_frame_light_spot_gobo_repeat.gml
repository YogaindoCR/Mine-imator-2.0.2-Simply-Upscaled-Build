function action_tl_frame_light_spot_gobo_repeat(value, add)
{
	tl_value_set_start(action_tl_frame_light_spot_gobo_repeat, true)
	tl_value_set(e_value.LIGHT_SPOT_GOBO_H_REPEAT + axis_edit, value, add)
	tl_value_set_done()
}