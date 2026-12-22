uniform sampler2D uDepthBuffer;
uniform sampler2D uVolumeFront;
uniform sampler2D uVolumeBack;
uniform mat4 uViewMatrixInv;
uniform vec4 uFogVolumeColor;
uniform float uFogVolumeDensity;
uniform float uFogVolumeEdge;
uniform vec3 uFogNoiseOffset;
uniform float uFogNoiseScale;
uniform float uFogNoiseStrength;
uniform vec4 uFogRampLow;
uniform vec4 uFogRampHigh;
uniform vec4 uColor;
uniform vec4 uFogVolumeExtinctionColor;
uniform float uFogVolumeScattering;
uniform float uFogVolumeAbsorption;
uniform float uFogVolumeAnisotropy;
uniform vec3 uLightDirection;
uniform vec4 uLightColor;
uniform int uLightAmount; // static
uniform vec4 uLightData[160]; // static
uniform float uGamma;
uniform float uFogScaleMode;
uniform mat4 uFogVolumeMatrix;
uniform vec3 uFogVolumeScale;
uniform vec4 uFogEmissiveColor;
uniform float uFogEmissiveStrength;
uniform float uFogEmissiveThreshold;
uniform float uFogEmissiveSoftness;
uniform float uFogWindEnabled;
uniform float uFogWindSpeed;
uniform vec3 uFogWindDirection;
uniform float uFogWindInfluence;
uniform float uFogWindTurbulence;
uniform float uFogWindTurbulenceScale;
uniform float uFogWindTime;
uniform float uFogPathEnabled;
uniform float uFogPathAmount;
uniform vec4 uFogPathPoints[16];
uniform float uFogVoxelSize;
uniform float uFogVoxelRandomness;
uniform float uFogTopCutoff;
uniform float uFogTopCutoffHeight;
uniform float uFogTopCutoffNoiseThreshold;
uniform float uFogTopCutoffSoftness;
uniform float uFogRampLowPosition;
uniform float uFogRampHighPosition;
uniform float uFogNoiseSeed;
uniform vec4 uFogColorRamp[8];
uniform vec4 uFogDensityRamp[8];
uniform float uFogColorRampCount;
uniform float uFogDensityRampCount;
uniform float uFogColorRampEnabled;
uniform float uFogColorRampInterpolation;
uniform float uFogDensityRampInterpolation;
uniform vec3 uFogColorRampDirection;
uniform vec3 uFogVolumeBoundsMin;
uniform vec3 uFogVolumeBoundsMax;
uniform float uFogNoiseComplexity;
uniform float uFogNoiseDetail;
uniform float uFogNoiseDistortion;
uniform float uFogNoisePower;
uniform float uFogPhaseModel;

#pragma shady: inline(common_util.DEPTH_BUFFER_LIB)
#pragma shady: inline(common_util.DEPTH_RECONSTRUCT_LIB)

varying vec2 vTexCoord;

float fogNoiseHash(vec3 p, float seed)
{
	return fract(sin(dot(p, vec3(127.1, 311.7, 74.7)) + seed * 12.9898) * 43758.5453);
}

float fogNoise(vec3 p, float seed)
{
	vec3 cell = floor(p);
	vec3 local = fract(p);
	local = local * local * (vec3(3.0) - 2.0 * local);

	float lower = mix(fogNoiseHash(cell, seed), fogNoiseHash(cell + vec3(1.0, 0.0, 0.0), seed), local.x);
	float upper = mix(fogNoiseHash(cell + vec3(0.0, 1.0, 0.0), seed), fogNoiseHash(cell + vec3(1.0, 1.0, 0.0), seed), local.x);
	float lowerZ = mix(lower, upper, local.y);

	lower = mix(fogNoiseHash(cell + vec3(0.0, 0.0, 1.0), seed), fogNoiseHash(cell + vec3(1.0, 0.0, 1.0), seed), local.x);
	upper = mix(fogNoiseHash(cell + vec3(0.0, 1.0, 1.0), seed), fogNoiseHash(cell + vec3(1.0, 1.0, 1.0), seed), local.x);
	return mix(lowerZ, mix(lower, upper, local.y), local.z);
}

float fogRampAmount(float amount, float interpolation)
{
	if (interpolation > 1.5)
		return amount < 1.0 ? 0.0 : 1.0;
	if (interpolation > 0.5)
		return amount * amount * (3.0 - 2.0 * amount);
	return amount;
}

