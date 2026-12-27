function tl_modifier_value_range(modifiertype)
{
	switch (modifiertype)
	{
		case e_modifier.PATH: return [ e_value.PATH_OBJ, e_value.PATH_OFFSET ]
		case e_modifier.IK: return [ e_value.IK_TARGET, e_value.IK_ANGLE_OFFSET ]
		case e_modifier.BEND_IK: return [ e_value.BEND_IK_TARGET, e_value.BEND_IK_INFLUENCE ]
		case e_modifier.LOOK_AT: return [ e_value.LOOK_AT_TARGET, e_value.LOOK_AT_BLEND ]
		case e_modifier.COPY_POS: return [ e_value.POS_TARGET, e_value.COPY_POS_OFFSET_Z ]
		case e_modifier.COPY_ROT: return [ e_value.ROT_TARGET, e_value.COPY_ROT_OFFSET_Z ]
		case e_modifier.COPY_SCALE: return [ e_value.SCALE_TARGET, e_value.COPY_SCALE_Z ]
		case e_modifier.COPY_BEND: return [ e_value.COPY_BEND_TARGET, e_value.COPY_BEND_OFFSET_Z ]
		case e_modifier.LIMIT_POS: return [ e_value.LIMIT_POS_MIN_ENABLED_X, e_value.LIMIT_POS_MAX_Z ]
		case e_modifier.LIMIT_ROT: return [ e_value.LIMIT_ROT_MIN_ENABLED_X, e_value.LIMIT_ROT_MAX_Z ]
		case e_modifier.LIMIT_BEND: return [ e_value.LIMIT_BEND_MIN_ENABLED_X, e_value.LIMIT_BEND_MAX_Z ]
		case e_modifier.LIMIT_SCALE: return [ e_value.LIMIT_SCALE_MIN_ENABLED_X, e_value.LIMIT_SCALE_MAX_Z ]
		case e_modifier.FRAMESKIP: return [ e_value.MODIFIER_FRAMESKIP, e_value.MODIFIER_FRAMESKIP_VALUE ]
		case e_modifier.SHAKE: return [ e_value.MODIFIER_SHAKE, e_value.MODIFIER_SHAKE_KEYFRAME_INFLUENCE ]
		case e_modifier.FOG_NOISE: return [ e_value.FOG_NOISE_STRENGTH, e_value.FOG_NOISE_POWER ]
		case e_modifier.FOG_COLOR_RAMP: return [ e_value.FOG_COLOR_RAMP_ENABLED, e_value.FOG_COLOR_RAMP_DIRECTION_Z ]
		case e_modifier.FOG_EMISSIVE: return [ e_value.FOG_EMISSIVE_COLOR, e_value.FOG_EMISSIVE_SOFTNESS ]
		case e_modifier.FOG_WIND: return [ e_value.FOG_WIND_ENABLED, e_value.FOG_WIND_TURBULENCE_SCALE ]
		case e_modifier.FOG_DENSITY_PATH: return [ e_value.FOG_DENSITY_PATH, e_value.FOG_DENSITY_PATH ]
		case e_modifier.FOG_VOXEL: return [ e_value.FOG_VOXEL_SIZE, e_value.FOG_VOXEL_RANDOMNESS ]
		case e_modifier.FOG_TOP_CUTOFF: return [ e_value.FOG_TOP_CUTOFF, e_value.FOG_TOP_CUTOFF_SOFTNESS ]
	}

	return [ 0, -1 ]
}

function tl_modifier_value_supported(modifiertype, vid)
{
	var range = tl_modifier_value_range(modifiertype);
	return (vid >= range[0] && vid <= range[1])
}

function tl_modifier_is_advanced(modifiertype)
{
	return (modifiertype >= e_modifier.BEND_IK && modifiertype <= e_modifier.LIMIT_SCALE)
}

function tl_modifier_mark_values_applied(target)
{
	if (target = null || !instance_exists(target))
		return 0

	if (target.type = e_tl_type.MODIFIER)
	{
		if (target.parent != app && instance_exists(target.parent))
			target.parent.modifier_values_applied = true
	}
	else
		target.modifier_values_applied = true
}

