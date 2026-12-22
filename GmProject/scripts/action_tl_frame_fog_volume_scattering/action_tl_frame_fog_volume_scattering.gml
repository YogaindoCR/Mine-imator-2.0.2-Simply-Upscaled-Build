function action_tl_frame_fog_volume_scattering(value, add)
{
	tl_value_set_start(action_tl_frame_fog_volume_scattering, true)
	tl_value_set(e_value.FOG_VOLUME_SCATTERING, value / 100, add)
	tl_value_set_done()
}