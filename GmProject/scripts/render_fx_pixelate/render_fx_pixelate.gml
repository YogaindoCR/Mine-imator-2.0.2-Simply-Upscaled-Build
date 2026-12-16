/// render_fx_pixelate(basesurface)
/// @arg basesurface

function render_fx_pixelate(prevsurf)
{
	var amount, resultsurf, lowwidth, lowheight, lowsurf, filterprev;
	amount = max(1, round(render_camera_effects[e_value.CAM_FX_PIXELATE_AMOUNT]))
	
	if (amount <= 1)
		return prevsurf
	
	resultsurf = render_high_get_apply_surface()
	lowwidth = max(1, floor(render_width / amount))
	lowheight = max(1, floor(render_height / amount))
	lowsurf = surface_create(lowwidth, lowheight)
	filterprev = gpu_get_tex_filter()
	gpu_set_tex_filter(false)
	
	// Downscale
	surface_set_target(lowsurf)
	{
		draw_clear_alpha(c_black, 0)
		draw_surface_ext(prevsurf, 0, 0, lowwidth / render_width, lowheight / render_height, 0, c_white, 1)
	}
	surface_reset_target()
	
	// Upscale with nearest filtering
	surface_set_target(resultsurf)
	{
		draw_clear_alpha(c_black, 0)
		draw_surface_ext(lowsurf, 0, 0, render_width / lowwidth, render_height / lowheight, 0, c_white, 1)
	}
	surface_reset_target()
	
	gpu_set_tex_filter(filterprev)
	surface_free(lowsurf)
	
	return resultsurf
}
