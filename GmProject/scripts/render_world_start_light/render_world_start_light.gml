/// @desc Render the scene from the light's point of view.
/// @arg from
/// @arg to
/// @arg sampleoffset
/// @arg timeline

function render_world_start_light(from, to, offset, tl)
{
	var areasizex, areasizez;
	areasizex = 0
	areasizez = 0
	render_light_from = from
	render_light_to = to
	render_light_offset = offset
	render_light_near = 1
	render_light_far = tl.value[e_value.LIGHT_RANGE]
	render_light_color = tl.value[e_value.LIGHT_COLOR]
	render_light_strength = tl.value[e_value.LIGHT_STRENGTH]
	render_light_specular_strength = tl.value[e_value.LIGHT_SPECULAR_STRENGTH]
	render_light_size = tl.value[e_value.LIGHT_SIZE]
	render_light_fade_size = tl.value[e_value.LIGHT_FADE_SIZE]
	render_light_realistic_falloff = tl.realistic_falloff
	render_light_gobo_texture = spr_shape
	render_light_gobo_enabled = false
	render_light_gobo_offset_x = 0
	render_light_gobo_offset_y = 0
	render_light_gobo_repeat_x = 1
	render_light_gobo_repeat_y = 1
	render_light_spot_sharpness = 0
	
	if (tl.type = e_tl_type.POINT_LIGHT)
	{
		render_light_fov = 90
	}
	else if (tl.type = e_tl_type.SPOT_LIGHT)
	{
		render_light_fov = tl.value[e_value.LIGHT_SPOT_RADIUS]
		render_light_spot_sharpness = tl.value[e_value.LIGHT_SPOT_SHARPNESS]
	}
	else if (tl.type = e_tl_type.AREA_LIGHT)
	{
		areasizex = max(0, tl.value[e_value.LIGHT_AREA_SIZE_X])
		areasizez = max(0, tl.value[e_value.LIGHT_AREA_SIZE_Z])
		render_light_fov = 90
		render_light_spot_sharpness = -1
		render_light_size = 0
	}

	if (tl.type = e_tl_type.SPOT_LIGHT || tl.type = e_tl_type.AREA_LIGHT)
	{
		var gobo = tl.value[e_value.TEXTURE_OBJ];
		if (gobo != null)
		{
			render_light_gobo_texture = gobo.texture
			render_light_gobo_enabled = true
		}
		render_light_gobo_offset_x = tl.value[e_value.LIGHT_SPOT_GOBO_H_OFFSET]
		render_light_gobo_offset_y = tl.value[e_value.LIGHT_SPOT_GOBO_V_OFFSET]
		render_light_gobo_repeat_x = tl.value[e_value.LIGHT_SPOT_GOBO_H_REPEAT]
		render_light_gobo_repeat_y = tl.value[e_value.LIGHT_SPOT_GOBO_V_REPEAT]
	}
	
	gpu_set_ztestenable(true)
	var lightup = vec3(0, 0, 1);
	if (tl.type = e_tl_type.AREA_LIGHT)
		lightup = vec3(tl.matrix[8], tl.matrix[9], tl.matrix[10])
	
	// Get origin matrix for spot and area lights
	if (tl.type = e_tl_type.SPOT_LIGHT || tl.type = e_tl_type.AREA_LIGHT)
	{
		if (tl.type = e_tl_type.AREA_LIGHT)
		{
			spot_view_matrix = matrix_create_lookat(render_light_from, render_light_to, lightup)
			spot_proj_matrix = matrix_build_projection_ortho(areasizex, areasizez, render_light_near, render_light_far)
			camera_set_view_mat(cam_render, spot_view_matrix)
			camera_set_proj_mat(cam_render, spot_proj_matrix)
			camera_apply(cam_render)
			spot_view_proj_matrix = matrix_multiply(spot_view_matrix, matrix_create(vec3(0), vec3(0), vec3(2 / areasizex, 2 / areasizez, 1)))
		}
		else
		{
			render_set_projection(render_light_from, render_light_to, lightup, render_light_fov, 1, render_light_near, render_light_far)
			spot_proj_matrix = matrix_get(matrix_projection)
			spot_view_matrix = matrix_get(matrix_view)
			spot_view_proj_matrix = matrix_multiply(spot_view_matrix, spot_proj_matrix)
		}
		
		render_spot_matrix = spot_view_proj_matrix
	}
	
	render_proj_from = point3D_add(render_light_from, render_light_offset)
	render_shadow_from = render_proj_from
	if (tl.type = e_tl_type.AREA_LIGHT)
	{
		var lightto = point3D_add(render_light_to, render_light_offset)
		light_view_matrix = matrix_create_lookat(render_proj_from, lightto, lightup)
		light_proj_matrix = matrix_build_projection_ortho(areasizex, areasizez, render_light_near, render_light_far)
		camera_set_view_mat(cam_render, light_view_matrix)
		camera_set_proj_mat(cam_render, light_proj_matrix)
		camera_apply(cam_render)
		light_view_proj_matrix = matrix_multiply(light_view_matrix, matrix_create(vec3(0), vec3(0), vec3(2 / areasizex, 2 / areasizez, 1)))
	}
	else
	{
		render_set_projection(render_proj_from, point3D_add(render_light_to, render_light_offset), lightup, render_light_fov, 1, render_light_near, render_light_far)
		light_proj_matrix = matrix_get(matrix_projection)
		light_view_matrix = matrix_get(matrix_view)
		light_view_proj_matrix = matrix_multiply(light_view_matrix, light_proj_matrix)
	}
	
	proj_depth_near = render_light_near
	proj_depth_far = render_light_far
	
	render_shadow_matrix = light_view_proj_matrix
}
