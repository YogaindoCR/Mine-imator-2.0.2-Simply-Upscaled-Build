/// @desc Returns an array with the head and foot models.

function block_set_bed()
{
	var facing, part;
	facing = block_get_state_id_value(block_current, block_state_id_current, "facing")
	part = block_get_state_id_value(block_current, block_state_id_current, "part")
	
	// Patch legacy orientation and half
	if ((builder_scenery || build_edit) && builder_scenery_legacy)
	{
		var offsets, directions, color, matches, corrected;
		offsets = [ [ 1, 0 ], [ -1, 0 ], [ 0, 1 ], [ 0, -1 ] ]
		directions = [ "west", "east", "north", "south" ]
		color = block_get_state_id_value(block_current, block_state_id_current, "color")
		matches = 0
		corrected = facing
		
		for (var d = XP; d <= YN; d++)
		{
			var xx, yy, state;
			if (build_edge[d])
				continue
			
			xx = build_pos[X] + offsets[d][X]
			yy = build_pos[Y] + offsets[d][Y]
			if (builder_get_block(xx, yy, build_pos[Z]) != block_current)
				continue
			
			state = builder_get_state_id(xx, yy, build_pos[Z])
			if (block_get_state_id_value(block_current, state, "part") = part || block_get_state_id_value(block_current, state, "color") != color)
				continue
			
			corrected = directions[d]
			if (part = "foot")
				corrected = directions[d ^ 1]
			
			matches++
			if (corrected = facing)
				break
		}
		
		if (matches = 1)
			facing = corrected
		
		block_state_id_current = block_set_state_id_value(block_current, block_state_id_current, "facing", facing)
	}
	
	if (builder_mode = e_builder_mode.RESOLVE_STATE)
		return 0

	// Use the same half offset for connection checks and standalone geometry
	var connected, offset;
	connected = block_get_connect(block_current, block_state_id_current)
	if (connected = null)
		return null
	offset = connected[0]

	// Find connected block position
	if (builder_mode = e_builder_mode.GET_CONNECT)
	{
		var pos, state;
		pos = vec3_add(build_pos, offset)
		if (builder_get_block(pos[X], pos[Y], pos[Z]) != block_current)
			return null

		state = builder_get_state_id(pos[X], pos[Y], pos[Z])
		if (block_get_state_id_value(block_current, state, "part") != block_get_state_id_value(block_current, connected[1], "part") ||
			block_get_state_id_value(block_current, state, "color") != block_get_state_id_value(block_current, block_state_id_current, "color"))
			return null

		if (!builder_scenery_legacy && block_get_state_id_value(block_current, state, "facing") != facing)
			return null

		return pos
	}

	var statemodels = block_get_state_models(block_current);
	if (statemodels = null || statemodels = noone)
	{
		if (part = "head" && block_current.timeline && block_current.tl_model_name != "")
			return null
		return 0
	}

	if (builder_scenery || build_edit)
	{
		// Cull each half against its own neighbors, without the standalone bed's offset
		var modelobj = statemodels[block_state_id_current];
		if (is_undefined(modelobj) || modelobj = null || modelobj = noone || is_array(modelobj) || modelobj.model_amount = 0)
		{
			if (part = "head" && block_current.timeline && block_current.tl_model_name != "")
				return null
			return 0
		}

		var model = modelobj.model[0];
		if (is_undefined(model) || model = null || model = noone)
		{
			if (part = "head" && block_current.timeline && block_current.tl_model_name != "")
				return null
			return 0
		}

		model.offset[X] = 0
		model.offset[Y] = 0
		return 0
	}
	
	if (part = "foot")
		return null
	
	// Pick models
	var headstate, footstate, headmodel, footmodel;
	headstate = statemodels[block_state_id_current]
	footstate = statemodels[connected[1]]
	if (is_undefined(headstate) || headstate = null || headstate = noone || is_array(headstate) || headstate.model_amount = 0 ||
		is_undefined(footstate) || footstate = null || footstate = noone || is_array(footstate) || footstate.model_amount = 0)
		return 0

	headmodel = headstate.model[0]
	footmodel = footstate.model[0]
	if (is_undefined(headmodel) || headmodel = null || headmodel = noone || is_undefined(footmodel) || footmodel = null || footmodel = noone)
		return 0
	
	footmodel.offset[X] = offset[X] * block_size
	footmodel.offset[Y] = offset[Y] * block_size
	
	return [ headmodel.rendermodel_id, footmodel.rendermodel_id ]
}
