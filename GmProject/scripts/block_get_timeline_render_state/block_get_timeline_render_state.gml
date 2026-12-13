/// @desc Returns the state used by a timeline's render model.

function block_get_timeline_render_state(block, stateid)
{
	var vars = block_get_state_id_state_vars(block, stateid);
	var defstate;
	if (block.tl_model_name = "" || block.type = "door")
		defstate = block_get_state_id(block, block.default_state)

	if (block.tl_model_name = "")
	{
		for (var s = 0; s < ds_list_size(mc_assets.build_state_list); s++)
		{
			var state, val;
			state = mc_assets.build_state_list[|s]
			val = block_get_state_id_value(block, defstate, state)
			if (!is_undefined(val))
				state_vars_set_value(vars, state, val)
		}
	}

	if (block.type = "door")
	{
		var states = ["facing", "hinge", "open", "half", "location", "direction"];
		for (var i = 0; i < array_length(states); i++)
		{
			var renderstate, rendervalue;
			renderstate = states[i]
			rendervalue = block_get_state_id_value(block, defstate, renderstate)
			if (!is_undefined(rendervalue))
				state_vars_set_value(vars, renderstate, rendervalue)
		}
	}

	return vars
}
