/// @arg basesurface

function render_high_godray(basesurf)
{
	if (env_godray_strength <= 0 || env_godray_density <= 0)
		return 0

	surface_set_target(basesurf)
	{
		render_shader_obj = shader_map[?shader_high_godray]
		with (render_shader_obj)
		{
			shader_set(shader)
			shader_high_godray_set()
		}

		gpu_set_blendmode_ext_sepalpha(bm_one, bm_one, bm_zero, bm_one)
		draw_blank(0, 0, render_width, render_height)
		gpu_set_blendmode(bm_normal)

		with (render_shader_obj)
			shader_clear()
	}
	surface_reset_target()
}