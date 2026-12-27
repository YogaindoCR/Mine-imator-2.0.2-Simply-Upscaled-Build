function tl_value_set_done()
{
	// Apply edited modifiers to their targets
	with (obj_timeline)
		if ((frame_inline_target != null ? id = frame_inline_target : selected) && type = e_tl_type.MODIFIER && parent != app)
			tl_modifier_apply(parent)
	
	with (app)
	{
		tl_update_matrix()
		
		// Record keyframes, advance the marker and key the selected timelines
		if (timeline_record_keyframes && !timeline_playing)
		{
			timeline_marker = max(0, timeline_marker + timeline_record_keyframes_frames)
			timeline_marker_previous = timeline_marker - timeline_record_keyframes_frames
			action_tl_keyframes_create()
			app_update_tl_edit()
		}
	}
}
