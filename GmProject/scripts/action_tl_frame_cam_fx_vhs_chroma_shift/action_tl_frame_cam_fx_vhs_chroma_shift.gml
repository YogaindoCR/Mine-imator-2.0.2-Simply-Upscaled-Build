function action_tl_frame_cam_fx_vhs_chroma_shift(value, add)
{
	tl_value_set_start(action_tl_frame_cam_fx_vhs_chroma_shift, true)
	tl_value_set(e_value.CAM_FX_VHS_CHROMA_SHIFT, value / 100, add)
	tl_value_set_done()
}
