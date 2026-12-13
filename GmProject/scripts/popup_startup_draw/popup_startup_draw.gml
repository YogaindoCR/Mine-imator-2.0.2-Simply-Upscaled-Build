function popup_startup_draw()
{
	var bannerheight, panelwidth, panelheight, buttonwidth, buttonx;
	bannerheight = 350
	panelwidth = 240
	panelheight = 348
	buttonwidth = panelwidth - (36 * 2)
	buttonx = dx + 36
	
	// Banners
	// Background
	if (popup_startup.splash != null)
	{
		var texwid = texture_width(popup_startup.splash);
		var texhei = texture_height(popup_startup.splash);

		// Cover banner while preserving aspect ratio
		var texsca = max(dw / texwid, bannerheight / texhei);

		var drawwid = texwid * texsca;
		var drawhei = texhei * texsca;

		var drawx = dx + (dw - drawwid) / 2;
		var drawy = dy + (bannerheight - drawhei) / 2;

		draw_texture(
			popup_startup.splash,
			drawx, drawy,
			texsca
		);
	}
	else
	{
		draw_box(
			dx, dy,
			dw, bannerheight,
			false, c_overlay, a_overlay
		);
	}

	// Top gradient
	draw_gradient(
		dx, dy,
		dw, 128,
		c_black,
		0.5, 0.5, 0.0, 0.0
	);

	// Bottom gradient
	draw_gradient(
		dx, dy + bannerheight - 64,
		dw, 64,
		c_black,
		0.0, 0.0, 1.0, 1.0
	);

	// Branding
	draw_sprite_ext(
		spr_load_assets, 0,
		dx + 62, dy + 72,
		0.5, 0.5,
		0, c_white, 1
	);
	/*
	draw_sprite_ext(
		spr_ave_x, 0,
		dx + 30, dy + 92,
		0.07, 0.07,
		0, c_white, 1
	);
	*/

	var afterlogo = 122;

	var trial = (trial_version ? " " + text_get("startup/trial") : "");
	
	// Main version
	draw_label(
		"Mine-imator " + string(mineimator_version) + trial,
		dx + afterlogo, dy + 37,
		fa_left, fa_bottom,
		c_white, a_text_main,
		font_heading
	);

	// Version subtitle
	if (mineimator_version_sub != "")
	{
		draw_label(
			string_upper(mineimator_version_sub),
			dx + afterlogo, dy + 57,
			fa_left, fa_bottom,
			c_white, a_text_main,
			font_subheading
		);
	}

	// Extra version information
	if (mineimator_version_extra != "")
	{
		draw_label(
			string_upper(mineimator_version_extra),
			dx + afterlogo, dy + 77,
			fa_left, fa_bottom,
			c_white, a_text_secondary,
			font_subheading
		);
	}

	// Character heads
	/*
	var totalhead = 3;

	for (var i = 0; i < sprite_get_number(spr_head); i++)
	{
		draw_sprite_ext(
			spr_head, i,
			dx + dw - (totalhead * 20) - 20 + (i * 20) + 10,
			dy + 14,
			2, 2,
			0, c_white, 0.5
		);
	}
	*/
	
	if (popup_startup.description != "")
	{
		draw_label(
			popup_startup.description,
			dx + 12,
			dy + bannerheight - 10,
			fa_left, fa_bottom,
			c_white, a_text_secondary,
			font_caption,
			12,
			dw - 24
		);

		if (popup_startup.credit != "")
		{
			draw_label(
				popup_startup.credit,
				dx + dw - 12,
				dy + bannerheight - 10,
				fa_right, fa_bottom,
				c_white, a_text_tertiary,
				font_caption
			);
		}
	}
	else if (popup_startup.credit != "")
	{
		draw_label(
			popup_startup.credit,
			dx + dw - 18,
			dy + bannerheight - 22,
			fa_right, fa_bottom,
			c_white, a_text_tertiary,
			font_caption
		);
	}

	// Banner border
	draw_outline(
		dx, dy,
		dw, bannerheight,
		1, c_border, a_border, true
	);

	
	// Recent projects
	var listx, listy, listwidth, listheight;
	listx = dx + panelwidth
	listy = dy + bannerheight + 12
	listwidth = dw - panelwidth - 12
	listheight = panelheight - 24
	
	if (recent_list_amount > 0)
	{
		var sortwid;
		draw_textfield("startup/search", listx, listy, 200, 24, tbx_recent_search, action_recent_search, text_get("recent/search_caption"), "none")
		
		sortwid = button_label_width("startup/sort_by", icons.SORT_DOWN)
		
		if (draw_button_label("startup/sort_by", listx + listwidth - sortwid, listy - 4, null, icons.SORT_DOWN, e_button.NO_FILL))
		{
			menu_settings_set(listx + listwidth - sortwid, listy - 4, "startup/sort_by", 32)
			settings_menu_script = null
		}
		
		if (settings_menu_name = "startup/sort_by" && settings_menu_ani_type != "hide")
			current_microani.active.value = true
		
		listy += 24 + 12
		listheight -= 24 + 12
	}
	
	// List box
	draw_box(listx, listy, listwidth, listheight, false, c_level_middle, 1)
	draw_recent_list(listx, listy, listwidth, listheight, popup_startup.recent_scrollbar)
	draw_outline(listx, listy, listwidth, listheight, 1, c_border, a_border, true)
	
	// Buttons
	dy += bannerheight + 36
	
	if (draw_button_label("startup/new_project", buttonx, dy, buttonwidth, icons.FILE, e_button.FILLED))
	{
		popup_new_project_clear()
		popup_switch(popup_new_project)
	}
	dy += 32 + 12
	
	if (draw_button_label("startup/browse", buttonx, dy, buttonwidth, icons.FOLDER, e_button.NORMAL))
	{
		if (project_load())
		{
			window_state = ""
			popup_close()
		}
	}
	dy += 32 + 12
	
	if (draw_button_label("startup/tutorials", buttonx, dy, buttonwidth, icons.TUTORIALS, e_button.NORMAL))
		open_url(link_tutorials)
	dy += 32 + 12

	if (trial_version)
	{
		if (draw_button_label("startup/upgrade", buttonx, dy, buttonwidth, icons.STAR, e_button.NORMAL))
		{
			popup_switch(popup_upgrade)
			popup_upgrade.page = 0
		}
	}

	// Icon buttons
	var iconcount, iconx;
	iconcount = 5
	dy = content_y + content_height - (36 + 24)
	iconx = dx + floor((panelwidth - (iconcount * 24 + (iconcount - 1) * 12)) / 2)
	
	if (draw_button_icon("startup/about", iconx, dy, 24, 24, false, icons.INFO, null, false, "toolbar/help/about"))
		popup_switch(popup_about)
	iconx += 24 + 12
	
	if (draw_button_icon("startup/site", iconx, dy, 24, 24, false, icons.WORLD, null, false, "about/site"))
		open_url(link_website)
	iconx += 24 + 12
	
	if (draw_button_icon("startup/forums", iconx, dy, 24, 24, false, icons.COMMENTS, null, false, "about/forums"))
		open_url(link_forums)
	iconx += 24 + 12
	
	if (draw_button_icon("startup/twitter", iconx, dy, 24, 24, false, icons.TWITTER, null, false, "about/twitter"))
		open_url(link_twitter)
	iconx += 24 + 12
	
	if (draw_button_icon("startup/discord", iconx, dy, 24, 24, false, icons.DISCORD, null, false, "about/discord"))
		open_url(link_discord)
	
	// Version
	// var trial = (trial_version ? " " + text_get("startup/trial") : "");
	// draw_label("v" + version_get() + trial, content_x + 8, content_y + content_height - 8, fa_left, fa_bottom, c_text_secondary, a_text_secondary, font_caption)

	// Border
	draw_outline(content_x, content_y, content_width, content_height, 1, c_border, a_border, true)
}