vec3 fogRampColor(float position, float count, float interpolation)
{
	vec4 previous = uFogColorRamp[0];
	for (int i = 1; i < 8; i++)
	{
		if (float(i) < count)
		{
			vec4 next = uFogColorRamp[i];
			if (position <= next.a)
			{
				float amount = clamp((position - previous.a) / max(next.a - previous.a, 0.0001), 0.0, 1.0);
				return mix(previous.rgb, next.rgb, fogRampAmount(amount, interpolation));
			}
			previous = next;
		}
	}
	return previous.rgb;
}

float fogRampDensity(float position, float count, float interpolation)
{
	vec4 previous = uFogDensityRamp[0];
	for (int i = 1; i < 8; i++)
	{
		if (float(i) < count)
		{
			vec4 next = uFogDensityRamp[i];
			if (position <= next.a)
			{
				float amount = clamp((position - previous.a) / max(next.a - previous.a, 0.0001), 0.0, 1.0);
				return dot(pow(mix(previous.rgb, next.rgb, fogRampAmount(amount, interpolation)), vec3(uGamma)), vec3(0.2126, 0.7152, 0.0722));
			}
			previous = next;
		}
	}
	return dot(pow(previous.rgb, vec3(uGamma)), vec3(0.2126, 0.7152, 0.0722));
}

float fogRampAverage(float count, float interpolation)
{
	float average = 0.0;
	for (int i = 0; i < 16; i++)
		average += fogRampDensity((float(i) + 0.5) / 16.0, count, interpolation);
	return average / 16.0;
}

float fogHenyeyGreenstein(float anisotropy, float cosTheta)
{
	float denominator = max(1.0 + anisotropy * anisotropy - 2.0 * anisotropy * cosTheta, 0.0001);
	return (1.0 - anisotropy * anisotropy) / pow(denominator, 1.5);
}

float fogPhase(float anisotropy, float cosTheta)
{
	if (uFogPhaseModel > 0.5)
		return 0.5 * (fogHenyeyGreenstein(anisotropy, cosTheta) + fogHenyeyGreenstein(-anisotropy, cosTheta));
	if (abs(anisotropy) < 0.0001)
		return 1.0;
	float exponent = 1.0 + abs(anisotropy) * 16.0;
	float lobe = max(0.5 * (1.0 + sign(anisotropy) * cosTheta), 0.0);
	return (exponent + 1.0) * pow(lobe, exponent);
}

float fogLightAttenuation(float lightDistance, float lightRange, float fadeSize, float realisticFalloff)
{
	if (realisticFalloff > 0.5)
	{
		float distanceRatio = lightDistance / max(lightRange, 0.0001);
		float window = clamp(1.0 - distanceRatio * distanceRatio * distanceRatio * distanceRatio, 0.0, 1.0);
		return window * window * 256.0 / (lightDistance * lightDistance + 256.0);
	}

	if (lightRange <= 0.0 || lightDistance >= lightRange)
		return 0.0;
	float safeFadeSize = max(fadeSize, 0.0001);
	return 1.0 - clamp((lightDistance - lightRange * (1.0 - safeFadeSize)) / (lightRange * safeFadeSize), 0.0, 1.0);
}

float fogFractalNoise(vec3 position, float seed, float complexity, float detail, float footprint)
{
	float total = 0.0;
	float weightTotal = 0.0;
	float frequency = 1.0;
	float weight = 1.0;
	for (int octave = 0; octave < 8; octave++)
	{
		if (float(octave) < complexity)
		{
			float octaveDetail = 1.0 - smoothstep(0.25, 0.75, footprint * frequency);
			float octaveWeight = weight * octaveDetail;
			total += fogNoise(position * frequency, seed + float(octave) * 19.19) * octaveWeight;
			weightTotal += octaveWeight;
			frequency *= 2.0;
			weight *= detail;
		}
	}
	return weightTotal > 0.00001 ? total / weightTotal : 0.5;
}

float fogSmoothstepAverage(float edge0, float edge1)
{
	float width = max(edge1 - edge0, 0.000001);
	float t0 = clamp((0.0 - edge0) / width, 0.0, 1.0);
	float t1 = clamp((1.0 - edge0) / width, 0.0, 1.0);
	float integral0 = width * (t0 * t0 * t0 - 0.5 * t0 * t0 * t0 * t0) + max(0.0 - edge1, 0.0);
	float integral1 = width * (t1 * t1 * t1 - 0.5 * t1 * t1 * t1 * t1) + max(1.0 - edge1, 0.0);
	return clamp(integral1 - integral0, 0.0, 1.0);
}

