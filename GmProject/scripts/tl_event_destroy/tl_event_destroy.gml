/// @desc Destroy event of timelines.

function tl_event_destroy()
{
	plane_video_free()
	if (frame_editor_textboxes != null)
	{
		for (var key = ds_map_find_first(frame_editor_textboxes); !is_undefined(key); key = ds_map_find_next(frame_editor_textboxes, key))
		{
			var textbox = frame_editor_textboxes[?key];
			if (window_focus = string(textbox))
				window_focus = ""
			with (textbox)
				instance_destroy()
		}
		ds_map_destroy(frame_editor_textboxes)
	}

	if (obj_edit = id)
	{
		obj_edit = null
		with (app)
			tab_close(object_editor)
	}

	if (!delete_ready)
		tl_remove_clean()
}
