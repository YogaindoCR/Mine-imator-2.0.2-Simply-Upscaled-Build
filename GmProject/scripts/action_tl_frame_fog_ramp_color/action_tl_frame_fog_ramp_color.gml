function action_tl_frame_fog_ramp_color(color)
{
	var valueId = fog_ramp_edit_value;
	var ramp = fog_ramp_parse(tl_edit.value[valueId], fog_ramp_edit_low_position, fog_ramp_edit_low_color, fog_ramp_edit_high_position, fog_ramp_edit_high_color)
	if (fog_ramp_edit_index >= 0 && fog_ramp_edit_index < array_length(ramp) / 2)
	{
		ramp[fog_ramp_edit_index * 2 + 1] = color
		action_tl_frame_fog_ramp_set(valueId, fog_ramp_serialize(ramp))
	}
}