float fogPathMask(vec3 p)
{
	if (uFogPathEnabled < 0.5)
		return 1.0;
	if (uFogPathAmount < 2.0)
		return 0.0;

	for (int i = 0; i < 15; i++)
	{
		if (float(i) < uFogPathAmount - 1.0)
		{
			vec4 a = uFogPathPoints[i];
			vec4 b = uFogPathPoints[i + 1];
			vec3 segment = b.xyz - a.xyz;
			float alongSegment = clamp(dot(p - a.xyz, segment) / max(dot(segment, segment), 0.0001), 0.0, 1.0);
			float radius = mix(a.w, b.w, alongSegment);
			if (length(p - (a.xyz + segment * alongSegment)) <= radius)
				return 1.0;
		}
	}
	return 0.0;
}

void main()
{
	vec4 color = texture2D(gm_BaseTexture, vTexCoord);
	float frontDepth = texture2D(uVolumeFront, vTexCoord).r;
	float backDepth = texture2D(uVolumeBack, vTexCoord).r;
	float sceneDepth = texture2D(uDepthBuffer, vTexCoord).r;

	float topCutoff = clamp(uFogTopCutoff, 0.0, 16.0);
	if (backDepth > 0.000001 && uFogVolumeDensity > 0.0 && topCutoff > 0.0)
	{
		float entryDepth = frontDepth < backDepth ? frontDepth : 0.0;
		if (sceneDepth > entryDepth)
		{
			float exitDepth = min(backDepth, sceneDepth);
			vec3 entryView = posFromBuffer(vTexCoord, entryDepth);
			vec3 exitView = posFromBuffer(vTexCoord, exitDepth);
			vec3 entryWorld = (uViewMatrixInv * vec4(entryView, 1.0)).xyz;
			vec3 exitWorld = (uViewMatrixInv * vec4(exitView, 1.0)).xyz;
			if (topCutoff < 16.0)
			{
				vec3 localEntry = (uFogVolumeMatrix * vec4(entryWorld, 1.0)).xyz;
				vec3 localExit = (uFogVolumeMatrix * vec4(exitWorld, 1.0)).xyz;
				bool entryBelowCutoff = localEntry.z <= uFogTopCutoffHeight;
				bool exitBelowCutoff = localExit.z <= uFogTopCutoffHeight;
				if (!entryBelowCutoff && !exitBelowCutoff)
					exitWorld = entryWorld;
				else if (entryBelowCutoff != exitBelowCutoff)
				{
					float cutoffAlongRay = clamp((uFogTopCutoffHeight - localEntry.z) / (localExit.z - localEntry.z), 0.0, 1.0);
					if (entryBelowCutoff)
						exitWorld = mix(entryWorld, exitWorld, cutoffAlongRay);
					else
						entryWorld = mix(entryWorld, exitWorld, cutoffAlongRay);
				}
			}
			float segmentLength = length(exitWorld - entryWorld);
			float localSampleLength = length((uFogVolumeMatrix * vec4(exitWorld - entryWorld, 0.0)).xyz) / 24.0;
			float edge = max(uFogVolumeEdge, 0.0);
			float effectiveLength = segmentLength;
			if (edge > 0.000001)
				effectiveLength = segmentLength >= edge * 2.0 ? segmentLength - edge : segmentLength * segmentLength / (4.0 * edge);

			float scattering = max(uFogVolumeScattering, 0.0);
			float absorption = max(uFogVolumeAbsorption, 0.0);
			vec3 extinctionColor = pow(clamp(uFogVolumeExtinctionColor.rgb, 0.0, 1.0), vec3(uGamma));

			float anisotropy = clamp(uFogVolumeAnisotropy, -0.95, 0.95);
			vec3 viewDirection = segmentLength > 0.000001 ? normalize(entryWorld - exitWorld) : vec3(0.0, 0.0, 1.0);
			vec3 sunRadiance = pow(clamp(uLightColor.rgb, 0.0, 1.0), vec3(uGamma)) * max(uLightColor.a, 0.0);
			float sunPhase = 0.0;
			if (segmentLength > 0.000001 && dot(sunRadiance, sunRadiance) > 0.00000001 && length(uLightDirection) > 0.000001)
			{
				sunPhase = 1.0;
				if (abs(anisotropy) > 0.000001)
				{
					float cosTheta = clamp(dot(-normalize(uLightDirection), viewDirection), -1.0, 1.0);
					sunPhase = clamp(fogPhase(anisotropy, cosTheta), 0.0, 8.0);
				}
			}

			vec3 fogColorTint = pow(uFogVolumeColor.rgb, vec3(uGamma));
			vec3 fogColor = pow(uColor.rgb, vec3(uGamma)) * fogColorTint;
			vec3 emissiveColor = pow(uFogEmissiveColor.rgb, vec3(uGamma));
			vec3 transmittance = vec3(1.0);
			vec3 inScatter = vec3(0.0);
			float sampleLength = effectiveLength / 24.0;
			float textureScale = max((uFogVolumeScale.x + uFogVolumeScale.y + uFogVolumeScale.z) / 3.0, 0.0001);
			float textureDensityScale = uFogScaleMode > 0.5 ? 1.0 / textureScale : 1.0;
			float noiseStrength = clamp(uFogNoiseStrength, 0.0, 1.0);
			float emissiveSoftness = max(uFogEmissiveSoftness, 0.0);
			float emissiveAverage = emissiveSoftness > 0.00001
				? fogSmoothstepAverage(uFogEmissiveThreshold - emissiveSoftness, uFogEmissiveThreshold + emissiveSoftness)
				: clamp(1.0 - uFogEmissiveThreshold, 0.0, 1.0);
			vec3 noiseDomainVolumeSize = vec3(16.0);
			if (uFogScaleMode <= 0.5)
				noiseDomainVolumeSize *= max(uFogVolumeScale, vec3(0.0001));
			float noiseCellsPerStep = length(noiseDomainVolumeSize) * abs(uFogNoiseScale) / 24.0;
			float noiseDetail = 1.0 - smoothstep(0.25, 0.75, noiseCellsPerStep);
			float turbulenceScale = max(uFogWindTurbulenceScale, 0.0001);
			float turbulenceCellsPerStep = length(noiseDomainVolumeSize) * turbulenceScale / 24.0;
			float turbulenceDetail = 1.0 - smoothstep(0.25, 0.75, turbulenceCellsPerStep);
			float averageNoiseValue = fogRampAverage(uFogDensityRampCount, uFogDensityRampInterpolation);
			float windInfluence = uFogWindEnabled > 0.5 ? clamp(uFogWindInfluence, 0.0, 1.0) : 0.0;
			vec3 windOffset = vec3(0.0);
			if (windInfluence > 0.0 && length(uFogWindDirection) > 0.0001)
			{
				vec3 windDirection = normalize(uFogWindDirection);
				if (uFogScaleMode > 0.5)
					windDirection = (uFogVolumeMatrix * vec4(windDirection, 0.0)).xyz;
				windOffset = windDirection * uFogWindSpeed * uFogWindTime * windInfluence;
			}
			vec3 noiseOffset = uFogNoiseOffset - windOffset * uFogNoiseScale;

			for (int i = 0; i < 24; i++)
			{
				float alongSegment = (float(i) + 0.5) / 24.0;
				vec3 worldPosition = mix(entryWorld, exitWorld, alongSegment);
				vec3 localPosition = (uFogVolumeMatrix * vec4(worldPosition, 1.0)).xyz;
				float pathMask = fogPathMask(worldPosition);
				vec3 samplePosition = uFogScaleMode > 0.5 ? (uFogVolumeMatrix * vec4(worldPosition, 1.0)).xyz : worldPosition;
				vec3 voxelCell = floor(samplePosition / max(uFogVoxelSize, 0.0001));
				if (uFogVoxelSize > 0.0001)
				{
					vec3 voxelJitter = vec3(
						fogNoiseHash(voxelCell + vec3(float(i), 0.0, 0.0), 0.0),
						fogNoiseHash(voxelCell + vec3(0.0, float(i), 0.0), 0.0),
						fogNoiseHash(voxelCell + vec3(0.0, 0.0, float(i)), 0.0)) - vec3(0.5);
					samplePosition = (voxelCell + vec3(0.5) + voxelJitter * uFogVoxelRandomness) * uFogVoxelSize;
				}

				float densityRampValue = averageNoiseValue;
				float emissiveNoise = emissiveAverage;
				float noiseSignal = 0.5;
				if (noiseDetail > 0.0)
				{
					vec3 noisePosition = samplePosition * uFogNoiseScale + noiseOffset;
					float distortion = max(uFogNoiseDistortion, 0.0);
					if (distortion > 0.00001)
					{
						vec3 warpPosition = samplePosition * 0.25 + noiseOffset * 0.1;
						vec3 warp = vec3(
							fogNoise(warpPosition + vec3(11.7, 0.0, 0.0), uFogNoiseSeed + 31.0),
							fogNoise(warpPosition + vec3(0.0, 23.1, 0.0), uFogNoiseSeed + 47.0),
							fogNoise(warpPosition + vec3(0.0, 0.0, 37.9), uFogNoiseSeed + 73.0)) - vec3(0.5);
						noisePosition += warp * distortion;
					}
					if (windInfluence > 0.0 && uFogWindTurbulence > 0.0 && turbulenceDetail > 0.0)
					{
						vec3 turbulencePosition = (samplePosition - windOffset) * turbulenceScale;
						vec3 turbulenceOffset = vec3(
							fogNoise(turbulencePosition, 0.0),
							fogNoise(turbulencePosition + vec3(19.1, 0.0, 0.0), 0.0),
							fogNoise(turbulencePosition + vec3(0.0, 31.7, 0.0), 0.0)) - vec3(0.5);
						float turbulenceAmount = min(uFogWindTurbulence * windInfluence, 0.5 / turbulenceScale) * turbulenceDetail;
						noisePosition += turbulenceOffset * turbulenceAmount * abs(uFogNoiseScale);
					}

					float fractalNoise = fogFractalNoise(noisePosition, uFogNoiseSeed, clamp(uFogNoiseComplexity, 1.0, 8.0), clamp(uFogNoiseDetail, 0.0, 1.0), noiseCellsPerStep);
					noiseSignal = pow(clamp(fractalNoise, 0.0, 1.0), max(uFogNoisePower, 0.1));
					densityRampValue = mix(averageNoiseValue, fogRampDensity(noiseSignal, uFogDensityRampCount, uFogDensityRampInterpolation), noiseDetail);
					emissiveNoise = mix(emissiveAverage, emissiveSoftness > 0.00001
						? smoothstep(uFogEmissiveThreshold - emissiveSoftness, uFogEmissiveThreshold + emissiveSoftness, noiseSignal)
						: step(uFogEmissiveThreshold, noiseSignal), noiseDetail);
				}

				float densityMultiplier = mix(1.0, densityRampValue, noiseStrength);
				float densityMask = pathMask;
				if (topCutoff < 16.0 && (uFogTopCutoffNoiseThreshold > 0.0 || uFogTopCutoffSoftness > 0.0))
				{
					float cutoffDistance = max(uFogTopCutoffHeight - localPosition.z, 0.0);
					float cutoffSoftness = max(uFogTopCutoffSoftness, 0.0);
					float softnessMask = cutoffSoftness > 0.00001 ? smoothstep(0.0, cutoffSoftness, cutoffDistance) : 1.0;
					float noiseBand = max(max(cutoffSoftness, localSampleLength), 0.0001);
					float noiseEdge = 1.0 - smoothstep(0.0, noiseBand, cutoffDistance);
					float noiseThreshold = clamp(uFogTopCutoffNoiseThreshold, 0.0, 1.0);
					float noiseMask = noiseDetail > 0.0 ? step(noiseThreshold, noiseSignal) : 1.0 - noiseThreshold;
					densityMask *= softnessMask * mix(1.0, noiseMask, noiseEdge);
				}
				float baseDensity = max(uFogVolumeDensity * uFogVolumeColor.a * densityMultiplier * densityMask * textureDensityScale, 0.0);
				float totalScattering = baseDensity * scattering;
				float totalExtinction = totalScattering + baseDensity * absorption;
				vec3 stepTransmittance = exp(-extinctionColor * totalExtinction * sampleLength);
				float scatteringRatio = totalExtinction > 0.000001 ? totalScattering / totalExtinction : 0.0;
				vec3 localLightScattering = vec3(0.0);
				if (uLightAmount > 0)
				{
					for (int lightIndex = 0; lightIndex < 31; lightIndex++)
					{
						if (lightIndex < uLightAmount)
						{
							int lightDataOffset = lightIndex * 5;
							vec4 lightPositionRange = uLightData[lightDataOffset];
							vec4 lightDirectionParams = uLightData[lightDataOffset + 1];
							vec4 lightColorStrength = uLightData[lightDataOffset + 2];
							vec4 lightAttenuation = uLightData[lightDataOffset + 3];
							vec4 lightAreaAxis = uLightData[lightDataOffset + 4];
							vec3 sourceToSample = worldPosition - lightPositionRange.xyz;
							float lightKind = lightAttenuation.w;
							float lightMask = 1.0;
							float centerDistance = length(sourceToSample);
							if (centerDistance <= 0.0001)
								lightMask = 0.0;
							else if (lightKind > 0.5 && lightKind < 1.5)
							{
								float coneHalfAngle = radians(clamp(lightDirectionParams.w, 0.0, 179.0) * 0.5);
								if (coneHalfAngle <= 0.0001)
									lightMask = 0.0;
								else
								{
									float coneFraction = acos(clamp(dot(normalize(lightDirectionParams.xyz), normalize(sourceToSample)), -1.0, 1.0)) / coneHalfAngle;
									float sharpness = clamp(lightAttenuation.y, 0.0, 1.0);
									lightMask = 1.0 - clamp((coneFraction - 0.5 * sharpness) / max(0.5 * (1.0 - sharpness), 0.0001), 0.0, 1.0);
								}
							}
							else if (lightKind > 1.5)
							{
								vec3 areaDirection = normalize(lightDirectionParams.xyz);
								if (dot(areaDirection, sourceToSample) <= 0.0)
									lightMask = 0.0;
								else
								{
									vec3 areaAxisX = normalize(lightAreaAxis.xyz);
									vec3 areaAxisZ = cross(areaAxisX, areaDirection);
									float areaAxisZLength = length(areaAxisZ);
									if (areaAxisZLength <= 0.000001)
										lightMask = 0.0;
									else
									{
										areaAxisZ /= areaAxisZLength;
										float areaPositionX = clamp(dot(sourceToSample, areaAxisX), -lightDirectionParams.w, lightDirectionParams.w);
										float areaPositionZ = clamp(dot(sourceToSample, areaAxisZ), -lightAreaAxis.w, lightAreaAxis.w);
										sourceToSample -= areaAxisX * areaPositionX + areaAxisZ * areaPositionZ;
										float areaDistance = length(sourceToSample);
										lightMask = areaDistance > 0.0001 ? max(dot(areaDirection, sourceToSample / areaDistance), 0.0) : 0.0;
									}
								}
							}

							float lightDistance = length(sourceToSample);
							if (lightMask > 0.0 && lightDistance > 0.0001 && lightDistance < lightPositionRange.w)
							{
								vec3 lightRay = sourceToSample / lightDistance;
								float attenuation = fogLightAttenuation(lightDistance, lightPositionRange.w, lightAttenuation.x, lightAttenuation.z);
								float lightCosTheta = clamp(dot(-lightRay, viewDirection), -1.0, 1.0);
								float lightPhase = clamp(fogPhase(anisotropy, lightCosTheta), 0.0, 8.0);
								vec3 lightRadiance = pow(clamp(lightColorStrength.rgb, 0.0, 1.0), vec3(uGamma)) * lightColorStrength.a;
								localLightScattering += lightRadiance * attenuation * lightMask * lightPhase;
							}
						}
					}
				}
				float emissiveAmount = uFogEmissiveStrength * emissiveNoise;
				vec3 sampleFogColor = fogColor;
				if (uFogColorRampEnabled > 0.5)
				{
					vec3 rampDirection = uFogColorRampDirection;
					float rampPosition = 0.5;
					if (length(rampDirection) > 0.0001)
					{
						rampDirection = normalize(rampDirection);
						vec3 boundsCenter = (uFogVolumeBoundsMin + uFogVolumeBoundsMax) * 0.5;
						vec3 boundsHalfSize = max((uFogVolumeBoundsMax - uFogVolumeBoundsMin) * 0.5, vec3(0.0001));
						float projectionExtent = max(dot(abs(rampDirection), boundsHalfSize), 0.0001);
						rampPosition = clamp(0.5 + dot(localPosition - boundsCenter, rampDirection) / (2.0 * projectionExtent), 0.0, 1.0);
					}
					sampleFogColor = pow(fogRampColor(rampPosition, uFogColorRampCount, uFogColorRampInterpolation), vec3(uGamma)) * fogColorTint;
				}
				vec3 scatterContribution = sampleFogColor * scatteringRatio * (sunRadiance * sunPhase + localLightScattering) * (vec3(1.0) - stepTransmittance);
				vec3 emissionContribution = emissiveColor * emissiveAmount * baseDensity * sampleLength;
				inScatter += transmittance * (scatterContribution + emissionContribution);
				transmittance *= stepTransmittance;
			}

			color.rgb = color.rgb * transmittance + inScatter;
			float fogAmount = 1.0 - min(transmittance.r, min(transmittance.g, transmittance.b));
			color.a = mix(color.a, 1.0, fogAmount);
		}
	}

	gl_FragColor = color;
}