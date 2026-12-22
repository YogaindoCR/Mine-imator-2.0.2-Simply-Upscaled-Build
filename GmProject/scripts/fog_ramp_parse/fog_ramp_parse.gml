function fog_ramp_parse(rampValue, lowPosition, lowColor, highPosition, highColor)
{
	var ramp = [];
	var remaining = rampValue;
	while (string_length(remaining) > 0 && array_length(ramp) < 16)
	{
		var separator = string_pos(";", remaining);
		var stopValue = separator > 0 ? string_copy(remaining, 1, separator - 1) : remaining;
		var split = string_pos(",", stopValue);
		if (split > 0)
		{
			var position = real(string_copy(stopValue, 1, split - 1));
			var color = real(string_copy(stopValue, split + 1, string_length(stopValue) - split));
			array_push(ramp, clamp(position, 0, 1))
			array_push(ramp, clamp(round(color), c_black, c_white))
		}
		if (separator <= 0)
			break
		remaining = string_delete(remaining, 1, separator)
	}

	if (array_length(ramp) < 4)
		ramp = [ clamp(lowPosition, 0, 1), lowColor, clamp(highPosition, 0, 1), highColor ]

	for (var i = 0; i < array_length(ramp) / 2; i++)
		for (var j = i + 1; j < array_length(ramp) / 2; j++)
			if (ramp[j * 2] < ramp[i * 2])
			{
				var swapPosition = ramp[i * 2];
				var swapColor = ramp[i * 2 + 1];
				ramp[i * 2] = ramp[j * 2]
				ramp[i * 2 + 1] = ramp[j * 2 + 1]
				ramp[j * 2] = swapPosition
				ramp[j * 2 + 1] = swapColor
			}
	for (var i = 1; i < array_length(ramp) / 2; i++)
		ramp[i * 2] = max(ramp[i * 2], ramp[(i - 1) * 2] + 0.01)
	if (array_length(ramp) > 0 && ramp[array_length(ramp) - 2] > 1)
	{
		ramp[array_length(ramp) - 2] = 1
		for (var i = array_length(ramp) / 2 - 2; i >= 0; i--)
			ramp[i * 2] = min(ramp[i * 2], ramp[(i + 1) * 2] - 0.01)
	}
	return ramp
}