function tab_frame_editor_camera_effects()
{
	if (tl_edit.type = e_tl_type.CAMERA)
	{
		tab_frame_editor_camera_effect_tree()
		return 0
	}

	var tl, fxtl, aperturetype;
	tl = tl_edit
	fxtl = array_create(e_cam_fx.amount, null)
	aperturetype = null
	
	with (obj_timeline)
		if (selected && type = e_tl_type.CAMERA_EFFECT && fxtl[camera_effect_type] = null)
			fxtl[camera_effect_type] = id
	
	for (var fxtype = 0; fxtype < e_cam_fx.amount; fxtype++)
	{
		if (fxtl[fxtype] = null)
			continue
		
		if (camera_effect_type_use_aperture(fxtype) && (aperturetype = null || fxtype = e_cam_fx.BLOOM))
			aperturetype = fxtype
		
		tl_edit = fxtl[fxtype]
		camera_effect_type_edit = fxtype
		
		tab_frame_editor_camera_effect_type(fxtype)
	}
	
	// Aperture settings (Bloom/DOF)
	if (setting_advanced_mode && aperturetype != null)
	{
		tl_edit = fxtl[aperturetype]
		camera_effect_type_edit = aperturetype
		tab_frame_editor_camera_aperture()
	}
	
	camera_effect_type_edit = null
	tl_edit = tl
}

function frame_editor_camera_effect_list(parent, list)
{
	for (var i = 0; i < ds_list_size(parent.tree_list); i++)
	{
		var child = parent.tree_list[|i];
		if (child.type = e_tl_type.CAMERA)
			continue
		if (child.type = e_tl_type.CAMERA_EFFECT)
			ds_list_add(list, child)
		frame_editor_camera_effect_list(child, list)
	}
}

function tab_frame_editor_camera_effect_tree()
{
	var owner = tl_edit;
	tab_control_menu()
	draw_button_menu("frame_editor/camera_effect/add", e_menu.LIST, dx, dy, dw, ui_small_height, null, "+", action_tl_camera_effect_add)
	tab_next()

	var effects = ds_list_create();
	frame_editor_camera_effect_list(owner, effects)
	for (var i = 0; i < ds_list_size(effects); i++)
	{
		var effect = effects[|i];
		var row = frame_editor_tree_row(effect, effect.frame_editor_tree_open);
		if (row = 2)
			break
		if (row)
			effect.frame_editor_tree_open = !effect.frame_editor_tree_open
		if (effect.frame_editor_tree_open)
		{
			frame_editor_inline_begin(owner, effect)
			collapse_ani = 1
			camera_effect_type_edit = effect.camera_effect_type
			tab_frame_editor_camera_effect_type(effect.camera_effect_type)
			if (setting_advanced_mode && camera_effect_type_use_aperture(effect.camera_effect_type))
			{
				tab_collapse_start()
				tab_frame_editor_camera_aperture()
				tab_collapse_end()
			}
			camera_effect_type_edit = null
			frame_editor_inline_end()
		}
	}
	ds_list_destroy(effects)
}

function action_tl_camera_effect_add(fxtype)
{
	var owner, effect, historyobject;
	if (history_undo)
	{
		historyobject = history_data
		effect = save_id_find(historyobject.camera_effect_save_id)
		if (effect != null)
		{
			with (effect)
				tl_remove_clean()
			with (effect)
				instance_destroy()
		}
		with (historyobject)
			history_restore_tl_select()
	}
	else
	{
		if (history_redo)
		{
			historyobject = history_data
			effect = history_restore_tl(historyobject.camera_effect_save_obj)
		}
		else
		{
			owner = tl_edit
			if (owner = null || !instance_exists(owner) || owner.type != e_tl_type.CAMERA || fxtype < 0 || fxtype >= e_cam_fx.amount)
			{
				log("Camera effect not added", "The selected camera or effect is no longer available")
				return false
			}

			historyobject = history_set(action_tl_camera_effect_add)
			with (historyobject)
				history_save_tl_select()
			effect = new_tl(e_tl_type.CAMERA_EFFECT)
			effect.camera_effect_type = fxtype
			with (effect)
			{
				tl_set_parent(owner)
				tl_update_type_name()
				tl_update_display_name()
			}
			historyobject.camera_effect_save_obj = history_save_tl(effect)
			historyobject.camera_effect_save_id = save_id_get(effect)
		}
		effect.frame_editor_tree_open = true
	}

	tl_camera_effects_reset()
	timeline_marker_previous = -1
	tl_update_list()
	tl_update_length()
	app_update_tl_edit()
	project_update_counts()
	return true
}

function tab_frame_editor_camera_aperture()
{
	var nameprefix = "frame_editor/camera_effect/aperture";
	context_menu_group_temp = e_context_group.CAMERA
	tab_control_switch()
	draw_button_collapse("frame_editor/aperture", collapse_map[?"frame_editor/aperture"], null, true, nameprefix, nameprefix + "/tip")
	tab_next()

	if (collapse_map[?"frame_editor/aperture"])
	{
		tab_collapse_start()
		tab_control_meter()
		draw_meter(nameprefix + "/blade_amount", dx, dy, dw, tl_edit.value[e_value.CAM_FX_BLADE_AMOUNT], 0, 16, 0, 1, tab.camera_effects.tbx_blade_amount, action_tl_frame_cam_fx_blade_amount)
		tab_next()
		tab_control_dragger()
		draw_dragger(nameprefix + "/blade_angle", dx, dy, dragger_width, tl_edit.value[e_value.CAM_FX_BLADE_ANGLE], 1, -no_limit, no_limit, 0, 0.1, tab.camera_effects.tbx_blade_angle, action_tl_frame_cam_fx_blade_angle)
		tab_next()
		tab_control_meter()
		draw_meter(nameprefix + "/blade_stretch", dx, dy, dw, round(tl_edit.value[e_value.CAM_FX_BLADE_STRETCH] * 100), -100, 100, 0, 1, tab.camera_effects.tbx_blade_stretch, action_tl_frame_cam_fx_blade_stretch)
		tab_next()
		tab_collapse_end()
	}
	context_menu_group_temp = null
}
