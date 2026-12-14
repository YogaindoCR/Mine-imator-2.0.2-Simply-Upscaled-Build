function action_env_godray_strength(value, add)
{
	if (!history_undo && !history_redo)
	{
		if (action_tl_select_single_type(e_tl_type.ENVIRONMENT))
		{
			tl_value_set_start(action_env_godray_strength, true)
			tl_value_set(e_value.ENV_GODRAY_STRENGTH, value / 100, add)
			tl_value_set_done()
			return 0
		}
		
		history_set_var(action_env_godray_strength, env_godray_strength, env_godray_strength * add + value / 100, true)
	}
	else
		value *= 100
	
	env_godray_strength = env_godray_strength * add + value / 100
}