/// @desc Adds a new keyframe (or existing, if submitted) to the timeline.
/// @arg position
/// @arg [keyframe]

function tl_keyframe_add(pos, kf = null)
{
	keyframe_value_cache_valid = false

	var i;

	// Find index
	for (i = 0; i < ds_list_size(keyframe_list); i++)
	{
		if (keyframe_list[|i].position = pos) // Find next empty slot
		{
			while (i < ds_list_size(keyframe_list))
			{
				if (keyframe_list[|i].position != pos)
					break
				i++
				pos++
			}
			
			break
		}
		
		if (keyframe_list[|i].position > pos)
			break
	}
	
	app.timeline_length = max(app.timeline_length, pos)
	
	// Set new keyframe
	if (kf < 0)
	{
		kf = new_obj(obj_keyframe)
		kf.selected = false
		
		// Default to Auto for the first keyframe
		tl_update_values_transition()
		
		// Get current parameters
		for (var v = 0; v < e_value.amount; v++)
			kf.value[v] = value[v]

		for (var vid = e_value.POS_X; vid <= e_value.POS_Z; vid++)
			kf.value[vid] = tl_value_clamp_constraint(vid, tl_value_clamp(vid, kf.value[vid]))
		for (var vid = e_value.ROT_X; vid <= e_value.ROT_Z; vid++)
			kf.value[vid] = tl_value_clamp_constraint(vid, tl_value_clamp(vid, kf.value[vid]))
		for (var vid = e_value.SCA_X; vid <= e_value.SCA_Z; vid++)
			kf.value[vid] = tl_value_clamp_constraint(vid, tl_value_clamp(vid, kf.value[vid]))
		for (var vid = e_value.BEND_ANGLE_X; vid <= e_value.BEND_ANGLE_Z; vid++)
			kf.value[vid] = tl_value_clamp_constraint(vid, tl_value_clamp(vid, kf.value[vid]))
		
	}
	
	kf.position = pos
	kf.timeline = id
	kf.sound_play_index = null
	
	ds_list_insert(keyframe_list, i, kf)
	
	keyframe_next = keyframe_current
	keyframe_current = kf
	
	return kf
}
