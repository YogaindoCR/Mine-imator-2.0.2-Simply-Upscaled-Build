function shader_high_godray_set()
{
	texture_set_stage(sampler_handle[e_sampler.DEPTH_BUFFER], surface_get_texture(render_surface_depth))
	gpu_set_texrepeat_ext(sampler_handle[e_sampler.DEPTH_BUFFER], false)
	gpu_set_texfilter_ext(sampler_handle[e_sampler.DEPTH_BUFFER], false)

	render_set_uniform_vec3(e_uniform.CAMERA_POSITION, cam_from[X], cam_from[Y], cam_from[Z])
	render_set_uniform_vec3(e_uniform.LIGHT_DIRECTION, app.env_sun_direction[X], app.env_sun_direction[Y], app.env_sun_direction[Z])
	render_set_uniform_vec3(e_uniform.COLOR, color_get_red(app.env_sunlight_color_final) / 255, color_get_green(app.env_sunlight_color_final) / 255, color_get_blue(app.env_sunlight_color_final) / 255)
	render_set_uniform(e_uniform.VIEW_MATRIX, view_proj_matrix)
	render_set_uniform(e_uniform.DENSITY, app.env_godray_density)
	render_set_uniform(e_uniform.STRENGTH, app.env_godray_strength / 10)
	render_set_uniform(e_uniform.KERNEL_GOD_RAY, render_sample_current == 1 ? 1 : random_range(0.5, 1.5))
	render_set_uniform_int(e_uniform.SAMPLE_AMOUNT, app.project_render_godray_step)
}