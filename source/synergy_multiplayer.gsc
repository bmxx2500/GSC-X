// Synergy WWII GSC Menu for multiplayer. A modified version, not made by the original author.
// Synergy by SyndiShanX: https://github.com/SyndiShanX/Synergy-GSC-Menu
// Licensed under the GNU GPL v3 (see LICENSE.md next to this file). Based on M203 by Xeirh.
// Apparition Structure Team: CF4_99, Extinct, ItsFebiven, Joel. Other credits are marked in the code.
//
// Made 30 December 2026 from Synergy's WWII zombies menu. The menu code is the original's; the multiplayer
// options follow Synergy's menus for other games. Aimbot, ESP and bot controls are new.
// Runs through GSC Loader. Private or local matches only.

init() {
	if(isSubStr(getDvar("1673"), "zombie")) { // the map name; zombies has its own menu
		return;
	}

	level.synergy_menu = true;
	level.host_message = true;

	level thread player_connect();
	level thread create_rainbow_color();

	wait 0.5;

	level.originalCallbackPlayerDamage = level.callbackPlayerDamage; //doktorSAS - Retropack
	level.callbackPlayerDamage = ::player_damage_callback; // Retropack
}

player_connect() {
	level endon("game_ended");

	for(;;) {
		foreach(player in getEntArray("player", "classname")) {
			if(isDefined(player.access)) {
				continue;
			}

			player.access = "None";
			player.syn = [];

			if(!isBot(player)) {
				player thread show_host_on_spawn();
			}

			if(player isHost()) {
				player.access = "Host";
				player initial_variables();
				player thread initialize_menu();
			}
		}

		wait 0.5;
	}
}

initial_variables() {
	self.in_menu = false;
	self.hud_created = false;
	self.loaded_offset = false;
	self.option_limit = 7;
	self.current_menu = "Synergy";
	self.structure = [];
	self.previous = [];
	self.saved_index = [];
	self.saved_offset = [];
	self.saved_trigger = [];
	self.slider = [];

	self.font = "default";
	self.font_scale = 0.7;
	self.x_offset = 175;
	self.y_offset = 160;

	self.color_theme = "rainbow";
	self.menu_color_red = 0;
	self.menu_color_green = 0;
	self.menu_color_blue = 0;

	self.cursor_index = 0;
	self.scrolling_offset = 0;
	self.previous_scrolling_offset = 0;
	self.description_height = 0;
	self.previous_option = undefined;

	// Visions

	self.syn["visions"][0] = ["", "airplane", "end_game", "default_night_mp", "mp_countdown"];
	self.syn["visions"][1] = ["None", "Filter", "Red", "Green", "Black & White"];

	// Weapons

	self.syn["weapons"] = [];

	self.syn["weapons"]["category"][0] = ["assault_rifles", "sub_machine_guns", "light_machine_guns", "sniper_rifles", "shotguns", "pistols", "launchers"];
	self.syn["weapons"]["category"][1] = ["Assault Rifles", "Sub Machine Guns", "Light Machine Guns", "Sniper Rifles", "Shotguns", "Pistols", "Launchers"];

	self.syn["weapons"]["assault_rifles"][0] =     ["m1garand", "svt40", "stg44", "fg42", "bar", "m1941", "m1a1", "g43", "volk", "type5", "m1935", "m2carbine", "avs36", "federov", "sudaev", "charlton", "kgm21", "wimmer", "grofuss"];
	self.syn["weapons"]["sub_machine_guns"][0] =   ["greasegun", "mp40", "ppsh41", "thompson", "type100", "mp28", "sten", "beretta", "mas38", "sterling", "nambu", "zk383", "ribeyrolles", "tokyo", "emp44", "blyskawica", "erma", "austen", "m2hyde", "bechowiec"];
	self.syn["weapons"]["light_machine_guns"][0] = ["bren", "lewis", "mg15", "mg42", "breda30", "mg81", "m1919", "vmg1927", "lad", "chatelleroult"];
	self.syn["weapons"]["sniper_rifles"][0] =      ["kar98", "leeenfield", "karabin", "springfield", "arisaka", "leveraction", "ptrs41", "delisle", "mosin", "sdk", "wz35", "mas36"];
	self.syn["weapons"]["shotguns"][0] =           ["winchester1897", "m30", "model21", "walther", "blunderbuss"];
	self.syn["weapons"]["pistols"][0] =            ["luger", "luger_auto", "m1911", "m712", "p38", "reich", "enfieldno2"];
	self.syn["weapons"]["launchers"][0] =          ["fliegerfaust", "dp28", "bazooka", "panzerschreck", "flamethrower"];

	self.syn["weapons"]["assault_rifles"][1] =     ["M1 Garand", "SVT-40", "STG44", "FG 42", "BAR", "M1941", "M1A1 Carbine", "Gewehr 43", "Volkssturmgewehr", "Type 5", "Itra Burst", "M2 Carbine", "AVS-36", "Automaton", "AS-44", "NZ-41", "KG M-21", "Wimmersperg SPZ", "GPD-79"];
	self.syn["weapons"]["sub_machine_guns"][1] =   ["Grease Gun", "MP-40", "PPSH-41", "M1928", "Type 100", "Waffe 28", "Sten", "Orso", "M-38", "Sterling", "Nambu Type 2", "ZK-383", "Ribeyrolles", "Proto-X1", "EMP44", "Blyskawica", "Erma EMP", "Austen", "M267", "Bechowiec"];
	self.syn["weapons"]["light_machine_guns"][1] = ["Bren", "Lewis", "MG 15", "MG 42", "GPMG", "MG 81", "Stinger", "VMG 1927", "LAD Machine Gun", "Chatellerault"];
	self.syn["weapons"]["sniper_rifles"][1] =      ["Kar98k", "Lee Enfield", "Karabin", "M1903", "Type 38", "Lever Action", "PTRS-41", "De Lisle", "3-Line Rifle", "SDK 9mm", "WZ. 35", "M36"];
	self.syn["weapons"]["shotguns"][1] =           ["Combat Shotgun", "M30 Luftwaffe Drilling", "Sawed Off Shotgun", "Toggle Action", "Blunderbuss"];
	self.syn["weapons"]["pistols"][1] =            ["P-08", "P-08 (Auto)", "1911", "Machine Pistol", "9mm SAP", "Reichsrevolver", "Enfield No. 2"];
	self.syn["weapons"]["launchers"][1] =          ["Fliegerfaust", "Crossbow", "Bazooka", "Panzerschreck", "Flamethrower"];

	// Bullets

	self.syn["bullets"][0] = ["bazooka_mp", "panzerschreck_mp", "fliegerfaust_mp", "ptrs41_mp"];
	self.syn["bullets"][1] = ["Bazooka", "Panzerschreck", "Fliegerfaust", "PTRS-41"];
	self.bullet = [];

	// Perks

	self.syn["perks"][0] = ["specialty_fastreload", "specialty_quickdraw", "specialty_quickswap", "specialty_lightweight", "specialty_longersprint", "specialty_marathon", "specialty_sprintfire", "specialty_sprintreload", "specialty_fastmantle", "specialty_fastclimb", "specialty_falldamage", "specialty_bulletaccuracy", "specialty_bulletpenetration", "specialty_bulletdamage", "specialty_rof", "specialty_reducedsway", "specialty_holdbreath", "specialty_quieter", "specialty_coldblooded", "specialty_blindeye", "specialty_fasterhealthregen", "specialty_scavenger", "specialty_resistexplosion", "specialty_stun_resistance", "specialty_explosivedamage", "specialty_fastoffhand"];
	self.syn["perks"][1] = ["Fast Reload", "Quickdraw", "Quick Swap", "Lightweight", "Longer Sprint", "Marathon", "Shoot while Sprinting", "Reload while Sprinting", "Fast Mantle", "Fast Climb", "No Fall Damage", "Steady Aim", "Bullet Penetration", "Bullet Damage", "Rate of Fire", "Reduced Sway", "Hold Breath", "Quieter Steps", "Cold Blooded", "Blind Eye", "Faster Healing", "Scavenger", "Explosive Resistance", "Stun Resistance", "Explosive Damage", "Fast Grenades"];

	// Camos

	self.syn["camos"][0] = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 14, 25, 23, 16, 19, 17, 106, 21];
	self.syn["camos"][1] = ["Frogskin", "Brownspot", "Heeres-Splittermuster 31", "Leibermuster", "Pea Pattern", "Oakleaf", "Palm tree", "Platanemuster", "Ambush", "M1916", "Snow", "Cheetah", "Bronze", "Copper", "Gold", "Diamond", "Gold Leopard", "Gold Cheetah", "Chrome"];
	self.syn["camos"][2] = [64, 67, 71, 68, 70, 79, 78, 94, 93, 75, 84, 83, 26, 81, 45, 80, 82, 88, 42, 43, 76, 85, 54, 27, 109, 39, 142, 143, 145, 146, 160, 96, 148, 150, 152, 133, 147, 86, 44, 162, 163, 164, 165, 167];
	self.syn["camos"][3] = ["Olive Drab", "Canary", "Sunset", "Candy Apple", "Pitch", "Tattoo", "Victory", "Stone Leopard", "Woodland Stripes", "Brutal Tiger", "Wood Paneled", "Turqoise", "Rattlesnake", "Jade", "Carbon Stripes", "Amethyst", "Lapis Lazuli", "Purple Passion", "Parachute", "Clouds", "Metalflage", "Disco", "Noir Black", "Mother of Pearl", "Racer", "Speckled", "Vinyl", "Hypnotist", "Cherry Pie", "Summer Dreaming", "Treegate", "Electric Blue", "Bunker", "Atomic", "Power Surge", "Amphibious", "Gilded Dragon", "Bubble Wrap", "Gore", "Skullz", "Jeepers Peepers", "Mischief", "Bat Outta Hell", "Evil Grin"];
	self.syn["camos"][4] = [34, 37, 47, 48, 49, 73, 87, 101, 97, 138, 137, 139, 130, 129, 131, 136, 105];
	self.syn["camos"][5] = ["Geistkraft", "Bomb Voyage", "Schwein Gehabt", "Verrotteter Rabe", "Gruner Knoten", "Thule's Errand", "Durst", "Nebel Rollt Hinein", "Unheimlich", "Fleishpastete", "Feuerwerk", "Kitschig", "Uber Sturm", "Fehlleitung", "Basalt und Batterie", "Kaltblutig", "Lahmen"];
	self.syn["camos"][6] = [38, 95, 72, 122, 118, 111, 120, 112, 125, 114, 124, 115, 121, 116, 119, 113, 123, 117, 134, 144, 158, 157, 156, 155, 154, 153, 149, 161, 159];
	self.syn["camos"][7] = ["Pot of Gold", "Blind Luck", "C.O.D.E. Fear Not", "Echo Fox", "Epsilon", "eUnited", "Evil Geniuses", "FaZe", "Luminosity Gaming", "Mindfreak", "OpTic Gaming", "Red Reserve", "Rise Nation", "Splyce", "Team EnVyUs", "Team Kaliber", "UNILAD", "Vitality", "World League", "Beachside", "Bengal Beige", "Dangerous Sterling", "Reptilian Oak", "Icy Veins", "Molten Magma", "Royalty Tiger", "Redacted", "Devil's Candy", "Blood Tiger"];
	self.syn["camos"][8] = [77, 50, 126, 128, 141, 151, 166, 140, 132, 22, 28, 135, 98, 99, 100, 35, 102, 103, 104];
	self.syn["camos"][9] = ["Ruby", "Rotten", "Stitches", "Teeth", "Watermelon", "Retrofuture", "Trick or Treat", "Missing Texture", "Coffee", "Chrome Tiger", "Pack-a-Punch 1", "Pack-a-Punch 4", "Amp 3", "Amp 4", "Amp 5", "Raven", "Madmin", "Camo 1", "Frontline"];
}

