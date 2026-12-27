/// CppSeparate void res_load_audio(ScopeAny)
/// @desc Build peaks from raw audio data.

function res_load_audio()
{
	var fn, prec;
	fn = load_folder + "/" + filename
	prec = sample_rate / sample_avg_per_sec
	
	switch (load_stage)
	{
		case "open":
		{
			if (sound_index)
				audio_free_buffer_sound(sound_index)
			if (sound_buffer)
				buffer_delete(sound_buffer)
			
			sound_index = null
			sound_buffer = null
			sound_samples = 0
			
			if (!file_exists_lib(fn))
			{
				load_stage = ""
				return 0
			}

			file_delete_lib(temp_file)
			var ret = movie_audio_file_decode(fn, temp_file);
			if (ret < 0)
			{
				log("Error loading audio", ret)
				error("error/load_audio")
				load_stage = ""
				return 0
			}
			
			log("Loading audio", fn)
			
			// Can't process audio with growing buffer, convert to fixed size
			var buffertemp = buffer_load(temp_file);
			
			sound_buffer = buffer_create(buffer_get_size(buffertemp), buffer_fixed, 2)
			buffer_copy(buffertemp, 0, buffer_get_size(buffertemp), sound_buffer, 0)
			buffer_delete(buffertemp)
			
			sound_index = audio_create_buffer_sound(sound_buffer, buffer_s16, sample_rate, 0, buffer_get_size(sound_buffer), audio_stereo)
			sound_samples = buffer_get_size(sound_buffer) / sample_size
			
			for (var s = 0; s <= sound_samples div prec; s++)
			{
				sound_max_sample[s] = 0
				sound_min_sample[s] = 0
			}
			
			buffer_seek(sound_buffer, 0, 0)
			
			load_stage = "read"
			load_audio_sample = 0
			
			break
		}
		
		case "read":
		{
			repeat (sample_rate * 5) // Parse 5 seconds per step
			{
				var ch1, ch2, ind;
				ch1 = buffer_read(sound_buffer, buffer_s16) / sample_max
				ch2 = buffer_read(sound_buffer, buffer_s16) / sample_max
				ind = load_audio_sample div prec
				sound_max_sample[ind] = max(sound_max_sample[ind], ch1, ch2)
				sound_min_sample[ind] = min(sound_min_sample[ind], ch1, ch2)
				load_audio_sample++
				
				if (load_audio_sample >= sound_samples)
				{
					ready = true
					load_stage = ""
					with (app)
						tl_update_length()
					break
				}
			}
			
			break
		}
	}
}

function media_is_video(fn)
{
	var ext = string_lower(filename_ext(fn));
	return ext = ".mp4" || ext = ".mov" || ext = ".mkv" || ext = ".webm" || ext = ".avi"
}

/// CppSeparate void res_load_video(Scope<obj_resource>)
function res_load_video()
{
	error("error/video_cpp")
}

/// CppSeparate void plane_video_update(Scope<obj_timeline>, IntType, BoolType)
function plane_video_update(res, temppose)
{
}

/// CppSeparate void plane_video_free(Scope<obj_timeline>)
function plane_video_free()
{
}

/// CppSeparate void tl_audio_spatial_update(Scope<obj_timeline>, IntType, RealType)
function tl_audio_spatial_update(index, volume)
{
	audio_sound_gain(index, volume, 0)
}

/// CppSeparate void movie_audio_plane_add(IntType, IntType, RealType, RealType)
function movie_audio_plane_add(timeline, sound, firstframe, duration)
{
}
