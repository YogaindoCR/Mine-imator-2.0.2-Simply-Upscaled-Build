/// draw_composition_guide(x, y, width, height, alpha)
function draw_composition_guide(xx, yy, wid, hei, alpha = 0.8)
{
	var cx = xx + wid * 0.5;
	var cy = yy + hei * 0.5;
	switch (project_composition_guide)
	{
		case e_composition_guide.RULE_OF_THIRDS:
			var cw = wid / max(1, project_grid_columns);
			var ch = hei / max(1, project_grid_rows);
			for (var i = 1; i < project_grid_columns; i++)
				draw_line_ext(xx + cw * i, yy, xx + cw * i, yy + hei, c_white, alpha)
			for (var j = 1; j < project_grid_rows; j++)
				draw_line_ext(xx, yy + ch * j, xx + wid, yy + ch * j, c_white, alpha)
			break
		case e_composition_guide.RADIAL:
			draw_line_ext(cx, cy, xx, yy, c_white, alpha)
			draw_line_ext(cx, cy, xx + wid, yy, c_white, alpha)
			draw_line_ext(cx, cy, xx, yy + hei, c_white, alpha)
			draw_line_ext(cx, cy, xx + wid, yy + hei, c_white, alpha)
			draw_line_ext(xx, cy, xx + wid, cy, c_white, alpha)
			draw_line_ext(cx, yy, cx, yy + hei, c_white, alpha)
			break
		case e_composition_guide.TRIANGLE:
			draw_line_ext(xx, yy, xx + wid, yy + hei, c_white, alpha)
			var denom = max(1, wid * wid + hei * hei);
			draw_line_ext(xx + wid, yy, xx + (wid * wid * wid) / denom, yy + (hei * wid * wid) / denom, c_white, alpha)
			draw_line_ext(xx, yy + hei, xx + (wid * hei * hei) / denom, yy + (hei * hei * hei) / denom, c_white, alpha)
			break
		case e_composition_guide.CIRCULAR:
			for (var ring = 1; ring <= max(1, project_grid_rows); ring++)
			{
				var rx = wid * 0.5 * ring / max(1, project_grid_rows);
				var ry = hei * 0.5 * ring / max(1, project_grid_rows);
				var ox = cx + rx;
				var oy = cy;
				for (var seg = 1; seg <= 64; seg++)
				{
					var angle = seg * 360 / 64;
					var px = cx + lengthdir_x(rx, angle);
					var py = cy + lengthdir_y(ry, angle);
					draw_line_ext(ox, oy, px, py, c_white, alpha)
					ox = px
					oy = py
				}
			}
			break
	}
}