create_menu() {
	self freezeControls(false);

	self thread input_manager();

	self.menu["border"] = self create_shader("white", "left", "middle", ((self.x_offset + 320) - 1), (self.y_offset - 1), 226, 122, self.color_theme, 1, 1);
	self.menu["background"] = self create_shader("white", "left", "middle", (self.x_offset + 320), self.y_offset, 224, 121, (0.075, 0.075, 0.075), 1, 2);
	self.menu["foreground"] = self create_shader("white", "left", "middle", (self.x_offset + 320), (self.y_offset + 15), 224, 106, (0.1, 0.1, 0.1), 1, 3);
	self.menu["separator_1"] = self create_shader("white", "left", "middle", ((self.x_offset + 320) + 5), (self.y_offset + 7.5), 42, 1, self.color_theme, 1, 10);
	self.menu["separator_2"] = self create_shader("white", "right", "middle", (self.x_offset + 540), (self.y_offset + 7.5), 42, 1, self.color_theme, 1, 10);
	self.menu["cursor"] = self create_shader("white", "left", "middle", (self.x_offset + 320), 215, 224, 16, (0.15, 0.15, 0.15), 0, 4);

	self.menu["title"] = self create_text("Title", self.font, self.font_scale, "TOP_LEFT", "TOPCENTER", (self.x_offset + 94.5), (self.y_offset + 3), (1, 1, 1), 1, 10);
	self.menu["description"] = self create_text("Description", self.font, self.font_scale, "TOP_LEFT", "TOPCENTER", (self.x_offset + 5), (self.y_offset + (self.option_limit * 17.5)), (0.75, 0.75, 0.75), 0, 10);
	self.menu["slider_text"] = self create_text("", self.font, self.font_scale, "TOP_LEFT", "TOPCENTER", (self.x_offset + 132.5), (self.y_offset + 19), (0.75, 0.75, 0.75), 0, 10);
	self.menu["slider"] = self create_shader("white", "left", "middle", (self.x_offset + 320), (self.y_offset + 15), 224, 16, (0.25, 0.25, 0.25), 0, 5);

	for(i = 1; i <= self.option_limit; i++) {
		self.menu["toggle_" + i] = self create_shader("white", "right", "middle", ((self.x_offset + 320) - 4), ((self.y_offset + 4) + (i * 15)), 8, 8, (0.25, 0.25, 0.25), 0, 9);
		self.menu["option_" + i] = self create_text("", self.font, self.font_scale, "TOP_LEFT", "TOPCENTER", (self.x_offset + 5), ((self.y_offset + 4) + (i * 15)), (0.75, 0.75, 0.75), 1, 10);
		self.menu["submenu_icon_" + i] = self create_text(">", self.font, self.font_scale, "TOP_LEFT", "TOPCENTER", (self.x_offset + 215), ((self.y_offset + 1) + (i * 15)), (0.75, 0.75, 0.75), 0, 10);
	}

	self.hud_created = true;

	self.menu["title"] set_text("Controls");
	self.menu["option_1"] set_text("Open: ^3[{+speed_throw}] ^7and ^3[{+melee}]");
	self.menu["option_2"] set_text("Scroll: ^3[{+speed_throw}] ^7and ^3[{+attack}]");
	self.menu["option_3"] set_text("Select: ^3[{+activate}] ^7Back: ^3[{+melee}]");
	self.menu["option_4"] set_text("Sliders: ^3[{+smoke}] ^7and ^3[{+frag}]");
	self.menu["option_5"].alpha = 0;
	self.menu["option_6"].alpha = 0;
	self.menu["option_7"].alpha = 0;

	self.menu["border"] set_shader("white", self.menu["border"].width, 78);
	self.menu["background"] set_shader("white", self.menu["background"].width, 76);
	self.menu["foreground"] set_shader("white", self.menu["foreground"].width, 61);

	update_element_positions();

	self.controls_menu_open = true;

	wait 8;

	if(self.controls_menu_open) {
		close_controls_menu();
	}
}

initialize_menu() {
	level endon("game_ended");
	self endon("disconnect");

	for(;;) {
		if(isAlive(self)) {
			if(!self.hud_created && self.access != "None") {
				self create_menu();
			}
		} else if(self.in_menu) {
			self close_menu();
		}

		wait 0.25;
	}
}

input_manager() {
	level endon("game_ended");
	self endon("disconnect");
	self endon("menu_access_removed");

	while(self.access != "None") {
		if(!self.in_menu) {
			if(self adsButtonPressed() && self meleeButtonPressed()) {
				if(self.controls_menu_open) {
					close_controls_menu();
				}


				open_menu();

				while(self adsButtonPressed() && self meleeButtonPressed()) {
					wait 0.2;
				}
			}
		} else {
			if(self meleeButtonPressed()) {
				self.saved_index[self.current_menu] = self.cursor_index;
				self.saved_offset[self.current_menu] = self.scrolling_offset;
				self.saved_trigger[self.current_menu] = self.previous_trigger;


				if(isDefined(self.previous[(self.previous.size - 1)])) {
					self new_menu();
				} else {
					self close_menu();
				}

				while(self meleeButtonPressed()) {
					wait 0.2;
				}
			} else if(self adsButtonPressed() && !self attackButtonPressed() || self attackButtonPressed() && !self adsButtonPressed()) {

				self menu_option();

				scroll_cursor(set_variable(self attackButtonPressed(), "down", "up"));

				wait (0.2);
			} else if(self fragButtonPressed() && !self secondaryOffhandButtonPressed() || !self fragButtonPressed() && self secondaryOffhandButtonPressed()) {

				if(isDefined(self.structure[self.cursor_index].array) || isDefined(self.structure[self.cursor_index].increment)) {
					scroll_slider(set_variable(self secondaryOffhandButtonPressed(), "left", "right"));
				}

				wait (0.2);
			} else if(self useButtonPressed()) {
				self.saved_index[self.current_menu] = self.cursor_index;
				self.saved_offset[self.current_menu] = self.scrolling_offset;
				self.saved_trigger[self.current_menu] = self.previous_trigger;


				if(self.structure[self.cursor_index].command == ::new_menu) {
					self.previous_option = self.structure[self.cursor_index].text;
				}

				if(isDefined(self.structure[self.cursor_index].array) || isDefined(self.structure[self.cursor_index].increment)) {
					if(isDefined(self.structure[self.cursor_index].array)) {
						if(!isDefined(self.structure[self.cursor_index].use_array_index)) {
							cursor_selected = self.structure[self.cursor_index].array[self.slider[(self.current_menu + "_" + self.cursor_index)]];
						} else {
							cursor_selected = self.slider[(self.current_menu + "_" + (self.cursor_index))];
						}
					} else {
						cursor_selected = self.slider[(self.current_menu + "_" + (self.cursor_index))];
					}
					self thread execute_function(self.structure[self.cursor_index].command, cursor_selected, self.structure[self.cursor_index].parameter_1, self.structure[self.cursor_index].parameter_2, self.structure[self.cursor_index].parameter_3);
				} else if(isDefined(self.structure[self.cursor_index]) && isDefined(self.structure[self.cursor_index].command)) {
					self thread execute_function(self.structure[self.cursor_index].command, self.structure[self.cursor_index].parameter_1, self.structure[self.cursor_index].parameter_2, self.structure[self.cursor_index].parameter_3);
				}

				self menu_option();
				set_options();

				while(self useButtonPressed()) {
					wait 0.2;
				}
			}
		}
		wait 0.05;
	}
}

// Hud Functions

open_menu() {
	self.in_menu = true;

	set_menu_visibility(1);

	self menu_option();
	scroll_cursor();
	set_options();
}

close_menu() {
	set_menu_visibility(0);

	self.in_menu = false;
}

