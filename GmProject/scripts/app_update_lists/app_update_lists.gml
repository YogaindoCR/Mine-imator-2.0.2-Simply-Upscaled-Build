/// @desc Execute scripts in clicked item lists.

function app_update_lists()
{
	var oldtemp, targettemp;
	oldtemp = temp_edit
	targettemp = list_item_temp_edit
	list_item_temp_edit = null

	if (list_item_script = null)
		return 0

	camera_effect_type_edit = list_item_camera_effect_edit_type

	if (targettemp != null)
		temp_edit = targettemp

	var inlinevalid = (list_item_inline_target = null || (frame_editor_inline_valid(list_item_inline_owner, list_item_inline_target) && save_id_get(list_item_inline_target) = list_item_inline_save_id));
	if (inlinevalid && list_item_inline_target != null)
		frame_editor_inline_begin(list_item_inline_owner, list_item_inline_target)

	if (!inlinevalid)
		log("Inline edit cancelled", "The selected item is no longer available")
	else if (targettemp != null && !instance_exists(targettemp))
		temp_edit = oldtemp
	else if (is_undefined(list_item_script_value))
		script_execute(list_item_script)
	else
		script_execute(list_item_script, list_item_script_value)

	if (inlinevalid && list_item_inline_target != null)
		frame_editor_inline_end()

	if (targettemp != null && temp_edit = targettemp)
		temp_edit = oldtemp

	list_item_script = null
	list_item_script_value = null
	list_item_camera_effect_edit_type = null
	list_item_inline_owner = null
	list_item_inline_target = null
	list_item_inline_save_id = ""
	list_item_value = null

	camera_effect_type_edit = null
}
