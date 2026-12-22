function action_tl_frame_fog_scale_mode(mode)
{
	tl_value_set_start(action_tl_frame_fog_scale_mode, true)
	tl_value_set(e_value.FOG_SCALE_MODE, mode, false)
	tl_value_set_done()
}