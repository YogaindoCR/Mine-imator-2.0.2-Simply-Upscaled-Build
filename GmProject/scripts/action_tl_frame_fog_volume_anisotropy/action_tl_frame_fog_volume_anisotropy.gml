function action_tl_frame_fog_volume_anisotropy(value, add)
{
	tl_value_set_start(action_tl_frame_fog_volume_anisotropy, true)
	tl_value_set(e_value.FOG_VOLUME_ANISOTROPY, value / 100, add)
	tl_value_set_done()
}