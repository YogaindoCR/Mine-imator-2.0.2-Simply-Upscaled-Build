function action_tl_frame_fog_density_path(path)
{
	tl_value_set_start(action_tl_frame_fog_density_path, true)
	tl_value_set(e_value.FOG_DENSITY_PATH, path, false)
	tl_value_set_done()
}