close_controls_menu() {
	set_menu_visibility(0);

	self.menu["border"] set_shader("white", self.menu["border"].width, 123);
	self.menu["background"] set_shader("white", self.menu["background"].width, 121);
	self.menu["foreground"] set_shader("white", self.menu["foreground"].width, 106);

	self.controls_menu_open = false;

	self.menu["title"] set_text("");
	self.menu["option_1"] set_text("");
	self.menu["option_2"] set_text("");
	self.menu["option_3"] set_text("");
	self.menu["option_4"] set_text("");

	self.in_menu = false;
}

set_menu_visibility(opacity) {
	if(opacity == 0) {
		self.menu["border"].alpha = opacity;
		self.menu["description"].alpha = opacity;
		self.menu["slider"].alpha = opacity;
		for(i = 1; i <= self.option_limit; i++) {
			self.menu["toggle_" + i].alpha = opacity;
			self.menu["submenu_icon_" + i].alpha = opacity;
		}
	}

	self.menu["title"].alpha = opacity;
	self.menu["separator_1"].alpha = opacity;
	self.menu["separator_2"].alpha = opacity;
	self.menu["slider_text"].alpha = opacity;

	for(i = 1; i <= self.option_limit; i++) {
		self.menu["option_" + i].alpha = opacity;
	}

	wait 0.05;

	self.menu["background"].alpha = opacity;
	self.menu["foreground"].alpha = opacity;
	self.menu["cursor"].alpha = opacity;

	if(opacity == 1) {
		self.menu["border"].alpha = opacity;
	}
}

create_text(text, font, font_scale, align_x, align_y, x_offset, y_offset, color, alpha, z_index, hide_when_in_menu) {
	textElement = self maps\mp\gametypes\_hud_util::createFontString(font, font_scale);
	textElement maps\mp\gametypes\_hud_util::setPoint(align_x, align_y, x_offset, y_offset);

	textElement.alpha = alpha;
	textElement.sort = z_index;
	textElement.anchor = self;
	textElement.archived = self auto_archive();

	if(isDefined(hide_when_in_menu)) {
		textElement.hideWhenInMenu = hide_when_in_menu;
	} else {
		textElement.hideWhenInMenu = true;
	}

	if(isDefined(color)) {
		if(!isString(color)) {
			textElement.color = color;
		} else if(color == "rainbow") {
			textElement.color = level.rainbow_color;
			textElement thread start_rainbow();
		}
	} else {
		textElement.color = (0, 1, 1);
	}

	if(isDefined(text)) {
		if(isNumber(text)) {
			textElement setValue(text);
		} else {
			textElement set_text(text);
		}
	}

	self.element_result++;
	return textElement;
}

set_text(text) {
	if(!isDefined(self) || !isDefined(text)) {
		return;
	}

	self.text = text;
	self setText(text);
}

create_shader(shader, align_x, align_y, x_offset, y_offset, width, height, color, alpha, z_index, hide_when_in_menu) {
	shaderElement = newClientHudElem(self);
	shaderElement.elemType = "icon";
	shaderElement.children = [];
	shaderElement.alpha = alpha;
	shaderElement.sort = z_index;
	shaderElement.anchor = self;
	shaderElement.archived = self auto_archive();

	shaderElement.alignx = "left";
	shaderElement.aligny = "top";
	shaderElement.xoffset = x_offset;
	shaderElement.yoffset = y_offset;

	shaderElement.hideWhenInMenu = false;

	if(isDefined(hide_when_in_menu)) {
		shaderElement.hideWhenInMenu = hide_when_in_menu;
	} else {
		shaderElement.hideWhenInMenu = true;
	}

	if(isDefined(color)) {
		if(!isString(color)) {
			shaderElement.color = color;
		} else if(color == "rainbow") {
			shaderElement.color = level.rainbow_color;
			shaderElement thread start_rainbow();
		}
	} else {
		shaderElement.color = (0, 1, 1);
	}

	shaderElement set_shader(shader, width, height);

	self.element_result++;
	return shaderElement;
}

set_shader(shader, width, height) {
	if(!isDefined(self)) {
		return;
	}

	if(!isDefined(shader)) {
		if(!isDefined(self.shader)) {
			return;
		}

		shader = self.shader;
	}

	if(!isDefined(width)) {
		if(!isDefined(self.width)) {
			return;
		}

		width = self.width;
	}

	if(!isDefined(height)) {
		if(!isDefined(self.height)) {
			return;
		}

		height = self.height;
	}

	self.shader = shader;
	self.width = width;
	self.height = height;
	self setShader(shader, width, height);
}

auto_archive() {
	if(!isDefined(self.element_result)) {
		self.element_result = 0;
	}

	if(!isAlive(self) || self.element_result > 22) {
		return true;
	}

	return false;
}

update_element_positions() {
	self.menu["border"].x = ((self.x_offset + 320) - 1);
	self.menu["border"].y = (self.y_offset - 1);

	self.menu["background"].x = (self.x_offset + 320);
	self.menu["background"].y = self.y_offset;

	self.menu["foreground"].x = (self.x_offset + 320);
	self.menu["foreground"].y = (self.y_offset + 15);

	self.menu["separator_1"].x = ((self.x_offset + 320) + 5);
	self.menu["separator_1"].y = (self.y_offset + 7.5);

	self.menu["separator_2"].x = ((self.x_offset + 320) + 177.5);
	self.menu["separator_2"].y = (self.y_offset + 7.5);

	self.menu["cursor"].x = (self.x_offset + 320);

	self.menu["description"].y = (self.y_offset + (self.option_limit * 17.5));

	self.menu["slider_text"].x = (self.x_offset + 132.5);
	self.menu["slider_text"].y = ((self.y_offset + 4) + (((self.cursor_index + 1) - self.scrolling_offset) * 15));

	self.menu["slider"].x = (self.x_offset + 320);
	self.menu["slider"].y = (self.y_offset + (((self.cursor_index + 1) - self.scrolling_offset) * 15));

	for(i = 1; i <= self.option_limit; i++) {
		self.menu["toggle_" + i].x = ((self.x_offset + 320) + 3);
		self.menu["toggle_" + i].y = ((self.y_offset + 4) + (i * 15));

		self.menu["option_" + i].y = ((self.y_offset + 4) + (i * 15));

		self.menu["submenu_icon_" + i].x = (self.x_offset + 215);
		self.menu["submenu_icon_" + i].y = ((self.y_offset + 3) + (i * 15));
	}
}

// Colors

create_rainbow_color() {
	x = 0; y = 0;
	r = 0; g = 0; b = 0;
	level.rainbow_color = (0, 0, 0);

	level endon("game_ended");

	while(true) {
		if(y >= 0 && y < 258) {
			r = 255;
			g = 0;
			b = x;
		} else if(y >= 258 && y < 516) {
			r = 255 - x;
			g = 0;
			b = 255;
		} else if(y >= 516 && y < 774) {
			r = 0;
			g = x;
			b = 255;
		} else if(y >= 774 && y < 1032) {
			r = 0;
			g = 255;
			b = 255 - x;
		} else if(y >= 1032 && y < 1290) {
			r = x;
			g = 255;
			b = 0;
		} else if(y >= 1290 && y < 1545) {
			r = 255;
			g = 255 - x;
			b = 0;
		}

		x += 3;
		if(x > 255) {
			x = 0;
		}

		y += 3;
		if(y > 1545) {
			y = 0;
		}

		level.rainbow_color = (r/255, g/255, b/255);
		wait 0.05;
	}
}

start_rainbow() {
	level endon("game_ended");
	self endon("stop_rainbow");
	self.rainbow_enabled = true;

	while(isDefined(self) && self.rainbow_enabled) {
		self fadeOverTime(.05);
		self.color = level.rainbow_color;
		wait 0.05;
	}
}

// Misc Functions

return_toggle(variable) {
	return isDefined(variable) && variable;
}

set_variable(check, option_1, option_2) {
	if(check) {
		return option_1;
	} else {
		return option_2;
	}
}

in_array(array, item) {
	if(!isDefined(array) || !isArray(array)) {
		return;
	}

	for(a = 0; a < array.size; a++) {
		if(array[a] == item) {
			return true;
		}
	}

	return false;
}

remove_from_array(array, object) {
	if(!isDefined(array) || !isDefined(object)) {
	  return;
	}
	new_array = [];
	foreach(item in array) {
	  if(item != object) {
	    new_array[new_array.size] = item;
	  }
	}
	return new_array;
}

player_damage_callback(inflictor, attacker, damage, flags, death_reason, weapon, point, direction, hit_location, time_offset) {
	self endon("disconnect");

	if((isDefined(self.god_mode) && self.god_mode) || (isDefined(self.temp_god_mode) && self.temp_god_mode)) {
		return;
	}

	[[level.originalCallbackPlayerDamage]](inflictor, attacker, damage, flags, death_reason, weapon, point, direction, hit_location, time_offset);
}

vector_scale(vec, scale) {
	vec = (vec[0] * scale, vec[1] * scale, vec[2] * scale);
	return vec;
}

get_bullet_trace_position() {
	start = self getEye();
	end = vector_scale(anglesToForward(self getPlayerAngles()), 9999);

	return bulletTrace(start, start + end, false, self)["position"];
}

load_weapons(weapon_category) {
	for(i = 0; i < self.syn["weapons"][weapon_category][0].size; i++) {
		self add_option(self.syn["weapons"][weapon_category][1][i], undefined, ::give_weapon, self.syn["weapons"][weapon_category][0][i]);
	}
}

// Custom Structure

execute_function(command, parameter_1, parameter_2, parameter_3, parameter_4) {
	self endon("disconnect");

	if(!isDefined(command)) {
		return;
	}

	if(isDefined(parameter_4)) {
		return self thread[[command]](parameter_1, parameter_2, parameter_3, parameter_4);
	}

	if(isDefined(parameter_3)) {
		return self thread[[command]](parameter_1, parameter_2, parameter_3);
	}

	if(isDefined(parameter_2)) {
		return self thread[[command]](parameter_1, parameter_2);
	}

	if(isDefined(parameter_1)) {
		return self thread[[command]](parameter_1);
	}

	self thread[[command]]();
}

