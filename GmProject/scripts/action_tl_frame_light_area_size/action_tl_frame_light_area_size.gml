function action_tl_frame_light_area_size(value, add)
{
	var valueid = e_value.LIGHT_AREA_SIZE_X;
	if (axis_edit = Z)
		valueid = e_value.LIGHT_AREA_SIZE_Z

	tl_value_set_start(action_tl_frame_light_area_size, true)
	tl_value_set(valueid, value, add)
	tl_value_set_done()
}