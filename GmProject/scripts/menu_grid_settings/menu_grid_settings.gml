function menu_grid_settings()
{
	draw_set_font(font_label)

	var draggerwid = text_max_width("view/grid/rows", "view/grid/columns") + 16 + dragger_width;
	var menuwid = text_max_width("view/composition_guide") + 16 + 140;
	tab_control_menu()
	draw_button_menu("view/composition_guide", e_menu.LIST, dx, dy, dw, 24, project_composition_guide, text_get("view/composition_guide/" + composition_guide_list[|project_composition_guide]), action_project_composition_guide)
	tab_next()

	if (project_composition_guide = e_composition_guide.RULE_OF_THIRDS)
	{
		tab_control_dragger()
		draw_dragger("view/grid/columns", dx, dy, dragger_width, project_grid_columns, 0.05, 1, 10, 3, 1, tbx_grid_columns, action_project_grid_columns, null, true)
		tab_next()
	}
	
	if (project_composition_guide = e_composition_guide.RULE_OF_THIRDS || project_composition_guide = e_composition_guide.CIRCULAR)
	{
		tab_control_dragger()
		draw_dragger("view/grid/rows", dx, dy, dragger_width, project_grid_rows, 0.05, 1, 10, 3, 1, tbx_grid_rows, action_project_grid_rows, null, true)
		tab_next()
	}
	
	settings_menu_w = (max(draggerwid, menuwid) + 24)
}
