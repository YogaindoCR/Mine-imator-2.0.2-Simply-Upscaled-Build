function tl_new_part(part)
{
	with (new_obj(obj_timeline))
	{
		type = e_tl_type.MODEL_PART
		temp = other.temp
		has_temp = other.has_temp
		
		model_part = part
		model_part_name = part.name
		
		part_of = other.id
		part_root = other.part_root
		inherit_rot_point = true
		inherit_alpha = true
		inherit_color = true
		inherit_texture = true
		inherit_surface = true
		inherit_subsurface = true
		lock_bend = part.lock_bend
		part_mixing_shapes = part.part_mixing_shapes
		colors_ext = part_mixing_shapes
		glint_mode = other.glint_mode
		backfaces = part.backfaces
		shadows = part.shadows
		volumetric_fog = other.volumetric_fog
		volumetric_fog_override = other.volumetric_fog_override
		volumetric_fog_density = other.volumetric_fog_density
		volumetric_fog_edge = other.volumetric_fog_edge
		value[e_value.FOG_VOLUME_ENABLED] = other.value_default[e_value.FOG_VOLUME_ENABLED]
		value[e_value.FOG_VOLUME_DENSITY] = other.value_default[e_value.FOG_VOLUME_DENSITY]
		value[e_value.FOG_VOLUME_EDGE] = other.value_default[e_value.FOG_VOLUME_EDGE]
		
		part_parent_save_id = ""
		
		show_tool_position = part.show_position
		
		render_depth = part.render_depth
		render_depth_custom = ((other.loaded && load_format < e_project.FORMAT_210) || part.render_depth != 0)
		
		tl_set_parent(other.id)
		tl_value_spawn()
		
		return id
	}
}
