function action_tl_modifier_add(modifiertype = e_modifier.PATH)
{
	var target, modifier, historyobject;

	if (history_undo)
	{
		historyobject = history_data
		target = save_id_find(historyobject.modifier_target_save_id)
		modifier = save_id_find(historyobject.modifier_save_id)
		if (modifier != null)
		{
			with (modifier)
				tl_remove_clean()
			with (modifier)
				instance_destroy()
		}
		tl_modifier_apply(target)
		with (historyobject)
			history_restore_tl_select()
	}
	else
	{
		if (history_redo)
		{
			historyobject = history_data
			target = save_id_find(historyobject.modifier_target_save_id)
			modifier = history_restore_tl(historyobject.modifier_save_obj)
		}
		else
		{
			target = tl_edit
			if (target != null && target.type = e_tl_type.MODIFIER)
				target = target.parent
			if (!tl_modifier_supported(target, modifiertype))
				return false

			modifier = tl_modifier_find(target, modifiertype)
			if (modifier != null)
			{
				if (target = tl_edit)
					frame_editor_modifier_select_inline(modifier)
				else
					with (modifier)
						tl_select_single()
				app_update_tl_edit()
				return false
			}

			historyobject = history_set(action_tl_modifier_add)
			with (historyobject)
				history_save_tl_select()
			historyobject.modifier_target_save_id = save_id_get(target)
			historyobject.modifier_type = modifiertype
			historyobject.modifier_keep_selection = (target = tl_edit)

			modifier = new_tl(e_tl_type.MODIFIER)
			modifier.modifier_type = modifiertype
			modifier.animated = target.animated
			modifier.modifier_parent = null
			modifier.name = ""
			if (modifiertype = e_modifier.FOG_NOISE)
			{
				// Start with noise that is visible at the size of the volume
				var noisescale = 0.25;
				if (target.value[e_value.FOG_SCALE_MODE] = e_fog_scale_mode.BOUNDS)
				{
					// Inherited scale only includes the parents
					var volumescale = 1;
					for (var axis = X; axis <= Z; axis++)
						volumescale = max(volumescale, abs(target.value[e_value.SCA_X + axis] * target.value_inherit[e_value.SCA_X + axis]))
					noisescale = max(0.0001, noisescale / volumescale)
				}

				modifier.value_default[e_value.FOG_NOISE_STRENGTH] = 1
				modifier.value[e_value.FOG_NOISE_STRENGTH] = 1
				modifier.value_default[e_value.FOG_NOISE_SCALE] = noisescale
				modifier.value[e_value.FOG_NOISE_SCALE] = noisescale
			}
			else if (modifiertype = e_modifier.FOG_COLOR_RAMP)
			{
				modifier.value_default[e_value.FOG_COLOR_RAMP_ENABLED] = true
				modifier.value[e_value.FOG_COLOR_RAMP_ENABLED] = true
			}
			else if (modifiertype = e_modifier.FOG_WIND)
			{
				modifier.value_default[e_value.FOG_WIND_ENABLED] = true
				modifier.value[e_value.FOG_WIND_ENABLED] = true
			}
			with (modifier)
			{
				tl_update()
				tl_set_parent(target)
			}
			historyobject.modifier_save_obj = history_save_tl(modifier)
			historyobject.modifier_save_id = save_id_get(modifier)
		}

		tl_modifier_apply(target)
		if (historyobject.modifier_keep_selection)
			frame_editor_modifier_select_inline(modifier)
		else
		{
			tl_deselect_all()
			with (modifier)
			{
				tl_update_recursive_select()
				tl_select()
			}
		}
	}

	tl_update_list()
	tl_update_length()
	tl_update_matrix()
	app_update_tl_edit()
	project_update_counts()
	return true
}