add_option(text, description, command, parameter_1, parameter_2, parameter_3) {
	option = spawnStruct();
	option.text = text;
	if(isDefined(description)) {
		option.description = description;
	}
	if(!isDefined(command)) {
		option.command = ::empty_function;
	} else {
		option.command = command;
	}
	if(isDefined(parameter_1)) {
		option.parameter_1 = parameter_1;
	}
	if(isDefined(parameter_2)) {
		option.parameter_2 = parameter_2;
	}
	if(isDefined(parameter_3)) {
		option.parameter_3 = parameter_3;
	}

	self.structure[self.structure.size] = option;
}

add_toggle(text, description, command, variable, parameter_1, parameter_2) {
	option = spawnStruct();
	option.text = text;
	if(isDefined(description)) {
		option.description = description;
	}
	if(!isDefined(command)) {
		option.command = ::empty_function;
	} else {
		option.command = command;
	}
	option.toggle = isDefined(variable) && variable;
	if(isDefined(parameter_1)) {
		option.parameter_1 = parameter_1;
	}
	if(isDefined(parameter_2)) {
		option.parameter_2 = parameter_2;
	}

	self.structure[self.structure.size] = option;
}

add_array(text, description, command, array, show_options, use_array_index, parameter_1, parameter_2, parameter_3) {
	option = spawnStruct();
	option.text = text;
	if(isDefined(description)) {
		option.description = description;
	}
	if(!isDefined(command)) {
		option.command = ::empty_function;
	} else {
		option.command = command;
	}
	if(!isDefined(command)) {
		option.array = [];
	} else {
		option.array = array;
	}
	if(isDefined(show_options)) {
		option.show_options = show_options;
	} else {
		option.show_options = false;
	}
	if(isDefined(use_array_index)) {
		option.use_array_index = use_array_index;
	} else {
		option.use_array_index = undefined;
	}
	if(isDefined(parameter_1)) {
		option.parameter_1 = parameter_1;
	}
	if(isDefined(parameter_2)) {
		option.parameter_2 = parameter_2;
	}
	if(isDefined(parameter_3)) {
		option.parameter_3 = parameter_3;
	}

	self.structure[self.structure.size] = option;
}

add_increment(text, description, command, start, minimum, maximum, increment, parameter_1, parameter_2) {
	option = spawnStruct();
	option.text = text;
	if(isDefined(description)) {
		option.description = description;
	}
	if(!isDefined(command)) {
		option.command = ::empty_function;
	} else {
		option.command = command;
	}
	if(isNumber(start)) {
		option.start = start;
	} else {
		option.start = 0;
	}
	if(isNumber(minimum)) {
		option.minimum = minimum;
	} else {
		option.minimum = 0;
	}
	if(isNumber(maximum)) {
		option.maximum = maximum;
	} else {
		option.maximum = 10;
	}
	if(isNumber(increment)) {
		option.increment = increment;
	} else {
		option.increment = 1;
	}
	if(isDefined(parameter_1)) {
		option.parameter_1 = parameter_1;
	}
	if(isDefined(parameter_2)) {
		option.parameter_2 = parameter_2;
	}

	self.structure[self.structure.size] = option;
}

get_title_width(title) {
	letter_index = [" ", "A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", "M", "N", "O", "P", "Q", "R", "S", "T", "U", "V", "W", "X", "Y", "Z"];
	letter_width = [5, 12, 11, 11, 10, 10, 10, 11, 11, 5, 10, 10, 9, 12, 11, 11, 10, 12, 10, 19, 11, 10, 11, 14, 10, 11, 10];
	title_width = 0;

	for(i = 1; i < title.size; i++) {
		for(x = 1; x < letter_index.size; x++) {
			if(tolower(title[i]) == tolower(letter_index[x])) {
				title_width = int(title_width) + int(letter_width[x]);
			}
		}
	}

	return title_width;
}

set_title(title) {
	self.menu["title"] set_text(title);

	title_width = get_title_width(title);

	self.menu["title"].x = (self.x_offset + ceil((((-0.0000124 * title_width + 0.003832) * title_width - 0.52) * title_width + 115.258) * 10) / 10);
	self.menu["title"].y = (self.y_offset + 3);
}

new_menu(menu) {
	if(!isDefined(menu)) {
		menu = self.previous[(self.previous.size - 1)];
		self.previous[(self.previous.size - 1)] = undefined;
	} else {
		self.previous[self.previous.size] = self.current_menu;
	}

	if(!isDefined(self.slider[(menu + "_" + (self.cursor_index))])) {
		self.slider[(menu + "_" + (self.cursor_index))] = 0;
	}

	self.current_menu = set_variable(isDefined(menu), menu, "Synergy");

	if(isDefined(self.saved_index[self.current_menu])) {
		self.cursor_index = self.saved_index[self.current_menu];
		self.scrolling_offset = self.saved_offset[self.current_menu];
		self.previous_trigger = self.saved_trigger[self.current_menu];
		self.loaded_offset = true;
	} else {
		self.cursor_index = 0;
		self.scrolling_offset = 0;
		self.previous_trigger = 0;
	}

	self menu_option();
	scroll_cursor();
}

empty_function() {}

empty_option() {
	option = ["Nothing To See Here!", "Quiet Here, Isn't It?", "Oops, Nothing Here Yet!", "Bit Empty, Don't You Think?"];
	return option[randomInt(option.size)];
}

scroll_cursor(direction) {
	maximum = self.structure.size - 1;
	fake_scroll = false;

	if(maximum < 0) {
		maximum = 0;
	}

	if(isDefined(direction)) {
		if(direction == "down") {
			self.cursor_index++;
			if(self.cursor_index > maximum) {
				self.cursor_index = 0;
				self.scrolling_offset = 0;
			}
		} else if(direction == "up") {
			self.cursor_index--;
			if(self.cursor_index < 0) {
				self.cursor_index = maximum;
				if(((self.cursor_index) + int((self.option_limit / 2))) >= (self.structure.size - 2)) {
					self.scrolling_offset = (self.structure.size - self.option_limit);
				}
			}
		}
	} else {
		while(self.cursor_index > maximum) {
			self.cursor_index--;
		}
		self.menu["cursor"].y = int(self.y_offset + (((self.cursor_index + 1) - self.scrolling_offset) * 15));
	}

	self.previous_scrolling_offset = self.scrolling_offset;

	if(!self.loaded_offset) {
		if(self.cursor_index >= int(self.option_limit / 2) && self.structure.size > self.option_limit) {
			if((self.cursor_index + int(self.option_limit / 2)) >= (self.structure.size - 2)) {
				self.scrolling_offset = (self.structure.size - self.option_limit);
				if(self.previous_trigger == 2) {
					self.scrolling_offset--;
				}
				if(self.previous_scrolling_offset != self.scrolling_offset && self.previous_trigger != 1) {
					fake_scroll = true;
					self.previous_trigger = 1;
				}
			} else {
				self.scrolling_offset = (self.cursor_index - int(self.option_limit / 2));
				self.previous_trigger = 2;
			}
		} else {
			self.scrolling_offset = 0;
			self.previous_trigger = 0;
		}
	}

	if(self.scrolling_offset < 0) {
		self.scrolling_offset = 0;
	}

	if(!fake_scroll) {
		self.menu["cursor"].y = int(self.y_offset + (((self.cursor_index + 1) - self.scrolling_offset) * 15));
	}

	if(isDefined(self.structure[self.cursor_index]) && isDefined(self.structure[self.cursor_index].description)) {
		self.menu["description"] set_text(self.structure[self.cursor_index].description);
		self.description_height = 15;

		self.menu["description"].x = (self.x_offset + 5);
		self.menu["description"].alpha = 1;
	} else {
		self.menu["description"] set_text("");
		self.menu["description"].alpha = 0;
		self.description_height = 0;
	}

	self.loaded_offset = false;
	set_options();
}

scroll_slider(direction) {
	current_slider_index = self.slider[(self.current_menu + "_" + (self.cursor_index))];
	if(isDefined(direction)) {
		if(isDefined(self.structure[self.cursor_index].array)) {
			if(direction == "left") {
				current_slider_index--;
				if(current_slider_index < 0) {
					current_slider_index = (self.structure[self.cursor_index].array.size - 1);
				}
			} else if(direction == "right") {
				current_slider_index++;
				if(current_slider_index > (self.structure[self.cursor_index].array.size - 1)) {
					current_slider_index = 0;
				}
			}
		} else {
			if(direction == "left") {
				current_slider_index -= self.structure[self.cursor_index].increment;
				if(current_slider_index < self.structure[self.cursor_index].minimum) {
					current_slider_index = self.structure[self.cursor_index].maximum;
				}
			} else if(direction == "right") {
				current_slider_index += self.structure[self.cursor_index].increment;
				if(current_slider_index > self.structure[self.cursor_index].maximum) {
					current_slider_index = self.structure[self.cursor_index].minimum;
				}
			}
		}
	}
	self.slider[(self.current_menu + "_" + (self.cursor_index))] = current_slider_index;
	set_options();
}

