/// @arg valueid
/// @arg value

function tl_value_clamp(vid, val)
{
	if (tl_value_is_texture(vid))
		return val

	if (tl_value_is_string(vid) || tl_value_is_bool(vid) || tl_value_is_obj(vid))
		return val

	if (vid = e_value.CAM_FX_MOTION_BLUR_STRENGTH)
		return clamp(val, 0, 5)

	if (vid = e_value.FOG_NOISE_STRENGTH)
		return clamp(val, 0, 1)

	if (vid = e_value.FOG_NOISE_SCALE)
		return max(val, 0.0001)

	if (vid = e_value.FOG_VOLUME_DENSITY)
		return clamp(val, 0, 10)

	if (vid = e_value.FOG_VOLUME_EDGE)
		return clamp(val, 0, 5)

	if (vid = e_value.FOG_VOLUME_ANISOTROPY)
		return clamp(val, -0.95, 0.95)

	if (vid = e_value.FOG_VOLUME_SCATTERING || vid = e_value.FOG_VOLUME_ABSORPTION)
		return max(val, 0)

	if (vid = e_value.FOG_EMISSIVE_STRENGTH || vid = e_value.FOG_WIND_SPEED || vid = e_value.FOG_WIND_TURBULENCE || vid = e_value.FOG_VOXEL_SIZE)
		return max(val, 0)

	if (vid = e_value.FOG_EMISSIVE_THRESHOLD || vid = e_value.FOG_EMISSIVE_SOFTNESS || vid = e_value.FOG_WIND_INFLUENCE || vid = e_value.FOG_VOXEL_RANDOMNESS)
		return clamp(val, 0, 1)

	if (vid = e_value.FOG_SCALE_MODE)
		return clamp(round(val), e_fog_scale_mode.BOUNDS, e_fog_scale_mode.TEXTURE)

	if (vid = e_value.FOG_TOP_CUTOFF)
		return clamp(val, 0, 16)

	if (vid = e_value.FOG_RAMP_LOW_POSITION || vid = e_value.FOG_RAMP_HIGH_POSITION)
		return clamp(val, 0, 1)

	if (vid = e_value.FOG_NOISE_SEED)
		return clamp(round(val), 0, 32000)

	if (vid = e_value.FOG_TOP_CUTOFF_NOISE_THRESHOLD || vid = e_value.FOG_TOP_CUTOFF_SOFTNESS)
		return clamp(val, 0, 1)

	if (vid = e_value.FOG_COLOR_RAMP_ENABLED)
		return val

	if (vid = e_value.FOG_COLOR_RAMP_INTERPOLATION || vid = e_value.FOG_DENSITY_RAMP_INTERPOLATION)
		return clamp(round(val), e_fog_interpolation.LINEAR, e_fog_interpolation.INSTANT)

	if (vid = e_value.FOG_PHASE_MODEL)
		return clamp(round(val), e_fog_phase_model.POWER_LOBE, e_fog_phase_model.DUAL_HG)

	if (vid = e_value.FOG_NOISE_COMPLEXITY)
		return clamp(round(val), 1, 8)

	if (vid = e_value.FOG_NOISE_DETAIL)
		return clamp(val, 0, 1)

	if (vid = e_value.FOG_NOISE_DISTORTION)
		return clamp(val, 0, 4)

	if (vid = e_value.FOG_NOISE_POWER)
		return clamp(val, 0.1, 4)

	if (app.setting_unlimited_values)
	{
		if (tl_value_is_string(vid) || tl_value_is_bool(vid) || tl_value_is_obj(vid))
			return val
		else if (tl_value_is_color(vid))
			return clamp(val, c_black, c_white)
		else if ((vid = e_value.SCA_X || vid = e_value.SCA_Y || vid = e_value.SCA_Z) && val = 0)
			return 0.0001
		else
			return clamp(val, -no_limit, no_limit)
	}
	
	switch (vid)
	{
		case e_value.SCA_X:
		case e_value.SCA_Y:
		case e_value.SCA_Z: return max(val, 0.0001)
		case e_value.ALPHA:
		case e_value.MIX_PERCENT:
		case e_value.METALLIC:
		case e_value.ROUGHNESS:
		case e_value.SUBSURFACE_RADIUS_RED:
		case e_value.SUBSURFACE_RADIUS_GREEN:
		case e_value.SUBSURFACE_RADIUS_BLUE:
		case e_value.WIND_INFLUENCE:
		case e_value.CAM_FX_VIGNETTE_RADIUS:
		case e_value.CAM_FX_VIGNETTE_SOFTNESS:
		case e_value.CAM_FX_VIGNETTE_STRENGTH: return clamp(val, 0, 1)
		case e_value.CAM_FX_MOTION_BLUR_STRENGTH: return clamp(val, 0, 5)
		case e_value.RGB_ADD:
		case e_value.RGB_SUB:
		case e_value.RGB_MUL:
		case e_value.HSB_ADD:
		case e_value.HSB_SUB:
		case e_value.HSB_MUL:
		case e_value.MIX_COLOR:
		case e_value.SUBSURFACE_COLOR:
		case e_value.GLOW_COLOR:
		case e_value.FOG_RAMP_LOW:
		case e_value.FOG_RAMP_HIGH:
		case e_value.FOG_VOLUME_COLOR:
		case e_value.FOG_VOLUME_EXTINCTION_COLOR:
		case e_value.FOG_EMISSIVE_COLOR:
		case e_value.LIGHT_COLOR:
		case e_value.CAM_FX_BLOOM_BLEND:
		case e_value.CAM_FX_COLOR_BURN:
		case e_value.CAM_FX_VIGNETTE_COLOR:
		case e_value.ENV_SKY_COLOR: 
		case e_value.ENV_SKY_CLOUDS_COLOR:
		case e_value.ENV_SUNLIGHT_COLOR:
		case e_value.ENV_AMBIENT_COLOR:
		case e_value.ENV_NIGHT_SKY_COLOR:
		case e_value.ENV_NIGHT_SKY_CLOUDS_COLOR:
		case e_value.ENV_NIGHT_SKY_STARS_COLOR:
		case e_value.ENV_NIGHT_COLOR:
		case e_value.ENV_GRASS_COLOR:
		case e_value.ENV_FOLIAGE_COLOR:
		case e_value.ENV_DRY_FOLIAGE_COLOR:
		case e_value.ENV_WATER_COLOR:
		case e_value.ENV_LEAVES_OAK_COLOR:
		case e_value.ENV_LEAVES_SPRUCE_COLOR:
		case e_value.ENV_LEAVES_BIRCH_COLOR:
		case e_value.ENV_LEAVES_JUNGLE_COLOR:
		case e_value.ENV_LEAVES_ACACIA_COLOR:
		case e_value.ENV_LEAVES_DARK_OAK_COLOR:
		case e_value.ENV_LEAVES_MANGROVE_COLOR:
		case e_value.ENV_FOG_COLOR: return clamp(val, c_black, c_white)
		case e_value.BEND_ANGLE_X:
		case e_value.BEND_ANGLE_Y:
		case e_value.BEND_ANGLE_Z: return clamp(val, -180, 180)
		case e_value.CAM_FOV: return clamp(val, 1, 170)
		case e_value.CAM_WIDTH:
		case e_value.CAM_HEIGHT: return max(1, val)
		case e_value.CAM_ROTATE_DISTANCE: return max(1, val)
		case e_value.CAM_FX_BLADE_AMOUNT: return clamp(val, 0, 32)
		case e_value.CAM_FX_DOF_BLUR_RATIO:
		case e_value.CAM_FX_BLADE_STRETCH: return clamp(val, -1, 1)
		case e_value.CAM_FX_EXPOSURE:
		case e_value.CAM_FX_BLOOM_THRESHOLD:
		case e_value.CAM_FX_BLOOM_TRANSITION:
		case e_value.CAM_FX_GAMMA:
		case e_value.CAM_FX_SHAKE_STRENGTH_X:
		case e_value.CAM_FX_SHAKE_STRENGTH_Y:
		case e_value.CAM_FX_SHAKE_STRENGTH_Z:
		case e_value.CAM_FX_SHAKE_SPEED_X:
		case e_value.CAM_FX_SHAKE_SPEED_Y:
		case e_value.CAM_FX_SHAKE_SPEED_Z:
		case e_value.CAM_FX_CA_RED_OFFSET:
		case e_value.CAM_FX_CA_GREEN_OFFSET:
		case e_value.CAM_FX_CA_BLUE_OFFSET:
		case e_value.ENV_SUNLIGHT_STRENGTH:
		case e_value.ENV_SUNLIGHT_VOLUME_STRENGTH:
		case e_value.ENV_SUNLIGHT_SPECULAR_STRENGTH:
		case e_value.ENV_GODRAY_STRENGTH:
		case e_value.LIGHT_STRENGTH:
		case e_value.LIGHT_VOLUME_STRENGTH:
		case e_value.EMISSIVE:
		case e_value.SUBSURFACE: return clamp(val, 0, no_limit)
		case e_value.ENV_SKY_MOON_PHASE: return clamp(val, 0, 7)
		case e_value.ENV_FOG_DISTANCE:
		case e_value.ENV_FOG_SIZE: return clamp(val, 10, app.project_render_distance)
		case e_value.ENV_FOG_HEIGHT: return clamp(val, 10, 2000)
		case e_value.ENV_WIND_SPEED:
		case e_value.ENV_GODRAY_DENSITY: return clamp(val, 0, 1)
		case e_value.ENV_WIND_STRENGTH: return clamp(val, 0, no_limit)
		case e_value.ENV_TEXTURE_ANI_SPEED: return max(val, 0)
		case e_value.ENV_BRIGHTNESS: return max(val, 0)
		case e_value.SOUND_VOLUME: return clamp(val, 0, 1)
		case e_value.SOUND_PITCH: return clamp(val, 0.5, 2)
		case e_value.SOUND_START: return max(val, 0)
		case e_value.TEXT_OUTLINE_SIZE: return clamp(val, 0, 8)
		case e_value.TEXT:
		case e_value.TEXT_HALIGN:
		case e_value.TEXT_VALIGN:
		case e_value.ENV_BIOME:
		case e_value.TRANSITION: return val
	}
	
	return clamp(val, -no_limit, no_limit)
}
