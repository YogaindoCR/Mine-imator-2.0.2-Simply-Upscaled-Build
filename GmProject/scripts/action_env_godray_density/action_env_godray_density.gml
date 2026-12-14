function action_env_godray_density(value, add)
{
	if (!history_undo && !history_redo)
	{
		if (action_tl_select_single_type(e_tl_type.ENVIRONMENT))
		{
			tl_value_set_start(action_env_godray_density, true)
			tl_value_set(e_value.ENV_GODRAY_DENSITY, value / 100, add)
			tl_value_set_done()
			return 0
		}
		
		history_set_var(action_env_godray_density, env_godray_density, clamp(env_godray_density * add + value / 100, 0, 1), true)
	}
	else
		value *= 100
	
	env_godray_density = clamp(env_godray_density * add + value / 100, 0, 1)
}