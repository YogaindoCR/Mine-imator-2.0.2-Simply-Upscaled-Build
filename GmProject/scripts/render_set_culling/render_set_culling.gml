function render_set_culling(enabled, front = false)
{
	var mode = (enabled ? cull_counterclockwise : cull_noculling);
	if (enabled)
	{
		if (mode != gpu_get_cullmode())
			gpu_set_cullmode(mode)
		gpu_set_cull_frontface(front)
	}
	else
	{
		gpu_set_cull_frontface(false)
		if (mode != gpu_get_cullmode())
			gpu_set_cullmode(mode)
	}
}
