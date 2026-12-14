attribute vec3 in_Position;
attribute vec2 in_TextureCoord;

uniform mat4 uViewMatrix;
uniform vec3 uCameraPosition;
uniform vec3 uLightDirection;

varying vec2 vTexCoord;
varying vec2 vSunUV;
varying float vSunVisible;

void main()
{
	vec4 sunClip = uViewMatrix * vec4(uCameraPosition + uLightDirection * 100000.0, 1.0);
	vSunVisible = step(0.0001, sunClip.w);
	vSunUV = (sunClip.xy / max(sunClip.w, 0.0001)) * vec2(0.5, -0.5) + 0.5;
	vTexCoord = in_TextureCoord;
	gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * vec4(in_Position, 1.0);
}