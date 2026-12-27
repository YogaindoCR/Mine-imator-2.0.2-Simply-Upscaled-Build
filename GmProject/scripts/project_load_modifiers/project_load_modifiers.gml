function project_load_modifiers(firsttype = e_modifier.PATH)
{
	var timelineamount = ds_list_size(app.project_timeline_list);
	for (var t = 0; t < timelineamount; t++)
	{
		var target = app.project_timeline_list[|t];
		if (!instance_exists(target) || !target.loaded || target.type = e_tl_type.MODIFIER)
			continue

		for (var modifiertype = firsttype; modifiertype < e_modifier.amount; modifiertype++)
		{
			var range, hasdata;
			range = tl_modifier_value_range(modifiertype)
			hasdata = false

			for (var vid = range[0]; vid <= range[1] && !hasdata; vid++)
			{
				if (target.value_default[vid] != app.value_default[vid] || target.value[vid] != target.value_default[vid])
					hasdata = true

				for (var k = 0; k < ds_list_size(target.keyframe_list) && !hasdata; k++)
					if (target.keyframe_list[|k].value[vid] != target.value_default[vid])
						hasdata = true
			}

			if (!hasdata)
				continue

			var modifier = new_tl(e_tl_type.MODIFIER);
			modifier.modifier_type = modifiertype
			modifier.animated = target.animated
			modifier.loaded = true
			modifier.name = ""
			modifier.modifier_parent = null

			for (var vid = range[0]; vid <= range[1]; vid++)
			{
				modifier.value_default[vid] = target.value_default[vid]
				modifier.value[vid] = target.value[vid]
			}

			if (target.animated)
			{
				for (var k = 0; k < ds_list_size(target.keyframe_list); k++)
				{
					var oldkeyframe = target.keyframe_list[|k];
					var newkeyframe = new_obj(obj_keyframe);
					newkeyframe.position = oldkeyframe.position
					newkeyframe.timeline = modifier
					newkeyframe.selected = false
					newkeyframe.sound_play_index = null

					for (var vid = 0; vid < e_value.amount; vid++)
						newkeyframe.value[vid] = modifier.value_default[vid]

					for (var vid = e_value.TRANSITION; vid <= e_value.EASE_OUT_Y; vid++)
						newkeyframe.value[vid] = oldkeyframe.value[vid]

					for (var vid = range[0]; vid <= range[1]; vid++)
						newkeyframe.value[vid] = oldkeyframe.value[vid]

					ds_list_add(modifier.keyframe_list, newkeyframe)
				}
			}

			var saveid = target.save_id + "_modifier_" + modifier_name_list[|modifiertype];
			while (save_id_find(saveid) != null)
				saveid += "_"
			modifier.save_id = saveid
			with (modifier)
			{
				tl_update()
				tl_set_parent(target)
			}

			for (var vid = range[0]; vid <= range[1]; vid++)
			{
				target.value_default[vid] = app.value_default[vid]
				target.value[vid] = app.value_default[vid]
				for (var k = 0; k < ds_list_size(target.keyframe_list); k++)
					target.keyframe_list[|k].value[vid] = app.value_default[vid]
			}
		}
	}

	tl_modifier_update_values()
}