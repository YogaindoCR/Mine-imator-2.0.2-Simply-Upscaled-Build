function action_tl_frame_fog_voxel_size(value, add)
{
	tl_value_set_start(action_tl_frame_fog_voxel_size, true)
	tl_value_set(e_value.FOG_VOXEL_SIZE, value, add)
	tl_value_set_done()
}