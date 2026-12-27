/// @desc Updates matrixes and positions.
/// CppGen vec posebend
/// CppGen int updateflags
/// CppGen int childflags

function tl_constraint_has_matrix_target(tl)
{
	if (!tl.modifier_values_applied)
		return false

	if (tl.value[e_value.POS_TARGET] != null && instance_exists(tl.value[e_value.POS_TARGET]) && tl.value[e_value.COPY_POS_BLEND] > 0)
		for (var axis = X; axis <= Z; axis++)
			if (tl.value[e_value.COPY_POS_X + axis])
				return true
	if (tl.value[e_value.ROT_TARGET] != null && instance_exists(tl.value[e_value.ROT_TARGET]) && tl.value[e_value.COPY_ROT_BLEND] > 0)
		for (var axis = X; axis <= Z; axis++)
			if (tl.value[e_value.COPY_ROT_X + axis])
				return true
	if (tl.value[e_value.LOOK_AT_TARGET] != null && instance_exists(tl.value[e_value.LOOK_AT_TARGET]) && tl.value[e_value.LOOK_AT_BLEND] > 0)
		return true
	if (tl.value[e_value.BEND_IK_TARGET] != null && instance_exists(tl.value[e_value.BEND_IK_TARGET]) && tl.value[e_value.BEND_IK_INFLUENCE] > 0)
		return true
	if (tl.value[e_value.COPY_BEND_TARGET] != null && instance_exists(tl.value[e_value.COPY_BEND_TARGET]) && tl.value[e_value.COPY_BEND_BLEND] > 0)
		for (var axis = X; axis <= Z; axis++)
			if (tl.value[e_value.COPY_BEND_X + axis])
				return true

	return false
}

function tl_constraint_matrix_targets(tl)
{
	var targets, copyenabled;
	targets = []
	if (!tl.modifier_values_applied)
		return targets

	if (tl.value[e_value.POS_TARGET] != null && instance_exists(tl.value[e_value.POS_TARGET]) && tl.value[e_value.COPY_POS_BLEND] > 0)
	{
		copyenabled = false
		for (var axis = X; axis <= Z; axis++)
			if (tl.value[e_value.COPY_POS_X + axis])
				copyenabled = true
		if (copyenabled)
			array_push(targets, tl.value[e_value.POS_TARGET])
	}

	if (tl.value[e_value.ROT_TARGET] != null && instance_exists(tl.value[e_value.ROT_TARGET]) && tl.value[e_value.COPY_ROT_BLEND] > 0)
	{
		copyenabled = false
		for (var axis = X; axis <= Z; axis++)
			if (tl.value[e_value.COPY_ROT_X + axis])
				copyenabled = true
		if (copyenabled)
			array_push(targets, tl.value[e_value.ROT_TARGET])
	}

	if (tl.value[e_value.LOOK_AT_TARGET] != null && instance_exists(tl.value[e_value.LOOK_AT_TARGET]) && tl.value[e_value.LOOK_AT_BLEND] > 0)
		array_push(targets, tl.value[e_value.LOOK_AT_TARGET])

	if (tl.value[e_value.BEND_IK_TARGET] != null && instance_exists(tl.value[e_value.BEND_IK_TARGET]) && tl.value[e_value.BEND_IK_INFLUENCE] > 0)
		array_push(targets, tl.value[e_value.BEND_IK_TARGET])

	if (tl.value[e_value.COPY_BEND_TARGET] != null && instance_exists(tl.value[e_value.COPY_BEND_TARGET]) && tl.value[e_value.COPY_BEND_BLEND] > 0)
	{
		copyenabled = false
		for (var axis = X; axis <= Z; axis++)
			if (tl.value[e_value.COPY_BEND_X + axis])
				copyenabled = true
		if (copyenabled)
			array_push(targets, tl.value[e_value.COPY_BEND_TARGET])
	}

	return targets
}

function tl_update_matrix_dependency_reaches(startindex, targetindex, dependencies, indexmap, ordered, tlamount)
{
	var visited, pending, pendingindex;
	visited = array_create(tlamount, false)
	pending = [ startindex ]
	pendingindex = 0
	visited[startindex] = true
	while (pendingindex < array_length(pending))
	{
		var currentindex;
		currentindex = pending[pendingindex]
		pendingindex++
		if (currentindex = targetindex)
			return true

		for (var i = 0; i < array_length(dependencies[currentindex]); i++)
		{
			var dependency = dependencies[currentindex][i];
			if (!ds_map_exists(indexmap, dependency))
				continue

			var dependencyindex = indexmap[?dependency];
			if (!ordered[dependencyindex] && !visited[dependencyindex])
			{
				visited[dependencyindex] = true
				array_push(pending, dependencyindex)
			}
		}
	}

	return false
}

