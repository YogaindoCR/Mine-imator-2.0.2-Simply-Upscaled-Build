/// @desc Adds a new timeline to the dropdown menu.
/// @arg timeline
/// @arg root
/// @arg level
/// @arg menu

function menu_timeline_is_bendable_target(tl)
{
	return (tl != null && tl != tl_edit && tl.type = e_tl_type.MODEL_PART && tl.model_part != null && tl.model_part.bend_part != null)
}

function menu_timeline_has_bendable_target(tl)
{
	if (menu_timeline_is_bendable_target(tl))
		return true

	for (var t = 0; t < ds_list_size(tl.tree_list); t++)
	{
		if (menu_timeline_has_bendable_target(tl.tree_list[|t]))
			return true
	}

	return false
}

function menu_add_timeline(tl, root, level, menu)
{
	if (tl != null && tl.type = e_tl_type.MODIFIER)
		return 0

	var bendtargetmenu = (menu.menu_name = "frame_editor/copy_bend/target");
	if (tl_edit != null && tl_edit.type = e_tl_type.MODIFIER && tl = tl_edit.parent)
		return 0
	if (tl_edit != null && (tl = tl_edit || (tl_edit.type = e_tl_type.MODIFIER && tl = tl_edit.parent)) && !menu.menu_include_tl_edit)
		return 0

	var bendabletarget = (bendtargetmenu && menu_timeline_is_bendable_target(tl))
	var hasbendabledescendant = false;
	if (bendtargetmenu && tl != null)
	{
		for (var t = 0; t < ds_list_size(tl.tree_list); t++)
		{
			if (menu_timeline_has_bendable_target(tl.tree_list[|t]))
			{
				hasbendabledescendant = true
				break
			}
		}
	}

	if (bendtargetmenu && tl != null && !bendabletarget && !hasbendabledescendant)
		return 0

	var includetimeline = (!bendtargetmenu || tl = null || bendabletarget || (!menu_expose && hasbendabledescendant));

	if (includetimeline && tl = null)
		list_item_add(text_get("timeline/none"), tl)
	else if (includetimeline)
	{
		var caption = "";
		
		if (menu_expose && tl.parent != app)
		{
			caption = root.display_name
			
			if (tl.part_of != null)
			{
				if (tl.part_of.parent != app)
				{
					if (tl.part_of.parent = root)
						caption += "/" + tl.part_of.display_name
					else
						caption += "/.../" + tl.part_of.display_name
				}
				else	
					caption = tl.part_of.display_name
			}
			else if (root != tl.parent)
				caption += "/.../" + tl.parent.display_name
		}
		
		list_item_add(string_remove_newline(tl.display_name), tl, caption)
		
		if (bendtargetmenu && !bendabletarget)
			list_item_last.disabled = true

		if ((bendtargetmenu ? hasbendabledescendant : ds_list_size(tl.tree_list) > 0) && !menu_expose)
			list_item_add_action(list_item_last, string(tl) + "extend", menu_item_set_extend, tl.tree_extend, tl, null, "left", tl.tree_extend ? "tooltip/tl/collapse" : "tooltip/tl/expand", spr_chevron_ani)
	}
	
	if (includetimeline && !menu_expose)
		list_item_last.indent = max(0, level * 32)
	
	if (tl != null && !tl.tree_extend && !menu_expose)
		return 0
	
	if (tl = null)
		tl = app
	
	for (var t = 0; t < ds_list_size(tl.tree_list); t++)
		menu_add_timeline(tl.tree_list[|t], (tl = app) ? tl.tree_list[|t] : root, level + 1, menu)
}
