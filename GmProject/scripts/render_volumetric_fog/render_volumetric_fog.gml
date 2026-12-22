function render_volumetric_fog_active()
{
	for (var i = 0; i < ds_list_size(app.project_timeline_list); i++)
	{
		var tl = app.project_timeline_list[|i];
		var volumetricFogEnabled = (tl.volumetric_fog_override != null ? tl.volumetric_fog_override : tl.value[e_value.FOG_VOLUME_ENABLED]);
		if (volumetricFogEnabled && tl.render_visible && tl.value[e_value.FOG_VOLUME_DENSITY] > 0 && tl.value_inherit[e_value.ALPHA] > 0)
			return true
	}
	return false
}

function render_volumetric_fog(basesurf, scenedepth)
{
	if (!render_volumetric_fog_active())
		return basesurf

	var fogLightMax = 31;
	var fogLightAmount = 0;
	var fogLightData = array_create(fogLightMax * 20, 0);
	for (var i = 0; i < ds_list_size(app.project_timeline_list); i++)
	{
		var light = app.project_timeline_list[|i];
		if (!type_is_light(light.type) || !light.value_inherit[e_value.VISIBLE] || light.hide || !light.mode_visible[renderer_current] || light.value_inherit[e_value.ALPHA] <= 0)
			continue
		if (fogLightAmount >= fogLightMax)
			break

		var range = light.value[e_value.LIGHT_RANGE];
		var strength = light.value[e_value.LIGHT_STRENGTH] * light.value[e_value.LIGHT_VOLUME_STRENGTH];
		if (range <= 0 || strength <= 0)
			continue

		var lightKind = 0;
		var direction = vec3(0);
		var areaAxis = vec3(0);
		var spotRadius = 0;
		var areaHalfX = 0;
		var areaHalfZ = 0;
		if (light.type = e_tl_type.SPOT_LIGHT || light.type = e_tl_type.AREA_LIGHT)
		{
			direction = vec3(light.matrix[4] + light.matrix[0] * 0.0001, light.matrix[5] + light.matrix[1] * 0.0001, light.matrix[6] + light.matrix[2] * 0.0001);
			if (vec3_length(direction) <= 0.000001)
				continue
			direction = vec3_normalize(direction)
			lightKind = (light.type = e_tl_type.SPOT_LIGHT ? 1 : 2)
			if (light.type = e_tl_type.SPOT_LIGHT)
				spotRadius = clamp(light.value[e_value.LIGHT_SPOT_RADIUS], 0, 179)
			else
			{
				areaHalfX = max(0, light.value[e_value.LIGHT_AREA_SIZE_X]) * 0.5
				areaHalfZ = max(0, light.value[e_value.LIGHT_AREA_SIZE_Z]) * 0.5
				areaAxis = vec3(light.matrix[0], light.matrix[1], light.matrix[2])
				if (areaHalfX <= 0 || areaHalfZ <= 0 || vec3_length(areaAxis) <= 0.000001)
					continue
				areaAxis = vec3_normalize(areaAxis)
			}
		}

		var offset = fogLightAmount * 20;
		fogLightData[offset] = light.world_pos[X];
		fogLightData[offset + 1] = light.world_pos[Y];
		fogLightData[offset + 2] = light.world_pos[Z];
		fogLightData[offset + 3] = range;
		fogLightData[offset + 4] = direction[X];
		fogLightData[offset + 5] = direction[Y];
		fogLightData[offset + 6] = direction[Z];
		fogLightData[offset + 7] = (lightKind = 1 ? spotRadius : areaHalfX);
		fogLightData[offset + 8] = color_get_red(light.value[e_value.LIGHT_COLOR]) / 255;
		fogLightData[offset + 9] = color_get_green(light.value[e_value.LIGHT_COLOR]) / 255;
		fogLightData[offset + 10] = color_get_blue(light.value[e_value.LIGHT_COLOR]) / 255;
		fogLightData[offset + 11] = strength;
		fogLightData[offset + 12] = light.value[e_value.LIGHT_FADE_SIZE];
		fogLightData[offset + 13] = light.value[e_value.LIGHT_SPOT_SHARPNESS];
		fogLightData[offset + 14] = light.realistic_falloff;
		fogLightData[offset + 15] = lightKind;
		fogLightData[offset + 16] = areaAxis[X];
		fogLightData[offset + 17] = areaAxis[Y];
		fogLightData[offset + 18] = areaAxis[Z];
		fogLightData[offset + 19] = areaHalfZ;
		fogLightAmount++
	}

	render_surface_volume_front = surface_require(render_surface_volume_front, render_width, render_height, true, surface_r32float)
	render_surface_volume_back = surface_require(render_surface_volume_back, render_width, render_height, true, surface_r32float)

	for (var i = 0; i < ds_list_size(app.project_timeline_list); i++)
	{
		var tl = app.project_timeline_list[|i];
		var volumetricFogEnabled = (tl.volumetric_fog_override != null ? tl.volumetric_fog_override : tl.value[e_value.FOG_VOLUME_ENABLED]);
		if (!volumetricFogEnabled || !tl.render_visible || tl.value[e_value.FOG_VOLUME_DENSITY] <= 0 || tl.value_inherit[e_value.ALPHA] <= 0)
			continue

		var fogTopCutoff = tl.value[e_value.FOG_TOP_CUTOFF];
		var fogTopCutoffHeight = 0;
		var fogTopCutoffSoftness = 0;
		var fogBounds = null;
		if ((fogTopCutoff > 0 && fogTopCutoff < 16) || tl.value[e_value.FOG_COLOR_RAMP_ENABLED])
		{
			with (tl)
			{
				if ((type = e_tl_type.CUBE || type = e_tl_type.CONE || type = e_tl_type.CYLINDER || type = e_tl_type.SPHERE || type = e_tl_type.SURFACE) && temp != null && temp.shape_vbuffer != null)
					fogBounds = vbuffer_get_bounds(temp.shape_vbuffer, matrix_multiply(matrix_render, matrix_inverse_ext(matrix)))
				else
					fogBounds = tl_get_bounds(true, matrix_inverse_ext(matrix))
			}
			if (fogBounds != null && fogTopCutoff > 0 && fogTopCutoff < 16)
			{
				var fogBoundsHeight = max(fogBounds[1][Z] - fogBounds[0][Z], 0);
				fogTopCutoffHeight = lerp(fogBounds[0][Z], fogBounds[1][Z], fogTopCutoff / 16)
				fogTopCutoffSoftness = tl.value[e_value.FOG_TOP_CUTOFF_SOFTNESS] * fogBoundsHeight;
			}
			else if (fogTopCutoff > 0 && fogTopCutoff < 16)
				fogTopCutoffSoftness = tl.value[e_value.FOG_TOP_CUTOFF_SOFTNESS] * 16;
		}
		var fogBoundsMin = fogBounds != null ? fogBounds[0] : [ -8, -8, -8 ];
		var fogBoundsMax = fogBounds != null ? fogBounds[1] : [ 8, 8, 8 ];
		var colorRamp = fog_ramp_parse(tl.value[e_value.FOG_COLOR_RAMP], 0, tl.value[e_value.FOG_VOLUME_COLOR], 1, tl.value[e_value.FOG_VOLUME_COLOR]);
		var densityRamp = fog_ramp_parse(tl.value[e_value.FOG_DENSITY_RAMP], tl.value[e_value.FOG_RAMP_LOW_POSITION], tl.value[e_value.FOG_RAMP_LOW], tl.value[e_value.FOG_RAMP_HIGH_POSITION], tl.value[e_value.FOG_RAMP_HIGH]);
		var colorRampData = array_create(8 * 4, 0);
		var densityRampData = array_create(8 * 4, 0);
		var colorRampCount = min(array_length(colorRamp) div 2, 8);
		var densityRampCount = min(array_length(densityRamp) div 2, 8);
		for (var r = 0; r < colorRampCount; r++)
		{
			var colorRampOffset = r * 4;
			colorRampData[colorRampOffset] = color_get_red(colorRamp[r * 2 + 1]) / 255;
			colorRampData[colorRampOffset + 1] = color_get_green(colorRamp[r * 2 + 1]) / 255;
			colorRampData[colorRampOffset + 2] = color_get_blue(colorRamp[r * 2 + 1]) / 255;
			colorRampData[colorRampOffset + 3] = colorRamp[r * 2]
		}
		for (var r = 0; r < densityRampCount; r++)
		{
			var densityRampOffset = r * 4;
			densityRampData[densityRampOffset] = color_get_red(densityRamp[r * 2 + 1]) / 255;
			densityRampData[densityRampOffset + 1] = color_get_green(densityRamp[r * 2 + 1]) / 255;
			densityRampData[densityRampOffset + 2] = color_get_blue(densityRamp[r * 2 + 1]) / 255;
			densityRampData[densityRampOffset + 3] = densityRamp[r * 2]
		}

		render_volumetric_tl = tl

		// Capture the nearest front-facing entry depth.
		surface_set_target(render_surface_volume_front)
		{
			draw_clear(c_white)
			gpu_set_blendmode_ext(bm_one, bm_zero)
			gpu_set_zwriteenable(true)
			gpu_set_zfunc(cmpfunc_lessequal)
			render_world_start(depth_far)
			render_world(e_render_mode.VOLUMETRIC_FOG_ENTRY)
			render_world_done()
			gpu_set_blendmode(bm_normal)
		}
		surface_reset_target()

		// Capture the farthest back-facing exit depth.
		surface_set_target(render_surface_volume_back)
		{
			draw_clear(c_black)
			gpu_clear_depth(0)
			gpu_set_blendmode_ext(bm_one, bm_zero)
			gpu_set_zwriteenable(true)
			gpu_set_zfunc(cmpfunc_greater)
			render_world_start(depth_far)
			render_world(e_render_mode.VOLUMETRIC_FOG_EXIT)
			render_world_done()
			gpu_set_blendmode(bm_normal)
		}
		surface_reset_target()
		gpu_set_zfunc(cmpfunc_lessequal)

		// Copy the current scene before compositing this volume.
		var prevsurf = (basesurf = render_surface_hdr[0] ? render_surface_hdr[1] : render_surface_hdr[0]);
		prevsurf = surface_require(prevsurf, render_width, render_height, false, surface_rgba16float)
		surface_set_target(prevsurf)
		{
			draw_clear_alpha(c_black, 0)
			gpu_set_blendmode_ext(bm_one, bm_zero)
			draw_surface_exists(basesurf, 0, 0)
			gpu_set_blendmode(bm_normal)
		}
		surface_reset_target()

		// Integrate density along the visible part of the volume ray.
		surface_set_target(basesurf)
		{
			draw_clear_alpha(c_black, 0)
			render_shader_obj = shader_map[?shader_volumetric_fog]
			with (render_shader_obj)
			{
				shader_set(shader)
				texture_set_stage(sampler_handle[e_sampler.DEPTH_BUFFER], surface_get_texture(scenedepth))
				texture_set_stage(sampler_handle[e_sampler.VOLUME_FRONT], surface_get_texture(render_surface_volume_front))
				texture_set_stage(sampler_handle[e_sampler.VOLUME_BACK], surface_get_texture(render_surface_volume_back))
				gpu_set_texfilter_ext(sampler_handle[e_sampler.DEPTH_BUFFER], false)
				gpu_set_texfilter_ext(sampler_handle[e_sampler.VOLUME_FRONT], false)
				gpu_set_texfilter_ext(sampler_handle[e_sampler.VOLUME_BACK], false)
				render_set_uniform(e_uniform.NEAR, depth_near)
				render_set_uniform(e_uniform.FAR, depth_far)
				render_set_uniform(e_uniform.PROJ_MATRIX_INV, matrix_inverse_ext(proj_matrix))
				render_set_uniform(e_uniform.VIEW_MATRIX_INV, matrix_inverse_ext(view_matrix))
				render_set_uniform_color(e_uniform.COLOR, tl.value[e_value.FOG_VOLUME_COLOR], 1)
				render_set_uniform_color(e_uniform.FOG_VOLUME_COLOR, tl.value_inherit[e_value.RGB_MUL], tl.value_inherit[e_value.ALPHA])
				render_set_uniform(e_uniform.FOG_VOLUME_DENSITY, tl.value[e_value.FOG_VOLUME_DENSITY])
				render_set_uniform(e_uniform.FOG_VOLUME_EDGE, tl.value[e_value.FOG_VOLUME_EDGE])
				render_set_uniform_color(e_uniform.FOG_VOLUME_EXTINCTION_COLOR, tl.value[e_value.FOG_VOLUME_EXTINCTION_COLOR], 1)
				render_set_uniform(e_uniform.FOG_VOLUME_SCATTERING, tl.value[e_value.FOG_VOLUME_SCATTERING])
				render_set_uniform(e_uniform.FOG_VOLUME_ABSORPTION, tl.value[e_value.FOG_VOLUME_ABSORPTION])
				render_set_uniform(e_uniform.FOG_VOLUME_ANISOTROPY, tl.value[e_value.FOG_VOLUME_ANISOTROPY])
				render_set_uniform_vec3(e_uniform.LIGHT_DIRECTION, app.env_sun_direction[X], app.env_sun_direction[Y], app.env_sun_direction[Z])
				var sunVolumeStrength = (app.env_sunlight_color != c_black ? app.env_sunlight_strength * app.env_sunlight_volume_strength : 0)
				render_set_uniform_color(e_uniform.LIGHT_COLOR, app.env_sunlight_color_final, sunVolumeStrength)
				render_set_uniform_int(e_uniform.LIGHT_AMOUNT, fogLightAmount)
				render_set_uniform(e_uniform.LIGHT_DATA, fogLightData)
				render_set_uniform_vec3(e_uniform.FOG_NOISE_OFFSET, tl.value[e_value.FOG_NOISE_OFFSET_X], tl.value[e_value.FOG_NOISE_OFFSET_Y], tl.value[e_value.FOG_NOISE_OFFSET_Z])
				render_set_uniform(e_uniform.FOG_NOISE_SCALE, tl.value[e_value.FOG_NOISE_SCALE])
				render_set_uniform(e_uniform.FOG_NOISE_STRENGTH, tl.value[e_value.FOG_NOISE_STRENGTH])
				render_set_uniform(e_uniform.FOG_NOISE_SEED, tl.value[e_value.FOG_NOISE_SEED])
				render_set_uniform_color(e_uniform.FOG_RAMP_LOW, tl.value[e_value.FOG_RAMP_LOW], 1)
				render_set_uniform_color(e_uniform.FOG_RAMP_HIGH, tl.value[e_value.FOG_RAMP_HIGH], 1)
				render_set_uniform(e_uniform.FOG_RAMP_LOW_POSITION, tl.value[e_value.FOG_RAMP_LOW_POSITION])
				render_set_uniform(e_uniform.FOG_RAMP_HIGH_POSITION, tl.value[e_value.FOG_RAMP_HIGH_POSITION])
				render_set_uniform(e_uniform.FOG_COLOR_RAMP, colorRampData)
				render_set_uniform(e_uniform.FOG_DENSITY_RAMP, densityRampData)
				render_set_uniform(e_uniform.FOG_COLOR_RAMP_COUNT, colorRampCount)
				render_set_uniform(e_uniform.FOG_DENSITY_RAMP_COUNT, densityRampCount)
				render_set_uniform(e_uniform.FOG_COLOR_RAMP_ENABLED, tl.value[e_value.FOG_COLOR_RAMP_ENABLED])
				render_set_uniform(e_uniform.FOG_COLOR_RAMP_INTERPOLATION, tl.value[e_value.FOG_COLOR_RAMP_INTERPOLATION])
				render_set_uniform(e_uniform.FOG_DENSITY_RAMP_INTERPOLATION, tl.value[e_value.FOG_DENSITY_RAMP_INTERPOLATION])
				render_set_uniform_vec3(e_uniform.FOG_COLOR_RAMP_DIRECTION, tl.value[e_value.FOG_COLOR_RAMP_DIRECTION_X], tl.value[e_value.FOG_COLOR_RAMP_DIRECTION_Y], tl.value[e_value.FOG_COLOR_RAMP_DIRECTION_Z])
				render_set_uniform_vec3(e_uniform.FOG_VOLUME_BOUNDS_MIN, fogBoundsMin[X], fogBoundsMin[Y], fogBoundsMin[Z])
				render_set_uniform_vec3(e_uniform.FOG_VOLUME_BOUNDS_MAX, fogBoundsMax[X], fogBoundsMax[Y], fogBoundsMax[Z])
				render_set_uniform(e_uniform.FOG_NOISE_COMPLEXITY, tl.value[e_value.FOG_NOISE_COMPLEXITY])
				render_set_uniform(e_uniform.FOG_NOISE_DETAIL, tl.value[e_value.FOG_NOISE_DETAIL])
				render_set_uniform(e_uniform.FOG_NOISE_DISTORTION, tl.value[e_value.FOG_NOISE_DISTORTION])
				render_set_uniform(e_uniform.FOG_NOISE_POWER, tl.value[e_value.FOG_NOISE_POWER])
				render_set_uniform(e_uniform.FOG_PHASE_MODEL, tl.value[e_value.FOG_PHASE_MODEL])
				render_set_uniform(e_uniform.FOG_SCALE_MODE, tl.value[e_value.FOG_SCALE_MODE])
				render_set_uniform(e_uniform.FOG_VOLUME_MATRIX, is_array(tl.matrix) ? matrix_inverse_ext(tl.matrix) : MAT_IDENTITY)
				render_set_uniform_vec3(e_uniform.FOG_VOLUME_SCALE, abs(tl.value_inherit[e_value.SCA_X]), abs(tl.value_inherit[e_value.SCA_Y]), abs(tl.value_inherit[e_value.SCA_Z]))
				render_set_uniform_color(e_uniform.FOG_EMISSIVE_COLOR, tl.value[e_value.FOG_EMISSIVE_COLOR], 1)
				render_set_uniform(e_uniform.FOG_EMISSIVE_STRENGTH, tl.value[e_value.FOG_EMISSIVE_STRENGTH])
				render_set_uniform(e_uniform.FOG_EMISSIVE_THRESHOLD, tl.value[e_value.FOG_EMISSIVE_THRESHOLD])
				render_set_uniform(e_uniform.FOG_EMISSIVE_SOFTNESS, tl.value[e_value.FOG_EMISSIVE_SOFTNESS])
				render_set_uniform(e_uniform.FOG_WIND_ENABLED, tl.value[e_value.FOG_WIND_ENABLED])
				render_set_uniform(e_uniform.FOG_WIND_SPEED, tl.value[e_value.FOG_WIND_SPEED])
				render_set_uniform_vec3(e_uniform.FOG_WIND_DIRECTION, tl.value[e_value.FOG_WIND_DIRECTION_X], tl.value[e_value.FOG_WIND_DIRECTION_Y], tl.value[e_value.FOG_WIND_DIRECTION_Z])
				render_set_uniform(e_uniform.FOG_WIND_INFLUENCE, tl.value[e_value.FOG_WIND_INFLUENCE])
				render_set_uniform(e_uniform.FOG_WIND_TURBULENCE, tl.value[e_value.FOG_WIND_TURBULENCE])
				render_set_uniform(e_uniform.FOG_WIND_TURBULENCE_SCALE, tl.value[e_value.FOG_WIND_TURBULENCE_SCALE])
				render_set_uniform(e_uniform.FOG_WIND_TIME, app.timeline_marker / max(1, app.project_tempo) * 60)
				render_set_uniform(e_uniform.FOG_VOXEL_SIZE, tl.value[e_value.FOG_VOXEL_SIZE])
				render_set_uniform(e_uniform.FOG_VOXEL_RANDOMNESS, tl.value[e_value.FOG_VOXEL_RANDOMNESS])
				render_set_uniform(e_uniform.FOG_TOP_CUTOFF, fogTopCutoff)
				render_set_uniform(e_uniform.FOG_TOP_CUTOFF_HEIGHT, fogTopCutoffHeight)
				render_set_uniform(e_uniform.FOG_TOP_CUTOFF_NOISE_THRESHOLD, tl.value[e_value.FOG_TOP_CUTOFF_NOISE_THRESHOLD])
				render_set_uniform(e_uniform.FOG_TOP_CUTOFF_SOFTNESS, fogTopCutoffSoftness)

				var fogDensityPath, fogPathPoints, fogPathAmount, fogPathEnabled;
				fogDensityPath = tl.value[e_value.FOG_DENSITY_PATH]
				fogPathPoints = array_create(16 * 4, 0)
				fogPathAmount = 0
				fogPathEnabled = (fogDensityPath != null && instance_exists(fogDensityPath) && fogDensityPath.type = e_tl_type.PATH)
				if (fogPathEnabled)
				{
					var pathPoints = fogDensityPath.path_table_matrix;
					var pathPointCount = array_length(pathPoints);
					fogPathAmount = min(16, pathPointCount)
					for (var p = 0; p < fogPathAmount; p++)
					{
						var pathPointIndex = floor((p / max(1, fogPathAmount - 1)) * (pathPointCount - 1));
						var pathPoint = pathPoints[pathPointIndex];
						var pathOffset = p * 4;
						fogPathPoints[pathOffset] = pathPoint[X]
						fogPathPoints[pathOffset + 1] = pathPoint[Y]
						fogPathPoints[pathOffset + 2] = pathPoint[Z]
						fogPathPoints[pathOffset + 3] = max(0.1, abs(pathPoint[4]))
					}
				}
				render_set_uniform(e_uniform.FOG_PATH_ENABLED, fogPathEnabled)
				render_set_uniform(e_uniform.FOG_PATH_AMOUNT, fogPathAmount)
				render_set_uniform(e_uniform.FOG_PATH_POINTS, fogPathPoints)
				render_set_uniform(e_uniform.GAMMA, render_gamma)
			}
			gpu_set_blendmode_ext(bm_one, bm_zero)
			draw_surface_exists(prevsurf, 0, 0)
			gpu_set_blendmode(bm_normal)
			with (render_shader_obj)
				shader_clear()
		}
		surface_reset_target()
	}

	render_volumetric_tl = null
	return basesurf
}