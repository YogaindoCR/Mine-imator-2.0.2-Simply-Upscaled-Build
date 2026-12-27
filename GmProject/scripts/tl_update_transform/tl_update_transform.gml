function tl_constraint_limit_value(value, minenabled, minvalue, maxenabled, maxvalue)
{
	if (minenabled && maxenabled)
		return clamp(value, min(minvalue, maxvalue), max(minvalue, maxvalue))
	else if (minenabled)
		return max(value, minvalue)
	else if (maxenabled)
		return min(value, maxvalue)

	return value
}

function tl_constraint_blend_rotation(currentmat, targetmat, amount)
{
	var currentquat, targetquat, trace, scale, dot, theta, sin_theta, blendquat, quatlength, blendedmat;
	currentquat = array_create(4, 0)
	targetquat = array_create(4, 0)
	trace = currentmat[MAT_00] + currentmat[MAT_11] + currentmat[MAT_22]
	if (trace > 0)
	{
		scale = sqrt(trace + 1) * 2
		currentquat[X] = (currentmat[MAT_21] - currentmat[MAT_12]) / scale
		currentquat[Y] = (currentmat[MAT_02] - currentmat[MAT_20]) / scale
		currentquat[Z] = (currentmat[MAT_10] - currentmat[MAT_01]) / scale
		currentquat[W] = 0.25 * scale
	}
	else if (currentmat[MAT_00] > currentmat[MAT_11] && currentmat[MAT_00] > currentmat[MAT_22])
	{
		scale = sqrt(1 + currentmat[MAT_00] - currentmat[MAT_11] - currentmat[MAT_22]) * 2
		currentquat[X] = 0.25 * scale
		currentquat[Y] = (currentmat[MAT_01] + currentmat[MAT_10]) / scale
		currentquat[Z] = (currentmat[MAT_02] + currentmat[MAT_20]) / scale
		currentquat[W] = (currentmat[MAT_21] - currentmat[MAT_12]) / scale
	}
	else if (currentmat[MAT_11] > currentmat[MAT_22])
	{
		scale = sqrt(1 + currentmat[MAT_11] - currentmat[MAT_00] - currentmat[MAT_22]) * 2
		currentquat[X] = (currentmat[MAT_01] + currentmat[MAT_10]) / scale
		currentquat[Y] = 0.25 * scale
		currentquat[Z] = (currentmat[MAT_12] + currentmat[MAT_21]) / scale
		currentquat[W] = (currentmat[MAT_02] - currentmat[MAT_20]) / scale
	}
	else
	{
		scale = sqrt(1 + currentmat[MAT_22] - currentmat[MAT_00] - currentmat[MAT_11]) * 2
		currentquat[X] = (currentmat[MAT_02] + currentmat[MAT_20]) / scale
		currentquat[Y] = (currentmat[MAT_12] + currentmat[MAT_21]) / scale
		currentquat[Z] = 0.25 * scale
		currentquat[W] = (currentmat[MAT_10] - currentmat[MAT_01]) / scale
	}

	trace = targetmat[MAT_00] + targetmat[MAT_11] + targetmat[MAT_22]
	if (trace > 0)
	{
		scale = sqrt(trace + 1) * 2
		targetquat[X] = (targetmat[MAT_21] - targetmat[MAT_12]) / scale
		targetquat[Y] = (targetmat[MAT_02] - targetmat[MAT_20]) / scale
		targetquat[Z] = (targetmat[MAT_10] - targetmat[MAT_01]) / scale
		targetquat[W] = 0.25 * scale
	}
	else if (targetmat[MAT_00] > targetmat[MAT_11] && targetmat[MAT_00] > targetmat[MAT_22])
	{
		scale = sqrt(1 + targetmat[MAT_00] - targetmat[MAT_11] - targetmat[MAT_22]) * 2
		targetquat[X] = 0.25 * scale
		targetquat[Y] = (targetmat[MAT_01] + targetmat[MAT_10]) / scale
		targetquat[Z] = (targetmat[MAT_02] + targetmat[MAT_20]) / scale
		targetquat[W] = (targetmat[MAT_21] - targetmat[MAT_12]) / scale
	}
	else if (targetmat[MAT_11] > targetmat[MAT_22])
	{
		scale = sqrt(1 + targetmat[MAT_11] - targetmat[MAT_00] - targetmat[MAT_22]) * 2
		targetquat[X] = (targetmat[MAT_01] + targetmat[MAT_10]) / scale
		targetquat[Y] = 0.25 * scale
		targetquat[Z] = (targetmat[MAT_12] + targetmat[MAT_21]) / scale
		targetquat[W] = (targetmat[MAT_02] - targetmat[MAT_20]) / scale
	}
	else
	{
		scale = sqrt(1 + targetmat[MAT_22] - targetmat[MAT_00] - targetmat[MAT_11]) * 2
		targetquat[X] = (targetmat[MAT_02] + targetmat[MAT_20]) / scale
		targetquat[Y] = (targetmat[MAT_12] + targetmat[MAT_21]) / scale
		targetquat[Z] = 0.25 * scale
		targetquat[W] = (targetmat[MAT_10] - targetmat[MAT_01]) / scale
	}

	dot = 0
	for (var axis = X; axis <= W; axis++)
		dot += currentquat[axis] * targetquat[axis]
	if (dot < 0)
	{
		dot = -dot
		for (var axis = X; axis <= W; axis++)
			targetquat[axis] = -targetquat[axis]
	}

	blendquat = array_create(4, 0)
	if (dot > 0.9995)
	{
		for (var axis = X; axis <= W; axis++)
			blendquat[axis] = lerp(currentquat[axis], targetquat[axis], amount)
	}
	else
	{
		theta = arctan2(sqrt(max(0, 1 - dot * dot)), dot)
		sin_theta = sin(theta)
		var currentweight, targetweight;
		currentweight = sin((1 - amount) * theta) / sin_theta
		targetweight = sin(amount * theta) / sin_theta
		for (var axis = X; axis <= W; axis++)
			blendquat[axis] = currentquat[axis] * currentweight + targetquat[axis] * targetweight
	}

	quatlength = sqrt(blendquat[X] * blendquat[X] + blendquat[Y] * blendquat[Y] + blendquat[Z] * blendquat[Z] + blendquat[W] * blendquat[W])
	for (var axis = X; axis <= W; axis++)
		blendquat[axis] /= quatlength

	blendedmat = [
		1 - 2 * (blendquat[Y] * blendquat[Y] + blendquat[Z] * blendquat[Z]), 2 * (blendquat[X] * blendquat[Y] - blendquat[Z] * blendquat[W]), 2 * (blendquat[X] * blendquat[Z] + blendquat[Y] * blendquat[W]), 0,
		2 * (blendquat[X] * blendquat[Y] + blendquat[Z] * blendquat[W]), 1 - 2 * (blendquat[X] * blendquat[X] + blendquat[Z] * blendquat[Z]), 2 * (blendquat[Y] * blendquat[Z] - blendquat[X] * blendquat[W]), 0,
		2 * (blendquat[X] * blendquat[Z] - blendquat[Y] * blendquat[W]), 2 * (blendquat[Y] * blendquat[Z] + blendquat[X] * blendquat[W]), 1 - 2 * (blendquat[X] * blendquat[X] + blendquat[Y] * blendquat[Y]), 0,
		0, 0, 0, 1
	]
	return matrix_rotation_global(blendedmat)
}

