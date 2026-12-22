function fog_ramp_serialize(ramp)
{
	var result = "";
	for (var i = 0; i < array_length(ramp) / 2; i++)
	{
		if (i > 0)
			result += ";"
		result += string(clamp(ramp[i * 2], 0, 1)) + "," + string(clamp(round(ramp[i * 2 + 1]), c_black, c_white))
	}
	return result
}