/// @arg view
/// @arg camera
/// CppGen VarType view_pick_raycast_result

function view_pick_depth(view, cam)
{
	if (window_busy != "pick_depth" || !content_mouseon)
		return 0

	mouse_cursor = cr_none
	if (!mouse_left_pressed || view.surface_width <= 0 || view.surface_height <= 0)
		return 0

	var view_pick_raycast_result, viewdepth;
	view_pick_raycast_result = view_raycast(view, mouse_x - content_x, mouse_y - content_y)
	viewdepth = project_render_distance

	if (view_pick_raycast_result[e_raycast.HIT])
	{
		if (!cam)
		{
			var focuscam, focuspos;
			focuscam = view_second.camera = view_camera_active ? timeline_camera : view_second.camera
			focuspos = view.surface_cam_from
			
			if (view_second.show && instance_exists(focuscam))
				focuspos = focuscam.world_pos

			viewdepth = clamp(round(point3D_distance(view_pick_raycast_result[e_raycast.POSITION], focuspos)), 0, project_render_distance)
		}
		else
			viewdepth = clamp(round(view_pick_raycast_result[e_raycast.DEPTH]), 0, project_render_distance)
	}

	if (frame_depth_target = null || (frame_editor_inline_valid(frame_depth_owner, frame_depth_target) && save_id_get(frame_depth_target) = frame_depth_save_id))
	{
		if (frame_depth_target != null)
			frame_editor_inline_begin(frame_depth_owner, frame_depth_target)
		camera_effect_type_edit = e_cam_fx.DOF
		action_tl_frame_cam_fx_dof_pick_depth(viewdepth)
		camera_effect_type_edit = null
		if (frame_depth_target != null)
			frame_editor_inline_end()
	}
	else
		log("Inline edit cancelled", "The selected item is no longer available")

	render_samples = -1
}
