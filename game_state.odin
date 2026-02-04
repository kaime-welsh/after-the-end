package main

import rl "vendor:raylib"

Game_State :: struct {
	current_state: enum {
		MAIN_MENU,
		IN_GAME,
	},
	should_quit:   bool,
	world:         Game_World,
	camera:        rl.Camera2D,
}{}
gs := Game_State

// -- CORE DATA-TYPES ---
Game_World :: struct {
	locations: map[[2]i32]Location_Data, // Sparse set for large worlds
	players:   Player_Data,
}

Domain :: enum {
	COMBAT,
	FINESSE,
	RESILLIENCE,
	KNOWLDGE,
}

Player_Data :: struct {
	id:          i8,
	name:        string,
	stats:       [Domain]i8,
	world_pos:   [2]i32,
	combat_zone: enum {
		ENGAGED,
		RANGED,
	},
	sprite:      string,
}

Effect_Data :: struct {}

Location_Data :: struct {
	name:        string,
	description: string,
	sprite:      string,
	char:        string,
	tags:        []string,
	is_revealed: bool,
	is_cleared:  bool,
	approaches:  []Approach_Data,
	encounters:  []Encounter_Data,
}

Approach_Data :: struct {
	name:            string,
	description:     string,
	target_number:   i8,
	success_effects: []Effect_Data,
	failure_effect:  []Effect_Data,
}

Encounter_Data :: struct {}
