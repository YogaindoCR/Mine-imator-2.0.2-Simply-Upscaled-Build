/// @desc Perform a project-wide update of all usage counters for templates and resources.

function project_update_counts()
{
	// Reset counters
	with (obj_template)
		count = 0
	with (obj_resource)
		count = 0

	debug_timer_start()
	
	// Count resources used by templates
	with (obj_template)
	{
		if (creator = app.bench_settings)
			continue

		var refs = [
			model,
			model_tex,
			item_tex,
			block_tex,
			scenery,
			shape_tex,
			text_font
		];
		var refchannels = array_create(array_length(refs), e_texture_channel.DIFFUSE);
		
		if (app.project_render_material_maps > 0)
		{
			array_add(refs, model_tex_material)
			array_add(refchannels, e_texture_channel.MATERIAL)
			array_add(refs, model_tex_normal)
			array_add(refchannels, e_texture_channel.NORMAL)
			array_add(refs, item_tex_material)
			array_add(refchannels, e_texture_channel.MATERIAL)
			array_add(refs, item_tex_normal)
			array_add(refchannels, e_texture_channel.NORMAL)
			array_add(refs, block_tex_material)
			array_add(refchannels, e_texture_channel.MATERIAL)
			array_add(refs, block_tex_normal)
			array_add(refchannels, e_texture_channel.NORMAL)
			array_add(refs, shape_tex_material)
			array_add(refchannels, e_texture_channel.MATERIAL)
			array_add(refs, shape_tex_normal)
			array_add(refchannels, e_texture_channel.NORMAL)
		}
		
		for (var i = 0; i < array_length(refs); i++)
		{
			if (refs[i] = null)
				continue
				
			var res = res_eval(refs[i], refchannels[i]);
			if (instance_exists(res) && res.object_index = obj_resource)
				res.count++
		}
	}
	
	// Count resources used by particle types
	with (obj_particle_type)
	{
		if (creator != null && instance_exists(creator) && creator.creator = app.bench_settings)
			continue

		if (temp > 0 && instance_exists(temp) && temp.object_index = obj_template)
			temp.count++

		var refs = [
			sprite_tex,
			sprite_template_tex
		];
		
		for (var i = 0; i < array_length(refs); i++)
		{
			if (refs[i] = null)
				continue
				
			var res = res_eval(refs[i]);
			if (instance_exists(res) && res.object_index = obj_resource)
				res.count++
		}
	}
	
	// Count template and resource references held by timelines
	with (obj_timeline)
	{
		if (temp != null && instance_exists(temp) && temp.object_index = obj_template && part_of = null)
			temp.count++

		var refs = [
			glint_tex
		];
		var refchannels = array_create(array_length(refs), e_texture_channel.DIFFUSE);
		
		if (has_block_tex && part_of = null)
		{
			array_add(refs, block_tex)
			array_add(refchannels, e_texture_channel.DIFFUSE)
			
			if (app.project_render_material_maps > 0)
			{
				array_add(refs, block_tex_material)
				array_add(refchannels, e_texture_channel.MATERIAL)
				array_add(refs, block_tex_normal)
				array_add(refchannels, e_texture_channel.NORMAL)
			}
		}
		else if (has_model_tex && part_of = null)
		{
			array_add(refs, model_tex)
			array_add(refchannels, e_texture_channel.DIFFUSE)
			
			if (app.project_render_material_maps > 0)
			{
				array_add(refs, model_tex_material)
				array_add(refchannels, e_texture_channel.MATERIAL)
				array_add(refs, model_tex_normal)
				array_add(refchannels, e_texture_channel.NORMAL)
			}
		}
		else if (type = e_tl_type.TEXT && part_of = null && !has_temp)
		{
			array_add(refs, text_font)
			array_add(refchannels, e_texture_channel.DIFFUSE)
		}

		for (var i = 0; i < array_length(refs); i++)
		{
			if (refs[i] = null)
				continue
				
			var res = res_eval(refs[i], refchannels[i]);
			if (instance_exists(res) && res.object_index = obj_resource)
				res.count++
		}
	}
	
	// Count resources used by keyframes
	with (obj_keyframe)
	{
		var refs = [
			value[e_value.TEXTURE_OBJ],
			value[e_value.SOUND_OBJ],
			value[e_value.TEXT_FONT]
		];
		var refchannels = array_create(array_length(refs), e_texture_channel.DIFFUSE);
		
		if (app.project_render_material_maps > 0)
		{
			array_add(refs, value[e_value.TEXTURE_MATERIAL_OBJ])
			array_add(refchannels, e_texture_channel.MATERIAL)
			array_add(refs, value[e_value.TEXTURE_NORMAL_OBJ])
			array_add(refchannels, e_texture_channel.NORMAL)
		}
		
		for (var i = 0; i < array_length(refs); i++)
		{
			if (refs[i] = null)
				continue
				
			var res = res_eval(refs[i], refchannels[i]);
			if (instance_exists(res) && res.object_index = obj_resource)
				res.count++
		}
	}

	// Count background resources
	with (app)
	{
		var refs = [
			env_background_image,
			env_sky_sun_tex,
			env_sky_moon_tex,
			env_sky_clouds_tex,
			env_ground_tex
		];
		var refchannels = array_create(array_length(refs), e_texture_channel.DIFFUSE);
		
		if (app.project_render_material_maps > 0)
		{
			array_add(refs, env_ground_tex_material)
			array_add(refchannels, e_texture_channel.MATERIAL)
			array_add(refs, env_ground_tex_normal)
			array_add(refchannels, e_texture_channel.NORMAL)
		}
		
		for (var i = 0; i < array_length(refs); i++)
		{
			if (refs[i] = null)
				continue
			
			var res = res_eval(refs[i], refchannels[i]);
			if (instance_exists(res) && res.object_index = obj_resource)
				res.count++
		}
	}
	
	// Project pack
	res_eval(project_pack_res).count = -1
	res_eval(project_pack_res, e_texture_channel.MATERIAL).count = -1
	res_eval(project_pack_res, e_texture_channel.NORMAL).count = -1
	
	//debug_timer_stop("update counts")
}
