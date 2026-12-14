function action_tl_record_keyframes_frames(value, add)
{
	project_changed = true
	timeline_record_keyframes_frames = timeline_record_keyframes_frames * add + value
}