function tl_update_matrix_order(tlamount)
{
	var hasmatrixtarget, matrix_order, matrix_order_index, matrix_ordered, matrix_dependencies, matrixordercount, orderkey, matrixtargets;
	hasmatrixtarget = false
	for (var i = 0; i < tlamount; i++)
		if (tl_constraint_has_matrix_target(app.project_timeline_list[|i]))
		{
			hasmatrixtarget = true
			break
		}

	if (!hasmatrixtarget)
		return null

	// Reuse the order only while the timeline hierarchy and active dependencies are unchanged
	orderkey = []
	matrixtargets = []
	for (var i = 0; i < tlamount; i++)
	{
		var curtl = app.project_timeline_list[|i];
		var targets = tl_constraint_matrix_targets(curtl);
		array_push(orderkey, curtl)
		array_push(orderkey, curtl.parent)
		array_push(orderkey, array_length(targets))
		for (var j = 0; j < array_length(targets); j++)
			array_push(orderkey, targets[j])
		array_push(matrixtargets, targets)
	}

	if (app.project_matrix_order_key != null && array_equals(app.project_matrix_order_key, orderkey))
		return app.project_matrix_order_cache

	matrix_order = []
	matrix_order_index = ds_map_create()
	matrix_ordered = array_create(tlamount, false)
	matrix_dependencies = array_create(tlamount, [])
	for (var i = 0; i < tlamount; i++)
		matrix_order_index[?app.project_timeline_list[|i]] = i

	for (var i = 0; i < tlamount; i++)
	{
		var curtl, dependencies, targets;
		curtl = app.project_timeline_list[|i]
		dependencies = []
		if (curtl.parent != app && instance_exists(curtl.parent) && ds_map_exists(matrix_order_index, curtl.parent))
			array_push(dependencies, curtl.parent)
		targets = matrixtargets[i]
		for (var j = 0; j < array_length(targets); j++)
			if (ds_map_exists(matrix_order_index, targets[j]))
				array_push(dependencies, targets[j])
		matrix_dependencies[i] = dependencies
	}

	matrixordercount = 0
	while (matrixordercount < tlamount)
	{
		var matrixorderadded;
		matrixorderadded = false
		for (var orderindex = 0; orderindex < tlamount; orderindex++)
		{
			if (matrix_ordered[orderindex])
				continue

			var matrixorderready;
			matrixorderready = true
			for (var i = 0; i < array_length(matrix_dependencies[orderindex]); i++)
			{
				var dependencyindex = matrix_order_index[?matrix_dependencies[orderindex][i]];
				if (!matrix_ordered[dependencyindex])
				{
					matrixorderready = false
					break
				}
			}

			if (matrixorderready)
			{
				array_push(matrix_order, app.project_timeline_list[|orderindex])
				matrix_ordered[orderindex] = true
				matrixordercount++
				matrixorderadded = true
			}
		}

		if (!matrixorderadded)
		{
			var cycleindex;
			cycleindex = -1
			for (var orderindex = 0; orderindex < tlamount && cycleindex < 0; orderindex++)
			{
				if (matrix_ordered[orderindex])
					continue

				var curtl, parentready, cyclemember;
				curtl = app.project_timeline_list[|orderindex]
				parentready = (curtl.parent = app || !instance_exists(curtl.parent) || !ds_map_exists(matrix_order_index, curtl.parent) || matrix_ordered[matrix_order_index[?curtl.parent]])
				if (!parentready)
					continue

				cyclemember = false
				for (var i = 0; i < array_length(matrix_dependencies[orderindex]) && !cyclemember; i++)
				{
					var dependencyindex = matrix_order_index[?matrix_dependencies[orderindex][i]];
					if (!matrix_ordered[dependencyindex] && tl_update_matrix_dependency_reaches(dependencyindex, orderindex, matrix_dependencies, matrix_order_index, matrix_ordered, tlamount))
						cyclemember = true
				}
				if (cyclemember)
					cycleindex = orderindex
			}

			// If a malformed parent hierarchy prevents finding a cycle member, still make progress.
			if (cycleindex < 0)
				for (var orderindex = 0; orderindex < tlamount; orderindex++)
					if (!matrix_ordered[orderindex])
					{
						var curtl = app.project_timeline_list[|orderindex];
						if (curtl.parent = app || !instance_exists(curtl.parent) || !ds_map_exists(matrix_order_index, curtl.parent) || matrix_ordered[matrix_order_index[?curtl.parent]])
						{
							cycleindex = orderindex
							break
						}
					}

			if (cycleindex < 0)
				for (var orderindex = 0; orderindex < tlamount; orderindex++)
					if (!matrix_ordered[orderindex])
					{
						cycleindex = orderindex
						break
					}
			array_push(matrix_order, app.project_timeline_list[|cycleindex])
			matrix_ordered[cycleindex] = true
			matrixordercount++
		}
	}
	ds_map_destroy(matrix_order_index)

	app.project_matrix_order_key = orderkey
	app.project_matrix_order_cache = matrix_order
	return matrix_order
}

