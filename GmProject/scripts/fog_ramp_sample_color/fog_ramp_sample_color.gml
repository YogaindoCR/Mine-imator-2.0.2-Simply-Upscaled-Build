function fog_ramp_sample_color(ramp, position, interpolation)
{
	var stopCount = array_length(ramp) div 2;
	if (stopCount <= 0)
		return c_white
	if (position <= ramp[0])
		return ramp[1]
	for (var i = 0; i < stopCount - 1; i++)
	{
		var lowPosition = ramp[i * 2];
		var highPosition = ramp[(i + 1) * 2];
		if (position <= highPosition)
		{
			var amount = clamp((position - lowPosition) / max(highPosition - lowPosition, 0.0001), 0, 1);
			amount = fog_ramp_interpolation(amount, interpolation)
			return merge_color(ramp[i * 2 + 1], ramp[(i + 1) * 2 + 1], amount)
		}
	}
	return ramp[(stopCount - 1) * 2 + 1]
}