set_options() {
	if(isDefined(self.equip_attachment_in_progress)) {
		while(self.equip_attachment_in_progress) {
			wait 0.05;
		}
	}

	self.menu["slider_text"] set_text("");
	self.menu["slider"].alpha = 0;

	for(i = 1; i <= self.option_limit; i++) {
		self.menu["toggle_" + i].alpha = 0;
		self.menu["submenu_icon_" + i].alpha = 0;

		self.menu["option_" + i] set_text("");
	}

	update_element_positions();

	if(isDefined(self.structure)) {
		if(self.structure.size == 0) {
			self add_option(empty_option());
		}

		self.maximum = int(min(self.structure.size, self.option_limit));

		if(self.structure.size <= self.option_limit) {
			self.scrolling_offset = 0;
		}

		for(i = 1; i <= self.maximum; i++) {
			x = ((i - 1) + self.scrolling_offset);

			self.menu["option_" + i] set_text(self.structure[x].text);

			if(isDefined(self.structure[x].toggle)) {
				self.menu["option_" + i].x = (self.x_offset + 13.5);
				self.menu["option_" + i].alpha = 1;
				self.menu["toggle_" + i].alpha = 1;

				if(self.structure[x].toggle) {
					self.menu["toggle_" + i].color = (1, 1, 1);
				} else {
					self.menu["toggle_" + i].color = (0.25, 0.25, 0.25);
				}
			} else {
				self.menu["option_" + i].x = (self.x_offset + 5);
				self.menu["toggle_" + i].alpha = 0;
			}

			if(isDefined(self.structure[x].array) && (self.cursor_index) == x) {
				if(!isDefined(self.slider[(self.current_menu + "_" + x)])) {
					self.slider[(self.current_menu + "_" + x)] = 0;
				}

				if(self.slider[(self.current_menu + "_" + x)] > (self.structure[x].array.size - 1) || self.slider[(self.current_menu + "_" + x)] < 0) {
					self.slider[(self.current_menu + "_" + x)] = set_variable(self.slider[(self.current_menu + "_" + x)] > (self.structure[x].array.size - 1), 0, (self.structure[x].array.size - 1));
				}

				if(self.structure[x].show_options) {
					slider_text = self.structure[x].array[self.slider[(self.current_menu + "_" + x)]] + " [" + (self.slider[(self.current_menu + "_" + x)] + 1) + "/" + self.structure[x].array.size + "]";
				} else {
					slider_text = self.structure[x].array[self.slider[(self.current_menu + "_" + x)]];
				}

				self.menu["slider_text"] set_text(slider_text);
			} else if(isDefined(self.structure[x].increment) && (self.cursor_index) == x) {
				if(!isDefined(self.slider[(self.current_menu + "_" + x)])) {
					self.slider[(self.current_menu + "_" + x)] = 0;
				}
				value = abs((self.structure[x].minimum - self.structure[x].maximum)) / 224;
				width = ceil((self.slider[(self.current_menu + "_" + x)] - self.structure[x].minimum) / value);

				if(width >= 0) {
					self.menu["slider"] set_shader("white", int(width), 16);
				} else {
					self.menu["slider"] set_shader("white", 0, 16);
					self.menu["slider"].alpha = 0;
				}

				if(!isDefined(self.slider[(self.current_menu + "_" + x)]) || self.slider[(self.current_menu + "_" + x)] < self.structure[x].minimum) {
					self.slider[(self.current_menu + "_" + x)] = self.structure[x].start;
				}

				slider_value = self.slider[(self.current_menu + "_" + x)];
				self.menu["slider_text"] set_text("" + slider_value);
				self.menu["slider"].alpha = 1;
			}

			if(isDefined(self.structure[x].command) && self.structure[x].command == ::new_menu) {
				self.menu["submenu_icon_" + i].alpha = 1;
			}

			if(!isDefined(self.structure[x].command)) {
				self.menu["option_" + i].color = (0.75, 0.75, 0.75);
			} else {
				if((self.cursor_index) == x) {
					self.menu["option_" + i].color = (0.75, 0.75, 0.75);
					self.menu["submenu_icon_" + i].color = (0.75, 0.75, 0.75);
				} else {
					self.menu["option_" + i].color = (0.5, 0.5, 0.5);
					self.menu["submenu_icon_" + i].color = (0.5, 0.5, 0.5);
				}
			}
		}
	}

	menu_height = int(18 + (self.maximum * 15));

	self.menu["description"].y = int((self.y_offset + 4) + ((self.maximum + 1) * 15));

	self.menu["border"] set_shader("white", self.menu["border"].width, int(menu_height + self.description_height));
	self.menu["background"] set_shader("white", self.menu["background"].width, int((menu_height - 2) + self.description_height));
	self.menu["foreground"] set_shader("white", self.menu["foreground"].width, int(menu_height - 17));
}

// Menu Options

