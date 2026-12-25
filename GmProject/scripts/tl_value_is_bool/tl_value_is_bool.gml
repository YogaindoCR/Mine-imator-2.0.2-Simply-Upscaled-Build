/// @arg valueid

function tl_value_is_bool(vid)
{
	return (vid = e_value.SPAWN ||
			vid = e_value.FREEZE ||
			vid = e_value.CLEAR ||
			vid = e_value.CUSTOM_SEED ||
			vid = e_value.ENV_IMAGE_SHOW ||
			vid = e_value.ENV_SKY_CLOUDS_SHOW ||
			vid = e_value.ENV_GROUND_SHOW ||
			vid = e_value.ENV_FOG_SHOW ||
			vid = e_value.ENV_GODRAY_SHOW ||
			vid = e_value.ENV_WIND ||
			vid = e_value.CAM_SIZE_USE_PROJECT ||
			vid = e_value.CAM_SIZE_KEEP_ASPECT_RATIO ||
			vid = e_value.CAM_ROTATE ||
			vid = e_value.CAM_FX_DOF_FRINGE ||
			vid = e_value.CAM_FX_LENS_DIRT_BLOOM ||
			vid = e_value.CAM_FX_LENS_DIRT_GLOW ||
			vid = e_value.CAM_FX_CA_DISTORT_CHANNELS ||
			vid = e_value.CAM_FX_DISTORT_REPEAT ||
			vid = e_value.TEXT_CUSTOM_ALIGNMENT ||
			vid = e_value.TEXT_OUTLINE ||
			vid = e_value.TEXT_CUSTOM_OUTLINE ||
			vid = e_value.MODIFIER_SHAKE ||
			vid = e_value.MODIFIER_SHAKE_POSITION ||
			vid = e_value.MODIFIER_SHAKE_ROTATION ||
			vid = e_value.MODIFIER_SHAKE_BEND ||
			vid = e_value.MODIFIER_SHAKE_OFFSET_AUTOMATIC ||
			vid = e_value.MODIFIER_FRAMESKIP ||
 		vid = e_value.FOG_VOLUME_ENABLED ||
 		vid = e_value.FOG_COLOR_RAMP_ENABLED ||
 		vid = e_value.FOG_WIND_ENABLED ||
			vid = e_value.COPY_POS_X ||
			vid = e_value.COPY_POS_Y ||
			vid = e_value.COPY_POS_Z ||
			vid = e_value.COPY_POS_CHILD ||
			vid = e_value.COPY_POS_BEND ||
			vid = e_value.COPY_ROT_X ||
			vid = e_value.COPY_ROT_Y ||
			vid = e_value.COPY_ROT_Z ||
			vid = e_value.COPY_ROT_BEND ||
			vid = e_value.COPY_SCALE_X ||
			vid = e_value.COPY_SCALE_Y ||
			vid = e_value.COPY_SCALE_Z ||
			vid = e_value.COPY_BEND_X ||
			vid = e_value.COPY_BEND_Y ||
			vid = e_value.COPY_BEND_Z ||
			(vid >= e_value.LIMIT_POS_MIN_ENABLED_X && vid <= e_value.LIMIT_POS_MIN_ENABLED_Z) ||
			(vid >= e_value.LIMIT_POS_MAX_ENABLED_X && vid <= e_value.LIMIT_POS_MAX_ENABLED_Z) ||
			(vid >= e_value.LIMIT_ROT_MIN_ENABLED_X && vid <= e_value.LIMIT_ROT_MIN_ENABLED_Z) ||
			(vid >= e_value.LIMIT_ROT_MAX_ENABLED_X && vid <= e_value.LIMIT_ROT_MAX_ENABLED_Z) ||
			(vid >= e_value.LIMIT_BEND_MIN_ENABLED_X && vid <= e_value.LIMIT_BEND_MIN_ENABLED_Z) ||
			(vid >= e_value.LIMIT_BEND_MAX_ENABLED_X && vid <= e_value.LIMIT_BEND_MAX_ENABLED_Z) ||
			(vid >= e_value.LIMIT_SCALE_MIN_ENABLED_X && vid <= e_value.LIMIT_SCALE_MIN_ENABLED_Z) ||
			(vid >= e_value.LIMIT_SCALE_MAX_ENABLED_X && vid <= e_value.LIMIT_SCALE_MAX_ENABLED_Z) ||
			vid = e_value.VISIBLE)
}
