uniform sampler2D uDepthBuffer;
uniform vec3 uColor;
uniform float uDensity;
uniform float uStrength;
uniform int uSampleAmount;
uniform float uKernelGodRay;

varying vec2 vTexCoord;
varying vec2 vSunUV;
varying float vSunVisible;

void main()
{
	if (vSunVisible < 0.5 || uStrength <= 0.0 || uDensity <= 0.0)
	{
		gl_FragColor = vec4(0.0);
		return;
	}

	vec2 ray = vSunUV - vTexCoord;
	float rayLength = length(ray);
	if (rayLength <= 0.0001)
	{
		gl_FragColor = vec4(0.0);
		return;
	}

	vec2 rayDirection = ray / rayLength;
	float sampleAmount = max(float(uSampleAmount), 1.0);
	vec2 rayStep = rayDirection * rayLength * uDensity / sampleAmount;
	float jitter = fract(sin(dot(vTexCoord * vec2(1225.0, 3391.0), vec2(12.9898, 78.233)) + uKernelGodRay) * 43758.5453);
	vec2 sampleUV = vTexCoord + rayStep * (uKernelGodRay + jitter - 0.5);
	float decay = 1.0;
	float illumination = 0.0;
	float weightSum = 0.0;

	for (int i = 0; i < 128; i++)
	{
		if (i >= uSampleAmount || sampleUV.x < 0.0 || sampleUV.x > 1.0 || sampleUV.y < 0.0 || sampleUV.y > 1.0)
			break;

		float sampleDepth = texture2D(uDepthBuffer, sampleUV).r;
		if (sampleDepth >= 1.0)
			illumination += decay;
		weightSum += decay;
		decay *= 1.0 - 0.05 * (64.0 / sampleAmount);
		sampleUV += rayStep;
	}

	float contribution = illumination / max(weightSum, 0.0001) * uStrength;
	gl_FragColor = vec4(uColor * contribution, contribution);
}