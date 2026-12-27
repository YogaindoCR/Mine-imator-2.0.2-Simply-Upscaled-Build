#pragma once

#include <algorithm>
#include <cmath>

namespace CppProject
{
	inline double SpatialAudioAttenuation(double distance, double radius, double falloff)
	{
		return std::pow(std::clamp(1 - distance / std::max(0.01, radius), 0.0, 1.0),
			std::max(0.01, falloff));
	}
}
