function action_tl_frame_cam_fx_vhs_scanlines(value, add)
{
	tl_value_set_start(action_tl_frame_cam_fx_vhs_scanlines, true)
	tl_value_set(e_value.CAM_FX_VHS_SCANLINES, value / 100, add)
	tl_value_set_done()
}