function tl_modifier_supported(target, modifiertype)
{
	if (target = null || !instance_exists(target) || target.type = e_tl_type.MODIFIER || target.type = e_tl_type.PATH || target.type = e_tl_type.PATH_POINT || target.type = e_tl_type.FOLDER)
		return false

	switch (modifiertype)
	{
		case e_modifier.PATH:
			return target.value_type[e_value_type.TRANSFORM_POS]
		case e_modifier.IK:
			return (target.type = e_tl_type.MODEL_PART && target.model_part != null && target.model_part.ik_supported)
		case e_modifier.BEND_IK:
		case e_modifier.COPY_BEND:
		case e_modifier.LIMIT_BEND:
			return (target.type = e_tl_type.MODEL_PART && target.model_part != null && target.model_part.bend_part != null)
		case e_modifier.LIMIT_POS:
			return target.value_type[e_value_type.TRANSFORM_POS]
		case e_modifier.LIMIT_ROT:
			return target.value_type[e_value_type.TRANSFORM_ROT]
		case e_modifier.LIMIT_SCALE:
		case e_modifier.COPY_SCALE:
			return target.value_type[e_value_type.TRANSFORM_SCA]
		case e_modifier.COPY_ROT:
			return target.value_type[e_value_type.TRANSFORM_ROT]
		case e_modifier.COPY_POS:
		case e_modifier.LOOK_AT:
		case e_modifier.FRAMESKIP:
		case e_modifier.SHAKE:
			return target.value_type[e_value_type.TRANSFORM]
		case e_modifier.FOG_NOISE:
		case e_modifier.FOG_COLOR_RAMP:
		case e_modifier.FOG_EMISSIVE:
		case e_modifier.FOG_WIND:
		case e_modifier.FOG_DENSITY_PATH:
		case e_modifier.FOG_VOXEL:
		case e_modifier.FOG_TOP_CUTOFF:
			return target.value_type[e_value_type.APPEARANCE]
	}

	return false
}

function tl_modifier_find(target, modifiertype)
{
	if (target = null || !instance_exists(target))
		return null

	for (var i = 0; i < ds_list_size(target.tree_list); i++)
	{
		var child = target.tree_list[|i];
		if (child.type = e_tl_type.MODIFIER && child.modifier_type = modifiertype)
			return child
	}

	return null
}

/// @desc Copies the values of the modifier children into the target, channels without a modifier are set to default.
function tl_modifier_apply(target, modifiertype = -1)
{
	if (target = null || !instance_exists(target) || target.type = e_tl_type.MODIFIER)
		return 0
	if (!target.modifier_values_applied)
		return 0

	// Find the active modifier of each type
	var sources = array_create(e_modifier.amount, null);
	var hasmodifier = false;
	for (var i = 0; i < ds_list_size(target.tree_list); i++)
	{
		var child = target.tree_list[|i];
		if (child.type = e_tl_type.MODIFIER && child.parent = target)
		{
			hasmodifier = true
			if (!child.hide)
				sources[child.modifier_type] = child
		}
	}
	if (hasmodifier)
		target.modifier_values_applied = true

	// Only invalidate the target if a value differs
	var changed = false;
	for (var i = 0; i < e_modifier.amount; i++)
	{
		if (modifiertype >= 0 && i != modifiertype)
			continue

		var range, source;
		range = tl_modifier_value_range(i)
		source = sources[i]
		for (var vid = range[0]; vid <= range[1]; vid++)
		{
			var val = (source != null ? source.value[vid] : target.value_default[vid]);
			if (target.value[vid] != val)
			{
				target.value[vid] = val
				changed = true
			}
		}
	}

	if (changed)
		target.update_matrix = true
	if (!hasmodifier && modifiertype < 0)
		target.modifier_values_applied = false
}

function tl_modifier_update_values(temppose = false)
{
	var modifiers, targets;
	modifiers = []
	targets = []
	with (obj_timeline)
	{
		if (type = e_tl_type.MODIFIER)
			array_push(modifiers, id)
		else
			array_push(targets, id)
	}

	for (var i = 0; i < array_length(modifiers); i++)
	{
		var modifier = modifiers[i];
		if (modifier.modifier_type = e_modifier.FRAMESKIP)
			with (modifier)
				tl_update_values(temppose)
	}

	for (var i = 0; i < array_length(targets); i++)
		tl_modifier_apply(targets[i], e_modifier.FRAMESKIP)

	for (var i = 0; i < array_length(modifiers); i++)
	{
		var modifier = modifiers[i];
		if (modifier.modifier_type != e_modifier.FRAMESKIP)
			with (modifier)
				tl_update_values(temppose)
	}

	for (var i = 0; i < array_length(targets); i++)
		tl_modifier_apply(targets[i])
}