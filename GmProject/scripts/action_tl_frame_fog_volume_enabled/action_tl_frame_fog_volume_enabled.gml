function action_tl_frame_fog_volume_enabled(enabled)
{
	tl_value_set_start(action_tl_frame_fog_volume_enabled, false)
	tl_value_set(e_value.FOG_VOLUME_ENABLED, enabled, false)
	tl_value_set_done()
}