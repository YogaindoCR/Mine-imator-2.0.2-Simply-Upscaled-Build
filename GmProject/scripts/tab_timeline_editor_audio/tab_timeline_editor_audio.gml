function tab_timeline_editor_audio()
{
	tab_control_button_label()
	if (draw_button_label("timeline_editor/add_sound", floor(dx + dw/2), dy, null, icons.VOLUME, e_button.FILLED, null, e_anchor.CENTER))
	{
		bench_show_ani_type = "show"
		bench_open = true	
		bench_tab_select(e_bench_tab.SOUND)
	}
	tab_next()
	tab_control_button_label()
	if (draw_button_label("library/media/settings", floor(dx + dw/2), dy, null, icons.VOLUME, e_button.NORMAL, null, e_anchor.CENTER))
	{
		tab_show(properties, true)
		properties.library.show = true
	}
	tab_next()
}

function tab_library_media(tl)
{
	tab_control(24)
	draw_label(text_get("library/media/settings") + ": " + tl.display_name, dx, dy)
	tab_next()

	if (tl.type = e_tl_type.SURFACE)
	{
		tab_control_dragger()
		draw_dragger("library/media/start", dx, dy, dragger_width, tl.video_start, 0.01, 0, no_limit, 0, 0.01, tab.library.tbx_video_start, action_tl_video_start)
		tab_next()
		tab_control_dragger()
		draw_dragger("library/media/volume", dx, dy, dragger_width, tl.video_volume * 100, 0.1, 0, 100, 100, 1, tab.library.tbx_video_volume, action_tl_video_volume)
		tab_next()
		tab_control_checkbox()
		draw_checkbox("library/media/loop", dx, dy, tl.video_loop, action_tl_video_loop)
		tab_next()
	}
	tab_control_checkbox()
	draw_checkbox("library/media/spatial", dx, dy, tl.type = e_tl_type.AUDIO_TRACK ? tl.audio_spatial : tl.video_spatial, action_tl_audio_spatial)
	tab_next()
	if ((tl.type = e_tl_type.AUDIO_TRACK && tl.audio_spatial) || (tl.type = e_tl_type.SURFACE && tl.video_spatial))
	{
		tab_control_dragger()
		draw_dragger("library/media/radius", dx, dy, dragger_width, tl.audio_radius, 1, 0.01, no_limit, 256, 0.01, tab.library.tbx_audio_radius, action_tl_audio_radius)
		tab_next()
		tab_control_dragger()
		draw_dragger("library/media/falloff", dx, dy, dragger_width, tl.audio_falloff, 0.01, 0.01, 16, 1, 0.01, tab.library.tbx_audio_falloff, action_tl_audio_falloff)
		tab_next()
	}
}

function tl_media_setting(field, val, add, script)
{
	var hobj;
	if (history_undo || history_redo)
	{
		hobj = history_data
		field = hobj.media_field
		for (var i = 0; i < hobj.save_var_amount; i++)
		{
			with (save_id_find(hobj.save_var_save_id[i]))
			{
				tl_media_set(field, history_undo ? hobj.save_var_old_value[i] : hobj.save_var_new_value[i])
				tl_update_value_types()
				tl_update_values()
				update_matrix = true
			}
		}
	}
	else
	{
		hobj = history_save_var_start(script, true)
		hobj.media_field = field
		with (obj_timeline)
		{
			if (!selected || (type != e_tl_type.AUDIO_TRACK && type != e_tl_type.SURFACE))
				continue
			if ((string_copy(field, 1, 6) = "video_" && type != e_tl_type.SURFACE) ||
				(field = "audio_spatial" && type != e_tl_type.AUDIO_TRACK))
				continue
			var prev, next;
			prev = tl_media_get(field)
			next = add ? prev + val : val
			if (field = "audio_radius" || field = "audio_falloff")
				next = max(0.01, next)
			else if (field = "video_start")
				next = max(0, next)
			else if (field = "video_volume")
				next = clamp(next, 0, 1)
			with (hobj)
				history_save_var(other.id, prev, next)
			tl_media_set(field, next)
			tl_update_value_types()
			tl_update_values()
			update_matrix = true
		}
	}
	tl_update_matrix()
	app_update_tl_edit()
	view_changed()
}

function action_tl_audio_spatial(enabled)
{
	var field;
	field = (history_undo || history_redo) ? history_data.media_field : (tl_edit.type = e_tl_type.SURFACE ? "video_spatial" : "audio_spatial")
	tl_media_setting(field, enabled, false, action_tl_audio_spatial)
}
function action_tl_audio_radius(val, add)
{
	tl_media_setting("audio_radius", val, add, action_tl_audio_radius)
}
function action_tl_audio_falloff(val, add)
{
	tl_media_setting("audio_falloff", val, add, action_tl_audio_falloff)
}
function action_tl_video_start(val, add)
{
	tl_media_setting("video_start", val, add, action_tl_video_start)
}
function action_tl_video_volume(val, add)
{
	tl_media_setting("video_volume", val / 100, add, action_tl_video_volume)
}
function action_tl_video_loop(enabled)
{
	tl_media_setting("video_loop", enabled, false, action_tl_video_loop)
}

function tl_media_get(field)
{
	switch (field)
	{
		case "audio_spatial": return audio_spatial
		case "audio_radius": return audio_radius
		case "audio_falloff": return audio_falloff
		case "video_start": return video_start
		case "video_volume": return video_volume
		case "video_loop": return video_loop
		case "video_spatial": return video_spatial
	}
}

function tl_media_set(field, val)
{
	switch (field)
	{
		case "audio_spatial": audio_spatial = val; break
		case "audio_radius": audio_radius = val; break
		case "audio_falloff": audio_falloff = val; break
		case "video_start": video_start = val; break
		case "video_volume": video_volume = val; break
		case "video_loop": video_loop = val; break
		case "video_spatial": video_spatial = val; break
	}
}