function tl_update_matrix(usepaths = false, updateik = true, updatepose = false)
{
	var tlamount, matrixchanged, viewupdate, worldupdate, start, matrix_order, matrixorderlength;
	tlamount = ds_list_size(app.project_timeline_list)
	matrixchanged = false
	viewupdate = false
	worldupdate = false

	if (object_index = obj_timeline)
		start = ds_list_find_index(app.project_timeline_list, id)
	else
		start = 0

	if (start = -1)
		return 0

	// Copy constraints can reference timelines later in the list
	matrix_order = tl_update_matrix_order(tlamount)
	matrixorderlength = (matrix_order != null ? array_length(matrix_order) : tlamount - start)

	for (var i = 0; i < matrixorderlength; i++)
	{
		var curtl = (matrix_order != null ? matrix_order[i] : app.project_timeline_list[|start + i]);
		if (curtl.type = e_tl_type.MODIFIER)
		{
			curtl.update_matrix = false
			curtl.update_value_flags = 0
			continue
		}

		// Re-evaluate bend IK while its target may have moved
		if (curtl.modifier_values_applied && (curtl.value[e_value.BEND_IK_TARGET] != null || curtl.value[e_value.LOOK_AT_TARGET] != null || curtl.value[e_value.POS_TARGET] != null || curtl.value[e_value.ROT_TARGET] != null || curtl.value[e_value.SCALE_TARGET] != null || curtl.value[e_value.COPY_BEND_TARGET] != null))
			curtl.update_matrix = true
		
		// Re-evaluate followers along their path when they or their path changed
		if (usepaths && curtl.path_follow_update)
		{
			curtl.path_follow_update = false
			curtl.update_value_flags = curtl.update_value_flags | e_tl_update.TRANSFORM
		}
		
		// Update children
		if (updateik && !updatepose && (curtl.type = e_tl_type.CHARACTER || curtl.type = e_tl_type.EQUIPMENT || curtl.type = e_tl_type.SPECIAL_BLOCK || curtl.type = e_tl_type.MODEL))
			for (var t = 0; t < ds_list_size(curtl.tree_list); t++)
				if (curtl.tree_list[|t].inherit_pose)
					array_push(app.project_inherit_pose_array, curtl.tree_list[|t])

		// Force update for shake modifier check
		if (curtl.value[e_value.MODIFIER_SHAKE] && curtl.modifier_shake_update) {
			curtl.update_matrix = true
			curtl.modifier_shake_update = false // Updated in app_update_animate
		}

		if (!curtl.update_matrix && curtl.update_value_flags = 0)
			continue
		
		// Delay timeline update if we inherit pose
		if (updateik && !updatepose && (array_length(app.project_inherit_pose_array) > 0) && array_contains(app.project_inherit_pose_array, curtl))
		{
			curtl.update_matrix = false
			continue
		}
		
		if (usepaths && (curtl.type = e_tl_type.PATH || curtl.type = e_tl_type.PATH_POINT))
		{
			curtl.update_matrix = false
			curtl.update_value_flags = 0
			continue
		}
		
		with (curtl)
		{
			matrixchanged = true

			if (type = e_tl_type.TEXT && name = "")
				tl_update_display_name()

			// A camera used as a texture affects every view
			if (type = e_tl_type.CAMERA && cam_surf = null && !cam_surf_required)
			{
				with (obj_view)
				{
					if (surface_camera_last = other.id)
						update = true

					update_gizmos = true
				}
			}
			else
				viewupdate = true
			
			if (type_is_visible(type) && type != e_tl_type.CAMERA && !type_is_light(type))
				worldupdate = true
			
			var updateflags, transformupdate, appearanceupdate, bendupdate, hasik, posebend;
			updateflags = (update_matrix ? e_tl_update.ALL : update_value_flags)
			transformupdate = ((updateflags & e_tl_update.TRANSFORM) != 0)
			appearanceupdate = ((updateflags & e_tl_update.APPEARANCE) != 0)
			hasik = (array_length(part_joints_matrix) > 0 && value[e_value.IK_TARGET] != null)

			if (hasik && (updateflags & e_tl_update.BEND) != 0)
				transformupdate = true
			
			if (type = e_tl_type.MODEL_PART && value[e_value.MODIFIER_SHAKE] && value[e_value.MODIFIER_SHAKE_BEND])
				updateflags = updateflags | e_tl_update.BEND
			
			posebend = bend_pose_inherit
			
			if (transformupdate)
			{
				posebend = tl_update_transform(usepaths, updatepose, hasik)
				
				if (value[e_value.MODIFIER_SHAKE] && value[e_value.MODIFIER_SHAKE_INTENSITY] != 0)
				{
					var shaketime, shakepos, shakerot;
					var shakeoffset, shakestrength;
					shaketime = modifier_shake_step
					shakeoffset = value[e_value.MODIFIER_SHAKE_OFFSET]
					
					if (value[e_value.MODIFIER_SHAKE_OFFSET_AUTOMATIC])
						shakeoffset += modifier_shake_auto_offset
					shakestrength = value[e_value.MODIFIER_SHAKE_INTENSITY]
					
					if (value[e_value.MODIFIER_SHAKE_KEYFRAME_INFLUENCE] > 0)
						shakestrength *= lerp(1, dsin(keyframe_progress_ease * 180), value[e_value.MODIFIER_SHAKE_KEYFRAME_INFLUENCE])
					else if (value[e_value.MODIFIER_SHAKE_KEYFRAME_INFLUENCE] < 0)
						shakestrength *= lerp(1, 1 - dsin(keyframe_progress_ease * 180), abs(value[e_value.MODIFIER_SHAKE_KEYFRAME_INFLUENCE]))
				
					shakepos = vec3(0)
					shakerot = vec3(0)
				
					if (value[e_value.MODIFIER_SHAKE_POSITION])
					{
						shakepos = vec3(simplex1d_lib(shaketime + shakeoffset), simplex1d_lib(shaketime + shakeoffset + 1000), simplex1d_lib(shaketime + shakeoffset + 2000))
						shakepos = vec3_mul(shakepos, shakestrength * value[e_value.MODIFIER_SHAKE_POSITION_POWER])
						matrix[MAT_X] += shakepos[X]
						matrix[MAT_Y] += shakepos[Y]
						matrix[MAT_Z] += shakepos[Z]
					}
				
					if (value[e_value.MODIFIER_SHAKE_ROTATION])
					{
						shakerot = vec3(simplex1d_lib(shaketime + shakeoffset + 100), simplex1d_lib(shaketime + shakeoffset + 1100), simplex1d_lib(shaketime + shakeoffset + 2100))
						shakerot = vec3_mul(shakerot, shakestrength * value[e_value.MODIFIER_SHAKE_ROTATION_POWER])
						var shakemat = matrix_create(vec3(0), shakerot, vec3(1));
						matrix = matrix_multiply(shakemat, matrix)
						matrix_rotation = matrix_multiply(shakemat, matrix_rotation)
						matrix_rotation_copy_outer = matrix_multiply(shakemat, matrix_rotation_copy_outer)
					}
				}
				
				var copyrotation = false;
				var rot_target = value[e_value.ROT_TARGET];
				var copyrot_enabled = false;
				var copyrot_all_axes = true;
				if (modifier_values_applied && rot_target != null && instance_exists(rot_target) && value[e_value.COPY_ROT_BLEND] > 0)
					for (var axis = X; axis <= Z; axis++)
						if (value[e_value.COPY_ROT_X + axis])
							copyrot_enabled = true
						else
							copyrot_all_axes = false

				if (copyrot_enabled)
				{
					var currentrot, targetrot, offsetrot, copyrotscale, copyrotpos;
					currentrot = matrix_rotation_global(matrix_rotation)
					targetrot = matrix_copy(rot_target.matrix_rotation)
					
					if (value[e_value.COPY_ROT_BEND] && rot_target.type = e_tl_type.MODEL_PART && rot_target.model_part != null && rot_target.model_part.bend_part != null)
					{
						var targetbend = vec3(rot_target.value_inherit[e_value.BEND_ANGLE_X], rot_target.value_inherit[e_value.BEND_ANGLE_Y], rot_target.value_inherit[e_value.BEND_ANGLE_Z]);
						targetrot = matrix_multiply(model_part_get_bend_matrix(rot_target.model_part, targetbend, point3D(0, 0, 0), vec3(1)), targetrot)
					}
					
					targetrot = matrix_multiply(matrix_create(vec3(0), vec3(value[e_value.COPY_ROT_OFFSET_X], value[e_value.COPY_ROT_OFFSET_Y], value[e_value.COPY_ROT_OFFSET_Z]), vec3(1)), targetrot)
					if (copyrot_all_axes)
						offsetrot = tl_constraint_blend_rotation(matrix_rotation, targetrot, value[e_value.COPY_ROT_BLEND])
					else
					{
						targetrot = matrix_rotation_global(targetrot)
						offsetrot = currentrot
						for (var axis = X; axis <= Z; axis++)
							if (value[e_value.COPY_ROT_X + axis])
								offsetrot[axis] += angle_difference_fix(targetrot[axis], currentrot[axis]) * value[e_value.COPY_ROT_BLEND]
					}
					var copyrotlocalmat = matrix_multiply(matrix_inverse(matrix_rotation_copy_outer), matrix_create(vec3(0), offsetrot, vec3(1)))
					copyrotlocalmat = matrix_multiply(copyrotlocalmat, matrix_inverse(matrix_rotation_copy_parent))
					var copyrotlocal = matrix_rotation_global(copyrotlocalmat)
					for (var axis = X; axis <= Z; axis++)
					{
						copyrotlocal[axis] = transform_local_rot[axis] + angle_difference_fix(copyrotlocal[axis], transform_local_rot[axis])
						if (modifier_values_applied)
							copyrotlocal[axis] = tl_constraint_limit_value(copyrotlocal[axis], value[e_value.LIMIT_ROT_MIN_ENABLED_X + axis], value[e_value.LIMIT_ROT_MIN_X + axis], value[e_value.LIMIT_ROT_MAX_ENABLED_X + axis], value[e_value.LIMIT_ROT_MAX_X + axis])
					}
					var copyrotglobal = matrix_multiply(matrix_rotation_copy_outer, matrix_create(vec3(0), copyrotlocal, vec3(1)))
					copyrotglobal = matrix_multiply(copyrotglobal, matrix_rotation_copy_parent)
					copyrotscale = vec3_mul(transform_local_scale, transform_pose_scale)
					if (inherit_scale)
					{
						var tl = id;
						while (true)
						{
							var par = tl.parent;
							if (!tl.inherit_scale || par = app)
								break
							copyrotscale = vec3_mul(copyrotscale, par.transform_local_scale)
							copyrotscale = vec3_mul(copyrotscale, par.transform_pose_scale)
							tl = par
						}
					}
					copyrotpos = matrix_position(matrix)
					matrix = matrix_multiply(matrix_create(vec3(0), vec3(0), copyrotscale), copyrotglobal)
					matrix = matrix_multiply(matrix, matrix_create(copyrotpos, vec3(0), vec3(1)))
					matrix_rotation = copyrotglobal
					copyrotation = true
				}
				
				if (modifier_values_applied && value[e_value.POS_TARGET] != null && instance_exists(value[e_value.POS_TARGET]) && value[e_value.COPY_POS_BLEND] > 0)
				{
					var copyposenabled = false;
					for (var axis = X; axis <= Z; axis++)
						if (value[e_value.COPY_POS_X + axis])
							copyposenabled = true
					var copyposbefore = matrix_position(matrix)
					var targetposmat = matrix_copy(value[e_value.POS_TARGET].matrix);
					
					if (value[e_value.COPY_POS_BEND] && value[e_value.POS_TARGET].type = e_tl_type.MODEL_PART && value[e_value.POS_TARGET].model_part != null && value[e_value.POS_TARGET].model_part.bend_part != null)
					{
						var targetbend = vec3(value[e_value.POS_TARGET].value_inherit[e_value.BEND_ANGLE_X], value[e_value.POS_TARGET].value_inherit[e_value.BEND_ANGLE_Y], value[e_value.POS_TARGET].value_inherit[e_value.BEND_ANGLE_Z]);
						targetposmat = matrix_multiply(model_part_get_bend_matrix(value[e_value.POS_TARGET].model_part, targetbend, point3D(0, 0, 0), vec3(1)), targetposmat)
					}
					
					if (value[e_value.COPY_POS_CHILD])
					{
						var localoffset = vec3(value[e_value.POS_X] + value[e_value.COPY_POS_OFFSET_X], value[e_value.POS_Y] + value[e_value.COPY_POS_OFFSET_Y], value[e_value.POS_Z] + value[e_value.COPY_POS_OFFSET_Z]);
						targetposmat = matrix_multiply(matrix_create(localoffset, vec3(0), vec3(1)), targetposmat)
					}
					
					for (var axis = X; axis <= Z; axis++)
						if (value[e_value.COPY_POS_X + axis])
						{
							var targetcoordinate = targetposmat[MAT_X + axis];
							if (!value[e_value.COPY_POS_CHILD])
								targetcoordinate += value[e_value.POS_X + axis] + value[e_value.COPY_POS_OFFSET_X + axis]
							matrix[MAT_X + axis] = lerp(matrix[MAT_X + axis], targetcoordinate, value[e_value.COPY_POS_BLEND])
						}

					if (copyposenabled)
					{
						var posbasis = matrix_parent_position;
						var posbasisdet = posbasis[0] * (posbasis[5] * posbasis[10] - posbasis[6] * posbasis[9]) - posbasis[1] * (posbasis[4] * posbasis[10] - posbasis[6] * posbasis[8]) + posbasis[2] * (posbasis[4] * posbasis[9] - posbasis[5] * posbasis[8]);
						var constrainedlocalpos;
						if (abs(posbasisdet) > 0.000001)
						{
							var copiedpos = matrix_position(matrix)
							var copiedposmat = matrix_multiply(matrix_create(copiedpos, vec3(0), vec3(1)), matrix_inverse(posbasis))
							constrainedlocalpos = matrix_position(copiedposmat)
						}
						else
							constrainedlocalpos = transform_local_pos

						for (var axis = X; axis <= Z; axis++)
							constrainedlocalpos[axis] = tl_constraint_limit_value(constrainedlocalpos[axis], value[e_value.LIMIT_POS_MIN_ENABLED_X + axis], value[e_value.LIMIT_POS_MIN_X + axis], value[e_value.LIMIT_POS_MAX_ENABLED_X + axis], value[e_value.LIMIT_POS_MAX_X + axis])

						var constrainedposmat = matrix_multiply(matrix_create(constrainedlocalpos, vec3(0), vec3(1)), posbasis)
						for (var axis = X; axis <= Z; axis++)
							matrix[MAT_X + axis] = (abs(posbasisdet) > 0.000001 ? constrainedposmat[MAT_X + axis] : copyposbefore[axis])
					}
				}
				
				if (modifier_values_applied && value[e_value.LOOK_AT_TARGET] != null)
				{
					var lookmat, lookrot, lookpos;
					lookmat = matrix_copy(matrix_rotation)
					lookpos = matrix_position(value[e_value.LOOK_AT_TARGET].matrix)
					lookrot = point_direction_3d(matrix_position(matrix), lookpos)
					lookrot = vec3_add(lookrot, vec3(value[e_value.LOOK_AT_OFFSET_X], value[e_value.LOOK_AT_OFFSET_Y], value[e_value.LOOK_AT_OFFSET_Z]))
					lookrot = tl_constraint_blend_rotation(lookmat, matrix_create(vec3(0), lookrot, vec3(1)), value[e_value.LOOK_AT_BLEND])
					lookrot = matrix_create(vec3(0), lookrot, vec3(1))
					matrix_remove_rotation(matrix)
					matrix = matrix_multiply(lookrot, matrix)
					matrix_rotation = lookrot
				}
				
				if ((modifier_values_applied && (value[e_value.ROT_TARGET] != null || value[e_value.POS_TARGET] != null || value[e_value.SCALE_TARGET] != null || value[e_value.LOOK_AT_TARGET] != null)) || value[e_value.MODIFIER_SHAKE])
				{
					world_pos = matrix_position(matrix)
					if (!copyrotation)
					{
						matrix_rotation = matrix_copy(matrix)
						matrix_remove_scale(matrix_rotation)
					}
					matrix_render = matrix_multiply(matrix_create(point3D_mul(rot_point_render, -1), vec3(0), vec3(1)), matrix)
				}
				
				if (modifier_values_applied && type = e_tl_type.MODEL_PART && model_part != null && value[e_value.BEND_IK_TARGET] != null)
				{
					var targetrot, bendik;
					targetrot = matrix_copy(value[e_value.BEND_IK_TARGET].matrix)
					targetrot[MAT_X] = 0
					targetrot[MAT_Y] = 0
					targetrot[MAT_Z] = 0
					matrix_remove_scale(targetrot)
					bendik = matrix_rotation_global(matrix_multiply(targetrot, matrix_inverse(matrix)))
					for (var axis = X; axis <= Z; axis++)
					{
						var bendangle = bendik[axis] * (model_part.bend_invert[axis] ? -1 : 1) * value[e_value.BEND_IK_INFLUENCE]
						value_inherit[e_value.BEND_ANGLE_X + axis] = bendangle
					}
					updateflags = updateflags | e_tl_update.BEND
				}
				
				if (bend_pose_inherit[X] != posebend[X] || bend_pose_inherit[Y] != posebend[Y] || bend_pose_inherit[Z] != posebend[Z])
				{
					bend_pose_inherit = posebend
					updateflags = updateflags | e_tl_update.BEND
				}

				if (type = e_tl_type.MODEL_PART)
					model_part_shape_render_matrix_part = null
			}
			
			bendupdate = ((updateflags & e_tl_update.BEND) != 0)
			
			if ((updateflags & e_tl_update.SCALE) != 0)
			{
				// Scale for position controls
				value_inherit[e_value.SCA_X] = 1
				value_inherit[e_value.SCA_Y] = 1
				value_inherit[e_value.SCA_Z] = 1
				
				var tl = id;
				while (1)
				{
					var par = tl.parent;
					if (par = app)
						break

					value_inherit[e_value.SCA_X] *= par.value[e_value.SCA_X]
					value_inherit[e_value.SCA_Y] *= par.value[e_value.SCA_Y]
					value_inherit[e_value.SCA_Z] *= par.value[e_value.SCA_Z]

					if (!par.inherit_scale)
						break
					
					tl = par
				}
			}
			
			// Inherit
			var lastalpha, lasttex, ikblend, tl
			lastalpha = value_inherit[e_value.ALPHA];
			lasttex = value_inherit[e_value.TEXTURE_OBJ]
			ikblend = value[e_value.IK_BLEND] * hasik
			
			if (appearanceupdate)
			{
				value_inherit[e_value.ALPHA] = value[e_value.ALPHA] // Multiplied
				value_inherit[e_value.RGB_ADD] = value[e_value.RGB_ADD] // Added
				value_inherit[e_value.RGB_SUB] = value[e_value.RGB_SUB] // Added
				value_inherit[e_value.RGB_MUL] = value[e_value.RGB_MUL] // Multiplied
				value_inherit[e_value.HSB_ADD] = value[e_value.HSB_ADD] // Added
				value_inherit[e_value.HSB_SUB] = value[e_value.HSB_SUB] // Added
				value_inherit[e_value.HSB_MUL] = value[e_value.HSB_MUL] // Multiplied
				value_inherit[e_value.MIX_COLOR] = value[e_value.MIX_COLOR] // Added
				value_inherit[e_value.GLOW_COLOR] = value[e_value.GLOW_COLOR] // Multiplied
				value_inherit[e_value.MIX_PERCENT] = value[e_value.MIX_PERCENT] // Added
				value_inherit[e_value.EMISSIVE] = value[e_value.EMISSIVE] // Added
				value_inherit[e_value.METALLIC] = value[e_value.METALLIC] // Added
				value_inherit[e_value.ROUGHNESS] = value[e_value.ROUGHNESS] // Added
				value_inherit[e_value.NORMAL_STRENGTH] = value[e_value.NORMAL_STRENGTH] // Added
				value_inherit[e_value.SUBSURFACE] = value[e_value.SUBSURFACE] // Added
				value_inherit[e_value.SUBSURFACE_RADIUS_RED] = value[e_value.SUBSURFACE_RADIUS_RED] // Multiplied
				value_inherit[e_value.SUBSURFACE_RADIUS_GREEN] = value[e_value.SUBSURFACE_RADIUS_GREEN] // Multiplied
				value_inherit[e_value.SUBSURFACE_RADIUS_BLUE] = value[e_value.SUBSURFACE_RADIUS_BLUE] // Multiplied
				value_inherit[e_value.SUBSURFACE_COLOR] = value[e_value.SUBSURFACE_COLOR] // Multiplied
				value_inherit[e_value.WIND_INFLUENCE] = value[e_value.WIND_INFLUENCE] // Multiplied
				value_inherit[e_value.VISIBLE] = value[e_value.VISIBLE]
				value_inherit[e_value.TEXTURE_OBJ] = value[e_value.TEXTURE_OBJ] // Overwritten
				value_inherit[e_value.TEXTURE_MATERIAL_OBJ] = value[e_value.TEXTURE_MATERIAL_OBJ] // Overwritten
				value_inherit[e_value.TEXTURE_NORMAL_OBJ] = value[e_value.TEXTURE_NORMAL_OBJ] // Overwritten
			}
			
			if (bendupdate)
			{
				value_inherit[e_value.BEND_ANGLE_X] = value[e_value.BEND_ANGLE_X] * (1 - ikblend) // Added
				value_inherit[e_value.BEND_ANGLE_Y] = value[e_value.BEND_ANGLE_Y] * (1 - ikblend) // Added
				value_inherit[e_value.BEND_ANGLE_Z] = value[e_value.BEND_ANGLE_Z] * (1 - ikblend) // Added
				if (type = e_tl_type.MODEL_PART && value[e_value.MODIFIER_SHAKE] && value[e_value.MODIFIER_SHAKE_BEND])
				{
					var bendshakeoffset, bendshakestrength;
					bendshakeoffset = value[e_value.MODIFIER_SHAKE_OFFSET] + (value[e_value.MODIFIER_SHAKE_OFFSET_AUTOMATIC] ? modifier_shake_auto_offset : 0)
					bendshakestrength = value[e_value.MODIFIER_SHAKE_INTENSITY]
					
					if (value[e_value.MODIFIER_SHAKE_KEYFRAME_INFLUENCE] > 0)
						bendshakestrength *= lerp(1, dsin(keyframe_progress_ease * 180), value[e_value.MODIFIER_SHAKE_KEYFRAME_INFLUENCE])
					else if (value[e_value.MODIFIER_SHAKE_KEYFRAME_INFLUENCE] < 0)
						bendshakestrength *= lerp(1, 1 - dsin(keyframe_progress_ease * 180), abs(value[e_value.MODIFIER_SHAKE_KEYFRAME_INFLUENCE]))
					
					for (var axis = X; axis <= Z; axis++)
						value_inherit[e_value.BEND_ANGLE_X + axis] += simplex1d_lib(modifier_shake_step + bendshakeoffset + 200 + axis * 1000) * bendshakestrength * value[e_value.MODIFIER_SHAKE_BEND_POWER]
				}
			}
			
			var inhalpha, inhcolor, inhglowcolor, inhvis, inhbend, inhtex, inhsurf, inhsubsurf;
			inhalpha = appearanceupdate
			inhcolor = appearanceupdate
			inhglowcolor = appearanceupdate
			inhvis = appearanceupdate
			inhbend = bendupdate
			inhtex = appearanceupdate
			inhsurf = appearanceupdate
			inhsubsurf = appearanceupdate

			if (bendupdate)
				for (var j = X; j <= Z; j++)
					value_inherit[e_value.BEND_ANGLE_X + j] += posebend[j]
			
			tl = id
			
			while (appearanceupdate || (inhbend && tl.inherit_bend))
			{
				var par = tl.parent;
				if (par = app)
					break
				
				if (appearanceupdate)
				{
					if (!tl.inherit_alpha)
						inhalpha = false

					if (!tl.inherit_color)
						inhcolor = false

					if (!tl.inherit_glow_color)
						inhglowcolor = false

					if (!tl.inherit_visibility)
						inhvis = false

					if (!tl.inherit_texture || tl.value[e_value.TEXTURE_OBJ] > 0)
						inhtex = false

					if (!tl.inherit_surface || tl.value[e_value.TEXTURE_MATERIAL_OBJ] > 0)
						inhsurf = false

					if (!tl.inherit_subsurface)
						inhsubsurf = false
				}
				
				if (!tl.inherit_bend)
					inhbend = false
				
				if (inhalpha)
					value_inherit[e_value.ALPHA] *= par.value[e_value.ALPHA]
				
				if (inhcolor)
				{
					if (par.value[e_value.RGB_ADD] != c_black)
						value_inherit[e_value.RGB_ADD] = color_add(value_inherit[e_value.RGB_ADD], par.value[e_value.RGB_ADD])
					
					if (par.value[e_value.RGB_SUB] != c_black)
						value_inherit[e_value.RGB_SUB] = color_add(value_inherit[e_value.RGB_SUB], par.value[e_value.RGB_SUB])
					
					if (par.value[e_value.RGB_MUL] != c_white)
						value_inherit[e_value.RGB_MUL] = color_multiply(value_inherit[e_value.RGB_MUL], par.value[e_value.RGB_MUL])
					
					if (par.value[e_value.HSB_ADD] != c_black)
						value_inherit[e_value.HSB_ADD] = color_add(value_inherit[e_value.HSB_ADD], par.value[e_value.HSB_ADD])
					
					if (par.value[e_value.HSB_SUB] != c_black)
						value_inherit[e_value.HSB_SUB] = color_add(value_inherit[e_value.HSB_SUB], par.value[e_value.HSB_SUB])
					
					if (par.value[e_value.HSB_MUL] != c_white)
						value_inherit[e_value.HSB_MUL] = color_multiply(value_inherit[e_value.HSB_MUL], par.value[e_value.HSB_MUL])
					
					if (par.value[e_value.MIX_COLOR] != c_black)
						value_inherit[e_value.MIX_COLOR] = color_add(value_inherit[e_value.MIX_COLOR], par.value[e_value.MIX_COLOR])
					
					value_inherit[e_value.MIX_PERCENT] = clamp(value_inherit[e_value.MIX_PERCENT] + par.value[e_value.MIX_PERCENT], 0, 1)
				}
				
				if (inhsurf)
				{
					value_inherit[e_value.TEXTURE_MATERIAL_OBJ] = par.value[e_value.TEXTURE_MATERIAL_OBJ]
					value_inherit[e_value.TEXTURE_NORMAL_OBJ] = par.value[e_value.TEXTURE_NORMAL_OBJ]
					value_inherit[e_value.NORMAL_STRENGTH] = par.value[e_value.NORMAL_STRENGTH]
					value_inherit[e_value.METALLIC] = clamp(value_inherit[e_value.METALLIC] + par.value[e_value.METALLIC], 0, 1)
					value_inherit[e_value.ROUGHNESS] = clamp(value_inherit[e_value.ROUGHNESS] * par.value[e_value.ROUGHNESS], 0, 1)
					value_inherit[e_value.EMISSIVE] = (value_inherit[e_value.EMISSIVE] + par.value[e_value.EMISSIVE])
				}
				
				if (inhsubsurf)
				{
					value_inherit[e_value.SUBSURFACE] = value_inherit[e_value.SUBSURFACE] + par.value[e_value.SUBSURFACE]
					value_inherit[e_value.SUBSURFACE_RADIUS_RED] = clamp(value_inherit[e_value.SUBSURFACE_RADIUS_RED] * par.value[e_value.SUBSURFACE_RADIUS_RED], 0, 1)
					value_inherit[e_value.SUBSURFACE_RADIUS_GREEN] = clamp(value_inherit[e_value.SUBSURFACE_RADIUS_GREEN] * par.value[e_value.SUBSURFACE_RADIUS_GREEN], 0, 1)
					value_inherit[e_value.SUBSURFACE_RADIUS_BLUE] = clamp(value_inherit[e_value.SUBSURFACE_RADIUS_BLUE] * par.value[e_value.SUBSURFACE_RADIUS_BLUE], 0, 1)
					
					if (par.value[e_value.SUBSURFACE_COLOR] != c_white)
						value_inherit[e_value.SUBSURFACE_COLOR] = color_multiply(value_inherit[e_value.SUBSURFACE_COLOR], par.value[e_value.SUBSURFACE_COLOR])
				}
				
				if (inhglowcolor && (par.value[e_value.GLOW_COLOR] != c_white))
					value_inherit[e_value.GLOW_COLOR] = color_multiply(value_inherit[e_value.GLOW_COLOR], par.value[e_value.GLOW_COLOR])
				
				if (inhvis)
					value_inherit[e_value.VISIBLE] *= par.value[e_value.VISIBLE]
				
				if (inhbend)
				{
					value_inherit[e_value.BEND_ANGLE_X] += par.value[e_value.BEND_ANGLE_X]
					value_inherit[e_value.BEND_ANGLE_Y] += par.value[e_value.BEND_ANGLE_Y]
					value_inherit[e_value.BEND_ANGLE_Z] += par.value[e_value.BEND_ANGLE_Z]
				}
				
				if (inhtex)
					value_inherit[e_value.TEXTURE_OBJ] = par.value[e_value.TEXTURE_OBJ]
				
				if (appearanceupdate)
					value_inherit[e_value.WIND_INFLUENCE] *= par.value[e_value.WIND_INFLUENCE]
				
				tl = par
			}
			
			if (appearanceupdate)
			{
				if (lastalpha != value_inherit[e_value.ALPHA])
					render_list_default_update = true

				colors_ext = (value_inherit[e_value.ALPHA] < 1 ||
							  value_inherit[e_value.RGB_ADD] - value_inherit[e_value.RGB_SUB] != c_black ||
							  value_inherit[e_value.HSB_ADD] - value_inherit[e_value.HSB_SUB] != c_black ||
							  value_inherit[e_value.HSB_MUL] < c_white ||
							  value_inherit[e_value.MIX_PERCENT] > 0 ||
							  part_mixing_shapes)
			}
			
			// Add bend angle from IK
			if (bendupdate && hasik)
				value_inherit[e_value.BEND_ANGLE_X] += part_joint_bend_angle * ikblend

			if (bendupdate && modifier_values_applied && type = e_tl_type.MODEL_PART && model_part != null && model_part.bend_part != null)
			{
				var copybendtarget = value[e_value.COPY_BEND_TARGET];
				if (copybendtarget != null && instance_exists(copybendtarget) && copybendtarget != id && copybendtarget.type = e_tl_type.MODEL_PART && copybendtarget.model_part != null && copybendtarget.model_part.bend_part != null)
					for (var axis = X; axis <= Z; axis++)
						if (value[e_value.COPY_BEND_X + axis])
						{
							var targetbend = tl_constraint_limit_value(copybendtarget.value[e_value.BEND_ANGLE_X + axis], copybendtarget.value[e_value.LIMIT_BEND_MIN_ENABLED_X + axis], copybendtarget.value[e_value.LIMIT_BEND_MIN_X + axis], copybendtarget.value[e_value.LIMIT_BEND_MAX_ENABLED_X + axis], copybendtarget.value[e_value.LIMIT_BEND_MAX_X + axis]);
							value_inherit[e_value.BEND_ANGLE_X + axis] = lerp(value_inherit[e_value.BEND_ANGLE_X + axis], targetbend + value[e_value.COPY_BEND_OFFSET_X + axis], value[e_value.COPY_BEND_BLEND])
						}

				for (var axis = X; axis <= Z; axis++)
					value_inherit[e_value.BEND_ANGLE_X + axis] = tl_constraint_limit_value(value_inherit[e_value.BEND_ANGLE_X + axis], value[e_value.LIMIT_BEND_MIN_ENABLED_X + axis], value[e_value.LIMIT_BEND_MIN_X + axis], value[e_value.LIMIT_BEND_MAX_ENABLED_X + axis], value[e_value.LIMIT_BEND_MAX_X + axis])
			}
			
			if ((appearanceupdate || bendupdate) && (value_inherit[e_value.ALPHA] * 1000) != 0)
			{
				// Update 3D planes if texture changed
				if (lasttex != value_inherit[e_value.TEXTURE_OBJ] && model_part != null && model_part.has_3d_plane)
					tl_update_model_shape()
				else
				// Update bend if angle changed
					tl_update_model_shape_bend()
			}
			
			// Update objects following this path
			if (transformupdate && type = e_tl_type.PATH)
			{
				for (var f = 0; f < array_length(app.project_use_path_tl_array); f++)
				{
					with (app.project_use_path_tl_array[f])
					{
						if (value[e_value.PATH_OBJ] = other.id)
							path_follow_update = true
					}
				}
			}
			
			// Followers evaluated without their path are evaluated again in the path pass
			if (!usepaths && value[e_value.PATH_OBJ] != null)
				path_follow_update = true
			
			// Update path
			if (transformupdate && type = e_tl_type.PATH_POINT && parent != app && parent.type = e_tl_type.PATH)
				parent.path_update = true
			
			// Forward categories in timeline order, retaining the full path for structural edits
			// Do not prune on effective parent values: clamping and texture precedence are order dependent
			var childflags = updateflags & e_tl_update.INHERITED;
			
			// Keep dependent children conservative, including bend locks and their descendants
			if (bendupdate)
				childflags = childflags | e_tl_update.TRANSFORM
			
			if (update_matrix || childflags != 0)
			{
				for (var t = 0; t < ds_list_size(tree_list); t++)
				{
					if (update_matrix)
						tree_list[|t].update_matrix = true
					else
					{
						var flags = childflags;

						if (!tree_list[|t].inherit_bend && (flags & e_tl_update.BEND) != 0)
							flags -= e_tl_update.BEND
						
						tree_list[|t].update_value_flags = tree_list[|t].update_value_flags | flags
					}
				}
			}
			
			// Update render resource
			if (lasttex != value_inherit[e_value.TEXTURE_OBJ] && tl_get_render_visible())
				tl_update_render_res()
			
			// Update shape matrices, vertex buffers and visibility
			if (type = e_tl_type.MODEL_PART && model_part != null &&
				(transformupdate || model_part_shape_render_matrix_part != model_part))
				tl_update_model_shape_render(appearanceupdate)
			
			update_matrix = false
			update_value_flags = 0
		}
	}
	
	if (matrixchanged)
		app.project_matrix_update_id++

	// Update view buffers for accurate object placing
	if (worldupdate)
		render_world_changed()
	else if (viewupdate)
		view_changed()
	
	update_matrix = false
	
	// Inverse kinematics
	if (updateik)
	{
		if (app.project_ik_part_array = null)
		{
			app.project_ik_part_array = []
			with (obj_timeline)
				if (tl_supports_ik())
					array_push(app.project_ik_part_array, id)
		}
		
		tl_update_ik(app.project_ik_part_array)
	}
	
	// Update models with "inherit pose"
	if (updateik && !updatepose && array_length(app.project_inherit_pose_array) > 0)
	{
		for (var i = 0; i < array_length(app.project_inherit_pose_array); i++)
			app.project_inherit_pose_array[i].update_matrix = true
		
		with (app)
			tl_update_matrix(false, false, true)
		
		app.project_inherit_pose_array = []
	}
}