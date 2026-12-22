function shader_depth_set()
{
	var volume = (render_mode = e_render_mode.VOLUMETRIC_FOG_ENTRY || render_mode = e_render_mode.VOLUMETRIC_FOG_EXIT);
	var camera = (render_mode = e_render_mode.DEPTH || volume);
	var area = (render_mode = e_render_mode.HIGH_LIGHT_SPOT_DEPTH) && render_light_spot_sharpness < 0;
	render_set_uniform_int(e_uniform.CAMERA_DEPTH, camera || area)
	render_set_uniform_int(e_uniform.VOLUME_DEPTH, volume)
	render_set_uniform(e_uniform.NEAR, camera ? depth_near : proj_depth_near)
	render_set_uniform(e_uniform.FAR, camera ? depth_far : proj_depth_far)
}
