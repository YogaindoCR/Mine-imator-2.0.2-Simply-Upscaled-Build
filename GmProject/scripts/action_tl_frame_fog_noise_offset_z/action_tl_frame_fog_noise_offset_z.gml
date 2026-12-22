function action_tl_frame_fog_noise_offset_z(value, add)
{
	tl_value_set_start(action_tl_frame_fog_noise_offset_z, true)
	tl_value_set(e_value.FOG_NOISE_OFFSET_Z, value, add)
	tl_value_set_done()
}