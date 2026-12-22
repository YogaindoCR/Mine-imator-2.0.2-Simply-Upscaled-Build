function action_tl_frame_set_light(color, strength, specstrength, size, range, fadesize, spotradius, spotsharpness, gobo, gobooffsetx, gobooffsety, goborepeatx, goborepeaty, areasizex, areasizez, volumestrength)
/// @arg color
/// @arg strength
/// @arg specularstrength
/// @arg size
/// @arg range
/// @arg fadesize
/// @arg spotradius
/// @arg gobo
/// @arg gobooffsetx
/// @arg gobooffsety
/// @arg goborepeatx
/// @arg goborepeaty
/// @arg areasizex
/// @arg areasizez
/// @arg volumestrength

{
	tl_value_set_start(action_tl_frame_set_light, false)
	tl_value_set(e_value.LIGHT_COLOR, color, false)
	tl_value_set(e_value.LIGHT_STRENGTH, strength, false)
	tl_value_set(e_value.LIGHT_SPECULAR_STRENGTH, specstrength, false)
	tl_value_set(e_value.LIGHT_SIZE, size, false)
	tl_value_set(e_value.LIGHT_RANGE, range, false)
	tl_value_set(e_value.LIGHT_FADE_SIZE, fadesize, false)
	tl_value_set(e_value.LIGHT_SPOT_RADIUS, spotradius, false)
	tl_value_set(e_value.LIGHT_SPOT_SHARPNESS, spotsharpness, false)
	tl_value_set(e_value.TEXTURE_OBJ, gobo, false)
	tl_value_set(e_value.LIGHT_SPOT_GOBO_H_OFFSET, gobooffsetx, false)
	tl_value_set(e_value.LIGHT_SPOT_GOBO_V_OFFSET, gobooffsety, false)
	tl_value_set(e_value.LIGHT_SPOT_GOBO_H_REPEAT, goborepeatx, false)
	tl_value_set(e_value.LIGHT_SPOT_GOBO_V_REPEAT, goborepeaty, false)
	tl_value_set(e_value.LIGHT_AREA_SIZE_X, areasizex, false)
	tl_value_set(e_value.LIGHT_AREA_SIZE_Z, areasizez, false)
	tl_value_set(e_value.LIGHT_VOLUME_STRENGTH, volumestrength, false)
	tl_value_set_done()
}
