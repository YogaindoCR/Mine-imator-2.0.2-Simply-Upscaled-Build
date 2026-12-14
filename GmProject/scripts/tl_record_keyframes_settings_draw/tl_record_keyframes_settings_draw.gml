function tl_record_keyframes_settings_draw()
{
	draw_set_font(font_label)
	
	tab_control_dragger()
	draw_dragger("timeline/record_keyframes/frames", dx, dy, dragger_width, timeline_record_keyframes_frames, .1, 1, no_limit, 1, 1, timeline.tbx_record_keyframes_frames, action_tl_record_keyframes_frames)
	tab_next()
	
	settings_menu_w = (text_max_width("timeline/record_keyframes/frames") + 16 + dragger_width) + 24
}
