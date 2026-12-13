/// @desc Evaluates a resource ID and returns an object.
/// @arg resource
/// @arg [channel]

function res_eval(res, channel = e_texture_channel.DIFFUSE)
{
	if (res = project_pack_res)
	{
		switch (channel)
		{
			case e_texture_channel.MATERIAL: res = app.project_pack_material; break
			case e_texture_channel.NORMAL: res = app.project_pack_normal; break
			default: res = app.project_pack; break
		}
	}
	
	if (res = mc_res || !instance_exists(res))
		return mc_res

	if (res.object_index != obj_resource)
		return res
	
	return res.ready ? res : mc_res
}