menu_option() {
	self.structure = [];
	menu = self.current_menu;
	switch(menu) {
		case "Synergy":
			self set_title(menu);

			if(self.access != "Host") {
				self add_option("Basic Options", undefined, ::new_menu, "Basic Options");
				self add_option("Fun Options", undefined, ::new_menu, "Fun Options");
				self add_option("Weapon Options", undefined, ::new_menu, "Weapon Options");
				self add_option("Unlocks", undefined, ::new_menu, "Unlocks");
				self add_option("Menu Options", undefined, ::new_menu, "Menu Options");
				self add_option("Host Info", undefined, ::new_menu, "Host Info");

				break;
			}

			self add_option("Basic Options", undefined, ::new_menu, "Basic Options");
			self add_option("Fun Options", undefined, ::new_menu, "Fun Options");
			self add_option("Aimbot Options", undefined, ::new_menu, "Aimbot Options");
			self add_option("ESP Options", undefined, ::new_menu, "ESP Options");
			self add_option("Weapon Options", undefined, ::new_menu, "Weapon Options");
			self add_option("Unlocks", undefined, ::new_menu, "Unlocks");
			self add_option("Bot Options", undefined, ::new_menu, "Bot Options");
			self add_option("Match Options", undefined, ::new_menu, "Match Options");
			self add_option("Menu Options", undefined, ::new_menu, "Menu Options");
			self add_option("Host Info", undefined, ::new_menu, "Host Info");
			self add_option("All Players", undefined, ::new_menu, "All Players");

			break;
		case "Basic Options":
			self set_title(menu);

			self add_toggle("God Mode", "Makes you Invincible", ::god_mode, self.god_mode);
			self add_toggle("Frag No Clip", "Fly through the Map using (^3[{+frag}]^7)", ::frag_no_clip, self.frag_no_clip);
			self add_toggle("Infinite Ammo", undefined, ::infinite_ammo, self.infinite_ammo);
			self add_toggle("No Recoil", undefined, ::no_recoil, self.no_recoil);
			self add_toggle("Invisible", "Other Players can't See You", ::invisible, self.invisible);
			self add_option("Give All Perks", undefined, ::give_all_perks);
			self add_option("Take All Perks", undefined, ::take_all_perks);
			self add_option("Give Perks", undefined, ::new_menu, "Give Perks");
			self add_option("Take Perks", undefined, ::new_menu, "Take Perks");

			break;
		case "Fun Options":
			self set_title(menu);

			if(self.access == "Host") {
				self add_toggle("Third Person", undefined, ::third_person, self.third_person);
			}
			self add_toggle("Super Jump", undefined, ::super_jump, self.super_jump);
			self add_array("Set Speed", undefined, ::set_speed, ["Normal", "Fast", "Faster", "Fastest"], true, true);
			if(self.access == "Host") {
				self add_array("Set Timescale", "Speed of the Whole Match", ::set_timescale, ["Normal", "Half", "Quarter", "Double"], true, true);
			}
			self add_option("Teleport to Crosshair", undefined, ::teleport_to_crosshair, self);
			self add_option("Visions", undefined, ::new_menu, "Visions");

			break;
		case "Aimbot Options":
			self set_title(menu);

			self add_toggle("Aimbot", "Aims at the Closest Enemy to your Crosshair", ::aimbot, self.aimbot);
			self add_toggle("Only while Aiming", undefined, ::flip_setting, self.aim_only_ads, "aim_only_ads");
			self add_toggle("Aim through Walls", undefined, ::flip_setting, self.aim_walls, "aim_walls");
			self add_toggle("Aim at Chest", undefined, ::flip_setting, self.aim_chest, "aim_chest");
			self add_toggle("Aim All Around", "Also Aims at Enemies Behind You", ::flip_setting, self.aim_around, "aim_around");
			self add_toggle("Silent Bullets", "Shots Hit an Enemy without Aiming", ::silent_bullets, self.silent_bullets);
			self add_toggle("Target Everyone", "Turn On for Free-for-All", ::flip_setting, self.target_everyone, "target_everyone");

			break;
		case "ESP Options":
			self set_title(menu);

			self add_array("Enemy Outline Color", undefined, ::set_outline_color, ["None", "White", "Red", "Green"], true);
			self add_toggle("Outline Behind Walls", undefined, ::flip_setting, self.outline_walls, "outline_walls");
			self add_toggle("Target Everyone", "Turn On for Free-for-All", ::flip_setting, self.target_everyone, "target_everyone");

			break;
		case "Weapon Options":
			self set_title(menu);

			self add_option("Give Weapons", undefined, ::new_menu, "Give Weapons");
			self add_option("Give Weapon Variant", undefined, ::new_menu, "Give Weapon Variant");
			self add_option("Equip Camo", undefined, ::new_menu, "Equip Camo");
			self add_option("Magic Bullets", undefined, ::new_menu, "Magic Bullets");
			self add_option("Take Current Weapon", undefined, ::take_weapon);
			self add_option("Drop Current Weapon", undefined, ::drop_weapon);

			break;
		case "Unlocks":
			self set_title(menu);

			self add_option("Unlock All", "All Perks and Infinite Ammo, This Match Only", ::unlock_all_match);
			self add_increment("Set Rank", "Shown This Match Only", ::set_match_rank, 1, 1, 55, 1);
			self add_increment("Set Prestige", "Shown This Match Only", ::set_match_prestige, 0, 0, 10, 1);
			self add_increment("Add Score", "Your Score in This Match", ::add_match_score, 100, 100, 10000, 100);
			self add_option("All Weapons", undefined, ::new_menu, "Give Weapons");
			self add_option("All Weapon Variants", undefined, ::new_menu, "Give Weapon Variant");
			self add_option("All Camos", undefined, ::new_menu, "Equip Camo");
			self add_option("All Perks", undefined, ::new_menu, "Give Perks");

			break;
		case "Bot Options":
			self set_title(menu);

			self add_array("Set Difficulty", undefined, ::set_difficulty, ["recruit", "regular", "hardened", "veteran"], true);
			self add_toggle("Freeze Bots", undefined, ::freeze_bots, self.freeze_bots);
			self add_option("Kill All Enemies", undefined, ::kill_enemies);
			self add_option("Teleport Enemies to Crosshair", undefined, ::teleport_enemies);
			self add_option("Kick Random Bot", undefined, ::kick_random_bot);

			break;
		case "Match Options":
			self set_title(menu);

			self add_option("Restart Match", undefined, ::restart_match);
			self add_option("End Match", "Goes Back to the Lobby", ::end_match);

			break;
		case "Menu Options":
			self set_title(menu);

			self add_increment("Move Menu X", "Move the Menu around Horizontally", ::modify_menu_position, 0, -600, 600, 5, "x");
			self add_increment("Move Menu Y", "Move the Menu around Vertically", ::modify_menu_position, 0, -100, 100, 5, "y");

			self add_option("Rainbow Menu", "Set the Menu Outline Color to Cycling Rainbow", ::set_menu_rainbow);

			self add_increment("Red", "Set the Red Value for the Menu Outline Color", ::set_menu_color, 255, 1, 255, 1, "Red");
			self add_increment("Green", "Set the Green Value for the Menu Outline Color", ::set_menu_color, 255, 1, 255, 1, "Green");
			self add_increment("Blue", "Set the Blue Value for the Menu Outline Color", ::set_menu_color, 255, 1, 255, 1, "Blue");

			if(self.access == "Host") {
				self add_toggle("Hide UI", undefined, ::hide_ui, self.hide_ui);
			}
			if(self.access == "Host") {
				self add_toggle("Hide Weapon", undefined, ::hide_weapon, self.hide_weapon);
			}

			break;
		case "Host Info":
			self set_title(menu);

			host = get_host();

			if(self isHost()) {
				self add_option("You are the Host", "This Match Runs on Your Game");
			} else {
				self add_option("You are not the Host");
			}

			if(isDefined(host)) {
				self add_option("Host: " + host.name);
			if(self.access == "Host") {
					self add_option("Tell Everyone", "Shows the Host's Name to All Players", ::announce_host);
			}
			} else {
				self add_option("Host: None Found", "The Match may Run on a Server");
			}

			if(self.access == "Host") {
				self add_toggle("Show Host on Spawn", "Tells Players who the Host is when They Spawn", ::host_message, level.host_message);
			}

			break;
		case "All Players":
			self set_title(menu);

			foreach(player in level.players) {
				self add_option(player.name, set_variable(player isHost(), "Host", undefined), ::new_menu, "Player Option");
			}

			break;
		case "Player Option":
			self set_title(menu);

			target = undefined;
			foreach(player in level.players) {
				if(player.name == self.previous_option) {
					target = player;
					break;
				}
			}

			if(isDefined(target)) {
				self add_option("Print", "Print Player Name", ::print_player_name, target);

				self add_option("Kill", "Kill the Player", ::commit_suicide, target);
				self add_option("Teleport to Them", undefined, ::teleport_to, target);
				self add_option("Teleport to Crosshair", undefined, ::teleport_to_crosshair, target);

				if(!target isHost() && !isBot(target)) {
					self add_toggle("Guest Menu", "Lets this Player Use a Smaller Menu", ::guest_menu, target.access == "Guest", target);
				}

				if(!target isHost()) {
					self add_option("Kick", "Kick the Player from the Game", ::kick_player, target);
				}
			} else {
				self add_option("Player not found");
			}

			break;
		case "Visions":
			self set_title(menu);

			for(i = 0; i < self.syn["visions"][0].size; i++) {
				self add_option(self.syn["visions"][1][i], undefined, ::set_vision, self.syn["visions"][0][i]);
			}

			break;
		case "Give Perks":
			self set_title(menu);

			for(i = 0; i < self.syn["perks"][0].size; i++) {
				self add_option(self.syn["perks"][1][i], undefined, ::give_perk, self.syn["perks"][0][i]);
			}

			break;
		case "Take Perks":
			self set_title(menu);

			for(i = 0; i < self.syn["perks"][0].size; i++) {
				self add_option(self.syn["perks"][1][i], undefined, ::take_perk, self.syn["perks"][0][i]);
			}

			break;
		case "Equip Camo":
			self set_title(menu);

			self add_option("Challenge Camos", undefined, ::new_menu, "Challenge Camos");
			self add_option("Operation Overlord Camos", undefined, ::new_menu, "Operation Overlord Camos");
			self add_option("Zombies Camos", undefined, ::new_menu, "Zombies Camos");
			self add_option("Special Camos", undefined, ::new_menu, "Special Camos");
			self add_option("Misc Camos", undefined, ::new_menu, "Misc Camos");

			break;
		case "Challenge Camos":
			self set_title(menu);

			self add_option("None", "0", ::equip_camo, 0);

			for(i = 0; i < self.syn["camos"][0].size; i++) {
				self add_option(self.syn["camos"][1][i], "" + self.syn["camos"][0][i], ::equip_camo, self.syn["camos"][0][i]);
			}

			break;
		case "Operation Overlord Camos":
			self set_title(menu);

			self add_option("None", "0", ::equip_camo, 0);

			for(i = 0; i < self.syn["camos"][2].size; i++) {
				self add_option(self.syn["camos"][3][i], "" + self.syn["camos"][2][i], ::equip_camo, self.syn["camos"][2][i]);
			}

			break;
		case "Zombies Camos":
			self set_title(menu);

			self add_option("None", "0", ::equip_camo, 0);

			for(i = 0; i < self.syn["camos"][4].size; i++) {
				self add_option(self.syn["camos"][5][i], "" + self.syn["camos"][4][i], ::equip_camo, self.syn["camos"][4][i]);
			}

			break;
		case "Special Camos":
			self set_title(menu);

			self add_option("None", "0", ::equip_camo, 0);

			for(i = 0; i < self.syn["camos"][6].size; i++) {
				self add_option(self.syn["camos"][7][i], "" + self.syn["camos"][6][i], ::equip_camo, self.syn["camos"][6][i]);
			}

			break;
		case "Misc Camos":
			self set_title(menu);

			self add_option("None", "0", ::equip_camo, 0);

			for(i = 0; i < self.syn["camos"][8].size; i++) {
				self add_option(self.syn["camos"][9][i], "" + self.syn["camos"][8][i], ::equip_camo, self.syn["camos"][8][i]);
			}

			break;
		case "Magic Bullets":
			self set_title(menu);

			for(i = 0; i < self.syn["bullets"][0].size; i++) {
				self add_toggle(self.syn["bullets"][1][i], undefined, ::modify_bullet, self.bullet[i], self.syn["bullets"][0][i], i);
			}

			break;
		case "Give Weapon Variant":
			self set_title(menu);

			foreach(category in self.syn["weapons"]["category"][0]) {
				for(i = 0; i < self.syn["weapons"][category][0].size; i++) {
					self add_array(self.syn["weapons"][category][1][i] + " Variants", undefined, ::give_weapon_variant, [0, 1, 2, 3], true, undefined, self.syn["weapons"][category][0][i]);
				}
			}

			break;
		case "Give Weapons":
			self set_title(menu);

			for(i = 0; i < self.syn["weapons"]["category"][1].size; i++) {
				self add_option(self.syn["weapons"]["category"][1][i], undefined, ::new_menu, self.syn["weapons"]["category"][1][i]);
			}

			self add_option("Equipment", undefined, ::new_menu, "Equipment");

			break;
		case "Equipment":
			self set_title(menu);

			self add_option("US Shovel", undefined, ::give_weapon, "shovel");
			self add_option("Frag Grenade", undefined, ::give_equipment, "frag_grenade_mp");

			break;
		case "Assault Rifles":
			self set_title(menu);

			load_weapons("assault_rifles");

			break;
		case "Sub Machine Guns":
			self set_title(menu);

			load_weapons("sub_machine_guns");

			break;
		case "Light Machine Guns":
			self set_title(menu);

			load_weapons("light_machine_guns");

			break;
		case "Sniper Rifles":
			self set_title(menu);

			load_weapons("sniper_rifles");

			break;
		case "Shotguns":
			self set_title(menu);

			load_weapons("shotguns");

			break;
		case "Pistols":
			self set_title(menu);

			load_weapons("pistols");

			break;
		case "Launchers":
			self set_title(menu);

			load_weapons("launchers");

			break;
		default:
			break;
	}
}

// Basic Options

god_mode() {
	self.god_mode = !return_toggle(self.god_mode);
	if(self.god_mode) {
		self iPrintString("God Mode [^2ON^7]");
	} else {
		self iPrintString("God Mode [^1OFF^7]");
	}
}

frag_no_clip() {
	self endon("disconnect");
	self endon("game_ended");

	if(!isDefined(self.frag_no_clip)) {
		self.frag_no_clip = true;
		self iPrintString("Frag No Clip [^2ON^7], Press ^3[{+frag}]^7 to Enter and ^3[{+melee}]^7 to Exit");
		while (isDefined(self.frag_no_clip)) {
			if(self fragButtonPressed()) {
				if(!isDefined(self.frag_no_clip_loop)) {
					self thread frag_no_clip_loop();
				}
			}
			wait 0.05;
		}
	} else {
		self.frag_no_clip = undefined;
		self iPrintString("Frag No Clip [^1OFF^7]");
	}
}

