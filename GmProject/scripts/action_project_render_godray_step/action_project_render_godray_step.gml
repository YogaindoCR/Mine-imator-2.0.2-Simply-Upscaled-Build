function action_project_render_godray_step(value, add)
{
	var step = project_render_godray_step;
	if (!history_undo && !history_redo)
		history_set_var(action_project_render_godray_step, step, clamp(round(step * add + value), 8, 128), true)
	
	project_render_godray_step = clamp(round(step * add + value), 8, 128)
	render_samples = -1
}