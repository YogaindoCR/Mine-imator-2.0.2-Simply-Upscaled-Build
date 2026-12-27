function tl_audio_stop()
{
	with (obj_timeline)
	{
		if (audio_exists(video_sound_play_index))
			audio_stop_sound(video_sound_play_index)
		video_sound_play_index = null
	}
	with (obj_keyframe)
	{
		if (audio_exists(sound_play_index))
			audio_stop_sound(sound_play_index)
		
		sound_play_index = null
	}
}