frag_no_clip_loop() {
	self endon("disconnect");
	self endon("noclip_end");

	self disableWeapons();
	self disableOffHandWeapons();
	self.frag_no_clip_loop = true;

	clip = spawn("script_origin", self.origin);
	self playerLinkTo(clip);
	if(!isDefined(self.god_mode) || !self.god_mode) {
		self.temp_god_mode = true;
	}

	while (true) {
		vec = anglesToForward(self getPlayerAngles());
		end = (vec[0] * 60, vec[1] * 60, vec[2] * 60);
		if(self attackButtonPressed()) {
			clip.origin = clip.origin + end;
		}
		if(self adsButtonPressed()) {
			clip.origin = clip.origin - end;
		}
		if(self meleeButtonPressed() || self.access == "None") {
			break;
		}
		wait 0.05;
	}

	clip delete();
	self enableWeapons();
	self enableOffhandWeapons();

	if(isDefined(self.temp_god_mode)) {
		self.temp_god_mode = undefined;
	}

	self.frag_no_clip_loop = undefined;
}

infinite_ammo() {
	self.infinite_ammo = !return_toggle(self.infinite_ammo);
	if(self.infinite_ammo) {
		self iPrintString("Infinite Ammo [^2ON^7]");
		self thread infinite_ammo_loop();
	} else {
		self iPrintString("Infinite Ammo [^1OFF^7]");
		self notify("stop_infinite_ammo");
	}
}

infinite_ammo_loop() {
	self endon("stop_infinite_ammo");
	self endon("game_ended");

	for(;;) {
		self setWeaponAmmoClip(self getCurrentWeapon(), 999);
		self setWeaponAmmoClip(self getCurrentWeapon(), 999, "left");
		self setWeaponAmmoClip(self getCurrentWeapon(), 999, "right");

		self setWeaponAmmoClip(self getLethalWeapon(), 4);

		wait 0.2;
	}
}

third_person() {
	self.third_person = !return_toggle(self.third_person);
	if(self.third_person) {
		self iPrintString("Third Person [^2ON^7]");
		setDvar("311", 1);
	} else {
		self iPrintString("Third Person [^1OFF^7]");
		setDvar("311", 0);
	}
}

set_vision(vision) {
	self visionSetNakedForPlayer("", 0.1);
	wait 0.25;
	self visionSetNakedForPlayer(vision, 0.1);
}

print_player_name(target) {
	self iPrintString(target);
}

commit_suicide(target) {
	target suicide();
}

kick_player(target) {
	kick(target getEntityNumber());
}

// Menu Options

iPrintString(string) {
	if(!isDefined(self.syn["string"])) {
		self.syn["string"] = self create_text(string, "default", 1, "center", "top", 0, -100, (1, 1, 1), 1, 9999, true);
	} else {
		self.syn["string"] set_text(string);
	}
	self.syn["string"] notify("stop_hud_fade");
	self.syn["string"].alpha = 1;
	self.syn["string"] setText(string);
	self.syn["string"] thread fade_hud(0, 2.5);
}

fade_hud(alpha, time) {
	self endon("stop_hud_fade");
	self fadeOverTime(time);
	self.alpha = alpha;
	wait time;
}

modify_menu_position(offset, axis) {
	if(axis == "x") {
		self.x_offset = 175 + offset;
	} else {
		self.y_offset = 160 + offset;
	}
	self close_menu();
	self open_menu();
}

set_menu_rainbow() {
	if(!isString(self.color_theme)) {
		self.color_theme = "rainbow";
		self.menu["border"] thread start_rainbow();
		self.menu["separator_1"] thread start_rainbow();
		self.menu["separator_2"] thread start_rainbow();
		self.menu["border"].color = level.rainbow_color;
		self.menu["separator_1"].color = level.rainbow_color;
		self.menu["separator_2"].color = level.rainbow_color;
	}
}

set_menu_color(value, color) {
	if(color == "Red") {
		self.menu_color_red = value;
		self iPrintString(color + " Changed to " + value);
	} else if(color == "Green") {
		self.menu_color_green = value;
		self iPrintString(color + " Changed to " + value);
	} else if(color == "Blue") {
		self.menu_color_blue = value;
		self iPrintString(color + " Changed to " + value);
	} else {
		self iPrintString(value + " | " + color);
	}

	self.color_theme = (self.menu_color_red / 255, self.menu_color_green / 255, self.menu_color_blue / 255);

	self.menu["border"] notify("stop_rainbow");
	self.menu["separator_1"] notify("stop_rainbow");
	self.menu["separator_2"] notify("stop_rainbow");
	self.menu["border"].rainbow_enabled = false;
	self.menu["separator_1"].rainbow_enabled = false;
	self.menu["separator_2"].rainbow_enabled = false;
	self.menu["border"].color = self.color_theme;
	self.menu["separator_1"].color = self.color_theme;
	self.menu["separator_2"].color = self.color_theme;
}

hide_ui() {
	self.hide_ui = !return_toggle(self.hide_ui);
	setDvar("2562", !self.hide_ui);
}

hide_weapon() {
	self.hide_weapon = !return_toggle(self.hide_weapon);
	setDvar("1762", !self.hide_weapon);
}

// Basic Options (multiplayer)

no_recoil() {
	self.no_recoil = !return_toggle(self.no_recoil);
	if(self.no_recoil) {
		self iPrintString("No Recoil [^2ON^7]");
		self thread no_recoil_loop();
	} else {
		self iPrintString("No Recoil [^1OFF^7]");
		self notify("stop_no_recoil");
		self player_recoilScaleOff();
	}
}

no_recoil_loop() {
	self endon("stop_no_recoil");
	self endon("disconnect");

	for(;;) {
		self player_recoilScaleOn(0);
		wait 0.5;
	}
}

invisible() {
	self.invisible = !return_toggle(self.invisible);
	if(self.invisible) {
		self iPrintString("Invisible [^2ON^7]");
		self thread invisible_loop();
	} else {
		self iPrintString("Invisible [^1OFF^7]");
		self notify("stop_invisible");
		self show();
	}
}

invisible_loop() {
	self endon("stop_invisible");
	self endon("disconnect");

	for(;;) {
		self hide();
		wait 0.5;
	}
}

give_perk(perk) {
	self setPerk(perk, true, false);
}

take_perk(perk) {
	self unsetPerk(perk, true);
}

give_all_perks() {
	foreach(perk in self.syn["perks"][0]) {
		self give_perk(perk);
	}
	self iPrintString("All Perks Given");
}

take_all_perks() {
	foreach(perk in self.syn["perks"][0]) {
		self take_perk(perk);
	}
	self iPrintString("All Perks Taken");
}

// Fun Options (multiplayer)

super_jump() {
	self.super_jump = !return_toggle(self.super_jump);
	if(self.super_jump) {
		self iPrintString("Super Jump [^2ON^7]");
		self thread super_jump_loop();
	} else {
		self iPrintString("Super Jump [^1OFF^7]");
		self notify("stop_super_jump");
	}
}

super_jump_loop() {
	self endon("stop_super_jump");
	self endon("disconnect");

	was_on_ground = true;
	for(;;) {
		on_ground = self isOnGround();
		speed = self getVelocity();
		if(was_on_ground && !on_ground && speed[2] > 100) {
			self setVelocity((speed[0], speed[1], 700));
		}
		was_on_ground = on_ground;
		wait 0.05;
	}
}

set_speed(value) {
	self notify("stop_set_speed");
	self.speed_scale = 1 + value * 0.5;
	self setMoveSpeedScale(self.speed_scale);
	if(value > 0) {
		self thread set_speed_loop();
	}
}

set_speed_loop() { // the game resets the speed when you spawn or change weapons
	self endon("stop_set_speed");
	self endon("disconnect");

	for(;;) {
		self setMoveSpeedScale(self.speed_scale);
		wait 0.2;
	}
}

set_timescale(value) {
	scales = [1, 0.5, 0.25, 2];
	if(!isDefined(level.synergy_timescale)) {
		level.synergy_timescale = 1;
	}
	setSlowMotion(level.synergy_timescale, scales[value], 0.1);
	level.synergy_timescale = scales[value];
}

teleport_to_crosshair(target) {
	target setOrigin(self get_bullet_trace_position());
}

teleport_to(target) {
	self setOrigin(target.origin);
}

// Targets for Aimbot, ESP and Bot Options

get_enemies() {
	enemies = [];
	foreach(player in level.players) {
		if(!isDefined(player) || player == self || !isAlive(player)) {
			continue;
		}
		if(!return_toggle(self.target_everyone) && isDefined(player.team) && isDefined(self.team) && player.team == self.team) {
			continue;
		}
		enemies[enemies.size] = player;
	}
	return enemies;
}

flip_setting(name) {
	switch(name) {
		case "aim_only_ads":
			self.aim_only_ads = !return_toggle(self.aim_only_ads);
			break;
		case "aim_walls":
			self.aim_walls = !return_toggle(self.aim_walls);
			break;
		case "aim_chest":
			self.aim_chest = !return_toggle(self.aim_chest);
			break;
		case "aim_around":
			self.aim_around = !return_toggle(self.aim_around);
			break;
		case "outline_walls":
			self.outline_walls = !return_toggle(self.outline_walls);
			break;
		case "target_everyone":
			self.target_everyone = !return_toggle(self.target_everyone);
			break;
	}
}

// Aimbot Options

get_aim_point(target) {
	if(return_toggle(self.aim_chest)) {
		return target.origin + (target getEye() - target.origin) * 0.7;
	}
	return target getEye();
}

get_aim_target(through_walls) {
	eye = self getEye();
	forward = anglesToForward(self getPlayerAngles());
	best = undefined;
	best_dot = 0.5;
	if(return_toggle(self.aim_around)) {
		best_dot = -1.1;
	}

	foreach(enemy in self get_enemies()) {
		point = self get_aim_point(enemy);
		dot = vectorDot(forward, vectorNormalize(point - eye));
		if(dot > best_dot && (through_walls || sightTracePassed(eye, point, false, self))) {
			best = enemy;
			best_dot = dot;
		}
	}
	return best;
}

aimbot() {
	self.aimbot = !return_toggle(self.aimbot);
	if(self.aimbot) {
		self iPrintString("Aimbot [^2ON^7]");
		self thread aimbot_loop();
	} else {
		self iPrintString("Aimbot [^1OFF^7]");
		self notify("stop_aimbot");
	}
}

