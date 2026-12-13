function shader_vhs_set()
{
	render_set_uniform_vec2(e_uniform.SCREEN_SIZE, render_width, render_height)
	
	render_set_uniform(e_uniform.DISTORTION, render_camera_effects[e_value.CAM_FX_VHS_DISTORTION])
	render_set_uniform(e_uniform.NOISE, render_camera_effects[e_value.CAM_FX_VHS_NOISE])
	render_set_uniform(e_uniform.SCANLINES, render_camera_effects[e_value.CAM_FX_VHS_SCANLINES])
	render_set_uniform(e_uniform.CHROMA_SHIFT, render_camera_effects[e_value.CAM_FX_VHS_CHROMA_SHIFT])
}