function tl_value_clamp_constraint(vid, val, target = null)
{
	if (target = null)
		target = id
	if (target.object_index = obj_keyframe)
		target = target.timeline
	if (target.type = e_tl_type.MODIFIER)
		target = target.parent

	var axis;
	if (vid >= e_value.POS_X && vid <= e_value.POS_Z)
	{
		axis = vid - e_value.POS_X
		return tl_constraint_limit_value(val, target.value[e_value.LIMIT_POS_MIN_ENABLED_X + axis], target.value[e_value.LIMIT_POS_MIN_X + axis], target.value[e_value.LIMIT_POS_MAX_ENABLED_X + axis], target.value[e_value.LIMIT_POS_MAX_X + axis])
	}
	else if (vid >= e_value.ROT_X && vid <= e_value.ROT_Z)
	{
		axis = vid - e_value.ROT_X
		return tl_constraint_limit_value(val, target.value[e_value.LIMIT_ROT_MIN_ENABLED_X + axis], target.value[e_value.LIMIT_ROT_MIN_X + axis], target.value[e_value.LIMIT_ROT_MAX_ENABLED_X + axis], target.value[e_value.LIMIT_ROT_MAX_X + axis])
	}
	else if (vid >= e_value.BEND_ANGLE_X && vid <= e_value.BEND_ANGLE_Z)
	{
		axis = vid - e_value.BEND_ANGLE_X
		return tl_constraint_limit_value(val, target.value[e_value.LIMIT_BEND_MIN_ENABLED_X + axis], target.value[e_value.LIMIT_BEND_MIN_X + axis], target.value[e_value.LIMIT_BEND_MAX_ENABLED_X + axis], target.value[e_value.LIMIT_BEND_MAX_X + axis])
	}
	else if (vid >= e_value.SCA_X && vid <= e_value.SCA_Z)
	{
		axis = vid - e_value.SCA_X
		return tl_constraint_limit_value(val, target.value[e_value.LIMIT_SCALE_MIN_ENABLED_X + axis], target.value[e_value.LIMIT_SCALE_MIN_X + axis], target.value[e_value.LIMIT_SCALE_MAX_ENABLED_X + axis], target.value[e_value.LIMIT_SCALE_MAX_X + axis])
	}

	return val
}