aimbot_loop() {
	self endon("stop_aimbot");
	self endon("disconnect");

	for(;;) {
		if(isAlive(self) && !self.in_menu && (!return_toggle(self.aim_only_ads) || self adsButtonPressed())) {
			target = self get_aim_target(return_toggle(self.aim_walls));
			if(isDefined(target)) {
				self setPlayerAngles(vectorToAngles(self get_aim_point(target) - self getEye()));
			}
		}
		wait 0.05;
	}
}

silent_bullets() {
	self.silent_bullets = !return_toggle(self.silent_bullets);
	if(self.silent_bullets) {
		self iPrintString("Silent Bullets [^2ON^7]");
		self thread silent_bullets_loop();
	} else {
		self iPrintString("Silent Bullets [^1OFF^7]");
		self notify("stop_silent_bullets");
	}
}

silent_bullets_loop() {
	self endon("stop_silent_bullets");
	self endon("disconnect");

	for(;;) {
		self waittill("weapon_fired");

		target = self get_aim_target(true);
		if(isDefined(target)) {
			point = self get_aim_point(target);
			magicBullet(self getCurrentWeapon(), point + vectorNormalize(self getEye() - point) * 30, point, self);
		}
	}
}

// ESP Options

set_outline_color(color) {
	self notify("stop_outline");

	foreach(player in level.players) {
		if(player != self) {
			player hudOutlineDisableForClient(self);
		}
	}

	if(color == "None") {
		self iPrintString("Enemy Outline [^1OFF^7]");
		return;
	}

	self.outline_color = 0;
	if(color == "Red") {
		self.outline_color = 1;
	} else if(color == "Green") {
		self.outline_color = 2;
	}

	self iPrintString("Enemy Outline [^2ON^7]");
	self thread outline_loop();
}

outline_loop() {
	self endon("stop_outline");
	self endon("disconnect");

	for(;;) {
		foreach(enemy in self get_enemies()) {
			enemy hudOutlineEnableForClient(self, self.outline_color, !return_toggle(self.outline_walls));
		}
		wait 0.2;
	}
}

// Host Info

get_host() {
	foreach(player in level.players) {
		if(player isHost()) {
			return player;
		}
	}
	return undefined;
}

announce_host() {
	host = get_host();
	if(!isDefined(host)) {
		return;
	}
	foreach(player in level.players) {
		player iPrintLnBold("Host: " + host.name);
	}
}

host_message() {
	level.host_message = !return_toggle(level.host_message);
}

show_host_on_spawn() {
	level endon("game_ended");
	self endon("disconnect");

	while(!isAlive(self)) { // the first spawn can come before this starts
		wait 0.25;
	}

	for(;;) {
		wait 1;

		host = get_host();
		if(level.host_message && isDefined(host)) {
			if(self == host) {
				self iPrintLnBold("You are the Host");
			} else {
				self iPrintLnBold("Host: " + host.name);
			}
		}

		self waittill("spawned_player");
	}
}

// Guest Menu: the host picks who gets it, and it ends with the match

guest_menu(target) {
	if(!isDefined(target) || target isHost()) {
		return;
	}

	if(target.access == "Guest") {
		target remove_guest_menu();
		self iPrintString("Guest Menu Removed from " + target.name);
		return;
	}

	target.access = "Guest";
	if(!isDefined(target.hud_created)) {
		target initial_variables();
		target thread initialize_menu();
	} else if(target.hud_created) {
		target thread input_manager();
	}

	target iPrintLnBold("The Host Gave You a Menu: Aim + Melee to Open");
	self iPrintString("Guest Menu Given to " + target.name);
}

remove_guest_menu() {
	self.access = "None";
	self notify("menu_access_removed");

	if(self.hud_created && self.controls_menu_open) {
		self close_controls_menu();
	} else if(self.in_menu) {
		self close_menu();
	}

	// Turn off what the guest left on
	self.god_mode = false;
	if(return_toggle(self.frag_no_clip)) {
		self frag_no_clip();
	}
	if(return_toggle(self.infinite_ammo)) {
		self infinite_ammo();
	}
	if(return_toggle(self.no_recoil)) {
		self no_recoil();
	}
	if(return_toggle(self.invisible)) {
		self invisible();
	}
	if(return_toggle(self.super_jump)) {
		self super_jump();
	}
	self set_speed(0);
	self notify("stop_modify_bullet_loop");
	self.bullet = [];

	self iPrintLnBold("The Host Removed Your Menu");
}

// Unlocks: these only last for the current match and never touch saved progress

unlock_all_match() {
	self give_all_perks();
	if(!return_toggle(self.infinite_ammo)) {
		self infinite_ammo();
	}
	self iPrintString("Everything Unlocked for This Match");
}

update_match_rank() {
	if(!isDefined(self.match_rank)) {
		self.match_rank = 1;
	}
	if(!isDefined(self.match_prestige)) {
		self.match_prestige = 0;
	}
	self setRank(self.match_rank - 1, self.match_prestige); // the game counts ranks from 0
}

set_match_rank(value) {
	self.match_rank = value;
	self update_match_rank();
	self iPrintString("Rank Set for This Match");
}

set_match_prestige(value) {
	self.match_prestige = value;
	self update_match_rank();
	self iPrintString("Prestige Set for This Match");
}

add_match_score(value) {
	self.score = self.score + value;
	self iPrintString("Score Added");
}

// Bot Options

get_bots() {
	bots = [];
	foreach(player in level.players) {
		if(isBot(player)) {
			bots[bots.size] = player;
		}
	}
	return bots;
}

set_difficulty(difficulty) {
	foreach(bot in get_bots()) {
		bot botSetDifficulty(difficulty);
	}
	self iPrintString("Bot Difficulty Set to " + difficulty);
}

freeze_bots() {
	self.freeze_bots = !return_toggle(self.freeze_bots);
	if(self.freeze_bots) {
		self iPrintString("Freeze Bots [^2ON^7]");
		self thread freeze_bots_loop();
	} else {
		self iPrintString("Freeze Bots [^1OFF^7]");
		self notify("stop_freeze_bots");
		foreach(bot in get_bots()) {
			bot freezeControls(false);
		}
	}
}

freeze_bots_loop() {
	self endon("stop_freeze_bots");
	self endon("disconnect");

	for(;;) {
		foreach(bot in get_bots()) {
			bot freezeControls(true);
		}
		wait 0.2;
	}
}

kill_enemies() {
	foreach(enemy in self get_enemies()) {
		enemy doDamage(enemy.health + 1000, enemy.origin, self, self);
	}
}

teleport_enemies() {
	position = self get_bullet_trace_position();
	foreach(enemy in self get_enemies()) {
		enemy setOrigin(position);
	}
}

kick_random_bot() {
	bots = get_bots();
	if(bots.size > 0) {
		self kick_player(bots[randomInt(bots.size)]);
	}
}

// Match Options

restart_match() {
	map_restart(false);
}

end_match() {
	exitLevel(false);
}

// Weapon Options

give_equipment(weapon) {
	self setLethalWeapon(weapon);
	self giveWeapon(weapon);
	self setWeaponAmmoClip(weapon, 8);
}

give_weapon(weapon, is_finished_weapon) {
	if(!return_toggle(is_finished_weapon)) {
		weapon = weapon + "_mp";
	}

	if(!self hasWeapon(weapon)) {
		if(self getWeaponsListPrimaries().size >= 2) {
			self takeWeapon(self getCurrentWeapon());
		}
		self giveWeapon(weapon);
	}

	self giveMaxAmmo(weapon);
	wait 0.05;
	self switchToWeapon(weapon);
}

give_weapon_variant(variant, weapon) {
	self give_weapon(weapon + "_loot" + variant + "_mp", true);
}

equip_camo(camo) {
	camo = int(camo);
	if(camo < 10) {
		camo = "camo00" + camo;
	} else if(camo < 100) {
		camo = "camo0" + camo;
	} else {
		camo = "camo" + camo;
	}

	old = self getCurrentWeapon();
	if(old == "none") {
		return;
	}

	weapon = with_camo(old, camo);
	if(weapon == old) {
		return;
	}

	stock = self getWeaponAmmoStock(old);
	clip = self getWeaponAmmoClip(old);
	self takeWeapon(old);
	self giveWeapon(weapon);
	self setWeaponAmmoStock(weapon, stock);
	self setWeaponAmmoClip(weapon, clip);
	wait 0.05;
	self switchToWeapon(weapon);
}

// Weapon names look like name_mp+attachment+camo001+cond2. This swaps the camo part.
with_camo(weapon, camo) {
	parts = strtok(weapon, "+");
	result = parts[0];
	condition = "";

	for(i = 1; i < parts.size; i++) {
		if(isSubStr(parts[i], "cond")) {
			condition = "+" + parts[i];
		} else if(!isSubStr(parts[i], "camo")) {
			result = result + "+" + parts[i];
		}
	}

	if(camo != "camo000") {
		result = result + "+" + camo;
	}

	return result + condition;
}

modify_bullet(bullet, i) {
	self.bullet[i] = !return_toggle(self.bullet[i]);
	if(self.bullet[i]) {
		self iPrintString(self.syn["bullets"][1][i] + " [^2ON^7]");
		self thread modify_bullet_loop(bullet);
	} else {
		self iPrintString(self.syn["bullets"][1][i] + " [^1OFF^7]");
		self notify("stop_modify_bullet_loop");
	}
}

modify_bullet_loop(bullet) {
	self endon("stop_modify_bullet_loop");
	self endon("disconnect");

	for(;;) {
		self waittill("weapon_fired");

		magicBullet(bullet, self getEye(), get_bullet_trace_position(), self);

		wait 0.05;
	}
}

take_weapon() {
	self takeWeapon(self getCurrentWeapon());
	self switchToWeapon(self getWeaponsListPrimaries()[1]);
}

drop_weapon() {
	self dropItem(self getCurrentWeapon());
}
