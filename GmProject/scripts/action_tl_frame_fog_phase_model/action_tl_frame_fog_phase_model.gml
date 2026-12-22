function action_tl_frame_fog_phase_model(model)
{
	tl_value_set_start(action_tl_frame_fog_phase_model, true)
	tl_value_set(e_value.FOG_PHASE_MODEL, model, false)
	tl_value_set_done()
}