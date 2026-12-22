function action_tl_frame_fog_voxel_randomness(value, add)
{
	tl_value_set_start(action_tl_frame_fog_voxel_randomness, true)
	tl_value_set(e_value.FOG_VOXEL_RANDOMNESS, value / 100, add)
	tl_value_set_done()
}