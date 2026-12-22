function action_tl_frame_fog_noise_offset_y(value, add)
{
	tl_value_set_start(action_tl_frame_fog_noise_offset_y, true)
	tl_value_set(e_value.FOG_NOISE_OFFSET_Y, value, add)
	tl_value_set_done()
}