/// @desc Evaluates timeline transforms and returns inherited pose bending.
/// CppGen matrix transformmatrix
/// CppGen vec transformpos
/// CppGen vec transformrot
/// CppGen vec transformsca
/// CppGen vec transformpartpos
/// CppGen vec transformpartrot
/// CppGen matrix transformnoscale
function tl_update_transform(usepaths, updatepose, hasik)
{
	// Get parent matrix
	if (parent != app)
	{
		matrix_parent_rotation = matrix_copy(parent.matrix_rotation)
		
		if (inherit_rot_point)
			matrix_parent = matrix_copy(parent.matrix_render)
		else
			matrix_parent = matrix_copy(parent.matrix)
		
		// Parent is a body part and we're locked to bended half
		if (parent.type = e_tl_type.MODEL_PART && lock_bend && parent.model_part != null && parent.model_part.bend_part != null)
		{
			var bend = vec3(
				parent.value_inherit[e_value.BEND_ANGLE_X],
				parent.value_inherit[e_value.BEND_ANGLE_Y],
				parent.value_inherit[e_value.BEND_ANGLE_Z]
			);
			var bendmat = model_part_get_bend_matrix(parent.model_part, bend, point3D(0));
			matrix_parent = matrix_multiply(bendmat, matrix_parent)
			matrix_parent_rotation = matrix_multiply(bendmat, matrix_parent_rotation)
		}
	}
	else
	{
		matrix_parent = MAT_IDENTITY
		matrix_parent_rotation = MAT_IDENTITY
	}
	
	// Orient to path object
	if (usepaths)
	{
		var path = value[e_value.PATH_OBJ];
		if (path != null && array_length(path.path_table) > 0)
		{
			var offset, curpos, mat;
			offset = value[e_value.PATH_OFFSET]
		
			// Get current position
			curpos = tl_path_offset_get_position(path, offset)
		
			// Make rotation matrix and add path position
			var n, t;
			n = vec3_normalize(vec3(curpos[PATH_NORMAL_X], curpos[PATH_NORMAL_Y], curpos[PATH_NORMAL_Z]))
			t = vec3_normalize(vec3(curpos[PATH_TANGENT_X], curpos[PATH_TANGENT_Y], curpos[PATH_TANGENT_Z]))
		
			mat = matrix_create_rotate_to(t, n)
		
			// If path is closed, check if object is before/after ends
			if (!path.path_closed)
			{
				if (offset <= 0)
					curpos = tl_path_offset_get_position(path, 0)
				else if (offset >= path.path_length)
					curpos = tl_path_offset_get_position(path, path.path_length)
			}
		
			mat = matrix_multiply(mat, matrix_create(curpos, vec3(0), vec3(1)))
		
			matrix_parent = matrix_multiply(matrix_parent, mat)
			matrix_parent_rotation = matrix_multiply(matrix_parent_rotation, mat)
		
			if (is_array(path.matrix))
			{
				matrix_parent = matrix_multiply(matrix_parent, path.matrix)
				matrix_parent_rotation = matrix_multiply(matrix_parent_rotation, path.matrix_rotation)
			}
		}
	}
	
	// Add body part position and rotation
	if (type = e_tl_type.MODEL_PART && model_part != null)
	{
		var transformpartpos, transformpartrot, partchanged;
		transformpartpos = point3D(0)
		if (part_of != null)
			transformpartpos = point3D(model_part.position[X], model_part.position[Y], model_part.position[Z])
		
		transformpartrot = point3D(model_part.rotation[X], model_part.rotation[Y], model_part.rotation[Z])
		
		partchanged = (!transform_part_cache_valid || transform_part_cache_id != model_part)
		for (var j = X; j <= Z; j++)
			if (transformpartpos[j] != transform_part_cache_pos[j] || transformpartrot[j] != transform_part_cache_rot[j])
				partchanged = true
		
		if (partchanged)
		{
			transform_part_cache_matrix = matrix_create(transformpartpos, transformpartrot, vec3(1))
			transform_part_cache_pos = transformpartpos
			transform_part_cache_rot = transformpartrot
			transform_part_cache_id = model_part
			transform_part_cache_valid = true
		}
		
		matrix_parent = matrix_multiply(transform_part_cache_matrix, matrix_parent)
		matrix_parent_rotation = matrix_multiply(transform_part_cache_matrix, matrix_parent_rotation)
	}
	
	// Keep rotation independent of inherited scale and shear for view controls
	matrix_parent_rotation[MAT_X] = 0
	matrix_parent_rotation[MAT_Y] = 0
	matrix_parent_rotation[MAT_Z] = 0

	// Create main matrix
	var transformpos, transformrot, transformsca;
	transformpos = point3D(value[e_value.POS_X], value[e_value.POS_Y], value[e_value.POS_Z])
	transformrot = vec3(value[e_value.ROT_X], value[e_value.ROT_Y], value[e_value.ROT_Z])
	transformsca = vec3(value[e_value.SCA_X], value[e_value.SCA_Y], value[e_value.SCA_Z])
	if (modifier_values_applied)
	{
		var scaletarget = value[e_value.SCALE_TARGET];
		if (scaletarget != null && instance_exists(scaletarget) && value[e_value.COPY_SCALE_BLEND] > 0)
			for (var axis = X; axis <= Z; axis++)
				if (value[e_value.COPY_SCALE_X + axis])
				{
					var targetscale = tl_constraint_limit_value(scaletarget.value[e_value.SCA_X + axis], scaletarget.value[e_value.LIMIT_SCALE_MIN_ENABLED_X + axis], scaletarget.value[e_value.LIMIT_SCALE_MIN_X + axis], scaletarget.value[e_value.LIMIT_SCALE_MAX_ENABLED_X + axis], scaletarget.value[e_value.LIMIT_SCALE_MAX_X + axis]);
					transformsca[axis] = lerp(transformsca[axis], targetscale, value[e_value.COPY_SCALE_BLEND])
				}
		for (var axis = X; axis <= Z; axis++)
		{
			transformpos[axis] = tl_constraint_limit_value(transformpos[axis], value[e_value.LIMIT_POS_MIN_ENABLED_X + axis], value[e_value.LIMIT_POS_MIN_X + axis], value[e_value.LIMIT_POS_MAX_ENABLED_X + axis], value[e_value.LIMIT_POS_MAX_X + axis])
			transformrot[axis] = tl_constraint_limit_value(transformrot[axis], value[e_value.LIMIT_ROT_MIN_ENABLED_X + axis], value[e_value.LIMIT_ROT_MIN_X + axis], value[e_value.LIMIT_ROT_MAX_ENABLED_X + axis], value[e_value.LIMIT_ROT_MAX_X + axis])
			transformsca[axis] = tl_constraint_limit_value(transformsca[axis], value[e_value.LIMIT_SCALE_MIN_ENABLED_X + axis], value[e_value.LIMIT_SCALE_MIN_X + axis], value[e_value.LIMIT_SCALE_MAX_ENABLED_X + axis], value[e_value.LIMIT_SCALE_MAX_X + axis])
		}
	}
	
	var localchanged = !transform_local_cache_valid;
	for (var j = X; j <= Z; j++)
		if (transformpos[j] != transform_local_pos[j] || transformrot[j] != transform_local_rot[j] || transformsca[j] != transform_local_scale[j])
			localchanged = true
	
	if (localchanged)
	{
		matrix_local = matrix_create(transformpos, transformrot, transformsca)
		transform_local_pos = transformpos
		transform_local_rot = transformrot
		transform_local_scale = transformsca
		transform_local_cache_valid = true
	}

	var transformmatrix = matrix_multiply(matrix_local, matrix_parent);
	matrix_rotation = matrix_multiply(matrix_create(vec3(0), transformrot, vec3(1)), matrix_parent_rotation)
	matrix_rotation_copy_parent = (inherit_rotation ? matrix_copy(matrix_parent_rotation) : MAT_IDENTITY)
	matrix_rotation_copy_outer = MAT_IDENTITY
	
	// Remove old rotation and re-add own
	if (!inherit_rotation)
	{
		matrix_rotation = matrix_create(vec3(0), transformrot, vec3(1))
		matrix_remove_rotation(transformmatrix)
		transformmatrix = matrix_multiply(matrix_create(point3D(0), transformrot, vec3(1)), transformmatrix)
	}
	
	// Get current matrix for IK
	matrix_parent_pre_ik = matrix_copy(transformmatrix)
	
	// Add IK orientation
	if (hasik)
	{
		transformmatrix = matrix_multiply(part_joints_matrix[0], transformmatrix)
		matrix_rotation = matrix_multiply(part_joints_matrix[0], matrix_rotation)
		matrix_rotation_copy_outer = matrix_multiply(part_joints_matrix[0], matrix_rotation_copy_outer)
	}
	
	// Check body part model timeline is "Inherit pose" is enabled, look at parent of root model and search for matching body parts to inherit from
	var posebend, posetl, poseik;
	posebend = vec3(0)
	posetl = null
	poseik = false
	
	transform_pose_scale = vec3(1)
	if (updatepose && part_of != null && part_of.inherit_pose && part_of.parent != app)
	{
		with (part_of.parent)
			posetl = tl_part_find(other.model_part_name)
		
		if (posetl != null)
		{
			// Local orientation
			transformmatrix = matrix_multiply(posetl.matrix_local, transformmatrix)
			matrix_rotation = matrix_multiply(matrix_create(vec3(0), posetl.transform_local_rot, vec3(1)), matrix_rotation)
			matrix_rotation_copy_outer = matrix_multiply(matrix_create(vec3(0), posetl.transform_local_rot, vec3(1)), matrix_rotation_copy_outer)
			if (inherit_scale)
				transform_pose_scale = posetl.transform_local_scale
			
			// Bend
			for (var j = X; j <= Z; j++)
				posebend[j] = posetl.value_inherit[e_value.BEND_ANGLE_X + j]
			
			// IK
			poseik = (array_length(posetl.part_joints_matrix) > 0 && posetl.value[e_value.IK_TARGET] != null)
			if (poseik)
			{
				transformmatrix = matrix_multiply(posetl.part_joints_matrix[0], transformmatrix)
				matrix_rotation = matrix_multiply(posetl.part_joints_matrix[0], matrix_rotation)
				matrix_rotation_copy_outer = matrix_multiply(posetl.part_joints_matrix[0], matrix_rotation_copy_outer)
			}
		}
	}
	
	// No scale or "resize" mode
	if (scale_resize || !inherit_scale || type = e_tl_type.PARTICLE_SPAWNER)
	{
		// Get actual scale
		transformsca = vec3_mul(transformsca, transform_pose_scale)
		
		var tl = id;
		while (true)
		{
			var par = tl.parent;
			if (!tl.inherit_scale || par = app)
				break
			
			transformsca = vec3_mul(transformsca, par.transform_local_scale)
			transformsca = vec3_mul(transformsca, par.transform_pose_scale)
			tl = par
		}
		
		// Remove scale
		var transformparmat, transformnoscale;
		matrix_remove_scale(matrix_parent)
		transformparmat = matrix_copy(matrix_parent)
		
		// Remove rotation
		if (!inherit_rotation)
			matrix_remove_rotation(transformparmat)
		matrix_parent_position = matrix_copy(transformparmat)
		
		transformnoscale = matrix_multiply(matrix_create(transformpos, transformrot, vec3(1)), transformparmat)
		
		if (hasik)
			transformnoscale = matrix_multiply(part_joints_matrix[0], transformnoscale)
		
		// Keep pose rotation in the rebuilt basis and apply pose scale with the other local scales
		if (posetl != null)
		{
			transformnoscale = matrix_multiply(matrix_create(point3D(0), posetl.transform_local_rot, vec3(1)), transformnoscale)
			if (poseik)
				transformnoscale = matrix_multiply(posetl.part_joints_matrix[0], transformnoscale)
		}

		for (var p = 0; p < 11; p++)
			transformmatrix[p] = transformnoscale[p]
		
		// Re-add calculated or own scale
		transformmatrix = matrix_multiply(matrix_create(point3D(0), vec3(0), transformsca), transformmatrix)
	}
	else
		matrix_parent_position = matrix_copy(matrix_parent)
	
	// Replace position
	if (!inherit_position)
	{
		matrix_parent_position = MAT_IDENTITY
		matrix_remove_rotation(matrix_parent)
		transformmatrix[MAT_X] = transformpos[X]
		transformmatrix[MAT_Y] = transformpos[Y]
		transformmatrix[MAT_Z] = transformpos[Z]
	}
	
	// Create rotation point
	if (type = e_tl_type.CAMERA && value[e_value.CAM_ROTATE])
	{
		world_pos_rotate = matrix_position(transformmatrix)
		transformmatrix[MAT_X] += lengthdir_x(value[e_value.CAM_ROTATE_DISTANCE], value[e_value.CAM_ROTATE_ANGLE_XY] + 90) * lengthdir_x(1, value[e_value.CAM_ROTATE_ANGLE_Z])
		transformmatrix[MAT_Y] += lengthdir_y(value[e_value.CAM_ROTATE_DISTANCE], value[e_value.CAM_ROTATE_ANGLE_XY] + 90) * lengthdir_x(1, value[e_value.CAM_ROTATE_ANGLE_Z])
		transformmatrix[MAT_Z] += lengthdir_z(value[e_value.CAM_ROTATE_DISTANCE], value[e_value.CAM_ROTATE_ANGLE_Z])
	}
	
	// Set world position
	world_pos = matrix_position(transformmatrix)
	matrix = transformmatrix
	
	// Add rotation point
	matrix_render = matrix_multiply(matrix_create(point3D_mul(rot_point_render, -1), vec3(0), vec3(1)), transformmatrix)
	
	return posebend
}
