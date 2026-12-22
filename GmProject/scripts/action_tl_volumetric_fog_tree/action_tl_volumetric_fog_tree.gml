/// @arg timeline
/// @arg newvalue
/// @arg historyobject

function action_tl_volumetric_fog_tree(tl, nval, hobj)
{
	with (hobj)
		history_save_var(tl, tl.volumetric_fog_override, nval)
	
	tl.volumetric_fog_override = nval
	
	for (var i = 0; i < ds_list_size(tl.tree_list); i++)
		if (!tl.tree_list[|i].selected)
			action_tl_volumetric_fog_tree(tl.tree_list[|i], nval, hobj)
}