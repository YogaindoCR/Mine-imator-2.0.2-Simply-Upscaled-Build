function action_tl_frame_cam_fx_dof_pick()
{
	action_tl_play_break()
	frame_depth_owner = frame_inline_owner
	frame_depth_target = frame_inline_target
	frame_depth_save_id = save_id_get(frame_inline_target)
	
	window_busy = "pick_depth"
}
