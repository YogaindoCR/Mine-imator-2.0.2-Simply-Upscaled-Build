/// @arg timeline
/// @arg newvalue
/// @arg add
/// @arg historyobject

function action_tl_volumetric_fog_density_tree(tl, nval, add, hobj)
{
	var value = clamp(tl.volumetric_fog_density * add + nval / 100, 0, 10);
	with (hobj)
		history_save_var(tl, tl.volumetric_fog_density, value)
	
	tl.volumetric_fog_density = value
	
	for (var i = 0; i < ds_list_size(tl.tree_list); i++)
		if (!tl.tree_list[|i].selected)
			action_tl_volumetric_fog_density_tree(tl.tree_list[|i], nval, add, hobj)
}