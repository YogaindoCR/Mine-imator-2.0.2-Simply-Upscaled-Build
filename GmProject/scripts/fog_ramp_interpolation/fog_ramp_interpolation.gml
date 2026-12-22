function fog_ramp_interpolation(position, interpolation)
{
	if (interpolation = e_fog_interpolation.SMOOTH)
		return position * position * (3 - 2 * position)
	if (interpolation = e_fog_interpolation.INSTANT)
		return position < 1 ? 0 : 1
	return position
}